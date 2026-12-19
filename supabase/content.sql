-- =====================================================================
-- Khotwa · CONTENU DE L'APPLICATION (tables publiques en lecture seule)
--
-- Tout ce qui change d'une année à l'autre vit ici : actualités, sources,
-- démarches, spécialités, scores, tests. L'équipe le modifie dans
-- Supabase → Table Editor ; l'application le relit, sans nouvelle APK.
--
-- Les textes affichés sont en deux langues dans une colonne jsonb :
--   {"ar": "…", "fr": "…"}
-- =====================================================================

-- ---------------------------------------------------------------------
-- 1. Référentiel du Bac
-- ---------------------------------------------------------------------
create table if not exists public.regions (
  id          text primary key,              -- ex. 'tunis'
  name        jsonb not null,                -- {"ar","fr"}
  group_code  text not null                  -- ex. 'grand-tunis' (bonus géographique)
);

create table if not exists public.subjects (
  code   text primary key,                   -- ex. 'MG', 'M', 'SP'
  label  jsonb not null
);

create table if not exists public.bac_sections (
  id            text primary key,            -- ex. 'mathematiques'
  enum_code     text not null,               -- ex. 'MATHEMATIQUES'
  name          jsonb not null,
  coefficients  jsonb not null,              -- {"MG": 4, "M": 2, …} = formule FG
  subjects      text[] not null,             -- matières demandées dans le formulaire
  sort          int not null default 0
);

-- ---------------------------------------------------------------------
-- 2. Orientation : domaines, établissements, spécialités, scores
-- ---------------------------------------------------------------------
create table if not exists public.domains (
  id            text primary key,            -- ex. 'bac-inf'
  code          text not null,               -- ex. 'inf'
  target        text not null check (target in ('BAC', 'PREPA')),
  name          jsonb not null,
  description   jsonb,
  careers       jsonb,
  riasec_codes  text[] not null default '{}', -- lettres RIASEC liées (tâche 3)
  unique (target, code)
);

create table if not exists public.institutions (
  id            text primary key,            -- ex. 'ihec-carthage'
  name          jsonb not null,              -- texte ou {"ar","fr"}
  city          jsonb,
  region_id     text references public.regions (id),
  region_group  text,
  type          text not null                -- 'university', 'engineering-school'…
);

create table if not exists public.specialties (
  id              text primary key,          -- code du guide, ex. '10301' ou 'ept'
  target          text not null check (target in ('BAC', 'PREPA')),
  name            jsonb not null,
  domain_codes    text[] not null default '{}',
  institution_id  text not null references public.institutions (id),
  geo_bonus       boolean not null default false,
  sort            int not null default 0
);

-- Un score par (spécialité, section ou filière, ANNÉE).
-- Nouvelle année → on AJOUTE des lignes ; l'app prend l'année la plus récente.
create table if not exists public.admission_criteria (
  id                  bigint generated always as identity primary key,
  specialty_id        text not null references public.specialties (id) on delete cascade,
  year                int not null,
  type                text not null check (type in ('BAC', 'PREPA')),
  section             text references public.bac_sections (id), -- Bac
  min_score           numeric,                                   -- Bac : score du dernier orienté
  formula             text,                                      -- Bac : ex. 'FG + M + SP'
  extra_coefficients  jsonb not null default '{}',               -- Bac : {"M": 1, "SP": 1}
  track               text check (track in ('MP', 'PC', 'PT')),  -- Prépa
  first_rank          int,                                       -- Prépa
  max_rank            int,                                       -- Prépa : rang du dernier admis
  seats               int,
  estimated           boolean not null default false,
  source_url          text,
  checked_at          date
);
create index if not exists admission_criteria_specialty on public.admission_criteria (specialty_id, year);

-- Tests d'orientation par domaine (Bac, Prépa)
create table if not exists public.orientation_tests (
  id             text primary key,           -- 'bac' ou 'prepa'
  target_status  text not null,
  top_n          int not null,
  title          jsonb not null
);

create table if not exists public.test_questions (
  id       bigint generated always as identity primary key,
  test_id  text not null references public.orientation_tests (id) on delete cascade,
  number   int not null,                     -- numéro dans le test
  text     jsonb not null,
  options  jsonb not null,                   -- [{id, text, weights:[{domain, weight}]}]
  unique (test_id, number)
);

-- ---------------------------------------------------------------------
-- 3. Actualités, conseils, démarches, ressources, aide
-- ---------------------------------------------------------------------
create table if not exists public.news (
  id             int primary key,
  title          jsonb not null,
  summary        jsonb not null,
  required_docs  jsonb not null default '[]', -- liste de {"ar","fr"}
  source         jsonb not null,              -- organisme officiel
  source_url     text,
  published_at   date,
  deadline       date,                        -- null = pas de date unique
  category       text not null,
  category_name  jsonb not null,
  levels         text[] not null default '{}', -- 'BAC', 'PREPA', 'LICENCE'
  urgent         boolean not null default false,
  is_example     boolean not null default false,
  checked_at     date
);

create table if not exists public.article_categories (
  id    int primary key,
  name  jsonb not null
);

create table if not exists public.articles (
  id               int primary key,
  category_id      int not null references public.article_categories (id),
  emoji            text,
  reading_minutes  int not null default 1,
  title            jsonb not null,
  intro            jsonb not null,
  sections         jsonb not null default '[]', -- [{order, heading, body}]
  sources          jsonb not null default '[]'  -- [{label, url}]
);

create table if not exists public.document_categories (
  id           int primary key,
  icon         text,
  name         jsonb not null,
  description  jsonb,
  intro        jsonb,
  admin_info   jsonb not null,                -- {items:[{label,text}], officialSourceUrl, sourceLabel, updatedAt}
  is_example   boolean not null default false,
  sort         int not null default 0
);

-- Les identifiants des pièces ne changent jamais : les cases cochées
-- par les étudiants (dans user_kv) y font référence.
create table if not exists public.required_papers (
  id           int primary key,
  category_id  int not null references public.document_categories (id) on delete cascade,
  label        jsonb not null,
  sort         int not null default 0
);

create table if not exists public.resources (
  id           bigint generated always as identity primary key,
  kind         text not null check (kind in ('portal', 'pdf')),
  title        jsonb not null,
  description  jsonb,
  url          text not null,
  sort         int not null default 0
);

create table if not exists public.help_entries (
  id        int primary key,
  category  jsonb not null,
  question  jsonb not null,
  answer    jsonb not null
);

-- ---------------------------------------------------------------------
-- 4. Sécurité : tout le monde peut LIRE le contenu, personne ne peut
--    l'écrire depuis l'application (pas de politique INSERT/UPDATE/DELETE).
--    L'équipe le modifie depuis le tableau de bord Supabase.
-- ---------------------------------------------------------------------
do $$
declare t text;
begin
  foreach t in array array['regions', 'subjects', 'bac_sections', 'domains', 'institutions',
                           'specialties', 'admission_criteria', 'orientation_tests', 'test_questions',
                           'news', 'article_categories', 'articles', 'document_categories',
                           'required_papers', 'resources', 'help_entries']
  loop
    execute format('alter table public.%I enable row level security', t);
    execute format('drop policy if exists "contenu : lecture publique" on public.%I', t);
    execute format('create policy "contenu : lecture publique" on public.%I for select using (true)', t);
    execute format('grant select on public.%I to anon, authenticated', t);
  end loop;
end $$;
