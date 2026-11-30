-- GaragePro : prototype privé, une ligne par compte authentifié.
-- Exécuter dans le SQL Editor du projet Supabase GaragePro.
begin;
create table if not exists public.garagepro_workspaces (
  user_id uuid primary key references auth.users(id) on delete cascade,
  data jsonb not null default '{}'::jsonb check (jsonb_typeof(data) = 'object' and octet_length(data::text) <= 5000000),
  revision bigint not null default 0 check (revision >= 0),
  updated_at timestamptz not null default now()
);
alter table public.garagepro_workspaces enable row level security;
alter table public.garagepro_workspaces force row level security;
revoke all on public.garagepro_workspaces from anon, authenticated;
grant select, insert, update on public.garagepro_workspaces to authenticated;
drop policy if exists garagepro_read_own on public.garagepro_workspaces;
create policy garagepro_read_own on public.garagepro_workspaces for select to authenticated using ((select auth.uid()) = user_id);
drop policy if exists garagepro_create_own on public.garagepro_workspaces;
create policy garagepro_create_own on public.garagepro_workspaces for insert to authenticated with check ((select auth.uid()) = user_id);
drop policy if exists garagepro_update_own on public.garagepro_workspaces;
create policy garagepro_update_own on public.garagepro_workspaces for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
commit;
