# 📋 Master Plan: ระบบเลือกความถี่กิจกรรม (Smart Recurring Selector & Recurrence Engine) — ฉบับปรับปรุง (Revision 2)

> **โปรเจกต์:** MasterActivityApp  
> **สถานะเอกสาร:** ปรับปรุงตามข้อเสนอแนะของ Reviewer (05) เรียบร้อยแล้ว — พร้อมขออนุมัติเริ่มโค้ด  
> **ผู้จัดทำ:** Senior Flutter Developer (Dev Agent)  
> **สถาปัตยกรรมหลัก:** Clean Architecture, 4-Tier Offline-First Data Storage (RAM 0ms ➔ SQLite v4 ➔ Outbox ➔ Supabase Cloud), 2-Axis Decoupled Theme System  
> **ไฟล์เป้าหมาย:** `doc/plan_smart_recurrence_system.md`  

---

## 📑 สรุปการปรับปรุงตามรายงานของ Reviewer (Reviewer Revision Log)

| จุดบกพร่องที่พบ (Reviewer Finding) | การแก้ไขในแผนฉบับปรับปรุงนี้ (Plan Resolution) | ส่วนที่ปรับในแผน |
|---|---|---|
| **2.1 Outbox Sync Crash** ใน `RemoteSyncProcessor` เพราะบังคับใส่ `user_id` และ `.eq('user_id')` | เพิ่มการจัดการ `if (tableName == 'event_completions')` ใน `RemoteSyncProcessor` โดยไม่แทรก `user_id` และไม่ผูก `.eq('user_id')` ในการ DELETE อาศัย RLS Policy ตรวจสอบผ่าน `calendar_events.user_id` | **Phase 1 (Task 1.6)** |
| **2.2 SQL Query หา Event ไม่เจอในเดือนถัดไป** ใน `LocalEventDataSource` | ปรับ SQL คิวรีให้ครอบคลุมทั้ง Regular Events ในเดือน และ Recurring Master Events ที่สร้างก่อนหรือในเดือนนั้นที่ยังไม่หมดอายุ พร้อมเพิ่ม Partial Index ใน SQLite v4 และ Supabase | **Phase 1 (Task 1.3), Phase 2 (Task 2.2)** |
| **2.3 บั๊ก UI ซ่อนตัวเมื่อเลือกตลอดวัน & RenderFlex Overflow** | แยก `SmartRecurrenceSelector` ออกมาเป็น **Dedicated Row อิสระ** ภายใน `CozyDateTimeBar` (ไม่อยู่ในบล็อก `if (!isAllDay)`) ให้มองเห็นและทำงานได้ทั้งโหมด All-Day และโหมดระบุเวลา มีพื้นที่แนวนอนเต็มที่สำหรับ Chained Dropdowns | **Phase 3 (Task 3.1), Phase 4 (Task 4.1)** |
| **2.4 ขาด Downstream Sync (Pull)** สำหรับ `event_completions` เมื่อสลับเครื่อง | เพิ่ม Task ใน `RemoteEventDataSource` และ `SyncService` เพื่อ Fetch `event_completions` ประจำเดือนจาก Cloud ลง Local SQLite เมื่อเปลี่ยนเครื่องหรือเปิดเดือนใหม่ | **Phase 1 (Task 1.7), Phase 2 (Task 2.3)** |
| **2.5 Duplicate Key & Event Identity** ของ Virtual Event ใน RAM | กำหนด Synthetic ID ให้กับ Virtual Event เป็น `${master.id}#${dateStr}` พร้อมเพิ่มฟิลด์ `final String? masterEventId;` ใน `CalendarEvent` เพื่ออ้างอิงกลับไปยัง Master Row ได้เสมอโดยไม่ชน Key กันใน Flutter Widget Tree | **Phase 1 (Task 1.2), Phase 2 (Task 2.1)** |
| **3.1 ขาด Safety Confirmation Dialog** เมื่อกดลบ Recurring Event | เพิ่ม Modal แจ้งเตือนยืนยันก่อนลบ: *"กิจกรรมนี้เกิดขึ้นซ้ำ การลบจะลบกิจกรรมนี้ทุกรอบรวมถึงประวัติการทำเสร็จทั้งหมด ต้องการดำเนินการต่อหรือไม่?"* | **Phase 4 (Task 4.4)** |
| **3.2 UX Progressive Disclosure** ของการตั้งค่าสิ้นสุด | ออกแบบให้ Smart Recurrence Selector มีทั้ง Quick Tap (Smart Default ทันที) และเมื่อเลือกความถี่ จะมี Indicator/Toggle คลี่ Dropdown ชุดที่ 2 สำหรับเงื่อนไขสิ้นสุดอย่างชัดเจน ไม่ซ่อนอยู่หลัง Long-Press เพียงอย่างเดียว | **Phase 3 (Task 3.4)** |
| **4.2 Gamification & EXP Integration** | เมื่อติ๊กถูกบน Virtual Event รายวัน เรียกใช้ `achievementTriggerServiceProvider.triggerCategoryEvaluation('todo')` เพื่อคำนวณ EXP และ Quests ทันที | **Phase 2 (Task 2.4)** |
| **4.3 Deterministic Completion ID** | ใช้ Deterministic UUID `Uuid().v5(Uuid.NAMESPACE_URL, '$eventId-$completedDate')` เพื่อให้การ Uncheck ในโหมด Offline มี `record_id` ชี้เป้าลบใน Outbox ได้อย่างแม่นยำ 100% | **Phase 1 (Task 1.5)** |

