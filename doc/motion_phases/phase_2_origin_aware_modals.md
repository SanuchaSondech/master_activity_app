# 🌟 Phase 2: Origin-Aware Morphing Modals Integration (เชื่อมต่อโมดอลจากพิกัดกดจริง)

> **เอกสารอ้างอิงหลักที่ต้องอ่านก่อนเริ่มงาน:**  
> 1. [doc/agent/04-dev.md](file:///c:/MyGame/MasterActivityApp/doc/agent/04-dev.md) — หมวด Callback Delegation Pattern และ Separation of Concerns  
> 2. [doc/MOTION_DESIGN_SYSTEM.md](file:///c:/MyGame/MasterActivityApp/doc/MOTION_DESIGN_SYSTEM.md) — หัวข้อ 4 (ตาราง Dynamic Target Heights) และหัวข้อ 9 (Inventory)

---

## 🎯 วัตถุประสงค์ของเฟสนี้
แทนที่การเปิด Modal แบบเดิม (`showGeneralDialog` หรือ `showModalBottomSheet` ลอยๆ) ด้วย `CozyMorphModalRoute` ที่สร้างใน Phase 1 โดยการจับพิกัด `sourceRect` ผ่าน `(context.findRenderObject() as RenderBox).localToGlobal(Offset.zero)` เพื่อให้โมดอลระเบิดบานออกจากจุดที่แตะ และหดกลับสู่ที่เดิมเมื่อปิด

---

## 📋 รายการงานที่ต้องทำ (Tasks Breakdown)

### 1. `EventDetailCardModal` & `EventDetailDisplay`
- **ไฟล์เป้าหมาย:** 
  - `lib/features/calendar/presentation/widgets/event_detail_card_modal.dart`
  - `lib/core/widgets/event_modal/event_detail_display.dart`
- **รายละเอียด:**
  - เพิ่มพารามิเตอร์ `required Rect sourceRect` ใน `EventDetailCardModal.show(...)`
  - เปิดด้วย `Navigator.of(context).push(CozyMorphModalRoute(...))`
  - กำหนดความสูงไดนามิก:
    - View Mode: `targetHeight: 330.0`
    - Edit Mode: `targetHeight: 490.0`
  - เปลี่ยนปุ่ม **Done** ใน `event_detail_display.dart` ให้ใช้ `CozyDelightButton` พร้อมอนิเมชันดูดข้อความ ➔ ระเบิดดาว ➔ หดกลับการ์ด

### 2. `CreateTodoModal`
- **ไฟล์เป้าหมาย:** `lib/features/calendar/presentation/widgets/create_todo_modal.dart`
- **รายละเอียด:**
  - เพิ่มพารามิเตอร์ `Rect? sourceRect` (หากไม่มีให้คำนวณ fallback เป็นปุ่มขวาล่างหรือกึ่งกลาง)
  - เปิดด้วย `CozyMorphModalRoute(targetHeight: 440.0, sourceRect: ...)`

### 3. `DiaryPostitModal`
- **ไฟล์เป้าหมาย:** `lib/features/calendar/presentation/widgets/diary_postit_modal.dart`
- **รายละเอียด:**
  - เชื่อมต่อ `CozyMorphModalRoute(targetHeight: 380.0, sourceRect: ...)` ออกจากจุดของแผ่นโน้ตบนหน้าจอ

### 4. `EditCalendarModal`
- **ไฟล์เป้าหมาย:** `lib/features/calendar/presentation/widgets/edit_calendar_modal.dart`
- **รายละเอียด:**
  - รับพิกัด `sourceRect` จาก `CalendarShelfSlot` บนหิ้งไม้
  - เปิดด้วย `CozyMorphModalRoute(targetHeight: 460.0, sourceRect: ...)`

### 5. จุดเรียก Modal ใน Presentation Layer
- **ไฟล์เป้าหมาย:** 
  - `lib/features/calendar/presentation/widgets/calendar_details_section.dart`
  - `lib/features/calendar/presentation/widgets/calendar_shelf.dart`
  - `lib/core/widgets/calendar_details/calendar_event_card.dart`
- **รายละเอียด:**
  - จับพิกัด `RenderBox` ของการ์ดที่ถูกแตะแล้วส่งเข้า `sourceRect`

---

## 🛡️ Acceptance Criteria (เกณฑ์ผ่านงาน)
- [ ] โมดอลทุกตัวเปิดพุ่งบานออกจากพิกัดจริงที่แตะ
- [ ] เมื่อกดปิด หรือแตะพื้นหลัง โมดอลหดตัววูบกลับลงสู่ตำแหน่งเดิม ไม่หายไปเฉยๆ
- [ ] ปุ่ม Done ใน Event Detail เล่นอนิเมชันดูดคำระเบิดดาวก่อนปิดโมดอล
- [ ] รันเทสต์ `flutter test` ผ่านทั้งหมด
