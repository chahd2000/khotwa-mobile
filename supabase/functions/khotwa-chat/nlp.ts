// =====================================================================
// Khotwa · chatbot · PARTIE 1 : COMPRENDRE la question
//
// Ce fichier ne touche pas à la base : il découpe la phrase en mots et
// trouve, par mots-clés (avec tolérance aux fautes de frappe) :
//   • le SUJET        : papiers, orientation, actualités, sites, RIASEC…
//   • le TYPE de question (orientation) : dernier rang/score, chances,
//                       lieu, nombre de places, formule
//   • les DÉTAILS     : démarche (CIN, passeport…), filière prépa (MP/PC/PT),
//                       section du Bac (maths, sciences…)
//   • les mots restants, qui servent à trouver l'école ou la spécialité
//     (voir rankSpecialties).
// =====================================================================

// ---------- 1. Nettoyer et découper la phrase ----------

/** Minuscules, sans accents ni ponctuation ; arabe : sans voyelles, أ/إ/آ → ا, ة → ه, ى → ي. */
export function normalize(text: string): string {
  return text
    .toLowerCase()
    .normalize("NFD")
    .replace(/[\u0300-\u036f]/g, "")
    .replace(/[\u064B-\u065F\u0670\u0640]/g, "")
    .replace(/[أإآ]/g, "ا")
    .replace(/ة/g, "ه")
    .replace(/ى/g, "ي")
    .replace(/[^\p{L}\p{N}]+/gu, " ")
    .trim();
}

/** Arabe : enlève l'article collé au mot (« الطب » → « طب », « بالمنحة » → « منحه »). */
function stripArabicArticle(word: string): string {
  if (!/^[\u0600-\u06FF]/.test(word)) return word;
  for (const p of ["وال", "بال", "فال", "كال", "لل", "ال"]) {
    if (word.startsWith(p) && word.length - p.length >= 2) return word.slice(p.length);
  }
  return word;
}

/** « Je veux les papiers de la CIN » → ["je","veux","les","papiers","de","la","cin"]. */
export function tokenize(text: string): string[] {
  return normalize(text).split(" ").filter(Boolean).map(stripArabicArticle);
}

// ---------- 2. Tolérance aux fautes de frappe ----------

/** Nombre de lettres à changer pour passer d'un mot à l'autre (distance de Levenshtein). */
export function distance(a: string, b: string): number {
  const prev = Array.from({ length: b.length + 1 }, (_, j) => j);
  for (let i = 1; i <= a.length; i++) {
    let diag = prev[0];
    prev[0] = i;
    for (let j = 1; j <= b.length; j++) {
      const tmp = prev[j];
      prev[j] = Math.min(prev[j] + 1, prev[j - 1] + 1, diag + (a[i - 1] === b[j - 1] ? 0 : 1));
      diag = tmp;
    }
  }
  return prev[b.length];
}

/**
 * Deux mots sont « pareils » si :
 *  • ils sont identiques (obligatoire pour les mots de 3 lettres ou moins : EPT, CIN…) ;
 *  • ou le mot écrit est le début du mot-clé (« info » → « informatique ») ;
 *  • ou il y a au plus 1 faute (2 fautes pour les mots de 8 lettres et plus).
 */
export function similar(written: string, keyword: string): boolean {
  if (written === keyword) return true;
  if (written.length <= 3 || keyword.length <= 3) return false;
  if (keyword.startsWith(written)) return true;
  const tolerance = Math.min(written.length, keyword.length) >= 8 ? 2 : 1;
  return distance(written, keyword) <= tolerance;
}

/** Cherche une expression (« dernier rang ») dans la phrase ; renvoie la position des mots trouvés. */
export function findPhrase(tokens: string[], phrase: string[], used: Set<number> = new Set()): number[] | null {
  for (let i = 0; i + phrase.length <= tokens.length; i++) {
    const idx = phrase.map((_, j) => i + j);
    if (idx.every((k, j) => !used.has(k) && similar(tokens[k], phrase[j]))) return idx;
  }
  return null;
}

// ---------- 3. Les mots-clés ----------
// Pour apprendre un nouveau mot au chatbot, il suffit de l'ajouter dans la bonne liste.

