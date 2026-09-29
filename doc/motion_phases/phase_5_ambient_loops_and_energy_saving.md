# 🍃 Phase 5: Ambient Loops & Energy-Saving Lifecycle (แอนิเมชันบรรยากาศและระบบประหยัดพลังงาน)

> **เอกสารอ้างอิงหลักที่ต้องอ่านก่อนเริ่มงาน:**  
> 1. [doc/agent/04-dev.md](file:///c:/MyGame/MasterActivityApp/doc/agent/04-dev.md) — หมวด Render Layer Separation และ Test Pragmatism (FLUTTER_TEST detection)  
> 2. [doc/MOTION_DESIGN_SYSTEM.md](file:///c:/MyGame/MasterActivityApp/doc/MOTION_DESIGN_SYSTEM.md) — หัวข้อ 3 (สถาปัตยกรรมประหยัดพลังงาน 3 ระดับ) และหัวข้อ 7 (Main Screen & AppBar)

---

## 🎯 วัตถุประสงค์ของเฟสนี้
1. ทำให้ส่วนบนของแอปพลิเคชัน (`RusticLogAppBar`) อบอุ่นและมีชีวิตชีวา ด้วยแอนิเมชันแบบ Ambient ที่เนิบช้าและสงบ (Cat breathing, Balcony tail sway, Ivy breeze)
2. **ระบบประหยัดพลังงาน 100%**: นำ `AutoPauseAnimationMixin` จาก Phase 1 มาติดตั้ง เพื่อหยุดแอนิเมชันทันทีเมื่อผู้ใช้พับแอป ล็อกหน้าจอ หรือมีหน้าจออื่นเปิดทับ

---

## 📋 รายการงานที่ต้องทำ (Tasks Breakdown)

### 1. ติดตั้ง `AutoPauseAnimationMixin` ใน `RusticLogAppBar`
- **ไฟล์เป้าหมาย:** `lib/features/calendar/presentation/widgets/rustic_log_appbar.dart`
- **รายละเอียด:**
  - เพิ่ม `AutoPauseAnimationMixin` ให้กับ State ของ AppBar
  - ผูก `ambientController` เข้ากับ Lifecycle ของระบบ
  - จัดการตรวจสอบ `Platform.environment.containsKey('FLUTTER_TEST')` เพื่อไม่ให้ repeat ในโหมดรันเทสต์

### 2. แอนิเมชันน้องแมวหายใจและกระดิกหู
- **ไฟล์เป้าหมาย:** `lib/features/calendar/presentation/widgets/rustic_log_appbar.dart`
- **รายละเอียด:**
  - **การหายใจ (Breathing Loop):** ยุบ-พองตัวในแนวดิ่งอย่างนุ่มนวล (`ScaleY: 1.0 -> 1.03`, `3200ms`, `Curves.easeInOutSine`)
  - **การแตะสัมผัส (Tap Interaction):** เมื่อผู้ใช้แตะที่ตัวแมว หูของแมวจะกระดิกเบาๆ (`HapticFeedback.lightImpact()`)

### 3. แอนิเมชันกิ่งเถาไอวี่ไหวตามลม (Ivy Breeze)
- **ไฟล์เป้าหมาย:** `lib/features/calendar/presentation/widgets/rustic_log_appbar.dart`
- **รายละเอียด:**
  - กิ่งเถาวัลย์แกว่งไกวเล็กน้อยตามสายลมเอื่อยๆ (`Rotation -1.5° -> 1.5°`, `4800ms`, `Curves.easeInOutSine`)
  - แยก `RepaintBoundary` ชัดเจน เพื่อไม่ให้กระทบการเรนเดอร์ของ Title หรือ Profile Button

### 4. หางแมวแกว่งไกว (Balcony Cat Tail Sway)
- **ไฟล์เป้าหมาย:** `lib/features/auth/presentation/widgets/painters/castle_roof_painter.dart` (หรือจุดที่มีแมวเกาะระเบียง)
- **รายละเอียด:**
  - ปลายหางแมวแกว่งช้าๆ สลับซ้ายขวา (`4000ms`, `Curves.easeInOut`)

---

## 🛡️ Acceptance Criteria (เกณฑ์ผ่านงาน)
- [ ] เมื่อเปิดแอป แมวหายใจและกิ่งเถาวัลย์ไหวอย่างนุ่มนวล ไม่แย่งสมาธิสายตา
- [ ] เมื่อพับแอปหรือล็อกหน้าจอ Ticker หยุดทำงานทันที ไม่กินแบตเตอรี่เครื่อง
- [ ] รันเทสต์ `flutter test` ผ่าน 100% ไม่เกิดปัญหา Timeout จากการ repeat
