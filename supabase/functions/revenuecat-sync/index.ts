// Called by the app right after a purchase or restore, so the user gets
// Plus at once instead of waiting for the webhook. It only ever syncs the
// signed-in caller.
//
// Deploy with JWT verification on (the default):
//   supabase functions deploy revenuecat-sync
//
// Secrets: REVENUECAT_SECRET_API_KEY.

import { adminClient, json, syncUser } from "../_shared/revenuecat.ts";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });

  const token = (req.headers.get("Authorization") ?? "").replace(/^Bearer\s+/i, "");
  const supabase = adminClient();
  const { data, error } = await supabase.auth.getUser(token);
  if (error || !data.user) return json({ error: "unauthorized" }, 401);

  try {
    const state = await syncUser(supabase, data.user.id);
    return json({ ok: true, state });
  } catch (e) {
    console.error("sync failed", e);
    return json({ error: "sync failed" }, 502);
  }
});
