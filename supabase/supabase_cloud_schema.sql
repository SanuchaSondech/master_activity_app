-- ==============================================================================
-- Cloud Database Schema: supabase_cloud_schema.sql
-- Description: Master Cloud Schema for Authentication, Profiles,
--              Subscription Plans, Calendars (Shelf), Calendar Events,
--              Focus Canvas Elements, and Server Deleted Records (Tombstones).
-- Architecture: Offline-First Support (Client-Generated UUID, Delta Sync, Zero-Bloat)
-- Platform: Supabase PostgreSQL (Triggers, Functions, RLS Policies, Indexes)
-- ==============================================================================

-- 1. EXTENSIONS
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ==============================================================================
-- 2. TYPE-SAFE FIXED SYSTEM ENUMS
-- ==============================================================================

DO $$ BEGIN
  CREATE TYPE public.billing_cycle AS ENUM ('monthly', 'yearly', 'lifetime');
EXCEPTION
  WHEN duplicate_object THEN null;
END $$;

DO $$ BEGIN
  CREATE TYPE public.subscription_status AS ENUM ('active', 'trialing', 'canceled', 'expired', 'past_due');
EXCEPTION
  WHEN duplicate_object THEN null;
END $$;

DO $$ BEGIN
  CREATE TYPE public.payment_provider AS ENUM ('google_play', 'apple_appstore', 'promptpay', 'stripe');
EXCEPTION
  WHEN duplicate_object THEN null;
END $$;

DO $$ BEGIN
  CREATE TYPE public.sync_action AS ENUM ('INSERT', 'UPDATE', 'DELETE');
EXCEPTION
  WHEN duplicate_object THEN null;
END $$;

-- ==============================================================================
-- 3. HELPER FUNCTIONS & TRIGGERS
-- ==============================================================================

-- Function: update updated_at timestamp automatically on record change
CREATE OR REPLACE FUNCTION public.handle_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = timezone('utc', now());
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ==============================================================================
-- 4. PROFILES TABLE (Linked with Supabase Auth: auth.users)
-- ==============================================================================
CREATE TABLE IF NOT EXISTS public.profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  display_name TEXT,
  avatar_url TEXT,
  timezone TEXT NOT NULL DEFAULT 'Asia/Bangkok',
  created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc', now()),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc', now())
);

CREATE TRIGGER trg_profiles_updated_at
  BEFORE UPDATE ON public.profiles
  FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

-- ==============================================================================
-- 5. SUBSCRIPTION PLANS & USER SUBSCRIPTIONS
-- ==============================================================================

-- Master table for subscription tiers
CREATE TABLE IF NOT EXISTS public.subscription_plans (
  id VARCHAR(50) PRIMARY KEY,
  name TEXT NOT NULL,
  price NUMERIC(10,2) NOT NULL DEFAULT 0.00,
  currency VARCHAR(3) NOT NULL DEFAULT 'THB',
  billing_cycle public.billing_cycle NOT NULL DEFAULT 'monthly',
  max_calendars INT NOT NULL DEFAULT 2, -- (-1 means unlimited)
  max_diary_chars INT NOT NULL DEFAULT 200,
  max_diary_images INT NOT NULL DEFAULT 1,
  can_share_unlimited BOOLEAN NOT NULL DEFAULT false,
  is_active BOOLEAN NOT NULL DEFAULT true,
  created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc', now())
);

-- Seed initial Free Plan
INSERT INTO public.subscription_plans (
  id, name, price, currency, billing_cycle, max_calendars, max_diary_chars, max_diary_images, can_share_unlimited, is_active
) VALUES (
  'free', 'ฟรีเริ่มต้น', 0.00, 'THB', 'lifetime', 2, 200, 1, false, true
) ON CONFLICT (id) DO NOTHING;

-- Seed initial Pro Monthly Plan (V1.0 Roadmap)
INSERT INTO public.subscription_plans (
  id, name, price, currency, billing_cycle, max_calendars, max_diary_chars, max_diary_images, can_share_unlimited, is_active
) VALUES (
  'pro_monthly', 'โปรรายเดือน', 69.00, 'THB', 'monthly', -1, -1, 5, true, true
) ON CONFLICT (id) DO NOTHING;

