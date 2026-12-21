# -*- coding: utf-8 -*-
"""Contenu vérifié de Khotwa (actualités, démarches, conseils), en arabe
tunisien et en français, avec ses sources officielles.

Sources : « Dossier des sources officielles KHOTWA » fourni par l'équipe
(décembre 2026) et pages officielles consultées le 10/12/2026 (MESRS,
ministère de la Défense nationale, SEFRI suisse, La Poste / Transtu…).
Ce fichier est lu par tool/build_content.py, qui écrit assets/data/*.json.
"""

CHECKED = "2026-12-10"


def t(ar, fr):
    return {"ar": ar, "fr": fr}


# ======================================================================
# Actualités (bourses, concours, recrutements)
# deadline None = pas de date unique : calendrier publié sur la source.
# ======================================================================
CAT_ETRANGER = t("القراية في الخارج", "Études à l'étranger")
CAT_INGENIEUR = t("من الإجازة للهندسة", "De la licence à l'ingénieur")
CAT_SECURITE = t("الأمن والديوانة", "Sécurité & douane")
CAT_DEFENSE = t("الأكاديميات العسكرية", "Académies militaires")
CAT_CONCOURS = t("مناظرات المهندسين", "Concours d'ingénieurs")
CAT_ORIENTATION = t("التوجيه الجامعي", "Orientation universitaire")

