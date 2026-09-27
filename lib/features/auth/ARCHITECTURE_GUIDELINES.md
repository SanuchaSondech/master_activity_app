# 📖 มาตรฐานและแนวทางการออกแบบสถาปัตยกรรมโมดูลเข้าสู่ระบบ (Auth Architecture & Lego Guidelines)

> **ปรัชญาหลัก (Core Philosophy):**
> *"แยกส่วนเพื่อความง่ายในการพัฒนา และรวมกันเพื่อความง่ายในการใช้งาน"*
> *(Separation of Concerns for Maintainability, Composition for Seamless Usability)*

---

## 🏛️ 1. สถาปัตยกรรมและการแบ่งเลเยอร์แบบเลโก้ (Lego Component Hierarchy)

```text
┌─────────────────────────────────────────────────────────────────────────┐
│ Level 3: Viewport & Views (lib/features/auth/presentation/views/)       │
│          - LoginView (หน้ารวม จัดการ State, Animation Controllers,      │
│            Layout Constraints, และประกอบชิ้นส่วนเลโก้เข้าด้วยกัน)       │
└────────────────────────────────────┬────────────────────────────────────┘
                                     │ ประกอบจาก (Composed of)
┌────────────────────────────────────▼────────────────────────────────────┐
│ Level 2: Lego Section Widgets (lib/features/auth/presentation/widgets/) │
│          - CastleRoofSection (หลังคาจั่ว, ปล่องไฟ, ควันลอย, โครงสร้าง)  │
│          - CastleCatMascotWidget (หน้าต่างใต้หลังคา, อนิเมชันแมว, อุ้งเท้า)│
│          - CastleCottageBody (ผนังบ้าน, เสาไม้ซ้าย-ขวา, เถาวัลย์, โคมไฟ) │
│          - CastleAuthForm (หัวข้อแบรนด์, แท็บสลับโหมด, Google, TextFields)│
│          - CastleDoorSection (บานประตูไม้คู่, ปุ่มแผ่นป้ายทองเหลือง)     │
│          - CastleFoundationStones (ฐานหินด้านล่าง)                      │
│          - CastleLegalFooter (ข้อความเงื่อนไขและนโยบายความเป็นส่วนตัว)  │
└────────────────────────────────────┬────────────────────────────────────┘
                                     │ เรียกใช้ (Rendered by)
┌────────────────────────────────────▼────────────────────────────────────┐
│ Level 1: Vector Atoms & Painters (auth/presentation/widgets/painters/)  │
│          - CastleRoofPainter (วาดกระเบื้องหลังคา Strict Clip, กังหันลม) │
│          - CatMascotPainter (วาดตัวแมว Chibi, ตา, หู, ลาย, อุ้งเท้า)    │
│          - TimberPlankPainter, IvyVinesPainter, HangingLanternPainter   │
│          - DoorPlanksPainter, GoogleLogoPainter, IronHingeStrap, Rivet  │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🎨 2. มาตรฐานธีมและบรรยากาศแบบไดนามิก (Theme & Atmosphere Standards)

ชุดสีถูกแยกออกจาก Logic และจัดเก็บใน `lib/core/theme/castle_theme.dart`:

| บรรยากาศ (Theme) | โหมดการใช้งาน | สีหลัก (Primary) | สายพันธุ์น้องแมว | โทนสีขน & ลวดลาย | สีนัยน์ตา |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Sunset Terracotta** | เข้าสู่ระบบ (Login) | `#E07A5F` (ดินเผา) | **Ginger Tabby (แมวส้ม)** | ขนส้มฮันนี่ขิง (`#F7A55C`) ลายคาราเมล (`#D6732B`) | ช็อกโกแลตประกายทอง (`#382922`) |
| **Morning Meadow Sage** | สมัครสมาชิกใหม่ (Sign-Up) | `#6E9A82` (เสจป่าสน) | **Silver Meadow Tabby (แมวหมอก)** | ขนครีมนมหมอกเงิน (`#EAE5DE`) ลายเสจเขียว (`#6E8E7D`) | เขียวมรกตไพรลึก (`#2A3D32`) |

* **การสลับบรรยากาศ (Color Lerp)**: ใช้ `CastleAtmosphereTheme.lerp(a, b, t)` ภายใน `CurvedAnimation(curve: Curves.easeInOutCubic)` 450ms เพื่อให้สีทุกพิกเซลผันแปรอย่างต่อเนื่อง 60/120fps

