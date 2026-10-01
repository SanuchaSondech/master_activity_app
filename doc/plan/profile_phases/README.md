# 🗺️ Master Activity App — Profile Screen Implementation Phasing Plan (v2.0.0)

> **เอกสารควบคุมแผนงานทางวิศวกรรม (Engineering Master Phasing Plan)**  
> **อ้างอิงสเปก**: [doc/DEV_HANDOFF_SPECIFICATION.md](file:///c:/MyGame/MasterActivityApp/doc/DEV_HANDOFF_SPECIFICATION.md) (v2.0.0)  
> **โปรโตไทป์จำลอง**: [prototype/index.html](file:///c:/MyGame/MasterActivityApp/prototype/index.html)  
> **กฎเหล็กวิศวกรรม**: [agent/04-dev.md](file:///c:/MyGame/MasterActivityApp/agent/04-dev.md)  
> **ผู้จัดทำ**: Senior Flutter Developer (Dev Agent 04)  
> **ผู้ตรวจสอบ**: Reviewer Agent (05) & Project Owner (Sanucha)  

---

## 📌 1. ภาพรวมสถาปัตยกรรมและเป้าหมาย (Architecture Overview)

การพัฒนาหน้าจอ **Profile Screen (โปรไฟล์ส่วนตัว)** มุ่งเน้นการถ่ายทอดปรัชญา **Cozy Timber Craft**, **Anti Box-in-Box**, **3D Tactile Physics** และ **Zero AI Slop** สู่โค้ด Flutter ระดับ Production โดยยึดหลัก **Clean Architecture** แบ่งความรับผิดชอบออกเป็น 3 เลเยอร์ชัดเจน พร้อมผสานกับระบบ **4-Tier Data Architecture** และ **2-Axis Decoupled Theme System** ของโปรเจกต์เดิมอย่างไร้รอยต่อ

```mermaid
graph TD
    subgraph "Presentation Layer (lib/features/profile/presentation/)"
        PV[ProfileView / ProfileScreen]
        AB[RusticLogAppBar ขอนไม้เดิมจากแอปหลัก + แมวนอน]
        HC[ProfileHeroCard + Avatar + Title + Birthday]
        TC[TrophyCabinetShowcase + DrawerSheet]
        TM[ThemeMatrixSection + Dynamic 6-Slot Swatches]
        PA[BarnDoorAccordion + Perks]
        SP[SecurityAccountPanel + Logout]
        BMW[CupertinoBirthdayWheelPicker]
        CSM[ComingSoonDialog & ActionModals]
        
        PV --> AB
        PV --> HC
        PV --> TC
        PV --> TM
        PV --> PA
        PV --> SP
        HC -.-> BMW
        TC -.-> CSM
        TM -.-> CSM
    end

    subgraph "State Management Layer (Riverpod Providers)"
        UPP[userProfileProvider<br/>AsyncNotifier]
        AEP[achievementProgressProvider<br/>FutureProvider]
        TSP[allThemeSkinsProvider & selectedSkinKeyProvider]
        CPP[allColorPalettesProvider & selectedPaletteKeyProvider]
        ASP[authProvider / SupabaseAuth]
    end

    subgraph "Domain Layer (lib/features/profile/domain/)"
        UPM[UserProfile Entity]
        AQM[AchievementQuest & MedalTier Entities]
        APE[AchievementProgressEngine]
        UPR[UserProfileRepository Contract]
    end

    subgraph "Data Layer (lib/features/profile/data/)"
        UPRI[UserProfileRepositoryImpl]
        LDS[UserProfileLocalDataSource]
        RDS[UserProfileRemoteDataSource - Supabase]
        ADB[(AppDatabase SQLite v3<br/>table: profiles)]
        SBA[(Supabase Cloud<br/>table: public.profiles)]
    end

    %% Wiring
    HC --> UPP
    TC --> AEP
    TM --> TSP
    TM --> CPP
    SP --> ASP

    UPP --> UPR
    AEP --> APE
    APE --> UPR
    UPRI -.-> UPR
    UPRI --> LDS
    UPRI --> RDS
    LDS --> ADB
    RDS --> SBA
```

---

## 🧭 2. แผนการแบ่ง 4 เฟสย่อย (4-Phase Implementation Breakdown)

| เฟส | ชื่อเอกสารแผนงาน | ขอบเขตงานหลัก | ไฟล์และโมดูลสำคัญ | เกณฑ์ Commit (1 Phase = 1 Commit) |
| :---: | :--- | :--- | :--- | :--- |
| **Phase 1** | [phase_1_foundation_data_and_assets.md](file:///c:/MyGame/MasterActivityApp/doc/plan/profile_phases/phase_1_foundation_data_and_assets.md) | • ย้าย Asset SVG ที่จำเป็น (ตัดไฟล์ซ้ำ)<br/>• อัปเดต `pubspec.yaml`<br/>• SQLite Migration v2 ➔ v3 (ขยายคอลัมน์ `profiles`)<br/>• สคริปต์ Migration สำหรับ `public.profiles` บน Supabase<br/>• Domain Entities & Progress Engine<br/>• Dynamic 6-Slot Palette Extraction Spec | `assets/svg/...`<br/>`lib/core/database/app_database.dart`<br/>`supabase/migrations/...`<br/>`lib/features/profile/domain/...`<br/>`lib/features/profile/data/...` | `feat(profile): foundation assets, sqlite v3 and domain models` |
| **Phase 2** | [phase_2_profile_hero_and_birthday_wheel.md](file:///c:/MyGame/MasterActivityApp/doc/plan/profile_phases/phase_2_profile_hero_and_birthday_wheel.md) | • RusticLogAppBar (ดีไซน์เดิมจากแอปหลัก + เปลี่ยนชื่อ)<br/>• Hero Identity Card (Anti Box-in-Box)<br/>• Modal แก้ไขชื่อผู้ใช้<br/>• Cupertino 3-Column Birthday Picker | `lib/features/calendar/presentation/widgets/rustic_log_appbar.dart`<br/>`lib/features/profile/presentation/widgets/hero/profile_hero_card.dart`<br/>`edit_name_modal.dart`<br/>`birthday_wheel_picker.dart` | `feat(profile): hero identity card, name editor, and 3-column birthday wheel` |
| **Phase 3** | [phase_3_trophy_cabinet_and_medals_drawer.md](file:///c:/MyGame/MasterActivityApp/doc/plan/profile_phases/phase_3_trophy_cabinet_and_medals_drawer.md) | • ตู้กระจกโชว์เหรียญไร้รอยต่อ + มือจับทองเหลือง<br/>• `CozyMedalBadge` Dynamic Tinting (ShaderMask)<br/>• ลิ้นชักเหรียญกำมะหยี่ + ปลดล็อกฉายา | `trophy_cabinet_showcase.dart`<br/>`cozy_medal_badge.dart`<br/>`achievement_drawer_sheet.dart`<br/>`medal_pedestal.dart` | `feat(profile): trophy cabinet, dynamic shader tinting, and achievement drawer` |
| **Phase 4** | [phase_4_theme_integration_perks_and_security.md](file:///c:/MyGame/MasterActivityApp/doc/plan/profile_phases/phase_4_theme_integration_perks_and_security.md) | • Theme Matrix 2-Axis (Skins & Palettes)<br/>• Dynamic 6-Slot Palette Swatch Cards (Zero Hardcode)<br/>• Barn Door Premium Accordion<br/>• Security & Account Panel + Logout<br/>• Register GoRouter `/profile` | `theme_matrix_section.dart`<br/>`palette_swatch_card.dart`<br/>`barn_door_accordion.dart`<br/>`security_account_panel.dart`<br/>`profile_view.dart`<br/>`lib/app/routes.dart` | `feat(profile): theme matrix integration, premium perks accordion, and security panel` |

---

## 🛡️ 3. เกณฑ์คุณภาพสากลประจำโปรเจกต์ (Global Quality Gates)

ก่อนส่งมอบแต่ละเฟสให้ Reviewer (05) ต้องผ่านการตรวจสอบ 5 ด่านอย่างเคร่งครัด:

1. **Zero Errors & Zero Warnings**:
   ```bash
   flutter analyze
   # ต้องได้ผลลัพธ์: No issues found! (0 errors, 0 warnings, 0 lints)
   ```
2. **100% Test Pass Rate**:
   ```bash
   flutter test
   # รันเทสต์เดิม 58/58 tests + เทสต์ใหม่ของ Profile ผ่านครบ 100%
   ```
3. **Strict Clean Imports**:
   - นำเข้าโทเค็นธีมผ่าน Barrel Export จุดเดียว:  
     `import 'package:master_activity_app/core/theme/theme.dart';`
   - เรียกใช้สีและสกินผ่าน `context.palette` / `context.colors` และ `context.themeSkin`
   - **ห้ามฮาร์ดโค้ดสี (`Color(0xFF...)`)** ใน Presentation Layer นอกเหนือจากโทเค็นที่กำหนดในสเปก
4. **4-Tier Data Reactivity & Instant Invalidation (0ms)**:
   - อัปเดตข้อมูลผู้ใช้ (ชื่อ, วันเกิด, รูปโปรไฟล์, ฉายา) ต้องบันทึกลง Local SQLite ทันที
   - อัปเดต State ผ่าน Riverpod AsyncNotifier แบบ Optimistic Render ทันที 0ms ไม่เกิดหน้ากระพริบ
5. **No AI Slop & Tactile Physics**:
   - สัมผัสปุ่มทุกปุ่มต้องมี 3D Pressed Feedback: `translateY(1.5px)` หรือ `(2px)` พร้อมปรับลดเงา `box-shadow`
   - มุมโค้งมนนุ่มนวล ไร้ขอบแหลม (Zero Sharp Corners)

---

## 📂 4. แผนผังโฟลเดอร์ปลายทาง (Target Directory Structure)

```text
lib/features/profile/
├── data/
│   ├── datasources/
│   │   ├── user_profile_local_data_source.dart   # จัดการ SQLite CRUD ตาราง profiles
│   │   └── user_profile_remote_data_source.dart  # จัดการ Supabase Cloud Sync ตาราง public.profiles
│   ├── models/
│   │   └── user_profile_dto.dart                 # Data Transfer Object (JSON / Map)
│   └── repositories/
│       └── user_profile_repository_impl.dart     # ผสาน SQLite Local-First + Remote Sync
├── domain/
│   ├── entities/
│   │   ├── user_profile.dart                     # Immutable Domain Entity
│   │   └── achievement_quest.dart                # Entities สำหรับ Quest, Tier, Medal
│   ├── repositories/
│   │   └── user_profile_repository.dart          # Abstract Contract
│   └── services/
│       └── achievement_progress_engine.dart      # Engine คำนวณความคืบหน้าเหรียญและสิทธิ์ฉายา
└── presentation/
    ├── providers/
    │   ├── user_profile_provider.dart            # AsyncNotifier จัดการ State โปรไฟล์
    │   └── achievement_providers.dart            # FutureProvider/Notifier สำหรับเควสต์และเหรียญ
    ├── views/
    │   └── profile_view.dart                     # หน้าจอหลัก SingleChildScrollView + Cozy Background
    └── widgets/
        ├── hero/
        │   ├── profile_hero_card.dart            # การ์ดข้อมูลโปรไฟล์ (Anti Box-in-Box)
        │   ├── edit_name_modal.dart              # Modal แก้ไขชื่อผู้ใช้
        │   └── birthday_wheel_picker.dart        # 3-Column Cupertino Picker (วัน/เดือนไทย/พ.ศ.)
        ├── cabinet/
        │   ├── trophy_cabinet_showcase.dart      # ตู้กระจกใสไร้รอยต่อ + ราวทองเหลือง
        │   ├── cozy_medal_badge.dart             # ShaderMask Dynamic Gradient Tinting
        │   ├── medal_pedestal.dart               # แท่นวางเหรียญกำมะหยี่
        │   └── achievement_drawer_sheet.dart     # ลิ้นชักบุกำมะหยี่สไลด์จากด้านล่าง
        ├── theme_matrix/
        │   ├── theme_matrix_section.dart         # แถบรวม Skin Capsules + Palette Swatches
        │   ├── theme_capsule_chip.dart           # ปุ่มแคปซูลสกินตัวละคร (Cat, Hamster, Dog, Rabbit)
        │   └── palette_swatch_card.dart          # การ์ดแถบสี 6 ช่องไดนามิก (ดึง 6 คีย์หลักจาก JSON)
        ├── perks/
        │   ├── barn_door_accordion.dart          # Accordion ประตูโรงนาพรีเมียม
        │   └── perk_row_item.dart                # แถวสิทธิพิเศษ 4 รายการ
        ├── security/
        │   └── security_account_panel.dart       # แผงความปลอดภัย (รีเซ็ตรหัสผ่าน, ออกจากระบบ)
        └── shared/
            ├── achievement_celebration_dialog.dart # Dialog ฉลองปลดล็อกเหรียญความสำเร็จแบบเรียลไทม์
            ├── coming_soon_dialog.dart           # Dialog แจ้งเตือนฟีเจอร์กำลังพัฒนา
            └── tactile_button.dart               # ปุ่มกดรองรับ 3D Press Physics
```

---

## 🚀 5. ลำดับขั้นตอนการดำเนินงาน (Next Steps)

1. Reviewer (05) และ Project Owner ตรวจสอบและอนุมัติเอกสารแผนงานทั้ง 5 ไฟล์
2. Dev Agent (04) เริ่มดำเนินการตาม **Phase 1** ทันที
3. หลังจบแต่ละเฟส รัน Quality Gates และส่งมอบรายงานให้ Reviewer ตรวจสอบตามวงรอบมาตรฐาน
