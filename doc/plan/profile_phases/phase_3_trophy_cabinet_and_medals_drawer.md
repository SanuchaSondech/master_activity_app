# 🏆 Phase 3: Trophy Cabinet, Dynamic Shader Tinting & Medals Drawer

> **Phase**: 3 of 4  
> **เป้าหมาย**: พัฒนาตู้กระจกโชว์เหรียญไร้รอยต่อ, เครื่องยนต์ลงสีเหรียญไดนามิก (ShaderMask Dynamic Tinting) และลิ้นชักเหรียญรางวัลกำมะหยี่พร้อมระบบสวมใส่ฉายา  
> **Commit เป้าหมาย**: `feat(profile): trophy cabinet, dynamic shader tinting, and achievement drawer`  
> **สถานะ**: 📝 พร้อมดำเนินการ (Pending Execution)  

---

## 📋 1. วัตถุประสงค์และขอบเขตงาน (Objective & Scope)

เฟสนี้เป็นหัวใจสำคัญของระบบ Gamification และงานฝีมือเชิงสัมผัส (Cozy Craftsmanship) โดยครอบคลุม:
1. **ตู้กระจกโชว์เหรียญรางวัล (`TrophyCabinetShowcase`)**:
   - กรอบไม้ธรรมชาติหนา ขอบมน `16px` พร้อมเงา 3D `0 3.5px 0 #452E1E`
   - หน้าต่างกระจกใสไร้รอยต่อ (Seamless Crystal Clear Glass Window) ครอบทับแท่นวางเหรียญทั้ง 3 สายแบบผืนเดียว พร้อมประกายแสงสะท้อนเฉียง (Glass Sheen Streak)
   - มือจับลิ้นชักทองเหลืองแนวยาว (Horizontal Brass Drawer Pull Handle) ที่ด้านล่าง สื่อสารความรู้สึก Tactile ชัดเจน
2. **เครื่องยนต์ลงสีเหรียญไดนามิก (`CozyMedalBadge`)**:
   - **Zero Duplicate Asset Rule**: ใช้ไฟล์แม่แบบ SVG เพียง 1 ไฟล์ต่อสายภารกิจ (`medal_todo.svg`, `medal_focus.svg`, `medal_streak.svg`)
   - ใช้เทคนิค `ShaderMask` + `LinearGradient` ใน Flutter ร่วมกับ `BlendMode.srcIn` เพื่อสร้างผิวสัมผัสโลหะตามระดับ (ทองแดง, เงิน, ทอง, เพชร)
   - สถานะยังไม่ปลดล็อก: แสดง `badge_locked.svg` ความโปร่งแสง `0.45`
3. **ลิ้นชักตู้เหรียญรางวัลแบบเลื่อน (`AchievementDrawerSheet`)**:
   - ป้ายทองเหลืองสลักหัวข้อตู้พร้อมหมุดสกรู 4 มุม
   - ถาดบุกำมะหยี่สีเข้ม (Velvet Felt Tray)
   - การ์ดภารกิจ 3 สายแสดงความก้าวหน้า (Progress Bar) และเหรียญทั้ง 4 ระดับ
   - ปุ่ม "ใช้ฉายา" สำหรับระดับที่ปลดล็อกแล้ว ➔ อัปเดตฉายาบนการ์ดโปรไฟล์ทันที 0ms

---

## 🎨 2. ดีไซน์และรายละเอียดทางเทคนิค (Component Specifications)

### 2.1 ตู้กระจกโชว์เหรียญ `TrophyCabinetShowcase` (`lib/features/profile/presentation/widgets/cabinet/trophy_cabinet_showcase.dart`)
- **โครงสร้างกรอบตู้**:
  - พื้นหลังด้านในประกบด้วยลายไม้ `assets/svg/textures/wood_cabinet_back.svg`
  - ขอบไม้หนา `3px solid #452E1E`, มุมโค้งมน `BorderRadius.circular(16)`
  - เงา 3D ด้านล่าง: `BoxShadow(color: Color(0xFF452E1E), offset: Offset(0, 3.5), blurRadius: 0)`
- **หน้าต่างกระจกใส (Glass Window & Sheen)**:
  - คลุมทับเต็มพื้นที่ ไม่แบ่งครึ่งช่องกลาง
  - มีแสงสะท้อนเฉียงสีขาวโปร่งแสง `LinearGradient(begin: Alignment(-1, -1), end: Alignment(1, 1), colors: [Colors.white.withOpacity(0.18), Colors.transparent])`
- **แท่นวางเหรียญ 3 แท่น (`MedalPedestal`)**:
  - แท่นที่ 1: การจัดการ To-do List (`medal_todo.svg`)
  - แท่นที่ 2: การจัดระเบียบความคิด โน้ตบอร์ด (`medal_focus.svg`)
  - แท่นที่ 3: การเช็คอินต่อเนื่อง เปลวไฟ (`medal_streak.svg`)
  - ฐานรองเหรียญไม้ครึ่งวงรี (Pedestal Base) รองรับอยู่ใต้เหรียญแต่ละอัน
