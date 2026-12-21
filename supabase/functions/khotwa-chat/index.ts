// =====================================================================
// Khotwa · chatbot · PARTIE 2 : RÉPONDRE
//
// 1. nlp.ts comprend la question (sujet, type de question, école…).
// 2. Ce fichier va chercher la réponse dans nos tables Supabase.
// 3. La question, la réponse et le « contexte » (ce dont on parle) sont
//    enregistrés dans chat_messages : ainsi « et SUP'COM ? » est compris
//    après « dernier rang EPT ».
//
// Appel : supabase.functions.invoke('khotwa-chat', { message, lang })
// Sortie : { reply_text, links: [{ title, url }], suggested_chips: [...] }
// =====================================================================
import { createClient, SupabaseClient } from "npm:@supabase/supabase-js@2";
import { Alias, findSpecialties, similar, STOPWORDS, tokenize, understand, Understanding } from "./nlp.ts";
import { Answer, answerOrientation, Context, Lang, OrientationData, tr } from "./orientation.ts";
import { Texts, TXT } from "./texts.ts";
import { answerFromData, KnowledgeData, rankFaq, suggestions } from "./knowledge.ts";

const CORS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};
function reply(body: unknown, status = 200): Response {
  if (status >= 400) console.error(`khotwa-chat ${status}`, JSON.stringify(body));
  return new Response(JSON.stringify(body), { status, headers: { ...CORS, "Content-Type": "application/json" } });
}

// ---------------------------------------------------------------------
// ÉTAPE A : choisir le sujet de la question
// ---------------------------------------------------------------------
// En cas d'égalité, le premier gagne : « stressé avant le concours » → conseils, pas actualités.
const ORDER = ["documents", "orientation", "tips", "news", "resources", "riasec", "about", "thanks", "greeting"];

function chooseIntent(u: Understanding, foundSpecs: string[], prev: Context | null): string {
  const score: Record<string, number> = { ...u.intentHits };
  // Une école trouvée ou un type de question (« rang », « chances »…) → orientation.
  score.orientation = (score.orientation ?? 0) + (foundSpecs.length ? 2 : 0) + (u.qtype ? 1 : 0);
  // « et en PC ? » juste après une question d'orientation.
  if ((u.track || u.section) && prev?.intent === "orientation") score.orientation += 1;

  // « C'est quoi… », « quels métiers… » sans demande de chiffre (rang, chances…) : question de connaissance.
  // (Sauf « meilleur score ENIT » : un mot d'orientation + une école → réponse chiffrée.)
  const orientationWithSchool = (u.intentHits.orientation ?? 0) > 0 && foundSpecs.length > 0;
  if ((score.explain ?? 0) > 0 && !u.qtype && !u.doc && !orientationWithSchool) return "knowledge";

  let best = "help";
  let bestScore = 0;
  for (const name of ORDER) {
    if ((score[name] ?? 0) > bestScore) {
      best = name;
      bestScore = score[name];
    }
  }
  return best;
}

// ---------------------------------------------------------------------
// ÉTAPE B : une fonction par sujet, qui lit la base et prépare la réponse
// ---------------------------------------------------------------------

/** Papiers d'une démarche (CIN, passeport, bourse…). */
async function answerDocuments(db: SupabaseClient, docId: number | undefined, lang: Lang, t: Texts): Promise<Answer> {
  const { data: docs } = await db
    .from("document_categories")
    .select("id, name, admin_info, required_papers(label, sort)")
    .order("sort");
  const doc = docs?.find((d) => d.id === docId);
  const others = (docs ?? []).filter((d) => d.id !== docId).slice(0, 3);
  const chips = others.map((d) => t.chipPapers(tr(d.name, lang)));

  if (!doc) {
    return {
      text: [t.docsList, ...(docs ?? []).map((d) => `• ${tr(d.name, lang)}`)].join("\n"),
      links: [],
      chips,
      context: { intent: "documents" },
    };
  }
  const papers = [...(doc.required_papers ?? [])].sort((a, b) => a.sort - b.sort);
  const info = doc.admin_info ?? {};
  const lines = [tr(doc.name, lang), "", t.docPapers, ...papers.map((p) => `• ${tr(p.label, lang)}`)];
  for (const item of info.items ?? []) lines.push("", `${tr(item.label, lang)} ${tr(item.text, lang)}`);
  const links = info.officialSourceUrl ? [{ title: tr(info.sourceLabel, lang) || t.source, url: info.officialSourceUrl }] : [];
  return { text: lines.join("\n"), links, chips, context: { intent: "documents", doc: doc.id } };
}