-- User Subscription Records
CREATE TABLE IF NOT EXISTS public.user_subscriptions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  plan_id VARCHAR(50) NOT NULL REFERENCES public.subscription_plans(id),
  status public.subscription_status NOT NULL DEFAULT 'active',
  starts_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc', now()),
  expires_at TIMESTAMPTZ NULL,
  payment_provider public.payment_provider NULL,
  provider_order_id TEXT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc', now()),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc', now())
);

CREATE TRIGGER trg_user_subscriptions_updated_at
  BEFORE UPDATE ON public.user_subscriptions
  FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

-- ==============================================================================
-- 6. CALENDARS TABLE (Calendar Shelf / หิ้งเล่มปฏิทิน)
-- ==============================================================================
CREATE TABLE IF NOT EXISTS public.calendars (
  id UUID PRIMARY KEY, -- Client-Generated UUID (Uuid().v4() from Flutter)
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE, -- auth.currentUser!.id
  title TEXT NOT NULL,
  style VARCHAR(50) NOT NULL DEFAULT 'basic1',
  header_color VARCHAR(9) NOT NULL DEFAULT '#E07A5F',
  custom_stand_svg TEXT NULL,
  order_index INT NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc', now()),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc', now())
);

CREATE TRIGGER trg_calendars_updated_at
  BEFORE UPDATE ON public.calendars
  FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

-- ==============================================================================
-- 7. CALENDAR_EVENTS TABLE (Daily Tasks & Schedule / กิจกรรมประจำวัน)
-- ==============================================================================
CREATE TABLE IF NOT EXISTS public.calendar_events (
  id UUID PRIMARY KEY, -- Client-Generated UUID (Uuid().v4() from Flutter)
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE, -- auth.currentUser!.id
  calendar_id UUID NOT NULL REFERENCES public.calendars(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  description TEXT NULL,
  event_date DATE NOT NULL, -- Flutter Model maps to 'event_date'
  start_time TIME WITHOUT TIME ZONE NULL,
  end_time TIME WITHOUT TIME ZONE NULL,
  is_all_day BOOLEAN NOT NULL DEFAULT false,
  is_completed BOOLEAN NOT NULL DEFAULT false,
  category TEXT NULL,
  icon TEXT NULL,
  color VARCHAR(9) NOT NULL DEFAULT '#E07A5F',
  recurrence_type VARCHAR(20) NULL,
  recurrence_end_type VARCHAR(20) NULL,
  recurrence_count INT NULL,
  recurrence_until DATE NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc', now()),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc', now())
);

CREATE TRIGGER trg_calendar_events_updated_at
  BEFORE UPDATE ON public.calendar_events
  FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

-- ==============================================================================
-- 8. EVENT_COMPLETIONS TABLE (Daily Completion for Recurring Events)
-- ==============================================================================
CREATE TABLE IF NOT EXISTS public.event_completions (
  id UUID PRIMARY KEY, -- Deterministic UUIDv5 (from event_id + completed_date)
  event_id UUID NOT NULL REFERENCES public.calendar_events(id) ON DELETE CASCADE,
  completed_date DATE NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc', now()),
  UNIQUE(event_id, completed_date)
);

-- ==============================================================================
-- 9. FOCUS_ELEMENTS TABLE (Post-it, Pins, Stickers on Daily Canvas)
-- ==============================================================================

CREATE TABLE IF NOT EXISTS public.focus_elements (
  id UUID PRIMARY KEY, -- Client-Generated UUID (Uuid().v4() from Flutter)
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE, -- auth.currentUser!.id
  element_type VARCHAR(50) NOT NULL, -- postit | pin | sticker (extensible)
  target_date DATE NOT NULL,
  center_x REAL NOT NULL DEFAULT 160.0,
  center_y REAL NOT NULL DEFAULT 140.0,
  width REAL NOT NULL DEFAULT 150.0,
  content TEXT NULL,
  color VARCHAR(9) NULL,
  icon_or_asset TEXT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc', now()),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc', now())
);

CREATE TRIGGER trg_focus_elements_updated_at
  BEFORE UPDATE ON public.focus_elements
  FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

