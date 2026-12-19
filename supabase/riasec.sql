-- =====================================================================
-- Khotwa · TEST RIASEC (Holland) — remplace le test MBTI
--
-- 6 profils : R Réaliste · I Investigateur · A Artistique · S Social
--             E Entreprenant · C Conventionnel
-- Deux versions du test : Bac (lycéens) et Prépa (classes préparatoires),
-- 30 affirmations chacune (5 par profil), notées de 1 à 5.
-- Tout est dans la base : l'équipe peut corriger les textes dans le Table
-- Editor. Le calcul est fait par la fonction serveur riasec-score
-- (supabase/functions/riasec-score/index.ts).
-- =====================================================================

-- ---------------------------------------------------------------------
-- 1. Les 6 profils et leur description (affichée avec le résultat)
-- ---------------------------------------------------------------------
create table if not exists public.riasec_dimensions (
  letter        char(1) primary key check (letter in ('R', 'I', 'A', 'S', 'E', 'C')),
  name          jsonb not null,   -- {"ar","fr"}
  summary       jsonb not null,   -- ce qui caractérise ce profil
  strengths     jsonb not null,   -- ses points forts
  environments  jsonb not null,   -- où il s'épanouit
  sort          int not null
);

-- ---------------------------------------------------------------------
-- 2. Les affirmations du test (une version Bac, une version Prépa)
-- ---------------------------------------------------------------------
create table if not exists public.riasec_questions (
  id         int primary key,
  dimension  char(1) not null references public.riasec_dimensions (letter),
  audience   text not null default 'BAC' check (audience in ('BAC', 'PREPA')),
  text       jsonb not null,
  sort       int not null default 0
);

-- ---------------------------------------------------------------------
-- 3. Les résultats : chaque étudiant ne voit et n'ajoute que les siens
-- ---------------------------------------------------------------------
create table if not exists public.riasec_attempts (
  id               bigint generated always as identity primary key,
  user_id          uuid not null references auth.users (id) on delete cascade,
  code             text not null,     -- les 3 lettres les plus fortes, ex. 'IRC'
  scores           jsonb not null,    -- {"R": 80, "I": 93, …} en %
  answers          jsonb not null,    -- [{question_id, score}]
  recommendations  jsonb,             -- domaines et spécialités proposés
  created_at       timestamptz not null default now()
);

-- Mise à jour d'une base qui avait la première version du test
alter table public.riasec_questions add column if not exists audience text not null default 'BAC';
alter table public.riasec_attempts  add column if not exists recommendations jsonb;

-- Sécurité
alter table public.riasec_dimensions enable row level security;
alter table public.riasec_questions  enable row level security;
alter table public.riasec_attempts   enable row level security;
drop policy if exists "contenu : lecture publique" on public.riasec_dimensions;
drop policy if exists "contenu : lecture publique" on public.riasec_questions;
create policy "contenu : lecture publique" on public.riasec_dimensions for select using (true);
create policy "contenu : lecture publique" on public.riasec_questions  for select using (true);
drop policy if exists "riasec : lecture du propriétaire" on public.riasec_attempts;
drop policy if exists "riasec : ajout par le propriétaire" on public.riasec_attempts;
create policy "riasec : lecture du propriétaire" on public.riasec_attempts for select using (auth.uid() = user_id);
create policy "riasec : ajout par le propriétaire" on public.riasec_attempts for insert with check (auth.uid() = user_id);
grant select on public.riasec_dimensions, public.riasec_questions to anon, authenticated;
grant select, insert on public.riasec_attempts to authenticated;