---

## 🎯 1. ภาพรวมและเป้าหมาย (Overview & Objectives)

### 1.1 ที่มาและปัญหาเดิม
- หน้าต่างสร้าง/แก้ไขกิจกรรม (`CreateTodoForm`, `EventEditForm`) ในส่วนแถบวันเวลา (`CozyDateTimeBar`) มีเพียงป้ายแสดงระยะเวลาเดิมแบบคงที่ เช่น `"1 ชม."` ซึ่งไม่ได้ให้ประโยชน์ในการจัดการกิจกรรมจริง
- ผู้ใช้ต้องการสร้างกิจกรรมที่เกิดขึ้นซ้ำๆ (Recurring Tasks/Events) เช่น ประชุมทีมทุกวันศุกร์, จ่ายบิลทุกวันที่ 2 ของเดือน, รดน้ำต้นไม้ทุกวัน ฯลฯ โดยไม่ต้องมานั่งสร้างใหม่ทุกสัปดาห์

### 1.2 สเปกและพฤติกรรมเป้าหมาย (Target Specification)
1. **Smart Recurrence Selector สไตล์ Cozy Timber Craft**:
   - ออกแบบเป็น Dedicated Row ใน `CozyDateTimeBar` มองเห็นได้ทั้งโหมดระบุเวลาและโหมดตลอดวัน
   - **Fast Path (แตะปกติ - 80% ของผู้ใช้งาน)**: แตะเลือกความถี่ (ทุกวัน, ทุกสัปดาห์, ทุกเดือน, ทุกปี) ได้ค่า **Smart Default ทันทีใน 1 วินาที** (เช่น เลือกทุกสัปดาห์ คำนวณวันในสัปดาห์ให้อัตโนมัติเป็น "ทุกวันศุกร์")
   - **Granular Path (กดค้าง 300ms หรือแตะขยาย Progressive Disclosure)**: Animation ขยายลูกศร `➔` เด้งออกทางขวาอย่างนุ่มนวล (`Curves.easeOutBack`) พร้อม Tactile Haptic Feedback แสดง Dropdown ชุดที่ 2 เพื่อกำหนดเงื่อนไขการสิ้นสุด (`ตลอดไป`, `ระบุจำนวนครั้ง` ด้วย Stepper [ - ] / [ + ], หรือ `จนถึงวันที่...` ด้วย Cupertino 3-Column Thai Date Wheel พ.ศ.)
