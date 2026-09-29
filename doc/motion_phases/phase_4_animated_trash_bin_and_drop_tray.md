# 🗑️ Phase 4: Animated Trash Bin & Drop Tray (ถังขยะเปิดฝามีชีวิตพร้อมควันระเบิด)

> **เอกสารอ้างอิงหลักที่ต้องอ่านก่อนเริ่มงาน:**  
> 1. [doc/agent/04-dev.md](file:///c:/MyGame/MasterActivityApp/doc/agent/04-dev.md) — หมวด SVG Assets vs CustomPainter และ Tactile Micro-interactions  
> 2. [doc/MOTION_DESIGN_SYSTEM.md](file:///c:/MyGame/MasterActivityApp/doc/MOTION_DESIGN_SYSTEM.md) — หัวข้อ 8.1 (Focus Drop Tray ถังขยะมีชีวิต)

---

## 🎯 วัตถุประสงค์ของเฟสนี้
ยกระดับถาดทิ้งชิ้นส่วน (`FocusToolboxDropTray`) ให้มีชีวิตชีวา:
1. ฝาถังขยะเปิดอ้า `28 องศา` ต้อนรับเมื่อมีชิ้นส่วนถูกลากเข้ามาใกล้ (Hover State)
2. เมื่อปล่อยชิ้นส่วนลงถัง (Drop to Delete): ชิ้นส่วนหมุนควงหดตัวหายลงก้นถัง, ฝาถังกระแทกปิดลงมาด้วยแรงดีด `bounceOut`, และมีกลุ่มควันสีขาว (Dust Puff) ระเบิดพุ่งกระจายรอบปากถัง 5 ทิศทาง

---

## 📋 รายการงานที่ต้องทำ (Tasks Breakdown)

### 1. สร้าง `AnimatedTrashBinIcon` และ `_DustPuffPainter`
- **ตำแหน่งไฟล์:** `lib/core/widgets/focus_toolbox/animated_trash_bin_icon.dart`
- **รายละเอียด:**
  - สร้าง Custom Widget แยกชิ้นส่วนตัวถังขยะด้านล่างและฝาด้านบน
  - ฝาถังขยะหมุนเปิดตามบานพับซ้ายล่าง (`Alignment.bottomLeft`) ด้วยมุม `lidOpenAngle`
  - สร้าง `_DustPuffPainter` วาดกลุ่มควันฝุ่นสีขาว 5 หย่อมพุ่งกระจายจากปากถังเมื่อฝากระแทกปิด (`Radius 0 -> 24px, Opacity 1.0 -> 0.0`, 220ms)

### 2. อัปเดต `FocusToolboxDropTray`
- **ตำแหน่งไฟล์:** `lib/core/widgets/focus_toolbox/focus_toolbox_drop_tray.dart`
- **รายละเอียด:**
  - เพิ่ม `AnimationController` สำหรับมุมเปิดฝา (`_lidController`) และสำหรับกลุ่มควัน (`_dustController`)
  - **สถานะ Hover In (`isHovered == true`):**
    - ฝาถังเปิดอ้า `-28 องศา` (`-0.48 rad`) ด้วย `Curves.elasticOut` (180ms)
    - สั่น: `HapticFeedback.selectionClick()`
  - **สถานะ Drop to Delete (ปล่อยทิ้งสำเร็จ):**
    - ชิ้นส่วนหดตัววูบหาย (`Scale 0.85 -> 0.0`, 100ms)
    - ฝากระแทกปิดลงที่มุม `0.0 องศา` ด้วย `Curves.bounceOut` (140ms)
    - เล่นอนิเมชันควันพุ่ง (`_dustController.forward(from: 0.0)`)
    - สั่นหนักแน่น: `HapticFeedback.heavyImpact()`
  - **สถานะ Drag Out (ลากออกโดยไม่ทิ้ง):**
    - ฝาถังหมุนพับปิดลงนุ่มนวลด้วย `Curves.easeOutQuad` (160ms) โดยไม่มีควัน

### 3. เขียน Unit/Widget Tests
- **ตำแหน่งไฟล์:** `test/core/animated_trash_bin_test.dart`
- ทดสอบการหมุนของฝาถังขยะและสถานะ `isHovered`

---

## 🛡️ Acceptance Criteria (เกณฑ์ผ่านงาน)
- [ ] เมื่อลากชิ้นส่วนเข้าใกล้ถังขยะ ฝาถังขยะเปิดอ้าทำมุมสวยงาม
- [ ] เมื่อปล่อยทิ้ง ฝากระแทกปิดพร้อมกลุ่มควันกระจายออกจากขอบปากถัง
- [ ] มี Haptic Feedback สั่นหนักแน่นสอดคล้องกับจังหวะกระแทก
- [ ] รันเทสต์ `flutter test` ผ่านทั้งหมด
