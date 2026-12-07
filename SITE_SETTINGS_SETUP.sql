-- Réglages publics du site Mes P'tites Puff
-- À exécuter une seule fois dans Supabase > SQL Editor.
create table if not exists public.site_settings (
  id integer primary key check (id = 1),
  hero_background_url text,
  hero_background_type text not null default 'image',
  hero_background_overlay integer not null default 45 check (hero_background_overlay between 0 and 85),
  music_url text,
  music_title text not null default 'Ambiance Mes P''tites Puff',
  music_playlist jsonb not null default '[]'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.site_settings add column if not exists music_playlist jsonb not null default '[]'::jsonb;
alter table public.site_settings add column if not exists hero_background_type text not null default 'image';
alter table public.site_settings add column if not exists hero_background_overlay integer not null default 45 check (hero_background_overlay between 0 and 85);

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


-- Espace de stockage public pour les médias du site (fond d'écran et musiques).
-- Les visiteurs peuvent lire les fichiers ; seul un compte Direction approuvé peut en ajouter/remplacer/supprimer.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'site-assets',
  'site-assets',
  true,
  52428800,
  array[
    'image/jpeg','image/png','image/webp','image/gif','image/avif',
    'audio/mpeg','audio/mp3','audio/ogg','audio/wav','audio/aac','audio/mp4','audio/x-m4a','video/mp4'
  ]
)
on conflict (id) do update set
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "Public can read site assets" on storage.objects;
create policy "Public can read site assets"
on storage.objects for select
to anon, authenticated
using (bucket_id = 'site-assets');

drop policy if exists "Direction can upload site assets" on storage.objects;
create policy "Direction can upload site assets"
on storage.objects for insert
to authenticated
with check (
  bucket_id = 'site-assets'
  and exists (
    select 1 from public.app_members m
    where m.user_id = auth.uid()
      and m.role = 'direction'
      and m.status = 'approved'
  )
);

drop policy if exists "Direction can update site assets" on storage.objects;
create policy "Direction can update site assets"
on storage.objects for update
to authenticated
using (
  bucket_id = 'site-assets'
  and exists (
    select 1 from public.app_members m
    where m.user_id = auth.uid()
      and m.role = 'direction'
      and m.status = 'approved'
  )
)
with check (
  bucket_id = 'site-assets'
  and exists (
    select 1 from public.app_members m
    where m.user_id = auth.uid()
      and m.role = 'direction'
      and m.status = 'approved'
  )
);

drop policy if exists "Direction can delete site assets" on storage.objects;
create policy "Direction can delete site assets"
on storage.objects for delete
to authenticated
using (
  bucket_id = 'site-assets'
  and exists (
    select 1 from public.app_members m
    where m.user_id = auth.uid()
      and m.role = 'direction'
      and m.status = 'approved'
  )
);