/** Domaines, sections, matières et questions fréquentes (pour les questions de connaissance). */
async function loadKnowledge(db: SupabaseClient): Promise<KnowledgeData> {
  const [domains, sections, subjects, faq] = await Promise.all([
    db.from("domains").select("id, code, target, name, description, careers"),
    db.from("bac_sections").select("id, name, coefficients, subjects"),
    db.from("subjects").select("code, label"),
    db.from("help_entries").select("question, answer"),
  ]);
  return {
    domains: domains.data ?? [],
    sections: sections.data ?? [],
    subjects: Object.fromEntries((subjects.data ?? []).map((x) => [x.code, x.label])),
    faq: faq.data ?? [],
  };
}

/** Toutes les données d'orientation dont on a besoin, lues en une fois. */
async function loadOrientation(db: SupabaseClient): Promise<OrientationData & { aliases: Alias[] }> {
  const [specs, sections, regions, aliases] = await Promise.all([
    db.from("specialties").select(
      "id, target, name, geo_bonus, domain_codes, institution_id, institutions(name, city, region_group), " +
        "admission_criteria(year, section, track, min_score, max_rank, seats, formula, extra_coefficients)",
    ),
    db.from("bac_sections").select("id, enum_code, name, coefficients"),
    db.from("regions").select("id, group_code"),
    db.from("chat_aliases").select("alias, kind, ref"),
  ]);
  return {
    specs: specs.data ?? [],
    sections: sections.data ?? [],
    regions: Object.fromEntries((regions.data ?? []).map((r) => [r.id, r.group_code])),
    aliases: (aliases.data ?? []) as Alias[],
  };
}

/** Actualités : d'abord celles dont la date limite approche. */
async function answerNews(db: SupabaseClient, lang: Lang, t: Texts, status: string): Promise<Answer> {
  const today = new Date().toISOString().slice(0, 10);
  const { data: news } = await db
    .from("news")
    .select("title, source, source_url, deadline, levels")
    .or(`deadline.gte.${today},deadline.is.null`)
    .order("deadline", { ascending: true, nullsFirst: false });
  // D'abord les actualités de son niveau ; s'il n'y en a aucune, toutes.
  const forLevel = (news ?? []).filter((n) => (n.levels ?? []).includes(status));
  const mine = (forLevel.length > 0 ? forLevel : news ?? []).slice(0, 4);
  if (mine.length === 0) return { text: t.noNews, links: [], context: { intent: "news" } };
  const lines = mine.map((n) => `• ${tr(n.title, lang)} — ${t.deadline} : ${n.deadline ?? t.ongoing}`);
  return {
    text: [t.newsIntro, ...lines].join("\n"),
    links: mine.filter((n) => n.source_url).map((n) => ({ title: tr(n.source, lang), url: n.source_url })),
    context: { intent: "news" },
  };
}

/** Sites officiels et guides PDF (table resources). */
async function answerResources(db: SupabaseClient, lang: Lang, t: Texts): Promise<Answer> {
  const { data: res } = await db.from("resources").select("title, url").order("sort").limit(8);
  return {
    text: t.resIntro,
    links: (res ?? []).map((r) => ({ title: tr(r.title, lang), url: r.url })),
    context: { intent: "resources" },
  };
}

/** Dernier résultat du test RIASEC de l'étudiant. */
async function answerRiasec(db: SupabaseClient, lang: Lang, t: Texts): Promise<Answer> {
  const { data: attempt } = await db
    .from("riasec_attempts")
    .select("code, recommendations")
    .order("created_at", { ascending: false })
    .limit(1)
    .maybeSingle();
  if (!attempt) return { text: t.riasecNone, links: [], context: { intent: "riasec" } };
  const domains = (attempt.recommendations?.domains ?? []).map((d: any) => `• ${tr(d.name, lang)}`);
  return { text: [t.riasecIntro(attempt.code), ...domains].join("\n"), links: [], context: { intent: "riasec" } };
}

