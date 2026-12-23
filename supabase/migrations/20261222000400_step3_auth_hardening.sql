-- Step 3 hardening. Earlier migrations are never edited.
--
-- RULE: every new function in schema private must end with
--   revoke execute on function private.<name>(...) from public, anon, authenticated;
-- A per-schema ALTER DEFAULT PRIVILEGES cannot undo the global PUBLIC default.

-- a) admin list: no direct access, RLS on. private.is_admin() still works (definer = owner).
revoke all on private.admins from public, anon, authenticated;
alter table private.admins enable row level security;

-- b) versioned RPCs with an optional area filter
drop function public.nearby_places(double precision, double precision, int, text, int, int);
drop function public.list_places(text, text, int, int);

-- SECURITY DEFINER on purpose (index use under RLS). Keep is_published hard-coded.
create function public.nearby_places_v1(
  p_lat double precision, p_lng double precision, p_radius_m int default 2000,
  p_category text default null, p_limit int default 20, p_offset int default 0,
  p_area text default null)
returns table (id uuid, name text, category_slug text, address text,
  latitude double precision, longitude double precision, distance_m double precision, thumb_path text)
language plpgsql stable security definer set search_path = '' as $$
declare v_point extensions.geography;
begin
  if p_lat is null or p_lng is null or not (p_lat between -90 and 90) or not (p_lng between -180 and 180) then
    raise exception 'invalid coordinates' using errcode = '22023';
  end if;
  if p_radius_m is null or p_radius_m not between 100 and 10000 then
    raise exception 'radius must be 100-10000 m' using errcode = '22023';
  end if;
  v_point := extensions.st_setsrid(extensions.st_makepoint(p_lng, p_lat), 4326)::extensions.geography;
  return query
    select p.id, p.name, c.slug, p.address, p.latitude, p.longitude,
      extensions.st_distance(p.location, v_point),
      (select m.thumb_path from public.place_media m where m.place_id = p.id order by m.sort_order, m.id limit 1)
    from public.places p
    join public.categories c on c.id = p.category_id
    left join public.areas a on a.id = p.area_id
    where p.is_published
      and extensions.st_dwithin(p.location, v_point, p_radius_m)
      and (p_category is null or c.slug = p_category)
      and (p_area is null or a.slug = p_area)
    order by 7, p.id
    limit least(greatest(coalesce(p_limit, 20), 1), 50)
    offset least(greatest(coalesce(p_offset, 0), 0), 1000);
end $$;

create function public.list_places_v1(
  p_category text default null, p_search text default null,
  p_limit int default 20, p_offset int default 0, p_area text default null)
returns table (id uuid, name text, category_slug text, address text,
  latitude double precision, longitude double precision, thumb_path text)
language plpgsql stable security definer set search_path = '' as $$
declare v_q text := nullif(btrim(left(p_search, 80)), '');
begin
  v_q := '%' || replace(replace(replace(v_q, '\', '\\'), '%', '\%'), '_', '\_') || '%';
  return query
    select p.id, p.name, c.slug, p.address, p.latitude, p.longitude,
      (select m.thumb_path from public.place_media m where m.place_id = p.id order by m.sort_order, m.id limit 1)
    from public.places p
    join public.categories c on c.id = p.category_id
    left join public.areas a on a.id = p.area_id
    where p.is_published
      and (p_category is null or c.slug = p_category)
      and (v_q is null or p.name ilike v_q)
      and (p_area is null or a.slug = p_area)
    order by p.name, p.id
    limit least(greatest(coalesce(p_limit, 20), 1), 50)
    offset least(greatest(coalesce(p_offset, 0), 0), 1000);
end $$;

-- c) all map pins as ONE jsonb value, so the API max_rows cannot truncate it
create function public.map_markers_v1(p_category text default null, p_area text default null)
returns jsonb
language sql stable security definer set search_path = '' as $$
  select coalesce(jsonb_agg(to_jsonb(m) order by m.name, m.id), '[]'::jsonb)
  from (
    select p.id, p.name, c.slug as category_slug, p.latitude, p.longitude
    from public.places p
    join public.categories c on c.id = p.category_id
    left join public.areas a on a.id = p.area_id
    where p.is_published
      and p.location is not null
      and (p_category is null or c.slug = p_category)
      and (p_area is null or a.slug = p_area)
    order by p.name, p.id
    limit 1000
  ) m
$$;

revoke execute on function public.nearby_places_v1, public.list_places_v1, public.map_markers_v1 from public;
grant execute on function public.nearby_places_v1, public.list_places_v1, public.map_markers_v1
  to anon, authenticated, service_role;
