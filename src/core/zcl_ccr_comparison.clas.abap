"! <p class="shorttext synchronized" lang="EN">Compares the clean core findings of two ATC runs</p>
"! Counts per object and per check and message code how many clean core findings each run has:
"! more now is new findings, fewer now is fixed findings.
CLASS zcl_ccr_comparison DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES zif_ccr_comparison.

    "! @parameter rules | The level of a finding: only clean core findings are compared
    METHODS constructor
      IMPORTING rules TYPE REF TO zif_ccr_level_rules.

  PRIVATE SECTION.
    "! Clean core findings of one object with one check and code
    TYPES: BEGIN OF finding_key_count,
             object_type TYPE zif_ccr_level_rules=>object_type,
             object_name TYPE zif_ccr_level_rules=>object_name,
             check_name  TYPE zif_ccr_level_rules=>check_name,
             code        TYPE zif_ccr_level_rules=>message_code,
             current     TYPE i,
             previous    TYPE i,
           END OF finding_key_count.
    TYPES finding_key_counts TYPE SORTED TABLE OF finding_key_count
          WITH UNIQUE KEY object_type object_name check_name code.

    DATA rules TYPE REF TO zif_ccr_level_rules.

    "! Adds the clean core findings of one run to the counts.
    METHODS add_counts
      IMPORTING findings TYPE zif_ccr_level_rules=>findings
                current  TYPE abap_bool
      CHANGING  counts   TYPE finding_key_counts.

ENDCLASS.


CLASS zcl_ccr_comparison IMPLEMENTATION.

  METHOD constructor.
    me->rules = rules.
  ENDMETHOD.


  METHOD zif_ccr_comparison~compare.
    DATA counts TYPE finding_key_counts.

    add_counts( EXPORTING findings = current_findings
                          current  = abap_true
                CHANGING  counts   = counts ).
    add_counts( EXPORTING findings = previous_findings
                          current  = abap_false
                CHANGING  counts   = counts ).

    LOOP AT current REFERENCE INTO DATA(now).
      DATA(before) = VALUE zif_ccr_classifier=>object_level( previous[ object_type = now->object_type
                                                                       object_name = now->object_name ]
                                                             DEFAULT VALUE #( level = zif_ccr_level_rules=>level-a ) ).
      DATA(object_change) = VALUE zif_ccr_comparison=>object_change(
        object_type    = now->object_type
        object_name    = now->object_name
        previous_level = before-level
        change         = COND #( WHEN now->level < before-level THEN zif_ccr_comparison=>change-better
                                 WHEN now->level > before-level THEN zif_ccr_comparison=>change-worse
                                 ELSE zif_ccr_comparison=>change-same ) ).
      LOOP AT counts REFERENCE INTO DATA(key_count)
           WHERE object_type = now->object_type AND object_name = now->object_name.
        object_change-findings_new   += nmax( val1 = key_count->current - key_count->previous
                                              val2 = 0 ).
        object_change-findings_fixed += nmax( val1 = key_count->previous - key_count->current
                                              val2 = 0 ).
      ENDLOOP.
      INSERT object_change INTO TABLE result.
    ENDLOOP.
  ENDMETHOD.


  METHOD add_counts.
    LOOP AT findings REFERENCE INTO DATA(finding).
      IF rules->level_of( finding->* ) = zif_ccr_level_rules=>level-none.
        CONTINUE.
      ENDIF.
      IF NOT line_exists( counts[ object_type = finding->object_type
                                  object_name = finding->object_name
                                  check_name  = finding->check_name
                                  code        = finding->code ] ).
        INSERT VALUE #( object_type = finding->object_type
                        object_name = finding->object_name
                        check_name  = finding->check_name
                        code        = finding->code ) INTO TABLE counts.
      ENDIF.
      " the counts are not part of the key: they change through the reference
      DATA(key_count) = REF #( counts[ object_type = finding->object_type
                                       object_name = finding->object_name
                                       check_name  = finding->check_name
                                       code        = finding->code ] ).
      IF current = abap_true.
        key_count->current += 1.
      ELSE.
        key_count->previous += 1.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
