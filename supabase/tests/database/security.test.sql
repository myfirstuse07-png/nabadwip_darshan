begin;
create extension if not exists pgtap with schema extensions;
select plan(41);

select is((select count(*)::int from pg_tables where schemaname='public'
  and tablename <> 'spatial_ref_sys' and not rowsecurity), 0, 'RLS on every table');

insert into auth.users (id, email) values
  ('00000000-0000-0000-0000-00000000000a','a@test.local'),
  ('00000000-0000-0000-0000-00000000000b','b@test.local');
-- synthetic points near 0,0: test fixtures, not real places
insert into public.places (id, category_id, name, latitude, longitude, is_published)
select v.id::uuid, c.id, v.name, 0, v.lng, v.pub
from (values ('10000000-0000-0000-0000-000000000001','TEST open',0.005,true),
             ('10000000-0000-0000-0000-000000000002','TEST draft',0.001,false)) v(id,name,lng,pub)
join public.categories c on c.slug='temples';
insert into public.user_saved_places values
  ('00000000-0000-0000-0000-00000000000b','10000000-0000-0000-0000-000000000001');

set local role anon;
select is((select count(*)::int from public.places where name like 'TEST%'), 1, 'anon: published only');
select is((select count(*)::int from public.list_places_v1(null,'TEST')), 1, 'search hides drafts');
select throws_ok($$update public.places set name='x'$$, '42501', null, 'anon cannot write');
select is((select count(*)::int from public.nearby_places_v1(0,0,1000)), 1, 'nearby finds published');
select is((select count(*)::int from public.nearby_places_v1(0,0,200)), 0, 'radius respected');
select throws_ok($$select * from public.nearby_places_v1(0,0,999999)$$, '22023', null, 'radius capped');

set local role authenticated;
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-00000000000a","role":"authenticated"}';
select is((select count(*)::int from public.user_saved_places), 0, 'cannot see others saved');
select lives_ok($$insert into public.user_saved_places (place_id) values ('10000000-0000-0000-0000-000000000001')$$, 'save own');
select throws_ok($$insert into public.user_saved_places (place_id) values ('10000000-0000-0000-0000-000000000001')$$, '23505', null, 'no duplicates');
select throws_ok($$insert into public.places (category_id,name) select id,'x' from public.categories limit 1$$, '42501', null, 'non-admin cannot add place');
select throws_ok($$insert into private.admins values ('00000000-0000-0000-0000-00000000000a')$$, '42501', null, 'no self-promotion');

-- ===== Step 3 =====
reset role;
set local request.jwt.claims = '';

select is((select count(*)::int from pg_proc f join pg_namespace n on n.oid = f.pronamespace
  where n.nspname = 'private' and f.proname <> 'is_admin'
    and (has_function_privilege('anon', f.oid, 'execute')
      or has_function_privilege('authenticated', f.oid, 'execute'))), 0,
  'only is_admin is callable in private');

insert into auth.users (id, email, raw_user_meta_data) values
  ('00000000-0000-0000-0000-00000000000c','c@test.local','{"full_name":"TEST Admin"}');
select is((select display_name from public.user_profiles
  where user_id = '00000000-0000-0000-0000-00000000000c'), 'TEST Admin', 'signup creates profile');
insert into private.admins (user_id) values ('00000000-0000-0000-0000-00000000000c');

-- admin vs non-admin
set local role authenticated;
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-00000000000c","role":"authenticated"}';
select lives_ok($$insert into public.places (id, category_id, name, latitude, longitude)
  select '10000000-0000-0000-0000-000000000003', id, 'TEST admin', 1, 1
  from public.categories where slug = 'ghats'$$, 'admin inserts');
select lives_ok($$update public.places set is_published = true
  where id = '10000000-0000-0000-0000-000000000003'$$, 'admin publishes');
select is((select is_published from public.places where id = '10000000-0000-0000-0000-000000000003'),
  true, 'publish persisted');

set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-00000000000b","role":"authenticated"}';
update public.places set is_published = false where id = '10000000-0000-0000-0000-000000000003';
select throws_ok($$insert into public.places (category_id, name) select id, 'x' from public.categories limit 1$$,
  '42501', null, 'non-admin cannot insert');

-- user isolation, saved
delete from public.user_saved_places where user_id = '00000000-0000-0000-0000-00000000000a';
select throws_ok($$insert into public.user_saved_places (user_id, place_id) values
  ('00000000-0000-0000-0000-00000000000a','10000000-0000-0000-0000-000000000003')$$,
  '42501', null, 'saved: cannot use another user_id');
