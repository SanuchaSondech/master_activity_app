# 👤 Phase 2: Profile Hero Identity & 3-Column Birthday Wheel

> **Phase**: 2 of 4  
> **เป้าหมาย**: พัฒนาแถบ AppBar ลายไม้พร้อมแมวนอน, การ์ดโปรไฟล์ Hero Card (Anti Box-in-Box), Modal แก้ไขชื่อ และ Cupertino 3-Column Birthday Wheel Picker  
> **Commit เป้าหมาย**: `feat(profile): hero identity card, name editor, and 3-column birthday wheel`  
> **สถานะ**: 📝 พร้อมดำเนินการ (Pending Execution)  

---

## 📋 1. วัตถุประสงค์และขอบเขตงาน (Objective & Scope)

เฟสนี้เน้นการสร้างตัวตนของผู้ใช้ (User Identity) และอินเทอร์เฟซส่วนบนของหน้าจอ Profile ตามแนวคิด **Anti Box-in-Box** (ไม่ใส่กรอบครอบซ้อนกรอบ) ประกอบด้วย:
1. **AppBar (ใช้ดีไซน์ขอนไม้เดิมจากแอปหลัก)**: เรียกใช้ `RusticLogAppBar` ที่มีอยู่แล้วจากแอปหลัก โดยกำหนดชื่อ `title: 'โปรไฟล์ของฉัน'` พร้อมรองรับปุ่มย้อนกลับ (Back Navigation) โดยไม่ต้องออกแบบใหม่หรือย้าย SVG แมวซ้ำซ้อน
2. **`ProfileHeroCard`**: การ์ดแสดงอัตลักษณ์ผู้ใช้ จัดเลย์เอาต์โปร่งโล่งสบายตา:
   - รูปโปรไฟล์กรอบไม้ขอบมน (`avatar_cat.svg`) ขนาด 68×68 dp พร้อมไอคอนดินสอแตะเปลี่ยนรูป
   - แถวชื่อผู้ใช้ตัวหนา 18sp พร้อมปุ่มแก้ไขชื่อ
   - แคปซูลแสดงฉายาที่สวมใส่ (Equipped Title Capsule) เชื่อมต่อแบบ Reactive
   - แถววันเกิดพร้อมไอคอนเค้ก (`icon_cake.svg`) แตะเพื่อเปิดวงล้อเลือกวันเกิด
3. **`EditNameModal`**: ไดอะล็อกแก้ไขชื่อผู้ใช้สไตล์ Cozy Card พร้อมกล่องข้อความและปุ่มกด 3D
4. **`CupertinoBirthdayWheelPicker`**: วงล้อเลือกวันเกิดสไตล์ Cupertino 3 คอลัมน์ (วัน 1-31 / 12 เดือนไทย / ปี พ.ศ. 2510 - 2570) บันทึกเป็น Gregorian `DateTime` ลง SQLite อัตโนมัติ

---

## 🎨 2. ดีไซน์และรายละเอียดทางเทคนิค (Component Specifications)

### 2.1 ส่วนหัวหน้าจอ AppBar (ใช้ดีไซน์เดิมจากแอปหลัก `RusticLogAppBar`)
> [!IMPORTANT]
> **Reusing Existing Component Rule**:  
> เราไม่สร้าง `ProfileAppBar` ขึ้นมาใหม่และไม่ย้าย `cat_sleeping.svg` ซ้ำซ้อน แต่เรียกใช้ `RusticLogAppBar` ตัวเดิมของแอปหลัก (`lib/features/calendar/presentation/widgets/rustic_log_appbar.dart`) โดยตรง:
> - ส่งพารามิเตอร์ `title: 'โปรไฟล์ของฉัน'`
> - มีภาพประกอบแมวนอนหายใจ (`sleepingCat`), กิ่งเถาไอวี่ไกวตามลม (`ivyBranch`), และลวดลายเนื้อไม้ (`woodGrain`) ครบครัน
> - ปุ่มมุมขวาบนเปลี่ยนบทบาทเป็นปุ่มย้อนกลับ หรือแตะเพื่อ `Navigator.of(context).pop()` กลับสู่หน้าปฏิทิน
> - คงความลื่นไหลระดับ 120 FPS และประหยัดแบตเตอรี่ด้วย `AutoPauseAnimationMixin` ตัวเดิม


