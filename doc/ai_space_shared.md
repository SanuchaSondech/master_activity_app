# AI Space Shared Memory (สมุดบันทึกส่งต่อข้อมูลส่วนกลางระหว่าง AI ทีม)

เอกสารกลางสำหรับให้ทีม AI ทั้ง 6 ตัว (Planner, Database Engineer, Designer, Dev, Reviewer, Release/DevOps) บันทึกและอ่านข้อมูลส่งต่อระหว่างกัน เพื่อสร้าง Single Source of Truth

---

## 🗄️ 1. Database & Schema Specifications (โดย Database Engineer)
*บันทึกตาราง, Columns, Foreign Keys, และ RLS Policies ที่สร้างเสร็จแล้ว*

*(ยังไม่มีข้อมูล - รออัปเดตจาก Database Engineer ใน Sprint 1)*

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
- **Login View**: Warm Cream bg + Floating Post-it background decoration + Glassmorphic Login Box + Google Sign-In Button + Guest preview link
- **Home View**: Header greeting + Master Calendar Segment Grid + Today's Post-it Horizontal Reel + Terracotta Coral FAB (+)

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