NEWS = [
    {
        "id": 1,
        "title": t("منح الماجستير والدكتوراه في الخارج 2027-2028",
                   "Bourses de master et de doctorat à l'étranger 2027-2028"),
        "summary": t(
            "وزارة التعليم العالي فتحت الترشحات لمنح الماجستير والدكتوراه في الخارج للطلبة المتميزين في الاختصاصات ذات الأولوية: "
            "المتحصلين على شهادة مهندس، وطلبة السنة الثالثة إجازة والسنة الرابعة bachelor. التسجيل على الخط، وبعدها تحط الملف الورقي "
            "قبل 21 ديسمبر 2026. الإعلان على المترشحين المقبولين نهار 5 فيفري 2027.",
            "Le ministère de l'Enseignement supérieur ouvre les candidatures aux bourses de master et de doctorat à l'étranger pour les "
            "meilleurs étudiants des spécialités prioritaires : diplômés ingénieurs, étudiants en 3e année de licence et en 4e année de "
            "bachelor. Inscription en ligne, puis dépôt du dossier papier avant le 21 décembre 2026. Résultats annoncés le 5 février 2027."),
        "requiredDocs": [
            t("التسجيل على الخط قبل الملف الورقي", "Inscription en ligne avant le dossier papier"),
            t("كشوفات النقاط والترتيب", "Relevés de notes et classement"),
            t("الملف الورقي في المؤسسة متاعك", "Dossier papier déposé dans ton établissement"),
        ],
        "source": t("وزارة التعليم العالي والبحث العلمي", "Ministère de l'Enseignement supérieur (MESRS)"),
        "sourceUrl": "https://www.mes.tn",
        "publishedAt": "2026-10-29",
        "deadline": "2026-12-21",
        "category": "etranger", "categoryName": CAT_ETRANGER,
        "levels": ["LICENCE"],
        "urgent": False, "isExample": False,
    },
    {
        "id": 2,
        "title": t("منح التميّز السويسرية 2027-2028", "Bourses d'excellence de la Confédération suisse 2027-2028"),
        "summary": t(
            "منح للباحثين الشبان (لازمك تكون كمّلت الماستر) باش تعمل دكتوراه ولا إقامة بحث في سويسرا. تونس من البلدان المعنية. "
            "الترشحات تحلّت في أوت 2026، والآجال تختلف حسب البلاد: ثبّت في الموقع الرسمي السويسري وفي موقع الوزارة.",
            "Bourses pour jeunes chercheurs (master terminé exigé) : doctorat ou séjour de recherche en Suisse. La Tunisie fait partie "
            "des pays éligibles. Les candidatures ont ouvert en août 2026 ; la date limite dépend du pays : vérifie sur le site officiel "
            "suisse et sur celui du ministère."),
        "requiredDocs": [
            t("شهادة الماستر", "Diplôme de master"),
            t("مشروع بحث وموافقة أستاذ مؤطر في سويسرا", "Projet de recherche et accord d'un professeur en Suisse"),
        ],
        "source": t("كتابة الدولة السويسرية للتكوين والبحث (SEFRI)", "Secrétariat d'État suisse à la formation et à la recherche (SEFRI)"),
        "sourceUrl": "https://www.sbfi.admin.ch/scholarships_fr",
        "publishedAt": "2026-08-20",
        "deadline": None,
        "category": "etranger", "categoryName": CAT_ETRANGER,
        "levels": ["LICENCE"],
        "urgent": False, "isExample": False,
    },
    {
        "id": 3,
        "title": t("ماستر تونسي-إيطالي في الانتقال البيئي",
                   "Master tuniso-italien sur la transition écologique"),
        "summary": t(
            "ماستر مختص في إطار التعاون التونسي-الإيطالي: «Science, Technology and Sustainable Innovation for the Ecological "
            "Transition». الإعلان منشور في ركن التعاون الدولي في موقع وزارة التعليم العالي.",
            "Master spécialisé de la coopération tuniso-italienne : « Science, Technology and Sustainable Innovation for the "
            "Ecological Transition ». L'appel à candidatures est publié dans la rubrique Coopération du site du ministère."),
        "requiredDocs": [
            t("شوف قائمة الوثائق في الإعلان الرسمي", "Voir la liste des pièces dans l'appel officiel"),
        ],
        "source": t("وزارة التعليم العالي - التعاون الدولي", "MESRS — Coopération internationale"),
        "sourceUrl": "https://www.mes.tn",
        "publishedAt": None,
        "deadline": None,
        "category": "etranger", "categoryName": CAT_ETRANGER,
        "levels": ["LICENCE"],
        "urgent": False, "isExample": False,
    },
    {
        "id": 4,
        "title": t("مناظرة خاصة: من الإجازة لمرحلة المهندسين",
                   "Concours spécifique : de la licence au cycle ingénieur"),
        "summary": t(
            "كل عام تتحل مناظرة خاصة لأصحاب الإجازة (والمرحلة التحضيرية المندمجة) باش يدخلو لمدارس المهندسين، حسب منشور الوزارة. "
            "الترشحات عادة تتحل في الصيف (مثال: دورة 2026 في INTeK تسكّرت نهار 21 أوت 2026).",
            "Chaque année, un concours spécifique permet aux diplômés de licence (et des cycles préparatoires intégrés) d'entrer en "
            "école d'ingénieurs, selon la circulaire du ministère. Les candidatures ouvrent en général l'été (ex. : la session 2026 "
            "de l'INTeK a fermé le 21 août 2026)."),
        "requiredDocs": [
            t("كشوفات النقاط", "Relevés de notes"),
            t("نسخة من الشهادة ولا شهادة النجاح", "Copie du diplôme ou attestation de réussite"),
            t("CV", "CV"),
            t("نسخة من بطاقة التعريف", "Copie de la CIN"),
        ],
        "source": t("ENIT · INTeK · ENET'Com", "ENIT · INTeK · ENET'Com"),
        "sourceUrl": "https://enit.rnu.tn/formation/",
        "publishedAt": None,
        "deadline": None,
        "category": "ingenieur", "categoryName": CAT_INGENIEUR,
        "levels": ["LICENCE"],
        "urgent": False, "isExample": False,
    },
    {
        "id": 5,
        "title": t("انتداب الأمن الوطني (ضباط، متفقدين، أعوان)",
                   "Recrutement de la Sûreté nationale (officiers, inspecteurs, agents)"),
        "summary": t(
            "التسجيل على البوابة الرسمية، وبعدها تحط الملف في مركز الأمن ولا الحرس الوطني. الشروط العامة: الجنسية التونسية، "
            "العمر 20 سنة على الأقل، الطول 1,70 م للذكور و1,65 م للإناث، والنظر 15/20 على الأقل قبل التصحيح.",
            "Inscription sur le portail officiel, puis dépôt du dossier au poste de police ou de garde nationale. Conditions "
            "générales : nationalité tunisienne, 20 ans minimum, taille minimale 1,70 m (H) / 1,65 m (F), acuité visuelle d'au "
            "moins 15/20 avant correction."),
        "requiredDocs": [
            t("التسجيل على البوابة الرسمية", "Inscription sur le portail officiel"),
            t("الملف في مركز الأمن ولا الحرس", "Dossier au poste de police ou de garde nationale"),
        ],
        "source": t("وزارة الداخلية - الإدارة العامة للأمن الوطني", "Ministère de l'Intérieur — Sûreté nationale (DGSN)"),
        "sourceUrl": "https://recrutementdgsn.interieur.gov.tn",
        "publishedAt": None,
        "deadline": None,
        "category": "securite", "categoryName": CAT_SECURITE,
        "levels": ["BAC", "LICENCE"],
        "urgent": False, "isExample": False,
    },
    {
        "id": 6,
        "title": t("مناظرات الحرس الوطني", "Concours de la Garde nationale"),
        "summary": t(
            "مناظرة بالاختبارات: ملازم ولا وكيل بالباكالوريا (أقصى عمر 22 سنة للملازم و24 للوكيل)، وملازم أول بالأستاذية ولا "
            "الإجازة (أقصى عمر 30 سنة). الملف يتحط كان في مركز الأمن ولا الحرس الوطني متاع بلاصتك.",
            "Concours sur épreuves : lieutenant ou adjudant avec le bac (âge max. 22 ans pour lieutenant, 24 ans pour adjudant), "
            "sous-lieutenant avec une maîtrise ou une licence (âge max. 30 ans). Dépôt uniquement au poste de police ou de garde "
            "nationale de ton lieu de résidence."),
        "requiredDocs": [
            t("الباكالوريا ولا الإجازة حسب الرتبة", "Bac ou licence selon le grade"),
            t("الملف في مركز الأمن ولا الحرس", "Dossier au poste de police ou de garde nationale"),
        ],
        "source": t("وزارة الداخلية - الحرس الوطني", "Ministère de l'Intérieur — Garde nationale"),
        "sourceUrl": "https://www.interieur.gov.tn",
        "publishedAt": None,
        "deadline": None,
        "category": "securite", "categoryName": CAT_SECURITE,
        "levels": ["BAC", "LICENCE"],
        "urgent": False, "isExample": False,
    },
    {
        "id": 7,
        "title": t("مناظرات الديوانة التونسية", "Concours de la Douane tunisienne"),
        "summary": t(
            "مناظرات خارجية لانتداب ملازمين أولين، رقباء وعرفاء ديوانة. الاختبارات: كتابي (ثقافة عامة ولا اختصاص)، شفاهي ورياضي. "
            "الإعلانات تتنشر في بوابة المناظرات متاع الديوانة.",
            "Concours externes de sous-lieutenants, sergents et caporaux des douanes. Épreuves : écrit (culture générale ou "
            "spécialité), oral et sportif. Les avis sont publiés sur le portail des concours de la Douane."),
        "requiredDocs": [
            t("مطلب باسم وزير المالية", "Demande au nom du ministre des Finances"),
            t("نسخة من بطاقة التعريف", "Copie de la CIN"),
            t("نسخة من الشهادة (ومعادلة إذا من الخارج)", "Copie du diplôme (+ équivalence si étranger)"),
            t("مضمون ولادة ما فاتوش 3 أشهر", "Extrait de naissance de moins de 3 mois"),
            t("بطاقة إرشادات على الخط", "Fiche de renseignements en ligne"),
            t("4 ظروف خالصة معلوم البريد", "4 enveloppes affranchies"),
        ],
        "source": t("الإدارة العامة للديوانة", "Direction générale des Douanes"),
        "sourceUrl": "https://concours.douane.gov.tn",
        "publishedAt": None,
        "deadline": None,
        "category": "securite", "categoryName": CAT_SECURITE,
        "levels": ["BAC", "LICENCE"],
        "urgent": False, "isExample": False,
    },
    {
        "id": 8,
        "title": t("الأكاديمية العسكرية، الأكاديمية البحرية ومدرسة الطيران ببرج العامري",
                   "Académie militaire, Académie navale et École de l'aviation de Borj El Amri"),
        "summary": t(
            "مناظرة للناجحين في الدورة الرئيسية متاع الباك باش تولّي تلميذ ضابط. الشروط: تونسي، أعزب، عمرك بين 18 و23 سنة "
            "(في 31 ديسمبر)، معدل الباك 10/20 على الأقل و12/20 في التربية البدنية، والطول 1,67 م للذكور و1,60 م للإناث. "
            "دورة 2026 كانت من 23 جوان حتى 19 جويلية 2026 على موقع الوزارة: الدورة الجاية بعد نتائج باك 2027.",
            "Concours réservé aux admis de la session principale du bac pour devenir élève officier. Conditions : nationalité "
            "tunisienne, célibataire, 18 à 23 ans (au 31 décembre), bac avec au moins 10/20 et 12/20 en éducation physique, taille "
            "minimale 1,67 m (H) / 1,60 m (F). La session 2026 s'est tenue du 23 juin au 19 juillet 2026 sur le site du ministère : "
            "prochaine session après les résultats du bac 2027."),
        "requiredDocs": [
            t("التسجيل على الخط في موقع وزارة الدفاع", "Inscription en ligne sur le site du ministère de la Défense"),
            t("نجاح في الدورة الرئيسية متاع الباك", "Admission à la session principale du bac"),
        ],
        "source": t("وزارة الدفاع الوطني", "Ministère de la Défense nationale"),
        "sourceUrl": "https://www.defense.tn",
        "publishedAt": "2026-06-23",
        "deadline": None,
        "category": "defense", "categoryName": CAT_DEFENSE,
        "levels": ["BAC"],
        "urgent": False, "isExample": False,
    },
    {
        "id": 9,
        "title": t("الصحة العسكرية: تلاميذ ضباط صف (اختصاصات شبه طبية)",
                   "Santé militaire : élèves sous-officiers (spécialités paramédicales)"),
        "summary": t(
            "مناظرة ثانية للناجحين في الدورة الرئيسية متاع الباك، للتكوين في الاختصاصات شبه الطبية في مدرسة الصحة العسكرية. "
            "الترشحات كانت على موقع وزارة الدفاع من 23 جوان حتى 19 جويلية 2026: الدورة الجاية بعد نتائج باك 2027.",
            "Second concours pour les admis de la session principale du bac : formation aux spécialités paramédicales à l'École de "
            "santé militaire. Candidatures sur le site du ministère de la Défense du 23 juin au 19 juillet 2026 : prochaine session "
            "après les résultats du bac 2027."),
        "requiredDocs": [
            t("التسجيل على الخط في موقع وزارة الدفاع", "Inscription en ligne sur le site du ministère de la Défense"),
            t("نسخة من الاستدعاء للاختبارات", "Copie de la convocation aux épreuves"),
        ],
        "source": t("وزارة الدفاع الوطني - الإدارة العامة للصحة العسكرية",
                    "Ministère de la Défense — Direction générale de la santé militaire"),
        "sourceUrl": "https://www.defense.tn",
        "publishedAt": "2026-06-23",
        "deadline": None,
        "category": "defense", "categoryName": CAT_DEFENSE,
        "levels": ["BAC"],
        "urgent": False, "isExample": False,
    },
    # ---- Prépa : concours nationaux d'entrée aux cycles d'ingénieurs ----
    {
        "id": 10,
        "title": t("المناظرات الوطنية للدخول لمراحل تكوين المهندسين: دورة 2027",
                   "Concours nationaux d'entrée aux cycles d'ingénieurs : session 2027"),
        "summary": t(
            "قرار فتح المناظرات يتنشر في الرائد الرسمي في الربيع: في 2026 تنشر نهار 3 أفريل 2026، وكان فيه 3238 بلاصة في الاختصاصات الكل. "
            "التسجيل، الرزنامة، الاستدعاءات والنتائج الكل على الموقع الرسمي للمناظرات. تبّع الموقع من مارس باش ما تفوتكش آجال التسجيل.",
            "L'arrêté d'ouverture des concours paraît au JORT au printemps : en 2026, il a été publié le 3 avril 2026, avec 3 238 places "
            "toutes spécialités confondues. Inscriptions, calendrier des épreuves, convocations et résultats sont tous sur le site officiel "
            "des concours. Suis-le dès mars pour ne pas rater la période d'inscription."),
        "requiredDocs": [
            t("التسجيل على الخط في موقع المناظرات", "Inscription en ligne sur le site des concours"),
            t("بطاقة التعريف الوطنية", "Carte d'identité nationale"),
            t("معلوم المشاركة (حسب البلاغ الرسمي)", "Frais de participation (selon le communiqué officiel)"),
        ],
        "source": t("موقع المناظرات الوطنية للدخول لمراحل تكوين المهندسين", "Site des concours nationaux d'entrée aux cycles d'ingénieurs"),
        "sourceUrl": "https://concours-ingenieurs.rnu.tn",
        "publishedAt": "2026-04-03",
        "deadline": None,
        "category": "concours", "categoryName": CAT_CONCOURS,
        "levels": ["PREPA"],
        "urgent": False, "isExample": False,
    },
    {
        "id": 11,
        "title": t("بعد المناظرة: النتائج، الاختيارات وتأكيد التوجيه",
                   "Après le concours : résultats, choix et confirmation d'affectation"),
        "summary": t(
            "بعد الكتابي والشفاهي، تعمّر اختياراتك (المدارس والشعب) حسب الترتيب متاعك. النتائج النهائية لدورة 2026 تنشرت نهار 12 أوت 2026 "
            "على موقع المناظرات. بعد ما تتوجّه، لازم تأكد النتيجة متاعك على نفس الموقع في الآجال، وإلا تخسر البلاصة.",
            "Après l'écrit et l'oral, tu saisis tes choix (écoles et filières) selon ton rang. Les résultats définitifs de la session 2026 "
            "ont été publiés le 12 août 2026 sur le site des concours. Une fois affecté, tu dois confirmer ton résultat sur ce même site "
            "dans les délais, sinon tu perds ta place."),
        "requiredDocs": [
            t("الترتيب متاعك في المناظرة", "Ton rang au concours"),
            t("قائمة اختياراتك مرتّبة", "Ta liste de choix, classée"),
            t("تأكيد التوجيه على الخط", "Confirmation de l'affectation en ligne"),
        ],
        "source": t("موقع المناظرات الوطنية للدخول لمراحل تكوين المهندسين", "Site des concours nationaux d'entrée aux cycles d'ingénieurs"),
        "sourceUrl": "https://concours-ingenieurs.rnu.tn",
        "publishedAt": "2026-08-12",
        "deadline": None,
        "category": "concours", "categoryName": CAT_CONCOURS,
        "levels": ["PREPA"],
        "urgent": False, "isExample": False,
    },
    # ---- Bac : orientation universitaire ----
    {
        "id": 12,
        "title": t("التوجيه الجامعي 2027: الدليل والدورات", "Orientation universitaire 2027 : le guide et les tours"),
        "summary": t(
            "دليل التوجيه الجامعي يتنشر كل صيف على البوابة الرسمية، مع سكورات آخر الموجّهين والمعادلات حسب الشعبة. "
            "التوجيه يصير على دورات: تعمّر الرغبات متاعك على الخط في كل دورة، وتثبّت النتيجة. حضّر من توّا: احسب السكور متاعك في Khotwa "
            "وشوف الاختصاصات اللي تناسبك.",
            "Le guide de l'orientation universitaire est publié chaque été sur le portail officiel, avec les scores des derniers orientés "
            "et les formules par section. L'orientation se fait en plusieurs tours : tu saisis tes vœux en ligne à chaque tour, puis tu "
            "confirmes ton résultat. Prépare-toi dès maintenant : calcule ton score dans Khotwa et regarde les spécialités qui te correspondent."),
        "requiredDocs": [
            t("رقم بطاقة التعريف وكلمة السر متاع التوجيه", "Numéro de CIN et code d'accès à l'orientation"),
            t("قائمة الرغبات مرتّبة", "Ta liste de vœux, classée"),
        ],
        "source": t("البوابة الرسمية للتوجيه الجامعي", "Portail officiel de l'orientation universitaire"),
        "sourceUrl": "https://www.orientation.tn",
        "publishedAt": "2026-12-21",
        "deadline": None,
        "category": "orientation", "categoryName": CAT_ORIENTATION,
        "levels": ["BAC"],
        "urgent": False, "isExample": False,
    }
]


