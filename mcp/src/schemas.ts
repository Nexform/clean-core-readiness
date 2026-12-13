// Input and output of the tools. The output schemas are sent with the tool list, and the SDK
// checks every answer against them; the types of the tool functions come from them.
import * as z from "zod";
import { LEVELS, NEXT_STEPS, PROPOSALS, USAGES } from "./model.js";

const level = z.enum(LEVELS);
const usage = z.enum(USAGES);
const proposal = z.enum(PROPOSALS);
const nextStep = z.enum(NEXT_STEPS);
const count = z.number().int();
// YYYY-MM-DD or null. With the pattern, zod writes anyOf [string, null]; a plain nullable string
// becomes the type array ["string", "null"], legal JSON Schema that some clients refuse
const date = z
  .string()
  .regex(/^[0-9]{4}-[0-9]{2}-[0-9]{2}$/)
  .nullable();
const text = z.string();

// ---- input ----------------------------------------------------------------------------------

const exportName = z
  .string()
  .optional()
  .describe("File name or run ID of the export. Default: the newest export (createdOn). list_exports lists them.");

function limit(fallback: number, max: number, what: string) {
  return z
    .number()
    .int()
    .min(1)
    .max(max)
    .optional()
    .describe(`How many ${what} to return: default ${fallback}, at most ${max}.`);
}

const offset = z.number().int().min(0).optional().describe("How many to skip, for the next page. Default 0.");

const pattern = (what: string) => z.string().optional().describe(`${what}; * and ? are wildcards, case does not matter.`);

export const summaryInput = z.object({ export: exportName });

export const listObjectsInput = z.object({
  export: exportName,
  level: z.array(level).optional().describe("Clean core levels, e.g. [\"C\", \"D\"]."),
  usage: z
    .array(usage)
    .optional()
    .describe("USED (measured), DERIVED (used, derived from a related object), UNKNOWN (cannot be measured; never unused), NOT USED."),
  proposal: z.array(proposal).optional(),
  nextStep: z.array(nextStep).optional(),
  type: z.array(text).optional().describe("Object types, e.g. [\"CLAS\", \"FUGR\"]."),
  package: pattern("Package, e.g. ZSALES*"),
  author: z.string().optional().describe("Author as the answers show it (AUTHOR-1, AUTHOR-2, ... unless user names are shown)."),
  upgradeRisk: z
    .boolean()
    .optional()
    .describe("true: only objects with findings that use an SAP object deleted in an upgrade (findingsUpgrade > 0); false: only objects without."),
  name: pattern("Object name"),
  sort: z
    .enum(["debtScore", "potentialScore", "executions", "name"])
    .optional()
    .describe("debtScore (default), potentialScore and executions from high to low; name from A to Z."),
  limit: limit(50, 200, "objects"),
  offset,
});

export const getObjectInput = z.object({
  export: exportName,
  type: text.describe("Object type, e.g. CLAS."),
  name: text.describe("Object name, e.g. ZCL_SALES_ORDER."),
});

export const retireCandidatesInput = z.object({
  export: exportName,
  package: pattern("Only objects of these packages"),
  limit: limit(20, 100, "packages"),
  offset,
});

export const quickWinsInput = z.object({
  export: exportName,
  limit: limit(50, 200, "objects"),
  offset,
});

export const impactInput = z.object({
  export: exportName,
  sapObject: pattern("Name of the SAP object, e.g. VBAK. When one SAP object fits, the answer lists the custom objects that use it"),
  level: z.array(level).optional().describe("Only SAP objects whose worst finding has one of these levels."),
  sort: z
    .enum(["inUse", "debtScore"])
    .optional()
    .describe("inUse (default, as the report): custom objects in use, then debt; debtScore: debt, then objects in use."),
  limit: limit(50, 200, "SAP objects"),
  offset,
});

export const packagesInput = z.object({
  export: exportName,
  limit: limit(50, 200, "packages"),
  offset,
});