2. **Lean & High Performance Architecture**:
   - **1 Master Event**: บันทึกกิจกรรมทำซ้ำเพียง **1 แถวเดียว** ใน `calendar_events` ป้องกัน SQLite/Outbox บวม ไม่ต้องสร้าง 365 แถว
   - **Normalized Completion Log (3NF)**: แยกประวัติการติ๊กทำเสร็จรายวันลงตาราง `event_completions` ไม่มี `user_id` ซ้ำซ้อน ใช้ Composite B-Tree Index Scan ค้นหาจับคู่กับ Primary Key ได้ในระดับ $O(1)$
   - **Virtual Expansion (0ms RAM Cache)**: แตกวันสำหรับแสดงผลบนปฏิทินในหน่วยความจำ RAM พร้อม Synthetic ID `${master.id}#${dateStr}` ป้องกัน Duplicate Key ใน Flutter
   - **Unified Edit ("แก้ 1 เปลี่ยนทั้งหมด")**: แก้ไข Master Row เดียว มีผลกับกิจกรรมทุกรอบโดยอัตโนมัติ พร้อม Safety Alert Dialog ป้องกันการเผลอลบประวัติ

---

## 🗄️ 2. การออกแบบฐานข้อมูล & Migration (Database & Schemas)

### 2.1 SQLite Local Database (`AppDatabase` Upgrade to Version 4)

#### 1) เพิ่มคอลัมน์และ Partial Index ในตาราง `calendar_events`:
```sql
ALTER TABLE calendar_events ADD COLUMN recurrence_type TEXT;       -- 'daily', 'weekly', 'monthly', 'yearly' (NULL = ไม่ทำซ้ำ)
ALTER TABLE calendar_events ADD COLUMN recurrence_end_type TEXT;   -- 'forever', 'count', 'until_date'
ALTER TABLE calendar_events ADD COLUMN recurrence_count INTEGER;   -- เช่น 10
ALTER TABLE calendar_events ADD COLUMN recurrence_until TEXT;       -- Format 'YYYY-MM-DD'

-- ⚡ Partial Index สำหรับเร่งความเร็วการดึง Recurring Events ข้ามเดือน
CREATE INDEX IF NOT EXISTS idx_sqlite_events_recurrence 
  ON calendar_events(user_id, recurrence_type) 
  WHERE recurrence_type IS NOT NULL;
```

#### 2) สร้างตารางใหม่ `event_completions` (บันทึกการติ๊กเสร็จรายวัน):
```sql
CREATE TABLE IF NOT EXISTS event_completions (
  id TEXT PRIMARY KEY,                          -- Deterministic UUIDv5 (eventId + completedDate)
  event_id TEXT NOT NULL REFERENCES calendar_events(id) ON DELETE CASCADE,
  completed_date TEXT NOT NULL,                 -- Format 'YYYY-MM-DD'
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
  UNIQUE(event_id, completed_date)
);

-- ⚡ B-Tree Indexes เพื่อความเร็ว 0ms ในการ Query และ JOIN
CREATE INDEX IF NOT EXISTS idx_sqlite_completions_event_id ON event_completions(event_id);
CREATE INDEX IF NOT EXISTS idx_sqlite_completions_event_date ON event_completions(event_id, completed_date);
CREATE INDEX IF NOT EXISTS idx_sqlite_completions_date ON event_completions(completed_date);
```

### 2.2 Supabase Cloud Database (PostgreSQL Migration)

```sql
-- Migration: 20261002000000_add_recurrence_and_completions.sql

-- 1. เพิ่มคอลัมน์ในตาราง calendar_events
ALTER TABLE public.calendar_events 
  ADD COLUMN IF NOT EXISTS recurrence_type VARCHAR(20) NULL,
  ADD COLUMN IF NOT EXISTS recurrence_end_type VARCHAR(20) NULL,
  ADD COLUMN IF NOT EXISTS recurrence_count INT NULL,
  ADD COLUMN IF NOT EXISTS recurrence_until DATE NULL;

-- ⚡ Partial Index บน Cloud สำหรับดึง Recurring Events
CREATE INDEX IF NOT EXISTS idx_cloud_events_recurrence 
  ON public.calendar_events(user_id, recurrence_type) 
  WHERE recurrence_type IS NOT NULL;

-- 2. สร้างตาราง event_completions (Pure Normalized 3NF)
CREATE TABLE IF NOT EXISTS public.event_completions (
  id UUID PRIMARY KEY,
  event_id UUID NOT NULL REFERENCES public.calendar_events(id) ON DELETE CASCADE,
  completed_date DATE NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc', now()),
  UNIQUE(event_id, completed_date)
);

-- 3. Composite Indexes
CREATE INDEX IF NOT EXISTS idx_cloud_completions_event_id ON public.event_completions(event_id);
CREATE INDEX IF NOT EXISTS idx_cloud_completions_event_date ON public.event_completions(event_id, completed_date);
CREATE INDEX IF NOT EXISTS idx_cloud_completions_date ON public.event_completions(completed_date);

-- 4. Row Level Security (RLS) ตรวจสอบผ่าน Primary Key Index ของ calendar_events รวดเร็ว ปลอดภัย 100%
ALTER TABLE public.event_completions ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can manage completions of their own events"
  ON public.event_completions
  FOR ALL
  USING (
    EXISTS (
      SELECT 1 FROM public.calendar_events
      WHERE public.calendar_events.id = public.event_completions.event_id
        AND public.calendar_events.user_id = auth.uid()
    )
  );
```

