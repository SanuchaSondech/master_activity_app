import 'dart:async';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

/// 💾 จัดการฐานข้อมูล SQLite ประจำเครื่อง (Local Persistent Database)
/// รองรับสถาปัตยกรรม Offline-First (Local-First) ตามมาตรฐาน DDL `supabase/sqlite_local_schema.sql`
class AppDatabase {
  static final AppDatabase instance = AppDatabase._internal();
  static Database? _database;

  AppDatabase._internal();

  /// ดึง Instance ของ SQLite Database พร้อมเปิดใช้งานอัตโนมัติ
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final String dbPath = await getDatabasesPath();
    final String path = p.join(dbPath, 'master_activity_app.db');

    return await openDatabase(
      path,
      version: 4,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await _createTables(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        await _onUpgrade(db, oldVersion, newVersion);
      },
    );
  }

  /// ดำเนินการอัปเกรด Schema ตามเวอร์ชัน (Backward Compatible Migration)
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Version 2 Migration: ตรวจสอบและสร้างตาราง subscription_plans และ user_subscriptions หากยังไม่มี
      await db.execute('''
        CREATE TABLE IF NOT EXISTS subscription_plans (
          id TEXT PRIMARY KEY,
          name TEXT NOT NULL,
          price REAL NOT NULL DEFAULT 0.0,
          currency TEXT NOT NULL DEFAULT 'THB',
          billing_cycle TEXT NOT NULL DEFAULT 'monthly',
          max_calendars INTEGER NOT NULL DEFAULT 2,
          max_diary_chars INTEGER NOT NULL DEFAULT 200,
          max_diary_images INTEGER NOT NULL DEFAULT 1,
          can_share_unlimited INTEGER NOT NULL DEFAULT 0,
          is_active INTEGER NOT NULL DEFAULT 1,
          created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now'))
        );
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS user_subscriptions (
          id TEXT PRIMARY KEY,
          user_id TEXT NOT NULL,
          plan_id TEXT NOT NULL,
          status TEXT NOT NULL DEFAULT 'active',
          starts_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
          expires_at TEXT,
          payment_provider TEXT,
          provider_order_id TEXT,
          created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
          updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now'))
        );
      ''');

      await db.execute(
        'CREATE INDEX IF NOT EXISTS idx_sqlite_user_subs_user ON user_subscriptions(user_id);',
      );
      await db.execute(
        'CREATE INDEX IF NOT EXISTS idx_sqlite_user_subs_active ON user_subscriptions(user_id, status);',
      );
    }

    if (oldVersion < 3) {
      // Version 3 Migration: ขยายตาราง profiles สำหรับระบบโปรไฟล์และเกมมิฟิเคชัน (วันเกิด, ฉายา, เลเวล, EXP, เหรียญรางวัล)
      await db.execute('ALTER TABLE profiles ADD COLUMN birthday TEXT;');
      await db.execute("ALTER TABLE profiles ADD COLUMN equipped_title TEXT NOT NULL DEFAULT 'ยอดนักจัดการเวลา';");
      await db.execute('ALTER TABLE profiles ADD COLUMN current_level INTEGER NOT NULL DEFAULT 1;');
      await db.execute('ALTER TABLE profiles ADD COLUMN current_exp INTEGER NOT NULL DEFAULT 0;');
      await db.execute("ALTER TABLE profiles ADD COLUMN unlocked_achievements TEXT NOT NULL DEFAULT '[]';");
    }

    if (oldVersion < 4) {
      // Version 4 Migration: ขยายตาราง calendar_events สำหรับ Recurring Events และสร้างตาราง event_completions
      await db.execute('ALTER TABLE calendar_events ADD COLUMN recurrence_type TEXT;');
      await db.execute('ALTER TABLE calendar_events ADD COLUMN recurrence_end_type TEXT;');
      await db.execute('ALTER TABLE calendar_events ADD COLUMN recurrence_count INTEGER;');
      await db.execute('ALTER TABLE calendar_events ADD COLUMN recurrence_until TEXT;');

      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_sqlite_events_recurrence 
        ON calendar_events(user_id, recurrence_type) 
        WHERE recurrence_type IS NOT NULL;
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS event_completions (
          id TEXT PRIMARY KEY,
          event_id TEXT NOT NULL REFERENCES calendar_events(id) ON DELETE CASCADE,
          completed_date TEXT NOT NULL,
          created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
          UNIQUE(event_id, completed_date)
        );
      ''');

      await db.execute(
        'CREATE INDEX IF NOT EXISTS idx_sqlite_completions_event_id ON event_completions(event_id);',
      );
      await db.execute(
        'CREATE INDEX IF NOT EXISTS idx_sqlite_completions_event_date ON event_completions(event_id, completed_date);',
      );
      await db.execute(
        'CREATE INDEX IF NOT EXISTS idx_sqlite_completions_date ON event_completions(completed_date);',
      );
    }
  }

  /// สร้างตารางทั้งหมดตามสเปก `sqlite_local_schema.sql`
  Future<void> _createTables(Database db) async {
    // 1. ตาราง local_pending_changes (Outbox Queue สำหรับ Sync)
    await db.execute('''
      CREATE TABLE IF NOT EXISTS local_pending_changes (
        id TEXT PRIMARY KEY,
        table_name TEXT NOT NULL,
        record_id TEXT NOT NULL,
        action TEXT NOT NULL CHECK (action IN ('INSERT', 'UPDATE', 'DELETE')),
        payload_json TEXT,
        created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now'))
      );
    ''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_local_pending_created ON local_pending_changes(created_at);',
    );

    // 2. ตาราง profiles
    await db.execute('''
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
    ''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_sqlite_profiles_sync ON profiles(updated_at);',
    );

    // 3. ตาราง calendars (หิ้งปฏิทิน)
    await db.execute('''
      CREATE TABLE IF NOT EXISTS calendars (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        title TEXT NOT NULL,
        style TEXT NOT NULL DEFAULT 'basic1',
        header_color TEXT NOT NULL DEFAULT '#E07A5F',
        custom_stand_svg TEXT,
        order_index INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
        updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now'))
      );
    ''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_sqlite_calendars_user_id ON calendars(user_id);',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_sqlite_calendars_order ON calendars(user_id, order_index);',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_sqlite_calendars_sync ON calendars(updated_at);',
    );

    // 4. ตาราง calendar_events (กิจกรรมประจำวัน)
    await db.execute('''
      CREATE TABLE IF NOT EXISTS calendar_events (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        calendar_id TEXT NOT NULL,
        title TEXT NOT NULL,
        description TEXT,
        event_date TEXT NOT NULL,
        start_time TEXT,
        end_time TEXT,
        is_all_day INTEGER NOT NULL DEFAULT 0,
        is_completed INTEGER NOT NULL DEFAULT 0,
        category TEXT,
        icon TEXT,
        color TEXT NOT NULL DEFAULT '#E07A5F',
        recurrence_type TEXT,
        recurrence_end_type TEXT,
        recurrence_count INTEGER,
        recurrence_until TEXT,
        created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
        updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now'))
      );
    ''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_sqlite_events_user_date ON calendar_events(user_id, event_date);',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_sqlite_events_cal_date ON calendar_events(calendar_id, event_date);',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_sqlite_events_sync ON calendar_events(updated_at);',
    );
    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_sqlite_events_recurrence 
      ON calendar_events(user_id, recurrence_type) 
      WHERE recurrence_type IS NOT NULL;
    ''');

    // 5. ตาราง event_completions (ประวัติการติ๊กเสร็จของกิจกรรมทำซ้ำ)
    await db.execute('''
      CREATE TABLE IF NOT EXISTS event_completions (
        id TEXT PRIMARY KEY,
        event_id TEXT NOT NULL REFERENCES calendar_events(id) ON DELETE CASCADE,
        completed_date TEXT NOT NULL,
        created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
        UNIQUE(event_id, completed_date)
      );
    ''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_sqlite_completions_event_id ON event_completions(event_id);',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_sqlite_completions_event_date ON event_completions(event_id, completed_date);',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_sqlite_completions_date ON event_completions(completed_date);',
    );

    // 6. ตาราง focus_elements (กระดานไดอารี่ประจำวัน)
    await db.execute('''
      CREATE TABLE IF NOT EXISTS focus_elements (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        element_type TEXT NOT NULL,
        target_date TEXT NOT NULL,
        center_x REAL NOT NULL DEFAULT 160.0,
        center_y REAL NOT NULL DEFAULT 140.0,
        width REAL NOT NULL DEFAULT 150.0,
        content TEXT,
        color TEXT,
        icon_or_asset TEXT,
        created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
        updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now'))
      );
    ''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_sqlite_focus_user_date ON focus_elements(user_id, target_date);',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_sqlite_focus_sync ON focus_elements(updated_at);',
    );

    // 7. ตาราง subscription_plans (แพ็กเกจสมาชิก)
    await db.execute('''
      CREATE TABLE IF NOT EXISTS subscription_plans (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        price REAL NOT NULL DEFAULT 0.0,
        currency TEXT NOT NULL DEFAULT 'THB',
        billing_cycle TEXT NOT NULL DEFAULT 'monthly',
        max_calendars INTEGER NOT NULL DEFAULT 2,
        max_diary_chars INTEGER NOT NULL DEFAULT 200,
        max_diary_images INTEGER NOT NULL DEFAULT 1,
        can_share_unlimited INTEGER NOT NULL DEFAULT 0,
        is_active INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now'))
      );
    ''');

    // 8. ตาราง user_subscriptions (สถานะสมาชิกของผู้ใช้)
    await db.execute('''
      CREATE TABLE IF NOT EXISTS user_subscriptions (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        plan_id TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'active',
        starts_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
        expires_at TEXT,
        payment_provider TEXT,
        provider_order_id TEXT,
        created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
        updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now'))
      );
    ''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_sqlite_user_subs_user ON user_subscriptions(user_id);',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_sqlite_user_subs_active ON user_subscriptions(user_id, status);',
    );

    // เตรียมปฏิทินเริ่มต้น "ปฏิทินทั่วไป 📅" หากยังไม่มีในระบบ
    final defaultCalId = const Uuid().v4();
    await db.insert('calendars', {
      'id': defaultCalId,
      'user_id': 'local_user',
      'title': 'ปฏิทินทั่วไป 📅',
      'style': 'basic1',
      'header_color': '#E07A5F',
      'order_index': 0,
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  /// ล้างข้อมูลทั้งหมดในเครื่อง (สำหรับทดสอบหรือ Logout)
  Future<void> clearAll() async {
    final db = await database;
    await db.delete('local_pending_changes');
    await db.delete('event_completions');
    await db.delete('calendar_events');
    await db.delete('calendars');
    await db.delete('focus_elements');
    await db.delete('user_subscriptions');
    await db.delete('profiles');
  }
}
