-- ==============================================================================
-- Cloud Storage Setup: 20261001_setup_avatars_storage.sql
-- Description: Create 'avatars' public bucket with RLS policies in Supabase Storage
-- Target: Supabase Cloud PostgreSQL
-- Author: Database Engineer
-- ==============================================================================

-- 1. สร้าง Bucket ชื่อ 'avatars' (ตั้งเป็น public เพื่อให้ดึงรูปผ่าน getPublicUrl ได้)
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'avatars',
  'avatars',
  true,
  5242880, -- จำกัดขนาดรูปไม่เกิน 5 MB
  ARRAY['image/jpeg', 'image/png', 'image/webp', 'image/gif']
)
ON CONFLICT (id) DO UPDATE SET 
  public = true,
  file_size_limit = 5242880,
  allowed_mime_types = ARRAY['image/jpeg', 'image/png', 'image/webp', 'image/gif'];

-- 2. นโยบาย RLS (Row Level Security) สำหรับความปลอดภัย
-- ลบนโยบายเดิมหากมีอยู่ (Idempotent)
DROP POLICY IF EXISTS "Public read access for avatars" ON storage.objects;
DROP POLICY IF EXISTS "Users can upload their own avatar" ON storage.objects;
DROP POLICY IF EXISTS "Users can update their own avatar" ON storage.objects;
DROP POLICY IF EXISTS "Users can delete their own avatar" ON storage.objects;

-- 2.1 อนุญาตให้ทุกคนสามารถดู/อ่านรูปโปรไฟล์ได้ (Public Read)
CREATE POLICY "Public read access for avatars"
ON storage.objects FOR SELECT
USING (bucket_id = 'avatars');

-- 2.2 อนุญาตให้ผู้ใช้ที่ล็อกอิน อัปโหลดรูปเข้าโฟลเดอร์ของตัวเองได้เท่านั้น (<user_id>/filename)
CREATE POLICY "Users can upload their own avatar"
ON storage.objects FOR INSERT
TO authenticated
WITH CHECK (
  bucket_id = 'avatars' 
  AND (storage.foldername(name))[1] = auth.uid()::text
);

-- 2.3 อนุญาตให้แก้ไขรูปของตัวเองได้
CREATE POLICY "Users can update their own avatar"
ON storage.objects FOR UPDATE
TO authenticated
USING (
  bucket_id = 'avatars' 
  AND (storage.foldername(name))[1] = auth.uid()::text
);

-- 2.4 อนุญาตให้ลบรูปของตัวเองได้
CREATE POLICY "Users can delete their own avatar"
ON storage.objects FOR DELETE
TO authenticated
USING (
  bucket_id = 'avatars' 
  AND (storage.foldername(name))[1] = auth.uid()::text
);