/**
 * Mots de la question → mot présent dans les conseils
 * (« étudier » trouve le conseil « Réviser malin », « dormir » celui sur le sommeil…).
 */
const TIP_SYNONYMS: Record<string, string> = {
  etudier: "reviser", etude: "reviser", apprendre: "reviser", memoriser: "reviser", retenir: "reviser",
  memoire: "reviser", examen: "reviser", examens: "reviser", methode: "reviser", revision: "reviser", revisions: "reviser",
  concentrer: "pomodoro", concentration: "pomodoro", procrastination: "pomodoro", organiser: "pomodoro", planning: "pomodoro",
  dormir: "sommeil", dors: "sommeil", insomnie: "sommeil", angoisse: "stress", anxiete: "stress", peur: "stress", stresse: "stress", deprime: "mentale",
  fatigue: "epuisement", epuise: "epuisement", argent: "budget", economiser: "budget", depenses: "budget", manger: "budget", courses: "budget",
  "نقرا": "راجع", "قرايه": "راجع", "نراجع": "راجع", "مراجعه": "راجع", "نرقد": "نوم", "خايف": "توتر", "ستراس": "توتر",
  "تعبان": "تعب", "فلوس": "ميزانيه", "مصروف": "ميزانيه", "نركز": "تركيز", "سيفي": "cv", "ستاج": "stage",
};

/** Mots trop courants pour chercher un conseil (« je dois », « pas cher »…). */
const TIP_STOP = new Set(["dois", "doit", "faut", "faire", "fais", "pas", "plus", "tres", "peux", "peut", "etre", "avoir",
  "suis", "mal", "cher", "chere", "quand", "pourquoi", "cycle", "annee", "كيفاش", "نعمل", "لازم", "برشا"]);
/** Mots courts qui comptent quand même. */
const TIP_SHORT = new Set(["cv", "lmd", "نوم", "تعب"]);

/** Conseils de l'app (table articles) qui répondent à la question, pour le niveau de l'étudiant. */
async function answerTips(
  db: SupabaseClient, u: Understanding, lang: Lang, t: Texts, status: string, strict: boolean,
): Promise<Answer | null> {
  const { data: rows } = await db.from("articles").select("id, emoji, title, intro, sections, levels, blocks");
  const all = rows ?? [];
  const mine = all.filter((a) => !status || (a.levels ?? []).includes(status));
  const pool = mine.length ? mine : all;
  const words = [...new Set(u.tokens.filter((w) => !STOPWORDS.has(w) && !TIP_STOP.has(w)).flatMap((w) => [w, TIP_SYNONYMS[w] ?? w]))]
    .filter((w) => w.length >= 4 || TIP_SHORT.has(w));

  const rank = (list: any[], onlyStrong: boolean) => list.map((a) => {
    const title = tokenize(`${tr(a.title, "fr")} ${tr(a.title, "ar")}`);
    // Outils, vidéos et tests du conseil : ils comptent plus que le texte.
    const extras = tokenize((a.blocks ?? []).map((b: any) =>
      b.type === "tool" ? b.tool : typeof b.title === "string" ? b.title : `${tr(b.title, "fr")} ${tr(b.title, "ar")}`).join(" "));
    const body = tokenize([tr(a.intro, "fr"), tr(a.intro, "ar"),
      ...(a.sections ?? []).flatMap((s: any) => [tr(s.heading, "fr"), tr(s.heading, "ar"), tr(s.body, "fr"), tr(s.body, "ar")])].join(" "));
    let score = 0;
    let strong = 0; // points venus du titre, des vidéos ou des outils (pas du texte)
    for (const w of words) {
      if (title.some((x) => similar(w, x))) strong += 3;
      else if (extras.some((x) => similar(w, x))) strong += 2;
      else if (body.some((x) => similar(w, x))) score += 1;
    }
    return { a, score: score + strong, strong };
  }).filter((x) => (onlyStrong ? x.strong >= 2 : x.score >= 2)).sort((x, y) => y.score - x.score);
  // D'abord les conseils de son niveau, sinon ceux des autres niveaux (seulement si ça correspond vraiment).
  let scored = rank(pool, strict);
  if (!scored.length) scored = rank(all, true);

  const video = (a: any) => (a.blocks ?? []).find((b: any) => b.type === "video");
  const short = (text: string) => {
    const first = text.split("\n")[0];
    return first.length <= 160 ? first : first.slice(0, first.lastIndexOf(" ", 157)) + "…";
  };
  const line = (a: any) => `• ${a.emoji ?? "💡"} ${tr(a.title, lang)} : ${short(tr(a.intro, lang))}`;
  const linksOf = (list: any[]) => list.map(video).filter(Boolean)
    .map((v: any) => ({ title: `▶ ${v.title}`, url: `https://www.youtube.com/watch?v=${v.youtube}` }));

  if (scored.length) {
    const best = scored.filter((x) => x.score >= scored[0].score * 0.6).slice(0, 2).map((x) => x.a);
    return { text: [t.tipsIntro, ...best.map(line), "", t.tipsOpen].join("\n"), links: linksOf(best), context: { intent: "tips" } };
  }
  if (strict) return null;
  const list = pool.slice(0, 6);
  return {
    text: [t.tipsList, ...list.map((a) => `• ${a.emoji ?? "💡"} ${tr(a.title, lang)}`), "", t.tipsOpen].join("\n"),
    links: [],
    context: { intent: "tips" },
  };
}

