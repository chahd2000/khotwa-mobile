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
