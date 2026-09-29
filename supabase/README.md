# Supabase & Database Architecture

โฟลเดอร์นี้เก็บสคริปต์ DDL และ Schema สำหรับระบบฐานข้อมูลของ **MasterActivityApp** ทั้งบน Cloud (Supabase PostgreSQL) และในเครื่อง (Local SQLite) เพื่อรองรับสถาปัตยกรรม **Offline-First (Delta Sync)**

---

## 📁 โครงสร้างโฟลเดอร์

```
supabase/
├── migrations/
│   └── 20260903000001_initial_auth_and_calendar.sql  # สคริปต์ Migration หลักบน Supabase Cloud
├── sqlite_local_schema.sql                           # สคริปต์ Schema สำหรับ Local SQLite ในเครื่อง
└── README.md                                         # เอกสารสรุปโครงสร้างฐานข้อมูล
```

---

## 🗄️ ตารางทั้งหมดบน Supabase Cloud (7 ตาราง)

| ตาราง | คำอธิบาย | ความสัมพันธ์ | สอดคล้องกับ Local SQLite |
|---|---|---|---|
| **`profiles`** | โปรไฟล์ผู้ใช้งาน แคชข้อมูลชื่อและรูปภาพ | ผูกกับ `auth.users` (1:1 CASCADE) | มี (ตาราง `profiles`) |
| **`calendars`** | หิ้งเล่มปฏิทิน (Calendar Shelf) | ผูกกับ `profiles.id` (1:N CASCADE) | มี (ตาราง `calendars`) |
| **`calendar_events`** | กิจกรรมประจำวัน กำหนดการ และสิ่งที่ต้องทำ | ผูกกับ `profiles.id` และ `calendars.id` | มี (ตาราง `calendar_events`) |
| **`focus_elements`** | ของตกแต่งกระดานไดอารี่ประจำวัน (Post-it, หมุด, สติกเกอร์) | ผูกกับ `profiles.id` | มี (ตาราง `focus_elements`) |
| **`subscription_plans`** | แพ็กเกจสมาชิก (free, pro_monthly, lifetime) | Master Plan Table | มี (ตาราง `subscription_plans`) |
| **`user_subscriptions`** | สถานะสมาชิกและการชำระเงินของผู้ใช้ | ผูกกับ `profiles.id` และ `subscription_plans.id` | มี (ตาราง `user_subscriptions`) |
| **`server_deleted_records`** | Tombstone Log บันทึกประวัติการลบแถวเพื่อใช้ทำ Delta Sync | ผูกกับ `profiles.id` | มี (บน Client ใช้ `local_pending_changes`) |

---

## 📱 ตารางเฉพาะบน Local SQLite (เครื่องผู้ใช้)

| ตาราง | คำอธิบาย |
|---|---|
| **`local_pending_changes`** | Outbox Queue บันทึกการเพิ่ม/แก้/ลบ ที่เกิดขึ้นขณะ Offline เพื่อรอส่งขึ้น Cloud เมื่อเชื่อมต่อเน็ต |

---

## 🔄 สถาปัตยกรรม Sync (Offline-First Delta Sync)
- **ID Generation:** ใช้ Client-Generated UUID (`Uuid().v4()`) ตั้งแต่สร้างข้อมูลในเครื่อง ทำให้บันทึกได้ทันทีไม่ต้องรอเซิร์ฟเวอร์
- **Delta Sync:** ดึงเฉพาะแถวที่ `updated_at > last_sync_time` และดึงแถวที่ถูกลบจาก `server_deleted_records`
- **Security:** บน Supabase เปิดใช้งาน **Row Level Security (RLS)** 100% ป้องกันข้อมูลข้ามบัญชีผู้ใช้
