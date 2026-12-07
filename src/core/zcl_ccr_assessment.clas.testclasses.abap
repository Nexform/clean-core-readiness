"! Answers of the ATC reader that a test sets, and what the assessment asked it for
CLASS ltd_atc_reader DEFINITION FINAL FOR TESTING.

  PUBLIC SECTION.
    INTERFACES zif_ccr_atc_reader PARTIALLY IMPLEMENTED.

    TYPES: BEGIN OF object_detail,
             object_name TYPE zif_ccr_level_rules=>object_name,
             detail      TYPE zif_ccr_atc_reader=>finding_detail,
           END OF object_detail.
    TYPES: BEGIN OF include_source,
             include TYPE zif_ccr_procedures=>include_name,
             lines   TYPE zif_ccr_procedures=>source_lines,
           END OF include_source.

    DATA given_objects TYPE zif_ccr_classifier=>object_keys.
    DATA given_findings TYPE zif_ccr_level_rules=>findings.
    DATA given_relations TYPE zif_ccr_assessor=>object_relations.
    DATA given_referrers TYPE zif_ccr_assessor=>object_relations.
    DATA given_places TYPE zif_ccr_atc_reader=>finding_place_list.
    DATA given_details TYPE STANDARD TABLE OF object_detail WITH EMPTY KEY.
    DATA given_sources TYPE STANDARD TABLE OF include_source WITH EMPTY KEY.
    DATA given_ddl_sources TYPE zif_ccr_atc_reader=>ddl_source_list.
    DATA given_package_tree TYPE zif_ccr_atc_reader=>superpackage_list.
    DATA given_function_modules TYPE zif_ccr_atc_reader=>group_function_list.
    "! What the system says when the findings cannot be read; empty: they can be read
    DATA given_failure TYPE string.

    DATA asked_packages TYPE zif_ccr_atc_reader=>package_range.
    DATA asked_result_id TYPE zif_ccr_atc_reader=>run-result_id.
    DATA finding_reads TYPE i.
    DATA referrer_candidates TYPE zif_ccr_classifier=>object_keys.
    DATA detail_requests TYPE string_table.
    DATA source_reads TYPE i.
    DATA tree_reads TYPE i.

ENDCLASS.


CLASS ltd_atc_reader IMPLEMENTATION.

  METHOD zif_ccr_atc_reader~objects.
    asked_packages = packages.
    result = given_objects.
  ENDMETHOD.


  METHOD zif_ccr_atc_reader~package_tree.
    tree_reads += 1.
    result = given_package_tree.
  ENDMETHOD.


  METHOD zif_ccr_atc_reader~findings.
    asked_result_id = result_id.
    finding_reads += 1.
    IF given_failure IS NOT INITIAL.
      RAISE EXCEPTION NEW zcx_ccr_read_failure( reason = given_failure ).
    ENDIF.
    result = given_findings.
  ENDMETHOD.


  METHOD zif_ccr_atc_reader~relations.
    result = given_relations.
  ENDMETHOD.


  METHOD zif_ccr_atc_reader~referrers.
    referrer_candidates = objects.
    result = given_referrers.
  ENDMETHOD.


  METHOD zif_ccr_atc_reader~finding_places.
    result = given_places.
  ENDMETHOD.


  METHOD zif_ccr_atc_reader~function_modules.
    LOOP AT given_function_modules REFERENCE INTO DATA(given).
      IF line_exists( objects[ object_type = 'FUGR'
                               object_name = given->function_group ] ).
        INSERT given->* INTO TABLE result.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.


  METHOD zif_ccr_atc_reader~finding_details.
    INSERT |{ object_name }| INTO TABLE detail_requests.
    LOOP AT given_details REFERENCE INTO DATA(given) WHERE object_name = object_name.
      INSERT given->detail INTO TABLE result.
    ENDLOOP.
  ENDMETHOD.


  METHOD zif_ccr_atc_reader~ddl_sources.
    result = given_ddl_sources.
  ENDMETHOD.


  METHOD zif_ccr_atc_reader~source_of.
    source_reads += 1.
    LOOP AT given_sources REFERENCE INTO DATA(given) WHERE include = include.
      result = given->lines.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.


"! The findings of earlier runs, by run, and which runs the assessment asked for
CLASS ltd_run_history DEFINITION FINAL FOR TESTING.

  PUBLIC SECTION.
    INTERFACES zif_ccr_atc_reader PARTIALLY IMPLEMENTED.

    TYPES: BEGIN OF run_findings,
             result_id TYPE zif_ccr_atc_reader=>run-result_id,
             findings  TYPE zif_ccr_level_rules=>findings,
           END OF run_findings.

    DATA given_runs TYPE STANDARD TABLE OF run_findings WITH EMPTY KEY.
    "! The findings of every run that GIVEN_RUNS does not name
    DATA given_other_runs TYPE zif_ccr_level_rules=>findings.
    DATA asked_runs TYPE STANDARD TABLE OF zif_ccr_atc_reader=>run-result_id WITH EMPTY KEY.
    "! The runs whose findings cannot be read
    DATA unreadable_runs TYPE STANDARD TABLE OF zif_ccr_atc_reader=>run-result_id WITH EMPTY KEY.

ENDCLASS.


CLASS ltd_run_history IMPLEMENTATION.

  METHOD zif_ccr_atc_reader~findings.
    INSERT result_id INTO TABLE asked_runs.
    IF line_exists( unreadable_runs[ table_line = result_id ] ).
      RAISE EXCEPTION NEW zcx_ccr_read_failure( ).
    ENDIF.
    result = given_other_runs.
    IF line_exists( given_runs[ result_id = result_id ] ).
      result = given_runs[ result_id = result_id ]-findings.
    ENDIF.
  ENDMETHOD.

ENDCLASS.


"! Answers of the usage reader that a test sets. Like the adapter, it returns the usage of the
"! objects it is asked for only.
CLASS ltd_usage_reader DEFINITION FINAL FOR TESTING.

  PUBLIC SECTION.
    INTERFACES zif_ccr_usage_reader PARTIALLY IMPLEMENTED.

    TYPES: BEGIN OF owner_usage,
             object_name TYPE zif_ccr_level_rules=>object_name,
             usage       TYPE zif_ccr_procedures=>procedure_usage,
           END OF owner_usage.
    TYPES owner_usages TYPE STANDARD TABLE OF owner_usage WITH EMPTY KEY.

    DATA given_usages TYPE zif_ccr_assessor=>object_usages.
    DATA given_calls TYPE zif_ccr_assessor=>service_calls.
    DATA given_procedure_usages TYPE owner_usages.
    "! A second data set: asked for this ID, the reader answers with the SECOND tables
    DATA second_id TYPE zif_ccr_usage_reader=>data_set-usage_id.
    DATA second_usages TYPE zif_ccr_assessor=>object_usages.
    DATA second_procedure_usages TYPE owner_usages.
    DATA given_entry_points TYPE zif_ccr_assessor=>entry_point_list.
    DATA second_entry_points TYPE zif_ccr_assessor=>entry_point_list.

    DATA asked_usage_id TYPE zif_ccr_usage_reader=>data_set-usage_id.
    "! The object names of every call of ENTRY_POINTS, in the order of the calls
    DATA entry_point_requests TYPE string_table.
    "! The object names of every call of USAGES, in the order of the calls
    DATA usage_requests TYPE string_table.
    DATA call_reads TYPE i.

ENDCLASS.


CLASS ltd_usage_reader IMPLEMENTATION.

  METHOD zif_ccr_usage_reader~usages.
    asked_usage_id = usage_id.
    DATA(rows) = COND zif_ccr_assessor=>object_usages( WHEN second_id IS NOT INITIAL AND usage_id = second_id
                                                       THEN second_usages
                                                       ELSE given_usages ).
    DATA(names) = ``.
    LOOP AT objects REFERENCE INTO DATA(object).
      names = |{ names } { object->object_name }|.
      LOOP AT rows REFERENCE INTO DATA(given)
           WHERE object_type = object->object_type AND object_name = object->object_name.
        INSERT given->* INTO TABLE result.
      ENDLOOP.
    ENDLOOP.
    INSERT condense( names ) INTO TABLE usage_requests.
  ENDMETHOD.


  METHOD zif_ccr_usage_reader~service_calls.
    call_reads += 1.
    result = given_calls.
  ENDMETHOD.


  METHOD zif_ccr_usage_reader~entry_points.
    DATA(rows) = COND zif_ccr_assessor=>entry_point_list( WHEN second_id IS NOT INITIAL AND usage_id = second_id
                                                          THEN second_entry_points
                                                          ELSE given_entry_points ).
    DATA(names) = ``.
    LOOP AT objects REFERENCE INTO DATA(object).
      names = |{ names } { object->object_name }|.
      LOOP AT rows REFERENCE INTO DATA(given)
           WHERE object_type = object->object_type AND object_name = object->object_name.
        INSERT given->* INTO TABLE result.
      ENDLOOP.
    ENDLOOP.
    INSERT condense( names ) INTO TABLE entry_point_requests.
  ENDMETHOD.


  METHOD zif_ccr_usage_reader~procedure_usages.
    DATA(rows) = COND owner_usages( WHEN second_id IS NOT INITIAL AND usage_id = second_id
                                    THEN second_procedure_usages
                                    ELSE given_procedure_usages ).
    LOOP AT objects REFERENCE INTO DATA(object).
      LOOP AT rows REFERENCE INTO DATA(given) WHERE object_name = object->object_name.
        INSERT given->usage INTO TABLE result.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.


