# Clean Core Readiness: a short guide

## What readiness means

A system is clean core ready when you know, for every custom object, its clean core level and whether anyone still uses it. The level comes from ATC; the usage comes from SUSG. Everything below serves those two answers.

SAP sorts custom code into four levels by what it touches in the SAP standard:

| Level | The custom code uses | Finding of a clean core check |
| --- | --- | --- |
| A | Released APIs only (ABAP Cloud) | None |
| B | Classic or deprecated APIs that SAP has classified as such | Note (message kind N) |
| C | SAP internal objects with no classification, for example a direct read of an SAP table | Warning (kind W) |
| D | Not recommended techniques: writes to SAP tables, objects marked noAPI, `PERFORM` in SAP programs, modifications | Error (kind E) |

An object takes the level of its worst finding. On S/4HANA 2025 the result has no field for the level; it follows from the message kind of the four clean core checks: Usage of APIs (`CL_YCM_CC_CHECK_API_USAGE`), Critical statements (`CL_CI_TEST_CRITICAL_STATEMENTS`), Allowed enhancement technologies (`CL_CI_TEST_ADMISSIBLE_ENHANCM`) and Detect customer modifications (`CL_CI_TEST_CUST_MODIFICATIONS`). All four use note, warning and error for B, C and D; the enhancement check even says "is Clean Core Level B" in the text of its note. With the delivered priorities, kind E shows as priority 1, W as 2, N as 3, but the priority can be changed per variant, so read the kind.

## What you need

The checks run locally from S/4HANA 2023 upward; below that, the only route is a central ATC on SAP BTP.

