-- Meu Corre: tabelas com acesso só do próprio usuário
create table if not exists public.days (
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  day date not null,
  data jsonb not null default '{}'::jsonb,
  deleted boolean not null default false,
  updated_at timestamptz not null default now(),
  primary key (user_id, day)
);
create table if not exists public.settings (
  user_id uuid primary key default auth.uid() references auth.users(id) on delete cascade,
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);
alter table public.days enable row level security;
alter table public.settings enable row level security;
drop policy if exists "own days" on public.days;
drop policy if exists "own settings" on public.settings;
create policy "own days" on public.days for all to authenticated
  using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy "own settings" on public.settings for all to authenticated
  using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
revoke all on public.days, public.settings from anon;
grant select, insert, update, delete on public.days, public.settings to authenticated;
