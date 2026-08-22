# 🏛️ สถาปัตยกรรมและแผนภาพการทำงาน (Project Architecture & Workflow)

เอกสารนี้รวบรวมแผนภาพและคำอธิบายโครงสร้างระบบของโปรเจกต์ **MasterActivityApp** ซึ่งออกแบบตามหลักการ **Feature-First + Clean Architecture** และใช้ **Flutter Riverpod + GoRouter + Supabase**

---

## 📂 1. โครงสร้างโฟลเดอร์ภาพรวม (Folder Structure)

```text
lib/
├── app/                        # การตั้งค่าระดับแอปพลิเคชัน
│   ├── app.dart                # MaterialApp.router และการติดตั้ง Theme
│   └── routes.dart             # GoRouter และระบบ Auth Guard Redirect
│
├── core/                       # ส่วนกลางที่แชร์ใช้งานร่วมกันทุก Feature
│   ├── errors/
│   │   └── failures.dart       # คลาส Error/Failure มาตรฐาน (ServerFailure, AuthFailure ฯลฯ)
│   ├── network/
│   │   └── supabase_client_provider.dart # Provider สำหรับแจกจ่าย SupabaseClient
│   ├── theme/                  # Design System Tokens
│   │   ├── app_colors.dart     # รหัสสี
│   │   ├── app_text_styles.dart# ขนาดและสไตล์ตัวอักษร
│   │   ├── app_decorations.dart# เงา, รัศมีความโค้ง, เส้นขอบ
│   │   └── app_theme.dart      # การรวม ธีมสว่าง และ ธีมมืด
│   ├── utils/
│   │   ├── app_assets.dart     # เส้นทางไฟล์ SVG/Asset
│   │   └── result.dart         # Type-Safe Result<T> Pattern (Success / FailureResult)
│   └── widgets/                # Widget ส่วนกลางที่ใช้ข้าม Feature
│
└── features/                   # โมดูลฟีเจอร์แยกอิสระ (Feature-First)
    ├── auth/                   # ระบบเข้าสู่ระบบ / ยืนยันตัวตน
    ├── calendar/               # ระบบปฏิทินกิจกรรมหลัก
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
    
    E -->|โหลดธีม| F["lib/core/theme/app_theme.dart"]
    F --> G["app_colors.dart<br/>app_text_styles.dart<br/>app_decorations.dart"]
    
    E -->|โหลด Router| H["lib/app/routes.dart<br/>(routerProvider)"]
```

---

### 2.2 วงจร Clean Architecture Data Flow (การไหลของข้อมูลในแต่ละ Feature)

ทิศทางการไหลของข้อมูลจาก Database สู่หน้าจอ UI:

```mermaid
flowchart LR
    subgraph DataLayer ["1. Data Layer (lib/features/xxx/data/)"]
        DS["Data Source<br/>(Supabase / Local DB)"]
        REPO_IMPL["Repository Impl<br/>(data/repositories/)"]
        MODEL["Data Model / DTO<br/>(data/models/)"]
        DS --> REPO_IMPL
        MODEL --> REPO_IMPL
    end

    subgraph DomainLayer ["2. Domain Layer (lib/features/xxx/domain/)"]
        REPO_INT["Repository Interface<br/>(domain/repositories/)"]
        ENTITY["Entities / Models<br/>(domain/entities/)"]
        USECASE["Use Cases / Logic<br/>(domain/usecases/)"]
        RESULT["core/utils/result.dart<br/>Result&lt;T&gt; / Failure"]
        REPO_INT --> USECASE
        ENTITY --> USECASE
        RESULT --> USECASE
    end

    subgraph PresentationLayer ["3. Presentation Layer (lib/features/xxx/presentation/)"]
        PROVIDER["Riverpod Provider<br/>(AsyncNotifier / FutureProvider)"]
        VIEW["Screen View<br/>(presentation/views/)"]
        WIDGET["Component Widgets<br/>(presentation/widgets/)"]
        THEME["core/theme/<br/>(Tokens)"]
        PROVIDER --> VIEW
        WIDGET --> VIEW
        THEME --> WIDGET
    end

    REPO_IMPL -.->|Implements| REPO_INT
    USECASE -->|ส่งคืน Result&lt;T&gt;| PROVIDER
```

---

### 2.3 ระบบ Auth Guard & Navigation Flow (GoRouter)

