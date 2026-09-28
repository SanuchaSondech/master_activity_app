# 🛡️ Phase 3: State Management & Database Hardening

> **เป้าหมาย:** จัดระเบียบ Riverpod State Management ให้แยกตาม Concern ขจัด Singleton ใน Core Widget ป้องกัน Silent Error Swallowing และวางระบบ Database Migration (`onUpgrade`) เพื่อความมั่นคงสูงสุดของแอป  
> **ผู้รับผิดชอบดำเนินการ:** Developer Agent (3.8 Low / Flash)  
> **เกณฑ์ผ่านขั้นต่ำ (Quality Gate):** `flutter analyze` 0 issues และ `flutter test` ผ่าน 100%

---

## 📚 เอกสารอ้างอิงที่ต้องเปิดคู่กันขณะทำ
- [doc/refactoring_plan.md](file:///c:/MyGame/MasterActivityApp/doc/refactoring_plan.md) (หัวข้อ 3.3, 3.5, 3.6, 6.5, 6.6, 6.8, 6.9)
- [c:\MyGame\MasterActivityApp\.agents\skills\data-eng\SKILL.md](file:///c:/MyGame/MasterActivityApp/.agents/skills/data-eng/SKILL.md) (High-performance 4-tier storage architecture)
- [doc/agent/04-dev.md](file:///c:/MyGame/MasterActivityApp/doc/agent/04-dev.md)

---

## 🛡️ กฎเหล็กประจำ Phase 3
1. **ไม่ทำลาย Provider ที่มีผู้ใช้ภายนอก**: หากแยกไฟล์ Provider ให้สร้าง Barrel File เพื่อ `export` ไปยังที่เดิม เพื่อให้โค้ดส่วนอื่นไม่พัง
2. **Error ต้องไม่ถูกกลืน (No Silent Swallow)**: ทุกการเรียก async ที่ล้มเหลว ต้อง Rollback Optimistic State หรือมี Log แจ้งเตือน
3. **Database Schema ต้อง Backward Compatible**: การเขียน `onUpgrade` ต้องเช็คเวอร์ชันเสมอ ห้าม Drop Table เด็ดขาด

---

## 📋 ลำดับงานย่อย (Task Breakdown)

### 📌 Task 3.1: แยก `calendar_providers.dart` ตาม Concern (Modular Providers)

- **ไฟล์เดิม:** [lib/features/calendar/presentation/providers/calendar_providers.dart](file:///c:/MyGame/MasterActivityApp/lib/features/calendar/presentation/providers/calendar_providers.dart)
- **ปัญหา:** รวม 9 Providers ทุกเรื่องไว้ในไฟล์เดียว (Event, Shelf, Focus, Sync, Network)

- [x] **3.1.1 สร้างโฟลเดอร์และไฟล์แยกเฉพาะทาง**
  - สร้างไฟล์ใน `lib/features/calendar/presentation/providers/`:
    1. **`event_providers.dart`**:
       - `eventStoreRevisionProvider`
       - `calendarEventsProvider`
       - Provider ที่ผูกกับ `EventRepository`
    2. **`shelf_providers.dart`**:
       - `shelfCalendarsProvider`
       - `ShelfCalendarsNotifier`
       - `shelfRevisionProvider`
    3. **`focus_providers.dart`**:
       - Provider จัดการ Focus Canvas Elements / Post-it
       - ผูกกับ `FocusRepository`
    4. **`sync_providers.dart`**:
       - `networkInfoProvider`
       - `calendarLocalDataSourceProvider`
       - `calendarRemoteDataSourceProvider`
       - Provider จัดการ Background Sync

- [x] **3.1.2 เปลี่ยน `calendar_providers.dart` เป็น Barrel Export**
  - เขียนเนื้อหาใน `calendar_providers.dart`:
    ```dart
    export 'event_providers.dart';
    export 'shelf_providers.dart';
    export 'focus_providers.dart';
    export 'sync_providers.dart';
    ```
  - ทำให้ Widget ทุกตัวที่เคย `import 'calendar_providers.dart'` ทำงานต่อได้ทันที 100%

---

### 📌 Task 3.2: แก้ไข Silent Error Swallowing และ Optimistic Rollback

- **ไฟล์เป้าหมาย:** `lib/features/calendar/presentation/providers/shelf_providers.dart`
- **ปัญหา:** ใน `ShelfCalendarsNotifier` เมื่อเกิดข้อผิดพลาดในการบันทึก remote มี `try { ... } catch (_) {}` กลืน error เงียบ ทำให้ UI แสดงข้อมูลลวง

- [x] **3.2.1 ทำ Rollback State เมื่อ Repository มี Error**
  - ในฟังก์ชัน `addCalendar`, `updateCalendar`, `deleteCalendar`:
    ```dart
    final previousState = state.valueOrNull ?? [];
    // 1. Optimistic Update (0ms Instant UI)
    state = AsyncData(updated);

    try {
      // 💡 ใช้ shelfRepositoryProvider ที่แยกออกมาจาก Phase 1 (หรือ calendarRepositoryProvider ในช่วง facade migration)
      final repo = ref.read(shelfRepositoryProvider);
      await repo.addShelfCalendar(item);
    } catch (e, st) {
      // 2. Rollback หากบันทึกล้มเหลว
      state = AsyncData(previousState);
      // หรือส่งผลลัพธ์ข้อผิดพลาดผ่าน AsyncError
    }
    ```

---

### 📌 Task 3.3: ปลด Singleton `HolidayService` ใน Core Widget

- **ไฟล์เป้าหมาย:** [lib/core/widgets/master_calendar/core_master_calendar.dart](file:///c:/MyGame/MasterActivityApp/lib/core/widgets/master_calendar/core_master_calendar.dart)
- **ปัญหา:** มีการเรียก `HolidayService.instance.getHolidayHashMap(...)` โดยตรงใน Core Widget ซึ่งขัดกับหลัก Dependency Injection

- [x] **3.3.1 สร้าง `holidayServiceProvider` ใน Riverpod**
  - สร้าง Provider ใน `lib/core/services/holiday_service.dart` หรือ `sync_providers.dart`:
    ```dart
    final holidayServiceProvider = Provider<HolidayService>((ref) => HolidayService.instance);
    ```
- [x] **3.3.2 ส่ง `holidayMap` ผ่านพารามิเตอร์**
  - ปรับให้ `CoreMasterCalendar` รับ `Map<int, Holiday>? holidayMap` ผ่าน constructor จาก Presentation Widget (`master_calendar.dart`) แทนการเรียก Singleton ใน Core

- [x] **3.3.3 ตรวจสอบความปลอดภัยของ `supabaseClientProvider` (No-Init Guard / BUG-003)**
  - **ไฟล์:** [lib/core/network/supabase_client_provider.dart](file:///c:/MyGame/MasterActivityApp/lib/core/network/supabase_client_provider.dart)
  - รับรองว่า `supabaseClientProvider` มี `try { return Supabase.instance.client; } catch (_) { return null; }` อย่างถูกต้อง เพื่อไม่ให้แอป crash ใน Test Environment หรือ Offline Mode ที่ยังไม่ได้รัน `Supabase.initialize()`

---

### 📌 Task 3.4: เพิ่ม Database Migration Strategy (`onUpgrade`) ใน `AppDatabase`

- **ไฟล์เป้าหมาย:** [lib/core/database/app_database.dart](file:///c:/MyGame/MasterActivityApp/lib/core/database/app_database.dart)
- **ปัญหา:** `openDatabase` มีเฉพาะ `onCreate` แต่ไม่มี `onUpgrade` เมื่อมีการเพิ่มตารางในอนาคต (เช่น `diary_posts`, `vote_rooms`) แอปที่ติดตั้งอยู่แล้วจะพัง

- [x] **3.4.1 เพิ่ม `onUpgrade` Callback ใน `openDatabase`**
  ```dart
  return await openDatabase(
    path,
    version: 2, // อัปเกรดเวอร์ชัน
    onConfigure: (db) async {
      await db.execute('PRAGMA foreign_keys = ON;');
    },
    onCreate: (db, version) async {
      await _createTables(db);
    },
    onUpgrade: (db, oldVersion, newVersion) async {
      if (oldVersion < 2) {
        // เพิ่ม foreign key constraint หรือตารางใหม่สำหรับอนาคต
      }
    },
  );
  ```

---

### 📌 Task 3.5: แก้ไข GoRouter Re-creation Bug (Zero Flicker Navigation)

- **ไฟล์เป้าหมาย:** [lib/app/routes.dart](file:///c:/MyGame/MasterActivityApp/lib/app/routes.dart)
- **ปัญหา (refactoring_plan ข้อ 6.6):** `routerProvider` มี `ref.watch(isAuthenticatedProvider)` และ `ref.watch(isPasswordRecoveryFlowProvider)` ทำให้ `routerProvider` re-build และ instantiate `GoRouter` ใหม่ทุกครั้งที่ Auth State เปลี่ยน ส่งผลให้ History ใน Route Stack หายและหน้าจอกระพริบ

- [x] **3.5.1 ใช้ `refreshListenable` ร่วมกับ `ref.read` ใน Redirect Callback**
  - เปลี่ยนจากการ `ref.watch` ค่าสถานะใน Provider body มาเป็นส่ง `authRefreshListenableProvider` เข้า `refreshListenable` และอ่านค่า state ภายใน `redirect` ด้วย `ref.read`:
  ```dart
  final routerProvider = Provider<GoRouter>((ref) {
    // 1. ฟังเฉพาะ Listenable สำหรับสั่ง Refresh ไม่ re-create GoRouter
    final authRefresh = ref.watch(authRefreshListenableProvider);

    return GoRouter(
      initialLocation: '/calendar',
      refreshListenable: authRefresh,
      redirect: (context, state) {
        // 2. อ่านค่าแบบ lazy ตอนเกิด Event Redirect (ไม่ผูก watch ใน routerProvider)
        final isAuthenticated = ref.read(isAuthenticatedProvider);
        final isPasswordRecovery = ref.read(isPasswordRecoveryFlowProvider);

        final isResettingPassword = state.matchedLocation == '/reset-password';
        final isLoggingIn = state.matchedLocation == '/login';

        if (isPasswordRecovery) {
          return isResettingPassword ? null : '/reset-password';
        }

        if (isResettingPassword) {
          return isAuthenticated ? '/calendar' : '/login';
        }

        if (!isAuthenticated && !isLoggingIn) {
          return '/login';
        }

        if (isAuthenticated && isLoggingIn) {
          return '/calendar';
        }

        return null;
      },
      routes: [ ... ],
    );
  });
  ```

---

### 📌 Task 3.6: การตรวจสอบความถูกต้อง (Verification & Checkpoint)

- [x] **3.6.1 รัน Static Analysis**
  ```powershell
  flutter analyze
  ```
  *ต้องได้: `No issues found!`*

- [x] **3.6.2 รันชุดการทดสอบ Database & Provider**
  ```powershell
  flutter test test/calendar_database_test.dart test/auth_repository_test.dart
  ```

- [x] **3.6.3 รันชุดการทดสอบทั้งหมด**
  ```powershell
  flutter test
  ```
  *ต้องผ่าน 100%*

- [x] **3.6.4 อัปเดต Checkbox ใน `doc/refactoring_plan.md`**
  - ติ๊กถูกหัวข้อ 3.3, 3.5, 3.6, 6.5, 6.6, 6.8

- [x] **3.6.5 Git Commit**
  ```bash
  git add .
  git commit -m "refactor(state): modularize providers and harden database migrations (phase 3)"
  ```

---

## 🎯 Acceptance Criteria สำหรับส่งมอบ Phase 3
1. `calendar_providers.dart` ถูกแตกออกเป็น 4 ไฟล์ย่อยชัดเจน โดยมี Barrel File ป้องกัน Import แตก
2. `AppDatabase` มี `onUpgrade` migration strategy พร้อมรับ schema ใหม่
3. มีการทำ Optimistic Rollback ป้องกัน silent swallowing
4. `HolidayService` ไม่ถูกเรียกเป็น Singleton แฝงใน Core Widget
5. ทุกเทสต์ผ่าน 100%
