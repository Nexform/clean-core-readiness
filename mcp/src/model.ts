// The JSON export of the report Z_CCR_READINESS, schema version 2, with the member names the
// report writes (ZCL_CCR_EXPORT; docs/export.md). The loader keeps only the members listed
// here: members of later releases are ignored.

export const LEVELS = ["A", "B", "C", "D"] as const;
export type Level = (typeof LEVELS)[number];

export const USAGES = ["USED", "DERIVED", "UNKNOWN", "NOT USED"] as const;
export type Usage = (typeof USAGES)[number];

export const PROPOSALS = [
  "KEEP",
  "REMEDIATE",
  "REMEDIATE FIRST",
  "RETIRE",
  "RETIRE WITH BDEF",
  "RETIRE WITH ENHO",
] as const;
export type Proposal = (typeof PROPOSALS)[number];

export const RETIRE_PROPOSALS: readonly Proposal[] = ["RETIRE", "RETIRE WITH BDEF", "RETIRE WITH ENHO"];

export const NEXT_STEPS = ["RETIRE", "DELETE PROCEDURE", "USE SUCCESSOR", "REMEDIATE", "NONE"] as const;
export type NextStep = (typeof NEXT_STEPS)[number];

export interface Finding {
  check: string;
  code: string;
  level: Level;
  include: string;
  line: number;
  message: string;
  sapObjectType: string;
  sapObject: string;
  successor: string;
}

export interface EntryPoint {
  type: string;
  kind: string;
  name: string;
  executions: number;
  lastUsed: string | null;
}

export interface ExportObject {
  type: string;
  name: string;
  level: Level;
  findingsB: number;
  findingsC: number;
  findingsD: number;
  findingsUpgrade: number;
  findingsSuccessor: number;
  findingsNeverRan: number;
  debtScore: number;
  potentialScore: number;
  usage: Usage;
  executions: number;
  lastUsed: string | null;
  proposal: Proposal;
  nextStep: NextStep;
  relatedBy: string;
  relatedObject: string;
  retireCluster: number;
  package: string;
  author: string;
  idleProcedures: string[];
  findings: Finding[];
  entryPoints: EntryPoint[];
}

export interface LevelLine {
  level: Level;
  objects: number;
  used: number;
  derived: number;
  unknown: number;
  notUsed: number;
  debtScore: number;
  potentialScore: number;
}

export interface PackageLine {
  package: string;
  objects: number;
  cleanCoreShare: number;
  debtScore: number;
  potentialScore: number;
  used: number;
  unknown: number;
  notUsed: number;
}

export interface TrendPoint {
  date: string | null;
  run: string;
  cleanCoreShare: number;
  debtScore: number;
}

export interface Run {
  title: string;
  id: string;
  checkedSystem: string;
}

export interface UsageData {
  description: string;
  system: string;
  from: string | null;
  to: string | null;
  days: number;
}

export interface DebtWeights {
  b: number;
  c: number;
  d: number;
}

/** One export. A file of schema version 1 is read into the same shape, with defaults. */
export interface ExportData {
  schemaVersion: 1 | 2;
  tool: string;
  version: string;
  createdOn: string | null;
  run: Run;
  usage: UsageData;
  summary: {
    cleanCoreShare: number;
    unusedShare: number;
    /** null in version 1 */
    debtWeights: DebtWeights | null;
    levels: LevelLine[];
  };
  /** null in version 1 */
  packageDepth: number | null;
  packages: PackageLine[];
  trend: TrendPoint[];
  objects: ExportObject[];
}

/** Used or used (derived). Usage UNKNOWN is neither used nor unused. */
export function isInUse(object: ExportObject): boolean {
  return object.usage === "USED" || object.usage === "DERIVED";
}

/** A Retire proposal on an object that did not run. */
export function isRetireCandidate(object: ExportObject): boolean {
  return RETIRE_PROPOSALS.includes(object.proposal) && object.usage === "NOT USED";
}

/** The findings that the counts of the object give: B, C and D. */
export function findingsCounted(object: ExportObject): number {
  return object.findingsB + object.findingsC + object.findingsD;
}

/** findings[] lists every finding that the counts of the object give. */
export function findingsListed(object: ExportObject): boolean {
  return object.findings.length >= findingsCounted(object);
}

/** Key of an object: type and name, upper case. */
export function objectKey(type: string, name: string): string {
  return `${type.trim().toUpperCase()} ${name.trim().toUpperCase()}`;
}

/** Order of characters, as ABAP sorts: no locale. */
export function compareText(a: string, b: string): number {
  return a < b ? -1 : a > b ? 1 : 0;
}

/** Type, then name: the order of the objects in the export. */
export function byTypeAndName(a: ExportObject, b: ExportObject): number {
  return compareText(a.type, b.type) || compareText(a.name, b.name);
}

/** Percent with one decimal, rounded half up as the report rounds it. */
export function share(part: number, whole: number): number {
  return whole === 0 ? 0 : Math.round((part * 1000) / whole) / 10;
}
