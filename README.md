# Clean Core Readiness

Open-source ABAP tool that shows where the custom code of an SAP S/4HANA system stands on the clean core levels A–D, and which of that code is still in use.

> **Status: version 1.0.** Tested on one release, S/4HANA 2025 Private Edition. It changes no custom code: it reads the system, and writes only when you start an ATC run from it ([Run ATC from the report](#run-atc-from-the-report)). See [Limits](#limits).

## What it does

1. Starts an ATC run with the clean core check variant on the packages you enter, if you ask it to, and reads the result of that run or of a run made in transaction ATC.
2. Reads the aggregated usage data of the system (transaction `SUSG`).
3. Joins both per custom object.
4. Reports every object with its clean core level and a proposal: **keep**, **remediate** or **retire**.

The tool changes no custom code and deletes nothing. It only reads, except when you press *Start ATC run*: it then stores an ATC run series for your packages and schedules it, as transaction ATC does, and ATC writes its result and its jobs.

To see the output without a system: [`docs/sample`](docs/sample) holds the JSON and the HTML summary that the tool writes for a made-up package `ZSALES` with 18 objects. They are built in CI from the real assessment and export classes ([`test/sample`](test/sample/zcl_ccr_sample.clas.abap), `npm run sample`); object names and figures are synthetic.

## How an object gets its level

The level comes from the four clean core checks of the ATC variant and the message kind of their findings. The priority number is not used: it is configurable, and the clean core variant also holds checks that have nothing to do with the level.

| Check | Check class |
|---|---|
| Usage of APIs | `CL_YCM_CC_CHECK_API_USAGE` |
| Critical statements | `CL_CI_TEST_CRITICAL_STATEMENTS` |
| Allowed enhancement technologies | `CL_CI_TEST_ADMISSIBLE_ENHANCM` |
| Detect customer modifications | `CL_CI_TEST_CUST_MODIFICATIONS` |

| Level | The custom code uses, for example | Finding |
|---|---|---|
| A | Released APIs only | None |
| B | Classic or deprecated APIs, `CALL TRANSACTION`, `GENERATE` | Note (kind N) |
| C | SAP internal objects, direct reads of SAP tables, native SQL | Warning (kind W) |
| D | APIs that must not be used, writes to SAP tables, modifications, enhancement technologies that are not allowed | Error (kind E) |

An object takes the level of its worst finding. An object of the selected packages without any such finding is level A. Technical messages of the checks (for example "object usage found") do not count.

## How the proposal is made

| | Level A or B | Level C | Level D |
|---|---|---|---|
| **Used** or **used (derived)** | Keep | Remediate | Remediate first |
| **Usage unknown** | Keep | Remediate | Remediate first |
| **Not used** | Retire | Retire | Retire |

SUSG measures classes, function groups and programs. Every other object (CDS views, behavior definitions, interfaces, enhancements) is never proposed for retirement. Its usage is *used (derived)* (`DERIVED`) when an object that uses it is in use, otherwise unknown:

| Object | Used (derived) when | Related by |
|---|---|---|
| CDS view | a service binding that exposes it was called (OData V4 or V2 in SUSG) | `SERVICE` |
| Behavior definition | one of its behavior pools ran | `POOL` |
| Enhancement implementation | one of its BAdI implementation classes ran | `BADI CLASS` |
| CDS view and behavior definition of the same name | the other one is used | `ENTITY` |
| CDS view | a CDS view in use reads it (`FROM`, `JOIN`, projection), down the whole view stack | `CDS` |
| AMDP class | the table function that its method implements is in use | `CDS` |
| Interface | a class that implements it ran | `IMPL CLASS` |
| Any of them | code that refers to it is in use (where-used index) | `REFERRER` |

The chain is followed: a service exposes a projection view, so its behavior definition is used, so the base behavior it projects, so the base view. Dependencies between CDS views are not in the where-used index, so they are read from the DDL sources of the assessed packages. The summary counts derived objects as used and names how many.

Two values of *Related by* explain an object that stays usage unknown:

- `ASSOCIATION` and a view: a view in use points to the object with an association or composition, but does not read it. An association is read only when a consumer follows it, which the DDL source does not show.
- `NO CONSUMER`: no service, no view of the assessed packages and no code names the object. It is still not proposed for retirement, but it is the first to review.
- `LOCAL REFERRER` and an object: only code in a local package (`$TMP` and other `$` packages) refers to the object.

Code in a local package cannot be transported to production, so it is no evidence of use: it does not keep a class, program or function group from *Retire*, and it does not make a CDS view or interface *used (derived)*. A *Retire* row shows it as `LOCAL REFERRER` for information. Objects that are local themselves are the exception: for them a local referrer counts like any other.

A behavior pool (the class of a RAP behavior definition) that did not run is proposed **Retire with BDEF**: it can only go together with its behavior definition.

A class that did not run is *usage unknown*, not *not used*, when a related object ran: another behavior pool of the same behavior definition, or its superclass. SUSG records the class whose code ran, so a class can be in use without usage data of its own, for example the generated MPC_EXT class of an OData service, whose code is inherited. The columns *Related by* (`BDEF` or `SUPERCLASS`) and *Related object* name the reason.

This rule is the proposal of this project, not an SAP rule. *Retire* marks a candidate; the owner of the code decides.

## Requirements

- SAP S/4HANA 2023 or higher, private cloud or on-premise, on SAP HANA. The clean core ATC checks are delivered with S/4HANA 2025; on 2023 they come with SAP Note 3565942.
- The clean core check variant (`ABAP_CLEAN_CORE_DEVELOPMENT` or your own copy). The report starts the ATC run with it, or reads a run made in transaction ATC.
- Usage data collected with `SCMON` and aggregated with `SUSG`, best imported from the production system.
- [abapGit](https://abapgit.org) to install.
- For the user who runs the tool: the authorization to display development objects (`S_DEVELOP`, activity 03), which transaction ATC also asks for. The tool shows findings and source of every package you enter, and refuses to run without it.
- To start ATC runs from the report: the authorization to schedule ATC runs, as in transaction ATC (a central run where you may schedule one, else a team run), and to release background jobs (`S_BTCH_JOB`). Without the second, the job of the run is created but not released, and the report says so.

The tool is written in Standard ABAP because it reads ATC and SUSG objects and stores ATC run series through classes that are not released. It does not run in ABAP Cloud or in S/4HANA Cloud Public Edition. Development and testing happen on S/4HANA 2025 Private Edition.

## Installation

- **Online:** clone this repository with abapGit into package `Z_CCR`.
- **Offline:** download the repository as ZIP (Code, Download ZIP) and import it into an abapGit offline repository for package `Z_CCR`. Use this when the system cannot reach the internet.

Then activate the objects. The package `Z_CCR_CORE` holds the logic and its ABAP Unit tests; run them once (in ADT: Run As, ABAP Unit Test on the package) to see that the installation is complete. Run the unit tests of `ZCL_CCR_READER_TESTS` as well: they show that the SAP tables the tool reads have the fields it expects on your release.

## Usage

Start transaction `Z_CCR`, or run the report `Z_CCR_READINESS`.

| Field | What to enter |
|---|---|
| Check variant | The variant of the ATC run, default `ABAP_CLEAN_CORE_DEVELOPMENT` |
| ATC run | F4 lists the complete runs of that variant with title, run series, time and the system they checked |
| Packages of the run | The packages the ATC run checked; their subpackages are included. For a run of a run series, leave it empty or enter `*`: the report takes the packages of the series |
| Object types | Default CLAS, INTF, PROG, FUGR, DDLS, BDEF, ENHO: the types that carry logic, as SAP Cloud ALM counts "focus object types" for its extensibility KPIs. Dictionary types carry no code and would all be level A |
| Usage data set | F4 lists the usage data sets of `SUSG` with system and period |
| More usage data | Further data sets as single values, e.g. of other production systems or older snapshots; F4 as above. An object ran when it ran in one of the data sets |
| Run series, Start in background, Start and wait, Wait at most | Start a new ATC run: see [Run ATC from the report](#run-atc-from-the-report) |
| Weight of a B, C, D finding | The weight of one finding per level in the debt score; default 1, 3, 10 |
| Package depth | For *By package*, JSON and HTML: packages below this depth of the package tree count in the package above them; 0 for every package by itself |

ATC run and usage data set are required, and the packages unless the run belongs to a run series of packages; the report says so when one is missing. When the packages on the screen reach other packages than the run series, the report warns: objects that the run did not check show as level A.

### Run ATC from the report

The block *Run ATC* starts the ATC run, so you need not go to transaction ATC. Enter the check variant and the packages above it, then press **Start ATC run**:

- The report stores an ATC run series for the packages with all their subpackages, each package by itself, with *Consider Baseline* off, and starts it: as a central run where you may schedule one, else as a team run. ATC keeps the results as long as its default life span says.
- *Run series* names the series. Left empty, it becomes `ZCCR_` and the last part of the first package, 16 characters at most. F4 lists the series that have complete runs of the check variant. The series show in transaction ATC under Schedule Runs, where you can change or delete them.
- When a stored series of that name checks other packages, another variant or a Code Inspector object set, the report asks before it changes it. It asks too before a start with more than 1,000 packages.
- *Start in background*: the report returns at once and names the series and its job. **Refresh** shows the state, and enters the run as *ATC run* once it is complete. Without a start in this session, Refresh takes the newest complete run of the series on the screen.
- *Start and wait*: the report waits for the run, at most the minutes in *Wait at most* (30 by default, 55 at most), enters it as *ATC run* and, when a usage data set is entered, shows the list at once.

Either way the run executes in background jobs: the job `CCR_ATC_<series>` schedules the series, and ATC starts its own job `ATC:<title of the run>`. The new run is compared with the run before it in its series.

To run ATC yourself instead: **How to run ATC** lists the steps, and **Open transaction ATC** goes there.

### The result

The ALV list shows one row per object: type, name, level, findings per level (B, C, D), usage state, executions, last use, proposal, and the related object: why an object that did not run is usage unknown, or which idle code goes with an object proposed for retirement. The column "Debt score" weighs the findings of an object (B 1, C 3, D 10); the summary above the list sums it per level, and the total line gives the clean core share (objects at level A or B). A column counts the findings that use an SAP object deleted in an upgrade (changelog of SAP objects); the popup flags them. Above the list: the ATC run and the system it checked, the period and system of the usage data, whether a changelog of SAP objects is loaded, and a note when that data is weak ground for retirement (less than a year, or local data of this system). Objects the system generated (TADIR generation flag set) are left out. Export the list with the ALV toolbar (Export, Spreadsheet).

The list is a worklist: objects in use first, the highest debt score on top, the objects to retire last. The column *Next step* says what to do first: *Retire* (not used), *Delete procedure* (an object in use with findings in procedures that never ran: delete them and the findings go), *Use successor* (SAP names a successor for a finding: codes `CLSSIC_SUC`, `DB_TAB_SUC`, `SELECT_SUC`), *Remediate* (level C or D), *None*. *Successor findings* and *Potential score* (their debt, weighted like the debt score) show what switching to successors removes; *Never-ran findings* counts the findings in procedures that never ran. The summary lines give the potential score per level.

To see progress, enter a *Compare with run* (F4, an earlier complete run of the same variant and system). The header then names it with the number of objects that got better or worse and the findings that are new or fixed; the list shows per object the level before, new and fixed findings, and the change (`BETTER`, `WORSE`, `SAME`). Findings are matched by check and message code, not by line, so a finding that only moved does not count. Without an entry, the report compares with the run before this one in its ATC run series, if the run belongs to one; a run started by hand without a run series is not compared.

For a run of a run series the header also shows the *Trend*: how many runs of the series ATC still keeps, and clean core share and debt score from the oldest of them to this run. The HTML page lists every run with a bar for its debt, the JSON file has them in `trend`. The trend covers this run and at most the eleven runs before it; it uses today's objects of the packages and the weights on the screen, so only the findings differ from run to run. Every earlier run is read once, which takes a moment per run.

*Output: JSON file* and *HTML summary* save the result on your PC (UTF-8): JSON with every object, for scripts and agents; one self-contained HTML page with the key figures and the top of the worklist, for a mail or a meeting. See [docs/export.md](docs/export.md). The folder [`skills/clean-core-readiness`](skills/clean-core-readiness/SKILL.md) holds an agent skill that reads the JSON and plans the work.

With *Output: Impact by SAP object* the report shows the findings the other way round: one row per SAP object that custom code uses (type, name, successor), with the worst level of its findings, their debt, and how many custom objects use it and how many of those are in use. The SAP objects that code in use depends on most come first. A double click lists the custom objects with their level, usage and next step. One decision per SAP object (switch to the successor, wrap it in a released API of your own) settles the findings of all its users.

With *Output: By package* the report shows one row per package: objects, objects at level A or B and their share, debt and potential score, and how many objects are used, usage unknown and not used. The package with the highest debt comes first. Use it for a scope of thousands of objects, where the worklist is too long to read. With many small packages, enter a *Package depth*: a package deeper in the package tree then counts in the package above it at that depth. Depth 1 is a package that lies in no other; 0 keeps every package apart. The depth also applies to the packages of the JSON file and the HTML page. The worklist itself has the columns *Package* and *Author* (the user who created the object, `TADIR-AUTHOR`).

With *Output: By function module* the report shows the function modules of the function groups in scope as objects of their own: one row per function module with its level, its findings, debt and potential score, and its own executions and last use. ATC reports a finding for the function group and names the include; the report counts it for the function module of that include. A row *(other includes of the group)* holds the findings that lie in no function module (top include, forms, local classes).

A function module that ran is `USED`. One that did not run is `NOT USED`, also inside a function group that is in use: nothing reached it in the period of the usage data. Check its where-used list before you delete it, since a caller that ran may not have reached the call. When the usage of the group is unknown (a maintenance dialog, a referrer that cannot be judged), a function module that did not run is `UNKNOWN` too. The worklist is not changed by this output: a function group stays one object there.

Without SAP GUI, or for an AI agent that can run a class: save a variant `CONSOLE` of the report in SE38 once, then run the class `ZCL_CCR_CONSOLE` in ABAP development tools (F9). It prints the summary and the ten objects in use with the highest debt, each with its findings and next step ([sample](docs/sample/clean-core-sample.txt)). The JSON file (schema version 2) carries the same per object: package, author, the findings with the SAP object each one uses and its successor, and the procedures that never ran; [`skills/clean-core-readiness`](skills/clean-core-readiness/SKILL.md) tells an agent how to plan from it and how to work through it object by object.

The popup of an object (double click) lists its clean core findings with the procedure each lies in (method, form or function module, read from the source) and whether that procedure ran in the usage data. A finding of a used object in a procedure that never ran gets the hint "Never ran: delete the procedure, do not remediate": deleting it removes the finding. For objects whose usage is unknown the columns stay empty.

A double click on the usage of an object (the columns *Usage*, *Executions* or *Last used*) shows its entry points instead: what started its code in the usage data (a transaction, a report, a batch job, a remote function call, an OData service, a URL), how often and when last. This tells who is affected before a Retire, and what to test again after a fix. The JSON file has the ten entry points with the most executions per object.

A double click on *Proposal* or *Next step* copies the brief of the object to the clipboard: what it is, its level and usage, the next step, how it is reached and where its findings are, as plain text for a ticket, a mail or an AI chat. It is the text that `ZCL_CCR_CONSOLE` prints per object.

How to run ATC with the clean core variant and how to read the result by hand: [Clean Core Readiness: a short guide](docs/guide.md).

## MCP server

The folder [`mcp`](mcp) holds a read-only MCP server for the JSON files. An agent in VS Code, Claude Desktop, Claude Code, Eclipse or another MCP client asks it about one or more exports (what to retire, the quick wins, the SAP objects behind the debt, what changed since the last run) and gets figures that the server computes. The server reads the files only: it does not connect to SAP. It is on npm as [`@nexform/clean-core-readiness-mcp`](https://www.npmjs.com/package/@nexform/clean-core-readiness-mcp): a client starts it with `npx -y @nexform/clean-core-readiness-mcp`. Installation, the nine tools and a note on privacy: [docs/mcp.md](docs/mcp.md).

## Limits

- An ATC result does not list the objects it checked. The report takes the objects of the packages and object types you enter; they are the scope, and findings of objects outside them are left out. Enter the packages of the ATC run, or a part of them to assess that part; for a run of a run series, an empty field takes the packages of the series.
- The objects are read in the system where the report runs, so the ATC run must have checked this system. A run of a central ATC system on a remote system (another system ID, or an object provider) stops with a message.
- *Retire* is proposed per object, and only when nothing keeps the object: a class whose superclass ran, a behavior pool whose behavior definition another pool serves, an AMDP class (database procedures leave no usage data), the function group of a table maintenance dialog, and an object that other code refers to (where-used: `WBCROSSGT`, `CROSS`, `D010INC`) is usage unknown when that code ran or cannot be judged. Other dynamic calls and references from configuration (BOPF, workflow) are not in the where-used index. Behavior pools are marked *Retire with BDEF*, BAdI implementation classes *Retire with ENHO*. Objects to retire that refer to each other carry the same number in the column *Cluster*: they go together or not at all.
- *Used (derived)* covers OData V4 and V2 calls of service bindings, behavior pools, BAdI classes, implementing classes, the where-used index and the CDS views that a view in use reads. Only the DDL sources of the assessed packages are read: a view that only a view of another package reads stays unknown, and can be marked `NO CONSUMER`. Metadata extensions and access controls are not read. A service whose entry point SUSG cut at the front stays unknown too.
- The procedure of a finding is read from the source (`METHOD`, `FORM`, `FUNCTION`); findings in dialog modules and declarations have none. Usage per procedure counts only for objects whose usage is measured.
- The downloads (JSON, HTML) need SAP GUI: they do not run in the background.
- *Start ATC run* stores the packages of the series one by one, subpackages included, as they are at the start: a package created later makes the next start ask, as the series then checks other packages. A series made in transaction ATC with a package pattern is replaced by single packages when you start it from the report (after the question). In the foreground the report waits 55 minutes at most and keeps the SAP GUI session busy meanwhile; start a large scope in the background.
- The block *Run ATC* uses ATC classes that are not released (`CL_SATC_CI_CFG_SERIES_PKG_SLCT`, `CL_SATC_CI_CFG_SERIES_RPSTRY`) and the scheduling report `SATC_CI_CFG_SERIES_SCHEDULE`, confirmed on the test system only. Where they are missing, the class `ZCL_CCR_ATC_RUNNER` does not activate; the rest of the report activates and works, and the block says that it cannot start runs.
- Local usage data of a development system says little about production. Use usage data imported from production, covering a full business year.
- Exempted ATC findings: the test system had none, so it is not confirmed whether they are left out.
- One release is tested: S/4HANA 2025 Private Edition, on one system. The SAP tables and the ATC API that the tool reads were confirmed there only. On another release, run the unit tests of `ZCL_CCR_READER_TESTS` first (see [Installation](#installation)), and please report what you find.
- When the system cannot read the findings of the chosen ATC run, the report stops with a message that gives the reason of the system. An earlier run that cannot be read any more is left out of the trend; a previous run that cannot be read is not compared.
- The three checks other than "Usage of APIs" are read from their message catalogs; on the test system they had findings only on a test object.

## Design

- The assessment is plain ABAP behind interfaces, covered by ABAP Unit (package `Z_CCR_CORE`): `ZCL_CCR_ASSESSMENT` runs it from the two readers to the result, and the rules lie in the classes it calls (levels, classification, proposal, procedures, comparison, impact, export). The unit tests also run off-stack in GitHub Actions, on every pull request; there the readers are test doubles, and `test/stubs` holds stand-ins for the SAP dictionary types of the reader interfaces.
- ATC and SUSG are reached through two reader interfaces with one adapter each (`ZCL_CCR_ATC_READER`, `ZCL_CCR_USAGE_READER`), so the SAP internals stay in few classes; an exception of the ATC API leaves its adapter as `ZCX_CCR_READ_FAILURE`. Every SAP table, class and API the adapters use was first confirmed on a test system with a diagnostic program (see [Open points](docs/guide.md#open-points) in the guide).
- Starting a run goes through a third interface, `ZIF_CCR_ATC_RUNNER`, with its adapter `ZCL_CCR_ATC_RUNNER`: it stores the run series and starts it in a background job, and a run that cannot be started leaves it as `ZCX_CCR_RUN_FAILURE`. The report creates the runner at run time, so it activates where the run series classes are missing. The rules for the name of a series, a change of it, the run title and the wait limit are plain ABAP with unit tests (`ZCL_CCR_SERIES_RULES`).
- The SQL of the two adapters is tested in the system: the test classes of `ZCL_CCR_READER_TESTS` run them against test doubles of the SAP tables (`CL_OSQL_TEST_ENVIRONMENT`), so they need no data of the system and change none. They cover the object list with subpackages, the package tree, function modules, the relations of classes, DDL sources, and usage per object, procedure and entry point. Not covered: reading the ATC result through its API, and the where-used lists.
- User interface: the classic report `Z_CCR_READINESS` with ALV. It holds the selection screen with the block *Run ATC*, the value helps, the lists and the download, and no step of the assessment.

## Roadmap

| Step | State |
|---|---|
| Confirm the ATC and SUSG interfaces on a test system | Done |
| Core logic with unit tests | Done |
| ATC reader | Done |
| SUSG reader | Done |
| Report with ALV and spreadsheet export | Done |
| System test and release 0.1 | Done |
| The other three clean core checks, behavior pools, generated objects, usage data notes (0.2) | Done |
| Procedures that never ran, next step, impact by SAP object, comparison of two runs, JSON and HTML (0.7) | Done |
| Fewer unknowns and safer Retire: CDS view stack, local referrers, several usage data sets, retire clusters | Done |
| Scale: by package with a depth, by function module, debt weights, trend over a run series, entry points | Done |
| Hand-off: JSON schema version 2, console class, brief of an object, agent skill | Done |
| Authorization check, transaction `Z_CCR`, tests of the readers in the system, release 1.0 | Done |
| JSON Schema of the export, MCP server for the JSON files (on npm) | Done |
| Start the ATC run from the report: run series, in the background or waiting for it | Done |
| A second system and release, with a compatibility table | After 1.0 |
| A run of a central check system on a remote system | After 1.0 |
| Background run with the result by mail | After 1.0 |
| Exempted findings | After 1.0 |
| The agent loop of the skill, tried end to end | After 1.0 |

## Contributing

Issues and pull requests are welcome. Reports from other releases (which ATC and SUSG objects exist there and how they behave) are especially useful.

Before a pull request: `npm ci`, then `npm run lint` (abaplint and a check for names that abaplint accepts but the ABAP compiler refuses, `scripts/check-names.mjs`) and `npm test` (the ABAP Unit tests of `src/core`, off-stack), `npm run sample` when a rule or the export changes (CI checks that `docs/sample` is up to date), and `npm run schema` (the sample against the JSON Schema in [`docs/schema`](docs/schema/clean-core-readiness.schema.json); a new member of the export goes into the schema too). For the MCP server: `npm ci`, `npm run build` and `npm test` in `mcp`. CI runs the same.

## License

[MIT](LICENSE). Built and maintained by [Nexform Consulting](https://github.com/Nexform).
