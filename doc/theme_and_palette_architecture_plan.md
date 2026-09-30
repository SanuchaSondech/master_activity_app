# 🎨 แผนสถาปัตยกรรมระบบธีมและพาเลทสีใหม่ (Theme & Color Palette Decoupled Architecture)
## ฉบับแก้ไขปรับปรุงตามข้อตรวจทานของ Reviewer (Revision 2.0)

> **สถานะ**: ผ่านการตรวจทานและปรับปรุงตามข้อกำหนด (Revised & Ready for Approval)  
> **เป้าหมาย**: รื้อโครงสร้างระบบธีมและชุดสีของ MasterActivityApp ให้แยกเป็น 2 แกนอิสระจากกัน (Orthogonal Matrix) โดยไม่มีการ Hardcode สี `#xxxxxx` ในไฟล์ `.dart` และวางรากฐานสถาปัตยกรรมให้รองรับ **Glassmorphism**, **Neumorphism** ล่วงหน้า พร้อมแผนการ Migrate/Retire ระบบเดิมอย่างชัดเจน

---

## 1. บทสรุปและขอบเขตงานจริง (Actual Scope & Phasing)

### 1.1 สรุปสไตล์พื้นผิวในเฟสนี้ (Clarification from Owner)
- **สถานะปัจจุบันของธีมสัตว์**: ในเฟสแรกนี้ ทั้ง **แมวเหมียว (Cat)**, **แฮมสเตอร์ (Hamster)** และ **เจ้าหมา (Dog)** จะใช้สไตล์พื้นผิวแบบ **`cozyStorybook`** ทั้งหมดก่อน (ไม้, กระดาษ, ขอนไม้, สไตล์นิทานอบอุ่น)
- **การรองรับ Glassmorphism & Neumorphism**: วางสถาปัตยกรรม, `SurfaceStyleType` Enum, และ `ThemeSurface` Wrapper ให้โค้ดพร้อมรองรับการเรนเดอร์ไว้ล่วงหน้า 100% เพื่อให้เฟสหลังสามารถเพิ่มธีมกระจกฝ้าหรือนูนต่ำได้ทันทีโดยไม่ต้องแก้โค้ด UI ซ้ำ

---

## 2. แผนการย้ายและปลดระวางระบบเดิม (Migration & Retirement Strategy)

เพื่อแก้ปัญหาโครงสร้างทับซ้อนกับระบบเดิมใน `lib/core/theme/` นี่คือแผนผังการจัดการไฟล์ทั้งหมดอย่างเป็นรูปธรรม:

### 2.1 ตารางจัดการไฟล์ Code (Source Code Migration Matrix)

| ไฟล์เดิมในโปรเจกต์ | สถานะการจัดการ | ไฟล์ปลายทาง / การเปลี่ยนแปลง | เหตุผลและหน้าที่ |
|---|---|---|---|
| `lib/core/theme/base/app_theme_colors.dart` | 🔄 **Refactor / Keep Base** | คงไว้เป็น Abstract Interface สำหรับ Palette Tokens | รองรับ Type-safety และสัญญาของ Token สีทั้งหมด |
| `lib/core/theme/base/app_theme_colors_extension.dart` | 🔄 **Refactor** | `lib/core/theme/extensions/color_palette_extension.dart` | ปรับให้ห่อ `ColorPalette` พร้อม alias `context.colors => context.palette` เพื่อไม่ให้โค้ดเก่าพัง |
| `lib/core/theme/base/cat_mascot_tokens.dart` | ❌ **Retire (ลบ)** | ยุบรวมเข้ากับ `ThemeSkinModel` และ JSON ใน `assets/themes/` | ไม่แยกสีแมวเดี่ยวๆ ให้ผูกกับ Theme Skin และ SVG โดยตรง |
| `lib/core/theme/basic/basic_colors.dart` | ❌ **Retire (ลบ)** | ย้ายค่าสีตั้งต้นเข้าสู่ `assets/palettes/cozy_classic.json` | ปฏิบัติตามกฎ Zero Hardcoded Colors ใน `.dart` |
| `lib/core/theme/app_colors.dart` | 🔄 **Refactor** | ให้เป็น Facade ชี้เข้าหา Dynamic Token แทน | คงไว้ชั่วคราวเพื่อ backward-compatibility ก่อนล้างหมดใน Phase 2 |
| `lib/core/theme/builtin/` (ทั้งหมด) | ❌ **Retire (ลบ)** | ย้าย Presets ทั้งหมดเข้าสู่ `assets/palettes/*.json` | ยกเลิกการฝังสีใน Dart code 100% |
| `lib/core/theme/json/json_theme_colors.dart` | 🔄 **Refactor / Rename** | `lib/core/theme/models/color_palette_model.dart` | เปลี่ยนเป็นโมเดล Palette ที่รับ Map จาก JSON |
| `lib/core/theme/json/json_theme_loader.dart` | 🔄 **Refactor / Split** | `color_palette_loader.dart` และ `theme_skin_loader.dart` | แยกตัวโหลด Palette และตัวโหลด Theme Skin ออกจากกัน |
| `lib/core/theme/app_theme_bundle.dart` | ❌ **Retire (ลบ)** | ทดแทนด้วย `AppThemeConfiguration` ที่ผูก Skin + Palette | เลิกผูกมัดสีกับธีมในก้อนเดียวกัน |
| `lib/core/theme/theme_registry.dart` | 🔄 **Refactor** | `theme_manager.dart` (หรือแยก `SkinRegistry` + `PaletteRegistry`) | ลงทะเบียนและสแกน JSON อัตโนมัติ |
| `lib/core/theme/theme_provider.dart` | 🔄 **Refactor** | `lib/core/theme/providers/theme_providers.dart` | แยก State `selectedSkinKey` และ `selectedPaletteKey` |