/** Sujets de la question. */
const INTENT_WORDS: Record<string, string[]> = {
  documents: ["papier", "papiers", "dossier", "document", "documents", "pieces", "inscription", "demarche", "اوراق", "وثائق", "ملف", "ورقه", "كواغط"],
  orientation: ["score", "fg", "orientation", "specialite", "specialites", "filiere", "filieres", "admission", "concours national", "سكور", "معدل", "اختصاص", "اختصاصات", "شعبه", "توجيه"],
  news: ["actualite", "actualites", "nouvelles", "news", "calendrier", "date limite", "delai", "concours", "militaire", "academie", "douane", "اخبار", "خبر", "مناظره", "مناظرات", "اجال", "عسكريه", "ديوانه"],
  resources: ["site", "sites", "lien", "liens", "ressource", "ressources", "portail", "guide", "pdf", "officiel", "officiels", "موقع", "مواقع", "رابط", "دليل"],
  riasec: ["riasec", "holland", "mon test", "personnalite", "ميولات", "اختبار"],
  greeting: ["bonjour", "salut", "salam", "aslema", "hello", "bonsoir", "coucou", "hi", "hey", "slt", "bjr", "cc", "ahla", "marhba",
    "عسلامه", "سلام", "مرحبا", "اهلا", "بونجور"],
  thanks: ["merci", "mrc", "thanks", "thank you", "parfait", "super", "شكرا", "يعيشك", "مرسي", "بارك الله فيك"],
  about: ["qui es tu", "tu es qui", "t es qui", "tu fais quoi", "tu sais faire quoi", "tu peux faire quoi", "que peux tu faire",
    "help", "شكونك", "شنوه تعمل", "شنوه تنجم تعمل", "كيفاش تعاوني"],
  // Conseils de vie étudiante : méthode, stress, sommeil, budget, stage… (réponse tirée des conseils de l'app).
  tips: ["etudier", "etude", "reviser", "revision", "revisions", "methode", "conseil", "conseils", "astuce", "astuces",
    "organiser", "organisation", "planning", "apprendre", "memoriser", "retenir", "memoire", "examen", "examens",
    "stress", "stresse", "angoisse", "anxiete", "sommeil", "dormir", "insomnie", "fatigue", "fatigué", "epuise", "epuisement",
    "burn out", "motivation", "motive", "concentrer", "concentration", "pomodoro", "procrastination", "budget", "argent",
    "economiser", "depenses", "manger", "cv", "stage", "lmd", "credits", "kholle", "kholles", "sante mentale", "deprime",
    "نقرا", "قرايه", "نراجع", "مراجعه", "نصيحه", "نصايح", "نصائح", "توتر", "ستراس", "خايف", "نوم", "نرقد", "تعب", "تعبان",
    "فلوس", "مصروف", "ميزانيه", "تركيز", "نركز", "سيفي", "ستاج"],
  // Questions de connaissance : « c'est quoi… », « différence entre… », « quels métiers… », « quelles matières… ».
  explain: ["c est quoi", "c quoi", "qu est ce", "explique", "expliquer", "explication", "definition", "difference",
    "differences", "comparer", "comparaison", "debouches", "debouche", "metier", "metiers", "travail", "travailler",
    "salaire", "matiere", "matieres", "programme", "contenu", "duree", "combien d annees", "combien de temps", "choisir",
    "conseilles", "meilleur", "meilleure", "pourquoi", "inconvenients", "niveau", "diplome", "diplomes",
    "شنوه هو", "شنوه هي", "شنيه", "فرق", "خدمه", "نخدم", "يخدم", "مواد", "ماده", "نختار", "اشنوه نقراو", "علاش",
    "شهاده", "قداش من عام"],
};

/** Mots qui demandent la LISTE des spécialités d'une école (« les spécialités de l'ENIT »). */
const LIST_WORDS = ["specialites", "specialite", "filieres", "filiere", "options", "formations", "parcours",
  "اختصاصات", "اختصاص", "شعب", "شعبه"].map((w) => tokenize(w)[0]);

/** Type de question sur l'orientation. */
const QTYPE_WORDS: Record<string, string[]> = {
  threshold: ["dernier rang", "rang", "seuil", "score minimum", "dernier score", "dernier admis", "dernier oriente", "minimum", "ترتيب", "رتبه", "اخر واحد", "اخر سكور", "اقل سكور"],
  chances: ["chance", "chances", "admis", "admissible", "accepte", "est ce que je peux", "حظوظ", "حظ", "ندخل", "نتقبل", "يقبلوني"],
  location: ["ou se trouve", "c est ou", "ou est", "adresse", "ville", "situe", "situee", "localisation", "وين", "فين", "عنوان", "بلاصتها"],
  seats: ["places", "nombre de places", "capacite", "بلايص", "مقاعد"],
  formula: ["formule", "calcul", "calculer", "coefficient", "coefficients", "معادله", "نحسب", "ضارب"],
};

