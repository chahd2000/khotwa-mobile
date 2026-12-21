# -*- coding: utf-8 -*-
"""Contenu enrichi des conseils : niveaux, vidéos, témoignages, tests, outils.

Utilisé par tool/content_sources.py (fonction enrich). Les textes et les
sources des 9 premiers conseils restent ceux de content_sources.py : on y
ajoute seulement des niveaux et des blocs, et des sections aux conseils vides.

Règles suivies :
- vidéos : identifiants YouTube trouvés et vérifiés sur youtube.com
  (titre exact recopié) ;
- témoignages : résumés en nos mots de vraies vidéos, avec le lien ;
- tests : auto-évaluations écrites par l'équipe, présentées comme telles
  (pas des tests cliniques) ;
- numéros d'aide : numéros officiels tunisiens annoncés par les ministères.
"""


def t(ar, fr):
    return {"ar": ar, "fr": fr}


# ----------------------------------------------------------------------------
# Constructeurs de blocs
# ----------------------------------------------------------------------------
def video(youtube, title, lang, by=None, note=None):
    b = {"type": "video", "youtube": youtube, "title": title, "lang": lang}
    if by:
        b["by"] = by
    if note:
        b["note"] = note
    return b


def testimony(who, text, url):
    return {"type": "testimony", "who": who, "text": text, "url": url}


def tool(name):
    return {"type": "tool", "tool": name}


def tips(title, items):
    return {"type": "tips", "title": title, "items": items}


def links(title, items):
    return {"type": "links", "title": title, "items": [{"label": l, "url": u} for l, u in items]}


def action(label, target):
    return {"type": "action", "label": label, "target": target}


def quiz(title, intro, questions, options, results):
    return {
        "type": "quiz", "title": title, "intro": intro, "questions": questions,
        "options": [{"label": l, "score": s} for l, s in options],
        "results": [{"min": a, "max": b, "title": ti, "text": tx} for a, b, ti, tx in results],
    }


def sec(order, heading, body):
    return {"order": order, "heading": heading, "body": body}


def src(label, url=None):
    return {"label": label, "url": url}


BAC, PREPA, LICENCE = "BAC", "PREPA", "LICENCE"
ALL = [BAC, PREPA, LICENCE]

FREQ = [
    (t("أبداً", "Jamais"), 0),
    (t("ساعات", "Parfois"), 1),
    (t("برشا", "Souvent"), 2),
    (t("ديما", "Presque toujours"), 3),
]
READY = [
    (t("لا مازال", "Pas encore"), 0),
    (t("شوية", "En partie"), 1),
    (t("إي", "Oui"), 2),
]

# ----------------------------------------------------------------------------
# Numéros d'aide (Tunisie)
# ----------------------------------------------------------------------------
HELP_TITLE = t("إذا تحس روحك موش لاباس، احكي مع حد", "Si ça ne va pas, parles-en à quelqu'un")
LINE_HEALTH = {
    "label": t("وزارة الصحة: استشارة نفسية مجانية", "Ministère de la Santé : consultation psychologique gratuite"),
    "phone": "80105050",
    "note": t("رقم أخضر مجاني، مع أخصائيين نفسانيين", "Numéro vert gratuit, avec des psychologues"),
}
LINE_PUPILS = {
    "label": t("رقم أخضر للتلامذة: إنصات ودعم نفسي", "Numéro vert des élèves : écoute et soutien psychologique"),
    "phone": "80106080",
    "note": t("من الاثنين للجمعة، 9:30 لـ15:30", "Du lundi au vendredi, 9h30 à 15h30"),
}
LINE_FAMILY = {
    "label": t("الخط الأخضر 1809: إنصات وتوجيه", "Ligne verte 1809 : écoute et orientation"),
    "phone": "1809",
    "note": t("24/24 و7/7، للأطفال والعائلات", "24 h/24, 7 j/7, pour les jeunes et les familles"),
}
LINE_SAMU = {
    "label": t("حالة استعجالية: SAMU", "Urgence : SAMU"),
    "phone": "190",
    "note": t("إذا فما خطر عليك ولا على حد آخر", "En cas de danger pour toi ou quelqu'un d'autre"),
}


def help_block(levels):
    items = []
    if BAC in levels:
        items += [LINE_PUPILS, LINE_FAMILY]
    items += [LINE_HEALTH, LINE_SAMU]
    return {"type": "help", "title": HELP_TITLE, "items": items}


# ----------------------------------------------------------------------------
# Tests d'auto-évaluation
# ----------------------------------------------------------------------------
QUIZ_STRESS = quiz(
    t("وين وصل التوتر متاعك؟", "Où en est ton stress ?"),
    t("فكّر في الجمعتين اللي فاتو وجاوب بصراحة.", "Pense aux deux dernières semaines et réponds franchement."),
    [
        t("نلقى صعوبة باش نرقد ولا نفيق برشا في الليل.", "J'ai du mal à m'endormir ou je me réveille souvent la nuit."),
        t("نحس روحي متوتر ولا معصّب على حاجات صغيرة.", "Je me sens tendu(e) ou irritable pour des petites choses."),
        t("المخ متاعي ما يحبس يخمّم في الامتحانات.", "Mon esprit tourne sans arrêt autour des examens."),
        t("نأجّل المراجعة خاطر نخاف ما ننجحش.", "Je repousse mes révisions parce que j'ai peur d'échouer."),
        t("نحس بوجيعة في الكرش، الراس ولا قلبي يدق بالزربة.", "J'ai mal au ventre, à la tête, ou le cœur qui bat vite."),
        t("نحس اللي ما عنديش وقت لحتى حاجة تفرّحني.", "J'ai l'impression de n'avoir plus de temps pour ce qui me fait du bien."),
    ],
    FREQ,
    [
        (0, 5, t("التوتر تحت السيطرة 🙂", "Stress sous contrôle 🙂"),
         t("عندك شوية توتر وهذا عادي قبل الامتحانات. حافظ على النوم والراحة والحركة.",
           "Un peu de stress, c'est normal avant les examens. Garde ton sommeil, tes pauses et un peu d'activité physique.")),
        (6, 11, t("توتر متوسط: وقت باش تهتم بروحك", "Stress modéré : prends soin de toi"),
         t("جرّب تمرين التنفس هوني 3 مرات في النهار، قسّم المراجعة بـPomodoro، واحكي مع حد تثق فيه.",
           "Essaie l'exercice de respiration ci-dessus 3 fois par jour, découpe tes révisions avec Pomodoro et parles-en à quelqu'un de confiance.")),
        (12, 18, t("توتر عالي: ما تبقاش وحدك", "Stress élevé : ne reste pas seul(e)"),
         t("التوتر قاعد يأثّر على حياتك. احكي مع عايلتك، صاحبك، ولا طبيب. الأرقام اللي تحت مجانية وفيها مختصين يسمعوك.",
           "Le stress pèse sur ton quotidien. Parle à ta famille, à un ami ou à un médecin. Les numéros ci-dessous sont gratuits, avec des professionnels pour t'écouter.")),
    ],
)

