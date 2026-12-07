// Shared RevenueCat → Supabase sync.
//
// RevenueCat is the source of truth for purchases. Rather than trusting the
// fields of a single webhook event (events can arrive late or out of order),
// every sync asks RevenueCat for the subscriber's current state and writes
// that to public.users.
//
// Secrets (set with `supabase secrets set`):
//   REVENUECAT_SECRET_API_KEY   RevenueCat secret API key (sk_…), v1 API
//   REVENUECAT_ENTITLEMENT_ID   optional, defaults to "plus"

import { createClient, SupabaseClient } from "jsr:@supabase/supabase-js@2";

export const ENTITLEMENT_ID =
  Deno.env.get("REVENUECAT_ENTITLEMENT_ID") ?? "plus";

const UUID =
  /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

/** App user ids are Supabase user ids; anonymous RevenueCat ids are not. */
export function isSupabaseUserId(id: unknown): id is string {
  return typeof id === "string" && UUID.test(id);
}

export function adminClient(): SupabaseClient {
  return createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
    { auth: { persistSession: false } },
  );
}

export type SubscriptionState = {
  subscription_type: "free" | "premium";
  current_period_end: string | null;
  subscription_product_id: string | null;
  subscription_store: string | null;
  subscription_period_type: string | null;
  subscription_will_renew: boolean | null;
  subscription_billing_issue: boolean;
  subscription_updated_at: string;
};

type RcEntitlement = {
  expires_date: string | null;
  grace_period_expires_date?: string | null;
  product_identifier: string;
};

type RcSubscription = {
  expires_date: string | null;
  store?: string;
  period_type?: string;
  unsubscribe_detected_at?: string | null;
  billing_issues_detected_at?: string | null;
};

/** Reads the subscriber from RevenueCat and turns it into users columns. */
export async function fetchState(appUserId: string): Promise<SubscriptionState> {
  const key = Deno.env.get("REVENUECAT_SECRET_API_KEY");
  if (!key) throw new Error("REVENUECAT_SECRET_API_KEY is not set");

  const res = await fetch(
    `https://api.revenuecat.com/v1/subscribers/${encodeURIComponent(appUserId)}`,
    { headers: { Authorization: `Bearer ${key}`, Accept: "application/json" } },
  );
  if (!res.ok) {
    throw new Error(`RevenueCat ${res.status}: ${await res.text()}`);
  }
  const body = await res.json();
  const subscriber = body?.subscriber ?? {};
  const ent: RcEntitlement | undefined =
    subscriber.entitlements?.[ENTITLEMENT_ID];
  const subs: Record<string, RcSubscription> = subscriber.subscriptions ?? {};

  const now = Date.now();
  const until = (d?: string | null) => (d ? Date.parse(d) : null);
  const expires = until(ent?.expires_date);
  const grace = until(ent?.grace_period_expires_date);
  // A null expiry on an existing entitlement means a lifetime/promotional
  // grant. A grace period keeps access while the store retries a payment.
  const active = !!ent &&
    (expires === null || expires > now || (grace !== null && grace > now));

  const sub = ent
    ? subs[ent.product_identifier] ??
      Object.entries(subs).find(([k]) =>
        k.startsWith(`${ent.product_identifier}:`) ||
        ent.product_identifier.startsWith(`${k}:`)
      )?.[1]
    : undefined;

  return {
    subscription_type: active ? "premium" : "free",
    current_period_end: ent?.expires_date ?? null,
    subscription_product_id: ent?.product_identifier ?? null,
    subscription_store: sub?.store ?? null,
    subscription_period_type: sub?.period_type ?? null,
    subscription_will_renew: sub ? !sub.unsubscribe_detected_at : null,
    subscription_billing_issue: !!sub?.billing_issues_detected_at,
    subscription_updated_at: new Date().toISOString(),
  };
}

/**
 * Syncs one user. Returns the state written, or null when the id is not a
 * Supabase user (anonymous purchase, or a user deleted since).
 */
export async function syncUser(
  supabase: SupabaseClient,
  appUserId: string,
): Promise<SubscriptionState | null> {
  if (!isSupabaseUserId(appUserId)) return null;
  const { data: row } = await supabase
    .from("users").select("id").eq("id", appUserId).maybeSingle();
  if (!row) return null;

  const state = await fetchState(appUserId);
  const { error } = await supabase.from("users").update({
    ...state,
    // Legacy column, kept in step for older app builds.
    subscription_expiry: state.current_period_end,
  }).eq("id", appUserId);
  if (error) throw error;
  return state;
}

export function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}
