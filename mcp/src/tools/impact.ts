import { basisOf, findingsWarning, warningsOf } from "../basis.js";
import type { Context } from "../context.js";
import {
  byTypeAndName,
  compareText,
  isInUse,
  objectKey,
  type DebtWeights,
  type ExportObject,
  type Level,
} from "../model.js";
import { nameMatcher } from "../pattern.js";
import type { ImpactInput, ImpactOutput } from "../schemas.js";
import { pageOf, version2 } from "./common.js";

interface User {
  object: ExportObject;
  findings: number;
  debtScore: number;
}

interface SapObject {
  sapObjectType: string;
  sapObject: string;
  successor: string;
  worstLevel: Level;
  findings: number;
  debtScore: number;
  users: Map<string, User>;
}

type Row = ImpactOutput["rows"][number];

/**
 * The findings turned round, as the report's "Impact by SAP object" (ZCL_CCR_IMPACT): one row
 * per SAP object that custom code uses, with the successor ATC names first, the worst level, the
 * debt of the findings, the custom objects that use it and how many of them are in use. The
 * findings that name no SAP object form one row with an empty type and name.
 */
export function impact(context: Context, input: ImpactInput): ImpactOutput {
  const loaded = version2(context.exports.choose(input.export), "impact_by_sap_object");
  const weights = loaded.data.summary.debtWeights as DebtWeights;
  const weightOf = (level: Level) => (level === "B" ? weights.b : level === "C" ? weights.c : level === "D" ? weights.d : 0);

  const sapObjects = new Map<string, SapObject>();
  // in the order of the objects, as the report reads them: the first successor named counts
  for (const object of [...loaded.data.objects].sort(byTypeAndName)) {
    for (const finding of object.findings) {
      const key = `${finding.sapObjectType}\u0000${finding.sapObject}`;
      let sapObject = sapObjects.get(key);
      if (sapObject === undefined) {
        sapObject = {
          sapObjectType: finding.sapObjectType,
          sapObject: finding.sapObject,
          successor: "",
          worstLevel: finding.level,
          findings: 0,
          debtScore: 0,
          users: new Map(),
        };
        sapObjects.set(key, sapObject);
      }
      sapObject.findings += 1;
      sapObject.debtScore += weightOf(finding.level);
      if (finding.level > sapObject.worstLevel) {
        sapObject.worstLevel = finding.level;
      }
      if (sapObject.successor === "") {
        sapObject.successor = finding.successor;
      }
      const userKey = objectKey(object.type, object.name);
      const user = sapObject.users.get(userKey) ?? { object, findings: 0, debtScore: 0 };
      user.findings += 1;
      user.debtScore += weightOf(finding.level);
      sapObject.users.set(userKey, user);
    }
  }

  const named = nameMatcher(input.sapObject);
  const levels = input.level ?? [];
  const sort = input.sort ?? "inUse";
  const matching = [...sapObjects.values()].filter(
    (s) => named(s.sapObject) && (levels.length === 0 || levels.includes(s.worstLevel)),
  );
  const rowOf = (s: SapObject): Row => ({
    sapObjectType: s.sapObjectType,
    sapObject: s.sapObject,
    successor: s.successor,
    worstLevel: s.worstLevel,
    findings: s.findings,
    debtScore: s.debtScore,
    objects: s.users.size,
    objectsInUse: [...s.users.values()].filter((u) => isInUse(u.object)).length,
  });
  const rows = matching
    .map((s) => ({ s, row: rowOf(s) }))
    .sort(
      ({ row: a }, { row: b }) =>
        (sort === "inUse"
          ? b.objectsInUse - a.objectsInUse || b.debtScore - a.debtScore
          : b.debtScore - a.debtScore || b.objectsInUse - a.objectsInUse) ||
        compareText(a.sapObjectType, b.sapObjectType) ||
        compareText(a.sapObject, b.sapObject),
    );

  const warnings = warningsOf(loaded);
  const findings = findingsWarning(loaded.data.objects);
  if (findings !== undefined) {
    warnings.push(findings);
  }
  const page = pageOf(rows, input.limit, input.offset, 50, 200);
  const result: ImpactOutput = {
    basis: basisOf(loaded),
    warnings,
    sort,
    total: page.total,
    offset: page.offset,
    limit: page.limit,
    rows: page.rows.map(({ row }) => row),
  };
  if (rows.length === 1) {
    // one SAP object: the custom objects that use it, as the double click in the report
    result.users = [...rows[0].s.users.values()]
      .sort(
        (a, b) =>
          Number(isInUse(b.object)) - Number(isInUse(a.object)) ||
          b.debtScore - a.debtScore ||
          byTypeAndName(a.object, b.object),
      )
      .map((u) => ({
        type: u.object.type,
        name: u.object.name,
        level: u.object.level,
        usage: u.object.usage,
        nextStep: u.object.nextStep,
        findings: u.findings,
        debtScore: u.debtScore,
      }));
  }
  return result;
}
