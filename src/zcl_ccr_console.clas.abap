"! <p class="shorttext synchronized" lang="EN">Clean core worklist in the ADT console</p>
"! Runs the assessment with the selection of the variant CONSOLE of report Z_CCR_READINESS and
"! prints the summary and the objects in use with the highest debt, each with its findings.
"! For ABAP development tools without SAP GUI, and for an AI agent that can run a class:
"! save the variant once in SE38, then run this class with F9. It reads only.
"! The run is not checked here as the report checks it: choose it in the report first.
CLASS zcl_ccr_console DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.

  PRIVATE SECTION.
    TYPES variant_values TYPE STANDARD TABLE OF rsparams WITH EMPTY KEY.

    CONSTANTS report_name TYPE rsvar-report VALUE 'Z_CCR_READINESS'.
    CONSTANTS variant_name TYPE rsvar-variant VALUE 'CONSOLE'.
    CONSTANTS: BEGIN OF selection_field,
                 check_variant TYPE rsparams-selname VALUE 'P_CHKV',
                 run          TYPE rsparams-selname VALUE 'P_RUN',
                 packages     TYPE rsparams-selname VALUE 'S_PACK',
                 object_types TYPE rsparams-selname VALUE 'S_TYPE',
                 usage        TYPE rsparams-selname VALUE 'P_USAGE',
                 more_usage   TYPE rsparams-selname VALUE 'S_MORE',
                 weight_b     TYPE rsparams-selname VALUE 'P_WB',
                 weight_c     TYPE rsparams-selname VALUE 'P_WC',
                 weight_d     TYPE rsparams-selname VALUE 'P_WD',
                 depth        TYPE rsparams-selname VALUE 'P_DEPTH',
               END OF selection_field.

    "! The values of the variant; empty when it does not exist.
    METHODS variant
      RETURNING VALUE(result) TYPE variant_values.

    "! The selection of the variant as the scope of an assessment.
    METHODS scope_of
      IMPORTING selection     TYPE variant_values
      RETURNING VALUE(result) TYPE zif_ccr_assessment=>scope.

    "! The number in a field of the variant; 0 when the field is empty or missing, as in a
    "! variant saved before the field existed.
    METHODS number_of
      IMPORTING selection     TYPE variant_values
                field         TYPE rsparams-selname
      RETURNING VALUE(result) TYPE i.

    "! What keeps the class from printing the worklist, as a sentence for the console: no
    "! authorization, or a variant without run, packages or usage data set. Empty when
    "! nothing does.
    METHODS obstacle_to
      IMPORTING scope         TYPE zif_ccr_assessment=>scope
                atc_reader    TYPE REF TO zif_ccr_atc_reader
      RETURNING VALUE(result) TYPE string.

    "! Assesses the scope. What keeps the assessment from a result, as a sentence for the
    "! console: findings of the run that cannot be read, or packages without an object of the
    "! object types. Empty when there is a result.
    METHODS assess
      IMPORTING flow          TYPE REF TO zif_ccr_assessment
                scope         TYPE zif_ccr_assessment=>scope
      RETURNING VALUE(result) TYPE string.

    "! The complete runs of the check variant of the selection: the run of the scope with its
    "! title and checked system is among them, and the earlier runs of its run series.
    METHODS runs_of
      IMPORTING selection     TYPE variant_values
                atc_reader    TYPE REF TO zif_ccr_atc_reader
      RETURNING VALUE(result) TYPE zif_ccr_atc_reader=>run_list.

    "! The usage data sets among the available ones that the scope names.
    METHODS data_sets_of
      IMPORTING usage_ids     TYPE zif_ccr_assessment=>usage_ids
                usage_reader  TYPE REF TO zif_ccr_usage_reader
      RETURNING VALUE(result) TYPE zif_ccr_usage_reader=>data_set_list.

ENDCLASS.


