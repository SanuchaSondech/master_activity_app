# 🧱 Phase 1: Foundation, Data Architecture & Asset Migration

> **Phase**: 1 of 4  
> **เป้าหมาย**: วางรากฐาน Asset SVG สิทธิประโยชน์และเหรียญรางวัล, ปรับปรุง SQLite เป็นเวอร์ชัน 3, สร้าง Domain Model, Progress Engine, Dynamic Palette Color Extraction และ Data Repository  
> **Commit เป้าหมาย**: `feat(profile): foundation assets, sqlite v3 and domain models`  
> **สถานะ**: 📝 พร้อมดำเนินการ (Pending Execution)  

---

## 📋 1. วัตถุประสงค์และขอบเขตงาน (Objective & Scope)

เฟสนี้คือการวางรากฐานของหน้าจอ Profile ทั้งหมดให้พร้อมสำหรับการประกอบ UI ในเฟสถัดไป โดยครอบคลุม:
1. **การย้าย Asset SVG** จาก `prototype/assets/svg/` สู่โครงสร้างโฟลเดอร์ของ Flutter Project พร้อมลงทะเบียนใน `pubspec.yaml`
   - *หมายเหตุการแก้ไข*: **ไม่ต้องย้าย `cat_sleeping.svg`** เนื่องจากในแอปหลักมี `assets/svg/appbar/appbar_sleeping_cat.svg` (`AppAssets.appBar.sleepingCat`) ใช้งานอยู่แล้วใน `RusticLogAppBar` และเราจะใช้ AppBar ตัวเดิมของแอปหลัก
2. **การอัปเกรดฐานข้อมูล SQLite ในเครื่อง (Local Storage)** ใน `lib/core/database/app_database.dart` จาก **Version 2 ➔ Version 3** โดยเพิ่มตาราง `user_profiles` พร้อม Migration Logic ที่ปลอดภัย 100%
3. **การสร้าง Domain Layer** (`UserProfile`, `AchievementQuest`, `MedalTier`, `AchievementProgressEngine`)
4. **การวางสเปก Dynamic 6-Slot Palette Extraction** สำหรับพาเลทสี (Zero Hardcoding — ดึงจาก JSON ตามสัดส่วนพื้นที่หน้าจอ)
5. **การสร้าง Data Layer** (`UserProfileDto`, `UserProfileLocalDataSource`, `UserProfileRepositoryImpl`)
6. **การสร้าง Riverpod Providers พื้นฐาน** สำหรับเชื่อมโยง State

---

## 📁 2. สถาปัตยกรรมและการย้าย Asset SVG

### 2.1 แผนที่การย้ายโฟลเดอร์ (Asset Migration Mapping)
ไฟล์ต้นฉบับจาก `prototype/assets/svg/` จะถูกย้ายและจัดหมวดหมู่ลงใน `assets/svg/` ของ Flutter ดังนี้ (ตัดไฟล์ซ้ำซ้อนกับแอปหลักออก):

| หมวดหมู่ | โฟลเดอร์ปลายทางใน Flutter | รายการไฟล์ | หมายเหตุ |
| :--- | :--- | :--- | :--- |
| **Medals & Badges** | `assets/svg/medals/` | `medal_todo.svg`<br/>`medal_focus.svg`<br/>`medal_streak.svg`<br/>`badge_locked.svg` | แม่แบบ 3 สาย + Badge ล็อก |
| **Profile & Mascots** | `assets/svg/profile/` | `avatar_cat.svg`<br/>`avatar_default.svg`<br/>`icon_cake.svg` | *ตัด `cat_sleeping.svg` ออก* เพราะใช้ AppBar เดิมของแอปหลัก |
| **Themes & Characters**| `assets/svg/themes/` | `theme_cat.svg`<br/>`theme_hamster.svg`<br/>`theme_dog.svg`<br/>`theme_rabbit.svg` | แคปซูลสกินตัวละคร |
| **Textures & Backdrops**| `assets/svg/textures/` | `wood_grain.svg`<br/>`wood_cabinet_back.svg`<br/>`wood_drawer_back.svg` | พื้นผิวไม้ประกบตู้และลิ้นชัก |
| **UI General Icons** | `assets/svg/icons/` | `icon_lock_padlock.svg`<br/>`icon_trophy.svg`<br/>`icon_palette.svg`<br/>`icon_crown.svg`<br/>`icon_shield.svg`<br/>`icon_key.svg`<br/>`icon_logout.svg`<br/>`icon_arrow_right.svg`<br/>`icon_chevron_down.svg`<br/>`icon_boba_tea.svg` | ไอคอนระบบและ UI |
| **Perks & Decor Icons**| `assets/svg/icons/perks/` | `icon_home_decor.svg`<br/>`icon_calendar.svg`<br/>`icon_heart.svg` | ไอคอนในการ์ดสิทธิพิเศษ |