---

## 🚀 3. แผนการแบ่งเฟสงานย่อย (Implementation Sub-Phases)

```mermaid
graph TD
    P1[Phase 1: Foundation, DB Migration & Outbox Adapter] --> P2[Phase 2: Recurrence Engine & Multi-Month Query]
    P2 --> P3[Phase 3: Smart Recurrence UI Widget]
    P3 --> P4[Phase 4: Modal Integration, Safety Alert & Sync Integration]
    P4 --> P5[Phase 5: Quality Assurance & Edge Cases]
```

---

### 📦 Phase 1: Foundation, DB Migration & Outbox Adapter
**เป้าหมาย:** วางรากฐาน Value Objects, Models, SQLite Schema v4, Supabase Migration, และปรับปรุง Outbox Processor ป้องกัน Crash 100%

- [ ] **Task 1.1: สร้าง Model `EventRecurrenceRule`** (`lib/core/models/event_recurrence_rule.dart`)
  - Enums:
    - `RecurrenceFrequency`: `none`, `daily`, `weekly`, `monthly`, `yearly`
    - `RecurrenceEndType`: `forever`, `count`, `untilDate`
  - Class `EventRecurrenceRule`:
    - Fields: `frequency`, `endType`, `count`, `untilDate`
    - Helpers: `getSmartLabel(DateTime baseDate)`, `getCollapsedSummary(DateTime baseDate)`, `toMap()`, `fromMap()`
- [ ] **Task 1.2: ขยาย Model `CalendarEvent` (พร้อม Master Event Reference)** (`lib/core/models/calendar_event_model.dart`)
  - เพิ่มฟิลด์:
    - `final EventRecurrenceRule? recurrenceRule;`
    - `final String? masterEventId;` *(สำหรับ Virtual Event อ้างอิงกลับไปยัง Master Row ป้องกัน Duplicate Key)*
  - Getter: `bool get isRecurring => recurrenceRule != null && recurrenceRule!.frequency != RecurrenceFrequency.none;`
  - Getter: `bool get isVirtualOccurrence => masterEventId != null && masterEventId != id;`
  - อัปเดต `copyWith()`, `toMap()`, `fromMap()`, `toJson()`
- [ ] **Task 1.3: อัปเกรด SQLite Database Schema v4** (`lib/core/database/app_database.dart`)
  - ปรับเวอร์ชันเป็น `version: 4`
  - ใน `_onUpgrade (oldVersion < 4)`:
    - สั่ง `ALTER TABLE calendar_events ADD COLUMN ...`
    - สั่ง `CREATE INDEX IF NOT EXISTS idx_sqlite_events_recurrence`
    - สั่ง `CREATE TABLE IF NOT EXISTS event_completions` พร้อม Index 3 ตัว
  - อัปเดต `_createTables` สำหรับการติดตั้งใหม่ และอัปเดต `clearAll()` ให้ลบ `event_completions` เมื่อ Auth Logout
- [ ] **Task 1.4: สร้าง Supabase Migration File**
  - สร้างไฟล์ `supabase/migrations/20261002000000_add_recurrence_and_completions.sql`
  - อัปเดตเอกสาร `supabase/sqlite_local_schema.sql` และ `supabase/supabase_cloud_schema.sql` ให้ตรงกันแบบ 1:1
