"! <p class="shorttext synchronized" lang="EN">Clean core assessment of one ATC run</p>
"! The whole assessment, from the two readers to the result: the objects of the packages, the
"! findings of the run and their levels, the usage of the objects and of what they are tied to,
"! the code that refers to the objects not in use, and the findings in procedures that never
"! ran. The report shows the result; it holds no step of the assessment itself.
INTERFACE zif_ccr_assessment PUBLIC.

  TYPES usage_ids TYPE STANDARD TABLE OF zif_ccr_usage_reader=>data_set-usage_id WITH EMPTY KEY.

  TYPES:
    "! What to assess: the ATC run, the packages it checked with the object types to take, and
    "! the usage data sets - one per production system or snapshot. An object ran when it ran in
    "! one of them: executions are added up, the last use is the newest. DEBT_WEIGHTS replace the
    "! weights of the debt score; left empty, the default weights apply. PACKAGE_DEPTH rolls the
    "! figures per package up: a package deeper in the package tree counts in the package above it
    "! at that depth, 1 being a package that lies in no other. 0 keeps every package apart.
    BEGIN OF scope,
      result_id     TYPE zif_ccr_atc_reader=>run-result_id,
      packages      TYPE zif_ccr_atc_reader=>package_range,
      object_types  TYPE zif_ccr_atc_reader=>object_type_range,
      usage_ids     TYPE usage_ids,
      debt_weights  TYPE zif_ccr_level_rules=>debt_weights,
      package_depth TYPE i,
    END OF scope.

  TYPES:
    "! A finding by its include and line, with its procedure and whether that ran
    BEGIN OF place,
      include         TYPE zif_ccr_procedures=>include_name,
      line            TYPE i,
      procedure_class TYPE zif_ccr_procedures=>class_name,
      procedure_name  TYPE zif_ccr_procedures=>procedure_name,
      ran             TYPE zif_ccr_procedures=>ran_code,
      executions      TYPE zif_ccr_assessor=>execution_count,
    END OF place.
  TYPES places TYPE STANDARD TABLE OF place WITH EMPTY KEY.

  TYPES:
    "! A function module of a function group of the assessment as an object of its own: the
    "! clean core findings in its include and its own executions. A row without FUNCTION_MODULE
    "! holds the findings of the group that lie in none of its function modules.
    BEGIN OF function_module_row,
      function_group  TYPE zif_ccr_level_rules=>object_name,
      function_module TYPE zif_ccr_level_rules=>object_name,
      package         TYPE zif_ccr_classifier=>package_name,
      level           TYPE zif_ccr_level_rules=>clean_core_level,
      findings_b      TYPE i,
      findings_c      TYPE i,
      findings_d      TYPE i,
      debt_score      TYPE i,
      potential_score TYPE i,
      usage_state     TYPE zif_ccr_assessor=>usage_state_code,
      executions      TYPE zif_ccr_assessor=>execution_count,
      last_used       TYPE d,
    END OF function_module_row.
  "! The row with the highest debt first
  TYPES function_module_rows TYPE STANDARD TABLE OF function_module_row WITH EMPTY KEY.

  "! The most runs of a run series a trend covers, the assessed run included: every earlier
  "! run costs one read of all its findings
  CONSTANTS trend_runs TYPE i VALUE 12.

  "! The most entry points of one object in the export: those with the most executions
  CONSTANTS export_entry_points TYPE i VALUE 10.

  "! Version of the tool, written into the exports
  CONSTANTS tool_version TYPE string VALUE `1.0.0`.

  "! Findings and objects of the run, classified, then assessed with their usage, the calls of
  "! the services that expose CDS views, the views that read each other (from their DDL
  "! sources) and the usage of implementing classes. The objects that
  "! are not in use are assessed again with the code that refers to them: an object that did
  "! not run may be kept by it, one whose usage cannot be measured may be used (derived). The
  "! other methods answer for the assessment that ran last.
  "!
  "! @parameter scope                | The run, its packages and object types, and the usage data sets
  "! @parameter result               | One row per object; empty when the packages hold no object of
  "!                                   the types
  "! @raising   zcx_ccr_read_failure | The findings of the run cannot be read: nothing is assessed
  METHODS assess
    IMPORTING scope         TYPE scope
    RETURNING VALUE(result) TYPE zif_ccr_assessor=>assessments
    RAISING   zcx_ccr_read_failure.

  "! The objects of the assessment with their package.
  METHODS assessed_objects
    RETURNING VALUE(result) TYPE zif_ccr_classifier=>object_keys.

  "! Objects per level and usage state, with their debt.
  METHODS summary
    RETURNING VALUE(result) TYPE zif_ccr_assessor=>summary.

  "! Objects, clean core share, debt and usage per package, rolled up to the package depth of
  "! the scope.
  METHODS packages_summary
    RETURNING VALUE(result) TYPE zif_ccr_assessor=>package_summaries.

  "! The run to compare with when the user names none: the newest earlier run of the same run
  "! series that checked the same system. A run series repeats the same check, so its runs
  "! cover the same packages.
  "!
  "! @parameter run    | The assessed run
  "! @parameter runs   | The complete runs of the check variant
  "! @parameter result | Initial when the run belongs to no run series or is its first run
  METHODS earlier_run
    IMPORTING run           TYPE zif_ccr_atc_reader=>run
              runs          TYPE zif_ccr_atc_reader=>run_list
    RETURNING VALUE(result) TYPE zif_ccr_atc_reader=>run.

  "! How clean core share and debt of the assessed objects moved over the runs of the run
  "! series: one point per run that checked the same system, up to the assessed run, the newest
  "! TREND_RUNS of them. The objects, their packages and the debt weights are those of the
  "! assessment; only the findings differ. A run without any clean core finding for the objects
  "! is left out: it most likely checked other packages. So is an earlier run whose findings
  "! cannot be read any more: the trend is shown without it.
  "!
  "! @parameter run     | The assessed run
  "! @parameter runs    | The complete runs of the check variant
  "! @parameter history | A reader of its own for the earlier runs: the reader of the
  "!                      assessment keeps the findings of the assessed run
  "! @parameter result  | Oldest first, the assessed run last; empty without a run series and
  "!                      without an earlier run to show
  METHODS trend
    IMPORTING run           TYPE zif_ccr_atc_reader=>run
              runs          TYPE zif_ccr_atc_reader=>run_list
              history       TYPE REF TO zif_ccr_atc_reader
    RETURNING VALUE(result) TYPE zif_ccr_export=>trend_points.

  "! The changes since a previous run of the same objects.
  "!
  "! @parameter previous_findings | All findings of the previous run
  "! @parameter result            | One row per object; empty when the previous run has no
  "!                                clean core finding for the objects - an ATC result does not
  "!                                list the objects it checked, so it most likely checked other
  "!                                packages, and every object would look worse
  METHODS changes_since
    IMPORTING previous_findings TYPE zif_ccr_level_rules=>findings
    RETURNING VALUE(result)     TYPE zif_ccr_comparison=>object_changes.

  "! The clean core findings of the objects as uses of SAP objects, for the impact view.
  "!
  "! @parameter result | One row per finding that stands for a level
  METHODS sap_object_uses
    RETURNING VALUE(result) TYPE zif_ccr_impact=>sap_object_uses.

  "! The procedure of each place of an object's findings and whether it ran. The source of an
  "! include is read once.
  "!
  "! @parameter object_type | Type of the object the findings belong to
  "! @parameter object_name | Its name
  "! @parameter places      | Include and line of each finding
  "! @parameter result      | The same places with procedure, ran and executions
  METHODS procedures_of
    IMPORTING object_type   TYPE zif_ccr_level_rules=>object_type
              object_name   TYPE zif_ccr_level_rules=>object_name
              places        TYPE places
    RETURNING VALUE(result) TYPE places.

  "! The function modules of the assessed function groups, each with its own level and usage.
  "! ATC reports a finding for the function group and names the include; the usage data has the
  "! executions per function module.
  "!
  "! A function module that ran is in use. One that did not run takes the usage of its group
  "! when that is unknown, and is not used otherwise - also inside a group that is in use:
  "! nothing reached it in the period of the usage data.
  "!
  "! @parameter result | One row per function module, and one per group for findings outside
  "!                     its function modules
  METHODS function_modules
    RETURNING VALUE(result) TYPE function_module_rows.

  "! The names in the successor text of a finding: ATC gives "Successors: A, A, B", this
  "! gives "A, B".
  METHODS successor_names
    IMPORTING text          TYPE string
    RETURNING VALUE(result) TYPE string.

  "! How objects of the assessment were reached in the usage data sets: their entry points,
  "! with the kind in words. Executions of the same entry point in several data sets are added
  "! up, the last use is the newest.
  "!
  "! @parameter objects | The objects to read entry points for
  "! @parameter result  | Per object the entry point with the most executions first
  METHODS entry_points_of
    IMPORTING objects       TYPE zif_ccr_classifier=>object_keys
    RETURNING VALUE(result) TYPE zif_ccr_assessor=>entry_point_list.

  "! One object of the assessment as a result of its own, for its brief
  "! (ZIF_CCR_EXPORT~TO_BRIEF): its assessment with package, author, findings, procedures that
  "! never ran and entry points. Reads the findings and the entry points of this object only.
  "!
  "! @parameter object_type | Type of the object
  "! @parameter object_name | Its name
  "! @parameter result      | Empty when the object is not assessed
  METHODS object_report
    IMPORTING object_type   TYPE zif_ccr_level_rules=>object_type
              object_name   TYPE zif_ccr_level_rules=>object_name
    RETURNING VALUE(result) TYPE zif_ccr_export=>report.

  "! The result for the export: what it rests on, the summary and every object.
  "!
  "! @parameter run        | The assessed ATC run
  "! @parameter data_sets  | The usage data sets: the export names them all, with the period
  "!                         from the earliest to the latest day and the days of the longest
  "! @parameter created_on | Date of the export
  "! @parameter with_findings | Whether each object comes with its clean core findings and
  "!                            its entry points: one more read per object that has findings,
  "!                            and one of the usage data per data set
  "! @parameter trend      | The points of TREND, when the export is to show them
  METHODS export_data
    IMPORTING run           TYPE zif_ccr_atc_reader=>run
              data_sets     TYPE zif_ccr_usage_reader=>data_set_list
              created_on    TYPE d
              with_findings TYPE abap_bool DEFAULT abap_false
              trend         TYPE zif_ccr_export=>trend_points OPTIONAL
    RETURNING VALUE(result) TYPE zif_ccr_export=>report.

ENDINTERFACE.
