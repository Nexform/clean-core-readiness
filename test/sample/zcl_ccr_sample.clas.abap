"! <p class="shorttext synchronized" lang="EN">Sample output from synthetic data</p>
"! Not part of the installation (abapGit starts at /src/). Runs the real assessment and the real
"! export with two readers that answer from made-up data of a package ZSALES, so that the
"! sample in docs/sample shows what the tool writes without a system. Built by `npm run sample`.
CLASS zcl_ccr_sample DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES zif_ccr_atc_reader.
    INTERFACES zif_ccr_usage_reader.

    METHODS json
      RETURNING VALUE(result) TYPE string.

    METHODS html
      RETURNING VALUE(result) TYPE string.

    METHODS text
      RETURNING VALUE(result) TYPE string.

  PRIVATE SECTION.
    CONSTANTS api_usage TYPE zif_ccr_level_rules=>check_name VALUE 'CL_YCM_CC_CHECK_API_USAGE'.
    CONSTANTS legacy_include TYPE zif_ccr_procedures=>include_name VALUE 'ZCL_SALES_LEGACY_API==========CM001'.
    CONSTANTS production TYPE zif_ccr_usage_reader=>data_set-usage_id VALUE '00000000000000000000000000000001'.
    CONSTANTS:
      "! The runs of the sample run series: the assessed one and the two before it
      BEGIN OF sample_run,
        september TYPE zif_ccr_atc_reader=>run-result_id VALUE '5A4D504C450000000000000000000901',
        october   TYPE zif_ccr_atc_reader=>run-result_id VALUE '5A4D504C450000000000000000001001',
        november  TYPE zif_ccr_atc_reader=>run-result_id VALUE '5A4D504C450000000000000000000001',
      END OF sample_run.

    METHODS report
      RETURNING VALUE(result) TYPE zif_ccr_export=>report.

    METHODS relate
      IMPORTING object_type   TYPE zif_ccr_level_rules=>object_type
                object_name   TYPE zif_ccr_level_rules=>object_name
                relation      TYPE zif_ccr_assessor=>relation_code
                target_type   TYPE zif_ccr_level_rules=>object_type
                target_name   TYPE zif_ccr_level_rules=>object_name
      RETURNING VALUE(result) TYPE zif_ccr_assessor=>object_relation.

ENDCLASS.