/** Démarches administratives (id de la table document_categories). */
const DOCUMENT_WORDS: Record<number, string[]> = {
  1: ["cin", "carte d identite", "carte identite", "بطاقه التعريف", "بطاقه", "تعريف"],
  2: ["passeport", "passport", "جواز", "جواز السفر", "باسبور"],
  3: ["cti", "carte technologique", "paiement en ligne", "بطاقه تكنولوجيه"],
  4: ["bourse", "bourses", "منحه", "منح"],
  5: ["foyer", "logement", "مبيت", "سكن"],
  6: ["carnet", "carnet de soins", "soins", "amen", "دفتر", "علاج"],
};

/** Sections du Bac (id de la table bac_sections). */
const SECTION_WORDS: Record<string, string[]> = {
  "mathematiques": ["math", "maths", "mathematiques", "رياضيات"],
  "sciences-experimentales": ["sciences exp", "sc exp", "experimentales", "experimental", "تجريبيه", "علوم تجريبيه"],
  "sciences-techniques": ["technique", "techniques", "sc tech", "تقنيه", "علوم تقنيه"],
  "economie-gestion": ["eco", "economie", "eco gestion", "اقتصاد", "اقتصاد وتصرف"],
  "lettres": ["lettres", "اداب"],
  "sport": ["sport", "رياضه"],
  "sciences-informatique": ["section info", "bac info", "sciences informatique", "علوم الاعلاميه"],
};

/** Filières des classes prépa. */
const TRACKS = ["mp", "pc", "pt", "bg"];

/** Petits mots qui n'aident pas à trouver une école. */
export const STOPWORDS = new Set(
  ("je j tu il on nous vous le la les l un une des de du d au aux a et ou en dans pour par sur avec est c ce ca " +
    "quel quelle quels quelles qui que quoi comment combien moi mon ma mes ton ta tes veux voudrais voulais " +
    "savoir connaitre donne donner dis dire montre svp stp merci please s il plait bien aussi encore " +
    "ecole faculte fac institut superieure superieur nationale national sciences science " +
    "شنوه شنيه شني اشنوه اشنيه قداش كيفاش علاش انا نحب نحبو عطيني قلي متاع متاعي في من على و هو هي يا " +
    "باش كان برشا معهد كليه مدرسه عليا وطنيه").split(" ").map(stripArabicArticle),
);

type Phrase = { cat: "intent" | "qtype" | "doc" | "section"; value: string; words: string[] };

// Toutes les expressions, les plus longues d'abord (« dernier rang » avant « rang »).
const PHRASES: Phrase[] = [
  ...Object.entries(INTENT_WORDS).flatMap(([v, ws]) => ws.map((w) => ({ cat: "intent" as const, value: v, words: tokenize(w) }))),
  ...Object.entries(QTYPE_WORDS).flatMap(([v, ws]) => ws.map((w) => ({ cat: "qtype" as const, value: v, words: tokenize(w) }))),
  ...Object.entries(DOCUMENT_WORDS).flatMap(([v, ws]) => ws.map((w) => ({ cat: "doc" as const, value: v, words: tokenize(w) }))),
  ...Object.entries(SECTION_WORDS).flatMap(([v, ws]) => ws.map((w) => ({ cat: "section" as const, value: v, words: tokenize(w) }))),
].sort((a, b) => b.words.length - a.words.length);

// ---------- 4. Analyser la phrase ----------

export type Understanding = {
  tokens: string[];
  /** Nombre de mots-clés trouvés pour chaque sujet. */
  intentHits: Record<string, number>;
  /** Sujets dont au moins un mot-clé est écrit exactement (pas seulement un mot proche). */
  exactIntents: Set<string>;
  qtype?: string;
  doc?: number;
  section?: string;
  track?: string;
  /** Mots qui restent : ils servent à trouver l'école ou la spécialité. */
  searchTokens: string[];
  /** Mots de section (« math »…) : utilisés pour la recherche seulement en dernier recours. */
  sectionTokens: string[];
};

/** Mots courants qui ressemblent à des mots-clés (« se passe » ≠ « passeport ») : jamais pris comme mots-clés. */
export const NOT_KEYWORDS = new Set(["passe", "passer", "passent", "passes", "dois", "doit"]);