# ======================================================================
# Démarches administratives (les identifiants des pièces ne changent pas :
# ils servent aux cases déjà cochées par les étudiants).
# ======================================================================
WHERE = t("وين تمشي؟", "Où aller ?")
COST = t("قداش تكلف؟", "Combien ça coûte ?")
DELAY = t("قداش تستنى؟", "Quel délai ?")
LIMIT = t("الحد الأقصى", "Plafond")
CONTACT = t("للاستفسار", "Renseignements")


def papers(start, items):
    return [{"id": start + i, "label": x, "order": i + 1} for i, x in enumerate(items)]


DOCUMENTS = [
    {
        "id": 1, "icon": "🪪",
        "name": t("تبديل بطاقة التعريف من تلميذ إلى طالب", "CIN : passer d'élève à étudiant"),
        "description": t("تحديث المهنة في بطاقة التعريف كي تدخل للجامعة.",
                         "Mettre à jour la profession sur la CIN à l'entrée à l'université."),
        "intro": t("كي تدخل للجامعة، يلزمك تبدّل المهنة في بطاقة التعريف الوطنية من «تلميذ» إلى «طالب».",
                   "À l'entrée à l'université, il faut changer la profession sur ta CIN : « élève » devient « étudiant »."),
        "papers": papers(100, [
            t("المطبوعة الإدارية معمّرة وممضية", "Imprimé administratif rempli et signé"),
            t("مضمون ولادة ما فاتوش 3 أشهر", "Extrait de naissance de moins de 3 mois"),
            t("3 تصاور شمسية 3×4 بخلفية بيضاء ولا فاتحة", "3 photos d'identité 3×4 cm, fond blanc ou clair"),
            t("نسخة من بطاقة التعريف القديمة مع الأصل", "Copie et original de l'ancienne CIN"),
            t("شهادة ترسيم جامعي (تثبت المهنة الجديدة)", "Attestation d'inscription universitaire (nouvelle profession)"),
            t("وصل خلاص الطابع الجبائي", "Quittance du timbre fiscal"),
        ]),
        "adminInfo": {
            "items": [
                {"label": WHERE, "text": t("مركز الأمن ولا الحرس الوطني متاع بلاصة سكناك.",
                                           "Poste de police ou de garde nationale de ton lieu de résidence.")},
                {"label": COST, "text": t("3 دنانير لتبديل المعطيات، و25 دينار إذا ضاعت، تسرقت ولا تفسدت.",
                                          "3 DT pour un changement de données, 25 DT en cas de perte, vol ou détérioration.")},
                {"label": DELAY, "text": t("15 يوم تقريبا.", "Environ 15 jours.")},
            ],
            "officialSourceUrl": "https://services.interieur.gov.tn",
            "sourceLabel": t("وزارة الداخلية - الخدمات على الخط (بطاقة التعريف)", "Ministère de l'Intérieur — e-services (CIN)"),
            "updatedAt": CHECKED,
        },
        "isExample": False,
    },
    {
        "id": 2, "icon": "✈️",
        "name": t("كيفاش تعمل Passeport وإنت طالب؟", "Faire son passeport quand on est étudiant"),
        "description": t("جواز السفر بالتعريفة متاع التلامذة والطلبة.", "Le passeport au tarif élèves et étudiants."),
        "intro": t("الطلبة عندهم تعريفة خاصة في جواز السفر. حضّر الأوراق هاذي وامشي لمركز الأمن.",
                   "Les étudiants bénéficient d'un tarif réduit pour le passeport. Prépare ces pièces et va au poste de police."),
        "papers": papers(200, [
            t("مطبوعة مطلب جواز السفر معمّرة وممضية", "Imprimé de demande de passeport rempli et signé"),
            t("نسخة من بطاقة التعريف مع الأصل", "Copie de la CIN avec l'original"),
            t("4 تصاور شمسية 3,5×4,5 بخلفية بيضاء", "4 photos 3,5×4,5 cm, fond blanc"),
            t("شهادة ترسيم جامعي", "Certificat d'inscription universitaire"),
            t("وصل خلاص الطابع الجبائي", "Quittance du timbre fiscal"),
        ]),
        "adminInfo": {
            "items": [
                {"label": WHERE, "text": t("مركز الأمن ولا الحرس الوطني.", "Poste de police ou de garde nationale.")},
                {"label": COST, "text": t("25 دينار للتلامذة والطلبة، 80 دينار للآخرين، 150 دينار إذا ضاع ولا تفسد.",
                                          "25 DT pour les élèves et étudiants, 80 DT pour les autres, 150 DT en cas de perte ou de détérioration.")},
                {"label": DELAY, "text": t("15 يوم تقريبا.", "Environ 15 jours.")},
            ],
            "officialSourceUrl": "https://services.interieur.gov.tn",
            "sourceLabel": t("وزارة الداخلية - جواز السفر", "Ministère de l'Intérieur — Passeport"),
            "updatedAt": CHECKED,
        },
        "isExample": False,
    },
    {
        "id": 3, "icon": "💳",
        "name": t("Carte Technologique Internationale (CTI)", "Carte technologique internationale (CTI)"),
        "description": t("بطاقة باش تخلّص على الإنترنت بالعملة الصعبة.", "Pour payer en devises sur Internet."),
        "intro": t("الـCTI تخليك تخلّص على الإنترنت (تسجيل، كتب، خدمات). تطلبها من البريد التونسي.",
                   "La CTI permet de payer en ligne en devises (inscriptions, livres, services). Elle se demande à La Poste."),
        "papers": papers(300, [
            t("نسخة مطابقة للأصل من الباكالوريا (على الأقل)", "Copie conforme du baccalauréat (au minimum)"),
            t("نسخة من بطاقة التعريف", "Copie de la CIN"),
            t("المطلب في مكتب البريد (ولا عن طريق MyPoste)", "Demande au bureau de poste (ou via MyPoste)"),
            t("حساب CCP مفتوح ولا تحلّو", "Compte CCP existant ou à ouvrir"),
        ]),
        "adminInfo": {
            "items": [
                {"label": WHERE, "text": t("مكتب البريد ولا تطبيقة/موقع MyPoste.", "Bureau de poste, ou l'espace en ligne MyPoste.")},
                {"label": LIMIT, "text": t("1000 دينار في العام للأشخاص الطبيعيين.", "1 000 DT par an pour les personnes physiques.")},
                {"label": CONTACT, "text": t("مركز النداء متاع البريد التونسي: 1828.", "Centre d'appel de La Poste Tunisienne : 1828.")},
            ],
            "officialSourceUrl": "https://my.poste.tn",
            "sourceLabel": t("البريد التونسي - MyPoste", "La Poste Tunisienne — MyPoste"),
            "updatedAt": CHECKED,
        },
        "isExample": False,
    },
    {
        "id": 4, "icon": "🎓",
        "name": t("أول عام Fac؟ أوراق المنحة الجامعية", "Première année ? Le dossier de la bourse"),
        "description": t("التسجيل المسبق على الخط، وبعدها الملف الورقي.", "Pré-inscription en ligne, puis dossier papier."),
        "intro": t("المنحة تمر بديوان الخدمات الجامعية اللي تتبعو الفاك متاعك (الشمال، الوسط ولا الجنوب). "
                   "لازم تبدا بالتسجيل على الخط.",
                   "La bourse passe par l'Office des œuvres universitaires dont dépend ta faculté (Nord, Centre ou Sud). "
                   "Commence obligatoirement par la pré-inscription en ligne."),
        "papers": papers(400, [
            t("التسجيل المسبق على موقع الديوان", "Pré-inscription en ligne sur le site de l'Office"),
            t("المطلب المطبوع من الموقع", "Demande imprimée depuis le site"),
            t("نسخة من بطاقة التعريف", "Copie de la CIN"),
            t("شهادة ترسيم جامعي", "Attestation d'inscription"),
            t("مضمون ولادة", "Extrait de naissance"),
            t("تصاريح بمداخيل الوالدين", "Déclarations de revenus des parents"),
            t("شهادة عدم انخراط في CNSS / CNRPS (إذا لزم)", "Attestation de non-affiliation CNSS / CNRPS (si applicable)"),
        ]),
        "adminInfo": {
            "items": [
                {"label": WHERE, "text": t(
                    "ديوان الخدمات الجامعية: الشمال ooun.tn · الوسط oouc.rnu.tn · الجنوب oous.rnu.tn",
                    "Office des œuvres universitaires : Nord ooun.tn · Centre oouc.rnu.tn · Sud oous.rnu.tn")},
            ],
            "officialSourceUrl": "https://www.ooun.tn",
            "sourceLabel": t("ديوان الخدمات الجامعية للشمال (OOUN)", "Office des œuvres universitaires du Nord (OOUN)"),
            "updatedAt": CHECKED,
        },
        "isExample": False,
    },
    {
        "id": 5, "icon": "🏠",
        "name": t("المبيت الجامعي (OOUN / OOUC / OOUS)", "Foyer universitaire (OOUN / OOUC / OOUS)"),
        "description": t("تعمل حساب وتختار المبيت على الخط.", "Créer un compte et choisir son foyer en ligne."),
        "intro": t("الطلب يتعمل على موقع الديوان حسب الولاية متاع المؤسسة الجامعية متاعك.",
                   "La demande se fait sur le portail de l'Office selon le gouvernorat de ton établissement."),
        "papers": papers(500, [
            t("حساب على موقع الديوان واختيار المبيت", "Compte sur le portail de l'Office et choix du foyer"),
            t("شهادة ترسيم جامعي", "Attestation d'inscription"),
            t("شهادة إقامة", "Certificat de résidence"),
            t("نسخة من بطاقة التعريف", "Copie de la CIN"),
        ]),
        "adminInfo": {
            "items": [
                {"label": WHERE, "text": t(
                    "الشمال: ooun.tn/foyers-prives · الوسط: oouc.rnu.tn · الجنوب: oous.rnu.tn",
                    "Nord : ooun.tn/foyers-prives · Centre : oouc.rnu.tn · Sud : oous.rnu.tn")},
            ],
            "officialSourceUrl": "https://www.ooun.tn/foyers-prives/",
            "sourceLabel": t("ديوان الخدمات الجامعية (OOUN / OOUC / OOUS)", "Offices des œuvres universitaires (OOUN / OOUC / OOUS)"),
            "updatedAt": CHECKED,
        },
        "isExample": False,
    },
    {
        "id": 6, "icon": "📒",
        "name": t("الدفتر الأبيض (Carnet blanc)", "Carnet blanc (soins gratuits)"),
        "description": t("العلاج المجاني ولا بتعريفة منخفضة للعائلات محدودة الدخل.",
                         "Soins gratuits ou à tarif réduit pour les familles à faible revenu."),
        "intro": t("الإعانة هاذي (برنامج أمان اجتماعي) للعائلات اللي دخلها محدود. الملف يتحط في مصالح النهوض الاجتماعي. "
                   "الوزارة تعوّض شوية بشوية الدفاتر البيضاء والصفراء ببطاقة «أمان اجتماعي».",
                   "Cette aide (programme Amen Social) vise les familles à faible revenu. Le dossier se dépose auprès des services de "
                   "la Promotion sociale. Le ministère remplace progressivement les carnets blancs et jaunes par la carte Amen Social."),
        "papers": papers(600, [
            t("امشي لوحدة النهوض الاجتماعي الأقرب ليك واسأل على قائمة الوثائق",
              "Va à l'unité locale de promotion sociale la plus proche et demande la liste des pièces"),
            t("حضّر الوثائق اللي تثبت دخل العائلة", "Prépare les justificatifs de revenus de la famille"),
            t("حط الملف وتابعو مع نفس الوحدة", "Dépose le dossier et suis-le auprès de la même unité"),
        ]),
        "adminInfo": {
            "items": [
                {"label": WHERE, "text": t("وحدة النهوض الاجتماعي المحلية (وزارة الشؤون الاجتماعية).",
                                           "Unité locale de promotion sociale (ministère des Affaires sociales).")},
            ],
            "officialSourceUrl": "https://www.social.gov.tn",
            "sourceLabel": t("وزارة الشؤون الاجتماعية", "Ministère des Affaires sociales"),
            "updatedAt": CHECKED,
        },
        "isExample": False,
    },
]


