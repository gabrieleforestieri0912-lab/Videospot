-- =========================================================================
-- Videospot: drop the Stripe leftovers and enforce the Plus limit on the
-- server.
--
-- Run AFTER 20261207120000_revenuecat_pricing.sql. Idempotent: safe to run
-- more than once.
-- =========================================================================


-- 1. Subscription columns: protection without subscription_expiry ---------
-- Same trigger as the previous migration, minus the column dropped below.
-- Recreated here so a database that already ran the earlier version keeps
-- working once subscription_expiry is gone.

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
    NEW.current_period_end := NULL;
    NEW.subscription_product_id := NULL;
    NEW.subscription_store := NULL;
    NEW.subscription_period_type := NULL;
    NEW.subscription_will_renew := NULL;
    NEW.subscription_billing_issue := FALSE;
    NEW.subscription_updated_at := NULL;
  ELSE
    NEW.subscription_type := OLD.subscription_type;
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


-- 2. Drop Stripe and the duplicate expiry column --------------------------
-- current_period_end is the only expiry the app and is_plus() read. Copy
-- any value that exists only in subscription_expiry before dropping it.

DO $$
BEGIN
  IF EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema = 'public' AND table_name = 'users'
      AND column_name = 'subscription_expiry'
  ) THEN
    UPDATE public.users
       SET current_period_end = subscription_expiry
     WHERE current_period_end IS NULL
       AND subscription_expiry IS NOT NULL;
  END IF;
END;
$$;

ALTER TABLE public.users
  DROP COLUMN IF EXISTS stripe_customer_id,
  DROP COLUMN IF EXISTS stripe_subscription_id,
  DROP COLUMN IF EXISTS subscription_expiry;


-- 3. Plus limit on the server ---------------------------------------------
-- Channel import fetches from YouTube on the device, so the database
-- cannot tell a channel import from many single imports. What it can
-- enforce is the effect: a free account adds at most
-- free_videos_per_hour() videos to its library in any rolling hour, so a
-- modified app cannot bulk-import. Plus accounts have no limit. Edit the
-- number in free_videos_per_hour() to change it.

CREATE OR REPLACE FUNCTION public.free_videos_per_hour()
RETURNS INT
LANGUAGE sql
IMMUTABLE
AS $$ SELECT 10 $$;

-- The limit counts rows by created_at, so a client must not be able to
-- backdate it.
CREATE OR REPLACE FUNCTION public.protect_user_videos_created_at()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  IF coalesce(auth.role(), '') NOT IN ('authenticated', 'anon') THEN
    RETURN NEW;
  END IF;
  IF TG_OP = 'INSERT' THEN
    NEW.created_at := NOW();
  ELSE
    NEW.created_at := OLD.created_at;
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS user_videos_protect_created_at ON public.user_videos;
CREATE TRIGGER user_videos_protect_created_at
  BEFORE INSERT OR UPDATE ON public.user_videos
  FOR EACH ROW EXECUTE FUNCTION public.protect_user_videos_created_at();

-- AFTER INSERT, not BEFORE: an upsert that only updates an existing row
-- (progress, favourites) does not fire it, so playback is never blocked.
CREATE OR REPLACE FUNCTION public.enforce_free_video_limit()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  added INT;
BEGIN
  IF auth.uid() IS NULL OR public.is_plus() THEN
    RETURN NULL;
  END IF;

  SELECT count(*) INTO added
    FROM public.user_videos
   WHERE user_id = NEW.user_id
     AND created_at > NOW() - INTERVAL '1 hour';

  IF added > public.free_videos_per_hour() THEN
    RAISE EXCEPTION 'free_video_limit'
      USING ERRCODE = 'P0001',
            DETAIL = format('Free accounts can add %s videos per hour.',
                            public.free_videos_per_hour()),
            HINT = 'Upgrade to Plus to import whole channels.';
  END IF;
  RETURN NULL;
END;
$$;

DROP TRIGGER IF EXISTS user_videos_free_limit ON public.user_videos;
CREATE TRIGGER user_videos_free_limit
  AFTER INSERT ON public.user_videos
  FOR EACH ROW EXECUTE FUNCTION public.enforce_free_video_limit();

-- Lets the app show how many free additions are left this hour.
-- NULL means no limit (Plus).
CREATE OR REPLACE FUNCTION public.free_videos_left()
RETURNS INT
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT CASE
    WHEN auth.uid() IS NULL OR public.is_plus() THEN NULL
    ELSE greatest(0, public.free_videos_per_hour() - (
      SELECT count(*)::INT FROM public.user_videos
       WHERE user_id = auth.uid()
         AND created_at > NOW() - INTERVAL '1 hour'))
  END;
$$;

REVOKE ALL ON FUNCTION public.free_videos_left() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.free_videos_left() TO authenticated;


-- 4. Plan features: say what the limit means -----------------------------
-- Same text as the seed in the previous migration, for a database that
-- ran its earlier version.

UPDATE public.subscription_plans
   SET features = ARRAY['Riproduzione in background',
                        'Comandi sulla schermata di blocco',
                        'Playlist e preferiti',
                        'Fino a 10 video nuovi all’ora']
 WHERE plan_key = 'free';

UPDATE public.subscription_plans
   SET features = ARRAY['Importa tutti i video di un canale in un tocco',
                        'Aggiungi video senza limiti',
                        'Sostieni lo sviluppo di nuove funzioni']
 WHERE plan_key IN ('plus_monthly', 'plus_yearly');