- **มือจับลิ้นชักทองเหลือง (Brass Drawer Pull Handle)**:
  - วางอยู่กึ่งกลางแนวยาวด้านล่างของตู้
  - หมุดทองเหลืองซ้าย-ขวา และแถบด้ามจับทองเหลืองสีทองอำพัน `LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFFDE047), Color(0xFFD97706)])`
  - เมื่อแตะตู้หรือมือจับ ➔ สไลด์เปิด `AchievementDrawerSheet`

---

### 2.2 วิดเจ็ตเหรียญไดนามิก `CozyMedalBadge` (`lib/features/profile/presentation/widgets/cabinet/cozy_medal_badge.dart`)
- **คลาสสไตล์ระดับเหรียญ (`MedalTierStyle`)**:
  ```dart
  enum MedalTier { bronze, silver, gold, diamond }

  class MedalTierStyle {
    final String tierName;
    final List<Color> gradientColors;
    final Color borderColor;
    final Color shadowColor;

    const MedalTierStyle({
      required this.tierName,
      required this.gradientColors,
      required this.borderColor,
      required this.shadowColor,
    });

    static const Map<MedalTier, MedalTierStyle> styles = {
      MedalTier.bronze: MedalTierStyle(
        tierName: 'ทองแดง',
        gradientColors: [Color(0xFFE6A066), Color(0xFFB86B30)],
        borderColor: Color(0xFF8C5722),
        shadowColor: Color(0x408C5722),
      ),
      MedalTier.silver: MedalTierStyle(
        tierName: 'เงิน',
        gradientColors: [Color(0xFFF3F4F6), Color(0xFF9CA3AF)],
        borderColor: Color(0xFF4B5563),
        shadowColor: Color(0x404B5563),
      ),
      MedalTier.gold: MedalTierStyle(
        tierName: 'ทอง',
        gradientColors: [Color(0xFFFDE047), Color(0xFFD97706)],
        borderColor: Color(0xFFB45309),
        shadowColor: Color(0x40B45309),
      ),
      MedalTier.diamond: MedalTierStyle(
        tierName: 'เพชร',
        gradientColors: [Color(0xFFE0F2FE), Color(0xFF2563EB)],
        borderColor: Color(0xFF1E40AF),
        shadowColor: Color(0x401E40AF),
      ),
    };
  }
  ```
- **การเรนเดอร์ผ่าน `ShaderMask`**:
  - เมื่อล็อกอยู่: แสดง `assets/svg/medals/badge_locked.svg` ความโปร่งแสง `0.45`
  - เมื่อปลดล็อก: เรนเดอร์แม่แบบ SVG ผ่าน `ShaderMask` โดยกำหนด `blendMode: BlendMode.srcIn` และ `LinearGradient` ตาม Tier
  - กรอบวงกลม `BoxShape.circle` มีเส้นขอบหนา `2.5px` และเงาตกกระทบตาม `MedalTierStyle`

---

### 2.3 ลิ้นชักเหรียญรางวัลกำมะหยี่ `AchievementDrawerSheet` (`lib/features/profile/presentation/widgets/cabinet/achievement_drawer_sheet.dart`)
- **การเปิด-ปิด**: Custom Modal Bottom Sheet เลื่อนขึ้นมาจากด้านล่างพร้อมฟิสิกส์นุ่มนวล
- **ด้ามจับและป้ายทองเหลือง (Brass Handle & Plaque)**:
  - ด้ามจับทองเหลืองสัมผัส 3D ที่ขอบบนสุด
  - แผ่นป้ายทองเหลืองสลักลาย พร้อมสกรู 4 มุม: `"ตู้เหรียญรางวัลความสำเร็จ"`
- **ถาดกำมะหยี่ (Felt Tray)**:
  - พื้นผิวผ้ากำมะหยี่สีน้ำตาลเข้มหรูหรา (`assets/svg/textures/wood_drawer_back.svg` หรือโทน `#2E1A11`)
  - รายการเควสต์ 3 สายการพัฒนา:
    1. **To-do List Quest** (เกณฑ์ 5 / 20 / 50 / 100 รายการ)
    2. **Focus Notes Quest** (เกณฑ์ 5 / 15 / 30 / 50 แผ่น)
    3. **Daily Streak Quest** (เกณฑ์ 3 / 7 / 14 / 30 วัน)
- **การ์ดภารกิจแต่ละสาย**:
  - แสดงชื่อภารกิจ, ค่าปัจจุบันเทียบกับเกณฑ์ระดับถัดไป (เช่น `50 / 100 รายการ`)
  - แถบ Progress Bar โทนสีน้ำผึ้งไม้ อัปเดตแบบอนิเมชัน
  - แถวเหรียญทั้ง 4 ระดับ (ทองแดง, เงิน, ทอง, เพชร) แสดงสถานะปลดล็อก/ล็อก
  - ฉายาประจำแต่ละระดับ พร้อมปุ่ม **"ใช้ฉายา"**:
    - ตรวจสอบสถานะปลดล็อกผ่าน `profile.unlockedAchievements.contains(medalId)` หรือผ่านการคำนวณจาก `AchievementProgressEngine`
    - เมื่อผู้ใช้ทำภารกิจผ่านเกณฑ์: ระบบบันทึก `medalId` เข้าสู่ `unlockedAchievements` ในตาราง `profiles` อัตโนมัติ
    - หากปลดล็อกแล้ว: กดเพื่อเรียก `updateEquippedTitle(...)` ➔ UI ฉายาด้านบนอัปเดตทันที 0ms
    - หากยังไม่ปลดล็อก: แสดงสถานะปิดใช้งาน (Disabled)
