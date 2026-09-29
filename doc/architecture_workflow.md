# 🏛️ สถาปัตยกรรมและแผนภาพการทำงาน (Project Architecture & Workflow)

เอกสารนี้รวบรวมแผนภาพและคำอธิบายโครงสร้างระบบของโปรเจกต์ **MasterActivityApp** ซึ่งออกแบบตามหลักการ **Feature-First + Clean Architecture** ผสาน **4-Tier Local-First Storage Architecture** และใช้ **Flutter Riverpod + GoRouter + SQLite (Local) + Supabase (Remote)**

---

## 📂 1. โครงสร้างโฟลเดอร์ภาพรวม (Folder Structure)

```text
lib/
├── app/                        # 🚀 Application Configuration & Rooting
│   ├── app.dart                # MaterialApp.router และการติดตั้ง Theme
│   └── routes.dart             # GoRouter และระบบ Auth Guard Redirect (ใช้ refreshListenable ป้องกัน flicker)
│
├── core/                       # 🧩 Shared Core (ห้าม Import จาก features/ เด็ดขาด)
│   ├── database/               # 💾 SQLite AppDatabase (มี Parity Rule ระหว่าง _createTables และ onUpgrade)
│   ├── errors/                 # คลาส Error/Failure มาตรฐาน (ServerFailure, AuthFailure ฯลฯ)
│   ├── models/                 # 📦 Shared Models (CalendarEvent, ShelfItem, FocusCanvas, Holiday)
│   ├── network/                # 🌐 supabaseClientProvider & NetworkInfo
│   ├── theme/                  # 🎨 Design System Tokens & ThemeExtension (context.colors)
│   │   ├── base/               # AppThemeColors, AppThemeColorsExtension
│   │   └── presets/            # Light & Dark Color Palettes
│   ├── utils/                  # 🛠️ Result<T>, DateFormatter, ColorUtils, AppAssets (SVG Registry)
│   └── widgets/                # 🧱 Pure UI, Motion & Atomic Widgets
│       ├── common/             # CozyLoadingShimmer, Glassmorphism
│       ├── motion/             # CozyDelightButton, CozyMorphModalRoute, AutoPauseAnimationMixin
│       ├── master_calendar/    # Core Calendar Matrix, SelectionFrameOverlay, FocusView
│       └── calendar_details/   # EventCard, HolidayBanner, Header, EmptyState
│
└── features/                   # 📦 Domain Modules (Feature-First)
    ├── auth/                   # ระบบเข้าสู่ระบบ / ยืนยันตัวตน (CastleAuthForm)
    ├── calendar/               # ระบบปฏิทินกิจกรรมหลัก
    │   ├── domain/             # Pure Dart Interfaces (EventRepository, ShelfRepository, FocusRepository)
    │   ├── data/               # Data Layer
    │   │   ├── datasources/    # local/ (SQLite) & remote/ (Supabase)
    │   │   ├── repositories/   # EventRepositoryImpl, ShelfRepositoryImpl, FocusRepositoryImpl
    │   │   └── services/       # SyncService (Offline Outbox Queue Syncer)
    │   └── presentation/       # Presentation Layer
    │       ├── providers/      # Riverpod Providers (calendarEventsProvider, shelfCalendarsProvider)
    │       ├── views/          # CalendarWorkspaceView
    │       └── widgets/        # MasterCalendar, CalendarShelf, CalendarDetailsSection, Modals
    ├── diary/                  # ระบบบันทึกไดอารี่
    ├── expense_splitter/       # ระบบหารค่าใช้จ่ายและคำนวณหนี้
    ├── subscription/           # ระบบแพ็กเกจสมาชิก VIP
    └── voting_space/           # ระบบห้องโหวตกิจกรรม
```

---

## 🔄 2. แผนภาพโฟลว์การทำงาน (Workflow Diagrams)

### 2.1 วงจรการเริ่มต้นแอปพลิเคชัน (App Startup Lifecycle)

