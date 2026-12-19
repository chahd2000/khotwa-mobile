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
import { Alias, findSpecialties, understand, Understanding } from "./nlp.ts";
import { Answer, answerOrientation, Context, Lang, OrientationData, tr } from "./orientation.ts";
import { Texts, TXT } from "./texts.ts";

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
const ORDER = ["documents", "orientation", "news", "resources", "riasec", "greeting"];

function chooseIntent(u: Understanding, foundSpecs: string[], prev: Context | null): string {
  const score: Record<string, number> = { ...u.intentHits };
  // Une école trouvée ou un type de question (« rang », « chances »…) → orientation.
  score.orientation = (score.orientation ?? 0) + (foundSpecs.length ? 2 : 0) + (u.qtype ? 1 : 0);
  // « et en PC ? » juste après une question d'orientation.
  if ((u.track || u.section) && prev?.intent === "orientation") score.orientation += 1;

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

/** Toutes les données d'orientation dont on a besoin, lues en une fois. */
async function loadOrientation(db: SupabaseClient): Promise<OrientationData & { aliases: Alias[] }> {
  const [specs, sections, regions, aliases] = await Promise.all([
    db.from("specialties").select(
      "id, target, name, geo_bonus, institution_id, institutions(name, city, region_group), " +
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
  const intent = chooseIntent(u, found, prev);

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
    case "greeting":
      answer = { text: t.hello, links: [], context: { intent } };
      break;
    default:
      answer = { text: t.help, links: [], context: prev ?? {} };
  }
  const chips = answer.chips?.length ? [...answer.chips, ...t.chips.slice(1, 3)] : t.chips;

  // 4. Enregistrer la question et la réponse dans l'historique de l'étudiant.
  const { error } = await db.from("chat_messages").insert([
    { user_id: user.id, role: "user", text: message, links: [], chips: [] },
    { user_id: user.id, role: "bot", text: answer.text, links: answer.links, chips, context: answer.context },
  ]);
  if (error) return reply({ error: error.message }, 500);

  return reply({ reply_text: answer.text, links: answer.links, suggested_chips: chips });
});
