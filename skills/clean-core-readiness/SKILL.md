---
name: clean-core-readiness
description: Read a JSON export of the Clean Core Readiness report (Z_CCR_READINESS) and turn it into a remediation plan for SAP custom code - what to retire, what to fix first, which SAP objects to replace. Use when the user shares a clean-core-*.json file or asks about clean core levels A-D of their custom code.
---

# Clean Core Readiness: reading the export

The file comes from the ABAP report `Z_CCR_READINESS` (github.com/Nexform/clean-core-readiness). The report joins an ATC run of the clean core check variant with SUSG usage data and gives one row per custom object. The members are described in `docs/export.md` of the repository.

## Facts to keep straight

- **Levels.** A: released APIs only. B: classic APIs. C: internal SAP objects. D: not allowed (modifications, critical statements, objects without API). An object's level is the worst level among its clean core findings.
- **Debt score.** Findings weighted B 1, C 3, D 10. These are the tool's own weights, not SAP's. Sums are comparable between runs of the same tool, not with SAP Cloud ALM figures.
- **Usage.** `USED` is measured by SUSG. `DERIVED` means a related object that is in use uses it (`relatedBy` says how). `UNKNOWN` means the usage cannot be measured: it is never "not used". `NOT USED` means no execution in the period of the usage data (`usage.from` to `usage.to`). Usage data of less than a year can miss yearly jobs.
- **Retire is a candidate, not a decision.** The owner of the code decides. Dynamic calls and references from configuration (BOPF, workflow) are not in the where-used index. Behavior pools go with their behavior definition (`RETIRE WITH BDEF`), BAdI classes with their enhancement implementation (`RETIRE WITH ENHO`).
- **Next step** is the tool's first action per object, in this order:
  1. `RETIRE`;
  2. `DELETE PROCEDURE`: findings in procedures that never ran;
  3. `USE SUCCESSOR`: SAP names a successor;
  4. `REMEDIATE`;
  5. `NONE`.

## How to plan

1. **State the basis.** Give the ATC run, the checked system and the usage period. If the period is short or the data is local to a development system, say that the Retire list is weak.
2. **Headline figures.** Give the clean core share, the debt score and potential score per level, and how many objects are in use and how many are proposed for retirement.
3. **Retire first.** List the `RETIRE*` objects grouped by package prefix. For each one, say what goes with it (`relatedObject`). Ask the user to confirm with the owners.
4. **Quick wins.** List the objects in use with `DELETE PROCEDURE` (`findingsNeverRan`), then those with `USE SUCCESSOR` (`potentialScore`). These remove debt with little risk.
5. **Remediation backlog.** List the objects in use at level D, then C, ordered by `debtScore`. Objects with usage `UNKNOWN` come after the measured ones.
6. **Upgrade risk.** List any object with `findingsUpgrade > 0`. It breaks at the next upgrade whatever its level.

## What not to do

- Do not invent findings, SAP objects or successors. The JSON has counts per object, not the single findings; for those, the user opens the object in the report (double click) or runs the *Impact by SAP object* view.
- Do not call an `UNKNOWN` object unused, and do not propose to delete it.
- Do not compare the debt score with figures from other tools.