> [!TIP]
> **Zero Duplicate Asset Rule สำหรับ AppBar**:  
> เราไม่สร้างไฟล์ `cat_sleeping.svg` ซ้ำซ้อน แต่ใช้ Asset เดิม `AppAssets.appBar.sleepingCat` ร่วมกับ `RusticLogAppBar` ของแอปหลักทันที

### 2.2 การลงทะเบียนใน `pubspec.yaml`
เพิ่มโฟลเดอร์ asset ใหม่ลงในส่วน `flutter.assets`:
```yaml
flutter:
  assets:
    - .env
    - assets/svg/
    - assets/svg/icons/
    - assets/svg/icons/perks/
    - assets/svg/icons/mini_calendar/
    - assets/svg/icons/mini_stand/
    - assets/svg/icons/trash_bin/
    - assets/svg/medals/
    - assets/svg/profile/
    - assets/svg/markers/
    - assets/svg/pins/
    - assets/svg/stickers/
    - assets/svg/appbar/
    - assets/svg/shelf/
    - assets/svg/themes/
    - assets/svg/textures/
    - assets/themes/
    - assets/palettes/
```

---

## 🎨 2.3 สถาปัตยกรรม Dynamic 6-Slot Palette Extraction (Zero Hardcode Rule)

> [!IMPORTANT]
> **กฎเหล็กพาเลทสี (Zero Hardcoded Palette Colors)**:  
> ดีไซน์เนอร์ในโปรโตไทป์เดิมเขียนโค้ดสีฮาร์ดโค้ดเป็นแถบสี่เหลี่ยมตายตัว ซึ่งผิดหลัก 2-Axis Matrix ของเรา  
> ใน Flutter เราจะใช้การ **วาดกรอบแคปซูลพื้นฐาน 6 ช่องว่างเปล่า (Base 6-Slot Swatch Frame)** และต่อ 1 ไฟล์ JSON พาเลทสี (`assets/palettes/*.json`) โค้ดจะดึงสีจาก 6 Keys สำคัญที่มีสัดส่วนบนหน้าจอมากที่สุดมาระบายลงใน 6 ช่องแบบไดนามิก:

```dart
/// ดึงสี 6 ช่องสำคัญจาก PaletteTokens โดยเรียงตามสัดส่วนพื้นที่บนหน้าจอ:
extension PaletteProminentColorsX on PaletteTokens {
  List<Color> get prominentScreenColors => [
    background,  // 1. พื้นหลังหน้าจอหลัก (สัดส่วนพื้นที่ ~45%)
    surface,     // 2. พื้นผิวการ์ด/พาเนล (สัดส่วนพื้นที่ ~25%)
    primary,     // 3. สีหลักของปุ่มและ Action เด่น (สัดส่วนพื้นที่ ~12%)
    secondary,   // 4. สีรอง/แถบสถานะ/Progress (สัดส่วนพื้นที่ ~8%)
    accent,      // 5. สีเน้นย้ำ/ไฮไลต์สะดุดตา (สัดส่วนพื้นที่ ~5%)
    woodDark,    // 6. สีกรอบไม้/ตัวอักษรหัวข้อขอบเข้ม (สัดส่วนพื้นที่ ~5%)
  ];
}
```
**ข้อดี**:
1. เมื่อเพิ่มพาเลทสีใหม่ใน `assets/palettes/*.json` ตัวแถบ Swatch 6 ช่องจะคำนวณและแสดงสีจริงทันที ไม่ต้องแก้โค้ด UI
2. สีที่แสดงใน Swatch จะสะท้อนถึง Mood & Tone จริงที่ผู้ใช้จะได้เห็นเมื่อสลับพาเลทนั้น 100%


