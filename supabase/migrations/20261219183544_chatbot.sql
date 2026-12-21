-- =====================================================================
-- Khotwa · CHATBOT — historique des conversations
--
-- Les réponses sont fabriquées par la fonction serveur khotwa-chat
-- (supabase/functions/khotwa-chat/index.ts) à partir des tables de
-- contenu : aucune IA payante, chaque réponse vient de notre base.
-- =====================================================================
create table if not exists public.chat_messages (
  id          bigint generated always as identity primary key,
  user_id     uuid not null references auth.users (id) on delete cascade,
  role        text not null check (role in ('user', 'bot')),
  text        text not null,
  links       jsonb not null default '[]',   -- [{title, url}] (réponses du bot)
  chips       jsonb not null default '[]',   -- suggestions de questions
  created_at  timestamptz not null default now()
);
create index if not exists chat_messages_user on public.chat_messages (user_id, created_at);

-- Chaque étudiant ne lit, n'ajoute et n'efface que ses propres messages.
alter table public.chat_messages enable row level security;
drop policy if exists "chat : lecture du propriétaire" on public.chat_messages;
drop policy if exists "chat : ajout par le propriétaire" on public.chat_messages;
drop policy if exists "chat : suppression par le propriétaire" on public.chat_messages;
create policy "chat : lecture du propriétaire" on public.chat_messages
  for select using (auth.uid() = user_id);
create policy "chat : ajout par le propriétaire" on public.chat_messages
  for insert with check (auth.uid() = user_id);
create policy "chat : suppression par le propriétaire" on public.chat_messages
  for delete using (auth.uid() = user_id);
grant select, insert, delete on public.chat_messages to authenticated;

-- =====================================================================
-- Suite : surnoms des écoles (chat_aliases) et mémoire de la conversation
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
