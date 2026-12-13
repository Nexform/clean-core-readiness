import { basisOf, noticeFirst, retireNotice, warningsOf } from "../basis.js";
import type { Context } from "../context.js";
import { byTypeAndName, compareText, type ExportObject } from "../model.js";
import { nameMatcher } from "../pattern.js";
import type { ListObjectsInput, ListObjectsOutput } from "../schemas.js";
import { objectRow, pageOf, version2 } from "./common.js";

type Order = (a: ExportObject, b: ExportObject) => number;

const ORDERS: Record<NonNullable<ListObjectsInput["sort"]>, Order> = {
  debtScore: (a, b) => b.debtScore - a.debtScore,
  potentialScore: (a, b) => b.potentialScore - a.potentialScore,
  executions: (a, b) => b.executions - a.executions,
  name: (a, b) => compareText(a.name, b.name),
};

/** The objects that pass every filter, in the order asked for, one page at a time. */
export function listObjects(context: Context, input: ListObjectsInput): ListObjectsOutput {
  const loaded = version2(context.exports.choose(input.export), "list_objects");
  const { authors } = context;
  const inPackage = nameMatcher(input.package);
  const named = nameMatcher(input.name);
  const types = (input.type ?? []).map((type) => type.trim().toUpperCase()).filter((type) => type !== "");
  const anyOf = <T>(values: readonly T[] | undefined, value: T) => values === undefined || values.length === 0 || values.includes(value);

  const order = ORDERS[input.sort ?? "debtScore"];
  const rows = loaded.data.objects
    .filter(
      (o) =>
        anyOf(input.level, o.level) &&
        anyOf(input.usage, o.usage) &&
        anyOf(input.proposal, o.proposal) &&
        anyOf(input.nextStep, o.nextStep) &&
        anyOf(types, o.type.toUpperCase()) &&
        inPackage(o.package) &&
        named(o.name) &&
        (input.author === undefined || input.author.trim() === "" || authors.is(o.author, input.author)) &&
        (input.upgradeRisk === undefined || input.upgradeRisk === o.findingsUpgrade > 0),
    )
    .sort((a, b) => order(a, b) || byTypeAndName(a, b));

  const page = pageOf(rows, input.limit, input.offset, 50, 200);
  const objects = page.rows.map((o) => objectRow(o, authors));
  const notice = retireNotice(objects);
  return {
    basis: basisOf(loaded),
    warnings: noticeFirst(warningsOf(loaded), notice),
    ...notice,
    total: page.total,
    offset: page.offset,
    limit: page.limit,
    objects,
  };
}
