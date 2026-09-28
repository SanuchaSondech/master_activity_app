# 🔍 Refactoring Plan — MasterActivityApp
**จาก: Reviewer (05) | วันที่: 2026-09-28**
**ขอบเขต: สำรวจทั้งโปรเจกต์ `lib/` → จัดลำดับความสำคัญสิ่งที่ต้องแก้ไข**

---

## สารบัญ

1. [ภาพรวมสถานะปัจจุบัน](#1-ภาพรวม)
2. [🔴 ปัญหาระดับ Critical — ต้องแก้ก่อน](#2-critical)
3. [🟡 ปัญหาระดับ Medium — แก้ในรอบถัดไป](#3-medium)
4. [🟢 สิ่งที่ดีอยู่แล้ว — รักษาไว้](#4-good)
5. [แผนผัง Dependency ที่ควรเป็น](#5-dependency-map)

---

## 1. ภาพรวม {#1-ภาพรวม}

| ตัวชี้วัด | ค่า |
|---|---|
| จำนวนไฟล์ `.dart` ทั้งหมด | ~71 ไฟล์ |
| ไฟล์ที่ใหญ่เกิน 500 บรรทัด (God Class) | **4 ไฟล์** |
| ไฟล์ที่ใช้ hardcode `Color(0xFF...)` ใน Presentation | **~15 ไฟล์** |
| Interface ที่รับผิดชอบเกิน 1 entity | **2 ไฟล์** |
| Model ที่ยังไม่พร้อมต่อ DB | **1 ไฟล์** |

```mermaid
flowchart TD
    A["lib/"] --> B["app/"]
    A --> C["core/"]
    A --> D["features/"]
    C --> C1["models/"]
    C --> C2["theme/"]
    C --> C3["widgets/"]
    C --> C4["services/"]
    C --> C5["database/"]
    C --> C6["network/"]
    D --> D1["auth/"]
    D --> D2["calendar/"]
    D2 --> D2a["data/"]
    D2 --> D2b["domain/"]
    D2 --> D2c["presentation/"]

    style A fill:#FFF3B0,stroke:#4A3E00
    style C fill:#D8E2DC,stroke:#1B4332
    style D fill:#BEE1E6,stroke:#1D3557
```

---

## 2. 🔴 ปัญหาระดับ Critical — ต้องแก้ก่อน {#2-critical}

### 2.1 ✅ [DONE - Phase 2] God Class — ไฟล์ใหญ่เกินไป ดีบักยาก ขยายไม่ได้

> **ปัญหา:** ไฟล์เดียวรับผิดชอบหลายหน้าที่ ทำให้:
> - ดีบักต้องสแกนหลายร้อยบรรทัด
> - แก้ส่วนหนึ่งแล้วส่วนอื่นพังตาม
> - ไม่สามารถ reuse ส่วนย่อยได้

| ไฟล์ | ขนาด | ปัญหา | วิธีแก้ |
|---|---|---|---|
| [event_detail_card_content.dart](file:///C:/MyGame/MasterActivityApp/lib/core/widgets/event_modal/event_detail_card_content.dart) | **30KB / ~780 บรรทัด** | รวมทั้ง UI แสดงผล, edit mode, form validation, color/icon picker, save/delete logic ไว้ในไฟล์เดียว | แยกเป็น: `EventDetailDisplay`, `EventEditForm`, `EventFormController` |
| [core_master_calendar.dart](file:///C:/MyGame/MasterActivityApp/lib/core/widgets/master_calendar/core_master_calendar.dart) | **26KB / ~626 บรรทัด** | รวม matrix rendering, day cell, selection animation, circular reveal, focus mode, gesture handling | แยก `DayCellWidget`, `SelectionFrameOverlay`, `CircularRevealTransition` ออกเป็นไฟล์แยก |
| [login_view.dart](file:///C:/MyGame/MasterActivityApp/lib/features/auth/presentation/views/login_view.dart) | **25KB / ~650 บรรทัด** | รวม castle layout, form state, animation, auth flow, navigation | แยก auth logic ไปใช้ `AuthNotifier` (Riverpod), view เหลือแค่ UI shell |
| [create_todo_form.dart](file:///C:/MyGame/MasterActivityApp/lib/core/widgets/event_modal/create_todo_form.dart) | **18KB / ~470 บรรทัด** | ซ้ำกับ `event_detail_card_content.dart` ทั้ง color picker, icon picker, category selector | Extract shared form components ไปเป็น reusable widgets |

> [!CAUTION]
> `event_detail_card_content.dart` (780 บรรทัด) คือไฟล์ที่ใหญ่ที่สุดในโปรเจกต์ — ถ้าจะเพิ่มฟีเจอร์ event ใดๆ ในอนาคต จะต้องแก้ไฟล์นี้ทุกครั้ง ความเสี่ยงสูงมาก

---

### 2.2 ✅ [DONE - Phase 1] Repository Interface กว้างเกินไป — ขยาย Feature แล้วพัง

> **ปัญหา:** `CalendarRepository` interface เดียวรับผิดชอบ 3 entity (Event, Shelf, Focus)
> เมื่อเพิ่ม method ใหม่ใน interface → ต้องแก้ implementation ทุกตัว → regression risk สูง

**ปัจจุบัน (❌ ผิด):**
```
CalendarRepository (1 interface)
  ├── getEventsForDate()
  ├── addEvent() / deleteEvent() / updateEvent()
  ├── getShelfCalendars()
  ├── addShelfCalendar() / updateShelfCalendar() / deleteShelfCalendar()
  ├── getFocusElements()
  └── saveFocusElement() / deleteFocusElement()
```

**ที่ควรเป็น (✅ แยก):**
```
EventRepository        →  EventRepositoryImpl
ShelfRepository        →  ShelfRepositoryImpl
FocusRepository        →  FocusRepositoryImpl
SyncService            →  SyncServiceImpl (ใช้ทั้ง 3 repo ข้างบน)
```

> [!IMPORTANT]
> เมื่อแยกแล้ว ดีบัก Event ดูแค่ `EventRepository` + `EventRepositoryImpl` จบ
> ไม่ต้องสแกน CalendarRepositoryImpl 400+ บรรทัดเพื่อหา method ที่ต้องการ

---

### 2.3 ✅ [DONE - Phase 1] Auth ไม่มี Abstract Interface

| ไฟล์ | ปัญหา |
|---|---|
| [auth_repository.dart](file:///C:/MyGame/MasterActivityApp/lib/features/auth/domain/repositories/auth_repository.dart) | เป็น concrete class ตรง ไม่มี abstract contract |

Calendar feature มี `abstract CalendarRepository` → `CalendarRepositoryImpl` ✅
แต่ Auth feature ไม่มี — ไม่สามารถ mock ได้ตอนเทสต์ ไม่สามารถ swap implementation ได้

**วิธีแก้:** สร้าง `abstract class AuthRepository` → `AuthRepositoryImpl extends AuthRepository`

---

### 2.4 `PostitNote` Model ไม่พร้อมต่อ DB

| ไฟล์ | ปัญหา |
|---|---|
| [postit_note_model.dart](file:///C:/MyGame/MasterActivityApp/lib/core/models/postit_note_model.dart) | ไม่มี `toMap()` / `fromMap()`, ไม่มี `userId`, ไม่มี `updatedAt` |

Model นี้ถูกใช้ใน `diary_postit_modal.dart` และ `focus_toolbox_dock.dart`
แต่ไม่สามารถ serialize ลง SQLite หรือ Supabase ได้เลย

**วิธีแก้:** Rewrite ให้ align กับ ERD ตาราง `focus_elements` หรือสร้างตาราง `diary_posts` ใหม่สำหรับ Sprint 3

---

### 2.5 ✅ [DONE - Phase 1] Dependency Direction ผิด — Core นำเข้า Features

| ไฟล์ | ปัญหา |
|---|---|
| [calendar_workspace_viewport.dart](file:///C:/MyGame/MasterActivityApp/lib/core/widgets/master_calendar/calendar_workspace_viewport.dart) | `core/widgets/` import จาก `features/calendar/presentation/widgets/` |

```mermaid
flowchart LR
    F["features/calendar/"] -->|✅ ถูกต้อง| C["core/widgets/"]
    C -->|❌ ผิดทิศทาง| F

    style C fill:#D8E2DC,stroke:#1B4332
    style F fill:#FFD6BA,stroke:#592500
```

> **หลักการ:** `core/` ไม่ควรรู้จัก `features/` เลย — ทิศทางต้องเป็น features → core เท่านั้น

**วิธีแก้:**
- ย้าย `CalendarWorkspaceViewport` ไปอยู่ใน `features/calendar/presentation/widgets/`
- หรือทำให้มันรับ child widgets ผ่าน parameter แทน import ตรง

---

## 3. 🟡 ปัญหาระดับ Medium — แก้ในรอบถัดไป {#3-medium}

### 3.1 Hardcoded Colors ทั่วทั้งโปรเจกต์ (TECH-DEBT-01)

> **ไฟล์ที่พบ:** ~15 ไฟล์ใน `core/widgets/` และ `features/calendar/presentation/widgets/`

ตัวอย่างที่พบบ่อยที่สุด:
```dart
Color(0xFFE07A5F)  // → ควรเป็น AppColors.primary หรือ theme.primary
Color(0xFF3D405B)  // → ควรเป็น AppColors.textPrimary
Color(0xFFE5DDD3)  // → ควรเป็น AppColors.border
Color(0xFFF0ECE3)  // → ควรเป็น AppColors.divider (ยังไม่มี token)
Color(0xFFD64545)  // → ควรเป็น AppColors.error หรือ AppColors.danger
Color(0xFFC7BEB5)  // → ควรเป็น AppColors.textDisabled (ยังไม่มี token)
```

**ไฟล์ที่หนักที่สุด:**
| ไฟล์ | จำนวน hardcode Color โดยประมาณ |
|---|---|
| `diary_postit_modal.dart` | ~25 จุด |
| `edit_calendar_modal.dart` | ~20 จุด |
| `core_master_calendar.dart` | ~10 จุด |
| `event_detail_card_content.dart` | ~15 จุด |
| `create_todo_form.dart` | ~10 จุด |

**วิธีแก้:** เพิ่ม token ใน `AppColors` สำหรับสีที่ขาด (`divider`, `textDisabled`, `danger`) แล้ว Find & Replace ทั้งโปรเจกต์

---

### 3.2 ✅ [DONE - Phase 1] Duplicated Logic — `parseColor` / `colorToHex`

ฟังก์ชันแปลง `String` → `Color` และกลับกัน ถูกเขียนซ้ำใน **3 ที่**:
- `calendar_event_model.dart`
- `focus_canvas_element_model.dart`
- `calendar_shelf.dart` (`CalendarShelfItem`)

**วิธีแก้:** สร้าง `lib/core/utils/color_utils.dart`
```dart
abstract class ColorUtils {
  static Color parse(dynamic val, {Color fallback = const Color(0xFFE07A5F)}) { ... }
  static String toHex(Color color) { ... }
}
```

---

### 3.3 ✅ [DONE - Phase 3] Singleton ใน Core Widget

| ไฟล์ | Singleton ที่ใช้ |
|---|---|
| `core_master_calendar.dart` (L337) | `HolidayService.instance` |
| `master_calendar.dart` (feature) | `HolidayService.instance` |

**วิธีแก้:** สร้าง `holidayServiceProvider` ใน Riverpod แล้วส่งข้อมูลผ่าน parameter เหมือนที่ทำกับ `getEventsForDate`

---

### 3.4 `CalendarShelfItem` อยู่ผิดที่

`CalendarShelfItem` (Data Model) ถูกนิยามใน `core/widgets/mini_calendar_on_shelf/calendar_shelf.dart` (Widget file)

**วิธีแก้:** ย้ายไปที่ `lib/core/models/calendar_shelf_item.dart`

---

### 3.5 ✅ [DONE - Phase 3] `AppDatabase` — ไม่มี Migration Strategy

| ปัญหา | ผลกระทบ |
|---|---|
| ไม่มี `onUpgrade` callback | เมื่อเพิ่มตารางใหม่ (เช่น `diary_posts`) แอปที่ installed อยู่จะ crash |
| ทุกตาราง SQL อยู่ใน method เดียว | เพิ่ม feature ใหม่ต้องแก้ไฟล์นี้ทุกครั้ง |

**วิธีแก้:** ใช้ version-based migration:
```dart
_onUpgrade(Database db, int oldVersion, int newVersion) async {
  if (oldVersion < 2) { /* เพิ่มตาราง diary_posts */ }
  if (oldVersion < 3) { /* เพิ่มตาราง vote_rooms */ }
}
```

---

### 3.6 ✅ [DONE - Phase 3] Providers ทุกตัวอยู่ในไฟล์เดียว

`calendar_providers.dart` มี 9 providers — เมื่อ feature โตขึ้นจะหาลำบาก

**วิธีแก้:** แยกตาม concern:
```
presentation/providers/
├── event_providers.dart       (3 providers)
├── shelf_providers.dart       (2 providers)
├── focus_providers.dart       (2 providers)
└── sync_providers.dart        (2 providers)
```

---

### 3.7 DiaryPostitModal ไม่ใช้ Riverpod

`diary_postit_modal.dart` เป็น `StatefulWidget` ธรรมดา — ไม่มี repository, ไม่มี persistence
สร้าง `PostitNote` แต่ไม่บันทึกลงที่ไหนเลย

**วิธีแก้:** แปลงเป็น `ConsumerStatefulWidget` + ใช้ `FocusRepository` (เมื่อแยกแล้ว)

---

### 3.8 `LoginView` ไม่ใช้ Riverpod สำหรับ Auth

สร้าง `AuthRepository()` ตรงใน Widget แทนที่จะใช้ Provider

**วิธีแก้:** สร้าง `authRepositoryProvider` + `AuthNotifier extends AsyncNotifier`

---

## 4. 🟢 สิ่งที่ดีอยู่แล้ว — รักษาไว้ {#4-good}

| สิ่งที่ดี | ไฟล์ |
|---|---|
| ✅ `Result<T>` sealed class สำหรับ error handling | `core/utils/result.dart` |
| ✅ `Failure` hierarchy ชัดเจน | `core/errors/failures.dart` |
| ✅ `NetworkInfo` สะอาด แยกหน้าที่ชัด | `core/network/network_info.dart` |
| ✅ `CalendarStyle` enum เรียบง่าย | `core/models/calendar_style.dart` |
| ✅ `Holiday` model สะอาด | `core/models/holiday_model.dart` |
| ✅ Local/Remote DataSource แยกชั้น | `calendar/data/datasources/local/`, `remote/` |
| ✅ Offline-First pattern ถูกต้อง | `calendar_repository_impl.dart` |
| ✅ Theme system มี OOP base class | `app_atmosphere_theme.dart` |
| ✅ Routes config สะอาด | `app/routes.dart` |
| ✅ `app.dart` thin shell | `app/app.dart` |

---

## 5. แผนผัง Dependency ที่ควรเป็น {#5-dependency-map}

```mermaid
flowchart TD
    subgraph APP["🏠 app/"]
        APP_DART["app.dart"]
        ROUTES["routes.dart"]
        MAIN["main.dart"]
    end

    subgraph FEATURES["🎯 features/"]
        subgraph AUTH["auth/"]
            AUTH_REPO_I["domain: AuthRepository ← abstract"]
            AUTH_REPO["data: AuthRepositoryImpl"]
            AUTH_VIEW["presentation: views + widgets"]
            AUTH_PROV["presentation: providers"]
        end
        subgraph CAL["calendar/"]
            subgraph CAL_DOMAIN["domain/"]
                EVT_REPO_I["EventRepository ← abstract"]
                SHELF_REPO_I["ShelfRepository ← abstract"]
                FOCUS_REPO_I["FocusRepository ← abstract"]
            end
            subgraph CAL_DATA["data/"]
                EVT_REPO["EventRepositoryImpl"]
                SHELF_REPO["ShelfRepositoryImpl"]
                FOCUS_REPO["FocusRepositoryImpl"]
                SYNC["SyncService"]
                DS_LOCAL["local datasources"]
                DS_REMOTE["remote datasources"]
            end
            subgraph CAL_PRES["presentation/"]
                CAL_PROV["providers/"]
                CAL_VIEW["views/"]
                CAL_WIDGETS["widgets/"]
            end
        end
    end

    subgraph CORE["🧱 core/"]
        MODELS["models/"]
        THEME["theme/"]
        UTILS["utils/"]
        DB["database/"]
        NET["network/"]
        ERRORS["errors/"]
        CORE_W["widgets/ — Pure UI only"]
    end

    FEATURES -->|import| CORE
    CORE_W -.->|❌ ห้ามนำเข้า| FEATURES

    EVT_REPO --> DS_LOCAL
    EVT_REPO --> DS_REMOTE
    SYNC --> EVT_REPO
    SYNC --> SHELF_REPO
    SYNC --> FOCUS_REPO

    CAL_PROV --> EVT_REPO_I
    CAL_PROV --> SHELF_REPO_I
    CAL_PROV --> FOCUS_REPO_I
    CAL_VIEW --> CAL_PROV

    style CORE fill:#D8E2DC,stroke:#1B4332
    style FEATURES fill:#BEE1E6,stroke:#1D3557
    style APP fill:#FFF3B0,stroke:#4A3E00
```

---

## ลำดับความสำคัญในการ Refactor

| ลำดับ | งาน | เหตุผล | สถานะ |
|---|---|---|---|
| **1** | แยก `CalendarRepository` → 3 repository (Event, Shelf, Focus) + SyncService | ลดความซับซ้อนของ data layer ทั้งหมด ทำให้ดีบักง่าย | ✅ [DONE - Phase 1] |
| **2** | แยก `event_detail_card_content.dart` (780 บรรทัด) → 3 ไฟล์ | ไฟล์ใหญ่ที่สุดในโปรเจกต์ ต้องแตะทุกครั้งที่แก้ event | ⏳ Phase 2 |
| **3** | แยก `core_master_calendar.dart` (626 บรรทัด) → 4 ไฟล์ | หัวใจของแอป ถ้าพังคือแอปทั้งหมดพัง | ⏳ Phase 2 |
| **4** | ย้าย `CalendarWorkspaceViewport` ออกจาก core (แก้ dependency direction) | Core ห้ามนำเข้า Features | ✅ [DONE - Phase 1] |
| **5** | สร้าง `color_utils.dart` + ย้าย `CalendarShelfItem` ไป `models/` | ลด code duplication | ✅ [DONE - Phase 1] |
| **6** | เพิ่ม token สีที่ขาดใน `AppColors` + Replace hardcode ทั้งโปรเจกต์ | ทำให้เปลี่ยนธีมได้จากจุดเดียว | ⏳ Phase 4 |
| **7** | สร้าง abstract `AuthRepository` + `authRepositoryProvider` | ทำให้ Auth testable และ consistent กับ Calendar | ✅ [DONE - Phase 1] |
| **8** | Rewrite `PostitNote` model ให้ align กับ ERD | เตรียมพร้อม Sprint 3 (Diary) | ✅ [DONE - Phase 1] Deprecated & unified to FocusCanvasElement |
| **9** | เพิ่ม DB migration strategy (`onUpgrade`) | ป้องกัน crash เมื่อ update app ที่ installed อยู่ | ✅ [DONE - Phase 3] |
| **10** | แยก `calendar_providers.dart` → 4 ไฟล์ตาม concern | หาง่าย ดีบักง่าย | ✅ [DONE - Phase 3] |

> [!NOTE]
> ลำดับนี้เรียงตามผลกระทบต่อการขยาย feature ในอนาคต — **ข้อ 1-4 ควรทำก่อนเริ่ม Sprint ใหม่**
> ข้อ 5-10 สามารถทำควบคู่หรือเมื่อแตะไฟล์นั้นๆ อยู่แล้ว

---

## 6. ปัญหาเชิงลึกเพิ่มเติมจากการตรวจสอบรอบ 2 {#6-deep-dive}

### 6.1 ✅ [DONE - Phase 1] 🔴 Systemic Dependency Inversion — `CalendarShelfItem` อยู่ผิดที่ทั้งระบบ

`CalendarShelfItem` (Data Model) ถูกนิยามใน `core/widgets/mini_calendar_on_shelf/calendar_shelf.dart`
ส่งผลให้ **ทั้ง 5 ไฟล์ข้ามชั้น** ต้อง import Widget เข้ามาใน Domain/Data:

| ไฟล์ที่ import ผิดทิศทาง | ชั้น |
|---|---|
| `calendar_repository.dart` (Domain) | 🔴 Domain import Widget |
| `calendar_repository_impl.dart` (Data) | 🔴 Data import Widget |
| `calendar_local_datasource.dart` (Data) | 🔴 Data import Widget |
| `calendar_remote_datasource.dart` (Data) | 🔴 Data import Widget |
| `calendar_providers.dart` (Presentation) | 🟡 Presentation import Widget (ปกติ) |

**แก้:** ย้าย `CalendarShelfItem` ไป `lib/core/models/calendar_shelf_item_model.dart` → import ถูกทิศทางทั้งระบบ

---

### 6.2 ✅ [DONE - Phase 1] 🔴 `FocusCanvasRepository` อยู่ในไฟล์ Model

[focus_canvas_element_model.dart](file:///C:/MyGame/MasterActivityApp/lib/core/models/focus_canvas_element_model.dart) — ไฟล์เดียวบรรจุทั้ง:
- `enum FocusElementType`
- `class FocusCanvasElement` (Model)
- `class FocusCanvasRepository` (Static In-Memory Storage)

**ปัญหา:**
- Model file ไม่ควรมี Repository logic
- `FocusCanvasRepository` ใช้ `static Map` (Global Mutable State) → test ข้ามกัน, leak ข้ามบัญชี
- `calendar_diary_focus_view.dart` เรียก `FocusCanvasRepository.saveElements()` โดยตรงจาก UI

**แก้:** ลบ `FocusCanvasRepository` ออกจาก model file → ใช้ `FocusRepository` + Riverpod แทน

---

### 6.3 ✅ [DONE - Phase 1] 🟡 `PostitNote` vs `FocusCanvasElement` — Legacy Duplicate

| เปรียบเทียบ | `PostitNote` | `FocusCanvasElement` |
|---|---|---|
| `toMap()` / `fromMap()` | ❌ ไม่มี | ✅ มี |
| `userId` | ❌ ไม่มี | ✅ มี |
| Repository | Static Map (String key) | Static Map (int key) |
| ใช้จริงใน UI | `focus_toolbox_palette.dart` | `calendar_diary_focus_view.dart` |

`PostitNote` คือ legacy duplicate ที่ซ้ำซ้อน → **ลบทิ้ง** แล้วใช้ `FocusCanvasElement` ตัวเดียว

---

### 6.4 ✅ [DONE - Phase 1] 🟡 `Holiday.fromJson()` / `toJson()` — Asymmetric Serialization Bug

```dart
// toJson() บันทึก:
'isOfficial': isOfficial   // ← เก็บ bool

// fromJson() อ่าน:
json['types'] != null && (json['types'] as List).contains('Public')  // ← อ่าน list
```

**ผลกระทบ:** บันทึกลง local cache ด้วย `toJson()` → อ่านกลับด้วย `fromJson()` → `isOfficial` กลายเป็น `false` เสมอ

---

### 6.5 ✅ [DONE - Phase 3] 🟡 `AppDatabase` — ขาด Foreign Key Constraints จริง และ Migration Strategy
เพิ่ม `onUpgrade` migration callback และตาราง subscription_plans / user_subscriptions รองรับ schema versioning

---

### 6.6 ✅ [DONE - Phase 3] 🟡 `routes.dart` — GoRouter Re-creation Bug

```dart
ref.watch(authRefreshListenableProvider); // ฟังเฉพาะ Listenable
// ใน redirect callback:
ref.read(isAuthenticatedProvider);       // อ่าน lazy เมื่อเกิด redirect
ref.read(isPasswordRecoveryFlowProvider); // ไม่สร้าง GoRouter ใหม่ทั้ง instance
```

`GoRouter` มี `refreshListenable` อยู่แล้ว — ไม่ recreate ทั้ง instance ส่งผลให้ Navigation History คงอยู่ ไม่กระพริบ

---

### 6.7 ✅ [DONE - Phase 1] 🟡 `auth_repository.dart` — Domain + Implementation ปนกัน

ไฟล์เดียวใน `domain/repositories/` บรรจุทั้ง:
- `abstract class AuthRepository` (interface)
- `class AuthRepositoryImpl implements AuthRepository` (concrete + import Supabase SDK)

**แก้:** ย้าย `AuthRepositoryImpl` ไป `data/repositories/auth_repository_impl.dart`

---

### 6.8 ✅ [DONE - Phase 3] 🟡 Silent Error Swallowing ใน Providers

`ShelfCalendarsNotifier` ใน `shelf_providers.dart`:
ทำ Optimistic Rollback และบันทึก Error Log เมื่อ Repository ทำงานผิดพลาด ป้องกันข้อมูลลวงบน UI

---

### 6.9 🟡 Revision Bumping Anti-Pattern

ใช้ `eventStoreRevisionProvider.notifier.state++` กระจายอยู่ใน **4+ ไฟล์** เพื่อกระตุ้น re-fetch

ปัญหา: ลืม bump = UI ไม่อัปเดต, bump ซ้ำ = re-fetch เกินจำเป็น

**แก้ในอนาคต:** ย้ายไปใช้ `AsyncNotifier` จัดการ event list state โดยตรง — ไม่ต้อง manual revision counter

---

## สรุปจำนวนปัญหาทั้งหมด

| ระดับ | จำนวน | ตัวอย่าง |
|---|---|---|
| 🔴 Critical | **7** | God Class ×4, CalendarShelfItem dependency inversion, Auth ไม่มี interface, PostitNote ไม่พร้อม DB |
| 🟡 Medium | **12** | Hardcoded colors, duplicated logic, singleton in core, Holiday serialization bug, GoRouter bug, silent error swallowing |
| 🟢 Good (รักษาไว้) | **10** | Result pattern, Failure hierarchy, DataSource separation, Offline-first, Theme OOP base |

---

## 7. 🎨 แผนปรับโครงสร้าง Theme System — รองรับ Multi-Theme + Light/Dark + JSON-Driven {#7-theme}

### 7.1 วิเคราะห์สถานะปัจจุบัน (Current State Analysis)

#### ❌ ปัญหาที่พบ:

```mermaid
flowchart TD
    subgraph CURRENT["ปัจจุบัน (❌ มีปัญหา)"]
        BC["BasicColors<br/>static const ×35+<br/>ฮาร์ดโค้ดตายตัว"]
        AC["AppColors<br/>typedef = BasicColors<br/>แค่ alias"]
        AAT["AppAtmosphereTheme<br/>abstract class<br/>import คลาสลูกเข้ามาเอง!"]
        TT["TerracottaTheme"]
        ST["SageTheme"]
        SKT["SkyBlueTheme"]
        
        AC -->|"ชี้ตรง"| BC
        AAT -->|"🔴 circular"| TT
        AAT -->|"🔴 circular"| ST
        AAT -->|"🔴 circular"| SKT
        
        W1["Widget A"] -->|"AppColors.woodDark"| BC
        W2["Widget B"] -->|"AppColors.primary"| BC
    end
    
    style BC fill:#FFD6BA,stroke:#592500
    style AC fill:#FFD6BA,stroke:#592500
    style AAT fill:#FFD6BA,stroke:#592500
```

| ปัญหา | ไฟล์ | ผลกระทบ |
|---|---|---|
| **1. `BasicColors` เป็น `static const` ทั้งหมด** | `basic_colors.dart` | Widget เรียก `AppColors.woodDark` ได้ค่าเดิมตลอด → **เปลี่ยนธีมแล้ว UI ไม่เปลี่ยนตาม** |
| **2. ไม่มีแนวคิด Light/Dark** | `basic_colors.dart` | มี `bgLight` กับ `bgDark` แยก แต่ Widget ต้อง if/else เองทุกที่ |
| **3. `AppAtmosphereTheme` import คลาสลูก** | `app_atmosphere_theme.dart` L3-5 | Circular dependency: แม่รู้จักลูก → เพิ่มธีมใหม่ต้องแก้แม่ |
| **4. `AppColors` เป็น typedef → `BasicColors`** | `app_colors.dart` | Widget ทุกตัวผูกกับ `static const` → ไม่ reactive ต่อการเปลี่ยนธีม |
| **5. `theme_provider` ไม่เซฟค่า** | `theme_provider.dart` | ปิด-เปิดแอป → ธีมรีเซ็ตกลับ Terracotta |
| **6. สี Atmosphere (primary, dark, accent) ไม่ถูกใช้จริง** | ทุก Widget | Widget เรียก `AppColors.terracotta` ตรง ไม่ผ่าน `theme.primary` → เปลี่ยนธีมเป็น Sage แต่สียังเป็น Terracotta |

#### 🟢 สิ่งที่ดีอยู่แล้ว — ให้เก็บไว้:

| สิ่งที่ดี | เหตุผล |
|---|---|
| `AppAtmosphereTheme` abstract class บังคับ contract | OOP ถูกต้อง — extend แล้วไม่หลุด |
| `toThemeData()` สร้าง Material 3 ThemeData | ใช้งานได้ดี รองรับ light/dark |
| `lerp()` สำหรับ animation เปลี่ยนธีม | สมูทแอนิเมชันพร้อมใช้ |
| Cat mascot tokens | เอกลักษณ์ของแอป — เก็บไว้ |

---

### 7.2 โครงสร้างใหม่ที่เสนอ (Proposed Architecture)

#### แนวคิดหลัก:
> **Widget เรียกสีผ่าน `AppTheme.of(context).colorName`**
> ไม่ใช้ `AppColors.colorName` (static const) อีกต่อไป
> โหมด Light/Dark ถูกจัดการโดย `ThemeMode` controller แยก

```mermaid
flowchart TD
    subgraph NEW["โครงสร้างใหม่ (✅)"]
        subgraph CONTRACT["Abstract Contract"]
            ATC["abstract class AppThemeColors<br/>───────────<br/>Color get background<br/>Color get surface<br/>Color get primary<br/>Color get woodDark<br/>Color get woodWarm<br/>Color get buttonPrimary<br/>Color get textPrimary<br/>... (ครบทุกสี)"]
        end
        
        subgraph CONCRETE["Concrete Implementations"]
            BL["BasicLightColors<br/>extends AppThemeColors"]
            BD["BasicDarkColors<br/>extends AppThemeColors"]
            TL["TerracottaLightColors<br/>extends AppThemeColors"]
            TD2["TerracottaDarkColors<br/>extends AppThemeColors"]
            JL["JSON-loaded theme<br/>extends AppThemeColors"]
        end
        
        subgraph BUNDLE["Theme Bundle"]
            TB["class AppThemeBundle<br/>───────────<br/>AppThemeColors light<br/>AppThemeColors dark<br/>CatMascotTokens cat<br/>String key, name"]
        end
        
        subgraph REGISTRY["Theme Registry"]
            TR["class ThemeRegistry<br/>───────────<br/>scanJsonFolder()<br/>getBundle(key)<br/>List allBundles"]
        end
        
        subgraph PROVIDER["Riverpod Provider"]
            TP["appThemeProvider<br/>───────────<br/>currentBundle<br/>currentMode (light/dark)<br/>→ resolvedColors"]
            RC["resolvedColorsProvider<br/>= bundle.light หรือ bundle.dark<br/>ตาม currentMode"]
        end
        
        ATC --> BL
        ATC --> BD
        ATC --> TL
        ATC --> TD2
        ATC --> JL
        
        BL --> TB
        BD --> TB
        TR --> TB
        
        TB --> TP
        TP --> RC
        
        W["Widget"] -->|"AppTheme.of(context).woodDark"| RC
    end
    
    style CONTRACT fill:#D8E2DC,stroke:#1B4332
    style CONCRETE fill:#BEE1E6,stroke:#1D3557
    style BUNDLE fill:#FFF3B0,stroke:#4A3E00
    style REGISTRY fill:#FFD6BA,stroke:#592500
```

---

### 7.3 รายละเอียดแต่ละชั้น

#### ชั้นที่ 1: Abstract Contract — `AppThemeColors`

ไฟล์: `lib/core/theme/base/app_theme_colors.dart`

```dart
/// สัญญาบังคับ — ธีมทุกตัวต้อง implement สีครบทุก token
abstract class AppThemeColors {
  const AppThemeColors();

  // --- Background & Surfaces ---
  Color get background;       // พื้นหลังหน้าจอ
  Color get surface;          // พื้นผิวการ์ด
  Color get surfaceVariant;   // พื้นผิวรอง
  Color get border;           // เส้นขอบ
  Color get divider;          // เส้นคั่น

  // --- Typography ---
  Color get textPrimary;
  Color get textSecondary;
  Color get textHint;
  Color get textMuted;

  // --- Brand / Primary ---
  Color get primary;          // สีหลัก (เปลี่ยนตามธีม)
  Color get primaryDark;      // สีหลักเข้ม
  Color get secondary;        // สีรอง
  Color get accent;           // สีเน้น

  // --- Storybook Architecture ---
  Color get woodDark;
  Color get woodFrame;
  Color get woodWarm;
  Color get woodMuted;
  Color get wallPaper;
  Color get brassGold;
  Color get butterToast;
  Color get stoneBase;
  Color get stoneDark;

  // --- Semantic ---
  Color get success;
  Color get warning;
  Color get error;
  Color get errorLight;

  // --- Button ---
  Color get buttonPrimary;       // พื้นหลังปุ่มหลัก
  Color get buttonPrimaryText;   // ตัวอักษรบนปุ่มหลัก
  Color get buttonSecondary;
  Color get buttonDanger;

  // --- Post-it (ค่าคงที่ข้ามธีมได้ หรือ override ได้) ---
  Color get postitYellow;
  Color get postitPink;
  Color get postitGreen;
  Color get postitBlue;
  Color get postitPurple;
  // ... text colors ของแต่ละ postit
}
```

> [!IMPORTANT]
> ธีมใหม่ `extends AppThemeColors` → IDE บังคับ implement ครบ → ไม่มีสีหลุด

---

#### ชั้นที่ 2: Concrete Implementations

```
lib/core/theme/
├── base/
│   └── app_theme_colors.dart          ← abstract contract
├── builtin/
│   ├── basic_light_colors.dart        ← ธีมเริ่มต้น (Light)
│   ├── basic_dark_colors.dart         ← ธีมเริ่มต้น (Dark)
│   ├── terracotta_light_colors.dart   ← ธีม Terracotta (Light)
│   └── terracotta_dark_colors.dart    ← ธีม Terracotta (Dark)
├── json/
│   ├── json_theme_loader.dart         ← ตัวโหลด JSON → AppThemeColors
│   └── themes/                        ← โฟลเดอร์เก็บไฟล์ JSON
│       ├── basic.json
│       ├── terracotta.json
│       └── sakura.json               ← เพิ่มธีมใหม่แค่วาง JSON!
├── app_theme_bundle.dart              ← รวม light+dark+cat+metadata
├── theme_registry.dart                ← สแกนและจัดการธีมทั้งหมด
└── theme_provider.dart                ← Riverpod state management
```

---

#### ชั้นที่ 3: Theme Bundle — รวม Light + Dark + Metadata

ไฟล์: `lib/core/theme/app_theme_bundle.dart`

```dart
class AppThemeBundle {
  final String key;           // 'basic', 'terracotta', 'sakura'
  final String name;          // 'ธีมพื้นฐาน', 'Sunset Terracotta'
  final AppThemeColors light; // ชุดสีโหมดสว่าง
  final AppThemeColors dark;  // ชุดสีโหมดมืด
  final CatMascotTokens cat;  // สีน้องแมวประจำธีม

  const AppThemeBundle({
    required this.key,
    required this.name,
    required this.light,
    required this.dark,
    required this.cat,
  });
}
```

---

#### ชั้นที่ 4: JSON Theme Loader — เพิ่มธีมใหม่ไม่ต้องเขียน Dart

**ตัวอย่าง `assets/themes/sakura.json`:**
```json
{
  "key": "sakura",
  "name": "🌸 Sakura Blossom",
  "light": {
    "background": "#FFF5F5",
    "surface": "#FFF0F0",
    "primary": "#F472B6",
    "primaryDark": "#DB2777",
    "woodDark": "#5C3D3D",
    "woodWarm": "#A0756B",
    "textPrimary": "#4A3030",
    "...": "..."
  },
  "dark": {
    "background": "#1A1010",
    "surface": "#2A1818",
    "primary": "#F9A8D4",
    "...": "..."
  },
  "cat": {
    "breed": "Scottish Fold (แมวสก็อต)",
    "fur": "#FECDD3",
    "stripe": "#F472B6",
    "innerEar": "#FFF1F2",
    "nose": "#FB7185",
    "eye": "#3D1520",
    "blush": "#FCA5C1"
  }
}
```

**ตัวโหลด `json_theme_loader.dart`:**
```dart
class JsonThemeLoader {
  /// สแกนโฟลเดอร์ assets/themes/ แล้วโหลดทุก .json เป็น AppThemeBundle
  static Future<List<AppThemeBundle>> loadAll() async {
    final manifest = await rootBundle.loadString('AssetManifest.json');
    final assets = (json.decode(manifest) as Map<String, dynamic>)
        .keys
        .where((k) => k.startsWith('assets/themes/') && k.endsWith('.json'));
    
    return Future.wait(assets.map(_loadBundle));
  }
  
  static Future<AppThemeBundle> _loadBundle(String assetPath) async {
    final raw = await rootBundle.loadString(assetPath);
    final map = json.decode(raw) as Map<String, dynamic>;
    return AppThemeBundle(
      key: map['key'],
      name: map['name'],
      light: JsonThemeColors.fromMap(map['light']),
      dark: JsonThemeColors.fromMap(map['dark']),
      cat: CatMascotTokens.fromMap(map['cat']),
    );
  }
}

/// AppThemeColors ที่สร้างจาก JSON Map
class JsonThemeColors extends AppThemeColors {
  @override final Color background;
  @override final Color surface;
  @override final Color primary;
  // ... ทุก field ที่ abstract contract บังคับ
  
  JsonThemeColors.fromMap(Map<String, dynamic> m)
    : background = _hex(m['background']),
      surface = _hex(m['surface']),
      primary = _hex(m['primary']),
      // ...
      ;
  
  static Color _hex(String hex) =>
    Color(int.parse(hex.replaceFirst('#', 'FF'), radix: 16));
}
```

---

#### ชั้นที่ 5: Theme Registry — จุดเดียวที่จัดการธีมทั้งหมด

```dart
class ThemeRegistry {
  final List<AppThemeBundle> _bundles = [];
  
  /// โหลดธีม builtin + JSON
  Future<void> initialize() async {
    // 1. ธีมที่เขียนด้วย Dart (builtin)
    _bundles.add(basicThemeBundle);       // ค่าเริ่มต้น
    _bundles.add(terracottaThemeBundle);
    _bundles.add(sageThemeBundle);
    
    // 2. ธีมจาก JSON (สแกนโฟลเดอร์)
    final jsonThemes = await JsonThemeLoader.loadAll();
    _bundles.addAll(jsonThemes);
  }
  
  List<AppThemeBundle> get allBundles => List.unmodifiable(_bundles);
  
  AppThemeBundle getBundle(String key) =>
    _bundles.firstWhere((b) => b.key == key, orElse: () => _bundles.first);
}
```

> [!TIP]
> **เพิ่มธีมใหม่:**
> 1. สร้างไฟล์ `assets/themes/ชื่อธีม.json` ตาม template
> 2. เพิ่ม path ใน `pubspec.yaml` → `assets/themes/`
> 3. **จบ** — ไม่ต้องแก้โค้ด Dart แม้แต่บรรทัดเดียว

---

#### ชั้นที่ 6: Riverpod Provider + Access Pattern

```dart
// --- theme_provider.dart ---
final themeRegistryProvider = Provider<ThemeRegistry>((ref) => ThemeRegistry());

final selectedThemeKeyProvider = StateProvider<String>((ref) => 'basic');
final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.light);

/// ⭐ Provider หลักที่ Widget ทั้งแอปเรียกใช้
final appThemeColorsProvider = Provider<AppThemeColors>((ref) {
  final registry = ref.watch(themeRegistryProvider);
  final key = ref.watch(selectedThemeKeyProvider);
  final mode = ref.watch(themeModeProvider);
  
  final bundle = registry.getBundle(key);
  return mode == ThemeMode.dark ? bundle.dark : bundle.light;
});
```

**วิธีเรียกใช้ใน Widget (Access Pattern):**

```dart
// ❌ เดิม — static const ไม่เปลี่ยนตามธีม
Container(color: AppColors.woodDark)

// ✅ ใหม่ — reactive ต่อทั้งธีมและโหมด
class MyWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.watch(appThemeColorsProvider);
    return Container(color: colors.woodDark);
  }
}

// ✅ ทางเลือก — Extension Method บน BuildContext (สะดวกกว่า)
extension AppThemeX on BuildContext {
  AppThemeColors get appColors => ProviderScope.containerOf(this).read(appThemeColorsProvider);
}

// ใช้แบบง่าย:
Container(color: context.appColors.woodDark)
```

---

### 7.4 ตัวอย่างการเข้าถึงสีตาม Pattern ที่ต้องการ

| สถานการณ์ | Pattern เรียกใช้ |
|---|---|
| สีไม้เข้มตามธีม + โหมดปัจจุบัน | `colors.woodDark` |
| เปลี่ยนธีมเป็น Sakura | `ref.read(selectedThemeKeyProvider.notifier).state = 'sakura'` |
| สลับ Light ↔ Dark | `ref.read(themeModeProvider.notifier).state = ThemeMode.dark` |
| ดึง bundle ทั้งก้อน (เช่น preview ธีม) | `registry.getBundle('sakura').light.primary` |
| ดูรายชื่อธีมทั้งหมดที่มี | `registry.allBundles.map((b) => b.name)` |

---

### 7.5 Migration Steps — ขั้นตอนย้ายจากระบบเก่าสู่ระบบใหม่

| ขั้นตอน | งาน | ผลกระทบ |
|---|---|---|
| **M-1** | สร้าง `AppThemeColors` abstract class ครบทุก token | ไม่กระทบโค้ดเก่า (เพิ่มไฟล์ใหม่) |
| **M-2** | สร้าง `BasicLightColors` + `BasicDarkColors` extends `AppThemeColors` (ค่าสีเหมือน `BasicColors` เดิม) | ไม่กระทบโค้ดเก่า |
| **M-3** | สร้าง `AppThemeBundle`, `ThemeRegistry`, `JsonThemeLoader` | ไม่กระทบโค้ดเก่า |
| **M-4** | สร้าง providers ใหม่ (`appThemeColorsProvider`, `themeModeProvider`) | ไม่กระทบโค้ดเก่า |
| **M-5** | สร้าง `basic.json` template + โฟลเดอร์ `assets/themes/` | ทดสอบ JSON loader |
| **M-6** | **Find & Replace ทั้งโปรเจกต์:** `AppColors.xxx` → `colors.xxx` (ทำทีละไฟล์) | ⚠️ กระทบทุก Widget ที่ใช้สี |
| **M-7** | ลบ `BasicColors` static class + `AppColors` typedef + `castle_theme.dart` alias | 🔴 Breaking — ทำหลังสุด |
| **M-8** | ย้าย presets ออกจาก `AppAtmosphereTheme` → `ThemeRegistry` (ตัด circular dependency) | แก้ปัญหา OCP |
| **M-9** | เพิ่ม persistence (SharedPreferences) ใน `theme_provider` | ธีม + โหมดไม่หายเมื่อปิดแอป |

> [!CAUTION]
> **M-6 คือขั้นตอนที่เปลี่ยนแปลงมากที่สุด** — ต้อง Replace `AppColors.xxx` ในไฟล์ ~40+ ไฟล์
> แนะนำให้ทำเป็น batch: เริ่มจาก `features/calendar/` ก่อน → จากนั้น `core/widgets/` → สุดท้าย `features/auth/`

---

### 7.6 เปรียบเทียบก่อน-หลัง

| หัวข้อ | ก่อน (❌) | หลัง (✅) |
|---|---|---|
| เพิ่มธีมใหม่ | เขียน Dart class + แก้ `AppAtmosphereTheme` | วาง `.json` ในโฟลเดอร์ |
| สลับ Light/Dark | Widget ต้อง if/else เอง | เปลี่ยน `ThemeMode` จุดเดียว → ทั้งแอปเปลี่ยน |
| Widget เรียกสี | `AppColors.woodDark` (static, ไม่เปลี่ยน) | `colors.woodDark` (reactive, เปลี่ยนตามธีม+โหมด) |
| เปลี่ยนธีมแล้ว UI เปลี่ยนไหม | ❌ ไม่เปลี่ยน | ✅ เปลี่ยนทันที |
| ต้องแก้คลาสแม่เมื่อเพิ่มธีม | ✅ ต้องแก้ (circular) | ❌ ไม่ต้อง (registry สแกนเอง) |
| ธีมเซฟเมื่อปิดแอป | ❌ หาย | ✅ เซฟด้วย SharedPreferences |