export const compareInput = z.object({
  older: text.describe("File name or run ID of the earlier export."),
  newer: text.describe("File name or run ID of the later export, of the same checked system."),
  change: z
    .array(z.enum(["BETTER", "WORSE", "SAME"]))
    .optional()
    .describe("Only objects with this change. Default: WORSE, BETTER, and SAME with new or fixed findings."),
  limit: limit(50, 200, "objects"),
  offset,
});

export const listExportsInput = z.object({});

// ---- output ---------------------------------------------------------------------------------

const usageData = z.object({ description: text, system: text, from: date, to: date, days: count });

const basis = z.object({
  export: text,
  schemaVersion: count,
  toolVersion: text,
  createdOn: date,
  run: z.object({ title: text, id: text, checkedSystem: text }),
  usage: usageData,
});

const warnings = z.array(text);
const notice = text.optional();

const levelLine = z.object({
  level,
  objects: count,
  used: count,
  derived: count,
  unknown: count,
  notUsed: count,
  debtScore: count,
  potentialScore: count,
});

export const summaryOutput = z.object({
  basis,
  warnings,
  objects: count,
  cleanCoreShare: z.number(),
  unusedShare: z.number(),
  debtWeights: z.object({ b: count, c: count, d: count }).nullable(),
  levels: z.array(levelLine),
  totals: z.object({
    inUse: count,
    derived: count,
    unknown: count,
    notUsed: count,
    debtScore: count,
    potentialScore: count,
    retireCandidates: count,
  }),
  nextSteps: z.array(z.object({ nextStep, objects: count })),
  packageDepth: count.nullable(),
});

const objectRow = z.object({
  type: text,
  name: text,
  level,
  findingsB: count,
  findingsC: count,
  findingsD: count,
  findingsUpgrade: count,
  debtScore: count,
  potentialScore: count,
  usage,
  executions: count,
  lastUsed: date,
  proposal,
  nextStep,
  relatedBy: text,
  relatedObject: text,
  package: text,
  author: text,
});

export const listObjectsOutput = z.object({
  basis,
  warnings,
  notice,
  total: count,
  offset: count,
  limit: count,
  objects: z.array(objectRow),
});

const finding = z.object({
  check: text,
  code: text,
  level,
  include: text,
  line: count,
  message: text,
  sapObjectType: text,
  sapObject: text,
  successor: text,
});

const entryPoint = z.object({ type: text, kind: text, name: text, executions: count, lastUsed: date });

const fullObject = objectRow.extend({
  findingsSuccessor: count,
  findingsNeverRan: count,
  retireCluster: count,
  idleProcedures: z.array(text),
  findings: z.array(finding),
  entryPoints: z.array(entryPoint),
});

export const getObjectOutput = z.object({ basis, warnings, notice, object: fullObject });

const retireRow = z.object({
  type: text,
  name: text,
  proposal,
  level,
  debtScore: count,
  relatedBy: text,
  relatedObject: text,
  retireCluster: count,
  package: text,
  author: text,
});

export const retireCandidatesOutput = z.object({
  basis,
  warnings,
  notice: text,
  totals: z.object({
    objects: count,
    packages: count,
    clusters: count,
    proposals: z.array(z.object({ proposal, objects: count })),
  }),
  offset: count,
  limit: count,
  packages: z.array(
    z.object({
      package: text,
      candidates: count,
      clusters: z.array(z.object({ retireCluster: count, objects: z.array(retireRow) })),
      single: z.array(retireRow),
    }),
  ),
});

const successor = z.object({ sapObjectType: text, sapObject: text, successor: text });

export const quickWinsOutput = z.object({
  basis,
  warnings,
  totals: z.object({ deleteProcedure: count, useSuccessor: count }),
  total: count,
  offset: count,
  limit: count,
  deleteProcedure: z.array(
    z.object({
      type: text,
      name: text,
      level,
      usage,
      executions: count,
      debtScore: count,
      findingsNeverRan: count,
      idleProcedures: z.array(text),
      package: text,
    }),
  ),
  useSuccessor: z.array(
    z.object({
      type: text,
      name: text,
      level,
      usage,
      executions: count,
      debtScore: count,
      potentialScore: count,
      findingsSuccessor: count,
      successors: z.array(successor),
      package: text,
    }),
  ),
});

