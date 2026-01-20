-- Create tasks table
create table public.tasks (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users on delete cascade not null,
  title text not null,
  description text,
  is_completed boolean default false,
  reminder_time timestamp with time zone,
  created_at timestamp with time zone default now()
);

-- Enable Row Level Security
alter table public.tasks enable row level security;

-- Policy: Users can only see their own tasks
create policy "Users can see their own tasks"
on public.tasks for select
using ( auth.uid() = user_id );

-- Policy: Users can only insert their own tasks
create policy "Users can insert their own tasks"
on public.tasks for insert
with check ( auth.uid() = user_id );

-- Policy: Users can only update their own tasks
create policy "Users can update their own tasks"
on public.tasks for update
using ( auth.uid() = user_id );

-- Policy: Users can only delete their own tasks
create policy "Users can delete their own tasks"
on public.tasks for delete
using ( auth.uid() = user_id );

-- Function to delete user account
-- Note: This requires a service role or appropriate permissions to delete from auth.users
-- In Supabase, you usually do this via a Edge Function or a Postgres function with security definer
create or replace function public.delete_user_account()
returns void
language plpgsql
security definer set search_path = public
as $$
begin
  delete from auth.users where id = auth.uid();
end;
$$;
