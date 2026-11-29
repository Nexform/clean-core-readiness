CLASS ltc_procedures DEFINITION FINAL FOR TESTING
  RISK LEVEL HARMLESS
  DURATION SHORT.

  PRIVATE SECTION.
    DATA cut TYPE REF TO zif_ccr_procedures.

    METHODS setup.

    METHODS when_global_method_then_class FOR TESTING.
    METHODS when_interface_method FOR TESTING.
    METHODS when_local_method_then_local FOR TESTING.
    METHODS when_form_then_no_class FOR TESTING.
    METHODS when_function_then_name FOR TESTING.
    METHODS when_after_endform_then_none FOR TESTING.
    METHODS when_declarations_then_none FOR TESTING.
    METHODS when_module_then_none FOR TESTING.
    METHODS when_usage_row_then_ran FOR TESTING.
    METHODS when_other_class_then_not_ran FOR TESTING.
    METHODS when_form_any_class_then_ran FOR TESTING.
    METHODS when_no_procedure_then_unknown FOR TESTING.

ENDCLASS.


CLASS ltc_procedures IMPLEMENTATION.

  METHOD setup.
    cut = NEW zcl_ccr_procedures( ).
  ENDMETHOD.


  METHOD when_global_method_then_class.
    " ARRANGE the include of a method of a global class has no CLASS statement
    DATA(source) = VALUE zif_ccr_procedures=>source_lines( ( `  METHOD get_data.` )
                                                           ( `    " read it` )
                                                           ( `    SELECT * FROM mara INTO TABLE @DATA(rows).` )
                                                           ( `  ENDMETHOD.` ) ).

    " ACT
    DATA(procedure) = cut->procedure_at( source  = source
                                         line    = 3
                                         include = 'ZCL_READER====================CM002' ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = procedure
                                        exp = VALUE zif_ccr_procedures=>procedure( class_name = 'ZCL_READER'
                                                                                   name       = 'GET_DATA' )
                                        msg = `Method of the global class of the include` ).
  ENDMETHOD.


  METHOD when_interface_method.
    " ARRANGE
    DATA(source) = VALUE zif_ccr_procedures=>source_lines( ( `METHOD zif_port~send.` )
                                                           ( `  CALL FUNCTION 'X'.` )
                                                           ( `ENDMETHOD.` ) ).

    " ACT
    DATA(procedure) = cut->procedure_at( source  = source
                                         line    = 2
                                         include = 'ZCL_SENDER====================CM001' ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = procedure-name
                                        exp = 'ZIF_PORT~SEND'
                                        msg = `SUSG names an interface method with ~` ).
  ENDMETHOD.


  METHOD when_local_method_then_local.
    " ARRANGE local handler classes of a behavior pool (CCIMP)
    DATA(source) = VALUE zif_ccr_procedures=>source_lines( ( `CLASS lhc_first IMPLEMENTATION.` )
                                                           ( `  METHOD create.` )
                                                           ( `  ENDMETHOD.` )
                                                           ( `ENDCLASS.` )
                                                           ( `CLASS lhc_root IMPLEMENTATION.` )
                                                           ( `  METHOD validate.` )
                                                           ( `    SELECT FROM t000 FIELDS mandt INTO @DATA(x).` )
                                                           ( `  ENDMETHOD.` )
                                                           ( `ENDCLASS.` ) ).

    " ACT
    DATA(procedure) = cut->procedure_at( source  = source
                                         line    = 7
                                         include = 'ZBP_ROOT======================CCIMP' ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = procedure
                                        exp = VALUE zif_ccr_procedures=>procedure( class_name = 'LHC_ROOT'
                                                                                   name       = 'VALIDATE' )
                                        msg = `Method of the local class around it` ).
  ENDMETHOD.


  METHOD when_form_then_no_class.
    " ARRANGE
    DATA(source) = VALUE zif_ccr_procedures=>source_lines( ( `FORM read_data USING p_date TYPE d.` )
                                                           ( `  SELECT * FROM bkpf INTO TABLE gt_bkpf.` )
                                                           ( `ENDFORM.` ) ).

    " ACT
    DATA(procedure) = cut->procedure_at( source  = source
                                         line    = 2
                                         include = 'ZREPORT_F01' ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = procedure
                                        exp = VALUE zif_ccr_procedures=>procedure( name = 'READ_DATA' )
                                        msg = `A form has no class` ).
  ENDMETHOD.


  METHOD when_function_then_name.
    " ARRANGE
    DATA(source) = VALUE zif_ccr_procedures=>source_lines( ( `FUNCTION /hec1/ncdd_cdd_fields_upd.` )
                                                           ( `*"  IMPORTING` )
                                                           ( `  UPDATE /hec1/fields FROM TABLE it_fields.` )
                                                           ( `ENDFUNCTION.` ) ).

    " ACT
    DATA(procedure) = cut->procedure_at( source  = source
                                         line    = 3
                                         include = '/HEC1/LNCDD_CDD_FIELDSU01' ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = procedure-name
                                        exp = '/HEC1/NCDD_CDD_FIELDS_UPD'
                                        msg = `The function module` ).
  ENDMETHOD.


  METHOD when_after_endform_then_none.
    " ARRANGE an event block after a form
    DATA(source) = VALUE zif_ccr_procedures=>source_lines( ( `FORM init.` )
                                                           ( `ENDFORM.` )
                                                           ( `START-OF-SELECTION.` )
                                                           ( `  SELECT * FROM t000 INTO TABLE gt_t000.` ) ).

    " ACT
    DATA(procedure) = cut->procedure_at( source  = source
                                         line    = 4
                                         include = 'ZREPORT' ).

    " ASSERT
    cl_abap_unit_assert=>assert_initial( act = procedure
                                         msg = `Not in the form above it` ).
  ENDMETHOD.


  METHOD when_declarations_then_none.
    " ARRANGE
    DATA(source) = VALUE zif_ccr_procedures=>source_lines( ( `REPORT zreport.` )
                                                           ( `DATA gt_bkpf TYPE STANDARD TABLE OF bkpf.` ) ).

    " ACT
    DATA(procedure) = cut->procedure_at( source  = source
                                         line    = 2
                                         include = 'ZREPORT' ).

    " ASSERT
    cl_abap_unit_assert=>assert_initial( act = procedure
                                         msg = `Declarations lie outside any procedure` ).
  ENDMETHOD.


  METHOD when_module_then_none.
    " ARRANGE
    DATA(source) = VALUE zif_ccr_procedures=>source_lines( ( `MODULE user_command_0100 INPUT.` )
                                                           ( `  SELECT * FROM t000 INTO TABLE gt_t000.` )
                                                           ( `ENDMODULE.` ) ).

    " ACT
    DATA(procedure) = cut->procedure_at( source  = source
                                         line    = 2
                                         include = 'ZREPORT_I01' ).

    " ASSERT
    cl_abap_unit_assert=>assert_initial( act = procedure
                                         msg = `The usage data of dialog modules is not known` ).
  ENDMETHOD.


  METHOD when_usage_row_then_ran.
    " ARRANGE
    DATA(usages) = VALUE zif_ccr_procedures=>procedure_usages(
      ( class_name = 'ZCL_READER' name = 'GET_DATA' executions = 4581 last_used = '20261126' ) ).

    " ACT
    DATA(run) = cut->run_of( procedure = VALUE #( class_name = 'ZCL_READER' name = 'GET_DATA' )
                             usages    = usages ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = run
                                        exp = VALUE zif_ccr_procedures=>procedure_run(
                                                ran        = zif_ccr_procedures=>ran_state-yes
                                                executions = 4581 )
                                        msg = `The method ran 4581 times` ).
  ENDMETHOD.


  METHOD when_other_class_then_not_ran.
    " ARRANGE a method of the same name in another local class ran
    DATA(usages) = VALUE zif_ccr_procedures=>procedure_usages(
      ( class_name = 'LHC_FIRST' name = 'VALIDATE' executions = 7 ) ).

    " ACT
    DATA(run) = cut->run_of( procedure = VALUE #( class_name = 'LHC_ROOT' name = 'VALIDATE' )
                             usages    = usages ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = run-ran
                                        exp = zif_ccr_procedures=>ran_state-no
                                        msg = `LHC_ROOT=>VALIDATE never ran` ).
  ENDMETHOD.


  METHOD when_form_any_class_then_ran.
    " ARRANGE
    DATA(usages) = VALUE zif_ccr_procedures=>procedure_usages(
      ( class_name = 'ZREPORT' name = 'READ_DATA' executions = 2 ) ).

    " ACT
    DATA(run) = cut->run_of( procedure = VALUE #( name = 'READ_DATA' )
                             usages    = usages )-ran.

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = run
                                        exp = zif_ccr_procedures=>ran_state-yes
                                        msg = `A form is matched by its name` ).
  ENDMETHOD.


  METHOD when_no_procedure_then_unknown.
    " ACT
    DATA(run) = cut->run_of( procedure = VALUE #( )
                             usages    = VALUE #( ( name = 'X' executions = 1 ) ) ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = run-ran
                                        exp = zif_ccr_procedures=>ran_state-unknown
                                        msg = `Without a procedure the state is not known` ).
  ENDMETHOD.

ENDCLASS.