QUIZ_SLEEP = quiz(
    t("النوم متاعك يعاونك في المراجعة؟", "Ton sommeil t'aide-t-il à réviser ?"),
    t("جاوب على الجمعة اللي فاتت.", "Réponds pour la semaine dernière."),
    [
        t("نرقد أقل من 7 سوايع في الليل.", "Je dors moins de 7 heures par nuit."),
        t("نقعد على التليفون في الفرش قبل ما نرقد.", "Je reste sur mon téléphone au lit avant de dormir."),
        t("نسهر للصباح باش نراجع قبل الامتحان.", "Je passe des nuits blanches à réviser avant un examen."),
        t("نشرب قهوة ولا مشروبات طاقة بعد العشية.", "Je bois du café ou des boissons énergisantes après 16 h."),
        t("نرقد ونفيق في أوقات مختلفة برشا من نهار لنهار.", "Je me couche et me lève à des heures très différentes d'un jour à l'autre."),
    ],
    FREQ,
    [
        (0, 4, t("النوم صاحبك 🌙", "Ton sommeil est ton allié 🌙"),
         t("عادات مليحة! المخ متاعك يثبّت اللي قريتو كي ترقد.", "Bonnes habitudes ! Ton cerveau fixe ce que tu as appris pendant que tu dors.")),
        (5, 9, t("فما ما يتحسّن", "À améliorer"),
         t("بدّل حاجة وحدة هالجمعة: التليفون خارج الفرش، ولا نفس وقت النوم كل ليلة.",
           "Change une seule chose cette semaine : le téléphone hors du lit, ou la même heure de coucher chaque soir.")),
        (10, 15, t("النوم قاعد يخسّرك نقاط", "Ton sommeil te fait perdre des points"),
         t("السهر يقلّل من الحفظ. خطّط المراجعة بكري باش ما تسهرش، وإذا ما تنجمش ترقد حتى كي تحب، احكي مع طبيب.",
           "Les nuits courtes réduisent la mémorisation. Planifie tes révisions plus tôt pour ne pas veiller, et si tu n'arrives pas à dormir même en le voulant, parles-en à un médecin.")),
    ],
)

QUIZ_BUDGET = quiz(
    t("الميزانية متاعك تكمّل الشهر؟", "Ton budget tient-il le mois ?"),
    None,
    [
        t("ما نعرفش بالضبط وين مشات فلوسي الشهر اللي فات.", "Je ne sais pas exactement où est passé mon argent le mois dernier."),
        t("نشري ماكلة جاهزة ولا livraison أكثر من مرتين في الجمعة.", "J'achète à manger tout prêt ou en livraison plus de 2 fois par semaine."),
        t("نكمّل الفلوس قبل آخر الشهر.", "Je n'ai plus d'argent avant la fin du mois."),
        t("نشري حاجات ما كنتش ناوي عليها.", "J'achète des choses que je n'avais pas prévues."),
        t("ما نخبّي حتى شي للطوارئ.", "Je ne mets rien de côté pour les imprévus."),
    ],
    FREQ,
    [
        (0, 4, t("Budget pro 💪", "Budget de pro 💪"), t("كمّل هكا، وجرّب تخبّي 20٪ كل شهر.", "Continue, et essaie de mettre 20 % de côté chaque mois.")),
        (5, 9, t("مش خايب، أما فما ثغرات", "Pas mal, mais il y a des fuites"),
         t("استعمل الحاسبة هوني: تعرف قداش تنجم تصرف في النهار وما تفوتوش.",
           "Utilise le calculateur ci-dessus : tu sauras combien dépenser par jour, et tu ne le dépasses pas.")),
        (10, 15, t("المصروف يطير 💸", "L'argent s'envole 💸"),
         t("ابدا بالحاجة البسيطة: اكتب كل مصروف لمدة جمعة، وحضّر الماكلة من الدار 3 مرات في الجمعة.",
           "Commence simple : note chaque dépense pendant une semaine, et prépare à manger à la maison 3 fois par semaine.")),
    ],
)

QUIZ_FOCUS = quiz(
    t("التركيز متاعك وين وصل؟", "Où en est ta concentration ?"),
    None,
    [
        t("نشوف التليفون وأنا نراجع.", "Je regarde mon téléphone pendant que je révise."),
        t("نأجّل المراجعة للدقيقة الأخيرة.", "Je repousse mes révisions à la dernière minute."),
        t("نقعد قدام الكراس أما ما نخدمش بالحق.", "Je reste devant mon cahier sans vraiment travailler."),
        t("نخدم برشا حوايج في نفس الوقت.", "Je fais plusieurs choses à la fois."),
        t("نوصل لآخر النهار وأنا عيان وما كمّلتش.", "J'arrive en fin de journée épuisé(e) sans avoir fini."),
    ],
    FREQ,
    [
        (0, 4, t("مركّز 🎯", "Concentré(e) 🎯"), t("طريقة خدمتك مليحة. Pomodoro ينجم يعاونك تحافظ عليها.",
                                                    "Ta façon de travailler est bonne. Pomodoro peut t'aider à la garder.")),
        (5, 9, t("التركيز يطيح ساعات", "La concentration flanche parfois"),
         t("جرّب 4 دورات Pomodoro اليوم، والتليفون في بيت أخرى.", "Essaie 4 cycles Pomodoro aujourd'hui, téléphone dans une autre pièce.")),
        (10, 15, t("التشتيت غالبك", "Les distractions gagnent"),
         t("ابدا صغير: دورة وحدة 25 دقيقة على مهمة وحدة. النجاح الصغير يعطيك دفعة للي بعدو.",
           "Commence petit : un seul cycle de 25 minutes sur une seule tâche. Une petite réussite donne de l'élan pour la suite.")),
    ],
)

