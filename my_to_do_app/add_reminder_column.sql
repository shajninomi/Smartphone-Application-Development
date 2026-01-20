-- Run this command in your Supabase SQL Editor to add the reminder support

ALTER TABLE public.tasks 
ADD COLUMN reminder_time timestamp with time zone;
