# -*- coding: utf-8 -*-
"""Écrit le contenu de l'app en arabe tunisien + français.

    python3 tool/build_content.py

- news.json, documents.json, articles.json : réécrits depuis
  tool/content_sources.py (contenu vérifié, avec sources).
- mbti, orientation_tests, domains, specialties : chaque texte arabe seul
  devient {"ar", "fr"} grâce à tool/content_fr.py.
- Toutes les données : la clé "en" est retirée (l'app n'a plus l'anglais).

Le script s'arrête si un texte arabe n'a pas de traduction.
"""
import json
import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
from content_fr import TR  # noqa: E402
import content_sources as S  # noqa: E402

DATA = os.path.join(os.path.dirname(__file__), '..', 'assets', 'data')
missing = []


def is_ar(s):
    return any('؀' <= c <= 'ۿ' for c in s)


def is_l10n(o):
    return isinstance(o, dict) and 'ar' in o and set(o) <= {'ar', 'fr', 'en'} and all(isinstance(v, str) for v in o.values())


def convert(o):
    if is_l10n(o):
        return {k: v for k, v in o.items() if k != 'en'}
    if isinstance(o, dict):
        if o.get('type') == 'video':
            # Titre d'origine de la vidéo YouTube : on le garde tel quel, sans traduction.
            return {k: (v if k == 'title' else convert(v)) for k, v in o.items()}
        return {k: convert(v) for k, v in o.items()}
    if isinstance(o, list):
        return [convert(v) for v in o]
    if isinstance(o, str) and is_ar(o):
        if o not in TR:
            missing.append(o)
            return o
        return {'ar': o, 'fr': TR[o]}
    return o


def load(name):
    with open(os.path.join(DATA, name), encoding='utf-8') as f:
        return json.load(f)


def save(name, data):
    with open(os.path.join(DATA, name), 'w', encoding='utf-8') as f:
        json.dump(data, f, ensure_ascii=False, indent=2)
        f.write('\n')


for name in ['orientation_tests.json', 'domains.json', 'specialties.json',
             'bac_sections.json', 'regions.json', 'help.json']:
    data = convert(load(name))
    if name == 'specialties.json':
        data['isExample'] = False
        data['sources'] = [
            {'label': S.t("دليل التوجيه الجامعي - سكورات آخر الموجّهين 2025",
                          "Guide de l'orientation universitaire — scores des derniers orientés 2025"),
             'url': 'https://www.orientation.tn'},
            {'label': S.t("دليل مناظرة الدخول لمدارس المهندسين (MP، PC، PT)",
                          "Guide du concours national d'entrée aux écoles d'ingénieurs (MP, PC, PT)"),
             'url': None},
        ]
        data['checkedAt'] = S.CHECKED
    save(name, data)

save('news.json', convert(S.NEWS))
save('documents.json', convert(S.DOCUMENTS))
save('articles.json', convert({'categories': S.CATEGORIES, 'articles': S.ARTICLES}))

if missing:
    print('Textes sans traduction :')
    for m in dict.fromkeys(missing):
        print(' -', m)
    sys.exit(1)

# Vérification : plus aucun texte arabe seul, plus aucune clé "en".
left = []


def check(o, path):
    if is_l10n(o):
        if 'fr' not in o or 'en' in o:
            left.append(path)
        return
    if isinstance(o, dict):
        for k, v in o.items():
            check(v, f'{path}.{k}')
    elif isinstance(o, list):
        for i, v in enumerate(o):
            check(v, f'{path}[{i}]')
    elif isinstance(o, str) and is_ar(o) and not path.endswith('].title'):
        left.append(path)  # (les titres d'origine des vidéos restent tels quels)


for name in sorted(os.listdir(DATA)):
    if name.endswith('.json'):
        check(load(name), name)
print('Contenu écrit.' if not left else f'À traduire : {left[:20]}')
sys.exit(1 if left else 0)