QUIZ_VOEUX = quiz(
    t("حاضر للرغبات متاعك؟", "Es-tu prêt(e) pour tes vœux ?"),
    None,
    [
        t("نعرف السكور متاعي (ولا السكور المتوقّع).", "Je connais mon score (ou mon score estimé)."),
        t("قارنت السكور متاعي بسكورات آخر الموجّهين.", "J'ai comparé mon score aux scores des derniers orientés."),
        t("نعرف شنوّة يعجبني (عملت اختبار RIASEC).", "Je sais ce qui me plaît (j'ai fait le test RIASEC)."),
        t("عندي اختيارات «حلم» واختيارات «مضمونة».", "J'ai des choix « rêve » et des choix « sûrs »."),
        t("حكيت مع مستشار توجيه ولا طالب في الشعبة.", "J'ai parlé à un conseiller d'orientation ou à un étudiant de la filière."),
    ],
    READY,
    [
        (0, 4, t("مازال الوقت، ابدا توّا", "Il est temps de commencer"),
         t("ابدا باختبار RIASEC، وبعد شوف الاختصاصات اللي تناسب السكور متاعك.",
           "Commence par le test RIASEC, puis regarde les spécialités qui correspondent à ton score.")),
        (5, 7, t("في الطريق الصحيح", "Sur la bonne voie"),
         t("زيد قارن الأرقام واحكي مع حد يعرف الشعبة قبل ما تثبّت.",
           "Compare encore les chiffres et parle à quelqu'un qui connaît la filière avant de valider.")),
        (8, 10, t("حاضر 🎓", "Prêt(e) 🎓"), t("رتّب رغباتك من الأحب للأضمن، وبالتوفيق!",
                                               "Classe tes vœux du plus souhaité au plus sûr, et bonne chance !")),
    ],
)

QUIZ_REVISION = quiz(
    t("كيفاش تراجع؟", "Comment révises-tu ?"),
    None,
    [
        t("نسكّر الكراس ونحاول نفسّر الدرس من راسي.", "Je ferme mon cahier et j'essaie d'expliquer le cours de tête."),
        t("نعاود الدرس بعد نهار، بعد جمعة، وبعد شهر.", "Je revois un cours après un jour, une semaine, puis un mois."),
        t("نحلّ تمارين ومواضيع امتحانات قديمة.", "Je fais des exercices et des sujets d'anciens examens."),
        t("نعمل أسئلة لروحي على كل درس.", "Je me fabrique des questions sur chaque cours."),
        t("نخلط المواد ونبدّل بينهم في نفس النهار.", "J'alterne plusieurs matières dans la même journée."),
    ],
    [(t("أبداً", "Jamais"), 0), (t("ساعات", "Parfois"), 1), (t("ديما", "Souvent"), 2)],
    [
        (0, 3, t("تقرا برشا وتحفظ شوية", "Tu relis beaucoup, tu retiens peu"),
         t("إعادة القراية وحدها ما تكفيش. جرّب: سكّر الكراس، واكتب اللي تتفكّرو.",
           "Relire ne suffit pas. Essaie : ferme ton cahier et écris tout ce dont tu te souviens.")),
        (4, 7, t("بديت تستعمل الطرق الصحيحة", "Tu utilises déjà de bonnes méthodes"),
         t("زيد التكرار المتباعد: رزنامة فيها نهار 1، نهار 7، نهار 30.",
           "Ajoute la répétition espacée : un planning J1, J7, J30.")),
        (8, 10, t("مراجعة على كيف العلم 🧠", "Révision version scientifique 🧠"),
         t("تخدم بأحسن الطرق المعروفة. ما تنساش النوم!", "Tu utilises les méthodes les plus efficaces connues. N'oublie pas le sommeil !")),
    ],
)

QUIZ_BURNOUT = quiz(
    t("علامات التعب في التحضيري", "Les signaux d'épuisement en prépa"),
    t("موش تشخيص: هاذي أسئلة باش تنتبه لروحك.", "Ce n'est pas un diagnostic : ces questions t'aident à te surveiller."),
    [
        t("نفيق عيان حتى بعد الرقاد.", "Je me réveille fatigué(e) même après avoir dormi."),
        t("ولّيت ما نحبّش المواد اللي كنت نحبها.", "Je n'aime plus les matières que j'aimais avant."),
        t("نحس اللي مهما نخدم موش كافي.", "J'ai l'impression que quoi que je fasse, ce n'est jamais assez."),
        t("بطّلت نخرج ونشوف صحابي وعايلتي.", "J'ai arrêté de voir mes amis et ma famille."),
        t("نبكي ولا نتقلّق بلا سبب واضح.", "Je pleure ou je m'énerve sans raison claire."),
        t("نخمّم نبطّل التحضيري.", "Je pense à abandonner la prépa."),
    ],
    FREQ,
    [
        (0, 5, t("الحمل محمول", "La charge est supportable"),
         t("حافظ على نهار راحة في الجمعة وعلى النوم: هوما اللي يخلّيوك تكمّل عامين.",
           "Garde une demi-journée de repos par semaine et ton sommeil : ce sont eux qui te font tenir deux ans.")),
        (6, 11, t("انتبه: التعب يكبر", "Attention : la fatigue s'installe"),
         t("خفّف شوية: نوم، رياضة، وقت مع الناس اللي تحبهم. احكي مع أستاذ تثق فيه على كيفاش تنظّم الخدمة.",
           "Ralentis un peu : sommeil, sport, temps avec tes proches. Parle à un professeur de confiance de l'organisation de ton travail.")),
        (12, 18, t("ما تبقاش وحدك", "Ne reste pas seul(e)"),
         t("العلامات هاذي تستاهل تحكي فيها مع مختص. اطلب المساعدة، هذا موش ضعف. الأرقام اللي تحت مجانية.",
           "Ces signaux méritent d'en parler à un professionnel. Demander de l'aide n'est pas une faiblesse. Les numéros ci-dessous sont gratuits.")),
    ],
)

# ----------------------------------------------------------------------------
# Liens officiels
# ----------------------------------------------------------------------------
L_ORIENTATION = (t("البوابة الرسمية للتوجيه الجامعي", "Portail officiel de l'orientation universitaire"), "https://www.orientation.tn")
L_CONCOURS = (t("المناظرات الوطنية للدخول لمراحل تكوين المهندسين", "Concours nationaux d'entrée aux cycles d'ingénieurs"),
              "https://concours-ingenieurs.rnu.tn")
