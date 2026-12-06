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
  TYPES: BEGIN OF report,
           context     TYPE report_context,
           summary     TYPE zif_ccr_assessor=>summary,
           share       TYPE zif_ccr_assessor=>share_percent,
           packages    TYPE zif_ccr_assessor=>package_summaries,
           assessments TYPE zif_ccr_assessor=>assessments,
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

ENDINTERFACE.
