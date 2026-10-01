-- ==============================================================================
-- Cloud Database Migration: 20261002000000_add_recurrence_and_completions.sql
-- Description: Add Recurrence columns to calendar_events & create event_completions table
-- Target: Supabase Cloud PostgreSQL
-- Author: Senior Flutter Developer (Dev Agent)
-- ==============================================================================

-- 1. เพิ่มคอลัมน์การทำซ้ำในตาราง calendar_events
ALTER TABLE public.calendar_events 
  ADD COLUMN IF NOT EXISTS recurrence_type VARCHAR(20) NULL,
  ADD COLUMN IF NOT EXISTS recurrence_end_type VARCHAR(20) NULL,
  ADD COLUMN IF NOT EXISTS recurrence_count INT NULL,
  ADD COLUMN IF NOT EXISTS recurrence_until DATE NULL;

-- ⚡ Partial Index บน Cloud สำหรับดึง Recurring Events ข้ามเดือนอย่างรวดเร็ว
CREATE INDEX IF NOT EXISTS idx_cloud_events_recurrence 
  ON public.calendar_events(user_id, recurrence_type) 
  WHERE recurrence_type IS NOT NULL;

-- 2. สร้างตาราง event_completions (Normalized 3NF บันทึกการติ๊กเสร็จรายวันของกิจกรรมทำซ้ำ)
CREATE TABLE IF NOT EXISTS public.event_completions (
  id UUID PRIMARY KEY,
  event_id UUID NOT NULL REFERENCES public.calendar_events(id) ON DELETE CASCADE,
  completed_date DATE NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc', now()),
  UNIQUE(event_id, completed_date)
);

-- 3. Composite B-Tree Indexes
CREATE INDEX IF NOT EXISTS idx_cloud_completions_event_id ON public.event_completions(event_id);
CREATE INDEX IF NOT EXISTS idx_cloud_completions_event_date ON public.event_completions(event_id, completed_date);
CREATE INDEX IF NOT EXISTS idx_cloud_completions_date ON public.event_completions(completed_date);

-- 4. Row Level Security (RLS) ตรวจสอบสิทธิ์ผ่าน Primary Key ของ calendar_events รวดเร็ว ปลอดภัย 100%
ALTER TABLE public.event_completions ENABLE ROW LEVEL SECURITY;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies 
    WHERE tablename = 'event_completions' 
      AND policyname = 'Users can manage completions of their own events'
  ) THEN
    CREATE POLICY "Users can manage completions of their own events"
      ON public.event_completions
      FOR ALL
      USING (
        EXISTS (
          SELECT 1 FROM public.calendar_events
          WHERE public.calendar_events.id = public.event_completions.event_id
            AND public.calendar_events.user_id = auth.uid()
        )
      );
  END IF;
END $$;

COMMENT ON TABLE public.event_completions IS 'ตารางบันทึกประวัติการติ๊กเสร็จรายวันของกิจกรรมทำซ้ำ (Recurring Events)';
COMMENT ON COLUMN public.event_completions.id IS 'Deterministic UUIDv5 ที่คำนวณจาก event_id และ completed_date';
COMMENT ON COLUMN public.event_completions.completed_date IS 'วันที่ที่มีการติ๊กทำกิจกรรมเสร็จสมบูรณ์ (YYYY-MM-DD)';