L_MES = (t("وزارة التعليم العالي والبحث العلمي", "Ministère de l'Enseignement supérieur"), "https://www.mes.tn")

LINKS_TITLE = t("روابط رسمية", "Liens officiels")
TIPS_TITLE = t("حيل سريعة", "Astuces express")

# ----------------------------------------------------------------------------
# Enrichissement des 9 conseils existants (textes et sources gardés)
# ----------------------------------------------------------------------------
ENRICH = {
    1: {  # Budget du mois
        "levels": [LICENCE],
        "blocks": [
            tool("budget"),
            video("M4WzkeOoNZs", "15 Conseils budget pour les étudiants", "fr"),
            testimony(t("أريان، طالبة في العلوم السياسية (UQAM)", "Ariane, étudiante en science politique (UQAM)"),
                      t("جرّبت «تقنية الكرّاس الصغير»: تكتب كل مصروف باش تعرف وين تمشي فلوسها.",
                        "Elle teste la « technique du petit cahier » : noter chaque dépense pour savoir où part son argent."),
                      "https://www.youtube.com/shorts/HyVAfBwaT0k"),
            QUIZ_BUDGET,
            tips(TIPS_TITLE, [
                t("أول ما يوصل المصروف، خبّي 20٪ في بلاصة ما تمسّهاش.", "Dès que l'argent arrive, mets 20 % de côté là où tu n'y touches pas."),
                t("اكتب كل مصروف في التليفون لمدة جمعة: توّلّي تشوف وين تطير الفلوس.", "Note chaque dépense sur ton téléphone pendant une semaine : tu verras où part l'argent."),
                t("قبل كل شراء: «نحتاجها توّا ولا نجم نستنى 3 أيام؟»", "Avant chaque achat : « j'en ai besoin maintenant, ou ça peut attendre 3 jours ? »"),
            ]),
        ],
    },
    2: {  # 10 dinars
        "levels": [LICENCE],
        "blocks": [
            video("A1A3W5bfzJ0", "Etudiant précaire : faire ses courses pour moins de 10 euros par semaine", "fr",
                  note=t("في فرنسا، أما الحيل (قائمة، ماكلة بسيطة، منتوجات أساسية) تنفع في تونس زادة.",
                         "Tourné en France, mais les astuces (liste, plats simples, produits de base) marchent aussi en Tunisie.")),
            tips(TIPS_TITLE, [
                t("مقرونة، كسكسي، عدس، لوبيا، بيض: ماكلة رخيصة وتشبّع.", "Pâtes, couscous, lentilles, haricots, œufs : pas cher et nourrissant."),
                t("اطيب برشا مرة وحدة وقسّم على 3 أيام.", "Cuisine en grande quantité une fois et partage sur 3 jours."),
                t("شري من السوق في آخر النهار: الأسوام تهبط.", "Fais le marché en fin de journée : les prix baissent."),
                t("المطعم الجامعي أرخص من أي sandwich.", "Le restaurant universitaire coûte moins cher que n'importe quel sandwich."),
            ]),
            tool("budget"),
        ],
    },
    3: {  # Carte étudiant
        "levels": [LICENCE],
        "blocks": [
            tips(TIPS_TITLE, [
                t("خبّي تصويرة البطاقة في التليفون، تنفعك كي تنساها.", "Garde une photo de ta carte sur ton téléphone, utile si tu l'oublies."),
                t("قبل ما تخلّص في مكتبة، قاعة رياضة ولا سينما: اسأل «فما تعريفة طلبة؟»", "Avant de payer en librairie, salle de sport ou cinéma : demande « il y a un tarif étudiant ? »"),
                t("اشتراك النقل يتشرى على الخط من غير طابور.", "L'abonnement de transport s'achète en ligne, sans faire la queue."),
            ]),
            action(t("شوف المواقع والأدلة الرسمية", "Voir les sites et guides officiels"), "resources"),
        ],
    },
    4: {  # Pomodoro
        "levels": ALL,
        "blocks": [
            tool("pomodoro"),
            video("Ckf7lmx5_Ic", "La méthode Pomodoro", "fr"),
            video("RlidoiSrpB0", "Revision techniques: The Pomodoro technique", "en"),
            QUIZ_FOCUS,
            tips(TIPS_TITLE, [
                t("قبل ما تبدا، اكتب المهمة بالضبط: «تمرين 3 و4 متاع الدالات» موش «نراجع».",
                  "Avant de commencer, écris la tâche précise : « exercices 3 et 4 sur les fonctions », pas « réviser »."),
                t("التليفون في بيت أخرى ولا في وضع الطيران.", "Téléphone dans une autre pièce ou en mode avion."),
                t("في الراحة: قوم، تمشّى، اشرب ماء. موش سكرول.", "Pendant la pause : lève-toi, marche, bois de l'eau. Pas de scroll."),
            ]),
        ],
    },
    5: {  # Stress avant le concours
        "levels": [BAC, PREPA],
        "blocks": [
            tool("breathing"),
            video("0eMnSuLPwv0", "Cohérence cardiaque guidée (5 minutes)", "fr", by="Yohann Benhaddouche, psychologue"),
            video("MepDpceB-28", "Tuto de cohérence cardiaque, 5 minutes de respiration pour 4 heures de sérénité.", "fr"),
            QUIZ_STRESS,
            tips(TIPS_TITLE, [
                t("نهار الامتحان: فطور خفيف، ووصل بكري بـ20 دقيقة.", "Le jour J : petit-déjeuner léger, et arrive 20 minutes en avance."),
                t("قبل ما تبدا الامتحان: 3 أنفاس بطاء، وبعد اقرا الأسئلة الكل.", "Avant de commencer : 3 respirations lentes, puis lis tout le sujet."),
                t("تعطّلت في سؤال؟ عدّيه وارجعلو في الآخر.", "Bloqué(e) sur une question ? Passe et reviens-y à la fin."),
            ]),
        ],
        "help": True,
    },
    6: {  # Classe tes vœux
        "levels": [BAC],
        "blocks": [
            video("Aqzd6V1j2JE", "دليل التوجيه الجامعي في تونس 2024", "ar",
                  note=t("شرح بالتونسي للدليل الجامعي ولدورات التوجيه.", "Explication en tunisien du guide universitaire et des tours d'orientation.")),
            video("1iz-NPv69jY", "كيفية إختيار تخصص جامعي باكالوريا 2022 - تونس", "ar"),
            QUIZ_VOEUX,
            action(t("شوف الاختصاصات اللي تناسب السكور متاعك", "Voir les spécialités pour mon score"), "specialties"),
            links(LINKS_TITLE, [L_ORIENTATION]),
        ],
    },
    7: {  # Ne décide pas sous la pression
        "levels": [BAC],
        "sections": [
            sec(1, t("الأهل يحبو مصلحتك، أما القرار متاعك", "Ta famille veut ton bien, mais la décision est à toi"),
                t("اسمع النصائح، أما اسأل روحك: «نحب نقرا هالمواد 3 ولا 5 سنين؟». الشعبة اللي تعجبك تخدم فيها خير.",
                  "Écoute les conseils, mais demande-toi : « ai-je envie d'étudier ces matières pendant 3 ou 5 ans ? ». On réussit mieux dans une filière qui nous plaît.")),
            sec(2, t("قبل ما تثبّت: ثلاثة أسئلة", "Avant de valider : trois questions"),
                t("1. شنوّة المواد في السنة الأولى؟ 2. شنوّة الخدمة بعد الشهادة؟ 3. وين بالضبط (مدينة، سكن، مصاريف)؟",
                  "1. Quelles matières en première année ? 2. Quels métiers après le diplôme ? 3. Où exactement (ville, logement, coûts) ?")),
        ],
        "blocks": [
            video("kV8G6UeDcvw", "الطريقة الصح لاختيار التخصص الجامعي (بدون ما تتأثر بكلام الناس)", "ar"),
            action(t("اعمل اختبار RIASEC باش تعرف شنوّة يعجبك", "Fais le test RIASEC pour savoir ce qui te plaît"), "riasec"),
            action(t("اسأل المساعد على اختصاص", "Pose une question à l'assistant sur une spécialité"), "chat"),
        ],
    },
    8: {  # Dossier concours licence -> ingénieur
        "levels": [LICENCE],
        "sections": [
            sec(1, t("شكون ينجم يترشّح؟", "Qui peut candidater ?"),
                t("المناظرات الخاصة للدخول لمرحلة المهندسين مفتوحة لبعض الإجازات حسب الاختصاص. الشروط والأماكن تتنشر كل عام في بلاغ المؤسسة.",
                  "Les concours spécifiques d'accès au cycle ingénieur sont ouverts à certaines licences selon la spécialité. Conditions et places sont publiées chaque année dans le communiqué de l'école.")),
            sec(2, t("كيفاش يتحسب الملف؟", "Comment le dossier est-il évalué ?"),
                t("عادة على النتائج متاعك في الإجازة (المعدلات والترتيب)، وساعات بامتحان ولا مقابلة. كل ما تكون النتائج مستقرة، كل ما يكون الملف أقوى.",
                  "En général sur tes résultats de licence (moyennes et rang), parfois avec un examen ou un entretien. Des résultats réguliers rendent le dossier plus solide.")),
        ],
        "blocks": [
            tips(t("قائمة الملف", "Checklist du dossier"), [
                t("كشوفات النقاط متاع السنوات الكل", "Relevés de notes de toutes les années"),
                t("نسخة من الشهادة ولا شهادة نجاح", "Copie du diplôme ou attestation de réussite"),
                t("CV بصفحة وحدة", "CV d'une page"),
                t("نسخة بطاقة التعريف", "Copie de la CIN"),
                t("رسالة دوافع إذا طلبوها", "Lettre de motivation si elle est demandée"),
            ]),
            links(LINKS_TITLE, [L_MES]),
        ],
    },
    9: {  # Sommeil
        "levels": ALL,
        "sections": [
            sec(1, t("علاش النوم يعاون الحفظ؟", "Pourquoi le sommeil aide à retenir ?"),
                t("في الليل، المخ يعاود يلعب اللي تعلّمتو في النهار ويخزنو في الذاكرة الطويلة. السهر قبل الامتحان يخلّيك تنسى أكثر.",
                  "La nuit, le cerveau rejoue ce que tu as appris dans la journée et le range dans la mémoire à long terme. Une nuit blanche avant l'examen te fait oublier davantage.")),
            sec(2, t("روتين بسيط", "Une routine simple"),
                t("نفس وقت النوم كل ليلة، التليفون بعيد على الفرش، والضو مطفي. 7 لـ9 سوايع.",
                  "La même heure de coucher chaque soir, le téléphone loin du lit, la lumière éteinte. 7 à 9 heures.")),
        ],
        "blocks": [
            video("rxEtYrVzb1M", "Elargir la porte d’entrée de notre mémoire", "fr", by="Stéphanie Mazza · TEDxClermont"),
            video("5MuIMqhT8DM", "Sleep Is Your Superpower | Matt Walker | TED", "en",
                  note=t("فيه ترجمة بالعربي وبالفرنسي في YouTube.", "Sous-titres français et arabe disponibles sur YouTube.")),
            QUIZ_SLEEP,
        ],
    },
}

