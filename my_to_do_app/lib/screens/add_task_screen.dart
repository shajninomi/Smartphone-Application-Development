import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';
import '../services/notification_service.dart';

class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _AddTaskScreenState createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  DateTime? _selectedReminder;
  bool _isSaving = false;

  Future<void> _pickDateTime() async {
    final DateTime? date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Colors.deepPurple,
              onPrimary: Colors.white,
              onSurface: Colors.deepPurple,
            ),
          ),
          child: child!,
        );
      },
    );

    if (!mounted) return;

    if (date != null) {
      final TimeOfDay? time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
        builder: (context, child) {
          return Theme(
            data: Theme.of(context).copyWith(
              colorScheme: ColorScheme.light(
                primary: Colors.deepPurple,
                onPrimary: Colors.white,
                onSurface: Colors.deepPurple,
              ),
            ),
            child: child!,
          );
        },
      );

      if (time != null) {
        setState(() {
          _selectedReminder = DateTime(
            date.year,
            date.month,
            date.day,
            time.hour,
            time.minute,
          );
        });
      }
    }
  }

  Future<void> _saveTask() async {
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();
    final user = Supabase.instance.client.auth.currentUser;

    if (title.isEmpty || user == null) return;

    setState(() => _isSaving = true);
    await Supabase.instance.client.from('tasks').insert({
      'title': title,
      'description': description,
      'user_id': user.id,
      'is_completed': false,
      'reminder_time': _selectedReminder?.toUtc().toIso8601String(),
    });

    if (_selectedReminder != null) {
      await NotificationService().scheduleNotification(
        id: DateTime.now().millisecondsSinceEpoch.remainder(100000),
        title: title,
        body: description.isNotEmpty ? description : "It's time for your task!",
        scheduledTime: _selectedReminder!,
      );
    }

    if (mounted) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text("New Task", style: TextStyle(color: Colors.black87)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.black87),
      ),
      body: Padding(
        padding: EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "What needs to be done?",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),
            SizedBox(height: 30),
            TextField(
              controller: _titleController,
              autofocus: true,
              style: TextStyle(fontSize: 18),
              decoration: InputDecoration(
                labelText: "Task Title",
                hintText: "e.g., Buy milk",
                prefixIcon: Icon(Icons.title, color: Colors.deepPurple),
              ),
            ),
            SizedBox(height: 20),
            TextField(
              controller: _descriptionController,
              maxLines: 3,
              style: TextStyle(fontSize: 16),
              decoration: InputDecoration(
                labelText: "Description (Optional)",
                hintText: "Add details...",
                prefixIcon: Icon(Icons.notes, color: Colors.deepPurple),
                alignLabelWithHint: true,
              ),
            ),
            SizedBox(height: 20),
            InkWell(
              onTap: _pickDateTime,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade400),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.notifications_active_outlined,
                      color: Colors.deepPurple,
                    ),
                    SizedBox(width: 12),
                    Text(
                      _selectedReminder == null
                          ? "Set Reminder"
                          : DateFormat(
                              'MMM d, h:mm a',
                            ).format(_selectedReminder!),
                      style: TextStyle(
                        fontSize: 16,
                        color: _selectedReminder == null
                            ? Colors.grey.shade600
                            : Colors.black87,
                      ),
                    ),
                    Spacer(),
                    if (_selectedReminder != null)
                      IconButton(
                        icon: Icon(Icons.close, color: Colors.grey),
                        onPressed: () =>
                            setState(() => _selectedReminder = null),
                        padding: EdgeInsets.zero,
                        constraints: BoxConstraints(),
                      ),
                  ],
                ),
              ),
            ),
            Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _saveTask,
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 18),
                  backgroundColor: Colors.deepPurple,
                ),
                child: _isSaving
                    ? SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text("Create Task", style: TextStyle(fontSize: 18)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
