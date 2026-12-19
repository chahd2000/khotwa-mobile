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
import { Alias, rankSpecialties, understand, Understanding } from "./nlp.ts";

type Lang = "fr" | "ar";
type L10n = { ar?: string; fr?: string } | string | null;
type Link = { title: string; url: string };
/** Ce dont on parlait au message précédent. */
type Context = { intent?: string; qtype?: string; specialties?: string[]; doc?: number };
type Answer = { text: string; links: Link[]; chips?: string[]; context: Context };

const CORS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};
function reply(body: unknown, status = 200): Response {
  if (status >= 400) console.error(`khotwa-chat ${status}`, JSON.stringify(body));
  return new Response(JSON.stringify(body), { status, headers: { ...CORS, "Content-Type": "application/json" } });
}

/** Texte d'un champ {"ar","fr"} dans la langue voulue. */
function tr(value: L10n, lang: Lang): string {
  if (value == null) return "";
  if (typeof value === "string") return value;
  return value[lang] ?? value.fr ?? value.ar ?? "";
}

// ---------------------------------------------------------------------
// Phrases du chatbot dans les deux langues
// ---------------------------------------------------------------------
const TXT = {
  fr: {
    hello: "Salut ! Je suis l'assistant de Khotwa. Pose-moi une question sur tes papiers, ton orientation, les actualités ou les sites officiels.",
    help: "Je n'ai pas bien compris. Essaie par exemple : « dernier rang EPT », « mes chances en médecine », « papiers passeport » ou « dernières actualités ».",
    docsList: "Voici les démarches que je connais. Écris par exemple « papiers bourse » ou « passeport » :",
    docPapers: "Pièces à préparer :",
    source: "Source officielle",
    noProfile: "Je n'ai pas ton profil scolaire. Complète-le dans Profil → Mon profil scolaire, puis réessaie.",
    which: "De quelle école ou spécialité parles-tu ? Exemple : « dernier rang EPT » ou « score médecine Tunis ».",
    more: (n: number) => `… et ${n} autre(s). Précise l'école ou la ville pour affiner.`,
    thresholdPrepa: (y: number) => `Rang du dernier admis au concours (${y}) :`,
    thresholdBac: (y: number) => `Score du dernier orienté (${y}) :`,
    seatsTitle: "Nombre de places :",
    noSeats: "pas d'info",
    formulaTitle: "Calcul du score :",
    formulaPrepa: "admission selon le rang au concours national d'entrée aux écoles d'ingénieurs",
    locationTitle: "Où se trouve l'établissement :",
    chancesTitle: "Tes chances, comparées au dernier admis :",
    yourScore: "ton score",
    yourRank: "ton rang",
    last: "dernier",
    afterPrepa: "cette école se fait après la prépa, avec le rang au concours",
    notForPrepa: "cette spécialité se demande après le Bac, pas après la prépa",
    overviewBac: (fg: string, sec: string) => `Avec ton FG de ${fg} (${sec}), tes meilleures options :`,
    overviewPrepa: (rank: number, track: string) => `Avec ton rang ${rank} en ${track}, tes meilleures options :`,
    estimate: "Estimations à partir des chiffres de l'an dernier, pas des promesses.",
    chances: { sure: "Sûr", probable: "Probable", uncertain: "Incertain", unlikely: "Peu probable" },
    newsIntro: "Les dernières actualités utiles pour toi :",
    deadline: "date limite",
    ongoing: "selon le calendrier officiel",
    noNews: "Il n'y a pas d'actualité pour ton profil en ce moment.",
    resIntro: "Les sites et guides officiels à garder sous la main :",
    riasecNone: "Tu n'as pas encore fait le test RIASEC. Lance-le depuis l'accueil : 30 affirmations, 5 minutes.",
    riasecIntro: (code: string) => `Ton code RIASEC est ${code}. Les domaines qui te correspondent :`,
    chipChances: (x: string) => `Mes chances à ${x}`,
    chipRank: (x: string) => `Dernier score ${x}`,
    chipWhere: (x: string) => `Où se trouve ${x} ?`,
    chipSeats: (x: string) => `Places ${x}`,
    chipPapers: (x: string) => `Papiers ${x}`,
    chips: ["Papiers bourse", "Dernières actualités", "Spécialités pour mon score", "Sites officiels", "Mon profil RIASEC"],
  },
  ar: {
    hello: "عسلامة! أنا المساعد متاع خطوة. اسألني على أوراقك، التوجيه، الأخبار ولا المواقع الرسمية.",
    help: "ما فهمتكش مليح. جرّب مثلا: «آخر ترتيب EPT»، «حظوظي في الطب»، «أوراق جواز السفر» ولا «آخر الأخبار».",
    docsList: "هاذي الإجراءات اللي نعرفها. اكتب مثلا «أوراق المنحة» ولا «جواز السفر»:",
    docPapers: "الأوراق اللي لازم تحضّرها:",
    source: "المصدر الرسمي",
    noProfile: "ما عنديش الملف الدراسي متاعك. عمّرو في البروفيل ← ملفي الدراسي، وعاود.",
    which: "على أنا مدرسة ولا اختصاص تحكي؟ مثلا: «آخر ترتيب EPT» ولا «سكور الطب تونس».",
    more: (n: number) => `… و${n} أخرين. حدّد المدرسة ولا المدينة.`,
    thresholdPrepa: (y: number) => `ترتيب آخر واحد تقبل في المناظرة (${y}):`,
    thresholdBac: (y: number) => `سكور آخر موجّه (${y}):`,
    seatsTitle: "عدد البلايص:",
    noSeats: "ما فماش معلومة",
    formulaTitle: "كيفاش يتحسب السكور:",
    formulaPrepa: "القبول حسب الترتيب في المناظرة الوطنية للدخول لمدارس المهندسين",
    locationTitle: "وين تلقى المؤسسة:",
    chancesTitle: "حظوظك، مقارنة بآخر واحد تقبل:",
    yourScore: "السكور متاعك",
    yourRank: "الترتيب متاعك",
    last: "آخر واحد",
    afterPrepa: "المدرسة هاذي تدخلها بعد التحضيري، بالترتيب في المناظرة",
    notForPrepa: "الاختصاص هذا يتطلب بعد الباك، موش بعد التحضيري",
    overviewBac: (fg: string, sec: string) => `بالـFG متاعك ${fg} (${sec})، أحسن اختياراتك:`,
    overviewPrepa: (rank: number, track: string) => `بالترتيب متاعك ${rank} في ${track}، أحسن اختياراتك:`,
    estimate: "هاذي تقديرات على حساب أرقام العام اللي فات، موش وعود.",
    chances: { sure: "مضمون", probable: "محتمل", uncertain: "غير مؤكد", unlikely: "صعيب" },
    newsIntro: "آخر الأخبار اللي تهمّك:",
    deadline: "آخر أجل",
    ongoing: "حسب الرزنامة الرسمية",
    noNews: "ما فماش أخبار لملفك توّا.",
    resIntro: "المواقع والأدلة الرسمية اللي لازمك:",
    riasecNone: "مازلت ما عملتش اختبار RIASEC. ابداه من الصفحة الرئيسية: 30 جملة، 5 دقايق.",
    riasecIntro: (code: string) => `الكود RIASEC متاعك هو ${code}. الميادين اللي تناسبك:`,
    chipChances: (x: string) => `حظوظي في ${x}`,
    chipRank: (x: string) => `آخر سكور ${x}`,
    chipWhere: (x: string) => `وين ${x}؟`,
    chipSeats: (x: string) => `بلايص ${x}`,
    chipPapers: (x: string) => `أوراق ${x}`,
    chips: ["أوراق المنحة", "آخر الأخبار", "الاختصاصات حسب السكور متاعي", "المواقع الرسمية", "الكود RIASEC متاعي"],
  },
};
type Texts = (typeof TXT)["fr"];
type ChanceKey = keyof Texts["chances"];

