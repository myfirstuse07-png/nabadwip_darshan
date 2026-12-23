create function private.is_admin() returns boolean
language sql stable security definer set search_path = '' as
$$ select exists (select 1 from private.admins where user_id = (select auth.uid())) $$;
revoke execute on function private.is_admin() from public, anon;
grant usage on schema private to authenticated;
grant execute on function private.is_admin() to authenticated;

create function private.touch_updated_at() returns trigger
language plpgsql set search_path = '' as
$$ begin new.updated_at := now(); return new; end $$;

create function private.audit() returns trigger
language plpgsql security definer set search_path = '' as $$
declare v_id uuid;
begin
  if tg_op = 'DELETE' then v_id := old.id; else v_id := new.id; end if;
  insert into public.admin_audit_logs (admin_id, operation, table_name, record_id)
  values (auth.uid(), tg_op, tg_table_name, v_id);
  return null;
end $$;

create function private.bump_content_version() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  update public.content_version set version = version + 1, updated_at = now() where id;
  return null;
end $$;

create function private.handle_new_user() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  insert into public.user_profiles (user_id, display_name)
  values (new.id, nullif(left(new.raw_user_meta_data ->> 'full_name', 80), ''))
  on conflict do nothing;
  return new;
end $$;
revoke execute on all functions in schema private from public, anon;
revoke execute on function private.touch_updated_at(), private.audit(),
  private.bump_content_version(), private.handle_new_user() from authenticated;

create trigger on_auth_user_created after insert on auth.users
  for each row execute function private.handle_new_user();

do $$
declare t text;
begin
  foreach t in array array['categories','areas','places','user_profiles'] loop
    execute format('create trigger touch before update on public.%I for each row execute function private.touch_updated_at()', t);
  end loop;
  foreach t in array array['categories','areas','places','place_media'] loop
    execute format('create trigger audit after insert or update or delete on public.%I for each row execute function private.audit()', t);
    execute format('create trigger bump after insert or update or delete on public.%I for each statement execute function private.bump_content_version()', t);
  end loop;
  -- RLS everywhere, then start from zero privileges
  foreach t in array array['categories','areas','places','place_media','user_profiles',
      'user_saved_places','user_liked_places','admin_audit_logs','content_version'] loop
    execute format('alter table public.%I enable row level security', t);
    execute format('revoke all on public.%I from public, anon, authenticated', t);
    execute format('grant all on public.%I to service_role', t);
  end loop;
  foreach t in array array['categories','areas','places','place_media'] loop
    execute format('grant select on public.%I to anon, authenticated', t);
    execute format('grant insert, update, delete on public.%I to authenticated', t);
    execute format('create policy admin_all on public.%I for all to authenticated using ((select private.is_admin())) with check ((select private.is_admin()))', t);
  end loop;
  foreach t in array array['user_saved_places','user_liked_places'] loop
    execute format('grant select, delete, insert (user_id, place_id) on public.%I to authenticated', t);
    execute format('create policy own_select on public.%I for select to authenticated using (user_id = (select auth.uid()))', t);
    execute format('create policy own_insert on public.%I for insert to authenticated with check (user_id = (select auth.uid()) and exists (select 1 from public.places p where p.id = place_id and p.is_published))', t);
    execute format('create policy own_delete on public.%I for delete to authenticated using (user_id = (select auth.uid()))', t);
  end loop;
end $$;

create policy public_read on public.categories for select to anon, authenticated using (true);
create policy public_read on public.areas for select to anon, authenticated using (true);
create policy public_read on public.places for select to anon, authenticated using (is_published);
create policy public_read on public.place_media for select to anon, authenticated
  using (exists (select 1 from public.places p where p.id = place_id and p.is_published));

grant select on public.content_version to anon, authenticated;
create policy public_read on public.content_version for select to anon, authenticated using (true);

grant select on public.user_profiles to authenticated;
grant update (display_name) on public.user_profiles to authenticated;
create policy own_select on public.user_profiles for select to authenticated
  using (user_id = (select auth.uid()));
create policy own_update on public.user_profiles for update to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

grant select on public.admin_audit_logs to authenticated;
create policy admin_read on public.admin_audit_logs for select to authenticated
  using ((select private.is_admin()));