### 2.2 การจัดการไฟล์ Assets (Assets Migration)

```text
[เดิม: assets/themes/ ปนกันทั้งสีและแมว]
├── assets/themes/basic.json         ──▶ แยกเป็น ──▶ assets/palettes/cozy_classic.json (เฉพาะสี)
├── assets/themes/sakura.json        ──▶ แยกเป็น ──▶ assets/palettes/sakura_dream.json (เฉพาะสี)
├── assets/themes/frosty_ocean.json  ──▶ แยกเป็น ──▶ assets/palettes/frosty_ocean.json (เฉพาะสี)
└── assets/themes/sweet_lavender.json──▶ แยกเป็น ──▶ assets/palettes/sweet_lavender.json (เฉพาะสี)

[ใหม่: assets/themes/ เก็บเฉพาะตัวละคร, เท็กเจอร์, สไตล์พื้นผิว]
├── assets/themes/cat.json           (🐱 แมวเหมียว - สไตล์ cozyStorybook, Free)
├── assets/themes/hamster.json       (🐹 แฮมสเตอร์ - สไตล์ cozyStorybook, Locked)
└── assets/themes/dog.json           (🐶 เจ้าหมา - สไตล์ cozyStorybook, Achievement 🏆)
```

---

## 3. โครงสร้างโฟลเดอร์หลังการจัดระเบียบ (Clean Folder Structure)

```text
lib/core/theme/
├── models/
│   ├── surface_style_type.dart      # Enum: cozyStorybook, glassmorphism, neumorphism, flatMinimal
│   ├── unlock_type.dart             # Enum: free, locked, achievement พร้อม fromString & fallback
│   ├── theme_skin_model.dart        # ข้อมูลมาสคอต, SVG paths, สไตล์พื้นผิว
│   └── color_palette_model.dart     # ค่าสีทุก Tokens (Light & Dark)
├── loaders/
│   ├── theme_skin_loader.dart       # โหลดและ validate assets/themes/*.json พร้อม Asset Fallback
│   └── color_palette_loader.dart    # โหลดและ validate assets/palettes/*.json
├── extensions/
│   ├── theme_skin_extension.dart    # ThemeExtension<ThemeSkinExtension>
│   ├── color_palette_extension.dart # ThemeExtension<ColorPaletteExtension>
│   └── theme_context_x.dart         # context.themeSkin, context.palette, และ context.colors (Alias)
├── providers/
│   └── theme_providers.dart         # Riverpod StateNotifier + SharedPreferences (Skin & Palette)
└── widgets/
    └── theme_surface.dart           # Universal Surface Decorator (Zero Hardcode, Dark-mode safe)
```

---

## 4. สเปกและ Data Contracts ที่ปรับปรุงแล้ว

