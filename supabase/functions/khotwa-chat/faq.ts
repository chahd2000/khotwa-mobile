// =====================================================================
// Khotwa · chatbot · la BASE DE CONNAISSANCES
//
// Questions-réponses sur les études en Tunisie : diplômes, Bac et
// orientation, prépa et concours, licence, matières, choisir sa voie.
// Elle complète les tables Supabase (domaines, sections, FAQ de l'app).
//
// Pour ajouter une réponse : copier un bloc { keys, q, a } et le modifier.
//   keys : mots ou expressions qui déclenchent la réponse (fr, arabe, tunisien
//          en lettres latines). Une expression de 2 mots compte double.
//   q    : la question type (elle sert aussi de bouton de suggestion).
//   a    : la réponse, en français et en tunisien.
// Règle : pas de chiffre qui change chaque année (scores, dates, frais) ;
// ceux-là viennent des tables Supabase ou des sites officiels.
// =====================================================================

export type FaqEntry = {
  keys: string[];
  q: { fr: string; ar: string };
  a: { fr: string; ar: string };
  link?: { title: string; url: string };
};

const ORIENTATION = { title: "orientation.tn", url: "https://www.orientation.tn" };
const CONCOURS = { title: "concours-ingenieurs.rnu.tn", url: "https://concours-ingenieurs.rnu.tn" };
const MES = { title: "mes.tn", url: "https://www.mes.tn" };