---

## 📐 3. กฎความรับผิดชอบของชิ้นส่วนเลโก้ (Lego Responsibility Rules)

1. **`Level 1: Vector Painters`**:
   - เป็น Pure `CustomPainter` หรือ `StatelessWidget` ขนาดจิ๋ว
   - ไม่มี State ภายใน รับค่าผ่าน Constructor เท่านั้น
   - ใช้ `shouldRepaint` อย่างแม่นยำเพื่อป้องกันการ Re-render เกินจำเป็น

2. **`Level 2: Lego Widgets`**:
   - เป็นอิสระจากกัน (Self-contained)
   - ไม่ผูกติดกับ Global State หรือ Provider โดยตรง รับ Callback (`onSubmit`, `onSwitchMode`, `onTermsTap`) และ Animation จากภายนอก
   - สามารถนำไป Reuse หรือจัด Layout ใหม่ได้ง่ายเหมือนชิ้นส่วนเลโก้

3. **`Level 3: Orchestrator View`**:
   - ควบคุม Lifecycle, Controllers, Validation และการติดต่อกับ Supabase/Auth Service ผ่าน `authRepositoryProvider`
   - โค้ดกระชับ อ่านง่าย และมีความยาวไม่เกิน 300–400 บรรทัด

---

## 🌐 4. สถาปัตยกรรม Clean Architecture & ระบบยืนยันอีเมล (Confirm Email Flow)

```text
features/auth/
├── data/datasources/
│   └── auth_remote_datasource.dart    # 🌐 Data Layer: จัดการ Supabase Auth API & Deep Links
├── domain/repositories/
│   └── auth_repository.dart           # 🏛️ Domain Layer: Business Logic, แปลง Error ภาษาไทย, SignUp/SignIn Outcomes
└── presentation/
    ├── providers/
    │   └── auth_state_provider.dart   # 🔄 Riverpod Providers (authRepositoryProvider, currentUserProvider, GoRouter listener)
    └── views/
        └── login_view.dart            # 🏰 Storybook View: แจ้งเตือนยืนยันอีเมล & ส่งลิงก์ใหม่อีกครั้ง
```

### กระบวนการยืนยันอีเมล (Confirm Email Cycle):
1. **สมัครสมาชิก (Sign Up)**:
   - เมื่อผู้ใช้กดสมัครสมาชิก Supabase จะสร้าง User แต่ `session` จะเป็น `null` (เนื่องจากเปิดฟังก์ชัน Confirm Email)
   - `AuthRepositoryImpl` จะส่งคืน `SignUpOutcome(requiresEmailConfirmation: true)`
   - ระบบจะแสดงกล่องข้อความนิทาน **"ส่งนกพิราบนำสารแล้ว ✉️"** แจ้งเตือนให้ผู้ใช้เปิดอีเมลและกดยืนยันตัวตน พร้อมสลับแท็บไปยังโหมดเข้าสู่ระบบโดยอัตโนมัติ
2. **พยายามเข้าสู่ระบบก่อนยืนยัน (Unconfirmed Login Attempt)**:
   - หากผู้ใช้พยายามล็อกอินก่อนกดยืนยันลิงก์ในอีเมล Supabase จะตอบกลับว่า `Email not confirmed`
   - `AuthRepositoryImpl` จะแปลงเป็น `SignInOutcome(emailNotConfirmed: true)`
   - ระบบจะแสดงกล่องข้อความ **"ยังไม่ได้ยืนยันอีเมล 🕊️"** พร้อมปุ่ม **"ส่งลิงก์อีกครั้ง"** เพื่อให้ขอรับลิงก์ยืนยันใหม่ได้ทันที
3. **การกดลิงก์จากอีเมล (Deep Link Callback)**:
   - ปลายทางถูกตั้งค่าเป็น `io.supabase.masteractivityapp://login-callback/` ซึ่งลงทะเบียนไว้ใน Android Intent-Filter
   - เมื่อผู้ใช้กดลิงก์ในมือถือ ระบบจะเปิดแอปขึ้นมาและยืนยันตัวตนทันที
   - `onAuthStateChange` จะอัปเดตสถานะและ GoRouter จะนำพาเข้าสู่หน้าปฏิทิน (`/calendar`) โดยอัตโนมัติ
