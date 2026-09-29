# 🎨 Phase 2: Focus Canvas & Toolbox Tactile Motion (ผืนผ้าใบและถังขยะมีชีวิต)

> **เอกสารอ้างอิงหลักที่ต้องอ่านก่อนเริ่มงาน (MANDATORY READS):**  
> 1. 📘 **[doc/agent/04-dev.md](file:///c:/MyGame/MasterActivityApp/doc/agent/04-dev.md)** — หมวด SVG Assets vs CustomPainter, Render Layer Separation และ Tactile Micro-interactions  
> 2. 🎬 **[doc/MOTION_DESIGN_SYSTEM.md](file:///c:/MyGame/MasterActivityApp/doc/MOTION_DESIGN_SYSTEM.md)**:  
>    - **หัวข้อ 8: ระบบลากทิ้งถังขยะ & ผืนผ้าใบ Focus Canvas** (บรรทัด 490–621)  
>      - **ข้อย่อย 8.1 วงจรแอนิเมชันถังขยะ** (บรรทัด 494–601) — Animated Trash Bin Lid & Dust Puff  
>      - **ข้อย่อย 8.2 กฎเหล็ก Z-Index และการหยิบวางชิ้นส่วน** (บรรทัด 602–621) — Z-Index Fix, Lift to Drag & Pin Ripple  
>    - **หัวข้อ 9: ตารางสำรวจไฟล์จริงในระบบ** (บรรทัด 622–641) — Mapping Focus Canvas & Drop Tray  
>    - **หัวข้อ 10: ตารางสรุปค่าทางเทคนิคสำหรับ Developer** (บรรทัด 642–662) — Cheat Sheet ค่า Curve/Physics  
> 3. 🌐 **[doc/ai_space_shared.md](file:///c:/MyGame/MasterActivityApp/doc/ai_space_shared.md)** — Shared Memory กลาง

---

## 🎯 วัตถุประสงค์ของเฟสนี้
1. **แก้ปัญหา Z-Index**: ป้องกันไม่ให้แผ่นโน้ตกระโดดขึ้นมาทับหมุดปักหรือสติกเกอร์เมื่อผู้ใช้แตะพิมพ์
2. **มอบสัมผัสเสมือนหยิบกระดาษจริง**: กดค้างยกชิ้นส่วนลอย (Lift 1.08x, Tilt 3.5°, เงายกสูง) และปล่อยวางด้วยแรงดีดกระดอน (Squash & Stretch) พร้อมวงคลื่นกระแทกจุดปักหมุด
3. **ถังขยะทิ้งชิ้นส่วนมีชีวิต (`FocusToolboxDropTray`)**: ฝาเปิดอ้า 28 องศาเมื่อลากชิ้นส่วนเข้าใกล้ และกระแทกปิดพร้อมกลุ่มควันฝุ่นระเบิด (Dust Puff Burst) เมื่อปล่อยทิ้งสำเร็จ

---

## 📋 รายการงานที่ต้องทำ (Tasks Breakdown)

### 1. ล็อก Z-Index ห้ามเปลี่ยนตอนแตะเลือก/พิมพ์ (Critical Fix)
- **ไฟล์เป้าหมาย:** `lib/core/widgets/master_calendar/calendar_diary_focus_view.dart`
- **รายละเอียด:**
  - ตรวจสอบการจัดการ `onTap` ของ `FocusCanvasElementItem` (บริเวณบรรทัด 390) และการโฟกัสคีย์บอร์ด
  - **ห้ามเรียก `_bringToFront()` ใน `onTap` หรือตอนเปิดคีย์บอร์ดพิมพ์โดยเด็ดขาด!** ลำดับใน Stack ต้องนิ่งคงเดิม
  - อนุญาตให้เรียก `_bringToFront()` ได้เฉพาะตอน **Long-Press to Drag** (`_handleDragStart()`) เท่านั้น!

### 2. ฟิสิกส์ยกชิ้นส่วนลอย (Long-Press Lift to Drag)
- **ไฟล์เป้าหมาย:** `lib/core/widgets/master_calendar/focus_canvas/focus_canvas_element_item.dart`
- **รายละเอียด:**
  - ขณะถูกยก (`isDragging == true`):
    - Scale ขยายเป็น `1.08`
    - เอียงตัวเล็กน้อย `3.5 องศา` (`0.061 rad`) เสมือนใช้นิ้วมือหนีบแผ่นกระดาษขึ้นมา
    - เงาตกกระทบขยายลอยสูง: `blurRadius: 4 -> 16`, `offset: (0, 3) -> (0, 12)`
    - สั่นเตือน: `HapticFeedback.lightImpact()`

### 3. ฟิสิกส์เมื่อวางแปะ (Drop & Stick Physics)
- **ไฟล์เป้าหมาย:** `lib/core/widgets/master_calendar/focus_canvas/focus_canvas_element_item.dart`
- **รายละเอียด:**
  - คืนรูปด้วยแรงดีด Squash & Stretch (`1.08 -> 0.94 -> 1.0`, 180ms, `Curves.elasticOut`)
  - สำหรับหมุดปัก (`FocusElementType.pin`): มี CustomPainter ระลอกคลื่นกระแทก 2 วง (Impact Rings) จางขยายออกจากจุดปัก (200ms)

### 4. ถังขยะเปิดฝามีชีวิตพร้อมควันระเบิด (`AnimatedTrashBinIcon`)
- **ไฟล์เป้าหมาย:** 
  - `lib/core/widgets/focus_toolbox/animated_trash_bin_icon.dart` (สร้างใหม่)
  - `lib/core/widgets/focus_toolbox/focus_toolbox_drop_tray.dart`
- **รายละเอียด:**
  - ฝาถังขยะหมุนเปิดตามบานพับซ้ายล่าง (`Alignment.bottomLeft`)
  - **สถานะ Hover In (`isHovered == true`):**
    - ฝาเปิดอ้า `-28 องศา` (`-0.48 rad`) ด้วย `Curves.elasticOut` (180ms)
    - ชิ้นส่วนที่ถูกลากย่อตัวลงเหลือ 0.85 และเอียง 12 องศา เสมือนถูกลมดูด
    - สั่น: `HapticFeedback.selectionClick()`
  - **สถานะ Drop to Delete (ปล่อยทิ้ง):**
    - ชิ้นส่วนหมุนควงหดตัววูบหายลงก้นถัง (`Scale 0.85 -> 0.0`, 100ms)
    - ฝากระแทกปิดลงที่มุม `0.0 องศา` ด้วย `Curves.bounceOut` (140ms)
    - สร้าง `_DustPuffPainter` วาดกลุ่มควันฝุ่นสีขาว 5 ทิศทางพุ่งออกจากปากถัง (`Radius 0 -> 24px, Opacity 1.0 -> 0.0`, 220ms)
    - สั่นสะเทือนหนักแน่น: `HapticFeedback.heavyImpact()`
  - **สถานะ Drag Out (ลากออกโดยไม่ทิ้ง):**
    - ฝาถังพับปิดลงนุ่มนวลด้วย `Curves.easeOutQuad` (160ms) ไร้ควัน

### 5. สติกเกอร์ม้วนพับมุม (Corner Peel)
- **ไฟล์เป้าหมาย:** `lib/core/widgets/focus_toolbox/focus_toolbox_palette.dart`
- **รายละเอียด:** เมื่อเริ่มแตะลากสติกเกอร์ออกจากถาด มุมขวาล่างของสติกเกอร์จะม้วนพับขึ้น (120ms)

---

## 🛡️ Acceptance Criteria (เกณฑ์ผ่านงาน)
- [ ] แตะหรือพิมพ์ข้อความในโน้ตแล้ว โน้ต **ไม่ลอยขึ้นมาทับ** หมุดหรือสติกเกอร์ที่ปักอยู่
- [ ] เมื่อกดค้างลาก ชิ้นส่วนลอยตัวขึ้นมาบนสุด เอียง 3.5 องศา และเงายกสูง
- [ ] เมื่อลากชิ้นส่วนเข้าใกล้ถังขยะ ฝาถังขยะเปิดอ้าทำมุมต้อนรับ
- [ ] เมื่อปล่อยทิ้ง ฝากระแทกปิดพร้อมกลุ่มควันฝุ่นพุ่งกระจาย และมีแรงสั่น Heavy Impact
- [ ] รันเทสต์ `flutter test` ผ่านทั้งหมด

---

## 💾 แนะนำข้อความ Git Commit ประจำเฟส
```bash
git commit -m "feat(motion): implement focus canvas tactile physics and animated trash bin"
```
