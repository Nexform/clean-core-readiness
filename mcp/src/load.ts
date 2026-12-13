// Reads one JSON export: the file, the JSON, the check against the JSON Schema (schema version
// 2), or the reading of a file of release 0.7 (schema version 1, no schemaVersion member).
import { readFileSync, statSync } from "node:fs";
import { basename } from "node:path";
import { Ajv2020, type ErrorObject, type ValidateFunction } from "ajv/dist/2020.js";
import {
  LEVELS,
  NEXT_STEPS,
  PROPOSALS,
  USAGES,
  isInUse,
  objectKey,
  share,
  type EntryPoint,
  type ExportData,
  type ExportObject,
  type Finding,
  type LevelLine,
  type PackageLine,
  type TrendPoint,
} from "./model.js";

/** An export that loaded. */
export interface LoadedExport {
  /** File name without folder */
  file: string;
  path: string;
  /** Time of the last change of the file, in milliseconds */
  modified: number;
  data: ExportData;
  /** The objects by objectKey */
  objects: Map<string, ExportObject>;
  /** What the loading found: counts of the summary that differ from the objects */
  loadWarnings: string[];
}

/** A file that cannot be read as an export; the message says why, in plain text. */
export class LoadError extends Error {}

const SCHEMA = new URL("./schema/clean-core-readiness.schema.json", import.meta.url);
const DATE = /^[0-9]{4}-[0-9]{2}-[0-9]{2}$/;
const ERRORS_SHOWN = 10;

let validate: ValidateFunction | undefined;

function validator(): ValidateFunction {
  validate ??= new Ajv2020({ allErrors: true, allowUnionTypes: true, logger: false }).compile(
    JSON.parse(readFileSync(SCHEMA, "utf8")),
  );
  return validate;
}

/** Reads the export in the file; throws LoadError. */
export function loadExport(path: string): LoadedExport {
  const file = basename(path);
  let text: string;
  let modified: number;
  try {
    text = readFileSync(path, "utf8");
    modified = statSync(path).mtimeMs;
  } catch (error) {
    throw new LoadError(readFailure(path, error));
  }

  let raw: unknown;
  try {
    // the report saves UTF-8; a byte order mark in front is not part of the JSON
    raw = JSON.parse(text.replace(/^\uFEFF/, ""));
  } catch (error) {
    throw new LoadError(`Invalid JSON in ${file}: ${messageOf(error)}`);
  }
  if (!isRecord(raw)) {
    throw new LoadError(`Not an export of Clean Core Readiness: the content of ${file} is not a JSON object.`);
  }

  const data = raw.schemaVersion === undefined ? readVersion1(raw, file) : readVersion2(raw, file);
  const objects = new Map<string, ExportObject>();
  let duplicates = 0;
  for (const object of data.objects) {
    const key = objectKey(object.type, object.name);
    if (objects.has(key)) {
      duplicates += 1;
    } else {
      objects.set(key, object);
    }
  }
  const loadWarnings: string[] = [];
  if (duplicates > 0) {
    const what = duplicates === 1 ? "an object" : `${duplicates} objects`;
    loadWarnings.push(`${file} lists ${what} twice; the first entry counts.`);
    data.objects = [...objects.values()];
  }
  if (data.schemaVersion === 2) {
    const differences = levelDifferences(data);
    if (differences.length > 0) {
      loadWarnings.push(
        `summary.levels of ${file} does not match its objects (${differences.slice(0, 3).join("; ")}). ` +
          "The tools count from the objects; summary shows summary.levels as the file has it.",
      );
    }
  }
  return { file, path, modified, data, objects, loadWarnings };
}

/** One line per level A-D, counted from the objects. */
export function levelLinesOf(objects: readonly ExportObject[]): LevelLine[] {
  return LEVELS.map((level) => {
    const line: LevelLine = { level, objects: 0, used: 0, derived: 0, unknown: 0, notUsed: 0, debtScore: 0, potentialScore: 0 };
    for (const object of objects) {
      if (object.level !== level) {
        continue;
      }
      line.objects += 1;
      line.used += isInUse(object) ? 1 : 0;
      line.derived += object.usage === "DERIVED" ? 1 : 0;
      line.unknown += object.usage === "UNKNOWN" ? 1 : 0;
      line.notUsed += object.usage === "NOT USED" ? 1 : 0;
      line.debtScore += object.debtScore;
      line.potentialScore += object.potentialScore;
    }
    return line;
  });
}

