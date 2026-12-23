-- SECURITY DEFINER on purpose: under RLS, Postgres cannot use the GiST/trigram
-- indexes (PostGIS and ILIKE are not leakproof). Both functions therefore hard-code
-- is_published and return public columns only. Keep that rule in any future edit.
create function public.nearby_places(
  p_lat double precision, p_lng double precision, p_radius_m int default 2000,
  p_category text default null, p_limit int default 20, p_offset int default 0)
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
    from public.places p join public.categories c on c.id = p.category_id
    where p.is_published
      and extensions.st_dwithin(p.location, v_point, p_radius_m)
      and (p_category is null or c.slug = p_category)
    order by 7, p.id
    limit least(greatest(coalesce(p_limit, 20), 1), 50)
    offset least(greatest(coalesce(p_offset, 0), 0), 1000);
end $$;

-- category-wise listing and name search
create function public.list_places(
  p_category text default null, p_search text default null,
  p_limit int default 20, p_offset int default 0)
returns table (id uuid, name text, category_slug text, address text,
  latitude double precision, longitude double precision, thumb_path text)
language plpgsql stable security definer set search_path = '' as $$
declare v_q text := nullif(btrim(left(p_search, 80)), '');
begin
  v_q := '%' || replace(replace(replace(v_q, '\', '\\'), '%', '\%'), '_', '\_') || '%';
  return query
    select p.id, p.name, c.slug, p.address, p.latitude, p.longitude,
      (select m.thumb_path from public.place_media m where m.place_id = p.id order by m.sort_order, m.id limit 1)
    from public.places p join public.categories c on c.id = p.category_id
    where p.is_published
      and (p_category is null or c.slug = p_category)
      and (v_q is null or p.name ilike v_q)
    order by p.name, p.id
    limit least(greatest(coalesce(p_limit, 20), 1), 50)
    offset least(greatest(coalesce(p_offset, 0), 0), 1000);
end $$;

revoke execute on function public.nearby_places, public.list_places from public;
grant execute on function public.nearby_places, public.list_places to anon, authenticated, service_role;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('place-images', 'place-images', true, 2097152, array['image/jpeg','image/png','image/webp']);

create policy place_images_admin on storage.objects for all to authenticated
  using (bucket_id = 'place-images' and (select private.is_admin()))
  with check (bucket_id = 'place-images' and (select private.is_admin()));