CLASS ltc_assessment DEFINITION FINAL FOR TESTING
  RISK LEVEL HARMLESS
  DURATION SHORT.

  PRIVATE SECTION.
    CONSTANTS api_usage TYPE zif_ccr_level_rules=>check_name VALUE 'CL_YCM_CC_CHECK_API_USAGE'.
    CONSTANTS local_data TYPE zif_ccr_usage_reader=>data_set-usage_id VALUE '0000000000000000000000000000B001'.
    CONSTANTS production_data TYPE zif_ccr_usage_reader=>data_set-usage_id
                              VALUE '0000000000000000000000000000B002'.
    "! Include of the first method of class ZCL_RAN
    CONSTANTS method_include TYPE zif_ccr_procedures=>include_name VALUE 'ZCL_RAN=======================CM001'.

    DATA atc_reader TYPE REF TO ltd_atc_reader.
    DATA usage_reader TYPE REF TO ltd_usage_reader.
    DATA cut TYPE REF TO zif_ccr_assessment.
    "! The usage data sets of the assessment: the local data, unless a test adds one
    DATA usage_ids TYPE zif_ccr_assessment=>usage_ids.
    "! The weights of the assessment: none, unless a test sets them
    DATA debt_weights TYPE zif_ccr_level_rules=>debt_weights.
    "! The package depth of the assessment: none, unless a test sets it
    DATA package_depth TYPE i.

    "! ZCL_TOP in ZSALES, ZCL_MID in ZSALES_ORDERS below it, ZCL_LOW in ZSALES_ORDERS_API below
    "! that, each with one level C finding; the tree as the reader gives it
    METHODS given_three_package_levels.

    METHODS setup.

    "! ZCL_RAN with a level C finding that ran, ZCL_IDLE with a level D finding that did not
    METHODS given_two_classes.

    "! The finding of ZCL_RAN lies in method OLD_WAY; only method NEW_WAY ran
    METHODS given_finding_in_idle_method.

    "! A called service exposes ZC_ORDER, a projection of ZI_ORDER. The DDL source of ZI_ORDER
    "! is given by each test.
    METHODS given_called_projection
      IMPORTING interface_view TYPE string.

    "! Assesses run A001 for the packages ZSALES*; a test that makes the reader fail calls the
    "! assessment itself
    METHODS assess
      RETURNING VALUE(result) TYPE zif_ccr_assessor=>assessments.

    METHODS when_no_object_then_nothing FOR TESTING.
    METHODS when_scope_then_passed_on FOR TESTING.
    METHODS when_ran_then_used FOR TESTING.
    METHODS when_no_usage_then_retire FOR TESTING.
    METHODS when_clean_then_usage_read FOR TESTING.
    METHODS when_service_called_then_used FOR TESTING.
    METHODS when_no_service_then_no_calls FOR TESTING.
    METHODS when_referrer_ran_then_unknown FOR TESTING.
    METHODS when_in_use_then_no_where_used FOR TESTING.
    METHODS when_referrer_then_usage_read FOR TESTING.
    METHODS when_class_ran_then_interface FOR TESTING.
    METHODS when_local_referrer_retire FOR TESTING.
    METHODS when_local_object_then_kept FOR TESTING.
    METHODS when_view_stack_then_derived FOR TESTING.
    METHODS when_pointed_to_then_reason FOR TESTING.
    METHODS when_read_and_pointed_then_cds FOR TESTING.
    METHODS when_other_ddl_name_then_found FOR TESTING.
    METHODS when_table_function_then_class FOR TESTING.
    METHODS when_unknown_name_no_consumer FOR TESTING.
    METHODS when_view_names_itself_no_row FOR TESTING.
    METHODS when_never_ran_then_counted FOR TESTING.
    METHODS when_procedure_ran_then_none FOR TESTING.
    METHODS when_other_check_then_no_place FOR TESTING.
    METHODS when_same_include_one_read FOR TESTING.
    METHODS when_other_class_its_usage FOR TESTING.
    METHODS when_previous_run_then_changes FOR TESTING.
    METHODS when_previous_clean_then_empty FOR TESTING.
    METHODS when_uses_then_levels_only FOR TESTING.
    METHODS when_summary_then_per_level FOR TESTING.
    METHODS when_export_then_context FOR TESTING.
    METHODS when_export_then_result FOR TESTING.
    METHODS when_weights_then_other_debt FOR TESTING.
    METHODS when_again_then_new_result FOR TESTING.
    METHODS when_unreadable_then_failure FOR TESTING.
    METHODS when_two_sets_then_added_up FOR TESTING.
    METHODS when_ran_elsewhere_then_used FOR TESTING.
    METHODS when_two_sets_then_all_calls FOR TESTING.
    METHODS when_procedure_ran_elsewhere FOR TESTING.
    METHODS when_two_sets_then_both_named FOR TESTING.
    METHODS when_packages_then_in_export FOR TESTING.
    METHODS when_depth_two_then_rolled_up FOR TESTING.
    METHODS when_depth_one_then_one_row FOR TESTING.
    METHODS when_no_depth_then_no_tree FOR TESTING.
    METHODS when_deep_depth_then_unchanged FOR TESTING.
    METHODS when_tree_loops_then_ends FOR TESTING.
    METHODS when_export_then_details FOR TESTING.
    METHODS when_series_then_run_before FOR TESTING.
    METHODS when_no_series_then_no_run FOR TESTING.
    METHODS when_first_of_series_no_run FOR TESTING.

    "! Runs of the series WEEKLY on 1, 8 and 15 November for system DEV, one of 9 November for
    "! another system, one of 10 November of another series, one of 12 November without series
    METHODS weekly_runs
      RETURNING VALUE(result) TYPE zif_ccr_atc_reader=>run_list.
    METHODS when_findings_asked_then_read FOR TESTING.

    CONSTANTS week_44 TYPE zif_ccr_atc_reader=>run-result_id VALUE '0000000000000000000000000000A044'.
    CONSTANTS week_45 TYPE zif_ccr_atc_reader=>run-result_id VALUE '0000000000000000000000000000A045'.
    CONSTANTS week_46 TYPE zif_ccr_atc_reader=>run-result_id VALUE '0000000000000000000000000000A046'.

    "! The two classes assessed by the run of week 46. In week 45 only ZCL_IDLE had its level D
    "! finding; in week 44 ZCL_RAN had two level C findings beside it.
    METHODS given_three_weeks
      RETURNING VALUE(result) TYPE REF TO ltd_run_history.

    "! ZCL_RAN was reached by transaction ZSALES 30 times and by report ZSALES_LIST 400 times
    METHODS given_two_entry_points.

    METHODS when_entry_points_then_most FOR TESTING.
    METHODS when_two_sets_entry_added_up FOR TESTING.
    METHODS when_new_root_type_then_code FOR TESTING.
    METHODS when_export_then_entry_points FOR TESTING.
    METHODS when_no_findings_no_entry_read FOR TESTING.
    METHODS when_many_entry_points_top_ten FOR TESTING.

    "! Function group ZSALES_RFC in package ZSALES with three function modules. Z_SALES_GET has
    "! a level C finding and ran 40 times, Z_SALES_SET has a level B finding and Z_SALES_OLD
    "! none, and neither ran. A level D finding lies in the top include of the group.
    METHODS given_function_group.

    METHODS when_modules_then_own_rows FOR TESTING.
    METHODS when_group_unknown_module_too FOR TESTING.
    METHODS when_namespace_then_include FOR TESTING RAISING cx_static_check.
    METHODS when_no_group_then_no_rows FOR TESTING.
    METHODS when_weights_then_module_debt FOR TESTING.
    METHODS when_successor_text_then_names FOR TESTING.

    METHODS when_one_object_then_report FOR TESTING.
    METHODS when_stranger_then_no_report FOR TESTING.

    METHODS when_series_then_trend FOR TESTING.
    METHODS when_week_unreadable_left_out FOR TESTING.
    METHODS when_no_series_then_no_trend FOR TESTING.
    METHODS when_first_run_then_no_trend FOR TESTING.
    METHODS when_other_packages_no_point FOR TESTING.
    METHODS when_many_runs_then_newest FOR TESTING.
    METHODS when_weights_then_trend_too FOR TESTING.
    METHODS when_trend_then_in_export FOR TESTING.
    METHODS when_successors_then_names FOR TESTING.

ENDCLASS.


