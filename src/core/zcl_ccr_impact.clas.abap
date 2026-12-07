"! <p class="shorttext synchronized" lang="EN">Impact of SAP objects on custom code</p>
"! Groups clean core findings by the SAP object they use (attributes REF_OBJ_TYPE, REF_OBJ_NAME
"! and the successor of "Usage of APIs", probe 1.5).
CLASS zcl_ccr_impact DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES zif_ccr_impact.

    "! @parameter weights | Weight of a finding per level in the debt score; without it, or
    "!                     with all three zero, ZIF_CCR_ASSESSOR=>DEBT_WEIGHT
    METHODS constructor
      IMPORTING weights TYPE zif_ccr_level_rules=>debt_weights OPTIONAL.

  PRIVATE SECTION.
    DATA weights TYPE zif_ccr_level_rules=>debt_weights.

    "! A custom object counted for an SAP object
    TYPES: BEGIN OF counted_user,
             ref_object_type TYPE string,
             ref_object_name TYPE string,
             object_type     TYPE zif_ccr_level_rules=>object_type,
             object_name     TYPE zif_ccr_level_rules=>object_name,
           END OF counted_user.
    TYPES counted_users TYPE HASHED TABLE OF counted_user
          WITH UNIQUE KEY ref_object_type ref_object_name object_type object_name.

    "! Counts the finding: its debt, the worst level, the successor if none is known yet.
    METHODS add_finding
      IMPORTING use    TYPE zif_ccr_impact=>sap_object_use
      CHANGING  impact TYPE zif_ccr_impact=>impact.

    METHODS weight_of
      IMPORTING level         TYPE zif_ccr_level_rules=>clean_core_level
      RETURNING VALUE(result) TYPE i.

    METHODS is_in_use
      IMPORTING use           TYPE zif_ccr_impact=>sap_object_use
                assessments   TYPE zif_ccr_assessor=>assessments
      RETURNING VALUE(result) TYPE abap_bool.

ENDCLASS.


CLASS zcl_ccr_impact IMPLEMENTATION.

  METHOD constructor.
    me->weights = COND #( WHEN weights IS INITIAL THEN zif_ccr_assessor=>debt_weight ELSE weights ).
  ENDMETHOD.


  METHOD zif_ccr_impact~impacts_of.
    DATA users TYPE counted_users.

    LOOP AT uses REFERENCE INTO DATA(use).
      IF NOT line_exists( result[ ref_object_type = use->ref_object_type
                                  ref_object_name = use->ref_object_name ] ).
        INSERT VALUE #( ref_object_type = use->ref_object_type
                        ref_object_name = use->ref_object_name ) INTO TABLE result.
      ENDIF.
      " a standard table without key: the line can be changed through the field symbol
      ASSIGN result[ ref_object_type = use->ref_object_type
                     ref_object_name = use->ref_object_name ] TO FIELD-SYMBOL(<impact>).
      add_finding( EXPORTING use    = use->*
                   CHANGING  impact = <impact> ).
      INSERT VALUE #( ref_object_type = use->ref_object_type
                      ref_object_name = use->ref_object_name
                      object_type     = use->object_type
                      object_name     = use->object_name ) INTO TABLE users.
      IF sy-subrc = 0.
        <impact>-objects += 1.
        IF is_in_use( use         = use->*
                      assessments = assessments ).
          <impact>-objects_in_use += 1.
        ENDIF.
      ENDIF.
    ENDLOOP.
    SORT result BY objects_in_use DESCENDING debt_score DESCENDING ref_object_type ref_object_name.
  ENDMETHOD.


  METHOD add_finding.
    impact-findings   += 1.
    impact-debt_score += weight_of( use-level ).
    IF use-level > impact-level.
      impact-level = use-level.
    ENDIF.
    IF impact-successor IS INITIAL.
      impact-successor = use-successor.
    ENDIF.
  ENDMETHOD.


  METHOD weight_of.
    result = SWITCH #( level
                       WHEN zif_ccr_level_rules=>level-b THEN weights-b
                       WHEN zif_ccr_level_rules=>level-c THEN weights-c
                       WHEN zif_ccr_level_rules=>level-d THEN weights-d ).
  ENDMETHOD.


  METHOD is_in_use.
    DATA(state) = VALUE zif_ccr_assessor=>usage_state_code(
      assessments[ object_type = use-object_type
                   object_name = use-object_name ]-usage_state OPTIONAL ).
    result = xsdbool(    state = zif_ccr_assessor=>usage_state-used
                      OR state = zif_ccr_assessor=>usage_state-derived ).
  ENDMETHOD.

ENDCLASS.
