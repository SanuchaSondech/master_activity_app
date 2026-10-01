-- ==============================================================================
-- Local SQLite Schema: sqlite_local_schema.sql
-- Description: Offline-First Local Database Schema for MasterActivityApp (Flutter)
-- Parity: 1:1 match with Supabase PostgreSQL Schema (doc/DataBase/erd)
-- Author: Database & Backend Engineer Agent
-- Review Status: Approved by Reviewer (05) on 2026-09-03
-- ==============================================================================

PRAGMA foreign_keys = ON;

-- ==============================================================================
-- 1. LOCAL_PENDING_CHANGES (Local-Only Change Log for Offline Sync)
-- ==============================================================================
CREATE TABLE IF NOT EXISTS local_pending_changes (
  id TEXT PRIMARY KEY,
  table_name TEXT NOT NULL,
  record_id TEXT NOT NULL,
  action TEXT NOT NULL CHECK (action IN ('INSERT', 'UPDATE', 'DELETE')),
  payload_json TEXT,
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now'))
);

CREATE INDEX IF NOT EXISTS idx_local_pending_created ON local_pending_changes(created_at);

-- ==============================================================================
-- 2. PROFILES TABLE (Cached User Profile)
-- ==============================================================================
CREATE TABLE IF NOT EXISTS profiles (
  id TEXT PRIMARY KEY, -- auth.users.id
  display_name TEXT,
  avatar_url TEXT,
  timezone TEXT NOT NULL DEFAULT 'Asia/Bangkok',
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
  updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now'))
);

CREATE INDEX IF NOT EXISTS idx_sqlite_profiles_sync ON profiles(updated_at);

-- ==============================================================================
-- 3. SUBSCRIPTION_PLANS & USER_SUBSCRIPTIONS (Cached Plan Status)
-- ==============================================================================
CREATE TABLE IF NOT EXISTS subscription_plans (
  id TEXT PRIMARY KEY, -- free, pro_monthly, pro_yearly, lifetime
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

CREATE TABLE IF NOT EXISTS user_subscriptions (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  plan_id TEXT NOT NULL REFERENCES subscription_plans(id),
  status TEXT NOT NULL DEFAULT 'active',
  starts_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
  expires_at TEXT,
  payment_provider TEXT,
  provider_order_id TEXT,
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
  updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now'))
);

CREATE INDEX IF NOT EXISTS idx_sqlite_user_subs_user ON user_subscriptions(user_id);
CREATE INDEX IF NOT EXISTS idx_sqlite_user_subs_active ON user_subscriptions(user_id, status);

-- ==============================================================================
-- 4. CALENDARS TABLE (Shelf Calendars)
-- ==============================================================================
CREATE TABLE IF NOT EXISTS calendars (
  id TEXT PRIMARY KEY, -- Client-Generated UUID (const Uuid().v4())
  user_id TEXT NOT NULL REFERENCES profiles(id) ON DELETE CASCADE, -- Supabase.instance.auth.currentUser!.id
  title TEXT NOT NULL,
  style TEXT NOT NULL DEFAULT 'basic1',
  header_color TEXT NOT NULL DEFAULT '#E07A5F',
  custom_stand_svg TEXT,
  order_index INTEGER NOT NULL DEFAULT 0,
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
  updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now'))
);

CREATE INDEX IF NOT EXISTS idx_sqlite_calendars_user_id ON calendars(user_id);
CREATE INDEX IF NOT EXISTS idx_sqlite_calendars_order ON calendars(user_id, order_index);
CREATE INDEX IF NOT EXISTS idx_sqlite_calendars_sync ON calendars(updated_at);

-- ==============================================================================
-- 5. CALENDAR_EVENTS TABLE (Daily Events & Tasks)
-- ==============================================================================
CREATE TABLE IF NOT EXISTS calendar_events (
  id TEXT PRIMARY KEY, -- Client-Generated UUID (const Uuid().v4())
  user_id TEXT NOT NULL REFERENCES profiles(id) ON DELETE CASCADE, -- Supabase.instance.auth.currentUser!.id
  calendar_id TEXT NOT NULL REFERENCES calendars(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  description TEXT,
  event_date TEXT NOT NULL, -- Format: YYYY-MM-DD
  start_time TEXT, -- Format: HH:mm:ss or HH:mm
  end_time TEXT, -- Format: HH:mm:ss or HH:mm
  is_all_day INTEGER NOT NULL DEFAULT 0,
  is_completed INTEGER NOT NULL DEFAULT 0,
  category TEXT,
  icon TEXT,
  color TEXT NOT NULL DEFAULT '#E07A5F',
  recurrence_type TEXT, -- none | daily | weekly | monthly | yearly
  recurrence_end_type TEXT, -- forever | count | until_date
  recurrence_count INTEGER,
  recurrence_until TEXT, -- Format: YYYY-MM-DD
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
  updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now'))
);

CREATE INDEX IF NOT EXISTS idx_sqlite_events_user_date ON calendar_events(user_id, event_date);
CREATE INDEX IF NOT EXISTS idx_sqlite_events_cal_date ON calendar_events(calendar_id, event_date);
CREATE INDEX IF NOT EXISTS idx_sqlite_events_sync ON calendar_events(updated_at);
CREATE INDEX IF NOT EXISTS idx_sqlite_events_recurrence ON calendar_events(user_id, recurrence_type) WHERE recurrence_type IS NOT NULL;

-- ==============================================================================
-- 6. EVENT_COMPLETIONS TABLE (Daily Completion for Recurring Events)
-- ==============================================================================
CREATE TABLE IF NOT EXISTS event_completions (
  id TEXT PRIMARY KEY, -- Deterministic UUIDv5 (from event_id + completed_date)
  event_id TEXT NOT NULL REFERENCES calendar_events(id) ON DELETE CASCADE,
  completed_date TEXT NOT NULL, -- Format: YYYY-MM-DD
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
  UNIQUE(event_id, completed_date)
);

CREATE INDEX IF NOT EXISTS idx_sqlite_completions_event_id ON event_completions(event_id);
CREATE INDEX IF NOT EXISTS idx_sqlite_completions_event_date ON event_completions(event_id, completed_date);
CREATE INDEX IF NOT EXISTS idx_sqlite_completions_date ON event_completions(completed_date);


-- ==============================================================================
-- 7. FOCUS_ELEMENTS TABLE (Daily Focus Canvas: Post-it, Pins, Stickers)
-- ==============================================================================
CREATE TABLE IF NOT EXISTS focus_elements (
  id TEXT PRIMARY KEY, -- Client-Generated UUID (const Uuid().v4())
  user_id TEXT NOT NULL REFERENCES profiles(id) ON DELETE CASCADE, -- Supabase.instance.auth.currentUser!.id
  element_type TEXT NOT NULL, -- postit | pin | sticker
  target_date TEXT NOT NULL, -- Format: YYYY-MM-DD
  center_x REAL NOT NULL DEFAULT 160.0,
  center_y REAL NOT NULL DEFAULT 140.0,
  width REAL NOT NULL DEFAULT 150.0,
  content TEXT,
  color TEXT,
  icon_or_asset TEXT,
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
  updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now'))
);

CREATE INDEX IF NOT EXISTS idx_sqlite_focus_user_date ON focus_elements(user_id, target_date);
CREATE INDEX IF NOT EXISTS idx_sqlite_focus_sync ON focus_elements(updated_at);
