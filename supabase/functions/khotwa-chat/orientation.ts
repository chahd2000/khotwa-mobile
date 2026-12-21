// =====================================================================
// Khotwa · chatbot · les réponses d'ORIENTATION (Bac → licences, prépa → écoles)
//
// Ce fichier ne lit pas la base lui-même : index.ts lui donne les données
// (spécialités, scores des derniers admis, sections du Bac) et le profil.
// Le calcul est le même que dans l'app (lib/services/admission_estimator.dart) :
//   • Bac   : score = FG (notes × coefficients de la section)
//             + coefficients en plus de la spécialité, + 7 % si même région ;
//             comparé au score du dernier orienté : ≥ +8 Sûr, ≥ +2 Probable,
//             ≥ −4 Incertain, sinon Peu probable.
//   • Prépa : rang ÷ rang du dernier admis : ≤ 0,80 Sûr, ≤ 1 Probable,
//             ≤ 1,15 Incertain, sinon Peu probable.
// =====================================================================
import type { Understanding } from "./nlp.ts";
import type { ChanceKey, Texts } from "./texts.ts";

export type Lang = "fr" | "ar";
type L10n = { ar?: string; fr?: string } | string | null;
export type Link = { title: string; url: string };
/** Ce dont on parlait au message précédent. */
export type Context = { intent?: string; qtype?: string; specialties?: string[]; doc?: number };
export type Answer = { text: string; links: Link[]; chips?: string[]; context: Context };
export type OrientationData = { specs: any[]; sections: any[]; regions: Record<string, string> };

/** Texte d'un champ {"ar","fr"} dans la langue voulue. */
export function tr(value: L10n, lang: Lang): string {
  if (value == null) return "";
  if (typeof value === "string") return value;
  return value[lang] ?? value.fr ?? value.ar ?? "";
}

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

const ORIENTATION_LINK = { title: "orientation.tn", url: "https://www.orientation.tn" };

type Chance =
  | { ok: true; chance: ChanceKey; mine: string; last: string; margin: number; demand: number }
  | { ok: false; why: string };

/** Chances de l'étudiant pour une spécialité, ou la raison pour laquelle on ne peut pas calculer. */
export function chanceFor(s: any, profile: any, data: OrientationData, lang: Lang, t: Texts): Chance {
  const crit = latest(s.admission_criteria ?? []);
  const sectionName = (id: string) => tr(data.sections.find((x) => x.id === id)?.name, lang);

  if (profile.status === "PREPA") {
    if (s.target !== "PREPA") return { ok: false, why: t.notForPrepa };
    const c = crit.find((c) => c.track === profile.track);
    if (!c?.max_rank) {
      const open = [...new Set(crit.map((c) => c.track))].sort().join(", ");
      return { ok: false, why: t.trackClosed(profile.track ?? "?", open) };
    }
    const rank = Number(profile.rank);
    if (!rank || rank < 1) return { ok: false, why: t.missingRank };
    const ratio = rank / c.max_rank; // < 1 : mieux classé que le dernier admis
    const chance: ChanceKey = ratio <= 0.8 ? "sure" : ratio <= 1 ? "probable" : ratio <= 1.15 ? "uncertain" : "unlikely";
    return { ok: true, chance, mine: String(rank), last: String(c.max_rank), margin: -ratio, demand: -c.max_rank };
  }

  // Bachelier
  if (s.target !== "BAC") return { ok: false, why: t.afterPrepa };
  const section = data.sections.find((x) => x.enum_code === profile.section);
  const c = crit.find((c) => c.section === section?.id);
  if (!section || !c?.min_score) {
    return { ok: false, why: t.sectionClosed(crit.map((c) => sectionName(c.section)).join(", ")) };
  }
  const grades: Record<string, number> = {};
  for (const g of profile.grades ?? []) {
    if (g.grade != null) grades[g.subject] = Number(g.grade);
  }
  const needed = [...Object.keys(section.coefficients ?? {}), ...Object.keys(c.extra_coefficients ?? {})];
  if (needed.some((k) => grades[k] === undefined)) return { ok: false, why: t.missingGrades };

  // FG = somme (note × coefficient de la section), puis les coefficients en plus de la spécialité.
  let score = Object.entries(section.coefficients as Record<string, number>).reduce((sum, [k, coef]) => sum + grades[k] * coef, 0);
  for (const [k, coef] of Object.entries(c.extra_coefficients ?? {})) score += grades[k] * Number(coef);
  // Bonus géographique de 7 % si l'établissement est dans la région de l'étudiant.
  const myGroup = data.regions[profile.region ?? ""];
  if (s.geo_bonus && myGroup && myGroup === s.institutions?.region_group) score *= 1.07;
  const diff = score - Number(c.min_score);
  const chance: ChanceKey = diff >= 8 ? "sure" : diff >= 2 ? "probable" : diff >= -4 ? "uncertain" : "unlikely";
  return { ok: true, chance, mine: score.toFixed(2), last: String(c.min_score), margin: diff, demand: Number(c.min_score) };
}

