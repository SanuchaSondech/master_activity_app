# 🌟 Phase 1: Modal & Action Delight System (ระบบโมดอลพุ่งบานและปุ่มมีชีวิต)

> **เอกสารอ้างอิงหลักที่ต้องอ่านก่อนเริ่มงาน (MANDATORY READS):**  
> 1. 📘 **[doc/agent/04-dev.md](file:///c:/MyGame/MasterActivityApp/doc/agent/04-dev.md)** — กฎเหล็กเชิงเทคนิค, Clean Architecture, Callback Delegation และ Test Pragmatism  
> 2. 🎬 **[doc/MOTION_DESIGN_SYSTEM.md](file:///c:/MyGame/MasterActivityApp/doc/MOTION_DESIGN_SYSTEM.md)**:  
>    - **หัวข้อ 2: ระบบสีตามธีม** (บรรทัด 19–34) — Dynamic Theme-Aware Motion Tokens  
>    - **หัวข้อ 4: ระบบโมดอลเกิดจากจุดที่กด** (บรรทัด 93–186) — Origin-Aware Morphing Transition & Dynamic Heights  
>    - **หัวข้อ 5: ระบบปุ่มมีชีวิต** (บรรทัด 187–420) — Alive Action Button & Sparkle Particles (`CozyDelightButton`)  
>    - **หัวข้อ 9: ตารางสำรวจไฟล์จริงในระบบ** (บรรทัด 622–641) — Mapping จุดเปิด Modal ในแอป  
> 3. 🌐 **[doc/ai_space_shared.md](file:///c:/MyGame/MasterActivityApp/doc/ai_space_shared.md)** — Shared Memory กลาง

---

## 🎯 วัตถุประสงค์ของเฟสนี้
สร้างระบบการเปิด-ปิดโมดอลระดับพรีเมียม (Origin-Aware Morphing) ที่พุ่งบานออกจากพิกัดจริงที่ผู้ใช้แตะ (`sourceRect`) และหดกลับไปซุกตัวที่ตำแหน่งเดิม พร้อมทั้งเปลี่ยนปุ่มความสำเร็จให้กลายเป็นปุ่มมีชีวิต (`CozyDelightButton`) ที่ข้อความมุดหายเข้าไอคอนและระเบิดประกายดาวก่อนปิดโมดอล

---

## 📋 รายการงานที่ต้องทำ (Tasks Breakdown)

### 1. สร้าง Core Motion Components กลาง
- **โฟลเดอร์:** `lib/core/widgets/motion/`
- **1.1 `CozyMorphModalRoute` (`cozy_morph_modal_route.dart`):**
  - สืบทอดจาก `PageRoute<T>` (Custom Modal Route โปร่งแสง ไม่ทับทั้งจอ)
  - รับ `required Rect sourceRect` (พิกัดปุ่มหรือการ์ดต้นทาง)
  - รับ `double? targetHeight` (ความสูงเป้าหมายแบบไดนามิก รองรับทั้ง 330dp, 440dp, 490dp)
  - แอนิเมชันเปิด: `RectTween` ขยายตัวจาก `sourceRect` สู่กึ่งกลางหน้าจอด้วย `Curves.easeOutBack` (300ms)
  - แอนิเมชันปิด: `RectTween` หดตัววูบกลับลงสู่ `sourceRect` ด้วย `Curves.easeInCubic` (260ms)
  - ห่อหุ้มด้วย `ClipRRect` ขยาย `borderRadius` จาก 12.0 สู่ 22.0
- **1.2 `CozyDelightButton` พร้อม `_SparkleBurstPainter` (`cozy_delight_button.dart`):**
  - Timeline แอนิเมชัน 320ms:
    - [0 - 100ms]: ข้อความสไลด์และจางหายเข้าหาไอคอน (`Curves.easeInBack`)
    - [100 - 200ms]: ไอคอนเด้งโตรับพลังขยายขนาด 1.35x (`Curves.elasticOut`) พร้อม `HapticFeedback.lightImpact()`
    - [200 - 280ms]: ระเบิดดาว 4 แฉก 6 จุด พุ่งกระจายรอบทิศทาง (`_SparkleBurstPainter`) พร้อม `HapticFeedback.mediumImpact()`
  - โทเค็นสี: ดึงจาก `context.colors` (`colors.brassGold` หรือ `colors.accent` สำหรับดาว, `colors.success` สำหรับปุ่ม)
  - ป้องกัน Double-Tap (`_isProcessing`)
- **1.3 Barrel Export (`motion.dart`):** Export เครื่องมือ motion ทั้งหมด

### 2. เชื่อมต่อเข้ากับโมดอลจริงทั้ง 4 ตัวในแอป
- **2.1 `EventDetailCardModal` & `event_detail_display.dart`:**
  - เพิ่มพารามิเตอร์ `required Rect sourceRect` ใน `EventDetailCardModal.show(...)`
  - เปิดด้วย `CozyMorphModalRoute` โดยส่ง `targetHeight: 330.0` (View Mode) และ `490.0` (Edit Mode)
  - เปลี่ยนปุ่ม Done ใน `event_detail_display.dart` ให้ใช้ `CozyDelightButton` (เล่นอนิเมชันจบแล้วจึงปิดโมดอล)
- **2.2 `CreateTodoModal`:**
  - เพิ่มพารามิเตอร์ `Rect? sourceRect` (คำนวณ fallback พิกัดปุ่มบวก)
  - เปิดด้วย `CozyMorphModalRoute(targetHeight: 440.0, sourceRect: ...)`
- **2.3 `DiaryPostitModal`:**
  - เปิดด้วย `CozyMorphModalRoute(targetHeight: 380.0, sourceRect: ...)` ออกจากจุดของแผ่นโน้ต
- **2.4 `EditCalendarModal`:**
  - เปิดด้วย `CozyMorphModalRoute(targetHeight: 460.0, sourceRect: ...)` ออกจากตำแหน่งเล่มปฏิทินบนหิ้ง

### 3. ส่งพิกัด `sourceRect` จากจุดที่แตะ
- **ไฟล์:** 
  - `lib/features/calendar/presentation/widgets/calendar_details_section.dart`
  - `lib/features/calendar/presentation/widgets/calendar_shelf.dart`
  - `lib/core/widgets/calendar_details/calendar_event_card.dart`
- **วิธีดึงพิกัด:**
  ```dart
  final renderBox = context.findRenderObject() as RenderBox?;
  final sourceRect = renderBox != null
      ? (renderBox.localToGlobal(Offset.zero) & renderBox.size)
      : Rect.fromCenter(center: MediaQuery.of(context).size.center(Offset.zero), width: 100, height: 50);
  ```

### 4. Automated Tests
- **ตำแหน่งไฟล์:** `test/core/motion_components_test.dart`
- ทดสอบการเรนเดอร์ `CozyDelightButton`, การคำนวณ `RectTween` ใน `CozyMorphModalRoute` และ `_SparkleBurstPainter`

---

## 🛡️ Acceptance Criteria (เกณฑ์ผ่านงาน)
- [ ] โมดอลทั้ง 4 ตัวพุ่งบานออกจากพิกัดจริงที่แตะ และหดกลับสู่ที่เดิมเมื่อปิด
- [ ] ปุ่ม Done ดูดข้อความเข้าไอคอนและระเบิดดาวทอง 4 แฉกอย่างสวยงาม
- [ ] สีทุกจุดดึงผ่าน `context.colors` เท่านั้น (Zero Hardcoded Colors)
- [ ] ไม่มี Emoji ในไฟล์ Dart (Zero Emojis in Code)
- [ ] รันเทสต์ `flutter test` ผ่าน 100%

---

## 💾 แนะนำข้อความ Git Commit ประจำเฟส
```bash
git commit -m "feat(motion): implement origin-aware modal morphing and delight button"
```