/** Les derniers messages de l'étudiant et du chatbot (pour que l'IA suive la conversation). */
async function history(db: SupabaseClient): Promise<{ role: string; text: string }[]> {
  const { data } = await db.from("chat_messages").select("role, text")
    .order("created_at", { ascending: false }).order("id", { ascending: false }).limit(6);
  return (data ?? []).reverse();
}

// ---------------------------------------------------------------------
// Point d'entrée
// ---------------------------------------------------------------------
Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return reply("ok");
  if (req.method !== "POST") return reply({ error: "POST seulement" }, 405);

  // Client Supabase avec le jeton de l'étudiant : les règles RLS s'appliquent.
  const db = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_ANON_KEY")!, {
    global: { headers: { Authorization: req.headers.get("Authorization") ?? "" } },
  });
  const { data: { user } } = await db.auth.getUser();
  if (!user) return reply({ error: "Connexion requise" }, 401);

  let message = "";
  let lang: Lang = "fr";
  try {
    const body = await req.json();
    message = String(body.message ?? "").trim().slice(0, 500);
    lang = body.lang === "ar" ? "ar" : "fr";
  } catch {
    return reply({ error: "Corps JSON invalide" }, 400);
  }
  if (!message) return reply({ error: "Message vide" }, 400);
  const t = TXT[lang];

  // Profil scolaire, contexte du message précédent et données d'orientation.
  const [{ data: row }, { data: last }, data] = await Promise.all([
    db.from("profiles").select("status, profile").eq("id", user.id).maybeSingle(),
    db.from("chat_messages").select("context").eq("role", "bot")
      .order("created_at", { ascending: false }).order("id", { ascending: false }).limit(1).maybeSingle(),
    loadOrientation(db),
  ]);
  const profile = row ? { ...row.profile, status: row.status } : null;
  const prev = (last?.context ?? null) as Context | null;

  // 1. Comprendre la question (nlp.ts).
  const u = understand(message);
  const searchable = data.specs.map((s) => ({
    id: s.id,
    institutionId: s.institution_id,
    text: [tr(s.name, "fr"), tr(s.name, "ar"), tr(s.institutions?.name, "fr"), tr(s.institutions?.name, "ar"),
      tr(s.institutions?.city, "fr"), tr(s.institutions?.city, "ar")].join(" "),
  }));
  let found = findSpecialties(u, searchable, data.aliases);
  let intent = chooseIntent(u, found, prev);
  // Une question de la base de connaissances bien reconnue (« concours de réorientation »,
  // « prépa ou licence »…) passe avant les actualités, les sites ou les conseils.
  // Une suggestion touchée (question type exacte) va toujours à sa réponse.
  const faqScore = rankFaq(u)[0]?.score ?? 0;
  // Question générale (pas d'école précise ni de chiffre demandé) : la base de connaissances répond.
  //   « je veux changer de filière », « comment se passe l'orientation » → pas de calcul de chances ;
  //   « études de médecine », « comptabilité » (sans « score », « rang »…) → l'explication, pas les chiffres.
  const noNumberAsked = !u.qtype || (u.qtype === "list" && !found.length);
  const generalQuestion =
    (intent === "orientation" && noNumberAsked && (!found.length || !(u.intentHits.orientation ?? 0))) ||
    (intent === "documents" && !u.doc);
  // (Pour les conseils, il faut une correspondance forte : « stressé avant le concours » reste un conseil.)
  if (faqScore >= 100 || (faqScore >= 3 && (generalQuestion || ["news", "resources", "help", "greeting"].includes(intent))) ||
    (intent === "tips" && (faqScore >= 6 || (faqScore >= 3 && !u.exactIntents.has("tips"))))) {
    intent = "knowledge";
  }

  // 2. Mémoire : compléter avec ce dont on parlait juste avant.
  let qtype = u.qtype;
  if (intent === "orientation" && prev?.intent === "orientation") {
    if (found.length === 0 && prev.specialties?.length && (u.qtype || u.track || u.section)) found = prev.specialties;
    if (!qtype && found.length && prev.qtype) qtype = prev.qtype;
  }
  const docId = u.doc ?? (intent === "documents" && prev?.intent === "documents" ? prev.doc : undefined);

  // 3. Répondre.
  let answer: Answer;
  switch (intent) {
    case "documents":
      answer = await answerDocuments(db, docId, lang, t);
      break;
    case "orientation":
      answer = answerOrientation(u, lang, t, profile, data, found, qtype);
      break;
    case "news":
      answer = await answerNews(db, lang, t, row?.status ?? "");
      break;
    case "resources":
      answer = await answerResources(db, lang, t);
      break;
    case "riasec":
      answer = await answerRiasec(db, lang, t);
      break;
    case "tips":
      answer = (await answerTips(db, u, lang, t, row?.status ?? "", false))!;
      break;
    case "about":
      answer = { text: t.about, links: [], context: { intent } };
      break;
    case "thanks":
      answer = { text: t.thanks, links: [], context: prev ?? {} };
      break;
    case "greeting":
      answer = { text: t.hello, links: [], context: { intent } };
      break;
    default: {
      // Question de connaissance, ou question que les règles ne reconnaissent pas :
      // 1) nos données (base de connaissances, domaines, sections, FAQ)  2) un conseil de l'app
      // 3) sinon, les questions les plus proches en boutons (jamais un simple « pas compris »).
      const status = row?.status ?? "";
      const knowledge = await loadKnowledge(db);
      const fromData = answerFromData(u, lang, t, status, knowledge, data.specs);
      // Un conseil de l'app seulement si la question parle de conseils (réviser, stress…) ou n'a pas été reconnue.
      const askTips = intent !== "knowledge" || (u.intentHits.tips ?? 0) > 0;
      const tip = fromData || !askTips ? null : await answerTips(db, u, lang, t, status, true);
      answer = fromData ?? tip ?? suggestions(u, lang, t, status);
    }
  }
  const chips = answer.context.intent === "help" && answer.chips?.length
    ? answer.chips
    : answer.chips?.length ? [...answer.chips, ...t.chips.slice(1, 3)] : t.chips;

  // 4. Enregistrer la question et la réponse dans l'historique de l'étudiant.
  const { error } = await db.from("chat_messages").insert([
    { user_id: user.id, role: "user", text: message, links: [], chips: [] },
    { user_id: user.id, role: "bot", text: answer.text, links: answer.links, chips, context: answer.context },
  ]);
  if (error) return reply({ error: error.message }, 500);

  return reply({ reply_text: answer.text, links: answer.links, suggested_chips: chips });
});
