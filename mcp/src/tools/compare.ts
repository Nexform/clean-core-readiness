import { basisOf, warningsOf } from "../basis.js";
import type { Context } from "../context.js";
import { ToolError } from "../errors.js";
import { byTypeAndName, findingsListed, objectKey, type ExportObject, type Finding } from "../model.js";
import type { CompareInput, CompareOutput } from "../schemas.js";
import { pageOf, sumOf, version2 } from "./common.js";

type Change = CompareOutput["objects"][number];

const CHANGE_ORDER: Record<Change["change"], number> = { WORSE: 0, BETTER: 1, SAME: 2 };

/**
 * Compares two exports of the same checked system as the report compares two runs
 * (ZCL_CCR_COMPARISON): per object the level before and after, and per check and message code
 * the findings of each file; more now is new findings, fewer now is fixed findings. The line of
 * a finding does not count, so a finding that only moved is neither. Objects in one file only
 * entered or left the scope and are listed apart.
 */
export function compare(context: Context, input: CompareInput): CompareOutput {
  const older = version2(context.exports.choose(input.older), "compare");
  const newer = version2(context.exports.choose(input.newer), "compare");
  if (older === newer) {
    throw new ToolError(`older and newer name the same export, ${older.file}. compare needs two exports.`);
  }
  const systemBefore = older.data.run.checkedSystem.trim().toUpperCase();
  const systemAfter = newer.data.run.checkedSystem.trim().toUpperCase();
  if (systemBefore !== systemAfter) {
    throw new ToolError(
      `The two exports checked different systems: ${older.file} checked ${older.data.run.checkedSystem || "no system named"}, ` +
        `${newer.file} checked ${newer.data.run.checkedSystem || "no system named"}. ` +
        "compare needs two exports of the same checked system.",
    );
  }

  const warnings = [
    ...warningsOf(older).map((warning) => `${older.file}: ${warning}`),
    ...warningsOf(newer).map((warning) => `${newer.file}: ${warning}`),
  ];
  if ((older.data.createdOn ?? "") > (newer.data.createdOn ?? "")) {
    warnings.push(
      `older (${older.file}, created on ${older.data.createdOn}) is later than newer (${newer.file}, created on ` +
        `${newer.data.createdOn}): check the order.`,
    );
  }
  const weightsBefore = older.data.summary.debtWeights;
  const weightsAfter = newer.data.summary.debtWeights;
  if (JSON.stringify(weightsBefore) !== JSON.stringify(weightsAfter)) {
    warnings.push(
      `The debt weights differ (${weightText(weightsBefore)} in ${older.file}, ${weightText(weightsAfter)} in ` +
        `${newer.file}): the debt scores do not compare; levels and findings do.`,
    );
  }

  const changes: Change[] = [];
  let notListed = 0;
  for (const after of [...newer.data.objects].sort(byTypeAndName)) {
    const before = older.objects.get(objectKey(after.type, after.name));
    if (before === undefined) {
      continue;
    }
    let findingsNew: number | null = null;
    let findingsFixed: number | null = null;
    if (findingsListed(before) && findingsListed(after)) {
      ({ findingsNew, findingsFixed } = findingDelta(before.findings, after.findings));
    } else {
      notListed += 1;
    }
    changes.push({
      type: after.type,
      name: after.name,
      levelBefore: before.level,
      levelAfter: after.level,
      change: after.level < before.level ? "BETTER" : after.level > before.level ? "WORSE" : "SAME",
      findingsFixed,
      findingsNew,
      debtScoreBefore: before.debtScore,
      debtScoreAfter: after.debtScore,
    });
  }
  if (notListed > 0) {
    warnings.push(
      `Objects whose findings[] is not complete in one of the files: ${notListed}. Their findingsNew and ` +
        "findingsFixed are null.",
    );
  }

  const scopeRow = (o: ExportObject) => ({ type: o.type, name: o.name, level: o.level, usage: o.usage });
  const entered = newer.data.objects.filter((o) => !older.objects.has(objectKey(o.type, o.name))).sort(byTypeAndName);
  const left = older.data.objects.filter((o) => !newer.objects.has(objectKey(o.type, o.name))).sort(byTypeAndName);

  const asked = input.change ?? [];
  const shown = changes
    .filter((c) =>
      asked.length > 0
        ? asked.includes(c.change)
        : c.change !== "SAME" || (c.findingsNew ?? 0) > 0 || (c.findingsFixed ?? 0) > 0,
    )
    .sort((a, b) => CHANGE_ORDER[a.change] - CHANGE_ORDER[b.change]);
  const page = pageOf(shown, input.limit, input.offset, 50, 200);
  return {
    basis: { older: basisOf(older), newer: basisOf(newer) },
    warnings,
    totals: {
      compared: changes.length,
      better: changes.filter((c) => c.change === "BETTER").length,
      worse: changes.filter((c) => c.change === "WORSE").length,
      same: changes.filter((c) => c.change === "SAME").length,
      findingsNew: changes.reduce((sum, c) => sum + (c.findingsNew ?? 0), 0),
      findingsFixed: changes.reduce((sum, c) => sum + (c.findingsFixed ?? 0), 0),
      findingsNotListed: notListed,
      entered: entered.length,
      left: left.length,
      debtScore: {
        older: sumOf(older.data.objects, (o) => o.debtScore),
        newer: sumOf(newer.data.objects, (o) => o.debtScore),
      },
      cleanCoreShare: { older: older.data.summary.cleanCoreShare, newer: newer.data.summary.cleanCoreShare },
    },
    total: page.total,
    offset: page.offset,
    limit: page.limit,
    objects: page.rows,
    entered: entered.slice(0, page.limit).map(scopeRow),
    left: left.slice(0, page.limit).map(scopeRow),
  };
}

/** New and fixed findings, counted per check and message code */
function findingDelta(before: readonly Finding[], after: readonly Finding[]): { findingsNew: number; findingsFixed: number } {
  const difference = new Map<string, number>();
  const key = (finding: Finding) => `${finding.check}\u0000${finding.code}`;
  for (const finding of after) {
    difference.set(key(finding), (difference.get(key(finding)) ?? 0) + 1);
  }
  for (const finding of before) {
    difference.set(key(finding), (difference.get(key(finding)) ?? 0) - 1);
  }
  let findingsNew = 0;
  let findingsFixed = 0;
  for (const value of difference.values()) {
    if (value > 0) {
      findingsNew += value;
    } else {
      findingsFixed -= value;
    }
  }
  return { findingsNew, findingsFixed };
}

function weightText(weights: { b: number; c: number; d: number } | null): string {
  return weights === null ? "none" : `B ${weights.b}, C ${weights.c}, D ${weights.d}`;
}
