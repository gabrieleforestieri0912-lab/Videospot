-- VideoSpot Database Schema (unified)

-- Users table (managed alongside Supabase Auth)
CREATE TABLE users (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email TEXT NOT NULL,
  name TEXT NOT NULL,
  avatar TEXT,
  subscription_type TEXT NOT NULL DEFAULT 'free' CHECK (subscription_type IN ('free', 'premium')),
  subscription_expiry TIMESTAMPTZ,
  stripe_customer_id TEXT,
  stripe_subscription_id TEXT,
  current_period_end TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Videos table (YouTube video metadata)
CREATE TABLE videos (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  youtube_id TEXT NOT NULL UNIQUE,
  title TEXT NOT NULL,
  channel_name TEXT NOT NULL,
  channel_id TEXT,
  thumbnail_url TEXT NOT NULL,
  duration INTEGER NOT NULL,
  description TEXT NOT NULL DEFAULT '',
  view_count INTEGER NOT NULL DEFAULT 0,
  like_count INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- User-Video junction (library + progress)
CREATE TABLE user_videos (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  video_id UUID NOT NULL REFERENCES videos(id) ON DELETE CASCADE,
  progress_position DOUBLE PRECISION NOT NULL DEFAULT 0,
  progress_duration DOUBLE PRECISION NOT NULL DEFAULT 0,
  last_played TIMESTAMPTZ,
  completed BOOLEAN NOT NULL DEFAULT false,
  play_count INTEGER NOT NULL DEFAULT 0,
  total_watch_time DOUBLE PRECISION NOT NULL DEFAULT 0,
  is_favorite BOOLEAN NOT NULL DEFAULT false,
  watch_later BOOLEAN NOT NULL DEFAULT false,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (user_id, video_id)
);

-- Playlists
CREATE TABLE playlists (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  description TEXT NOT NULL DEFAULT '',
  is_public BOOLEAN NOT NULL DEFAULT false,
  thumbnail TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Playlist-Video junction (ordered)
CREATE TABLE playlist_videos (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  playlist_id UUID NOT NULL REFERENCES playlists(id) ON DELETE CASCADE,
  video_id UUID NOT NULL REFERENCES videos(id) ON DELETE CASCADE,
  position INTEGER NOT NULL,
  added_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (playlist_id, video_id)
);

-- Subscription plans (reference data)
CREATE TABLE subscription_plans (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  price DOUBLE PRECISION NOT NULL,
  currency TEXT NOT NULL DEFAULT 'EUR',
  interval TEXT NOT NULL DEFAULT 'month',
  features TEXT[] NOT NULL DEFAULT '{}',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Feedback
CREATE TABLE feedback (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES users(id) ON DELETE SET NULL,
  name TEXT,
  email TEXT,
  message TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Indexes
CREATE INDEX idx_videos_youtube_id ON videos(youtube_id);
CREATE INDEX idx_videos_title_search ON videos USING gin(to_tsvector('english', title));
CREATE INDEX idx_user_videos_user_id ON user_videos(user_id);
CREATE INDEX idx_user_videos_last_played ON user_videos(last_played DESC);
CREATE INDEX idx_playlists_user_id ON playlists(user_id);
CREATE INDEX idx_playlist_videos_playlist_id ON playlist_videos(playlist_id);

-- Auto-update updated_at
CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER users_updated_at BEFORE UPDATE ON users
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER user_videos_updated_at BEFORE UPDATE ON user_videos
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER playlists_updated_at BEFORE UPDATE ON playlists
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

-- Row Level Security
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE videos ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_videos ENABLE ROW LEVEL SECURITY;
ALTER TABLE playlists ENABLE ROW LEVEL SECURITY;
ALTER TABLE playlist_videos ENABLE ROW LEVEL SECURITY;
ALTER TABLE subscription_plans ENABLE ROW LEVEL SECURITY;
ALTER TABLE feedback ENABLE ROW LEVEL SECURITY;

-- Policies: users
CREATE POLICY users_policy ON users
  FOR ALL USING (id = auth.uid());

-- Policies: videos (shared catalog)
CREATE POLICY videos_select_policy ON videos
  FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY videos_insert_policy ON videos
  FOR INSERT WITH CHECK (auth.role() = 'authenticated');

CREATE POLICY videos_update_policy ON videos
  FOR UPDATE USING (auth.role() = 'authenticated')
  WITH CHECK (auth.role() = 'authenticated');

-- Policies: user_videos
CREATE POLICY user_videos_policy ON user_videos
  FOR ALL USING (user_id = auth.uid());

-- Policies: playlists
CREATE POLICY playlists_policy ON playlists
  FOR ALL USING (user_id = auth.uid());

-- Policies: playlist_videos (via playlist ownership)
CREATE POLICY playlist_videos_policy ON playlist_videos
  FOR ALL USING (
    EXISTS (
      SELECT 1 FROM playlists
      WHERE playlists.id = playlist_videos.playlist_id
      AND playlists.user_id = auth.uid()
    )
  );

-- Policies: subscription_plans
CREATE POLICY subscription_plans_policy ON subscription_plans
  FOR SELECT USING (auth.role() = 'authenticated');

-- Policies: feedback (insert only for authenticated users)
CREATE POLICY feedback_insert_policy ON feedback
  FOR INSERT WITH CHECK (auth.uid() = user_id);

-- Pricing, subscriptions and account deletion.
-- Same content as supabase/migrations/20261207120000_revenuecat_pricing.sql:
-- on an existing database, run that file instead of this one.

-- =========================================================================
-- Videospot: pricing and subscriptions with RevenueCat
--
-- Idempotent: safe on the existing database and safe to run more than once.
-- Run it in the Supabase SQL editor (or `supabase db push`).
--
-- How the pieces fit:
--   app ──purchase──► Google Play / App Store ──► RevenueCat
--   RevenueCat ──webhook──► Edge Function revenuecat-webhook ──► users.*
--   app ──after purchase──► Edge Function revenuecat-sync ──► users.*
-- The users row is the source of truth for what a user may do; only the
-- Edge Functions (service role) can change the subscription columns.
-- =========================================================================


-- 1. Plans ----------------------------------------------------------------
-- One row per purchasable package. `rc_package_id` matches the package in
-- the RevenueCat offering; the product ids must match what you create in
-- Play Console and App Store Connect. `price` is a fallback: the paywall
-- shows the store's localized price whenever the store answers.

ALTER TABLE subscription_plans
  ADD COLUMN IF NOT EXISTS plan_key TEXT,
  ADD COLUMN IF NOT EXISTS entitlement TEXT,
  ADD COLUMN IF NOT EXISTS rc_package_id TEXT,
  ADD COLUMN IF NOT EXISTS play_product_id TEXT,
  ADD COLUMN IF NOT EXISTS app_store_product_id TEXT,
  ADD COLUMN IF NOT EXISTS sort_order INT NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS is_active BOOLEAN NOT NULL DEFAULT TRUE;

-- Old seed rows have no key: replace them with the keyed rows below.
DELETE FROM subscription_plans WHERE plan_key IS NULL;

CREATE UNIQUE INDEX IF NOT EXISTS subscription_plans_plan_key_idx
  ON subscription_plans (plan_key);

INSERT INTO subscription_plans
  (plan_key, name, price, currency, interval, entitlement, rc_package_id,
   play_product_id, app_store_product_id, sort_order, is_active, features)
VALUES
  ('free', 'Free', 0, 'EUR', 'month', NULL, NULL, NULL, NULL, 0, TRUE,
   ARRAY['Riproduzione in background',
         'Comandi sulla schermata di blocco',
         'Playlist e preferiti']),
  ('plus_monthly', 'Plus', 4.99, 'EUR', 'month', 'plus', '$rc_monthly',
   'plus:monthly', 'videospot_plus_monthly', 20, TRUE,
   ARRAY['Importa tutti i video di un canale in un tocco',
         'Nessuna pubblicità, mai',
         'Sostieni lo sviluppo di nuove funzioni']),
  ('plus_yearly', 'Plus', 39.99, 'EUR', 'year', 'plus', '$rc_annual',
   'plus:yearly', 'videospot_plus_yearly', 10, TRUE,
   ARRAY['Importa tutti i video di un canale in un tocco',
         'Nessuna pubblicità, mai',
         'Sostieni lo sviluppo di nuove funzioni'])
ON CONFLICT (plan_key) DO UPDATE SET
  name = EXCLUDED.name,
  price = EXCLUDED.price,
  currency = EXCLUDED.currency,
  interval = EXCLUDED.interval,
  entitlement = EXCLUDED.entitlement,
  rc_package_id = EXCLUDED.rc_package_id,
  play_product_id = EXCLUDED.play_product_id,
  app_store_product_id = EXCLUDED.app_store_product_id,
  sort_order = EXCLUDED.sort_order,
  is_active = EXCLUDED.is_active,
  features = EXCLUDED.features;


-- 2. Subscription state on the user ---------------------------------------
-- subscription_type ('free' | 'premium') and current_period_end already
-- exist; these columns add what the app needs to explain the state.

ALTER TABLE users
  ADD COLUMN IF NOT EXISTS subscription_product_id TEXT,
  ADD COLUMN IF NOT EXISTS subscription_store TEXT,          -- play_store, app_store, stripe, promotional…
  ADD COLUMN IF NOT EXISTS subscription_period_type TEXT,    -- normal, trial, intro
  ADD COLUMN IF NOT EXISTS subscription_will_renew BOOLEAN,
  ADD COLUMN IF NOT EXISTS subscription_billing_issue BOOLEAN NOT NULL DEFAULT FALSE,
  ADD COLUMN IF NOT EXISTS subscription_updated_at TIMESTAMPTZ;


-- 3. Only the server may change subscription columns ----------------------
-- The users policy lets each user update their own row, which until now
-- included subscription_type: anyone could make themselves premium from
-- the client. This trigger keeps those columns unchanged for requests made
-- with a user's token; the service role (Edge Functions) and the SQL
-- editor are not affected.

CREATE OR REPLACE FUNCTION public.protect_subscription_columns()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  IF coalesce(auth.role(), '') NOT IN ('authenticated', 'anon') THEN
    RETURN NEW;
  END IF;

  IF TG_OP = 'INSERT' THEN
    NEW.subscription_type := 'free';
    NEW.subscription_expiry := NULL;
    NEW.current_period_end := NULL;
    NEW.subscription_product_id := NULL;
    NEW.subscription_store := NULL;
    NEW.subscription_period_type := NULL;
    NEW.subscription_will_renew := NULL;
    NEW.subscription_billing_issue := FALSE;
    NEW.subscription_updated_at := NULL;
  ELSE
    NEW.subscription_type := OLD.subscription_type;
    NEW.subscription_expiry := OLD.subscription_expiry;
    NEW.current_period_end := OLD.current_period_end;
    NEW.subscription_product_id := OLD.subscription_product_id;
    NEW.subscription_store := OLD.subscription_store;
    NEW.subscription_period_type := OLD.subscription_period_type;
    NEW.subscription_will_renew := OLD.subscription_will_renew;
    NEW.subscription_billing_issue := OLD.subscription_billing_issue;
    NEW.subscription_updated_at := OLD.subscription_updated_at;
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS users_protect_subscription ON users;
CREATE TRIGGER users_protect_subscription
  BEFORE INSERT OR UPDATE ON users
  FOR EACH ROW EXECUTE FUNCTION public.protect_subscription_columns();


-- 4. Webhook log ----------------------------------------------------------
-- Every RevenueCat event, once (the event id is the key, so retries are
-- ignored). Useful for support and for rebuilding state. No policies: only
-- the service role can read or write it.

CREATE TABLE IF NOT EXISTS subscription_events (
  id TEXT PRIMARY KEY,
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  app_user_id TEXT,
  type TEXT NOT NULL,
  product_id TEXT,
  store TEXT,
  environment TEXT,
  payload JSONB NOT NULL,
  received_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE subscription_events ENABLE ROW LEVEL SECURITY;

CREATE INDEX IF NOT EXISTS subscription_events_user_idx
  ON subscription_events (user_id, received_at DESC);


-- 5. Checking Plus from SQL -----------------------------------------------
-- `SELECT is_plus();` for the calling user. Use it in RLS policies or Edge
-- Functions to gate paid features on the server. A NULL period end means a
-- non-expiring grant (lifetime or promotional).

CREATE OR REPLACE FUNCTION public.is_plus()
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1 FROM users
    WHERE id = auth.uid()
      AND subscription_type = 'premium'
      AND (current_period_end IS NULL OR current_period_end > NOW())
  );
$$;

REVOKE ALL ON FUNCTION public.is_plus() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.is_plus() TO authenticated;


-- 6. In-app account deletion ----------------------------------------------
-- Required by the App Store and Google Play. Deletes only the caller.
-- It does not cancel a store subscription: the app tells the user to
-- cancel it from the store first.

CREATE OR REPLACE FUNCTION public.delete_my_account()
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF auth.uid() IS NULL THEN
    RAISE EXCEPTION 'not authenticated';
  END IF;
  DELETE FROM public.users WHERE id = auth.uid();
  DELETE FROM auth.users WHERE id = auth.uid();
END;
$$;

REVOKE ALL ON FUNCTION public.delete_my_account() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.delete_my_account() TO authenticated;
