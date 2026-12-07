"! <p class="shorttext synchronized" lang="EN">Classifies custom objects by clean core level</p>
"! Gives every custom object the worst clean core level among its findings, level A without one.
CLASS zcl_ccr_classifier DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES zif_ccr_classifier.

    "! @parameter rules   | Says which clean core level a single finding stands for
    "! @parameter weights | Weight of a finding per level in the potential score; without it,
    "!                     or with all three zero, ZIF_CCR_ASSESSOR=>DEBT_WEIGHT
    METHODS constructor
      IMPORTING rules   TYPE REF TO zif_ccr_level_rules
                weights TYPE zif_ccr_level_rules=>debt_weights OPTIONAL.

  PRIVATE SECTION.
    DATA rules TYPE REF TO zif_ccr_level_rules.
    DATA weights TYPE zif_ccr_level_rules=>debt_weights.

    "! The object is a row of a sorted table: its key is write-protected, so the row is handed
    "! over as a reference and never as a whole to a CHANGING parameter.
    "! Debt weight of a level
    METHODS weight_of
      IMPORTING level         TYPE zif_ccr_level_rules=>clean_core_level
      RETURNING VALUE(result) TYPE i.

    METHODS count_finding
      IMPORTING level  TYPE zif_ccr_level_rules=>clean_core_level
                object TYPE REF TO zif_ccr_classifier=>object_level.

ENDCLASS.


CLASS zcl_ccr_classifier IMPLEMENTATION.

  METHOD constructor.
    me->rules = rules.
    me->weights = COND #( WHEN weights IS INITIAL THEN zif_ccr_assessor=>debt_weight ELSE weights ).
  ENDMETHOD.


  METHOD zif_ccr_classifier~classify.
    result = VALUE #( FOR object IN objects
                      ( object_type = object-object_type
                        object_name = object-object_name
                        level       = zif_ccr_level_rules=>level-a ) ).

    LOOP AT findings REFERENCE INTO DATA(finding).
      " a narrower scope than the run must not bring in objects from outside it
      IF objects IS NOT INITIAL
         AND NOT line_exists( objects[ object_type = finding->object_type
                                       object_name = finding->object_name ] ).
        CONTINUE.
      ENDIF.
      IF NOT line_exists( result[ object_type = finding->object_type
                                  object_name = finding->object_name ] ).
        INSERT VALUE #( object_type = finding->object_type
                        object_name = finding->object_name
                        level       = zif_ccr_level_rules=>level-a ) INTO TABLE result.
      ENDIF.
      " not OBJECT: the FOR expression above declares that name for the whole method
      DATA(object_level) = REF #( result[ object_type = finding->object_type
                                          object_name = finding->object_name ] ).
      count_finding( level  = rules->level_of( finding->* )
                     object = object_level ).
      IF rules->breaks_at_upgrade( finding->* ) = abap_true.
        object_level->findings_upgrade += 1.
      ENDIF.
      IF rules->has_successor( finding->* ) = abap_true.
        object_level->findings_successor += 1.
        object_level->potential_score    += weight_of( rules->level_of( finding->* ) ).
      ENDIF.
    ENDLOOP.
  ENDMETHOD.


  METHOD weight_of.
    result = SWITCH #( level
                       WHEN zif_ccr_level_rules=>level-b THEN weights-b
                       WHEN zif_ccr_level_rules=>level-c THEN weights-c
                       WHEN zif_ccr_level_rules=>level-d THEN weights-d ).
  ENDMETHOD.


  METHOD count_finding.
    CASE level.
      WHEN zif_ccr_level_rules=>level-b.
        object->findings_b += 1.
      WHEN zif_ccr_level_rules=>level-c.
        object->findings_c += 1.
      WHEN zif_ccr_level_rules=>level-d.
        object->findings_d += 1.
      WHEN OTHERS.
        " a finding outside clean core leaves the object at its level
        RETURN.
    ENDCASE.

    IF level > object->level.
      object->level = level.
    ENDIF.
  ENDMETHOD.

ENDCLASS.
