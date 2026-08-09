# ข้อกำหนดแวดล้อมระบบและเทคโนโลยี (Environment & Tech Stack Specification)

เอกสารสรุปข้อกำหนดสภาพแวดล้อม แพ็กเกจมาตรฐาน และสถาปัตยกรรมสำหรับพัฒนาระบบด้วย Flutter (iOS, Android, Web)

---

## 1. ข้อกำหนดสภาพแวดล้อมการพัฒนา (Development Environment)

- **Framework**: Flutter SDK `3.x` (Stable Channel)
- **Language**: Dart `3.x`
- **Target Platforms**:
  - **iOS**: Target SDK iOS 13.0 ขึ้นไป
  - **Android**: minSdk 21 (Android 5.0), targetSdk 34 (Android 14)
  - **Web**: Chrome / Safari / Edge (Responsive Web View)

---

## 2. แพ็กเกจและไลบรารีมาตรฐาน (Core Tech Stack & Dependencies)

### 🧠 2.1 State Management: `flutter_riverpod`
- **Package**: `flutter_riverpod: ^2.x.x`, `riverpod_annotation`
- **วัตถุประสงค์**: ใช้เป็นสมองกลางในการจัดการ State ของแอพพลิเคชั่น
- **มาตรฐาน**:
  - ใช้ `AsyncNotifier` และ `FutureProvider` สำหรับดึงและอัปเดตข้อมูล Supabase
  - มีระบบ Compile-time Safety และแยก State ออกจาก UI เด็ดขาด

### 🚦 2.2 Navigation & Deep Linking: `go_router`
- **Package**: `go_router: ^13.x.x`
- **วัตถุประสงค์**: จัดการการเปลี่ยนหน้า และการอ่าน URL บนเว็บ/มือถือ
- **มาตรฐาน**:
  - รองรับการเปิดลิ้งก์ที่เพื่อนแชร์มา (Deep Linking) เช่น `/vote/:roomId` หรือ `/calendar/share/:shareToken`
  - รองรับ Redirect Authentication (ถ้ายังไม่ได้ Login ด้วย Google ให้เด้งไปหน้า Login ก่อน)

### 🎨 2.3 UI Styling & Custom Design System (CSS-Style Centralized Theme)
- **Packages**: `google_fonts`, `flutter_svg`, `flex_color_scheme` (ทางเลือกเพิ่มเติม)
- **โครงสร้างไฟล์ระบบดีไซน์ (`lib/core/theme/`)**:
  - `app_colors.dart`: นิยามโค้ดสีกลางทั้งหมด (สีพาเลทหลัก, สีโพสต์อิทแต่ละประเภท, สีธีม Dark/Light) เหมือน CSS Variables
  - `app_text_styles.dart`: นิยามสไตล์ฟอนต์ภาษาไทย (`Prompt` / `Kanit`) และภาษาอังกฤษ (`Outfit`)
  - `app_decorations.dart`: นิยามการตกแต่งส่วนประกอบ UI (กรอบโพสต์อิท, เงาการ์ด, เอฟเฟกต์ Glassmorphism)
- **แนวทางเขียน**: เน้นเขียน Custom Theme ผ่าน Centralized Tokens เพื่อความยืดหยุ่น 100% เหมือนเขียน CSS

### ⚡ 2.4 Backend Service: `supabase_flutter`
- **Package**: `supabase_flutter: ^2.x.x`
- **วัตถุประสงค์**: เชื่อมต่อฐานข้อมูล PostgreSQL, Authentication, Realtime Sync, และ Storage
- **มาตรฐาน**:
  - ให้บริการ Client ผ่าน Riverpod Provider (`supabaseClientProvider`)
  - จัดการระบบ Login ผ่าน **Google Sign-In** และ Auto-refresh Session Token

### 🔐 2.5 Security & Environment Secrets: `flutter_dotenv`
- **Package**: `flutter_dotenv: ^5.x.x`
- **ไฟล์โครงสร้าง**:
  - `.env`: เก็บค่า `SUPABASE_URL`, `SUPABASE_ANON_KEY`, `GOOGLE_CLIENT_ID_WEB`, `GOOGLE_CLIENT_ID_ANDROID` (ห้าม Push ขึ้น Git)
  - `.env.example`: ไฟล์ตัวอย่างโครงสร้างคีย์สำหรับทีมพัฒนา
  - `.gitignore`: ระบุซ่อนไฟล์ `.env` และ Build artifacts ทั้งหมด

---

## 3. โครงสร้างโฟลเดอร์ตาม Clean Architecture (Folder Structure)

```
lib/
├── app/
│   ├── app.dart                   # MaterialApp.router Setup
│   ├── config/ (routes.dart, constants.dart)
│   └── di/ (riverpod providers registry)
├── core/
│   ├── network/ (supabase_client_provider.dart)
│   ├── theme/
│   │   ├── app_colors.dart        # Palette & CSS Variables Equivalent
│   │   ├── app_text_styles.dart   # Google Fonts Spec
│   │   └── app_decorations.dart   # Card Decorations & Shadows
│   ├── utils/ (date_formatter.dart, debt_calculator.dart)
│   └── widgets/ (custom_button.dart, post_it_card.dart)
└── features/
    ├── auth/                      # Google Sign-In & Profile
    ├── calendar/                  # Multi-Calendar & Overlay View
    ├── diary/                     # Post-it Journal & Friend Pin Requests
    ├── voting_space/              # Vote Space & Rank Voting
    ├── expense_splitter/          # Matrix Expense Table & Min-Cash-Flow Settler
    └── subscription/              # Freemium Paywall & Upgrade
```

---

## 4. รายการแพ็กเกจย่อยที่แนะนำสำหรับฟีเจอร์เฉพาะ (Feature Plugins)

- **Home Screen Widgets (Mobile)**: `home_widget`
- **Drag & Drop Reordering (Vote Space)**: `reorderables` / `implicitly_animated_reorderable_list`
- **QR Code Generation (PromptPay)**: `qr_flutter`
- **Image Picker & Storage (Post-it Diary)**: `image_picker`