export function understand(message: string): Understanding {
  const tokens = tokenize(message);
  const used = new Set<number>(tokens.flatMap((t, i) => (NOT_KEYWORDS.has(t) ? [i] : [])));
  const intentHits: Record<string, number> = {};
  const exactIntents = new Set<string>();
  let qtype: string | undefined;
  let doc: number | undefined;
  let section: string | undefined;
  const sectionTokens: string[] = [];

  for (const p of PHRASES) {
    const idx = findPhrase(tokens, p.words, used);
    if (!idx) continue;
    idx.forEach((i) => used.add(i));
    if (p.cat === "intent") intentHits[p.value] = (intentHits[p.value] ?? 0) + 1;
    if (p.cat === "qtype") qtype ??= p.value;
    if (p.cat === "doc") {
      doc ??= Number(p.value);
      intentHits.documents = (intentHits.documents ?? 0) + 1;
    }
    if (p.cat === "section") {
      section ??= p.value;
      sectionTokens.push(...idx.map((i) => tokens[i]));
    }
  }

  // Sujets dont un mot-clé est écrit exactement (« stressé » oui ; « économie » ≈ « économiser » non).
  for (const p of PHRASES) {
    if (p.cat === "intent" && intentHits[p.value] && p.words.every((w) => tokens.includes(w))) exactIntents.add(p.value);
  }

  // « les spécialités de l'ENIT » : on veut la liste, pas le lieu ni le rang.
  if (!qtype && tokens.some((t) => LIST_WORDS.includes(t))) qtype = "list";

  let track: string | undefined;
  tokens.forEach((t, i) => {
    if (!used.has(i) && TRACKS.includes(t)) {
      track ??= t.toUpperCase();
      used.add(i);
    }
  });

  const searchTokens = tokens.filter((t, i) => !used.has(i) && !STOPWORDS.has(t) && t.length >= 2);
  return { tokens, intentHits, exactIntents, qtype, doc, section, track, searchTokens, sectionTokens };
}

// ---------- 5. Trouver l'école ou la spécialité ----------

export type SearchableSpecialty = {
  id: string;
  institutionId: string;
  /** Nom de la spécialité + nom et ville de l'établissement, en français et en arabe. */
  text: string;
};
export type Alias = { alias: string; kind: "institution" | "specialty"; ref: string };

/**
 * Note chaque spécialité selon les mots restants de la question :
 *   +3 si un surnom de la table chat_aliases correspond (« polytechnique » → EPT),
 *   +1 pour chaque mot présent dans son nom, son école ou sa ville.
 * On garde seulement les meilleures (ex. « EPT » → EPT et rien d'autre).
 */
export function rankSpecialties(words: string[], specs: SearchableSpecialty[], aliases: Alias[]): string[] {
  if (words.length === 0) return [];
  const score = new Map<string, number>(specs.map((s) => [s.id, 0]));
  const usedByAlias = new Set<number>();

  for (const a of aliases) {
    const idx = findPhrase(words, tokenize(a.alias));
    if (!idx) continue;
    idx.forEach((i) => usedByAlias.add(i));
    for (const s of specs) {
      if ((a.kind === "institution" && s.institutionId === a.ref) || (a.kind === "specialty" && s.id === a.ref)) {
        score.set(s.id, score.get(s.id)! + 3);
      }
    }
  }

  const specWords = new Map(specs.map((s) => [s.id, tokenize(s.text).filter((w) => !STOPWORDS.has(w))]));
  words.forEach((w, i) => {
    if (usedByAlias.has(i)) return;
    for (const s of specs) {
      if (specWords.get(s.id)!.some((sw) => similar(w, sw))) score.set(s.id, score.get(s.id)! + 1);
    }
  });

  const best = Math.max(0, ...score.values());
  if (best === 0) return [];
  return specs.filter((s) => score.get(s.id) === best).map((s) => s.id);
}

/**
 * Trouve les spécialités dont parle la question.
 * Cas spécial : « licence math » → « math » n'est pas la section du Bac de
 * l'étudiant mais le sujet de la licence. Si ajouter les mots de section
 * rend la recherche plus précise, on les utilise (et on oublie la section).
 */
export function findSpecialties(u: Understanding, specs: SearchableSpecialty[], aliases: Alias[]): string[] {
  const found = rankSpecialties(u.searchTokens, specs, aliases);
  if (u.sectionTokens.length && (found.length || u.qtype || u.intentHits.orientation)) {
    const precise = rankSpecialties([...u.searchTokens, ...u.sectionTokens], specs, aliases);
    if (precise.length && (found.length === 0 || precise.length < found.length)) {
      u.section = undefined;
      return precise;
    }
  }
  return found;
}