```mermaid
flowchart TD
    A["lib/main.dart<br/>(Entry Point)"] -->|1. โหลดค่าตัวแปร| B[".env (flutter_dotenv)"]
    A -->|2. เชื่อมต่อ Backend| C["Supabase.initialize()"]
    A -->|3. ครอบระบบ State| D["ProviderScope (Riverpod)"]
    D --> E["lib/app/app.dart<br/>(MasterActivityApp)"]
    
    E -->|โหลดธีม & ThemeExtension| F["lib/core/theme/"]
    F --> G["context.colors<br/>(Single Source of Truth)"]
    
    E -->|โหลด Router| H["lib/app/routes.dart<br/>(routerProvider)"]
```

---

### 2.2 สถาปัตยกรรมข้อมูล 4-Tier Local-First & Caching Flow (สำคัญที่สุด)

ระบบใช้แนวคิด **Local-First & Offline-First** โดยจัดลำดับการเข้าถึงข้อมูลตามความเร็ว เพื่อรับประกัน UI ลื่นไหล 60/120 FPS และลด Network Request ซ้ำซ้อน:

```mermaid
flowchart TD
    UI["📱 Presentation Layer (UI / Views)"] -->|1. อ่านข้อมูลแสดงผล O(1) ทันที| RAM["🧠 Tier 1: Memory Cache (0-1ms, 120 FPS)"]
    RAM -.->|Cache Miss| SQL["💾 Tier 2: SQLite Local DB (AppDatabase)"]
    SQL -->|โหลดขึ้น| RAM
    
    UI -->|2. สั่งโหลดข้อมูลเดือน| REPO["📦 Repository Impl"]
    REPO -->|3. ตรวจสอบ _syncedMonths| CHECK{"ซิงค์เดือนนี้ไปแล้ว<br/>ในเซสชันนี้หรือยัง?"}
    
    CHECK -->|ยังไม่เคยซิงค์ & มีเน็ต| REMOTE["🌐 Tier 3: Supabase Remote (เดือนละ 1 ครั้ง)"]
    CHECK -->|เคยซิงค์แล้ว| SKIP["⚡ ข้าม Network Request ทันที (0 Bandwidth)"]
    
    REMOTE -->|อัปเดตข้อมูล| SQL
    REMOTE -->|รีเฟรชหน่วยความจำ| RAM
    
    UI -->|4. การเขียน/แก้ไข/ลบ| OUTBOX["📬 Tier 4: Local Outbox Queue (Offline Writes)"]
    OUTBOX -->|SyncService ซิงค์อัตโนมัติ| REMOTE
```

* **Tier 1 (RAM Memory Cache)**: แคชแบบ In-Memory (`Map<String, List<CalendarEvent>>`) ตอบสนองภายใน 0–1ms ไม่เกิด Flicker / Shimmer ตอนกดเปลี่ยนวัน
* **Tier 2 (SQLite Local DB)**: บันทึกข้อมูลถาวรในเครื่อง ทำงานแบบ Offline-First 100%
* **Tier 3 (Monthly Fetch Gate)**: ดึงข้อมูลจาก Supabase Cloud เฉพาะตอนเปิดเดือนใหม่ครั้งแรกของเซสชัน (`_syncedMonths`) ดึงเพียง 1 ครั้งต่อเดือนต่อเซสชัน
* **Tier 4 (Outbox Queue)**: หากเขียน/แก้ไขข้อมูลขณะออฟไลน์ จะเก็บในคิว `sync_queue` บน SQLite แล้วให้ `SyncService` ดันขึ้น Cloud อัตโนมัติเมื่อต่อเน็ต

---

### 2.3 วงจร Clean Architecture Data Flow (การไหลของข้อมูลในแต่ละ Feature)

