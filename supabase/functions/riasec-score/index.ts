// =====================================================================
// Khotwa · Fonction serveur « riasec-score »
//
// Reçoit les réponses d'un étudiant au test RIASEC, calcule son profil,
// l'enregistre et lui propose des domaines et des spécialités tunisiennes.
//
// Appel depuis l'app :  supabase.functions.invoke('riasec-score', { answers })
// Entrée  : { "answers": [ { "question_id": 1, "score": 4 }, … ] }  (score 1 à 5)
// Sortie  : { code, scores, recommended_domains, recommended_specialties }
//   Chaque domaine proposé indique les lettres du code qu'il partage
//   (matched_letters) : l'app s'en sert pour expliquer le « pourquoi ».
// =====================================================================
import { createClient } from "npm:@supabase/supabase-js@2";

// Les 6 profils de Holland, dans l'ordre officiel (sert aussi en cas d'égalité).
const DIMENSIONS = ["R", "I", "A", "S", "E", "C"] as const;
type Dimension = (typeof DIMENSIONS)[number];

type Answer = { question_id: number; score: number };

// Réponse JSON (avec les en-têtes CORS pour les tests depuis un navigateur).
const CORS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};
function reply(body: unknown, status = 200): Response {
  if (status >= 400) console.error(`riasec-score ${status}`, JSON.stringify(body)); // visible dans les journaux
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...CORS, "Content-Type": "application/json" },
  });
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return reply("ok");
  if (req.method !== "POST") return reply({ error: "POST seulement" }, 405);

  // 1. Qui appelle ? On crée un client Supabase AVEC le jeton de l'étudiant :
  //    toutes les lectures et écritures respectent donc ses règles RLS.
  const supabase = createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_ANON_KEY")!,
    { global: { headers: { Authorization: req.headers.get("Authorization") ?? "" } } },
  );
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) return reply({ error: "Connexion requise" }, 401);

  // 2. Vérifier les réponses envoyées.
  let answers: Answer[];
  try {
    answers = (await req.json()).answers;
  } catch {
    return reply({ error: "Corps JSON invalide" }, 400);
  }
  if (!Array.isArray(answers) || answers.length === 0) {
    return reply({ error: "Le champ answers doit être une liste non vide" }, 400);
  }
  for (const a of answers) {
    if (!Number.isInteger(a?.question_id) || !Number.isInteger(a?.score) || a.score < 1 || a.score > 5) {
      return reply({ error: "Chaque réponse : question_id entier et score de 1 à 5" }, 400);
    }
  }

  // 3. Bac ou Prépa ? (table profiles). Chaque public a sa version du test
  //    et ses propres domaines.
  const { data: profile } = await supabase
    .from("profiles")
    .select("status")
    .eq("id", user.id)
    .maybeSingle();
  const target = profile?.status === "PREPA" ? "PREPA" : "BAC";

  //    La version du test (Bac ou Prépa) est celle des questions reçues :
  //    on lit dans la base la première question pour connaître sa version,
  //    puis toutes les questions de cette version. On sait ainsi à quel
  //    profil appartient chaque question, et qu'elles ont toutes une réponse.
  const { data: first, error: fError } = await supabase
    .from("riasec_questions")
    .select("audience")
    .eq("id", answers[0].question_id)
    .maybeSingle();
  if (fError) return reply({ error: fError.message }, 500);
  if (!first) return reply({ error: `Question inconnue : ${answers[0].question_id}` }, 400);

  const { data: questions, error: qError } = await supabase
    .from("riasec_questions")
    .select("id, dimension, active")
    .eq("audience", first.audience);
  if (qError) return reply({ error: qError.message }, 500);

  // Seules les questions actives comptent (colonne active : l'équipe peut
  // mettre une question de côté dans le Table Editor sans la supprimer).
  const dimensionOf = new Map<number, Dimension>();
  for (const q of questions) {
    if (q.active) dimensionOf.set(q.id, q.dimension as Dimension);
  }
  const known = new Set(questions.map((q) => q.id));
  const unknown = answers.find((a) => !known.has(a.question_id));
  if (unknown) return reply({ error: `Question inconnue : ${unknown.question_id}` }, 400);
  // Une réponse à une question mise de côté (ancienne version de l'app) est ignorée.
  answers = answers.filter((a) => dimensionOf.has(a.question_id));

  const answered = new Set(answers.map((a) => a.question_id));
  if (answered.size !== dimensionOf.size || answers.length !== answered.size) {
    return reply({
      error: `Il faut répondre une fois à chacune des ${dimensionOf.size} questions (reçu : ${answered.size})`,
    }, 400);
  }

  // 4. Calcul : on additionne les notes de chaque profil, puis on les
  //    ramène en pourcentage du maximum possible (nombre de questions × 5).
  const total: Record<string, number> = {};
  const max: Record<string, number> = {};
  for (const d of DIMENSIONS) {
    total[d] = 0;
    max[d] = 0;
  }
  for (const a of answers) {
    const d = dimensionOf.get(a.question_id)!;
    total[d] += a.score;
    max[d] += 5;
  }
  const scores: Record<string, number> = {};
  for (const d of DIMENSIONS) {
    scores[d] = max[d] === 0 ? 0 : Math.round((total[d] / max[d]) * 100);
  }

  // Code de Holland = les 3 profils les plus forts (égalité → ordre R I A S E C).
  const top = [...DIMENSIONS]
    .sort((a, b) => scores[b] - scores[a] || DIMENSIONS.indexOf(a) - DIMENSIONS.indexOf(b))
    .slice(0, 3);
  const code = top.join("");

  // 5. Recommandations.
  // Domaines qui partagent au moins une lettre du code.
  // Poids : 3 points pour la 1re lettre, 2 pour la 2e, 1 pour la 3e.
  const { data: domains } = await supabase
    .from("domains")
    .select("code, name, description, riasec_codes")
    .eq("target", target)
    .overlaps("riasec_codes", top);

  const ranked = (domains ?? [])
    .map((d) => ({
      code: d.code as string,
      name: d.name,
      description: d.description,
      // Les lettres du code de l'étudiant que ce domaine demande aussi.
      matched_letters: top.filter((letter) => (d.riasec_codes as string[]).includes(letter)),
      match: top.reduce((sum, letter, i) => sum + ((d.riasec_codes as string[]).includes(letter) ? 3 - i : 0), 0),
    }))
    .sort((a, b) => b.match - a.match)
    .slice(0, 4);

  // Spécialités de ces domaines (au plus 8), avec leur établissement.
  const domainCodes = ranked.map((d) => d.code);
  const { data: specialties } = domainCodes.length === 0 ? { data: [] } : await supabase
    .from("specialties")
    .select("id, name, domain_codes, institutions(name, city)")
    .eq("target", target)
    .overlaps("domain_codes", domainCodes)
    .order("sort")
    .limit(8);

  const result = {
    code,
    scores,
    recommended_domains: ranked,
    recommended_specialties: specialties ?? [],
  };

  // 6. Enregistrer le résultat complet (table riasec_attempts, réservée à
  //    l'étudiant) : il le retrouve en rouvrant l'app.
  const { error: saveError } = await supabase.from("riasec_attempts").insert({
    user_id: user.id,
    code,
    scores,
    answers,
    recommendations: { domains: result.recommended_domains, specialties: result.recommended_specialties },
  });
  if (saveError) return reply({ error: saveError.message }, 500);

  return reply(result);
});
