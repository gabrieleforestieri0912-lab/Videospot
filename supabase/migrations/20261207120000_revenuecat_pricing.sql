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