-- ==============================================================================
-- 9. SERVER_DELETED_RECORDS (Tombstones Log on Cloud for Clean Delta Sync)
-- ==============================================================================
CREATE TABLE IF NOT EXISTS public.server_deleted_records (
  id BIGSERIAL PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  table_name VARCHAR(50) NOT NULL,
  record_id UUID NOT NULL,
  deleted_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc', now())
);

-- Trigger Function: Automatically write to server_deleted_records on row deletion
CREATE OR REPLACE FUNCTION public.log_server_deleted_record()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.server_deleted_records (user_id, table_name, record_id, deleted_at)
  VALUES (OLD.user_id, TG_TABLE_NAME::varchar, OLD.id, timezone('utc', now()));
  RETURN OLD;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER trg_log_delete_calendars
  AFTER DELETE ON public.calendars
  FOR EACH ROW EXECUTE FUNCTION public.log_server_deleted_record();

CREATE TRIGGER trg_log_delete_calendar_events
  AFTER DELETE ON public.calendar_events
  FOR EACH ROW EXECUTE FUNCTION public.log_server_deleted_record();

CREATE TRIGGER trg_log_delete_focus_elements
  AFTER DELETE ON public.focus_elements
  FOR EACH ROW EXECUTE FUNCTION public.log_server_deleted_record();

-- ==============================================================================
-- 10. AUTO-PROVISIONING USER PROFILE, PLAN & DEFAULT CALENDAR TRIGGER
-- ==============================================================================
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
DECLARE
  v_display_name TEXT;
  v_avatar_url TEXT;
  v_calendar_id UUID;
BEGIN
  -- Extract Google/OAuth metadata safely
  v_display_name := COALESCE(
    NEW.raw_user_meta_data->>'full_name',
    NEW.raw_user_meta_data->>'name',
    split_part(NEW.email, '@', 1),
    'ผู้ใช้งานใหม่'
  );
  v_avatar_url := NEW.raw_user_meta_data->>'avatar_url';

  -- 1. Create Profile
  INSERT INTO public.profiles (
    id, display_name, avatar_url, timezone
  ) VALUES (
    NEW.id, v_display_name, v_avatar_url, 'Asia/Bangkok'
  );

  -- 2. Assign Initial Free Subscription Plan
  INSERT INTO public.user_subscriptions (
    id, user_id, plan_id, status, starts_at
  ) VALUES (
    gen_random_uuid(), NEW.id, 'free', 'active', timezone('utc', now())
  );

  -- 3. Create Single Default Shelf Calendar (ปฏิทินทั่วไป 📅)
  v_calendar_id := gen_random_uuid();
  INSERT INTO public.calendars (
    id, user_id, title, style, header_color, order_index
  ) VALUES (
    v_calendar_id, NEW.id, 'ปฏิทินทั่วไป 📅', 'basic1', '#E07A5F', 0
  );

  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- ==============================================================================
-- 11. PERFORMANCE & DELTA SYNC INDEXES
-- ==============================================================================
-- Profiles
CREATE INDEX IF NOT EXISTS idx_profiles_sync ON public.profiles(updated_at);

-- User Subscriptions
CREATE INDEX IF NOT EXISTS idx_user_subs_user ON public.user_subscriptions(user_id);
CREATE INDEX IF NOT EXISTS idx_user_subs_active ON public.user_subscriptions(user_id, status);

-- Calendars
CREATE INDEX IF NOT EXISTS idx_calendars_user_id ON public.calendars(user_id);
CREATE INDEX IF NOT EXISTS idx_calendars_order ON public.calendars(user_id, order_index);
CREATE INDEX IF NOT EXISTS idx_calendars_sync ON public.calendars(user_id, updated_at);

-- Calendar Events (High Frequency Queries)
CREATE INDEX IF NOT EXISTS idx_events_user_date ON public.calendar_events(user_id, event_date);
CREATE INDEX IF NOT EXISTS idx_events_cal_date ON public.calendar_events(calendar_id, event_date);
CREATE INDEX IF NOT EXISTS idx_events_sync ON public.calendar_events(user_id, updated_at);
CREATE INDEX IF NOT EXISTS idx_cloud_events_recurrence ON public.calendar_events(user_id, recurrence_type) WHERE recurrence_type IS NOT NULL;