```mermaid
flowchart LR
    subgraph DataLayer ["1. Data Layer (lib/features/xxx/data/)"]
        LOCAL["Local DataSource<br/>(SQLite)"]
        REMOTE["Remote DataSource<br/>(Supabase)"]
        REPO_IMPL["Repository Impl<br/>(data/repositories/)"]
        SYNC["SyncService<br/>(Outbox Queue)"]
        LOCAL --> REPO_IMPL
        REMOTE --> REPO_IMPL
        SYNC --> REPO_IMPL
    end

    subgraph DomainLayer ["2. Domain Layer (lib/features/xxx/domain/)"]
        REPO_INT["Repository Interface<br/>(domain/repositories/)"]
        ENTITY["Entities / Models<br/>(core/models/)"]
        RESULT["core/utils/result.dart<br/>Result&lt;T&gt; / Failure"]
        REPO_INT --> ENTITY
        RESULT --> REPO_INT
    end

    subgraph PresentationLayer ["3. Presentation Layer (lib/features/xxx/presentation/)"]
        PROVIDER["Riverpod Provider<br/>(StateProvider / FutureProvider)"]
        VIEW["Screen View / Viewport<br/>(presentation/views/)"]
        WIDGET["Smart & Pure Widgets<br/>(presentation/widgets/)"]
        THEME["context.colors<br/>(ThemeExtension)"]
        PROVIDER --> VIEW
        WIDGET --> VIEW
        THEME --> WIDGET
    end

    REPO_IMPL -.->|Implements| REPO_INT
    REPO_INT -->|Provides Data| PROVIDER
```

---

### 2.4 ระบบ Auth Guard & Navigation Flow (GoRouter)

```mermaid
flowchart TD
    SB["Supabase Auth"] -->|onAuthStateChange| ASP["auth_state_provider.dart<br/>(authStateChangesProvider)"]
    ASP --> AR["AuthRefreshListenable"]
    
    AR -->|แจ้งเตือนเมื่อ Auth เปลี่ยน| ROUTER["lib/app/routes.dart<br/>(GoRouter)"]
    
    ROUTER -->|ตรวจสอบ Path & สถานะ Login| REDIRECT{"GoRouter.redirect"}
    REDIRECT -->|ยังไม่ล็อกอิน & พยายามเข้าหน้า Private| LOGIN["/login (หน้าเข้าสู่ระบบ)"]
    REDIRECT -->|ล็อกอินแล้ว & อยู่หน้า /login| HOME["/calendar (หน้าปฏิทินหลัก)"]
    REDIRECT -->|เป็น Public Route หรือ ล็อกอินถูกต้อง| SCREEN["หน้าจอปลายทางที่เรียก<br/>(/calendar, /diary, /voting ฯลฯ)"]
```

---

## 🎯 3. กฎเหล็กทางเทคนิคและประสิทธิภาพ (Technical Principles & Performance)

1. **Strict Dependency Rule**:
   - `core/` ห้าม Import จาก `features/`
   - `domain/` และ `data/` ต้องเป็น Pure Dart ห้ามผูกมัดกับ Widget UI
2. **ระบบสีและธีม (Zero Hardcoded Colors)**:
   - บังคับใช้ `context.colors` ผ่าน `AppThemeColorsExtension` (ห้ามใส่ค่าสีดิบ `Color(0xFF...)` ใน Presentation Widget)
3. **ประสิทธิภาพการเรนเดอร์ (Render Separation & RepaintBoundary)**:
   - แยกส่วน **Static Furniture** (เช่น คานไม้ `RusticLogAppBar`, ราวหิ้งไม้ `ShelfWoodBeam`) ออกจากส่วนไดนามิก
   - ครอบ Widget ที่มี Animation หรือวาดบ่อยด้วย `RepaintBoundary` เพื่อจำกัด GPU Paint Bounds