/** FG de l'étudiant (notes × coefficients de sa section). */
function fgOf(profile: any, data: OrientationData): string {
  const section = data.sections.find((x) => x.enum_code === profile.section);
  if (!section) return String(profile.fg ?? "?");
  const grades: Record<string, number> = {};
  for (const g of profile.grades ?? []) grades[g.subject] = Number(g.grade);
  const fg = Object.entries(section.coefficients as Record<string, number>).reduce((sum, [k, coef]) => sum + (grades[k] ?? 0) * coef, 0);
  return (fg || Number(profile.fg) || 0).toFixed(2);
}

const ORDER: ChanceKey[] = ["sure", "probable", "uncertain", "unlikely"];

/** Questions d'orientation : dernier rang/score, chances, lieu, places, formule. */
export function answerOrientation(
  u: Understanding, lang: Lang, t: Texts, profile: any,
  data: OrientationData, specIds: string[], qtype: string | undefined,
): Answer {
  const isPrepaStudent = profile?.status === "PREPA";
  const sectionName = (id: string) => tr(data.sections.find((x) => x.id === id)?.name, lang);
  const chanceText = (r: Chance) =>
    r.ok
      ? `${t.chances[r.chance]} (${isPrepaStudent ? t.yourRank : t.yourScore} ${r.mine} / ${t.last} ${r.last})`
      : r.why;

  // --- Aucune école précise : les meilleures options selon le profil de l'étudiant.
  if (specIds.length === 0) {
    if (qtype && qtype !== "chances" && qtype !== "list") return { text: t.which, links: [], context: { intent: "orientation", qtype } };
    if (!profile) return { text: t.noProfile, links: [], context: { intent: "orientation" } };
    const results = data.specs
      .filter((s) => s.target === (isPrepaStudent ? "PREPA" : "BAC"))
      .map((s) => ({ s, r: chanceFor(s, profile, data, lang, t) }));
    const ok = results.filter((x) => x.r.ok) as { s: any; r: Extract<Chance, { ok: true }> }[];
    if (ok.length === 0) {
      const why = results.find((x) => !x.r.ok && (x.r.why === t.missingGrades || x.r.why === t.missingRank));
      return { text: why ? (why.r as { why: string }).why : t.noProfile, links: [], context: { intent: "orientation" } };
    }
    // D'abord les spécialités atteignables (pas « Peu probable »), les plus demandées en premier.
    const reachable = ok.filter((x) => x.r.chance !== "unlikely").sort((a, b) => b.r.demand - a.r.demand);
    const rest = ok.filter((x) => x.r.chance === "unlikely").sort((a, b) => b.r.margin - a.r.margin);
    const rows = [...reachable, ...rest].slice(0, 6);
    const sec = data.sections.find((x) => x.enum_code === profile.section);
    const intro = isPrepaStudent
      ? t.overviewPrepa(Number(profile.rank), profile.track)
      : t.overviewBac(fgOf(profile, data), tr(sec?.name, lang));
    return {
      text: [intro, ...rows.map((x) => `• ${label(x.s, lang)} : ${chanceText(x.r)}`), "", t.estimate].join("\n"),
      links: isPrepaStudent ? [] : [ORIENTATION_LINK],
      chips: rows.slice(0, 2).map((x) => t.chipChances(tr(x.s.name, lang))),
      context: { intent: "orientation", qtype: "chances" },
    };
  }

  // --- Une ou plusieurs écoles / spécialités précises.
  let all = data.specs.filter((s) => specIds.includes(s.id));
  // « prépa MP » : seulement la filière demandée.
  const named = all.filter((s) => u.track && tr(s.name, "fr").includes(`(${u.track})`));
  if (named.length) all = named;
  // D'abord les choix du niveau de l'étudiant (licences pour un bachelier, écoles pour un prépa).
  const myLevel = all.filter((s) => s.target === (isPrepaStudent ? "PREPA" : "BAC"));
  if (profile && myLevel.length) all = myLevel;
  specIds = all.map((s) => s.id);
  const specs = all.slice(0, 6);
  const type = qtype ?? "threshold";
  const lines: string[] = [];
  const year = Math.max(0, ...specs.flatMap((s) => (s.admission_criteria ?? []).map((c: any) => c.year)));
  // Section du Bac : celle de la question, sinon celle du profil.
  const mySection = u.section ?? data.sections.find((x) => x.enum_code === profile?.section)?.id;
  const forSection = (crit: any[]) =>
    mySection && crit.some((c) => c.section === mySection) ? crit.filter((c) => c.section === mySection) : crit;
  // Filière prépa : celle de la question, sinon toutes.
  const forTrack = (crit: any[]) => (u.track && crit.some((c) => c.track === u.track) ? crit.filter((c) => c.track === u.track) : crit);

  if (type === "threshold" || type === "seats") {
    const prepa = specs.filter((s) => s.target === "PREPA");
    const bac = specs.filter((s) => s.target === "BAC");
    const value = (c: any, v: unknown) => (type === "seats" ? (c.seats ?? t.noSeats) : v);
    if (type === "seats") lines.push(t.seatsTitle);
    if (prepa.length && type === "threshold") lines.push(t.thresholdPrepa(year));
    for (const s of prepa) {
      const crit = forTrack(latest(s.admission_criteria ?? [])).sort((a, b) => a.track.localeCompare(b.track));
      lines.push(`• ${label(s, lang)} : ${crit.map((c) => `${c.track} ${value(c, c.max_rank)}`).join(" · ") || t.noSeats}`);
    }
    if (bac.length && type === "threshold") {
      if (prepa.length) lines.push("");
      lines.push(t.thresholdBac(year));
    }
    for (const s of bac) {
      const crit = forSection(latest(s.admission_criteria ?? []));
      lines.push(`• ${label(s, lang)} : ${crit.map((c) => `${sectionName(c.section)} ${value(c, c.min_score)}`).join(" · ")}`);
    }
    // Si l'étudiant a un profil, on ajoute ses chances (pour 1 à 3 spécialités de son niveau).
    if (type === "threshold" && profile && specs.length <= 3) {
      const mine = specs.filter((s) => s.target === (isPrepaStudent ? "PREPA" : "BAC"));
      if (mine.length) lines.push("");
      const results = mine.map((s) => ({ s, r: chanceFor(s, profile, data, lang, t) }));
      const reasons = new Set(results.map((x) => (x.r.ok ? "" : x.r.why)));
      if (results.length > 1 && reasons.size === 1 && !reasons.has("")) {
        lines.push([...reasons][0]); // même raison partout (ex. notes manquantes) : on l'écrit une fois
      } else {
        for (const { s, r } of results) lines.push(`${label(s, lang)} → ${chanceText(r)}`);
      }
    }
  } else if (type === "chances") {
    if (!profile) return { text: t.noProfile, links: [], context: { intent: "orientation", qtype: type, specialties: specIds } };
    lines.push(t.chancesTitle);
    for (const s of specs) lines.push(`• ${label(s, lang)} : ${chanceText(chanceFor(s, profile, data, lang, t))}`);
  } else if (type === "list") {
    // Toutes les spécialités de l'école (ou des écoles) demandée(s).
    const byInst = new Map<string, any[]>();
    for (const s of all) byInst.set(s.institution_id, [...(byInst.get(s.institution_id) ?? []), s]);
    for (const [, list] of byInst) {
      if (lines.length) lines.push("");
      lines.push(t.listTitle(tr(list[0].institutions?.name, lang), list.length));
      for (const s of list.slice(0, 15)) lines.push(`• ${tr(s.name, lang)}`);
      if (list.length > 15) lines.push(t.more(list.length - 15));
    }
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
      const crit = forSection(latest(s.admission_criteria ?? []));
      const formulas = [...new Set(crit.map((c) => c.formula).filter(Boolean))];
      lines.push(`• ${label(s, lang)} : ${formulas.join(" | ")}`);
    }
  }
  const descriptive = type === "location" || type === "list";
  if (!descriptive && all.length > specs.length) lines.push(t.more(all.length - specs.length));
  if (!descriptive && type !== "formula") lines.push("", t.estimate);

  // Questions rapides adaptées à la spécialité dont on parle.
  const name = tr(specs[0].name, lang);
  const chips = [
    type !== "chances" ? t.chipChances(name) : t.chipRank(name),
    type !== "location" ? t.chipWhere(name) : t.chipRank(name),
    type !== "seats" ? t.chipSeats(name) : t.chipChances(name),
  ];
  return {
    text: lines.join("\n"),
    links: specs.some((s) => s.target === "BAC") ? [ORIENTATION_LINK] : [],
    chips,
    context: { intent: "orientation", qtype: type, specialties: specIds },
  };
}