| Release | Clean core checks | Check variant |
| --- | --- | --- |
| S/4HANA 2025 FPS01 and above | Delivered | `ABAP_CLEAN_CORE_DEVELOPMENT`, delivered |
| S/4HANA 2025 initial stack | Delivered | Copy `ABAP_CLOUD_DEVELOPMENT_DEFAULT` and add the four checks |
| S/4HANA 2023 | [SAP Note 3565942](https://me.sap.com/notes/3565942), including its manual steps | Copy `ABAP_CLOUD_DEVELOPMENT_DEFAULT` and add the four checks |
| Below 2023 (SAP\_BASIS below 758) | Not available locally | Central ATC on SAP BTP with `ABAP_CLEAN_CORE_READINESS` |

The four checks sit in the ATC category Clean Core: Usage of APIs, Allowed SAP enhancement technologies, Search for customer modifications, Critical statements.

Three more things must be in place before the first run:

- **Note Analyzer.** Run the analyzer files from [SAP Note 3627152](https://me.sap.com/notes/3627152) on 2023 and 2025. Without the dependent notes, findings can be incomplete while the main note looks implemented.
- **Classification file.** Usage of APIs reads SAP's list of classic APIs, `objectClassifications_SAP.json`, from the [Cloudification Repository](https://github.com/SAP/abap-atc-cr-cv-s4hc). The check parameter `classicAPIDataSource` must point to it. The check still runs when the parameter is empty, but classic APIs are then not evaluated correctly.
- **No internet from the system.** Download the file on another machine, upload it with program `SYCM_API_CLASSIFICATION_MANAGR`, and set `classicAPIDataSource` to `file(<file name>)`.

On S/4HANA 2025 the second parameter, `releasedAPIDataSource`, defaults to `checkedSystem` and needs no change.

## Run the assessment

Run ATC as a run series: it leaves a stored central result that covers many packages and can be read again later.

The report `Z_CCR_READINESS` of this repository does steps 2 to 5 for you: its block *Run ATC* stores a run series for the packages with all their subpackages, with Consider Baseline off, starts it, and enters the complete run as *ATC run* (see [Run ATC from the report](../README.md#run-atc-from-the-report)). Do step 1 first all the same. The steps below do the same by hand in transaction `ATC`.

1. **Prove the setup on one object.** In ADT, right-click a class that calls SAP standard, then Run As, ABAP Test Cockpit With, and pick the variant. Expect at least one information or warning finding.
2. **Create the run series.** Transaction `ATC`, Runs, Schedule Runs, Create. Enter the check variant and the packages to check.
3. **Include subpackages.** The Package field selects objects assigned directly to that package. Use a pattern such as `Z_SALES*` to reach the packages below it.
4. **Leave the baseline out.** Clear Consider Baseline for an assessment run, so that earlier accepted findings are counted.
5. **Schedule and wait.** Start the series and follow it under Monitor and Control Runs.
6. **Open the result.** Runs, Manage Results, Display. Note the number of checked objects next to the findings.

Start with one small package whose content you know. Widen to all custom code only when that result looks right.

Run the report in the system the ATC run checked. A central ATC system that checks other systems through an RFC object provider keeps their runs too, but the report reads the objects of the packages in its own system, so it stops on such a run. The run value help and the list header show the checked system.

## Read the result

You derive the level from the message kind of the clean core findings; the result has no separate field for it. The report `Z_CCR_READINESS` of this repository does the following steps for you.

1. Keep only the findings of the clean core checks. The variant also carries the general ABAP Cloud checks (extended check, `SELECT` without `ORDER BY` and others), and their findings say nothing about the level. On the test system all priority 1 findings came from such checks.
2. Leave out the technical messages of "Usage of APIs" (object usage found, data provider errors).
3. Group the findings by custom object.
4. Take the worst kind per object: error gives D, warning gives C, note gives B.
5. An object that was checked and has no clean core finding is A. The result does not list the checked objects, so take them from the packages of the run, without the objects the system generated (TADIR generation flag X or T).

Findings with the codes `DFUNC`, `DFUNCPA`, `DMETH`, `DMETHPA` and `DTYPE` use an SAP object that SAP deletes in an upgrade; they break the custom object at the next upgrade, whatever its level. ATC reports them only when the changelog of SAP objects is loaded (SAP Note 3758771, Simplification Database); the report counts them in the column "Upgrade findings", flags them in the popup, and says in the header whether a changelog is loaded.

Each finding of "Usage of APIs" names the SAP object it uses (attributes `REF_OBJ_TYPE`, `REF_OBJ_NAME`, `REF_PACKAGE`) and, for codes ending in `_SUC`, its successor (`ADD_INFO`). That is where remediation starts.

Two totals describe the system: the number of objects per level, and the same count for objects in use. The second one is the number that matters for planning.

SAP Cloud ALM reports the same picture as KPIs, counted over the object types that carry logic ("focus object types", no data elements or domains): the clean core share is the part of the objects at level A or B, and a technical debt score weighs the findings. The report shows both: the debt score of an object is its findings weighted B 1, C 3, D 10 (the weights of this tool, not SAP's), summed per level in the summary; the total line gives the clean core share and the unused share, the objects that did not run in percent of all objects. An object whose usage is unknown does not count as unused. Numbers close to Cloud ALM need the same object types and the same scope.

The three weights are fields of the selection screen (*Debt score*). Change them to compare with a score that weighs differently; the header, the JSON file and the HTML page name the weights they were built with. Scores built with different weights cannot be compared, so keep one set per series of runs.

Read a few findings by hand before trusting the totals. A call to a BAPI that SAP lists as classic API should show as information, a `SELECT` on an SAP table as warning, an `UPDATE` on an SAP table as error.

## Add usage and decide

A level alone does not say what to do; unused code is retired, not remediated.

Usage comes from transaction `SUSG`, which aggregates the call records of the ABAP Call Monitor (`SCMON`) in the production system. Two conditions apply:

- It must have been collecting long enough to cover a full business year, year-end closing included. Shorter periods mark periodic programs as unused.
- The data lives in production, the ATC result usually in development. Bring the usage data to the system where you assess.

With several production systems, or with snapshots of different periods, enter the further data sets in *More usage data*. An object ran when it ran in one of them: the executions are added up and the last use is the newest. The header lists every data set. Two data sets of the same system whose periods overlap count the executions of the common days twice; whether an object ran is not affected. The note on short usage data looks at the longest data set, and the note on local usage data appears as long as every data set comes from the system you assess in, local or imported.

SUSG keeps usage per procedure (method, function module, form) with the repository object on every row, but only for classes, function groups and programs. CDS views, behavior definitions, interfaces and enhancements have no usage data: their usage is unknown, not zero.

Their usage can be derived from objects that use them ("used (derived)", `DERIVED`):

- A CDS view is used when a service binding that exposes it was called. The service definition lists its entities (`SRVD_RT_ENTITIES`), the binding names its service definition (`SRVB_SERVICES`), and SUSG keeps the calls per entry point (`SUSG_I_ODATA`): OData V4 as `/SAP/OPU/ODATA4/<namespace>/<binding>/<repository>`, OData V2 as `/<namespace>/<binding>/<version>`, the namespace `SAP` for a binding without one. Related by `SERVICE`.
- A behavior definition is used when one of its pools ran (`POOL`), an enhancement implementation when one of its BAdI classes ran (`BADI CLASS`), an interface when a class that implements it ran (`IMPL CLASS`, `SEOMETAREL`). A behavior definition and its root CDS view have the same name; when one is used, so is the other (`ENTITY`).
- Any of them is used when code that refers to it is in use, measured or derived (`REFERRER`, where-used index `WBCROSSGT`). The projection behavior definition refers to its base behavior, so a called service carries the whole stack.
- A CDS view is used when a CDS view in use reads it (`CDS`). The where-used index does not hold what one CDS view reads from another, so the tool reads the active DDL sources of the assessed CDS objects (`DDDDLSRC`) and takes the names after `FROM`, `JOIN`, `PROJECTION ON` and, in a hierarchy, `SOURCE`. This goes down the whole view stack: service, projection view, interface view, base view.
- An AMDP class is used when the table function that one of its methods implements is in use (`CDS`; the DDL source says `implemented by method`). Its database procedure leaves no usage row.

What stays unknown gets a reason where there is one:

- `ASSOCIATION` and the view: a view in use points to the object with an association or composition (also a redirection in a projection), but does not read it. Whether the association is ever followed depends on the consumer.
- `LOCAL REFERRER` and the object: only code in a local package refers to it (see below).
- `NO CONSUMER`: nothing names the object: no service, no DDL source of the assessed packages, no code, no behavior definition of the same name. It is not proposed for retirement, because its usage is not measured, but it is the first to review. Check before you delete: a view of a package outside the assessment, a metadata extension or an access control may still name it.

Code in a local package (`$TMP`, any package whose name starts with `$`) is weak evidence: it cannot be transported, so it does not exist in production. A referrer in a local package therefore does not keep an object that did not run from *Retire* and does not make an object used (derived), even when it ran in the system you assess. The row shows it as Related by `LOCAL REFERRER`. The package decides, not the name: test programs are called `ZTEST*` in one team and anything else in the next. An object that lies in a local package itself keeps its local referrers.

What is not derived: a CDS view read only by views outside the assessed packages, a service called only through a URL whose name SUSG cut at the front, and code called dynamically. Such objects stay unknown, which never leads to Retire.

Join usage and level per object, then apply one rule:

|  | Level A or B | Level C | Level D |
| --- | --- | --- | --- |
| **Used**, **used (derived)** | Keep | Remediate | Remediate first |
| **Usage unknown** | Keep | Remediate | Remediate first |
| **Not used** | Retire | Retire | Retire |

This rule is the proposal of this project, not an SAP rule. Treat Retire as a candidate list: confirm with the owner before anything is deleted. Some objects cannot be retired alone: the behavior pool class of a RAP business object goes with its behavior definition, so the report proposes "Retire with BDEF" for a behavior pool that did not run (class category 06).

SUSG records the class whose code ran. A class can therefore be in use without usage data of its own: a behavior pool whose behavior definition another pool serves, or a subclass whose code is inherited, such as the generated MPC_EXT class of an OData service. The report shows such a class as usage unknown, never retired, when another pool of the same behavior definition or its superclass ran; the columns "Related by" and "Related object" say which. AMDP classes are usage unknown too: SUSG does not record database procedures. So are the function groups of table maintenance dialogs (`TVDIR-AREA`): a dialog runs only when someone maintains its table, often once or in another system. A BAdI implementation class that did not run goes with its enhancement implementation ("Retire with ENHO"), unless another class of it ran.

Before Retire, the report looks at the code that refers to the object. Classes are in the where-used index (`WBCROSSGT`); function modules and programs are not, their callers are in `CROSS`; an include program belongs to its main programs (`D010INC`). If code that ran refers to the object, or code whose usage cannot be measured, the object is usage unknown (Related by `REFERRER`). If only idle code refers to it, Retire stays and the row names that code: they go together. Dynamic calls (`CALL FUNCTION` with a variable) and references from configuration (BOPF, workflow) are not in these tables, so confirm a Retire with the owner.

### Findings in code that never ran

An object that is used can still hold procedures that never ran. SUSG keeps usage per procedure: a method with `CLASSNAME` = its class (global or local, such as the handler classes `LHC_*` of a behavior pool) and `SUB_NAME` = the method (an interface method as `INTERFACE~METHOD`), a form or function module by its name. The report reads the procedure of a finding from the source of its include: back from the finding line to the nearest `METHOD`, `FORM` or `FUNCTION`, and the `CLASS ... IMPLEMENTATION` before it. A finding in declarations, after an `ENDFORM`, or in a dialog module (`MODULE`) has no procedure. The popup shows the procedure, whether it ran and how often; for a finding in a procedure that never ran, the cheaper fix is to delete the procedure. Check that nothing calls it dynamically first.

### Order of work

Not every finding costs the same. A finding in a procedure that never ran goes away when the procedure is deleted. A finding that names a successor (SAP's codes ending in `_SUC`) has a known replacement. The report turns this into a *Next step* per object (Retire, Delete procedure, Use successor, Remediate, None) and sorts the list as a worklist: objects in use with the highest debt score first. The *potential score* is the debt of the findings with a successor: a measure of what a switch to the successors removes.

### Impact by SAP object

The worklist goes object by object. Many findings, though, come from a few SAP objects: one table, one function module used by many classes. The impact view (*Output: Impact by SAP object*) groups the clean core findings by the SAP object they use (`REF_OBJ_TYPE`, `REF_OBJ_NAME` of the finding, with the successor SAP names). The SAP objects with the most custom objects in use come first, so the decision with the widest effect comes first too. Findings without an SAP object (a critical statement, a modification) form one row with an empty name.

### Progress between two runs

Run ATC again after a round of remediation and enter the earlier run as *Compare with run*. The report classifies both runs over the same objects and counts per object, check and message code: more findings now are new, fewer are fixed. The level before and the change (better, worse, same) show next to the current level. Both runs must be complete runs of the same check variant that checked this system. An ATC result does not list the objects it checked, so a previous run without any clean core finding for the objects in scope is taken as a run of other packages, and the report does not compare. When the ATC run belongs to a run series (a scheduled, repeated check), you need not enter anything: the report takes the newest earlier complete run of the same series and system. A run series repeats the same check, so both runs cover the same packages; a run picked by hand may have checked other packages, which the report tells you.

## Pitfalls

A result with zero findings on classic code usually means nothing was checked, not that the code is clean.

| What you see | Likely cause | What to check |
| --- | --- | --- |
| 0 findings, 0 checked objects | The namespace is not checkable in this system | Role of the namespace in `SE03`, Display/Change Namespaces |
| 0 findings, 0 checked objects | The code sits in subpackages | Use a package pattern in the run series |
| Findings in ADT, none in the run | A baseline hides them | Clear Consider Baseline |
| Errors only, or no information findings | The classification file is not read | `classicAPIDataSource` in the Usage of APIs check |
| Priority 1 on data elements and domains | The old three-tier checks are still in the variant | Rebuild the variant from the four clean core checks |
| Findings look incomplete | Dependent notes are missing | Rerun the Note Analyzer, also after each support package |
| The newest run has no clean core finding | It is a small run started from ADT, stored next to the run series | Choose the run series result explicitly |
| *Start ATC run*: "Series … must not be changed" | The series of that name belongs to another tool (an owner other than ATC) | Enter another *Run series* name |
| *Start ATC run*: job created but not released | No authorization to release background jobs | `S_BTCH_JOB`; or start the series in transaction `ATC` |
| *Start ATC run* asks before every start | The series checks other packages: a pattern made in transaction ATC, or a package created since the last start | Answer Yes once; the series then holds the packages of the selection |
| Many objects not used | Local usage data of a development system, or a short period | Use usage data imported from production, a full year; the report notes both cases above the list |
| Thousands of /1…/ or CLR\_ classes in `$TMP` | Classes the system generated | Left out by the report (generation flag) |

## Open points

Confirmed on S/4HANA 2025 Private Edition with a diagnostic program run on the test system:

- [x] The ATC result has no field for the clean core level; it follows from check and message kind.
- [x] SUSG keeps usage per procedure, with the repository object on every row, for classes, function groups and programs only.
- [x] A clean core finding inside a function module is reported for the function group, with the include of the function module as sub-object (`L<group>U<nn>`); `TFDIR` has the function module, the main program and the number of the include.
- [x] An ATC result does not keep the list of objects it checked.
- [x] The check classes of the four clean core checks, read from the variant through the Code Inspector API; all four use note, warning and error for B, C and D.
- [x] Behavior pools have class category 06 in `SEOCLASSDF`; their `REFCLSNAME` is the behavior definition. One behavior definition can have several pools.
- [x] The superclass of a class is its `SEOMETAREL` row with relation type 2.
- [x] SUSG records the class whose code ran: an inherited method counts for the superclass, so an MPC_EXT class without own code has no usage row while its service is called.
- [x] Where-used for retirement: `WBCROSSGT` holds classes, interfaces and CDS entities, and a component of a class never shows without a row for the class itself; function modules and programs are only in `CROSS`. The include of a referrer belongs to the object named before the `=` padding (class, interface, behavior definition `…BD`) or to its main program in `D010INC` (`[/ns/]SAPL<group>` for a function group). `…FT` includes are test frames of SE37 without a TADIR entry. AMDP classes have no SUSG rows.
- [x] `TVDIR-AREA` is the function group of the maintenance dialog of a table or view; the generator also creates `TABLEFRAME_<function group>` (SE16 on the test system: 12 dialogs, all of them used; the seven function groups without any reference are other function groups, without `TABLEFRAME`).
- [x] The changelog of SAP objects is in `SYCM_CHLG_HEADER` (release and patch level from and to); without it, "Usage of APIs" reports no deleted SAP object (codes `DFUNC`, `DFUNCPA`, `DMETH`, `DMETHPA`, `DTYPE`). The test system has none loaded.
- [x] The system a run checked: `SATC_AC_SYS-SYSTEM_ID` of the run's system context (`SATC_AC_RESULTH-SYSTEM_IX`); the object provider of the run (`SATC_AC_RESULTH-DATA_SOURCE_ID`) is empty for objects of this system. `IS_CENTRAL_RUN` only makes a result visible to everybody.

- [x] A run series can be stored and started from a program, as SAP's own code does: configuration `CL_SATC_CI_CFG_SERIES_PKG_SLCT` (package query, behavior, run title), repository `CL_SATC_CI_CFG_SERIES_RPSTRY`, and the report `SATC_CI_CFG_SERIES_SCHEDULE` in a background job, which starts the job `ATC:<run title>`. The result carries the name of the series (`SATC_AC_RESULTH-RUN_SERIES_NAME`) and says when it is complete (`IS_COMPLETE`).
- [x] The repository must be created with the owner ATC (`IF_SATC_CI_CFG_SERIES_RPSTRY=>CO_CLIENT-ATC`), as transaction ATC does. Without an owner, a new series is stored with an empty owner, which counts as ATC afterwards, and the repository then refuses to store it again ("must not be changed").
- [x] Whether a user may schedule a central or a team run: `CL_SATC_ACCESS_CONTROL_FACTORY=>GET_RUN_ACCESS_CONTROL( )`, methods `SCHEDULE_CENTRAL_RUN` and `SCHEDULE_TEAM_RUN`.

Still marked verify:

- [ ] Whether exempted findings are part of the result the API returns (the test system had none).
- [ ] How SUSG data from production reaches the assessment system: snapshot, export or remote API.
- [ ] The menu names in transaction `ATC` on S/4HANA 2025.
- [ ] Whether the delivered variant lets you change `classicAPIDataSource`, or a copy is needed.
- [ ] Which namespaces a system treats as checkable.

## Sources

Opened and read:

- [Configuring the ABAP Test Cockpit and Transport Gate in SAP S/4HANA](https://blog.sap-press.com/configuring-the-abap-test-cockpit-and-transport-gate-in-sap-s4hana), SAP PRESS: notes, check parameters, offline upload, priority per level.
- [SAP/abap-atc-cr-cv-s4hc](https://github.com/SAP/abap-atc-cr-cv-s4hc), SAP on GitHub: the classification files and the notes they need.

- [ABAP test cockpit (ATC) recommendations for governance of clean core ABAP development](https://community.sap.com/t5/technology-blog-posts-by-sap/abap-test-cockpit-atc-recommendations-for-governance-of-clean-core-abap/ba-p/14186130), SAP: the four checks, the delivered variant, the message type per kind of usage.
- [Project Kernseife](https://community.sap.com/t5/technology-blog-posts-by-sap/project-kernseife-improving-the-measurement-of-clean-core-in-abap/ba-p/14099819), SAP: when the check and the levels were released.
- [How Komatsu Accelerated S/4HANA 2023 with Clean Core](https://community.sap.com/t5/enterprise-resource-planning-blog-posts-by-members/how-komatsu-accelerated-s-4hana-2023-with-clean-core-and-sap-joule-for/ba-p/14496577), community: building the variant by hand on 2023.
- [SAP KBA 3781882](https://userapps.support.sap.com/sap/support/knowledge/en/3781882) and [SAP KBA 3703713](https://userapps.support.sap.com/sap/support/knowledge/en/3703713): the variant on SAP\_BASIS 816, and the lower limit of SAP\_BASIS 758.
- [Aggregate usage data in your production system with SUSG transaction](https://blogs.sap.com/2019/02/27/aggregate-usage-data-in-your-production-system-with-susg-transaction/), SAP: what SUSG collects and how it is read.
