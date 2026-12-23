// Deletes the CALLING user's account. The request body is never read.
import { createClient } from "npm:@supabase/supabase-js@2.120.0";

function json(status: number, body: Record<string, unknown>, extra: Record<string, string> = {}) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json", ...extra },
  });
}

// New secret keys first; legacy service_role as a fallback.
function adminKey(): string | undefined {
  try {
    const keys = JSON.parse(Deno.env.get("SUPABASE_SECRET_KEYS") ?? "{}");
    if (keys.default) return keys.default;
  } catch {
    // fall through
  }
  return Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
}

Deno.serve(async (req: Request) => {
  if (req.method !== "POST") {
    return json(405, { error: "method_not_allowed" }, { Allow: "POST" });
  }
  const jwt = req.headers.get("Authorization")?.match(/^Bearer\s+(\S+)$/i)?.[1];
  if (!jwt) return json(401, { error: "unauthorized" });

  try {
    const url = Deno.env.get("SUPABASE_URL");
    const key = adminKey();
    if (!url || !key) {
      console.error("delete-account: server is not configured");
      return json(500, { error: "server_error" });
    }
    const admin = createClient(url, key, {
      auth: { persistSession: false, autoRefreshToken: false },
    });

    const { data, error } = await admin.auth.getUser(jwt);
    if (error || !data.user) {
      // 5xx or network trouble is our fault, not a bad token.
      const status = error?.status ?? 401;
      if (status === 0 || status >= 500) return json(500, { error: "server_error" });
      return json(401, { error: "unauthorized" });
    }

    const { error: deleteError } = await admin.auth.admin.deleteUser(data.user.id);
    if (deleteError) {
      console.error("delete-account: delete failed, status", deleteError.status);
      return json(500, { error: "delete_failed" });
    }
    return json(200, { deleted: true });
  } catch (e) {
    console.error("delete-account: unexpected", e instanceof Error ? e.name : "error");
    return json(500, { error: "server_error" });
  }
});
