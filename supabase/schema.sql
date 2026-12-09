-- =====================================================================
-- Khotwa · schéma de la base Supabase (PostgreSQL)
-- À coller une seule fois dans Supabase → SQL Editor → New query → Run.
-- Voir docs/SUPABASE.md pour toute la configuration.
-- =====================================================================

-- ---------------------------------------------------------------------
-- 1. profiles : un profil par étudiant (classe UML Student + AcademicProfile)
--    L'identifiant est celui du compte Supabase Auth (auth.users).
-- ---------------------------------------------------------------------
create table if not exists public.profiles (
  id          uuid primary key references auth.users (id) on delete cascade,
  full_name   text not null,
  email       text not null,
  status      text not null check (status in ('BAC', 'PREPA', 'LICENCE')),
  profile     jsonb not null,             -- BacProfile / PrepaProfile / LicenceProfile
  points      integer not null default 0,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

-- ---------------------------------------------------------------------
-- 2. user_kv : données de l'étudiant, une ligne par clé
--    (ArticleRead, ChecklistProgress, notifications lues, UserSettings,
--     TestAttempt, choix ordonnés, favoris, résultat MBTI)
-- ---------------------------------------------------------------------
create table if not exists public.user_kv (
  user_id     uuid not null references auth.users (id) on delete cascade,
  key         text not null,
  value       text not null,               -- JSON
  updated_at  timestamptz not null default now(),
  primary key (user_id, key)
);

-- ---------------------------------------------------------------------
-- 2 bis. Accès des étudiants connectés aux tables par l'API
--        (indispensable si « Grant API access to new tables » n'est pas coché)
-- ---------------------------------------------------------------------
grant usage on schema public to anon, authenticated;
grant select, insert, update, delete on public.profiles to authenticated;
grant select, insert, update, delete on public.user_kv  to authenticated;

-- ---------------------------------------------------------------------
-- 3. Sécurité : Row Level Security
--    Chaque étudiant ne peut lire et modifier QUE ses propres lignes.
-- ---------------------------------------------------------------------
alter table public.profiles enable row level security;
alter table public.user_kv  enable row level security;

drop policy if exists "profil : lecture du propriétaire"      on public.profiles;
drop policy if exists "profil : création par le propriétaire" on public.profiles;
drop policy if exists "profil : modification du propriétaire" on public.profiles;
create policy "profil : lecture du propriétaire"      on public.profiles for select using (auth.uid() = id);
create policy "profil : création par le propriétaire" on public.profiles for insert with check (auth.uid() = id);
create policy "profil : modification du propriétaire" on public.profiles for update using (auth.uid() = id) with check (auth.uid() = id);

drop policy if exists "données : accès du propriétaire" on public.user_kv;
create policy "données : accès du propriétaire" on public.user_kv
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- ---------------------------------------------------------------------
-- 4. Suppression du compte par l'étudiant lui-même
--    (l'app ne peut pas supprimer un compte Auth sans cette fonction)
-- ---------------------------------------------------------------------
create or replace function public.delete_my_account()
returns void
language plpgsql
security definer
set search_path = public, auth
as $$
begin
  if auth.uid() is null then
    raise exception 'non connecté';
  end if;
  delete from auth.users where id = auth.uid();   -- profiles et user_kv suivent (on delete cascade)
end;
$$;

revoke all on function public.delete_my_account() from public, anon;
grant execute on function public.delete_my_account() to authenticated;
