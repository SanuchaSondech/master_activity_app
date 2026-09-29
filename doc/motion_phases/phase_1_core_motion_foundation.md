# 🧱 Phase 1: Core Motion Foundation (สถาปัตยกรรมรากฐานและคอมโพเนนต์กลาง)

> **เอกสารอ้างอิงหลักที่ต้องอ่านก่อนเริ่มงาน:**  
> 1. [doc/agent/04-dev.md](file:///c:/MyGame/MasterActivityApp/doc/agent/04-dev.md) — หมวด Tech Stack, Clean Architecture และ Test Pragmatism  
> 2. [doc/MOTION_DESIGN_SYSTEM.md](file:///c:/MyGame/MasterActivityApp/doc/MOTION_DESIGN_SYSTEM.md) — หัวข้อ 2 (Tokens), หัวข้อ 3 (Auto-Pause), หัวข้อ 4 (Origin Morph), และหัวข้อ 5 (Delight Button)

---

## 🎯 วัตถุประสงค์ของเฟสนี้
สร้างเครื่องมือกลาง (Core Motion Utilities) ไว้ที่ `lib/core/widgets/motion/` เพื่อเป็นบล็อกตัวต่อมาตรฐานให้ทุกหน้าจอนำไปใช้งาน โดยยังไม่แตะต้อง Business Logic ภายนอก

---

## 📋 รายการงานที่ต้องทำ (Tasks Breakdown)

### 1. สร้าง `AutoPauseAnimationMixin`
- **ตำแหน่งไฟล์:** `lib/core/widgets/motion/auto_pause_animation_mixin.dart`
- **รายละเอียด:**
  - เป็น `mixin` บน `State<T>` และ `WidgetsBindingObserver`
  - ตรวจจับ `AppLifecycleState != resumed` ➔ สั่ง `ambientController.stop()` พักการทำงาน
  - รองรับการตรวจจับ Visibility (เมื่อเลื่อนพ้นจอหรือถูกหน้าอื่นบัง)
  - ป้องกันการ repeat ขณะอยู่ในโหมดรันเทสต์ (`Platform.environment.containsKey('FLUTTER_TEST')`)

### 2. สร้าง `CozyMorphModalRoute`
- **ตำแหน่งไฟล์:** `lib/core/widgets/motion/cozy_morph_modal_route.dart`
- **รายละเอียด:**
  - สืบทอดจาก `PageRoute<T>` (Custom Modal Route)
  - รับ `required Rect sourceRect` (พิกัดปุ่มหรือการ์ดต้นทาง)
  - รับ `double? targetHeight` (ความสูงเป้าหมายแบบไดนามิก รองรับทั้ง 330dp, 440dp, 490dp)
  - แอนิเมชันเปิด: `RectTween` ขยายตัวจาก `sourceRect` สู่กึ่งกลางหน้าจอด้วย `Curves.easeOutBack` (300ms)
  - แอนิเมชันปิด: `RectTween` หดตัววูบกลับลงสู่ `sourceRect` ด้วย `Curves.easeInCubic` (260ms)
  - ห่อหุ้มด้วย `ClipRRect` ปรับ `borderRadius` จาก 12.0 สู่ 22.0

### 3. สร้าง `CozyDelightButton` พร้อม `_SparkleBurstPainter`
- **ตำแหน่งไฟล์:** `lib/core/widgets/motion/cozy_delight_button.dart`
- **รายละเอียด:**
  - สร้าง Custom Button สไตล์ Cozy Delight
  - Timeline แอนิเมชัน 320ms:
    - [0 - 100ms]: ข้อความสไลด์และจางหายเข้าหาไอคอน (`Curves.easeInBack`)
    - [100 - 200ms]: ไอคอนเด้งโตรับพลังขยายขนาด 1.35x (`Curves.elasticOut`) พร้อม Haptic
    - [200 - 280ms]: ระเบิดดาว 4 แฉก 6 จุด พุ่งกระจายรอบทิศทาง (`_SparkleBurstPainter`)
  - ใช้สีจาก `context.colors` (`colors.brassGold` หรือ `colors.accent` สำหรับดาว, `colors.success` สำหรับพื้นหลัง)
  - ป้องกัน Double-Tap ขณะกำลังรันแอนิเมชัน

### 4. สร้าง Barrel File Export
- **ตำแหน่งไฟล์:** `lib/core/widgets/motion/motion.dart`
- Export ทั้งสามคอมโพเนนต์ให้พร้อมใช้งานทั่วทั้งแอป

### 5. สร้าง Unit/Widget Tests
- **ตำแหน่งไฟล์:** `test/core/motion_components_test.dart`
- ตรวจสอบการสร้าง `CozyDelightButton`, `CozyMorphModalRoute` และการทำงานของ `_SparkleBurstPainter`

---

## 🛡️ Acceptance Criteria (เกณฑ์ผ่านงาน)
- [ ] โค้ดคอมไพล์ผ่าน ไม่มี Warning
- [ ] สีทุกจุดดึงจาก `context.colors` ห้าม Hardcode สีเด็ดขาด
- [ ] ห้ามมี Emoji ในไฟล์โค้ด Dart
- [ ] ทดสอบด้วย `flutter test test/core/motion_components_test.dart` ผ่าน 100%
