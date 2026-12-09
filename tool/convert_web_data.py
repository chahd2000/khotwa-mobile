#!/usr/bin/env python3
"""Convertit backend/db.json du site web Khotwa en fichiers JSON pour l'app mobile.

Usage :  python3 tool/convert_web_data.py <chemin/vers/khotwa-web1/backend/db.json>

Les fichiers produits (assets/data/*.json) suivent les classes du diagramme UML
(Specialty, Institution, BacCriterion, PrepaCriterion, NewsItem, Article, ...).
Aucune donnee officielle n'est inventee : tout vient de db.json. Les valeurs
restent des EXEMPLES a verifier (champ "isExample": true).
"""
import json
import re
import sys
from pathlib import Path

PLACEHOLDER_URL = "https://lien-officiel-a-ajouter"
OUT = Path(__file__).resolve().parent.parent / "assets" / "data"

# Correspondance entre les identifiants du site et l'enumeration UML BacSection
SECTION_ENUM = {
    "mathematiques": "MATHS",
    "sciences-experimentales": "SCIENCES",
    "sciences-techniques": "TECH",
    "sciences-informatique": "INFO",
    "economie-gestion": "ECO",
    "lettres": "LETTRES",
    "sport": "SPORT",
}

# Libelles des matieres (repris de frontend/js/fg.js)
SUBJECT_LABELS = {
    "MG": "المعدل العام", "AR": "عربية", "PH": "فلسفة", "HG": "تاريخ وجغرافيا",
    "F": "فرنسية", "Ang": "إنجليزية", "M": "رياضيات", "SP": "علوم فيزيائية",
    "SVT": "علوم الحياة والأرض", "Ec": "اقتصاد", "Ge": "تصرف", "TE": "تكنولوجيا",
    "ALGO": "خوارزميات", "STI": "STI", "SB": "علوم بيولوجية",
    "SPS": "الاختصاص الرياضي", "EP": "تربية بدنية",
}

NEWS_CATEGORIES = {
    "etranger": "القراية في الخارج",
    "ingenieur": "من الإجازة للهندسة",
    "securite": "مناظرات الأمن",
}

