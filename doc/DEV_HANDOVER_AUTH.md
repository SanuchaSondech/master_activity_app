# 🏰 เอกสารส่งมอบงานพัฒนาหน้าจอเข้าสู่ระบบ (Dev Handover: Castle Auth Screen)

> **สถานะ**: อนุมัติการออกแบบ (Design Approved V12.4)  
> **ไฟล์ต้นแบบที่ใช้งานจริง**: [`doc/prototype/castle_login.html`](file:///c:/MyGame/MasterActivityApp/doc/prototype/castle_login.html)  
> **ไฟล์สไตล์แบบแยกส่วน**: [`doc/prototype/css/castle_login.css`](file:///c:/MyGame/MasterActivityApp/doc/prototype/css/castle_login.css)  
> **ไฟล์ตรรกะปฏิสัมพันธ์**: [`doc/prototype/js/castle_login.js`](file:///c:/MyGame/MasterActivityApp/doc/prototype/js/castle_login.js)  
> **เป้าหมายใน Flutter**: [`lib/features/auth/presentation/views/login_view.dart`](file:///c:/MyGame/MasterActivityApp/lib/features/auth/presentation/views/login_view.dart)

---

## 📌 1. ข้อกำหนดและหลักการออกแบบ (Core Philosophy)
1. **Cozy Storybook & Cats & Soup Aesthetic**: อบอุ่น นุ่มนวล เสมือนเดินเข้าไปในกระท่อมเทพนิยาย
2. **0% Emojis (ห้ามใช้อิโมจิระบบเด็ดขาด)**: ไอคอนทุกชิ้นต้องเป็น FontAwesome หรือ Custom Vector SVG ป้องกันภาพลักษณ์ AI ทั่วไป
3. **Strict Auth-Gated**: ไม่อนุญาตให้มีโหมด Guest หรือปุ่มข้าม (ต้องยืนยันตัวตนผ่าน Google OAuth หรือ Email/Password เท่านั้น)
4. **Zero-Scroll Viewport Layout**: โครงสร้างทั้งหมดต้องฟิตพอดีกับหน้าจอมือถือมาตรฐาน (ความสูง ~844px) โดยไม่ต้องเลื่อนหน้าจอ

---

## 🎨 2. โทนสีและทฤษฎีคู่สี 2 บรรยากาศ (Dual-Atmosphere Color Tokens)

เมื่อผู้ใช้สลับระหว่าง **"เข้าสู่ระบบ"** และ **"สมัครสมาชิกใหม่"** องค์ประกอบทั้ง 4 ส่วน (หลังคา, ซุ้มประตู, แถบสวิช, และผืนผ้าใบพื้นหลัง) จะเปลี่ยนโทนสีพร้อมกันแบบ Synchronized (0.5s Ease):

| Token Variable | โหมด 1: เข้าสู่ระบบ (Sunset Terracotta) | โหมด 2: สมัครสมาชิก (Morning Meadow Sage) |
| :--- | :--- | :--- |
| `--mode-primary` | `#E07A5F` (ส้มคอรัลดินเผา) | `#6E9A82` (เขียวเซจมิ้นท์) |
| `--mode-primary-dark` | `#B3583F` (เงาหลังคา/รอยต่อ) | `#4F7561` (เงาหลังคา/รอยต่อ) |
| `--mode-glow` | `rgba(224, 122, 95, 0.28)` | `rgba(110, 154, 130, 0.28)` |
| `--door-gradient` | `#EB886E` ➔ `#E07A5F` ➔ `#C8634A` | `#8FC0A7` ➔ `#6E9A82` ➔ `#4F7561` |
| `--mode-bg-canvas` | `#FAF6EE` (กระดาษอุ่น) | `#EDF4F0` (หมอกเช้าไอเย็น) |
| `--body-bg-color` | `#E8DCCB` | `#DDE7E1` |

### โทนสีสถาปัตยกรรมคงที่ (Fixed Timber Tokens):
* เส้นขอบโครงสร้างไม้เข้ม (`--wood-dark`): `#4A3E37` (ความหนาขอบ 2.0px - 3.5px)
* คานไม้และเสาค้ำ (`--wood-frame`): `#7D5333`
* ไม้ชายคาบ้านและกรอบซุ้มประตู (`--wood-warm`): `#B88554`
* ผนังห้องกระดาษสา (`--wall-paper`): `#FFFDF8`
* หมุดทองเหลืองและโคมไฟ (`--brass-gold`): `#F4A261`

---

## 🏗️ 3. แผนผังคอมโพเนนต์และการพัฒนาใน Flutter

```mermaid
graph TD
    A[LoginView Single-Screen Frame] --> B[AtticRoofWidget ยอดหลังคาและปล่องควัน]
    B --> B1[Chimney & Vector Smoke Puffs]
    B --> B2[Gable Roof & Scalloped Shingles]
    B --> B3[Attic Window & Interactive Mascot Cat]
    
    A --> C[CottageBody Timber Wall Card]
    C --> C1[BrandHeader Master Activity]
    C --> C2[JellySwitcher เข้าสู่ระบบ / สมัครสมาชิก]
    C --> C3[GoogleSignInButton Brass Style]
    C --> C4[EmailInputField with Clear Button]
    C --> C5[PasswordInputField with Forgot Pass & Rules]
    C --> C6[CastleDoorButton Grand Arched Portal]
    
    A --> D[Foundation Cobblestones]
    A --> E[LegalFooter Terms & Privacy Links]
```

---

## 🕹️ 4. สเปกปฏิสัมพันธ์ระดับไมโคร (Micro-Interaction Specifications)

### 4.1 น้องแมวเล่นจ๊ะเอ๋ (Peekaboo Mascot State Machine)
น้องแมวส้มในหน้าต่างกลมห้องใต้หลังคา (`#window-cat`) มีพิกัดอุ้งเท้าซ้าย-ขวา (`cat-paw-l`, `cat-paw-r`):
* **State 0 (Idle ปกติ)**: อุ้งเท้าวางพักบนขอบหน้าต่างไม้ล่าง (`cy: 83`) น้องแมวหายใจช้าๆ (Breathe animation: `translateY(-1.5px)`)
* **State 1 (Focus ช่องรหัสผ่าน & ซ่อนรหัส)**: 
  * อุ้งเท้าซ้ายยกขึ้น: `Transform.translate(Offset(4, -15))`
  * อุ้งเท้าขวายกขึ้น: `Transform.translate(Offset(-4, -15))`
  * ผลลัพธ์: อุ้งเท้าทั้งสองข้างยกขึ้นปิดตาน้องแมวพอดี 🙈
* **State 2 (กดปุ่มรูปลูกตาเพื่อดูรหัสผ่าน)**:
  * อุ้งเท้าซ้ายลดลงมาแอบเหล่: `Transform.translate(Offset(2, -6))`
  * อุ้งเท้าขวายังปิดตาอยู่: `Transform.translate(Offset(-4, -15))`
  * ผลลัพธ์: น้องแมวเปิดตาข้างเดียวแอบดูรหัสผ่าน 😼
* **State 3 (Focus ช่องอีเมล)**:
  * หัวแมวเอียงก้มมองลงมาที่ช่องพิมพ์: `Transform.translate(Offset(0, 2))`

### 4.2 สวิชเยลลี่ดึ๋งๆ (Jelly Pill Mode Switcher)
* **โครงสร้าง**: รางพื้นหลังสีครีมไม้ `#EFE4D6` ขอบ `#4A3E37` หนา 2px, รัศมีโค้ง `16px`, ความสูง `44px`
* **ตัวเลื่อนสวิชเยลลี่ (`jelly-pill`)**: สีขาวนุ่ม คลีน สะอาดตา ไร้เส้นคาด ขอบ 1.8px, รัศมีโค้ง `12px`
* **ฟิสิกส์การเลื่อน (Spring Overshoot)**:
  * ใน CSS: `cubic-bezier(0.34, 1.56, 0.64, 1)` เวลา 420ms
  * ใน Flutter: `Curves.easeOutBack` หรือ `Curves.elasticOut` ร่วมกับ `AnimatedAlign` / `AnimatedContainer`

### 4.3 ประตูใหญ่เปิดปราสาท (Tactile Castle Portal)
* **โครงสร้าง**: ซุ้มโค้งโรมาเนสก์ สูง `80px`, กรอบนอกไม้ฮันนี่โอ๊ค `#B88554`, บานประตูไม้คู่พร้อมลายเส้นตั้ง
* **แผ่นป้ายผลักทองเหลือง/งาช้าง (`brass-push-plate`)**: ติดหมุดทองเหลือง 4 มุม ล้อมกรอบ 2px
* **ฟิสิกส์การกด (Tactile Thump)**:
  * เมื่อแตะค้าง (`onTapDown`): ยุบตัว `Transform.translate(Offset(0, 3))` สเกล `0.99` ลดระยะเงาลง เพื่อให้ความรู้สึกเหมือนกำลังผลักบานประตูไม้ของจริง

---

## 💻 5. การเชื่อมต่อกับ Supabase & Riverpod ใน Flutter

### 5.1 ตรรกะการตรวจสอบ (Validation Rules)
```dart
String? validateEmail(String? value) {
  if (value == null || value.trim().isEmpty) return 'กรุณากรอกอีเมล';
  final regex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
  if (!regex.hasMatch(value.trim())) return 'รูปแบบอีเมลไม่ถูกต้อง';
  return null;
}

String? validatePassword(String? value) {
  if (value == null || value.trim().isEmpty) return 'กรุณากรอกรหัสผ่าน';
  if (value.trim().length < 6) return 'รหัสผ่านต้องมีอย่างน้อย 6 ตัวอักษร';
  return null;
}
```

### 5.2 การแจ้งเตือน Toast สไตล์อบอุ่น (Cozy SnackBar)
* ห้ามใช้กล่องสีแดงจัด ให้ใช้พื้นหลังโทนเนยอุ่น `#FFF1C5` ขอบไม้สีเข้ม `#4A3E37` ตัวหนังสือสีเข้ม `#4A3E37`
* ข้อความภาษาไทยเป็นมิตร เช่น *"ประตูเปิดออกแล้ว ยินดีต้อนรับกลับบ้าน"*, *"ยินดีต้อนรับสมาชิกใหม่ แจกปฏิทินเล่มแรกให้แล้ว"*

---

## 📁 6. รายการไฟล์ใน `doc/prototype` ที่พร้อมใช้งาน
```
c:\MyGame\MasterActivityApp\doc\prototype\
├── index.html               # พอร์ทัลสารบัญต้นแบบ เลือกระบบทดสอบ
├── castle_login.html        # หน้าจอเข้าสู่ระบบปราสาทแมว V12.4 (ตัวเต็ม)
├── css/
│   ├── castle_login.css     # สไตล์ชีตแยกส่วน คุมโทนสีและอนิเมชันทั้งหมด
│   └── styles.css           # สไตล์ชีตหลักสำหรับ Calendar Workspace
├── js/
│   ├── castle_login.js      # ตรรกะจ๊ะเอ๋ สลับโหมด และตรวจสอบฟอร์ม
│   ├── app.js               # ตรรกะ Calendar Workspace
│   └── calendar_svg_factory.js # SVG Factory สำหรับปฏิทินตั้งโต๊ะ
├── components/              # ชิ้นส่วนแยก Calendar Screen
└── assets/svg/              # กราฟิก SVG ปฏิทินและหิ้งไม้
```
