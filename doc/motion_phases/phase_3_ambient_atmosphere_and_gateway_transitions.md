# 🏰 Phase 3: Ambient Atmosphere & Gateway Transitions (บรรยากาศมีชีวิตและการเปิดประตูปราสาท)

> **เอกสารอ้างอิงหลักที่ต้องอ่านก่อนเริ่มงาน (MANDATORY READS):**  
> 1. 📘 **[doc/agent/04-dev.md](file:///c:/MyGame/MasterActivityApp/doc/agent/04-dev.md)** — หมวด Render Layer Separation, Test Pragmatism (FLUTTER_TEST detection) และ Router Zero-Flicker  
> 2. 🎬 **[doc/MOTION_DESIGN_SYSTEM.md](file:///c:/MyGame/MasterActivityApp/doc/MOTION_DESIGN_SYSTEM.md)**:  
>    - **หัวข้อ 3: สถาปัตยกรรมประหยัดพลังงาน 3 ระดับ** (บรรทัด 35–92) — Auto-Pause Lifecycle & `AutoPauseAnimationMixin`  
>    - **หัวข้อ 6: สเปกหน้าล็อกอิน & รีเซ็ตรหัสผ่าน** (บรรทัด 421–476) — Auth Tab Switch, Mail Fly, Storybook Gate  
>    - **หัวข้อ 7: หน้าปฏิทินหลัก** (บรรทัด 477–489) — Main Calendar Workspace & AppBar (Cat Breathing, Ivy Sway)  
>    - **หัวข้อ 10: ตารางสรุปค่าทางเทคนิคสำหรับ Developer** (บรรทัด 642–662) — Cheat Sheet ค่า Curve/Physics  
> 3. 🌐 **[doc/ai_space_shared.md](file:///c:/MyGame/MasterActivityApp/doc/ai_space_shared.md)** — Shared Memory กลาง

---

## 🎯 วัตถุประสงค์ของเฟสนี้
1. **บรรยากาศที่อบอุ่นและประหยัดพลังงาน**: น้องแมวหายใจและกิ่งเถาไอวี่ไหวตามลมบนคานไม้ AppBar โดยมีระบบ `AutoPauseAnimationMixin` คอยพัก Ticker อัตโนมัติเมื่อพับแอป ไม่เปลืองแบตเตอรี่
2. **ด่านแรกของปราสาท**: สลับแท็บ Login ด้วยฟิสิกส์เยลลี่ดึ๋งดั๋ง, ส่งคำขอรีเซ็ตรหัสผ่านพับเป็นซองจดหมายติดปีกบิน, และการเปลี่ยนหน้าผ่านประตูปราสาทแบบ **Storybook Gateway** ซูมเข้าสู่ห้องปฏิทิน

---

## 📋 รายการงานที่ต้องทำ (Tasks Breakdown)

### 1. ระบบประหยัดพลังงานและ Ambient Loops ใน `RusticLogAppBar`
- **ไฟล์เป้าหมาย:** 
  - `lib/features/calendar/presentation/widgets/rustic_log_appbar.dart` (สร้างใหม่)
  - `lib/features/calendar/presentation/views/calendar_view.dart` (นำไปวางใช้งานแทน AppBar เดิม)
- **1.1 ติดตั้ง `AutoPauseAnimationMixin`:**
  - สร้าง `AutoPauseAnimationMixin` (ใน `lib/core/widgets/motion/auto_pause_animation_mixin.dart` หากยังไม่มี)
  - ผูก `WidgetsBindingObserver` เพื่อสั่ง `ambientController.stop()` เมื่อ `AppLifecycleState != resumed`
  - ตรวจจับ `Platform.environment.containsKey('FLUTTER_TEST')` เพื่อหลีกเลี่ยงการ repeat ในโหมดรันเทสต์
- **1.2 แอนิเมชันน้องแมว:**
  - **การหายใจ (Breathing):** ยุบ-พองตัวในแนวดิ่งอย่างนุ่มนวล (`ScaleY: 1.0 -> 1.03`, `3200ms`, `Curves.easeInOutSine`)
  - **แตะสัมผัส (Tap):** แตะที่ตัวแมวแล้วหูกระดิกเบาๆ พร้อม `HapticFeedback.lightImpact()`
- **1.3 แอนิเมชันกิ่งเถาไอวี่ (Ivy Breeze):**
  - กิ่งเถาวัลย์แกว่งไกวตามสายลมเอื่อยๆ (`Rotation -1.5° -> 1.5°`, `4800ms`, `Curves.easeInOutSine`)
  - ห่อหุ้มด้วย `RepaintBoundary` แยกเลเยอร์ชัดเจน

### 2. แอนิเมชันหางแมวแกว่งไกว (Balcony Cat Tail)
- **ไฟล์เป้าหมาย:** 
  - `lib/features/auth/presentation/widgets/castle_cat_mascot.dart`
  - `lib/features/auth/presentation/widgets/painters/cat_mascot_painter.dart`
- **รายละเอียด:** ปลายหางแมวบนระเบียงแกว่งช้าๆ สลับซ้ายขวา (`4000ms`, `Curves.easeInOut`)

### 3. สลับแท็บสไตล์เยลลี่ (Jelly Tab Switch)
- **ไฟล์เป้าหมาย:** `lib/features/auth/presentation/views/login_view.dart`
- **รายละเอียด:**
  - แอนิเมชันสลับแท็บ "เข้าสู่ระบบ" และ "ลงทะเบียน"
  - ฟิสิกส์ Squash & Stretch ยืดหยุ่น: `Cubic(0.34, 1.56, 0.64, 1.0)` (Overshoot 1.2x, 350ms)
  - สั่นตอบสนอง: `HapticFeedback.lightImpact()`

### 4. ซองจดหมายติดปีกบิน (Reset Password Envelope Flight)
- **ไฟล์เป้าหมาย:** `lib/features/auth/presentation/views/reset_password_view.dart`
- **รายละเอียด:**
  - เมื่อกดส่งคำขอรีเซ็ตรหัสผ่าน ปุ่มพับร่างเป็นซองจดหมาย
  - ซองจดหมายกระพือปีกบินทะยานโค้งขึ้นและออกนอกขอบจอ (`Curves.easeInOutBack`, 400ms)
  - สั่นยืนยันความสำเร็จ: `HapticFeedback.mediumImpact()`

### 5. Storybook Gateway Page Transition (ประตูปราสาทเปิดสู่ห้องปฏิทิน)
- **ไฟล์เป้าหมาย:** `lib/app/routes.dart`
- **รายละเอียด:**
  - สร้าง `CustomTransitionPage` สำหรับเส้นทางจาก `/login` เข้าสู่ `/calendar`
  - อนิเมชัน 600ms (`Curves.easeOutCubic`): บานประตูปราสาทผลักเปิดออก พร้อมกล้องซูมและเฟดผ่านธรณีประตูก้าวเข้าสู่ห้องปฏิทินอย่างราบรื่น

---

## 🛡️ Acceptance Criteria (เกณฑ์ผ่านงาน)
- [ ] แมวหายใจและเถาวัลย์ไหวอย่างเป็นธรรมชาติ ไม่กระตุก และหยุดทำงานทันทีเมื่อพับแอป
- [ ] สลับแท็บในหน้า Login มีความดึ๋งดั๋งแบบเยลลี่
- [ ] ส่งคำขอรีเซ็ตรหัสผ่านแล้วมีแอนิเมชันปุ่มพับเป็นซองจดหมายติดปีกบินทะยานออกนอกจอ
- [ ] เมื่อ Login สำเร็จ มีอนิเมชันก้าวข้ามประตูปราสาทเข้าสู่ปฏิทินอย่างนุ่มนวล
- [ ] รันเทสต์ `flutter test` และ `flutter analyze` ผ่าน 100%

---

## 💾 แนะนำข้อความ Git Commit ประจำเฟส
```bash
git commit -m "feat(motion): implement ambient atmosphere loops and gateway transitions"
```
