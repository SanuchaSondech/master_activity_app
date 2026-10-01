  # 🎨 Phase 4: Theme Matrix, Barn Door Perks & Security Integration

> **Phase**: 4 of 4  
> **เป้าหมาย**: ผสานระบบ 2-Axis Theme Matrix, สร้าง Barn Door Premium Accordion, แผงความปลอดภัย & บัญชีผู้ใช้ และประกอบหน้าจอหลักพร้อมลงทะเบียน GoRouter `/profile`  
> **Commit เป้าหมาย**: `feat(profile): theme matrix integration, premium perks accordion, and security panel`  
> **สถานะ**: 📝 พร้อมดำเนินการ (Pending Execution)  

---

## 📋 1. วัตถุประสงค์และขอบเขตงาน (Objective & Scope)

เฟสนี้คือการประกอบชิ้นส่วนทั้งหมดเข้าด้วยกันอย่างสมบูรณ์แบบตามสเปก v2.0.0 ครอบคลุม:
1. **การผสานระบบธีมและพาเลทสี 2-Axis Matrix (`ThemeMatrixSection`)**:
   - เชื่อมต่อกับ `allThemeSkinsProvider` และ `allColorPalettesProvider` จาก `lib/core/theme/theme.dart`
   - แถบแคปซูลสกินตัวละคร (Cat เปิดใช้งาน, Hamster, Dog, Rabbit มาร์กสถานะล็อก)
   - แถบ Swatch สี 6 ช่อง (Toast Butter เปิดใช้งาน, Frosty Ocean, Sweet Lavender, Forest มาร์กสถานะล็อก)
   - ป๊อปอัปแจ้งเตือนมาตรฐานเมื่อแตะรายการที่ล็อกอยู่: `ComingSoonDialog`
2. **สิทธิพิเศษพรีเมียมประตูโรงนา (`BarnDoorAccordion`)**:
   - แถบหัว Accordion โทนสีแอปริคอต-อำพันนุ่มนวล พร้อมลูกศรหมุนเปิด-ปิดแบบอนิเมชัน
   - การ์ดสิทธิประโยชน์กระชับ 4 รายการ (ธีม/สี, ของตกแต่งปฏิทิน 4➔12 ชิ้น, ปฏิทิน 3➔6 เล่ม, สนับสนุนผู้พัฒนา)
   - ปุ่ม CTA แผนรายเดือนพร้อมสติกเกอร์ชานมไข่มุก (`icon_boba_tea.svg`) และแผนรายปีสุดคุ้ม
3. **แผงความปลอดภัยและบัญชี (`SecurityAccountPanel`)**:
   - กล่องรายการรวม (Unified Utility Panel) สไตล์กระดาษโบราณ
   - แถวรีเซ็ตรหัสผ่าน (`icon_key.svg`): รองรับการส่งอีเมลผ่าน Supabase Auth
   - แถวออกจากระบบ (`icon_logout.svg`): สถานะอันตราย (สีส้มอิฐ `#C85A3F`) พร้อมยืนยัน Dialog ก่อน Logout
   - ส่วนท้าย: ลิงก์นโยบายความเป็นส่วนตัวและเวอร์ชันแอป `Master Activity • v1.0.0`
4. **ประกอบหน้าจอและลงทะเบียน Route (`ProfileView` & `routes.dart`)**:
   - รวมทุก Section เข้าด้วยกันใน `ProfileView` รองรับ 120 FPS ไม่กระตุก
   - ลงทะเบียน Route `/profile` ใน `lib/app/routes.dart` พร้อม Auth Guard

---

## 🎨 2. ดีไซน์และรายละเอียดทางเทคนิค (Component Specifications)

### 2.1 แถบเลือกธีมและพาเลทสี 2-Axis Matrix (`lib/features/profile/presentation/widgets/theme_matrix/theme_matrix_section.dart`)
- **การเชื่อมต่อ Providers**:
  - `allThemeSkinsProvider`: ดึงรายการ Skin ทั้งหมด
  - `allColorPalettesProvider`: ดึงรายการ Palette ทั้งหมด
  - `selectedSkinKeyProvider`: อ่าน/เขียนค่า Skin Key ปัจจุบัน
  - `selectedPaletteKeyProvider`: อ่าน/เขียนค่า Palette Key ปัจจุบัน
- **แคปซูลสกินตัวละคร (Character Theme Capsules)**:
  - แมวเหมียว (`theme_cat.svg`): สถานะ Active (กรอบไม้เด่นชัด มีเงา 3D ต่ำ)
  - แฮมสเตอร์ (`theme_hamster.svg`), เจ้าหมา (`theme_dog.svg`), กระต่าย (`theme_rabbit.svg`): สถานะ Locked แสดงแม่กุญแจสีขาวบนป้ายส้มอิฐ `assets/svg/icons/icon_lock_padlock.svg`
  - การแตะไอเทมที่ล็อก: แสดง `ComingSoonDialog`