CLASS zcl_ccr_sample IMPLEMENTATION.

  METHOD json.
    result = NEW zcl_ccr_export( )->zif_ccr_export~to_json( report( ) ).
  ENDMETHOD.


  METHOD html.
    result = NEW zcl_ccr_export( )->zif_ccr_export~to_html( report( ) ).
  ENDMETHOD.


  METHOD text.
    result = NEW zcl_ccr_export( )->zif_ccr_export~to_text( report( ) ).
  ENDMETHOD.


  METHOD report.
    DATA(flow) = CAST zif_ccr_assessment( NEW zcl_ccr_assessment( atc_reader   = me
                                                                  usage_reader = me ) ).
    TRY.
        flow->assess( VALUE #( result_id = sample_run-november
                               packages  = VALUE #( ( sign = 'I' option = 'CP' low = 'ZSALES*' ) )
                               usage_ids = VALUE #( ( production ) ) ) ).
      CATCH zcx_ccr_read_failure.
        " the sample reads its findings from this class: there is nothing that can fail
        RETURN.
    ENDTRY.
    DATA(runs) = zif_ccr_atc_reader~runs( 'ABAP_CLEAN_CORE_DEVELOPMENT' ).
    DATA(run) = runs[ result_id = sample_run-november ].
    result = flow->export_data(
      run           = run
      data_sets     = VALUE #( ( description = 'Production, snapshot' system_id = 'PRD' date_from = '20251201'
                              date_to = '20261130' days_available = 365 ) )
      created_on    = '20261206'
      with_findings = abap_true
      trend         = flow->trend( run     = run
                                   runs    = runs
                                   history = me ) ).
  ENDMETHOD.


  METHOD relate.
    result = VALUE #( object_type = object_type
                      object_name = object_name
                      relation    = relation
                      target_type = target_type
                      target_name = target_name ).
  ENDMETHOD.


  METHOD zif_ccr_atc_reader~objects.
    result = VALUE #(
      ( object_type = 'BDEF' object_name = 'ZC_SALESORDER' package = 'ZSALES' author = 'DEV_ANNA' )
      ( object_type = 'CLAS' object_name = 'ZBP_C_SALESORDER' package = 'ZSALES' author = 'DEV_ANNA' )
      ( object_type = 'CLAS' object_name = 'ZCL_SALES_LEGACY_API' package = 'ZSALES_LEGACY' author = 'DEV_BEN' )
      ( object_type = 'CLAS' object_name = 'ZCL_SALES_OLD_EXPORT' package = 'ZSALES_LEGACY' author = 'DEV_BEN' )
      ( object_type = 'CLAS' object_name = 'ZCL_SALES_ORDER' package = 'ZSALES' author = 'DEV_ANNA' )
      ( object_type = 'CLAS' object_name = 'ZCL_SALES_PRICING' package = 'ZSALES' author = 'DEV_ANNA' )
      ( object_type = 'CLAS' object_name = 'ZCL_SALES_TEST_HELPER' package = 'ZSALES' author = 'DEV_ANNA' )
      ( object_type = 'CLAS' object_name = 'ZCL_SALES_TOTALS_AMDP' package = 'ZSALES' author = 'DEV_ANNA' )
      ( object_type = 'DDLS' object_name = 'ZC_SALESORDER' package = 'ZSALES' author = 'DEV_ANNA' )
      ( object_type = 'DDLS' object_name = 'ZI_SALESARCHIVE' package = 'ZSALES' author = 'DEV_ANNA' )
      ( object_type = 'DDLS' object_name = 'ZI_SALESCUSTOMER' package = 'ZSALES' author = 'DEV_ANNA' )
      ( object_type = 'DDLS' object_name = 'ZI_SALESORDER' package = 'ZSALES' author = 'DEV_ANNA' )
      ( object_type = 'DDLS' object_name = 'ZR_SALESORDER' package = 'ZSALES' author = 'DEV_ANNA' )
      ( object_type = 'DDLS' object_name = 'ZTF_SALESTOTALS' package = 'ZSALES' author = 'DEV_ANNA' )
      ( object_type = 'FUGR' object_name = 'ZSALES_RFC' package = 'ZSALES' author = 'DEV_ANNA' )
      ( object_type = 'INTF' object_name = 'ZIF_SALES_PRICING' package = 'ZSALES' author = 'DEV_ANNA' )
      ( object_type = 'PROG' object_name = 'ZSALES_CLEANUP_2019' package = 'ZSALES_LEGACY' author = 'DEV_BEN' )
      ( object_type = 'PROG' object_name = 'ZSALES_OLD_EXPORT' package = 'ZSALES_LEGACY' author = 'DEV_BEN' ) ).
  ENDMETHOD.


  METHOD zif_ccr_atc_reader~packages.
    " the made-up packages of the sample
    result = VALUE #( ( CONV #( 'ZSALES' ) ) ( CONV #( 'ZSALES_LEGACY' ) ) ).
  ENDMETHOD.


  METHOD zif_ccr_atc_reader~findings.
    result = VALUE #( check_name = api_usage
                      ( object_type = 'CLAS' object_name = 'ZCL_SALES_ORDER' code = 'INTRNL_SUC' kind = 'W' )
                      ( object_type = 'CLAS' object_name = 'ZCL_SALES_ORDER' code = 'INTRNL_SUC' kind = 'W' )
                      ( object_type = 'CLAS' object_name = 'ZCL_SALES_ORDER' code = 'RELINFO' kind = 'N' )
                      ( object_type = 'CLAS' object_name = 'ZCL_SALES_PRICING' code = 'NOAPI' kind = 'E' )
                      ( object_type = 'CLAS' object_name = 'ZCL_SALES_PRICING' code = 'INTRNL' kind = 'W' )
                      ( object_type = 'CLAS' object_name = 'ZCL_SALES_LEGACY_API' code = 'INTRNL' kind = 'W' )
                      ( object_type = 'CLAS' object_name = 'ZCL_SALES_OLD_EXPORT' code = 'NOAPI' kind = 'E' )
                      ( object_type = 'PROG' object_name = 'ZSALES_OLD_EXPORT' code = 'INTRNL' kind = 'W' )
                      ( object_type = 'CLAS' object_name = 'ZCL_SALES_TEST_HELPER' code = 'INTRNL' kind = 'W' )
                      ( object_type = 'CLAS' object_name = 'ZCL_SALES_TOTALS_AMDP' code = 'INTRNL' kind = 'W' )
                      ( object_type = 'DDLS' object_name = 'ZR_SALESORDER' code = 'INTRNL_SUC' kind = 'W' )
                      ( object_type = 'DDLS' object_name = 'ZI_SALESARCHIVE' code = 'INTRNL' kind = 'W' )
                      ( object_type = 'FUGR' object_name = 'ZSALES_RFC' code = 'RELINFO' kind = 'N' ) ).
    " what was fixed since: the earlier runs of the series had findings that are gone now
    IF result_id = sample_run-september OR result_id = sample_run-october.
      INSERT VALUE #( object_type = 'CLAS' object_name = 'ZBP_C_SALESORDER' check_name = api_usage code = 'INTRNL'
                      kind = 'W' ) INTO TABLE result.
      INSERT VALUE #( object_type = 'CLAS' object_name = 'ZCL_SALES_ORDER' check_name = api_usage code = 'NOAPI'
                      kind = 'E' ) INTO TABLE result.
    ENDIF.
    IF result_id = sample_run-september.
      INSERT VALUE #( object_type = 'FUGR' object_name = 'ZSALES_RFC' check_name = api_usage code = 'INTRNL'
                      kind = 'W' ) INTO TABLE result.
    ENDIF.
  ENDMETHOD.


  METHOD zif_ccr_atc_reader~relations.
    result = VALUE #(
      ( relate( object_type = 'DDLS' object_name = 'ZC_SALESORDER' relation = zif_ccr_assessor=>relation-service
                target_type = 'SRVB' target_name = 'ZUI_SALESORDER_O4' ) )
      ( relate( object_type = 'CLAS' object_name = 'ZBP_C_SALESORDER'
                relation = zif_ccr_assessor=>relation-behavior_definition
                target_type = 'BDEF' target_name = 'ZC_SALESORDER' ) )
      ( relate( object_type = 'CLAS' object_name = 'ZCL_SALES_TOTALS_AMDP' relation = zif_ccr_assessor=>relation-amdp
                target_type = 'INTF' target_name = 'IF_AMDP_MARKER_HDB' ) )
      ( relate( object_type = 'INTF' object_name = 'ZIF_SALES_PRICING'
                relation = zif_ccr_assessor=>relation-implementation
                target_type = 'CLAS' target_name = 'ZCL_SALES_PRICING' ) ) ).
  ENDMETHOD.


  METHOD zif_ccr_atc_reader~referrers.
    result = VALUE #(
      ( relate( object_type = 'CLAS' object_name = 'ZCL_SALES_OLD_EXPORT' relation = zif_ccr_assessor=>relation-referrer
                target_type = 'PROG' target_name = 'ZSALES_OLD_EXPORT' ) )
      ( relate( object_type = 'CLAS' object_name = 'ZCL_SALES_TEST_HELPER'
                relation = zif_ccr_assessor=>relation-local_referrer
                target_type = 'PROG' target_name = 'ZTEST_SALES_HELPER' ) ) ).
  ENDMETHOD.


  METHOD zif_ccr_atc_reader~ddl_sources.
    result = VALUE #(
      ( name   = 'ZC_SALESORDER'
        source = `define root view entity ZC_SalesOrder as projection on ZI_SalesOrder { key OrderId }` )
      ( name   = 'ZI_SALESORDER'
        source = `define root view entity ZI_SalesOrder as select from ZR_SalesOrder as o ` &&
                 `inner join ZTF_SalesTotals as t on t.OrderId = o.OrderId ` &&
                 `association [0..1] to ZI_SalesCustomer as _Customer on 1 = 1 { key o.OrderId }` )
      ( name   = 'ZR_SALESORDER'
        source = `define view entity ZR_SalesOrder as select from vbak { key vbeln as OrderId }` )
      ( name   = 'ZI_SALESCUSTOMER'
        source = `define view entity ZI_SalesCustomer as select from zsales_cust { key id as CustomerId }` )
      ( name   = 'ZI_SALESARCHIVE'
        source = `define view entity ZI_SalesArchive as select from vbak { key vbeln as OrderId }` )
      ( name   = 'ZTF_SALESTOTALS'
        source = `define table function ZTF_SalesTotals returns { OrderId : abap.char(10); } ` &&
                 `implemented by method ZCL_SALES_TOTALS_AMDP=>totals;` ) ).
  ENDMETHOD.


  METHOD zif_ccr_atc_reader~finding_places.
    result = VALUE #( ( object_type = 'CLAS' object_name = 'ZCL_SALES_LEGACY_API' check_name = api_usage
                        code = 'INTRNL' kind = 'W' include = legacy_include line = 2 ) ).
  ENDMETHOD.


  METHOD zif_ccr_atc_reader~source_of.
    IF include = legacy_include.
      result = VALUE #( ( `  METHOD export_to_file.` )
                        ( `    CALL FUNCTION 'WS_DOWNLOAD'.` )
                        ( `  ENDMETHOD.` ) ).
    ENDIF.
  ENDMETHOD.


  METHOD zif_ccr_atc_reader~runs.
    result = VALUE #( run_series = 'ZSALES_MONTHLY' checked_system = 'DEV'
                      ( result_id = sample_run-november title = 'Sample run (synthetic data)'
                        scheduled_on = '20261130060000' )
                      ( result_id = sample_run-october title = 'Sample run, October'
                        scheduled_on = '20261031060000' )
                      ( result_id = sample_run-september title = 'Sample run, September'
                        scheduled_on = '20260930060000' ) ).
  ENDMETHOD.


  METHOD zif_ccr_atc_reader~finding_details.
    CASE object_name.
      WHEN 'ZCL_SALES_ORDER'.
        result = VALUE #( check_name = api_usage code = 'INTRNL_SUC' kind = 'W'
                          sub_object = `ZCL_SALES_ORDER===============CM003`
                          ( line = 14 message = `Usage of table VBAK` ref_object_type = `TABL`
                            ref_object_name = `VBAK` successor = `I_SALESDOCUMENT` )
                          ( line = 31 message = `Usage of table VBAP` ref_object_type = `TABL`
                            ref_object_name = `VBAP` successor = `I_SALESDOCUMENTITEM` ) ).
      WHEN 'ZCL_SALES_LEGACY_API'.
        result = VALUE #( ( check_name = api_usage code = 'INTRNL' kind = 'W' sub_object = |{ legacy_include }|
                            line = 2 message = `Usage of function module WS_DOWNLOAD`
                            ref_object_type = `FUNC` ref_object_name = `WS_DOWNLOAD` ) ).
    ENDCASE.
  ENDMETHOD.


  METHOD zif_ccr_atc_reader~changelogs ##NEEDED.
  ENDMETHOD.


  METHOD zif_ccr_atc_reader~package_tree ##NEEDED.
  ENDMETHOD.


  METHOD zif_ccr_atc_reader~display_allowed.
    result = abap_true.
  ENDMETHOD.


  METHOD zif_ccr_atc_reader~function_modules ##NEEDED.
  ENDMETHOD.


  METHOD zif_ccr_usage_reader~data_sets ##NEEDED.
  ENDMETHOD.


  METHOD zif_ccr_usage_reader~usages.
    DATA(all_usages) = VALUE zif_ccr_assessor=>object_usages(
      ( object_type = 'CLAS' object_name = 'ZBP_C_SALESORDER' executions = 1820 last_used = '20261128' )
      ( object_type = 'CLAS' object_name = 'ZCL_SALES_LEGACY_API' executions = 96 last_used = '20261117' )
      ( object_type = 'CLAS' object_name = 'ZCL_SALES_ORDER' executions = 45810 last_used = '20261130' )
      ( object_type = 'CLAS' object_name = 'ZCL_SALES_PRICING' executions = 12044 last_used = '20261130' )
      ( object_type = 'FUGR' object_name = 'ZSALES_RFC' executions = 310 last_used = '20261029' ) ).
    LOOP AT objects REFERENCE INTO DATA(object).
      IF line_exists( all_usages[ object_type = object->object_type
                                  object_name = object->object_name ] ).
        INSERT all_usages[ object_type = object->object_type
                           object_name = object->object_name ] INTO TABLE result.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.


  METHOD zif_ccr_usage_reader~entry_points.
    DATA(all_entry_points) = VALUE zif_ccr_assessor=>entry_point_list(
      ( object_type = 'CLAS' object_name = 'ZBP_C_SALESORDER' root_type = '4'
        root_name = '/SAP/OPU/ODATA4/SAP/ZUI_SALESORDER_O4/SRVD' executions = 1820 last_used = '20261128' )
      ( object_type = 'CLAS' object_name = 'ZCL_SALES_LEGACY_API' root_type = 'B' root_name = 'ZSALES_NIGHTLY_EXPORT'
        executions = 96 last_used = '20261117' )
      ( object_type = 'CLAS' object_name = 'ZCL_SALES_ORDER' root_type = '4'
        root_name = '/SAP/OPU/ODATA4/SAP/ZUI_SALESORDER_O4/SRVD' executions = 31200 last_used = '20261130' )
      ( object_type = 'CLAS' object_name = 'ZCL_SALES_ORDER' root_type = 'T' root_name = 'ZSALES_MONITOR'
        executions = 14010 last_used = '20261127' )
      ( object_type = 'CLAS' object_name = 'ZCL_SALES_ORDER' root_type = 'S' root_name = 'ZSALES_RECALCULATE'
        executions = 600 last_used = '20261101' )
      ( object_type = 'CLAS' object_name = 'ZCL_SALES_PRICING' root_type = '4'
        root_name = '/SAP/OPU/ODATA4/SAP/ZUI_SALESORDER_O4/SRVD' executions = 12044 last_used = '20261130' )
      ( object_type = 'FUGR' object_name = 'ZSALES_RFC' root_type = 'C' root_name = 'Z_SALES_GET_STATUS'
        executions = 310 last_used = '20261029' ) ).
    LOOP AT all_entry_points REFERENCE INTO DATA(entry_point).
      IF line_exists( objects[ object_type = entry_point->object_type
                               object_name = entry_point->object_name ] ).
        INSERT entry_point->* INTO TABLE result.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.


  METHOD zif_ccr_usage_reader~service_calls.
    result = VALUE #( ( root_type = '4' root_name = '/SAP/OPU/ODATA4/SAP/ZUI_SALESORDER_O4/SRVD'
                        executions = 5230 last_used = '20261130' ) ).
  ENDMETHOD.


  METHOD zif_ccr_usage_reader~procedure_usages.
    result = VALUE #( ( class_name = 'ZCL_SALES_LEGACY_API' name = 'SEND' executions = 96 last_used = '20261117' ) ).
  ENDMETHOD.

ENDCLASS.