# ---------------------------------------------------------------------------
# Traductions FR / EN des libellés courts. Les textes longs (articles,
# actualités, listes de pièces, questions) restent en arabe tunisien tant que
# les sources officielles ne sont pas fournies ; l'app les affiche alors en
# arabe quelle que soit la langue choisie.
# ---------------------------------------------------------------------------
TRANSLATIONS = {
    # Sections du Bac
    "الآداب": ("Lettres", "Arts / Humanities"),
    "الرياضيات": ("Mathématiques", "Mathematics"),
    "العلوم التجريبية": ("Sciences expérimentales", "Experimental sciences"),
    "اقتصاد وتصرف": ("Économie et gestion", "Economics and management"),
    "العلوم التقنية": ("Sciences techniques", "Technical sciences"),
    "علوم الإعلامية": ("Sciences de l'informatique", "Computer science"),
    "الرياضة": ("Sport", "Sports"),
    # Matières
    "المعدل العام": ("Moyenne générale", "Overall average"),
    "عربية": ("Arabe", "Arabic"), "فلسفة": ("Philosophie", "Philosophy"),
    "تاريخ وجغرافيا": ("Histoire-géographie", "History and geography"),
    "فرنسية": ("Français", "French"), "إنجليزية": ("Anglais", "English"),
    "رياضيات": ("Mathématiques", "Mathematics"), "علوم فيزيائية": ("Sciences physiques", "Physics"),
    "علوم الحياة والأرض": ("SVT", "Life and earth sciences"), "اقتصاد": ("Économie", "Economics"),
    "تصرف": ("Gestion", "Management"), "تكنولوجيا": ("Technologie", "Technology"),
    "خوارزميات": ("Algorithmique", "Algorithms"), "علوم بيولوجية": ("Sciences biologiques", "Biological sciences"),
    "الاختصاص الرياضي": ("Spécialité sportive", "Sports specialty"), "تربية بدنية": ("Éducation physique", "Physical education"),
    # Gouvernorats
    "تونس": ("Tunis", "Tunis"), "أريانة": ("Ariana", "Ariana"), "بن عروس": ("Ben Arous", "Ben Arous"),
    "منوبة": ("Manouba", "Manouba"), "نابل": ("Nabeul", "Nabeul"), "زغوان": ("Zaghouan", "Zaghouan"),
    "بنزرت": ("Bizerte", "Bizerte"), "باجة": ("Béja", "Beja"), "جندوبة": ("Jendouba", "Jendouba"),
    "الكاف": ("Le Kef", "Kef"), "سليانة": ("Siliana", "Siliana"), "سوسة": ("Sousse", "Sousse"),
    "المنستير": ("Monastir", "Monastir"), "المهدية": ("Mahdia", "Mahdia"), "صفاقس": ("Sfax", "Sfax"),
    "القيروان": ("Kairouan", "Kairouan"), "القصرين": ("Kasserine", "Kasserine"),
    "سيدي بوزيد": ("Sidi Bouzid", "Sidi Bouzid"), "قابس": ("Gabès", "Gabes"), "مدنين": ("Médenine", "Medenine"),
    "تطاوين": ("Tataouine", "Tataouine"), "قبلي": ("Kébili", "Kebili"), "توزر": ("Tozeur", "Tozeur"),
    "قفصة": ("Gafsa", "Gafsa"),
    # Catégories des actualités
    "القراية في الخارج": ("Études à l'étranger", "Study abroad"),
    "من الإجازة للهندسة": ("De la licence à l'ingénierie", "From bachelor to engineering"),
    "مناظرات الأمن": ("Concours de la sécurité", "Security forces exams"),
    # Catégories des conseils
    "Bons Plans": ("Bons plans", "Good deals"), "Budget": ("Budget", "Budget"), "Survie": ("Survie", "Survival"),
    "الإجازة": ("Licence", "Bachelor"), "الباك": ("Bac", "Baccalaureate"),
    "التحضيرية": ("Prépa", "Prep school"), "الراحة": ("Bien-être", "Well-being"),
    # Dossiers de documents
    "تبديل بطاقة التعريف من تلميذ إلى طالب": ("CIN : passer d'élève à étudiant", "ID card: from pupil to student"),
    "كيفاش تعمل Passeport وإنت طالب؟": ("Faire son passeport quand on est étudiant", "Getting a passport as a student"),
    "Carte Technologique Internationale (CTI)": ("Carte technologique internationale (CTI)", "International tech card (CTI)"),
    "أول عام Fac؟ أوراق المنحة الجامعية": ("Première année ? Le dossier de la bourse", "First year? University grant papers"),
    "المبيت الجامعي (OOUS)": ("Foyer universitaire (OOUS)", "University housing (OOUS)"),
    "الدفتر الأبيض (Carnet blanc)": ("Carnet blanc", "Carnet blanc (health booklet)"),
    # Domaines
    "الإعلامية والرقمنة": ("Informatique et numérique", "Computing and digital"),
    "الهندسة (مدنية، ميكانيكية، كهربائية)": ("Ingénierie (civile, mécanique, électrique)", "Engineering (civil, mechanical, electrical)"),
    "الطب والصحة": ("Médecine et santé", "Medicine and health"),
    "العلوم الأساسية": ("Sciences fondamentales", "Fundamental sciences"),
    "التصرف والاقتصاد": ("Gestion et économie", "Business and economics"),
    "الحقوق والعلوم السياسية": ("Droit et sciences politiques", "Law and political science"),
    "الآداب واللغات والاتصال": ("Lettres, langues et communication", "Humanities, languages and communication"),
    "العمارة والفنون والتصميم": ("Architecture, arts et design", "Architecture, arts and design"),
    "التربية والعلوم الاجتماعية": ("Éducation et sciences sociales", "Education and social sciences"),
    "هندسة الإعلامية والبيانات": ("Génie informatique et données", "Computer and data engineering"),
    "الهندسة المدنية": ("Génie civil", "Civil engineering"),
    "الهندسة الكهربائية والاتصالات": ("Génie électrique et télécoms", "Electrical and telecom engineering"),
    "الهندسة الميكانيكية": ("Génie mécanique", "Mechanical engineering"),
    "الهندسة الصناعية": ("Génie industriel", "Industrial engineering"),
    "الهندسة الكيميائية والبيولوجية": ("Génie chimique et biologique", "Chemical and biological engineering"),
    # Types MBTI
    "الإستراتيجي": ("Le stratège", "The strategist"), "المفكّر": ("Le penseur", "The thinker"),
    "القائد": ("Le meneur", "The commander"), "المبتكر": ("L'innovateur", "The innovator"),
    "المرشد": ("Le guide", "The counselor"), "المثالي": ("L'idéaliste", "The idealist"),
    "المربّي": ("Le mentor", "The mentor"), "الملهِم": ("L'inspirateur", "The inspirer"),
    "المنظّم": ("L'organisé", "The organizer"), "الحامي": ("Le protecteur", "The protector"),
    "المسيّر": ("Le gestionnaire", "The manager"), "الداعم": ("Le soutien", "The supporter"),
    "الحرفي": ("L'artisan", "The craftsman"), "الفنان": ("L'artiste", "The artist"),
    "الحيوي": ("L'entrepreneur", "The doer"), "المنشّط": ("L'animateur", "The entertainer"),
    # Titres des tests
    "أي الشعب تلائمك؟ (20 سؤال)": ("Quelles filières te correspondent ? (20 questions)", "Which fields suit you? (20 questions)"),
    "شنوة نوع المهندس اللي يلائمك؟ (10 أسئلة)": ("Quel ingénieur es-tu ? (10 questions)", "Which kind of engineer are you? (10 questions)"),
    "اختبار الشخصية": ("Test de personnalité", "Personality test"),
}


