-- Guru Electronic POS shared cloud database (hardened initial schema)
create extension if not exists pgcrypto;

create table if not exists public.stores (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  created_at timestamptz not null default now()
);

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  store_id uuid not null references public.stores(id) on delete cascade,
  role text not null check (role in ('owner','staff')),
  name text,
  created_at timestamptz not null default now()
);

create table if not exists public.products (
  id text primary key,
  store_id uuid not null references public.stores(id) on delete cascade,
  name text not null,
  category text default 'General',
  model text default '',
  cost numeric not null default 0,
  price numeric not null default 0,
  stock numeric not null default 0,
  alert numeric not null default 2,
  image_url text default '',
  updated_at timestamptz not null default now()
);

create index if not exists products_store_idx on public.products(store_id);
create index if not exists profiles_store_idx on public.profiles(store_id);

create or replace function public.set_updated_at()
returns trigger language plpgsql set search_path=pg_catalog as $$
begin new.updated_at = now(); return new; end $$;

drop trigger if exists products_updated_at on public.products;
create trigger products_updated_at before update on public.products
for each row execute function public.set_updated_at();

create or replace function public.my_store_id()
returns uuid language sql stable security definer set search_path=public
as $$ select store_id from public.profiles where id = auth.uid() $$;

create or replace function public.my_role()
returns text language sql stable security definer set search_path=public
as $$ select role from public.profiles where id = auth.uid() $$;

revoke all on function public.my_store_id() from public, anon;
revoke all on function public.my_role() from public, anon;
grant execute on function public.my_store_id() to authenticated;
grant execute on function public.my_role() to authenticated;

alter table public.stores enable row level security;
alter table public.profiles enable row level security;
alter table public.products enable row level security;

drop policy if exists stores_member_select on public.stores;
create policy stores_member_select on public.stores for select to authenticated using (id = public.my_store_id());
drop policy if exists profiles_self_select on public.profiles;
create policy profiles_self_select on public.profiles for select to authenticated using (id = (select auth.uid()));
drop policy if exists products_member_select on public.products;
create policy products_member_select on public.products for select to authenticated using (store_id = public.my_store_id());
drop policy if exists products_owner_insert on public.products;
create policy products_owner_insert on public.products for insert to authenticated with check (store_id = public.my_store_id() and public.my_role() = 'owner');
drop policy if exists products_owner_update on public.products;
create policy products_owner_update on public.products for update to authenticated using (store_id = public.my_store_id() and public.my_role() = 'owner') with check (store_id = public.my_store_id() and public.my_role() = 'owner');
drop policy if exists products_owner_delete on public.products;
create policy products_owner_delete on public.products for delete to authenticated using (store_id = public.my_store_id() and public.my_role() = 'owner');

grant usage on schema public to authenticated;
revoke all on public.stores, public.profiles, public.products from anon;
grant select on public.stores, public.profiles, public.products to authenticated;
grant insert, update, delete on public.products to authenticated;

do $$ begin
  if not exists (select 1 from pg_publication_tables where pubname='supabase_realtime' and schemaname='public' and tablename='products') then
    alter publication supabase_realtime add table public.products;
  end if;
end $$;

create or replace function public.apply_sale_stock(p_store_id uuid, p_items jsonb)
returns void language plpgsql security definer set search_path=public as $$
declare item jsonb; pid text; qty numeric;
begin
  if auth.uid() is null or public.my_store_id() <> p_store_id then raise exception 'Not authorized'; end if;
  for item in select * from jsonb_array_elements(p_items) loop
    pid := item->>'id'; qty := (item->>'qty')::numeric;
    if qty is null or qty <= 0 then raise exception 'Invalid quantity'; end if;
    update public.products set stock=stock-qty, updated_at=now()
      where id=pid and store_id=p_store_id and stock>=qty;
    if not found then raise exception 'Insufficient stock or product not found: %', pid; end if;
  end loop;
end $$;
revoke all on function public.apply_sale_stock(uuid,jsonb) from public, anon;
grant execute on function public.apply_sale_stock(uuid,jsonb) to authenticated;

-- Create owner and staff accounts in Supabase Authentication first. Then run:
-- insert into public.stores(name) values ('Guru Electronic') returning id;
-- insert into public.profiles(id,store_id,role,name) values ('OWNER_AUTH_USER_UUID','STORE_UUID','owner','Owner');
-- insert into public.profiles(id,store_id,role,name) values ('STAFF_AUTH_USER_UUID','STORE_UUID','staff','Staff');
