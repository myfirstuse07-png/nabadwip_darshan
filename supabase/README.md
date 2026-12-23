# Nabadwip Darshan backend (Supabase)

## Setup
Run from the project root (the folder that holds `supabase/`). Needs Supabase CLI; local testing also needs Docker.

1. Local check: copy `supabase/.env.example` to `supabase/.env`, then
   `supabase start`, `supabase db reset`, `supabase test db`, `supabase db lint`.
2. Create a hosted **staging** project, then `supabase link --project-ref <ref>` and `supabase db push`.
3. Dashboard: enable Google under Authentication (Web client ID + secret; add an Android OAuth client with your SHA-1), set Data API max rows to 100, run Security and Performance Advisors.
4. First admin: sign in once, then in the SQL editor:
   `insert into private.admins (user_id) select id from auth.users where email = 'YOUR_EMAIL';`

The app may hold only the project URL and **publishable** key. Never ship the secret / service_role key.

## API
| Need | Call |
|---|---|
| Nearby | `rpc('nearby_places_v1', {p_lat, p_lng, p_radius_m, p_category, p_limit, p_offset, p_area})` |
| Category / search | `rpc('list_places_v1', {p_category, p_search, p_limit, p_offset, p_area})` |
| Map pins | `rpc('map_markers_v1', {p_category, p_area})`: one JSON array of `{id, name, category_slug, latitude, longitude}`, published only, max 1000 |
| Delete own account | `functions.invoke('delete-account')` (POST with the user's session) |
| Details | `from('places').select('*, categories(name,slug), place_media(*)').eq('id', id)` |
| Saved / liked | `from('user_saved_places')` / `from('user_liked_places')`: select `*, places(*)`, insert `{place_id}`, delete by `place_id` |
| Cache check | `from('content_version').select('version')` |

Category slugs: temples, ghats, hotels, sweet-shops, mayapur, attractions, other.

The three RPCs are deliberately `security definer` (see the comments in migrations 3 and 4), so the Security Advisor may flag them. After loading real data, confirm index use with `explain analyze` on the query inside each function.

## Admin workflow
Add places in Table Editor (drafts first; verify coordinates on site; publish when ready). Upload images to the `place-images` bucket and add a `place_media` row. The bucket is public, so anyone with a file URL can open it, even for a draft place.
Audit rows made from the Dashboard have `admin_id` null, because there is no app user in that session.

## Rules for new migrations
Never edit an applied migration. Every new function in schema `private` ends with `revoke execute ... from public, anon, authenticated`.

## Not done yet
Done since the first version: Google sign-in in the app, sign out, account deletion (see `docs/STEP3_MANUAL_SETUP.md`).

Still open: the app does not yet read places, markers or saved/liked rows from this backend; admin UI (Step 4); custom rate limiting, CDN caching, image resizing/compression, monitoring alerts, paid backups and a restore test, k6 load tests. No concurrent-user capacity is claimed until load tested.
