// The MCP server: the nine read-only tools with their schemas. Every answer is the JSON result
// as structured content, and the same JSON as text for clients that read text only.
import { readFileSync } from "node:fs";
import { McpServer } from "@modelcontextprotocol/server";
import type { Context } from "./context.js";
import { ToolError } from "./errors.js";
import { log } from "./log.js";
import {
  compareInput,
  compareOutput,
  getObjectInput,
  getObjectOutput,
  impactInput,
  impactOutput,
  listExportsInput,
  listExportsOutput,
  listObjectsInput,
  listObjectsOutput,
  packagesInput,
  packagesOutput,
  quickWinsInput,
  quickWinsOutput,
  retireCandidatesInput,
  retireCandidatesOutput,
  summaryInput,
  summaryOutput,
} from "./schemas.js";
import { compare } from "./tools/compare.js";
import { getObject } from "./tools/getObject.js";
import { impact } from "./tools/impact.js";
import { listExports } from "./tools/listExports.js";
import { listObjects } from "./tools/listObjects.js";
import { packagesAndTrend } from "./tools/packagesAndTrend.js";
import { quickWins } from "./tools/quickWins.js";
import { retireCandidates } from "./tools/retireCandidates.js";
import { summary } from "./tools/summary.js";

export const VERSION: string = JSON.parse(readFileSync(new URL("../package.json", import.meta.url), "utf8")).version;

export const INSTRUCTIONS =
  "Answers questions about JSON exports of the Clean Core Readiness report (Z_CCR_READINESS): SAP custom " +
  "objects with their clean core level A-D, their ATC findings and their usage. The server computes every " +
  "figure: quote the figures, do not compute them again. Each answer names its basis (ATC run, checked " +
  "system, usage period) and warnings; pass the warnings on. State the basis as the answer gives it: do not " +
  "guess what kind of system the checked system is (development, test, production). Usage UNKNOWN means it " +
  "cannot be measured: never call such an object unused. Retire is a candidate, not a decision: the owner of " +
  "the code decides. When an answer carries a notice, repeat it word for word; when the user asks what to " +
  "retire or delete, repeat it even if there are no candidates. Start with summary; list_exports lists the " +
  "loaded files.";

const READ_ONLY = { readOnlyHint: true, idempotentHint: true, openWorldHint: false };

type Answer =
  | { content: { type: "text"; text: string }[]; structuredContent: Record<string, unknown> }
  | { content: { type: "text"; text: string }[]; isError: true };

/** The answer of a tool: its result, or the reason it has none as plain text */
function answer(run: () => object): Answer {
  try {
    const result = run() as Record<string, unknown>;
    return { content: [{ type: "text", text: JSON.stringify(result) }], structuredContent: result };
  } catch (error) {
    if (error instanceof ToolError) {
      return { content: [{ type: "text", text: error.message }], isError: true };
    }
    log(`internal error: ${error instanceof Error ? (error.stack ?? error.message) : String(error)}`);
    const reason = error instanceof Error ? error.message : String(error);
    return { content: [{ type: "text", text: `Internal error of the server: ${reason}` }], isError: true };
  }
}