function readVersion2(raw: Record<string, unknown>, file: string): ExportData {
  const version = raw.schemaVersion;
  if (typeof version === "number" && Number.isInteger(version) && version > 2) {
    throw new LoadError(
      `Unsupported schema version ${version} in ${file}: this server reads schema versions 1 and 2. ` +
        "A newer release of the server reads it.",
    );
  }
  const check = validator();
  if (!check(raw)) {
    throw new LoadError(`Schema check failed for ${file}:\n${errorLines(check.errors ?? [])}`);
  }
  // the schema check passed: every member below exists and has its type
  const valid = raw as unknown as ExportData;
  return {
    schemaVersion: 2,
    tool: valid.tool,
    version: valid.version,
    createdOn: valid.createdOn,
    run: { title: valid.run.title, id: valid.run.id, checkedSystem: valid.run.checkedSystem },
    usage: {
      description: valid.usage.description,
      system: valid.usage.system,
      from: valid.usage.from,
      to: valid.usage.to,
      days: valid.usage.days,
    },
    summary: {
      cleanCoreShare: valid.summary.cleanCoreShare,
      unusedShare: valid.summary.unusedShare,
      debtWeights: {
        b: valid.summary.debtWeights!.b,
        c: valid.summary.debtWeights!.c,
        d: valid.summary.debtWeights!.d,
      },
      levels: valid.summary.levels.map(levelLine),
    },
    packageDepth: valid.packageDepth,
    packages: valid.packages.map(packageLine),
    trend: valid.trend.map(trendPoint),
    objects: valid.objects.map(exportObject),
  };
}

function levelLine(line: LevelLine): LevelLine {
  const { level, objects, used, derived, unknown, notUsed, debtScore, potentialScore } = line;
  return { level, objects, used, derived, unknown, notUsed, debtScore, potentialScore };
}

function packageLine(line: PackageLine): PackageLine {
  const { objects, cleanCoreShare, debtScore, potentialScore, used, unknown, notUsed } = line;
  return { package: line.package, objects, cleanCoreShare, debtScore, potentialScore, used, unknown, notUsed };
}

function trendPoint(point: TrendPoint): TrendPoint {
  const { date, run, cleanCoreShare, debtScore } = point;
  return { date, run, cleanCoreShare, debtScore };
}

function finding(item: Finding): Finding {
  const { check, code, level, include, line, message, sapObjectType, sapObject, successor } = item;
  return { check, code, level, include, line, message, sapObjectType, sapObject, successor };
}

function entryPoint(item: EntryPoint): EntryPoint {
  const { type, kind, name, executions, lastUsed } = item;
  return { type, kind, name, executions, lastUsed };
}

function exportObject(o: ExportObject): ExportObject {
  return {
    type: o.type,
    name: o.name,
    level: o.level,
    findingsB: o.findingsB,
    findingsC: o.findingsC,
    findingsD: o.findingsD,
    findingsUpgrade: o.findingsUpgrade,
    findingsSuccessor: o.findingsSuccessor,
    findingsNeverRan: o.findingsNeverRan,
    debtScore: o.debtScore,
    potentialScore: o.potentialScore,
    usage: o.usage,
    executions: o.executions,
    lastUsed: o.lastUsed,
    proposal: o.proposal,
    nextStep: o.nextStep,
    relatedBy: o.relatedBy,
    relatedObject: o.relatedObject,
    retireCluster: o.retireCluster,
    package: o.package,
    author: o.author,
    idleProcedures: [...o.idleProcedures],
    findings: o.findings.map(finding),
    entryPoints: o.entryPoints.map(entryPoint),
  };
}