- **ปุ่มเลื่อนเก็บลิ้นชัก (Push Close Button)**:
  - ปุ่มแถบกว้างที่ด้านล่าง: `"เลื่อนเก็บลิ้นชักตู้ไม้ ✕"` เพื่อปิด Bottom Sheet

---

### 2.4 ป๊อปอัปฉลองความสำเร็จแบบเรียลไทม์ `AchievementCelebrationDialog` (`lib/features/profile/presentation/widgets/shared/achievement_celebration_dialog.dart`)
> [!TIP]
> **Real-time Delight & Instant Feedback**:  
> เมื่อระบบตรวจพบการปลดล็อกเหรียญใหม่จาก Background (เช่น ทำ To-do ครบชิ้นที่ 5, 20, 50, 100):
> - ไดอะล็อกนี้จะถูกทริกเกอร์แสดงขึ้นมากลางจออย่างนุ่มนวล โดยไม่ขัดจังหวะโฟลว์หรือหน่วง UI
> - **การ์ดสไตล์ Cozy Storybook**: กรอบไม้ขอบมน พร้อมเอฟเฟกต์ประกายแสงดาวสีทอง
> - **เหรียญรางวัล**: แสดง `CozyMedalBadge` พร้อมเอฟเฟกต์แสงสะท้อนโลหะ (ShaderMask) ตามระดับที่เพิ่งปลดล็อก
> - **ข้อความ**: `"🎉 ปลดล็อกความสำเร็จใหม่!"` ตามด้วยชื่อเหรียญและเงื่อนไขที่ทำได้
> - **ปุ่ม Action**:
>   - ปุ่ม **"สวมใส่ฉายานี้เลย"** (Primary 3D Button): อัปเดต `equipped_title` ทันที 0ms ปิด Dialog แล้วใช้งานต่อได้ทันที
>   - ปุ่ม **"ไว้ภายหลัง"**: ปิด Dialog ไม่เปลี่ยนฉายาเดิม

---

## 🧪 3. แผนการทดสอบและการตรวจสอบคุณภาพ (Testing Plan)

1. **Unit Test สำหรับ `MedalTierStyle` & `AchievementProgressEngine`**:
   - ทดสอบความถูกต้องของตารางสีและการคำนวณสิทธิ์ปลดล็อกเหรียญในแต่ละระดับ
   - ทดสอบการคำนวณเปอร์เซ็นต์ความคืบหน้า (Progress Fraction Clamping 0.0 - 1.0)
2. **Widget Test สำหรับ `CozyMedalBadge`**:
   - ทดสอบการแสดงผลสถานะปลดล็อก (ShaderMask มีสีตาม Tier ถูกต้อง)
   - ทดสอบสถานะล็อก (`badge_locked.svg` พร้อม Opacity 0.45)
3. **Widget Test สำหรับ `TrophyCabinetShowcase` & `AchievementDrawerSheet`**:
   - ทดสอบการแตะตู้โชว์เพื่อเปิด Drawer Bottom Sheet
   - ทดสอบการกดปุ่ม "ใช้ฉายา" ว่ามีการเรียก Provider ไปอัปเดตฉายาของผู้ใช้จริง
4. **Widget Test สำหรับ `AchievementCelebrationDialog`**:
   - ทดสอบการแสดงผลข้อความฉลองและเหรียญรางวัล
   - ทดสอบการกดปุ่ม "สวมใส่ฉายานี้เลย" ว่ามีการอัปเดตฉายาเรียลไทม์

---

## ✅ 4. รายการตรวจสอบก่อนเสร็จสิ้นเฟส (Phase 3 Checklist)

- [ ] สร้าง `CozyMedalBadge` ด้วยเทคนิค `ShaderMask` + `LinearGradient` สมบูรณ์
- [ ] สร้าง `TrophyCabinetShowcase` พร้อมกระจกใสไร้รอยต่อและมือจับทองเหลือง
- [ ] สร้าง `AchievementDrawerSheet` ถาดกำมะหยี่และป้ายทองเหลือง
- [ ] สร้าง `AchievementCelebrationDialog` รองรับการเด้งฉลองและกดสวมใส่ฉายาทันที
- [ ] ผูกตรรกะคำนวณเควสต์ทั้ง 3 สาย (To-do, Focus, Streak)
- [ ] รองรับการกดปุ่ม "ใช้ฉายา" และอัปเดตแบบเรียลไทม์ 0ms
- [ ] รัน `flutter analyze` ผ่าน 0 issues
- [ ] รัน `flutter test` ผ่านครบ 100%
- [ ] เตรียม Git Commit: `feat(profile): trophy cabinet, dynamic shader tinting, and achievement drawer`

