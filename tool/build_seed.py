# -*- coding: utf-8 -*-
"""Écrit supabase/seed.sql : le contenu de Khotwa en INSERT SQL.

    python3 tool/build_seed.py

Source : les fichiers assets/data/*.json (contenu vérifié le 10/12/2026)
+ la liste RESOURCES ci-dessous (portails officiels et guides PDF).
Le fichier produit peut être relancé : chaque table de contenu est vidée
puis remplie de nouveau. Les tables des étudiants ne sont jamais touchées.
"""
import json
import os
import re
import unicodedata

ROOT = os.path.join(os.path.dirname(__file__), '..')
DATA = os.path.join(ROOT, 'assets', 'data')
OUT = os.path.join(ROOT, 'supabase', 'seed.sql')
CHECKED = '2026-12-10'
SEP = '-- @@'  # séparateur d'instructions (utilisé par l'outil d'import)
STORAGE = 'https://ixseswxwjxejpmwwtnnc.supabase.co/storage/v1/object/public/guides/'


def t(ar, fr):
    return {'ar': ar, 'fr': fr}


RESOURCES = [
    ('portal', t('البوابة الرسمية للتوجيه الجامعي', "Portail officiel de l'orientation universitaire"),
     t('الدليل، السكورات، والرغبات', 'Guide, scores et saisie des vœux'), 'https://www.orientation.tn'),
    ('portal', t('وزارة التعليم العالي والبحث العلمي', "Ministère de l'Enseignement supérieur (MESRS)"),
     t('البلاغات الرسمية والمنح', 'Communiqués officiels et bourses'), 'https://www.mes.tn'),
    ('portal', t('ديوان الخدمات الجامعية للشمال', 'Office des œuvres universitaires du Nord (OOUN)'),
     t('المنحة والمبيت', 'Bourse et foyer'), 'https://www.ooun.tn'),
    ('portal', t('ديوان الخدمات الجامعية للوسط', 'Office des œuvres universitaires du Centre (OOUC)'),
     t('المنحة والمبيت', 'Bourse et foyer'), 'https://oouc.rnu.tn'),
    ('portal', t('ديوان الخدمات الجامعية للجنوب', 'Office des œuvres universitaires du Sud (OOUS)'),
     t('المنحة والمبيت', 'Bourse et foyer'), 'https://oous.rnu.tn'),
    ('portal', t('وزارة الدفاع الوطني', 'Ministère de la Défense nationale'),
     t('مناظرات الأكاديميات العسكرية', 'Concours des académies militaires'), 'https://www.defense.tn'),
    ('portal', t('وزارة الداخلية - الخدمات على الخط', "Ministère de l'Intérieur — services en ligne"),
     t('بطاقة التعريف وجواز السفر', 'CIN et passeport'), 'https://services.interieur.gov.tn'),
    ('portal', t('البريد التونسي - MyPoste', 'La Poste Tunisienne — MyPoste'),
     t('بطاقة CTI واشتراكات النقل', 'Carte CTI et abonnements de transport'), 'https://my.poste.tn'),
    ('pdf', t('دليل التوجيه الجامعي - باك 2026', "Guide de l'orientation universitaire — Bac 2026"),
     t('معادلات FG وسكورات 2025', 'Formules FG et scores 2025'), STORAGE + 'Guide_Orientations_Bac_2026.pdf'),
    ('pdf', t('دليل مناظرة المهندسين (MP، PC، PT)', 'Guide du concours ingénieurs (MP, PC, PT)'),
     t('البلايص وترتيب آخر المقبولين', 'Places et rangs des derniers admis'),
     STORAGE + 'Guide_Orientation_Concours_Ingenieurs_MP_PC_PT.pdf'),
]


def load(name):
    with open(os.path.join(DATA, name), encoding='utf-8') as f:
        return json.load(f)


def j(value):
    """Valeur jsonb, protégée par $j$…$j$ (pas besoin d'échapper les apostrophes)."""
    return "$j$" + json.dumps(value, ensure_ascii=False) + "$j$::jsonb"


