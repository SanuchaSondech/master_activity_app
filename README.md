# MasterActivityApp

แอปจัดการชีวิตประจำวันแนว Cozy (ปฏิทิน, To-do List, Diary, Theme และระบบ Achievement) พัฒนาด้วย Flutter

## Tech Stack

- **Framework & Language**: Flutter, Dart (`^3.12.2`)
- **State & Routing**: `flutter_riverpod`, `go_router`
- **Backend & Database**: `supabase_flutter` (Auth, PostgreSQL, Storage), `sqflite` (Offline-First), `shared_preferences`
- **UI & Assets**: `flutter_svg`, `google_fonts`, `CustomPainter`

## สิ่งที่ทำเสร็จแล้ว

- **Auth & Profile**: ระบบ Login / Reset Password ผ่าน Supabase, แก้ไขโปรไฟล์ และเปลี่ยน Avatar
- **Calendar & To-do**: ปฏิทินพร้อมระบบนัดหมายแบบทำซ้ำ (Smart Recurrence), ดึงวันหยุด และแยกสมุดปฏิทินบนชั้นวาง
- **Diary Focus Canvas**: จด Diary แบบลากวาง Post-it, Sticker, Marker และ Pin บนหน้าแคนวาส
- **Theme & Achievements**: ระบบแยก Color Palette ออกจาก Theme Skin (`cat`, `dog`, `hamster`), Surface 3 สไตล์ (Storybook, Glassmorphism, Neumorphism) และตู้รางวัลคำนวณความคืบหน้าจากสถิติ Focus / Streak / To-do

## จุดเด่นด้านโครงสร้างโค้ด

- **Feature-First + Clean Architecture**: แยกโค้ดเป็น `core/` และ `features/` (`auth`, `calendar`, `profile`) โดยแบ่งชั้น `data`, `domain`, `presentation` ชัดเจน
- **Offline-First + Outbox Sync**: บันทึกลง SQLite (`sqflite`) ในเครื่องก่อน แล้วใช้ Outbox (`local_outbox_datasource` + `sync_service`) ทยอยซิงค์ขึ้น Supabase
- **Data-Driven Config**: แยกค่าสี, สกินตัวละคร และเงื่อนไข Quest ออกเป็นไฟล์ JSON ใน `assets/` เพิ่มของใหม่ได้โดยไม่ต้องแก้โค้ดหลัก
- **Automated Tests**: มี Unit Test และ Widget Test ใน `test/` ครอบคลุมทั้งฝั่ง Logic (`recurrence_engine`, `theme_registry`) และ UI

## จุดประสงค์และสถานะโปรเจกต์

ตอนแรกตั้งใจทำเป็นแอปมือถือเพื่อปล่อยใช้งานจริง แต่ด้วยงบประมาณจำกัดและการพัฒนาบน Windows ทำให้ไม่สามารถ build และทดสอบฝั่ง iOS (ซึ่งเป็นกลุ่มผู้ใช้หลัก) ได้เต็มที่ จึงปรับมาใช้โปรเจกต์นี้เพื่อฝึกการวางโครงสร้าง Flutter และออกแบบ UI/UX แทน ปัจจุบันฟีเจอร์หลักทั้งหมดเสร็จสมบูรณ์แล้ว และหยุดพัฒนาต่อเพื่อไปโฟกัสโปรเจกต์อื่น