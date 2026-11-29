"! <p class="shorttext synchronized" lang="EN">Joins level and usage of custom objects to a proposal</p>
"! Proposes what to do with a custom object from its clean core level and its usage.
"! Confirmed on SAP S/4HANA 2025 (SAP_BASIS 816): the usage data of SUSG has rows for
"! classes, function groups and programs only.
CLASS zcl_ccr_assessor DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES zif_ccr_assessor.

  PRIVATE SECTION.
    "! Object types whose usage can be measured
    CONSTANTS: BEGIN OF measured_type,
                 class          TYPE zif_ccr_level_rules=>object_type VALUE 'CLAS',
                 function_group TYPE zif_ccr_level_rules=>object_type VALUE 'FUGR',
                 program        TYPE zif_ccr_level_rules=>object_type VALUE 'PROG',
               END OF measured_type.

    "! Level and usage of one object; NOT USED unless a related object keeps it.
    METHODS assessment_of
      IMPORTING object_level  TYPE zif_ccr_classifier=>object_level
                usages        TYPE zif_ccr_assessor=>object_usages
                relations     TYPE zif_ccr_assessor=>object_relations
      RETURNING VALUE(result) TYPE zif_ccr_assessor=>assessment.

    "! An object that did not run stays "not used" only while every assessed referrer does: a
    "! referrer that is kept keeps the objects it refers to, along the whole chain.
    METHODS follow_referrers
      IMPORTING relations   TYPE zif_ccr_assessor=>object_relations
      CHANGING  assessments TYPE zif_ccr_assessor=>assessments.

    "! The first referrer of an object that is one of the assessed objects and not "not used".
    METHODS kept_referrer
      IMPORTING assessment    TYPE zif_ccr_assessor=>assessment
                relations     TYPE zif_ccr_assessor=>object_relations
                assessments   TYPE zif_ccr_assessor=>assessments
      RETURNING VALUE(result) TYPE zif_ccr_assessor=>object_relation.

    "! Proposal of each object; an object to retire names a referrer that goes with it.
    METHODS propose
      IMPORTING relations   TYPE zif_ccr_assessor=>object_relations
      CHANGING  assessments TYPE zif_ccr_assessor=>assessments.

    METHODS usage_state_of
      IMPORTING object_type   TYPE zif_ccr_level_rules=>object_type
                executions    TYPE zif_ccr_assessor=>execution_count
      RETURNING VALUE(result) TYPE zif_ccr_assessor=>usage_state_code.

    METHODS is_measured
      IMPORTING object_type   TYPE zif_ccr_level_rules=>object_type
      RETURNING VALUE(result) TYPE abap_bool.

    METHODS proposal_for
      IMPORTING level         TYPE zif_ccr_level_rules=>clean_core_level
                usage_state   TYPE zif_ccr_assessor=>usage_state_code
                retire_with   TYPE zif_ccr_assessor=>proposal_code
      RETURNING VALUE(result) TYPE zif_ccr_assessor=>proposal_code.

    "! RETIRE, or for an object that goes only with a larger one RETIRE WITH BDEF or ENHO.
    METHODS retire_proposal_of
      IMPORTING assessment    TYPE zif_ccr_assessor=>assessment
                relations     TYPE zif_ccr_assessor=>object_relations
      RETURNING VALUE(result) TYPE zif_ccr_assessor=>proposal_code.

    "! The first relation of an object that keeps it; initial when there is none.
    METHODS keeping_relation
      IMPORTING object_type   TYPE zif_ccr_level_rules=>object_type
                object_name   TYPE zif_ccr_level_rules=>object_name
                relations     TYPE zif_ccr_assessor=>object_relations
                usages        TYPE zif_ccr_assessor=>object_usages
      RETURNING VALUE(result) TYPE zif_ccr_assessor=>object_relation.

    "! Whether a relation keeps an object that did not run: the superclass ran, another pool of
    "! the behavior definition or another class of the enhancement ran, the class is an AMDP
    "! class, the function group is a maintenance dialog, or a referrer ran or cannot be judged.
    METHODS keeps
      IMPORTING relation      TYPE zif_ccr_assessor=>object_relation
                relations     TYPE zif_ccr_assessor=>object_relations
                usages        TYPE zif_ccr_assessor=>object_usages
      RETURNING VALUE(result) TYPE abap_bool.

    "! Whether another object with the same relation to the same target ran: another pool of a
    "! behavior definition, another class of an enhancement implementation.
    METHODS other_member_ran
      IMPORTING member        TYPE zif_ccr_assessor=>object_relation
                relations     TYPE zif_ccr_assessor=>object_relations
                usages        TYPE zif_ccr_assessor=>object_usages
      RETURNING VALUE(result) TYPE abap_bool.

    METHODS ran
      IMPORTING object_type   TYPE zif_ccr_level_rules=>object_type
                object_name   TYPE zif_ccr_level_rules=>object_name
                usages        TYPE zif_ccr_assessor=>object_usages
      RETURNING VALUE(result) TYPE abap_bool.