- **การ์ดแถบสี 6 ช่องไดนามิก (`PaletteSwatchCard` - Zero Hardcoding Rule)**:
  - วาดรูปแบบพื้นฐานโครงสร้างแคปซูล 6 ช่องว่างเปล่า (Base 6-Slot Swatch Layout)
  - ต่อ 1 ไฟล์ JSON พาเลท (`assets/palettes/*.json`) ดึงเอาสีจาก 6 Keys สำคัญที่มีสัดส่วนพื้นที่ในหน้าจอเยอะที่สุดมาระบายลงใน 6 ช่อง:
    1. `tokens.background` (สัดส่วน ~45% - พื้นหลังจอ)
    2. `tokens.surface` (สัดส่วน ~25% - พื้นผิวการ์ด/กล่อง)
    3. `tokens.primary` (สัดส่วน ~12% - ปุ่มหลัก/ไฮไลต์สำคัญ)
    4. `tokens.secondary` (สัดส่วน ~8% - สีรอง/แท็กสถานะ)
    5. `tokens.accent` (สัดส่วน ~5% - สีประกาย/จุดดึงสายตา)
    6. `tokens.woodDark` (สัดส่วน ~5% - สีกรอบไม้/ตัวอักษร)
  - พาเลทที่กำลังเปิดใช้งาน (Active เช่น `cozy-classic`): แสดงเครื่องหมายถูกสีขาว (`✓`)
  - พาเลทที่ติดล็อก (Locked เช่น `frosty_ocean`, `sweet_lavender`): แสดง Badge แม่กุญแจสีขาวบนป้ายส้มอิฐ `assets/svg/icons/icon_lock_padlock.svg`
  - เมื่อผู้ใช้แตะพาเลทที่ปลดล็อกแล้ว: สลับพาเลททันทีผ่าน `selectedPaletteKeyProvider.notifier.setPaletteKey(...)`
  - เมื่อแตะพาเลทที่ติดล็อก: เปิด `ComingSoonDialog`
- **กล่องแจ้งเตือน `ComingSoonDialog` (`lib/features/profile/presentation/widgets/shared/coming_soon_dialog.dart`)**:
  - หัวข้อ: `"Coming Soon"`
  - ข้อความ: `"ระบบเปลี่ยนธีมแอปพลิเคชั่นและพาเลทสีกำลังอยู่ในกระบวนการพัฒนา อดใจรอสักครู่นะครับ"`
  - ปุ่มปิด: ปุ่มสัมผัส 3D สีไม้โทนอบอุ่น


---

### 2.2 สิทธิพิเศษพรีเมียมประตูโรงนา `BarnDoorAccordion` (`lib/features/profile/presentation/widgets/perks/barn_door_accordion.dart`)
- **แถบหัวข้อ Accordion (Header Bar)**:
  - พื้นหลังไล่เฉด: `LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFF5CFB0), Color(0xFFE8B48F)])`
  - ขอบไม้หนา: `2px solid #452E1E`, มุมโค้งมน `14px`
  - ข้อความหลัก: `"ปลดล็อกฟีเจอร์ทั้งหมด"` (สี `#3A1C0B`, `FontWeight.w900`)
  - ข้อความรอง: `"เริ่มต้นเพียง 49 บาท/เดือน"` (สี `#5E361A`, `FontWeight.w800`)
  - ไอคอนลูกศร `icon_chevron_down.svg`: หมุน 180 องศาอย่างนุ่มนวลเมื่อกางออก
- **เนื้อหาด้านในเมื่อกางออก (Collapsible Interior)**:
  - การ์ดสิทธิประโยชน์ 4 ใบ (`CozyPerkCard`):
    1. 🎨 ธีมและพาเลทสี ➔ `ปลดล็อกทุกชนิด` (`icon_palette.svg`)
    2. 🏡 เพิ่มจำนวนของตกแต่งปฏิทิน ➔ `4 ➔ 12 ชิ้น` (`icon_home_decor.svg`)
    3. 📅 เพิ่มจำนวนปฏิทินที่สร้างได้ ➔ `3 ➔ 6 เล่ม` (`icon_calendar.svg`)
    4. 💖 สนับสนุนผู้พัฒนา ➔ `ขอบคุณค้าบ` (`icon_heart.svg`)
- **ปุ่มสมัครสมาชิก (Subscription CTA Buttons)**:
  - **แผนรายเดือน (Primary)**:
    - ไล่เฉดสีส้มอิฐ `LinearGradient(colors: [Color(0xFFE07A5F), Color(0xFFC85A3F)])`, ขอบ `#3A1C0B`
    - สติกเกอร์ลอยด้านบน: `assets/svg/icons/icon_boba_tea.svg` พร้อมข้อความ `"ราคาเท่าชานมไข่มุกแค่ 1 แก้ว"`
    - ข้อความปุ่ม: `"สมัครรายเดือน 69 49 บาท"` (ขีดฆ่าเลข 69)
  - **แผนรายปี (Secondary)**:
    - พื้นหลัง `#FAF6EE`, ขอบ `#3A1C0B`
    - ข้อความปุ่ม: `"สมัครรายปี 690 490 บาท"` พร้อมคำบรรยายย่อย `(เฉลี่ยเพียง 40.8 บาท/เดือน)`

---

