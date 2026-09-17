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
   - ควบคุม Lifecycle, Controllers, Validation และการติดต่อกับ Supabase/Auth Service
   - โค้ดกระชับ อ่านง่าย และมีความยาวไม่เกิน 300–400 บรรทัด