- [ ] **Task 1.5: สร้าง `LocalCompletionDataSource` (พร้อม Deterministic ID)** (`lib/features/calendar/data/datasources/local/local_completion_datasource.dart`)
  - ฟังก์ชันสร้าง Deterministic UUID:
    ```dart
    static String generateCompletionId(String eventId, String dateStr) =>
        const Uuid().v5(Uuid.NAMESPACE_URL, '$eventId-$dateStr');
    ```
  - เมธอด:
    - `getCompletionsForMonth(DateTime month)`
    - `getCompletedDatesForEvent(String eventId)`
    - `setCompleted(String eventId, String dateStr, bool completed)` พร้อมบันทึกลง Outbox
    - `syncFromServer(List<Map<String, dynamic>> records)`
- [ ] **Task 1.6: ปรับปรุง `RemoteSyncProcessor` ป้องกัน Crash** (`lib/features/calendar/data/datasources/remote/remote_sync_processor.dart`)
  - เพิ่มเงื่อนไขพิเศษสำหรับ `event_completions`:
    ```dart
    if (tableName == 'event_completions') {
      if (action == 'DELETE') {
        // 🛡️ ตาราง event_completions ไม่มี user_id ปล่อยให้ RLS ตรวจสอบผ่าน calendar_events.user_id
        await client.from(tableName).delete().eq('id', recordId);
      } else if (action == 'INSERT') {
        // ไม่แทรก payload['user_id']
        await client.from(tableName).upsert(payload);
      }
      return;
    }
    ```
- [ ] **Task 1.7: เพิ่ม Downstream Sync ใน `RemoteEventDataSource`** (`lib/features/calendar/data/datasources/remote/remote_event_datasource.dart`)
  - เพิ่มเมธอด `getCompletionsForMonth(DateTime month, {required String userId})` ดึงข้อมูลผ่าน RLS
  - อัปเดต `CalendarLocalDataSource` Facade ให้ส่งผ่านคำสั่ง completions ครบถ้วน

---

### ⚙️ Phase 2: Recurrence Engine & Multi-Month Query (Business Logic)
**เป้าหมาย:** แก้ปัญหาการค้นหากิจกรรมข้ามเดือน, พัฒนา Recurrence Engine, จัดการ Virtual Expansion, และผูก Gamification EXP

- [ ] **Task 2.1: สร้าง `RecurrenceEngine` Utility** (`lib/core/utils/recurrence_engine.dart`)
  - ฟังก์ชันคำนวณวันเกิดกิจกรรมซ้ำในช่วงเดือน/วัน:
    ```dart
    static List<DateTime> generateOccurrences({
      required DateTime startDate,
      required EventRecurrenceRule rule,
      required DateTime rangeStart,
      required DateTime rangeEnd,
    });
    ```
  - จัดการวันสิ้นเดือน 28/29/30/31 วัน และ Leap Year อย่างแม่นยำ
  - สร้าง Virtual Instance พร้อม Synthetic ID:
    ```dart
    static CalendarEvent createVirtualOccurrence(CalendarEvent master, DateTime targetDate, {bool isCompleted = false}) {
      final dateStr = CalendarMatrixHelper.formatDateKey(targetDate);
      return master.copyWith(
        id: '${master.id}#$dateStr',
        masterEventId: master.id,
        date: targetDate,
        isCompleted: isCompleted,
      );
    }
    ```
- [ ] **Task 2.2: อัปเดต SQL Query ใน `LocalEventDataSource` (ค้นหาข้ามเดือน)** (`lib/features/calendar/data/datasources/local/local_event_datasource.dart`)
  - ปรับปรุง `getEventsForMonth` ให้รองรับทั้ง Regular Events และ Active Recurring Master Events:
    ```sql
    SELECT e.*, c.title AS calendar_name
    FROM calendar_events e
    LEFT JOIN calendars c ON e.calendar_id = c.id
    WHERE e.user_id = ? AND (
      (e.recurrence_type IS NULL AND e.event_date >= ? AND e.event_date < ?)
      OR
      (e.recurrence_type IS NOT NULL AND e.event_date < ? AND (e.recurrence_until IS NULL OR e.recurrence_until >= ?))
    )
    ORDER BY e.event_date ASC, e.start_time ASC
    ```
