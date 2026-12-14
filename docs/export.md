# Export: JSON file and HTML summary

A complete example, built from synthetic data: [`sample/clean-core-sample.json`](sample/clean-core-sample.json) and [`sample/clean-core-sample.html`](sample/clean-core-sample.html).

The report writes the result of an assessment to a file on your PC. Choose the output on the selection screen:

- **JSON file (download)**: every object of the scope, with the figures of the worklist. It is meant for scripts, spreadsheets and agents.
- **HTML page (download)**: one page with the key figures and the top of the worklist. It has no outside resources, so you can open it in any browser, attach it to a mail or show it in a steering meeting.

Both files are UTF-8. The name proposed is `clean-core-<ATC run ID>.json` or `.html`.

## JSON

The figures below are those of the sample; `…` stands for content left out here.

```json
{
  "schemaVersion": 2,
  "tool": "clean-core-readiness",
  "version": "1.1.0",
  "createdOn": "2026-12-06",
  "run": { "title": "…", "id": "…", "checkedSystem": "DEV" },
  "usage": { "description": "…", "system": "PRD", "from": "2025-12-01", "to": "2026-11-30", "days": 365 },
  "summary": {
    "cleanCoreShare": 50,
    "unusedShare": 22.2,
    "debtWeights": { "b": 1, "c": 3, "d": 10 },
    "levels": [
      { "level": "A", "objects": 8, "used": 6, "derived": 5, "unknown": 1, "notUsed": 1,
        "debtScore": 0, "potentialScore": 0 }
    ]
  },
  "packageDepth": 0,
  "packages": [ … ],
  "trend": [ … ],
  "objects": [
    { "type": "CLAS", "name": "ZCL_SALES_LEGACY_API", "level": "C",
      "findingsB": 0, "findingsC": 1, "findingsD": 0, "findingsUpgrade": 0,
      "findingsSuccessor": 0, "findingsNeverRan": 1, "debtScore": 3, "potentialScore": 0,
      "usage": "USED", "executions": 96, "lastUsed": "2026-11-17",
      "proposal": "REMEDIATE", "nextStep": "DELETE PROCEDURE",
      "relatedBy": "", "relatedObject": "", "retireCluster": 0,
      "package": "ZSALES_LEGACY", "author": "DEV_BEN",
      "idleProcedures": [ … ], "findings": [ … ], "entryPoints": [ … ] }
  ]
}
```

