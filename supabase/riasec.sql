-- =====================================================================
-- Khotwa · TEST RIASEC (Holland) — remplace le test MBTI
--
-- 6 profils : R Réaliste · I Investigateur · A Artistique · S Social
--             E Entreprenant · C Conventionnel
-- Les questions sont dans la base : l'équipe peut les corriger dans le
-- Table Editor. Le calcul est fait par la fonction serveur riasec-score
-- (supabase/functions/riasec-score/index.ts).
-- =====================================================================

-- Questions (lecture publique, comme tout le contenu)
create table if not exists public.riasec_questions (
  id         int primary key,
  dimension  char(1) not null check (dimension in ('R', 'I', 'A', 'S', 'E', 'C')),
  text       jsonb not null,                -- {"ar","fr"}
  sort       int not null default 0
);
alter table public.riasec_questions enable row level security;
drop policy if exists "contenu : lecture publique" on public.riasec_questions;
create policy "contenu : lecture publique" on public.riasec_questions for select using (true);
grant select on public.riasec_questions to anon, authenticated;

-- Résultats : chaque étudiant ne voit et n'ajoute que les siens
create table if not exists public.riasec_attempts (
  id          bigint generated always as identity primary key,
  user_id     uuid not null references auth.users (id) on delete cascade,
  code        text not null,                -- les 3 lettres les plus fortes, ex. 'IRC'
  scores      jsonb not null,               -- {"R": 80, "I": 93, …} en %
  answers     jsonb not null,               -- [{question_id, score}]
  created_at  timestamptz not null default now()
);
alter table public.riasec_attempts enable row level security;
drop policy if exists "riasec : lecture du propriétaire" on public.riasec_attempts;
drop policy if exists "riasec : ajout par le propriétaire" on public.riasec_attempts;
create policy "riasec : lecture du propriétaire" on public.riasec_attempts
  for select using (auth.uid() = user_id);
create policy "riasec : ajout par le propriétaire" on public.riasec_attempts
  for insert with check (auth.uid() = user_id);
grant select, insert on public.riasec_attempts to authenticated;

-- Les 18 questions (3 par profil), en arabe tunisien et en français.
-- Réponse de 1 (pas du tout moi) à 5 (tout à fait moi).
insert into public.riasec_questions (id, dimension, sort, text) values
  (1,  'R', 1,  '{"ar": "نحب نصلّح ولا نركّب الحاجات (بشكليت، مبلة، آلة).", "fr": "J''aime réparer ou monter des objets (vélo, meuble, appareil)."}'),
  (2,  'I', 2,  '{"ar": "نحب نفهم كيفاش وعلاش الحاجات تخدم.", "fr": "J''aime comprendre comment et pourquoi les choses fonctionnent."}'),
  (3,  'A', 3,  '{"ar": "نحب نرسم، نكتب، نعمل موسيقى ولا فيديوات.", "fr": "J''aime dessiner, écrire, faire de la musique ou des vidéos."}'),
  (4,  'S', 4,  '{"ar": "نحب نعاون الناس ونسمعلهم.", "fr": "J''aime aider les autres et les écouter."}'),
  (5,  'E', 5,  '{"ar": "نحب ننظّم مشروع ونسيّر مجموعة.", "fr": "J''aime organiser un projet et diriger un groupe."}'),
  (6,  'C', 6,  '{"ar": "نحب خدمتي تكون مرتّبة ومنظّمة.", "fr": "J''aime que mon travail soit bien rangé et organisé."}'),
  (7,  'R', 7,  '{"ar": "نفضّل الـTP والورشة على الدروس النظرية الطويلة.", "fr": "Je préfère les travaux pratiques et l''atelier aux longs cours théoriques."}'),
  (8,  'I', 8,  '{"ar": "كي نلقى تمرين رياضيات ولا فيزياء صعيب، نتحمّس نحلّو.", "fr": "Un problème difficile de maths ou de physique me motive."}'),
  (9,  'A', 9,  '{"ar": "ديما عندي أفكار جديدة ونحب نخلق حاجة جديدة.", "fr": "J''ai souvent des idées originales et j''aime créer quelque chose de nouveau."}'),
  (10, 'S', 10, '{"ar": "يعجبني نفسّر درس لصاحبي.", "fr": "Expliquer une leçon à un camarade me fait plaisir."}'),
  (11, 'E', 11, '{"ar": "نقنع الناس ونحكي قدّام الجمهور، ما يخوّفنيش.", "fr": "Convaincre les autres et parler en public ne me fait pas peur."}'),
  (12, 'C', 12, '{"ar": "نرتاح مع الأرقام، الجداول والميزانيات.", "fr": "Je suis à l''aise avec les chiffres, les tableaux et les budgets."}'),
  (13, 'R', 13, '{"ar": "نتخيّل روحي نخدم في شانطي، في معمل ولا برّا.", "fr": "Je m''imagine travailler sur un chantier, dans une usine ou dehors."}'),
  (14, 'I', 14, '{"ar": "نحب نعمل تجارب، نلوّج ونحلّل المعطيات.", "fr": "J''aime faire des expériences, chercher et analyser des données."}'),
  (15, 'A', 15, '{"ar": "نفضّل خدمة فيها حرية، من غير قواعد برشا.", "fr": "Je préfère un travail libre, sans règles trop strictes."}'),
  (16, 'S', 16, '{"ar": "نتخيّل روحي نخدم في الصحة، التعليم ولا العمل الاجتماعي.", "fr": "Je m''imagine travailler dans la santé, l''enseignement ou le social."}'),
  (17, 'E', 17, '{"ar": "نحب نعمل مشروعي الخاص نهار.", "fr": "J''aimerais créer ma propre entreprise un jour."}'),
  (18, 'C', 18, '{"ar": "نتبّع التعليمات بالضبط ونثبّت في غلطاتي.", "fr": "Je suis les consignes avec précision et je vérifie mes erreurs."}')
on conflict (id) do update set dimension = excluded.dimension, text = excluded.text, sort = excluded.sort;

-- Lettres RIASEC de chaque domaine (classification de Holland) : sert aux
-- recommandations. Modifiable dans le Table Editor (table domains).
update public.domains set riasec_codes = v.codes from (values
  ('bac-art',   array['A', 'R']),
  ('bac-dro',   array['E', 'S', 'C']),
  ('bac-ens',   array['S', 'A']),
  ('bac-ges',   array['E', 'C']),
  ('bac-inf',   array['I', 'C', 'R']),
  ('bac-ing',   array['R', 'I']),
  ('bac-let',   array['A', 'S']),
  ('bac-san',   array['I', 'S']),
  ('bac-sci',   array['I', 'R']),
  ('prepa-bio', array['I', 'R']),
  ('prepa-civ', array['R', 'C']),
  ('prepa-ele', array['R', 'I']),
  ('prepa-ind', array['E', 'C', 'R']),
  ('prepa-inf', array['I', 'C']),
  ('prepa-mec', array['R', 'I'])
) as v(id, codes)
where public.domains.id = v.id;