def tr(ar):
    """Libellé multilingue si une traduction existe, sinon le texte arabe."""
    if ar in TRANSLATIONS:
        fr, en = TRANSLATIONS[ar]
        return {"ar": ar, "fr": fr, "en": en}
    return ar


def url(u):
    return None if not u or u == PLACEHOLDER_URL else u


def write(name, data):
    OUT.mkdir(parents=True, exist_ok=True)
    (OUT / name).write_text(json.dumps(data, ensure_ascii=False, indent=1), encoding="utf-8")
    print("ecrit", name)


def options(raw_options, splitter):
    out = []
    for k, raw in enumerate(raw_options):
        text, codes = raw.split("|")
        out.append({
            "id": k,
            "text": text,
            "weights": [{"domain": c, "weight": 1.0} for c in splitter(codes)],
        })
    return out


def main(src):
    d = json.loads(Path(src).read_text(encoding="utf-8"))
    regions = {r["id"]: r for r in d["regions"]}

    # ---- Profil academique ------------------------------------------------
    write("bac_sections.json", {
        "subjects": {k: tr(v) for k, v in SUBJECT_LABELS.items()},
        "sections": [{
            "id": s["id"], "enum": SECTION_ENUM[s["id"]], "name": tr(s["nom"]),
            "coefficients": s["fg"], "subjects": s["subjects"],
        } for s in d["sections"]],
    })
    write("regions.json", [{"id": r["id"], "name": tr(r["nom"]), "group": r["group"]} for r in d["regions"]])

    # ---- Domaines et tests d'orientation ----------------------------------
    write("domains.json", [{
        "id": x["id"], "code": x["code"], "target": x["level"].upper(),
        "name": tr(x["nom"]), "description": x["desc"], "careers": x["metiers"],
    } for x in d["domaines"]])

    tests = []
    for q in d["quizzes"]:
        if q["id"] not in ("bac", "prepa"):
            continue
        tests.append({
            "id": q["id"], "targetStatus": q["id"].upper(),
            # UML : top 5 pour le Bac, top 3 pour la Prepa (le site affichait top 3 partout)
            "topN": 5 if q["id"] == "bac" else 3,
            "title": tr(q["title"]),
            "questions": [{
                "id": i + 1, "order": i + 1, "text": qq[0],
                "options": options(qq[1:], lambda c: c.split("+")),
            } for i, qq in enumerate(q["questions"])],
        })
    write("orientation_tests.json", tests)

    mb = next(q for q in d["quizzes"] if q["id"] == "mbti")
    write("mbti.json", {
        "title": tr(mb["title"]),
        "questions": [{
            "id": i + 1, "order": i + 1, "text": qq[0],
            "options": options(qq[1:], lambda c: [c]),
        } for i, qq in enumerate(mb["questions"])],
        "types": [{"code": m["id"], "name": tr(m["name"]), "careers": m["jobs"]} for m in d["mbtiTypes"]],
    })

    # ---- Specialites -------------------------------------------------------
    bac = []
    for f in d["formations"]:
        reg = regions.get(f["gov"], {"name": f["gov"], "group": f["gov"]})
        bac.append({
            "id": f["id"], "name": f["nom"], "domainCode": f["domain"],
            "institution": {
                "name": f["inst"], "city": tr(reg.get("nom", reg.get("name"))),
                "region": f["gov"], "regionGroup": reg["group"], "type": "university",
            },
            "geoBonus": f["geo"],
            "criteria": [{
                "type": "BAC", "year": 2025, "section": sec,
                "minScore": v["score"], "formula": v["t"], "extraCoefficients": v["ex"],
                "seats": None,
            } for sec, v in f["by"].items()],
        })
    prepa = []
    for s in d["prepaSpecs"]:
        m = re.search(r"\(([^)]+)\)", s["loc"])
        city = m.group(1) if m else "تونس"
        prepa.append({
            "id": s["id"],
            "name": s["school"] + (" — " + s["specialty"] if s["specialty"] else ""),
            "domainCodes": s["domains"],
            "institution": {
                "name": s["loc"], "city": tr(city), "region": "tunis",
                "regionGroup": "grand-tunis", "type": "engineering-school",
            },
            "geoBonus": False,
            "criteria": [{
                "type": "PREPA", "year": 2025, "track": t,
                "maxRank": v["last"], "firstRank": v["first"], "seats": v["places"],
                "estimated": bool(v.get("est")),
            } for t, v in s["by"].items()],
        })
    write("specialties.json", {"isExample": True, "bac": bac, "prepa": prepa})

    # ---- Contenu -------------------------------------------------------------
    write("news.json", [{
        "id": n["id"], "title": n["title"], "summary": n["summary"],
        "requiredDocs": n["docs"], "source": n["org"], "sourceUrl": url(n["src"]),
        "publishedAt": n["verified"], "verifiedAt": n["verified"], "deadline": n["deadline"],
        "category": n["cat"], "categoryName": tr(NEWS_CATEGORIES[n["cat"]]),
        "levels": [l.upper() for l in n["levels"]],
        # indicateur "urgent" de l'UML : faux par defaut, l'app le met aussi a vrai
        # quand la date limite est dans 7 jours ou moins (regle du site web)
        "urgent": False, "isExample": True,
    } for n in d["news"]])

    cats = sorted({t["cat"] for t in d["tips"]})
    articles = []
    for t in d["tips"]:
        body = t["body"]
        intro, sections, cur = [], [], None
        for line in body:
            if line.startswith("## "):
                cur = {"order": len(sections) + 1, "heading": line[3:], "body": ""}
                sections.append(cur)
            elif cur is None:
                intro.append(line)
            else:
                cur["body"] = (cur["body"] + "\n\n" + line).strip()
        words = len(" ".join(body).split())
        articles.append({
            "id": t["id"], "title": t["title"], "emoji": t["emoji"],
            "categoryId": cats.index(t["cat"]) + 1, "intro": "\n\n".join(intro),
            "readingMinutes": max(1, int(words / 180 + 0.5)), "sections": sections,
        })
    write("articles.json", {
        "categories": [{"id": i + 1, "name": tr(c)} for i, c in enumerate(cats)],
        "articles": articles,
    })

    # ---- Coffre de documents ----------------------------------------------
    write("documents.json", [{
        "id": c["id"], "name": tr(c["title"]), "icon": c["icon"], "description": c["subtitle"],
        "heading": c["heading"], "intro": c["intro"],
        "papers": [{"id": c["id"] * 100 + i, "label": s, "order": i + 1} for i, s in enumerate(c["steps"])],
        "adminInfo": {
            "items": [{"label": x["label"], "text": x["text"]} for x in c.get("infos", [])],
            "officialSourceUrl": url(c["src"]), "sourceLabel": c.get("srcLabel"),
            "updatedAt": c.get("verified"),
        },
        "isExample": True,
    } for c in d["checklists"]])


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    main(sys.argv[1])