- [ ] **Task 2.3: ปรับปรุง `EventRepositoryImpl` (Virtual Expansion & Downstream Pull)** (`lib/features/calendar/data/repositories/event_repository_impl.dart`)
  - ใน `loadEventsForMonth(DateTime month)`:
    1. อ่านทั้ง Regular Events และ Recurring Master Events ที่ยังมีผล
    2. อ่านประวัติ `event_completions` ของเดือนนั้น (พร้อม Sync จาก Supabase Cloud หากยังไม่เคยซิงค์ในเซสชัน)
    3. รัน `RecurrenceEngine` เพื่อแตก Virtual Events รายวันลงใน Memory Cache (0ms)
    4. แมปค่า `isCompleted` ให้กับ Virtual Event แต่ละวันตาม completion records
- [ ] **Task 2.4: ระบบติ๊กเสร็จรายวัน + Trigger Gamification EXP**
  - เมธอด `toggleEventCompletion(CalendarEvent event, DateTime targetDate, bool isCompleted)`:
    - ถ้าเป็น Non-recurring Event: อัปเดต `calendar_events.is_completed`
    - ถ้าเป็น Recurring/Virtual Event: เรียก `LocalCompletionDataSource.setCompleted(masterId, dateStr, isCompleted)`
    - เมื่อติ๊กถูก (`isCompleted == true`): เรียก `ref.read(achievementTriggerServiceProvider).triggerCategoryEvaluation('todo')` เพื่อให้ผู้ใช้ได้รับ EXP และประเมินเหรียญรางวัลทันที
    - Invalidate `calendarEventsProvider(targetDate)` และ `eventStoreRevisionProvider`

---

### 🎨 Phase 3: Smart Recurrence UI Widget (Design Spec Implementation)
**เป้าหมาย:** สร้าง UI ในรูปแบบ Dedicated Row สไตล์ Cozy Timber Craft รองรับทั้ง Fast Path และ Progressive Disclosure

- [ ] **Task 3.1: สร้างคอมโพเนนต์ `SmartRecurrenceSelector`** (`lib/core/widgets/event_modal/smart_recurrence_selector.dart`)
  - จัดวางในลักษณะ Compact Bar เฉพาะตัว (ไม่ใช่ป้ายจิ๋วในแถวเวลา) เพื่อป้องกัน RenderFlex Overflow
  - Parameters: `baseDate`, `rule`, `primaryColor`, `onChanged`
- [ ] **Task 3.2: สถานะที่ 1 — Compact Pill / Default State**
  - หน้าตาเริ่มต้น: `[ 🔁 ไม่ทำซ้ำ ⌵ ]`
  - ขอบมน ผิวสัมผัส Cozy อิงตาม `context.colors.surface` และ `context.colors.border`
- [ ] **Task 3.3: สถานะที่ 2 — Quick Tap State (Fast Path)**
  - เมื่อแตะเปิด Menu: แสดงตัวเลือก (ไม่ทำซ้ำ, ทุกวัน, ทุกสัปดาห์, ทุกเดือน, ทุกปี)
  - คำนวณ Smart Default ทันที:
    - เช่น เลือกทุกสัปดาห์ ➔ `[ 🔁 ทุกวันศุกร์ ⌵ ]`
    - เลือกทุกเดือน ➔ `[ 🔁 ทุกวันที่ 2 ⌵ ]`
    - เลือกทุกปี ➔ `[ 🔁 ทุก 2 ต.ค. ⌵ ]`
- [ ] **Task 3.4: สถานะที่ 3 — Chained Expansion State (Progressive Disclosure & Long-Press)**
  - เมื่อเลือกความถี่แล้ว (เช่น ทุกสัปดาห์):
    - ป้ายจะคลี่ลูกศรเชื่อมต่อ `➔` พร้อมแสดง Dropdown ชุดที่ 2 ทันที (หรือเมื่อกดค้าง 300ms + Haptic `mediumImpact`):
      `[ ทุกวันศุกร์ ⌵ ] ➔ [ ตลอดไป ⌵ ]`
    - ตัวเลือกเงื่อนไขสิ้นสุด:
      1. `ตลอดไป` (Default)
      2. `ระบุจำนวนครั้ง` ➔ แสดง Stepper Popup `[ - ] 10 ครั้ง [ + ]`
      3. `จนถึงวันที่...` ➔ เปิด Cupertino 3-Column Thai Date Wheel (พ.ศ.) ล่วงหน้า +1 หรือ +3 เดือน