export function createServer(context: Context): McpServer {
  const server = new McpServer(
    { name: "clean-core-readiness", version: VERSION },
    {
      instructions: INSTRUCTIONS,
      // the default logger writes debug lines to stdout, which carries the MCP messages
      logger: { warn: (...args: unknown[]) => log(args.map(String).join(" ")) },
    },
  );

  server.registerTool(
    "summary",
    {
      title: "Summary of an export",
      description:
        "Key figures of one export: the ATC run, checked system and usage data they rest on, warnings, clean " +
        "core share (levels A and B), unused share, debt weights, per level A-D the objects, their usage, debt " +
        "score and potential score, and the objects per next step. Start here.",
      inputSchema: summaryInput,
      outputSchema: summaryOutput,
      annotations: READ_ONLY,
    },
    async (input) => answer(() => summary(context, input)),
  );

  server.registerTool(
    "list_objects",
    {
      title: "List objects",
      description:
        "The objects of an export that pass the filters (level, usage, proposal, next step, type, package, " +
        "author, upgrade risk, name), sorted by debt score (default), potential score, executions or name, " +
        "one page at a time; total counts every match. The findings of an object come from get_object.",
      inputSchema: listObjectsInput,
      outputSchema: listObjectsOutput,
      annotations: READ_ONLY,
    },
    async (input) => answer(() => listObjects(context, input)),
  );

  server.registerTool(
    "get_object",
    {
      title: "Get one object",
      description:
        "Everything the export holds about one object: level and findings (include, line, the SAP object used " +
        "and its successor), procedures that never ran, entry points (what started its code, to know whom a " +
        "change affects and what to test), usage and why (relatedBy, relatedObject), proposal, next step and " +
        "retire cluster.",
      inputSchema: getObjectInput,
      outputSchema: getObjectOutput,
      annotations: READ_ONLY,
    },
    async (input) => answer(() => getObject(context, input)),
  );

  server.registerTool(
    "retire_candidates",
    {
      title: "Retire candidates",
      description:
        "Objects that did not run in the usage data and are proposed for retirement (RETIRE, RETIRE WITH BDEF, " +
        "RETIRE WITH ENHO), grouped by package. The objects of one retire cluster refer to each other: they go " +
        "together or not at all. Retire is a candidate: the owner of the code decides, so ask the owners.",
      inputSchema: retireCandidatesInput,
      outputSchema: retireCandidatesOutput,
      annotations: READ_ONLY,
    },
    async (input) => answer(() => retireCandidates(context, input)),
  );

  server.registerTool(
    "quick_wins",
    {
      title: "Quick wins",
      description:
        "Objects in use (USED or DERIVED) whose next step removes debt with little risk: first DELETE PROCEDURE " +
        "(findings in procedures that never ran, listed in idleProcedures), then USE SUCCESSOR (SAP names a " +
        "successor for the SAP object used); each by debt score, then potential score.",
      inputSchema: quickWinsInput,
      outputSchema: quickWinsOutput,
      annotations: READ_ONLY,
    },
    async (input) => answer(() => quickWins(context, input)),
  );

  server.registerTool(
    "impact_by_sap_object",
    {
      title: "Impact by SAP object",
      description:
        "The findings turned round: one row per SAP object that custom code uses, with its successor, the worst " +
        "level, the debt of its findings, and how many custom objects use it and how many of those are in use. " +
        "By default the SAP objects that code in use depends on most come first, as in the report. When the " +
        "sapObject pattern fits one SAP object, the answer lists the custom objects that use it. A row with an " +
        "empty SAP object holds the findings that name none.",
      inputSchema: impactInput,
      outputSchema: impactOutput,
      annotations: READ_ONLY,
    },
    async (input) => answer(() => impact(context, input)),
  );

  server.registerTool(
    "packages_and_trend",
    {
      title: "Packages and trend",
      description:
        "The packages of an export with the highest debt score first (rolled up to packageDepth as the report " +
        "wrote them), and the trend over the runs of the ATC run series: clean core share and debt score per run.",
      inputSchema: packagesInput,
      outputSchema: packagesOutput,
      annotations: READ_ONLY,
    },
    async (input) => answer(() => packagesAndTrend(context, input)),
  );

  server.registerTool(
    "compare",
    {
      title: "Compare two exports",
      description:
        "Compares two exports of the same checked system: per object the level before and after (BETTER, WORSE, " +
        "SAME) and the findings fixed and new, matched by check and message code, not by line, as the report " +
        "does. Objects that entered or left the scope are listed apart (up to limit each; totals count all).",
      inputSchema: compareInput,
      outputSchema: compareOutput,
      annotations: READ_ONLY,
    },
    async (input) => answer(() => compare(context, input)),
  );

  server.registerTool(
    "list_exports",
    {
      title: "List the loaded exports",
      description:
        "The loaded export files, oldest first, with run, checked system, usage data, date, object count and " +
        "warnings; which one the tools use when no export is named; and the files that failed to load, with the " +
        "reason.",
      inputSchema: listExportsInput,
      outputSchema: listExportsOutput,
      annotations: READ_ONLY,
    },
    async () => answer(() => listExports(context)),
  );

  return server;
}
