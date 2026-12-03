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
        "subjects": SUBJECT_LABELS,
        "sections": [{
            "id": s["id"], "enum": SECTION_ENUM[s["id"]], "name": s["nom"],
            "coefficients": s["fg"], "subjects": s["subjects"],
        } for s in d["sections"]],
    })
    write("regions.json", [{"id": r["id"], "name": r["nom"], "group": r["group"]} for r in d["regions"]])

    # ---- Domaines et tests d'orientation ----------------------------------
    write("domains.json", [{
        "id": x["id"], "code": x["code"], "target": x["level"].upper(),
        "name": x["nom"], "description": x["desc"], "careers": x["metiers"],
    } for x in d["domaines"]])

    tests = []
    for q in d["quizzes"]:
        if q["id"] not in ("bac", "prepa"):
            continue
        tests.append({
            "id": q["id"], "targetStatus": q["id"].upper(),
            # UML : top 5 pour le Bac, top 3 pour la Prepa (le site affichait top 3 partout)
            "topN": 5 if q["id"] == "bac" else 3,
            "title": q["title"],
            "questions": [{
                "id": i + 1, "order": i + 1, "text": qq[0],
                "options": options(qq[1:], lambda c: c.split("+")),
            } for i, qq in enumerate(q["questions"])],
        })
    write("orientation_tests.json", tests)

    mb = next(q for q in d["quizzes"] if q["id"] == "mbti")
    write("mbti.json", {
        "title": mb["title"],
        "questions": [{
            "id": i + 1, "order": i + 1, "text": qq[0],
            "options": options(qq[1:], lambda c: [c]),
        } for i, qq in enumerate(mb["questions"])],
        "types": [{"code": t["id"], "name": t["name"], "careers": t["jobs"]} for t in d["mbtiTypes"]],
    })

    # ---- Specialites -------------------------------------------------------
    bac = []
    for f in d["formations"]:
        reg = regions.get(f["gov"], {"name": f["gov"], "group": f["gov"]})
        bac.append({
            "id": f["id"], "name": f["nom"], "domainCode": f["domain"],
            "institution": {
                "name": f["inst"], "city": reg.get("nom", reg.get("name")),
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
                "name": s["loc"], "city": city, "region": "tunis",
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
        "category": n["cat"], "categoryName": NEWS_CATEGORIES[n["cat"]],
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
        "categories": [{"id": i + 1, "name": c} for i, c in enumerate(cats)],
        "articles": articles,
    })

    # ---- Coffre de documents ----------------------------------------------
    write("documents.json", [{
        "id": c["id"], "name": c["title"], "icon": c["icon"], "description": c["subtitle"],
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
