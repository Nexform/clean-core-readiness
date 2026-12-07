"! <p class="shorttext synchronized" lang="EN">Export of the assessment: JSON and HTML summary</p>
"! Writes the result of the assessment for other tools and for people: JSON with every object,
"! for scripts and agents; a self-contained HTML page with the key figures, for a mail or a
"! steering meeting.
INTERFACE zif_ccr_export PUBLIC.

  "! What the assessment rests on: the ATC run and the usage data
  TYPES: BEGIN OF report_context,
           tool_version      TYPE string,
           run_title         TYPE string,
           run_id            TYPE string,
           checked_system    TYPE string,
           usage_description TYPE string,
           usage_system      TYPE string,
           usage_from        TYPE d,
           usage_to          TYPE d,
           usage_days        TYPE i,
           "! Date of the export
           created_on        TYPE d,
         END OF report_context.

  "! The whole result of one assessment
  "! A clean core finding of an object, with the SAP object it uses
  TYPES: BEGIN OF finding,
           check_name      TYPE zif_ccr_level_rules=>check_name,
           code            TYPE zif_ccr_level_rules=>message_code,
           level           TYPE zif_ccr_level_rules=>clean_core_level,
           include         TYPE string,
           line            TYPE i,
           message         TYPE string,
           sap_object_type TYPE string,
           sap_object_name TYPE string,
           successor       TYPE string,
         END OF finding.
  TYPES findings TYPE STANDARD TABLE OF finding WITH EMPTY KEY.

  "! What the export says about an object beyond its assessment
  TYPES: BEGIN OF object_detail,
           object_type     TYPE zif_ccr_level_rules=>object_type,
           object_name     TYPE zif_ccr_level_rules=>object_name,
           package         TYPE zif_ccr_classifier=>package_name,
           author          TYPE zif_ccr_classifier=>author_name,
           "! Procedures with clean core findings that never ran, as CLASS=>METHOD or by name
           idle_procedures TYPE string_table,
           "! The clean core findings; empty when the export was asked to leave them out
           findings        TYPE findings,
           "! How the object was reached, the entry point with the most executions first; empty
           "! for an object that did not run and when the export was asked to leave them out
           entry_points    TYPE zif_ccr_assessor=>entry_point_list,
         END OF object_detail.
  TYPES object_details TYPE SORTED TABLE OF object_detail WITH UNIQUE KEY object_type object_name.

  "! Clean core share and debt of the assessed objects by one run of the ATC run series
  TYPES: BEGIN OF trend_point,
           run_date   TYPE d,
           run_title  TYPE string,
           share      TYPE zif_ccr_assessor=>share_percent,
           debt_score TYPE i,
         END OF trend_point.
  "! One point per run, oldest first; the last one is the assessed run
  TYPES trend_points TYPE STANDARD TABLE OF trend_point WITH EMPTY KEY.

  TYPES: BEGIN OF report,
           context       TYPE report_context,
           summary       TYPE zif_ccr_assessor=>summary,
           share         TYPE zif_ccr_assessor=>share_percent,
           "! Objects that did not run, in percent of all objects
           unused_share  TYPE zif_ccr_assessor=>share_percent,
           "! The weights behind every debt and potential score of the report
           debt_weights  TYPE zif_ccr_level_rules=>debt_weights,
           "! Depth of the package tree to which PACKAGES are rolled up; 0 when every package
           "! stands for itself
           package_depth TYPE i,
           packages      TYPE zif_ccr_assessor=>package_summaries,
           "! Empty when the run belongs to no run series or is the only run of it
           trend         TYPE trend_points,
           assessments   TYPE zif_ccr_assessor=>assessments,
           details       TYPE object_details,
         END OF report.

  "! The report as JSON, one member per field, names in camel case: {"tool", "version", "run",
  "! "usage", "summary": {"cleanCoreShare", "levels": [...]}, "objects": [...]}. Dates are
  "! YYYY-MM-DD, or null when not known. See docs/export.md.
  "!
  "! @parameter report | The result of the assessment
  "! @parameter result | JSON text, UTF-8 when saved
  METHODS to_json
    IMPORTING report        TYPE report
    RETURNING VALUE(result) TYPE string.

  "! The report as one HTML page without outside resources: the run and the usage data, the
  "! clean core share, debt and potential score, the objects per level and usage, the next
  "! steps, and the objects in use with the highest debt score.
  "!
  "! @parameter report      | The result of the assessment
  "! @parameter top_objects | How many objects the worklist on the page shows
  "! @parameter result      | HTML text, UTF-8 when saved
  METHODS to_html
    IMPORTING report        TYPE report
              top_objects   TYPE i DEFAULT 20
    RETURNING VALUE(result) TYPE string.

  "! The result as plain text for a console or a chat: the summary in three lines, then the
  "! brief of each of the objects in use with the highest debt.
  "!
  "! @parameter report | Result of the assessment
  "! @parameter result | Lines separated by line feeds
  METHODS to_text
    IMPORTING report        TYPE report
    RETURNING VALUE(result) TYPE string.

  "! One object as plain text, for a ticket, a developer or an AI agent: what it is, its level
  "! and findings, whether it is in use, the next step, and where the findings are.
  "!
  "! @parameter report      | Result of the assessment
  "! @parameter object_type | Type of the object
  "! @parameter object_name | Its name
  "! @parameter result      | Lines separated by line feeds; empty when the object is not assessed
  METHODS to_brief
    IMPORTING report        TYPE report
              object_type   TYPE zif_ccr_level_rules=>object_type
              object_name   TYPE zif_ccr_level_rules=>object_name
    RETURNING VALUE(result) TYPE string.

ENDINTERFACE.
