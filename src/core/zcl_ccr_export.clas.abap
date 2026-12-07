"! <p class="shorttext synchronized" lang="EN">Export of the assessment: JSON and HTML summary</p>
"! Builds JSON and HTML as text in plain ABAP, with no SAP library: the export works the same in
"! every release and is unit tested off-stack.
CLASS zcl_ccr_export DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES zif_ccr_export.

  PRIVATE SECTION.
    TYPES texts TYPE STANDARD TABLE OF string WITH EMPTY KEY.
    TYPES:
      "! Number of objects per next step
      BEGIN OF step_count,
        next_step TYPE zif_ccr_assessor=>next_step_code,
        objects   TYPE i,
      END OF step_count.
    TYPES step_counts TYPE SORTED TABLE OF step_count WITH UNIQUE KEY next_step.
    "! Objects in the order of the worklist: a sorted table would put them back in name order
    TYPES worklist_rows TYPE STANDARD TABLE OF zif_ccr_assessor=>assessment WITH EMPTY KEY.
    TYPES package_list TYPE STANDARD TABLE OF zif_ccr_assessor=>package_summary WITH EMPTY KEY.
    TYPES:
      "! The findings of one include that use the same SAP object, with all their lines
      BEGIN OF finding_group,
        level           TYPE zif_ccr_level_rules=>clean_core_level,
        include         TYPE string,
        sap_object_type TYPE string,
        sap_object_name TYPE string,
        successor       TYPE string,
        line_numbers    TYPE string,
        findings        TYPE i,
      END OF finding_group.
    TYPES finding_groups TYPE STANDARD TABLE OF finding_group WITH EMPTY KEY.
    "! Number of packages in the HTML summary
    CONSTANTS top_packages TYPE i VALUE 10.

    CONSTANTS tool_name TYPE string VALUE `clean-core-readiness`.
    "! Version of the JSON members: 2 adds schemaVersion, packages, and per object package,
    "! author, idleProcedures and findings
    CONSTANTS schema_version TYPE i VALUE 2.
    "! Number of objects in the plain text
    CONSTANTS text_objects TYPE i VALUE 10.
    "! Number of entry points of an object that its brief names
    CONSTANTS brief_entry_points_shown TYPE i VALUE 5.

    "! "key":value - VALUE is JSON already
    METHODS member
      IMPORTING key           TYPE string
                value         TYPE string
      RETURNING VALUE(result) TYPE string.

    METHODS json_object
      IMPORTING members       TYPE texts
      RETURNING VALUE(result) TYPE string.

    METHODS json_array
      IMPORTING elements      TYPE texts
      RETURNING VALUE(result) TYPE string.

    "! A JSON string: quotes, backslash and line breaks escaped
    METHODS json_text
      IMPORTING value         TYPE csequence
      RETURNING VALUE(result) TYPE string.

    "! "YYYY-MM-DD", or null for an initial date
    METHODS json_date
      IMPORTING value         TYPE d
      RETURNING VALUE(result) TYPE string.

    "! YYYY-MM-DD, or - for an initial date
    METHODS iso_date
      IMPORTING value         TYPE d
      RETURNING VALUE(result) TYPE string.

    METHODS json_number
      IMPORTING value         TYPE numeric
      RETURNING VALUE(result) TYPE string.

    METHODS run_json
      IMPORTING context       TYPE zif_ccr_export=>report_context
      RETURNING VALUE(result) TYPE string.

    METHODS usage_json
      IMPORTING context       TYPE zif_ccr_export=>report_context
      RETURNING VALUE(result) TYPE string.

    METHODS summary_json
      IMPORTING report        TYPE zif_ccr_export=>report
      RETURNING VALUE(result) TYPE string.

    METHODS level_json
      IMPORTING line          TYPE zif_ccr_assessor=>summary_line
      RETURNING VALUE(result) TYPE string.

    METHODS object_json
      IMPORTING assessment    TYPE zif_ccr_assessor=>assessment
                detail        TYPE zif_ccr_export=>object_detail
      RETURNING VALUE(result) TYPE string.

    METHODS finding_json
      IMPORTING finding       TYPE zif_ccr_export=>finding
      RETURNING VALUE(result) TYPE string.

    "! One object as plain text.
    METHODS brief_of
      IMPORTING assessment    TYPE zif_ccr_assessor=>assessment
                detail        TYPE zif_ccr_export=>object_detail
      RETURNING VALUE(result) TYPE string.

    "! The findings in groups: one per level, include and SAP object, in the order of the
    "! findings.
    METHODS grouped
      IMPORTING findings      TYPE zif_ccr_export=>findings
      RETURNING VALUE(result) TYPE finding_groups.

    "! The findings of an object as lines of the brief, one per include and SAP object, and its
    "! procedures that never ran.
    METHODS brief_findings
      IMPORTING detail        TYPE zif_ccr_export=>object_detail
      RETURNING VALUE(result) TYPE string.

    "! Text with ampersand, angle brackets and double quote escaped for HTML
    METHODS html_text
      IMPORTING value         TYPE csequence
      RETURNING VALUE(result) TYPE string.

    "! One table row; the cells are HTML already
    METHODS html_row
      IMPORTING cells         TYPE texts
                header        TYPE abap_bool DEFAULT abap_false
      RETURNING VALUE(result) TYPE string.

    METHODS html_tiles
      IMPORTING report        TYPE zif_ccr_export=>report
      RETURNING VALUE(result) TYPE string.

    METHODS html_levels
      IMPORTING summary       TYPE zif_ccr_assessor=>summary
      RETURNING VALUE(result) TYPE string.

    METHODS html_steps
      IMPORTING assessments   TYPE zif_ccr_assessor=>assessments
      RETURNING VALUE(result) TYPE string.

    METHODS html_worklist
      IMPORTING assessments   TYPE zif_ccr_assessor=>assessments
                top_objects   TYPE i
      RETURNING VALUE(result) TYPE string.

    METHODS package_json
      IMPORTING package       TYPE zif_ccr_assessor=>package_summary
      RETURNING VALUE(result) TYPE string.

    METHODS entry_point_json
      IMPORTING entry_point   TYPE zif_ccr_assessor=>entry_point
      RETURNING VALUE(result) TYPE string.

    "! "  Reached by: transaction ZSALES (120), report ZSALES_LIST (4), and 3 more" with a line
    "! break: the entry points with the most executions. Empty without an entry point.
    METHODS brief_entry_points
      IMPORTING entry_points  TYPE zif_ccr_assessor=>entry_point_list
      RETURNING VALUE(result) TYPE string.

    METHODS trend_json
      IMPORTING point         TYPE zif_ccr_export=>trend_point
      RETURNING VALUE(result) TYPE string.

    "! "3 runs since 2026-09-30: clean core share 38.9 % -> 50.0 %, debt score 65 -> 49";
    "! empty without a trend.
    METHODS trend_text
      IMPORTING trend         TYPE zif_ccr_export=>trend_points
      RETURNING VALUE(result) TYPE string.

    "! One row per run with a bar for its debt score; empty without a trend.
    METHODS html_trend
      IMPORTING trend         TYPE zif_ccr_export=>trend_points
      RETURNING VALUE(result) TYPE string.

    "! The packages with the highest debt; empty when the assessment has one package only.
    METHODS html_packages
      IMPORTING packages      TYPE zif_ccr_assessor=>package_summaries
                depth         TYPE i
      RETURNING VALUE(result) TYPE string.

    "! The objects to retire that refer to each other, one row per cluster; empty without one.
    METHODS html_clusters
      IMPORTING assessments   TYPE zif_ccr_assessor=>assessments
      RETURNING VALUE(result) TYPE string.

    METHODS html_style
      RETURNING VALUE(result) TYPE string.

    "! The objects in use (used or derived) with debt, the highest debt score first
    METHODS worklist_of
      IMPORTING assessments   TYPE zif_ccr_assessor=>assessments
                top_objects   TYPE i
      RETURNING VALUE(result) TYPE worklist_rows.

    METHODS total_of
      IMPORTING summary       TYPE zif_ccr_assessor=>summary
      RETURNING VALUE(result) TYPE zif_ccr_assessor=>summary_line.