## 💾 3. การอัปเกรดฐานข้อมูลแบบ 1:1 Parity (SQLite v3 & Supabase Cloud)

> [!IMPORTANT]
> **Single Source of Truth & 1:1 Parity Rule**:  
> ในระบบของเรา ทั้งใน SQLite (`lib/core/database/app_database.dart`) และ Supabase Cloud (`supabase/supabase_cloud_schema.sql`) มีตาราง **`profiles`** ใช้งานอยู่แล้ว และมีตารางอื่นๆ (`calendars`, `user_subscriptions`) ผูก Foreign Key ชี้มาที่ `profiles(id)`  
> ดังนั้น เราจะ **ไม่สร้างตารางใหม่ซ้ำซ้อน** แต่จะทำการ **เพิ่มคอลัมน์ (Add Columns)** เข้าไปในตาราง `profiles` เดิมโดยตรง:

### 3.1 การปรับปรุง SQLite Database Version 3 (`lib/core/database/app_database.dart`)
1. **อัปเกรดตัวเลขเวอร์ชัน**:
   ```dart
   version: 3,
   ```
2. **Migration Logic ใน `_onUpgrade` (เมื่ออัปเกรดจาก Version 2 ➔ 3)**:
   ```dart
   if (oldVersion < 3) {
     // Version 3 Migration: ขยายคอลัมน์ในตาราง profiles เดิมสำหรับ Profile Screen v2.0.0
     await db.execute('ALTER TABLE profiles ADD COLUMN birthday TEXT;');
     await db.execute("ALTER TABLE profiles ADD COLUMN equipped_title TEXT NOT NULL DEFAULT 'ยอดนักจัดการเวลา';");
     await db.execute('ALTER TABLE profiles ADD COLUMN current_level INTEGER NOT NULL DEFAULT 1;');
     await db.execute('ALTER TABLE profiles ADD COLUMN current_exp INTEGER NOT NULL DEFAULT 0;');
     await db.execute("ALTER TABLE profiles ADD COLUMN unlocked_achievements TEXT NOT NULL DEFAULT '[]';");
   }
   ```
3. **การปรับใน `_createTables(Database db)` (สำหรับผู้ใช้ที่ติดตั้งแอปใหม่)**:
   ```sql
   CREATE TABLE IF NOT EXISTS profiles (
     id TEXT PRIMARY KEY,
     display_name TEXT,
     avatar_url TEXT,
     timezone TEXT NOT NULL DEFAULT 'Asia/Bangkok',
     birthday TEXT,
     equipped_title TEXT NOT NULL DEFAULT 'ยอดนักจัดการเวลา',
     current_level INTEGER NOT NULL DEFAULT 1,
     current_exp INTEGER NOT NULL DEFAULT 0,
     unlocked_achievements TEXT NOT NULL DEFAULT '[]',
     created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
     updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now'))
   );
   ```

### 3.2 สคริปต์ Migration สำหรับ Supabase Cloud (`supabase/migrations/20261001_upgrade_profiles_schema.sql`)
เตรียมไฟล์ SQL เพื่อให้ Database Engineer หรือ CI/CD นำไปรันบน Supabase PostgreSQL:
```sql
-- Migration: Add Profile Screen v2.0.0 Columns to public.profiles
ALTER TABLE public.profiles 
  ADD COLUMN IF NOT EXISTS birthday DATE,
  ADD COLUMN IF NOT EXISTS equipped_title TEXT NOT NULL DEFAULT 'ยอดนักจัดการเวลา',
  ADD COLUMN IF NOT EXISTS current_level INT NOT NULL DEFAULT 1,
  ADD COLUMN IF NOT EXISTS current_exp INT NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS unlocked_achievements JSONB NOT NULL DEFAULT '[]'::jsonb;
```