ENDCLASS.


CLASS zcl_ccr_assessor IMPLEMENTATION.

  METHOD zif_ccr_assessor~assess.
    LOOP AT object_levels REFERENCE INTO DATA(object_level).
      INSERT assessment_of( object_level = object_level->*
                            usages       = usages
                            relations    = relations ) INTO TABLE result.
    ENDLOOP.
    follow_referrers( EXPORTING relations   = relations
                      CHANGING  assessments = result ).
    propose( EXPORTING relations   = relations
             CHANGING  assessments = result ).
  ENDMETHOD.


  METHOD assessment_of.
    DATA(usage) = VALUE zif_ccr_assessor=>object_usage( usages[ object_type = object_level-object_type
                                                                object_name = object_level-object_name ]
                                                        OPTIONAL ).
    result = CORRESPONDING #( object_level ).
    result-debt_score  = object_level-findings_b * zif_ccr_assessor=>debt_weight-b
                       + object_level-findings_c * zif_ccr_assessor=>debt_weight-c
                       + object_level-findings_d * zif_ccr_assessor=>debt_weight-d.
    result-executions  = usage-executions.
    result-last_used   = usage-last_used.
    result-usage_state = usage_state_of( object_type = object_level-object_type
                                         executions  = usage-executions ).
    IF result-usage_state <> zif_ccr_assessor=>usage_state-not_used.
      RETURN.
    ENDIF.
    DATA(keeping) = keeping_relation( object_type = object_level-object_type
                                      object_name = object_level-object_name
                                      relations   = relations
                                      usages      = usages ).
    IF keeping IS NOT INITIAL.
      result-usage_state    = zif_ccr_assessor=>usage_state-unknown.
      result-related_by     = keeping-relation.
      result-related_object = keeping-target_name.
    ENDIF.
  ENDMETHOD.


  METHOD follow_referrers.
    DATA(changed) = abap_true.
    WHILE changed = abap_true.
      changed = abap_false.
      LOOP AT assessments REFERENCE INTO DATA(assessment)
           WHERE usage_state = zif_ccr_assessor=>usage_state-not_used.
        DATA(kept_by) = kept_referrer( assessment  = assessment->*
                                       relations   = relations
                                       assessments = assessments ).
        IF kept_by IS NOT INITIAL.
          assessment->usage_state    = zif_ccr_assessor=>usage_state-unknown.
          assessment->related_by     = kept_by-relation.
          assessment->related_object = kept_by-target_name.
          changed = abap_true.
        ENDIF.
      ENDLOOP.
    ENDWHILE.
  ENDMETHOD.


  METHOD kept_referrer.
    LOOP AT relations REFERENCE INTO DATA(relation)
         WHERE     object_type = assessment-object_type
               AND object_name = assessment-object_name
               AND relation    = zif_ccr_assessor=>relation-referrer.
      DATA(target) = VALUE zif_ccr_assessor=>assessment( assessments[ object_type = relation->target_type
                                                                      object_name = relation->target_name ]
                                                         OPTIONAL ).
      IF target IS NOT INITIAL AND target-usage_state <> zif_ccr_assessor=>usage_state-not_used.
        result = relation->*.
        RETURN.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.


  METHOD propose.
    LOOP AT assessments REFERENCE INTO DATA(assessment).
      IF assessment->usage_state = zif_ccr_assessor=>usage_state-not_used.
        DATA(referrer) = VALUE zif_ccr_assessor=>object_relation(
          relations[ object_type = assessment->object_type
                     object_name = assessment->object_name
                     relation    = zif_ccr_assessor=>relation-referrer ] OPTIONAL ).
        assessment->related_by     = referrer-relation.
        assessment->related_object = referrer-target_name.
      ENDIF.
      assessment->proposal = proposal_for( level       = assessment->level
                                           usage_state = assessment->usage_state
                                           retire_with = retire_proposal_of( assessment = assessment->*
                                                                             relations  = relations ) ).
    ENDLOOP.
  ENDMETHOD.


  METHOD zif_ccr_assessor~summarize.
    result = VALUE #( ( level = zif_ccr_level_rules=>level-a )
                      ( level = zif_ccr_level_rules=>level-b )
                      ( level = zif_ccr_level_rules=>level-c )
                      ( level = zif_ccr_level_rules=>level-d ) ).

    LOOP AT assessments REFERENCE INTO DATA(assessment).
      IF NOT line_exists( result[ level = assessment->level ] ).
        CONTINUE.
      ENDIF.
      DATA(line) = REF #( result[ level = assessment->level ] ).
      CASE assessment->usage_state.
        WHEN zif_ccr_assessor=>usage_state-used.
          line->used += 1.
        WHEN zif_ccr_assessor=>usage_state-not_used.
          line->not_used += 1.
        WHEN OTHERS.
          line->unknown += 1.
      ENDCASE.
      line->total += 1.
      line->debt_score += assessment->debt_score.
    ENDLOOP.
  ENDMETHOD.


  METHOD zif_ccr_assessor~clean_core_share.
    DATA(total) = REDUCE i( INIT sum = 0
                            FOR line IN summary
                            NEXT sum = sum + line-total ).
    IF total = 0.
      RETURN.
    ENDIF.
    DATA(clean) = REDUCE i( INIT sum = 0
                            FOR line IN summary
                            WHERE ( level = zif_ccr_level_rules=>level-a OR level = zif_ccr_level_rules=>level-b )
                            NEXT sum = sum + line-total ).
    result = clean * 100 / total.
  ENDMETHOD.


  METHOD usage_state_of.
    IF is_measured( object_type ) = abap_false.
      result = zif_ccr_assessor=>usage_state-unknown.
    ELSEIF executions > 0.
      result = zif_ccr_assessor=>usage_state-used.
    ELSE.
      result = zif_ccr_assessor=>usage_state-not_used.
    ENDIF.
  ENDMETHOD.


  METHOD is_measured.
    result = xsdbool(    object_type = measured_type-class
                      OR object_type = measured_type-function_group
                      OR object_type = measured_type-program ).
  ENDMETHOD.


  METHOD keeping_relation.
    LOOP AT relations REFERENCE INTO DATA(relation)
         WHERE object_type = object_type AND object_name = object_name.
      IF keeps( relation  = relation->*
                relations = relations
                usages    = usages ).
        result = relation->*.
        RETURN.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.


  METHOD keeps.
    CASE relation-relation.
      WHEN zif_ccr_assessor=>relation-superclass.
        result = ran( object_type = measured_type-class
                      object_name = relation-target_name
                      usages      = usages ).
      WHEN zif_ccr_assessor=>relation-behavior_definition OR zif_ccr_assessor=>relation-enhancement.
        result = other_member_ran( member    = relation
                                   relations = relations
                                   usages    = usages ).
      WHEN zif_ccr_assessor=>relation-amdp OR zif_ccr_assessor=>relation-maintenance.
        " database procedures run without a usage row; a maintenance dialog runs when someone
        " maintains its table, which may be once, at go-live, or in another system
        result = abap_true.
      WHEN zif_ccr_assessor=>relation-referrer.
        result = xsdbool( is_measured( relation-target_type ) = abap_false
                          OR ran( object_type = relation-target_type
                                  object_name = relation-target_name
                                  usages      = usages ) ).
    ENDCASE.
  ENDMETHOD.


  METHOD other_member_ran.
    LOOP AT relations REFERENCE INTO DATA(other)
         WHERE relation    = member-relation
           AND target_name = member-target_name.
      IF     other->object_name <> member-object_name
         AND ran( object_type = other->object_type
                  object_name = other->object_name
                  usages      = usages ).
        result = abap_true.
        RETURN.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.


  METHOD ran.
    DATA(usage) = VALUE zif_ccr_assessor=>object_usage( usages[ object_type = object_type
                                                                object_name = object_name ] OPTIONAL ).
    result = xsdbool( usage-executions > 0 ).
  ENDMETHOD.


  METHOD retire_proposal_of.
    IF line_exists( relations[ object_type = assessment-object_type
                               object_name = assessment-object_name
                               relation    = zif_ccr_assessor=>relation-behavior_definition ] ).
      result = zif_ccr_assessor=>proposal-retire_with_bdef.
    ELSEIF line_exists( relations[ object_type = assessment-object_type
                                   object_name = assessment-object_name
                                   relation    = zif_ccr_assessor=>relation-enhancement ] ).
      result = zif_ccr_assessor=>proposal-retire_with_enho.
    ELSE.
      result = zif_ccr_assessor=>proposal-retire.
    ENDIF.
  ENDMETHOD.


  METHOD proposal_for.
    IF usage_state = zif_ccr_assessor=>usage_state-not_used.
      result = retire_with.
      RETURN.
    ENDIF.

    result = SWITCH #( level
                       WHEN zif_ccr_level_rules=>level-c THEN zif_ccr_assessor=>proposal-remediate
                       WHEN zif_ccr_level_rules=>level-d THEN zif_ccr_assessor=>proposal-remediate_first
                       ELSE zif_ccr_assessor=>proposal-keep ).
  ENDMETHOD.

ENDCLASS.