### 4.1 UnlockType Enum พร้อม Fallback ปลอดภัย (`unlock_type.dart`)
```dart
enum UnlockType {
  free,
  locked,
  achievement;

  static UnlockType fromString(String? value) {
    return switch (value?.toLowerCase().trim()) {
      'free' => UnlockType.free,
      'locked' => UnlockType.locked,
      'achievement' => UnlockType.achievement,
      _ => UnlockType.free, // Fallback ปลอดภัย ป้องกันจอแดงกรณีพิมพ์ผิดใน JSON
    };
  }
}
```

### 4.2 SurfaceStyleType Enum (`surface_style_type.dart`)
```dart
enum SurfaceStyleType {
  cozyStorybook,
  glassmorphism,
  neumorphism,
  flatMinimal;

  static SurfaceStyleType fromString(String? value) {
    return switch (value?.toLowerCase().trim()) {
      'glassmorphism' || 'glass' => SurfaceStyleType.glassmorphism,
      'neumorphism' || 'neu' => SurfaceStyleType.neumorphism,
      'flatminimal' || 'flat' => SurfaceStyleType.flatMinimal,
      _ => SurfaceStyleType.cozyStorybook, // ค่าเริ่มต้นของระบบ
    };
  }
}
```

---

## 5. การแก้ไข `ThemeSurface` ไร้ Hardcoded Colors และปลอดภัย 100%

แก้จุดบกพร่องเรื่องสี Hardcode `Color(0x1A4A3E00)` และเงาขาว `Colors.white` เพื่อให้ทำงานได้ถูกต้องทั้งโหมด Light และ Dark ตามมาตรฐาน Zero Hardcoded Colors:

```dart
import 'dart:ui';
import 'package:flutter/material.dart';
import '../extensions/theme_context_x.dart';
import '../models/surface_style_type.dart';

class ThemeSurface extends StatelessWidget {
  final Widget child;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? padding;
  final Color? customBackgroundColor;
  final VoidCallback? onTap;
  /// สวิตช์ป้องกัน GPU โหลดหนักกรณีอยู่ใน ListView หรือ Scrollable View ยาวๆ
  final bool enableBackdropBlur;

  const ThemeSurface({
    super.key,
    required this.child,
    this.borderRadius,
    this.padding,
    this.customBackgroundColor,
    this.onTap,
    this.enableBackdropBlur = true,
  });

  @override
  Widget build(BuildContext context) {
    final skin = context.themeSkin;
    final palette = context.palette;
    final radius = borderRadius ?? BorderRadius.circular(16);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Widget content = child;

    BoxDecoration decoration;

    switch (skin.surfaceStyle) {
      case SurfaceStyleType.glassmorphism:
        final bool shouldBlur = enableBackdropBlur && skin.surfaceConfig.blurSigma > 0;
        decoration = BoxDecoration(
          color: (customBackgroundColor ?? palette.surface)
              .withOpacity(skin.surfaceConfig.surfaceOpacity),
          borderRadius: radius,
          border: Border.all(
            color: palette.border.withOpacity(isDark ? 0.3 : 0.6),
            width: skin.surfaceConfig.borderWidth,
          ),
          boxShadow: [
            BoxShadow(
              color: palette.woodDark.withOpacity(isDark ? 0.25 : 0.08),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        );

        if (shouldBlur) {
          content = ClipRRect(
            borderRadius: radius,
            child: BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: skin.surfaceConfig.blurSigma,
                sigmaY: skin.surfaceConfig.blurSigma,
              ),
              child: content,
            ),
          );
        }
        break;

      case SurfaceStyleType.neumorphism:
        // ปรับเงาไฮไลท์และเงาลึกตามโหมด Dark/Light อัตโนมัติ โดยไม่ Hardcode Colors.white
        final highlightColor = isDark
            ? palette.surfaceVariant.withOpacity(0.5)
            : palette.wallPaper.withOpacity(0.9);
        final depthColor = palette.woodDark.withOpacity(isDark ? 0.4 : 0.12);

        decoration = BoxDecoration(
          color: customBackgroundColor ?? palette.surface,
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: highlightColor,
              offset: const Offset(-4, -4),
              blurRadius: 8,
            ),
            BoxShadow(
              color: depthColor,
              offset: const Offset(4, 4),
              blurRadius: 8,
            ),
          ],
        );
        break;

      case SurfaceStyleType.cozyStorybook:
      default:
        // แก้ไข: ใช้ palette.woodDark.withOpacity(0.12) แทน Color(0x1A4A3E00)
        decoration = BoxDecoration(
          color: customBackgroundColor ?? palette.surface,
          borderRadius: radius,
          border: Border.all(
            color: palette.woodDark,
            width: skin.surfaceConfig.borderWidth,
          ),
          boxShadow: [
            BoxShadow(
              color: palette.woodDark.withOpacity(0.12),
              offset: const Offset(0, 3),
              blurRadius: 4,
            ),
          ],
        );
        break;
    }

    Widget container = Container(
      padding: padding,
      decoration: decoration,
      child: content,
    );

    if (onTap != null) {
      container = InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: container,
      );
    }

    return container;
  }
}
```