### 3.3 กลไกการซิงค์ข้อมูล (Offline-First 4-Tier Sync)
- เมื่อมีการแก้ไขชื่อ, วันเกิด, ฉายา หรือปลดล็อกภารกิจ:
  1. บันทึกลงตาราง `profiles` ใน SQLite ทันที (0ms)
  2. บันทึก Action `UPDATE` ลงในตาราง `local_pending_changes` (Outbox Queue) โดยระบุ `table_name: 'profiles'`
  3. เมื่อมีอินเทอร์เน็ต ระบบ Outbox Sync จะส่งข้อมูลไป Update ตาราง `public.profiles` บน Supabase Cloud อัตโนมัติ โดยได้รับความคุ้มครองจาก RLS Policy เดิม 100%


---

## 🏛️ 4. สถาปัตยกรรม Domain & Data Layer

### 4.1 Domain Entities (`lib/features/profile/domain/`)
1. **`entities/user_profile.dart`**:
   ```dart
   class UserProfile {
     final String id;
     final String displayName;
     final DateTime? birthday;
     final String avatarAsset;
     final String equippedTitle;
     final int currentLevel;
     final int currentExp;
     final List<String> unlockedAchievements;
     final DateTime createdAt;
     final DateTime updatedAt;

     const UserProfile({
       required this.id,
       required this.displayName,
       this.birthday,
       required this.avatarAsset,
       required this.equippedTitle,
       this.currentLevel = 1,
       this.currentExp = 0,
       this.unlockedAchievements = const [],
       required this.createdAt,
       required this.updatedAt,
     });

     UserProfile copyWith({
       String? displayName,
       DateTime? birthday,
       String? avatarAsset,
       String? equippedTitle,
       int? currentLevel,
       int? currentExp,
       List<String>? unlockedAchievements,
       DateTime? updatedAt,
     });
   }
   ```


2. **`entities/achievement_quest.dart`**:
   - `enum MedalTier { bronze, silver, gold, diamond }`
   - คลาส `QuestTierRequirement`:
     - `final MedalTier tier;`
     - `final String tierName;`
     - `final int requiredCount;`
     - `final String rewardedTitle;`
     - `final String baseSvgAsset;`
   - คลาส `AchievementQuest`:
     - `final String trackId;`
     - `final String trackName;`
     - `final String unit;`
     - `final int currentValue;`
     - `final List<QuestTierRequirement> tiers;`
     - Helpers: `achievedTiers`, `highestAchievedTier`, `nextTier`, `progressFraction`

3. **`services/achievement_progress_engine.dart` (Strategy Pattern & Extensibility)**:
   - ใช้ **Strategy Pattern + Evaluator Registry** เพื่อความยืดหยุ่นและขยายหมวดหมู่ใหม่ในอนาคตได้ 100%:
     - `QuestTrackEvaluator`: Interface สำหรับแต่ละสายภารกิจ (`TodoQuestEvaluator`, `FocusQuestEvaluator`, `StreakQuestEvaluator`)
     - รองรับการเพิ่มหมวดหมู่ใหม่ เช่น `DiaryQuestEvaluator`, `ExpenseQuestEvaluator` ได้ทันทีโดยไม่ต้องแก้โค้ดแกนหลัก
   - เมธอด `evaluateAllQuests()`: วนรอบตรวจนับแบบคู่ขนาน (Concurrent ด้วย `Future.wait`)

4. **`services/achievement_trigger_service.dart` (Non-Blocking Background Detection)**:
   > [!IMPORTANT]
   > **กฎเหล็กการทำงานเบื้องหลัง (Zero UI Thread Blocking)**:  
   > การตรวจจับความสำเร็จเมื่อผู้ใช้ทำกิจกรรม (เช่น กด Done To-do, แปะโน้ต, เช็คอิน) ต้องทำงานเป็น **Asynchronous Background Task แบบ Fire-and-Forget (`unawaited`)**:
   > - ไม่กระทบโฟลว์ของ UI เด็ดขาด (UI ติ๊กถูกและเรนเดอร์อนิเมชัน 120 FPS จบใน 0ms ทันที ไม่ต้องรอผลการตรวจ)
   > - ตรวจสอบเฉพาะหมวดหมู่ที่เกี่ยวข้อง (Targeted Check เช่น เช็คเฉพาะ To-do count ใช้เวลา <1ms บน Background)
   > - หากตรวจพบว่าทำสำเร็จครบระดับใหม่: บันทึก `medalId` ลงใน SQLite ตาราง `profiles` (`unlocked_achievements`) และส่ง Event ผ่าน `achievementUnlockEventProvider` เพื่อให้ UI แสดงป๊อปอัปฉลองความสำเร็จอย่างนุ่มนวล โดยไม่ขัดจังหวะการพิมพ์หรือการใช้งานของผู้ใช้

