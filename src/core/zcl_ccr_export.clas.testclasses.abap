CLASS ltc_export DEFINITION FINAL FOR TESTING
  RISK LEVEL HARMLESS
  DURATION SHORT.

  PRIVATE SECTION.
    DATA cut TYPE REF TO zif_ccr_export.

    METHODS setup.

    "! A report of two objects: ZCL_USED (level C, in use, debt 6) and ZCL_IDLE (level D, not used)
    METHODS sample_report
      RETURNING VALUE(result) TYPE zif_ccr_export=>report.

    METHODS when_json_then_object_members FOR TESTING.
    METHODS when_quote_then_escaped FOR TESTING.
    METHODS when_no_date_then_null FOR TESTING.
    METHODS when_summary_then_share FOR TESTING.
    METHODS when_html_then_escaped FOR TESTING.
    METHODS when_html_then_worklist_in_use FOR TESTING.
    METHODS when_top_one_then_one_row FOR TESTING.
    METHODS when_worklist_then_debt_order FOR TESTING.
    METHODS when_cluster_then_listed FOR TESTING.
    METHODS when_details_then_in_json FOR TESTING.
    METHODS when_brief_then_what_to_do FOR TESTING.
    METHODS when_brief_stranger_then_empty FOR TESTING.
    METHODS when_seven_entries_then_five FOR TESTING.
    METHODS when_text_then_top_objects FOR TESTING.
    METHODS when_same_object_then_one_line FOR TESTING.

    "! The sample report with package, author, a finding and an idle procedure for ZCL_USED
    METHODS detailed_report
      RETURNING VALUE(result) TYPE zif_ccr_export=>report.
    METHODS when_packages_then_by_debt FOR TESTING.
    METHODS when_depth_then_named FOR TESTING.
    METHODS when_other_weights_then_named FOR TESTING.
    METHODS when_trend_then_shown FOR TESTING.
    METHODS when_no_trend_then_no_section FOR TESTING.
    METHODS when_one_package_no_table FOR TESTING.
    METHODS when_no_cluster_no_section FOR TESTING.

ENDCLASS.


