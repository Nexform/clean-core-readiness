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

    "! @parameter weights | Weight of a finding per level in the debt score; without it, or
    "!                     with all three zero, ZIF_CCR_ASSESSOR=>DEBT_WEIGHT
    METHODS constructor
      IMPORTING weights TYPE zif_ccr_level_rules=>debt_weights OPTIONAL.

  PRIVATE SECTION.
    DATA weights TYPE zif_ccr_level_rules=>debt_weights.

    "! Object types whose usage can be measured
    CONSTANTS: BEGIN OF measured_type,
                 class          TYPE zif_ccr_level_rules=>object_type VALUE 'CLAS',
                 function_group TYPE zif_ccr_level_rules=>object_type VALUE 'FUGR',
                 program        TYPE zif_ccr_level_rules=>object_type VALUE 'PROG',
               END OF measured_type.
    CONSTANTS behavior_type TYPE zif_ccr_level_rules=>object_type VALUE 'BDEF'.
    CONSTANTS view_type TYPE zif_ccr_level_rules=>object_type VALUE 'DDLS'.
    "! Namespace of an OData entry point for a binding without a namespace of its own
    CONSTANTS sap_namespace TYPE string VALUE `SAP`.

    "! Whether an object is in use, and its last use
    TYPES: BEGIN OF use,
             in_use    TYPE abap_bool,
             last_used TYPE d,
           END OF use.
    "! Why an object whose usage cannot be measured is in use: the reason, the object that uses
    "! it, and the last use of that object
    TYPES: BEGIN OF derivation,
             reason    TYPE zif_ccr_assessor=>relation_code,
             user_name TYPE zif_ccr_level_rules=>object_name,
             last_used TYPE d,
           END OF derivation.
    "! A relation that can make an object used (derived). INVERSE: the object is the target of
    "! the relation, the user its source - a behavior definition and its pools.
    TYPES: BEGIN OF derivation_rule,
             relation TYPE zif_ccr_assessor=>relation_code,
             inverse  TYPE abap_bool,
             reason   TYPE zif_ccr_assessor=>relation_code,
           END OF derivation_rule.
    TYPES derivation_rules TYPE STANDARD TABLE OF derivation_rule WITH EMPTY KEY.
    "! An object to retire with the label of its group: objects that refer to each other end up
    "! with the same label, the lowest of the group
    TYPES: BEGIN OF retire_member,
             object_type TYPE zif_ccr_level_rules=>object_type,
             object_name TYPE zif_ccr_level_rules=>object_name,
             label       TYPE i,
           END OF retire_member.
    TYPES retire_members TYPE SORTED TABLE OF retire_member WITH UNIQUE KEY object_type object_name.
    "! A label with the number of objects that carry it and the number of its cluster
    TYPES: BEGIN OF label_size,
             label   TYPE i,
             members TYPE i,
             cluster TYPE i,
           END OF label_size.
    TYPES label_sizes TYPE SORTED TABLE OF label_size WITH UNIQUE KEY label.

    "! Level and usage of one object; NOT USED unless a related object keeps it.
    METHODS assessment_of
      IMPORTING object_level  TYPE zif_ccr_classifier=>object_level
                usages        TYPE zif_ccr_assessor=>object_usages
                relations     TYPE zif_ccr_assessor=>object_relations
      RETURNING VALUE(result) TYPE zif_ccr_assessor=>assessment.

    "! An object whose usage cannot be measured is used (derived) when an object that uses it is
    "! in use, along the whole chain: a CDS view, then its behavior definition, then the CDS view
    "! the behavior definition projects, then the views that one reads. The relations hold the
    "! ENTITY relations already (WITH_ENTITIES).
    METHODS derive_usage
      IMPORTING relations   TYPE zif_ccr_assessor=>object_relations
                usages      TYPE zif_ccr_assessor=>object_usages
      CHANGING  assessments TYPE zif_ccr_assessor=>assessments.

    "! The relations that make an object used (derived), the strongest reason first: a call of
    "! the service, a pool or BAdI class that ran.
    METHODS derivation_order
      RETURNING VALUE(result) TYPE derivation_rules.

    "! Numbers the groups of objects that did not run and refer to each other.
    METHODS number_clusters
      IMPORTING relations   TYPE zif_ccr_assessor=>object_relations
      CHANGING  assessments TYPE zif_ccr_assessor=>assessments.

    "! The objects that did not run, each with a label of its own.
    METHODS retire_members_of
      IMPORTING assessments   TYPE zif_ccr_assessor=>assessments
      RETURNING VALUE(result) TYPE retire_members.

    "! Gives two members that refer to each other the lower of their labels, until no label
    "! changes: every group then carries the lowest label among its members.
    METHODS merge_labels
      IMPORTING relations TYPE zif_ccr_assessor=>object_relations
      CHANGING  members   TYPE retire_members.

    "! Lowers the labels of the two ends of a relation to the lower one.
    METHODS lower_labels
      IMPORTING relation TYPE zif_ccr_assessor=>object_relation
      CHANGING  members  TYPE retire_members
                changed  TYPE abap_bool.

    "! The labels with more than one member, numbered from 1 in the order of the labels.
    METHODS clusters_of
      IMPORTING members       TYPE retire_members
      RETURNING VALUE(result) TYPE label_sizes.

    "! Whether an object in state unknown can become used (derived), and by which rules: every
    "! object whose usage cannot be measured by all rules; an AMDP class only by the table
    "! function that calls it - its other code would have left a usage row.
    METHODS rules_for
      IMPORTING assessment    TYPE zif_ccr_assessor=>assessment
                rules         TYPE derivation_rules
                relations     TYPE zif_ccr_assessor=>object_relations
      RETURNING VALUE(result) TYPE derivation_rules.

    "! Gives the objects that stay usage unknown without a relation their reason: ASSOCIATION
    "! when a view in use points to them, LOCAL REFERRER when only local code refers to them,
    "! NO CONSUMER when no relation names them at all.
    METHODS explain_unknown
      IMPORTING relations   TYPE zif_ccr_assessor=>object_relations
                usages      TYPE zif_ccr_assessor=>object_usages
      CHANGING  assessments TYPE zif_ccr_assessor=>assessments.

    "! Code in a local package that refers to the object, if any.
    METHODS local_referrer_of
      IMPORTING assessment    TYPE zif_ccr_assessor=>assessment
                relations     TYPE zif_ccr_assessor=>object_relations
      RETURNING VALUE(result) TYPE zif_ccr_assessor=>object_relation.

    "! The first view in use that points to the object with an association.
    METHODS associating_view
      IMPORTING assessment    TYPE zif_ccr_assessor=>assessment
                relations     TYPE zif_ccr_assessor=>object_relations
                usages        TYPE zif_ccr_assessor=>object_usages
                assessments   TYPE zif_ccr_assessor=>assessments
      RETURNING VALUE(result) TYPE zif_ccr_level_rules=>object_name.

    "! Whether a relation names the object: as its source, or as the target of a relation that
    "! is read from the target (a behavior definition and its pools).
    METHODS has_relation
      IMPORTING assessment    TYPE zif_ccr_assessor=>assessment
                relations     TYPE zif_ccr_assessor=>object_relations
      RETURNING VALUE(result) TYPE abap_bool.

    "! The relations with ENTITY relations between each behavior definition and its root CDS
    "! view, which has the same name, both ways: when one is used, so is the other.
    METHODS with_entities
      IMPORTING relations     TYPE zif_ccr_assessor=>object_relations
                assessments   TYPE zif_ccr_assessor=>assessments
      RETURNING VALUE(result) TYPE zif_ccr_assessor=>object_relations.

    "! The first object in use that uses the object, by the order of the rules.
    METHODS derivation_of
      IMPORTING assessment    TYPE zif_ccr_assessor=>assessment
                rules         TYPE derivation_rules
                relations     TYPE zif_ccr_assessor=>object_relations
                usages        TYPE zif_ccr_assessor=>object_usages
                assessments   TYPE zif_ccr_assessor=>assessments
      RETURNING VALUE(result) TYPE derivation.

    "! The first target of a relation of the object that is in use.
    METHODS target_derivation
      IMPORTING assessment    TYPE zif_ccr_assessor=>assessment
                rule          TYPE derivation_rule
                relations     TYPE zif_ccr_assessor=>object_relations
                usages        TYPE zif_ccr_assessor=>object_usages
                assessments   TYPE zif_ccr_assessor=>assessments
      RETURNING VALUE(result) TYPE derivation.

    "! The first object in use with a relation to the object: a pool of a behavior definition.
    METHODS member_derivation
      IMPORTING assessment    TYPE zif_ccr_assessor=>assessment
                rule          TYPE derivation_rule
                relations     TYPE zif_ccr_assessor=>object_relations
                usages        TYPE zif_ccr_assessor=>object_usages
                assessments   TYPE zif_ccr_assessor=>assessments
      RETURNING VALUE(result) TYPE derivation.

    "! An object is in use when it ran or is assessed as used or used (derived).
    METHODS use_of
      IMPORTING object_type   TYPE zif_ccr_level_rules=>object_type
                object_name   TYPE zif_ccr_level_rules=>object_name
                usages        TYPE zif_ccr_assessor=>object_usages
                assessments   TYPE zif_ccr_assessor=>assessments
      RETURNING VALUE(result) TYPE use.

    "! /<namespace>/<binding> of a service binding, SAP as namespace for one without.
    METHODS service_path_of
      IMPORTING service_name  TYPE zif_ccr_level_rules=>object_name
      RETURNING VALUE(result) TYPE string.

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

    METHODS add_to_summary
      IMPORTING assessment TYPE zif_ccr_assessor=>assessment
      CHANGING  line       TYPE zif_ccr_assessor=>summary_line.

    "! The first step with an object: retire, delete procedures, use successors, remediate.
    METHODS next_step_of
      IMPORTING assessment    TYPE zif_ccr_assessor=>assessment
      RETURNING VALUE(result) TYPE zif_ccr_assessor=>next_step_code.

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

  METHOD constructor.
    me->weights = COND #( WHEN weights IS INITIAL THEN zif_ccr_assessor=>debt_weight ELSE weights ).
  ENDMETHOD.


  METHOD zif_ccr_assessor~applied_weights.
    result = weights.
  ENDMETHOD.


  METHOD zif_ccr_assessor~assess.
    LOOP AT object_levels REFERENCE INTO DATA(object_level).
      INSERT assessment_of( object_level = object_level->*
                            usages       = usages
                            relations    = relations ) INTO TABLE result.
    ENDLOOP.
    DATA(all_relations) = with_entities( relations   = relations
                                         assessments = result ).
    derive_usage( EXPORTING relations   = all_relations
                            usages      = usages
                  CHANGING  assessments = result ).
    follow_referrers( EXPORTING relations   = relations
                      CHANGING  assessments = result ).
    explain_unknown( EXPORTING relations   = all_relations
                               usages      = usages
                     CHANGING  assessments = result ).
    propose( EXPORTING relations   = relations
             CHANGING  assessments = result ).
    number_clusters( EXPORTING relations   = relations
                     CHANGING  assessments = result ).
    LOOP AT result REFERENCE INTO DATA(assessment).
      IF assessment->usage_state = zif_ccr_assessor=>usage_state-used.
        assessment->findings_never_ran = VALUE #( never_ran[ object_type = assessment->object_type
                                                             object_name = assessment->object_name ]-findings
                                                  OPTIONAL ).
      ENDIF.
      assessment->next_step = next_step_of( assessment->* ).
    ENDLOOP.
  ENDMETHOD.


  METHOD next_step_of.
    IF assessment-usage_state = zif_ccr_assessor=>usage_state-not_used.
      result = zif_ccr_assessor=>next_step-retire.
    ELSEIF assessment-level = zif_ccr_level_rules=>level-a.
      result = zif_ccr_assessor=>next_step-none.
    ELSEIF assessment-findings_never_ran > 0.
      " the cheapest fix: the finding goes with the procedure
      result = zif_ccr_assessor=>next_step-delete_procedure.
    ELSEIF assessment-findings_successor > 0.
      result = zif_ccr_assessor=>next_step-use_successor.
    ELSEIF assessment-level = zif_ccr_level_rules=>level-c OR assessment-level = zif_ccr_level_rules=>level-d.
      result = zif_ccr_assessor=>next_step-remediate.
    ELSE.
      result = zif_ccr_assessor=>next_step-none.
    ENDIF.
  ENDMETHOD.


  METHOD assessment_of.
    DATA(usage) = VALUE zif_ccr_assessor=>object_usage( usages[ object_type = object_level-object_type
                                                                object_name = object_level-object_name ]
                                                        OPTIONAL ).
    result = CORRESPONDING #( object_level ).
    result-debt_score  = object_level-findings_b * weights-b
                       + object_level-findings_c * weights-c
                       + object_level-findings_d * weights-d.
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


  METHOD derive_usage.
    DATA(rules) = derivation_order( ).
    DATA(changed) = abap_true.
    WHILE changed = abap_true.
      changed = abap_false.
      LOOP AT assessments REFERENCE INTO DATA(assessment)
           WHERE usage_state = zif_ccr_assessor=>usage_state-unknown.
        DATA(derivation) = derivation_of( assessment  = assessment->*
                                          rules       = rules_for( assessment = assessment->*
                                                                   rules      = rules
                                                                   relations  = relations )
                                          relations   = relations
                                          usages      = usages
                                          assessments = assessments ).
        IF derivation IS NOT INITIAL.
          assessment->usage_state    = zif_ccr_assessor=>usage_state-derived.
          assessment->related_by     = derivation-reason.
          assessment->related_object = derivation-user_name.
          assessment->last_used      = derivation-last_used.
          changed = abap_true.
        ENDIF.
      ENDLOOP.
    ENDWHILE.
  ENDMETHOD.


  METHOD derivation_order.
    result = VALUE #( ( relation = zif_ccr_assessor=>relation-service
                        reason   = zif_ccr_assessor=>relation-service )
                      ( relation = zif_ccr_assessor=>relation-behavior_definition
                        inverse  = abap_true
                        reason   = zif_ccr_assessor=>relation-behavior_pool )
                      ( relation = zif_ccr_assessor=>relation-enhancement
                        inverse  = abap_true
                        reason   = zif_ccr_assessor=>relation-badi_class )
                      ( relation = zif_ccr_assessor=>relation-entity
                        reason   = zif_ccr_assessor=>relation-entity )
                      ( relation = zif_ccr_assessor=>relation-cds
                        reason   = zif_ccr_assessor=>relation-cds )
                      ( relation = zif_ccr_assessor=>relation-implementation
                        reason   = zif_ccr_assessor=>relation-implementation )
                      ( relation = zif_ccr_assessor=>relation-referrer
                        reason   = zif_ccr_assessor=>relation-referrer ) ).
  ENDMETHOD.


  METHOD number_clusters.
    DATA(members) = retire_members_of( assessments ).
    merge_labels( EXPORTING relations = relations
                  CHANGING  members   = members ).
    DATA(clusters) = clusters_of( members ).
    LOOP AT members REFERENCE INTO DATA(member).
      DATA(cluster) = clusters[ label = member->label ]-cluster.
      IF cluster > 0.
        assessments[ object_type = member->object_type
                     object_name = member->object_name ]-retire_cluster = cluster.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.


  METHOD retire_members_of.
    LOOP AT assessments REFERENCE INTO DATA(assessment)
         WHERE usage_state = zif_ccr_assessor=>usage_state-not_used.
      INSERT VALUE #( object_type = assessment->object_type
                      object_name = assessment->object_name
                      label       = lines( result ) + 1 ) INTO TABLE result.
    ENDLOOP.
  ENDMETHOD.


  METHOD merge_labels.
    DATA(changed) = abap_true.
    WHILE changed = abap_true.
      changed = abap_false.
      LOOP AT relations REFERENCE INTO DATA(relation)
           WHERE relation = zif_ccr_assessor=>relation-referrer.
        lower_labels( EXPORTING relation = relation->*
                      CHANGING  members  = members
                                changed  = changed ).
      ENDLOOP.
    ENDWHILE.
  ENDMETHOD.


  METHOD lower_labels.
    IF    NOT line_exists( members[ object_type = relation-object_type
                                    object_name = relation-object_name ] )
       OR NOT line_exists( members[ object_type = relation-target_type
                                    object_name = relation-target_name ] ).
      RETURN.
    ENDIF.
    DATA(object) = REF #( members[ object_type = relation-object_type
                                   object_name = relation-object_name ] ).
    DATA(referrer) = REF #( members[ object_type = relation-target_type
                                     object_name = relation-target_name ] ).
    IF object->label = referrer->label.
      RETURN.
    ENDIF.
    DATA(lower) = nmin( val1 = object->label
                        val2 = referrer->label ).
    object->label   = lower.
    referrer->label = lower.
    changed = abap_true.
  ENDMETHOD.


  METHOD clusters_of.
    LOOP AT members REFERENCE INTO DATA(member).
      IF line_exists( result[ label = member->label ] ).
        DATA(size) = REF #( result[ label = member->label ] ).
        size->members += 1.
      ELSE.
        INSERT VALUE #( label   = member->label
                        members = 1 ) INTO TABLE result.
      ENDIF.
    ENDLOOP.
    DATA(number) = 0.
    LOOP AT result REFERENCE INTO size WHERE members > 1.
      number += 1.
      size->cluster = number.
    ENDLOOP.
  ENDMETHOD.


  METHOD rules_for.
    IF is_measured( assessment-object_type ) = abap_false.
      result = rules.
    ELSEIF line_exists( relations[ object_type = assessment-object_type
                                   object_name = assessment-object_name
                                   relation    = zif_ccr_assessor=>relation-amdp ] ).
      result = VALUE #( ( relation = zif_ccr_assessor=>relation-cds
                          reason   = zif_ccr_assessor=>relation-cds ) ).
    ENDIF.
  ENDMETHOD.


  METHOD explain_unknown.
    LOOP AT assessments REFERENCE INTO DATA(assessment)
         WHERE     usage_state = zif_ccr_assessor=>usage_state-unknown
               AND related_by IS INITIAL.
      DATA(pointing_view) = associating_view( assessment  = assessment->*
                                              relations   = relations
                                              usages      = usages
                                              assessments = assessments ).
      IF pointing_view IS NOT INITIAL.
        assessment->related_by     = zif_ccr_assessor=>relation-association.
        assessment->related_object = pointing_view.
        CONTINUE.
      ENDIF.
      DATA(local) = local_referrer_of( assessment = assessment->*
                                       relations  = relations ).
      IF local IS NOT INITIAL.
        assessment->related_by     = local-relation.
        assessment->related_object = local-target_name.
      ELSEIF has_relation( assessment = assessment->*
                           relations  = relations ) = abap_false.
        assessment->related_by = zif_ccr_assessor=>relation-no_consumer.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.


  METHOD local_referrer_of.
    result = VALUE #( relations[ object_type = assessment-object_type
                                 object_name = assessment-object_name
                                 relation    = zif_ccr_assessor=>relation-local_referrer ] OPTIONAL ).
  ENDMETHOD.


  METHOD associating_view.
    LOOP AT relations REFERENCE INTO DATA(relation)
         WHERE     object_type = assessment-object_type
               AND object_name = assessment-object_name
               AND relation    = zif_ccr_assessor=>relation-association.
      DATA(use) = use_of( object_type = relation->target_type
                          object_name = relation->target_name
                          usages      = usages
                          assessments = assessments ).
      IF use-in_use = abap_true.
        result = relation->target_name.
        RETURN.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.


  METHOD has_relation.
    IF line_exists( relations[ object_type = assessment-object_type
                               object_name = assessment-object_name ] ).
      result = abap_true.
      RETURN.
    ENDIF.
    " a behavior definition is named by its pools, an enhancement implementation by its classes
    LOOP AT relations TRANSPORTING NO FIELDS
         WHERE     target_type = assessment-object_type
               AND target_name = assessment-object_name
               AND (    relation = zif_ccr_assessor=>relation-behavior_definition
                     OR relation = zif_ccr_assessor=>relation-enhancement ).
      result = abap_true.
      RETURN.
    ENDLOOP.
  ENDMETHOD.


  METHOD with_entities.
    result = relations.
    LOOP AT assessments REFERENCE INTO DATA(definition) WHERE object_type = behavior_type.
      INSERT VALUE #( object_type = definition->object_type
                      object_name = definition->object_name
                      relation    = zif_ccr_assessor=>relation-entity
                      target_type = view_type
                      target_name = definition->object_name ) INTO TABLE result.
      INSERT VALUE #( object_type = view_type
                      object_name = definition->object_name
                      relation    = zif_ccr_assessor=>relation-entity
                      target_type = definition->object_type
                      target_name = definition->object_name ) INTO TABLE result.
    ENDLOOP.
  ENDMETHOD.


  METHOD derivation_of.
    LOOP AT rules REFERENCE INTO DATA(rule).
      result = COND #( WHEN rule->inverse = abap_true
                       THEN member_derivation( assessment  = assessment
                                               rule        = rule->*
                                               relations   = relations
                                               usages      = usages
                                               assessments = assessments )
                       ELSE target_derivation( assessment  = assessment
                                               rule        = rule->*
                                               relations   = relations
                                               usages      = usages
                                               assessments = assessments ) ).
      IF result IS NOT INITIAL.
        RETURN.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.


  METHOD target_derivation.
    LOOP AT relations REFERENCE INTO DATA(relation)
         WHERE     object_type = assessment-object_type
               AND object_name = assessment-object_name
               AND relation    = rule-relation.
      DATA(use) = use_of( object_type = relation->target_type
                          object_name = relation->target_name
                          usages      = usages
                          assessments = assessments ).
      IF use-in_use = abap_true.
        result = VALUE #( reason    = rule-reason
                          user_name = relation->target_name
                          last_used = use-last_used ).
        RETURN.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.


  METHOD member_derivation.
    LOOP AT relations REFERENCE INTO DATA(member)
         WHERE     relation    = rule-relation
               AND target_type = assessment-object_type
               AND target_name = assessment-object_name.
      DATA(use) = use_of( object_type = member->object_type
                          object_name = member->object_name
                          usages      = usages
                          assessments = assessments ).
      IF use-in_use = abap_true.
        result = VALUE #( reason    = rule-reason
                          user_name = member->object_name
                          last_used = use-last_used ).
        RETURN.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.


  METHOD use_of.
    DATA(usage) = VALUE zif_ccr_assessor=>object_usage( usages[ object_type = object_type
                                                                object_name = object_name ] OPTIONAL ).
    IF usage-executions > 0.
      result = VALUE #( in_use    = abap_true
                        last_used = usage-last_used ).
      RETURN.
    ENDIF.
    DATA(assessed) = VALUE zif_ccr_assessor=>assessment( assessments[ object_type = object_type
                                                                      object_name = object_name ] OPTIONAL ).
    IF    assessed-usage_state = zif_ccr_assessor=>usage_state-used
       OR assessed-usage_state = zif_ccr_assessor=>usage_state-derived.
      result = VALUE #( in_use    = abap_true
                        last_used = assessed-last_used ).
    ENDIF.
  ENDMETHOD.


  METHOD zif_ccr_assessor~service_usages.
    LOOP AT services REFERENCE INTO DATA(service).
      " the path followed by a slash matches inside the name and at its end
      DATA(path) = |{ service_path_of( service->object_name ) }/|.
      DATA(usage) = VALUE zif_ccr_assessor=>object_usage( object_type = service->object_type
                                                          object_name = service->object_name ).
      LOOP AT calls REFERENCE INTO DATA(call).
        IF |{ to_upper( CONV string( call->root_name ) ) }/| CS path.
          usage-executions += call->executions.
          usage-last_used = COND #( WHEN call->last_used > usage-last_used THEN call->last_used
                                    ELSE usage-last_used ).
        ENDIF.
      ENDLOOP.
      IF usage-executions > 0.
        INSERT usage INTO TABLE result.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.


  METHOD service_path_of.
    DATA namespace TYPE string.
    DATA binding TYPE string.

    DATA(name) = to_upper( condense( CONV string( service_name ) ) ).
    FIND PCRE `^/([^/]+)/(.+)$` IN name SUBMATCHES namespace binding.
    IF sy-subrc <> 0.
      namespace = sap_namespace.
      binding   = name.
    ENDIF.
    result = |/{ namespace }/{ binding }|.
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
        " idle code that goes with the object; else local code, which does not keep it
        DATA(referrer) = VALUE zif_ccr_assessor=>object_relation(
          relations[ object_type = assessment->object_type
                     object_name = assessment->object_name
                     relation    = zif_ccr_assessor=>relation-referrer ] OPTIONAL ).
        IF referrer IS INITIAL.
          referrer = local_referrer_of( assessment = assessment->*
                                        relations  = relations ).
        ENDIF.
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
      " the summary is a standard table without key: a line can be changed as a whole
      ASSIGN result[ level = assessment->level ] TO FIELD-SYMBOL(<line>).
      add_to_summary( EXPORTING assessment = assessment->*
                      CHANGING  line       = <line> ).
    ENDLOOP.
  ENDMETHOD.


  METHOD add_to_summary.
    CASE assessment-usage_state.
      WHEN zif_ccr_assessor=>usage_state-used.
        line-used += 1.
      WHEN zif_ccr_assessor=>usage_state-derived.
        line-used += 1.
        line-derived += 1.
      WHEN zif_ccr_assessor=>usage_state-not_used.
        line-not_used += 1.
      WHEN OTHERS.
        line-unknown += 1.
    ENDCASE.
    line-total += 1.
    line-debt_score += assessment-debt_score.
    line-potential  += assessment-potential_score.
  ENDMETHOD.


  METHOD zif_ccr_assessor~summarize_packages.
    LOOP AT assessments REFERENCE INTO DATA(assessment).
      DATA(package) = VALUE zif_ccr_classifier=>package_name(
        objects[ object_type = assessment->object_type
                 object_name = assessment->object_name ]-package OPTIONAL ).
      IF NOT line_exists( result[ package = package ] ).
        INSERT VALUE #( package = package ) INTO TABLE result.
      ENDIF.
      DATA(line) = REF #( result[ package = package ] ).
      line->objects         += 1.
      line->debt_score      += assessment->debt_score.
      line->potential_score += assessment->potential_score.
      line->clean    += COND i( WHEN    assessment->level = zif_ccr_level_rules=>level-a
                                     OR assessment->level = zif_ccr_level_rules=>level-b
                                THEN 1 ).
      line->unknown  += COND i( WHEN assessment->usage_state = zif_ccr_assessor=>usage_state-unknown THEN 1 ).
      line->not_used += COND i( WHEN assessment->usage_state = zif_ccr_assessor=>usage_state-not_used THEN 1 ).
      line->used     += COND i( WHEN    assessment->usage_state = zif_ccr_assessor=>usage_state-used
                                     OR assessment->usage_state = zif_ccr_assessor=>usage_state-derived
                                THEN 1 ).
    ENDLOOP.
    LOOP AT result REFERENCE INTO line.
      line->share = line->clean * 100 / line->objects.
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


  METHOD zif_ccr_assessor~unused_share.
    DATA(total) = REDUCE i( INIT sum = 0
                            FOR line IN summary
                            NEXT sum = sum + line-total ).
    IF total = 0.
      RETURN.
    ENDIF.
    DATA(not_used) = REDUCE i( INIT sum = 0
                               FOR line IN summary
                               NEXT sum = sum + line-not_used ).
    result = not_used * 100 / total.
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