5. **`repositories/user_profile_repository.dart`**:
   - `Future<UserProfile> getUserProfile(String userId);`
   - `Future<void> saveUserProfile(UserProfile profile);`
   - `Future<void> updateDisplayName(String userId, String displayName);`
   - `Future<void> updateBirthday(String userId, DateTime birthday);`
   - `Future<void> updateAvatar(String userId, String avatarAsset);`
   - `Future<void> updateEquippedTitle(String userId, String title);`
   - `Future<void> unlockAchievement(String userId, String medalId);`


### 4.2 Data Layer (`lib/features/profile/data/`)
1. **`models/user_profile_dto.dart`**:
   - แปลงไป-กลับระหว่าง SQLite Map (`Map<String, dynamic>`) ของตาราง `profiles` และ `UserProfile` Entity
2. **`datasources/user_profile_local_data_source.dart`**:
   - เข้าถึง `AppDatabase.instance.database`
   - ดำเนินการ Insert / Update / Query ลงตาราง `profiles`
   - บันทึกการเปลี่ยนแปลงลง `local_pending_changes` (Outbox Pattern)
3. **`datasources/user_profile_remote_data_source.dart`**:
   - ดึงและอัปเดตตาราง `public.profiles` บน Supabase เมื่อมีอินเทอร์เน็ต ปลอดภัยเมื่อออฟไลน์
4. **`repositories/user_profile_repository_impl.dart`**:
   - ทำงานแบบ Local-First: ดึงจาก SQLite เสมอ (0-1ms) แล้วซิงค์ Background

---

## 🧪 5. การทดสอบและการตรวจสอบคุณภาพ (Testing Plan)

1. **Unit Test สำหรับ Database Migration (v2 ➔ v3)**:
   - ทดสอบเปิด Database บน Version 2 แล้วอัปเกรดเป็น Version 3 ตรวจสอบว่าตาราง `profiles` มีคอลัมน์ `birthday`, `equipped_title`, `current_level`, `current_exp` เพิ่มขึ้นมาครบถ้วน
2. **Unit Test สำหรับ UserProfileDto**:
   - ทดสอบ Serialization / Deserialization ทั้งกรณีมี `birthday` และไม่มี `birthday`
3. **Unit Test สำหรับ AchievementProgressEngine**:
   - ทดสอบคำนวณ `progressFraction`, การเช็คสถานะปลดล็อก Tier (Bronze, Silver, Gold, Diamond) และการส่งมอบฉายาตามสเปก

---

## ✅ 6. รายการตรวจสอบก่อนเสร็จสิ้นเฟส (Phase 1 Checklist)

- [ ] คัดลอก Asset SVG ที่จำเป็นลงใน `assets/svg/` ตรงตามสเปก
- [ ] ไฟล์ `pubspec.yaml` มีการระบุ asset paths ครบถ้วน
- [ ] `lib/core/database/app_database.dart` ปรับเป็นเวอร์ชัน 3 และเพิ่มคอลัมน์ในตาราง `profiles`
- [ ] สร้างไฟล์สคริปต์ Migration SQL สำหรับ Supabase Cloud ใน `supabase/migrations/`
- [ ] สร้าง Entity `UserProfile` และ `AchievementQuest`
- [ ] สร้าง `AchievementProgressEngine` รองรับการคำนวณ 3 Tracks
- [ ] สร้าง `UserProfileLocalDataSource` และ `UserProfileRepositoryImpl` เชื่อมต่อตาราง `profiles`
- [ ] รัน `flutter analyze` ผ่าน 0 issues
- [ ] รัน `flutter test` ผ่านครบ 100%
- [ ] เตรียม Git Commit: `feat(profile): foundation assets, sqlite v3 and domain models`