- [ ] **Task 3.5: สถานะที่ 4 — Collapsed Summary Badge**
  - ป้ายรวมข้อความกระชับ:
    - `🔁 ทุกวันศุกร์ (ตลอดไป)`
    - `🔁 ทุกวันศุกร์ (10 ครั้ง)`
    - `🔁 ทุกวันศุกร์ (ถึง 31 ธ.ค. 69)`

---

### 🔌 Phase 4: Modal Integration, Safety Alert & Sync Integration
**เป้าหมาย:** นำคอมโพเนนต์เข้าประกอบใน Form จริง, ป้องกันบั๊ก All-Day, และเพิ่ม Safety Confirmation Dialog

- [ ] **Task 4.1: ปรับแต่ง `CozyDateTimeBar` (Dedicated Recurrence Row)** (`lib/core/widgets/event_modal/cozy_date_time_bar.dart`)
  - จัดวางแถว Recurrence ไว้ระหว่างแถววันที่และแถวเวลา หรือใต้แถวเวลา:
    - แถวที่ 1: วันที่ + สลับตลอดวัน
    - แถวที่ 2: เวลาเริ่มต้น - สิ้นสุด (ซ่อนเมื่อเปิดตลอดวัน)
    - **แถวที่ 3 (ใหม่): `SmartRecurrenceSelector` (แสดงเสมอ ไม่ถูกซ่อนเมื่อเปิดตลอดวัน)**
  - ลบโค้ดคำนวณระยะเวลาเดิมที่ซ้ำซ้อนออก
- [ ] **Task 4.2: เชื่อมต่อ State ใน `CreateTodoForm`** (`lib/core/widgets/event_modal/create_todo_form.dart`)
  - เพิ่ม State `EventRecurrenceRule _recurrenceRule = EventRecurrenceRule.none();`
  - เมื่อบันทึก `_submit()` นำข้อมูล `_recurrenceRule` ใส่ลงใน `CalendarEvent`
- [ ] **Task 4.3: เชื่อมต่อ State ใน `EventEditForm`** (`lib/core/widgets/event_modal/event_edit_form.dart`)
  - โหลดกติกาเดิมจาก Master Event และรองรับการแก้ไขความถี่
- [ ] **Task 4.4: เพิ่ม Safety Confirmation Dialog เมื่อกดลบกิจกรรมทำซ้ำ**
  - ในหน้ารายละเอียดกิจกรรม / ปฏิทิน เมื่อผู้ใช้กดปุ่มลบกิจกรรมที่มี `event.isRecurring || event.isVirtualOccurrence`:
    - เปิด Cozy Dialog เตือน:
      *"กิจกรรมนี้เกิดขึ้นซ้ำ การลบจะลบกิจกรรมนี้ทุกรอบรวมถึงประวัติการทำเสร็จทั้งหมด ต้องการดำเนินการต่อหรือไม่?"*
    - ปุ่ม: `ยกเลิก` (สีขอบ) / `ลบกิจกรรมทั้งหมด` (สีแดงเตือนภัย)
    - ป้องกันการลบข้อมูลประวัติย้อนหลังโดยไม่ตั้งใจ 100%

---

### 🛡️ Phase 5: Quality Assurance & Edge Cases Testing
**เป้าหมาย:** ตรวจสอบความสมบูรณ์ ทดสอบ Unit/Widget Tests และยืนยัน Zero Issues

- [ ] **Task 5.1: Unit Tests สำหรับ `RecurrenceEngine`** (`test/core/utils/recurrence_engine_test.dart`)
  - ทดสอบ Daily, Weekly, Monthly, Yearly
  - ทดสอบ Limit Count และ Limit Until Date
  - ทดสอบวันสิ้นเดือน (28/29/30/31) และ Leap Year
  - ทดสอบ Synthetic ID generation
- [ ] **Task 5.2: Unit Tests สำหรับ SQLite Migration v4 & Outbox Adapter** (`test/core/database/database_migration_v4_test.dart`)
  - ทดสอบการ Upgrade Database v3 ➔ v4
  - ทดสอบ Partial Index และ Foreign Key CASCADE
  - ทดสอบ `RemoteSyncProcessor` เมื่อได้รับตาราง `event_completions` (ไม่ระเบิด)
