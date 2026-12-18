-- GROUPE BA AUTOMOBILE — À exécuter dans Supabase > SQL Editor > New query
create extension if not exists pgcrypto;

create table if not exists public.vehicles (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  year integer not null,
  make text not null,
  model text not null,
  trim text,
  price numeric(12,2),
  kilometres integer,
  category text not null default 'Autre',
  transmission text,
  fuel text,
  drivetrain text,
  status text not null default 'draft' check (status in ('available','sold','draft')),
  description text,
  photos jsonb not null default '[]'::jsonb
);

alter table public.vehicles enable row level security;
drop policy if exists "Public can view available vehicles" on public.vehicles;
create policy "Public can view available vehicles" on public.vehicles
  for select to anon, authenticated using (status = 'available');
drop policy if exists "Authenticated users manage vehicles" on public.vehicles;
create policy "Authenticated users manage vehicles" on public.vehicles
  for all to authenticated using (true) with check (true);

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('vehicle-photos','vehicle-photos',true,10485760,array['image/jpeg','image/png','image/webp'])
on conflict (id) do update set public = true, file_size_limit = 10485760, allowed_mime_types = array['image/jpeg','image/png','image/webp'];

drop policy if exists "Public can view vehicle photos" on storage.objects;
create policy "Public can view vehicle photos" on storage.objects
  for select to anon, authenticated using (bucket_id = 'vehicle-photos');
drop policy if exists "Authenticated users upload vehicle photos" on storage.objects;
create policy "Authenticated users upload vehicle photos" on storage.objects
  for insert to authenticated with check (bucket_id = 'vehicle-photos');
drop policy if exists "Authenticated users update vehicle photos" on storage.objects;
create policy "Authenticated users update vehicle photos" on storage.objects
  for update to authenticated using (bucket_id = 'vehicle-photos') with check (bucket_id = 'vehicle-photos');
drop policy if exists "Authenticated users delete vehicle photos" on storage.objects;
create policy "Authenticated users delete vehicle photos" on storage.objects
  for delete to authenticated using (bucket_id = 'vehicle-photos');
