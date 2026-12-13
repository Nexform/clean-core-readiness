import { basisOf, warningsOf } from "../basis.js";
import type { Context } from "../context.js";
import { byTypeAndName, isInUse, type ExportObject, type NextStep } from "../model.js";
import type { QuickWinsInput, QuickWinsOutput } from "../schemas.js";
import { pageOf, version2 } from "./common.js";

const STEPS: readonly NextStep[] = ["DELETE PROCEDURE", "USE SUCCESSOR"];

/**
 * Objects in use whose next step removes debt with little risk: first DELETE PROCEDURE (findings
 * in procedures that never ran), then USE SUCCESSOR (SAP names a successor); each by debt score,
 * then potential score. One page runs over both steps in this order.
 */
export function quickWins(context: Context, input: QuickWinsInput): QuickWinsOutput {
  const loaded = version2(context.exports.choose(input.export), "quick_wins");
  const wins = loaded.data.objects
    .filter((o) => isInUse(o) && STEPS.includes(o.nextStep))
    .sort(
      (a, b) =>
        STEPS.indexOf(a.nextStep) - STEPS.indexOf(b.nextStep) ||
        b.debtScore - a.debtScore ||
        b.potentialScore - a.potentialScore ||
        byTypeAndName(a, b),
    );

  const warnings = warningsOf(loaded);
  const successorsMissing = wins.filter(
    (o) => o.nextStep === "USE SUCCESSOR" && o.findings.filter((f) => f.successor !== "").length < o.findingsSuccessor,
  ).length;
  if (successorsMissing > 0) {
    warnings.push(
      `findings[] does not list every finding with a successor for ${successorsMissing} of the objects with ` +
        "USE SUCCESSOR: their successors can be incomplete.",
    );
  }

  const page = pageOf(wins, input.limit, input.offset, 50, 200);
  return {
    basis: basisOf(loaded),
    warnings,
    totals: {
      deleteProcedure: wins.filter((o) => o.nextStep === "DELETE PROCEDURE").length,
      useSuccessor: wins.filter((o) => o.nextStep === "USE SUCCESSOR").length,
    },
    total: page.total,
    offset: page.offset,
    limit: page.limit,
    deleteProcedure: page.rows
      .filter((o) => o.nextStep === "DELETE PROCEDURE")
      .map((o) => ({
        type: o.type,
        name: o.name,
        level: o.level,
        usage: o.usage,
        executions: o.executions,
        debtScore: o.debtScore,
        findingsNeverRan: o.findingsNeverRan,
        idleProcedures: [...o.idleProcedures],
        package: o.package,
      })),
    useSuccessor: page.rows
      .filter((o) => o.nextStep === "USE SUCCESSOR")
      .map((o) => ({
        type: o.type,
        name: o.name,
        level: o.level,
        usage: o.usage,
        executions: o.executions,
        debtScore: o.debtScore,
        potentialScore: o.potentialScore,
        findingsSuccessor: o.findingsSuccessor,
        successors: successorsOf(o),
        package: o.package,
      })),
  };
}

/** Each SAP object with its successor once, in the order of the findings */
function successorsOf(object: ExportObject): { sapObjectType: string; sapObject: string; successor: string }[] {
  const seen = new Set<string>();
  const result: { sapObjectType: string; sapObject: string; successor: string }[] = [];
  for (const finding of object.findings) {
    const key = `${finding.sapObjectType}\u0000${finding.sapObject}\u0000${finding.successor}`;
    if (finding.successor === "" || seen.has(key)) {
      continue;
    }
    seen.add(key);
    result.push({ sapObjectType: finding.sapObjectType, sapObject: finding.sapObject, successor: finding.successor });
  }
  return result;
}
