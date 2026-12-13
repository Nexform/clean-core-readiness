import { basisOf, warningsOf } from "../basis.js";
import type { Context } from "../context.js";
import { NEXT_STEPS, isInUse, isRetireCandidate } from "../model.js";
import type { SummaryInput, SummaryOutput } from "../schemas.js";
import { countOf, sumOf } from "./common.js";

/**
 * The key figures of an export. Shares, weights and the lines per level are those of the file;
 * the totals are counted from its objects. A file of schema version 1 gives the counts of its
 * objects only.
 */
export function summary(context: Context, input: SummaryInput): SummaryOutput {
  const loaded = context.exports.choose(input.export);
  const { data } = loaded;
  const objects = data.objects;
  return {
    basis: basisOf(loaded),
    warnings: warningsOf(loaded),
    objects: objects.length,
    cleanCoreShare: data.summary.cleanCoreShare,
    unusedShare: data.summary.unusedShare,
    debtWeights: data.summary.debtWeights === null ? null : { ...data.summary.debtWeights },
    levels: data.summary.levels.map((line) => ({ ...line })),
    totals: {
      inUse: countOf(objects, isInUse),
      derived: countOf(objects, (o) => o.usage === "DERIVED"),
      unknown: countOf(objects, (o) => o.usage === "UNKNOWN"),
      notUsed: countOf(objects, (o) => o.usage === "NOT USED"),
      debtScore: sumOf(objects, (o) => o.debtScore),
      potentialScore: sumOf(objects, (o) => o.potentialScore),
      retireCandidates: countOf(objects, isRetireCandidate),
    },
    nextSteps: NEXT_STEPS.map((nextStep) => ({ nextStep, objects: countOf(objects, (o) => o.nextStep === nextStep) })),
    packageDepth: data.packageDepth,
  };
}
