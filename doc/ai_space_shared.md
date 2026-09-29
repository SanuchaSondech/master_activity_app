# AI Space Shared Memory (สมุดบันทึกส่งต่อข้อมูลส่วนกลางระหว่าง AI ทีม)

เอกสารกลางสำหรับให้ทีม AI ทั้ง 6 ตัว (Planner, Database Engineer, Designer, Dev, Reviewer, Release/DevOps) บันทึกและอ่านข้อมูลส่งต่อระหว่างกัน เพื่อสร้าง Single Source of Truth

---

## 🗄️ 1. Database & Schema Specifications (โดย Database Engineer)
*บันทึกตาราง, Columns, Foreign Keys, และ RLS Policies ที่สร้างเสร็จแล้ว (อนุมัติโดย Reviewer เมื่อ 2026-09-03)*

### 📌 Architecture: Offline-First + Zero-Bloat Sync + Subscription Plan System
- **Single Source of Truth ERD**: [doc/DataBase/erd](file:///C:/MyGame/MasterActivityApp/doc/DataBase/erd) (DBML format สำหรับ [dbdiagram.io](https://dbdiagram.io/))
- **Migration Scripts**:
  - Cloud Supabase PostgreSQL: [supabase/migrations/20260903000001_initial_auth_and_calendar.sql](file:///C:/MyGame/MasterActivityApp/supabase/migrations/20260903000001_initial_auth_and_calendar.sql)
  - Local SQLite DDL: [supabase/sqlite_local_schema.sql](file:///C:/MyGame/MasterActivityApp/supabase/sqlite_local_schema.sql)
- **ID & Auth Convention**:
  - `id`: Client-Generated UUID โดย Flutter สร้างด้วย `const Uuid().v4()` ก่อนบันทึกเสมอ
  - `user_id`: ส่งตรงมาจาก `Supabase.instance.auth.currentUser!.id` ทุกครั้ง
- **Sync Mechanism**:
  - ปรับปรุงข้อมูล (Delta Sync): กรองด้วย `WHERE user_id = :uid AND updated_at > :last_sync`
  - ลบข้อมูล (Tombstones): Cloud เก็บประวัติการลบใน `server_deleted_records` โดยตารางหลักจะลบข้อมูลจริงทันที (Hard Delete) เพื่อป้องกัน Table/Index Bloat

---

### 🗃️ Table Specifications (Schema Parity 1:1)

#### 1. `profiles` (ขยายจาก `auth.users`)
| Column | Postgres Type | SQLite Type | Constraints / Default | Description |
|---|---|---|---|---|
| `id` | `UUID` | `TEXT` | `PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE` | รหัสผู้ใช้ตรงกับ Auth |
| `display_name` | `TEXT` | `TEXT` | `NULL` | ชื่อแสดงผล (ดึงจาก OAuth Google) |
| `avatar_url` | `TEXT` | `TEXT` | `NULL` | รูปโปรไฟล์ |
| `timezone` | `TEXT` | `TEXT` | `NOT NULL DEFAULT 'Asia/Bangkok'` | Timezone ประจำตัว |
| `created_at` | `TIMESTAMPTZ` | `TEXT` | `NOT NULL DEFAULT timezone('utc', now())` | วันที่สร้าง |
| `updated_at` | `TIMESTAMPTZ` | `TEXT` | `NOT NULL DEFAULT timezone('utc', now())` | เวลาแก้ไขล่าสุด (ใช้ Sync) |

#### 2. `subscription_plans` (Master ตารางสิทธิ์แพ็กเกจ)
| Column | Postgres Type | SQLite Type | Constraints / Default | Description |
|---|---|---|---|---|
| `id` | `VARCHAR(50)` | `TEXT` | `PRIMARY KEY` | รหัส Plan (`free`, `pro_monthly`, `lifetime`) |
| `name` | `TEXT` | `TEXT` | `NOT NULL` | ชื่อแพ็กเกจ (เช่น "ฟรีเริ่มต้น", "โปรรายเดือน") |
| `price` | `NUMERIC(10,2)` | `REAL` | `NOT NULL DEFAULT 0.00` | ราคา |
| `currency` | `VARCHAR(3)` | `TEXT` | `NOT NULL DEFAULT 'THB'` | สกุลเงิน |
| `billing_cycle` | `billing_cycle (ENUM)` | `TEXT` | `NOT NULL DEFAULT 'monthly'` | `monthly`, `yearly`, `lifetime` |
| `max_calendars` | `INT` | `INTEGER` | `NOT NULL DEFAULT 2` | โควตาปฏิทินสูงสุด (-1 คือไม่จำกัด) |
| `max_diary_chars` | `INT` | `INTEGER` | `NOT NULL DEFAULT 200` | โควตาตัวอักษรไดอารี่/วัน |
| `max_diary_images` | `INT` | `INTEGER` | `NOT NULL DEFAULT 1` | โควตารูปไดอารี่/วัน |
| `can_share_unlimited`| `BOOLEAN` | `INTEGER` | `NOT NULL DEFAULT false (0)` | สิทธิ์แชร์แบบไม่จำกัดเวลา |
| `is_active` | `BOOLEAN` | `INTEGER` | `NOT NULL DEFAULT true (1)` | เปิดให้สมัครใช้งานอยู่หรือไม่ |
| `created_at` | `TIMESTAMPTZ` | `TEXT` | `NOT NULL DEFAULT timezone('utc', now())` | วันที่สร้าง |

*หมายเหตุ*: `TECH-DEBT-02`: เพิ่มคอลัมน์ `max_vote_rooms` และ `max_expense_rooms` ก่อน Sprint V1.5

#### 3. `user_subscriptions` (ประวัติและสถานะการสมัครของสมาชิก)
| Column | Postgres Type | SQLite Type | Constraints / Default | Description |
|---|---|---|---|---|
| `id` | `UUID` | `TEXT` | `PRIMARY KEY DEFAULT gen_random_uuid()` | รหัส Record |
| `user_id` | `UUID` | `TEXT` | `NOT NULL REFERENCES profiles(id) ON DELETE CASCADE` | รหัสผู้ใช้ |
| `plan_id` | `VARCHAR(50)` | `TEXT` | `NOT NULL REFERENCES subscription_plans(id)` | รหัส Plan ที่ถือครอง |
| `status` | `subscription_status (ENUM)`| `TEXT`| `NOT NULL DEFAULT 'active'` | `active`, `trialing`, `canceled`, `expired`, `past_due` |
| `starts_at` | `TIMESTAMPTZ` | `TEXT` | `NOT NULL DEFAULT timezone('utc', now())` | วันเริ่มต้นสิทธิ์ |
| `expires_at` | `TIMESTAMPTZ` | `TEXT` | `NULL` | วันหมดอายุสิทธิ์ (NULL คือ Lifetime) |
| `payment_provider`| `payment_provider (ENUM)`| `TEXT`| `NULL` | `google_play`, `apple_appstore`, `promptpay`, `stripe` |
| `provider_order_id`| `TEXT` | `TEXT` | `NULL` | Order/Transaction ID จาก Store |
| `created_at` | `TIMESTAMPTZ` | `TEXT` | `NOT NULL DEFAULT timezone('utc', now())` | วันที่บันทึก |
| `updated_at` | `TIMESTAMPTZ` | `TEXT` | `NOT NULL DEFAULT timezone('utc', now())` | เวลาแก้ไขล่าสุด |

#### 4. `calendars` (หิ้งเล่มปฏิทิน - Calendar Shelf)
| Column | Postgres Type | SQLite Type | Constraints / Default | Description |
|---|---|---|---|---|
| `id` | `UUID` | `TEXT` | `PRIMARY KEY` | Client-Generated UUID (`const Uuid().v4()`) |
| `user_id` | `UUID` | `TEXT` | `NOT NULL REFERENCES profiles(id) ON DELETE CASCADE` | `Supabase.instance.auth.currentUser!.id` |
| `title` | `TEXT` | `TEXT` | `NOT NULL` | ชื่อเล่มปฏิทิน (เช่น "ปฏิทินทั่วไป 📅") |
| `style` | `VARCHAR(50)` | `TEXT` | `NOT NULL DEFAULT 'basic1'` | สไตล์ปฏิทินจิ๋ว (ขยายได้อิสระ) |
| `header_color` | `VARCHAR(9)` | `TEXT` | `NOT NULL DEFAULT '#E07A5F'` | สีหัวปฏิทิน Hex Code |
| `custom_stand_svg` | `TEXT` | `TEXT` | `NULL` | พาธรูปขาตั้งไม้พิเศษ |
| `order_index` | `INT` | `INTEGER` | `NOT NULL DEFAULT 0` | ลำดับการวางบนหิ้งไม้ |
| `created_at` | `TIMESTAMPTZ` | `TEXT` | `NOT NULL DEFAULT timezone('utc', now())` | วันที่สร้าง |
| `updated_at` | `TIMESTAMPTZ` | `TEXT` | `NOT NULL DEFAULT timezone('utc', now())` | เวลาแก้ไขล่าสุด |

#### 5. `calendar_events` (กิจกรรม/สิ่งที่ต้องทำ - Daily Tasks & Events)
| Column | Postgres Type | SQLite Type | Constraints / Default | Description |
|---|---|---|---|---|
| `id` | `UUID` | `TEXT` | `PRIMARY KEY` | Client-Generated UUID (`const Uuid().v4()`) |
| `user_id` | `UUID` | `TEXT` | `NOT NULL REFERENCES profiles(id) ON DELETE CASCADE` | `Supabase.instance.auth.currentUser!.id` (Fast RLS) |
| `calendar_id` | `UUID` | `TEXT` | `NOT NULL REFERENCES calendars(id) ON DELETE CASCADE` | รหัสเล่มปฏิทินสังกัด |
| `title` | `TEXT` | `TEXT` | `NOT NULL` | ชื่องาน/กิจกรรม |
| `description` | `TEXT` | `TEXT` | `NULL` | รายละเอียด/สถานที่ |
| `event_date` | `DATE` | `TEXT` | `NOT NULL` | **Flutter Model ใช้ key `event_date` เท่านั้น ห้ามใช้ `date`** |
| `start_time` | `TIME` | `TEXT` | `NULL` | เวลาเริ่ม เช่น `09:00:00` / `09:00` |
| `end_time` | `TIME` | `TEXT` | `NULL` | เวลาสิ้นสุด เช่น `10:30:00` / `10:30` |
| `is_all_day` | `BOOLEAN` | `INTEGER` | `NOT NULL DEFAULT false (0)` | กิจกรรมตลอดวันหรือไม่ |
| `is_completed` | `BOOLEAN` | `INTEGER` | `NOT NULL DEFAULT false (0)` | สถานะเสร็จสิ้น |
| `category` | `TEXT` | `TEXT` | `NULL` | หมวดหมู่ย่อย (เช่น ประชุม, ซื้อของ) |
| `icon` | `TEXT` | `TEXT` | `NULL` | ไอคอน/Emoji (เช่น 💼, 🐱) |
| `color` | `VARCHAR(9)` | `TEXT` | `NOT NULL DEFAULT '#E07A5F'` | สีประจำกิจกรรม |
| `created_at` | `TIMESTAMPTZ` | `TEXT` | `NOT NULL DEFAULT timezone('utc', now())` | วันที่สร้าง |
| `updated_at` | `TIMESTAMPTZ` | `TEXT` | `NOT NULL DEFAULT timezone('utc', now())` | เวลาแก้ไขล่าสุด |

*หมายเหตุสำคัญสำหรับ Dev*: ไม่มีคอลัมน์ `calendar_name` ในตาราง `calendar_events` หากต้องการแสดงชื่อปฏิทินให้ดึงผ่าน `JOIN` กับ `calendars.title` เท่านั้น

#### 6. `focus_elements` (กระดานตกแต่งไดอารี่ประจำวัน - Daily Focus Canvas)
| Column | Postgres Type | SQLite Type | Constraints / Default | Description |
|---|---|---|---|---|
| `id` | `UUID` | `TEXT` | `PRIMARY KEY` | Client-Generated UUID (`const Uuid().v4()`) |
| `user_id` | `UUID` | `TEXT` | `NOT NULL REFERENCES profiles(id) ON DELETE CASCADE` | `Supabase.instance.auth.currentUser!.id` |
| `element_type` | `VARCHAR(50)` | `TEXT` | `NOT NULL` | `postit`, `pin`, `sticker` (ขยายประเภทได้อิสระ) |
| `target_date` | `DATE` | `TEXT` | `NOT NULL` | วันที่แปะบนปฏิทิน (YYYY-MM-DD) |
| `center_x` | `REAL` | `REAL` | `NOT NULL DEFAULT 160.0` | ตำแหน่งแกน X บนกระดาน |
| `center_y` | `REAL` | `REAL` | `NOT NULL DEFAULT 140.0` | ตำแหน่งแกน Y บนกระดาน |
| `width` | `REAL` | `REAL` | `NOT NULL DEFAULT 150.0` | ความกว้างของชิ้นส่วน |
| `content` | `TEXT` | `TEXT` | `NULL` | ข้อความบนโพสต์อิท |
| `color` | `VARCHAR(9)` | `TEXT` | `NULL` | สี Hex Code |
| `icon_or_asset` | `TEXT` | `TEXT` | `NULL` | ชื่อไอคอนหรือพาธ SVG สติกเกอร์ |
| `created_at` | `TIMESTAMPTZ` | `TEXT` | `NOT NULL DEFAULT timezone('utc', now())` | วันที่สร้าง |
| `updated_at` | `TIMESTAMPTZ` | `TEXT` | `NOT NULL DEFAULT timezone('utc', now())` | เวลาแก้ไขล่าสุด |

#### 7. `server_deleted_records` (Cloud Tombstones Log สำหรับ Delta Sync ขาลบ)
| Column | Postgres Type | Constraints | Description |
|---|---|---|---|
| `id` | `BIGSERIAL` | `PRIMARY KEY` | รหัสลำดับ |
| `user_id` | `UUID` | `NOT NULL REFERENCES profiles(id) ON DELETE CASCADE` | รหัสผู้ใช้ |
| `table_name` | `VARCHAR(50)` | `NOT NULL` | ชื่อตาราง (`calendars`, `calendar_events`, `focus_elements`) |
| `record_id` | `UUID` | `NOT NULL` | ID ของข้อมูลที่ถูกลบ |
| `deleted_at` | `TIMESTAMPTZ` | `NOT NULL DEFAULT timezone('utc', now())` | เวลาที่บันทึกการลบ |

*Trigger*: มี Trigger `log_server_deleted_record` บน Cloud คอยบันทึกอัตโนมัติเมื่อแถวใน `calendars`, `calendar_events`, หรือ `focus_elements` ถูกลบ

#### 8. `local_pending_changes` (SQLite Local Only - คิวการเปลี่ยนแปลงขาขึ้น)
| Column | SQLite Type | Constraints | Description |
|---|---|---|---|
| `id` | `TEXT` | `PRIMARY KEY` | UUID ของงานคิว |
| `table_name` | `TEXT` | `NOT NULL` | ชื่อตารางเป้าหมาย |
| `record_id` | `TEXT` | `NOT NULL` | UUID ของ Record |
| `action` | `TEXT` | `NOT NULL CHECK (action IN ('INSERT', 'UPDATE', 'DELETE'))` | การดำเนินการ |
| `payload_json` | `TEXT` | `NULL` | ข้อมูล JSON ของ Record |
| `created_at` | `TEXT` | `NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now'))` | เวลาที่บันทึกลงคิว |

---

### 🛡️ Row Level Security (RLS) Matrix (Supabase)
| Table | Operation | Policy Logic | Description |
|---|---|---|---|
| `subscription_plans` | SELECT | `true` (TO authenticated) | สมาชิกทุกคนดูรายการแพ็กเกจได้ |
| `profiles` | SELECT / UPDATE | `auth.uid() = id` | เข้าถึงเฉพาะโปรไฟล์ตนเอง |
| `user_subscriptions` | SELECT | `auth.uid() = user_id` | ดูสถานะ Subscription ตนเอง |
| `calendars` | ALL (SELECT / INSERT / UPDATE / DELETE) | `auth.uid() = user_id` | จัดการเฉพาะปฏิทินตนเอง |
| `calendar_events` | SELECT / DELETE | `auth.uid() = user_id` | จัดการเฉพาะกิจกรรมตนเอง (Fast RLS $O(1)$) |
| `calendar_events` | INSERT / UPDATE | `auth.uid() = user_id AND EXISTS (SELECT 1 FROM calendars c WHERE c.id = calendar_id AND c.user_id = auth.uid())` | ป้องกันการฉีด `calendar_id` ข้าม User |
| `focus_elements` | ALL (SELECT / INSERT / UPDATE / DELETE) | `auth.uid() = user_id` | จัดการเฉพาะไดอารี่/โพสต์อิทตนเอง |
| `server_deleted_records` | SELECT | `auth.uid() = user_id` | ดึงเฉพาะประวัติการลบของตนเอง |


---

## 🎨 2. Design Tokens & UI Specs (โดย Designer)
*บันทึกสี Hex, ฟอนต์ Google Fonts, Spacing, และสเปกของ Component UI*

### 🎨 Color Palette (`lib/core/theme/app_colors.dart`)
- **Background & Surfaces**:
  - `bgLight`: `#FFFDF7` (Warm Cream)
  - `bgDark`: `#1E1B18` (Warm Dark)
  - `surfaceLight`: `#FAF6EE` (Paper Soft Cream)
  - `surfaceDark`: `#2A2622` (Soft Dark Wood)
- **Brand Accents**:
  - `primary`: `#E07A5F` (Terracotta Coral - อบอุ่น สดใส)
  - `secondary`: `#81B29A` (Warm Sage Green)
  - `textPrimary`: `#3D405B` (Deep Navy Charcoal - อ่านง่ายสบายตา)
  - `textSecondary`: `#8D99AE` (Muted Greyish Blue)
- **Post-it Note Theme Colors** (หัวใจหลักของ UX):
  - `postitYellow`: `#FFF3B0` (Text: `#4A3E00`) - ทั่วไป / Personal
  - `postitPink`: `#FFD6BA` (Text: `#592500`) - นัดหมายพิเศษ / Event
  - `postitGreen`: `#D8E2DC` (Text: `#1B4332`) - งาน / การเรียน
  - `postitBlue`: `#BEE1E6` (Text: `#1D3557`) - กิจกรรมกลุ่ม / เที่ยว
  - `postitPurple`: `#E0C3FC` (Text: `#4A126B`) - ไดอารี่ความทรงจำ / Secret
- **Semantic Status**:
  - `success`: `#81B29A`, `warning`: `#F2CC8F`, `error`: `#E63946`

### 🔤 Typography (`lib/core/theme/app_text_styles.dart`)
- **Fonts**: `Prompt` (หลัก/ไทย), `Outfit` (ตัวเลข/อังกฤษ)
- `displayLarge`: Prompt Bold 28sp / H 1.3
- `headingLarge`: Prompt SemiBold 22sp / H 1.3
- `headingMedium`: Prompt Medium 18sp / H 1.4
- `bodyLarge`: Prompt Regular 16sp / H 1.5 (สำหรับโพสต์อิท)
- `bodyMedium`: Prompt Regular 14sp / H 1.5
- `labelButton`: Prompt Medium 14sp / LetterSpacing 0.5
- `caption`: Prompt Regular 12sp / H 1.4

### 🖼️ Decorations & Spacing (`lib/core/theme/app_decorations.dart`)
- `postitShadow`: `BoxShadow(color: Color(0x1A4A3E00), blurRadius: 8, offset: Offset(2, 4))`
- `postitRadius`: `BorderRadius.circular(12)`
- `glassCard`: `Color(0xCCFFFDF7)` + Backdrop Filter Blur 10px
- `spacingXs`: 4px, `spacingSm`: 8px, `spacingMd`: 16px, `spacingLg`: 24px, `spacingXl`: 32px

### 📱 Screen Specs (Sprint 1)
- **Login View (Strict Auth-Gated)**:
  - **Core Rule**: บังคับเข้าสู่ระบบก่อนเข้าใช้งานแอป (ไม่มีโหมด Guest) เพื่อความปลอดภัยและการเชื่อมโยงข้อมูลส่วนตัว 100%
  - **Authentication Logic ที่ดีไซเนอร์ต้องรองรับ**:
    1. **Sign-In with Google (Primary CTA)**:
       - กดเพื่อยืนยันตัวตนผ่าน Google OAuth
       - Auto-provisioning: ดึง `email`, `display_name`, `avatar_url` สร้างลงตาราง `profiles` อัตโนมัติ
       - เข้าสู่ระบบสำเร็จ ➔ ปลดล็อค Auth Guard นำทางไปยัง `/calendar`
    2. **Sign-In with Email & Password**:
       - Input Email: ตรวจสอบ Regex RFC 5322 (มี `@` และ domain)
       - Input Password: ความยาว $\ge 6$ ตัวอักษร พร้อมปุ่มเปิด/ปิดตาดูรหัสผ่าน
       - กรณีกรอกผิด: แสดง Error State ชัดเจน (เช่น "อีเมลหรือรหัสผ่านไม่ถูกต้อง")
    3. **Sign-Up with Email (โหมดสมัครสมาชิก)**:
       - Input Email & Password
       - เมื่อสำเร็จ: Cloud Trigger จะสร้างโปรไฟล์ใน `profiles` และระบบแจกเล่มปฏิทินเริ่มต้น "ปฏิทินทั่วไป 📅" ให้อัตโนมัติ
    4. **Component States ที่ต้องเตรียม**:
       - `Normal State`: ฟอร์มว่างพร้อมกรอก
       - `Loading State`: ขณะกำลังยิง Auth Request ➔ ปุ่มเปลี่ยนเป็นสถานะโหลด และ Disable ป้องกันการกดย้ำ
       - `Error State`: กรอบช่องกรอกสีแดงอ่อนพร้อมข้อความเตือนด้านล่าง
       - `Offline State`: เตือนเมื่อไม่มีสัญญาณอินเทอร์เน็ต (การล็อกอินจำเป็นต้องใช้อินเทอร์เน็ต)

---

## 💻 3. Code Architecture & Routes (โดย Dev)
*บันทึก Route paths (`go_router`), Riverpod Provider names, และโครงสร้างไฟล์ที่สร้างแล้ว*

### 📁 Project Folder Structure (Clean Architecture)
```
lib/
├── app/
│   ├── app.dart                  # MasterActivityApp Widget (MaterialApp.router + ProviderScope)
│   └── routes.dart               # GoRouter configuration & routes setup (routerProvider)
├── core/
│   ├── network/
│   │   └── supabase_client_provider.dart  # Riverpod provider for SupabaseClient (supabaseClientProvider)
│   ├── theme/
│   │   ├── app_colors.dart       # Design Tokens: Hex colors (bg, surface, primary, postit colors, status)
│   │   ├── app_decorations.dart  # Design Tokens: BoxShadow, BorderRadius, Glassmorphic helper, Spacing constants
│   │   ├── app_text_styles.dart  # Design Tokens: Typography using GoogleFonts (Prompt & Outfit)
│   │   └── app_theme.dart        # ThemeData configuration for Light and Dark modes
│   ├── utils/                    # Core utilities helper directory (.gitkeep)
│   └── widgets/                  # Shared UI components directory (.gitkeep)
├── features/                     # Feature modules (Clean Architecture)
│   ├── auth/                     # Authentication feature folder (.gitkeep)
│   ├── calendar/                 # Master Calendar feature folder (.gitkeep)
│   ├── diary/                    # My Index Diary feature folder (.gitkeep)
│   ├── voting_space/             # Voting Space feature folder (.gitkeep)
│   ├── expense_splitter/         # Expense Splitter feature folder (.gitkeep)
│   └── subscription/             # Subscription & Payment feature folder (.gitkeep)
└── main.dart                     # Entry point: dotenv.load, Supabase.initialize, ProviderScope wrapping
```

### 🛣️ Defined Routes (`lib/app/routes.dart`)
| Path | Route Name | Description | Access Level |
|---|---|---|---|
| `/` | `home` | Home View (Dashboard, Today's Reel, Calendar Grid) | Protected / Guest Preview |
| `/login` | `login` | Login View (Google Sign-In, Guest link) | Public |
| `/calendar` | `calendar` | Master Multi-Calendar View | Protected |
| `/calendar/share/:shareToken` | `shared_calendar` | Public Shareable Calendar Read-Only View | Public Deep Link |
| `/diary` | `diary` | Post-it Diary & Mood Tracker View | Protected |
| `/voting/:roomId` | `voting` | Borda Count Voting Room | Protected / Deep Link |
| `/expense` | `expense` | Min-Cash-Flow Expense Splitter View | Protected |
| `/subscription` | `subscription` | Free / VIP Upgrade & Subscription Management | Protected |

### ⚡ Global Riverpod Providers
- `routerProvider` (`Provider<GoRouter>`): Defined in `lib/app/routes.dart`
- `supabaseClientProvider` (`Provider<SupabaseClient>`): Defined in `lib/core/network/supabase_client_provider.dart`
- `authRepositoryProvider` (`Provider<AuthRepository>`): Defined in `lib/features/auth/presentation/providers/auth_state_provider.dart`
- `authNotifierProvider` (`AsyncNotifierProvider<AuthNotifier, void>`): Defined in `lib/features/auth/presentation/providers/auth_notifier_provider.dart`

### 🧩 UI Decomposition & Motion Design System
- `EventDetailCardContent` Orchestrator (reduced from 786 to 142 lines)
  - `EventDetailDisplay` (`lib/core/widgets/event_modal/event_detail_display.dart`)
  - `EventEditForm` (`lib/core/widgets/event_modal/event_edit_form.dart`)
  - `CalendarBookSelector` (`lib/core/widgets/event_modal/calendar_book_selector.dart`) - Shared with `create_todo_form.dart`
- `CoreMasterCalendar` Orchestrator (reduced from 636 to 347 lines)
  - `DayCellWidget` (`lib/core/widgets/master_calendar/day_cell_widget.dart`)
  - `SelectionFrameOverlay` (`lib/core/widgets/master_calendar/selection_frame_overlay.dart`)
  - `CircularRevealTransition` (`lib/core/widgets/master_calendar/circular_reveal_transition.dart`)
- `LoginView` Presentation Shell (reduced from 607 to 408 lines)
  - `CastleAuthLayout` (`lib/features/auth/presentation/widgets/castle_auth_layout.dart`)
  - `StorybookDialog` (`lib/features/auth/presentation/widgets/storybook_dialog.dart`)
  - `AuthNotifier` (`lib/features/auth/presentation/providers/auth_notifier_provider.dart`)
- **Motion Design System v2.0 (Phase 1: Modal Morphing & Delight System)**:
  - `CozyMorphModalRoute` (`lib/core/widgets/motion/cozy_morph_modal_route.dart`): Origin-aware modal transition (`RectTween` + `Curves.easeOutBack` / `Curves.easeInCubic`) with dynamic modal height (`targetHeight`).
  - `CozyDelightButton` (`lib/core/widgets/motion/cozy_delight_button.dart`): Tactile button with text absorption and 6-star diamond particle burst (`SparkleBurstPainter`).
  - `motion.dart` (`lib/core/widgets/motion/motion.dart`): Motion library barrel export.
  - Active Modals Connected: `EventDetailCardModal` (330dp / 490dp), `CreateTodoModal` (440dp), `DiaryPostitModal` (380dp), `EditCalendarModal` (460dp).
- **Motion Design System v2.0 (Phase 2: Focus Canvas & Toolbox Tactile Motion)**:
  - Z-Index stability: Non-active elements keep original order; active elements bring to front only on drag start (`_handleDragStart`), prevented accidental reordering on tap.
  - Tactile lift & drop: Scale 1.08x, Tilt 3.5°, and elevated dual-shadow on long press pan.
  - `AnimatedTrashBinIcon` (`lib/core/widgets/focus_toolbox/animated_trash_bin_icon.dart`): Interactive trash bin with -28° lid open on drag hover, snap close, and `DustPuffPainter` particle cloud on item deletion.
  - Sticker corner peel micro-interaction in toolbox palette.
- **Motion Design System v2.0 (Phase 3: Ambient Atmosphere Loops & Gateway Transitions)**:
  - `AutoPauseAnimationMixin` (`lib/core/widgets/motion/auto_pause_animation_mixin.dart`): Three-level energy saving lifecycle observer pausing ambient Tickers on `AppLifecycleState != resumed`.
  - `RusticLogAppBar` (`lib/features/calendar/presentation/widgets/rustic_log_appbar.dart`): Ambient cat breathing (3200ms `Curves.easeInOutSine`), ivy branch breeze loop (4800ms `Curves.easeInOutSine`), and tap purr/sway micro-interactions.
  - Balcony Cat Tail Sway: Ambient cat tail swaying (-8° to +12°, 4000ms `Curves.easeInOut`) in `CatMascotPainter` and `CastleCatMascotWidget`.
  - Jelly Tab Switch: Squash & stretch tab switcher (`Cubic(0.34, 1.56, 0.64, 1.0)`, 350ms) in `CastleAuthForm`.
  - Reset Password Flying Envelope: Submit button folding into envelope and soaring up-right into the sky (`Curves.easeInOutBack`, 400ms) in `ResetPasswordView`.
  - Storybook Gateway Transition: Smooth camera zoom (0.94 -> 1.0) and fade transition (600ms `Curves.easeOutCubic`) entering `/calendar` in `lib/app/routes.dart`.

### 🔑 Environment Variables Configured (`.env` / `.env.example`)
- `SUPABASE_URL`
- `SUPABASE_ANON_KEY`
- `GOOGLE_CLIENT_ID_WEB`
- `GOOGLE_CLIENT_ID_ANDROID`

---

## 🔍 4. Audit & Review Findings (โดย Reviewer)
*บันทึกจุดที่ผ่าน/ไม่ผ่าน บั๊กที่พบ หรือ Edge Cases ที่ต้องระวัง*

### Sprint 1 — Task 1.3: ⚠️ ผ่านแบบมีเงื่อนไข
**วันที่ตรวจ**: 2026-08-11

**✅ ผ่าน**: Clean Architecture, Design Token ทุกตัว, Supabase/Riverpod/GoRouter infra, .env security (.gitignore ปิดกั้นถูกต้อง)

**🔧 Open Issues (ส่งต่อ Sprint ถัดไป)**:
| ID | ความรุนแรง | ไฟล์ | ปัญหา |
|---|---|---|---|
| BUG-001 | กลาง | `lib/main.dart:24` | `deprecated_member_use` suppress comment — ตรวจสอบ API ที่ถูกต้องของ `supabase_flutter ^2.17.1` |
| BUG-002 | กลาง | `lib/app/routes.dart` | ไม่มี Auth Redirect Guard — ต้องเพิ่มเมื่อ Auth Flow พร้อม (Task 1.4) |
| BUG-003 | ต่ำ | `lib/core/network/supabase_client_provider.dart` | ไม่มี initialized guard — อาจ crash ถ้า Supabase ยังไม่ init |

**⚠️ Edge Case ที่ทีมต้องระวัง**:
- Route `/` (home) ยังไม่มี auth check — guest เข้า home ได้โดยไม่ต้อง login จนกว่า BUG-002 จะถูกแก้

---

## 🚀 5. Environment & Release Configs (โดย Release/DevOps)
*บันทึกตัวแปร `.env`, App Versions, และการตั้งค่า Build*

*(ยังไม่มีข้อมูล - รออัปเดตจาก DevOps)*

---

## 🧠 6. High-Performance Storage Architecture (การบริหารจัดการข้อมูล 4 ระดับ)
*บันทึกมาตรฐานและแนวปฏิบัติเพื่อป้องกัน Memory Leak, ป้องกัน RAM บวม และควบคุมประสิทธิภาพสูงสุด*

### 📊 ตารางเปรียบเทียบคุณสมบัติ 4 ระดับ

| ประเภท | Hardware Location | ความเร็ว (Latency) | Persistence (ความคงทน) | Use Case ที่เหมาะสม | ข้อห้ามเด็ดขาด (Anti-Patterns) |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **1. RAM (State)** | ชิป RAM ของมือถือ | **เร็วที่สุด** (~0.0001 ms) | 💥 **หายทันทีเมื่อปิดแอป** | State หน้าจอปัจจุบัน, วาด Matrix ปฏิทิน, ค่า Animation, Focus Canvas | ❌ **ห้าม** เก็บก้อนข้อมูลประวัติย้อนหลังหลายๆ ปีใน RAM |
| **2. Cache (Temporary)** | RAM หรือไฟล์ชั่วคราว | **เร็วมาก** (~0.01 ms) | ⏳ **หายเมื่อหมดอายุ/เมมเต็ม** | ข้อมูลแปลงผลยากๆ (SVG, รูปภาพ, รายชื่อวันหยุดประจำปี) | ❌ **ห้าม** ใช้ Cache เป็นที่เก็บข้อมูลจริง (ห้ามไม่มี Fallback) |
| **3. Local Storage (SQLite)** | ชิป Flash ROM ในเครื่อง | **เร็ว** (~1-5 ms) | 🔒 **อยู่ถาวร (Offline-First)** | ข้อมูลปฏิทิน, กิจกรรม, ไดอารี่, ตาราง `local_pending_changes` | ❌ **ห้าม** รัน Query หนักๆ หรือทำ Full-Table Scan บน Main Thread |
| **4. Server (Supabase)** | Cloud PostgreSQL | **ช้าสุด** (~100-800 ms) | 🌐 **อยู่ถาวรข้ามเครื่อง** | ข้อมูลแบ็กอัป, ซิงค์ข้ามอุปกรณ์, สิทธิ์บัญชีและการชำระเงิน | ❌ **ห้าม** ยิงเรียก Server ตรงๆ จาก UI โดยไม่ผ่าน Local First |

### 🛡️ กฎเหล็กการเขียนและการลบ:
1. **Write Pipeline**: `RAM (UI 0ms) ➔ SQLite (Persistent + Outbox Queue) ➔ Server (Background Sync เมื่อต่อเน็ต)`
2. **Delete Optimization**: คำสั่ง `DELETE` ในตาราง `local_pending_changes` จะต้องเก็บแค่ `table_name` และ `record_id` โดยตั้ง `payload_json = null` เสมอ เพื่อประหยัดพื้นที่ดิสก์และลดการส่งข้อมูลที่ไม่จำเป็น