export const FAQ: FaqEntry[] = [
  // ------------------------------------------------------------------
  // 1. Les diplômes
  // ------------------------------------------------------------------
  {
    keys: ["licence", "licences", "ijaza", "اجازه", "licence fondamentale", "licence appliquee"],
    q: { fr: "C'est quoi une licence ?", ar: "شنوّة هي الإجازة؟" },
    a: {
      fr: "La licence est le premier diplôme universitaire : 3 ans (6 semestres, 180 crédits) dans le système LMD.\n• Licence fondamentale : plus théorique, elle prépare surtout au master et à la recherche.\n• Licence appliquée : plus pratique (stages, projets), elle prépare au travail dès la sortie ; on la trouve beaucoup dans les ISET.\nAprès la licence : le travail, un master, ou certains concours (écoles d'ingénieurs, fonction publique).",
      ar: "الإجازة هي أول شهادة جامعية: 3 سنين (6 سداسيات، 180 رصيد) في نظام إمد.\n• الإجازة الأساسية: نظرية أكثر، تحضّر للماجستير والبحث.\n• الإجازة التطبيقية: عملية أكثر (ستاجات، مشاريع)، تحضّرك للخدمة طول؛ برشا منها في الـISET.\nبعد الإجازة: الخدمة، الماجستير، ولا بعض المناظرات (مدارس المهندسين، الوظيفة العمومية).",
    },
  },
  {
    keys: ["master", "mastere", "ماجستير", "ماستر", "master recherche", "master professionnel"],
    q: { fr: "C'est quoi un master ?", ar: "شنوّة هو الماجستير؟" },
    a: {
      fr: "Le master (mastère) se fait en 2 ans après la licence.\n• Master de recherche : il mène au doctorat et à l'enseignement supérieur.\n• Master professionnel : il prépare à un métier précis, souvent avec un stage long.\nL'admission se fait sur dossier (moyennes, rang, parfois entretien) : des résultats réguliers pendant la licence comptent beaucoup.",
      ar: "الماجستير يتقرا في عامين بعد الإجازة.\n• ماجستير بحث: يوصّل للدكتوراه وللتدريس في الجامعة.\n• ماجستير مهني: يحضّرك لخدمة بالضبط، وعادة فيه ستاج طويل.\nالقبول بالملف (المعدلات، الترتيب، وساعات مقابلة): النتائج المستقرة في الإجازة تحسب برشا.",
    },
    link: MES,
  },
  {
    keys: ["doctorat", "doctorant", "these", "phd", "دكتوراه", "اطروحه"],
    q: { fr: "C'est quoi le doctorat ?", ar: "شنوّة هي الدكتوراه؟" },
    a: {
      fr: "Le doctorat est le plus haut diplôme : environ 3 ans de recherche après un master (ou un diplôme d'ingénieur), dans un laboratoire, avec un directeur de thèse. On termine par la soutenance d'une thèse. Il ouvre vers l'enseignement universitaire, la recherche et les postes d'expert.",
      ar: "الدكتوراه هي أعلى شهادة: قريب 3 سنين بحث بعد الماجستير (ولا شهادة مهندس)، في مخبر، مع أستاذ مؤطّر. تكمّل بمناقشة أطروحة. تحلّلك التدريس في الجامعة، البحث وخدمات الخبراء.",
    },
  },
  {
    keys: ["diplome ingenieur", "devenir ingenieur", "etre ingenieur", "ingenieur", "مهندس", "نولي مهندس", "mohandes"],
    q: { fr: "Comment devenir ingénieur en Tunisie ?", ar: "كيفاش نولّي مهندس في تونس؟" },
    a: {
      fr: "Le diplôme national d'ingénieur se prépare en 5 ans après le Bac. Trois voies :\n• Prépa (2 ans, MP, PC, T ou BG) puis le concours national et 3 ans en école d'ingénieurs (ENIT, EPT, ENSI, SUP'COM, ENIS, ENIM…).\n• Un cursus intégré de 5 ans dans certaines écoles, accessible directement après le Bac par l'orientation (par exemple l'INSAT).\n• Après une licence, par les concours spécifiques ouverts à certains licenciés.\nÉcris « dernier rang EPT » ou « mes chances à SUP'COM » pour voir les chiffres.",
      ar: "شهادة المهندس الوطنية تتقرا في 5 سنين بعد الباك. فما 3 طرق:\n• التحضيري (عامين، MP ولا PC ولا T ولا BG) وبعدها المناظرة الوطنية و3 سنين في مدرسة مهندسين (ENIT، EPT، ENSI، SUP'COM، ENIS، ENIM…).\n• مسار مندمج 5 سنين في بعض المدارس، تدخلو طول بعد الباك بالتوجيه (مثلا INSAT).\n• بعد الإجازة، بالمناظرات الخاصة المفتوحة لبعض الإجازات.\nاكتب «آخر ترتيب EPT» ولا «حظوظي في SUP'COM» باش تشوف الأرقام.",
    },
    link: CONCOURS,
  },
  {
    keys: ["iset", "etudes technologiques", "technicien superieur", "معهد الدراسات التكنولوجية", "ايزات"],
    q: { fr: "C'est quoi un ISET ?", ar: "شنوّة هو الـISET؟" },
    a: {
      fr: "Les ISET (Instituts supérieurs des études technologiques) forment en 3 ans des techniciens supérieurs avec une licence appliquée : génie électrique, mécanique, informatique, gestion… La formation est très pratique (TP, stages en entreprise). Après, on peut travailler tout de suite, ou continuer (master professionnel, concours d'ingénieurs pour licenciés).",
      ar: "الـISET (المعاهد العليا للدراسات التكنولوجية) تكوّن في 3 سنين تقنيين سامين بإجازة تطبيقية: هندسة كهربائية، ميكانيك، إعلامية، تصرف… التكوين عملي برشا (أشغال تطبيقية، ستاجات في الشركات). بعدها تنجم تخدم طول، ولا تكمّل (ماجستير مهني، مناظرات المهندسين للمجازين).",
    },
  },
  {
    keys: ["medecine", "medecin", "طب", "طبيب", "fac de medecine", "tbib"],
    q: { fr: "Comment se passent les études de médecine ?", ar: "كيفاش تتعدّى قراية الطب؟" },
    a: {
      fr: "Médecine : environ 7 ans pour devenir médecin généraliste (cours, puis stages à l'hôpital et thèse), puis le résidanat (concours) pour se spécialiser. C'est l'une des filières qui demandent les scores les plus élevés au Bac, surtout en sciences expérimentales et en maths. Il faut aimer la biologie, être endurant et à l'aise avec les malades.\nÉcris « mes chances en médecine » pour comparer ton score.",
      ar: "الطب: قريب 7 سنين باش تولّي طبيب عام (دروس، بعدها ستاجات في السبيطار وأطروحة)، وبعدها الريزيدانا (مناظرة) باش تتخصّص. من أكثر الشعب اللي تطلب سكور عالي في الباك، خاصة علوم تجريبية ورياضيات. لازمك تحب البيولوجيا، تصبر، وتكون مرتاح مع المرضى.\nاكتب «حظوظي في الطب» باش تقارن السكور متاعك.",
    },
  },
  {
    keys: ["pharmacie", "pharmacien", "صيدله", "صيدلي", "farmasi"],
    q: { fr: "Comment se passent les études de pharmacie ?", ar: "كيفاش تتعدّى قراية الصيدلة؟" },
    a: {
      fr: "Pharmacie : 6 ans pour le diplôme de docteur en pharmacie (2 ans de premier cycle, puis 4 ans de deuxième cycle avec stages), puis un résidanat possible pour se spécialiser (biologie médicale, pharmacie hospitalière ou industrielle). Métiers : pharmacien d'officine, d'hôpital, dans l'industrie du médicament, en laboratoire d'analyses.",
      ar: "الصيدلة: 6 سنين باش تاخو شهادة دكتور في الصيدلة (عامين مرحلة أولى، وبعدها 4 سنين مرحلة ثانية فيها ستاجات)، وبعدها تنجم تعدّي ريزيدانا باش تتخصّص (بيولوجيا طبية، صيدلة استشفائية ولا صناعية). الخدمات: صيدلي في فارماسي، في سبيطار، في صناعة الدواء، في مخبر تحاليل.",
    },
  },
  {
    keys: ["medecine dentaire", "dentiste", "dentaire", "طب الاسنان", "اسنان"],
    q: { fr: "Comment devenir dentiste ?", ar: "كيفاش نولّي طبيب أسنان؟" },
    a: {
      fr: "La médecine dentaire se fait dans une faculté de médecine dentaire (en Tunisie, à Monastir), en plusieurs années d'études avec beaucoup de pratique clinique, et se termine par une thèse. L'accès se fait par l'orientation après le Bac, avec un score élevé. Il faut de la précision manuelle et aimer le contact avec les patients.",
      ar: "طب الأسنان يتقرا في كلية طب الأسنان (في تونس، في المنستير)، سنين قراية فيها برشا تطبيق مع المرضى، وتكمّل بأطروحة. الدخول بالتوجيه بعد الباك، بسكور عالي. لازمك يد دقيقة وتحب التعامل مع المرضى.",
    },
  },
  {
    keys: ["architecture", "architecte", "enau", "هندسه معماريه", "مهندس معماري"],
    q: { fr: "Comment devenir architecte ?", ar: "كيفاش نولّي مهندس معماري؟" },
    a: {
      fr: "On devient architecte en suivant le cursus du diplôme national d'architecte, par exemple à l'École nationale d'architecture et d'urbanisme de Tunis (ENAU), accessible après le Bac par l'orientation. Certaines filières d'art et d'architecture demandent un test d'aptitude. On y apprend le dessin, la conception, les structures et l'urbanisme, avec beaucoup de projets.",
      ar: "تولّي مهندس معماري كي تقرا مسار الشهادة الوطنية في الهندسة المعمارية، مثلا في المدرسة الوطنية للهندسة المعمارية والتعمير بتونس (ENAU)، تدخلها بعد الباك بالتوجيه. بعض شعب الفنون والهندسة المعمارية تطلب اختبار كفاءة. تتعلّم الرسم، التصميم، الهياكل والتعمير، مع برشا مشاريع.",
    },
  },
  {
    keys: ["public prive", "universite privee", "fac privee", "ecole privee", "prive", "خاصه", "جامعه خاصه"],
    q: { fr: "Université publique ou privée ?", ar: "جامعة عمومية ولا خاصة؟" },
    a: {
      fr: "• Public : presque gratuit, accès par l'orientation selon ton score.\n• Privé : payant (frais par an), accès sur dossier, souvent avec des petits groupes.\nAvant de choisir le privé, vérifie que la formation est habilitée par le ministère de l'Enseignement supérieur (diplôme reconnu), et compare les stages et les débouchés des anciens.",
      ar: "• العمومي: تقريبا ببلاش، الدخول بالتوجيه حسب السكور متاعك.\n• الخاص: بالفلوس (معاليم كل عام)، الدخول بالملف، وعادة مجموعات صغيرة.\nقبل ما تختار الخاص، ثبّت اللي التكوين مُصادق عليه من وزارة التعليم العالي (شهادة معترف بيها)، وقارن الستاجات والخدمة متاع اللي قراو قبلك.",
    },
    link: MES,
  },
  {
    keys: ["etudier a l etranger", "etudier en france", "etudier en allemagne", "etranger", "france", "allemagne", "برا", "الخارج", "فرانسا", "المانيا"],
    q: { fr: "Peut-on étudier à l'étranger après le Bac ?", ar: "نجم نقرا برا بعد الباك؟" },
    a: {
      fr: "Oui. Pendant l'orientation, le ministère propose des places à l'étranger pour certains bacheliers (par exemple vers la France ou l'Allemagne), avec des journées dédiées. On peut aussi candidater soi-même (Campus France pour la France, par exemple). Il faut préparer tôt : niveau de langue, dossier, budget et logement. Regarde aussi les bourses dans l'onglet Actualités.",
      ar: "إي. في التوجيه، الوزارة تعطي بلايص برا لبعض الناجحين في الباك (مثلا فرانسا ولا ألمانيا)، مع أيام خاصة بيها. تنجم زادة تترشّح وحدك (Campus France لفرانسا مثلا). لازم تحضّر بكري: مستوى اللغة، الملف، الفلوس والسكنى. شوف زادة المنح في صفحة الأخبار.",
    },
  },

  // ------------------------------------------------------------------
  // 2. Le Bac et l'orientation
  // ------------------------------------------------------------------
  {
    keys: ["orientation", "orientation universitaire", "tours orientation", "tour principal", "tour final", "deuxieme tour", "premier tour", "دوره", "الدوره الرئيسيه", "الدوره النهائيه"],
    q: { fr: "Comment se passe l'orientation universitaire ?", ar: "كيفاش يصير التوجيه الجامعي؟" },
    a: {
      fr: "Tout se fait sur orientation.tn :\n1. Le guide d'orientation est publié en été (filières, formules, scores des derniers orientés).\n2. Tu reçois un code d'accès par SMS.\n3. Tour des lauréats (meilleurs bacheliers), puis tour principal : tu remplis ta fiche de vœux classés.\n4. Si tu n'es pas affecté, tu participes au tour final.\n5. Une session de réorientation existe ensuite, sous conditions.\nKhotwa t'aide à préparer tes vœux : écris « spécialités pour mon score ».",
      ar: "كل شي يصير على orientation.tn:\n1. دليل التوجيه يتنشر في الصيف (الشعب، المعادلات، سكورات آخر الموجّهين).\n2. يوصلك كود دخول بالـSMS.\n3. دورة المتفوقين، وبعدها الدورة الرئيسية: تعمّر بطاقة الرغبات مرتّبة.\n4. إذا ما تتوجّهش، تشارك في الدورة النهائية.\n5. بعدها فما دورة إعادة توجيه، بشروط.\nخطوة تعاونك تحضّر رغباتك: اكتب «الاختصاصات حسب السكور متاعي».",
    },
    link: ORIENTATION,
  },
  {
    keys: ["reorientation", "concours reorientation", "changer de filiere", "changer filiere", "اعاده التوجيه", "نبدل الشعبه", "نبدل شعبه"],
    q: { fr: "Comment changer de filière (réorientation) ?", ar: "كيفاش نبدّل الشعبة (إعادة التوجيه)؟" },
    a: {
      fr: "Deux possibilités :\n• La session de réorientation en été, juste après l'orientation, sur orientation.tn : pour les nouveaux bacheliers qui veulent changer pour des raisons personnelles, de santé ou sociales, ou qui n'ont pas eu leur filière préférée (avec un dossier).\n• Les concours de réorientation organisés plus tard dans l'année pour les bacheliers des années précédentes.\nAttention : même avec un score suffisant, la demande peut être refusée si la filière est pleine. Le mieux est de bien classer ses vœux dès le tour principal.",
      ar: "فما زوز حلول:\n• دورة إعادة التوجيه في الصيف، طول بعد التوجيه، على orientation.tn: للناجحين الجدد اللي يحبو يبدّلو لأسباب شخصية، صحية ولا اجتماعية، ولا اللي ما خذاوش الشعبة اللي يحبوها (بملف).\n• مناظرات إعادة التوجيه اللي تصير بعدها في العام للناجحين في الباك في السنين اللي فاتت.\nرد بالك: حتى كي يكون السكور كافي، الطلب ينجم يترفض إذا الشعبة عمرت. الأحسن ترتّب رغباتك مليح من الدورة الرئيسية.",
    },
    link: ORIENTATION,
  },
  {
    keys: ["fiche de voeux", "voeux", "classer voeux", "رغبات", "بطاقه الرغبات"],
    q: { fr: "Comment bien remplir sa fiche de vœux ?", ar: "كيفاش نعمّر بطاقة الرغبات مليح؟" },
    a: {
      fr: "• Classe du plus souhaité au plus sûr : mets d'abord tes filières « rêve », puis des filières où ton score dépasse nettement celui du dernier orienté.\n• Utilise tous tes choix : une fiche trop courte peut te laisser sans affectation.\n• Ne mets que des filières que tu accepterais vraiment.\n• Vérifie la ville, le logement et les débouchés.\nDans Khotwa : « mes chances en … » compare ton score à celui du dernier orienté.",
      ar: "• رتّب من الأحب للأضمن: حط الشعب «الحلم» الأولى، وبعدها شعب السكور متاعك فايت فيها سكور آخر موجّه بالواضح.\n• استعمل الاختيارات الكل: بطاقة قصيرة تنجم تخلّيك بلا توجيه.\n• ما تحطّش كان الشعب اللي تقبلها بالحق.\n• ثبّت في المدينة، السكنى والخدمة بعدها.\nفي خطوة: «حظوظي في …» تقارن السكور متاعك بسكور آخر موجّه.",
    },
    link: ORIENTATION,
  },
  {
    keys: ["test aptitude", "test d aptitude", "اختبار كفاءه", "concours sport", "arts", "beaux arts"],
    q: { fr: "Quelles filières demandent un test d'aptitude ?", ar: "شنوّة الشعب اللي تطلب اختبار كفاءة؟" },
    a: {
      fr: "Certaines filières ne se basent pas seulement sur le score : les études de sport (tests physiques), certaines filières d'arts, de design ou d'architecture, et d'autres formations précisées dans le guide d'orientation. Le guide de l'année indique pour chaque filière s'il y a un test, sa date et son lieu : lis bien la fiche de la filière avant de la mettre dans tes vœux.",
      ar: "بعض الشعب ما تعتمدش كان على السكور: قراية الرياضة (اختبارات بدنية)، بعض شعب الفنون، التصميم ولا الهندسة المعمارية، وتكوينات أخرى مكتوبة في دليل التوجيه. دليل العام يقلك لكل شعبة إذا فما اختبار، وقتاش ووين: اقرا مليح بطاقة الشعبة قبل ما تحطها في رغباتك.",
    },
    link: ORIENTATION,
  },
  {
    keys: ["bonus geographique", "bonus region", "bonus regional", "bonification", "تنفيل", "تنفيل جغرافي"],
    q: { fr: "C'est quoi le bonus géographique ?", ar: "شنوّة هو التنفيل الجغرافي؟" },
    a: {
      fr: "Pour certaines filières, les bacheliers de la région de l'établissement reçoivent un petit bonus sur leur score, pour encourager à étudier près de chez soi. Le guide d'orientation précise quelles filières sont concernées. Khotwa en tient compte automatiquement quand il calcule tes chances, grâce à ta région dans ton profil.",
      ar: "في بعض الشعب، الناجحين من جهة المؤسسة ياخذو زيادة صغيرة في السكور، باش يشجّعو القراية قريب من الدار. دليل التوجيه يقلك شنوّة الشعب المعنية. خطوة تحسبها وحدها كي تحسب حظوظك، بالولاية اللي في البروفيل متاعك.",
    },
  },
  {
    keys: ["section maths", "bac maths", "bac math", "رياضيات"],
    q: { fr: "Quelles études après un Bac maths ?", ar: "شنوّة نقرا بعد باك رياضيات؟" },
    a: {
      fr: "Le Bac maths ouvre presque tout : prépa MP (puis écoles d'ingénieurs), cursus d'ingénieurs intégrés, licences de maths, physique, informatique, électronique, économie et finance, et même médecine ou architecture si ton score le permet. C'est la section la plus polyvalente.\nÉcris « spécialités pour mon score » pour voir tes meilleures options.",
      ar: "باك رياضيات يحلّلك تقريبا كل شي: تحضيري MP (وبعدها مدارس المهندسين)، مسارات مهندسين مندمجة، إجازات رياضيات، فيزياء، إعلامية، إلكترونيك، اقتصاد ومالية، وحتى الطب ولا الهندسة المعمارية إذا السكور يسمح. هي أكثر شعبة تحلّ أبواب.\nاكتب «الاختصاصات حسب السكور متاعي» باش تشوف أحسن اختياراتك.",
    },
  },
  {
    keys: ["sciences experimentales", "sc exp", "bac science", "علوم تجريبيه"],
    q: { fr: "Quelles études après un Bac sciences expérimentales ?", ar: "شنوّة نقرا بعد باك علوم تجريبية؟" },
    a: {
      fr: "Le Bac sciences expérimentales est la voie royale de la santé : médecine, pharmacie, médecine dentaire, sciences infirmières et paramédicales, biologie, agronomie, et aussi la prépa PC ou BG pour devenir ingénieur, ou des licences de chimie, physique, informatique.\nÉcris « mes chances en médecine » ou « spécialités pour mon score ».",
      ar: "باك علوم تجريبية هو الطريق الأساسي للصحة: الطب، الصيدلة، طب الأسنان، التمريض وشبه الطبي، البيولوجيا، الفلاحة، وزادة تحضيري PC ولا BG باش تولّي مهندس، ولا إجازات كيمياء، فيزياء، إعلامية.\nاكتب «حظوظي في الطب» ولا «الاختصاصات حسب السكور متاعي».",
    },
  },
  {
    keys: ["sciences techniques", "bac technique", "علوم تقنيه"],
    q: { fr: "Quelles études après un Bac technique ?", ar: "شنوّة نقرا بعد باك تقنية؟" },
    a: {
      fr: "Le Bac sciences techniques mène vers les études technologiques : prépa T (technologie) puis écoles d'ingénieurs, ISET (génie mécanique, électrique, civil…), licences en génie et en sciences appliquées. Idéal si tu aimes comprendre comment fonctionnent les machines et réaliser des projets concrets.",
      ar: "باك علوم تقنية يوصّل للقراية التكنولوجية: تحضيري T (تكنولوجيا) وبعدها مدارس المهندسين، الـISET (هندسة ميكانيكية، كهربائية، مدنية…)، إجازات في الهندسة والعلوم التطبيقية. مزيان إذا تحب تفهم كيفاش تخدم الماكينات وتعمل مشاريع ملموسة.",
    },
  },
  {
    keys: ["bac info", "section info", "sciences informatique", "علوم الاعلاميه"],
    q: { fr: "Quelles études après un Bac informatique ?", ar: "شنوّة نقرا بعد باك إعلامية؟" },
    a: {
      fr: "Le Bac sciences de l'informatique ouvre vers les licences d'informatique (génie logiciel, réseaux, multimédia, data), les ISET en technologies de l'information, la prépa MP puis les écoles d'ingénieurs en informatique et télécoms, et les formations en business informatique.\nÉcris « métiers de l'informatique » pour voir les débouchés.",
      ar: "باك علوم الإعلامية يحلّلك إجازات الإعلامية (هندسة البرمجيات، الشبكات، الملتيميديا، البيانات)، الـISET في تكنولوجيا المعلومات، تحضيري MP وبعدها مدارس مهندسين في الإعلامية والاتصالات، وتكوينات في الإعلامية والتصرف.\nاكتب «خدمة الإعلامية» باش تشوف شنوّة تخدم.",
    },
  },
  {
    keys: ["bac eco", "economie gestion", "bac economie", "اقتصاد وتصرف"],
    q: { fr: "Quelles études après un Bac économie et gestion ?", ar: "شنوّة نقرا بعد باك اقتصاد وتصرف؟" },
    a: {
      fr: "Le Bac économie et gestion mène vers les licences de gestion, comptabilité, finance, marketing, commerce international, économie, banque et assurance, et vers les instituts de commerce (IHEC, ESC…). On peut aussi viser le droit ou les langues appliquées au commerce. Débouchés : comptable, auditeur, financier, commercial, marketing, ressources humaines.",
      ar: "باك اقتصاد وتصرف يوصّل لإجازات التصرف، المحاسبة، المالية، التسويق، التجارة الدولية، الاقتصاد، البنوك والتأمين، وللمعاهد العليا للتجارة (IHEC، ESC…). تنجم زادة تمشي للحقوق ولا اللغات التطبيقية في التجارة. الخدمات: محاسب، مدقق، مالي، تجاري، تسويق، موارد بشرية.",
    },
  },
  {
    keys: ["bac lettres", "section lettres", "اداب", "باك اداب"],
    q: { fr: "Quelles études après un Bac lettres ?", ar: "شنوّة نقرا بعد باك آداب؟" },
    a: {
      fr: "Le Bac lettres ouvre vers les langues (arabe, français, anglais, autres langues), la traduction, le journalisme et la communication, le droit, la psychologie, la sociologie, l'histoire-géographie, la philosophie, les sciences de l'éducation et le patrimoine. Débouchés : enseignant, traducteur, journaliste, avocat (après le droit), chargé de communication.",
      ar: "باك آداب يحلّلك اللغات (عربية، فرنسية، أنڨليزية، لغات أخرى)، الترجمة، الصحافة والاتصال، الحقوق، علم النفس، علم الاجتماع، التاريخ والجغرافيا، الفلسفة، علوم التربية والتراث. الخدمات: أستاذ، مترجم، صحفي، محامي (بعد الحقوق)، مسؤول اتصال.",
    },
  },
  {
    keys: ["bac sport", "section sport", "باك رياضه", "علوم الرياضه"],
    q: { fr: "Quelles études après un Bac sport ?", ar: "شنوّة نقرا بعد باك رياضة؟" },
    a: {
      fr: "Le Bac sport mène surtout vers les instituts supérieurs du sport et de l'éducation physique (avec tests physiques) : enseignant d'éducation physique, entraîneur, préparateur physique, gestion du sport. Certaines licences en sciences de la vie ou en kinésithérapie et en santé peuvent aussi être accessibles selon le guide d'orientation.",
      ar: "باك رياضة يوصّل خاصة للمعاهد العليا للرياضة والتربية البدنية (باختبارات بدنية): أستاذ تربية بدنية، مدرّب، محضّر بدني، تصرف في الرياضة. بعض الإجازات في علوم الحياة ولا العلاج الطبيعي والصحة تنجم تكون مفتوحة حسب دليل التوجيه.",
    },
  },

  // ------------------------------------------------------------------
  // 3. La prépa et les concours
  // ------------------------------------------------------------------
  {
    keys: ["prepa", "cycle preparatoire", "ipei", "classe preparatoire", "تحضيري", "مرحله تحضيريه", "بريبا"],
    q: { fr: "C'est quoi la prépa (cycle préparatoire) ?", ar: "شنوّة هو التحضيري؟" },
    a: {
      fr: "La prépa, ce sont 2 ans intenses dans un institut préparatoire (IPEIT, IPEST, IPEIM, IPEIS, IPEIN…) pour préparer le concours national d'entrée aux écoles d'ingénieurs. Quatre filières : MP (maths-physique), PC (physique-chimie), T (technologie) et BG (biologie-géologie). À la fin, ton rang au concours décide de ton école et de ta spécialité.\nÉcris « différence entre MP et PC » ou « dernier rang ENIT ».",
      ar: "التحضيري هو عامين قراية قوية في معهد تحضيري (IPEIT، IPEST، IPEIM، IPEIS، IPEIN…) باش تحضّر المناظرة الوطنية للدخول لمدارس المهندسين. فما 4 شعب: MP (رياضيات-فيزياء)، PC (فيزياء-كيمياء)، T (تكنولوجيا) وBG (بيولوجيا-جيولوجيا). في الآخر، الترتيب متاعك في المناظرة يقرّر المدرسة والاختصاص.\nاكتب «الفرق بين MP وPC» ولا «آخر ترتيب ENIT».",
    },
    link: CONCOURS,
  },
  {
    keys: ["mp", "pc", "mp pc", "math physique", "physique chimie"],
    q: { fr: "Quelle différence entre MP et PC ?", ar: "شنوّة الفرق بين MP وPC؟" },
    a: {
      fr: "• MP (maths-physique) : beaucoup de mathématiques (analyse, algèbre), de la physique et de l'informatique. C'est la filière qui ouvre le plus d'écoles et de spécialités. On y va souvent avec un Bac maths ou informatique.\n• PC (physique-chimie) : physique et chimie plus présentes, un peu moins de maths. Elle ouvre aussi la plupart des écoles, en particulier chimie, procédés, matériaux. On y va souvent avec un Bac sciences expérimentales.\nLes deux mènent au concours national ; seules les places et les rangs changent selon la filière.",
      ar: "• MP (رياضيات-فيزياء): برشا رياضيات (تحليل، جبر)، فيزياء وإعلامية. هي الشعبة اللي تحلّ أكثر مدارس واختصاصات. عادة تمشيلها بباك رياضيات ولا إعلامية.\n• PC (فيزياء-كيمياء): الفيزياء والكيمياء أكثر، والرياضيات أقل شوية. تحلّ زادة أغلب المدارس، خاصة الكيمياء، العمليات والمواد. عادة تمشيلها بباك علوم تجريبية.\nالزوز يوصّلو للمناظرة الوطنية؛ كان البلايص والترتيب يتبدّلو حسب الشعبة.",
    },
  },
  {
    keys: ["prepa t", "filiere t", "technologie", "pt", "prepa technologique", "تكنولوجيا"],
    q: { fr: "C'est quoi la prépa T (technologie) ?", ar: "شنوّة هو التحضيري T (تكنولوجيا)؟" },
    a: {
      fr: "La filière T (technologie, souvent appelée PT) prépare au concours avec des maths, de la physique et beaucoup de sciences de l'ingénieur (mécanique, électricité, automatique, dessin technique). Elle accueille surtout des bacheliers sciences techniques et mène vers les écoles et spécialités de génie mécanique, électrique, industriel et civil.",
      ar: "شعبة T (تكنولوجيا، برشا يسمّوها PT) تحضّر للمناظرة برياضيات، فيزياء وبرشا علوم مهندس (ميكانيك، كهرباء، آلية، رسم صناعي). تقبل خاصة الناجحين في علوم تقنية وتوصّل لمدارس واختصاصات الهندسة الميكانيكية، الكهربائية، الصناعية والمدنية.",
    },
  },
  {
    keys: ["prepa bg", "bg", "biologie geologie", "بيولوجيا جيولوجيا"],
    q: { fr: "C'est quoi la prépa BG ?", ar: "شنوّة هو التحضيري BG؟" },
    a: {
      fr: "La filière BG (biologie-géologie) prépare au concours BG : biologie, géologie, chimie, maths et physique. Elle mène surtout vers les écoles d'agronomie (comme l'INAT), d'agroalimentaire, d'environnement et certaines écoles de biotechnologie. On y va surtout avec un Bac sciences expérimentales.",
      ar: "شعبة BG (بيولوجيا-جيولوجيا) تحضّر لمناظرة BG: بيولوجيا، جيولوجيا، كيمياء، رياضيات وفيزياء. توصّل خاصة لمدارس الفلاحة (كيف INAT)، الصناعات الغذائية، البيئة وبعض مدارس البيوتكنولوجيا. عادة تمشيلها بباك علوم تجريبية.",
    },
  },
  {
    keys: ["concours", "concours national", "concours ingenieur", "epreuves concours", "مناظره المهندسين", "المناظره الوطنيه"],
    q: { fr: "Comment se passe le concours national d'ingénieurs ?", ar: "كيفاش تتعدّى المناظرة الوطنية للمهندسين؟" },
    a: {
      fr: "Il y a quatre concours (MP, PC, T, BG), en juin, après la 2e année de prépa :\n1. Inscription en ligne au printemps sur le site officiel.\n2. Épreuves écrites (maths, physique, et selon la filière chimie, informatique, sciences de l'ingénieur ou biologie).\n3. Classement national.\n4. Saisie de tes choix d'écoles et de filières selon ton rang, puis confirmation de l'affectation en ligne.\nÉcris « dernier rang EPT » pour voir les rangs d'admission.",
      ar: "فما 4 مناظرات (MP، PC، T، BG)، في جوان، بعد العام الثاني تحضيري:\n1. التسجيل على الخط في الربيع على الموقع الرسمي.\n2. امتحانات كتابية (رياضيات، فيزياء، وحسب الشعبة كيمياء، إعلامية، علوم مهندس ولا بيولوجيا).\n3. ترتيب وطني.\n4. تعمّر اختياراتك (المدارس والشعب) حسب الترتيب، وبعدها تأكد التوجيه على الخط.\nاكتب «آخر ترتيب EPT» باش تشوف ترتيب القبول.",
    },
    link: CONCOURS,
  },
  {
    keys: ["redoubler prepa", "redoublement prepa", "3 ans de prepa", "trois ans prepa", "نعاود العام تحضيري", "bonus 15", "15 points"],
    q: { fr: "Que se passe-t-il si je redouble en prépa ?", ar: "شنوّة يصير إذا نعاود العام في التحضيري؟" },
    a: {
      fr: "Les textes du concours limitent le redoublement (en général un seul redoublement est accepté pour se présenter). Les candidats qui ont fait la prépa en 2 ans au maximum reçoivent une bonification de 15 points dans le classement pour le choix des filières. Redoubler n'est donc pas la fin, mais ça coûte des places : vérifie les conditions exactes de ta session dans le guide du candidat.",
      ar: "قوانين المناظرة تحدّد إعادة العام (عادة إعادة وحدة برك مقبولة باش تترشّح). اللي عدّاو التحضيري في عامين على الأكثر ياخذو زيادة 15 نقطة في الترتيب وقت اختيار الشعب. يعني إعادة العام موش النهاية، أما تخسّرك بلايص: ثبّت الشروط بالضبط متاع دورتك في دليل المترشح.",
    },
    link: CONCOURS,
  },
  {
    keys: ["rater concours", "echec concours", "echouer concours", "pas reussi concours", "ما نجحتش في المناظره", "passerelles"],
    q: { fr: "Et si je rate le concours après la prépa ?", ar: "وإذا ما نجحتش في المناظرة بعد التحضيري؟" },
    a: {
      fr: "Ce n'est pas la fin : les 2 ans de prépa ont une vraie valeur. Il existe des passerelles pour continuer en licence (souvent en 2e ou 3e année, selon les établissements et les places), puis vers un master ou les concours d'ingénieurs ouverts aux licenciés. Renseigne-toi tôt auprès de ton institut préparatoire et sur les sites des universités. Et parles-en : beaucoup d'ingénieurs sont passés par là.",
      ar: "موش النهاية: العامين متاع التحضيري عندهم قيمة بالحق. فما طرق باش تكمّل في الإجازة (عادة في العام الثاني ولا الثالث، حسب المؤسسات والبلايص)، وبعدها ماجستير ولا مناظرات المهندسين المفتوحة للمجازين. اسأل بكري في المعهد التحضيري متاعك وفي مواقع الجامعات. واحكي على روحك: برشا مهندسين عدّاو بهالطريق.",
    },
  },
  {
    keys: ["ecoles ingenieurs", "ecole ingenieur", "liste ecoles", "مدارس المهندسين", "enit", "ept", "insat", "ensi", "supcom", "enis", "enim"],
    q: { fr: "Quelles sont les écoles d'ingénieurs publiques ?", ar: "شنوّة مدارس المهندسين العمومية؟" },
    a: {
      fr: "Quelques grandes écoles publiques : EPT (La Marsa), ENIT (Tunis), SUP'COM (Ariana, télécoms), ENSI (Manouba, informatique), INSAT (Tunis), ENIS (Sfax), ENIM (Monastir), ENISo (Sousse), ENIG (Gabès), ENIB (Bizerte), INAT (agronomie)… Chaque école a ses spécialités et ses rangs d'admission.\nÉcris « les spécialités de l'ENIT » ou « mes chances à SUP'COM ».",
      ar: "شوية مدارس عمومية كبيرة: EPT (المرسى)، ENIT (تونس)، SUP'COM (أريانة، اتصالات)، ENSI (منوبة، إعلامية)، INSAT (تونس)، ENIS (صفاقس)، ENIM (المنستير)، ENISo (سوسة)، ENIG (قابس)، ENIB (بنزرت)، INAT (فلاحة)… كل مدرسة عندها اختصاصاتها وترتيب القبول متاعها.\nاكتب «اختصاصات ENIT» ولا «حظوظي في SUP'COM».",
    },
    link: CONCOURS,
  },
  {
    keys: ["prepa ou licence", "licence ou prepa", "ingenieur ou licence", "تحضيري ولا اجازه", "مهندس ولا اجازه"],
    q: { fr: "Prépa ou licence : que choisir ?", ar: "تحضيري ولا إجازة: شنوّة نختار؟" },
    a: {
      fr: "• Prépa : rythme très intense pendant 2 ans, mais elle mène directement au diplôme d'ingénieur. Bien si tu aimes les maths et la physique et que tu tiens la pression.\n• Licence : rythme plus souple, spécialisation dès la 1re année, puis master ou concours d'ingénieurs pour licenciés.\nPose-toi la question : « Est-ce que j'aime vraiment les sciences au point d'y passer 12 heures par jour ? ». Le test RIASEC peut t'aider.",
      ar: "• التحضيري: قراية قوية برشا عامين، أما يوصّلك طول لشهادة المهندس. مزيان إذا تحب الرياضيات والفيزياء وتصبر على الضغط.\n• الإجازة: ريتم أخف، تتخصّص من العام الأول، وبعدها ماجستير ولا مناظرات المهندسين للمجازين.\nاسأل روحك: «نحب العلوم بالحق لدرجة نقعد فيها 12 ساعة في النهار؟». اختبار RIASEC ينجم يعاونك.",
    },
  },

  // ------------------------------------------------------------------
  // 4. La vie en licence
  // ------------------------------------------------------------------
  {
    keys: ["session de controle", "rattrapage", "dawra thania", "الدوره الثانيه", "دوره التدارك"],
    q: { fr: "C'est quoi la session de contrôle (rattrapage) ?", ar: "شنوّة هي دورة التدارك؟" },
    a: {
      fr: "Si tu n'as pas validé certaines matières à la session principale, tu peux les repasser à la session de contrôle (rattrapage), quelques semaines plus tard. Les règles (quelles notes on garde, compensation entre matières) dépendent du règlement des examens de ton établissement : demande-le à l'administration dès le début de l'année.",
      ar: "إذا ما نجحتش في بعض المواد في الدورة الرئيسية، تنجم تعاودهم في دورة التدارك، بعد كم جمعة. القوانين (شنوّة الأعداد اللي تتحسب، التعويض بين المواد) تتبدّل حسب نظام الامتحانات متاع مؤسستك: اطلبو من الإدارة من أول العام.",
    },
  },
  {
    keys: ["redoubler", "redoublement", "nawed", "نعاود العام", "رسبت"],
    q: { fr: "Que faire si je redouble ?", ar: "شنوّة نعمل إذا نعاود العام؟" },
    a: {
      fr: "Redoubler arrive à beaucoup d'étudiants. Commence par comprendre pourquoi : méthode, orientation, difficultés personnelles ? Grâce aux crédits LMD, tu gardes souvent les unités déjà validées. Profite de l'année pour changer ta façon de réviser (voir « comment réviser ») et parle à un enseignant. Si la filière ne te plaît vraiment pas, renseigne-toi sur la réorientation.",
      ar: "إعادة العام تصير لبرشا طلبة. ابدا فهم علاش: الطريقة، التوجيه، مشاكل شخصية؟ بالأرصدة متاع إمد، عادة تحافظ على الوحدات اللي نجحت فيها. استغل العام باش تبدّل طريقة المراجعة (شوف «كيفاش نراجع») واحكي مع أستاذ. إذا الشعبة ما عجبتكش بالحق، اسأل على إعادة التوجيه.",
    },
  },
  {
    keys: ["transfert", "mutation", "changer d etablissement", "changer de fac", "نقله", "نبدل الكليه"],
    q: { fr: "Comment changer d'établissement (transfert) ?", ar: "كيفاش نبدّل المؤسسة (نقلة)؟" },
    a: {
      fr: "Un transfert vers un autre établissement de la même filière est possible sur demande, souvent pour des raisons familiales, de santé ou de logement. Le dossier se dépose dans les délais fixés par l'université, et l'acceptation dépend des places disponibles. Renseigne-toi au service de scolarité de ton établissement et de celui que tu vises.",
      ar: "النقلة لمؤسسة أخرى في نفس الشعبة ممكنة بمطلب، عادة لأسباب عائلية، صحية ولا سكنى. الملف يتحط في الآجال اللي تحددها الجامعة، والقبول حسب البلايص. اسأل في مصلحة شؤون الطلبة في مؤسستك وفي المؤسسة اللي تحب تمشيلها.",
    },
  },
  {
    keys: ["pfe", "projet de fin d etudes", "memoire", "soutenance", "مشروع ختم الدروس", "مذكره"],
    q: { fr: "C'est quoi le PFE ?", ar: "شنوّة هو مشروع ختم الدروس (PFE)؟" },
    a: {
      fr: "Le PFE (projet de fin d'études) est le grand projet de la dernière année : souvent un stage de quelques mois en entreprise ou en laboratoire, un rapport écrit et une soutenance devant un jury. Conseils : cherche ton sujet tôt, choisis un encadrant disponible, note ce que tu fais chaque semaine et prépare ta présentation en avance. Un bon PFE aide beaucoup à trouver un premier emploi.",
      ar: "الـPFE (مشروع ختم الدروس) هو المشروع الكبير متاع آخر عام: عادة ستاج كم شهر في شركة ولا مخبر، تقرير مكتوب ومناقشة قدّام لجنة. نصائح: لوّج على الموضوع بكري، اختار مؤطّر موجود، اكتب شنوّة عملت كل جمعة وحضّر العرض بكري. PFE مليح يعاونك برشا تلقى أول خدمة.",
    },
  },

  // ------------------------------------------------------------------
  // 5. Les matières : ce qu'on y étudie
  // ------------------------------------------------------------------
  {
    keys: ["mathematiques", "analyse", "algebre", "probabilites", "رياضيات جامعه", "تحليل", "جبر"],
    q: { fr: "Qu'étudie-t-on en mathématiques à l'université ?", ar: "شنوّة نقراو في الرياضيات في الجامعة؟" },
    a: {
      fr: "En maths à l'université : analyse (suites, fonctions, intégrales, équations différentielles), algèbre (matrices, espaces vectoriels), probabilités et statistiques, puis selon le parcours : optimisation, analyse numérique, mathématiques financières. On apprend surtout à raisonner et à démontrer. Débouchés : enseignement, recherche, finance, data, actuariat, informatique.",
      ar: "في الرياضيات في الجامعة: التحليل (متتاليات، دوال، تكاملات، معادلات تفاضلية)، الجبر (مصفوفات، فضاءات شعاعية)، الاحتمالات والإحصاء، وبعدها حسب المسار: الأمثلة، التحليل العددي، الرياضيات المالية. تتعلّم خاصة تخمّم وتبرهن. الخدمات: تدريس، بحث، مالية، بيانات، تأمين، إعلامية.",
    },
  },
  {
    keys: ["physique", "mecanique quantique", "optique", "electromagnetisme", "فيزياء"],
    q: { fr: "Qu'étudie-t-on en physique ?", ar: "شنوّة نقراو في الفيزياء؟" },
    a: {
      fr: "En physique : mécanique (mouvements, forces), électricité et électromagnétisme, optique (lumière, lentilles), thermodynamique (chaleur, énergie), ondes, puis physique quantique et physique des matériaux. Il y a beaucoup de travaux pratiques. Débouchés : enseignement, recherche, énergie, instrumentation, ou écoles d'ingénieurs par concours.",
      ar: "في الفيزياء: الميكانيك (الحركة، القوى)، الكهرباء والكهرومغناطيسية، البصريات (الضوء، العدسات)، الديناميكا الحرارية (السخانة، الطاقة)، الموجات، وبعدها الفيزياء الكمية وفيزياء المواد. فما برشا أشغال تطبيقية. الخدمات: تدريس، بحث، طاقة، أجهزة قيس، ولا مدارس المهندسين بالمناظرة.",
    },
  },
  {
    keys: ["chimie", "chimiste", "كيمياء"],
    q: { fr: "Qu'étudie-t-on en chimie ?", ar: "شنوّة نقراو في الكيمياء؟" },
    a: {
      fr: "En chimie : chimie générale (atomes, liaisons, réactions), chimie organique (molécules du vivant, médicaments, plastiques), chimie minérale, chimie analytique (doser, analyser), avec beaucoup de manipulations en laboratoire. Débouchés : laboratoires d'analyses, industrie pharmaceutique et agroalimentaire, environnement, enseignement, génie chimique.",
      ar: "في الكيمياء: الكيمياء العامة (الذرات، الروابط، التفاعلات)، الكيمياء العضوية (جزيئات الكائنات الحية، الأدوية، البلاستيك)، الكيمياء المعدنية، الكيمياء التحليلية (القيس، التحليل)، مع برشا تجارب في المخبر. الخدمات: مخابر التحاليل، صناعة الأدوية والمواد الغذائية، البيئة، التدريس، الهندسة الكيميائية.",
    },
  },
  {
    keys: ["informatique", "programmation", "coder", "developpeur", "genie logiciel", "اعلاميه", "برمجه", "بروڨرامسيون"],
    q: { fr: "Qu'étudie-t-on en informatique ?", ar: "شنوّة نقراو في الإعلامية؟" },
    a: {
      fr: "En informatique : algorithmique et programmation (Python, C, Java…), structures de données, bases de données (SQL), systèmes d'exploitation, réseaux, développement web et mobile, génie logiciel, puis selon le parcours : intelligence artificielle, data science, cybersécurité. Beaucoup de projets en équipe. Débouchés : développeur, ingénieur logiciel, data analyst, administrateur réseau, expert en sécurité.",
      ar: "في الإعلامية: الخوارزميات والبرمجة (Python، C، Java…)، هياكل البيانات، قواعد البيانات (SQL)، أنظمة التشغيل، الشبكات، تطوير الواب والموبايل، هندسة البرمجيات، وبعدها حسب المسار: الذكاء الاصطناعي، علم البيانات، الأمن السيبراني. برشا مشاريع في فريق. الخدمات: مطوّر، مهندس برمجيات، محلل بيانات، مسؤول شبكات، خبير أمن.",
    },
  },
  {
    keys: ["intelligence artificielle", "ia", "data science", "data", "machine learning", "ذكاء اصطناعي", "بيانات"],
    q: { fr: "Comment travailler dans l'intelligence artificielle ?", ar: "كيفاش نخدم في الذكاء الاصطناعي؟" },
    a: {
      fr: "L'IA demande de bonnes bases en maths (probabilités, statistiques, algèbre linéaire) et en programmation (Python). Voies possibles : licence d'informatique ou de maths appliquées puis master en data/IA, ou école d'ingénieurs en informatique (ENSI, SUP'COM, INSAT, ENIT…). Métiers : data scientist, ingénieur en apprentissage automatique, data analyst. Commence tôt avec des petits projets et des cours en ligne gratuits.",
      ar: "الذكاء الاصطناعي يطلب أسس مليحة في الرياضيات (احتمالات، إحصاء، جبر خطي) والبرمجة (Python). الطرق: إجازة إعلامية ولا رياضيات تطبيقية وبعدها ماجستير في البيانات/الذكاء الاصطناعي، ولا مدرسة مهندسين في الإعلامية (ENSI، SUP'COM، INSAT، ENIT…). الخدمات: عالم بيانات، مهندس تعلّم آلي، محلل بيانات. ابدا بكري بمشاريع صغيرة ودروس ببلاش على الإنترنت.",
    },
  },
  {
    keys: ["electronique", "electricite", "electrotechnique", "automatique", "genie electrique", "الكترونيك", "كهرباء"],
    q: { fr: "Qu'étudie-t-on en électronique et génie électrique ?", ar: "شنوّة نقراو في الإلكترونيك والهندسة الكهربائية؟" },
    a: {
      fr: "En génie électrique : circuits électriques et électroniques, électronique numérique et microcontrôleurs, électrotechnique (moteurs, transformateurs, énergie), automatique (commander des systèmes), traitement du signal, énergies renouvelables. Beaucoup de TP. Débouchés : ingénieur ou technicien en énergie, maintenance industrielle, systèmes embarqués, automatisation, télécoms.",
      ar: "في الهندسة الكهربائية: الدارات الكهربائية والإلكترونية، الإلكترونيك الرقمي والمتحكمات الدقيقة، الكهروتقنية (موتورات، محولات، طاقة)، الآلية (التحكم في الأنظمة)، معالجة الإشارة، الطاقات المتجددة. برشا أشغال تطبيقية. الخدمات: مهندس ولا تقني في الطاقة، صيانة صناعية، أنظمة مدمجة، أتمتة، اتصالات.",
    },
  },
  {
    keys: ["telecommunications", "telecoms", "telecom", "reseaux", "اتصالات", "شبكات"],
    q: { fr: "Qu'étudie-t-on en télécommunications ?", ar: "شنوّة نقراو في الاتصالات؟" },
    a: {
      fr: "En télécoms : transmission des signaux, réseaux (internet, mobiles 4G/5G), radio et antennes, fibre optique, sécurité des réseaux, et une bonne part d'informatique. Écoles connues : SUP'COM, ENIT (télécommunications), INSAT. Débouchés : ingénieur réseaux chez les opérateurs, ingénieur cloud, cybersécurité, intégration de systèmes.",
      ar: "في الاتصالات: نقل الإشارات، الشبكات (الإنترنت، الموبايل 4G/5G)، الراديو والأنتان، الألياف البصرية، أمن الشبكات، وبرشا إعلامية. مدارس معروفة: SUP'COM، ENIT (اتصالات)، INSAT. الخدمات: مهندس شبكات عند المشغّلين، مهندس سحابة، أمن سيبراني، إدماج الأنظمة.",
    },
  },
  {
    keys: ["genie mecanique", "mecanique", "rdm", "resistance des materiaux", "ميكانيك"],
    q: { fr: "Qu'étudie-t-on en génie mécanique ?", ar: "شنوّة نقراو في الهندسة الميكانيكية؟" },
    a: {
      fr: "En génie mécanique : résistance des matériaux (RDM), mécanique des fluides, thermodynamique, conception assistée par ordinateur (CAO, dessin 3D), fabrication et usinage, matériaux, maintenance. Débouchés : ingénieur conception, production, maintenance, dans l'automobile, l'aéronautique, l'énergie et l'industrie.",
      ar: "في الهندسة الميكانيكية: مقاومة المواد (RDM)، ميكانيك السوائل، الديناميكا الحرارية، التصميم بالحاسوب (CAO، رسم 3D)، التصنيع، المواد، الصيانة. الخدمات: مهندس تصميم، إنتاج، صيانة، في الكراهب، الطيران، الطاقة والصناعة.",
    },
  },
  {
    keys: ["genie civil", "batiment", "btp", "beton", "construction", "هندسه مدنيه", "بناء"],
    q: { fr: "Qu'étudie-t-on en génie civil ?", ar: "شنوّة نقراو في الهندسة المدنية؟" },
    a: {
      fr: "En génie civil : résistance des matériaux, béton armé et charpente, géotechnique (les sols), hydraulique, topographie, routes et ponts, gestion de chantier, et des logiciels de calcul de structures. Débouchés : ingénieur structures, conducteur de travaux, bureau d'études, travaux publics, eau et environnement.",
      ar: "في الهندسة المدنية: مقاومة المواد، الخرسانة المسلّحة والهياكل، الجيوتقنية (التربة)، الهيدروليك، الطوبوغرافيا، الطرقات والقناطر، تسيير الشانطي، وبرامج حساب الهياكل. الخدمات: مهندس هياكل، مسؤول أشغال، مكتب دراسات، أشغال عمومية، الماء والبيئة.",
    },
  },
  {
    keys: ["genie industriel", "logistique", "qualite", "supply chain", "هندسه صناعيه", "لوجستيك"],
    q: { fr: "C'est quoi le génie industriel ?", ar: "شنوّة هي الهندسة الصناعية؟" },
    a: {
      fr: "Le génie industriel apprend à organiser la production pour qu'elle soit efficace : gestion de production, logistique et supply chain, qualité, recherche opérationnelle (optimisation), gestion de projets, un peu d'économie. C'est un métier entre la technique et le management. Débouchés : ingénieur méthodes, logistique, qualité, planification, consultant.",
      ar: "الهندسة الصناعية تعلّمك تنظّم الإنتاج باش يكون ناجع: تسيير الإنتاج، اللوجستيك وسلسلة التزويد، الجودة، البحث العملياتي (الأمثلة)، تسيير المشاريع، وشوية اقتصاد. خدمة بين التقنية والتصرف. الخدمات: مهندس طرق، لوجستيك، جودة، تخطيط، مستشار.",
    },
  },
  {
    keys: ["thermodynamique", "energie", "energetique", "طاقه", "ديناميكا حراريه"],
    q: { fr: "C'est quoi la thermodynamique et l'énergétique ?", ar: "شنوّة هي الديناميكا الحرارية والطاقة؟" },
    a: {
      fr: "La thermodynamique étudie la chaleur, l'énergie et leurs transformations : moteurs, centrales électriques, climatisation, réfrigérateurs. En génie énergétique, on l'applique avec la mécanique des fluides, les transferts thermiques et les énergies renouvelables (solaire, éolien). Débouchés : ingénieur énergie, efficacité énergétique, bureaux d'études, industrie.",
      ar: "الديناميكا الحرارية تدرس السخانة، الطاقة وكيفاش تتحوّل: الموتورات، محطات الكهرباء، الكليماتيزور، الفريجيدار. في الهندسة الطاقية، تطبّقها مع ميكانيك السوائل، انتقال الحرارة والطاقات المتجددة (الشمسية، الريحية). الخدمات: مهندس طاقة، النجاعة الطاقية، مكاتب دراسات، صناعة.",
    },
  },
  {
    keys: ["biologie", "biotechnologie", "sciences de la vie", "بيولوجيا", "علوم الحياه"],
    q: { fr: "Qu'étudie-t-on en biologie ?", ar: "شنوّة نقراو في البيولوجيا؟" },
    a: {
      fr: "En biologie : biologie cellulaire et moléculaire, génétique, biochimie, microbiologie, physiologie animale et végétale, écologie, avec des TP en laboratoire. Parcours possibles : biotechnologies, analyses biologiques, environnement, agroalimentaire. Débouchés : laboratoires d'analyses, recherche, industrie pharmaceutique et agroalimentaire, enseignement.",
      ar: "في البيولوجيا: بيولوجيا الخلية والجزيئية، علم الوراثة، الكيمياء الحيوية، الميكروبيولوجيا، فيزيولوجيا الحيوان والنبات، البيئة، مع أشغال تطبيقية في المخبر. مسارات: البيوتكنولوجيا، التحاليل البيولوجية، البيئة، الصناعات الغذائية. الخدمات: مخابر التحاليل، البحث، صناعة الأدوية والمواد الغذائية، التدريس.",
    },
  },
  {
    keys: ["geologie", "sciences de la terre", "جيولوجيا"],
    q: { fr: "Qu'étudie-t-on en géologie ?", ar: "شنوّة نقراو في الجيولوجيا؟" },
    a: {
      fr: "En géologie : les roches et les minéraux, la structure de la Terre, les sols, l'eau souterraine (hydrogéologie), les ressources (pétrole, mines), les risques naturels, avec des sorties sur le terrain. Débouchés : géologue, hydrogéologue, géotechnique, environnement, énergie et mines.",
      ar: "في الجيولوجيا: الصخور والمعادن، تركيبة الأرض، التربة، الماء الجوفي، الموارد (البترول، المناجم)، المخاطر الطبيعية، مع خرجات ميدانية. الخدمات: جيولوجي، مختص في المياه الجوفية، جيوتقنية، بيئة، طاقة ومناجم.",
    },
  },
  {
    keys: ["agronomie", "agriculture", "agroalimentaire", "فلاحه", "صناعات غذائيه"],
    q: { fr: "Comment faire des études d'agronomie ?", ar: "كيفاش نقرا الفلاحة؟" },
    a: {
      fr: "L'agronomie étudie la production végétale et animale, les sols, l'eau, l'économie agricole et l'agroalimentaire. On y accède par des licences et instituts supérieurs agronomiques après le Bac, ou comme ingénieur agronome via la prépa BG (INAT et autres écoles agronomiques). Débouchés : ingénieur agronome, qualité agroalimentaire, gestion de l'eau, conseil agricole.",
      ar: "الفلاحة تدرس الإنتاج النباتي والحيواني، التربة، الماء، الاقتصاد الفلاحي والصناعات الغذائية. تدخلها بإجازات ومعاهد عليا فلاحية بعد الباك، ولا مهندس فلاحي بالتحضيري BG (INAT ومدارس فلاحية أخرى). الخدمات: مهندس فلاحي، جودة غذائية، تسيير الماء، إرشاد فلاحي.",
    },
  },
  {
    keys: ["economie", "macroeconomie", "microeconomie", "اقتصاد"],
    q: { fr: "Qu'étudie-t-on en économie ?", ar: "شنوّة نقراو في الاقتصاد؟" },
    a: {
      fr: "En économie : microéconomie (comportement des ménages et des entreprises), macroéconomie (croissance, inflation, chômage), statistiques et économétrie, économie internationale et monétaire, finances publiques. Il faut être à l'aise avec les maths. Débouchés : banque, analyste économique, administration, assurance, études et conseil.",
      ar: "في الاقتصاد: الاقتصاد الجزئي (تصرّف العائلات والشركات)، الاقتصاد الكلي (النمو، التضخم، البطالة)، الإحصاء والاقتصاد القياسي، الاقتصاد الدولي والنقدي، المالية العمومية. لازمك تكون مرتاح مع الرياضيات. الخدمات: بنوك، محلل اقتصادي، إدارة، تأمين، دراسات واستشارة.",
    },
  },
  {
    keys: ["gestion", "comptabilite", "comptable", "audit", "management", "تصرف", "محاسبه"],
    q: { fr: "Qu'étudie-t-on en gestion et comptabilité ?", ar: "شنوّة نقراو في التصرف والمحاسبة؟" },
    a: {
      fr: "En gestion : comptabilité (enregistrer et analyser les comptes), finance d'entreprise, contrôle de gestion, management, ressources humaines, droit des affaires, fiscalité. En comptabilité, on peut viser l'expertise comptable et l'audit. Débouchés : comptable, auditeur, contrôleur de gestion, responsable financier, RH.",
      ar: "في التصرف: المحاسبة (تسجيل وتحليل الحسابات)، مالية المؤسسة، مراقبة التصرف، التسيير، الموارد البشرية، قانون الأعمال، الجباية. في المحاسبة، تنجم تمشي للخبرة المحاسبية والتدقيق. الخدمات: محاسب، مدقق، مراقب تصرف، مسؤول مالي، موارد بشرية.",
    },
  },
  {
    keys: ["finance", "banque", "assurance", "bourse finance", "مالية", "بنوك", "تامين"],
    q: { fr: "Comment travailler dans la finance ou la banque ?", ar: "كيفاش نخدم في المالية ولا البنوك؟" },
    a: {
      fr: "Après un Bac économie et gestion ou maths : licence de finance, banque et assurance, gestion ou économie (IHEC, ESC, FSEG…), puis souvent un master. On y étudie les marchés financiers, l'analyse financière, la gestion des risques, les mathématiques financières. Métiers : chargé de clientèle, analyste financier, gestionnaire de risques, assureur, auditeur.",
      ar: "بعد باك اقتصاد وتصرف ولا رياضيات: إجازة مالية، بنوك وتأمين، تصرف ولا اقتصاد (IHEC، ESC، FSEG…)، وبعدها عادة ماجستير. تقرا الأسواق المالية، التحليل المالي، تسيير المخاطر، الرياضيات المالية. الخدمات: مكلّف بالحرفاء، محلل مالي، مسيّر مخاطر، تأمين، مدقق.",
    },
  },
  {
    keys: ["marketing", "commerce", "vente", "commerce international", "تسويق", "تجاره"],
    q: { fr: "Qu'étudie-t-on en marketing et commerce ?", ar: "شنوّة نقراو في التسويق والتجارة؟" },
    a: {
      fr: "En marketing et commerce : comportement du consommateur, études de marché, communication et publicité, marketing digital et réseaux sociaux, techniques de vente, négociation, commerce international et logistique. Débouchés : chargé de marketing, community manager, commercial, chef de produit, import-export.",
      ar: "في التسويق والتجارة: تصرّف المستهلك، دراسات السوق، الاتصال والإشهار، التسويق الرقمي ومواقع التواصل، تقنيات البيع، التفاوض، التجارة الدولية واللوجستيك. الخدمات: مكلّف بالتسويق، community manager، تجاري، مسؤول منتوج، توريد وتصدير.",
    },
  },
  {
    keys: ["droit", "avocat", "juriste", "sciences juridiques", "حقوق", "محامي", "قانون"],
    q: { fr: "Qu'étudie-t-on en droit ?", ar: "شنوّة نقراو في الحقوق؟" },
    a: {
      fr: "En droit : droit civil (contrats, famille, biens), droit constitutionnel et administratif (l'État), droit pénal, droit des affaires, droit international. Il faut beaucoup lire, retenir et bien écrire, en arabe et en français. Débouchés : avocat (après le certificat d'aptitude), magistrat (sur concours), juriste d'entreprise, notaire, administration.",
      ar: "في الحقوق: القانون المدني (العقود، العائلة، الممتلكات)، القانون الدستوري والإداري (الدولة)، القانون الجزائي، قانون الأعمال، القانون الدولي. لازمك تقرا برشا، تحفظ وتكتب مليح، بالعربي والفرنسي. الخدمات: محامي (بعد شهادة الكفاءة)، قاضي (بمناظرة)، قانوني في شركة، عدل، إدارة.",
    },
  },
  {
    keys: ["langues", "traduction", "anglais", "francais", "traducteur", "لغات", "ترجمه", "انڨليزيه"],
    q: { fr: "Qu'étudie-t-on en langues et traduction ?", ar: "شنوّة نقراو في اللغات والترجمة؟" },
    a: {
      fr: "En langues (arabe, français, anglais, allemand, italien, espagnol…) : langue et grammaire, littérature, civilisation, linguistique, et en traduction : techniques de traduction écrite et orale. Parcours possibles : langues appliquées au commerce, au tourisme, à la communication. Débouchés : enseignant, traducteur, interprète, communication, centres d'appels, tourisme.",
      ar: "في اللغات (عربية، فرنسية، أنڨليزية، ألمانية، إيطالية، إسبانية…): اللغة والنحو، الأدب، الحضارة، اللسانيات، وفي الترجمة: تقنيات الترجمة المكتوبة والشفاهية. مسارات: لغات تطبيقية في التجارة، السياحة، الاتصال. الخدمات: أستاذ، مترجم، مترجم فوري، اتصال، مراكز النداء، سياحة.",
    },
  },
  {
    keys: ["psychologie", "psychologue", "sociologie", "علم النفس", "علم الاجتماع"],
    q: { fr: "Qu'étudie-t-on en psychologie ?", ar: "شنوّة نقراو في علم النفس؟" },
    a: {
      fr: "En psychologie : développement de l'enfant et de l'adolescent, psychologie sociale, cognitive (mémoire, attention), clinique (troubles psychologiques), statistiques et méthodes de recherche. Pour devenir psychologue, il faut en général continuer en master spécialisé. Débouchés : psychologue (écoles, hôpitaux, entreprises), conseiller d'orientation, ressources humaines.",
      ar: "في علم النفس: نموّ الطفل والمراهق، علم النفس الاجتماعي، المعرفي (الذاكرة، الانتباه)، العيادي (الاضطرابات النفسية)، الإحصاء وطرق البحث. باش تولّي أخصائي نفساني، عادة لازمك تكمّل ماجستير مختص. الخدمات: أخصائي نفساني (مدارس، سبيطارات، شركات)، مستشار توجيه، موارد بشرية.",
    },
  },
  {
    keys: ["journalisme", "communication", "medias", "صحافه", "اتصال", "اعلام"],
    q: { fr: "Comment devenir journaliste ?", ar: "كيفاش نولّي صحفي؟" },
    a: {
      fr: "Le journalisme et la communication s'étudient par exemple à l'IPSI (Institut de presse et des sciences de l'information) ou dans des licences de communication. On y apprend l'écriture journalistique, la radio, la télévision, le web, l'éthique et la communication des organisations. Il faut aimer écrire, être curieux et maîtriser plusieurs langues.",
      ar: "الصحافة والاتصال تتقراو مثلا في IPSI (معهد الصحافة وعلوم الأخبار) ولا في إجازات الاتصال. تتعلّم الكتابة الصحفية، الراديو، التلفزة، الواب، الأخلاقيات والاتصال المؤسساتي. لازمك تحب الكتابة، تكون فضولي وتعرف برشا لغات.",
    },
  },
  {
    keys: ["sciences infirmieres", "infirmier", "paramedical", "kine", "kinesitherapie", "sage femme", "تمريض", "شبه طبي"],
    q: { fr: "Comment faire des études paramédicales ?", ar: "كيفاش نقرا شبه الطبي؟" },
    a: {
      fr: "Les études de santé non médicales (sciences infirmières, sage-femme, kinésithérapie, imagerie médicale, anesthésie, laboratoire…) se font dans les écoles supérieures des sciences et techniques de la santé, en licence (3 ans) avec beaucoup de stages à l'hôpital. Accès par l'orientation, surtout avec un Bac sciences expérimentales. Les débouchés sont nombreux, en Tunisie et à l'étranger.",
      ar: "قراية الصحة غير الطبية (التمريض، القابلة، العلاج الطبيعي، التصوير الطبي، التخدير، المخبر…) تصير في المدارس العليا لعلوم وتقنيات الصحة، إجازة (3 سنين) فيها برشا ستاجات في السبيطار. الدخول بالتوجيه، خاصة بباك علوم تجريبية. الخدمة متوفرة برشا، في تونس وبرا.",
    },
  },
  {
    keys: ["enseignant", "professeur", "devenir prof", "enseigner", "استاذ", "معلم", "نقري"],
    q: { fr: "Comment devenir enseignant ?", ar: "كيفاش نولّي أستاذ؟" },
    a: {
      fr: "Pour enseigner au collège ou au lycée, il faut une licence (ou un master) dans la matière (maths, langues, sciences…) puis réussir le recrutement du ministère de l'Éducation (concours ou formation dédiée selon les années). Pour l'université, il faut un master puis un doctorat. Pour le primaire, il existe des licences en sciences de l'éducation. Vérifie les conditions de l'année sur les sites officiels.",
      ar: "باش تقرّي في الإعدادي ولا المعهد، لازمك إجازة (ولا ماجستير) في المادة (رياضيات، لغات، علوم…) وبعدها تنجح في انتداب وزارة التربية (مناظرة ولا تكوين خاص حسب السنين). للجامعة، لازمك ماجستير وبعدها دكتوراه. للابتدائي، فما إجازات في علوم التربية. ثبّت شروط العام في المواقع الرسمية.",
    },
  },

  // ------------------------------------------------------------------
  // 6. Choisir sa voie
  // ------------------------------------------------------------------
  {
    keys: ["comment choisir", "choisir ma specialite", "je ne sais pas quoi choisir", "hesite", "perdu", "ما نعرفش شنوه نختار", "محتار"],
    q: { fr: "Je ne sais pas quoi choisir, comment faire ?", ar: "ما نعرفش شنوّة نختار، كيفاش نعمل؟" },
    a: {
      fr: "C'est normal d'hésiter. Une méthode en 4 étapes :\n1. Ce que tu aimes : fais le test RIASEC (18 affirmations, sur l'accueil).\n2. Ce que tu peux : écris « spécialités pour mon score ».\n3. Ce que ça donne : regarde les métiers (« métiers de l'informatique », « c'est quoi le droit »…).\n4. Vérifie sur le terrain : parle à des étudiants de la filière.\nÉvite de choisir seulement pour faire plaisir ou parce que c'est « à la mode ».",
      ar: "عادي تكون محتار. طريقة في 4 خطوات:\n1. شنوّة تحب: اعمل اختبار RIASEC (18 جملة، في الصفحة الرئيسية).\n2. شنوّة تنجم: اكتب «الاختصاصات حسب السكور متاعي».\n3. شنوّة تعطيك: شوف الخدمات («خدمة الإعلامية»، «شنوّة هي الحقوق»…).\n4. ثبّت في الواقع: احكي مع طلبة في الشعبة.\nما تختارش كان باش تفرّح الناس ولا خاطرها «موضة».",
    },
  },
  {
    keys: ["debouches", "chomage", "trouver du travail", "filiere qui recrute", "metier avenir", "خدمه بعد", "بطاله"],
    q: { fr: "Quelles filières ont le plus de débouchés ?", ar: "شنوّة الشعب اللي فيها أكثر خدمة؟" },
    a: {
      fr: "Les secteurs qui recrutent beaucoup en Tunisie et à l'étranger : informatique et numérique (développement, data, cybersécurité), télécoms, génie électrique et énergie, santé (médecine, pharmacie, paramédical), mécanique et industrie, et certaines spécialités de gestion (audit, finance). Mais une filière qui te plaît, où tu réussis bien et fais des stages, donne souvent plus de chances qu'une filière « à la mode » subie.",
      ar: "القطاعات اللي تنتدب برشا في تونس وبرا: الإعلامية والرقمنة (برمجة، بيانات، أمن سيبراني)، الاتصالات، الهندسة الكهربائية والطاقة، الصحة (طب، صيدلة، شبه طبي)، الميكانيك والصناعة، وبعض اختصاصات التصرف (تدقيق، مالية). أما شعبة تعجبك، تنجح فيها مليح وتعمل فيها ستاجات، عادة تعطيك حظوظ أكثر من شعبة «موضة» ما تحبهاش.",
    },
  },
  {
    keys: ["informatique ou telecoms", "info ou telecom", "telecom ou info", "اعلاميه ولا اتصالات"],
    q: { fr: "Informatique ou télécoms : quelle différence ?", ar: "إعلامية ولا اتصالات: شنوّة الفرق؟" },
    a: {
      fr: "• Informatique : on se concentre sur le logiciel (programmation, applications, données, IA).\n• Télécoms : on se concentre sur la transmission (réseaux, mobiles, radio, fibre) avec une bonne part d'électronique et d'informatique.\nLes deux se rejoignent beaucoup (réseaux, cloud, cybersécurité). Si tu aimes coder : informatique. Si tu aimes comprendre comment l'information voyage : télécoms.",
      ar: "• الإعلامية: تركّز على البرمجيات (برمجة، تطبيقات، بيانات، ذكاء اصطناعي).\n• الاتصالات: تركّز على نقل المعلومة (شبكات، موبايل، راديو، ألياف) مع برشا إلكترونيك وإعلامية.\nالزوز يتلاقاو برشا (شبكات، سحابة، أمن سيبراني). إذا تحب تبرمج: إعلامية. إذا تحب تفهم كيفاش المعلومة تسافر: اتصالات.",
    },
  },
  {
    keys: ["medecine ou pharmacie", "pharmacie ou medecine", "طب ولا صيدله"],
    q: { fr: "Médecine ou pharmacie : que choisir ?", ar: "طب ولا صيدلة: شنوّة نختار؟" },
    a: {
      fr: "• Médecine : soigner directement les patients, études plus longues (environ 7 ans, puis spécialisation), gardes à l'hôpital.\n• Pharmacie : le médicament (fabrication, contrôle, conseil), 6 ans, métiers variés (officine, hôpital, industrie, laboratoire), contact plus court avec les patients.\nDemande-toi si tu préfères le contact humain et l'urgence (médecine) ou la science du médicament et l'analyse (pharmacie).",
      ar: "• الطب: تداوي المرضى مباشرة، قراية أطول (قريب 7 سنين، وبعدها اختصاص)، نوبات في السبيطار.\n• الصيدلة: الدواء (تصنيع، مراقبة، نصيحة)، 6 سنين، خدمات متنوعة (فارماسي، سبيطار، صناعة، مخبر)، تعامل أقل مع المرضى.\nاسأل روحك: تحب التعامل مع الناس والاستعجالي (طب) ولا علم الدواء والتحليل (صيدلة)؟",
    },
  },
  {
    keys: ["parents", "famille veut", "mes parents veulent", "ضغط العايله", "والدي", "بابا", "ماما"],
    q: { fr: "Mes parents veulent une autre filière que moi, que faire ?", ar: "عايلتي يحبو شعبة غير اللي نحبها، شنوّة نعمل؟" },
    a: {
      fr: "C'est très fréquent. Prépare une vraie discussion : montre-leur ce que tu as appris (test RIASEC, chances avec ton score, métiers et débouchés de la filière que tu veux). Écoute aussi leurs raisons : souvent, ils ont peur du chômage. Cherchez ensemble un compromis (une filière qui te plaît avec de bons débouchés). Un conseiller d'orientation peut aussi vous aider à en parler.",
      ar: "هذا يصير برشا. حضّر حوار بالحق: وريهم شنوّة لقيت (اختبار RIASEC، حظوظك بالسكور متاعك، الخدمة في الشعبة اللي تحبها). اسمع زادة علاش: عادة خايفين من البطالة. لوّجو مع بعضكم على حل وسط (شعبة تعجبك وفيها خدمة). مستشار التوجيه ينجم يعاونكم تحكيو.",
    },
  },
  {
    keys: ["score faible", "mauvais score", "petit score", "pas bon score", "سكور ضعيف", "سكور صغير"],
    q: { fr: "Mon score est faible, quelles solutions ?", ar: "السكور متاعي ضعيف، شنوّة الحلول؟" },
    a: {
      fr: "Un score faible ne ferme pas l'avenir :\n• Vise des filières où ton score dépasse celui du dernier orienté (écris « spécialités pour mon score »).\n• Pense aux ISET et aux licences appliquées : elles mènent vite à l'emploi, puis au master ou aux concours d'ingénieurs pour licenciés.\n• Les régions moins demandées ont souvent des scores plus bas, et le bonus géographique peut aider.\n• Plus tard, la réorientation et les passerelles existent.",
      ar: "سكور ضعيف ما يسكّرش المستقبل:\n• اختار شعب السكور متاعك فايت فيها سكور آخر موجّه (اكتب «الاختصاصات حسب السكور متاعي»).\n• فكّر في الـISET والإجازات التطبيقية: يوصّلو بالزربة للخدمة، وبعدها للماجستير ولا مناظرات المهندسين للمجازين.\n• الجهات الأقل طلب عادة سكوراتها أقل، والتنفيل الجغرافي ينجم يعاون.\n• من بعد، فما إعادة التوجيه والطرق البديلة.",
    },
  },
];