- [ ] **Task 5.3: Repository & Multi-Month Query Test** (`test/features/calendar/recurring_event_repository_test.dart`)
  - ทดสอบสร้าง Recurring Event ในเดือน ม.ค. แล้วเปิดดูเดือน ต.ค. ต้องพบ Virtual Events
  - ทดสอบการ Check/Uncheck เฉพาะวัน และการดึงข้อมูล `event_completions`
  - ทดสอบการ Trigger Gamification EXP
- [ ] **Task 5.4: Widget Tests สำหรับ `SmartRecurrenceSelector`** (`test/core/widgets/smart_recurrence_selector_test.dart`)
  - ทดสอบการแสดงผลทั้งแบบ All-Day และแบบระบุเวลาบนหน้าจอแคบ (360dp) ไม่ล้น
  - ทดสอบ Quick Tap และ Dropdown การสิ้นสุด
- [ ] **Task 5.5: Static Analysis & Test Verification**
  - รัน `flutter analyze lib/core lib/features/calendar` ➔ **0 issues**
  - รัน `flutter test` ➔ **100% ผ่านทุกเคส**

---

## ⚠️ 4. การจัดการ Edge Cases สำคัญ (Critical Edge Cases)

| ลำดับ | กรณีที่อาจเกิดปัญหา (Edge Case) | วิธีการจัดการในระบบ (Solution) |
|---|---|---|
| 1 | **วันที่ 31 ของเดือน**<br>(เช่น ทุกวันที่ 31 แต่เดือน ก.พ. มี 28 วัน) | ปรับเป็น **วันสุดท้ายของเดือนนั้นๆ** อัตโนมัติ (28/29 ก.พ. หรือ 30 เม.ย.) ป้องกันกิจกรรมตกหล่น |
| 2 | **ปีอธิกสุรทิน (29 ก.พ.)** | สำหรับทำซ้ำรายปี หากรอบถัดไปไม่ใช่ปีอธิกสุรทิน ให้ปัดลงเป็น 28 ก.พ. ตามมาตรฐานสากล |
| 3 | **กิจกรรมที่สร้างในอดีต ข้ามมายังเดือนปัจจุบัน** | ใช้ SQL Query แบบ Or-Condition ดึง Master Events ที่สร้างในอดีตแต่ยังไม่หมดอายุมาขยาย Virtual Events ได้ถูกต้อง |
| 4 | **การลบ Master Event** | มี Confirmation Dialog เตือนผู้ใช้ก่อนลบ และใช้ `ON DELETE CASCADE` ล้าง `event_completions` สะอาดหมดจด |
| 5 | **Duplicate Widget Key ใน Flutter** | กำหนด Synthetic ID `${master.id}#${dateStr}` ทำให้ Key ไม่ซ้ำกันใน Widget Tree |
| 6 | **Outbox Sync กับตารางที่ไม่มี `user_id`** | ปรับ `RemoteSyncProcessor` ให้มีเงื่อนไขยกเว้นสำหรับ `event_completions` ป้องกัน Supabase HTTP 400 |

---

## 🏆 5. เกณฑ์การยอมรับ (Acceptance Criteria & Definition of Done)

1. ✅ **UI Fidelity & Accessibility**: หน้าตา Cozy Timber Craft ครบทุกสถานะ มี Dedicated Row ไม่ถูกซ่อนเมื่อเปิด All-Day และไม่เกิด RenderFlex Overflow บนหน้าจอแคบ 360dp
2. ✅ **Zero Crash & Reliable Sync**: Outbox Sync ระบายข้อมูล `calendar_events` และ `event_completions` ขึ้น Supabase ได้ราบรื่น 100% ปราศจาก HTTP 400
3. ✅ **Multi-Month Virtual Expansion**: ดึงกิจกรรมทำซ้ำข้ามเดือนได้ถูกต้อง 100% แม้ Master Event จะถูกสร้างไว้หลายเดือนก่อนหน้า
4. ✅ **Data Safety & Gamification**: มี Confirmation Alert ป้องกันการลบข้อมูล และผู้ใช้ได้รับ EXP เสมอเมื่อติ๊กงานซ้ำสำเร็จ
5. ✅ **Quality Gates**: โค้ดทั้งหมดผ่าน `flutter analyze` 0 issues และรัน `flutter test` ผ่าน 100% ปราศจาก TODO ค้าง