export const impactOutput = z.object({
  basis,
  warnings,
  sort: z.enum(["inUse", "debtScore"]),
  total: count,
  offset: count,
  limit: count,
  rows: z.array(
    z.object({
      sapObjectType: text,
      sapObject: text,
      successor: text,
      worstLevel: level,
      findings: count,
      debtScore: count,
      objects: count,
      objectsInUse: count,
    }),
  ),
  users: z
    .array(
      z.object({ type: text, name: text, level, usage, nextStep, findings: count, debtScore: count }),
    )
    .optional(),
});

export const packagesOutput = z.object({
  basis,
  warnings,
  packageDepth: count,
  total: count,
  offset: count,
  limit: count,
  packages: z.array(
    z.object({
      package: text,
      objects: count,
      cleanCoreShare: z.number(),
      debtScore: count,
      potentialScore: count,
      used: count,
      unknown: count,
      notUsed: count,
    }),
  ),
  trend: z.array(z.object({ date, run: text, cleanCoreShare: z.number(), debtScore: count })),
});

const change = z.enum(["BETTER", "WORSE", "SAME"]);
const scopeRow = z.object({ type: text, name: text, level, usage });

export const compareOutput = z.object({
  basis: z.object({ older: basis, newer: basis }),
  warnings,
  totals: z.object({
    compared: count,
    better: count,
    worse: count,
    same: count,
    findingsNew: count,
    findingsFixed: count,
    findingsNotListed: count,
    entered: count,
    left: count,
    debtScore: z.object({ older: count, newer: count }),
    cleanCoreShare: z.object({ older: z.number(), newer: z.number() }),
  }),
  total: count,
  offset: count,
  limit: count,
  objects: z.array(
    z.object({
      type: text,
      name: text,
      levelBefore: level,
      levelAfter: level,
      change,
      findingsFixed: count.nullable(),
      findingsNew: count.nullable(),
      debtScoreBefore: count,
      debtScoreAfter: count,
    }),
  ),
  entered: z.array(scopeRow),
  left: z.array(scopeRow),
});

export const listExportsOutput = z.object({
  authors: z.enum(["pseudonyms", "user names"]),
  exports: z.array(
    z.object({
      file: text,
      default: z.boolean(),
      schemaVersion: count,
      toolVersion: text,
      createdOn: date,
      run: z.object({ title: text, id: text, checkedSystem: text }),
      usage: usageData,
      objects: count,
      warnings,
    }),
  ),
  failed: z.array(z.object({ file: text, error: text })),
});

export type SummaryInput = z.infer<typeof summaryInput>;
export type SummaryOutput = z.infer<typeof summaryOutput>;
export type ListObjectsInput = z.infer<typeof listObjectsInput>;
export type ListObjectsOutput = z.infer<typeof listObjectsOutput>;
export type ObjectRow = z.infer<typeof objectRow>;
export type GetObjectInput = z.infer<typeof getObjectInput>;
export type GetObjectOutput = z.infer<typeof getObjectOutput>;
export type RetireCandidatesInput = z.infer<typeof retireCandidatesInput>;
export type RetireCandidatesOutput = z.infer<typeof retireCandidatesOutput>;
export type RetireRow = z.infer<typeof retireRow>;
export type QuickWinsInput = z.infer<typeof quickWinsInput>;
export type QuickWinsOutput = z.infer<typeof quickWinsOutput>;
export type ImpactInput = z.infer<typeof impactInput>;
export type ImpactOutput = z.infer<typeof impactOutput>;
export type PackagesInput = z.infer<typeof packagesInput>;
export type PackagesOutput = z.infer<typeof packagesOutput>;
export type CompareInput = z.infer<typeof compareInput>;
export type CompareOutput = z.infer<typeof compareOutput>;
export type ListExportsOutput = z.infer<typeof listExportsOutput>;