ENDCLASS.


CLASS zcl_ccr_export IMPLEMENTATION.

  METHOD zif_ccr_export~to_json.
    result = json_object( VALUE #( ( member( key   = `schemaVersion`
                                             value = json_number( schema_version ) ) )
                                   ( member( key   = `tool`
                                             value = json_text( tool_name ) ) )
                                   ( member( key   = `version`
                                             value = json_text( report-context-tool_version ) ) )
                                   ( member( key   = `createdOn`
                                             value = json_date( report-context-created_on ) ) )
                                   ( member( key   = `run`
                                             value = run_json( report-context ) ) )
                                   ( member( key   = `usage`
                                             value = usage_json( report-context ) ) )
                                   ( member( key   = `summary`
                                             value = summary_json( report ) ) )
                                   ( member( key   = `packageDepth`
                                             value = json_number( report-package_depth ) ) )
                                   ( member( key   = `packages`
                                             value = json_array( VALUE #( FOR package IN report-packages
                                                                          ( package_json( package ) ) ) ) ) )
                                   ( member( key   = `trend`
                                             value = json_array( VALUE #( FOR point IN report-trend
                                                                          ( trend_json( point ) ) ) ) ) )
                                   ( member( key   = `objects`
                                             value = json_array( VALUE #(
                                               FOR assessment IN report-assessments
                                               ( object_json(
                                                   assessment = assessment
                                                   detail     = VALUE #( report-details[
                                                                  object_type = assessment-object_type
                                                                  object_name = assessment-object_name ]
                                                                  OPTIONAL ) ) ) ) ) ) ) ) ).
  ENDMETHOD.


  METHOD run_json.
    result = json_object( VALUE #( ( member( key   = `title`
                                             value = json_text( context-run_title ) ) )
                                   ( member( key   = `id`
                                             value = json_text( context-run_id ) ) )
                                   ( member( key   = `checkedSystem`
                                             value = json_text( context-checked_system ) ) ) ) ).
  ENDMETHOD.


  METHOD usage_json.
    result = json_object( VALUE #( ( member( key   = `description`
                                             value = json_text( context-usage_description ) ) )
                                   ( member( key   = `system`
                                             value = json_text( context-usage_system ) ) )
                                   ( member( key   = `from`
                                             value = json_date( context-usage_from ) ) )
                                   ( member( key   = `to`
                                             value = json_date( context-usage_to ) ) )
                                   ( member( key   = `days`
                                             value = json_number( context-usage_days ) ) ) ) ).
  ENDMETHOD.


  METHOD trend_json.
    result = json_object( VALUE #( ( member( key = `date`           value = json_date( point-run_date ) ) )
                                   ( member( key = `run`            value = json_text( point-run_title ) ) )
                                   ( member( key = `cleanCoreShare` value = json_number( point-share ) ) )
                                   ( member( key = `debtScore`      value = json_number( point-debt_score ) ) ) ) ).
  ENDMETHOD.


  METHOD trend_text.
    IF trend IS INITIAL.
      RETURN.
    ENDIF.
    DATA(first) = trend[ 1 ].
    DATA(last) = trend[ lines( trend ) ].
    result = |{ lines( trend ) } runs since { iso_date( first-run_date ) }: clean core share { first-share } % | &&
             |-> { last-share } %, debt score { first-debt_score } -> { last-debt_score }|.
  ENDMETHOD.


  METHOD html_trend.
    IF trend IS INITIAL.
      RETURN.
    ENDIF.
    DATA(highest) = REDUCE i( INIT max = 1
                              FOR listed IN trend
                              NEXT max = nmax( val1 = max
                                               val2 = listed-debt_score ) ).
    result = |<h2>Trend over the ATC run series</h2><p>{ html_text( trend_text( trend ) ) }.</p><table>|
          && html_row( cells  = VALUE #( ( `Run on` ) ( `Run` ) ( `Clean core share` ) ( `Debt score` ) ( `` ) )
                       header = abap_true ).
    LOOP AT trend REFERENCE INTO DATA(point).
      DATA(width) = point->debt_score * 100 / highest.
      result = result && html_row( VALUE #( ( iso_date( point->run_date ) )
                                            ( html_text( point->run_title ) )
                                            ( |{ point->share } %| )
                                            ( |{ point->debt_score }| )
                                            ( |<div class="bar" style="width:{ width }%"></div>| ) ) ).
    ENDLOOP.
    result = result && `</table>`.
  ENDMETHOD.


  METHOD summary_json.
    DATA(weights) = report-debt_weights.
    result = json_object( VALUE #( ( member( key   = `cleanCoreShare`
                                             value = json_number( report-share ) ) )
                                   ( member( key   = `unusedShare`
                                             value = json_number( report-unused_share ) ) )
                                   ( member( key   = `debtWeights`
                                             value = json_object( VALUE #(
                                               ( member( key = `b` value = json_number( weights-b ) ) )
                                               ( member( key = `c` value = json_number( weights-c ) ) )
                                               ( member( key = `d` value = json_number( weights-d ) ) ) ) ) ) )
                                   ( member( key   = `levels`
                                             value = json_array( VALUE #( FOR line IN report-summary
                                                                          ( level_json( line ) ) ) ) ) ) ) ).
  ENDMETHOD.


  METHOD level_json.
    result = json_object( VALUE #( ( member( key = `level`          value = json_text( line-level ) ) )
                                   ( member( key = `objects`        value = json_number( line-total ) ) )
                                   ( member( key = `used`           value = json_number( line-used ) ) )
                                   ( member( key = `derived`        value = json_number( line-derived ) ) )
                                   ( member( key = `unknown`        value = json_number( line-unknown ) ) )
                                   ( member( key = `notUsed`        value = json_number( line-not_used ) ) )
                                   ( member( key = `debtScore`      value = json_number( line-debt_score ) ) )
                                   ( member( key = `potentialScore` value = json_number( line-potential ) ) ) ) ).
  ENDMETHOD.


  METHOD object_json.
    DATA(a) = assessment.
    result = json_object( VALUE #( ( member( key = `type`              value = json_text( a-object_type ) ) )
                                   ( member( key = `name`              value = json_text( a-object_name ) ) )
                                   ( member( key = `level`             value = json_text( a-level ) ) )
                                   ( member( key = `findingsB`         value = json_number( a-findings_b ) ) )
                                   ( member( key = `findingsC`         value = json_number( a-findings_c ) ) )
                                   ( member( key = `findingsD`         value = json_number( a-findings_d ) ) )
                                   ( member( key = `findingsUpgrade`   value = json_number( a-findings_upgrade ) ) )
                                   ( member( key = `findingsSuccessor` value = json_number( a-findings_successor ) ) )
                                   ( member( key = `findingsNeverRan`  value = json_number( a-findings_never_ran ) ) )
                                   ( member( key = `debtScore`         value = json_number( a-debt_score ) ) )
                                   ( member( key = `potentialScore`    value = json_number( a-potential_score ) ) )
                                   ( member( key = `usage`             value = json_text( a-usage_state ) ) )
                                   ( member( key = `executions`        value = json_number( a-executions ) ) )
                                   ( member( key = `lastUsed`          value = json_date( a-last_used ) ) )
                                   ( member( key = `proposal`          value = json_text( a-proposal ) ) )
                                   ( member( key = `nextStep`          value = json_text( a-next_step ) ) )
                                   ( member( key = `relatedBy`         value = json_text( a-related_by ) ) )
                                   ( member( key = `relatedObject`     value = json_text( a-related_object ) ) )
                                   ( member( key = `retireCluster`     value = json_number( a-retire_cluster ) ) )
                                   ( member( key = `package`           value = json_text( detail-package ) ) )
                                   ( member( key = `author`            value = json_text( detail-author ) ) )
                                   ( member( key   = `idleProcedures`
                                             value = json_array( VALUE #( FOR procedure IN detail-idle_procedures
                                                                          ( json_text( procedure ) ) ) ) ) )
                                   ( member( key   = `findings`
                                             value = json_array( VALUE #( FOR finding IN detail-findings
                                                                          ( finding_json( finding ) ) ) ) ) )
                                   ( member( key   = `entryPoints`
                                             value = json_array( VALUE #(
                                               FOR entry_point IN detail-entry_points
                                               ( entry_point_json( entry_point ) ) ) ) ) ) ) ).
  ENDMETHOD.


  METHOD entry_point_json.
    DATA(e) = entry_point.
    result = json_object( VALUE #( ( member( key = `type`       value = json_text( e-root_type ) ) )
                                   ( member( key = `kind`       value = json_text( e-kind ) ) )
                                   ( member( key = `name`       value = json_text( e-root_name ) ) )
                                   ( member( key = `executions` value = json_number( e-executions ) ) )
                                   ( member( key = `lastUsed`   value = json_date( e-last_used ) ) ) ) ).
  ENDMETHOD.


  METHOD brief_entry_points.
    IF entry_points IS INITIAL.
      RETURN.
    ENDIF.
    LOOP AT entry_points REFERENCE INTO DATA(entry_point) TO brief_entry_points_shown.
      result = result && COND string( WHEN result IS NOT INITIAL THEN `, ` )
            && |{ entry_point->kind } { entry_point->root_name } ({ entry_point->executions })|.
    ENDLOOP.
    DATA(more) = lines( entry_points ) - brief_entry_points_shown.
    result = |  Reached by: { result }| && COND string( WHEN more > 0 THEN |, and { more } more| ) && |\n|.
  ENDMETHOD.


  METHOD finding_json.
    result = json_object( VALUE #( ( member( key = `check`         value = json_text( finding-check_name ) ) )
                                   ( member( key = `code`          value = json_text( finding-code ) ) )
                                   ( member( key = `level`         value = json_text( finding-level ) ) )
                                   ( member( key = `include`       value = json_text( finding-include ) ) )
                                   ( member( key = `line`          value = json_number( finding-line ) ) )
                                   ( member( key = `message`       value = json_text( finding-message ) ) )
                                   ( member( key = `sapObjectType` value = json_text( finding-sap_object_type ) ) )
                                   ( member( key = `sapObject`     value = json_text( finding-sap_object_name ) ) )
                                   ( member( key = `successor`     value = json_text( finding-successor ) ) ) ) ).
  ENDMETHOD.


  METHOD zif_ccr_export~to_text.
    DATA(context) = report-context.
    result = |Clean core readiness: ATC run { context-run_title }, checked system { context-checked_system }\n|
          && |Usage data { context-usage_description } ({ context-usage_system }), |
          && |{ iso_date( context-usage_from ) } to { iso_date( context-usage_to ) }\n|
          && |{ lines( report-assessments ) } objects, clean core share { report-share } %, |
          && |unused share { report-unused_share } %\n|
          && |Debt weights: B { report-debt_weights-b }, C { report-debt_weights-c }, |
          && |D { report-debt_weights-d }\n|.
    IF report-trend IS NOT INITIAL.
      result = result && |Trend: { trend_text( report-trend ) }\n|.
    ENDIF.
    DATA(worklist) = worklist_of( assessments = report-assessments
                                  top_objects = text_objects ).
    result = result && |\nObjects in use with the highest debt (top { lines( worklist ) }):\n|.
    LOOP AT worklist REFERENCE INTO DATA(assessment).
      DATA(detail) = VALUE zif_ccr_export=>object_detail( report-details[
                                                            object_type = assessment->object_type
                                                            object_name = assessment->object_name ] OPTIONAL ).
      DATA(brief) = brief_of( assessment = assessment->*
                              detail     = detail ).
      result = |{ result }\n{ brief }|.
    ENDLOOP.
  ENDMETHOD.


  METHOD zif_ccr_export~to_brief.
    IF NOT line_exists( report-assessments[ object_type = object_type
                                            object_name = object_name ] ).
      RETURN.
    ENDIF.
    result = brief_of( assessment = report-assessments[ object_type = object_type
                                                        object_name = object_name ]
                       detail     = VALUE #( report-details[ object_type = object_type
                                                             object_name = object_name ] OPTIONAL ) ).
  ENDMETHOD.


  METHOD brief_of.
    DATA(a) = assessment.
    result = |{ a-object_type } { a-object_name }|
          && COND string( WHEN detail-package IS NOT INITIAL
                          THEN | (package { detail-package }, author { detail-author })| )
          && |\n  Level { a-level }: findings B { a-findings_b }, C { a-findings_c }, D { a-findings_d }; |
          && |with a successor { a-findings_successor }; in procedures that never ran { a-findings_never_ran }; |
          && |debt { a-debt_score }, potential { a-potential_score }\n|
          && |  Usage { a-usage_state }: { a-executions } executions, last used { iso_date( a-last_used ) }|
          && COND string( WHEN a-related_by IS NOT INITIAL
                          THEN |; related by { a-related_by } { a-related_object }| )
          && |\n  Next step: { a-next_step }\n|
          && brief_entry_points( detail-entry_points )
          && brief_findings( detail ).
  ENDMETHOD.


  METHOD grouped.
    LOOP AT findings REFERENCE INTO DATA(finding).
      IF NOT line_exists( result[ level           = finding->level
                                  include         = finding->include
                                  sap_object_type = finding->sap_object_type
                                  sap_object_name = finding->sap_object_name
                                  successor       = finding->successor ] ).
        INSERT VALUE #( level           = finding->level
                        include         = finding->include
                        sap_object_type = finding->sap_object_type
                        sap_object_name = finding->sap_object_name
                        successor       = finding->successor
                        line_numbers    = |{ finding->line }|
                        findings        = 1 ) INTO TABLE result.
        CONTINUE.
      ENDIF.
      DATA(group) = REF #( result[ level           = finding->level
                                   include         = finding->include
                                   sap_object_type = finding->sap_object_type
                                   sap_object_name = finding->sap_object_name
                                   successor       = finding->successor ] ).
      group->line_numbers = |{ group->line_numbers }, { finding->line }|.
      group->findings    += 1.
    ENDLOOP.
  ENDMETHOD.


  METHOD brief_findings.
    DATA(groups) = grouped( detail-findings ).
    LOOP AT groups REFERENCE INTO DATA(group).
      DATA(place) = COND string( WHEN group->include IS NOT INITIAL THEN |{ group->include } | )
                 && COND string( WHEN group->findings = 1 THEN `line ` ELSE `lines ` )
                 && group->line_numbers.
      result = result && |  - Level { group->level }, { place }: |
                      && |uses { group->sap_object_type } { group->sap_object_name }|
                      && COND string( WHEN group->successor IS NOT INITIAL
                                      THEN |, successor { group->successor }| )
                      && |\n|.
    ENDLOOP.
    IF detail-idle_procedures IS NOT INITIAL.
      DATA(procedures) = concat_lines_of( table = detail-idle_procedures
                                          sep   = `, ` ).
      result = |{ result }  Never ran: { procedures }\n|.
    ENDIF.
  ENDMETHOD.


  METHOD member.
    result = `"` && key && `":` && value.
  ENDMETHOD.


  METHOD json_object.
    result = `{` && concat_lines_of( table = members
                                     sep   = `,` ) && `}`.
  ENDMETHOD.


  METHOD json_array.
    result = `[` && concat_lines_of( table = elements
                                     sep   = `,` ) && `]`.
  ENDMETHOD.


  METHOD json_text.
    " the backslash first: the other escapes add backslashes of their own
    result = replace( val = CONV string( value ) sub = `\` with = `\\` occ = 0 ).
    result = replace( val = result sub = `"` with = `\"` occ = 0 ).
    result = replace( val = result sub = |\n| with = `\n` occ = 0 ).
    result = replace( val = result sub = |\r| with = `\r` occ = 0 ).
    result = replace( val = result sub = |\t| with = `\t` occ = 0 ).
    result = `"` && result && `"`.
  ENDMETHOD.


  METHOD json_date.
    IF value IS INITIAL OR value = '00000000'.
      result = `null`.
      RETURN.
    ENDIF.
    result = |"{ iso_date( value ) }"|.
  ENDMETHOD.


  METHOD iso_date.
    IF value IS INITIAL OR value = '00000000'.
      result = `-`.
      RETURN.
    ENDIF.
    result = |{ value(4) }-{ value+4(2) }-{ value+6(2) }|.
  ENDMETHOD.


  METHOD json_number.
    result = |{ value }|.
  ENDMETHOD.


  METHOD zif_ccr_export~to_html.
    DATA(context) = report-context.
    result = `<!DOCTYPE html><html lang="en"><head><meta charset="utf-8">`
          && |<title>Clean core readiness: { html_text( context-run_title ) }</title>|
          && html_style( ) && `</head><body><main>`
          && `<h1>Clean core readiness</h1>`
          && |<p class="meta">ATC run { html_text( context-run_title ) } ({ html_text( context-run_id ) }), |
          && |checked system { html_text( context-checked_system ) }.<br>|
          && |Usage data { html_text( context-usage_description ) } ({ html_text( context-usage_system ) }): |
          && |{ iso_date( context-usage_from ) } to { iso_date( context-usage_to ) }, |
          && |{ context-usage_days } days.</p>|
          && html_tiles( report )
          && html_trend( report-trend )
          && `<h2>Objects per level</h2>` && html_levels( report-summary )
          && `<h2>Next steps</h2>` && html_steps( report-assessments )
          && |<h2>Worklist: objects in use with the highest debt (top { top_objects })</h2>|
          && html_worklist( assessments = report-assessments
                            top_objects = top_objects )
          && html_clusters( report-assessments )
          && html_packages( packages = report-packages
                            depth    = report-package_depth )
          && |<p class="meta">Created on { iso_date( context-created_on ) } with { tool_name } |
          && |{ html_text( context-tool_version ) }. Debt score: findings weighted B { report-debt_weights-b }, |
          && |C { report-debt_weights-c }, D { report-debt_weights-d }. |
          && `Potential score: the debt of findings whose SAP object has a successor.</p>`
          && `</main></body></html>`.
  ENDMETHOD.


  METHOD html_tiles.
    DATA(total) = total_of( report-summary ).
    DATA(retire) = REDUCE i( INIT sum = 0
                             FOR assessment IN report-assessments
                             WHERE ( next_step = zif_ccr_assessor=>next_step-retire )
                             NEXT sum = sum + 1 ).
    result = `<div class="tiles">`
          && |<div class="tile"><b>{ report-share } %</b>clean core share (A and B)</div>|
          && |<div class="tile"><b>{ total-debt_score }</b>debt score (B { report-debt_weights-b }, |
          && |C { report-debt_weights-c }, D { report-debt_weights-d })</div>|
          && |<div class="tile"><b>{ total-potential }</b>potential score</div>|
          && |<div class="tile"><b>{ total-total }</b>objects, { total-used } in use</div>|
          && |<div class="tile"><b>{ report-unused_share } %</b>unused share</div>|
          && |<div class="tile"><b>{ retire }</b>to retire</div>|
          && `</div>`.
  ENDMETHOD.


  METHOD html_levels.
    result = `<table>` && html_row( cells  = VALUE #( ( `Level` ) ( `Objects` ) ( `Used` ) ( `of them derived` )
                                                      ( `Usage unknown` ) ( `Not used` ) ( `Debt score` )
                                                      ( `Potential score` ) )
                                    header = abap_true ).
    LOOP AT summary REFERENCE INTO DATA(line).
      result = result && html_row( VALUE #( ( |<span class="level { line->level }">{ line->level }</span>| )
                                            ( |{ line->total }| ) ( |{ line->used }| ) ( |{ line->derived }| )
                                            ( |{ line->unknown }| ) ( |{ line->not_used }| )
                                            ( |{ line->debt_score }| ) ( |{ line->potential }| ) ) ).
    ENDLOOP.
    result = result && `</table>`.
  ENDMETHOD.


  METHOD html_steps.
    DATA counts TYPE step_counts.

    LOOP AT assessments REFERENCE INTO DATA(assessment).
      IF NOT line_exists( counts[ next_step = assessment->next_step ] ).
        INSERT VALUE #( next_step = assessment->next_step ) INTO TABLE counts.
      ENDIF.
      DATA(step_line) = REF #( counts[ next_step = assessment->next_step ] ).
      step_line->objects += 1.
    ENDLOOP.
    result = `<table>` && html_row( cells  = VALUE #( ( `Next step` ) ( `Objects` ) )
                                    header = abap_true ).
    LOOP AT counts REFERENCE INTO DATA(step_count).
      result = result && html_row( VALUE #( ( html_text( step_count->next_step ) )
                                            ( |{ step_count->objects }| ) ) ).
    ENDLOOP.
    result = result && `</table>`.
  ENDMETHOD.


  METHOD html_worklist.
    result = `<table>` && html_row( cells  = VALUE #( ( `Type` ) ( `Object` ) ( `Level` ) ( `Debt score` )
                                                      ( `Potential score` ) ( `Usage` ) ( `Next step` ) )
                                    header = abap_true ).
    DATA(worklist) = worklist_of( assessments = assessments
                                  top_objects = top_objects ).
    LOOP AT worklist INTO DATA(assessment).
      result = result && html_row( VALUE #( ( html_text( assessment-object_type ) )
                                            ( html_text( assessment-object_name ) )
                                            ( |<span class="level { assessment-level }">{ assessment-level }</span>| )
                                            ( |{ assessment-debt_score }| ) ( |{ assessment-potential_score }| )
                                            ( html_text( assessment-usage_state ) )
                                            ( html_text( assessment-next_step ) ) ) ).
    ENDLOOP.
    result = result && `</table>`.
  ENDMETHOD.


  METHOD package_json.
    result = json_object( VALUE #( ( member( key = `package`        value = json_text( package-package ) ) )
                                   ( member( key = `objects`        value = json_number( package-objects ) ) )
                                   ( member( key = `cleanCoreShare` value = json_number( package-share ) ) )
                                   ( member( key = `debtScore`      value = json_number( package-debt_score ) ) )
                                   ( member( key = `potentialScore` value = json_number( package-potential_score ) ) )
                                   ( member( key = `used`           value = json_number( package-used ) ) )
                                   ( member( key = `unknown`        value = json_number( package-unknown ) ) )
                                   ( member( key = `notUsed`        value = json_number( package-not_used ) ) ) ) ).
  ENDMETHOD.


  METHOD html_packages.
    IF lines( packages ) < 2.
      RETURN.
    ENDIF.
    DATA(by_debt) = VALUE package_list( FOR listed IN packages ( listed ) ).
    SORT by_debt BY debt_score DESCENDING objects DESCENDING package.
    DATA(shown) = COND string( WHEN lines( packages ) > top_packages
                               THEN | (top { top_packages } of { lines( packages ) })| ).
    DATA(rolled_up) = COND string( WHEN depth > 0
                                   THEN |<p>Packages below depth { depth } of the package tree count in the | &&
                                        |package above them at that depth.</p>| ).
    result = |<h2>Packages with the highest debt{ shown }</h2>{ rolled_up }<table>|
          && html_row( cells  = VALUE #( ( `Package` ) ( `Objects` ) ( `Clean core share` ) ( `Debt` )
                                         ( `Potential` ) ( `Used` ) ( `Unknown` ) ( `Not used` ) )
                       header = abap_true ).
    LOOP AT by_debt REFERENCE INTO DATA(package) TO top_packages.
      result = result && html_row( VALUE #( ( html_text( package->package ) )
                                            ( |{ package->objects }| )
                                            ( |{ package->share } %| )
                                            ( |{ package->debt_score }| )
                                            ( |{ package->potential_score }| )
                                            ( |{ package->used }| )
                                            ( |{ package->unknown }| )
                                            ( |{ package->not_used }| ) ) ).
    ENDLOOP.
    result = result && `</table>`.
  ENDMETHOD.


  METHOD html_clusters.
    DATA names TYPE string_table.

    LOOP AT assessments REFERENCE INTO DATA(assessment) WHERE retire_cluster > 0.
      WHILE lines( names ) < assessment->retire_cluster.
        INSERT `` INTO TABLE names.
      ENDWHILE.
      DATA(name) = REF #( names[ assessment->retire_cluster ] ).
      name->* = COND #( WHEN name->* IS INITIAL
                        THEN html_text( assessment->object_name )
                        ELSE |{ name->* }, { html_text( assessment->object_name ) }| ).
    ENDLOOP.
    IF names IS INITIAL.
      RETURN.
    ENDIF.
    result = `<h2>Retire together: objects that did not run and refer to each other</h2><table>`
          && html_row( cells  = VALUE #( ( `Cluster` ) ( `Objects` ) )
                       header = abap_true ).
    LOOP AT names REFERENCE INTO name.
      result = result && html_row( VALUE #( ( |{ sy-tabix }| ) ( name->* ) ) ).
    ENDLOOP.
    result = result && `</table>`.
  ENDMETHOD.


  METHOD worklist_of.
    DATA in_use TYPE worklist_rows.

    in_use = VALUE #( FOR assessment IN assessments
                      WHERE (     debt_score > 0
                              AND (    usage_state = zif_ccr_assessor=>usage_state-used
                                    OR usage_state = zif_ccr_assessor=>usage_state-derived ) )
                      ( assessment ) ).
    SORT in_use BY debt_score DESCENDING object_type object_name.
    LOOP AT in_use INTO DATA(row) TO top_objects.
      INSERT row INTO TABLE result.
    ENDLOOP.
  ENDMETHOD.


  METHOD total_of.
    LOOP AT summary REFERENCE INTO DATA(line).
      result-total      += line->total.
      result-used       += line->used.
      result-debt_score += line->debt_score.
      result-potential  += line->potential.
    ENDLOOP.
  ENDMETHOD.


  METHOD html_row.
    DATA(tag) = COND string( WHEN header = abap_true THEN `th` ELSE `td` ).
    result = `<tr>` && REDUCE string( INIT row = ``
                                      FOR cell IN cells
                                      NEXT row = |{ row }<{ tag }>{ cell }</{ tag }>| ) && `</tr>`.
  ENDMETHOD.


  METHOD html_text.
    result = replace( val = CONV string( value ) sub = `&` with = `&amp;` occ = 0 ).
    result = replace( val = result sub = `<` with = `&lt;` occ = 0 ).
    result = replace( val = result sub = `>` with = `&gt;` occ = 0 ).
    result = replace( val = result sub = `"` with = `&quot;` occ = 0 ).
  ENDMETHOD.


  METHOD html_style.
    result = `<style>body{font-family:system-ui,sans-serif;margin:0;color:#1f2328;background:#f6f8fa}`
          && `main{max-width:1000px;margin:auto;padding:24px}h1{margin:0 0 8px}h2{margin-top:32px}`
          && `.meta{color:#57606a;font-size:14px}.tiles{display:flex;flex-wrap:wrap;gap:12px;margin-top:16px}`
          && `.tile{background:#fff;border:1px solid #d0d7de;border-radius:8px;padding:12px 16px;min-width:140px}`
          && `.tile b{display:block;font-size:24px}table{border-collapse:collapse;background:#fff;width:100%}`
          && `th,td{border:1px solid #d0d7de;padding:6px 10px;text-align:left;font-size:14px}th{background:#eaeef2}`
          && `.level{display:inline-block;min-width:20px;text-align:center;border-radius:4px;font-weight:bold}`
          && `.A{background:#dafbe1}.B{background:#fff8c5}.C{background:#ffe2cc}.D{background:#ffd7d5}`
          && `.bar{background:#57606a;height:10px;min-width:1px}</style>`.
  ENDMETHOD.

ENDCLASS.
