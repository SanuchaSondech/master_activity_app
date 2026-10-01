-- ==============================================================================
-- Cloud Database Migration: 20261001_upgrade_profiles_schema.sql
-- Description: Add Birthday, Equipped Title, Level, and Exp to public.profiles
-- Target: Supabase Cloud PostgreSQL
-- Author: Dev Agent (04) & Database Engineer
-- ==============================================================================

-- 1. เพิ่มคอลัมน์ใหม่ในตาราง public.profiles (Idempotent Migration)
ALTER TABLE public.profiles 
  ADD COLUMN IF NOT EXISTS birthday DATE,
  ADD COLUMN IF NOT EXISTS equipped_title TEXT NOT NULL DEFAULT 'ยอดนักจัดการเวลา',
  ADD COLUMN IF NOT EXISTS current_level INT NOT NULL DEFAULT 1,
  ADD COLUMN IF NOT EXISTS current_exp INT NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS unlocked_achievements JSONB NOT NULL DEFAULT '[]'::jsonb;

-- 2. คอมเมนต์อธิบายฟิลด์สำหรับ Supabase Studio Documentation
COMMENT ON COLUMN public.profiles.birthday IS 'วันเกิดของผู้ใช้งาน (เก็บเป็น DATE พ.ศ. แปลงเป็น ค.ศ. ก่อนส่งเข้า DB)';
COMMENT ON COLUMN public.profiles.equipped_title IS 'ฉายาความสำเร็จที่ผู้ใช้เลือกสวมใส่เพื่อแสดงบนการ์ดโปรไฟล์';
COMMENT ON COLUMN public.profiles.current_level IS 'เลเวลปัจจุบันของผู้ใช้ที่คำนวณจากเควสต์ความสำเร็จ';
COMMENT ON COLUMN public.profiles.current_exp IS 'ค่าประสบการณ์ความสำเร็จปัจจุบัน';
COMMENT ON COLUMN public.profiles.unlocked_achievements IS 'Array รายการ ID ของเหรียญรางวัล/ภารกิจที่ผู้ใช้ทำสำเร็จและปลดล็อกแล้ว (JSON Array)';

