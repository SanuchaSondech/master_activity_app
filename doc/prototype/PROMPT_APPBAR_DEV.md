# 📋 Prompt สำหรับส่งต่อให้ Flutter Developer: สร้าง AppBar ขอนไม้คานบ้าน & น้องแมวนอนหมอบ (Rustic Timber Log AppBar)

คัดลอกข้อความในกล่องด้านล่างนี้ ส่งให้ Flutter Developer ได้ทันที:

```markdown
สวัสดีครับทีม Dev รบกวนช่วยสร้าง Custom AppBar สไตล์ Storybook / ขอนไม้ธรรมชาติ (Rustic Timber Log Beam) เพื่อนำไปใช้งานแทน AppBar สี่เหลี่ยมเรียบแบบเดิมในหน้าจอหลัก `lib/features/calendar/presentation/views/calendar_view.dart` โดยมีข้อกำหนดด้านดีไซน์และพฤติกรรมดังนี้ครับ:

---

### 🎯 1. โครงสร้างไฟล์ที่แนะนำ (File Structure)
- สร้าง Widget แยกออกมาที่: `lib/features/calendar/presentation/widgets/rustic_log_appbar.dart`
- กำหนดให้เป็น `StatefulWidget` ที่ implements `PreferredSizeWidget` (ความสูง `kToolbarHeight` หรือ `56.0`)
- เรียกใช้งานใน `calendar_view.dart`:
  ```dart
  appBar: RusticLogAppBar(
    onProfileTap: () => _showProfileModal(context, ref),
  ),
  ```

---

### 🎨 2. ดีไซน์ & โทนสี (ตามระบบ AppColors)
1. **ท่อนไม้คานบ้าน (Log Beam Body)**:
   - ความสูง: `48.0` dp, จัดวางให้อยู่กึ่งกลางในแนวตั้ง
   - Margin ซ้าย-ขวา: `12.0` dp
   - พื้นหลัง: สีไม้ธรรมชาติอบอุ่น `Color(0xFFB88554)` (หรือ `AppColors.shelfWood`)
   - เส้นขอบหมึก (Ink Border): `Border.all(color: AppColors.woodDark, width: 2.5)`
   - ความโค้งมน: `BorderRadius.circular(20)`
   - เงาตกกระทบ: `BoxShadow(color: AppColors.woodDark, offset: Offset(0, 3.5), blurRadius: 0)`
   - เส้นไฮไลท์ด้านใน (Inner Bevel): มีเส้นเงาสีขาวจาง `0.4` ด้านบนเพื่อสร้างมิติความนูนของเนื้อไม้

2. **เถาไอวี่เลื้อยมุมซ้าย (Ivy Vine & Leaves)**:
   - วางตำแหน่งด้วย `Positioned(top: -6, left: 6)` ให้เกาะขอบไม้ด้านซ้าย
   - สีเถา: `#708A58` (หนา 2.0 เส้นมน)
   - สีใบไม้: `#88A86C` พร้อมเส้นตัดขอบสี `#4A3E37`
   - พฤติกรรม: เมื่อแตะ (GestureDetector) ให้สั่นไหวเล็กน้อยด้วย Tween/Spring และเรียก `HapticFeedback.lightImpact()`

3. **น้องแมวนอนหลับพริ้ม (Sleeping Log Cat Mascot)**:
   - วางตำแหน่งยื่นพาดขอบบนของคานไม้: `Positioned(top: -14, right: 60)`
   - สามารถวาดด้วย `CustomPainter` หรือใช้ SVG (`assets/svg/...`)
   - ลำตัวสีส้มคอตเทจ `#F4A261`, หูมีสามเหลี่ยมชมพูอ่อน `#FFCDB2`, ตาหลับพริ้มโค้ง `(^-^)`, มีอุ้งเท้าสีขาว `#FFFFFF` วางพาดทับขอบไม้ด้านหน้า
   - **แอนิเมชันหายใจ (Breathing Animation)**:
     - ใช้ `AnimationController` วิ่งวนลูป `reverse: true` ยุบ-พองตัวเบาๆ ในแกน Y (`scaleY: 1.0 -> 0.92`) รอบละ ~3 วินาที
   - **เมื่อผู้ใช้แตะที่ตัวแมว**:
     - เล่นแอนิเมชันกระตุกดุ๊กดิ๊ก (Wiggle) เล็กน้อย พร้อม `HapticFeedback.selectionClick()`

4. **หัวข้อ & ป้ายสตูดิโอ (Title & Studio Badge)**:
   - ไอคอนซ้าย: ไอคอนสมุดบันทึก `Icons.auto_stories_rounded` หรือ `Icons.menu_book_rounded` สีขาว `#FFFDF8`
   - ข้อความ: `"Master Activity"` ใช้ Font `GoogleFonts.prompt` หรือ `GoogleFonts.fredoka` ขนาด `16.5`, `FontWeight.bold`, สี `#FFFDF8`, มี Text Shadow สี `AppColors.woodDark`
   - ป้ายกำกับ: ป้ายชิป `"สตูดิโอ"` กรอบมน สีพื้นหลัง `AppColors.woodDark.withOpacity(0.35)` ขอบขาวใส `0.35`

5. **ปุ่มโปรไฟล์ผู้ใช้งาน (Profile Action Button)**:
   - วางทางขวาสุดของคานไม้: ขนาด `34x34` dp
   - ทรงกลม ขอบสี `AppColors.woodDark` หนา `2.0` พื้นหลังสีครีมขาว `#FFFDF8`
   - ภายในบรรจุ `Icon(Icons.person_rounded, size: 18, color: AppColors.woodDark)`
   - รองรับ Tap Interaction ยุบตัวลง 2dp เมื่อกด และส่งต่อ callback `onProfileTap`

---

### ⚠️ 3. กฎเหล็กสำคัญ
- **Zero Scroll / Single-Screen Preserved**: ความสูง AppBar ต้องคงที่ `56px` ส่วนที่ยื่นออกไป (หูแมว, ปลายใบไม้) ต้องใช้ `clipBehavior: Clip.none` บน `Stack` เท่านั้น ห้ามขยาย layout height จนไปดันหิ้งไม้หรือปฏิทินเดือนให้เลื่อนตกจอ
- **0% Emojis**: ห้ามใช้อิโมจิในโค้ด ใช้เฉพาะ Vector Icon / CustomPainter / GoogleFonts เท่านั้น
- **Flutter Analyze**: โค้ดต้องผ่าน `flutter analyze` โดยไม่มีข้อผิดพลาด (0 errors, 0 warnings)

สามารถดูตัวอย่างการแสดงผลและทดสอบ Micro-Interactions ได้ที่ไฟล์ HTML Prototype:
👉 `doc/prototype/appbar_showcase.html`
```