CLASS ltc_export IMPLEMENTATION.

  METHOD setup.
    cut = NEW zcl_ccr_export( ).
  ENDMETHOD.


  METHOD sample_report.
    result = VALUE #(
      context      = VALUE #( tool_version = `0.7.0` run_title = `Clean core` run_id = `ABC`
                              checked_system = `DEV` usage_from = '20251129' usage_to = '20261128'
                              usage_days = 365 created_on = '20261129' )
      summary      = VALUE #( ( level = 'A' total = 8 used = 8 )
                              ( level = 'B' )
                              ( level = 'C' total = 1 used = 1 debt_score = 6 potential = 3 )
                              ( level = 'D' total = 1 not_used = 1 debt_score = 10 ) )
      share        = 80
      unused_share = 10
      debt_weights = VALUE #( b = 1 c = 3 d = 10 )
      assessments  = VALUE #( ( object_type = 'CLAS' object_name = 'ZCL_IDLE' level = 'D' findings_d = 1
                                debt_score = 10 usage_state = zif_ccr_assessor=>usage_state-not_used
                                proposal = zif_ccr_assessor=>proposal-retire
                                next_step = zif_ccr_assessor=>next_step-retire )
                              ( object_type = 'CLAS' object_name = 'ZCL_USED' level = 'C' findings_c = 2
                                debt_score = 6 potential_score = 3 findings_successor = 1
                                usage_state = zif_ccr_assessor=>usage_state-used executions = 4581
                                last_used = '20261126' proposal = zif_ccr_assessor=>proposal-remediate
                                next_step = zif_ccr_assessor=>next_step-use_successor ) ) ).
  ENDMETHOD.


  METHOD when_packages_then_by_debt.
    " ARRANGE
    DATA(report) = sample_report( ).
    report-packages = VALUE #( ( package = 'ZSALES' objects = 4 clean = 2 share = '50.0' debt_score = 17
                                 potential_score = 3 used = 2 unknown = 1 not_used = 1 )
                               ( package = 'ZSTOCK' objects = 9 clean = 3 share = '33.3' debt_score = 40
                                 used = 9 ) ).

    " ACT
    DATA(html) = cut->to_html( report ).
    DATA(json) = cut->to_json( report ).

    " ASSERT
    cl_abap_unit_assert=>assert_char_cp(
      act = html
      exp = `*<td>ZSTOCK</td><td>9</td><td>33.3 %</td><td>40</td>*<td>ZSALES</td><td>4</td><td>50.0 %</td>*`
      msg = `The package with the highest debt first` ).
    cl_abap_unit_assert=>assert_char_cp(
      act = json
      exp = `*"packageDepth":0,"packages":[{"package":"ZSALES","objects":4,"cleanCoreShare":50.0,"debtScore":17,` &&
            `"potentialScore":3,"used":2,"unknown":1,"notUsed":1},{"package":"ZSTOCK",*`
      msg = `Every package with its figures` ).
    cl_abap_unit_assert=>assert_char_np( act = html
                                         exp = `*Packages below depth*`
                                         msg = `No note on a roll-up without one` ).
  ENDMETHOD.


  METHOD when_depth_then_named.
    " ARRANGE the packages are rolled up to depth 2
    DATA(report) = sample_report( ).
    report-package_depth = 2.
    report-packages = VALUE #( ( package = 'ZSALES' objects = 4 debt_score = 17 )
                               ( package = 'ZSTOCK' objects = 9 debt_score = 40 ) ).

    " ACT
    DATA(html) = cut->to_html( report ).
    DATA(json) = cut->to_json( report ).

    " ASSERT
    cl_abap_unit_assert=>assert_char_cp( act = html
                                         exp = `*<p>Packages below depth 2 of the package tree count in*<table>*`
                                         msg = `The page says that the packages are rolled up` ).
    cl_abap_unit_assert=>assert_char_cp( act = json
                                         exp = `*"packageDepth":2,"packages":[*`
                                         msg = `The file names the depth of its packages` ).
  ENDMETHOD.


  METHOD when_other_weights_then_named.
    " ARRANGE the report was built with other weights than the default
    DATA(report) = sample_report( ).
    report-debt_weights = VALUE #( b = 2 c = 5 d = 20 ).

    " ACT
    DATA(html) = cut->to_html( report ).

    " ASSERT
    cl_abap_unit_assert=>assert_char_cp( act = html
                                         exp = `*Debt score: findings weighted B 2, C 5, D 20.*`
                                         msg = `The footer names the weights of the report` ).
    cl_abap_unit_assert=>assert_char_np( act = html
                                         exp = `*B 1, C 3, D 10*`
                                         msg = `and nowhere the default weights` ).
  ENDMETHOD.


  METHOD when_trend_then_shown.
    " ARRANGE two runs; the title of the first needs escaping
    DATA(report) = sample_report( ).
    report-trend = VALUE #( ( run_date = '20261101' run_title = `Week 44 <first>` share = '70.0' debt_score = 40 )
                            ( run_date = '20261115' run_title = `Week 46` share = '80.0' debt_score = 16 ) ).

    " ACT
    DATA(json) = cut->to_json( report ).
    DATA(html) = cut->to_html( report ).
    DATA(text) = cut->to_text( report ).

    " ASSERT
    cl_abap_unit_assert=>assert_char_cp(
      act = json
      exp = `*"trend":[{"date":"2026-11-01","run":"Week 44 <first>","cleanCoreShare":70.0,"debtScore":40},` &&
            `{"date":"2026-11-15","run":"Week 46","cleanCoreShare":80.0,"debtScore":16}],"objects":*`
      msg = `One element per run, oldest first` ).
    cl_abap_unit_assert=>assert_char_cp(
      act = html
      exp = `*<h2>Trend over the ATC run series</h2><p>2 runs since 2026-11-01: clean core share 70.0 % ` &&
            `-&gt; 80.0 %, debt score 40 -&gt; 16.</p>*<td>Week 44 &lt;first&gt;</td><td>70.0 %</td><td>40</td>` &&
            `<td><div class="bar" style="width:100%"></div></td>*<td>16</td>` &&
            `<td><div class="bar" style="width:40%"></div></td>*`
      msg = `From where to where, then one row per run with a bar as long as its debt` ).
    cl_abap_unit_assert=>assert_char_cp(
      act = text
      exp = `*Trend: 2 runs since 2026-11-01: clean core share 70.0 % -> 80.0 %, debt score 40 -> 16*`
      msg = `The console text says from where to where` ).
  ENDMETHOD.


  METHOD when_no_trend_then_no_section.
    " ACT
    DATA(json) = cut->to_json( sample_report( ) ).
    DATA(html) = cut->to_html( sample_report( ) ).
    DATA(text) = cut->to_text( sample_report( ) ).

    " ASSERT
    cl_abap_unit_assert=>assert_char_cp( act = json
                                         exp = `*"trend":[],*`
                                         msg = `An empty list without a trend` ).
    cl_abap_unit_assert=>assert_char_np( act = html
                                         exp = `*Trend over*`
                                         msg = `No section without a trend` ).
    cl_abap_unit_assert=>assert_char_np( act = text
                                         exp = `*Trend:*`
                                         msg = `and no line in the console text` ).
  ENDMETHOD.


  METHOD when_one_package_no_table.
    " ARRANGE
    DATA(report) = sample_report( ).
    report-packages = VALUE #( ( package = 'ZSALES' objects = 4 ) ).

    " ACT
    DATA(html) = cut->to_html( report ).

    " ASSERT
    cl_abap_unit_assert=>assert_char_np( act = html
                                         exp = `*Packages with the highest debt*`
                                         msg = `One package is the whole summary already` ).
  ENDMETHOD.


  METHOD detailed_report.
    result = sample_report( ).
    result-details = VALUE #(
      ( object_type     = 'CLAS'
        object_name     = 'ZCL_USED'
        package         = 'ZSALES'
        author          = 'DEV_ANNA'
        idle_procedures = VALUE #( ( `ZCL_USED=>OLD_WAY` ) )
        findings        = VALUE #( ( check_name = 'CL_YCM_CC_CHECK_API_USAGE' code = 'INTRNL_SUC' level = 'C'
                                     include = `ZCL_USED======================CM001` line = 12
                                     message = `Usage of table "BSEG"` sap_object_type = `TABL`
                                     sap_object_name = `BSEG` successor = `I_JOURNALENTRY` ) )
        entry_points    = VALUE #( ( root_type = 'T' root_name = 'ZSALES' kind = 'transaction' executions = 4500
                                     last_used = '20261126' )
                                   ( root_type = 'S' root_name = 'ZSALES_LIST' kind = 'report' executions = 81
                                     last_used = '20261020' ) ) ) ).
  ENDMETHOD.


  METHOD when_details_then_in_json.
    " ACT
    DATA(json) = cut->to_json( detailed_report( ) ).

    " ASSERT
    cl_abap_unit_assert=>assert_char_cp(
      act = json
      exp = `*"name":"ZCL_USED",*"package":"ZSALES","author":"DEV_ANNA","idleProcedures":["ZCL_USED=>OLD_WAY"],` &&
            `"findings":[{"check":"CL_YCM_CC_CHECK_API_USAGE","code":"INTRNL_SUC","level":"C",` &&
            `"include":"ZCL_USED======================CM001","line":12,"message":"Usage of table \"BSEG\"",` &&
            `"sapObjectType":"TABL","sapObject":"BSEG","successor":"I_JOURNALENTRY"}],` &&
            `"entryPoints":[{"type":"T","kind":"transaction","name":"ZSALES","executions":4500,` &&
            `"lastUsed":"2026-11-26"},{"type":"S","kind":"report","name":"ZSALES_LIST","executions":81,` &&
            `"lastUsed":"2026-10-20"}]}*`
      msg = `Package, author, idle procedures, findings and entry points of an object` ).
    cl_abap_unit_assert=>assert_char_cp(
      act = json
      exp = `*"name":"ZCL_IDLE",*"package":"","author":"","idleProcedures":[],"findings":[],"entryPoints":[]}*`
      msg = `An object without details has the members, empty` ).
  ENDMETHOD.


  METHOD when_brief_then_what_to_do.
    " ACT
    DATA(brief) = cut->to_brief( report      = detailed_report( )
                                 object_type = 'CLAS'
                                 object_name = 'ZCL_USED' ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals(
      act = brief
      exp = |CLAS ZCL_USED (package ZSALES, author DEV_ANNA)\n| &&
            |  Level C: findings B 0, C 2, D 0; with a successor 1; in procedures that never ran 0; | &&
            |debt 6, potential 3\n| &&
            |  Usage USED: 4581 executions, last used 2026-11-26\n| &&
            |  Next step: USE SUCCESSOR\n| &&
            |  Reached by: transaction ZSALES (4500), report ZSALES_LIST (81)\n| &&
            |  - Level C, ZCL_USED======================CM001 line 12: uses TABL BSEG, successor I_JOURNALENTRY\n| &&
            |  Never ran: ZCL_USED=>OLD_WAY\n|
      msg = `What the object is, its level, its usage, the next step, how it is reached, where the findings are` ).
  ENDMETHOD.


  METHOD when_seven_entries_then_five.
    " ARRANGE seven reports reach ZCL_USED
    DATA(report) = detailed_report( ).
    report-details[ object_name = 'ZCL_USED' ]-entry_points = VALUE #(
      FOR number = 1 UNTIL number > 7
      ( root_type = 'S' root_name = |ZREPORT_{ number }| kind = 'report' executions = 100 - number ) ).

    " ACT
    DATA(brief) = cut->to_brief( report      = report
                                 object_type = 'CLAS'
                                 object_name = 'ZCL_USED' ).

    " ASSERT
    cl_abap_unit_assert=>assert_char_cp(
      act = brief
      exp = `*  Reached by: report ZREPORT_1 (99), report ZREPORT_2 (98), report ZREPORT_3 (97), ` &&
            `report ZREPORT_4 (96), report ZREPORT_5 (95), and 2 more*`
      msg = `The brief names five entry points and counts the rest` ).
  ENDMETHOD.


  METHOD when_brief_stranger_then_empty.
    cl_abap_unit_assert=>assert_initial( act = cut->to_brief( report      = detailed_report( )
                                                              object_type = 'CLAS'
                                                              object_name = 'ZCL_ELSEWHERE' )
                                         msg = `No brief for an object that is not assessed` ).
  ENDMETHOD.


  METHOD when_same_object_then_one_line.
    " ARRANGE three findings on the same SAP object in one include, one in another include, and
    " one of a CDS view, which has no include
    DATA(report) = detailed_report( ).
    report-details[ object_name = 'ZCL_USED' ]-findings = VALUE #(
      ( level = 'C' include = `ZCL_USED======================CM001` line = 12
        sap_object_type = `CLAS` sap_object_name = `CL_OLD` )
      ( level = 'C' include = `ZCL_USED======================CM001` line = 15
        sap_object_type = `CLAS` sap_object_name = `CL_OLD` )
      ( level = 'C' include = `ZCL_USED======================CM002` line = 3
        sap_object_type = `CLAS` sap_object_name = `CL_OLD` )
      ( level = 'C' include = `ZCL_USED======================CM001` line = 40
        sap_object_type = `CLAS` sap_object_name = `CL_OLD` )
      ( level = 'C' line = 7 sap_object_type = `TABL` sap_object_name = `BSEG` ) ).

    " ACT
    DATA(brief) = cut->to_brief( report      = report
                                 object_type = 'CLAS'
                                 object_name = 'ZCL_USED' ).

    " ASSERT
    cl_abap_unit_assert=>assert_char_cp(
      act = brief
      exp = `*  - Level C, ZCL_USED======================CM001 lines 12, 15, 40: uses CLAS CL_OLD*` &&
            `  - Level C, ZCL_USED======================CM002 line 3: uses CLAS CL_OLD*` &&
            `  - Level C, line 7: uses TABL BSEG*`
      msg = `One line per include and SAP object with all its lines; no include, no name` ).
  ENDMETHOD.


  METHOD when_text_then_top_objects.
    " ACT
    DATA(text) = cut->to_text( detailed_report( ) ).

    " ASSERT
    cl_abap_unit_assert=>assert_char_cp(
      act = text
      exp = `Clean core readiness: ATC run Clean core, checked system DEV*` &&
            `2 objects, clean core share 80.0 %, unused share 10.0 %*Debt weights: B 1, C 3, D 10*` &&
            `Objects in use with the highest debt (top 1):*` &&
            `CLAS ZCL_USED (package ZSALES, author DEV_ANNA)*Next step: USE SUCCESSOR*`
      msg = `The summary, then the brief of each object in use with debt` ).
    cl_abap_unit_assert=>assert_char_np( act = text
                                         exp = `*ZCL_IDLE*`
                                         msg = `An object to retire is no work for a developer` ).
  ENDMETHOD.


  METHOD when_cluster_then_listed.
    " ARRANGE two more idle classes that refer to each other, in cluster 1
    DATA(report) = sample_report( ).
    INSERT VALUE #( object_type = 'CLAS' object_name = 'ZCL_OLD_A'
                    usage_state = zif_ccr_assessor=>usage_state-not_used retire_cluster = 1 )
           INTO TABLE report-assessments.
    INSERT VALUE #( object_type = 'CLAS' object_name = 'ZCL_OLD_B'
                    usage_state = zif_ccr_assessor=>usage_state-not_used retire_cluster = 1 )
           INTO TABLE report-assessments.

    " ACT
    DATA(html) = cut->to_html( report ).
    DATA(json) = cut->to_json( report ).

    " ASSERT
    cl_abap_unit_assert=>assert_char_cp( act = html
                                         exp = `*<td>1</td><td>ZCL_OLD_A, ZCL_OLD_B</td>*`
                                         msg = `One row per cluster with its objects` ).
    cl_abap_unit_assert=>assert_char_cp( act = json
                                         exp = `*"name":"ZCL_OLD_A",*"retireCluster":1,*`
                                         msg = `The cluster of an object` ).
    cl_abap_unit_assert=>assert_char_cp( act = json
                                         exp = `*"name":"ZCL_IDLE",*"retireCluster":0,*`
                                         msg = `0 for an object that can go alone` ).
  ENDMETHOD.


  METHOD when_no_cluster_no_section.
    " ACT
    DATA(html) = cut->to_html( sample_report( ) ).

    " ASSERT
    cl_abap_unit_assert=>assert_char_np( act = html
                                         exp = `*Retire together*`
                                         msg = `No section without a cluster` ).
  ENDMETHOD.


  METHOD when_json_then_object_members.
    " ACT
    DATA(json) = cut->to_json( sample_report( ) ).

    " ASSERT
    cl_abap_unit_assert=>assert_char_cp(
      act = json
      exp = `*{"type":"CLAS","name":"ZCL_USED","level":"C","findingsB":0,"findingsC":2,*`
      msg = `One object with its members` ).
    cl_abap_unit_assert=>assert_char_cp( act = json
                                         exp = `*"executions":4581,"lastUsed":"2026-11-26"*`
                                         msg = `Numbers plain, dates as ISO text` ).
    cl_abap_unit_assert=>assert_char_cp( act = json
                                         exp = `{"schemaVersion":2,"tool":"clean-core-readiness","version":"0.7.0",*`
                                         msg = `The tool and its version first` ).
  ENDMETHOD.


  METHOD when_quote_then_escaped.
    " ARRANGE
    DATA(report) = sample_report( ).
    report-context-run_title = `Run "2" C:\temp`.

    " ACT
    DATA(json) = cut->to_json( report ).

    " ASSERT
    cl_abap_unit_assert=>assert_char_cp( act = json
                                         exp = `*"title":"Run \"2\" C:\\temp"*`
                                         msg = `Quotes and backslashes escaped` ).
  ENDMETHOD.


  METHOD when_no_date_then_null.
    " ACT the idle object has no last use
    DATA(json) = cut->to_json( sample_report( ) ).

    " ASSERT
    cl_abap_unit_assert=>assert_char_cp( act = json
                                         exp = `*"name":"ZCL_IDLE",*"lastUsed":null,*`
                                         msg = `An unknown date is null` ).
  ENDMETHOD.


  METHOD when_summary_then_share.
    " ACT
    DATA(json) = cut->to_json( sample_report( ) ).

    " ASSERT
    cl_abap_unit_assert=>assert_char_cp( act = json
                                         exp = `*"summary":{"cleanCoreShare":80.0,"unusedShare":10.0,` &&
                                               `"debtWeights":{"b":1,"c":3,"d":10},` &&
                                               `"levels":[{"level":"A","objects":8,*`
                                         msg = `Shares with one decimal, the weights behind the debt, the levels` ).
  ENDMETHOD.


  METHOD when_html_then_escaped.
    " ARRANGE
    DATA(report) = sample_report( ).
    report-context-run_title = `R&D <test>`.

    " ACT
    DATA(html) = cut->to_html( report ).

    " ASSERT
    cl_abap_unit_assert=>assert_char_cp( act = html
                                         exp = `*ATC run R&amp;D &lt;test&gt;*`
                                         msg = `Text is escaped for HTML` ).
    cl_abap_unit_assert=>assert_char_cp( act = html
                                         exp = `<!DOCTYPE html>*</html>`
                                         msg = `A whole page` ).
  ENDMETHOD.


  METHOD when_html_then_worklist_in_use.
    " ACT
    DATA(html) = cut->to_html( sample_report( ) ).

    " ASSERT
    cl_abap_unit_assert=>assert_char_cp( act = html
                                         exp = `*<td>ZCL_USED</td>*`
                                         msg = `The object in use is on the worklist` ).
    cl_abap_unit_assert=>assert_char_np( act = html
                                         exp = `*<td>ZCL_IDLE</td>*`
                                         msg = `An object to retire is not` ).
    cl_abap_unit_assert=>assert_char_cp( act = html
                                         exp = `*<b>80.0 %</b>*<b>16</b>debt score (B 1, C 3, D 10)*` &&
                                               `<b>10.0 %</b>unused share*<b>1</b>to retire*`
                                         msg = `The key figures` ).
  ENDMETHOD.


  METHOD when_top_one_then_one_row.
    " ARRANGE a second object in use with a higher debt
    DATA(report) = sample_report( ).
    INSERT VALUE #( object_type = 'PROG' object_name = 'ZREPORT' level = 'D' debt_score = 30
                    usage_state = zif_ccr_assessor=>usage_state-derived ) INTO TABLE report-assessments.

    " ACT
    DATA(html) = cut->to_html( report      = report
                               top_objects = 1 ).

    " ASSERT
    cl_abap_unit_assert=>assert_char_cp( act = html
                                         exp = `*<td>ZREPORT</td>*`
                                         msg = `The highest debt first` ).
    cl_abap_unit_assert=>assert_char_np( act = html
                                         exp = `*<td>ZCL_USED</td>*`
                                         msg = `Only one row` ).
  ENDMETHOD.

  METHOD when_worklist_then_debt_order.
    " ARRANGE a program in use with a higher debt than the class; by name the class comes first
    DATA(report) = sample_report( ).
    INSERT VALUE #( object_type = 'PROG' object_name = 'ZREPORT' level = 'D' debt_score = 30
                    usage_state = zif_ccr_assessor=>usage_state-used ) INTO TABLE report-assessments.

    " ACT
    DATA(html) = cut->to_html( report ).

    " ASSERT
    cl_abap_unit_assert=>assert_char_cp( act = html
                                         exp = `*<td>ZREPORT</td>*<td>ZCL_USED</td>*`
                                         msg = `The highest debt first, not the name` ).
  ENDMETHOD.

ENDCLASS.
