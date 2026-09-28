# 🏗️ Phase 1: Architecture Foundation & Dependency Inversion

> **เป้าหมาย:** จัดระเบียบ Clean Architecture ชั้น Data และ Domain ให้ถูกต้อง ขจัด Circular / Inverted Dependency ทั้งระบบ แยก Repository สัญญาเดี่ยว (Single Responsibility) และเตรียม Foundation ให้พร้อมสำหรับ Phase 2-4  
> **ผู้รับผิดชอบดำเนินการ:** Developer Agent (3.8 Low / Flash)  
> **เกณฑ์ผ่านขั้นต่ำ (Quality Gate):** `flutter analyze` 0 issues และ `flutter test` ผ่าน 100%

---

## 📚 เอกสารอ้างอิงที่ต้องเปิดคู่กันขณะทำ
- [doc/refactoring_plan.md](file:///c:/MyGame/MasterActivityApp/doc/refactoring_plan.md) (หัวข้อ 2.2, 2.3, 2.5, 3.2, 6.1, 6.2, 6.4, 6.7)
- [lib/features/calendar/ARCHITECTURE_GUIDELINES.md](file:///c:/MyGame/MasterActivityApp/lib/features/calendar/ARCHITECTURE_GUIDELINES.md)
- [doc/agent/04-dev.md](file:///c:/MyGame/MasterActivityApp/doc/agent/04-dev.md)

---

## 🛡️ กฎเหล็กประจำ Phase 1
1. **ห้ามรื้อทุกไฟล์พร้อมกัน**: ให้ทำทีละ Task ตามลำดับ 1.1 -> 1.2 -> 1.3 -> 1.4 -> 1.5 -> 1.6
2. **ห้ามลบ Method เดิมทิ้งโดยไม่มี Fallback**: หากชื่อ method หรือ signature เปลี่ยน ต้องอัปเดต caller ให้ครบ
3. **ตรวจสอบความสะอาดทุกก้าว**: หลังจบแต่ละ Task ให้รัน `flutter analyze` และ `flutter test`
4. **รักษา UI/UX เดิม 100%**: Phase 1 เน้น Data & Domain Logic ห้ามแก้ไขหน้าตา UI ใดๆ

---

## 📋 ลำดับงานย่อย (Task Breakdown)

### 📌 Task 1.1: แก้ไข Systemic Dependency Inversion ของ `CalendarShelfItem` และสร้าง `ColorUtils`

- [x] **1.1.1 สร้างไฟล์โมเดลแยกสำหรับ `CalendarShelfItem`**
  - **ไฟล์เป้าหมายใหม่:** [lib/core/models/calendar_shelf_item_model.dart](file:///c:/MyGame/MasterActivityApp/lib/core/models/calendar_shelf_item_model.dart)
  - **เหตุผล:** ปัจจุบัน `CalendarShelfItem` อยู่ในไฟล์วิดเจ็ต `calendar_shelf.dart` ทำให้ Domain (`calendar_repository.dart`) และ Data (`calendar_repository_impl.dart`, datasources) ต้อง Import Widget เข้าไปใน Domain/Data Layer ซึ่งผิดหลัก Clean Architecture
  - **สิ่งที่ต้องทำ:**
    1. สร้างไฟล์ `lib/core/models/calendar_shelf_item_model.dart`
    2. ย้ายคลาส `CalendarShelfItem` จาก `lib/core/widgets/mini_calendar_on_shelf/calendar_shelf.dart` มาไว้ที่นี่
    3. คง constructor, `copyWith`, `toMap()`, `fromMap()` ไว้ครบถ้วน
    4. ใน `calendar_shelf.dart` ให้เพิ่ม `export '../../models/calendar_shelf_item_model.dart';` เพื่อให้ Widget อื่นๆ ที่เคย import จากเดิมไม่พังทันที

- [x] **1.1.2 สร้าง `ColorUtils` ลดความซ้ำซ้อนของฟังก์ชันแปลงสี**
  - **ไฟล์เป้าหมายใหม่:** [lib/core/utils/color_utils.dart](file:///c:/MyGame/MasterActivityApp/lib/core/utils/color_utils.dart)
  - **เหตุผล:** ฟังก์ชันแปลง String เป็น Color (`#RRGGBB` หรือ `#AARRGGBB`) และแปลง Color กลับเป็น Hex String ถูกเขียนซ้ำใน 3 โมเดล (`calendar_event_model.dart`, `focus_canvas_element_model.dart`, `calendar_shelf_item_model.dart`)
  - **สิ่งที่ต้องทำ:**
    สร้าง class:
    ```dart
    import 'package:flutter/material.dart';

    abstract class ColorUtils {
      /// แปลงค่า String hex, int หรือ null ให้เป็น Color Object
      static Color? parse(dynamic val, {Color? fallback}) {
        if (val == null) return fallback;
        if (val is int) return Color(val);
        if (val is String) {
          String clean = val.replaceFirst('#', '').trim();
          if (clean.length == 6) clean = 'FF$clean';
          final int? parsed = int.tryParse(clean, radix: 16);
          if (parsed != null) return Color(parsed);
        }
        return fallback;
      }

      /// แปลง Color เป็น hex string รูปแบบ '#RRGGBB' หรือ '#AARRGGBB'
      static String toHex(Color color, {bool includeAlpha = true}) {
        final argb = color.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase();
        return includeAlpha ? '#$argb' : '#${argb.substring(2)}';
      }
    }
    ```
    นำ `ColorUtils.parse` และ `ColorUtils.toHex` ไปใช้ใน `calendar_shelf_item_model.dart`, `calendar_event_model.dart` และ `focus_canvas_element_model.dart`

- [x] **1.1.3 อัปเดต Import Path ทั่วทั้งโปรเจกต์**
  - เปลี่ยน import ใน:
    - [lib/features/calendar/domain/repositories/calendar_repository.dart](file:///c:/MyGame/MasterActivityApp/lib/features/calendar/domain/repositories/calendar_repository.dart)
    - [lib/features/calendar/data/repositories/calendar_repository_impl.dart](file:///c:/MyGame/MasterActivityApp/lib/features/calendar/data/repositories/calendar_repository_impl.dart)
    - [lib/features/calendar/data/datasources/local/calendar_local_datasource.dart](file:///c:/MyGame/MasterActivityApp/lib/features/calendar/data/datasources/local/calendar_local_datasource.dart)
    - [lib/features/calendar/data/datasources/remote/calendar_remote_datasource.dart](file:///c:/MyGame/MasterActivityApp/lib/features/calendar/data/datasources/remote/calendar_remote_datasource.dart)
    - [test/calendar_database_test.dart](file:///c:/MyGame/MasterActivityApp/test/calendar_database_test.dart)
  - จาก `core/widgets/mini_calendar_on_shelf/calendar_shelf.dart` เป็น `core/models/calendar_shelf_item_model.dart`

---

### 📌 Task 1.2: ย้าย `CalendarWorkspaceViewport` ออกจาก Core (แก้ Dependency Direction)

- [x] **1.2.1 ย้ายไฟล์ไปยังโฟลเดอร์ Presentation ของ Feature Calendar**
  - **ไฟล์ปัจจุบัน:** `lib/core/widgets/master_calendar/calendar_workspace_viewport.dart`
  - **ย้ายไปที่:** [lib/features/calendar/presentation/widgets/calendar_workspace_viewport.dart](file:///c:/MyGame/MasterActivityApp/lib/features/calendar/presentation/widgets/calendar_workspace_viewport.dart)
  - **เหตุผล:** ไฟล์นี้ใน Core นำเข้า Widgets เฉพาะของ Feature Calendar ถึง 4 ไฟล์ (`calendar_details_section.dart`, `calendar_shelf.dart`, `focus_toolbox_dock.dart`, `master_calendar.dart`) ซึ่งขัดกับหลักการ "Core ห้ามขึ้นต่อ Features"
  - **สิ่งที่ต้องทำ:**
    1. ย้ายโค้ดทั้งหมดไปที่ `lib/features/calendar/presentation/widgets/calendar_workspace_viewport.dart`
    2. ปรับ path ของ import ให้เป็น relative import ภายใน `features/calendar/presentation/widgets/`
    3. อัปเดตไฟล์ [lib/features/calendar/presentation/views/calendar_view.dart](file:///c:/MyGame/MasterActivityApp/lib/features/calendar/presentation/views/calendar_view.dart) ให้ import จาก path ใหม่
    4. ลบไฟล์เดิมใน `core/widgets/master_calendar/calendar_workspace_viewport.dart`

---

### 📌 Task 1.3: แยก `CalendarRepository` ออกเป็น 3 Repositories เฉพาะทาง + `SyncService`

- [x] **1.3.1 สร้าง Abstract Interfaces ใน Domain Layer**
  - สร้างไฟล์แยกใน `lib/features/calendar/domain/repositories/`:
    1. **`event_repository.dart`**:
       ```dart
       abstract interface class EventRepository {
         Future<List<CalendarEvent>> getEventsForDate(DateTime date);
         List<CalendarEvent> getEventsForDateSync(DateTime date);
         Future<void> addEvent(CalendarEvent event);
         Future<void> deleteEvent(CalendarEvent event);
         Future<void> updateEvent(CalendarEvent event);
       }
       ```
    2. **`shelf_repository.dart`**:
       ```dart
       abstract interface class ShelfRepository {
         Future<List<CalendarShelfItem>> getShelfCalendars();
         Future<void> addShelfCalendar(CalendarShelfItem item);
         Future<void> updateShelfCalendar(String calendarId, CalendarShelfItem item);
         Future<void> deleteShelfCalendar(String calendarId);
         Future<void> reorderShelfCalendars(List<String> orderedCalendarIds);
       }
       ```
       *(หมายเหตุ: ใน `calendar_repository_impl.dart` ช่วง Facade Migration สามารถรองรับ `int index` เสริมเป็น fallback เพื่อ backward compatibility ชั่วคราวได้ แต่ Domain Contract ใหม่ต้องใช้ `calendarId` เป็นหลัก ไม่ผูกติดกับ UI index)*
    3. **`focus_repository.dart`**:
       ```dart
       abstract interface class FocusRepository {
         Future<List<FocusCanvasElement>> getFocusElements(DateTime date);
         Future<void> saveFocusElements(DateTime date, List<FocusCanvasElement> elements);
         Future<void> deleteFocusElement(String elementId);
       }
       ```
    4. ปรับ `calendar_repository.dart` เดิมให้ implement หรือ extend ทั้ง 3 interface (เป็น Facade Composite ชั่วคราว) เพื่อให้โค้ดเก่าในโปรเจกต์ยังคอมไพล์ผ่าน ไม่พังกระทันหัน

- [x] **1.3.2 สร้าง Concrete Implementations ใน Data Layer**
  - สร้างไฟล์ใน `lib/features/calendar/data/repositories/`:
    - `event_repository_impl.dart` (implement `EventRepository`)
    - `shelf_repository_impl.dart` (implement `ShelfRepository`)
    - `focus_repository_impl.dart` (implement `FocusRepository`)
  - ย้ายตรรกะจาก `calendar_repository_impl.dart` มายังแต่ละคลาสอย่างเป็นระเบียบ
  - แยก `SyncService` (`lib/features/calendar/data/services/sync_service.dart`) เพื่อทำหน้าที่ Background Sync กับ Supabase โดยดึงข้อมูลผ่าน repositories ทั้ง 3

- [x] **1.3.3 จัดการ In-Memory `FocusCanvasRepository` ให้ปลอดภัย**
  - **ไฟล์:** [lib/core/models/focus_canvas_element_model.dart](file:///c:/MyGame/MasterActivityApp/lib/core/models/focus_canvas_element_model.dart)
  - **เหตุผล:** Model file ไม่ควรมี Repository logic ที่ใช้ `static Map`
  - **สิ่งที่ต้องทำ:**
    - ตรวจสอบ `test/calendar_database_test.dart` ที่เรียก `FocusCanvasRepository.clearAll()`
    - เก็บ `FocusCanvasRepository` เป็น in-memory fallback สำหรับ test ไว้ แต่ deprecate และต่อเชื่อม `FocusRepositoryImpl` ให้เป็นตัวจัดเก็บข้อมูลหลัก

- [x] **1.3.4 จัดการและ Deprecate `PostitNote` รวมศูนย์สู่ `FocusCanvasElement`**
  - **ไฟล์:** [lib/core/models/postit_note_model.dart](file:///c:/MyGame/MasterActivityApp/lib/core/models/postit_note_model.dart)
  - **ปัญหา (refactoring_plan ข้อ 2.4 และ 6.3):** `PostitNote` เป็น legacy duplicate model ที่ไม่มี `toMap()`/`fromMap()`, ไม่มี `userId` และไม่เชื่อมโยงกับฐานข้อมูล SQLite/Supabase ขณะที่ `FocusCanvasElement` มีครบทุกฟิลด์ตามตาราง `focus_elements`
  - **สิ่งที่ต้องทำ:**
    1. ตรวจสอบ caller ทั้งหมด (ไม่มี widget ภายนอกเรียกใช้นอกจากตัวมันเอง)
    2. ทำเครื่องหมาย `@Deprecated('Use FocusCanvasElement instead')` บน `PostitNote` หรือลบไฟล์ออกอย่างปลอดภัย
    3. รับรองว่าระบบ Focus Canvas และ Post-it ทั้งหมดในแอปใช้ `FocusCanvasElement` เป็นมาตรฐานเดียว 100%

---

### 📌 Task 1.4: แยก Abstract Contract ของ `AuthRepository`

- [x] **1.4.1 แยก Domain Contract กับ Supabase Implementation**
  - **ไฟล์ปัจจุบัน:** [lib/features/auth/domain/repositories/auth_repository.dart](file:///c:/MyGame/MasterActivityApp/lib/features/auth/domain/repositories/auth_repository.dart)
  - **ไฟล์เป้าหมายใหม่:** [lib/features/auth/data/repositories/auth_repository_impl.dart](file:///c:/MyGame/MasterActivityApp/lib/features/auth/data/repositories/auth_repository_impl.dart)
  - **สิ่งที่ต้องทำ:**
    1. ใน `auth_repository.dart` (Domain) ให้เก็บเฉพาะ:
       - `SignUpOutcome`
       - `SignInOutcome`
       - `abstract class AuthRepository`
       - ตัด `import 'package:supabase_flutter/supabase_flutter.dart';` และ `class AuthRepositoryImpl` ออก
    2. ย้าย `class AuthRepositoryImpl implements AuthRepository` ไปไว้ที่ `lib/features/auth/data/repositories/auth_repository_impl.dart`
    3. อัปเดต caller และ test:
       - [test/auth_repository_test.dart](file:///c:/MyGame/MasterActivityApp/test/auth_repository_test.dart)
       - `lib/features/auth/presentation/`

---

### 📌 Task 1.5: แก้ไขบั๊ก Asymmetric Serialization ใน `Holiday` Model

- [x] **1.5.1 แก้ไข `fromJson` ให้อ่านทั้ง `isOfficial` ตรงและจาก `types`**
  - **ไฟล์เป้าหมาย:** [lib/core/models/holiday_model.dart](file:///c:/MyGame/MasterActivityApp/lib/core/models/holiday_model.dart)
  - **ปัญหา:** `toJson()` เซฟเป็น `'isOfficial': isOfficial` แต่ `fromJson()` อ่านเฉพาะ `json['types']` ทำให้เมื่อโหลดจาก Cache ค่า `isOfficial` จะกลายเป็น `false` ตลอด
  - **สิ่งที่ต้องทำ:**
    แก้ใน `Holiday.fromJson`:
    ```dart
    isOfficial: json['isOfficial'] as bool? ??
        (json['types'] != null && (json['types'] as List).contains('Public')),
    ```

---

### 📌 Task 1.6: การตรวจสอบความถูกต้อง (Verification & Checkpoint)

- [x] **1.6.1 รัน Static Analysis**
  ```powershell
  flutter analyze
  ```
  *ต้องได้: `No issues found!`*

- [x] **1.6.2 รันชุดการทดสอบทั้งหมด**
  ```powershell
  flutter test
  ```
  *ต้องผ่าน 32/32 tests (100%)*

- [x] **1.6.3 อัปเดต Checkbox ใน `doc/refactoring_plan.md`**
  - ติ๊กถูกหัวข้อ 2.2, 2.3, 2.5, 3.2, 6.1, 6.2 (FocusCanvasRepository), 6.3 (PostitNote), 6.4 (Holiday serialization), 6.7 (Auth domain+impl separation)

- [x] **1.6.4 Git Commit**
  ```bash
  git add .
  git commit -m "refactor(arch): decouple repositories and fix dependency directions (phase 1)"
  ```

---

## 🎯 Acceptance Criteria สำหรับส่งมอบ Phase 1
1. ไม่มี Widget ใดๆ ถูก import เข้าไปใน Domain หรือ Data Layer อีกต่อไป
2. `lib/core/` ไม่มีไฟล์ใด import จาก `features/`
3. Domain ของ `Auth` ไม่มี dependency ต่อ `supabase_flutter` โดยตรง
4. `flutter analyze` เป็น 0 issues
5. `flutter test` ผ่านทุกเทสต์เดิมโดยไม่มี regression