CLASS zcl_ccr_console IMPLEMENTATION.

  METHOD if_oo_adt_classrun~main.
    DATA(selection) = variant( ).
    DATA(scope) = scope_of( selection ).
    DATA(atc_reader) = CAST zif_ccr_atc_reader( NEW zcl_ccr_atc_reader( ) ).
    DATA(obstacle) = obstacle_to( scope      = scope
                                  atc_reader = atc_reader ).
    IF obstacle IS NOT INITIAL.
      out->write( obstacle ).
      RETURN.
    ENDIF.
    DATA(usage_reader) = CAST zif_ccr_usage_reader( NEW zcl_ccr_usage_reader( ) ).
    DATA(flow) = CAST zif_ccr_assessment( NEW zcl_ccr_assessment( atc_reader   = atc_reader
                                                                  usage_reader = usage_reader ) ).
    obstacle = assess( flow  = flow
                       scope = scope ).
    IF obstacle IS NOT INITIAL.
      out->write( obstacle ).
      RETURN.
    ENDIF.
    DATA(runs) = runs_of( selection  = selection
                          atc_reader = atc_reader ).
    DATA(run) = VALUE zif_ccr_atc_reader=>run( runs[ result_id = scope-result_id ]
                                               DEFAULT VALUE #( result_id = scope-result_id ) ).
    " a reader of its own for the earlier runs: the other one keeps the findings of this run
    DATA(report) = flow->export_data( run           = run
                                      data_sets     = data_sets_of( usage_ids    = scope-usage_ids
                                                                    usage_reader = usage_reader )
                                      created_on    = sy-datum
                                      with_findings = abap_true
                                      trend         = flow->trend( run     = run
                                                                   runs    = runs
                                                                   history = NEW zcl_ccr_atc_reader( ) ) ).
    out->write( NEW zcl_ccr_export( )->zif_ccr_export~to_text( report ) ).
  ENDMETHOD.


  METHOD assess.
    TRY.
        IF flow->assess( scope ) IS INITIAL.
          result = `The packages of the variant hold no object of the object types.`.
        ENDIF.
      CATCH zcx_ccr_read_failure INTO DATA(failure).
        result = |The findings of the ATC run cannot be read. { failure->reason }|.
    ENDTRY.
  ENDMETHOD.


  METHOD variant.
    CALL FUNCTION 'RS_VARIANT_CONTENTS'
      EXPORTING
        report  = report_name
        variant = variant_name
      TABLES
        valutab = result
      EXCEPTIONS
        OTHERS  = 1.
    IF sy-subrc <> 0.
      CLEAR result.
    ENDIF.
  ENDMETHOD.


  METHOD scope_of.
    DATA usage_id TYPE zif_ccr_usage_reader=>data_set-usage_id.

    LOOP AT selection REFERENCE INTO DATA(entry) WHERE low IS NOT INITIAL.
      CASE entry->selname.
        WHEN selection_field-run.
          result-result_id = entry->low.
        WHEN selection_field-packages.
          INSERT CORRESPONDING #( entry->* ) INTO TABLE result-packages.
        WHEN selection_field-object_types.
          INSERT CORRESPONDING #( entry->* ) INTO TABLE result-object_types.
        WHEN selection_field-usage OR selection_field-more_usage.
          " the ID is 32 characters on the screen and 16 bytes in the usage data
          usage_id = entry->low.
          INSERT usage_id INTO TABLE result-usage_ids.
      ENDCASE.
    ENDLOOP.
    result-debt_weights = VALUE #( b = number_of( selection = selection
                                                  field     = selection_field-weight_b )
                                   c = number_of( selection = selection
                                                  field     = selection_field-weight_c )
                                   d = number_of( selection = selection
                                                  field     = selection_field-weight_d ) ).
    result-package_depth = number_of( selection = selection
                                      field     = selection_field-depth ).
  ENDMETHOD.


  METHOD number_of.
    DATA(text) = VALUE rsparams-low( selection[ selname = field ]-low OPTIONAL ).
    TRY.
        result = text.
      CATCH cx_sy_conversion_no_number.
        " a value that is no number counts as not entered
        CLEAR result.
    ENDTRY.
  ENDMETHOD.


  METHOD obstacle_to.
    IF atc_reader->display_allowed( ) = abap_false.
      result = `No authorization to display development objects (S_DEVELOP, activity 03).`.
    ELSEIF scope-result_id IS INITIAL OR scope-packages IS INITIAL OR scope-usage_ids IS INITIAL.
      result = |Save a variant { variant_name } of report { report_name } with ATC run, packages | &&
               |and usage data set, then run this class again.|.
    ENDIF.
  ENDMETHOD.


  METHOD runs_of.
    DATA check_variant TYPE zif_ccr_atc_reader=>check_variant.

    DATA(variant_value) = VALUE rsparams-low( selection[ selname = selection_field-check_variant ]-low OPTIONAL ).
    check_variant = variant_value.
    result = atc_reader->runs( check_variant ).
  ENDMETHOD.


  METHOD data_sets_of.
    DATA(available) = usage_reader->data_sets( ).
    LOOP AT usage_ids REFERENCE INTO DATA(usage_id).
      IF line_exists( available[ usage_id = usage_id->* ] ).
        INSERT available[ usage_id = usage_id->* ] INTO TABLE result.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
