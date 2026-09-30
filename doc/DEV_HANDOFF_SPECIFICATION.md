# 🚀 DEV HANDOFF SPECIFICATION: MASTER ACTIVITY APP (PROFILE SCREEN)

> **Document Version**: v2.0.0 (Post-Reviewer Audit Alignment)  
> **Target Framework**: Flutter (Dart) with Riverpod Architecture  
> **Design Philosophy**: Cozy Timber Craft • Anti Box-in-Box • 3D Tactile Physics • Smooth Rounded Shapes (Zero Sharp Edges) • Zero AI Slop  

---

## 📌 สารบัญ (Table of Contents)
1. [ภาพรวมและสถาปัตยกรรม Asset SVG (Asset Migration & Complete Inventory)](#1-ภาพรวมและสถาปัตยกรรม-asset-svg)
2. [ส่วนหัวหน้าจอและแถบนำทาง (AppBar Component)](#2-ส่วนหัวหน้าจอและแถบนำทาง-appbar-component)
3. [ข้อมูลโปรไฟล์และการบันทึกข้อมูล (Profile Identity, Birthday & Data Persistence)](#3-ข้อมูลโปรไฟล์และการบันทึกข้อมูล-profile-identity-birthday--data-persistence)
4. [ตู้เหรียญรางวัลความสำเร็จและการคำนวณ Progress (Achievement Medal System & Progress Engine)](#4-ตู้เหรียญรางวัลความสำเร็จและการคำนวณ-progress-achievement-medal-system--progress-engine)
5. [ระบบธีมและพาเลทสี 2-Axis Matrix (Theme & Color Palette Integration)](#5-ระบบธีมและพาเลทสี-2-axis-matrix-theme--color-palette-integration)
6. [สิทธิพิเศษพรีเมียม (Barn Door Premium Accordion)](#6-สิทธิพิเศษพรีเมียม-barn-door-premium-accordion)
7. [ความปลอดภัยและบัญชี (Security & Account Panel)](#7-ความปลอดภัยและบัญชี-security--account-panel)
8. [ระบบฟิสิกส์และการกดสัมผัส (3D Tactile Press Physics & Colors)](#8-ระบบฟิสิกส์และการกดสัมผัส-3d-tactile-press-physics--colors)

---

## 1. 📁 ภาพรวมและสถาปัตยกรรม Asset SVG

### 1.1 นโยบายการนำ SVG ไปใช้งานใน Flutter (Asset Migration Rule)
> [!IMPORTANT]
> **การจัดโฟลเดอร์ฝั่ง Flutter**: ไฟล์ SVG ต้นฉบับทั้งหมดสำหรับหน้าโปรไฟล์ถูกจัดเตรียมไว้ครบถ้วนในโฟลเดอร์ `prototype/assets/svg/`  
> ฝั่ง Developer สามารถคัดลอกไฟล์ทั้งหมดไปจัดกลุ่มลงในโฟลเดอร์ `assets/` ของโปรเจกต์ Flutter ตามโครงสร้างที่เหมาะสม เช่น:
> - `assets/svg/icons/` (สำหรับไอคอนระบบและ UI ทั่วไป)
> - `assets/svg/medals/` (สำหรับเหรียญรางวัลแม่แบบ)
> - `assets/svg/themes/` (สำหรับรูปธีมและตัวละคร)
> - `assets/svg/textures/` (สำหรับลายเนื้อไม้และพื้นผิว)

### 1.2 ตารางรายการไฟล์ SVG Asset ครบถ้วน (Complete 28-File Inventory)
| ลำดับ | ชื่อไฟล์ต้นฉบับ (`prototype/assets/svg/`) | หมวดหมู่ | คำอธิบายการใช้งานใน UI |
| :---: | :--- | :--- | :--- |
| 1 | `medal_todo.svg` | Medal Template | แม่แบบเหรียญตราสาย To-do List (ขอบมน ไร้มุมแหลม) |
| 2 | `medal_focus.svg` | Medal Template | แม่แบบเหรียญตราสายจัดระเบียบความคิด โน้ตบอร์ด (ขอบมน ไร้มุมแหลม) |
| 3 | `medal_streak.svg` | Medal Template | แม่แบบเหรียญตราสายเช็คอินต่อเนื่อง เปลวไฟ (ขอบมน ไร้มุมแหลม) |
| 4 | `badge_locked.svg` | Medal Badge | เหรียญตราสถานะยังไม่ปลดล็อก (สีเทาแม่กุญแจ) |
| 5 | `avatar_cat.svg` | Avatar | รูปโปรไฟล์แมวส้มค่าเริ่มต้น |
| 6 | `avatar_default.svg` | Avatar | รูปโปรไฟล์พื้นฐานสำรอง |
| 7 | `theme_cat.svg` | Theme Icon | ไอคอนแคปซูลธีมแมวเหมียว |
| 8 | `theme_hamster.svg` | Theme Icon | ไอคอนแคปซูลธีมแฮมสเตอร์ |
| 9 | `theme_dog.svg` | Theme Icon | ไอคอนแคปซูลธีมเจ้าหมา |
| 10 | `theme_rabbit.svg` | Theme Icon | ไอคอนแคปซูลธีมกระต่าย |
| 11 | `icon_cake.svg` | Profile UI | ไอคอนเค้กวันเกิดข้างช่องแสดงวันเกิดใน Profile Hero Card |
| 12 | `icon_lock_padlock.svg` | UI Icon | ไอคอนแม่กุญแจล็อก สีขาวคมชัด (`#FFFFFF`) |
| 13 | `icon_trophy.svg` | UI Icon | ไอคอนถ้วยรางวัลหัวข้อตู้เหรียญ |
| 14 | `icon_palette.svg` | UI Icon | ไอคอนจานสีหัวข้อธีมและพาเลท |
| 15 | `icon_crown.svg` | UI Icon | ไอคอนมงกุฎหัวข้อสิทธิพิเศษพรีเมียม |
| 16 | `icon_shield.svg` | UI Icon | ไอคอนโล่ป้องกันหัวข้อความปลอดภัย |
| 17 | `icon_key.svg` | UI Icon | ไอคอนกุญแจแถวรีเซ็ตรหัสผ่าน |
| 18 | `icon_logout.svg` | UI Icon | ไอคอนประตูออกจากระบบ (สีส้มอิฐอันตราย) |
| 19 | `icon_arrow_right.svg` | UI Icon | ไอคอนลูกศรชี้ขวาบนแถวรายการ |
| 20 | `icon_chevron_down.svg` | UI Icon | ไอคอนลูกศรชี้ลงของ Accordion |
| 21 | `icon_home_decor.svg` | Perk Icon | ไอคอนตกแต่งบ้านในสิทธิพิเศษพรีเมียม |
| 22 | `icon_calendar.svg` | Perk Icon | ไอคอนปฏิทินในสิทธิพิเศษพรีเมียม |
| 23 | `icon_heart.svg` | Perk Icon | ไอคอนหัวใจสนับสนุนผู้พัฒนา |
| 24 | `icon_boba_tea.svg` | Sticker Icon | ไอคอนชานมไข่มุกบนป้ายราคาพรีเมียม |
| 25 | `cat_sleeping.svg` | Illustration | ภาพประกอบแมวนอนตกแต่งบนแถบ AppBar ไม้ |
| 26 | `wood_grain.svg` | Texture | ลวดลายเสี้ยนไม้ธรรมชาติสำหรับกรอบตู้และปุ่ม |
| 27 | `wood_cabinet_back.svg` | Texture | พื้นผิวไม้ประกบด้านหลังช่องตู้กระจกโชว์เหรียญ |
| 28 | `wood_drawer_back.svg` | Texture | พื้นผิวไม้ด้านในลิ้นชักตู้เหรียญกำมะหยี่ |

---

## 2. 📱 ส่วนหัวหน้าจอและแถบนำทาง (AppBar Component)

### 2.1 ดีไซน์และโครงสร้าง Layout
- **Container**: ความสูง `56dp - 64dp`, พื้นหลังกลมกลืนกับหน้ากระดาษ Parchment (`#FFFDF7` หรือ `#FAF6EE`)
- **ปุ่มย้อนกลับ (Back Button)**:
  - ทรงสี่เหลี่ยมโค้งมน (`38dp × 38dp`), ขอบไม้ `2px solid #452E1E`, พื้นหลัง `#FFFDF7`
  - มีเงา 3D ต่ำ (`box-shadow: 0 2px 0 #452E1E`) และฟิสิกส์กดยุบตัว `translateY(1.5px)`
  - ไอคอนลูกศรย้อนกลับสีน้ำตาลเข้ม `#3A1C0B`
- **หัวข้อหน้าจอ (Screen Title)**:
  - ข้อความ: `"โปรไฟล์ของฉัน"`
  - Typography: Font Weight `900` (Boldest), ขนาด `18sp - 20sp`, สี `#3A1C0B`
- **แมวนอนขอนไม้ (`cat_sleeping.svg`)**: วางตกแต่งบริเวณมุมซ้ายบนของแถบไม้เพื่อสร้างบรรยากาศ Cozy Storybook
- **เส้นแบ่งด้านล่าง (Baseline Divider)**: เส้นบางโทนอบอุ่น `1.5px solid #EAD8C3`

---

## 3. 👤 ข้อมูลโปรไฟล์และการบันทึกข้อมูล (Profile Identity, Birthday & Data Persistence)

### 3.1 การ์ดโปรไฟล์ส่วนบน (Identity Card)
- **รูปโปรไฟล์ (Avatar)**: ขนาด `68dp × 68dp`, ขอบไม้ `2.5px solid #452E1E`, มุมโค้งมน `20dp`, แตะเพื่อเปิด Dialog/BottomSheet เลือกหรือเปลี่ยนรูปโปรไฟล์
- **ชื่อผู้ใช้และปุ่มแก้ไข**:
  - ชื่อผู้ใช้: ขนาด `18sp`, Font Weight `900`, สี `#3A1C0B` (มีปุ่มไอคอนดินสอแก้ไขชื่อ)
- **แถบฉายาที่สวมใส่ (Equipped Title)**:
  - ป้ายยาแคปซูลไม้ อัปเดตแบบเรียลไทม์เมื่อกด "ใช้ฉายา" จากตู้เหรียญรางวัล (Default: `"ฉายา: ยอดนักจัดการเวลา"`)
- **วันเกิด (`icon_cake.svg`)**:
  - แสดงผล: `15 พฤษภาคม 1998` (มีไอคอนเค้กวันเกิดนำหน้า)
  - แตะเพื่อเปิด Cupertino 3-Column Scroll Wheel

### 3.2 ตัวเลือกวันเกิด (Cupertino 3-Column Scroll Wheel)
- วงล้อหมุน 3 คอลัมน์ (วัน / เดือนไทย / ปี พ.ศ.):
  - **วัน (Day)**: 1 - 31
  - **เดือน (Month)**: มกราคม - ธันวาคม (12 เดือนภาษาไทย)
  - **ปี พ.ศ. (Year BE)**: พ.ศ. 2510 - 2570 (UI แสดงเป็น พ.ศ. แต่แปลงค่าบันทึกเป็น `DateTime` ค.ศ.)

### 3.3 สถาปัตยกรรมการบันทึกข้อมูล (Data Persistence Specification)
> [!IMPORTANT]
> **Data Persistence Strategy**:
> ข้อมูลโปรไฟล์ผู้ใช้ต้องถูกบันทึกลง **Local SQLite Database (ผ่าน Drift / AppDatabase)** เป็นหลัก (Offline-First) และทำการ Sync ไปยัง **Supabase User Metadata** เมื่อมีการเชื่อมต่ออินเทอร์เน็ต
> 
> ```dart
> // Data Schema สำหรับ UserProfile:
> class UserProfile {
>   final String id;
>   final String displayName;
>   final DateTime? birthday;
>   final String avatarAsset;
>   final String equippedTitle;
>   final int currentLevel;
>   final int currentExp;
>   final DateTime updatedAt;
> }
> ```

---

## 4. 🏆 ตู้เหรียญรางวัลความสำเร็จและการคำนวณ Progress (Achievement Medal System & Progress Engine)

### 4.1 กฎสถาปัตยกรรม 1 ไฟล์ SVG ต่อ 1 ภารกิจ (.dart Dynamic Tinting Rule)
> [!IMPORTANT]
> **Zero Duplicate Asset Rule**: เรา **ไม่สร้างไฟล์ SVG แยกสีสำหรับ ทองแดง, เงิน, ทอง, เพชร**  
> แต่ละสายภารกิจใช้ไฟล์แม่แบบ SVG เพียงไฟล์เดียว (`medal_todo.svg`, `medal_focus.svg`, `medal_streak.svg`) และให้โค้ด Dart ใน Flutter เป็นผู้ลงสี Dynamic Gradient และกรอบเหรียญตามระดับ (Tier)

### 4.2 โค้ดตัวอย่างการแสดงผลเหรียญใน Flutter:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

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

class CozyMedalBadge extends StatelessWidget {
  final String svgAssetPath;
  final MedalTier tier;
  final double size;
  final bool isLocked;

  const CozyMedalBadge({
    Key? key,
    required this.svgAssetPath,
    required this.tier,
    this.size = 50.0,
    this.isLocked = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (isLocked) {
      return Opacity(
        opacity: 0.45,
        child: SvgPicture.asset(
          'assets/svg/icons/badge_locked.svg',
          width: size,
          height: size,
        ),
      );
    }

    final style = MedalTierStyle.styles[tier]!;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: style.borderColor, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: style.shadowColor,
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ShaderMask(
        shaderCallback: (bounds) => LinearGradient(
          colors: style.gradientColors,
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(bounds),
        blendMode: BlendMode.srcIn,
        child: SvgPicture.asset(
          svgAssetPath,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
```

### 4.3 ตารางเกณฑ์การปลดล็อกเหรียญ 3 สายภารกิจหลัก (Active Tracks)
| หมวดหมู่ภารกิจ (Track) | ไฟล์ SVG แม่แบบ | ระดับเหรียญ | เงื่อนไขการปลดล็อก | ฉายาที่ได้รับเมื่อสวมใส่ |
| :--- | :--- | :--- | :--- | :--- |
| **1. การจัดการ To-do List** (`todo_quest`) | `medal_todo.svg` | **ทองแดง** | ทำรายการครบ **5** รายการ | *"ก้าวแรกของความสำเร็จ"* |
| | | **เงิน** | ทำรายการครบ **20** รายการ | *"ก้าวหน้าสม่ำเสมอ"* |
| | | **ทอง** | ทำรายการครบ **50** รายการ | *"ยอดนักจัดการเวลา"* |
| | | **เพชร** | ทำรายการครบ **100** รายการ | *"ปรมาจารย์แห่งเป้าหมาย"* |
| **2. การจัดระเบียบความคิด** (`focus_quest`) | `medal_focus.svg` | **ทองแดง** | แปะโน้ตบนบอร์ดครบ **5** แผ่น | *"จุดประกายไอเดีย"* |
| | | **เงิน** | แปะโน้ตบนบอร์ดครบ **15** แผ่น | *"ผู้จัดระเบียบความคิด"* |
| | | **ทอง** | แปะโน้ตบนบอร์ดครบ **30** แผ่น | *"สถาปนิกทางความคิด"* |
| | | **เพชร** | แปะโน้ตบนบอร์ดครบ **50** แผ่น | *"อัจฉริยะนักเชื่อมโยง"* |
| **3. การเช็คอินต่อเนื่อง** (`streak_quest`) | `medal_streak.svg` | **ทองแดง** | เช็คอินต่อเนื่อง **3** วัน | *"หนึ่งสัปดาห์แสนอบอุ่น"* |
| | | **เงิน** | เช็คอินต่อเนื่อง **7** วัน | *"ครึ่งเดือนแห่งวินัย"* |
| | | **ทอง** | เช็คอินต่อเนื่อง **14** วัน | *"ยอดนักเช็คอิน"* |
| | | **เพชร** | เช็คอินต่อเนื่อง **30** วัน | *"ความมุ่งมั่นไร้ที่สิ้นสุด"* |

### 4.4 ลิ้นชักตู้กระจกโชว์เหรียญ (Glass Display Showcase Drawer)
- **โครงสร้างตู้**: กรอบไม้ลายเนื้อไม้ธรรมชาติ ขอบหนา `3px solid #452E1E`, มุมโค้งมน `16px`, มีเงา 3D `0 3.5px 0 #452E1E`
- **หน้าต่างกระจกใสไร้รอยต่อ (Seamless Crystal Clear Glass Window)**: 
  - ครอบทับแท่นวางเหรียญทั้ง 3 สายแบบเต็มผืน (ไม่มีเส้นแบ่งประตูกลาง) พร้อมประกายแสงสะท้อนเฉียง (Glass Sheen Streak)
- **มือจับลิ้นชักทองเหลืองแนวยาว (Horizontal Brass Drawer Pull Handle)**: 
  - วางอยู่ **กึ่งกลางแนวยาวด้านล่างของตู้กระจก**
  - ประกอบด้วยหมุดทองเหลืองซ้าย-ขวา และแถบด้ามจับทองเหลืองสีทองอำพัน `linear-gradient(180deg, #FDE047, #D97706)`
  - สื่อสารความรู้สึกแบบ Tactile อย่างชัดเจนว่านี่คือ "ลิ้นชักกระจกตู้เหรียญที่สามารถแตะเลื่อนดึงออกมาดูได้"

### 4.5 แหล่งข้อมูลและการคำนวณ Progress (Data Source Engine)
```dart
// Developer Architecture for Achievement Progress Calculation:
class AchievementProgressEngine {
  final TodoRepository todoRepo;
  final NoteRepository noteRepo;
  final StreakRepository streakRepo;

  AchievementProgressEngine({
    required this.todoRepo,
    required this.noteRepo,
    required this.streakRepo,
  });

  Future<int> getProgressForTrack(String trackId) async {
    switch (trackId) {
      case 'todo_quest':
        return await todoRepo.getCompletedTodoCount();
      case 'focus_quest':
        return await noteRepo.getTotalNoteCount();
      case 'streak_quest':
        return await streakRepo.getCurrentStreakDays();
      default:
        return 0;
    }
  }
}
```

---

## 5. 🎨 ระบบธีมและพาเลทสี 2-Axis Matrix (Theme & Color Palette Integration)

### 5.1 การเชื่อมต่อกับสถาปัตยกรรม 2-Axis Matrix ของ Codebase
> [!NOTE]
> **Codebase Integration**:
> ในโปรเจกต์ Flutter ของเรา มีระบบ **2-Axis Matrix (`ThemeSkin` + `ColorPalette`)** สมบูรณ์แล้วใน `lib/core/theme/`  
> ในหน้า Profile Screen ให้ Developer เรียกใช้ State Providers ที่มีอยู่แล้วได้โดยตรง:
> - `allThemeSkinsProvider`: ดึงรายการ Theme Skin (Cat, Hamster, Dog, Rabbit)
> - `allColorPalettesProvider`: ดึงรายการ Color Palette (Toast, Frosty Ocean, Sweet Lavender, Forest, ฯลฯ)
> - `selectedSkinKeyProvider` & `selectedPaletteKeyProvider`: อ่าน/เขียนค่าสกินและสีที่ผู้ใช้เลือก
> - หรือนำ Widget `ThemePaletteSelector` มาปรับแต่งใช้งานได้ทันที

### 5.2 การควบคุมสถานะการปลดล็อก (Unlock States & Coming Soon)
- สำหรับ Theme หรือ Palette ที่ถูกมาร์กสถานะ `locked` หรือ `coming_soon`:
  - แสดงไอคอนแม่กุญแจสีขาวบน Badge ส้มอิฐ
  - เมื่อกด ให้แสดง Dialog หรือ BottomSheet มาตรฐาน:
    - **หัวข้อ**: `Coming Soon`
    - **ข้อความ**: `"ระบบเปลี่ยนธีมแอปพลิเคชั่นและพาเลทสีกำลังอยู่ในกระบวนการพัฒนา อดใจรอสักครู่นะครับ"`

---

## 6. 👑 สิทธิพิเศษพรีเมียม (Barn Door Premium Accordion)

### 6.1 ดีไซน์ Header Accordion
- **Section Title**: `👑 สิทธิพิเศษพรีเมียม` (ไอคอนมงกุฎ `icon_crown.svg`)
- **แถบ Accordion Header**: ไล่เฉดสีแอปริคอต-อำพันนุ่มนวล `linear-gradient(180deg, #F5CFB0 0%, #E8B48F 100%)`, ขอบไม้หนา `2px solid #452E1E`, มุมโค้งมน `14px`
- **ข้อความหลัก**: `ปลดล็อกฟีเจอร์ทั้งหมด` (สี `#3A1C0B`, Font Weight `900`)
- **ข้อความย่อย**: `เริ่มต้นเพียง 49 บาท/เดือน` (สี `#5E361A`, Font Weight `800`)

### 6.2 รายการสิทธิพิเศษ (4 Compact Rows)
1. 🎨 **ธีมและพาเลทสี** ➔ `ปลดล็อกทุกชนิด` (`icon_palette.svg`)
2. 🏡 **เพิ่มจำนวนของตกแต่งปฏิทิน** ➔ `4 ➔ 12 ชิ้น` (`icon_home_decor.svg`)
3. 📅 **เพิ่มจำนวนปฏิทินที่สร้างได้** ➔ `3 ➔ 6 เล่ม` (`icon_calendar.svg`)
4. 💖 **สนับสนุนผู้พัฒนา** ➔ `ขอบคุณค้าบ` (`icon_heart.svg`)

### 6.3 ปุ่มแผนการสมัครสมาชิก (Membership Action CTA)
- **แผนรายเดือน (Primary Plan)**: 
  - ข้อความ: `สมัครรายเดือน ~~69~~ 49 บาท`
  - สติกเกอร์แปะข้าง: `🧋 ราคาเท่าชานมไข่มุกแค่ 1 แก้ว` (`icon_boba_tea.svg`)
- **แผนรายปี (Secondary Plan)**: 
  - ข้อความ: `สมัครรายปี ~~690~~ 490 บาท`
  - ข้อความกำกับด้านขวา: `(เฉลี่ยเพียง 40.8 บาท/เดือน)`

---

## 7. 🛡️ ความปลอดภัยและบัญชี (Security & Account Panel)

### 7.1 ดีไซน์กล่องรายการ (Unified Utility Panel)
- **Section Title**: `🛡️ ความปลอดภัยและบัญชี` (ไอคอนโล่ `icon_shield.svg`)
- **Layout**: กล่องรายการเดี่ยวสไตล์กระดาษโบราณ (`utility-panel-box`), ขอบไม้ `2px solid #452E1E`, มุมโค้งมน `14px`, เส้นแบ่งบางระหว่างแถว `#E8D9C5`
- **แถวรายการในกล่อง**:
  1. 🔑 **รีเซ็ตรหัสผ่าน** (`icon_key.svg`):
     - ข้อความหลัก: *รีเซ็ตรหัสผ่าน*
     - ข้อความย่อย: *ส่งลิงก์เปลี่ยนรหัสไปยังอีเมลของคุณ*
     - ท้ายแถว: ไอคอนลูกศร `icon_arrow_right.svg`
     - Action: เรียกใช้ Supabase Auth `resetPasswordForEmail`
  2. 🚪 **ออกจากระบบ** (`icon_logout.svg`):
     - ข้อความหลัก: *ออกจากระบบ* (สีแดงอิฐ `#C85A3F`)
     - ข้อความย่อย: *ออกจากบัญชี Master Activity ในเครื่องนี้*
     - ท้ายแถว: ไอคอนลูกศร `icon_arrow_right.svg`
     - Action: ยืนยัน Dialog และเรียก `supabase.auth.signOut()` พร้อมล้างข้อมูล Session
- **ส่วนท้าย (Footer)**: 
  - ลิงก์ข้อความขีดเส้นใต้: `นโยบายความเป็นส่วนตัว`
  - เวอร์ชันแอป: `Master Activity • v1.0.0`

---

## 8. 🎮 ระบบฟิสิกส์และการกดสัมผัส (3D Tactile Press Physics & Colors)

### 8.1 กฎฟิสิกส์การกด (Tactile Press Feedback)
- ทุกปุ่มแคปซูลและ Card Component ต้องมีสถานะ Active/Pressed:
  - `transform: translateY(2px)`
  - `box-shadow` ลดลงจาก `0 3px 0 #452E1E` เหลือ `0 1px 0 #452E1E`
  - มี Transition อนิเมชันที่ความเร็ว `0.12s ease`

### 8.2 ตารางโค้ดสีมาตรฐาน (Design Token Reference)
| Token Name | Hex Code | ความหมายและการใช้งาน |
| :--- | :--- | :--- |
| `timber-heavy` | `#452E1E` | สีขอบไม้หนาหลักของทุกปุ่มและการ์ด |
| `timber-dark` | `#3A1C0B` | สีตัวอักษรหัวข้อและเส้นขอบเข้ม |
| `parchment-base` | `#FFFDF7` | สีพื้นผิวการ์ดและปุ่มสีครีมสว่าง |
| `parchment-card` | `#FAF6EE` | สีพื้นหลังหน้าจอหลัก |
| `honey-apricot` | `#F5CFB0` | สีพื้นหลัง Accordion สิทธิพิเศษพรีเมียม |
| `terracotta-danger`| `#C85A3F` | สีส้มอิฐสำหรับปุ่มออกจากระบบและ Badge ล็อก |
| `forest-green` | `#2D6A4F` | สีเขียวป่าสำหรับ Achievement Badge |
| `gold-accent` | `#FDE047` / `#D97706` | สีทองสำหรับมือจับทองเหลืองและเหรียญทอง |
| `diamond-accent` | `#E0F2FE` / `#2563EB` | สีเพชรสำหรับเหรียญเพชร |
