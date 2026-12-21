// =====================================================================
// Khotwa · chatbot · PARTIE 3 : les QUESTIONS DE CONNAISSANCE
//
// « C'est quoi le génie civil ? », « quelles matières en section maths ? »,
// « quels métiers après l'informatique ? », « différence entre MP et PC ? »…
//
// Tout vient de nos propres données (rien à configurer, aucun service extérieur) :
//   • faq.ts : la base de connaissances (diplômes, Bac, prépa, licence, matières…) ;
//   • tables Supabase : domaines d'études (description, métiers, spécialités),
//     sections du Bac (matières, coefficients), questions fréquentes de l'app.
// Si rien ne correspond exactement, on propose les questions les plus proches.
// =====================================================================
import { FAQ, FaqEntry } from "./faq.ts";
import { NOT_KEYWORDS, similar, STOPWORDS, tokenize, Understanding } from "./nlp.ts";
import type { Answer, Lang } from "./orientation.ts";
import type { Texts } from "./texts.ts";

type L10n = { ar?: string; fr?: string } | string | null | undefined;
const tr = (x: L10n, lang: Lang): string => (typeof x === "string" ? x : (x?.[lang] ?? x?.fr ?? ""));

export type KnowledgeData = {
  domains: any[];
  sections: any[];
  subjects: Record<string, L10n>;
  faq: any[];
};

/** Mots trop vagues pour reconnaître un domaine (« génie », « études »…). */
const VAGUE = new Set(["genie", "etudes", "etude", "licence", "licences", "ingenierie", "ingenieur", "ingenieurs",
  "domaine", "metier", "metiers", "travail", "debouches", "quoi", "est", "cest", "difference", "entre", "matiere",
  "matieres", "apres", "faire", "choisir", "meilleur", "meilleure", "شنوه", "فرق", "خدمه", "مواد"]);

const words = (u: Understanding) =>
  u.tokens.filter((w) => !STOPWORDS.has(w) && !VAGUE.has(w) && (w.length >= 3 || ["mp", "pc", "pt", "bg", "fg"].includes(w)));

/** Le domaine d'études dont parle la question (+3 par mot du nom, +1 par mot de la description). */
function findDomain(u: Understanding, data: KnowledgeData, status: string): { d: any; score: number } | null {
  const ws = words(u);
  if (!ws.length) return null;
  const target = status === "PREPA" ? "PREPA" : "BAC";
  let best: any = null;
  let bestScore = 0;
  for (const d of data.domains) {
    const name = tokenize(`${tr(d.name, "fr")} ${tr(d.name, "ar")}`).filter((w) => !VAGUE.has(w));
    const desc = tokenize(`${tr(d.description, "fr")} ${tr(d.description, "ar")} ${tr(d.careers, "fr")} ${tr(d.careers, "ar")}`);
    let score = 0;
    for (const w of ws) {
      if (name.some((x) => similar(w, x))) score += 3;
      else if (desc.some((x) => similar(w, x))) score += 1;
    }
    if (score > 0 && d.target === target) score += 0.5; // à égalité, le domaine du niveau de l'étudiant
    if (score > bestScore) {
      best = d;
      bestScore = score;
    }
  }
  return bestScore >= 3 ? { d: best, score: bestScore } : null;
}

// ---------------------------------------------------------------------
// La base de connaissances (faq.ts)
// ---------------------------------------------------------------------

type Prepared = { e: FaqEntry; keys: string[][]; q: string[]; exact: string[] };
const PREPARED: Prepared[] = FAQ.map((e) => ({
  e,
  keys: e.keys.map((k) => tokenize(k)).filter((k) => k.length),
  q: [...new Set([...tokenize(e.q.fr), ...tokenize(e.q.ar)])].filter((w) => w.length >= 4 && !STOPWORDS.has(w) && !VAGUE.has(w)),
  exact: [tokenize(e.q.fr).join(" "), tokenize(e.q.ar).join(" ")],
}));

/**
 * Note chaque entrée : +3 par mot d'une expression-clé trouvée (« genie civil » = 6),
 * +1 par mot important de la question type, +100 si c'est exactement la question type
 * (quand l'étudiant touche une suggestion).
 */
export function rankFaq(u: Understanding): { e: FaqEntry; score: number }[] {
  const said = u.tokens.join(" ");
  const tokens = u.tokens.filter((w) => !NOT_KEYWORDS.has(w));
  const ws = words(u).filter((w) => !NOT_KEYWORDS.has(w));
  return PREPARED.map((p) => {
    let score = p.exact.includes(said) ? 100 : 0;
    // Une expression compte si tous ses mots sont dans la question, dans n'importe quel ordre :
    // 3 points par mot écrit exactement, 2 par mot proche (faute de frappe, « orientation » ≈ « réorientation »).
    for (const k of p.keys) {
      if (!k.every((kw) => tokens.some((w) => similar(w, kw)))) continue;
      score += k.reduce((n, kw) => n + (tokens.includes(kw) ? 3 : 2), 0);
    }
    for (const w of ws) if (w.length >= 4 && p.q.some((x) => similar(w, x))) score += 1;
    return { e: p.e, score };
  }).filter((x) => x.score > 0).sort((a, b) => b.score - a.score);
}

/** Une question fréquente (table help_entries) qui ressemble à la question. */
function findFaq(u: Understanding, data: KnowledgeData): any | null {
  const ws = words(u);
  let best: any = null;
  let bestScore = 0;
  for (const f of data.faq) {
    const q = tokenize(`${tr(f.question, "fr")} ${tr(f.question, "ar")}`).filter((w) => !STOPWORDS.has(w));
    const score = ws.filter((w) => q.some((x) => similar(w, x))).length;
    if (score > bestScore) {
      best = f;
      bestScore = score;
    }
  }
  return bestScore >= 2 ? best : null;
}