-- ---------------------------------------------------------------------
-- 4. Contenu
-- ---------------------------------------------------------------------
insert into public.riasec_dimensions (letter, sort, name, summary, strengths, environments) values
('R', 1, '{"ar":"واقعي","fr":"Réaliste"}',
 '{"ar":"تحب تعمل حاجات ملموسة: تصلّح، تركّب، تبني، وتشوف نتيجة خدمتك بعينيك.","fr":"Tu aimes agir concrètement : réparer, monter, construire, et voir le résultat de ton travail."}',
 '{"ar":"حس عملي، مهارة في اليدين، صبر","fr":"Sens pratique, habileté manuelle, persévérance"}',
 '{"ar":"الورشة، الشانطي، المعمل، الميدان","fr":"Atelier, chantier, usine, terrain"}'),
('I', 2, '{"ar":"باحث","fr":"Investigateur"}',
 '{"ar":"تحب تفهم، تحلّل وتحل مشاكل صعيبة بالتفكير والمنطق.","fr":"Tu aimes comprendre, analyser et résoudre des problèmes complexes par la réflexion."}',
 '{"ar":"فضول، دقة، فكر نقدي","fr":"Curiosité, rigueur, esprit critique"}',
 '{"ar":"المخبر، البحث العلمي، الإعلامية، الطب","fr":"Laboratoire, recherche, informatique, médecine"}'),
('A', 3, '{"ar":"فنّان","fr":"Artistique"}',
 '{"ar":"تحتاج تخلق وتعبّر على أفكارك بطريقة جديدة ومتاعك.","fr":"Tu as besoin de créer et d''exprimer tes idées de façon originale."}',
 '{"ar":"خيال، ذوق، استقلالية","fr":"Imagination, sens esthétique, autonomie"}',
 '{"ar":"الديزاين، الهندسة المعمارية، الاتصال، الإعلام","fr":"Design, architecture, communication, médias"}'),
('S', 4, '{"ar":"اجتماعي","fr":"Social"}',
 '{"ar":"تحب تعاون الناس، تقرّي، تداوي وتخدم مع الآخرين.","fr":"Tu aimes aider, enseigner, soigner et travailler avec les autres."}',
 '{"ar":"إصغاء، تعاطف، بيداغوجيا","fr":"Écoute, empathie, pédagogie"}',
 '{"ar":"الصحة، التعليم، العمل الاجتماعي، الموارد البشرية","fr":"Santé, enseignement, social, ressources humaines"}'),
('E', 5, '{"ar":"مبادر","fr":"Entreprenant"}',
 '{"ar":"تحب تقنع، تنظّم، تسيّر وتاخذ المبادرة.","fr":"Tu aimes convaincre, organiser, diriger et prendre des initiatives."}',
 '{"ar":"قيادة، إقناع، حب التحدي","fr":"Leadership, persuasion, goût du défi"}',
 '{"ar":"التصرف، التجارة، القانون، المشاريع الخاصة","fr":"Gestion, commerce, droit, entrepreneuriat"}'),
('C', 6, '{"ar":"منظّم","fr":"Conventionnel"}',
 '{"ar":"تحب النظام، الدقة والطرق الواضحة.","fr":"Tu aimes l''ordre, la précision et les méthodes claires."}',
 '{"ar":"تنظيم، ثقة، انتباه للتفاصيل","fr":"Organisation, fiabilité, souci du détail"}',
 '{"ar":"المحاسبة، المالية، الإدارة، الجودة","fr":"Comptabilité, finance, administration, qualité"}')
on conflict (letter) do update set name = excluded.name, summary = excluded.summary,
  strengths = excluded.strengths, environments = excluded.environments, sort = excluded.sort;

-- Les anciennes questions (première version, 18 questions) sont remplacées.
delete from public.riasec_questions;

