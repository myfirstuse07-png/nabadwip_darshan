create extension if not exists postgis with schema extensions;
create extension if not exists pg_trgm with schema extensions;
create schema if not exists private;
revoke all on schema private from public, anon, authenticated;

create table private.admins (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);

create table public.categories (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique check (slug ~ '^[a-z0-9-]+$'),
  name text not null check (char_length(name) between 1 and 80),
  sort_order int not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.areas (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique check (slug ~ '^[a-z0-9-]+$'),
  name text not null check (char_length(name) between 1 and 80),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.places (
  id uuid primary key default gen_random_uuid(),
  category_id uuid not null references public.categories(id) on delete restrict,
  area_id uuid references public.areas(id) on delete set null,
  name text not null check (char_length(name) between 1 and 200),
  description text check (char_length(description) <= 5000),
  address text check (char_length(address) <= 500),
  latitude double precision check (latitude between -90 and 90),
  longitude double precision check (longitude between -180 and 180),
  location extensions.geography(Point, 4326) generated always as
    (extensions.st_setsrid(extensions.st_makepoint(longitude, latitude), 4326)::extensions.geography) stored,
  maps_url text check (maps_url like 'https://%'),
  opening_hours text check (char_length(opening_hours) <= 500),
  contact_info text check (char_length(contact_info) <= 200),
  verification_status text not null default 'unverified'
    check (verification_status in ('unverified','verified','outdated')),
  is_published boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check ((latitude is null) = (longitude is null)),
  check (not is_published or latitude is not null)
);

create table public.place_media (
  id uuid primary key default gen_random_uuid(),
  place_id uuid not null references public.places(id) on delete cascade,
  storage_path text not null unique,
  thumb_path text,
  alt_text text,
  width int check (width > 0),
  height int check (height > 0),
  sort_order int not null default 0,
  created_at timestamptz not null default now()
);

create table public.user_profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  display_name text check (char_length(display_name) between 1 and 80),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.user_saved_places (
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  place_id uuid not null references public.places(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, place_id)
);
create table public.user_liked_places (like public.user_saved_places including all);
alter table public.user_liked_places
  add foreign key (user_id) references auth.users(id) on delete cascade,
  add foreign key (place_id) references public.places(id) on delete cascade;

create table public.admin_audit_logs (
  id bigint generated always as identity primary key,
  admin_id uuid,
  operation text not null,
  table_name text not null,
  record_id uuid not null,
  created_at timestamptz not null default now()
);

-- single row; the app can compare it to decide whether its cache is stale
create table public.content_version (
  id boolean primary key default true check (id),
  version bigint not null default 1,
  updated_at timestamptz not null default now()
);
insert into public.content_version default values;

create index places_location_gix on public.places using gist (location) where is_published;
create index places_category_name_idx on public.places (category_id, name, id);
create index places_area_idx on public.places (area_id);
create index places_published_name_idx on public.places (name, id) where is_published;
create index places_name_trgm_idx on public.places using gin (name extensions.gin_trgm_ops) where is_published;
create index place_media_place_idx on public.place_media (place_id, sort_order);
create index saved_place_idx on public.user_saved_places (place_id);
create index saved_user_recent_idx on public.user_saved_places (user_id, created_at desc);
create index liked_place_idx on public.user_liked_places (place_id);
create index liked_user_recent_idx on public.user_liked_places (user_id, created_at desc);
create index audit_recent_idx on public.admin_audit_logs (created_at desc);

insert into public.categories (slug, name, sort_order) values
  ('temples','Temples',1), ('ghats','Ghats',2), ('hotels','Hotels & Guest Houses',3),
  ('sweet-shops','Sweet Shops',4), ('mayapur','Mayapur',5),
  ('attractions','Tourist Attractions',6), ('other','Other',7);
insert into public.areas (slug, name) values ('nabadwip','Nabadwip'), ('mayapur','Mayapur');