/** Réponse à partir de nos données, ou null si on ne sait pas. */
export function answerFromData(
  u: Understanding, lang: Lang, t: Texts, status: string, data: KnowledgeData, specs: any[],
): Answer | null {
  const faq = rankFaq(u)[0];
  // 1. Une section du Bac : ses matières et leurs coefficients (« matières section maths »).
  const asksSubjects = u.tokens.some((w) => ["matiere", "matieres", "coefficient", "coefficients", "مواد", "ضارب", "ضوارب"].includes(w));
  if (u.section && asksSubjects) {
    const sec = data.sections.find((s) => s.id === u.section);
    if (sec) {
      const subj = (code: string) => tr(data.subjects[code], lang) || code;
      const coefs = Object.entries(sec.coefficients ?? {}) as [string, number][];
      const lines = [
        t.sectionTitle(tr(sec.name, lang)),
        ...(sec.subjects ?? []).filter((c: string) => c !== "MG").map((c: string) => `• ${subj(c)}`),
        "",
        t.coefTitle,
        ...coefs.sort((a, b) => b[1] - a[1]).map(([c, k]) => `• ${subj(c)} × ${k}`),
      ];
      return { text: lines.join("\n"), links: [], context: { intent: "knowledge" } };
    }
  }
  // 2. La base de connaissances et les domaines d'études : on garde la meilleure réponse,
  //    et si un domaine correspond aussi, on ajoute ses métiers et ses spécialités dans Khotwa.
  const dom = findDomain(u, data, status);
  const domainPart = dom ? domainLines(dom.d, lang, t, specs) : null;
  if (faq && faq.score >= 3 && (!dom || faq.score >= dom.score)) {
    const lines = [tr(faq.e.a, lang)];
    if (domainPart?.specs.length) lines.push("", ...domainPart.specs);
    return {
      text: lines.join("\n"),
      links: faq.e.link ? [faq.e.link] : [],
      chips: domainPart?.chips ?? [],
      context: { intent: "knowledge", specialties: domainPart?.ids },
    };
  }
  if (dom && domainPart) {
    return {
      text: [...domainPart.head, ...(domainPart.specs.length ? ["", ...domainPart.specs] : [])].join("\n"),
      links: [],
      chips: domainPart.chips,
      context: { intent: "knowledge", specialties: domainPart.ids },
    };
  }
  // 3. Une question fréquente de l'app (table help_entries).
  const f = findFaq(u, data);
  if (f) return { text: `${tr(f.question, lang)}\n\n${tr(f.answer, lang)}`, links: [], context: { intent: "knowledge" } };
  return null;
}

/** Description, métiers et spécialités d'un domaine d'études. */
function domainLines(d: any, lang: Lang, t: Texts, specs: any[]) {
  const inDomain = specs.filter((s) => s.target === d.target && (s.domain_codes ?? []).includes(d.code));
  const names = [...new Set(inDomain.map((s) => {
    const inst = tr(s.institutions?.name, lang);
    const name = tr(s.name, lang);
    // Licences : on précise la faculté. Écoles d'ingénieurs : le nom suffit (« ENIT — Génie civil », « EPT »).
    return s.target === "BAC" && inst && !name.includes(inst) ? `${name} (${inst})` : name;
  }))];
  const specLines = names.length
    ? [t.specsTitle(names.length), ...names.slice(0, 8).map((n) => `• ${n}`), ...(names.length > 8 ? [t.more(names.length - 8)] : [])]
    : [];
  const first = inDomain[0];
  return {
    head: [tr(d.name, lang), "", tr(d.description, lang), "", `${t.careersTitle} ${tr(d.careers, lang)}`],
    specs: specLines,
    ids: inDomain.map((s) => s.id),
    chips: first ? [t.chipChances(tr(first.name, lang)), t.chipRank(tr(first.name, lang))] : [],
  };
}

/**
 * Rien d'exact : les questions de la base les plus proches, en boutons.
 * Si rien n'est proche, des questions de départ adaptées au niveau de l'étudiant.
 */
export function suggestions(u: Understanding, lang: Lang, t: Texts, status: string): Answer {
  const close = rankFaq(u).slice(0, 4).map((x) => tr(x.e.q, lang));
  const starters: Record<string, string[]> = {
    BAC: ["Comment se passe l'orientation universitaire ?", "Je ne sais pas quoi choisir, comment faire ?", "C'est quoi une licence ?", "Comment devenir ingénieur en Tunisie ?"],
    PREPA: ["Comment se passe le concours national d'ingénieurs ?", "Quelles sont les écoles d'ingénieurs publiques ?", "Quelle différence entre MP et PC ?", "Et si je rate le concours après la prépa ?"],
    LICENCE: ["C'est quoi un master ?", "C'est quoi le PFE ?", "C'est quoi la session de contrôle (rattrapage) ?", "Comment changer de filière (réorientation) ?"],
  };
  const starterQs = (starters[status] ?? starters.BAC).map((fr) => {
    const e = FAQ.find((x) => x.q.fr === fr);
    return e ? tr(e.q, lang) : fr;
  });
  const chips = close.length ? close : starterQs;
  return { text: close.length ? t.closeIntro : t.help, links: [], chips, context: { intent: "help" } };
}
