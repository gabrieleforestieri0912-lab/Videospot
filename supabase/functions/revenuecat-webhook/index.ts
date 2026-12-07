// RevenueCat webhook → public.users.
//
// Deploy without JWT verification (RevenueCat does not send a Supabase JWT):
//   supabase functions deploy revenuecat-webhook --no-verify-jwt
//
// In RevenueCat → Project settings → Integrations → Webhooks:
//   URL:                  https://<project-ref>.supabase.co/functions/v1/revenuecat-webhook
//   Authorization header: the same value as REVENUECAT_WEBHOOK_AUTH
//
// Secrets: REVENUECAT_WEBHOOK_AUTH, REVENUECAT_SECRET_API_KEY.

import { adminClient, isSupabaseUserId, json, syncUser } from "../_shared/revenuecat.ts";

function authorized(req: Request): boolean {
  const expected = Deno.env.get("REVENUECAT_WEBHOOK_AUTH");
  if (!expected) return false;
  const got = req.headers.get("Authorization") ?? "";
  // Accept the value with or without a "Bearer " prefix, whichever was
  // typed in the RevenueCat dashboard.
  return got === expected || got === `Bearer ${expected}`;
}

Deno.serve(async (req) => {
  if (req.method !== "POST") return json({ error: "method not allowed" }, 405);
  if (!authorized(req)) return json({ error: "unauthorized" }, 401);

  let event: Record<string, unknown>;
  try {
    event = (await req.json())?.event;
    if (!event?.id || !event?.type) throw new Error("missing event");
  } catch {
    return json({ error: "bad payload" }, 400);
  }

  const supabase = adminClient();

  // Every user the event touches: buyer, aliases, and both sides of a
  // transfer (restoring a purchase on another account moves it).
  const ids = new Set<string>(
    [
      event.app_user_id,
      event.original_app_user_id,
      ...((event.aliases as unknown[]) ?? []),
      ...((event.transferred_from as unknown[]) ?? []),
      ...((event.transferred_to as unknown[]) ?? []),
    ].filter(isSupabaseUserId),
  );

  // Log once per event id. A duplicate means RevenueCat is retrying an
  // event we already handled: answer 200 so it stops.
  const primary = isSupabaseUserId(event.app_user_id) ? event.app_user_id : null;
  const { data: owner } = primary
    ? await supabase.from("users").select("id").eq("id", primary).maybeSingle()
    : { data: null };
  const { error: logError } = await supabase.from("subscription_events").insert({
    id: String(event.id),
    user_id: owner?.id ?? null,
    app_user_id: typeof event.app_user_id === "string" ? event.app_user_id : null,
    type: String(event.type),
    product_id: (event.product_id as string) ?? null,
    store: (event.store as string) ?? null,
    environment: (event.environment as string) ?? null,
    payload: event,
  });
  if (logError?.code === "23505") return json({ ok: true, duplicate: true });
  if (logError) console.error("event log failed", logError);

  if (event.type === "TEST") return json({ ok: true, test: true });

  try {
    const results: Record<string, string> = {};
    for (const id of ids) {
      const state = await syncUser(supabase, id);
      results[id] = state ? state.subscription_type : "skipped";
    }
    return json({ ok: true, results });
  } catch (e) {
    console.error("sync failed", e);
    // 5xx makes RevenueCat retry later. Remove the log row so the retry is
    // processed instead of being taken for a duplicate.
    await supabase.from("subscription_events").delete().eq("id", String(event.id));
    return json({ error: "sync failed" }, 500);
  }
});
