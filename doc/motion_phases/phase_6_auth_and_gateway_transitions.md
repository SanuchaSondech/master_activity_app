# 🏰 Phase 6: Auth & Gateway Transitions (แอนิเมชันเปิดปราสาทและการเปลี่ยนผ่านหน้าจอ)

> **เอกสารอ้างอิงหลักที่ต้องอ่านก่อนเริ่มงาน:**  
> 1. [doc/agent/04-dev.md](file:///c:/MyGame/MasterActivityApp/doc/agent/04-dev.md) — หมวด Router Zero-Flicker และ Storybook Cozy  
> 2. [doc/MOTION_DESIGN_SYSTEM.md](file:///c:/MyGame/MasterActivityApp/doc/MOTION_DESIGN_SYSTEM.md) — หัวข้อ 6 (Auth Screen & Storybook Transitions)

---

## 🎯 วัตถุประสงค์ของเฟสนี้
สร้างความประทับใจตั้งแต่ด่านแรกของแอป:
1. การสลับแท็บเข้าสู่ระบบ/สมัครสมาชิก (Auth Tab Switch) ด้วยฟิสิกส์เยลลี่ดึ๋งดั๋ง
2. แอนิเมชันปุ่มรีเซ็ตรหัสผ่านพับเป็นซองจดหมายติดปีกบินทะยานออกนอกจอ (Envelope Flight)
3. การเปลี่ยนหน้าจาก Auth สู่หน้าปฏิทินหลักแบบ **Storybook Gateway (ประตูปราสาทเปิดออกแล้วกล้องซูมผ่านธรณีประตูเข้าสู่ห้องปฏิทิน)**

---

## 📋 รายการงานที่ต้องทำ (Tasks Breakdown)

### 1. สลับแท็บสไตล์เยลลี่ยืดหยุ่น (Jelly Tab Switch)
- **ไฟล์เป้าหมาย:** `lib/features/auth/presentation/views/login_view.dart`
- **รายละเอียด:**
  - แอนิเมชันสลับแท็บระหว่าง "เข้าสู่ระบบ" และ "ลงทะเบียน"
  - ใช้ `Cubic(0.34, 1.56, 0.64, 1.0)` (Squash & Stretch Overshoot 1.2x, 350ms)
  - ตอบสนองด้วย `HapticFeedback.lightImpact()`

### 2. ซองจดหมายติดปีกบิน (Reset Password Envelope Flight)
- **ไฟล์เป้าหมาย:** `lib/features/auth/presentation/views/reset_password_view.dart`
- **รายละเอียด:**
  - เมื่อผู้ใช้กดส่งคำขอรีเซ็ตรหัสผ่าน ปุ่มจะหดตัวพับเป็นซองจดหมาย
  - ซองจดหมายกระพือปีกบินทะยานโค้งขึ้นและออกนอกขอบจอ (`Curves.easeInOutBack`, 400ms)
  - สั่นยืนยันความสำเร็จ: `HapticFeedback.mediumImpact()`

### 3. Storybook Gateway Page Transition (ประตูปราสาทเปิดก้าวข้ามสู่ปฏิทิน)
- **ไฟล์เป้าหมาย:** `lib/app/routes.dart`
- **รายละเอียด:**
  - กำหนด Custom Page Transition ระหว่างเส้นทาง `/login` ➔ `/` (Calendar)
  - อนิเมชันการซูมและเฟดผ่านธรณีประตู: บานประตูปราสาทผลักเปิดออก ➔ กล้องซูมผ่านธรณีประตูเข้าสู่ห้องปฏิทินอย่างราบรื่น (`Curves.easeOutCubic`, 600ms)

---

## 🛡️ Acceptance Criteria (เกณฑ์ผ่านงาน)
- [ ] สลับแท็บในหน้า Login มีความดึ๋งดั๋งสไตล์เยลลี่
- [ ] เมื่อกดรีเซ็ตรหัสผ่าน มีซองจดหมายบินส่งนกพิราบนำสาร
- [ ] เมื่อเข้าสู่ระบบสำเร็จ หน้าจอเคลื่อนที่ผ่านประตูปราสาทเข้าสู่ปฏิทินอย่างสวยงาม
- [ ] รันเทสต์ `flutter test` และ `flutter analyze` ผ่านฉลุย 100%