-- Event Completions (Recurring Event History)
CREATE INDEX IF NOT EXISTS idx_cloud_completions_event_id ON public.event_completions(event_id);
CREATE INDEX IF NOT EXISTS idx_cloud_completions_event_date ON public.event_completions(event_id, completed_date);
CREATE INDEX IF NOT EXISTS idx_cloud_completions_date ON public.event_completions(completed_date);

-- Focus Elements
CREATE INDEX IF NOT EXISTS idx_focus_user_date ON public.focus_elements(user_id, target_date);
CREATE INDEX IF NOT EXISTS idx_focus_sync ON public.focus_elements(user_id, updated_at);

-- Server Deleted Records (Pull sync query)
CREATE INDEX IF NOT EXISTS idx_server_deleted_sync ON public.server_deleted_records(user_id, deleted_at);


-- ==============================================================================
-- 12. ROW LEVEL SECURITY (RLS) POLICIES (Deny by default)
-- ==============================================================================
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.subscription_plans ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_subscriptions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.calendars ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.calendar_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.event_completions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.focus_elements ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.server_deleted_records ENABLE ROW LEVEL SECURITY;


-- Subscription Plans (Public read for authenticated users)
CREATE POLICY "Authenticated users can read subscription plans"
  ON public.subscription_plans FOR SELECT
  TO authenticated
  USING (true);

-- Profiles
CREATE POLICY "Users can view their own profile"
  ON public.profiles FOR SELECT
  USING (auth.uid() = id);

CREATE POLICY "Users can update their own profile"
  ON public.profiles FOR UPDATE
  USING (auth.uid() = id)
  WITH CHECK (auth.uid() = id);

-- User Subscriptions
CREATE POLICY "Users can view their own subscriptions"
  ON public.user_subscriptions FOR SELECT
  USING (auth.uid() = user_id);

-- Calendars
CREATE POLICY "Users can view their own calendars"
  ON public.calendars FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own calendars"
  ON public.calendars FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own calendars"
  ON public.calendars FOR UPDATE
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete their own calendars"
  ON public.calendars FOR DELETE
  USING (auth.uid() = user_id);

-- Calendar Events (Zero-JOIN fast RLS on SELECT/DELETE + Integrity check on INSERT/UPDATE)
CREATE POLICY "Users can view their own calendar events"
  ON public.calendar_events FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert events into their own calendars"
  ON public.calendar_events FOR INSERT
  WITH CHECK (
    auth.uid() = user_id
    AND EXISTS (
      SELECT 1 FROM public.calendars c
      WHERE c.id = calendar_id AND c.user_id = auth.uid()
    )
  );

CREATE POLICY "Users can update their own calendar events"
  ON public.calendar_events FOR UPDATE
  USING (auth.uid() = user_id)
  WITH CHECK (
    auth.uid() = user_id
    AND EXISTS (
      SELECT 1 FROM public.calendars c
      WHERE c.id = calendar_id AND c.user_id = auth.uid()
    )
  );

CREATE POLICY "Users can delete their own calendar events"
  ON public.calendar_events FOR DELETE
  USING (auth.uid() = user_id);

-- Event Completions (RLS validation through calendar_events.user_id)
CREATE POLICY "Users can manage completions of their own events"
  ON public.event_completions
  FOR ALL
  USING (
    EXISTS (
      SELECT 1 FROM public.calendar_events
      WHERE public.calendar_events.id = public.event_completions.event_id
        AND public.calendar_events.user_id = auth.uid()
    )
  );

-- Focus Elements

CREATE POLICY "Users can view their own focus canvas elements"
  ON public.focus_elements FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own focus canvas elements"
  ON public.focus_elements FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own focus canvas elements"
  ON public.focus_elements FOR UPDATE
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete their own focus canvas elements"
  ON public.focus_elements FOR DELETE
  USING (auth.uid() = user_id);

-- Server Deleted Records (Read-only for owner)
CREATE POLICY "Users can view their own deleted records log"
  ON public.server_deleted_records FOR SELECT
  USING (auth.uid() = user_id);