# ======================================================================
# Conseils (articles) avec leurs sources
# ======================================================================
CATEGORIES = [
    {"id": 1, "name": t("Bons Plans", "Bons plans")},
    {"id": 2, "name": t("Budget", "Budget")},
    {"id": 3, "name": t("Survie", "Survie")},
    {"id": 4, "name": t("الإجازة", "Licence")},
    {"id": 5, "name": t("الباك", "Bac")},
    {"id": 6, "name": t("التحضيرية", "Prépa")},
    {"id": 7, "name": t("الراحة", "Bien-être")},
]


def sec(order, heading, body):
    return {"order": order, "heading": heading, "body": body}


def src(label, url=None):
    return {"label": label, "url": url}


ARTICLES = [
    {
        "id": 1, "emoji": "💸", "categoryId": 2, "readingMinutes": 3,
        "title": t("كيفاش ما تصرفش مصروف شهر كامل في جمعة وحدة؟",
                   "Comment ne pas dépenser l'argent du mois en une semaine ?"),
        "intro": t(
            "نهار الاثنين تحس روحك مليونير، ونهار الجمعة تولّي تحسب في الدنانير باش تشري قهوة؟ Welcome to student life! 😂\n\n"
            "أول ما يوصلك المصروف، تبدأ الأحلام: قهوة مع أصحابك، شوية shopping، commande، sortie في الويكاند... "
            "وتقول في بالك: \"مازال الشهر طويل، عندي برشا فلوس!\"\n\n"
            "أما المفاجأة؟ بعد 5 أيام، تفتح portefeuille تلقى فيه 3 دنانير وbon courage حتى لآخر الشهر. 💀",
            "Le lundi tu te sens millionnaire, et le vendredi tu comptes tes dinars pour un café ? Bienvenue dans la vie étudiante ! 😂\n\n"
            "Dès que l'argent du mois arrive, on se fait plaisir : café avec les amis, un peu de shopping, une commande, une sortie "
            "le week-end… en se disant : « le mois est encore long, j'ai plein d'argent ! »\n\n"
            "La surprise ? Cinq jours plus tard, il reste 3 dinars dans le portefeuille… et bon courage jusqu'à la fin du mois. 💀"),
        "sections": [
            sec(1, t("1. قبل ما تصرف، اعرف قداش عندك", "1. Avant de dépenser, sache combien tu as"),
                t("أول خطوة هي تعرف الميزانية الحقيقية متاعك. قداش لازمك transport؟ قداش للماكلة؟ خاطر الـ300 دينار موش الكل فلوس تنجم تصرفهم على كيفك!",
                  "Première étape : connaître ton vrai budget. Combien pour le transport ? Pour la nourriture ? Tes 300 dinars ne sont pas tous de l'argent libre !")),
            sec(2, t("2. قاعدة الـ50/30/20... بنسخة étudiant", "2. La règle 50/30/20… version étudiant"),
                t("تنجم تقسّم مصروفك: 50% للحاجات الأساسية، 30% للمصاريف الشخصية، و20% للطوارئ والتوفير.",
                  "Répartis ton budget : 50 % pour l'essentiel, 30 % pour tes envies, 20 % pour les imprévus et l'épargne.")),
            sec(3, t("3. احذر من مصاريف \"كان دينار ولا زوز\"", "3. Attention aux dépenses « juste un ou deux dinars »"),
                t("أخطر حاجة في الميزانية هي المصاريف الصغيرة! قهوة بـ3 دنانير، snack بـ4 دنانير... كي تجمعهم تلقى روحك صرفت برشا.",
                  "Le plus dangereux, ce sont les petites dépenses ! Un café à 3 dinars, un snack à 4 dinars… additionnés, ça fait beaucoup.")),
        ],
        "sources": [
            src(t("Elizabeth Warren و Amelia Warren Tyagi، كتاب «All Your Worth» (2005): أصل قاعدة 50/30/20",
                  "Elizabeth Warren et Amelia Warren Tyagi, « All Your Worth » (2005) : origine de la règle 50/30/20")),
        ],
    },
    {
        "id": 2, "emoji": "🥖", "categoryId": 3, "readingMinutes": 3,
        "title": t("كيفاش عديت جمعة كاملة بـ10 دنانير؟", "Comment j'ai tenu une semaine avec 10 dinars"),
        "intro": t(
            "10 دنانير، 7 أيام، وطالب جامعي... هل هي مهمة مستحيلة ولا نجموا ننجحو فيها؟\n\n"
            "تخيّل تفيق نهار الاثنين، تفتح portefeuille وتلقى كان ورقة 10 دنانير. الشهر مازال ما كملش، والمصروف الجاي بعيد. Panic mode activated. 💀",
            "10 dinars, 7 jours, un étudiant… mission impossible ou défi réussi ?\n\n"
            "Imagine : lundi matin, tu ouvres ton portefeuille et il ne reste qu'un billet de 10 dinars. Le mois n'est pas fini et "
            "le prochain virement est loin. Mode panique activé. 💀"),
        "sections": [
            sec(1, t("الاثنين: أول خطوة، نعمل Plan", "Lundi : d'abord, un plan"),
                t("قبل ما نشري أي حاجة، لازم نعرف شنوّة موجود عندي في الدار. خبز؟ موجود. مقرونة؟ موجودة. أول قاعدة: ما تشريش حاجة عندك منها أصلاً.",
                  "Avant d'acheter quoi que ce soit, je regarde ce que j'ai déjà. Du pain ? Oui. Des pâtes ? Oui. Règle n° 1 : ne pas racheter ce qu'on a déjà.")),
            sec(2, t("الثلاثاء: Goodbye livraison!", "Mardi : adieu la livraison !"),
                t("أكبر عدو للميزانية هو الأكل الجاهز. بدل ما تشري sandwich كل نهار، حضّر حاجة بسيطة من الدار.",
                  "Le pire ennemi du budget, c'est la nourriture toute prête. Au lieu d'un sandwich par jour, prépare quelque chose de simple à la maison.")),
            sec(3, t("الأربعاء: اكتشفت قيمة الدينار!", "Mercredi : j'ai découvert la valeur d'un dinar !"),
                t("كي تكون ميزانيتك محدودة، تولّي تفكّر مرتين قبل كل achat. هل نحتاج الحاجة هاذي؟ هل نجم نستنى؟",
                  "Avec un petit budget, on réfléchit à deux fois avant chaque achat. En ai-je vraiment besoin ? Est-ce que ça peut attendre ?")),
        ],
        "sources": [
            src(t("تجربة شخصية لطالب من فريق Khotwa (موش دراسة علمية)",
                  "Témoignage d'un étudiant de l'équipe Khotwa (pas une étude scientifique)")),
        ],
    },
    {
        "id": 3, "emoji": "🎫", "categoryId": 1, "readingMinutes": 3,
        "title": t("Carte étudiant: juste un outil باش تسطّر بيها ولا عندها قيمة أكبر؟",
                   "Carte étudiant : simple bout de plastique ou vrai bon plan ?"),
        "intro": t(
            "تخرجها وقت inscription، تستعملها في الجامعة، وبعد تحطّها في portefeuille وتنسى وجودها... أما تعرف اللي Carte étudiant "
            "تنجم تكون أكثر من مجرد بطاقة؟ 👀",
            "On la sort à l'inscription, on l'utilise à la fac, puis on l'oublie au fond du portefeuille… Et si ta carte étudiant "
            "valait plus que ça ? 👀"),
        "sections": [
            sec(1, t("1. Transport: اشتراك الطلبة", "1. Transport : l'abonnement étudiant"),
                t("في تونس الكبرى، تنجم تشري اشتراك Transtu / TGM / Métro متاع الطلبة على الخط في ichtirak.poste.tn ولا في مكتب البريد. "
                  "يلزمك وصل التسجيل الجامعي (ولا شهادة ترسيم فيها تصويرتك وطابع المؤسسة) وتصويرة. للاستفسار: 1828.",
                  "Dans le Grand Tunis, l'abonnement étudiant Transtu / TGM / Métro s'achète en ligne sur ichtirak.poste.tn ou au bureau "
                  "de poste. Il faut le reçu d'inscription universitaire (ou un certificat d'inscription avec ta photo et le cachet de "
                  "l'établissement) et une photo. Renseignements : 1828.")),
            sec(2, t("2. Réductions؟ إي، اسأل قبل ما تخلّص!", "2. Des réductions ? Demande avant de payer !"),
                t("ما فماش قائمة رسمية وحدة للتخفيضات. بعض المكتبات، قاعات الرياضة والسينما يعملو تعريفة طلبة: ديما اسأل وورّي البطاقة.",
                  "Il n'existe pas de liste officielle unique des réductions. Certaines librairies, salles de sport et cinémas ont un "
                  "tarif étudiant : demande toujours en montrant ta carte.")),
            sec(3, t("3. ثقافة وترفيه بأسعار الطلبة", "3. Culture et loisirs à prix étudiant"),
                t("فتّش على Tarifs étudiants ولا Journées portes ouvertes في الفضاءات الثقافية، وثبّت في الصفحات الرسمية متاعهم.",
                  "Cherche les tarifs étudiants et les journées portes ouvertes des lieux culturels, et vérifie sur leurs pages officielles.")),
        ],
        "sources": [
            src(t("إدارتي: شراء اشتراك Transtu / TGM / Métro للطلبة عبر البريد",
                  "Idaraty : achat d'abonnement Transtu, TGM, Métro (étudiants) via La Poste"),
                "https://idaraty.tn/fr/procedures/achat-dabonnement-transtu-tgm-metro-etudiants-la-poste"),
            src(t("البريد التونسي: اشتراكات النقل على الخط", "La Poste Tunisienne : abonnements de transport en ligne"),
                "https://www.ichtirak.poste.tn"),
        ],
    },
    {
        "id": 4, "emoji": "🍅", "categoryId": 6, "readingMinutes": 2,
        "title": t("طريقة Pomodoro", "La méthode Pomodoro"),
        "intro": t("25 دقيقة خدمة مركّزة و5 دقايق راحة. بعد 4 دورات، خذ راحة طويلة (15 لـ30 دقيقة).",
                   "25 minutes de travail concentré, puis 5 minutes de pause. Après 4 cycles, fais une longue pause (15 à 30 minutes)."),
        "sections": [
            sec(1, t("كيفاش تطبّقها؟", "Comment l'appliquer ?"),
                t("اختار مهمة وحدة، حط chrono على 25 دقيقة، وما تقطعش روحك حتى يرنّ. إذا تفكّرت حاجة أخرى، اكتبها على ورقة وكمّل.",
                  "Choisis une seule tâche, règle un minuteur sur 25 minutes et ne t'interromps pas avant la sonnerie. Si une autre idée "
                  "arrive, note-la sur une feuille et continue.")),
            sec(2, t("علاش تخدم؟", "Pourquoi ça marche ?"),
                t("الوقت القصير يسهّل البداية ويقلّل التشتيت، والراحة المنتظمة تحافظ على التركيز.",
                  "Un temps court rend le démarrage plus facile et limite les distractions ; les pauses régulières entretiennent la concentration.")),
        ],
        "sources": [
            src(t("Francesco Cirillo، صاحب طريقة Pomodoro (الموقع الرسمي)",
                  "Francesco Cirillo, créateur de la méthode Pomodoro (site officiel)"),
                "https://www.pomodorotechnique.com"),
        ],
    },
    {
        "id": 5, "emoji": "🫁", "categoryId": 6, "readingMinutes": 2,
        "title": t("كيفاش تقلل التوتر قبل المناظرة", "Réduire le stress avant le concours"),
        "intro": t("جرّب «التماسك القلبي»: شهيق 5 ثواني وزفير 5 ثواني (6 أنفاس في الدقيقة)، لمدة 5 دقايق.",
                   "Essaie la cohérence cardiaque : inspire 5 secondes, expire 5 secondes (6 respirations par minute), pendant 5 minutes."),
        "sections": [
            sec(1, t("القاعدة 3-6-5", "La règle 3-6-5"),
                t("3 مرات في النهار، 6 أنفاس في الدقيقة، 5 دقايق كل مرة. تنجم تعملها قبل المراجعة ولا قبل ما تدخل للامتحان.",
                  "3 fois par jour, 6 respirations par minute, 5 minutes à chaque fois. À faire avant de réviser ou avant d'entrer à l'examen.")),
            sec(2, t("إذا التوتر كبير", "Si le stress est trop fort"),
                t("التنفس يعاون، أما ما يعوّضش الطبيب. إذا التوتر مانعك تنعس ولا تقرا، احكي مع طبيب ولا أخصائي نفساني.",
                  "La respiration aide, mais ne remplace pas un médecin. Si le stress t'empêche de dormir ou d'étudier, parles-en à un "
                  "médecin ou à un psychologue.")),
        ],
        "sources": [
            src(t("Université Laval: التماسك القلبي", "Université Laval — La cohérence cardiaque"),
                "https://www.ulaval.ca/mon-equilibre-ul/mes-habitudes-de-vie/coherence-cardiaque"),
        ],
    },
    {
        "id": 6, "emoji": "🧭", "categoryId": 5, "readingMinutes": 2,
        "title": t("رتّب رغباتك في التوجيه", "Classe bien tes vœux d'orientation"),
        "intro": t("رتّب اختياراتك من اللي تحبها أكثر للأضمن، وقارن السكور متاعك بسكورات آخر الموجّهين في السنوات اللي فاتت.",
                   "Classe tes choix du plus souhaité au plus sûr, et compare ton score aux scores des derniers orientés des années précédentes."),
        "sections": [
            sec(1, t("استعمل الأرقام الرسمية", "Utilise les chiffres officiels"),
                t("سكورات آخر الموجّهين ودليل التوجيه الجامعي يتنشرو كل عام على البوابة الرسمية للتوجيه الجامعي. "
                  "Khotwa يستعمل أرقام 2025 كمرجع، أما هي تتبدّل من عام لعام.",
                  "Les scores des derniers orientés et le guide de l'orientation universitaire sont publiés chaque année sur le portail "
                  "officiel de l'orientation. Khotwa utilise les chiffres 2025 comme repère, mais ils changent d'une année à l'autre.")),
        ],
        "sources": [
            src(t("البوابة الرسمية للتوجيه الجامعي", "Portail officiel de l'orientation universitaire"), "https://www.orientation.tn"),
        ],
    },
    {
        "id": 7, "emoji": "🤝", "categoryId": 5, "readingMinutes": 1,
        "title": t("ما تقررش وإنت تحت الضغط", "Ne décide pas sous la pression"),
        "intro": t("كلّم مستشار إعلام وتوجيه قبل ما تثبّت رغباتك، موش برك الأهل والصحاب.",
                   "Parle à un conseiller d'information et d'orientation avant de valider tes vœux, pas seulement à ta famille et tes amis."),
        "sections": [],
        "sources": [
            src(t("البوابة الرسمية للتوجيه الجامعي", "Portail officiel de l'orientation universitaire"), "https://www.orientation.tn"),
        ],
    },
    {
        "id": 8, "emoji": "📁", "categoryId": 4, "readingMinutes": 1,
        "title": t("حضّر ملف المناظرة", "Prépare ton dossier de concours"),
        "intro": t("اجمع كشوفات النقاط، نسخة الشهادة، الـCV ونسخة بطاقة التعريف قبل ما يتحلّ التسجيل في المناظرة الخاصة لمرحلة المهندسين.",
                   "Rassemble relevés de notes, copie du diplôme, CV et copie de la CIN avant l'ouverture du concours spécifique d'accès au cycle ingénieur."),
        "sections": [],
        "sources": [
            src(t("ENIT: التكوين والمناظرات", "ENIT — Formation et concours"), "https://enit.rnu.tn/formation/"),
        ],
    },
    {
        "id": 9, "emoji": "😴", "categoryId": 7, "readingMinutes": 1,
        "title": t("نعس قبل ما تزيد تقرا", "Dors avant de réviser encore"),
        "intro": t("النوم يعاون المخ باش يثبّت اللي قريتو في الذاكرة الطويلة. ليلة نوم مليحة خير من ساعة مراجعة زايدة.",
                   "Le sommeil aide le cerveau à fixer ce que tu as appris dans la mémoire à long terme. Une bonne nuit vaut mieux qu'une heure de révision en plus."),
        "sections": [],
        "sources": [
            src(t("Inserm (2011): النوم يلعب دور كبير في حفظ المعلومات المهمة",
                  "Inserm (2011) : le sommeil joue un rôle clé dans la mémorisation des informations importantes"),
                "https://www.ipubli.inserm.fr/handle/10608/13848"),
        ],
    },
]


# ======================================================================
# Conseils enrichis : niveaux, vidéos, témoignages, tests, outils
# (voir tool/content_rich.py). Les textes ci-dessus sont gardés tels quels.
# ======================================================================
from content_rich import enrich  # noqa: E402

CATEGORIES, ARTICLES = enrich(CATEGORIES, ARTICLES)