---

### 2.2 การ์ดข้อมูลโปรไฟล์ `ProfileHeroCard` (`lib/features/profile/presentation/widgets/hero/profile_hero_card.dart`)
- **หลักการ Anti Box-in-Box**: ไม่ใช้ Card พื้นหลังสีเข้มซ้อนหลายชั้น จัดวางบน Canvas หน้ากระดาษโดยตรง
- **กล่องรูปโปรไฟล์ (Avatar Box)**:
  - ขนาด `68dp × 68dp`, มุมโค้งมน `BorderRadius.circular(20)`
  - ขอบไม้หนา `2.5px solid #452E1E`
  - ด้านในแสดง `avatar_cat.svg` (หรือ asset ตามที่ผู้ใช้เลือก)
  - แท็กไอคอนดินสอขนาดเล็กที่มุมขวาล่าง (`avatar-pencil-tag`) พื้นหลัง `#FAF6EE`, ขอบ `#452E1E`
  - แตะเพื่อเปิด Avatar Selection BottomSheet (มีตัวเลือกแมวส้ม `avatar_cat.svg` และค่าเริ่มต้น `avatar_default.svg`)
- **แถวแสดงชื่อผู้ใช้ (Name Row)**:
  - ข้อความชื่อผู้ใช้: `18sp`, `FontWeight.w900`, สี `#3A1C0B`
  - ปุ่มไอคอนดินสอ: ขนาดกะทัดรัด แตะเพื่อเปิด `EditNameModal`
- **ป้ายแคปซูลฉายา (Equipped Title Capsule)**:
  - ทรง Pill แคปซูลขอบมน พื้นหลังครีมอมน้ำตาลนวล `#F4EBD9`, ขอบ `1.5px solid #452E1E`
  - ข้อความ: `"ฉายา: $equippedTitle"` (เช่น `"ฉายา: ยอดนักจัดการเวลา"`)
  - อัปเดตแบบ Reactive ทันทีเมื่อผู้ใช้เปลี่ยนฉายาจากตู้เหรียญรางวัล
- **แถววันเกิด (Birthday Row)**:
  - ไอคอนเค้กวันเกิด: `assets/svg/profile/icon_cake.svg` ขนาด `18dp × 18dp`
  - ข้อความวันที่: แปลงเป็นภาษาไทย เช่น `"15 พฤษภาคม 2541"` (หรือ `"ยังไม่ได้ระบุวันเกิด"`)
  - สไตล์ข้อความ: `13.5sp`, `FontWeight.w700`, สี `#6B4F3A`
  - แตะเพื่อเปิด `CupertinoBirthdayWheelPicker`

---

### 2.3 กล่องโต้ตอบแก้ไขชื่อ `EditNameModal` (`lib/features/profile/presentation/widgets/hero/edit_name_modal.dart`)
- **รูปแบบ**: Custom Dialog สไตล์ Cozy Timber
- **ช่องกรอกข้อความ**:
  - ขอบไม้มน `2px solid #452E1E`, พื้นหลัง `#FFFDF7`
  - จำกัดความยาว 30 ตัวอักษร, มีปุ่ม Clear Text
  - มี Validation: ห้ามเว้นว่าง
- **ปุ่มตกลง / ยกเลิก**:
  - ปุ่มตกลง: พื้นหลังสีส้มอิฐ-อำพัน (`#E07A5F`), ขอบไม้ `#3A1C0B`, ตัวอักษรสีขาว 3D
  - ปุ่มยกเลิก: พื้นหลังสีครีมไม้, ขอบ `#452E1E`
- **การบันทึกข้อมูล**:
  - เรียกใช้ `ref.read(userProfileProvider.notifier).updateDisplayName(newName)`
  - ปิด Modal พร้อมแสดง SnackBar แจ้งเตือนความสำเร็จ

---