// ---------------------------------------------------------------------
// ÉTAPE A : choisir le sujet de la question
// ---------------------------------------------------------------------
const ORDER = ["documents", "orientation", "news", "resources", "riasec", "greeting"];

export function chooseIntent(u: Understanding, foundSpecs: string[], prev: Context | null): string {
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
async function loadOrientation(db: SupabaseClient) {
  const [specs, sections, aliases] = await Promise.all([
    db.from("specialties").select(
      "id, target, name, geo_bonus, institution_id, institutions(name, city, region_group), " +
        "admission_criteria(year, section, track, min_score, max_rank, seats, formula, extra_coefficients)",
    ),
    db.from("bac_sections").select("id, enum_code, name, coefficients"),
    db.from("chat_aliases").select("alias, kind, ref"),
  ]);
  return {
    specs: (specs.data ?? []) as any[],
    sections: (sections.data ?? []) as any[],
    aliases: (aliases.data ?? []) as Alias[],
  };
}
type OrientationData = Awaited<ReturnType<typeof loadOrientation>>;

/** Nom affiché : « EPT », « Médecine — Fac. Médecine Tunis ». */
function label(s: any, lang: Lang): string {
  if (s.target === "PREPA") return tr(s.name, lang);
  return `${tr(s.name, lang)} — ${tr(s.institutions?.name, lang)}`;
}

/** Critères de l'année la plus récente. */
function latest(criteria: any[]): any[] {
  const year = Math.max(0, ...criteria.map((c) => c.year));
  return criteria.filter((c) => c.year === year);
}

/** Chances de l'étudiant pour une spécialité (null si on ne peut pas calculer). */
function chanceFor(s: any, profile: any, data: OrientationData, region: string | null) {
  const crit = latest(s.admission_criteria ?? []);
  if (profile.status === "PREPA") {
    const rank = Number(profile.rank);
    const c = crit.find((c) => c.track === profile.track);
    if (!rank || !c?.max_rank) return null;
    const ratio = rank / c.max_rank; // < 1 : mieux classé que le dernier admis
    const chance: ChanceKey = ratio <= 0.8 ? "sure" : ratio <= 1 ? "probable" : ratio <= 1.15 ? "uncertain" : "unlikely";
    return { chance, mine: String(rank), last: String(c.max_rank), margin: -ratio };
  }
  const section = data.sections.find((x) => x.enum_code === profile.section);
  const c = crit.find((c) => c.section === section?.id);
  if (!section || !c?.min_score) return null;
  const grades: Record<string, number> = {};
  for (const g of profile.grades ?? []) grades[g.subject] = Number(g.grade);
  // FG = somme (note × coefficient de la section), puis les coefficients en plus de la spécialité.
  let score = Number(profile.fg) ||
    Object.entries(section.coefficients as Record<string, number>).reduce((sum, [k, coef]) => sum + (grades[k] ?? 0) * coef, 0);
  for (const [k, coef] of Object.entries(c.extra_coefficients ?? {})) score += (grades[k] ?? 0) * Number(coef);
  // Bonus géographique de 7 % si l'établissement est dans la région de l'étudiant.
  if (s.geo_bonus && region && region === s.institutions?.region_group) score *= 1.07;
  const diff = score - Number(c.min_score);
  const chance: ChanceKey = diff >= 8 ? "sure" : diff >= 2 ? "probable" : diff >= -4 ? "uncertain" : "unlikely";
  return { chance, mine: score.toFixed(2), last: String(c.min_score), margin: diff };
}

/** Questions d'orientation : dernier rang/score, chances, lieu, places, formule. */
async function answerOrientation(
  db: SupabaseClient, u: Understanding, lang: Lang, t: Texts, profile: any,
  data: OrientationData, specIds: string[], qtype: string | undefined,
): Promise<Answer> {
  const isPrepaStudent = profile?.status === "PREPA";
  const myTarget = isPrepaStudent ? "PREPA" : "BAC";
  const sectionName = (id: string) => tr(data.sections.find((x) => x.id === id)?.name, lang);
  const { data: reg } = await db.from("regions").select("group_code").eq("id", profile?.region ?? "").maybeSingle();
  const region = reg?.group_code ?? null;

  // --- Aucune école précise : vue d'ensemble selon le profil de l'étudiant.
  if (specIds.length === 0) {
    if (qtype && qtype !== "chances") return { text: t.which, links: [], context: { intent: "orientation", qtype } };
    if (!profile) return { text: t.noProfile, links: [], context: { intent: "orientation" } };
    const rows = data.specs
      .filter((s) => s.target === myTarget)
      .map((s) => ({ s, r: chanceFor(s, profile, data, region) }))
      .filter((x) => x.r)
      .sort((a, b) => b.r!.margin - a.r!.margin)
      .slice(0, 6);
    if (rows.length === 0) return { text: t.noProfile, links: [], context: { intent: "orientation" } };
    const sec = data.sections.find((x) => x.enum_code === profile.section);
    const intro = isPrepaStudent
      ? t.overviewPrepa(Number(profile.rank), profile.track)
      : t.overviewBac(String(profile.fg), tr(sec?.name, lang));
    return {
      text: [intro, ...rows.map((x) => `• ${label(x.s, lang)} : ${t.chances[x.r!.chance]}`), "", t.estimate].join("\n"),
      links: [{ title: "orientation.tn", url: "https://www.orientation.tn" }],
      context: { intent: "orientation", qtype: "chances" },
    };
  }

  // --- Une ou plusieurs écoles précises.
  const all = data.specs.filter((s) => specIds.includes(s.id));
  const specs = all.slice(0, 6);
  const type = qtype ?? "threshold";
  const lines: string[] = [];
  const year = Math.max(0, ...specs.flatMap((s) => (s.admission_criteria ?? []).map((c: any) => c.year)));
  // Section du Bac : celle de la question, sinon celle du profil.
  const mySection = u.section ?? data.sections.find((x) => x.enum_code === profile?.section)?.id;
  const forSection = (crit: any[]) =>
    mySection && crit.some((c) => c.section === mySection) ? crit.filter((c) => c.section === mySection) : crit;

  if (type === "threshold" || type === "seats") {
    const prepa = specs.filter((s) => s.target === "PREPA");
    const bac = specs.filter((s) => s.target === "BAC");
    const value = (c: any, v: unknown) => (type === "seats" ? (c.seats ?? t.noSeats) : v);
    if (type === "seats") lines.push(t.seatsTitle);
    if (prepa.length && type === "threshold") lines.push(t.thresholdPrepa(year));
    for (const s of prepa) {
      const crit = latest(s.admission_criteria ?? []).filter((c) => !u.track || c.track === u.track)
        .sort((a, b) => a.track.localeCompare(b.track));
      lines.push(`• ${label(s, lang)} : ${crit.map((c) => `${c.track} ${value(c, c.max_rank)}`).join(" · ") || t.noSeats}`);
    }
    if (bac.length && type === "threshold") lines.push(t.thresholdBac(year));
    for (const s of bac) {
      const crit = forSection(latest(s.admission_criteria ?? []));
      lines.push(`• ${label(s, lang)} : ${crit.map((c) => `${sectionName(c.section)} ${value(c, c.min_score)}`).join(" · ")}`);
    }
    // Si l'étudiant a un profil, on ajoute ses chances (seulement pour 1 à 3 écoles).
    if (type === "threshold" && profile && specs.length <= 3) {
      const mine = specs.filter((s) => s.target === myTarget)
        .map((s) => ({ s, r: chanceFor(s, profile, data, region) }))
        .filter((x) => x.r);
      if (mine.length) lines.push("");
      for (const { s, r } of mine) {
        lines.push(`${tr(s.name, lang)} → ${isPrepaStudent ? t.yourRank : t.yourScore} ${r!.mine} : ${t.chances[r!.chance]}`);
      }
    }
  } else if (type === "chances") {
    if (!profile) return { text: t.noProfile, links: [], context: { intent: "orientation", qtype: type, specialties: specIds } };
    lines.push(t.chancesTitle);
    for (const s of specs) {
      if (s.target !== myTarget) {
        lines.push(`• ${label(s, lang)} : ${isPrepaStudent ? t.notForPrepa : t.afterPrepa}`);
        continue;
      }
      const r = chanceFor(s, profile, data, region);
      if (!r) continue;
      lines.push(`• ${label(s, lang)} : ${t.chances[r.chance]} (${isPrepaStudent ? t.yourRank : t.yourScore} ${r.mine} / ${t.last} ${r.last})`);
    }
    lines.push("", t.estimate);
  } else if (type === "location") {
    lines.push(t.locationTitle);
    const seen = new Set<string>();
    for (const s of all) {
      if (seen.has(s.institution_id)) continue;
      seen.add(s.institution_id);
      lines.push(`• ${tr(s.institutions?.name, lang)} : ${tr(s.institutions?.city, lang)}`);
    }
  } else if (type === "formula") {
    lines.push(t.formulaTitle);
    for (const s of specs) {
      if (s.target === "PREPA") {
        lines.push(`• ${label(s, lang)} : ${t.formulaPrepa}`);
        continue;
      }
      const formulas = [...new Set(forSection(latest(s.admission_criteria ?? [])).map((c) => c.formula).filter(Boolean))];
      lines.push(`• ${label(s, lang)} : ${formulas.join(" | ")}`);
    }
  }
  if (type !== "location" && all.length > specs.length) lines.push(t.more(all.length - specs.length));
  if (type === "threshold" || type === "seats") lines.push("", t.estimate);

  // Questions rapides adaptées à l'école dont on parle.
  const name = tr(specs[0].name, lang);
  const chips = [
    type !== "chances" ? t.chipChances(name) : t.chipRank(name),
    type !== "location" ? t.chipWhere(name) : t.chipRank(name),
    type !== "seats" ? t.chipSeats(name) : t.chipChances(name),
  ];
  return {
    text: lines.join("\n"),
    links: specs.some((s) => s.target === "BAC") ? [{ title: "orientation.tn", url: "https://www.orientation.tn" }] : [],
    chips,
    context: { intent: "orientation", qtype: type, specialties: specIds },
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
  let found = rankSpecialties(u.searchTokens, searchable, data.aliases);
  // En dernier recours (« score licence math ») : les mots de section servent aussi à chercher.
  if (found.length === 0 && u.sectionTokens.length && (u.qtype || u.intentHits.orientation)) {
    found = rankSpecialties([...u.searchTokens, ...u.sectionTokens], searchable, data.aliases);
  }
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
      answer = await answerOrientation(db, u, lang, t, profile, data, found, qtype);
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
