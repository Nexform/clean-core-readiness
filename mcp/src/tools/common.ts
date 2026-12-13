import type { Authors } from "../authors.js";
import { ToolError } from "../errors.js";
import type { LoadedExport } from "../load.js";
import type { ExportObject } from "../model.js";
import type { ObjectRow } from "../schemas.js";

/** The export, if it has schema version 2; a file of version 1 gives counts only. */
export function version2(loaded: LoadedExport, tool: string): LoadedExport {
  if (loaded.data.schemaVersion === 1) {
    throw new ToolError(
      `${loaded.file} has schema version 1 (release 0.7) and gives counts only: ${tool} cannot read it, ` +
        "summary can. Export again with release 1.0.",
    );
  }
  return loaded;
}

/** One page of the rows: limit within 1 and max, offset from 0 */
export function pageOf<T>(
  rows: readonly T[],
  limit: number | undefined,
  offset: number | undefined,
  fallback: number,
  max: number,
): { total: number; offset: number; limit: number; rows: T[] } {
  const size = Math.min(Math.max(limit ?? fallback, 1), max);
  const from = Math.max(offset ?? 0, 0);
  return { total: rows.length, offset: from, limit: size, rows: rows.slice(from, from + size) };
}

/** An object as a row of a list: its figures, without findings, procedures and entry points */
export function objectRow(object: ExportObject, authors: Authors): ObjectRow {
  return {
    type: object.type,
    name: object.name,
    level: object.level,
    findingsB: object.findingsB,
    findingsC: object.findingsC,
    findingsD: object.findingsD,
    findingsUpgrade: object.findingsUpgrade,
    debtScore: object.debtScore,
    potentialScore: object.potentialScore,
    usage: object.usage,
    executions: object.executions,
    lastUsed: object.lastUsed,
    proposal: object.proposal,
    nextStep: object.nextStep,
    relatedBy: object.relatedBy,
    relatedObject: object.relatedObject,
    package: object.package,
    author: authors.shown(object.author),
  };
}

/** How many objects pass the test */
export function countOf(objects: readonly ExportObject[], test: (object: ExportObject) => boolean): number {
  return objects.reduce((sum, object) => sum + (test(object) ? 1 : 0), 0);
}

/** Sum of a figure over the objects */
export function sumOf(objects: readonly ExportObject[], figure: (object: ExportObject) => number): number {
  return objects.reduce((sum, object) => sum + figure(object), 0);
}
