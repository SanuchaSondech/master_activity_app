# 🧩 Phase 2: God Class Deconstruction & Pure UI Composition

> **เป้าหมาย:** สลายไฟล์ขนาดมหึมา (God Classes > 500 บรรทัด) ออกเป็นชิ้นส่วนย่อย (Atomic/Molecule Widgets) ตามหลัก Single Responsibility และ Composition เพื่อให้อ่านง่าย ทดสอบง่าย และไม่พังข้ามส่วน  
> **ผู้รับผิดชอบดำเนินการ:** Developer Agent (3.8 Low / Flash)  
> **เกณฑ์ผ่านขั้นต่ำ (Quality Gate):** `flutter analyze` 0 issues และ `flutter test` ผ่าน 100% โดยที่หน้าตาและการตอบสนองของ UI ต้องเหมือนเดิม 100%

---

## 📚 เอกสารอ้างอิงที่ต้องเปิดคู่กันขณะทำ
- [doc/refactoring_plan.md](file:///c:/MyGame/MasterActivityApp/doc/refactoring_plan.md) (หัวข้อ 2.1)
- [lib/features/calendar/ARCHITECTURE_GUIDELINES.md](file:///c:/MyGame/MasterActivityApp/lib/features/calendar/ARCHITECTURE_GUIDELINES.md) (หมวด 1 และ 3: 4 Quadrants Matrix Layout)
- [doc/agent/04-dev.md](file:///c:/MyGame/MasterActivityApp/doc/agent/04-dev.md) (Render Layer Separation, Test Pragmatism)

---

## 🛡️ กฎเหล็กประจำ Phase 2
1. **ห้ามเปลี่ยน UI/UX**: ดีไซน์เดิม, ระยะ padding, สี, animation curves, haptic feedback ต้องคงไว้ครบถ้วน
2. **ห้ามเกิด Regression ใน Test**: ไฟล์ `login_view_test.dart`, `rustic_log_appbar_test.dart`, `widget_test.dart` ต้องผ่านเสมอ
3. **แตกไฟล์ทีละตัว**: ทำ Task 2.1 ให้ผ่านและ verify ก่อน แล้วค่อยไป 2.2, 2.3, 2.4

---

## 📋 ลำดับงานย่อย (Task Breakdown)

### 📌 Task 2.1: แยกชิ้นส่วน `EventDetailCardContent` (~780 บรรทัด)

- **ไฟล์เดิม:** [lib/core/widgets/event_modal/event_detail_card_content.dart](file:///c:/MyGame/MasterActivityApp/lib/core/widgets/event_modal/event_detail_card_content.dart)
- **ปัญหา:** รวมทั้ง View Mode, Edit Mode, Category/Book Picker, Delete Confirmation, Validation Logic ไว้ในไฟล์เดียว

- [ ] **2.1.1 สกัด `EventDetailDisplay` (View Mode Component)**
  - **ไฟล์ใหม่:** [lib/core/widgets/event_modal/event_detail_display.dart](file:///c:/MyGame/MasterActivityApp/lib/core/widgets/event_modal/event_detail_display.dart)
  - ย้าย UI การแสดงผลข้อมูลกิจกรรมในโหมดอ่าน (View Mode) ออกมาเป็น Stateless/Stateful Widget แยก
  - รับข้อมูลผ่าน `final CalendarEvent event;`
  - มี Callback สำหรับปุ่ม Action: `onEditPressed`, `onDeletePressed`, `onToggleComplete`, `onClose`
  - คง Card Header, Category Badge, Time Badge, Description Box, Checkbox Action เดิมไว้ครบ

- [ ] **2.1.2 สกัด `EventEditForm` (Edit Mode Component)**
  - **ไฟล์ใหม่:** [lib/core/widgets/event_modal/event_edit_form.dart](file:///c:/MyGame/MasterActivityApp/lib/core/widgets/event_modal/event_edit_form.dart)
  - ย้าย UI และ Form Controllers สำหรับการแก้ไขกิจกรรมออกมา
  - รับ `event`, `availableCalendars`, `onSave(CalendarEvent updated)`, `onCancel`
  - รวบรวมการจัดการ `CozyColorPalettePicker`, `CozyIconPicker`, `CozyTagSelector`, `CozyDateTimeBar`
  - ใช้ `CozyShakeWidget` สำหรับแจ้งเตือนเมื่อ title ว่าง

- [ ] **2.1.3 ปรับปรุง `EventDetailCardContent` เป็น Shell Orchestrator**
  - ลดขนาดไฟล์เหลือประมาณ ~100 บรรทัด
  - ทำหน้าที่แค่สลับแสดงผลระหว่าง `EventDetailDisplay` และ `EventEditForm` ตามสถานะ `_isEditing`

---

### 📌 Task 2.2: สลายชิ้นส่วน `CoreMasterCalendar` (~636 บรรทัด)

- **ไฟล์เดิม:** [lib/core/widgets/master_calendar/core_master_calendar.dart](file:///c:/MyGame/MasterActivityApp/lib/core/widgets/master_calendar/core_master_calendar.dart)
- **ปัญหา:** รวม Matrix Grid, 4 Quadrants Cell Rendering, Topmost Selection Frame, และ Circular Reveal Animation ไว้ในไฟล์เดียว

- [ ] **2.2.1 สกัด `DayCellWidget` (Matrix Day Cell 2x2 Quadrants)**
  - **ไฟล์ใหม่:** [lib/core/widgets/master_calendar/day_cell_widget.dart](file:///c:/MyGame/MasterActivityApp/lib/core/widgets/master_calendar/day_cell_widget.dart)
  - ย้ายโค้ดฟังก์ชัน `_buildDayCell` และ Quadrant Placement (Slot 1-4) มาไว้ใน Widget นี้
  - รับพารามิเตอร์: `cell`, `isToday`, `isSelected`, `isSunday`, `holiday`, `events`, `onTap`, `onLongPress`
  - ตรวจสอบว่าคง Layer 1 (Icons) และ Layer 2 (Flat Date Badge กลางช่อง) ตรงตาม [ARCHITECTURE_GUIDELINES.md](file:///c:/MyGame/MasterActivityApp/lib/features/calendar/ARCHITECTURE_GUIDELINES.md)

- [ ] **2.2.2 สกัด `SelectionFrameOverlay` (Topmost Displacement Animation Frame)**
  - **ไฟล์ใหม่:** [lib/core/widgets/master_calendar/selection_frame_overlay.dart](file:///c:/MyGame/MasterActivityApp/lib/core/widgets/master_calendar/selection_frame_overlay.dart)
  - ย้าย `AnimatedPositioned` ที่ครอบกรอบสี่เหลี่ยมสีส้ม Terracotta ออกมาเป็น Reusable Overlay Widget
  - คำนวณ Displacement Animation ด้วย `Curves.easeOutCubic`

- [ ] **2.2.3 สกัด `CircularRevealTransition` สำหรับ Focus Mode**
  - **ไฟล์ใหม่:** [lib/core/widgets/master_calendar/circular_reveal_transition.dart](file:///c:/MyGame/MasterActivityApp/lib/core/widgets/master_calendar/circular_reveal_transition.dart)
  - ย้าย `_CircularRevealClipper` และ `AnimatedBuilder` ที่ทำเอฟเฟกต์วงกลมขยาย (Focus Diary) ออกมา

- [ ] **2.2.4 ประกอบคืน `CoreMasterCalendar`**
  - นำ `DayCellWidget`, `SelectionFrameOverlay`, `CircularRevealTransition` มาประกอบกลับ
  - ตรวจสอบให้แน่ใจว่า Callback และ State ทั้งหมดยังทำงานต่อเนื่องไร้รอยต่อ

---

### 📌 Task 2.3: สลายชิ้นส่วนและแยก Logic ใน `LoginView` (~650 บรรทัด) สู่ `AuthNotifier`

- **ไฟล์เดิม:** [lib/features/auth/presentation/views/login_view.dart](file:///c:/MyGame/MasterActivityApp/lib/features/auth/presentation/views/login_view.dart)
- **ปัญหา (refactoring_plan ข้อ 2.1 และ 3.8):** มีการสร้าง `AuthRepositoryImpl` ในตัวตรงๆ ปนกันระหว่าง Castle Visual Presentation, Controller State, Validation, และ Supabase Async Execution

- [ ] **2.3.1 แยก Castle Decorative Elements ออกจาก Form Logic**
  - **ไฟล์ใหม่:** [lib/features/auth/presentation/widgets/castle_auth_layout.dart](file:///c:/MyGame/MasterActivityApp/lib/features/auth/presentation/widgets/castle_auth_layout.dart)
  - สกัดส่วนวาดฉากปราสาท หอคอย เมฆ หรือ Mascot ออกมาเป็นเลเยอร์ฉากหลังที่สะอาดตา
  - ห่อหุ้มด้วย `RepaintBoundary` เพื่อ Zero Repaint ตามแนวทาง Render Layer Separation

- [ ] **2.3.2 สร้าง `authRepositoryProvider` และ `AuthNotifier` (Riverpod AsyncNotifier)**
  - **ไฟล์ใหม่:** [lib/features/auth/presentation/providers/auth_notifier_provider.dart](file:///c:/MyGame/MasterActivityApp/lib/features/auth/presentation/providers/auth_notifier_provider.dart)
  - **สิ่งที่ต้องทำ:**
    1. สร้าง `authRemoteDataSourceProvider` และ `authRepositoryProvider`:
       ```dart
       /// 🌐 Provider สำหรับ Data Source ของ Auth (สร้างขึ้นใหม่หรือไว้ใน di/providers)
       final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
         final client = ref.watch(supabaseClientProvider);
         return AuthRemoteDataSourceImpl(supabase: client);
       });

       final authRepositoryProvider = Provider<AuthRepository>((ref) {
         final remoteDs = ref.watch(authRemoteDataSourceProvider);
         return AuthRepositoryImpl(remoteDs);
       });
       ```
    2. สร้าง `AuthNotifier extends AsyncNotifier<void>` จัดการ:
       - `signInWithEmail(email, password)`
       - `signUpWithEmail(email, password)`
       - `signInWithGoogle()`
       - `signOut()`
       - `resetPassword(email)`
    3. ประกาศ `authNotifierProvider = AsyncNotifierProvider<AuthNotifier, void>(AuthNotifier.new);`

- [ ] **2.3.3 ปรับปรุง `LoginView` ให้เหลือเฉพาะ Presentation Shell**
  - แปลง `LoginView` ให้เรียก `ref.read(authNotifierProvider.notifier).signInWithEmail(...)`
  - ติดตามสถานะ Loading ด้วย `ref.watch(authNotifierProvider).isLoading` แทนการจัดการ boolean `_isLoading` เองแบบ manual
  - ตรวจสอบว่า [test/login_view_test.dart](file:///c:/MyGame/MasterActivityApp/test/login_view_test.dart) ยังคง Render ผ่าน 100%

---

### 📌 Task 2.4: สกัด Shared Form Components ระหว่าง Event Modal & Create Todo

- [ ] **2.4.1 สกัด `CalendarBookSelector`**
  - **ไฟล์ใหม่:** [lib/core/widgets/event_modal/calendar_book_selector.dart](file:///c:/MyGame/MasterActivityApp/lib/core/widgets/event_modal/calendar_book_selector.dart)
  - นำตัวเลือกเล่มปฏิทินที่ซ้ำกันระหว่าง `event_detail_card_content.dart` และ `create_todo_form.dart` มารวมเป็นชิ้นเดียว
  - ให้ทั้งสองฟอร์มเรียกใช้ร่วมกัน (DRY Principle)

---

### 📌 Task 2.5: การตรวจสอบความถูกต้อง (Verification & Checkpoint)

- [ ] **2.5.1 รัน Static Analysis**
  ```powershell
  flutter analyze
  ```
  *ต้องได้: `No issues found!`*

- [ ] **2.5.2 รัน Widget Tests เฉพาะทาง**
  ```powershell
  flutter test test/login_view_test.dart test/cozy_date_time_bar_test.dart test/calendar_profile_test.dart
  ```

- [ ] **2.5.3 รันชุดการทดสอบทั้งหมด**
  ```powershell
  flutter test
  ```
  *ต้องผ่าน 32/32 tests (100%)*

- [ ] **2.5.4 อัปเดต Checkbox ใน `doc/refactoring_plan.md`**
  - ติ๊กถูกหัวข้อ 2.1 (God Class)

- [ ] **2.5.5 Git Commit**
  ```bash
  git add .
  git commit -m "refactor(presentation): deconstruct god classes into focused composable widgets (phase 2)"
  ```

---

## 🎯 Acceptance Criteria สำหรับส่งมอบ Phase 2
1. ไม่มีไฟล์ Dart ใดใน `lib/` มีขนาดเกิน 500 บรรทัด
2. `EventDetailCardContent` และ `CoreMasterCalendar` มีบทบาทเป็น Orchestrator ที่สั้นกระชับ
3. Micro-interactions (Bounce, Squish, Displacement, Haptics) ทำงานได้นุ่มนวลเหมือนเดิม
4. ทุกเทสต์ผ่าน 100%
