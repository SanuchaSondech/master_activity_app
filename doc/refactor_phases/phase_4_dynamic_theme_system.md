# 🎨 Phase 4: Dynamic Theme System & Multi-Theme Engine

> **เป้าหมาย:** ปฏิวัติระบบ Theme ของแอปจาก Static Const ที่ตายตัว ไปสู่ Dynamic Reactive Architecture (`AppThemeColors`) รองรับทั้ง Multi-Theme (Terracotta, Sage, Sky Blue, Sakura), รองรับ Light/Dark Mode สมบูรณ์แบบ, โหลด Theme จาก JSON ได้โดยไม่ต้องแก้โค้ด และกำจัด Hardcoded Colors ทั่วทั้งแอป  
> **ผู้รับผิดชอบดำเนินการ:** Developer Agent (3.8 Low / Flash)  
> **เกณฑ์ผ่านขั้นต่ำ (Quality Gate):** `flutter analyze` 0 issues และ `flutter test` ผ่าน 100%

---

## 📚 เอกสารอ้างอิงที่ต้องเปิดคู่กันขณะทำ
- [doc/refactoring_plan.md](file:///c:/MyGame/MasterActivityApp/doc/refactoring_plan.md) (หมวด 7: แผนปรับโครงสร้าง Theme System ฉบับสมบูรณ์)
- [lib/features/calendar/ARCHITECTURE_GUIDELINES.md](file:///c:/MyGame/MasterActivityApp/lib/features/calendar/ARCHITECTURE_GUIDELINES.md) (หมวด 2: Cats & Soup Cozy Design Standards)
- [doc/agent/04-dev.md](file:///c:/MyGame/MasterActivityApp/doc/agent/04-dev.md)

---

## 🛡️ กฎเหล็กประจำ Phase 4
1. **ห้ามเปลี่ยนรหัสสีเดิมโดยไม่จำเป็น**: สีเริ่มต้น (Basic / Terracotta) ต้องคงค่า HEX เดิม เพื่อให้หน้าตาแอปไม่เพี้ยน
2. **ห้ามทำให้ `theme_inheritance_test.dart` พัง**: คง Helper/Alias เดิมไว้จนกว่าจะ Migration เสร็จสิ้น
3. **การ Find & Replace Hardcode Colors ต้องทำทีละโฟลเดอร์**:
   - Batch 1: `features/calendar/`
   - Batch 2: `core/widgets/`
   - Batch 3: `features/auth/`
4. **ตรวจสอบทุกครั้งที่เปลี่ยน Token**: สีต้องคมชัด อ่านออก และมี Contrast ตามมาตรฐาน WCAG

---

## 📋 ลำดับงานย่อย (Task Breakdown)

### 📌 Task 4.1: สร้าง Abstract Contract `AppThemeColors` (M-1)

- **ไฟล์เป้าหมายใหม่:** [lib/core/theme/base/app_theme_colors.dart](file:///c:/MyGame/MasterActivityApp/lib/core/theme/base/app_theme_colors.dart)
- **สิ่งที่ต้องทำ:**
  สร้าง Abstract Class ที่บังคับ Color Tokens ครบทุกหมวด:
  ```dart
  import 'package:flutter/material.dart';

  abstract class AppThemeColors {
    const AppThemeColors();

    // 1. Backgrounds & Surfaces
    Color get background;
    Color get surface;
    Color get surfaceVariant;
    Color get border;
    Color get divider;

    // 2. Typography
    Color get textPrimary;
    Color get textSecondary;
    Color get textHint;
    Color get textDisabled;

- [x] **4.2.1 `BasicLightColors` และ `BasicDarkColors`**
  - **ไฟล์:** `basic_light_colors.dart` และ `basic_dark_colors.dart`
  - นำค่าสี HEX จาก `lib/core/theme/basic/basic_colors.dart` มา implement override ใน `AppThemeColors`
  - โหมด Dark ปรับพื้นหลังให้อบอุ่นแบบ Cozy Night (เช่น `#1E1B18`) โดยไม่ทำให้ตัวหนังสือจม

- [x] **4.2.2 `TerracottaColors`, `SageColors`, `SkyBlueColors`**
  - นำค่าชุดสีเฉพาะของแต่ละธีมบรรยากาศมาสร้างเป็น Implementation ของ `AppThemeColors`

---

### 📌 Task 4.3: สร้าง Theme Bundle, Registry และ JSON Loader (M-3, M-5)

- [x] **4.3.1 สร้าง `AppThemeBundle`**
  - **ไฟล์ใหม่:** [lib/core/theme/app_theme_bundle.dart](file:///c:/MyGame/MasterActivityApp/lib/core/theme/app_theme_bundle.dart)
  - เก็บ: `key`, `name`, `light` (AppThemeColors), `dark` (AppThemeColors), `cat` (CatMascotTokens)

- [x] **4.3.2 สร้าง `JsonThemeLoader` และไฟล์ JSON Assets**
  - **ไฟล์ตัวโหลด:** [lib/core/theme/json/json_theme_loader.dart](file:///c:/MyGame/MasterActivityApp/lib/core/theme/json/json_theme_loader.dart)
  - **โฟลเดอร์ Asset:** `assets/themes/`
  - สร้างไฟล์ตัวอย่าง: `assets/themes/basic.json` และ `assets/themes/sakura.json`
  - เพิ่ม path ใน `pubspec.yaml`:
    ```yaml
    flutter:
      assets:
        - assets/themes/
    ```

- [x] **4.3.3 สร้าง `ThemeRegistry`**
  - **ไฟล์ใหม่:** [lib/core/theme/theme_registry.dart](file:///c:/MyGame/MasterActivityApp/lib/core/theme/theme_registry.dart)
  - ทำหน้าที่รวม Builtin Themes และ JSON Themes เข้าด้วยกัน มีฟังก์ชัน `getBundle(key)` และ `allBundles`

---

### 📌 Task 4.4: วางระบบ Riverpod Provider และ SharedPreferences Persistence (M-4, M-9)

- **ไฟล์เป้าหมาย:** [lib/core/theme/theme_provider.dart](file:///c:/MyGame/MasterActivityApp/lib/core/theme/theme_provider.dart)
- [x] **4.4.1 สร้าง Providers ใหม่**
  ```dart
  final themeRegistryProvider = Provider<ThemeRegistry>((ref) => ThemeRegistry());
  final selectedThemeKeyProvider = StateProvider<String>((ref) => 'basic');
  final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.light);

  /// 🌟 Provider ที่ให้ Widget ทั่วทั้งแอปดึงสีปัจจุบันไปใช้ (Reactive 100%)
  final appThemeColorsProvider = Provider<AppThemeColors>((ref) {
    final registry = ref.watch(themeRegistryProvider);
    final key = ref.watch(selectedThemeKeyProvider);
    final mode = ref.watch(themeModeProvider);
    final bundle = registry.getBundle(key);
    return mode == ThemeMode.dark ? bundle.dark : bundle.light;
  });
  ```

- [x] **4.4.2 สร้าง BuildContext Extension Helper**
  ```dart
  extension AppThemeContextX on BuildContext {
    AppThemeColors get colors => Theme.of(this).extension<AppThemeColorsExtension>()?.colors 
        ?? fallbackColors;
  }
  ```

- [x] **4.4.3 ทำ Persistence บันทึกค่าลง SharedPreferences**
  - บันทึก `theme_key` และ `theme_mode` เมื่อผู้ใช้เปลี่ยนธีม ป้องกันการรีเซ็ตเมื่อเปิดแอปใหม่

---

### 📌 Task 4.5: กวาดล้าง Hardcoded Colors และเปลี่ยน `AppColors.xxx` สู่ Reactive Tokens (M-6)

- [x] **4.5.1 เพิ่ม Missing Tokens ใน Theme**
  - ตรวจสอบว่ามี Token ครบ: `divider`, `textDisabled`, `danger`

- [x] **4.5.2 ล้าง Hardcoded ใน `features/calendar/presentation/widgets/` และ `core/widgets/`**
  - [rustic_log_appbar.dart](file:///c:/MyGame/MasterActivityApp/lib/features/calendar/presentation/widgets/rustic_log_appbar.dart) (~15 จุด): แทนที่ `AppColors.woodDark`, `AppColors.brassGold`, `AppColors.woodWarm` เป็น reactive tokens
  - [calendar_view.dart](file:///c:/MyGame/MasterActivityApp/lib/features/calendar/presentation/views/calendar_view.dart) Profile Modal (L38-117, ~10 จุด): แทนที่ `AppColors.woodDark`, `AppColors.surface`, `AppColors.border`
  - [diary_postit_modal.dart](file:///c:/MyGame/MasterActivityApp/lib/features/calendar/presentation/widgets/diary_postit_modal.dart) (~25 จุด): แทนที่ `Color(0xFF...)` ด้วย `colors.postit...` หรือ `colors.woodDark`
  - [edit_calendar_modal.dart](file:///c:/MyGame/MasterActivityApp/lib/features/calendar/presentation/widgets/edit_calendar_modal.dart) (~20 จุด): แทนที่ `Color(0xFF...)` ด้วย `colors.surface` หรือ `colors.border`
  - `lib/core/widgets/event_modal/event_detail_card_content.dart` (~15 จุด)
  - `lib/core/widgets/event_modal/create_todo_form.dart` (~10 จุด)
  - `lib/core/widgets/master_calendar/core_master_calendar.dart` (~10 จุด)

- [x] **4.5.3 ล้าง Hardcoded ใน `features/calendar/presentation/widgets/` ส่วนที่เหลือ**
  - เช่น `calendar_details_section.dart`, `calendar_shelf.dart`, `focus_toolbox_dock.dart`
  - แทนที่สีฮาร์ดโค้ดด้วย Token จาก `appThemeColorsProvider`

---

### 📌 Task 4.6: การตรวจสอบความถูกต้อง (Verification & Checkpoint)

- [x] **4.6.1 รัน Static Analysis**
  ```powershell
  flutter analyze
  ```
  *ต้องได้: `No issues found!`*

- [x] **4.6.2 รัน Theme Inheritance Test**
  ```powershell
  flutter test test/theme_inheritance_test.dart
  ```

- [x] **4.6.3 รันชุดการทดสอบทั้งหมด**
  ```powershell
  flutter test
  ```
  *ต้องผ่าน 100%*

- [x] **4.6.4 อัปเดต Checkbox ใน `doc/refactoring_plan.md`**
  - ติ๊กถูกหัวข้อ 3.1 (Hardcoded colors) และหมวด 7 (Theme System)

- [x] **4.6.5 Git Commit**
  ```bash
  git add .
  git commit -m "feat(theme): implement dynamic reactive multi-theme engine and eliminate hardcoded colors (phase 4)"
  ```g_appbar.dart](file:///c:/MyGame/MasterActivityApp/lib/features/calendar/presentation/widgets/rustic_log_appbar.dart) (~15 จุด): แทนที่ `AppColors.woodDark`, `AppColors.brassGold`, `AppColors.woodWarm` เป็น reactive tokens
  - [calendar_view.dart](file:///c:/MyGame/MasterActivityApp/lib/features/calendar/presentation/views/calendar_view.dart) Profile Modal (L38-117, ~10 จุด): แทนที่ `AppColors.woodDark`, `AppColors.surface`, `AppColors.border`
  - [diary_postit_modal.dart](file:///c:/MyGame/MasterActivityApp/lib/features/calendar/presentation/widgets/diary_postit_modal.dart) (~25 จุด): แทนที่ `Color(0xFF...)` ด้วย `colors.postit...` หรือ `colors.woodDark`
  - [edit_calendar_modal.dart](file:///c:/MyGame/MasterActivityApp/lib/features/calendar/presentation/widgets/edit_calendar_modal.dart) (~20 จุด): แทนที่ `Color(0xFF...)` ด้วย `colors.surface` หรือ `colors.border`
  - `lib/core/widgets/event_modal/event_detail_card_content.dart` (~15 จุด)
  - `lib/core/widgets/event_modal/create_todo_form.dart` (~10 จุด)
  - `lib/core/widgets/master_calendar/core_master_calendar.dart` (~10 จุด)

- [ ] **4.5.3 ล้าง Hardcoded ใน `features/calendar/presentation/widgets/` ส่วนที่เหลือ**
  - เช่น `calendar_details_section.dart`, `calendar_shelf.dart`, `focus_toolbox_dock.dart`
  - แทนที่สีฮาร์ดโค้ดด้วย Token จาก `appThemeColorsProvider`

---

### 📌 Task 4.6: การตรวจสอบความถูกต้อง (Verification & Checkpoint)

- [ ] **4.6.1 รัน Static Analysis**
  ```powershell
  flutter analyze
  ```
  *ต้องได้: `No issues found!`*

- [ ] **4.6.2 รัน Theme Inheritance Test**
  ```powershell
  flutter test test/theme_inheritance_test.dart
  ```

- [ ] **4.6.3 รันชุดการทดสอบทั้งหมด**
  ```powershell
  flutter test
  ```
  *ต้องผ่าน 100%*

- [x] **4.6.4 อัปเดต Checkbox ใน `doc/refactoring_plan.md`**
  - ติ๊กถูกหัวข้อ 3.1 (Hardcoded colors) และหมวด 7 (Theme System)

- [x] **4.6.5 Git Commit**
  ```bash
  git add .
  git commit -m "feat(theme): implement dynamic reactive multi-theme engine and eliminate hardcoded colors (phase 4)"
  ```

---

## 🎯 Acceptance Criteria สำหรับส่งมอบ Phase 4
1. เพิ่มธีมใหม่ผ่านไฟล์ `.json` ใน `assets/themes/` ได้ทันทีโดยไม่ต้องแก้โค้ด Dart
2. เมื่อสลับ Light ↔ Dark หรือเปลี่ยนธีม ทุก Widget เปลี่ยนสีทันทีแบบ Real-time (Zero App Restart)
3. ค่าธีมถูกเซฟลงในเครื่อง (Persisted) เมื่อเปิดแอปใหม่ค่าธีมไม่หาย
4. ไม่มี `Color(0xFF...)` แบบฮาร์ดโค้ดหลงเหลือใน Presentation Widgets
5. ทุกเทสต์ผ่าน 100%