# ----------------------------------------------------------------------------
# Nouveaux conseils (7)
# ----------------------------------------------------------------------------
NEW_ARTICLES = [
    {
        "id": 10, "emoji": "🧠", "categoryId": 8, "readingMinutes": 6, "levels": [BAC, PREPA],
        "title": t("راجع بالعقل: التذكّر النشيط والتكرار المتباعد", "Réviser malin : rappel actif et répétition espacée"),
        "intro": t("إعادة القراية تعطيك إحساس اللي فهمت، أما ما تخلّيكش تتفكّر. الطرق اللي تخدم بالحق: تسأل روحك، وتعاود في أوقات متباعدة.",
                   "Relire donne l'impression d'avoir compris, mais ne fait pas retenir. Ce qui marche vraiment : se tester, et revoir à intervalles espacés."),
        "sections": [
            sec(1, t("التذكّر النشيط", "Le rappel actif"),
                t("سكّر الكراس واكتب كل اللي تتفكّرو، ولا جاوب على أسئلة. المجهود اللي تعملو باش تتفكّر هو اللي يثبّت المعلومة.",
                  "Ferme ton cahier et écris tout ce dont tu te souviens, ou réponds à des questions. C'est l'effort pour se souvenir qui fixe l'information.")),
            sec(2, t("التكرار المتباعد", "La répétition espacée"),
                t("عاود الدرس نهار بعد، جمعة بعد، وشهر بعد. كل مرة تقرب تنسى وتتفكّر، الذاكرة تولّي أقوى.",
                  "Revois un cours le lendemain, une semaine après, puis un mois après. Chaque fois que tu te rappelles juste avant d'oublier, la mémoire se renforce.")),
        ],
        "sources": [
            src(t("Stanislas Dehaene، Collège de France، الدرس 3: المشاركة النشيطة وتصحيح الأخطاء",
                  "Stanislas Dehaene, Collège de France, cours 3 : l'engagement actif et la correction des erreurs"),
                "https://www.college-de-france.fr/media/stanislas-dehaene/UPL8196986955284719122_Cours_3_Fondements_cognitifs_des_apprentissages_scolaires.pdf"),
            src(t("Stanislas Dehaene، الدرس 4: تثبيت التعلّم والنوم («وزّع التعلّم: كل يوم!»)",
                  "Stanislas Dehaene, cours 4 : consolidation des apprentissages et sommeil (« distribuer l'apprentissage : tous les jours ! »)"),
                "https://www.college-de-france.fr/media/stanislas-dehaene/UPL7143779355244762204_Cours_4_Fondements_cognitifs_des_apprentissages_scolaires.pdf"),
        ],
        "blocks": [
            video("MO-ne1TdqPc", "La mémoire #4 - Retenir à long terme avec la répétition espacée (Anki)", "fr"),
            video("IBuCKV6Dfcs", "Méthode de révision : la répétition espacée", "fr"),
            QUIZ_REVISION,
            tips(TIPS_TITLE, [
                t("في آخر كل درس، اكتب 3 أسئلة على ورقة. هاذي المراجعة متاعك الجاية.", "À la fin de chaque cours, écris 3 questions sur une fiche : c'est ta prochaine révision."),
                t("حلّ مواضيع امتحانات قديمة في الوقت الحقيقي.", "Fais des sujets d'anciens examens en temps réel."),
                t("فسّر الدرس لصاحبك: إذا ما تنجمش تفسّر، مازلت ما فهمتش.", "Explique le cours à un ami : si tu n'y arrives pas, tu n'as pas encore compris."),
            ]),
            tool("pomodoro"),
        ],
    },
    {
        "id": 11, "emoji": "🏗️", "categoryId": 6, "readingMinutes": 6, "levels": [PREPA],
        "title": t("تعيش التحضيري: الإيقاع، الـkhôlles والتعاون", "Tenir en prépa : rythme, khôlles et entraide"),
        "intro": t("عامين من الخدمة الكبيرة. اللي ينجحو موش ديما اللي يخدمو أكثر، أما اللي ينظّمو وقتهم ويحافظو على صحتهم.",
                   "Deux ans de travail intense. Ceux qui réussissent ne sont pas toujours ceux qui travaillent le plus, mais ceux qui s'organisent et préservent leur santé."),
        "sections": [
            sec(1, t("الدرس قبل التمارين", "Le cours avant les exercices"),
                t("تعلّم الدرس (التعريفات، النظريات، البراهين) قبل ما تحل التمارين. التمارين تولّي أسهل برشا.",
                  "Apprends le cours (définitions, théorèmes, démonstrations) avant de te lancer dans les exercices : ils deviennent bien plus faciles.")),
            sec(2, t("الـkhôlle موش امتحان، هي تمرين", "La khôlle n'est pas un examen, c'est un entraînement"),
                t("الغلطة في الـkhôlle تعلّمك. اكتب الملاحظات متاع الأستاذ وعاود التمرين وحدك بعدها.",
                  "Une erreur en khôlle t'apprend quelque chose. Note les remarques de l'examinateur et refais l'exercice seul(e) ensuite.")),
            sec(3, t("التعاون يربّح", "L'entraide fait gagner"),
                t("مجموعة صغيرة تخدم مع بعضها تفهم أكثر. فسّر لصحابك وخليهم يفسّرولك.",
                  "Un petit groupe qui travaille ensemble comprend mieux. Explique aux autres et laisse-les t'expliquer.")),
        ],
        "sources": [],
        "blocks": [
            video("KAJs5Wuln5s", "Tous nos conseils pour réussir sa prépa scientifique", "fr",
                  note=t("نصائح أستاذ رياضيات في التحضيري.", "Les conseils d'un professeur de mathématiques en prépa.")),
            video("VV2RDlds008", "أحسن Prepa في تونس؟ ⚡ IPEIM & FSM 🥊 IPEIT 🥊IPEIEM", "ar",
                  note=t("مقارنة بين المعاهد التحضيرية في تونس.", "Comparaison des instituts préparatoires tunisiens.")),
            testimony(t("ليو، طالب في PCSI (Thotis)", "Léo, élève en PCSI (Thotis)"),
                      t("يحكي على التحضيري PCSI: المواد، البرنامج، والآفاق بعدها، وعلى التجربة متاعو.",
                        "Il présente la prépa PCSI : matières, programme, débouchés, et raconte son expérience."),
                      "https://www.youtube.com/watch?v=RIqFQaxRJXk"),
            tips(TIPS_TITLE, [
                t("نصف نهار راحة في الجمعة: موش وقت ضايع، هو اللي يخلّيك تكمّل.", "Une demi-journée de repos par semaine : ce n'est pas du temps perdu, c'est ce qui te fait tenir."),
                t("حضّر كرّاس فيه الغلطات متاعك وعاودو قبل كل DS.", "Tiens un carnet de tes erreurs et relis-le avant chaque DS."),
                t("ما تقارنش روحك ديما بالأول في القسم: قارن روحك بروحك.", "Ne te compare pas sans cesse au premier de la classe : compare-toi à toi-même."),
            ]),
            links(LINKS_TITLE, [L_CONCOURS]),
        ],
    },
    {
        "id": 12, "emoji": "🔋", "categoryId": 7, "readingMinutes": 5, "levels": [PREPA],
        "title": t("التعب في التحضيري: كيفاش تفهم العلامات", "Épuisement en prépa : repérer les signaux"),
        "intro": t("التعب الكبير ما يجيش في نهار. يبدا بالنوم اللي ما يرتّحش، وبالمواد اللي ما عادش تعجبك. كي تفهمو بكري، تنجم توقفو.",
                   "L'épuisement n'arrive pas d'un coup. Il commence par un sommeil qui ne repose plus, des matières qu'on n'aime plus. Repéré tôt, on peut l'arrêter."),
        "sections": [
            sec(1, t("وقتاش تشعل الضو الأحمر؟", "Quand s'alarmer ?"),
                t("إذا العلامات تقعد أكثر من جمعتين، ولا تمنعك تنعس، تاكل ولا تشوف الناس.",
                  "Quand les signaux durent plus de deux semaines, ou t'empêchent de dormir, de manger ou de voir du monde.")),
            sec(2, t("شنوّة تعمل؟", "Que faire ?"),
                t("احكي مع حد: عايلتك، صاحبك، أستاذ، طبيب. وخفّف شوية: الصحة متاعك أهم من أي ترتيب.",
                  "Parles-en : famille, ami, professeur, médecin. Et ralentis : ta santé compte plus que n'importe quel classement.")),
        ],
        "sources": [],
        "blocks": [
            QUIZ_BURNOUT,
            testimony(t("طالب في PCSI يحكي على شهر ماي", "Un élève de PCSI raconte son mois de mai"),
                      t("يعمل حصيلة الشهر ويقول اللي يحس روحو قريب من الـburn-out مع الجمعات اللي جاية.",
                        "Il fait le bilan du mois et dit se sentir proche du burn-out avec les semaines à venir."),
                      "https://www.youtube.com/watch?v=5fX88ZwXZKA"),
            tool("breathing"),
        ],
        "help": True,
    },
    {
        "id": 13, "emoji": "💼", "categoryId": 4, "readingMinutes": 6, "levels": [LICENCE],
        "title": t("لقى stage واعمل CV حتى من غير تجربة", "Trouver un stage et faire son CV, même sans expérience"),
        "intro": t("«يطلبو تجربة باش تلقى أول خدمة»... أما الـCV متاع طالب يتبنى بالمشاريع، النوادي، والمهارات. وفي المؤسسة متاعك فما شكون يعاونك.",
                   "« On demande de l'expérience pour trouver un premier emploi »… Mais un CV d'étudiant se construit avec des projets, des clubs et des compétences. Et ton établissement a un service pour t'aider."),
        "sections": [
            sec(1, t("شنوّة تحط في CV متاع طالب؟", "Que mettre dans un CV d'étudiant ?"),
                t("المشاريع متاع القراية، النوادي والجمعيات، الخدمات الصغيرة، اللغات والبرامج اللي تعرفهم. صفحة وحدة، واضحة.",
                  "Les projets d'études, les clubs et associations, les petits boulots, les langues et logiciels maîtrisés. Une seule page, claire.")),
            sec(2, t("مركز 4C في مؤسستك", "Le centre 4C de ton établissement"),
                t("الجامعات التونسية فيها «مراكز المهن وإشهاد الكفاءات» (4C): ورشات CV، تحضير مقابلات، أيام المهن وstages. اسأل عليه في الإدارة.",
                  "Les universités tunisiennes ont des « Centres de carrière et de certification des compétences » (4C) : ateliers CV, préparation aux entretiens, journées carrières et stages. Renseigne-toi à l'administration.")),
        ],
        "sources": [src(t("مقال L'Economiste Maghrébin على مراكز 4C", "L'Economiste Maghrébin : les centres 4C et l'employabilité des étudiants"),
                        "https://www.leconomistemaghrebin.com/2018/11/26/universite-la-plateforme-www-4c-tn-est-desormais-operationnelle/")],
        "blocks": [
            video("9QJh3AYhZ7Q", "CV étudiant pour STAGE // CV sans expériences", "fr"),
            video("77tHeiPtDkY", "Comment Ecrire son CV quand on a pas d'expérience? Top conseils-كيف اكتب السيرة الذاتية حديثي التخرج", "fr"),
            tips(TIPS_TITLE, [
                t("ابعث كل ترشح بإيمايل قصير وموجّه للشركة، موش نفس الرسالة للكل.", "Envoie chaque candidature avec un e-mail court adapté à l'entreprise, pas le même message à tous."),
                t("اعمل حساب LinkedIn بتصويرة واضحة واكتب شنوّة تقرا.", "Crée un profil LinkedIn avec une photo nette et ce que tu étudies."),
                t("اسأل الأساتذة والطلبة اللي قبلك وين عملو الـstage متاعهم.", "Demande aux enseignants et aux anciens étudiants où ils ont fait leur stage."),
            ]),
            action(t("اسأل المساعد", "Poser une question à l'assistant"), "chat"),
        ],
    },
    {
        "id": 14, "emoji": "🎓", "categoryId": 4, "readingMinutes": 5, "levels": [LICENCE],
        "title": t("فهم نظام «إمد» (LMD): السداسيات والأرصدة", "Comprendre le système LMD : semestres et crédits"),
        "intro": t("إجازة، ماجستير، دكتوراه. الإجازة فيها 6 سداسيات، وكل سداسي فيه وحدات تعليمية بأرصدة. كي تفهم النظام، تعرف كيفاش تنجح.",
                   "Licence, Master, Doctorat. La licence compte 6 semestres, chacun composé d'unités d'enseignement qui valent des crédits. Comprendre le système, c'est savoir comment valider."),
        "sections": [
            sec(1, t("الأرصدة", "Les crédits"),
                t("كل سداسي يساوي 30 رصيد، والإجازة كاملة 180. الوحدة اللي تنجح فيها تعطيك الأرصدة متاعها.",
                  "Chaque semestre vaut 30 crédits, la licence complète 180. Une unité validée te rapporte ses crédits.")),
            sec(2, t("ثبّت في القانون الداخلي متاع مؤسستك", "Vérifie le règlement de ton établissement"),
                t("قواعد التعويض بين المواد، الدورة الثانية والارتقاء تتبدّل من مؤسسة لمؤسسة: اطلب نظام الامتحانات من الإدارة.",
                  "Les règles de compensation entre matières, de session de rattrapage et de passage changent selon les établissements : demande le règlement des examens à l'administration.")),
        ],
        "sources": [],
        "blocks": [
            video("pCGfR0w4Xh4", "Explication Système L.M.D", "fr", note=t("الشرح عام، موش خاص بتونس.", "Explication générale, pas propre à la Tunisie.")),
            video("kPJPAQJVZ1w", "Le Système LMD : النظام البيداغوجي الجامعي", "ar"),
            tips(TIPS_TITLE, [
                t("في أول السداسي، اعرف ضارب كل مادة.", "Dès le début du semestre, repère le coefficient de chaque matière."),
                t("المراقبة المستمرة تحسب: ما تفلّتش التمارين والـDS.", "Le contrôle continu compte : ne rate pas les TD et les DS."),
                t("خبّي كشوفات النقاط الكل: تلزمك للماجستير وللمناظرات.", "Garde tous tes relevés de notes : ils servent pour le master et les concours."),
            ]),
            links(LINKS_TITLE, [L_MES]),
        ],
    },
    {
        "id": 15, "emoji": "💚", "categoryId": 7, "readingMinutes": 5, "levels": ALL,
        "title": t("اعتني بالصحة النفسية متاعك", "Prendre soin de sa santé mentale"),
        "intro": t("الضغط، الوحدة، الخوف من المستقبل: برشا طلبة يحسّو بيها. الحكي عليها موش ضعف، وفي تونس فما أرقام مجانية فيها مختصين يسمعوك.",
                   "Pression, solitude, peur de l'avenir : beaucoup d'étudiants les ressentent. En parler n'est pas une faiblesse, et en Tunisie des numéros gratuits te mettent en contact avec des professionnels."),
        "sections": [
            sec(1, t("الأساسيات اللي تحميك", "Les bases qui protègent"),
                t("النوم، الحركة، الماكلة المنظمة، والوقت مع الناس اللي تحبهم. هاذوما موش رفاهية، هوما اللي يخلّيوك تخدم.",
                  "Le sommeil, le mouvement, des repas réguliers et du temps avec tes proches. Ce n'est pas un luxe : c'est ce qui te permet de travailler.")),
            sec(2, t("وقتاش تطلب المساعدة؟", "Quand demander de l'aide ?"),
                t("إذا الحزن ولا القلق يقعد أكثر من جمعتين، ولا يمنعك من القراية، النوم ولا الماكلة، احكي مع مختص.",
                  "Si la tristesse ou l'anxiété durent plus de deux semaines, ou t'empêchent d'étudier, de dormir ou de manger, parles-en à un professionnel.")),
        ],
        "sources": [
            src(t("La Presse: إطلاق الاستشارات النفسية المجانية (80105050)", "La Presse : lancement des consultations psychologiques gratuites (80105050)"),
                "https://www.lapresse.tn/2025/02/27/lancement-des-consultations-psychiatriques-gratuites-plusieurs-appels-des-le-premier-jour/"),
            src(t("Tuniscope: رقم أخضر للتلامذة 80106080", "Tuniscope : numéro vert de soutien psychologique pour les élèves (80106080)"),
                "https://www.tuniscope.com/article/443302/actualites/tunisie/eleves-en-tunisie-040209"),
        ],
        "blocks": [
            QUIZ_STRESS,
            tool("breathing"),
            testimony(t("طالب يحكي على burn-out عاشو", "Un étudiant raconte un burn-out vécu"),
                      t("يحكي على فترة صعيبة عاشها مؤخراً ويعطي نصائح باش غيرو ما يوصلش لهوني.",
                        "Il raconte une période difficile vécue récemment et donne ses conseils pour éviter d'en arriver là."),
                      "https://www.youtube.com/watch?v=08r3YILDC58"),
        ],
        "help": True,
    },
    {
        "id": 16, "emoji": "🔍", "categoryId": 5, "readingMinutes": 5, "levels": [BAC],
        "title": t("اعرف روحك قبل ما تختار", "Se connaître avant de choisir"),
        "intro": t("قبل ما تختار شعبة، اعرف شنوّة يعجبك تعمل: تخدم بيديك، تحل مشاكل، تبدع، تعاون الناس، تقود، ولا تنظّم؟ هذا اللي يقيسو اختبار RIASEC.",
                   "Avant de choisir une filière, découvre ce que tu aimes faire : travailler de tes mains, résoudre des problèmes, créer, aider, diriger ou organiser ? C'est ce que mesure le test RIASEC."),
        "sections": [
            sec(1, t("الميولات قبل الموضة", "Les goûts avant la mode"),
                t("الشعبة «المطلوبة» ما تنفعكش إذا ما تعجبكش موادها. الاختبار يعطيك فكرة، والأرقام تقلك وين تنجم توصل.",
                  "Une filière « à la mode » ne t'aidera pas si ses matières ne te plaisent pas. Le test te donne une piste, les chiffres te disent où tu peux aller.")),
            sec(2, t("جرّب قبل ما تقرّر", "Teste avant de décider")
                , t("تفرّج فيديوات على المهن، احكي مع طلبة في الشعبة، وزور المؤسسة في الأبواب المفتوحة كي يكون ممكن.",
                    "Regarde des vidéos sur les métiers, parle à des étudiants de la filière, et visite l'établissement lors des portes ouvertes quand c'est possible.")),
        ],
        "sources": [],
        "blocks": [
            action(t("اعمل اختبار RIASEC (18 جملة)", "Faire le test RIASEC (18 affirmations)"), "riasec"),
            video("kV8G6UeDcvw", "الطريقة الصح لاختيار التخصص الجامعي (بدون ما تتأثر بكلام الناس)", "ar"),
            QUIZ_VOEUX,
            action(t("شوف الاختصاصات وحظوظك", "Voir les spécialités et mes chances"), "specialties"),
            links(LINKS_TITLE, [L_ORIENTATION]),
        ],
    },
]

NEW_CATEGORIES = [
    {"id": 8, "name": t("منهجية القراية", "Méthode de travail")},
]


def enrich(categories, articles):
    """Ajoute niveaux, blocs et sections, puis les nouveaux conseils."""
    out = []
    for a in articles:
        a = dict(a)
        extra = ENRICH.get(a["id"], {})
        a["levels"] = extra.get("levels", ALL)
        if not a.get("sections") and extra.get("sections"):
            a["sections"] = extra["sections"]
        blocks = list(extra.get("blocks", []))
        if extra.get("help"):
            blocks.append(help_block(a["levels"]))
        a["blocks"] = blocks
        out.append(a)
    for a in NEW_ARTICLES:
        a = dict(a)
        blocks = list(a["blocks"])
        if a.pop("help", False):
            blocks.append(help_block(a["levels"]))
        a["blocks"] = blocks
        out.append(a)
    # Temps de lecture : au moins 1 minute par bloc riche, pour refléter le contenu.
    for a in out:
        a["readingMinutes"] = max(a["readingMinutes"], 2 + len(a["blocks"]))
    return categories + NEW_CATEGORIES, out
