-- =====================================================================
-- Khotwa · CONSEILS ENRICHIS
--
-- Chaque conseil a maintenant :
--   levels : les niveaux concernés (BAC, PREPA, LICENCE) — chaque étudiant
--            ne voit que les conseils de son niveau ;
--   blocks : du contenu riche, affiché par l'app après le texte :
--     {"type":"video","youtube":"<id>","title":"…","lang":"fr|ar|en","by":"…","note":{…}}
--     {"type":"testimony","who":{…},"text":{…},"url":"…"}      témoignage réel, avec sa source
--     {"type":"quiz","title":{…},"questions":[…],"options":[…],"results":[…]}  auto-évaluation
--     {"type":"tool","tool":"pomodoro|breathing|budget"}      outil interactif dans l'app
--     {"type":"tips","title":{…},"items":[…]}                  astuces
--     {"type":"links","title":{…},"items":[{"label":{…},"url":"…"}]}
--     {"type":"help","title":{…},"items":[{"label":{…},"phone":"…","note":{…}}]}
--     {"type":"action","label":{…},"target":"riasec|specialties|chat|resources"}
-- Le contenu se remplit avec seed.sql (généré par tool/build_seed.py).
-- =====================================================================
alter table public.articles add column if not exists levels text[] not null default '{BAC,PREPA,LICENCE}';
alter table public.articles add column if not exists blocks jsonb not null default '[]';