-- Version Bac (ids 1 à 30), mélangée : R I A S E C, R I A S E C, …
insert into public.riasec_questions (id, dimension, audience, sort, text) values
(1,'R','BAC',1,'{"ar":"كي تطيح آلة في الدار، نحاول نفهم المشكل ونصلّحها وحدي.","fr":"Quand un appareil tombe en panne à la maison, j''essaie de comprendre la panne et de le réparer moi-même."}'),
(2,'I','BAC',2,'{"ar":"كي نقرا قانون ولا قاعدة، نحب نعرف منين جات وعلاش صحيحة.","fr":"Quand j''apprends une formule, je veux savoir d''où elle vient et pourquoi elle est vraie."}'),
(3,'A','BAC',3,'{"ar":"نحتاج نعبّر على روحي بحاجة نخلقها: رسم، كتابة، موسيقى، تصوير ولا ديزاين.","fr":"J''ai besoin de m''exprimer à travers une création : dessin, écriture, musique, photo ou design."}'),
(4,'S','BAC',4,'{"ar":"صحابي ديما يجيوني يحكيولي على مشاكلهم، ونعرف نسمعلهم.","fr":"Mes amis viennent souvent me parler de leurs problèmes, et je sais les écouter."}'),
(5,'E','BAC',5,'{"ar":"في خدمة جماعية، نحكي أنا بطبيعتي ونقسّم المهام.","fr":"Dans un travail de groupe, je prends naturellement la parole pour répartir les tâches."}'),
(6,'C','BAC',6,'{"ar":"نبرمج المراجعة متاعي من قبل ونحترم البرنامج.","fr":"Je planifie mes révisions à l''avance et je respecte mon planning."}'),
(7,'R','BAC',7,'{"ar":"نفهم خير كي نخدم بيدي (ماكيت، TP، تركيب) من كي نقرا برك.","fr":"Je comprends mieux une notion en la manipulant (maquette, TP, montage) qu''en la lisant."}'),
(8,'I','BAC',8,'{"ar":"نجم نقعد برشا وقت على تمرين صعيب من غير ما نسلّم، باش نلقى الحل.","fr":"Je peux rester longtemps sur un exercice difficile sans abandonner, juste pour trouver la solution."}'),
(9,'A','BAC',9,'{"ar":"نلاحظ بالزربة شنوّة الزين ولا المعمول بالغلط في حاجة، أفيش ولا بناية.","fr":"Je remarque vite ce qui est beau ou mal conçu dans un objet, une affiche ou un bâtiment."}'),
(10,'S','BAC',10,'{"ar":"يفرّحني بالحق نفسّر درس لصاحبي حتى يفهم.","fr":"Expliquer une leçon à un camarade jusqu''à ce qu''il comprenne me fait vraiment plaisir."}'),
(11,'E','BAC',11,'{"ar":"نحب نقنع الناس برأيي، حتى كي ما يكونوش متفقين معايا في الأول.","fr":"J''aime convaincre les autres de mon point de vue, même s''ils ne sont pas d''accord au départ."}'),
(12,'C','BAC',12,'{"ar":"كراريسي وملفاتي مرتّبين: نلقى كل شي بالزربة.","fr":"Mes cahiers et mes fichiers sont bien classés : je retrouve tout rapidement."}'),
(13,'R','BAC',13,'{"ar":"خدمة فيها حركة، في الميدان ولا في ورشة، تشدّني أكثر من مكتب طول النهار.","fr":"Un métier où je bouge, sur le terrain ou en atelier, m''attire plus qu''un bureau toute la journée."}'),
(14,'I','BAC',14,'{"ar":"نقرا ولا نتفرّج على حاجات علمية (الفضاء، جسم الإنسان، الذكاء الاصطناعي) على خاطر يعجبني، موش للامتحان.","fr":"Je lis ou regarde des contenus scientifiques (espace, corps humain, IA) par curiosité, pas pour un examen."}'),
(15,'A','BAC',15,'{"ar":"في الفرض، نفضّل موضوع حر نجم نقترح فيه فكرتي.","fr":"Pour un devoir, je préfère un sujet libre où je peux proposer ma propre idée."}'),
(16,'S','BAC',16,'{"ar":"نحس روحي نافع كي نشارك في عمل تطوعي ولا جمعياتي.","fr":"Je me sens utile quand je participe à une action bénévole ou associative."}'),
(17,'E','BAC',17,'{"ar":"ننظّم تظاهرة (خرجة، نادي، جمع تبرعات) ونكمّلها للآخر، هاذا يحمّسني.","fr":"Organiser un événement (sortie, club, collecte) et le mener jusqu''au bout me motive."}'),
(18,'C','BAC',18,'{"ar":"نعاود نقرا خدمتي باش نصلّح الغلطات الصغار قبل ما نسلّمها.","fr":"Je relis mon travail pour corriger les petites erreurs avant de le rendre."}'),
(19,'R','BAC',19,'{"ar":"نحب نشوف نتيجة ملموسة في آخر خدمتي: حاجة تخدم، بناء.","fr":"J''aime voir un résultat concret à la fin de mon travail : un objet qui fonctionne, une construction."}'),
(20,'I','BAC',20,'{"ar":"قبل ما نصدّق معلومة، نلوّج على دليل ولا نثبّت في المصدر.","fr":"Avant de croire une information, je cherche des preuves ou je vérifie la source."}'),
(21,'A','BAC',21,'{"ar":"القواعد الصارمة برشا والخدمة اللي تتعاود تقلّقني بالزربة.","fr":"Les règles trop strictes et les tâches répétitives me démotivent rapidement."}'),
(22,'S','BAC',22,'{"ar":"في المجموعة، نردّ بالي حتى حد ما يتنحّى على جنب.","fr":"Dans un groupe, je fais attention à ce que personne ne soit mis à l''écart."}'),
(23,'E','BAC',23,'{"ar":"فكرة نعمل نهار مشروعي ولا شركتي الخاصة تشدّني.","fr":"L''idée de créer un jour ma propre entreprise ou mon propre projet m''attire."}'),
(24,'C','BAC',24,'{"ar":"نرتاح مع الأرقام، الجداول والحسابات الدقيقة.","fr":"Je suis à l''aise avec les chiffres, les tableaux et les calculs précis."}'),
(25,'R','BAC',25,'{"ar":"يعجبني نستعمل أدوات، ماكينات ولا آلات قيس بدقة.","fr":"Utiliser des outils, des machines ou des instruments de mesure avec précision me plaît."}'),
(26,'I','BAC',26,'{"ar":"يهمّني نحلّل نتائج تجربة ولا إحصائيات باش نخرج باستنتاج.","fr":"Analyser les résultats d''une expérience ou des statistiques pour en tirer une conclusion m''intéresse."}'),
(27,'A','BAC',27,'{"ar":"نجم نقعد ساعات نحسّن مشروع إبداعي متاعي، حتى من غير عدد.","fr":"Je peux passer des heures à améliorer un projet créatif personnel, même sans note à la clé."}'),
(28,'S','BAC',28,'{"ar":"نتخيّل روحي نخدم مع الناس: نداوي، نقرّي ولا نرافق.","fr":"Je m''imagine travailler au contact des gens : soigner, enseigner ou accompagner."}'),
(29,'E','BAC',29,'{"ar":"نقبل نخاطر بحساب باش نوصل لنتيجة خير.","fr":"Je suis prêt(e) à prendre des risques calculés pour obtenir un meilleur résultat."}'),
(30,'C','BAC',30,'{"ar":"نفضّل تعليمات واضحة وطريقة معروفة على الارتجال.","fr":"Je préfère des consignes claires et une méthode établie plutôt que l''improvisation."}');

