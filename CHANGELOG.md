# Changelog

All notable changes to this project are listed here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

### Added

- Workflow `mcp-registry`: a tag `v<version>` publishes `mcp/server.json` to the MCP Registry
  with GitHub OIDC, after `mcp/scripts/check-registry-release.mjs` has checked that
  `server.json`, `package.json`, the tag and the version on npm agree. It also runs by hand.
  The release steps in `mcp/README.md` follow it.

## [1.1.0] - 2026-12-14

The report starts the ATC run itself, and an MCP server answers questions about the JSON
exports. The JSON file keeps schema version 2. Tested on one release, S/4HANA 2025 Private
Edition. The version of the MCP server on npm and in the MCP Registry is the version of the
report.

### Added

- Run ATC from the report. The new block *Run ATC* of the selection screen stores an ATC run
  series for the packages on the screen, with all their subpackages and *Consider Baseline*
  off, and starts it: as a central run where the user may schedule one, else as a team run.
  The name of the series is proposed from the first package (`ZCCR_...`, F4 lists the series
  of the check variant). *Start in background* returns at once, and *Refresh* shows the state
  and enters the complete run as *ATC run*. *Start and wait* waits for the run (30 minutes by
  default, 55 at most) and shows the list at once when a usage data set is entered. The report
  asks before it changes a stored series that checks something else, and before a start with
  more than 1,000 packages. New: `ZIF_CCR_ATC_RUNNER` and its adapter `ZCL_CCR_ATC_RUNNER`
  (exception `ZCX_CCR_RUN_FAILURE`), the rules in `ZCL_CCR_SERIES_RULES` with unit tests, and
  `ZIF_CCR_ATC_READER~PACKAGES`. The report creates the runner at run time, so it activates
  where the ATC run series classes are missing.
- Packages of the run from its run series. For a run of a run series, an empty *Packages of the
  run* or `*` takes the packages of the series. Packages that reach other packages than the
  series give a warning: objects that the run did not check show as level A.
- MCP server. A read-only MCP server in `mcp/` answers an agent's questions about one or more
  JSON exports, with figures it computes itself: `summary`, `list_objects`, `get_object`,
  `retire_candidates`, `quick_wins`, `impact_by_sap_object`, `packages_and_trend`, `compare`
  and `list_exports`. It loads the files of `CCR_FILES` once, checks each against the JSON
  Schema, and connects to nothing. Every answer names the ATC run and the usage data it rests
  on, with the warnings; an object with usage unknown is never reported as unused; an answer
  with a Retire proposal says that the owner of the code decides. Authors are `AUTHOR-1`,
  `AUTHOR-2`, ... unless `CCR_SHOW_AUTHORS=true`. TypeScript with the official MCP SDK v2, for
  Node.js 20 or higher; its tests run in the new workflow `mcp` on Node.js 22 and 24.
  Installation in VS Code, Claude Desktop, Claude Code and Eclipse: `docs/mcp.md`. On npm as
  `@nexform/clean-core-readiness-mcp` (scope of the npm organization `nexform`; first published
  as 1.0.0 for release 1.0.0); a client starts it with
  `npx -y @nexform/clean-core-readiness-mcp`. In the MCP Registry as
  `io.github.Nexform/clean-core-readiness`. The version is the version of the report.
- JSON Schema of the export. `docs/schema/clean-core-readiness.schema.json` (draft 2020-12)
  describes schema version 2. CI checks the sample against it; `node scripts/check-schema.mjs
  <file>` checks a file of yours.
- Agent skill: when the MCP server is connected, the skill takes its figures from the tools
  instead of reading the file.

### Changed

- The report is no longer read-only: *Start ATC run* stores and schedules an ATC run series,
  and ATC writes its result and jobs. The report still changes no custom code. README, guide
  and the steps of *How to run ATC* say so; the README no longer says that the report starts no
  ATC run.

### Fixed

