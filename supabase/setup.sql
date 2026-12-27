-- Casita Sanwell: database setup. Run once in Supabase → SQL Editor.
-- Each signed-in person can only ever see and change their own rows and photos.

-- Items, outfits and settings. Details live in a flexible "data" field,
-- so new app fields never need a database change.
create table if not exists public.items (
  id uuid primary key,
  owner uuid not null default auth.uid() references auth.users(id) on delete cascade,
  data jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.outfits (
  id uuid primary key,
  owner uuid not null default auth.uid() references auth.users(id) on delete cascade,
  data jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.settings (
  owner uuid primary key default auth.uid() references auth.users(id) on delete cascade,
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

-- Row Level Security: owner-only access.
alter table public.items    enable row level security;
alter table public.outfits  enable row level security;
alter table public.settings enable row level security;

drop policy if exists "own items"    on public.items;
drop policy if exists "own outfits"  on public.outfits;
drop policy if exists "own settings" on public.settings;
create policy "own items"    on public.items    for all to authenticated using (owner = auth.uid()) with check (owner = auth.uid());
create policy "own outfits"  on public.outfits  for all to authenticated using (owner = auth.uid()) with check (owner = auth.uid());
create policy "own settings" on public.settings for all to authenticated using (owner = auth.uid()) with check (owner = auth.uid());

-- Signed-in users may use the tables (RLS still limits them to their own rows).
-- Signed-out visitors get nothing.
revoke all on public.items, public.outfits, public.settings from anon;
grant select, insert, update, delete on public.items, public.outfits, public.settings to authenticated;

-- Photos: a private bucket. Each person's photos sit in a folder named after their account id.
insert into storage.buckets (id, name, public)
values ('photos', 'photos', false)
on conflict (id) do update set public = false;

drop policy if exists "own photos read"   on storage.objects;
drop policy if exists "own photos write"  on storage.objects;
drop policy if exists "own photos update" on storage.objects;
drop policy if exists "own photos delete" on storage.objects;
create policy "own photos read"   on storage.objects for select to authenticated using (bucket_id = 'photos' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "own photos write"  on storage.objects for insert to authenticated with check (bucket_id = 'photos' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "own photos update" on storage.objects for update to authenticated using (bucket_id = 'photos' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "own photos delete" on storage.objects for delete to authenticated using (bucket_id = 'photos' and (storage.foldername(name))[1] = auth.uid()::text);

-- Keep-alive: a harmless function the scheduled GitHub job calls every few days
-- so the free project isn't paused for inactivity. It reads no data.
create or replace function public.keep_alive()
returns timestamptz
language sql
stable
as $$ select now() $$;
revoke all on function public.keep_alive() from public;
grant execute on function public.keep_alive() to anon, authenticated;