| Member | Meaning |
|---|---|
| `summary.cleanCoreShare` | Objects at level A or B, in percent of all objects in scope |
| `summary.unusedShare` | Objects that did not run (`NOT USED`), in percent of all objects in scope; unknown usage does not count |
| `summary.debtWeights` | The weight of one finding per level behind every `debtScore` and `potentialScore` of the file |
| `summary.levels[]` | One entry per level A–D. `used` counts measured and derived usage; `derived` is the part of it that is derived |
| `objects[].level` | Clean core level: the worst level among the clean core findings, A without findings |
| `objects[].debtScore` | Findings weighted by level with `summary.debtWeights`; by default B 1, C 3, D 10 (the weights of this tool, not SAP's) |
| `objects[].potentialScore` | The debt of the findings whose SAP object has a successor (codes `*_SUC`) |
| `objects[].findingsNeverRan` | For an object that ran: findings in procedures that never ran |
| `objects[].usage` | `USED`, `DERIVED` (used, derived from a related object), `UNKNOWN`, `NOT USED` |
| `objects[].executions` | Executions in the usage data; 0 for derived and unknown usage |
| `objects[].lastUsed` | Last use, or `null`; for derived usage the last use of the related object |
| `objects[].proposal` | `KEEP`, `REMEDIATE`, `REMEDIATE FIRST`, `RETIRE`, `RETIRE WITH BDEF`, `RETIRE WITH ENHO` |
| `objects[].nextStep` | `RETIRE`, `DELETE PROCEDURE`, `USE SUCCESSOR`, `REMEDIATE`, `NONE` |
| `objects[].relatedBy`, `relatedObject` | Why the usage is unknown or derived (`BDEF`, `SUPERCLASS`, `AMDP`, `REFERRER`, `MAINTAINS`, `ENHO`, `SERVICE`, `POOL`, `BADI CLASS`, `ENTITY`, `IMPL CLASS`, `CDS`, `ASSOCIATION`), or the idle code that goes with an object to retire. `LOCAL REFERRER`: only code in a local package refers to the object, which does not count as use. `NO CONSUMER` without an object: nothing names an object whose usage is not measured |
| `objects[].retireCluster` | Number of the group of objects to retire that refer to each other: they go together or not at all. `0` for every other object |
| `trend[]` | One element per run of the ATC run series up to the assessed run, oldest first: `date`, `run` (title), `cleanCoreShare`, `debtScore`, for the objects of this file by the findings of that run. Empty for a run without a run series or without an earlier run. At most 12 runs |
| `packageDepth` | Depth of the package tree to which `packages` is rolled up: a package deeper in the tree counts in the package above it at that depth. 0 when every package stands for itself. `objects[].package` is always the package of the object |
| `packages[]` | One element per package: `package`, `objects`, `cleanCoreShare` (objects at level A or B in percent), `debtScore`, `potentialScore`, `used` (measured or derived), `unknown`, `notUsed` |
| `schemaVersion` | `2`. Version 1 (0.7) had no `schemaVersion`, no `packages`, and per object none of the members below |
| `objects[].package`, `objects[].author` | The package of the object and the user who created it (`TADIR`) |
| `objects[].idleProcedures[]` | For an object in use: the procedures with clean core findings that never ran, as `CLASS=>METHOD` or by name (form, function module) |
| `objects[].findings[]` | The clean core findings of the object: `check`, `code`, `level`, `include`, `line`, `message`, `sapObjectType`, `sapObject` (the SAP object the code uses) and `successor` (the names ATC gives, separated by a comma, each once). The findings are in the order of include and line. Message texts come from ATC; there is still no source code in the file |
| `objects[].entryPoints[]` | For an object that ran: what started its code in the usage data, the entry point with the most executions first, at most ten. `type` is the root type of the usage data (`T` transaction, `S` report, `B` batch job, `C` remote function call, `U` URL, `O` OData V2, `4` OData V4, `V` update task, `D` daemon, `A` InA service, `Q` SQL service, `I` initial), `kind` the same in words, `name` the transaction, report, job, function module or service path, `executions` the runs of the procedures of the object under it, `lastUsed`. Names of type `U` arrive cut at the front |
| `usage` | With several usage data sets: `description` and `system` joined with ` + ` (each system once), `from` the earliest and `to` the latest day, `days` those of the longest data set |

The JSON holds no source code: object names, figures and, per finding, the message text of ATC and the name of the SAP object.

### Compatibility

Schema version 2 is the format of release 1.0, and it stays: a later release may add members, and it does not rename or remove a member or change what one means. A reader should ignore members it does not know. A change that would break a reader gets a new `schemaVersion`.

The JSON Schema of version 2 is [`schema/clean-core-readiness.schema.json`](schema/clean-core-readiness.schema.json) (draft 2020-12). It requires every member that release 1.0 writes and allows members it does not list. `level`, `usage`, `proposal` and `nextStep` have a closed set of values: a new value there would need a new `schemaVersion`. `relatedBy` and the type of an entry point are open. CI checks the sample against the schema. To check your own file: `npm ci`, then `node scripts/check-schema.mjs <file>`; it reads the file and writes nothing.

## HTML summary

The page shows:

- the ATC run and the usage data it rests on;
- tiles with the clean core share, the debt score with its weights, the potential score, the objects in use, the unused share and the objects to retire;
- the trend over the runs of the ATC run series, when there is one: one row per run with a bar for its debt score;
- a table of the objects per level and usage;
- the number of objects per next step;
- the worklist: the 20 objects in use with the highest debt score.

## Agent skill

[`skills/clean-core-readiness/SKILL.md`](../skills/clean-core-readiness/SKILL.md) tells an AI agent (Claude and others that read agent skills) how to read the JSON and plan the work.

## MCP server

The read-only MCP server in [`mcp`](../mcp) loads one or more JSON files and answers an agent's questions about them, with figures it computes itself. Installation and tools: [mcp.md](mcp.md).