CLASS ltc_assessment IMPLEMENTATION.

  METHOD setup.
    atc_reader = NEW #( ).
    usage_reader = NEW #( ).
    cut = NEW zcl_ccr_assessment( atc_reader   = atc_reader
                                  usage_reader = usage_reader ).
    usage_ids = VALUE #( ( local_data ) ).
  ENDMETHOD.


  METHOD given_two_classes.
    atc_reader->given_objects = VALUE #( ( object_type = 'CLAS' object_name = 'ZCL_IDLE' package = 'ZSALES' )
                                         ( object_type = 'CLAS' object_name = 'ZCL_RAN' package = 'ZSALES' ) ).
    atc_reader->given_findings = VALUE #(
      ( object_type = 'CLAS' object_name = 'ZCL_RAN' check_name = api_usage code = 'INTRNL' kind = 'W' )
      ( object_type = 'CLAS' object_name = 'ZCL_IDLE' check_name = api_usage code = 'NOAPI' kind = 'E' ) ).
    usage_reader->given_usages = VALUE #(
      ( object_type = 'CLAS' object_name = 'ZCL_RAN' executions = 401 last_used = '20261021' ) ).
  ENDMETHOD.


  METHOD given_three_package_levels.
    atc_reader->given_objects = VALUE #(
      ( object_type = 'CLAS' object_name = 'ZCL_LOW' package = 'ZSALES_ORDERS_API' )
      ( object_type = 'CLAS' object_name = 'ZCL_MID' package = 'ZSALES_ORDERS' )
      ( object_type = 'CLAS' object_name = 'ZCL_TOP' package = 'ZSALES' ) ).
    atc_reader->given_findings = VALUE #(
      ( object_type = 'CLAS' object_name = 'ZCL_LOW' check_name = api_usage code = 'INTRNL' kind = 'W' )
      ( object_type = 'CLAS' object_name = 'ZCL_MID' check_name = api_usage code = 'INTRNL' kind = 'W' )
      ( object_type = 'CLAS' object_name = 'ZCL_TOP' check_name = api_usage code = 'INTRNL' kind = 'W' ) ).
    atc_reader->given_package_tree = VALUE #( ( package = 'ZSALES_ORDERS' parent = 'ZSALES' )
                                              ( package = 'ZSALES_ORDERS_API' parent = 'ZSALES_ORDERS' ) ).
  ENDMETHOD.


  METHOD given_finding_in_idle_method.
    given_two_classes( ).
    atc_reader->given_places = VALUE #(
      ( object_type = 'CLAS' object_name = 'ZCL_RAN' check_name = api_usage code = 'INTRNL' kind = 'W'
        include = method_include line = 2 ) ).
    atc_reader->given_sources = VALUE #( ( include = method_include
                                           lines   = VALUE #( ( `  METHOD old_way.` )
                                                              ( `    CALL FUNCTION 'INTERNAL_ONE'.` )
                                                              ( `  ENDMETHOD.` ) ) ) ).
    usage_reader->given_procedure_usages = VALUE #(
      ( object_name = 'ZCL_RAN'
        usage       = VALUE #( class_name = 'ZCL_RAN' name = 'NEW_WAY' executions = 401 last_used = '20261021' ) ) ).
  ENDMETHOD.


  METHOD given_called_projection.
    atc_reader->given_objects = VALUE #( ( object_type = 'CLAS' object_name = 'ZCL_ORDER_AMDP' )
                                         ( object_type = 'DDLS' object_name = 'ZC_ORDER' )
                                         ( object_type = 'DDLS' object_name = 'ZDDL_CUSTOMER' )
                                         ( object_type = 'DDLS' object_name = 'ZI_ORDER' )
                                         ( object_type = 'DDLS' object_name = 'ZR_ORDER' )
                                         ( object_type = 'DDLS' object_name = 'ZTF_ORDER' ) ).
    atc_reader->given_relations = VALUE #(
      ( object_type = 'DDLS' object_name = 'ZC_ORDER' relation = zif_ccr_assessor=>relation-service
        target_type = 'SRVB' target_name = 'ZUI_ORDER_O4' )
      ( object_type = 'CLAS' object_name = 'ZCL_ORDER_AMDP' relation = zif_ccr_assessor=>relation-amdp
        target_type = 'INTF' target_name = 'IF_AMDP_MARKER_HDB' ) ).
    usage_reader->given_calls = VALUE #(
      ( root_type = '4' root_name = '/SAP/OPU/ODATA4/SAP/ZUI_ORDER_O4/SRVD' executions = 12 last_used = '20261125' ) ).
    atc_reader->given_ddl_sources = VALUE #(
      ( name   = 'ZC_ORDER'
        source = `define root view entity ZC_Order as projection on ZI_Order { key Id }` )
      ( name   = 'ZI_ORDER'
        source = interface_view )
      ( name   = 'ZR_ORDER'
        source = `define view entity ZR_Order as select from zorder { key id as Id }` )
      ( name   = 'ZDDL_CUSTOMER'
        source = `define view ZI_Customer as select from zcustomer { key id as Id }` )
      ( name   = 'ZTF_ORDER'
        source = `define table function ZTF_Order returns { id : abap.char(10); } ` &&
                 `implemented by method ZCL_ORDER_AMDP=>read;` ) ).
  ENDMETHOD.


  METHOD assess.
    TRY.
        result = cut->assess( VALUE #( result_id     = '0000000000000000000000000000A001'
                                       packages      = VALUE #( ( sign = 'I' option = 'CP' low = 'ZSALES*' ) )
                                       usage_ids     = usage_ids
                                       debt_weights  = debt_weights
                                       package_depth = package_depth ) ).
      CATCH zcx_ccr_read_failure INTO DATA(failure).
        cl_abap_unit_assert=>fail( |The findings were not read: { failure->reason }| ).
    ENDTRY.
  ENDMETHOD.


  METHOD when_no_object_then_nothing.
    " ARRANGE the packages hold no object, the run has findings of other packages
    atc_reader->given_findings = VALUE #(
      ( object_type = 'CLAS' object_name = 'ZCL_ELSEWHERE' check_name = api_usage code = 'NOAPI' kind = 'E' ) ).

    " ACT
    DATA(assessments) = assess( ).

    " ASSERT
    cl_abap_unit_assert=>assert_initial( act = assessments
                                         msg = `Without objects there is nothing to assess` ).
    cl_abap_unit_assert=>assert_equals( act = atc_reader->finding_reads
                                        exp = 0
                                        msg = `The findings are not read` ).
    cl_abap_unit_assert=>assert_initial( act = cut->assessed_objects( )
                                         msg = `No object` ).
  ENDMETHOD.


  METHOD when_scope_then_passed_on.
    " ARRANGE
    given_two_classes( ).

    " ACT
    assess( ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = atc_reader->asked_packages[ 1 ]-low
                                        exp = 'ZSALES*'
                                        msg = `Objects of the packages of the scope` ).
    cl_abap_unit_assert=>assert_equals( act = |{ atc_reader->asked_result_id }|
                                        exp = `0000000000000000000000000000A001`
                                        msg = `Findings of the run of the scope` ).
    cl_abap_unit_assert=>assert_equals( act = |{ usage_reader->asked_usage_id }|
                                        exp = `0000000000000000000000000000B001`
                                        msg = `Usage of the data set of the scope` ).
    cl_abap_unit_assert=>assert_equals( act = cut->assessed_objects( )
                                        exp = atc_reader->given_objects
                                        msg = `The objects with their package, for the list` ).
  ENDMETHOD.


  METHOD when_ran_then_used.
    " ARRANGE
    given_two_classes( ).

    " ACT
    DATA(assessments) = assess( ).

    " ASSERT
    DATA(ran) = assessments[ object_type = 'CLAS' object_name = 'ZCL_RAN' ].
    cl_abap_unit_assert=>assert_equals( act = ran-level
                                        exp = zif_ccr_level_rules=>level-c
                                        msg = `A warning of a clean core check is level C` ).
    cl_abap_unit_assert=>assert_equals( act = ran-usage_state
                                        exp = zif_ccr_assessor=>usage_state-used
                                        msg = `The class has a usage row` ).
    cl_abap_unit_assert=>assert_equals( act = ran-executions
                                        exp = 401
                                        msg = `Executions of the usage row` ).
    cl_abap_unit_assert=>assert_equals( act = ran-proposal
                                        exp = zif_ccr_assessor=>proposal-remediate
                                        msg = `Level C in use: remediate` ).
  ENDMETHOD.


  METHOD when_no_usage_then_retire.
    " ARRANGE
    given_two_classes( ).

    " ACT
    DATA(assessments) = assess( ).

    " ASSERT
    DATA(idle) = assessments[ object_type = 'CLAS' object_name = 'ZCL_IDLE' ].
    cl_abap_unit_assert=>assert_equals( act = idle-level
                                        exp = zif_ccr_level_rules=>level-d
                                        msg = `An error of a clean core check is level D` ).
    cl_abap_unit_assert=>assert_equals( act = idle-usage_state
                                        exp = zif_ccr_assessor=>usage_state-not_used
                                        msg = `A class without usage row and without referrer did not run` ).
    cl_abap_unit_assert=>assert_equals( act = idle-next_step
                                        exp = zif_ccr_assessor=>next_step-retire
                                        msg = `Not used: retire` ).
  ENDMETHOD.


  METHOD when_clean_then_usage_read.
    " ARRANGE a class without finding
    atc_reader->given_objects = VALUE #( ( object_type = 'CLAS' object_name = 'ZCL_CLEAN' ) ).
    usage_reader->given_usages = VALUE #(
      ( object_type = 'CLAS' object_name = 'ZCL_CLEAN' executions = 7 last_used = '20261101' ) ).

    " ACT
    DATA(assessments) = assess( ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = usage_reader->usage_requests[ 1 ]
                                        exp = `ZCL_CLEAN`
                                        msg = `Usage is read for every object: one missing would count as not used` ).
    cl_abap_unit_assert=>assert_equals( act = assessments[ object_name = 'ZCL_CLEAN' ]-usage_state
                                        exp = zif_ccr_assessor=>usage_state-used
                                        msg = `Level A and in use` ).
  ENDMETHOD.


  METHOD when_service_called_then_used.
    " ARRANGE a CDS view exposed by a service binding that was called
    atc_reader->given_objects = VALUE #( ( object_type = 'DDLS' object_name = 'ZC_ORDERS' ) ).
    atc_reader->given_relations = VALUE #(
      ( object_type = 'DDLS' object_name = 'ZC_ORDERS' relation = zif_ccr_assessor=>relation-service
        target_type = 'SRVB' target_name = 'ZUI_ORDERS_O4' ) ).
    usage_reader->given_calls = VALUE #(
      ( root_type = '4' root_name = '/SAP/OPU/ODATA4/SAP/ZUI_ORDERS_O4/SRVD' executions = 12 last_used = '20261125' ) ).

    " ACT
    DATA(assessments) = assess( ).

    " ASSERT
    DATA(view) = assessments[ object_type = 'DDLS' object_name = 'ZC_ORDERS' ].
    cl_abap_unit_assert=>assert_equals( act = view-usage_state
                                        exp = zif_ccr_assessor=>usage_state-derived
                                        msg = `The calls of the service make the view used (derived)` ).
    cl_abap_unit_assert=>assert_equals( act = view-related_object
                                        exp = 'ZUI_ORDERS_O4'
                                        msg = `The row names the service binding` ).
    cl_abap_unit_assert=>assert_equals( act = view-last_used
                                        exp = '20261125'
                                        msg = `Last use is the last call of the service` ).
  ENDMETHOD.


  METHOD when_no_service_then_no_calls.
    " ARRANGE no object is exposed by a service binding
    given_two_classes( ).

    " ACT
    assess( ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = usage_reader->call_reads
                                        exp = 0
                                        msg = `The calls are many rows: not read without a service` ).
  ENDMETHOD.


  METHOD when_referrer_ran_then_unknown.
    " ARRANGE a class outside the packages refers to ZCL_IDLE, and it ran
    given_two_classes( ).
    atc_reader->given_referrers = VALUE #(
      ( object_type = 'CLAS' object_name = 'ZCL_IDLE' relation = zif_ccr_assessor=>relation-referrer
        target_type = 'CLAS' target_name = 'ZCL_CALLER' ) ).
    INSERT VALUE #( object_type = 'CLAS' object_name = 'ZCL_CALLER' executions = 3 last_used = '20261110' )
           INTO TABLE usage_reader->given_usages.

    " ACT
    DATA(assessments) = assess( ).

    " ASSERT
    DATA(idle) = assessments[ object_type = 'CLAS' object_name = 'ZCL_IDLE' ].
    cl_abap_unit_assert=>assert_equals( act = idle-usage_state
                                        exp = zif_ccr_assessor=>usage_state-unknown
                                        msg = `Code that ran refers to the class: not proposed for retirement` ).
    cl_abap_unit_assert=>assert_equals( act = idle-related_by
                                        exp = zif_ccr_assessor=>relation-referrer
                                        msg = `The row names the relation` ).
    cl_abap_unit_assert=>assert_equals( act = idle-related_object
                                        exp = 'ZCL_CALLER'
                                        msg = `The row names the referrer` ).
  ENDMETHOD.


  METHOD when_in_use_then_no_where_used.
    " ARRANGE
    given_two_classes( ).

    " ACT
    assess( ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals(
      act = atc_reader->referrer_candidates
      exp = VALUE zif_ccr_classifier=>object_keys( ( object_type = 'CLAS' object_name = 'ZCL_IDLE' ) )
      msg = `Where-used only for the objects not in use` ).
  ENDMETHOD.


  METHOD when_referrer_then_usage_read.
    " ARRANGE ZCL_IDLE has a referrer outside the packages and two among the assessed objects
    given_two_classes( ).
    INSERT VALUE #( object_type = 'CLAS' object_name = 'ZCL_SLEEPER' ) INTO TABLE atc_reader->given_objects.
    atc_reader->given_referrers = VALUE #(
      ( object_type = 'CLAS' object_name = 'ZCL_IDLE' relation = zif_ccr_assessor=>relation-referrer
        target_type = 'CLAS' target_name = 'ZCL_CALLER' )
      ( object_type = 'CLAS' object_name = 'ZCL_IDLE' relation = zif_ccr_assessor=>relation-referrer
        target_type = 'CLAS' target_name = 'ZCL_RAN' )
      ( object_type = 'CLAS' object_name = 'ZCL_IDLE' relation = zif_ccr_assessor=>relation-referrer
        target_type = 'CLAS' target_name = 'ZCL_SLEEPER' )
      ( object_type = 'CLAS' object_name = 'ZCL_IDLE' relation = zif_ccr_assessor=>relation-referrer
        target_name = 'ZSOME_INCLUDE' ) ).

    " ACT
    assess( ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals(
      act = usage_reader->usage_requests
      exp = VALUE string_table( ( `ZCL_IDLE ZCL_RAN ZCL_SLEEPER` ) ( `ZCL_CALLER` ) )
      msg = `Usage of the referrer outside; not again for assessed objects, not for an unknown type` ).
  ENDMETHOD.


  METHOD when_local_referrer_retire.
    " ARRANGE a program in $TMP that ran refers to ZCL_IDLE of package ZSALES
    given_two_classes( ).
    atc_reader->given_referrers = VALUE #(
      ( object_type = 'CLAS' object_name = 'ZCL_IDLE' relation = zif_ccr_assessor=>relation-local_referrer
        target_type = 'PROG' target_name = 'ZTEST_CALLER' ) ).
    INSERT VALUE #( object_type = 'PROG' object_name = 'ZTEST_CALLER' executions = 8 last_used = '20261130' )
           INTO TABLE usage_reader->given_usages.

    " ACT
    DATA(assessments) = assess( ).

    " ASSERT
    DATA(idle) = assessments[ object_type = 'CLAS' object_name = 'ZCL_IDLE' ].
    cl_abap_unit_assert=>assert_equals( act = idle-next_step
                                        exp = zif_ccr_assessor=>next_step-retire
                                        msg = `Local code does not keep an object that can be transported` ).
    cl_abap_unit_assert=>assert_equals( act = idle-related_by
                                        exp = zif_ccr_assessor=>relation-local_referrer
                                        msg = `The row shows the local referrer` ).
    cl_abap_unit_assert=>assert_equals( act = usage_reader->usage_requests
                                        exp = VALUE string_table( ( `ZCL_IDLE ZCL_RAN` ) )
                                        msg = `The usage of local code is not read` ).
  ENDMETHOD.


  METHOD when_local_object_then_kept.
    " ARRANGE the assessed class is local itself
    given_two_classes( ).
    atc_reader->given_objects[ object_name = 'ZCL_IDLE' ]-package = '$TMP'.
    atc_reader->given_referrers = VALUE #(
      ( object_type = 'CLAS' object_name = 'ZCL_IDLE' relation = zif_ccr_assessor=>relation-local_referrer
        target_type = 'PROG' target_name = 'ZTEST_CALLER' ) ).
    INSERT VALUE #( object_type = 'PROG' object_name = 'ZTEST_CALLER' executions = 8 last_used = '20261130' )
           INTO TABLE usage_reader->given_usages.

    " ACT
    DATA(assessments) = assess( ).

    " ASSERT
    DATA(idle) = assessments[ object_type = 'CLAS' object_name = 'ZCL_IDLE' ].
    cl_abap_unit_assert=>assert_equals( act = idle-usage_state
                                        exp = zif_ccr_assessor=>usage_state-unknown
                                        msg = `Local code refers to local code like any other: it ran, so it keeps` ).
    cl_abap_unit_assert=>assert_equals( act = idle-related_by
                                        exp = zif_ccr_assessor=>relation-referrer
                                        msg = `An ordinary referrer` ).
  ENDMETHOD.


  METHOD when_class_ran_then_interface.
    " ARRANGE an interface whose implementing class lies outside the packages and ran
    atc_reader->given_objects = VALUE #( ( object_type = 'INTF' object_name = 'ZIF_PORT' ) ).
    atc_reader->given_relations = VALUE #(
      ( object_type = 'INTF' object_name = 'ZIF_PORT' relation = zif_ccr_assessor=>relation-implementation
        target_type = 'CLAS' target_name = 'ZCL_ADAPTER' ) ).
    usage_reader->given_usages = VALUE #(
      ( object_type = 'CLAS' object_name = 'ZCL_ADAPTER' executions = 9 last_used = '20261105' ) ).

    " ACT
    DATA(assessments) = assess( ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = usage_reader->usage_requests
                                        exp = VALUE string_table( ( `ZIF_PORT` ) ( `ZCL_ADAPTER` ) )
                                        msg = `Usage of the implementing class is read before the first assessment` ).
    cl_abap_unit_assert=>assert_equals( act = assessments[ object_name = 'ZIF_PORT' ]-usage_state
                                        exp = zif_ccr_assessor=>usage_state-derived
                                        msg = `A class that ran implements the interface` ).
  ENDMETHOD.


  METHOD when_view_stack_then_derived.
    " ARRANGE
    given_called_projection( `define view entity ZI_Order as select from ZR_Order { key Id }` ).

    " ACT
    DATA(assessments) = assess( ).

    " ASSERT
    DATA(base_view) = assessments[ object_name = 'ZR_ORDER' ].
    cl_abap_unit_assert=>assert_equals( act = assessments[ object_name = 'ZI_ORDER' ]-related_object
                                        exp = 'ZC_ORDER'
                                        msg = `The projection that the service exposes reads ZI_ORDER` ).
    cl_abap_unit_assert=>assert_equals( act = base_view-usage_state
                                        exp = zif_ccr_assessor=>usage_state-derived
                                        msg = `Down the stack, from the DDL sources: the base view is in use` ).
    cl_abap_unit_assert=>assert_equals( act = base_view-related_by
                                        exp = zif_ccr_assessor=>relation-cds
                                        msg = `The reason is CDS` ).
    cl_abap_unit_assert=>assert_equals( act = base_view-related_object
                                        exp = 'ZI_ORDER'
                                        msg = `The row names the view that reads it` ).
  ENDMETHOD.


  METHOD when_pointed_to_then_reason.
    " ARRANGE ZI_ORDER only points to the customer view
    given_called_projection( `define view entity ZI_Order as select from zorder ` &&
                             `association [0..1] to ZI_Customer as _Customer on 1 = 1 { key id }` ).

    " ACT
    DATA(assessments) = assess( ).

    " ASSERT
    DATA(customer) = assessments[ object_name = 'ZDDL_CUSTOMER' ].
    cl_abap_unit_assert=>assert_equals( act = customer-usage_state
                                        exp = zif_ccr_assessor=>usage_state-unknown
                                        msg = `The target of an association stays usage unknown` ).
    cl_abap_unit_assert=>assert_equals( act = customer-related_by
                                        exp = zif_ccr_assessor=>relation-association
                                        msg = `The row gives the reason` ).
    cl_abap_unit_assert=>assert_equals( act = customer-related_object
                                        exp = 'ZI_ORDER'
                                        msg = `The row names the view in use` ).
  ENDMETHOD.


  METHOD when_read_and_pointed_then_cds.
    " ARRANGE ZI_ORDER joins the customer view and points to it too
    given_called_projection( `define view entity ZI_Order as select from zorder as o ` &&
                             `inner join ZI_Customer as c on c.Id = o.customer ` &&
                             `association [0..1] to ZI_Customer as _Customer on 1 = 1 { key o.id }` ).

    " ACT
    DATA(assessments) = assess( ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = assessments[ object_name = 'ZDDL_CUSTOMER' ]-usage_state
                                        exp = zif_ccr_assessor=>usage_state-derived
                                        msg = `Read and pointed to: read counts` ).
  ENDMETHOD.


  METHOD when_other_ddl_name_then_found.
    " ARRANGE the DDL source ZDDL_CUSTOMER defines the entity ZI_CUSTOMER
    given_called_projection( `define view entity ZI_Order as select from ZI_Customer { key Id }` ).

    " ACT
    DATA(assessments) = assess( ).

    " ASSERT
    DATA(customer) = assessments[ object_type = 'DDLS' object_name = 'ZDDL_CUSTOMER' ].
    cl_abap_unit_assert=>assert_equals( act = customer-usage_state
                                        exp = zif_ccr_assessor=>usage_state-derived
                                        msg = `The entity leads to the CDS object, whatever its DDL source is called` ).
  ENDMETHOD.


  METHOD when_table_function_then_class.
    " ARRANGE ZI_ORDER reads a table function whose AMDP class has no usage row
    given_called_projection( `define view entity ZI_Order as select from ZTF_Order { key id }` ).

    " ACT
    DATA(assessments) = assess( ).

    " ASSERT
    DATA(amdp_class) = assessments[ object_type = 'CLAS' object_name = 'ZCL_ORDER_AMDP' ].
    cl_abap_unit_assert=>assert_equals( act = amdp_class-usage_state
                                        exp = zif_ccr_assessor=>usage_state-derived
                                        msg = `The table function is in use, so is the class of its method` ).
    cl_abap_unit_assert=>assert_equals( act = amdp_class-related_object
                                        exp = 'ZTF_ORDER'
                                        msg = `The row names the table function` ).
  ENDMETHOD.


  METHOD when_unknown_name_no_consumer.
    " ARRANGE ZI_ORDER reads a table and itself in a comment; nothing names ZR_ORDER or ZTF_ORDER
    given_called_projection( `define view entity ZI_Order as select from zorder { key id } // from ZI_Order` ).

    " ACT
    DATA(assessments) = assess( ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = assessments[ object_name = 'ZR_ORDER' ]-related_by
                                        exp = zif_ccr_assessor=>relation-no_consumer
                                        msg = `No service, no view, no code names the view` ).
    cl_abap_unit_assert=>assert_equals( act = assessments[ object_name = 'ZCL_ORDER_AMDP' ]-related_by
                                        exp = zif_ccr_assessor=>relation-amdp
                                        msg = `The AMDP class of a table function that nothing reads: as before` ).
  ENDMETHOD.


  METHOD when_view_names_itself_no_row.
    " ARRANGE a view that points to itself, and nothing else names it
    given_called_projection( `define view entity ZI_Order as select from zorder { key id }` ).
    atc_reader->given_ddl_sources[ name = 'ZR_ORDER' ]-source =
      `define view entity ZR_Order as select from zorder ` &&
      `association [0..1] to ZR_Order as _Previous on 1 = 1 { key id }`.

    " ACT
    DATA(assessments) = assess( ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = assessments[ object_name = 'ZR_ORDER' ]-related_by
                                        exp = zif_ccr_assessor=>relation-no_consumer
                                        msg = `A view is no consumer of itself` ).
  ENDMETHOD.


  METHOD when_never_ran_then_counted.
    " ARRANGE
    given_finding_in_idle_method( ).

    " ACT
    DATA(assessments) = assess( ).

    " ASSERT
    DATA(ran) = assessments[ object_type = 'CLAS' object_name = 'ZCL_RAN' ].
    cl_abap_unit_assert=>assert_equals( act = ran-findings_never_ran
                                        exp = 1
                                        msg = `The finding lies in a method that never ran` ).
    cl_abap_unit_assert=>assert_equals( act = ran-next_step
                                        exp = zif_ccr_assessor=>next_step-delete_procedure
                                        msg = `All findings in procedures that never ran: delete the procedure` ).
    cl_abap_unit_assert=>assert_equals( act = ran-usage_state
                                        exp = zif_ccr_assessor=>usage_state-used
                                        msg = `The class itself stays in use` ).
  ENDMETHOD.


  METHOD when_procedure_ran_then_none.
    " ARRANGE the method of the finding ran
    given_finding_in_idle_method( ).
    usage_reader->given_procedure_usages = VALUE #(
      ( object_name = 'ZCL_RAN'
        usage       = VALUE #( class_name = 'ZCL_RAN' name = 'OLD_WAY' executions = 5 last_used = '20261021' ) ) ).

    " ACT
    DATA(assessments) = assess( ).

    " ASSERT
    DATA(ran) = assessments[ object_type = 'CLAS' object_name = 'ZCL_RAN' ].
    cl_abap_unit_assert=>assert_equals( act = ran-findings_never_ran
                                        exp = 0
                                        msg = `The method of the finding ran` ).
    cl_abap_unit_assert=>assert_equals( act = ran-next_step
                                        exp = zif_ccr_assessor=>next_step-remediate
                                        msg = `In use, no successor: remediate` ).
  ENDMETHOD.


  METHOD when_other_check_then_no_place.
    " ARRANGE a finding of another check in the method that never ran
    given_finding_in_idle_method( ).
    INSERT VALUE #( object_type = 'CLAS' object_name = 'ZCL_RAN' check_name = 'CL_CI_TEST_SELECT' code = '0001'
                    kind = 'W' include = method_include line = 2 ) INTO TABLE atc_reader->given_places.

    " ACT
    DATA(assessments) = assess( ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = assessments[ object_name = 'ZCL_RAN' ]-findings_never_ran
                                        exp = 1
                                        msg = `Only findings that stand for a level are counted` ).
  ENDMETHOD.


  METHOD when_same_include_one_read.
    " ARRANGE
    given_finding_in_idle_method( ).
    assess( ).
    DATA(reads_of_assessment) = atc_reader->source_reads.

    " ACT the findings popup asks for the same include
    DATA(places) = cut->procedures_of( object_type = 'CLAS'
                                       object_name = 'ZCL_RAN'
                                       places      = VALUE #( ( include = method_include line = 2 )
                                                              ( include = method_include line = 3 ) ) ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = reads_of_assessment
                                        exp = 1
                                        msg = `The assessment read the source` ).
    cl_abap_unit_assert=>assert_equals( act = atc_reader->source_reads
                                        exp = 1
                                        msg = `The source of an include is read once` ).
    cl_abap_unit_assert=>assert_equals(
      act = places[ 1 ]
      exp = VALUE zif_ccr_assessment=>place( include         = method_include
                                             line            = 2
                                             procedure_class = 'ZCL_RAN'
                                             procedure_name  = 'OLD_WAY'
                                             ran             = zif_ccr_procedures=>ran_state-no )
      msg = `Procedure of the place, and that it never ran` ).
  ENDMETHOD.


  METHOD when_other_class_its_usage.
    " ARRANGE a finding of ZCL_RAN lies in a method include of another class (probe 1.6)
    given_two_classes( ).
    assess( ).
    atc_reader->given_sources = VALUE #( ( include = 'ZCL_BASE======================CM003'
                                           lines   = VALUE #( ( `  METHOD read.` )
                                                              ( `    SELECT SINGLE * FROM t001 INTO @DATA(row).` )
                                                              ( `  ENDMETHOD.` ) ) ) ).
    usage_reader->given_procedure_usages = VALUE #(
      ( object_name = 'ZCL_BASE'
        usage       = VALUE #( class_name = 'ZCL_BASE' name = 'READ' executions = 44 last_used = '20261120' ) ) ).

    " ACT
    DATA(places) = cut->procedures_of(
      object_type = 'CLAS'
      object_name = 'ZCL_RAN'
      places      = VALUE #( ( include = 'ZCL_BASE======================CM003' line = 2 )
                             ( line = 7 ) ) ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = places[ 1 ]-ran
                                        exp = zif_ccr_procedures=>ran_state-yes
                                        msg = `The usage of the class of the procedure is read` ).
    cl_abap_unit_assert=>assert_equals( act = places[ 1 ]-executions
                                        exp = 44
                                        msg = `Executions of the method` ).
    cl_abap_unit_assert=>assert_equals( act = places[ 2 ]-ran
                                        exp = zif_ccr_procedures=>ran_state-unknown
                                        msg = `A place without include has no procedure` ).
  ENDMETHOD.


  METHOD when_previous_run_then_changes.
    " ARRANGE the previous run had an error and a warning for ZCL_RAN, and the same for ZCL_IDLE
    given_two_classes( ).
    assess( ).
    DATA(previous_findings) = VALUE zif_ccr_level_rules=>findings(
      ( object_type = 'CLAS' object_name = 'ZCL_RAN' check_name = api_usage code = 'INTRNL' kind = 'W' )
      ( object_type = 'CLAS' object_name = 'ZCL_RAN' check_name = api_usage code = 'NOAPI' kind = 'E' )
      ( object_type = 'CLAS' object_name = 'ZCL_IDLE' check_name = api_usage code = 'NOAPI' kind = 'E' ) ).

    " ACT
    DATA(changes) = cut->changes_since( previous_findings ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals(
      act = changes
      exp = VALUE zif_ccr_comparison=>object_changes(
              ( object_type = 'CLAS' object_name = 'ZCL_IDLE' previous_level = 'D'
                change = zif_ccr_comparison=>change-same )
              ( object_type = 'CLAS' object_name = 'ZCL_RAN' previous_level = 'D' findings_fixed = 1
                change = zif_ccr_comparison=>change-better ) )
      msg = `One row per object: level before, fixed findings, better or the same` ).
  ENDMETHOD.


  METHOD when_previous_clean_then_empty.
    " ARRANGE the previous run checked other packages
    given_two_classes( ).
    assess( ).
    DATA(previous_findings) = VALUE zif_ccr_level_rules=>findings(
      ( object_type = 'CLAS' object_name = 'ZCL_ELSEWHERE' check_name = api_usage code = 'NOAPI' kind = 'E' )
      ( object_type = 'CLAS' object_name = 'ZCL_RAN' check_name = 'CL_CI_TEST_SELECT' code = '0001' kind = 'W' ) ).

    " ACT
    DATA(changes) = cut->changes_since( previous_findings ).

    " ASSERT
    cl_abap_unit_assert=>assert_initial(
      act = changes
      msg = `No clean core finding for the objects: no comparison, every object would look worse` ).
  ENDMETHOD.


  METHOD when_uses_then_levels_only.
    " ARRANGE ZCL_RAN reads table BSEG and has a finding of another check; ZCL_CLEAN has none
    given_two_classes( ).
    INSERT VALUE #( object_type = 'CLAS' object_name = 'ZCL_CLEAN' ) INTO TABLE atc_reader->given_objects.
    atc_reader->given_details = VALUE #(
      ( object_name = 'ZCL_RAN'
        detail      = VALUE #( check_name = api_usage code = 'INTRNL' kind = 'W'
                               ref_object_type = `TABL` ref_object_name = `BSEG` successor = `I_JOURNALENTRY` ) )
      ( object_name = 'ZCL_RAN'
        detail      = VALUE #( check_name = 'CL_CI_TEST_SELECT' code = '0001' kind = 'W' ) )
      ( object_name = 'ZCL_RAN'
        detail      = VALUE #( check_name = api_usage code = 'ATTRIBUTE' kind = 'N' ) ) ).
    assess( ).

    " ACT
    DATA(uses) = cut->sap_object_uses( ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals(
      act = uses
      exp = VALUE zif_ccr_impact=>sap_object_uses(
              ( object_type = 'CLAS' object_name = 'ZCL_RAN' level = 'C'
                ref_object_type = `TABL` ref_object_name = `BSEG` successor = `I_JOURNALENTRY` ) )
      msg = `Only findings that stand for a level, with the SAP object and its successor` ).
    cl_abap_unit_assert=>assert_equals( act = atc_reader->detail_requests
                                        exp = VALUE string_table( ( `ZCL_IDLE` ) ( `ZCL_RAN` ) )
                                        msg = `Details are read for objects with findings only` ).
  ENDMETHOD.


  METHOD when_summary_then_per_level.
    " ARRANGE
    given_two_classes( ).
    assess( ).

    " ACT
    DATA(summary) = cut->summary( ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = lines( summary )
                                        exp = 4
                                        msg = `One line per level A to D` ).
    cl_abap_unit_assert=>assert_equals(
      act = summary[ level = 'C' ]
      exp = VALUE zif_ccr_assessor=>summary_line( level = 'C' used = 1 total = 1 debt_score = 3 )
      msg = `ZCL_RAN at level C, in use, debt 3` ).
    cl_abap_unit_assert=>assert_equals(
      act = summary[ level = 'D' ]
      exp = VALUE zif_ccr_assessor=>summary_line( level = 'D' not_used = 1 total = 1 debt_score = 10 )
      msg = `ZCL_IDLE at level D, not used, debt 10` ).
  ENDMETHOD.


  METHOD when_export_then_context.
    " ARRANGE
    given_two_classes( ).
    assess( ).

    " ACT
    DATA(report) = cut->export_data(
      run        = VALUE #( result_id = '0000000000000000000000000000A001' title = 'Weekly check, week 48'
                            checked_system = 'DEV' )
      data_sets  = VALUE #( ( description = 'Local data' system_id = 'DEV' date_from = '20250101'
                              date_to = '20261205' days_available = 700 ) )
      created_on = '20261206' ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals(
      act = report-context
      exp = VALUE zif_ccr_export=>report_context( tool_version      = zif_ccr_assessment=>tool_version
                                                  run_title         = `Weekly check, week 48`
                                                  run_id            = `0000000000000000000000000000A001`
                                                  checked_system    = `DEV`
                                                  usage_description = `Local data`
                                                  usage_system      = `DEV`
                                                  usage_from        = '20250101'
                                                  usage_to          = '20261205'
                                                  usage_days        = 700
                                                  created_on        = '20261206' )
      msg = `What the result rests on: run, usage data, version and date` ).
  ENDMETHOD.


  METHOD when_export_then_result.
    " ARRANGE
    given_two_classes( ).
    DATA(assessments) = assess( ).

    " ACT
    DATA(report) = cut->export_data( run        = VALUE #( )
                                     data_sets  = VALUE #( )
                                     created_on = '20261206' ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = report-assessments
                                        exp = assessments
                                        msg = `Every object of the assessment` ).
    cl_abap_unit_assert=>assert_equals( act = report-summary
                                        exp = cut->summary( )
                                        msg = `The summary of the assessment` ).
    cl_abap_unit_assert=>assert_equals( act = report-share
                                        exp = 0
                                        msg = `Clean core share: no object at level A or B` ).
    cl_abap_unit_assert=>assert_equals( act = report-unused_share
                                        exp = 50
                                        msg = `Unused share: one of the two classes did not run` ).
    cl_abap_unit_assert=>assert_equals( act = report-debt_weights
                                        exp = VALUE zif_ccr_level_rules=>debt_weights( b = 1 c = 3 d = 10 )
                                        msg = `Without weights in the scope the default weights apply` ).
  ENDMETHOD.


  METHOD when_weights_then_other_debt.
    " ARRANGE a level C finding counts 5, a level D finding 20; ZCL_RAN has a second finding
    " at level C, with a successor
    given_two_classes( ).
    INSERT VALUE #( object_type = 'CLAS' object_name = 'ZCL_RAN' check_name = api_usage code = 'INTRNL_SUC'
                    kind = 'W' ) INTO TABLE atc_reader->given_findings.
    debt_weights = VALUE #( b = 2 c = 5 d = 20 ).

    " ACT
    DATA(assessments) = assess( ).
    DATA(report) = cut->export_data( run        = VALUE #( )
                                     data_sets  = VALUE #( )
                                     created_on = '20261206' ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = assessments[ object_name = 'ZCL_RAN' ]-debt_score
                                        exp = 10
                                        msg = `Two findings at level C with the weight of the scope` ).
    cl_abap_unit_assert=>assert_equals( act = assessments[ object_name = 'ZCL_RAN' ]-potential_score
                                        exp = 5
                                        msg = `The potential of the finding with a successor, same weight` ).
    cl_abap_unit_assert=>assert_equals( act = assessments[ object_name = 'ZCL_IDLE' ]-debt_score
                                        exp = 20
                                        msg = `One finding at level D with the weight of the scope` ).
    cl_abap_unit_assert=>assert_equals( act = report-debt_weights
                                        exp = debt_weights
                                        msg = `The export names the weights behind its scores` ).
  ENDMETHOD.


  METHOD when_again_then_new_result.
    " ARRANGE a first assessment, then packages without objects
    given_two_classes( ).
    assess( ).
    CLEAR atc_reader->given_objects.

    " ACT
    assess( ).

    " ASSERT
    DATA(report) = cut->export_data( run        = VALUE #( )
                                     data_sets  = VALUE #( )
                                     created_on = '20261206' ).
    cl_abap_unit_assert=>assert_initial( act = report-assessments
                                         msg = `Nothing is left of the assessment before` ).
  ENDMETHOD.


  METHOD when_unreadable_then_failure.
    " ARRANGE a first assessment, then the system cannot read the findings of the run
    given_two_classes( ).
    assess( ).
    atc_reader->given_failure = `The result was deleted`.

    " ACT
    TRY.
        cut->assess( VALUE #( result_id = '0000000000000000000000000000A001'
                              packages  = VALUE #( ( sign = 'I' option = 'CP' low = 'ZSALES*' ) )
                              usage_ids = usage_ids ) ).
        cl_abap_unit_assert=>fail( `Findings that cannot be read must raise zcx_ccr_read_failure` ).
      CATCH zcx_ccr_read_failure INTO DATA(failure).
        " ASSERT
        cl_abap_unit_assert=>assert_equals( act = failure->reason
                                            exp = `The result was deleted`
                                            msg = `The caller gets what the system said` ).
    ENDTRY.
    DATA(report) = cut->export_data( run        = VALUE #( )
                                     data_sets  = VALUE #( )
                                     created_on = '20261206' ).
    cl_abap_unit_assert=>assert_initial( act = report-assessments
                                         msg = `Nothing is assessed, and nothing is left of the assessment before` ).
  ENDMETHOD.


  METHOD when_two_sets_then_added_up.
    " ARRANGE ZCL_RAN ran in the local data and in the data of production
    given_two_classes( ).
    INSERT production_data INTO TABLE usage_ids.
    usage_reader->second_id = production_data.
    usage_reader->second_usages = VALUE #(
      ( object_type = 'CLAS' object_name = 'ZCL_RAN' executions = 1000 last_used = '20261203' ) ).

    " ACT
    DATA(assessments) = assess( ).

    " ASSERT
    DATA(ran) = assessments[ object_type = 'CLAS' object_name = 'ZCL_RAN' ].
    cl_abap_unit_assert=>assert_equals( act = ran-executions
                                        exp = 1401
                                        msg = `Executions of both data sets` ).
    cl_abap_unit_assert=>assert_equals( act = ran-last_used
                                        exp = '20261203'
                                        msg = `The newest last use` ).
  ENDMETHOD.


  METHOD when_ran_elsewhere_then_used.
    " ARRANGE ZCL_IDLE did not run locally, but in production
    given_two_classes( ).
    INSERT production_data INTO TABLE usage_ids.
    usage_reader->second_id = production_data.
    usage_reader->second_usages = VALUE #(
      ( object_type = 'CLAS' object_name = 'ZCL_IDLE' executions = 2 last_used = '20260115' ) ).

    " ACT
    DATA(assessments) = assess( ).

    " ASSERT
    DATA(idle) = assessments[ object_type = 'CLAS' object_name = 'ZCL_IDLE' ].
    cl_abap_unit_assert=>assert_equals( act = idle-usage_state
                                        exp = zif_ccr_assessor=>usage_state-used
                                        msg = `An object ran when it ran in one of the data sets` ).
    cl_abap_unit_assert=>assert_equals( act = idle-proposal
                                        exp = zif_ccr_assessor=>proposal-remediate_first
                                        msg = `In use at level D: no Retire` ).
  ENDMETHOD.


  METHOD when_two_sets_then_all_calls.
    " ARRANGE a called service, two data sets
    given_called_projection( `define view entity ZI_Order as select from zorder { key id }` ).
    INSERT production_data INTO TABLE usage_ids.

    " ACT
    DATA(assessments) = assess( ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = usage_reader->call_reads
                                        exp = 2
                                        msg = `The calls of each data set are read` ).
    cl_abap_unit_assert=>assert_equals( act = assessments[ object_name = 'ZC_ORDER' ]-usage_state
                                        exp = zif_ccr_assessor=>usage_state-derived
                                        msg = `The same call in both data sets does no harm` ).
  ENDMETHOD.


  METHOD when_procedure_ran_elsewhere.
    " ARRANGE the method of the finding never ran locally, but in production
    given_finding_in_idle_method( ).
    INSERT production_data INTO TABLE usage_ids.
    usage_reader->second_id = production_data.
    usage_reader->second_procedure_usages = VALUE #(
      ( object_name = 'ZCL_RAN'
        usage       = VALUE #( class_name = 'ZCL_RAN' name = 'OLD_WAY' executions = 5 last_used = '20261203' ) )
      ( object_name = 'ZCL_RAN'
        usage       = VALUE #( class_name = 'ZCL_RAN' name = 'NEW_WAY' executions = 9 last_used = '20261203' ) ) ).

    " ACT
    DATA(assessments) = assess( ).
    DATA(places) = cut->procedures_of( object_type = 'CLAS'
                                       object_name = 'ZCL_RAN'
                                       places      = VALUE #( ( include = method_include line = 2 ) ) ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = assessments[ object_name = 'ZCL_RAN' ]-findings_never_ran
                                        exp = 0
                                        msg = `A procedure ran when it ran in one of the data sets` ).
    cl_abap_unit_assert=>assert_equals( act = places[ 1 ]-executions
                                        exp = 5
                                        msg = `Executions of the procedure` ).
  ENDMETHOD.


  METHOD when_two_sets_then_both_named.
    " ARRANGE
    given_two_classes( ).
    assess( ).

    " ACT
    DATA(report) = cut->export_data(
      run        = VALUE #( )
      data_sets  = VALUE #( ( description = 'Local data' system_id = 'DEV' date_from = '20250101'
                              date_to = '20261205' days_available = 700 )
                            ( description = 'Snapshot PRD' system_id = 'PRD' date_from = '20251201'
                              date_to = '20261206' days_available = 370 )
                            ( description = 'Older snapshot' system_id = 'PRD' date_from = '20190101'
                              date_to = '20191231' days_available = 365 ) )
      created_on = '20261206' ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = report-context-usage_description
                                        exp = `Local data + Snapshot PRD + Older snapshot`
                                        msg = `Every data set by its description` ).
    cl_abap_unit_assert=>assert_equals( act = report-context-usage_system
                                        exp = `DEV + PRD`
                                        msg = `Each system once` ).
    cl_abap_unit_assert=>assert_equals( act = report-context-usage_from
                                        exp = '20190101'
                                        msg = `From the earliest day` ).
    cl_abap_unit_assert=>assert_equals( act = report-context-usage_to
                                        exp = '20261206'
                                        msg = `To the latest day` ).
    cl_abap_unit_assert=>assert_equals( act = report-context-usage_days
                                        exp = 700
                                        msg = `Days of the longest data set: periods can overlap` ).
  ENDMETHOD.


  METHOD when_packages_then_in_export.
    " ARRANGE both classes lie in ZSALES
    given_two_classes( ).
    assess( ).

    " ACT
    DATA(packages) = cut->packages_summary( ).
    DATA(report) = cut->export_data( run        = VALUE #( )
                                     data_sets  = VALUE #( )
                                     created_on = '20261206' ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals(
      act = packages
      exp = VALUE zif_ccr_assessor=>package_summaries( ( package = 'ZSALES' objects = 2 debt_score = 13
                                                         used = 1 not_used = 1 ) )
      msg = `The objects of the assessment by their package` ).
    cl_abap_unit_assert=>assert_equals( act = report-packages
                                        exp = packages
                                        msg = `The export carries the packages` ).
  ENDMETHOD.


  METHOD when_depth_two_then_rolled_up.
    " ARRANGE
    given_three_package_levels( ).
    package_depth = 2.
    assess( ).

    " ACT
    DATA(packages) = cut->packages_summary( ).
    DATA(report) = cut->export_data( run        = VALUE #( )
                                     data_sets  = VALUE #( )
                                     created_on = '20261206' ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals(
      act = packages
      exp = VALUE zif_ccr_assessor=>package_summaries(
              ( package = 'ZSALES' objects = 1 debt_score = 3 not_used = 1 )
              ( package = 'ZSALES_ORDERS' objects = 2 debt_score = 6 not_used = 2 ) )
      msg = `The package at depth 3 counts in the package above it at depth 2` ).
    cl_abap_unit_assert=>assert_equals( act = report-package_depth
                                        exp = 2
                                        msg = `The export names the depth of its packages` ).
    cl_abap_unit_assert=>assert_equals( act = report-packages
                                        exp = packages
                                        msg = `and carries the packages rolled up` ).
    DATA(objects) = cut->assessed_objects( ).
    cl_abap_unit_assert=>assert_equals( act = objects[ object_name = 'ZCL_LOW' ]-package
                                        exp = 'ZSALES_ORDERS_API'
                                        msg = `An object keeps its own package` ).
  ENDMETHOD.


  METHOD when_depth_one_then_one_row.
    " ARRANGE
    given_three_package_levels( ).
    package_depth = 1.
    assess( ).

    " ACT
    DATA(packages) = cut->packages_summary( ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals(
      act = packages
      exp = VALUE zif_ccr_assessor=>package_summaries(
              ( package = 'ZSALES' objects = 3 debt_score = 9 not_used = 3 ) )
      msg = `Everything counts in the package that lies in no other` ).
  ENDMETHOD.


  METHOD when_no_depth_then_no_tree.
    " ARRANGE
    given_three_package_levels( ).
    assess( ).

    " ACT
    DATA(packages) = cut->packages_summary( ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = lines( packages )
                                        exp = 3
                                        msg = `Without a depth every package stands for itself` ).
    cl_abap_unit_assert=>assert_initial( act = atc_reader->tree_reads
                                         msg = `and the package tree is not read` ).
  ENDMETHOD.


  METHOD when_deep_depth_then_unchanged.
    " ARRANGE a depth below the deepest package
    given_three_package_levels( ).
    package_depth = 5.
    assess( ).

    " ACT
    DATA(packages) = cut->packages_summary( ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = lines( packages )
                                        exp = 3
                                        msg = `No package lies deeper than the depth: nothing is rolled up` ).
  ENDMETHOD.


  METHOD when_tree_loops_then_ends.
    " ARRANGE the top package is entered as lying in the lowest one
    given_three_package_levels( ).
    INSERT VALUE #( package = 'ZSALES' parent = 'ZSALES_ORDERS_API' ) INTO TABLE atc_reader->given_package_tree.
    package_depth = 1.
    assess( ).

    " ACT
    DATA(packages) = cut->packages_summary( ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = REDUCE i( INIT sum = 0
                                                        FOR listed IN packages
                                                        NEXT sum = sum + listed-objects )
                                        exp = 3
                                        msg = `A loop in the package tree ends the walk; every object is counted` ).
  ENDMETHOD.


  METHOD when_export_then_details.
    " ARRANGE the finding of ZCL_RAN lies in a method that never ran
    given_finding_in_idle_method( ).
    atc_reader->given_objects[ object_name = 'ZCL_RAN' ]-author = 'DEV_ANNA'.
    assess( ).

    " ACT
    DATA(report) = cut->export_data( run        = VALUE #( )
                                     data_sets  = VALUE #( )
                                     created_on = '20261206' ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals(
      act = report-details[ object_name = 'ZCL_RAN' ]
      exp = VALUE zif_ccr_export=>object_detail( object_type     = 'CLAS'
                                                 object_name     = 'ZCL_RAN'
                                                 package         = 'ZSALES'
                                                 author          = 'DEV_ANNA'
                                                 idle_procedures = VALUE #( ( `ZCL_RAN=>OLD_WAY` ) ) )
      msg = `Package, author and the procedure that never ran; no findings unless asked for` ).
    cl_abap_unit_assert=>assert_initial( act = atc_reader->detail_requests
                                         msg = `The findings are not read` ).
  ENDMETHOD.


  METHOD when_findings_asked_then_read.
    " ARRANGE ZCL_RAN has a clean core finding and one of another check
    given_two_classes( ).
    atc_reader->given_details = VALUE #(
      ( object_name = 'ZCL_RAN'
        detail      = VALUE #( check_name = api_usage code = 'INTRNL' kind = 'W' sub_object = `ZCL_RAN====CM001`
                               line = 7 message = `Usage of table BSEG` ref_object_type = `TABL`
                               ref_object_name = `BSEG` successor = `I_JOURNALENTRY` ) )
      ( object_name = 'ZCL_RAN'
        detail      = VALUE #( check_name = 'CL_CI_TEST_SELECT' code = '0001' kind = 'W' ) ) ).
    assess( ).

    " ACT
    DATA(report) = cut->export_data( run           = VALUE #( )
                                     data_sets     = VALUE #( )
                                     created_on    = '20261206'
                                     with_findings = abap_true ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals(
      act = report-details[ object_name = 'ZCL_RAN' ]-findings
      exp = VALUE zif_ccr_export=>findings( ( check_name = api_usage code = 'INTRNL' level = 'C'
                                              include = `ZCL_RAN====CM001` line = 7
                                              message = `Usage of table BSEG` sap_object_type = `TABL`
                                              sap_object_name = `BSEG` successor = `I_JOURNALENTRY` ) )
      msg = `The findings that stand for a level, with where they are and what they use` ).
  ENDMETHOD.


  METHOD weekly_runs.
    result = VALUE #(
      ( result_id = week_46 title = 'Week 46' run_series = 'WEEKLY' scheduled_on = '20261115060000'
        checked_system = 'DEV' )
      ( result_id = week_44 title = 'Week 44' run_series = 'WEEKLY' scheduled_on = '20261101060000'
        checked_system = 'DEV' )
      ( result_id = week_45 title = 'Week 45' run_series = 'WEEKLY' scheduled_on = '20261108060000'
        checked_system = 'DEV' )
      ( title = 'Other system' run_series = 'WEEKLY' scheduled_on = '20261109060000' checked_system = 'QAS' )
      ( title = 'Other series' run_series = 'NIGHTLY' scheduled_on = '20261110060000' checked_system = 'DEV' )
      ( title = 'By hand' scheduled_on = '20261112060000' checked_system = 'DEV' ) ).
  ENDMETHOD.


  METHOD when_series_then_run_before.
    " ACT the run of 15 November
    DATA(runs) = weekly_runs( ).
    DATA(earlier) = cut->earlier_run( run  = runs[ title = 'Week 46' ]
                                      runs = runs ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = earlier-title
                                        exp = 'Week 45'
                                        msg = `The newest earlier run of the same series and system` ).
  ENDMETHOD.


  METHOD when_no_series_then_no_run.
    DATA(runs) = weekly_runs( ).

    cl_abap_unit_assert=>assert_initial( act = cut->earlier_run( run  = runs[ title = 'By hand' ]
                                                                 runs = runs )
                                         msg = `A run without run series has no run to compare with` ).
  ENDMETHOD.


  METHOD when_first_of_series_no_run.
    DATA(runs) = weekly_runs( ).

    cl_abap_unit_assert=>assert_initial( act = cut->earlier_run( run  = runs[ title = 'Week 44' ]
                                                                 runs = runs )
                                         msg = `The first run of a series has none before it` ).
  ENDMETHOD.


  METHOD when_successors_then_names.
    " ARRANGE ATC labels the successors and names one twice; the findings come in no order
    given_two_classes( ).
    atc_reader->given_details = VALUE #(
      ( object_name = 'ZCL_RAN'
        detail      = VALUE #( check_name = api_usage code = 'INTRNL' kind = 'W' sub_object = `ZCL_RAN====CM002`
                               line = 4 successor = `Successors: CL_NEW_UTILS, CL_NEW_UTILS` ) )
      ( object_name = 'ZCL_RAN'
        detail      = VALUE #( check_name = api_usage code = 'INTRNL' kind = 'W' sub_object = `ZCL_RAN====CM001`
                               line = 30 successor = `Successors: CL_LOG, CL_MESSAGE_SETTER` ) )
      ( object_name = 'ZCL_RAN'
        detail      = VALUE #( check_name = api_usage code = 'INTRNL' kind = 'W' sub_object = `ZCL_RAN====CM001`
                               line = 9 successor = `I_LANGUAGE` ) ) ).
    assess( ).

    " ACT
    DATA(report) = cut->export_data( run           = VALUE #( )
                                     data_sets     = VALUE #( )
                                     created_on    = '20261206'
                                     with_findings = abap_true ).

    " ASSERT
    DATA(findings) = report-details[ object_name = 'ZCL_RAN' ]-findings.
    cl_abap_unit_assert=>assert_equals( act = findings[ 1 ]-successor
                                        exp = `I_LANGUAGE`
                                        msg = `In the order of include and line; a plain name stays` ).
    cl_abap_unit_assert=>assert_equals( act = findings[ 2 ]-successor
                                        exp = `CL_LOG, CL_MESSAGE_SETTER`
                                        msg = `Without the label of ATC` ).
    cl_abap_unit_assert=>assert_equals( act = findings[ 3 ]-successor
                                        exp = `CL_NEW_UTILS`
                                        msg = `Each successor once` ).
  ENDMETHOD.


  METHOD given_three_weeks.
    given_two_classes( ).
    assess( ).
    result = NEW #( ).
    result->given_runs = VALUE #(
      ( result_id = week_44
        findings  = VALUE #(
          ( object_type = 'CLAS' object_name = 'ZCL_RAN' check_name = api_usage code = 'INTRNL' kind = 'W' )
          ( object_type = 'CLAS' object_name = 'ZCL_RAN' check_name = api_usage code = 'INTRNL' kind = 'W' )
          ( object_type = 'CLAS' object_name = 'ZCL_IDLE' check_name = api_usage code = 'NOAPI' kind = 'E' ) ) )
      ( result_id = week_45
        findings  = VALUE #(
          ( object_type = 'CLAS' object_name = 'ZCL_IDLE' check_name = api_usage code = 'NOAPI' kind = 'E' ) ) ) ).
  ENDMETHOD.


  METHOD when_series_then_trend.
    " ARRANGE
    DATA(history) = given_three_weeks( ).
    DATA(runs) = weekly_runs( ).

    " ACT
    DATA(trend) = cut->trend( run     = runs[ title = 'Week 46' ]
                              runs    = runs
                              history = history ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals(
      act = trend
      exp = VALUE zif_ccr_export=>trend_points(
              ( run_date = '20261101' run_title = `Week 44` share = 0 debt_score = 16 )
              ( run_date = '20261108' run_title = `Week 45` share = 50 debt_score = 10 )
              ( run_date = '20261115' run_title = `Week 46` share = 0 debt_score = 13 ) )
      msg = `One point per run of the series and system, oldest first, the assessed run last` ).
    cl_abap_unit_assert=>assert_equals( act = lines( history->asked_runs )
                                        exp = 2
                                        msg = `Only the earlier runs of the series are read` ).
  ENDMETHOD.


  METHOD when_week_unreadable_left_out.
    " ARRANGE the findings of week 45 cannot be read any more
    DATA(history) = given_three_weeks( ).
    DATA(runs) = weekly_runs( ).
    history->unreadable_runs = VALUE #( ( week_45 ) ).

    " ACT
    DATA(trend) = cut->trend( run     = runs[ title = 'Week 46' ]
                              runs    = runs
                              history = history ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals(
      act = trend
      exp = VALUE zif_ccr_export=>trend_points(
              ( run_date = '20261101' run_title = `Week 44` share = 0 debt_score = 16 )
              ( run_date = '20261115' run_title = `Week 46` share = 0 debt_score = 13 ) )
      msg = `The trend is shown without the run that cannot be read` ).
  ENDMETHOD.


  METHOD when_no_series_then_no_trend.
    " ARRANGE
    DATA(history) = given_three_weeks( ).
    DATA(runs) = weekly_runs( ).

    " ACT the run started by hand
    DATA(trend) = cut->trend( run     = runs[ title = 'By hand' ]
                              runs    = runs
                              history = history ).

    " ASSERT
    cl_abap_unit_assert=>assert_initial( act = trend
                                         msg = `A run without a run series has no trend` ).
    cl_abap_unit_assert=>assert_initial( act = history->asked_runs
                                         msg = `and no other run is read` ).
  ENDMETHOD.


  METHOD when_first_run_then_no_trend.
    " ARRANGE
    DATA(history) = given_three_weeks( ).
    DATA(runs) = weekly_runs( ).

    " ACT the first run of the series
    DATA(trend) = cut->trend( run     = runs[ title = 'Week 44' ]
                              runs    = runs
                              history = history ).

    " ASSERT
    cl_abap_unit_assert=>assert_initial( act = trend
                                         msg = `One run alone is no trend` ).
  ENDMETHOD.


  METHOD when_other_packages_no_point.
    " ARRANGE the run of week 45 has findings of other objects only
    DATA(history) = given_three_weeks( ).
    history->given_runs[ result_id = week_45 ]-findings = VALUE #(
      ( object_type = 'CLAS' object_name = 'ZCL_ELSEWHERE' check_name = api_usage code = 'NOAPI' kind = 'E' ) ).
    DATA(runs) = weekly_runs( ).

    " ACT
    DATA(trend) = cut->trend( run     = runs[ title = 'Week 46' ]
                              runs    = runs
                              history = history ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals(
      act = VALUE string_table( FOR point IN trend
                                ( point-run_title ) )
      exp = VALUE string_table( ( `Week 44` ) ( `Week 46` ) )
      msg = `A run without a clean core finding for the objects checked other packages: no point` ).
  ENDMETHOD.


  METHOD when_many_runs_then_newest.
    " ARRANGE 15 runs of the series before the assessed one, each with the same finding
    DATA(history) = given_three_weeks( ).
    history->given_other_runs = VALUE #(
      ( object_type = 'CLAS' object_name = 'ZCL_IDLE' check_name = api_usage code = 'NOAPI' kind = 'E' ) ).
    DATA(runs) = VALUE zif_ccr_atc_reader=>run_list(
      FOR day = 1 UNTIL day > 15
      ( title = |Day { day }| run_series = 'DAILY' scheduled_on = 20261001060000 + day * 1000000
        checked_system = 'DEV' ) ).
    DATA(assessed) = VALUE zif_ccr_atc_reader=>run( title = 'Today' run_series = 'DAILY'
                                                    scheduled_on = '20261020060000' checked_system = 'DEV' ).

    " ACT
    DATA(trend) = cut->trend( run     = assessed
                              runs    = runs
                              history = history ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = lines( trend )
                                        exp = zif_ccr_assessment=>trend_runs
                                        msg = `The trend covers the assessed run and the newest runs before it` ).
    cl_abap_unit_assert=>assert_equals( act = trend[ 1 ]-run_title
                                        exp = `Day 5`
                                        msg = `The eleven newest earlier runs: day 5 to day 15` ).
    cl_abap_unit_assert=>assert_equals( act = lines( history->asked_runs )
                                        exp = zif_ccr_assessment=>trend_runs - 1
                                        msg = `Older runs are not read` ).
  ENDMETHOD.


  METHOD when_weights_then_trend_too.
    " ARRANGE a level C finding counts 5, a level D finding 20
    debt_weights = VALUE #( b = 2 c = 5 d = 20 ).
    DATA(history) = given_three_weeks( ).
    DATA(runs) = weekly_runs( ).

    " ACT
    DATA(trend) = cut->trend( run     = runs[ title = 'Week 46' ]
                              runs    = runs
                              history = history ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = trend[ 1 ]-debt_score
                                        exp = 30
                                        msg = `Week 44 with the weights of the assessment: 2 x 5 + 20` ).
  ENDMETHOD.


  METHOD when_trend_then_in_export.
    " ARRANGE
    given_two_classes( ).
    assess( ).
    DATA(trend) = VALUE zif_ccr_export=>trend_points(
      ( run_date = '20261101' run_title = `Week 44` share = 0 debt_score = 16 )
      ( run_date = '20261115' run_title = `Week 46` share = 0 debt_score = 13 ) ).

    " ACT
    DATA(report) = cut->export_data( run        = VALUE #( )
                                     data_sets  = VALUE #( )
                                     created_on = '20261206'
                                     trend      = trend ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = report-trend
                                        exp = trend
                                        msg = `The export carries the trend it is given` ).
  ENDMETHOD.


  METHOD given_two_entry_points.
    given_two_classes( ).
    usage_reader->given_entry_points = VALUE #(
      ( object_type = 'CLAS' object_name = 'ZCL_RAN' root_type = 'T' root_name = 'ZSALES' executions = 30
        last_used = '20261001' )
      ( object_type = 'CLAS' object_name = 'ZCL_RAN' root_type = 'S' root_name = 'ZSALES_LIST' executions = 400
        last_used = '20261021' ) ).
    assess( ).
  ENDMETHOD.


  METHOD when_entry_points_then_most.
    " ARRANGE
    given_two_entry_points( ).

    " ACT
    DATA(entry_points) = cut->entry_points_of( VALUE #( ( object_type = 'CLAS' object_name = 'ZCL_RAN' ) ) ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals(
      act = entry_points
      exp = VALUE zif_ccr_assessor=>entry_point_list(
              ( object_type = 'CLAS' object_name = 'ZCL_RAN' root_type = 'S' root_name = 'ZSALES_LIST'
                kind = 'report' executions = 400 last_used = '20261021' )
              ( object_type = 'CLAS' object_name = 'ZCL_RAN' root_type = 'T' root_name = 'ZSALES'
                kind = 'transaction' executions = 30 last_used = '20261001' ) )
      msg = `The entry point with the most executions first, each with its kind in words` ).
  ENDMETHOD.


  METHOD when_two_sets_entry_added_up.
    " ARRANGE the transaction also ran ZCL_RAN in production, and there a job did too
    given_two_entry_points( ).
    INSERT production_data INTO TABLE usage_ids.
    usage_reader->second_id = production_data.
    usage_reader->second_entry_points = VALUE #(
      ( object_type = 'CLAS' object_name = 'ZCL_RAN' root_type = 'T' root_name = 'ZSALES' executions = 1000
        last_used = '20261203' )
      ( object_type = 'CLAS' object_name = 'ZCL_RAN' root_type = 'B' root_name = 'ZSALES_NIGHTLY' executions = 7
        last_used = '20261202' ) ).
    assess( ).

    " ACT
    DATA(entry_points) = cut->entry_points_of( VALUE #( ( object_type = 'CLAS' object_name = 'ZCL_RAN' ) ) ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals(
      act = entry_points
      exp = VALUE zif_ccr_assessor=>entry_point_list(
              ( object_type = 'CLAS' object_name = 'ZCL_RAN' root_type = 'T' root_name = 'ZSALES'
                kind = 'transaction' executions = 1030 last_used = '20261203' )
              ( object_type = 'CLAS' object_name = 'ZCL_RAN' root_type = 'S' root_name = 'ZSALES_LIST'
                kind = 'report' executions = 400 last_used = '20261021' )
              ( object_type = 'CLAS' object_name = 'ZCL_RAN' root_type = 'B' root_name = 'ZSALES_NIGHTLY'
                kind = 'batch job' executions = 7 last_used = '20261202' ) )
      msg = `The same entry point of two data sets is one row: executions added, newest last use` ).
  ENDMETHOD.


  METHOD when_new_root_type_then_code.
    " ARRANGE a root type this tool has no word for
    given_two_classes( ).
    usage_reader->given_entry_points = VALUE #(
      ( object_type = 'CLAS' object_name = 'ZCL_RAN' root_type = 'X' root_name = 'SOMETHING_NEW' executions = 1 ) ).
    assess( ).

    " ACT
    DATA(entry_points) = cut->entry_points_of( VALUE #( ( object_type = 'CLAS' object_name = 'ZCL_RAN' ) ) ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = entry_points[ 1 ]-kind
                                        exp = 'X'
                                        msg = `An unknown root type shows as its code` ).
  ENDMETHOD.


  METHOD when_export_then_entry_points.
    " ARRANGE
    given_two_entry_points( ).

    " ACT
    DATA(report) = cut->export_data( run           = VALUE #( )
                                     data_sets     = VALUE #( )
                                     created_on    = '20261206'
                                     with_findings = abap_true ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals(
      act = VALUE string_table( FOR entry_point IN report-details[ object_name = 'ZCL_RAN' ]-entry_points
                                ( |{ entry_point-root_name }| ) )
      exp = VALUE string_table( ( `ZSALES_LIST` ) ( `ZSALES` ) )
      msg = `The object that ran comes with its entry points` ).
    cl_abap_unit_assert=>assert_initial( act = report-details[ object_name = 'ZCL_IDLE' ]-entry_points
                                         msg = `An object that did not run has none` ).
    cl_abap_unit_assert=>assert_equals( act = usage_reader->entry_point_requests
                                        exp = VALUE string_table( ( `ZCL_RAN` ) )
                                        msg = `One read, for the objects that ran only` ).
  ENDMETHOD.


  METHOD when_no_findings_no_entry_read.
    " ARRANGE
    given_two_entry_points( ).

    " ACT the export for the HTML page, without findings
    DATA(report) = cut->export_data( run        = VALUE #( )
                                     data_sets  = VALUE #( )
                                     created_on = '20261206' ).

    " ASSERT
    cl_abap_unit_assert=>assert_initial( act = report-details[ object_name = 'ZCL_RAN' ]-entry_points
                                         msg = `No entry points without the findings` ).
    cl_abap_unit_assert=>assert_initial( act = usage_reader->entry_point_requests
                                         msg = `and no read of them` ).
  ENDMETHOD.


  METHOD when_many_entry_points_top_ten.
    " ARRANGE twelve reports ran ZCL_RAN, report 12 most often
    given_two_classes( ).
    usage_reader->given_entry_points = VALUE #(
      FOR number = 1 UNTIL number > 12
      ( object_type = 'CLAS' object_name = 'ZCL_RAN' root_type = 'S' root_name = |ZREPORT_{ number }|
        executions = number * 10 ) ).
    assess( ).

    " ACT
    DATA(report) = cut->export_data( run           = VALUE #( )
                                     data_sets     = VALUE #( )
                                     created_on    = '20261206'
                                     with_findings = abap_true ).

    " ASSERT
    DATA(entry_points) = report-details[ object_name = 'ZCL_RAN' ]-entry_points.
    cl_abap_unit_assert=>assert_equals( act = lines( entry_points )
                                        exp = zif_ccr_assessment=>export_entry_points
                                        msg = `The export keeps the entry points with the most executions` ).
    cl_abap_unit_assert=>assert_equals( act = entry_points[ lines( entry_points ) ]-root_name
                                        exp = 'ZREPORT_3'
                                        msg = `Reports 12 down to 3: the two with the fewest executions are left out` ).
  ENDMETHOD.


  METHOD when_one_object_then_report.
    " ARRANGE ZCL_RAN with a finding and two entry points; the other class ran too and has a
    " finding as well
    given_two_entry_points( ).
    INSERT VALUE #( object_type = 'CLAS' object_name = 'ZCL_IDLE' executions = 5 last_used = '20261001' )
           INTO TABLE usage_reader->given_usages.
    assess( ).
    CLEAR usage_reader->entry_point_requests.
    atc_reader->given_details = VALUE #(
      ( object_name = 'ZCL_RAN'
        detail      = VALUE #( check_name = api_usage code = 'INTRNL' kind = 'W' sub_object = `ZCL_RAN====CM001`
                               line = 7 ref_object_type = `TABL` ref_object_name = `BSEG` ) )
      ( object_name = 'ZCL_IDLE'
        detail      = VALUE #( check_name = api_usage code = 'NOAPI' kind = 'E' ) ) ).
    CLEAR atc_reader->detail_requests.

    " ACT
    DATA(report) = cut->object_report( object_type = 'CLAS'
                                       object_name = 'ZCL_RAN' ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = lines( report-assessments )
                                        exp = 1
                                        msg = `The assessment of the object alone` ).
    DATA(detail) = report-details[ object_name = 'ZCL_RAN' ].
    cl_abap_unit_assert=>assert_equals( act = detail-package
                                        exp = 'ZSALES'
                                        msg = `with its package` ).
    cl_abap_unit_assert=>assert_equals( act = lines( detail-findings )
                                        exp = 1
                                        msg = `its findings` ).
    cl_abap_unit_assert=>assert_equals( act = lines( detail-entry_points )
                                        exp = 2
                                        msg = `and its entry points` ).
    cl_abap_unit_assert=>assert_equals( act = lines( atc_reader->detail_requests )
                                        exp = 1
                                        msg = `The findings of no other object are read` ).
    cl_abap_unit_assert=>assert_equals( act = usage_reader->entry_point_requests
                                        exp = VALUE string_table( ( `ZCL_RAN` ) )
                                        msg = `nor the entry points of another object` ).
  ENDMETHOD.


  METHOD when_stranger_then_no_report.
    " ARRANGE
    given_two_entry_points( ).

    " ACT
    DATA(report) = cut->object_report( object_type = 'CLAS'
                                       object_name = 'ZCL_ELSEWHERE' ).

    " ASSERT
    cl_abap_unit_assert=>assert_initial( act = report
                                         msg = `Nothing for an object that is not assessed` ).
  ENDMETHOD.


  METHOD given_function_group.
    atc_reader->given_objects = VALUE #( ( object_type = 'FUGR' object_name = 'ZSALES_RFC' package = 'ZSALES' ) ).
    atc_reader->given_function_modules = VALUE #(
      ( function_group = 'ZSALES_RFC' function_module = 'Z_SALES_GET' include_number = '01' )
      ( function_group = 'ZSALES_RFC' function_module = 'Z_SALES_OLD' include_number = '03' )
      ( function_group = 'ZSALES_RFC' function_module = 'Z_SALES_SET' include_number = '02' ) ).
    atc_reader->given_findings = VALUE #(
      ( object_type = 'FUGR' object_name = 'ZSALES_RFC' check_name = api_usage code = 'INTRNL' kind = 'W' )
      ( object_type = 'FUGR' object_name = 'ZSALES_RFC' check_name = api_usage code = 'CLSSIC' kind = 'N' )
      ( object_type = 'FUGR' object_name = 'ZSALES_RFC' check_name = api_usage code = 'NOAPI' kind = 'E' ) ).
    atc_reader->given_places = VALUE #(
      ( object_type = 'FUGR' object_name = 'ZSALES_RFC' check_name = api_usage code = 'INTRNL' kind = 'W'
        include = 'LZSALES_RFCU01' line = 6 )
      ( object_type = 'FUGR' object_name = 'ZSALES_RFC' check_name = api_usage code = 'CLSSIC' kind = 'N'
        include = 'LZSALES_RFCU02' line = 8 )
      ( object_type = 'FUGR' object_name = 'ZSALES_RFC' check_name = api_usage code = 'NOAPI' kind = 'E'
        include = 'LZSALES_RFCTOP' line = 3 ) ).
    usage_reader->given_usages = VALUE #(
      ( object_type = 'FUGR' object_name = 'ZSALES_RFC' executions = 40 last_used = '20261021' ) ).
    usage_reader->given_procedure_usages = VALUE #(
      ( object_name = 'ZSALES_RFC'
        usage       = VALUE #( name = 'Z_SALES_GET' executions = 40 last_used = '20261021' ) ) ).
  ENDMETHOD.


  METHOD when_modules_then_own_rows.
    " ARRANGE
    given_function_group( ).
    assess( ).

    " ACT
    DATA(rows) = cut->function_modules( ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals(
      act = rows
      exp = VALUE zif_ccr_assessment=>function_module_rows(
              ( function_group = 'ZSALES_RFC' package = 'ZSALES' level = 'D' findings_d = 1 debt_score = 10
                usage_state = zif_ccr_assessor=>usage_state-used )
              ( function_group = 'ZSALES_RFC' function_module = 'Z_SALES_GET' package = 'ZSALES' level = 'C'
                findings_c = 1 debt_score = 3 usage_state = zif_ccr_assessor=>usage_state-used executions = 40
                last_used = '20261021' )
              ( function_group = 'ZSALES_RFC' function_module = 'Z_SALES_SET' package = 'ZSALES' level = 'B'
                findings_b = 1 debt_score = 1 usage_state = zif_ccr_assessor=>usage_state-not_used )
              ( function_group = 'ZSALES_RFC' function_module = 'Z_SALES_OLD' package = 'ZSALES' level = 'A'
                usage_state = zif_ccr_assessor=>usage_state-not_used ) )
      msg = `Each function module with the findings of its include and its own executions, the highest ` &&
            `debt first; the finding in the top include stays with the group` ).
  ENDMETHOD.


  METHOD when_group_unknown_module_too.
    " ARRANGE the group did not run and is a maintenance dialog: its usage is unknown
    given_function_group( ).
    CLEAR: usage_reader->given_usages, usage_reader->given_procedure_usages.
    atc_reader->given_relations = VALUE #(
      ( object_type = 'FUGR' object_name = 'ZSALES_RFC' relation = zif_ccr_assessor=>relation-maintenance
        target_type = 'TABL' target_name = 'ZSALES_CONFIG' ) ).
    assess( ).

    " ACT
    DATA(rows) = cut->function_modules( ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = rows[ function_module = 'Z_SALES_SET' ]-usage_state
                                        exp = zif_ccr_assessor=>usage_state-unknown
                                        msg = `A function module that did not run goes with a group of unknown usage` ).
  ENDMETHOD.


  METHOD when_namespace_then_include.
    " ARRANGE a group in a namespace: the include is named after the namespace
    atc_reader->given_objects = VALUE #( ( object_type = 'FUGR' object_name = '/ACME/ORDERS' package = '/ACME/CORE' ) ).
    atc_reader->given_function_modules = VALUE #(
      ( function_group = '/ACME/ORDERS' function_module = '/ACME/ORDER_READ' include_number = '01' ) ).
    atc_reader->given_findings = VALUE #(
      ( object_type = 'FUGR' object_name = '/ACME/ORDERS' check_name = api_usage code = 'INTRNL' kind = 'W' ) ).
    atc_reader->given_places = VALUE #(
      ( object_type = 'FUGR' object_name = '/ACME/ORDERS' check_name = api_usage code = 'INTRNL' kind = 'W'
        include = '/ACME/LORDERSU01' line = 4 ) ).
    cut->assess( VALUE #( result_id = '0000000000000000000000000000A001'
                          packages  = VALUE #( ( sign = 'I' option = 'CP' low = '/ACME/*' ) )
                          usage_ids = usage_ids ) ).

    " ACT
    DATA(rows) = cut->function_modules( ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = lines( rows )
                                        exp = 1
                                        msg = `The finding counts in the function module, no row for the group` ).
    cl_abap_unit_assert=>assert_equals( act = rows[ 1 ]-level
                                        exp = 'C'
                                        msg = `/ACME/LORDERSU01 is the include of the function module` ).
  ENDMETHOD.


  METHOD when_no_group_then_no_rows.
    " ARRANGE two classes, and a function group outside the assessment
    given_two_classes( ).
    atc_reader->given_function_modules = VALUE #(
      ( function_group = 'ZSALES_RFC' function_module = 'Z_SALES_GET' include_number = '01' ) ).
    assess( ).

    " ACT
    DATA(rows) = cut->function_modules( ).

    " ASSERT
    cl_abap_unit_assert=>assert_initial( act = rows
                                         msg = `No function group among the objects: no row` ).
  ENDMETHOD.


  METHOD when_weights_then_module_debt.
    " ARRANGE a level C finding counts 5
    given_function_group( ).
    debt_weights = VALUE #( b = 2 c = 5 d = 20 ).
    assess( ).

    " ACT
    DATA(rows) = cut->function_modules( ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = rows[ function_module = 'Z_SALES_GET' ]-debt_score
                                        exp = 5
                                        msg = `The debt of a function module with the weights of the assessment` ).
  ENDMETHOD.


  METHOD when_successor_text_then_names.
    cl_abap_unit_assert=>assert_equals( act = cut->successor_names( `Successors: I_LANGUAGE, I_LANGUAGE, I_UNIT` )
                                        exp = `I_LANGUAGE, I_UNIT`
                                        msg = `Without the label of ATC, each name once` ).
    cl_abap_unit_assert=>assert_equals( act = cut->successor_names( `CL_BALI_LOG` )
                                        exp = `CL_BALI_LOG`
                                        msg = `A name without a label stays` ).
  ENDMETHOD.

ENDCLASS.