-- Version Prépa (ids 101 à 130)
insert into public.riasec_questions (id, dimension, audience, sort, text) values
(101,'R','PREPA',1,'{"ar":"في الـTP، نحب نركّب الجهاز بيدي ونخلّيه يخدم بالحق.","fr":"En TP, j''aime monter le dispositif moi-même et le faire fonctionner réellement."}'),
(102,'I','PREPA',2,'{"ar":"برهان رياضي زين يعطيني فرحة حقيقية.","fr":"Une démonstration mathématique élégante me procure une vraie satisfaction."}'),
(103,'A','PREPA',3,'{"ar":"تصميم واجهة ولا تجربة استعمال متاع تطبيقة يهمّني قد الكود متاعها.","fr":"Concevoir l''interface ou l''expérience d''une application m''intéresse autant que son code."}'),
(104,'S','PREPA',4,'{"ar":"يفرّحني نعاون صاحبي يلحق في الـkhôlle ولا الـTD.","fr":"Aider un camarade à rattraper son retard en khôlle ou en TD me fait plaisir."}'),
(105,'E','PREPA',5,'{"ar":"نشوف روحي نسيّر فريق ولا مشروع صناعي بعد سنين.","fr":"Je me vois diriger une équipe ou un projet industriel dans quelques années."}'),
(106,'C','PREPA',6,'{"ar":"عندي برنامج مراجعة مضبوط بين الـDS، الـkhôlles والفروض.","fr":"Je tiens un planning de révision précis entre les DS, les khôlles et les devoirs."}'),
(107,'R','PREPA',7,'{"ar":"نصمّم ونصنع قطعة، دارة ولا prototype، هاذا يحمّسني أكثر من برهان على السبورة.","fr":"Concevoir puis fabriquer une pièce, un circuit ou un prototype me motive plus qu''une démonstration au tableau."}'),
(108,'I','PREPA',8,'{"ar":"قدّام مسألة مفتوحة، نحب نبني نموذج ونجرّبو.","fr":"Face à un problème ouvert, j''aime construire un modèle et le tester."}'),
(109,'A','PREPA',9,'{"ar":"في مشروع، نحب نقترح حلول جديدة موش الطرق الكلاسيكية.","fr":"Dans un projet, j''aime proposer des solutions originales plutôt que les méthodes classiques."}'),
(110,'S','PREPA',10,'{"ar":"نحب خدمتي كمهندس يكون عندها أثر مباشر على حياة الناس (صحة، ماء، طاقة).","fr":"Je veux que mon futur métier d''ingénieur ait un impact direct sur la vie des gens (santé, eau, énergie)."}'),
(111,'E','PREPA',11,'{"ar":"نعمل start-up تكنولوجية، مشروع يحمّسني.","fr":"Lancer une start-up technologique est un projet qui me motive."}'),
(112,'C','PREPA',12,'{"ar":"نكتب تقرير مضبوط، بالمعايير وتقديم نظيف، هاذا يناسبني.","fr":"Rédiger un rapport rigoureux, avec des normes et une présentation soignée, me convient."}'),
(113,'R','PREPA',13,'{"ar":"نتخيّل روحي مهندس في شانطي، في معمل ولا في موقع إنتاج.","fr":"Je m''imagine ingénieur(e) sur un chantier, dans une usine ou sur un site de production."}'),
(114,'I','PREPA',14,'{"ar":"البحث العلمي ولا الدكتوراه طرق نجم نفكّر فيها.","fr":"La recherche scientifique ou un doctorat sont des voies que je pourrais envisager."}'),
(115,'A','PREPA',15,'{"ar":"الهندسة المعمارية، تصميم المنتوج ولا جمال البناية حاجات تهمّني.","fr":"L''architecture, le design produit ou l''esthétique d''un ouvrage comptent pour moi."}'),
(116,'S','PREPA',16,'{"ar":"نقرّي ولا نكوّن ناس، حاجة تشدّني.","fr":"Enseigner ou former d''autres personnes est une perspective qui m''attire."}'),
(117,'E','PREPA',17,'{"ar":"نقدّم وندافع على مشروع قدّام لجنة ولا كليان، ما يخوّفنيش.","fr":"Présenter et défendre un projet devant un jury ou des clients ne me fait pas peur."}'),
(118,'C','PREPA',18,'{"ar":"نثبّت في الحسابات، الوحدات والـordres de grandeur، هاذي عادة عندي.","fr":"Vérifier les calculs, les unités et les ordres de grandeur fait partie de mes réflexes."}'),
(119,'R','PREPA',19,'{"ar":"يهمّني نفهم كيفاش تخدم ماكينة بالحق (موتور، توربين، روبو).","fr":"Comprendre le fonctionnement concret d''une machine (moteur, turbine, robot) m''intéresse."}'),
(120,'I','PREPA',20,'{"ar":"الخوارزميات، المعطيات والذكاء الاصطناعي يشدّو فضولي.","fr":"Les algorithmes, les données et l''intelligence artificielle éveillent ma curiosité."}'),
(121,'A','PREPA',21,'{"ar":"نرتاح أكثر في مشروع حر من cahier des charges صارم برشا.","fr":"Je m''épanouis davantage dans un projet libre que dans un cahier des charges très rigide."}'),
(122,'S','PREPA',22,'{"ar":"نخدم خير في فريق فيه تعاون من المنافسة الفردية.","fr":"Je travaille mieux dans une équipe où l''entraide est forte qu''en compétition individuelle."}'),
(123,'E','PREPA',23,'{"ar":"الجانب الاقتصادي متاع المشروع (الكلفة، السوق، المربوحية) يهمّني.","fr":"Les aspects économiques d''un projet (coûts, marché, rentabilité) m''intéressent."}'),
(124,'C','PREPA',24,'{"ar":"تسيير الجودة، الإجراءات واللوجستيك يهمّوني.","fr":"La gestion de la qualité, des procédures et de la logistique m''intéresse."}'),
(125,'R','PREPA',25,'{"ar":"نفضّل المسائل اللي عندها تطبيق فيزيائي مباشر على المسائل المجرّدة برك.","fr":"Je préfère les problèmes avec une application physique directe aux problèmes purement abstraits."}'),
(126,'I','PREPA',26,'{"ar":"نحاول نفهم منين جات الغلطة، موش نصلّحها برك.","fr":"Je cherche à comprendre l''origine d''une erreur plutôt que de simplement la corriger."}'),
(127,'A','PREPA',27,'{"ar":"يعجبني نقدّم مشروع بطريقة مرئية (رسومات، عروض، فيديوات).","fr":"Présenter un projet de façon visuelle (schémas, présentations, vidéos) me plaît."}'),
(128,'S','PREPA',28,'{"ar":"الأخلاق والمسؤولية الاجتماعية متاع التكنولوجيا حاجات تشغلني.","fr":"L''éthique et la responsabilité sociale de la technologie me préoccupent."}'),
(129,'E','PREPA',29,'{"ar":"ناخذ القرار بسهولة، حتى كي ما تكونش عندي المعلومات الكل.","fr":"Je prends facilement des décisions, même quand toutes les informations ne sont pas disponibles."}'),
(130,'C','PREPA',30,'{"ar":"نفضّل محيط خدمة منظّم، بأهداف وقواعد واضحة.","fr":"Je préfère un environnement de travail structuré, avec des objectifs et des règles claires."}');

-- Chaque question appartient à un profil existant.
alter table public.riasec_questions drop constraint if exists riasec_questions_dimension_fkey;
alter table public.riasec_questions add constraint riasec_questions_dimension_fkey
  foreign key (dimension) references public.riasec_dimensions (letter);

-- ---------------------------------------------------------------------
-- 5. Lettres RIASEC de chaque domaine (classification de Holland) :
--    sert aux recommandations. Modifiable dans la table domains.
-- ---------------------------------------------------------------------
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

-- ---------------------------------------------------------------------
-- v3 : test plus court — 18 questions par version (3 par profil).
-- Les autres sont mises de côté (active = false), pas supprimées :
-- l'équipe peut en réactiver une dans le Table Editor (colonne active).
-- ---------------------------------------------------------------------
alter table public.riasec_questions add column if not exists active boolean not null default true;
update public.riasec_questions set active = true;
update public.riasec_questions set active = false where id in (
  19, 25, 8, 20, 15, 21, 4, 22, 17, 29, 18, 24,
  119, 125, 120, 126, 121, 127, 104, 128, 123, 129, 118, 130
);