select throws_ok($$insert into public.user_saved_places (place_id) values
  ('10000000-0000-0000-0000-000000000002')$$, '42501', null, 'saved: no unpublished place');

-- liked mirrors
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-00000000000a","role":"authenticated"}';
select lives_ok($$insert into public.user_liked_places (place_id) values
  ('10000000-0000-0000-0000-000000000001')$$, 'like own');
select throws_ok($$insert into public.user_liked_places (place_id) values
  ('10000000-0000-0000-0000-000000000001')$$, '23505', null, 'liked: no duplicates');
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-00000000000b","role":"authenticated"}';
select is((select count(*)::int from public.user_liked_places), 0, 'liked: cannot see others');
delete from public.user_liked_places where user_id = '00000000-0000-0000-0000-00000000000a';
select throws_ok($$insert into public.user_liked_places (user_id, place_id) values
  ('00000000-0000-0000-0000-00000000000a','10000000-0000-0000-0000-000000000003')$$,
  '42501', null, 'liked: cannot use another user_id');
select throws_ok($$insert into public.user_liked_places (place_id) values
  ('10000000-0000-0000-0000-000000000002')$$, '42501', null, 'liked: no unpublished place');

reset role;
select is((select is_published from public.places where id = '10000000-0000-0000-0000-000000000003'),
  true, 'non-admin update changed nothing');
select is((select count(*)::int from public.user_saved_places
  where user_id = '00000000-0000-0000-0000-00000000000a'), 1, 'saved: B cannot delete A''s row');
select is((select count(*)::int from public.user_liked_places
  where user_id = '00000000-0000-0000-0000-00000000000a'), 1, 'liked: B cannot delete A''s row');

set local role anon;
set local request.jwt.claims = '';
select throws_ok('select * from public.user_saved_places', '42501', null, 'anon: no saved');
select throws_ok('select * from public.user_liked_places', '42501', null, 'anon: no liked');
select throws_ok('select * from public.admin_audit_logs', '42501', null, 'anon: no audit');

-- audit identity and content version for SQL-editor style writes
reset role;
create temp table v_before as select version from public.content_version;
set local request.jwt.claim.sub = '00000000-0000-0000-0000-00000000000c';
insert into public.places (id, category_id, area_id, name, latitude, longitude, is_published)
select '10000000-0000-0000-0000-000000000004', c.id, a.id, 'TEST mayapur', 0, 0.002, true
from public.categories c, public.areas a where c.slug = 'temples' and a.slug = 'mayapur';
select is((select count(*)::int from public.admin_audit_logs
  where record_id = '10000000-0000-0000-0000-000000000004'
    and admin_id = '00000000-0000-0000-0000-00000000000c' and operation = 'INSERT'), 1,
  'audit row has admin_id');
select cmp_ok((select version from public.content_version), '>',
  (select version from v_before), 'content_version bumps');
set local request.jwt.claim.sub = '';

-- area filter and markers
set local role anon;
select is((select array_agg(name) from public.list_places_v1(null, 'TEST', 50, 0, 'mayapur')),
  array['TEST mayapur'], 'list: area filter');
select is((select array_agg(name) from public.nearby_places_v1(0, 0, 1000, null, 20, 0, 'mayapur')),
  array['TEST mayapur'], 'nearby: area filter');
select is(jsonb_array_length(public.map_markers_v1(null, 'mayapur')), 1, 'markers: area filter');
select is((select count(*)::int from jsonb_array_elements(public.map_markers_v1()) e
  where e->>'name' = 'TEST draft'), 0, 'markers: published only');
select is((select array_agg(k order by k) from jsonb_object_keys(public.map_markers_v1(null,'mayapur')->0) k),
  array['category_slug','id','latitude','longitude','name'], 'markers: shape');
select hasnt_function('public', 'nearby_places', 'old nearby removed');
select hasnt_function('public', 'list_places', 'old list removed');

reset role;
insert into public.places (category_id, name, latitude, longitude, is_published)
select c.id, 'TEST bulk ' || g, 2, 2, true
from public.categories c, generate_series(1, 1001) g where c.slug = 'other';
set local role anon;
select is(jsonb_array_length(public.map_markers_v1()), 1000, 'markers: capped at 1000');

select * from finish();
rollback;