- A wide package pattern in *Packages of the run*, such as `*`, ended the report with the runtime
  error `DBSQL_STMNT_TOO_LARGE`: the packages and their subpackages went into one SELECT, and
  the database takes at most 32767 values in one statement. The objects are now read in blocks
  of 1000 packages.

## [1.0.0] - 2026-12-07

First release with a stable hand-off: the JSON file keeps schema version 2 (members are only
added from here on). Tested on one release, S/4HANA 2025 Private Edition.

### Added

- CDS view stack. A CDS view that a CDS view in use reads (`FROM`, `JOIN`, projection, source
  of a hierarchy) is *used (derived)*, Related by `CDS`, down the whole stack. The tool reads
  the active DDL sources of the assessed CDS objects; the new core class `ZCL_CCR_DDL_SCAN`
  finds the names in them.
- An AMDP class is *used (derived)*, Related by `CDS`, when the table function that its method
  implements is in use.
- Previous run by itself. Without a *Compare with run*, the worklist compares with the run
  before the chosen one in its ATC run series (same system). A run without a run series is
  not compared.
- Hand-off. The JSON file has `schemaVersion` 2 and per object the package, the author, the
  clean core findings (check, code, level, include, line, message, SAP object, successor) and
  the procedures that never ran. New class `ZCL_CCR_CONSOLE` prints the summary and the top
  of the worklist in the ADT console, from the variant `CONSOLE` of the report. The agent
  skill describes the loop for one object.
- By package. New output *By package*: objects, clean core share, debt, potential and usage
  per package, the highest debt first. The JSON has `packages`, the HTML the ten packages with
  the highest debt (when there is more than one). The worklist has the column *Author*.
- Sample output without a system: `docs/sample` holds the JSON and the HTML summary for a
  made-up package, built in CI from the real assessment and export classes.
- Authorization and transaction. The report and `ZCL_CCR_CONSOLE` ask for the display of
  development objects (`S_DEVELOP`, activity 03) before they read anything, as transaction ATC
  does. Transaction `Z_CCR` starts the report.
- By function module. New output: the function modules of the function groups in scope as
  objects of their own, each with its level, its findings and its own executions. The worklist
  still counts a function group as one object.
- Tests of the readers in the system. `ZCL_CCR_READER_TESTS` runs the SQL of the two adapters
  against test doubles of the SAP tables: object list, package tree, function modules, class
  relations, DDL sources, usage per object, procedure and entry point.
- Copy brief. A double click on *Proposal* or *Next step* copies the brief of the object to
  the clipboard, as plain text for a ticket or an AI chat.
- Entry points. A double click on *Usage*, *Executions* or *Last used* of an object shows how
  it is reached in the usage data: transaction, report, batch job, remote function call, OData
  service or URL, with executions and last use. The JSON file has the ten most used per object
  (`entryPoints`), the brief of an object names five.
- Trend. For a run of an ATC run series, clean core share and debt score of the assessed
  objects by each run of the series that ATC still keeps (at most 12): a line *Trend* in the
  header, a table with bars in the HTML, `trend` in the JSON, a line in the console text. The
  sample in `docs/sample` has a series of three runs.
- Package depth. *By package*, the packages of the JSON file (`packageDepth`) and of the HTML
  page can be rolled up: a package deeper in the package tree counts in the package above it at
  the depth entered on the selection screen.
- Debt weights and unused share. The weight of a finding per level is a field of the selection
  screen (default B 1, C 3, D 10); header, JSON (`summary.debtWeights`), HTML and console text
  name the weights. New KPI *unused share*: the objects that did not run in percent of all
  objects, in the total line, the JSON (`summary.unusedShare`), the HTML and the console text.
- Several usage data sets. The new field *More usage data* takes further data sets, e.g. of
  other production systems. An object ran when it ran in one of them; executions are added
  up, the last use is the newest. The header lists every data set, the export names them all.
