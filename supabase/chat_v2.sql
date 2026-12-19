-- =====================================================================
-- Khotwa · chatbot v2
--  1. chat_aliases : les surnoms des écoles et spécialités, pour que le
--     chatbot comprenne « polytechnique », « sup com », « طب »…
--     → Pour lui apprendre un surnom : Table Editor → chat_aliases → Insert row.
--        kind = 'institution' (ref = id de la table institutions)
--        ou   = 'specialty'   (ref = id de la table specialties)
--  2. chat_messages.context : ce dont on parlait au message précédent
--     (pour comprendre « et SUP'COM ? » après « dernier rang EPT »).
-- =====================================================================

alter table public.chat_messages add column if not exists context jsonb;

create table if not exists public.chat_aliases (
  id    bigint generated always as identity primary key,
  alias text not null,
  kind  text not null check (kind in ('institution', 'specialty')),
  ref   text not null
);

alter table public.chat_aliases enable row level security;
drop policy if exists "contenu : lecture publique" on public.chat_aliases;
create policy "contenu : lecture publique" on public.chat_aliases for select using (true);
grant select on public.chat_aliases to anon, authenticated;

truncate public.chat_aliases;
insert into public.chat_aliases (alias, kind, ref) values
  -- Écoles d'ingénieurs
  ('ept', 'institution', 'ecole-polytechnique-de-tunisie-la-marsa-la-marsa'),
  ('polytechnique', 'institution', 'ecole-polytechnique-de-tunisie-la-marsa-la-marsa'),
  ('poly', 'institution', 'ecole-polytechnique-de-tunisie-la-marsa-la-marsa'),
  ('بوليتكنيك', 'institution', 'ecole-polytechnique-de-tunisie-la-marsa-la-marsa'),
  ('supcom', 'institution', 'ecole-superieure-des-communications-de-tunis-ariana-ariana'),
  ('sup com', 'institution', 'ecole-superieure-des-communications-de-tunis-ariana-ariana'),
  ('سوبكوم', 'institution', 'ecole-superieure-des-communications-de-tunis-ariana-ariana'),
  ('ensi', 'institution', 'ecole-nationale-des-sciences-de-l-informatique-manouba-manouba'),
  ('انسي', 'institution', 'ecole-nationale-des-sciences-de-l-informatique-manouba-manouba'),
  ('enit', 'institution', 'ecole-nationale-d-ingenieurs-de-tunis-tunis'),
  ('انيت', 'institution', 'ecole-nationale-d-ingenieurs-de-tunis-tunis'),
  -- « ingénieur » = toutes les écoles d'ingénieurs
  ('ingenieur', 'institution', 'ecole-polytechnique-de-tunisie-la-marsa-la-marsa'),
  ('ingenieur', 'institution', 'ecole-superieure-des-communications-de-tunis-ariana-ariana'),
  ('ingenieur', 'institution', 'ecole-nationale-des-sciences-de-l-informatique-manouba-manouba'),
  ('ingenieur', 'institution', 'ecole-nationale-d-ingenieurs-de-tunis-tunis'),
  ('مهندس', 'institution', 'ecole-polytechnique-de-tunisie-la-marsa-la-marsa'),
  ('مهندس', 'institution', 'ecole-superieure-des-communications-de-tunis-ariana-ariana'),
  ('مهندس', 'institution', 'ecole-nationale-des-sciences-de-l-informatique-manouba-manouba'),
  ('مهندس', 'institution', 'ecole-nationale-d-ingenieurs-de-tunis-tunis'),
  -- Prépas
  ('prepa', 'institution', 'ipeit-montfleury-tunis'),
  ('prepa', 'institution', 'ipeiem-el-manar-tunis'),
  ('تحضيري', 'institution', 'ipeit-montfleury-tunis'),
  ('تحضيري', 'institution', 'ipeiem-el-manar-tunis'),
  -- Médecine
  ('medecin', 'institution', 'fac-medecine-tunis-tunis'),
  ('medecin', 'institution', 'fac-medecine-monastir-monastir'),
  ('طب', 'institution', 'fac-medecine-tunis-tunis'),
  ('طب', 'institution', 'fac-medecine-monastir-monastir'),
  ('طبيب', 'institution', 'fac-medecine-tunis-tunis'),
  ('طبيب', 'institution', 'fac-medecine-monastir-monastir'),
  -- Droit, gestion, lettres
  ('droit', 'institution', 'fdspt-el-manar-tunis'),
  ('قانون', 'institution', 'fdspt-el-manar-tunis'),
  ('حقوق', 'institution', 'fdspt-el-manar-tunis'),
  ('تصرف', 'institution', 'ihec-carthage-tunis'),
  ('تصرف', 'institution', 'fseg-tunis-tunis'),
  ('9 avril', 'institution', 'fshst-faculte-du-9-avril-tunis'),
  -- Informatique
  ('info', 'specialty', '10309'),
  ('info', 'specialty', '10514'),
  ('info', 'specialty', '10517'),
  ('info', 'specialty', '10701'),
  ('info', 'specialty', '10702'),
  ('info', 'specialty', 'enit-informatique'),
  ('info', 'specialty', 'ensi'),
  ('اعلاميه', 'specialty', '10309'),
  ('اعلاميه', 'specialty', '10514'),
  ('اعلاميه', 'specialty', '10517'),
  ('اعلاميه', 'specialty', '10701'),
  ('اعلاميه', 'specialty', '10702'),
  ('اعلاميه', 'specialty', 'enit-informatique'),
  ('اعلاميه', 'specialty', 'ensi');