def s(value):
    if value is None:
        return 'null'
    if isinstance(value, bool):
        return 'true' if value else 'false'
    if isinstance(value, (int, float)):
        return repr(value)
    return "'" + str(value).replace("'", "''") + "'"


def arr(values):
    return "array[" + ", ".join(s(v) for v in values) + "]::text[]" if values else "'{}'::text[]"


def slug(text):
    text = unicodedata.normalize('NFKD', text).encode('ascii', 'ignore').decode()
    return re.sub(r'[^a-z0-9]+', '-', text.lower()).strip('-')


def insert(table, cols, rows):
    if not rows:
        return ''
    values = ",\n".join("  (" + ", ".join(r) + ")" for r in rows)
    return f"insert into public.{table} ({', '.join(cols)}) values\n{values};\n{SEP}\n"


out = ["-- Khotwa · contenu initial (généré par tool/build_seed.py — ne pas modifier à la main).\n"
       "-- Pour changer une information ensuite : Supabase → Table Editor.\n",
       "truncate public.required_papers, public.document_categories, public.articles, public.article_categories,\n"
       "  public.news, public.test_questions, public.orientation_tests, public.admission_criteria,\n"
       "  public.specialties, public.institutions, public.domains, public.bac_sections, public.subjects,\n"
       f"  public.regions, public.resources, public.help_entries restart identity cascade;\n{SEP}\n"]

regions = load('regions.json')
out.append(insert('regions', ['id', 'name', 'group_code'],
                  [[s(r['id']), j(r['name']), s(r['group'])] for r in regions]))

bac = load('bac_sections.json')
out.append(insert('subjects', ['code', 'label'], [[s(k), j(v)] for k, v in bac['subjects'].items()]))
out.append(insert('bac_sections', ['id', 'enum_code', 'name', 'coefficients', 'subjects', 'sort'],
                  [[s(x['id']), s(x['enum']), j(x['name']), j(x['coefficients']), arr(x['subjects']), s(i)]
                   for i, x in enumerate(bac['sections'])]))

# Lettres RIASEC de chaque domaine (voir supabase/migrations/20261219170945_test_riasec.sql).
RIASEC = {
    'bac-art': ['A', 'R'], 'bac-dro': ['E', 'S', 'C'], 'bac-ens': ['S', 'A'], 'bac-ges': ['E', 'C'],
    'bac-inf': ['I', 'C', 'R'], 'bac-ing': ['R', 'I'], 'bac-let': ['A', 'S'], 'bac-san': ['I', 'S'],
    'bac-sci': ['I', 'R'], 'prepa-bio': ['I', 'R'], 'prepa-civ': ['R', 'C'], 'prepa-ele': ['R', 'I'],
    'prepa-ind': ['E', 'C', 'R'], 'prepa-inf': ['I', 'C'], 'prepa-mec': ['R', 'I'],
}
out.append(insert('domains', ['id', 'code', 'target', 'name', 'description', 'careers', 'riasec_codes'],
                  [[s(d['id']), s(d['code']), s(d['target']), j(d['name']), j(d.get('description')),
                    j(d.get('careers')), arr(RIASEC.get(d['id'], []))] for d in load('domains.json')]))

# Établissements : un par (nom, ville) distinct.
specs = load('specialties.json')
institutions, spec_rows, crit_rows = {}, [], []
for target in ('bac', 'prepa'):
    for i, sp in enumerate(specs[target]):
        inst = sp['institution']
        name = inst['name'] if isinstance(inst['name'], str) else inst['name']['fr']
        city = inst.get('city')
        city_txt = city if isinstance(city, str) else (city or {}).get('fr', '')
        iid = slug(f"{name} {city_txt}")
        institutions.setdefault(iid, [s(iid), j(inst['name']), j(city), s(inst.get('region')),
                                      s(inst.get('regionGroup')), s(inst['type'])])
        codes = sp.get('domainCodes') or ([sp['domainCode']] if sp.get('domainCode') else [])
        spec_rows.append([s(sp['id']), s(target.upper()), j(sp['name']), arr(codes), s(iid),
                          s(bool(sp.get('geoBonus'))), s(i)])
        for c in sp['criteria']:
            is_bac = c['type'] == 'BAC'
            crit_rows.append([
                s(sp['id']), s(c['year']), s(c['type']), s(c.get('section')), s(c.get('minScore')),
                s(c.get('formula')), j(c.get('extraCoefficients') or {}), s(c.get('track')),
                s(c.get('firstRank')), s(c.get('maxRank')), s(c.get('seats')), s(bool(c.get('estimated'))),
                s('https://www.orientation.tn' if is_bac else None), s(CHECKED)])