- Retire clusters. Objects that did not run and refer to each other get the same number in
  the new column *Cluster*: they go together or not at all. The list shows the objects that
  can go alone first, then the clusters; the JSON has `retireCluster` per object and the HTML
  a section *Retire together*.
- Code in a local package (`$TMP`, `$...`) is no evidence of use: a referrer there no longer
  keeps an object from *Retire* and no longer makes an object *used (derived)*. The row shows
  it as Related by `LOCAL REFERRER`. An object that is local itself keeps its local referrers.
- Two reasons for an object that stays usage unknown: `ASSOCIATION` (a view in use only points
  to it) and `NO CONSUMER` (no service, no view of the assessed packages and no code names
  it). Neither is proposed for retirement.

### Changed

- The assessment runs in the core: `ZCL_CCR_ASSESSMENT` takes the two readers and does every
  step that the report did before (objects, findings, classification, usage, relations,
  where-used of the objects not in use, findings in procedures that never ran, comparison with
  a previous run, uses of SAP objects for the impact view, data of the exports). The report
  keeps the selection screen, the value helps, the lists and the download. No change in the
  result. The flow is unit tested off-stack with test doubles of the readers; for that the two
  reader interfaces are transpiled too, with stand-ins for their SAP dictionary types in
  `test/stubs` (not part of the installation).

### Fixed

