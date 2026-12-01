-- SuuqOnline PostgreSQL Schema & Row-Level Security (Supabase)
-- Run this script in your Supabase Project -> SQL Editor.

create extension if not exists pgcrypto;

-- 1. Products table
create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(trim(name)) between 2 and 120),
  category text not null check (category in ('Electronics', 'Fashion', 'Accessories', 'Home')),
  price_cents integer not null check (price_cents >= 0),
  stock integer not null default 0 check (stock >= 0),
  description text not null default '',
  image_url text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 2. Orders table
create table if not exists public.orders (
  id uuid primary key default gen_random_uuid(),
  customer_name text not null check (char_length(trim(customer_name)) between 2 and 120),
  customer_phone text not null check (char_length(trim(customer_phone)) between 6 and 40),
  customer_address text not null check (char_length(trim(customer_address)) between 4 and 300),
  payment_method text not null check (payment_method in ('ZAAD', 'eDahab', 'EVC Plus', 'Cash on Delivery')),
  items jsonb not null default '[]'::jsonb check (jsonb_typeof(items) = 'array' and jsonb_array_length(items) > 0),
  subtotal_cents integer not null check (subtotal_cents >= 0),
  total_cents integer not null check (total_cents >= 0),
  status text not null default 'pending' check (status in ('pending', 'confirmed', 'shipped', 'delivered', 'cancelled')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Indexes for common storefront and admin queries
create index if not exists idx_products_category on public.products (category);
create index if not exists idx_products_created_at on public.products (created_at desc);
create index if not exists idx_orders_status on public.orders (status);
create index if not exists idx_orders_created_at on public.orders (created_at desc);

-- Updated_at trigger helper
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists trg_products_updated_at on public.products;
create trigger trg_products_updated_at
  before update on public.products
  for each row execute function public.set_updated_at();

drop trigger if exists trg_orders_updated_at on public.orders;
create trigger trg_orders_updated_at
  before update on public.orders
  for each row execute function public.set_updated_at();

-- 3. Enable Row-Level Security (RLS)
alter table public.products enable row level security;
alter table public.orders enable row level security;

-- Ensure API roles have base table permissions (enforced by RLS policies below)
grant usage on schema public to anon, authenticated;
grant select on public.products to anon, authenticated;
grant insert, update, delete on public.products to authenticated;
grant select, insert on public.orders to anon, authenticated;
grant update on public.orders to authenticated;

-- 4. RLS Policies for products
drop policy if exists "products_public_read" on public.products;
create policy "products_public_read"
  on public.products
  for select
  to anon, authenticated
  using (true);

drop policy if exists "products_authenticated_insert" on public.products;
create policy "products_authenticated_insert"
  on public.products
  for insert
  to authenticated
  with check (true);

drop policy if exists "products_authenticated_update" on public.products;
create policy "products_authenticated_update"
  on public.products
  for update
  to authenticated
  using (true)
  with check (true);

drop policy if exists "products_authenticated_delete" on public.products;
create policy "products_authenticated_delete"
  on public.products
  for delete
  to authenticated
  using (true);

-- 5. RLS Policies for orders
drop policy if exists "orders_public_select" on public.orders;
create policy "orders_public_select"
  on public.orders
  for select
  to anon, authenticated
  using (true);

drop policy if exists "orders_public_insert" on public.orders;
create policy "orders_public_insert"
  on public.orders
  for insert
  to anon, authenticated
  with check (status = 'pending');

drop policy if exists "orders_authenticated_update" on public.orders;
create policy "orders_authenticated_update"
  on public.orders
  for update
  to authenticated
  using (true)
  with check (true);

-- 6. Reload PostgREST API schema cache so /rest/v1/products & /rest/v1/orders work immediately
notify pgrst, 'reload schema';