### 2.3 แผงความปลอดภัยและบัญชี `SecurityAccountPanel` (`lib/features/profile/presentation/widgets/security/security_account_panel.dart`)
- **กล่องรายการเดี่ยว (Unified Utility Panel)**:
  - ขอบไม้ `2px solid #452E1E`, มุมโค้งมน `14px`, พื้นหลัง `#FFFDF7`
  - เส้นคั่นบางระหว่างแถว `#E8D9C5`
- **แถวที่ 1: รีเซ็ตรหัสผ่าน (`icon_key.svg`)**:
  - หัวข้อ: `"รีเซ็ตรหัสผ่าน"`
  - รายละเอียด: `"ส่งลิงก์เปลี่ยนรหัสไปยังอีเมลของคุณ"`
  - ลูกศรชี้ขวา: `icon_arrow_right.svg`
  - Action: เรียกใช้ Supabase Auth `resetPasswordForEmail` พร้อมแสดง Dialog ยืนยัน
- **แถวที่ 2: ออกจากระบบ (`icon_logout.svg`)**:
  - หัวข้อ: `"ออกจากระบบ"` (สีส้มอิฐอันตราย `#C85A3F`)
  - รายละเอียด: `"ออกจากบัญชี Master Activity ในเครื่องนี้"`
  - Action: แสดง Dialog ยืนยัน เมื่อกดตกลงให้เรียก `supabase.auth.signOut()` และนำทางกลับสู่ `/login`
- **ส่วนท้าย (Footer)**:
  - ลิงก์ข้อความ: `"นโยบายความเป็นส่วนตัว"`
  - เวอร์ชันแอป: `"Master Activity • v1.0.0"`

---

### 2.4 การประกอบหน้าจอหลักและการลงทะเบียน Route
1. **`lib/features/profile/presentation/views/profile_view.dart`**:
   - โครงสร้าง Scaffold ใช้สีพื้นหลัง `context.palette.background` หรือ `#FAF6EE`
   - ประกอบด้วย `RusticLogAppBar` (ใช้ดีไซน์ขอนไม้เดิมจากแอปหลัก พร้อม `title: 'โปรไฟล์ของฉัน'`) ด้านบน และ `SingleChildScrollView` ครอบคลุม:
     - `ProfileHeroCard`
     - `TrophyCabinetShowcase`
     - `ThemeMatrixSection`
     - `BarnDoorAccordion`
     - `SecurityAccountPanel`
     - ส่วน Footer
2. **การลงทะเบียนใน `lib/app/routes.dart`**:
   - เพิ่ม Route:
     ```dart
     GoRoute(
       path: '/profile',
       name: 'profile',
       pageBuilder: (context, state) => buildCastleGatewayTransition(
         context: context,
         state: state,
         child: const ProfileView(),
       ),
     ),
     ```
   - เพิ่มปุ่มหรือไอคอนสำหรับนำทางไปยัง `/profile` จากหน้าหลัก `/calendar`

---

## 🧪 3. แผนการทดสอบและการตรวจสอบคุณภาพ (Testing Plan)

1. **Widget Test สำหรับ `ThemeMatrixSection`**:
   - ทดสอบการสลับค่า Skin และ Palette
   - ทดสอบการแตะไอเทมที่ล็อกแล้วเปิด `ComingSoonDialog`
2. **Widget Test สำหรับ `BarnDoorAccordion`**:
   - ทดสอบการกดขยาย (Expand) และหดเก็บ (Collapse) ของ Accordion
   - ทดสอบการแสดงผลราคาและสติกเกอร์ชานมไข่มุก
3. **Widget Test สำหรับ `SecurityAccountPanel`**:
   - ทดสอบการแตะปุ่มรีเซ็ตรหัสผ่านและการแตะปุ่มออกจากระบบ
   - ทดสอบการเปิด Dialog ยืนยันการออกจากระบบ
4. **Integration Test สำหรับหน้าจอ `ProfileView`**:
   - ทดสอบการโหลดข้อมูลโปรไฟล์เริ่มต้น แสดงผลครบทุก Section
   - ทดสอบการทำงานของ Route `/profile` ภายใต้ Auth Guard

---

## ✅ 4. รายการตรวจสอบก่อนเสร็จสิ้นเฟส (Phase 4 Checklist)

- [ ] สร้าง `ThemeMatrixSection` และผสานกับ 2-Axis Theme Providers
- [ ] สร้าง `ComingSoonDialog` แสดงผลเมื่อแตะฟีเจอร์ที่ล็อกอยู่
- [ ] สร้าง `BarnDoorAccordion` พร้อม 4 Perks และ 2 Subscription CTAs
- [ ] สร้าง `SecurityAccountPanel` รองรับ Reset Password และ Logout Confirmation
- [ ] ประกอบหน้าจอ `ProfileView` และลงทะเบียน Route `/profile` ใน `routes.dart`
- [ ] รัน `flutter analyze` ผ่าน 0 issues
- [ ] รัน `flutter test` ผ่านครบ 100%
- [ ] เตรียม Git Commit: `feat(profile): theme matrix integration, premium perks accordion, and security panel`
