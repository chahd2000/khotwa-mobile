// =====================================================================
// Khotwa · chatbot · PARTIE 3 : les QUESTIONS DE CONNAISSANCE
//
// « C'est quoi le génie civil ? », « quelles matières en section maths ? »,
// « quels métiers après l'informatique ? », « différence entre MP et PC ? »…
//
// 1. D'abord nos propres données (gratuit, toujours disponible) :
//    domaines d'études (description + métiers + spécialités dans Khotwa),
//    sections du Bac (matières + coefficients), questions fréquentes.
// 2. Si l'équipe a ajouté une clé GEMINI_API_KEY dans les secrets Supabase,
//    une IA (Google Gemini, offre gratuite) répond aux autres questions
//    d'études, en s'appuyant sur nos données. Sans clé, rien ne change.
// =====================================================================
import { similar, STOPWORDS, tokenize, Understanding } from "./nlp.ts";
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
function findDomain(u: Understanding, data: KnowledgeData, status: string): any | null {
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
  return bestScore >= 3 ? best : null;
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
  // 1. Une section du Bac : ses matières et leurs coefficients dans le score.
  if (u.section) {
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
  // 2. Un domaine d'études : description, métiers, spécialités dans Khotwa.
  const d = findDomain(u, data, status);
  if (d) {
    const inDomain = specs.filter((s) => s.target === d.target && (s.domain_codes ?? []).includes(d.code));
    const names = [...new Set(inDomain.map((s) => {
      const inst = tr(s.institutions?.name, lang);
      const name = tr(s.name, lang);
      // Licences : on précise la faculté. Écoles d'ingénieurs : le nom suffit (« ENIT — Génie civil », « EPT »).
      return s.target === "BAC" && inst && !name.includes(inst) ? `${name} (${inst})` : name;
    }))];
    const lines = [`${tr(d.name, lang)}`, "", tr(d.description, lang), "", `${t.careersTitle} ${tr(d.careers, lang)}`];
    if (names.length) {
      lines.push("", t.specsTitle(names.length), ...names.slice(0, 8).map((n) => `• ${n}`));
      if (names.length > 8) lines.push(t.more(names.length - 8));
    }
    const first = inDomain[0];
    return {
      text: lines.join("\n"),
      links: [],
      chips: first ? [t.chipChances(tr(first.name, lang)), t.chipRank(tr(first.name, lang))] : [],
      context: { intent: "knowledge", specialties: inDomain.map((s) => s.id) },
    };
  }
  // 3. Une question fréquente.
  const f = findFaq(u, data);
  if (f) return { text: `${tr(f.question, lang)}\n\n${tr(f.answer, lang)}`, links: [], context: { intent: "knowledge" } };
  return null;
}

// ---------------------------------------------------------------------
// L'IA (facultative)
// ---------------------------------------------------------------------

/** L'IA est-elle branchée ? (secret GEMINI_API_KEY ajouté dans Supabase) */
export function aiEnabled(): boolean {
  return Boolean(Deno.env.get("GEMINI_API_KEY"));
}

const LEVEL: Record<string, string> = {
  BAC: "élève de terminale ou bachelier (orientation universitaire après le Bac)",
  PREPA: "étudiant en classe préparatoire aux écoles d'ingénieurs (concours national)",
  LICENCE: "étudiant en licence (système LMD)",
};

function systemPrompt(lang: Lang, status: string, data: KnowledgeData): string {
  const domains = data.domains.map((d) => `- ${tr(d.name, "fr")} : ${tr(d.description, "fr")} Métiers : ${tr(d.careers, "fr")}`);
  return [
    "Tu es l'assistant de Khotwa, une application qui accompagne les élèves et étudiants tunisiens.",
    `L'utilisateur est ${LEVEL[status] ?? "un élève ou étudiant tunisien"}.`,
    "Tu réponds à TOUTES les questions liées aux études : Bac et sections, orientation, spécialités, licences, masters, " +
      "doctorat, classes prépa, écoles d'ingénieurs, médecine, matières et ce qu'on y étudie, métiers et débouchés, " +
      "méthodes de travail, vie étudiante, démarches universitaires en Tunisie. Explique simplement, de façon concrète et encourageante.",
    "Règles :",
    "- Ne donne JAMAIS de chiffre précis de score, de rang, de nombre de places, de frais ou de date limite : dis que Khotwa " +
      "les donne (« écris par exemple : dernier rang EPT ») ou renvoie vers orientation.tn / le site officiel.",
    "- Si tu n'es pas sûr d'une information sur une école ou une règle tunisienne, dis-le et conseille de vérifier sur le site officiel.",
    "- Si la question n'a aucun lien avec les études, réponds en une phrase gentille et propose de parler d'études.",
    "- Pas de Markdown (pas de ** ni de #). Des phrases courtes ; des listes avec « • » si utile. 150 mots maximum.",
    lang === "ar"
      ? "- Réponds en dialecte tunisien (derja), écrit en lettres arabes, comme un grand frère ou une grande sœur."
      : "- Réponds en français simple, en tutoyant l'étudiant.",
    "",
    "Domaines d'études présentés dans Khotwa (données de l'équipe) :",
    ...domains,
  ].join("\n");
}

/**
 * Demande la réponse à Gemini. Renvoie null si l'IA n'est pas branchée,
 * met trop de temps ou refuse (quota) : le chatbot garde alors ses réponses à lui.
 */
export async function askAI(
  message: string, lang: Lang, status: string, data: KnowledgeData,
  history: { role: string; text: string }[], hint: string | null,
): Promise<string | null> {
  const key = Deno.env.get("GEMINI_API_KEY");
  if (!key) return null;
  const models = [Deno.env.get("GEMINI_MODEL") ?? "gemini-2.5-flash", "gemini-2.5-flash-lite"];
  const contents = [
    ...history.slice(-6).map((m) => ({ role: m.role === "bot" ? "model" : "user", parts: [{ text: m.text.slice(0, 800) }] })),
    {
      role: "user",
      parts: [{ text: hint ? `${message}\n\n(Infos de Khotwa utiles pour répondre : ${hint.slice(0, 1500)})` : message }],
    },
  ];
  for (const model of [...new Set(models)]) {
    try {
      const res = await fetch(`https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent`, {
        method: "POST",
        headers: { "Content-Type": "application/json", "x-goog-api-key": key },
        body: JSON.stringify({
          system_instruction: { parts: [{ text: systemPrompt(lang, status, data) }] },
          contents,
          generationConfig: { temperature: 0.4, maxOutputTokens: 700, thinkingConfig: { thinkingBudget: 0 } },
        }),
        signal: AbortSignal.timeout(20000),
      });
      if (!res.ok) {
        console.error(`gemini ${model} ${res.status}`, (await res.text()).slice(0, 300));
        continue; // quota atteint ou modèle indisponible : on essaie le suivant
      }
      const json = await res.json();
      const text = (json.candidates?.[0]?.content?.parts ?? []).map((p: any) => p.text ?? "").join("").trim();
      if (text) return text.replace(/\*\*/g, "").replace(/^#+\s*/gm, "");
    } catch (e) {
      console.error(`gemini ${model}`, String(e));
    }
  }
  return null;
}