out.append(insert('institutions', ['id', 'name', 'city', 'region_id', 'region_group', 'type'],
                  list(institutions.values())))
out.append(insert('specialties', ['id', 'target', 'name', 'domain_codes', 'institution_id', 'geo_bonus', 'sort'],
                  spec_rows))
out.append(insert('admission_criteria',
                  ['specialty_id', 'year', 'type', 'section', 'min_score', 'formula', 'extra_coefficients',
                   'track', 'first_rank', 'max_rank', 'seats', 'estimated', 'source_url', 'checked_at'],
                  crit_rows))

tests = load('orientation_tests.json')
out.append(insert('orientation_tests', ['id', 'target_status', 'top_n', 'title'],
                  [[s(x['id']), s(x['targetStatus']), s(x['topN']), j(x['title'])] for x in tests]))
out.append(insert('test_questions', ['test_id', 'number', 'text', 'options'],
                  [[s(x['id']), s(q['order']), j(q['text']), j(q['options'])]
                   for x in tests for q in x['questions']]))

out.append(insert('news', ['id', 'title', 'summary', 'required_docs', 'source', 'source_url', 'published_at',
                           'deadline', 'category', 'category_name', 'levels', 'urgent', 'is_example', 'checked_at'],
                  [[s(n['id']), j(n['title']), j(n['summary']), j(n['requiredDocs']), j(n['source']),
                    s(n.get('sourceUrl')), s(n.get('publishedAt')), s(n.get('deadline')), s(n['category']),
                    j(n['categoryName']), arr(n.get('levels', [])), s(n.get('urgent', False)),
                    s(n.get('isExample', False)), s(CHECKED)] for n in load('news.json')]))

art = load('articles.json')
out.append(insert('article_categories', ['id', 'name'], [[s(c['id']), j(c['name'])] for c in art['categories']]))
out.append(insert('articles', ['id', 'category_id', 'emoji', 'reading_minutes', 'title', 'intro', 'sections',
                               'sources', 'levels', 'blocks'],
                  [[s(a['id']), s(a['categoryId']), s(a.get('emoji')), s(a.get('readingMinutes', 1)), j(a['title']),
                    j(a['intro']), j(a.get('sections', [])), j(a.get('sources', [])),
                    arr(a.get('levels', ['BAC', 'PREPA', 'LICENCE'])), j(a.get('blocks', []))] for a in art['articles']]))

docs = load('documents.json')
out.append(insert('document_categories', ['id', 'icon', 'name', 'description', 'intro', 'admin_info', 'is_example',
                                          'sort'],
                  [[s(d['id']), s(d.get('icon')), j(d['name']), j(d.get('description')), j(d.get('intro')),
                    j(d['adminInfo']), s(d.get('isExample', False)), s(i)] for i, d in enumerate(docs)]))
out.append(insert('required_papers', ['id', 'category_id', 'label', 'sort'],
                  [[s(p['id']), s(d['id']), j(p['label']), s(p.get('order', 0))] for d in docs for p in d['papers']]))

out.append(insert('resources', ['kind', 'title', 'description', 'url', 'sort'],
                  [[s(k), j(ti), j(de), s(u), s(i)] for i, (k, ti, de, u) in enumerate(RESOURCES)]))

out.append(insert('help_entries', ['id', 'category', 'question', 'answer'],
                  [[s(h['id']), j(h['category']), j(h['question']), j(h['answer'])] for h in load('help.json')]))

with open(OUT, 'w', encoding='utf-8') as f:
    f.write(''.join(out))
print(f'{OUT} écrit : {sum(len(x) for x in out)} caractères, {len(spec_rows)} spécialités, '
      f'{len(crit_rows)} scores, {len(institutions)} établissements.')