- Export: `successor` of a finding holds the names only, each once (ATC gives "Successors: A,
  A"); the findings of an object are in the order of include and line. The plain text gives
  one line per include and SAP object with all its line numbers.
- `ZCL_CCR_CONSOLE` shows the title and the checked system of the ATC run.
- The note on local usage data stays when a further data set comes from the same system.
- Findings popup: the column *Successor* shows the names only, each once, as the JSON file does.
- Worklist: the columns *Usage* and *Related by* keep the width of their longest value. A
  value below the first page showed cut after a filter.
- Narrow columns no longer show a cut header: *Related object*, *Check class*, *Uses SAP
  object* and *Breaks at upgrade* have a short text. `scripts/check-names.mjs` now reports a
  column header longer than 10 characters without one.
- No short dump when the system cannot read the findings of an ATC run. The report stops with
  a message that gives the reason of the system; `ZCL_CCR_CONSOLE` prints it. An earlier run
  that cannot be read is left out of the trend, and a previous run that cannot be read is not
  compared: the worklist is shown with a message. The ATC reader wraps the exception of the
  ATC API in the new class `ZCX_CCR_READ_FAILURE`, which the core passes on.
- *By package*: the title of the list names the package depth in front of the run title. With
  a long run title the depth was cut off (a list title holds 70 characters).
- HTML summary: the footer names the debt weights of the assessment. It named the default
  weights also when other weights were entered.
- Documentation and comments: the example in `docs/export.md` and two comments carry the
  figures of the sample.

## [0.7.0] - 2026-11-29

Versions 0.3 to 0.6 were milestones without a release; their changes are listed here.

### Added

- Export: *JSON file* and *HTML summary* as outputs on the selection screen, saved as UTF-8 on
  the PC (`ZCL_CCR_EXPORT`, plain ABAP, unit tested; members in `docs/export.md`). An agent
  skill (`skills/clean-core-readiness/SKILL.md`) reads the JSON and plans the work.

- Compare two runs: the field *Compare with run* (F4). The header names the previous
  run with the objects better and worse and the findings new and fixed; the list shows the
  level before, new and fixed findings and the change per object (`ZCL_CCR_COMPARISON`;
  findings are matched by check and message code, not by line).

- Impact by SAP object: a new output on the selection screen. One row per SAP object that
  custom code uses, with its successor, the worst level, the debt, the custom objects that use
  it and how many of them are in use (`ZCL_CCR_IMPACT`). A double click lists those objects
  with level, usage and next step.

- Worklist: the columns *Successor findings* and *Potential score* (findings whose SAP object
  has a successor, codes `*_SUC` of "Usage of APIs", and their debt), *Never-ran findings*
  (findings of an object in use, in procedures that never ran) and *Next step* (Retire, Delete
  procedure, Use successor, Remediate, None). The list starts with the objects in use with
  the highest debt score; the summary gives the potential score per level.

- Findings in code that never ran: the findings popup shows the procedure of each finding
  (method with its class, form, function module; read from the source of its include,
  `ZCL_CCR_PROCEDURES`), whether it ran in the usage data (SUSG per procedure: `CLASSNAME`,
  `SUB_NAME`) and how often. A finding of a used object in a procedure that never ran gets the
  hint to delete the procedure instead of remediating it.

- Used (derived), usage state `DERIVED`, for objects whose usage SUSG does not measure: a CDS
  view exposed in a service binding that was called (`SRVD_RT_ENTITIES`, `SRVB_SERVICES`, calls
  in `SUSG_I_ODATA`), a behavior definition with a pool that ran, an enhancement implementation
  with a BAdI class that ran, an interface implemented by a class that ran, a behavior
  definition and its root view of the same name, and any of them referred to by code in use.
  Related by `SERVICE`, `POOL`, `BADI CLASS`, `ENTITY`, `IMPL CLASS`, `REFERRER`. The summary
  counts them as used and says how many are derived.

- Technical debt score and clean core share: the column "Debt score" weighs the findings of an
  object (B 1, C 3, D 10, constants `ZIF_CCR_ASSESSOR=>DEBT_WEIGHT`); the summary sums it per
  level; the total line gives the clean core share, the objects at level A or B in percent
  (`ZIF_CCR_ASSESSOR~CLEAN_CORE_SHARE`). The default object types follow the "focus object
  types" of SAP Cloud ALM: types that carry logic.

- Findings that break at upgrade: "Usage of APIs" reports an SAP object that SAP deletes in an
  upgrade with the codes `DFUNC`, `DFUNCPA`, `DMETH`, `DMETHPA` and `DTYPE`, once the changelog
  of SAP objects is loaded. The list counts them per object (column "Upgrade findings"), the
  popup flags them ("Breaks at upgrade"), and the header says which changelog is loaded or
  that none is. New: `ZIF_CCR_LEVEL_RULES~BREAKS_AT_UPGRADE`, `ZIF_CCR_ATC_READER~CHANGELOGS`
  (`SYCM_CHLG_HEADER`).

- The report checks that the ATC run checked this system: the objects are read from this
  system, so a run of another system (system context in `SATC_AC_SYS`) or of objects from an
  object provider stops with a message. The run value help and the list header show the
  checked system; the list header also shows the system of the usage data.

### Fixed

- Found in the system test of 0.7 (pull requests #49 to #54):
  - The worklist of the HTML page was in name order: the objects were put back into a table sorted by name. It is now in debt order, as in the list.
  - A comparison with a run of other packages showed every object as worse. A previous run without any clean core finding for the objects in scope is now taken as a run of other packages, and the report shows a warning (E13) instead of comparing.
  - Two selection texts were cut on the screen: *Compare with run (F4)* and *HTML page (download)*.
  - Short column headers in the findings popup (*Proc class*, *Proc runs*) and the impact view (*Objects*, *In use*).
  - abapGit showed a difference for the comparison and export objects: their XML description now equals the ABAP Doc short text.
  - The CI name guard also checks the XML descriptions and the length of selection texts.
- Function groups of table maintenance dialogs (`TVDIR-AREA`) were proposed for retirement:
  a dialog runs only when someone maintains its table, often once or in another system, and
  `SM30` calls it dynamically. Such a function group is now "usage unknown", Related by
  `MAINTAINS` and the table or view. A BAdI implementation class (`ENHOBJ`) that did not run
  is proposed "Retire with ENHO": it goes with its enhancement implementation, and it is
  "usage unknown" when another class of the same enhancement implementation ran.
- Objects that other code still needs were proposed for retirement. Before an object that did
  not run is proposed Retire, the report now reads the code that refers to it: the where-used
  index for classes (`WBCROSSGT`), the callers of the function modules of a function group and
  the entries that name a program (`CROSS`), the main programs of an include program
  (`D010INC`), and for a behavior pool the code that refers to its behavior definition. When
  such code ran, or its usage cannot be measured (interface, behavior definition, unknown
  include), the object is "usage unknown", Related by `REFERRER`. When only code that did not
  run refers to it, the proposal stays Retire and the row names that code, to retire together.
  Own includes, the other pools of a behavior definition and the test frames of SE37 do not
  count. New: `ZIF_CCR_ATC_READER~REFERRERS`; relations carry the type of the related object.
- AMDP classes were proposed for retirement: SUSG does not record database procedures, and the
  CDS table functions that use them are not in the where-used index. A class that implements
  `IF_AMDP_MARKER_HDB` and did not run is now "usage unknown", Related by `AMDP`.
- A class that did not run was proposed for retirement although a related object ran: a
  behavior pool of a behavior definition that another pool serves ("Retire with BDEF"), and a
  class whose superclass ran, for example the MPC_EXT class of a used OData service, whose code
  is inherited. Such a class is now "usage unknown" and never retired; the new columns "Related
  by" and "Related object" name the reason. `ZIF_CCR_ATC_READER~BEHAVIOR_POOLS` is replaced by
  `RELATIONS` (behavior definition from `SEOCLASSDF`, superclass from `SEOMETAREL`), and
  `ZIF_CCR_ASSESSOR~ASSESS` takes these relations.

### Removed

- The diagnostic programs of the test system (`probes/`: `Z_CCR_PROBE`, `ZCL_CCR_TEST_LEVELS`).
  They are specific to one test system and are kept outside the repository; what they confirmed
  is listed under "Open points" in `docs/guide.md`.

## [0.2.0] - 2026-11-27

### Added

- All four clean core checks decide the level: besides "Usage of APIs", also "Critical
  statements" (`CL_CI_TEST_CRITICAL_STATEMENTS`), "Allowed enhancement technologies"
  (`CL_CI_TEST_ADMISSIBLE_ENHANCM`) and "Detect customer modifications"
  (`CL_CI_TEST_CUST_MODIFICATIONS`), with the same rule: note B, warning C, error D.
- Proposal "Retire with BDEF": a behavior pool (class category 06) that did not run goes with
  its behavior definition, not alone. `ZIF_CCR_ATC_READER~BEHAVIOR_POOLS` finds them.
- `Z_CCR_READINESS` (version 1.4): a note above the list when the usage data covers less than a
  year or is local data of this system.
- `Z_CCR_PROBE` 1.4, part E: the tests of the check variant through the classic Code Inspector
  API with their messages, class categories, enhancement implementations, findings per
  exemption status.
- `probes/zcl_ccr_test_levels.clas.abap`: a test object with ATC findings of a known kind, to
  check the levels on a system.

### Fixed

- Objects the system generated (TADIR generation flag X or T, for example thousands of
  `/1BCDWB/*` and `CLR_*` classes in `$TMP`) were listed as level A and proposed for
  retirement. They are left out now.

## 0.1.0 - 2026-11-27 (not tagged; released together with 0.2.0)


### Added

- Repository skeleton: abapGit folder `src/` with the root package, abaplint configuration
  (On-Prem rules of [greltel/abap-llm-rulebook](https://github.com/greltel/abap-llm-rulebook))
  and the abaplint workflow.
- Core logic, package `Z_CCR_CORE`: `ZCL_CCR_LEVEL_RULES` gives a finding of the ATC check
  "Usage of APIs" its clean core level (note B, warning C, error D), `ZCL_CCR_CLASSIFIER`
  gives every object the worst level among its findings.
- Core logic: `ZCL_CCR_ASSESSOR` joins level and usage to a proposal. An object that can be
  measured and did not run is a candidate to retire; otherwise keep at level A or B,
  remediate at C, remediate first at D. Usage can be measured for classes, function groups
  and programs only; every other object has usage "unknown" and is never proposed to retire.
- ATC reader: `ZIF_CCR_ATC_READER` and its adapter `ZCL_CCR_ATC_READER` list the complete
  runs of a check variant, read the findings of one run through the classic ATC API and read
  the objects of the checked packages and their subpackages from TADIR (an ATC result does
  not list the objects it checked).
- Usage reader: `ZIF_CCR_USAGE_READER` and its adapter `ZCL_CCR_USAGE_READER` list the usage
  data sets of SUSG with their period and sum the executions and the last use of the checked
  objects in one data set, in the database.
- Report `Z_CCR_READINESS`: choose the ATC run of the check variant and the usage data set
  with value help, enter the packages of the run and the object types (default CLAS, INTF,
  PROG, FUGR, DDLS, BDEF, ENHO); the ALV list shows one row per object with level, findings
  per level, usage and proposal, and above it the run and the period of the usage data.
  Export to a spreadsheet from the ALV toolbar.
- `ZCL_CCR_CLASSIFIER` takes the checked objects too: an object without any finding is level A.
- Workflow `unit`: the ABAP Unit tests of `src/core` run off-stack on every pull request.
- Probe program `Z_CCR_PROBE` that confirms the ATC and SUSG interfaces of a system.
- Probe `Z_CCR_PROBE` 1.3, part D for the ATC reader: attributes of a finding (where the
  referenced object is kept), checks and message codes of the clean core check variant, and
  the stored content of a run (whether it lists the checked objects).
- Guide to the method: `docs/guide.md`.

### Changed

- `Z_CCR_READINESS`: two pushbuttons on the selection screen, "How to run ATC" (the steps to run
  ATC with the clean core variant, in a popup) and "Open transaction ATC". The input fields are
  no longer OBLIGATORY, so the buttons work on an empty screen; the report checks that run,
  packages and usage data set are filled in.
- README: installation, usage of `Z_CCR_READINESS`, the level from the message kind of "Usage
  of APIs", usage state "unknown", limits of version 0.1.
- Guide: level from the message kind instead of the priority, steps to read the result,
  usage per procedure and "usage unknown", new pitfalls, open points confirmed on S/4HANA 2025.

### Fixed

- The packages and object types on the selection screen are the scope of the assessment. With
  a package narrower than the ATC run, objects with findings from other packages were listed
  too, while the objects without findings of those packages were not, so levels C and D looked
  more frequent than they are. `ZCL_CCR_CLASSIFIER` now leaves out findings of objects outside
  the list it is given.
- `ZCL_CCR_CLASSIFIER` raised `CX_SY_DYN_CALL_ILLEGAL_TYPE` in a system: it passed a row of a
  sorted table to a CHANGING parameter. The row is now handed over as a reference. The
  off-stack tests had not shown it, because the transpiler does not protect table keys.
- `Z_CCR_PROBE` masks fields named `RESP*` as user names.
- `Z_CCR_READINESS`: the value helps of run and usage data set failed. Their ID column had a
  built-in type; the value help reads its columns from the dictionary, so the ID has the type
  `SYSUUID_C32` now. A failing value help shows its return code instead of "No values".
- `Z_CCR_READINESS`: the length of the selection texts in the program XML is the one the
  system writes (text plus 8), so abapGit shows no difference after a pull.

[1.1.0]: https://github.com/Nexform/clean-core-readiness/releases/tag/v1.1.0
[1.0.0]: https://github.com/Nexform/clean-core-readiness/releases/tag/v1.0.0
[0.7.0]: https://github.com/Nexform/clean-core-readiness/releases/tag/v0.7.0
[0.2.0]: https://github.com/Nexform/clean-core-readiness/releases/tag/v0.2.0
