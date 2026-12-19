// =====================================================================
// Khotwa · Fonction serveur « khotwa-chat » (le chatbot)
//
// Sans IA payante : la fonction repère le SUJET de la question avec des
// mots-clés (français, arabe, tunisien), puis va chercher la réponse dans
// nos tables de contenu (documents, spécialités, scores, actualités,
// ressources, résultat RIASEC).
//
// Appel depuis l'app : supabase.functions.invoke('khotwa-chat', { message, lang })
// Entrée  : { "message": "papiers bourse", "lang": "fr" }   (lang : "fr" ou "ar")
// Sortie  : { reply_text, links: [{ title, url }], suggested_chips: [...] }
// La question et la réponse sont enregistrées dans chat_messages.
// =====================================================================
import { createClient, SupabaseClient } from "npm:@supabase/supabase-js@2";

type Lang = "fr" | "ar";
type L10n = { ar?: string; fr?: string } | string | null;
type Link = { title: string; url: string };
type Answer = { text: string; links: Link[] };

const CORS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};
function reply(body: unknown, status = 200): Response {
  if (status >= 400) console.error(`khotwa-chat ${status}`, JSON.stringify(body));
  return new Response(JSON.stringify(body), { status, headers: { ...CORS, "Content-Type": "application/json" } });
}

// Texte d'un champ {"ar","fr"} dans la langue voulue.
function tr(value: L10n, lang: Lang): string {
  if (value == null) return "";
  if (typeof value === "string") return value;
  return value[lang] ?? value.fr ?? value.ar ?? "";
}

