-- Promotions publiques pour Mes P'tites Puff
-- À exécuter une seule fois dans Supabase > SQL Editor.
create table if not exists public.shop_promotions (
  product_id uuid primary key references public.shop_products(id) on delete cascade,
  promo_price numeric(10,2) not null check (promo_price > 0),
  active boolean not null default false,
  starts_at timestamptz,
  ends_at timestamptz,
  updated_at timestamptz not null default now()
);

alter table public.shop_promotions enable row level security;

drop policy if exists "Public can read active shop promotions" on public.shop_promotions;
create policy "Public can read active shop promotions"
on public.shop_promotions
for select
to anon, authenticated
using (
  active = true
  and (starts_at is null or starts_at <= now())
  and (ends_at is null or ends_at >= now())
);

drop policy if exists "Direction can manage shop promotions" on public.shop_promotions;
create policy "Direction can manage shop promotions"
on public.shop_promotions
for all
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
