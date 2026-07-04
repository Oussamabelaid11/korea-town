-- Korea Town — Supabase schema
-- Run this once in the Supabase dashboard: SQL Editor -> New query -> paste -> Run.

create table if not exists public.products (
  id          text primary key,
  name        text not null,
  brand       text not null default '—',
  size        text not null default '',
  cat         text not null check (cat in ('sauces','riz','sushi','epicerie')),
  pro         boolean not null default false,
  price       numeric(10,2),
  img         text not null default 'images/placeholder.jpg',
  updated_at  timestamptz not null default now(),
  updated_by  uuid references auth.users(id)
);

create or replace function public.set_products_audit()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  new.updated_at := now();
  new.updated_by := auth.uid();
  return new;
end;
$$;

drop trigger if exists trg_products_audit on public.products;
create trigger trg_products_audit
  before insert or update on public.products
  for each row execute function public.set_products_audit();

alter table public.products enable row level security;

drop policy if exists "products_public_select" on public.products;
create policy "products_public_select" on public.products for select to anon, authenticated using (true);

drop policy if exists "products_authenticated_insert" on public.products;
create policy "products_authenticated_insert" on public.products for insert to authenticated with check (true);

drop policy if exists "products_authenticated_update" on public.products;
create policy "products_authenticated_update" on public.products for update to authenticated using (true) with check (true);

drop policy if exists "products_authenticated_delete" on public.products;
create policy "products_authenticated_delete" on public.products for delete to authenticated using (true);

create table if not exists public.staff_profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null
);
alter table public.staff_profiles enable row level security;

drop policy if exists "staff_profiles_select_authenticated" on public.staff_profiles;
create policy "staff_profiles_select_authenticated" on public.staff_profiles for select to authenticated using (true);

do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'products'
  ) then
    alter publication supabase_realtime add table public.products;
  end if;
end $$;

insert into storage.buckets (id, name, public) values ('product-images','product-images', true) on conflict (id) do nothing;

drop policy if exists "product_images_public_read" on storage.objects;
create policy "product_images_public_read" on storage.objects for select to anon, authenticated using (bucket_id = 'product-images');

drop policy if exists "product_images_authenticated_insert" on storage.objects;
create policy "product_images_authenticated_insert" on storage.objects for insert to authenticated with check (bucket_id = 'product-images');

drop policy if exists "product_images_authenticated_update" on storage.objects;
create policy "product_images_authenticated_update" on storage.objects for update to authenticated using (bucket_id = 'product-images') with check (bucket_id = 'product-images');

drop policy if exists "product_images_authenticated_delete" on storage.objects;
create policy "product_images_authenticated_delete" on storage.objects for delete to authenticated using (bucket_id = 'product-images');