// Minuscules, sans accents : « Médecine » → « medecine ».
function normalize(text: string): string {
  return text.toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "").replace(/['’]/g, " ");
}
// Un mot-clé est-il dans le texte ? Les mots courts (« cin », « fg ») doivent
// être des mots entiers : sinon « médecine » contiendrait « cin ».
function matches(text: string, word: string): boolean {
  const w = normalize(word);
  if (w.length > 3) return text.includes(w);
  return new RegExp(`(^|[^\\p{L}])${w}($|[^\\p{L}])`, "u").test(text);
}
const has = (text: string, words: string[]) => words.some((w) => matches(text, w));

// ---------------------------------------------------------------------
// 1. Les sujets que le chatbot comprend, et leurs mots-clés.
//    Pour ajouter un mot, il suffit de l'écrire ici (en minuscules, sans accent).
// ---------------------------------------------------------------------
const INTENTS: { name: string; words: string[] }[] = [
  { name: "riasec", words: ["riasec", "holland", "mon profil", "personnalite", "ميولات", "اختبار"] },
  { name: "score", words: ["score", "fg", "chance", "admis", "orientation", "specialite", "filiere", "medecine", "informatique", "ingenieur", "droit", "gestion", "ihec", "insat", "enit", "ensi", "ept", "supcom", "prepa", "rang", "سكور", "معدل", "اختصاص", "شعبة", "حظوظ", "توجيه", "طب", "إعلامية", "هندسة", "قانون", "تصرف"] },
  { name: "documents", words: ["papier", "dossier", "document", "bourse", "cin", "carte d identite", "passeport", "passport", "cti", "foyer", "carnet", "inscription", "أوراق", "وثائق", "منحة", "بطاقة", "جواز", "باسبور", "مبيت", "دفتر", "ملف"] },
  { name: "news", words: ["actualite", "nouvelle", "news", "concours", "calendrier", "date limite", "delai", "militaire", "academie", "douane", "أخبار", "مناظرة", "آجال", "عسكرية", "ديوانة"] },
  { name: "resources", words: ["site", "lien", "ressource", "portail", "guide", "pdf", "officiel", "موقع", "رابط", "دليل", "مواقع"] },
  { name: "greeting", words: ["bonjour", "salut", "salam", "aslema", "hello", "bonsoir", "عسلامة", "السلام", "مرحبا", "أهلا"] },
];

function detectIntent(text: string): string {
  let best = "help";
  let bestHits = 0;
  for (const intent of INTENTS) {
    const hits = intent.words.filter((w) => matches(text, w)).length;
    if (hits > bestHits) {
      best = intent.name;
      bestHits = hits;
    }
  }
  return best;
}

// Mots-clés de chaque démarche (id de la table document_categories).
const DOCUMENT_WORDS: Record<number, string[]> = {
  1: ["cin", "carte d identite", "بطاقة التعريف", "بطاقة"],
  2: ["passeport", "passport", "جواز", "باسبور"],
  3: ["cti", "carte technologique", "paiement en ligne"],
  4: ["bourse", "منحة", "المنحة"],
  5: ["foyer", "logement", "مبيت", "سكن"],
  6: ["carnet", "soins", "amen", "دفتر", "أمان"],
};

// Mots-clés des grandes familles de spécialités (cherchés dans le nom).
const FIELD_WORDS: string[][] = [
  ["medecine", "medecin", "طب"],
  ["informatique", "info", "إعلامية", "computer"],
  ["gestion", "comptab", "ihec", "commerce", "تصرف", "محاسبة"],
  ["droit", "قانون"],
  ["prepa", "ipeit", "ipeiem", "تحضيري"],
  ["anglais", "arabe", "langue", "إنقليزية", "عربية"],
  ["psycho", "sociologie", "علم النفس", "علم الاجتماع"],
  ["math", "physique", "رياضيات", "فيزياء"],
  ["genie", "electrique", "mecanique", "civil", "telecom", "هندسة"],
];

// ---------------------------------------------------------------------
// 2. Phrases du chatbot dans les deux langues.
// ---------------------------------------------------------------------
const TXT = {
  fr: {
    hello: "Salut ! Je suis l'assistant de Khotwa. Pose-moi une question sur tes papiers, ton orientation, les actualités ou les sites officiels.",
    help: "Je n'ai pas bien compris. Je peux t'aider sur ces sujets :",
    docsList: "Voici les démarches que je connais. Écris par exemple « papiers bourse » ou « passeport » :",
    docPapers: "Pièces à préparer :",
    source: "Source officielle",
    noProfile: "Je n'ai pas ton profil scolaire. Complète-le dans Profil → Mon profil scolaire, puis réessaie.",
    bacIntro: (fg: string, section: string) => `Avec ton FG de ${fg} (${section}), voici tes chances, comparées aux derniers orientés :`,
    prepaIntro: (rank: number, track: string) => `Avec ton rang ${rank} en ${track}, voici tes chances, comparées aux derniers admis :`,
    noMatch: "Je n'ai pas trouvé de spécialité correspondante dans notre base.",
    estimate: "Ce sont des estimations à partir des chiffres de l'an dernier, pas des promesses.",
    chances: { sure: "Sûr", probable: "Probable", uncertain: "Incertain", unlikely: "Peu probable" },
    newsIntro: "Les dernières actualités utiles pour toi :",
    deadline: "date limite",
    ongoing: "selon le calendrier officiel",
    noNews: "Il n'y a pas d'actualité pour ton profil en ce moment.",
    resIntro: "Les sites et guides officiels à garder sous la main :",
    riasecNone: "Tu n'as pas encore fait le test RIASEC. Lance-le depuis l'accueil : 30 affirmations, 5 minutes.",
    riasecIntro: (code: string) => `Ton code RIASEC est ${code}. Les domaines qui te correspondent :`,
    chips: ["Papiers bourse", "Dernières actualités", "Spécialités pour mon score", "Sites officiels", "Mon profil RIASEC"],
  },
  ar: {
    hello: "عسلامة! أنا المساعد متاع خطوة. اسألني على أوراقك، التوجيه، الأخبار ولا المواقع الرسمية.",
    help: "ما فهمتكش مليح. نجم نعاونك في المواضيع هاذي:",
    docsList: "هاذي الإجراءات اللي نعرفها. اكتب مثلا «أوراق المنحة» ولا «جواز السفر»:",
    docPapers: "الأوراق اللي لازم تحضّرها:",
    source: "المصدر الرسمي",
    noProfile: "ما عنديش الملف الدراسي متاعك. عمّرو في البروفيل ← ملفي الدراسي، وعاود.",
    bacIntro: (fg: string, section: string) => `بالـFG متاعك ${fg} (${section})، هاذي حظوظك مقارنة بآخر الموجّهين:`,
    prepaIntro: (rank: number, track: string) => `بالترتيب متاعك ${rank} في ${track}، هاذي حظوظك مقارنة بآخر المقبولين:`,
    noMatch: "ما لقيتش اختصاص يناسب في القاعدة متاعنا.",
    estimate: "هاذي تقديرات على حساب أرقام العام اللي فات، موش وعود.",
    chances: { sure: "مضمون", probable: "محتمل", uncertain: "غير مؤكد", unlikely: "صعيب" },
    newsIntro: "آخر الأخبار اللي تهمّك:",
    deadline: "آخر أجل",
    ongoing: "حسب الرزنامة الرسمية",
    noNews: "ما فماش أخبار لملفك توّا.",
    resIntro: "المواقع والأدلة الرسمية اللي لازمك:",
    riasecNone: "مازلت ما عملتش اختبار RIASEC. ابداه من الصفحة الرئيسية: 30 جملة، 5 دقايق.",
    riasecIntro: (code: string) => `الكود RIASEC متاعك هو ${code}. الميادين اللي تناسبك:`,
    chips: ["أوراق المنحة", "آخر الأخبار", "الاختصاصات حسب السكور متاعي", "المواقع الرسمية", "الكود RIASEC متاعي"],
  },
};
type Texts = (typeof TXT)["fr"];

// ---------------------------------------------------------------------
// 3. Une fonction par sujet : chacune interroge la base et prépare la réponse.
// ---------------------------------------------------------------------

/** Papiers d'une démarche (CIN, passeport, bourse…). */
async function answerDocuments(db: SupabaseClient, text: string, lang: Lang, t: Texts): Promise<Answer> {
  const { data: docs } = await db
    .from("document_categories")
    .select("id, name, admin_info, required_papers(label, sort)")
    .order("sort");
  const wanted = Object.entries(DOCUMENT_WORDS).find(([, words]) => has(text, words));
  const doc = wanted ? docs?.find((d) => d.id === Number(wanted[0])) : undefined;

  if (!doc) {
    return { text: [t.docsList, ...(docs ?? []).map((d) => `• ${tr(d.name, lang)}`)].join("\n"), links: [] };
  }
  const papers = [...(doc.required_papers ?? [])].sort((a, b) => a.sort - b.sort);
  const info = doc.admin_info ?? {};
  const lines = [tr(doc.name, lang), "", t.docPapers, ...papers.map((p) => `• ${tr(p.label, lang)}`)];
  for (const item of info.items ?? []) lines.push("", `${tr(item.label, lang)} ${tr(item.text, lang)}`);
  const links = info.officialSourceUrl ? [{ title: tr(info.sourceLabel, lang) || t.source, url: info.officialSourceUrl }] : [];
  return { text: lines.join("\n"), links };
}

/** Chances d'admission, à partir du profil scolaire et des scores de la base. */
async function answerScore(db: SupabaseClient, text: string, lang: Lang, t: Texts, profile: any): Promise<Answer> {
  if (!profile) return { text: t.noProfile, links: [] };
  const isPrepa = profile.status === "PREPA";

  const { data: specs } = await db
    .from("specialties")
    .select("id, name, geo_bonus, institutions(name, region_group), admission_criteria(*)")
    .eq("target", isPrepa ? "PREPA" : "BAC");

  // Si la question cite une famille (médecine, droit…), on ne garde qu'elle.
  const field = FIELD_WORDS.find((words) => has(text, words));
  const pool = (specs ?? []).filter((s) => {
    if (!field) return true;
    const label = normalize(`${tr(s.name, "fr")} ${tr(s.name, "ar")} ${tr(s.institutions?.name, "fr")}`);
    return has(label, field);
  });

  // Pour chaque spécialité : la marge de l'étudiant par rapport au dernier admis.
  const rows: { title: string; margin: number; chance: keyof Texts["chances"] }[] = [];
  let intro = "";

  if (isPrepa) {
    const rank = Number(profile.rank);
    const track = String(profile.track);
    if (!rank) return { text: t.noProfile, links: [] };
    intro = t.prepaIntro(rank, track);
    for (const s of pool) {
      const c = latest((s.admission_criteria ?? []).filter((c: any) => c.track === track));
      if (!c?.max_rank) continue;
      const ratio = rank / c.max_rank; // < 1 : mieux classé que le dernier admis
      const chance = ratio <= 0.8 ? "sure" : ratio <= 1 ? "probable" : ratio <= 1.15 ? "uncertain" : "unlikely";
      rows.push({ title: `${tr(s.name, lang)} (#${c.max_rank})`, margin: -ratio, chance });
    }
  } else {
    // Section du Bac : 'SCIENCES' → ligne de bac_sections (identifiant + coefficients FG).
    const { data: section } = await db
      .from("bac_sections")
      .select("id, name, coefficients")
      .eq("enum_code", profile.section)
      .maybeSingle();
    if (!section) return { text: t.noProfile, links: [] };
    const grades: Record<string, number> = {};
    for (const g of profile.grades ?? []) grades[g.subject] = Number(g.grade);
    // FG = somme (note × coefficient de la section).
    const fg = Number(profile.fg) ||
      Object.entries(section.coefficients as Record<string, number>).reduce((sum, [k, coef]) => sum + (grades[k] ?? 0) * coef, 0);

    // Bonus géographique de 7 % si la faculté est dans la région de l'étudiant.
    const { data: region } = await db.from("regions").select("group_code").eq("id", profile.region ?? "").maybeSingle();

    intro = t.bacIntro(fg.toFixed(2), tr(section.name, lang));
    for (const s of pool) {
      const c = latest((s.admission_criteria ?? []).filter((c: any) => c.section === section.id));
      if (!c?.min_score) continue;
      let score = fg;
      for (const [k, coef] of Object.entries(c.extra_coefficients ?? {})) score += (grades[k] ?? 0) * Number(coef);
      if (s.geo_bonus && region && region.group_code === s.institutions?.region_group) score *= 1.07;
      const diff = score - Number(c.min_score);
      const chance = diff >= 8 ? "sure" : diff >= 2 ? "probable" : diff >= -4 ? "uncertain" : "unlikely";
      rows.push({ title: `${tr(s.institutions?.name, lang)} — ${tr(s.name, lang)} (${c.min_score})`, margin: diff, chance });
    }
  }

  if (rows.length === 0) return { text: `${intro}\n\n${t.noMatch}`, links: [] };
  rows.sort((a, b) => b.margin - a.margin);
  const lines = rows.slice(0, 6).map((r) => `• ${r.title} : ${t.chances[r.chance]}`);
  return {
    text: [intro, ...lines, "", t.estimate].join("\n"),
    links: [{ title: "orientation.tn", url: "https://www.orientation.tn" }],
  };
}

// Critère de l'année la plus récente.
function latest(criteria: any[]): any | undefined {
  return [...criteria].sort((a, b) => b.year - a.year)[0];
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
  if (mine.length === 0) return { text: t.noNews, links: [] };
  const lines = mine.map((n) => `• ${tr(n.title, lang)} — ${t.deadline} : ${n.deadline ?? t.ongoing}`);
  return {
    text: [t.newsIntro, ...lines].join("\n"),
    links: mine.filter((n) => n.source_url).map((n) => ({ title: tr(n.source, lang), url: n.source_url })),
  };
}

/** Sites officiels et guides PDF (table resources). */
async function answerResources(db: SupabaseClient, lang: Lang, t: Texts): Promise<Answer> {
  const { data: res } = await db.from("resources").select("title, url").order("sort").limit(8);
  return { text: t.resIntro, links: (res ?? []).map((r) => ({ title: tr(r.title, lang), url: r.url })) };
}

/** Dernier résultat du test RIASEC de l'étudiant. */
async function answerRiasec(db: SupabaseClient, lang: Lang, t: Texts): Promise<Answer> {
  const { data: attempt } = await db
    .from("riasec_attempts")
    .select("code, recommendations")
    .order("created_at", { ascending: false })
    .limit(1)
    .maybeSingle();
  if (!attempt) return { text: t.riasecNone, links: [] };
  const domains = (attempt.recommendations?.domains ?? []).map((d: any) => `• ${tr(d.name, lang)}`);
  return { text: [t.riasecIntro(attempt.code), ...domains].join("\n"), links: [] };
}

// ---------------------------------------------------------------------
// 4. Point d'entrée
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
  const text = normalize(message);

  // Profil scolaire (Bac : section, notes, FG ; Prépa : filière, rang).
  const { data: row } = await db.from("profiles").select("status, profile").eq("id", user.id).maybeSingle();
  const profile = row ? { ...row.profile, status: row.status } : null;

  let answer: Answer;
  switch (detectIntent(text)) {
    case "documents":
      answer = await answerDocuments(db, text, lang, t);
      break;
    case "score":
      answer = await answerScore(db, text, lang, t, profile);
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
      answer = { text: t.hello, links: [] };
      break;
    default:
      answer = { text: t.help, links: [] };
  }

  // Enregistrer la question puis la réponse dans l'historique de l'étudiant.
  const { error } = await db.from("chat_messages").insert([
    { user_id: user.id, role: "user", text: message, links: [], chips: [] },
    { user_id: user.id, role: "bot", text: answer.text, links: answer.links, chips: t.chips },
  ]);
  if (error) return reply({ error: error.message }, 500);

  return reply({ reply_text: answer.text, links: answer.links, suggested_chips: t.chips });
});
