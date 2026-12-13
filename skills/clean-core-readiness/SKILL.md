---
name: clean-core-readiness
description: Read a JSON export of the Clean Core Readiness report (Z_CCR_READINESS) and turn it into a remediation plan for SAP custom code - what to retire, what to fix first, which SAP objects to replace - or work through it object by object. Use when the user shares a clean-core-*.json file, the console output of ZCL_CCR_CONSOLE, or asks about clean core levels A-D of their custom code, and when the MCP server clean-core-readiness is connected.
---

# Clean Core Readiness: reading the export

The file comes from the ABAP report `Z_CCR_READINESS` (github.com/Nexform/clean-core-readiness). The report joins an ATC run of the clean core check variant with SUSG usage data and gives one row per custom object. The members are described in `docs/export.md` of the repository.

## Facts to keep straight

- **Levels.** A: released APIs only. B: classic APIs. C: internal SAP objects. D: not allowed (modifications, critical statements, objects without API). An object's level is the worst level among its clean core findings.
- **Debt score.** Findings weighted by level with `summary.debtWeights`, by default B 1, C 3, D 10. These are the tool's own weights, not SAP's. Sums are comparable between files with the same weights, not with SAP Cloud ALM figures.
- **Schema.** `schemaVersion` 2 has `packages`, `trend`, and per object `package`, `author`, `idleProcedures`, `findings`, `entryPoints` and `retireCluster`. A file without `schemaVersion` is version 1 and has counts only.
- **Usage.** `USED` is measured by SUSG. `DERIVED` means a related object that is in use uses it (`relatedBy` says how: a called service, a CDS view that reads it, a class that ran). `UNKNOWN` means the usage cannot be measured: it is never "not used". For an `UNKNOWN` object, `relatedBy` can give a reason: `ASSOCIATION` (a view in use only points to it), `LOCAL REFERRER` (only code in a local package refers to it), `NO CONSUMER` (nothing names it: review first, still do not delete without the owner). `NOT USED` means no execution in the period of the usage data (`usage.from` to `usage.to`). Usage data of less than a year can miss yearly jobs.
- **Retire is a candidate, not a decision.** The owner of the code decides. Dynamic calls and references from configuration (BOPF, workflow) are not in the where-used index. Behavior pools go with their behavior definition (`RETIRE WITH BDEF`), BAdI classes with their enhancement implementation (`RETIRE WITH ENHO`). Objects with the same `retireCluster` above 0 refer to each other: they go together or not at all. `LOCAL REFERRER` on a Retire row names local test code that will break.
- **Next step** is the tool's first action per object, in this order:
  1. `RETIRE`;
  2. `DELETE PROCEDURE`: findings in procedures that never ran;
  3. `USE SUCCESSOR`: SAP names a successor;
  4. `REMEDIATE`;
  5. `NONE`.

## How to plan

1. **State the basis.** Give the ATC run, the checked system and the usage period. If the period is short or the data is local to a development system, say that the Retire list is weak.
2. **Headline figures.** Give the clean core share, the debt score and potential score per level, and how many objects are in use and how many are proposed for retirement.
3. **Retire first.** List the `RETIRE*` objects grouped by `package`, clusters together. For each one, say what goes with it (`relatedObject`, `retireCluster`) and who created it (`author`). Ask the user to confirm with the owners.
4. **Quick wins.** List the objects in use with `DELETE PROCEDURE` (`findingsNeverRan`), then those with `USE SUCCESSOR` (`potentialScore`). These remove debt with little risk.
5. **Remediation backlog.** List the objects in use at level D, then C, ordered by `debtScore`. Objects with usage `UNKNOWN` come after the measured ones.
6. **Upgrade risk.** List any object with `findingsUpgrade > 0`. It breaks at the next upgrade whatever its level.
7. **Where the debt sits.** With more than one package, give the packages with the highest `debtScore` from `packages`.

## With the MCP server

When the MCP server `clean-core-readiness` is connected (`docs/mcp.md` of the repository), take the figures from its tools instead of reading the file. The server computes every figure: quote it, do not compute it again.

| Step | Tool |
|---|---|
| 1. State the basis | Every answer carries `basis` (run, checked system, usage data) and `warnings`: name the basis and pass the warnings on |
| 2. Headline figures | `summary` |
| 3. Retire first | `retire_candidates`: by package, the objects of a cluster together, with the notice that the owner decides |
| 4. Quick wins | `quick_wins` |
| 5. Remediation backlog | `list_objects` with `level` `["D"]`, then `["C"]`, and `usage` `["USED", "DERIVED"]`; then `usage` `["UNKNOWN"]` |
| 6. Upgrade risk | `list_objects` with `upgradeRisk` `true` |
| 7. Where the debt sits | `packages_and_trend`; `impact_by_sap_object` for the SAP objects behind the debt |
| One object (the loop) | `get_object`: findings, `idleProcedures`, `entryPoints` |
| Measure | `compare` with the export before and the export after |

- With several files, `list_exports` names them. Pass `export` (file name or run ID) to choose one; without it the tools use the newest.
- Lists come a page at a time: `total` counts every match. Ask for the next page with `offset` before you call a list complete.
- Authors appear as `AUTHOR-1`, `AUTHOR-2`, ... unless the server shows user names. Do not guess who they are.
- An error comes back as plain text with the reason: tell the user, do not work around it.

## Working on one object (the loop)

Use this when you can change ABAP code and run ATC in the system, for example through the ABAP development tools MCP server, and the user asked you to fix, not only to plan. One object at a time:

1. **Pick.** Take the object in use with the highest `debtScore` whose `nextStep` is `DELETE PROCEDURE` or `USE SUCCESSOR`. These are the cheapest steps.
2. **Read its findings.** `findings[]` gives include, line, the SAP object used and its successor; `idleProcedures[]` the procedures that never ran.
3. **Change the least.**
   - `DELETE PROCEDURE`: delete only the procedures in `idleProcedures`, after you checked in the system that nothing calls them (where-used) and that they are not redefined or called dynamically. Ask the user before deleting a public method.
   - `USE SUCCESSOR`: replace the use of `sapObject` with `successor` at the given lines. A successor is rarely a drop-in: check field names, keys and authorization checks, and keep the behavior.
   - `REMEDIATE` without successor: stop and ask; there is no mechanical fix.
4. **Verify.** Run the unit tests of the object, then ATC with the clean core check variant on the object. The findings you worked on must be gone and no new ones there. Tell the user what to test by hand: `entryPoints[]` names the transactions, reports, jobs and services that reach the object, the most used first.
5. **Measure.** After the next full ATC run, the user exports again and compares with the previous run in the report (*Compare with run*): the object shows `BETTER` and the fixed findings.

Never retire (delete) an object in this loop. Retire needs the owner.

## What not to do

- Do not invent findings, SAP objects or successors. Use `findings[]`; when it is empty for an object with findings (a version 1 file, or the HTML summary), the user opens the object in the report (double click) or exports the JSON again.
- Do not call an `UNKNOWN` object unused, and do not propose to delete it.
- Do not compare the debt score with figures from other tools.
