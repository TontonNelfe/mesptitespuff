-- Réglages publics du site Mes P'tites Puff
-- À exécuter une seule fois dans Supabase > SQL Editor.
create table if not exists public.site_settings (
  id integer primary key check (id = 1),
  hero_background_url text,
  music_url text,
  music_title text not null default 'Ambiance Mes P''tites Puff',
  music_playlist jsonb not null default '[]'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.site_settings add column if not exists music_playlist jsonb not null default '[]'::jsonb;

alter table public.site_settings enable row level security;

drop policy if exists "Public can read site settings" on public.site_settings;
create policy "Public can read site settings"
on public.site_settings for select
to anon, authenticated
using (true);

drop policy if exists "Direction can insert site settings" on public.site_settings;
create policy "Direction can insert site settings"
on public.site_settings for insert
to authenticated
with check (
  exists (
    select 1 from public.app_members m
    where m.user_id = auth.uid()
      and m.role = 'direction'
      and m.status = 'approved'
  )
);

drop policy if exists "Direction can update site settings" on public.site_settings;
create policy "Direction can update site settings"
on public.site_settings for update
to authenticated
using (
  exists (
    select 1 from public.app_members m
    where m.user_id = auth.uid()
      and m.role = 'direction'
      and m.status = 'approved'
  )
)
with check (
  exists (
    select 1 from public.app_members m
    where m.user_id = auth.uid()
      and m.role = 'direction'
      and m.status = 'approved'
  )
);

grant select on public.site_settings to anon, authenticated;
grant insert, update on public.site_settings to authenticated;
