# 🎨 Phase 3: Focus Canvas Physics & Z-Index Architecture (ระบบฟิสิกส์และกฎเลเยอร์บนผืนผ้าใบ)

> **เอกสารอ้างอิงหลักที่ต้องอ่านก่อนเริ่มงาน:**  
> 1. [doc/agent/04-dev.md](file:///c:/MyGame/MasterActivityApp/doc/agent/04-dev.md) — หมวด Render Layer Separation และ Zero Emojis in Code  
> 2. [doc/MOTION_DESIGN_SYSTEM.md](file:///c:/MyGame/MasterActivityApp/doc/MOTION_DESIGN_SYSTEM.md) — หัวข้อ 8.2 (กฎเหล็ก Z-Index และการหยิบวางชิ้นส่วน)

---

## 🎯 วัตถุประสงค์ของเฟสนี้
1. **แก้ไข Critical Bug ของ Z-Index**: ปัจจุบันการแตะ (Tap) หรือพิมพ์ข้อความในแผ่นโน้ตทำให้แผ่นโน้ตกระโดดขึ้นมาทับหมุดปักหรือสติกเกอร์ ซึ่งผิดหลัก ต้องล็อกไม่ให้เปลี่ยน Z-Index ตอนแตะ
2. **ใส่ฟิสิกส์ยกชิ้นส่วนลอย (Tactile Lift-to-Drag)**: เมื่อกดค้างลากชิ้นส่วน ชิ้นส่วนจะขยาย 1.08x, เอียง 3.5°, เงายกสูงขึ้น และถูกดึงมาอยู่บนสุด (Z-Index Top)
3. **ฟิสิกส์การปักหมุดและแปะสติกเกอร์ (Drop & Stick Physics)**: แรงกระดอน Squash & Stretch พร้อมระลอกคลื่นกระแทก (Pin Impact Rings)

---

## 📋 รายการงานที่ต้องทำ (Tasks Breakdown)

### 1. ล็อก Z-Index ห้ามเปลี่ยนตอนแตะเลือก/พิมพ์ (Critical Fix)
- **ไฟล์เป้าหมาย:** `lib/core/widgets/master_calendar/focus_canvas/calendar_diary_focus_view.dart`
- **รายละเอียด:**
  - ตรวจสอบฟังก์ชัน `_handleElementTap()` และการโฟกัส TextField
  - **ห้ามเรียก `_bringToFront()` ใน `_handleElementTap()` หรือเมื่อ Text Controller เริ่มโฟกัสโดยเด็ดขาด!**
  - อนุญาตให้เรียก `_bringToFront()` ได้เฉพาะเมื่อผู้ใช้เข้าสู่สถานะ **Long-Press to Drag** (`_handleDragStart()`) เท่านั้น!

### 2. ฟิสิกส์ยกชิ้นส่วนลอย (Long-Press Lift to Drag)
- **ไฟล์เป้าหมาย:** `lib/core/widgets/master_calendar/focus_canvas/focus_canvas_element_item.dart`
- **รายละเอียด:**
  - ขณะถูกยก (`isDragging == true`):
    - ปรับ Scale ขึ้นเป็น `1.08`
    - หมุนเอียงตัวเล็กน้อย `3.5 องศา` (`0.061 rad`)
    - ขยายเงาตกกระทบ: `blurRadius: 4 -> 16`, `offset: (0, 3) -> (0, 12)`
    - สั่นตอบสนอง: `HapticFeedback.lightImpact()`

### 3. ฟิสิกส์เมื่อวางแปะ (Drop & Stick Physics)
- **ไฟล์เป้าหมาย:** `lib/core/widgets/master_calendar/focus_canvas/focus_canvas_element_item.dart`
- **รายละเอียด:**
  - เมื่อวางลง: เล่นอนิเมชันคืนรูปด้วย `Curves.elasticOut` (Squash & Stretch: 1.08 ➔ 0.94 ➔ 1.0)
  - สำหรับหมุดปัก (`FocusElementType.pin`): วาด CustomPainter ระลอกคลื่นกระแทก 2 วง (Impact Rings) จางขยายออกจากจุดปัก (200ms)

### 4. สติกเกอร์ม้วนพับมุม (Corner Peel Animation)
- **ไฟล์เป้าหมาย:** `lib/core/widgets/focus_toolbox/focus_toolbox_palette.dart`
- **รายละเอียด:**
  - เมื่อเริ่มแตะลากสติกเกอร์ออกจากถาดพาเล็ต มุมขวาล่างของสติกเกอร์จะม้วนพับขึ้นเล็กน้อย (Peel Effect)

---

## 🛡️ Acceptance Criteria (เกณฑ์ผ่านงาน)
- [ ] แตะหรือพิมพ์ในโน้ตแล้ว โน้ต **ไม่กระโดดขึ้นมาทับ** หมุดหรือสติกเกอร์ที่ปักอยู่ด้านบน
- [ ] เมื่อกดค้างลาก ชิ้นส่วนลอยตัวขึ้นมาอยู่เลเยอร์บนสุด มีเงาลอยสูง และเอียง 3.5 องศา
- [ ] เมื่อปล่อยวาง มีฟิสิกส์ดีดตัวนุ่มนวล
- [ ] รันเทสต์ `flutter test` ผ่านทั้งหมด