การตรวจสอบสิทธิ์ก่อนอนุญาตให้ผู้ใช้เข้าถึงหน้าจอต่างๆ:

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

### 2.4 การจัดการ Error & Result Pattern

```mermaid
flowchart TD
    TRY["Data Layer: ดำเนินการ (เช่น Query Supabase)"]
    TRY -->|สำเร็จ| RES_OK["Result.success(data)"]
    TRY -->|เกิด Exception/Error| CATCH["จับ Exception และแปลงเป็น Failure"]
    CATCH --> RES_ERR["Result.failure(ServerFailure / AuthFailure / ...)"]
    
    RES_OK --> DOMAIN["Domain / UseCase"]
    RES_ERR --> DOMAIN
    
    DOMAIN --> PRES["Presentation Layer (Riverpod Provider)"]
    PRES -->|Dart 3 Pattern Matching| UI["UI View (แสดงผล Data หรือ Error Message)"]
```

---

## 📑 3. ตารางสรุปหน้าที่และความสัมพันธ์ของแต่ละไฟล์ (File Matrix)

| ไฟล์ / โฟลเดอร์ | หมวดหมู่ | หน้าที่หลัก | เรียกใช้ไฟล์ใดบ้าง |
| :--- | :--- | :--- | :--- |
| **`lib/main.dart`** | Startup | จุดเริ่มต้นแอป โหลด `.env` และเชื่อมต่อ Supabase | `app.dart`, `supabase_client_provider.dart` |
| **`lib/app/app.dart`** | App Core | Root Widget ผูก `MaterialApp.router` กับ ธีม | `routes.dart`, `core/theme/app_theme.dart` |
| **`lib/app/routes.dart`** | Routing | จุดศูนย์รวมเส้นทาง URL และระบบ Auth Guard Redirect | `auth_state_provider.dart`, หน้า View ของแต่ละ Feature |
| **`lib/core/network/supabase_client_provider.dart`** | Core / Network | ให้บริการ `SupabaseClient` ผ่าน Riverpod | `supabase_flutter` |
| **`lib/core/theme/*`** | Core / Theme | ระบบ Design Tokens (สี, ฟอนต์, เงา, ขนาด) | เรียกใช้โดย UI ทุกหน้า |
| **`lib/core/errors/failures.dart`** | Core / Error | รวมคลาส Error/Failure มาตรฐาน | `result.dart`, Repository, UseCase |
| **`lib/core/utils/result.dart`** | Core / Utils | คลาส `Result<T>` (`Success` / `FailureResult`) | Repository, UseCase, Riverpod Provider |
| **`lib/features/auth/presentation/providers/auth_state_provider.dart`** | Feature / Auth | ตรวจจับการ Login/Logout และส่งสัญญาณให้ Router | `supabase_client_provider.dart` |

---

## 🚀 4. คู่มือการสร้าง Feature ใหม่ตั้งแต่ต้น (Step-by-Step Feature Implementation)

เมื่อต้องการเริ่มทำ Feature ใหม่ (เช่น `calendar` หรือ `diary`) ให้สร้างไฟล์ตามลำดับดังนี้:

1. **Domain Layer**:
   * สร้าง `domain/entities/xxx.dart` (กำหนด Data Structure หลัก)
   * สร้าง `domain/repositories/i_xxx_repository.dart` (ประกาศ Interface ที่คืนค่าเป็น `Future<Result<T>>`)
2. **Data Layer**:
   * สร้าง `data/models/xxx_model.dart` (สำหรับแปลง JSON จาก Supabase)
   * สร้าง `data/datasources/xxx_remote_datasource.dart` (ยิงคำสั่ง Supabase)
   * สร้าง `data/repositories/xxx_repository_impl.dart` (แปลง Exception ให้เป็น `FailureResult`)
3. **Presentation Layer**:
   * สร้าง `presentation/providers/xxx_provider.dart` (ใช้ `AsyncNotifier` ดึงข้อมูลและจัดการ State)
   * สร้าง `presentation/views/xxx_view.dart` และ `presentation/widgets/xxx_widget.dart` (สร้าง UI)
4. **ลงทะเบียน Route**:
   * นำ `XxxView` ไปใส่แทน `PlaceholderScreen` ในไฟล์ [lib/app/routes.dart](file:///C:/MyGame/MasterActivityApp/lib/app/routes.dart)