---

## 6. ลำดับขั้นตอนการดำเนินงาน (Phased Implementation Roadmap)

### 🚀 เฟส 1: สถาปัตยกรรมและรากฐาน (Core Architecture & Migration)
1. **เตรียม Assets**:
   - สร้างโฟลเดอร์ `assets/palettes/` และกระจายชุดสี `cozy_classic.json`, `sakura_dream.json`, `frosty_ocean.json`, `sweet_lavender.json` (มีทั้ง Light & Dark mode ครบทุก Token)
   - ปรับ `assets/themes/` ให้เป็น `cat.json`, `hamster.json`, `dog.json` (ตั้งค่า `surfaceStyle: "cozyStorybook"` เป็นค่าเริ่มต้นในเฟสนี้)
   - ลงทะเบียน Asset paths ใน `pubspec.yaml`
2. **สร้างโมเดลและ Loaders ใหม่**:
   - สร้าง `SurfaceStyleType` และ `UnlockType` พร้อม Safe Fallbacks
   - สร้าง `ColorPaletteModel` และ `ThemeSkinModel` (พร้อม Default Fallback SVG ไปยังแมวเหมียวหากไฟล์ยังไม่มี)
   - สร้าง `ColorPaletteLoader` และ `ThemeSkinLoader`
3. **จัดระเบียบ ThemeExtensions & Context Helpers**:
   - สร้าง `theme_skin_extension.dart` และ `color_palette_extension.dart`
   - เพิ่ม Extension:
     - `context.themeSkin` → เข้าถึงสกิน/มาสคอต/เท็กเจอร์
     - `context.palette` → เข้าถึงสีของทุกชิ้นในแอป
     - `context.colors` → เป็น Alias ชี้ไปที่ `context.palette` เพื่อความเข้ากันได้ 100%
4. **สร้าง `ThemeSurface` Wrapper**:
   - นำโค้ดในข้อ 5 มาลง `lib/core/theme/widgets/theme_surface.dart`
5. **State Management & App Connection**:
   - สร้าง `theme_providers.dart` บันทึก `selected_skin_key` และ `selected_palette_key` ลง `SharedPreferences`
   - ปรับ `lib/app/app.dart` ให้ต่อกับ Provider ใหม่ และส่ง `ThemeData` เข้าสู่ `MaterialApp`
6. **Retire/Clean ไฟล์เดิม**:
   - ปลดระวางไฟล์ที่ไม่ใช้ตามตารางในข้อ 2.1

### 🎨 เฟส 2: Refactor กำจัด Hardcoded Colors ให้หมดจด
1. ไล่ตรวจและเปลี่ยน `AppColors.xxxx` ใน `features/auth/` และ `features/calendar/` ให้กลายเป็น `context.palette.xxxx`
2. ลบ `AppColors` และ `BasicColors` ถาวร

### 📱 เฟส 3: UI Settings Component (แถบเลือกสกินและพาเลทสี)
1. สร้าง Component ปุ่มแคปซูลสำหรับสกินสัตว์ (แมว, แฮมสเตอร์ 🔒, เจ้าหมา 🏆)
2. สร้าง Component แถบพรีวิวพาเลทสีพร้อมสถานะ `✓`, 🔒 และปุ่ม `...`
3. ผูก Interactive Animations และ Haptic Feedback ตามแนวทาง Cozy Micro-interactions

---

เอกสารฉบับปรับปรุงนี้แก้ไขข้อกังวล 🔴 และ 🟡 ของ Reviewer ครบถ้วนทุกข้อ พร้อมสำหรับการอนุมัติเพื่อเริ่มงาน Phase 1 ครับ!