### 2.4 วงล้อหมุน 3 คอลัมน์ `CupertinoBirthdayWheelPicker` (`lib/features/profile/presentation/widgets/hero/birthday_wheel_picker.dart`)
- **โครงสร้าง**: Modal Bottom Sheet สไตล์ Cozy Timber & Cupertino
- **แถบหัวด้านบน (Header Bar)**:
  - ปุ่ม "ยกเลิก" ด้านซ้าย (สีน้ำตาล `#6B4F3A`)
  - หัวข้อกลาง: `"เลือกวันเกิด"` (`FontWeight.w900`, `#3A1C0B`)
  - ปุ่ม "ตกลง" ด้านขวา (สีส้มอิฐเด่นชัด `#C85A3F`, `FontWeight.w900`)
- **คลังข้อมูล 3 คอลัมน์ (`CupertinoPicker`)**:
  1. **คอลัมน์วัน (Day)**: 1 ถึง 31 (มีตรรกะ Clamp ตามจำนวนวันจริงของเดือนและปีที่เลือก เช่น กุมภาพันธ์มี 28 หรือ 29 วัน)
  2. **คอลัมน์เดือน (Month)**: รายชื่อ 12 เดือนภาษาไทย:
     ```dart
     const thaiMonths = [
       'มกราคม', 'กุมภาพันธ์', 'มีนาคม', 'เมษายน',
       'พฤษภาคม', 'มิถุนายน', 'กรกฎาคม', 'สิงหาคม',
       'กันยายน', 'ตุลาคม', 'พฤศจิกายน', 'ธันวาคม'
     ];
     ```
  3. **คอลัมน์ปี พ.ศ. (Year BE)**:
     - แสดงผลเป็น พ.ศ.: `2510` ถึง `2570`
     - การแปลงค่า: `gregorianYear = buddhistYear - 543`
- **Selection Highlight**:
  - แถบไฮไลต์แนวนอนโปร่งแสงสีน้ำผึ้งอ่อน ขอบมนครอบทับแถวที่กำลังเลือก
- **การบันทึกข้อมูล**:
  - เมื่อกด "ตกลง" ประกอบค่าเป็น `DateTime(gregorianYear, selectedMonth, selectedDay)`
  - ส่งบันทึกลง SQLite และอัปเดต State ผ่าน `userProfileProvider`

---

## 🧪 3. แผนการทดสอบและการตรวจสอบคุณภาพ (Testing Plan)

1. **Widget Test สำหรับการเชื่อมต่อ `RusticLogAppBar`**:
   - ทดสอบการส่ง `title: 'โปรไฟล์ของฉัน'` และการทำงานของปุ่มย้อนกลับเรียก `Navigator.pop`
2. **Widget Test สำหรับ `ProfileHeroCard`**:
   - ทดสอบการแสดงชื่อ, ฉายา และวันเกิดที่ส่งมาจาก Mock State
   - ทดสอบการแตะปุ่มแก้ไขชื่อว่าสามารถเปิด Dialog ได้ถูกต้อง
   - ทดสอบการแตะแถววันเกิดว่าสามารถเปิด Bottom Sheet ได้ถูกต้อง
3. **Widget Test สำหรับ `CupertinoBirthdayWheelPicker`**:
   - ทดสอบการหมุนเลือกวัน เดือน ปี พ.ศ. และการแปลงค่าเป็น Gregorian `DateTime` ได้แม่นยำ
   - ทดสอบกรณีเลือกเดือนกุมภาพันธ์ในปีอธิกสุรทิน (Leap Year)

---

## ✅ 4. รายการตรวจสอบก่อนเสร็จสิ้นเฟส (Phase 2 Checklist)

- [ ] เชื่อมต่อ `RusticLogAppBar` จากแอปหลัก กำหนด `title: 'โปรไฟล์ของฉัน'` และปุ่มย้อนกลับ
- [ ] สร้าง `ProfileHeroCard` แบบ Anti Box-in-Box
- [ ] สร้าง `EditNameModal` พร้อมระบบบันทึกและ Validation
- [ ] สร้าง `CupertinoBirthdayWheelPicker` 3 คอลัมน์ (วัน/เดือนไทย/พ.ศ.)
- [ ] เชื่อมโยง State การแก้ไขข้อมูลกับ `userProfileProvider`
- [ ] รัน `flutter analyze` ผ่าน 0 issues
- [ ] รัน `flutter test` ผ่านครบ 100%
- [ ] เตรียม Git Commit: `feat(profile): hero identity card, name editor, and 3-column birthday wheel`