// Release 0.7 wrote no schemaVersion, no packages, and per object no package, author, findings,
// procedures or entry points (docs/export.md). Only counts are read from it: the objects need a
// type, a name, a level and a usage; every other member is read where it is there.
function readVersion1(raw: Record<string, unknown>, file: string): ExportData {
  const objects = raw.objects;
  if (!Array.isArray(objects) || !objects.every(isVersion1Object)) {
    throw new LoadError(
      `Not an export of Clean Core Readiness: ${file} has no schemaVersion, and not every object in it ` +
        "has a type, a name, a level A to D and a usage.",
    );
  }
  const run = isRecord(raw.run) ? raw.run : {};
  const usage = isRecord(raw.usage) ? raw.usage : {};
  const read: ExportObject[] = objects.map((o) => ({
    type: text(o.type),
    name: text(o.name),
    level: o.level as ExportObject["level"],
    findingsB: count(o.findingsB),
    findingsC: count(o.findingsC),
    findingsD: count(o.findingsD),
    findingsUpgrade: count(o.findingsUpgrade),
    findingsSuccessor: count(o.findingsSuccessor),
    findingsNeverRan: count(o.findingsNeverRan),
    debtScore: count(o.debtScore),
    potentialScore: count(o.potentialScore),
    usage: o.usage as ExportObject["usage"],
    executions: count(o.executions),
    lastUsed: date(o.lastUsed),
    proposal: oneOf(PROPOSALS, o.proposal, "KEEP"),
    nextStep: oneOf(NEXT_STEPS, o.nextStep, "NONE"),
    relatedBy: text(o.relatedBy),
    relatedObject: text(o.relatedObject),
    retireCluster: 0,
    package: "",
    author: "",
    idleProcedures: [],
    findings: [],
    entryPoints: [],
  }));
  const levels = levelLinesOf(read);
  const total = read.length;
  return {
    schemaVersion: 1,
    tool: text(raw.tool),
    version: text(raw.version),
    createdOn: date(raw.createdOn),
    run: { title: text(run.title), id: text(run.id), checkedSystem: text(run.checkedSystem) },
    usage: {
      description: text(usage.description),
      system: text(usage.system),
      from: date(usage.from),
      to: date(usage.to),
      days: count(usage.days),
    },
    summary: {
      cleanCoreShare: share(levels[0].objects + levels[1].objects, total),
      unusedShare: share(read.filter((o) => o.usage === "NOT USED").length, total),
      debtWeights: null,
      levels,
    },
    packageDepth: null,
    packages: [],
    trend: [],
    objects: read,
  };
}

function isVersion1Object(value: unknown): value is Record<string, unknown> {
  return (
    isRecord(value) &&
    typeof value.type === "string" &&
    typeof value.name === "string" &&
    LEVELS.includes(value.level as never) &&
    USAGES.includes(value.usage as never)
  );
}

const LEVEL_FIELDS = ["objects", "used", "derived", "unknown", "notUsed", "debtScore", "potentialScore"] as const;

/** "level C objects: 7 in summary.levels, 6 in the objects", one per field that differs */
function levelDifferences(data: ExportData): string[] {
  const differences: string[] = [];
  for (const counted of levelLinesOf(data.objects)) {
    const written = data.summary.levels.find((line) => line.level === counted.level);
    for (const field of LEVEL_FIELDS) {
      const value = written?.[field] ?? 0;
      if (value !== counted[field]) {
        differences.push(`level ${counted.level} ${field}: ${value} in summary.levels, ${counted[field]} in the objects`);
      }
    }
  }
  return differences;
}

/** "  /objects/17/usage: must be one of USED, DERIVED, UNKNOWN, NOT USED", at most ten lines */
function errorLines(errors: readonly ErrorObject[]): string {
  const lines = [...new Set(errors.map(describe))];
  const shown = lines.slice(0, ERRORS_SHOWN).map((line) => `  ${line}`);
  if (lines.length > ERRORS_SHOWN) {
    shown.push(`  and ${lines.length - ERRORS_SHOWN} more`);
  }
  return shown.join("\n");
}

function describe(error: ErrorObject): string {
  const at = error.instancePath === "" ? "/" : error.instancePath;
  const params = error.params as Record<string, unknown>;
  switch (error.keyword) {
    case "required":
      return `${error.instancePath}/${String(params.missingProperty)}: missing`;
    case "enum":
      return `${at}: must be one of ${(params.allowedValues as unknown[]).join(", ")}`;
    case "const":
      return `${at}: must be ${JSON.stringify(params.allowedValue)}`;
    default:
      return `${at}: ${error.message ?? error.keyword}`;
  }
}

function readFailure(path: string, error: unknown): string {
  const code = (error as NodeJS.ErrnoException).code;
  if (code === "ENOENT") {
    return `File not found: ${path}`;
  }
  if (code === "EISDIR") {
    return `${path} is a folder. In CCR_FILES a folder stands for its clean-core-*.json files.`;
  }
  if (code === "EACCES" || code === "EPERM") {
    return `No permission to read ${path}`;
  }
  return `Cannot read ${path}: ${messageOf(error)}`;
}

function messageOf(error: unknown): string {
  return error instanceof Error ? error.message : String(error);
}

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === "object" && value !== null && !Array.isArray(value);
}

function text(value: unknown): string {
  return typeof value === "string" ? value : "";
}

function count(value: unknown): number {
  return typeof value === "number" && Number.isFinite(value) && value >= 0 ? value : 0;
}

function date(value: unknown): string | null {
  return typeof value === "string" && DATE.test(value) ? value : null;
}

function oneOf<T extends string>(values: readonly T[], value: unknown, fallback: T): T {
  return values.includes(value as T) ? (value as T) : fallback;
}