4. **Motion & Lifecycle Safety**:
   - เปิด Modal ด้วย `CozyMorphModalRoute` พร้อมระบุพิกัด `sourceRect` เสมอ
   - Loop Animation (เช่น ตัวละครหายใจ, เถาวัลย์ไหว) ต้องมิกซ์อิน `AutoPauseAnimationMixin` เสมอ เพื่อหยุดเมื่อพับแอป/เปลี่ยนหน้า
5. **SVG-First Assets**:
   - กราฟิก/ไอคอนทั้งหมดต้องเป็นไฟล์ `.svg` ใน `assets/svg/` และลงทะเบียนใน `AppAssets` (ห้ามใช้อีโมจิเป็นไอคอนตกแต่งในโปรดักชันโค้ด)

---

## 📑 4. ตารางสรุปหน้าที่และความสัมพันธ์ของแต่ละไฟล์ (File Matrix)

| ไฟล์ / โฟลเดอร์ | หมวดหมู่ | หน้าที่หลัก | เรียกใช้ไฟล์ใดบ้าง |
| :--- | :--- | :--- | :--- |
| **`lib/main.dart`** | Startup | จุดเริ่มต้นแอป โหลด `.env` และเชื่อมต่อ Supabase | `app.dart`, `supabase_client_provider.dart` |
| **`lib/app/app.dart`** | App Core | Root Widget ผูก `MaterialApp.router` กับ ธีม | `routes.dart`, `core/theme/` |
| **`lib/app/routes.dart`** | Routing | จุดศูนย์รวมเส้นทาง URL และระบบ Auth Guard Redirect | `auth_state_provider.dart`, หน้า View ของแต่ละ Feature |
| **`lib/core/database/app_database.dart`** | Core / Local DB | จัดการ SQLite Tables, Migrations และ Parity Rule | `sqflite`, `path` |
| **`lib/core/theme/base/app_theme_colors_extension.dart`** | Core / Theme | จุดศูนย์รวมสีแบบ Single Source of Truth (`context.colors`) | เรียกใช้โดย UI ทุกหน้า |
| **`lib/core/widgets/motion/*`** | Core / Motion | ระบบแอนิเมชัน (`CozyMorphModalRoute`, `AutoPauseAnimationMixin`) | UI ทั่วทั้งแอป |
| **`lib/features/calendar/data/repositories/event_repository_impl.dart`** | Feature / Calendar | จัดการ Event Caching (RAM, SQLite, Supabase Month Gate) | `CalendarLocalDataSource`, `CalendarRemoteDataSource`, `SyncService` |
| **`lib/features/calendar/presentation/widgets/master_calendar.dart`** | Feature / Calendar | Smart Component ควบคุมปฏิทินและสั่งโหลด Event รายเดือน | `calendarRepositoryProvider`, `eventStoreRevisionProvider` |

---

## 🚀 5. คู่มือการสร้าง Feature ใหม่ตั้งแต่ต้น (Step-by-Step Feature Implementation)

เมื่อต้องการเริ่มทำ Feature ใหม่ ให้สร้างไฟล์ตามลำดับดังนี้:

1. **Domain Layer**:
   * สร้าง `domain/repositories/i_xxx_repository.dart` (ประกาศ Interface)
2. **Data Layer**:
   * สร้าง `data/datasources/xxx_local_datasource.dart` (SQLite)
   * สร้าง `data/datasources/xxx_remote_datasource.dart` (Supabase)
   * สร้าง `data/repositories/xxx_repository_impl.dart` (จัดการ Caching และ Outbox)
3. **Presentation Layer**:
   * สร้าง `presentation/providers/xxx_providers.dart` (Riverpod State & Revision)
   * สร้าง `presentation/views/xxx_view.dart` และ `presentation/widgets/xxx_widget.dart` (สร้าง UI ด้วย `context.colors`)
4. **ลงทะเบียน Route**:
   * นำ `XxxView` ไปใส่ในไฟล์ [lib/app/routes.dart](file:///C:/MyGame/MasterActivityApp/lib/app/routes.dart)
