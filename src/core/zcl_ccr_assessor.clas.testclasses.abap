CLASS ltc_assessor DEFINITION FINAL FOR TESTING
  RISK LEVEL HARMLESS
  DURATION SHORT.

  PRIVATE SECTION.
    DATA cut TYPE REF TO zif_ccr_assessor.

    METHODS setup.

    "! Assesses one object and hands back its row.
    METHODS assessment_of
      IMPORTING object_type   TYPE zif_ccr_level_rules=>object_type
                level         TYPE zif_ccr_level_rules=>clean_core_level
                executions    TYPE zif_ccr_assessor=>execution_count
      RETURNING VALUE(result) TYPE zif_ccr_assessor=>assessment.

    METHODS when_used_level_b_then_keep FOR TESTING.
    METHODS when_used_level_c_then_remed FOR TESTING.
    METHODS when_used_level_d_then_first FOR TESTING.
    METHODS when_not_used_then_retire FOR TESTING.
    METHODS when_cds_view_then_no_retire FOR TESTING.
    METHODS when_used_then_usage_shown FOR TESTING.
    METHODS when_pool_not_used_then_bdef FOR TESTING.
    METHODS when_pool_used_then_level FOR TESTING.
    METHODS when_other_pool_ran_unknown FOR TESTING.
    METHODS when_no_pool_ran_then_bdef FOR TESTING.
    METHODS when_superclass_ran_unknown FOR TESTING.
    METHODS when_superclass_idle_retire FOR TESTING.
    METHODS when_referrer_ran_unknown FOR TESTING.
    METHODS when_referrer_idle_retire_both FOR TESTING.
    METHODS when_referrer_unmeasured_known FOR TESTING.
    METHODS when_referrer_unresolved_kept FOR TESTING.
    METHODS when_kept_referrer_keeps_chain FOR TESTING.
    METHODS when_amdp_class_then_unknown FOR TESTING.
    METHODS when_pool_referrer_ran_unknown FOR TESTING.
    METHODS when_used_then_no_referrer FOR TESTING.
    METHODS when_maintenance_then_unknown FOR TESTING.
    METHODS when_badi_class_idle_then_enho FOR TESTING.
    METHODS when_other_badi_class_ran FOR TESTING.
    METHODS when_summarized_then_counted FOR TESTING.
    METHODS when_findings_then_debt_score FOR TESTING.
    METHODS when_summarized_then_debt FOR TESTING.
    METHODS when_share_then_a_and_b FOR TESTING.
    METHODS when_no_objects_then_no_share FOR TESTING.
    METHODS when_weights_then_debt FOR TESTING.
    METHODS when_zero_weights_then_default FOR TESTING.
    METHODS when_not_used_then_unused FOR TESTING.
    METHODS when_no_object_then_four_lines FOR TESTING.

    "! Assesses one behavior pool and hands back its row.
    METHODS behavior_pool_assessment
      IMPORTING level         TYPE zif_ccr_level_rules=>clean_core_level
                executions    TYPE zif_ccr_assessor=>execution_count
      RETURNING VALUE(result) TYPE zif_ccr_assessor=>assessment.

    "! Assesses two behavior pools of one behavior definition, ZBP_IDLE that did not run and
    "! ZBP_OTHER, and hands back the row of ZBP_IDLE.
    METHODS idle_pool_assessment
      IMPORTING other_executions TYPE zif_ccr_assessor=>execution_count
      RETURNING VALUE(result)    TYPE zif_ccr_assessor=>assessment.

    "! Assesses ZCL_SUB that did not run and its superclass ZCL_SUPER, and hands back the row
    "! of ZCL_SUB.
    METHODS subclass_assessment
      IMPORTING superclass_executions TYPE zif_ccr_assessor=>execution_count
      RETURNING VALUE(result)         TYPE zif_ccr_assessor=>assessment.

    "! Assesses two BAdI implementation classes of one enhancement implementation, ZCL_BADI_IDLE
    "! that did not run and ZCL_BADI_OTHER, and hands back the row of ZCL_BADI_IDLE.
    METHODS badi_class_assessment
      IMPORTING other_executions TYPE zif_ccr_assessor=>execution_count
      RETURNING VALUE(result)    TYPE zif_ccr_assessor=>assessment.

    "! Assesses ZCL_IDLE, level C, that did not run and that ZREFERRER of the given type refers
    "! to, and hands back the row of ZCL_IDLE. ZREFERRER is not one of the assessed objects.
    METHODS referred_assessment
      IMPORTING referrer_type       TYPE zif_ccr_level_rules=>object_type
                referrer_executions TYPE zif_ccr_assessor=>execution_count
      RETURNING VALUE(result)       TYPE zif_ccr_assessor=>assessment.

ENDCLASS.


CLASS ltc_assessor IMPLEMENTATION.

  METHOD setup.
    cut = NEW zcl_ccr_assessor( ).
  ENDMETHOD.


  METHOD assessment_of.
    DATA(object_levels) = VALUE zif_ccr_classifier=>object_levels( ( object_type = object_type
                                                                     object_name = 'Z_ANY_OBJECT'
                                                                     level       = level ) ).
    DATA(usages) = COND zif_ccr_assessor=>object_usages(
      WHEN executions > 0
      THEN VALUE #( ( object_type = object_type
                      object_name = 'Z_ANY_OBJECT'
                      executions  = executions
                      last_used   = '20261125' ) ) ).

    DATA(assessments) = cut->assess( object_levels = object_levels
                                     usages        = usages ).

    result = assessments[ object_type = object_type
                          object_name = 'Z_ANY_OBJECT' ].
  ENDMETHOD.


  METHOD when_used_level_b_then_keep.
    " ACT
    DATA(assessment) = assessment_of( object_type = 'CLAS'
                                      level       = zif_ccr_level_rules=>level-b
                                      executions  = 12 ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = assessment-proposal
                                        exp = zif_ccr_assessor=>proposal-keep
                                        msg = `A used object at level B stays as it is` ).
  ENDMETHOD.


  METHOD when_used_level_c_then_remed.
    " ACT
    DATA(assessment) = assessment_of( object_type = 'PROG'
                                      level       = zif_ccr_level_rules=>level-c
                                      executions  = 1 ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = assessment-proposal
                                        exp = zif_ccr_assessor=>proposal-remediate
                                        msg = `A used object at level C is to be remediated` ).
  ENDMETHOD.


  METHOD when_used_level_d_then_first.
    " ACT
    DATA(assessment) = assessment_of( object_type = 'FUGR'
                                      level       = zif_ccr_level_rules=>level-d
                                      executions  = 3 ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = assessment-proposal
                                        exp = zif_ccr_assessor=>proposal-remediate_first
                                        msg = `A used object at level D is to be remediated first` ).
  ENDMETHOD.


  METHOD when_not_used_then_retire.
    " ACT
    DATA(assessment) = assessment_of( object_type = 'CLAS'
                                      level       = zif_ccr_level_rules=>level-d
                                      executions  = 0 ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = assessment-usage_state
                                        exp = zif_ccr_assessor=>usage_state-not_used
                                        msg = `A class without usage data did not run` ).
    cl_abap_unit_assert=>assert_equals( act = assessment-proposal
                                        exp = zif_ccr_assessor=>proposal-retire
                                        msg = `An object that did not run is retired, not remediated` ).
  ENDMETHOD.


  METHOD when_cds_view_then_no_retire.
    " ACT
    DATA(assessment) = assessment_of( object_type = 'DDLS'
                                      level       = zif_ccr_level_rules=>level-c
                                      executions  = 0 ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = assessment-usage_state
                                        exp = zif_ccr_assessor=>usage_state-unknown
                                        msg = `The usage of a CDS view cannot be measured` ).
    cl_abap_unit_assert=>assert_equals( act = assessment-proposal
                                        exp = zif_ccr_assessor=>proposal-remediate
                                        msg = `An object of unknown usage follows its level and is never retired` ).
  ENDMETHOD.


  METHOD when_used_then_usage_shown.
    " ACT
    DATA(assessment) = assessment_of( object_type = 'CLAS'
                                      level       = zif_ccr_level_rules=>level-a
                                      executions  = 250 ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = assessment-usage_state
                                        exp = zif_ccr_assessor=>usage_state-used
                                        msg = `A class with executions is used` ).
    cl_abap_unit_assert=>assert_equals( act = assessment-executions
                                        exp = CONV zif_ccr_assessor=>execution_count( 250 )
                                        msg = `The row shows how often the object ran` ).
    cl_abap_unit_assert=>assert_equals( act = assessment-last_used
                                        exp = CONV d( '20261125' )
                                        msg = `The row shows when the object ran last` ).
  ENDMETHOD.

  METHOD behavior_pool_assessment.
    DATA(object_levels) = VALUE zif_ccr_classifier=>object_levels( ( object_type = 'CLAS'
                                                                     object_name = 'ZBP_ANY_BEHAVIOR'
                                                                     level       = level ) ).
    DATA(usages) = COND zif_ccr_assessor=>object_usages(
      WHEN executions > 0
      THEN VALUE #( ( object_type = 'CLAS'
                      object_name = 'ZBP_ANY_BEHAVIOR'
                      executions  = executions
                      last_used   = '20261125' ) ) ).
    DATA(relations) = VALUE zif_ccr_assessor=>object_relations(
      ( object_type = 'CLAS'
        object_name = 'ZBP_ANY_BEHAVIOR'
        relation    = zif_ccr_assessor=>relation-behavior_definition
        target_name = 'ZI_ANY_BEHAVIOR' ) ).

    DATA(assessments) = cut->assess( object_levels = object_levels
                                     usages        = usages
                                     relations     = relations ).

    result = assessments[ object_type = 'CLAS'
                          object_name = 'ZBP_ANY_BEHAVIOR' ].
  ENDMETHOD.


  METHOD when_pool_not_used_then_bdef.
    " ACT
    DATA(assessment) = behavior_pool_assessment( level      = zif_ccr_level_rules=>level-c
                                                 executions = 0 ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = assessment-proposal
                                        exp = zif_ccr_assessor=>proposal-retire_with_bdef
                                        msg = `A behavior pool that did not run goes only with its BDEF` ).
  ENDMETHOD.


  METHOD when_pool_used_then_level.
    " ACT
    DATA(assessment) = behavior_pool_assessment( level      = zif_ccr_level_rules=>level-c
                                                 executions = 3 ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = assessment-proposal
                                        exp = zif_ccr_assessor=>proposal-remediate
                                        msg = `A behavior pool that ran follows its level like any class` ).
  ENDMETHOD.

  METHOD idle_pool_assessment.
    DATA(object_levels) = VALUE zif_ccr_classifier=>object_levels(
      ( object_type = 'CLAS' object_name = 'ZBP_IDLE'  level = zif_ccr_level_rules=>level-a )
      ( object_type = 'CLAS' object_name = 'ZBP_OTHER' level = zif_ccr_level_rules=>level-a ) ).
    DATA(usages) = COND zif_ccr_assessor=>object_usages(
      WHEN other_executions > 0
      THEN VALUE #( ( object_type = 'CLAS'
                      object_name = 'ZBP_OTHER'
                      executions  = other_executions
                      last_used   = '20261126' ) ) ).
    DATA(relations) = VALUE zif_ccr_assessor=>object_relations(
      relation    = zif_ccr_assessor=>relation-behavior_definition
      target_name = 'ZI_ROOT'
      ( object_type = 'CLAS' object_name = 'ZBP_IDLE' )
      ( object_type = 'CLAS' object_name = 'ZBP_OTHER' ) ).

    DATA(assessments) = cut->assess( object_levels = object_levels
                                     usages        = usages
                                     relations     = relations ).

    result = assessments[ object_type = 'CLAS'
                          object_name = 'ZBP_IDLE' ].
  ENDMETHOD.


  METHOD subclass_assessment.
    DATA(object_levels) = VALUE zif_ccr_classifier=>object_levels(
      ( object_type = 'CLAS' object_name = 'ZCL_SUB'   level = zif_ccr_level_rules=>level-a )
      ( object_type = 'CLAS' object_name = 'ZCL_SUPER' level = zif_ccr_level_rules=>level-a ) ).
    DATA(usages) = COND zif_ccr_assessor=>object_usages(
      WHEN superclass_executions > 0
      THEN VALUE #( ( object_type = 'CLAS'
                      object_name = 'ZCL_SUPER'
                      executions  = superclass_executions
                      last_used   = '20261117' ) ) ).
    DATA(relations) = VALUE zif_ccr_assessor=>object_relations(
      ( object_type = 'CLAS'
        object_name = 'ZCL_SUB'
        relation    = zif_ccr_assessor=>relation-superclass
        target_name = 'ZCL_SUPER' ) ).

    DATA(assessments) = cut->assess( object_levels = object_levels
                                     usages        = usages
                                     relations     = relations ).

    result = assessments[ object_type = 'CLAS'
                          object_name = 'ZCL_SUB' ].
  ENDMETHOD.


  METHOD when_other_pool_ran_unknown.
    " ACT
    DATA(assessment) = idle_pool_assessment( 4893 ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = assessment-usage_state
                                        exp = zif_ccr_assessor=>usage_state-unknown
                                        msg = `Another pool of the behavior definition ran: it is in use` ).
    cl_abap_unit_assert=>assert_equals( act = assessment-proposal
                                        exp = zif_ccr_assessor=>proposal-keep
                                        msg = `A pool of a behavior definition in use is not retired` ).
    cl_abap_unit_assert=>assert_equals( act = assessment-related_by
                                        exp = zif_ccr_assessor=>relation-behavior_definition
                                        msg = `The row says why the usage is unknown` ).
    cl_abap_unit_assert=>assert_equals( act = assessment-related_object
                                        exp = CONV zif_ccr_level_rules=>object_name( 'ZI_ROOT' )
                                        msg = `The row names the behavior definition` ).
  ENDMETHOD.


  METHOD when_no_pool_ran_then_bdef.
    " ACT
    DATA(assessment) = idle_pool_assessment( 0 ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = assessment-usage_state
                                        exp = zif_ccr_assessor=>usage_state-not_used
                                        msg = `No pool of the behavior definition ran` ).
    cl_abap_unit_assert=>assert_equals( act = assessment-proposal
                                        exp = zif_ccr_assessor=>proposal-retire_with_bdef
                                        msg = `The pool goes together with its behavior definition` ).
    cl_abap_unit_assert=>assert_initial( act = assessment-related_by
                                         msg = `Nothing related ran` ).
  ENDMETHOD.


  METHOD when_superclass_ran_unknown.
    " ACT
    DATA(assessment) = subclass_assessment( 1268 ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = assessment-usage_state
                                        exp = zif_ccr_assessor=>usage_state-unknown
                                        msg = `Inherited code ran: the subclass may be in use` ).
    cl_abap_unit_assert=>assert_equals( act = assessment-proposal
                                        exp = zif_ccr_assessor=>proposal-keep
                                        msg = `A class whose superclass ran is not retired` ).
    cl_abap_unit_assert=>assert_equals( act = assessment-related_object
                                        exp = CONV zif_ccr_level_rules=>object_name( 'ZCL_SUPER' )
                                        msg = `The row names the superclass` ).
  ENDMETHOD.


  METHOD when_superclass_idle_retire.
    " ACT
    DATA(assessment) = subclass_assessment( 0 ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = assessment-proposal
                                        exp = zif_ccr_assessor=>proposal-retire
                                        msg = `Neither the class nor its superclass ran` ).
  ENDMETHOD.


  METHOD referred_assessment.
    DATA(object_levels) = VALUE zif_ccr_classifier=>object_levels(
      ( object_type = 'CLAS' object_name = 'ZCL_IDLE' level = zif_ccr_level_rules=>level-c ) ).
    DATA(usages) = COND zif_ccr_assessor=>object_usages(
      WHEN referrer_executions > 0
      THEN VALUE #( ( object_type = referrer_type
                      object_name = 'ZREFERRER'
                      executions  = referrer_executions
                      last_used   = '20261126' ) ) ).
    DATA(relations) = VALUE zif_ccr_assessor=>object_relations(
      ( object_type = 'CLAS'
        object_name = 'ZCL_IDLE'
        relation    = zif_ccr_assessor=>relation-referrer
        target_type = referrer_type
        target_name = 'ZREFERRER' ) ).

    DATA(assessments) = cut->assess( object_levels = object_levels
                                     usages        = usages
                                     relations     = relations ).

    result = assessments[ object_type = 'CLAS'
                          object_name = 'ZCL_IDLE' ].
  ENDMETHOD.


  METHOD when_referrer_ran_unknown.
    " ACT
    DATA(assessment) = referred_assessment( referrer_type       = 'CLAS'
                                            referrer_executions = 82359 ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = assessment-usage_state
                                        exp = zif_ccr_assessor=>usage_state-unknown
                                        msg = `Code that ran refers to the object: it may run too` ).
    cl_abap_unit_assert=>assert_equals( act = assessment-proposal
                                        exp = zif_ccr_assessor=>proposal-remediate
                                        msg = `An object that code in use refers to follows its level` ).
    cl_abap_unit_assert=>assert_equals( act = assessment-related_by
                                        exp = zif_ccr_assessor=>relation-referrer
                                        msg = `The row says why the usage is unknown` ).
    cl_abap_unit_assert=>assert_equals( act = assessment-related_object
                                        exp = CONV zif_ccr_level_rules=>object_name( 'ZREFERRER' )
                                        msg = `The row names the referrer that ran` ).
  ENDMETHOD.


  METHOD when_referrer_idle_retire_both.
    " ACT
    DATA(assessment) = referred_assessment( referrer_type       = 'FUGR'
                                            referrer_executions = 0 ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = assessment-usage_state
                                        exp = zif_ccr_assessor=>usage_state-not_used
                                        msg = `Neither the object nor its referrer ran` ).
    cl_abap_unit_assert=>assert_equals( act = assessment-proposal
                                        exp = zif_ccr_assessor=>proposal-retire
                                        msg = `An object referred to only by idle code is retired` ).
    cl_abap_unit_assert=>assert_equals( act = assessment-related_object
                                        exp = CONV zif_ccr_level_rules=>object_name( 'ZREFERRER' )
                                        msg = `The row names the referrer that goes with it` ).
  ENDMETHOD.


  METHOD when_referrer_unmeasured_known.
    " ACT
    DATA(assessment) = referred_assessment( referrer_type       = 'INTF'
                                            referrer_executions = 0 ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = assessment-usage_state
                                        exp = zif_ccr_assessor=>usage_state-unknown
                                        msg = `The usage of an interface that refers to it cannot be measured` ).
    cl_abap_unit_assert=>assert_equals( act = assessment-proposal
                                        exp = zif_ccr_assessor=>proposal-remediate
                                        msg = `It is not retired` ).
  ENDMETHOD.


  METHOD when_referrer_unresolved_kept.
    " ACT
    DATA(assessment) = referred_assessment( referrer_type       = space
                                            referrer_executions = 0 ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = assessment-usage_state
                                        exp = zif_ccr_assessor=>usage_state-unknown
                                        msg = `A referrer of unknown type cannot be judged, so the object is kept` ).
  ENDMETHOD.


  METHOD when_kept_referrer_keeps_chain.
    " ARRANGE ZCL_A <- ZCL_B <- ZCL_C: only ZCL_C ran, and it is not one of the assessed objects
    DATA(object_levels) = VALUE zif_ccr_classifier=>object_levels(
      ( object_type = 'CLAS' object_name = 'ZCL_A' level = zif_ccr_level_rules=>level-a )
      ( object_type = 'CLAS' object_name = 'ZCL_B' level = zif_ccr_level_rules=>level-a ) ).
    DATA(usages) = VALUE zif_ccr_assessor=>object_usages(
      ( object_type = 'CLAS' object_name = 'ZCL_C' executions = 5 last_used = '20261120' ) ).
    DATA(relations) = VALUE zif_ccr_assessor=>object_relations(
      relation    = zif_ccr_assessor=>relation-referrer
      target_type = 'CLAS'
      ( object_type = 'CLAS' object_name = 'ZCL_A' target_name = 'ZCL_B' )
      ( object_type = 'CLAS' object_name = 'ZCL_B' target_name = 'ZCL_C' ) ).

    " ACT
    DATA(assessments) = cut->assess( object_levels = object_levels
                                     usages        = usages
                                     relations     = relations ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = assessments[ object_name = 'ZCL_B' ]-usage_state
                                        exp = zif_ccr_assessor=>usage_state-unknown
                                        msg = `ZCL_C ran and refers to ZCL_B` ).
    cl_abap_unit_assert=>assert_equals( act = assessments[ object_name = 'ZCL_A' ]-usage_state
                                        exp = zif_ccr_assessor=>usage_state-unknown
                                        msg = `ZCL_B is kept, so ZCL_A that it refers to is kept too` ).
    cl_abap_unit_assert=>assert_equals( act = assessments[ object_name = 'ZCL_A' ]-related_object
                                        exp = CONV zif_ccr_level_rules=>object_name( 'ZCL_B' )
                                        msg = `The row names the referrer that keeps it` ).
  ENDMETHOD.


  METHOD when_amdp_class_then_unknown.
    " ARRANGE
    DATA(object_levels) = VALUE zif_ccr_classifier=>object_levels(
      ( object_type = 'CLAS' object_name = 'ZCL_AMDP' level = zif_ccr_level_rules=>level-a ) ).
    DATA(relations) = VALUE zif_ccr_assessor=>object_relations(
      ( object_type = 'CLAS'
        object_name = 'ZCL_AMDP'
        relation    = zif_ccr_assessor=>relation-amdp
        target_type = 'INTF'
        target_name = 'IF_AMDP_MARKER_HDB' ) ).

    " ACT
    DATA(assessments) = cut->assess( object_levels = object_levels
                                     usages        = VALUE #( )
                                     relations     = relations ).
    DATA(assessment) = assessments[ object_name = 'ZCL_AMDP' ].

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = assessment-usage_state
                                        exp = zif_ccr_assessor=>usage_state-unknown
                                        msg = `Database procedures do not show in the usage data` ).
    cl_abap_unit_assert=>assert_equals( act = assessment-proposal
                                        exp = zif_ccr_assessor=>proposal-keep
                                        msg = `An AMDP class without usage data is not retired` ).
    cl_abap_unit_assert=>assert_equals( act = assessment-related_by
                                        exp = zif_ccr_assessor=>relation-amdp
                                        msg = `The row says why the usage is unknown` ).
  ENDMETHOD.


  METHOD when_pool_referrer_ran_unknown.
    " ARRANGE the only pool of its behavior definition, and code that ran refers to the definition
    DATA(object_levels) = VALUE zif_ccr_classifier=>object_levels(
      ( object_type = 'CLAS' object_name = 'ZBP_ONLY' level = zif_ccr_level_rules=>level-a ) ).
    DATA(usages) = VALUE zif_ccr_assessor=>object_usages(
      ( object_type = 'CLAS' object_name = 'ZCL_EML_USER' executions = 7 last_used = '20261101' ) ).
    DATA(relations) = VALUE zif_ccr_assessor=>object_relations(
      object_type = 'CLAS'
      object_name = 'ZBP_ONLY'
      ( relation = zif_ccr_assessor=>relation-behavior_definition target_type = 'BDEF' target_name = 'ZI_ROOT' )
      ( relation = zif_ccr_assessor=>relation-referrer target_type = 'CLAS' target_name = 'ZCL_EML_USER' ) ).

    " ACT
    DATA(assessments) = cut->assess( object_levels = object_levels
                                     usages        = usages
                                     relations     = relations ).
    DATA(assessment) = assessments[ object_name = 'ZBP_ONLY' ].

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = assessment-proposal
                                        exp = zif_ccr_assessor=>proposal-keep
                                        msg = `A behavior definition that used code refers to is not retired` ).
    cl_abap_unit_assert=>assert_equals( act = assessment-related_object
                                        exp = CONV zif_ccr_level_rules=>object_name( 'ZCL_EML_USER' )
                                        msg = `The row names the referrer that ran` ).
  ENDMETHOD.


  METHOD when_used_then_no_referrer.
    " ARRANGE
    DATA(object_levels) = VALUE zif_ccr_classifier=>object_levels(
      ( object_type = 'PROG' object_name = 'ZREPORT' level = zif_ccr_level_rules=>level-b ) ).
    DATA(usages) = VALUE zif_ccr_assessor=>object_usages(
      ( object_type = 'PROG' object_name = 'ZREPORT' executions = 2 last_used = '20261001' ) ).
    DATA(relations) = VALUE zif_ccr_assessor=>object_relations(
      ( object_type = 'PROG'
        object_name = 'ZREPORT'
        relation    = zif_ccr_assessor=>relation-referrer
        target_type = 'PROG'
        target_name = 'ZIDLE_CALLER' ) ).

    " ACT
    DATA(assessments) = cut->assess( object_levels = object_levels
                                     usages        = usages
                                     relations     = relations ).
    DATA(assessment) = assessments[ object_name = 'ZREPORT' ].

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = assessment-usage_state
                                        exp = zif_ccr_assessor=>usage_state-used
                                        msg = `An object that ran is used, whoever refers to it` ).
    cl_abap_unit_assert=>assert_initial( act = assessment-related_by
                                         msg = `A used object names no related object` ).
  ENDMETHOD.


  METHOD when_maintenance_then_unknown.
    " ARRANGE the function group of the maintenance dialog of ZTABLE; nobody maintained it
    DATA(object_levels) = VALUE zif_ccr_classifier=>object_levels(
      ( object_type = 'FUGR' object_name = 'ZTABLE_MAINT' level = zif_ccr_level_rules=>level-a ) ).
    DATA(relations) = VALUE zif_ccr_assessor=>object_relations(
      ( object_type = 'FUGR'
        object_name = 'ZTABLE_MAINT'
        relation    = zif_ccr_assessor=>relation-maintenance
        target_type = 'TABL'
        target_name = 'ZTABLE' ) ).

    " ACT
    DATA(assessments) = cut->assess( object_levels = object_levels
                                     usages        = VALUE #( )
                                     relations     = relations ).
    DATA(assessment) = assessments[ object_name = 'ZTABLE_MAINT' ].

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = assessment-usage_state
                                        exp = zif_ccr_assessor=>usage_state-unknown
                                        msg = `A maintenance dialog runs only when someone maintains its table` ).
    cl_abap_unit_assert=>assert_equals( act = assessment-proposal
                                        exp = zif_ccr_assessor=>proposal-keep
                                        msg = `A maintenance dialog is not retired` ).
    cl_abap_unit_assert=>assert_equals( act = assessment-related_object
                                        exp = CONV zif_ccr_level_rules=>object_name( 'ZTABLE' )
                                        msg = `The row names the table` ).
  ENDMETHOD.


  METHOD badi_class_assessment.
    DATA(object_levels) = VALUE zif_ccr_classifier=>object_levels(
      ( object_type = 'CLAS' object_name = 'ZCL_BADI_IDLE'  level = zif_ccr_level_rules=>level-b )
      ( object_type = 'CLAS' object_name = 'ZCL_BADI_OTHER' level = zif_ccr_level_rules=>level-a ) ).
    DATA(usages) = COND zif_ccr_assessor=>object_usages(
      WHEN other_executions > 0
      THEN VALUE #( ( object_type = 'CLAS'
                      object_name = 'ZCL_BADI_OTHER'
                      executions  = other_executions
                      last_used   = '20261126' ) ) ).
    DATA(relations) = VALUE zif_ccr_assessor=>object_relations(
      relation    = zif_ccr_assessor=>relation-enhancement
      target_type = 'ENHO'
      target_name = 'ZEI_ANY_BADI'
      ( object_type = 'CLAS' object_name = 'ZCL_BADI_IDLE' )
      ( object_type = 'CLAS' object_name = 'ZCL_BADI_OTHER' ) ).

    DATA(assessments) = cut->assess( object_levels = object_levels
                                     usages        = usages
                                     relations     = relations ).

    result = assessments[ object_type = 'CLAS'
                          object_name = 'ZCL_BADI_IDLE' ].
  ENDMETHOD.


  METHOD when_badi_class_idle_then_enho.
    " ACT
    DATA(assessment) = badi_class_assessment( 0 ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = assessment-proposal
                                        exp = zif_ccr_assessor=>proposal-retire_with_enho
                                        msg = `A BAdI class that did not run goes only with its enhancement` ).
  ENDMETHOD.


  METHOD when_other_badi_class_ran.
    " ACT
    DATA(assessment) = badi_class_assessment( 12 ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = assessment-usage_state
                                        exp = zif_ccr_assessor=>usage_state-unknown
                                        msg = `Another class of the enhancement ran: it is in use` ).
    cl_abap_unit_assert=>assert_equals( act = assessment-related_by
                                        exp = zif_ccr_assessor=>relation-enhancement
                                        msg = `The row names the enhancement as reason` ).
  ENDMETHOD.


  METHOD when_summarized_then_counted.
    " ARRANGE
    DATA(used) = zif_ccr_assessor=>usage_state-used.
    DATA(idle) = zif_ccr_assessor=>usage_state-not_used.
    DATA(unknown) = zif_ccr_assessor=>usage_state-unknown.
    DATA(assessments) = VALUE zif_ccr_assessor=>assessments(
      ( object_type = 'CLAS' object_name = 'ZCL_A_USED' level = 'A' usage_state = used )
      ( object_type = 'CLAS' object_name = 'ZCL_C_IDLE' level = 'C' usage_state = idle )
      ( object_type = 'CLAS' object_name = 'ZCL_C_USED' level = 'C' usage_state = used )
      ( object_type = 'DDLS' object_name = 'ZI_C_VIEW'  level = 'C' usage_state = unknown ) ).

    " ACT
    DATA(summary) = cut->summarize( assessments ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals(
      act = summary[ level = zif_ccr_level_rules=>level-c ]
      exp = VALUE zif_ccr_assessor=>summary_line( level    = zif_ccr_level_rules=>level-c
                                                  used     = 1
                                                  unknown  = 1
                                                  not_used = 1
                                                  total    = 3 )
      msg = `Level C counts one object per usage state` ).
    cl_abap_unit_assert=>assert_equals( act = summary[ level = zif_ccr_level_rules=>level-a ]-used
                                        exp = 1
                                        msg = `Level A counts its used object` ).
  ENDMETHOD.


  METHOD when_no_object_then_four_lines.
    " ACT
    DATA(summary) = cut->summarize( VALUE #( ) ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = lines( summary )
                                        exp = 4
                                        msg = `The summary has a line for each level, also without objects` ).
    cl_abap_unit_assert=>assert_equals( act = summary[ 4 ]-level
                                        exp = zif_ccr_level_rules=>level-d
                                        msg = `The levels follow from A to D` ).
  ENDMETHOD.

  METHOD when_findings_then_debt_score.
    " ARRANGE one finding at B, two at C, one at D
    DATA(object_levels) = VALUE zif_ccr_classifier=>object_levels(
      ( object_type = 'CLAS' object_name = 'ZCL_DEBT' level = zif_ccr_level_rules=>level-d
        findings_b = 1 findings_c = 2 findings_d = 1 ) ).

    " ACT
    DATA(assessments) = cut->assess( object_levels = object_levels
                                     usages        = VALUE #( ) ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = assessments[ object_name = 'ZCL_DEBT' ]-debt_score
                                        exp = 17
                                        msg = `1 x 1 + 2 x 3 + 1 x 10` ).
  ENDMETHOD.


  METHOD when_summarized_then_debt.
    " ARRANGE
    DATA(assessments) = VALUE zif_ccr_assessor=>assessments(
      ( object_type = 'CLAS' object_name = 'ZCL_C1' level = 'C' debt_score = 6 )
      ( object_type = 'CLAS' object_name = 'ZCL_C2' level = 'C' debt_score = 3 ) ).

    " ACT
    DATA(summary) = cut->summarize( assessments ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = summary[ level = zif_ccr_level_rules=>level-c ]-debt_score
                                        exp = 9
                                        msg = `The debt of a level is the sum of its objects` ).
  ENDMETHOD.


  METHOD when_share_then_a_and_b.
    " ARRANGE 6 objects at A, 2 at B, 1 at C, 1 at D
    DATA(summary) = VALUE zif_ccr_assessor=>summary( ( level = 'A' total = 6 )
                                                     ( level = 'B' total = 2 )
                                                     ( level = 'C' total = 1 )
                                                     ( level = 'D' total = 1 ) ).

    " ACT
    DATA(share) = cut->clean_core_share( summary ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = share
                                        exp = CONV zif_ccr_assessor=>share_percent( 80 )
                                        msg = `8 of 10 objects are at level A or B` ).
  ENDMETHOD.


  METHOD when_no_objects_then_no_share.
    " ACT
    DATA(share) = cut->clean_core_share( cut->summarize( VALUE #( ) ) ).

    " ASSERT
    cl_abap_unit_assert=>assert_initial( act = share
                                         msg = `Without objects there is no share, and no division by zero` ).
    cl_abap_unit_assert=>assert_initial( act = cut->unused_share( cut->summarize( VALUE #( ) ) )
                                         msg = `The same for the unused share` ).
  ENDMETHOD.


  METHOD when_weights_then_debt.
    " ARRANGE one finding at B, two at C, one at D; weights 2, 5 and 20
    cut = NEW zcl_ccr_assessor( VALUE #( b = 2 c = 5 d = 20 ) ).
    DATA(object_levels) = VALUE zif_ccr_classifier=>object_levels(
      ( object_type = 'CLAS' object_name = 'ZCL_DEBT' level = zif_ccr_level_rules=>level-d
        findings_b = 1 findings_c = 2 findings_d = 1 ) ).

    " ACT
    DATA(assessments) = cut->assess( object_levels = object_levels
                                     usages        = VALUE #( ) ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = assessments[ object_name = 'ZCL_DEBT' ]-debt_score
                                        exp = 32
                                        msg = `1 x 2 + 2 x 5 + 1 x 20` ).
    cl_abap_unit_assert=>assert_equals( act = cut->applied_weights( )
                                        exp = VALUE zif_ccr_level_rules=>debt_weights( b = 2 c = 5 d = 20 )
                                        msg = `The assessor names the weights it uses` ).
  ENDMETHOD.


  METHOD when_zero_weights_then_default.
    " ARRANGE no weight at all, as a scope without weights has it
    cut = NEW zcl_ccr_assessor( VALUE #( ) ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = cut->applied_weights( )
                                        exp = VALUE zif_ccr_level_rules=>debt_weights( b = 1 c = 3 d = 10 )
                                        msg = `All three zero stands for the default weights` ).
  ENDMETHOD.


  METHOD when_not_used_then_unused.
    " ARRANGE 10 objects; 2 did not run, the usage of 3 is unknown
    DATA(summary) = VALUE zif_ccr_assessor=>summary( ( level = 'A' total = 6 used = 4 unknown = 2 )
                                                     ( level = 'C' total = 4 used = 1 unknown = 1 not_used = 2 ) ).

    " ACT
    DATA(share) = cut->unused_share( summary ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = share
                                        exp = CONV zif_ccr_assessor=>share_percent( 20 )
                                        msg = `2 of 10 objects did not run; unknown is not unused` ).
  ENDMETHOD.

ENDCLASS.


"! Used (derived): objects whose usage cannot be measured, used by an object that is in use.
CLASS ltc_derived_usage DEFINITION FINAL FOR TESTING
  RISK LEVEL HARMLESS
  DURATION SHORT.

  PRIVATE SECTION.
    DATA cut TYPE REF TO zif_ccr_assessor.

    METHODS setup.

    METHODS when_service_called_derived FOR TESTING.
    METHODS when_service_idle_unknown FOR TESTING.
    METHODS when_pool_ran_then_bdef_used FOR TESTING.
    METHODS when_badi_class_ran_enho_used FOR TESTING.
    METHODS when_implemented_then_used FOR TESTING.
    METHODS when_referrer_ran_then_used FOR TESTING.
    METHODS when_referrer_idle_unknown FOR TESTING.
    METHODS when_projection_then_chain FOR TESTING.
    METHODS when_derived_then_counted FOR TESTING.
    METHODS when_v4_call_then_binding FOR TESTING.
    METHODS when_v2_call_then_binding FOR TESTING.
    METHODS when_other_binding_no_usage FOR TESTING.

    "! Assesses ZI_VIEW, level C, exposed in ZUI_VIEW_O4, and hands back its row.
    METHODS exposed_view_assessment
      IMPORTING binding_executions TYPE zif_ccr_assessor=>execution_count
      RETURNING VALUE(result)      TYPE zif_ccr_assessor=>assessment.

ENDCLASS.


CLASS ltc_derived_usage IMPLEMENTATION.

  METHOD setup.
    cut = NEW zcl_ccr_assessor( ).
  ENDMETHOD.


  METHOD exposed_view_assessment.
    DATA(object_levels) = VALUE zif_ccr_classifier=>object_levels(
      ( object_type = 'DDLS' object_name = 'ZI_VIEW' level = zif_ccr_level_rules=>level-c ) ).
    DATA(usages) = COND zif_ccr_assessor=>object_usages(
      WHEN binding_executions > 0
      THEN VALUE #( ( object_type = 'SRVB'
                      object_name = 'ZUI_VIEW_O4'
                      executions  = binding_executions
                      last_used   = '20261126' ) ) ).
    DATA(relations) = VALUE zif_ccr_assessor=>object_relations(
      ( object_type = 'DDLS'
        object_name = 'ZI_VIEW'
        relation    = zif_ccr_assessor=>relation-service
        target_type = 'SRVB'
        target_name = 'ZUI_VIEW_O4' ) ).
    DATA(assessed) = cut->assess( object_levels = object_levels
                                  usages        = usages
                                  relations     = relations ).
    result = assessed[ object_name = 'ZI_VIEW' ].
  ENDMETHOD.


  METHOD when_service_called_derived.
    " ACT
    DATA(assessment) = exposed_view_assessment( 12 ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = assessment-usage_state
                                        exp = zif_ccr_assessor=>usage_state-derived
                                        msg = `A CDS view exposed in a service that was called is used` ).
    cl_abap_unit_assert=>assert_equals( act = assessment-related_by
                                        exp = zif_ccr_assessor=>relation-service
                                        msg = `The reason is the service` ).
    cl_abap_unit_assert=>assert_equals( act = assessment-related_object
                                        exp = 'ZUI_VIEW_O4'
                                        msg = `The row names the binding` ).
    cl_abap_unit_assert=>assert_equals( act = assessment-last_used
                                        exp = '20261126'
                                        msg = `Last use of the binding` ).
    cl_abap_unit_assert=>assert_equals( act = assessment-proposal
                                        exp = zif_ccr_assessor=>proposal-remediate
                                        msg = `Used at level C: remediate` ).
  ENDMETHOD.


  METHOD when_service_idle_unknown.
    " ACT
    DATA(assessment) = exposed_view_assessment( 0 ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = assessment-usage_state
                                        exp = zif_ccr_assessor=>usage_state-unknown
                                        msg = `No call: the usage of the view stays unknown` ).
    cl_abap_unit_assert=>assert_initial( act = assessment-related_by
                                         msg = `No reason without a call` ).
  ENDMETHOD.


  METHOD when_pool_ran_then_bdef_used.
    " ARRANGE a behavior definition with two pools, one of them ran
    DATA(object_levels) = VALUE zif_ccr_classifier=>object_levels(
      ( object_type = 'BDEF' object_name = 'ZI_ROOT' level = zif_ccr_level_rules=>level-a )
      ( object_type = 'CLAS' object_name = 'ZBP_IDLE' level = zif_ccr_level_rules=>level-a )
      ( object_type = 'CLAS' object_name = 'ZBP_RAN' level = zif_ccr_level_rules=>level-a ) ).
    DATA(usages) = VALUE zif_ccr_assessor=>object_usages(
      ( object_type = 'CLAS' object_name = 'ZBP_RAN' executions = 5 last_used = '20261120' ) ).
    DATA(relations) = VALUE zif_ccr_assessor=>object_relations(
      ( object_type = 'CLAS' object_name = 'ZBP_IDLE'
        relation = zif_ccr_assessor=>relation-behavior_definition target_type = 'BDEF' target_name = 'ZI_ROOT' )
      ( object_type = 'CLAS' object_name = 'ZBP_RAN'
        relation = zif_ccr_assessor=>relation-behavior_definition target_type = 'BDEF' target_name = 'ZI_ROOT' ) ).

    " ACT
    DATA(assessed) = cut->assess( object_levels = object_levels
                                  usages        = usages
                                  relations     = relations ).
    DATA(assessment) = assessed[ object_type = 'BDEF' object_name = 'ZI_ROOT' ].

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = assessment-usage_state
                                        exp = zif_ccr_assessor=>usage_state-derived
                                        msg = `A behavior definition with a pool that ran is used` ).
    cl_abap_unit_assert=>assert_equals( act = assessment-related_by
                                        exp = zif_ccr_assessor=>relation-behavior_pool
                                        msg = `The reason is the pool` ).
    cl_abap_unit_assert=>assert_equals( act = assessment-related_object
                                        exp = 'ZBP_RAN'
                                        msg = `The pool that ran, not the idle one` ).
  ENDMETHOD.


  METHOD when_badi_class_ran_enho_used.
    " ARRANGE
    DATA(object_levels) = VALUE zif_ccr_classifier=>object_levels(
      ( object_type = 'ENHO' object_name = 'ZEI_BADI' level = zif_ccr_level_rules=>level-b ) ).
    DATA(usages) = VALUE zif_ccr_assessor=>object_usages(
      ( object_type = 'CLAS' object_name = 'ZCL_BADI' executions = 3 last_used = '20261101' ) ).
    DATA(relations) = VALUE zif_ccr_assessor=>object_relations(
      ( object_type = 'CLAS' object_name = 'ZCL_BADI'
        relation = zif_ccr_assessor=>relation-enhancement target_type = 'ENHO' target_name = 'ZEI_BADI' ) ).

    " ACT
    DATA(assessed) = cut->assess( object_levels = object_levels
                                  usages        = usages
                                  relations     = relations ).
    DATA(assessment) = assessed[ object_name = 'ZEI_BADI' ].

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = assessment-related_by
                                        exp = zif_ccr_assessor=>relation-badi_class
                                        msg = `An enhancement implementation whose class ran is used` ).
    cl_abap_unit_assert=>assert_equals( act = assessment-usage_state
                                        exp = zif_ccr_assessor=>usage_state-derived
                                        msg = `Used (derived)` ).
  ENDMETHOD.


  METHOD when_implemented_then_used.
    " ARRANGE an interface, implemented by an idle class and by a class outside the scope that ran
    DATA(object_levels) = VALUE zif_ccr_classifier=>object_levels(
      ( object_type = 'INTF' object_name = 'ZIF_PORT' level = zif_ccr_level_rules=>level-a )
      ( object_type = 'CLAS' object_name = 'ZCL_IDLE' level = zif_ccr_level_rules=>level-a ) ).
    DATA(usages) = VALUE zif_ccr_assessor=>object_usages(
      ( object_type = 'CLAS' object_name = 'ZCL_ELSEWHERE' executions = 9 last_used = '20261128' ) ).
    DATA(relations) = VALUE zif_ccr_assessor=>object_relations(
      ( object_type = 'INTF' object_name = 'ZIF_PORT'
        relation = zif_ccr_assessor=>relation-implementation target_type = 'CLAS' target_name = 'ZCL_IDLE' )
      ( object_type = 'INTF' object_name = 'ZIF_PORT'
        relation = zif_ccr_assessor=>relation-implementation target_type = 'CLAS' target_name = 'ZCL_ELSEWHERE' ) ).

    " ACT
    DATA(assessed) = cut->assess( object_levels = object_levels
                                  usages        = usages
                                  relations     = relations ).
    DATA(assessment) = assessed[ object_name = 'ZIF_PORT' ].

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = assessment-related_object
                                        exp = 'ZCL_ELSEWHERE'
                                        msg = `The implementing class that ran` ).
    cl_abap_unit_assert=>assert_equals( act = assessment-related_by
                                        exp = zif_ccr_assessor=>relation-implementation
                                        msg = `The reason is the implementation` ).
  ENDMETHOD.


  METHOD when_referrer_ran_then_used.
    " ARRANGE a CDS view read by a class that ran
    DATA(object_levels) = VALUE zif_ccr_classifier=>object_levels(
      ( object_type = 'DDLS' object_name = 'ZI_READ' level = zif_ccr_level_rules=>level-b )
      ( object_type = 'CLAS' object_name = 'ZCL_READER' level = zif_ccr_level_rules=>level-b ) ).
    DATA(usages) = VALUE zif_ccr_assessor=>object_usages(
      ( object_type = 'CLAS' object_name = 'ZCL_READER' executions = 1 last_used = '20261010' ) ).
    DATA(relations) = VALUE zif_ccr_assessor=>object_relations(
      ( object_type = 'DDLS' object_name = 'ZI_READ'
        relation = zif_ccr_assessor=>relation-referrer target_type = 'CLAS' target_name = 'ZCL_READER' ) ).

    " ACT
    DATA(assessed) = cut->assess( object_levels = object_levels
                                  usages        = usages
                                  relations     = relations ).
    DATA(assessment) = assessed[ object_name = 'ZI_READ' ].

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = assessment-usage_state
                                        exp = zif_ccr_assessor=>usage_state-derived
                                        msg = `A CDS view read by code that ran is used` ).
    cl_abap_unit_assert=>assert_equals( act = assessment-last_used
                                        exp = '20261010'
                                        msg = `Last use of the reader` ).
  ENDMETHOD.


  METHOD when_referrer_idle_unknown.
    " ARRANGE a CDS view read only by a class that did not run
    DATA(object_levels) = VALUE zif_ccr_classifier=>object_levels(
      ( object_type = 'DDLS' object_name = 'ZI_READ' level = zif_ccr_level_rules=>level-b )
      ( object_type = 'CLAS' object_name = 'ZCL_READER' level = zif_ccr_level_rules=>level-b ) ).
    DATA(relations) = VALUE zif_ccr_assessor=>object_relations(
      ( object_type = 'DDLS' object_name = 'ZI_READ'
        relation = zif_ccr_assessor=>relation-referrer target_type = 'CLAS' target_name = 'ZCL_READER' ) ).

    " ACT
    DATA(assessed) = cut->assess( object_levels = object_levels
                                  usages        = VALUE #( )
                                  relations     = relations ).
    DATA(assessment) = assessed[ object_name = 'ZI_READ' ].

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = assessment-usage_state
                                        exp = zif_ccr_assessor=>usage_state-unknown
                                        msg = `A reader that did not run says nothing: still unknown, never retire` ).
  ENDMETHOD.


  METHOD when_projection_then_chain.
    " ARRANGE the service exposes the projection ZC_ROOT; its behavior definition refers to the
    " base behavior ZI_ROOT, whose root view has the same name
    DATA(object_levels) = VALUE zif_ccr_classifier=>object_levels(
      ( object_type = 'DDLS' object_name = 'ZC_ROOT' level = zif_ccr_level_rules=>level-a )
      ( object_type = 'BDEF' object_name = 'ZC_ROOT' level = zif_ccr_level_rules=>level-a )
      ( object_type = 'BDEF' object_name = 'ZI_ROOT' level = zif_ccr_level_rules=>level-a )
      ( object_type = 'DDLS' object_name = 'ZI_ROOT' level = zif_ccr_level_rules=>level-a ) ).
    DATA(usages) = VALUE zif_ccr_assessor=>object_usages(
      ( object_type = 'SRVB' object_name = 'ZUI_ROOT_O4' executions = 2 last_used = '20261127' ) ).
    DATA(relations) = VALUE zif_ccr_assessor=>object_relations(
      ( object_type = 'BDEF' object_name = 'ZI_ROOT'
        relation = zif_ccr_assessor=>relation-referrer target_type = 'BDEF' target_name = 'ZC_ROOT' )
      ( object_type = 'DDLS' object_name = 'ZC_ROOT'
        relation = zif_ccr_assessor=>relation-service target_type = 'SRVB' target_name = 'ZUI_ROOT_O4' ) ).

    " ACT
    DATA(assessments) = cut->assess( object_levels = object_levels
                                     usages        = usages
                                     relations     = relations ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = assessments[ object_type = 'BDEF' object_name = 'ZC_ROOT' ]-related_by
                                        exp = zif_ccr_assessor=>relation-entity
                                        msg = `The projection behavior is used through its view` ).
    cl_abap_unit_assert=>assert_equals( act = assessments[ object_type = 'BDEF' object_name = 'ZI_ROOT' ]-related_by
                                        exp = zif_ccr_assessor=>relation-referrer
                                        msg = `The base behavior through the projection behavior` ).
    cl_abap_unit_assert=>assert_equals( act = assessments[ object_type = 'DDLS' object_name = 'ZI_ROOT' ]-usage_state
                                        exp = zif_ccr_assessor=>usage_state-derived
                                        msg = `The base view through its behavior definition` ).
  ENDMETHOD.


  METHOD when_derived_then_counted.
    " ARRANGE
    DATA(assessments) = VALUE zif_ccr_assessor=>assessments(
      ( object_type = 'CLAS' object_name = 'ZCL_RAN' level = 'A' usage_state = zif_ccr_assessor=>usage_state-used )
      ( object_type = 'DDLS' object_name = 'ZI_VIEW' level = 'A'
        usage_state = zif_ccr_assessor=>usage_state-derived ) ).

    " ACT
    DATA(summary) = cut->summarize( assessments ).
    DATA(line) = summary[ level = zif_ccr_level_rules=>level-a ].

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = line-used
                                        exp = 2
                                        msg = `Used counts measured and derived` ).
    cl_abap_unit_assert=>assert_equals( act = line-derived
                                        exp = 1
                                        msg = `Derived is the part of used that is derived` ).
  ENDMETHOD.


  METHOD when_v4_call_then_binding.
    " ARRANGE two repositories of one OData V4 binding with a namespace
    DATA(calls) = VALUE zif_ccr_assessor=>service_calls(
      ( root_type  = '4' root_name = '/SAP/OPU/ODATA4/ACME/UI_ORDERS_O4/SRVD'
        executions = 10  last_used = '20261120' )
      ( root_type  = '4' root_name = '/SAP/OPU/ODATA4/ACME/UI_ORDERS_O4/SRVD_F4'
        executions = 2   last_used = '20261125' ) ).

    " ACT
    DATA(usages) = cut->service_usages(
      services = VALUE #( ( object_type = 'SRVB' object_name = '/ACME/UI_ORDERS_O4' ) )
      calls    = calls ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = usages[ object_name = '/ACME/UI_ORDERS_O4' ]-executions
                                        exp = 12
                                        msg = `The calls of all repositories` ).
    cl_abap_unit_assert=>assert_equals( act = usages[ object_name = '/ACME/UI_ORDERS_O4' ]-last_used
                                        exp = '20261125'
                                        msg = `The last call` ).
  ENDMETHOD.


  METHOD when_v2_call_then_binding.
    " ARRANGE an OData V2 binding without a namespace
    DATA(calls) = VALUE zif_ccr_assessor=>service_calls(
      ( root_type = 'O' root_name = '/SAP/ZUI_ORDERS_O2/0001' executions = 4 last_used = '20261118' ) ).

    " ACT
    DATA(usages) = cut->service_usages( services = VALUE #( ( object_type = 'SRVB' object_name = 'ZUI_ORDERS_O2' ) )
                                        calls    = calls ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = usages[ object_name = 'ZUI_ORDERS_O2' ]-executions
                                        exp = 4
                                        msg = `A binding without a namespace is under /SAP/` ).
  ENDMETHOD.


  METHOD when_other_binding_no_usage.
    " ARRANGE a binding whose name starts the name of another one
    DATA(calls) = VALUE zif_ccr_assessor=>service_calls(
      ( root_type = 'O' root_name = '/SAP/ZUI_ORDERS_O2/0001' executions = 4 last_used = '20261118' ) ).

    " ACT
    DATA(usages) = cut->service_usages( services = VALUE #( ( object_type = 'SRVB' object_name = 'ZUI_ORDERS' ) )
                                        calls    = calls ).

    " ASSERT
    cl_abap_unit_assert=>assert_initial( act = usages
                                         msg = `ZUI_ORDERS is not ZUI_ORDERS_O2` ).
  ENDMETHOD.

ENDCLASS.


"! The next step with an object and the worklist figures behind it.
CLASS ltc_next_step DEFINITION FINAL FOR TESTING
  RISK LEVEL HARMLESS
  DURATION SHORT.

  PRIVATE SECTION.
    DATA cut TYPE REF TO zif_ccr_assessor.

    METHODS setup.

    "! Assesses one object of the given type and hands back its row; ZOBJECT ran when
    "! EXECUTIONS > 0 and has NEVER_RAN findings in procedures that never ran.
    METHODS assessment_of
      IMPORTING object_type   TYPE zif_ccr_level_rules=>object_type DEFAULT 'CLAS'
                object_level  TYPE zif_ccr_classifier=>object_level
                executions    TYPE zif_ccr_assessor=>execution_count
                never_ran     TYPE i DEFAULT 0
      RETURNING VALUE(result) TYPE zif_ccr_assessor=>assessment.

    METHODS when_not_used_then_retire FOR TESTING.
    METHODS when_never_ran_then_delete FOR TESTING.
    METHODS when_successor_then_use_it FOR TESTING.
    METHODS when_level_d_then_remediate FOR TESTING.
    METHODS when_level_a_then_none FOR TESTING.
    METHODS when_unknown_then_no_never_ran FOR TESTING.
    METHODS when_summarized_then_potential FOR TESTING.

ENDCLASS.


CLASS ltc_next_step IMPLEMENTATION.

  METHOD setup.
    cut = NEW zcl_ccr_assessor( ).
  ENDMETHOD.


  METHOD assessment_of.
    DATA(level_row) = object_level.
    level_row-object_type = object_type.
    level_row-object_name = 'ZOBJECT'.
    DATA(usages) = COND zif_ccr_assessor=>object_usages(
      WHEN executions > 0 THEN VALUE #( ( object_type = object_type
                                          object_name = 'ZOBJECT'
                                          executions  = executions ) ) ).
    DATA(assessments) = cut->assess( object_levels = VALUE #( ( level_row ) )
                                     usages        = usages
                                     never_ran     = VALUE #( ( object_type = object_type
                                                                object_name = 'ZOBJECT'
                                                                findings    = never_ran ) ) ).
    result = assessments[ object_name = 'ZOBJECT' ].
  ENDMETHOD.


  METHOD when_not_used_then_retire.
    " ACT
    DATA(assessment) = assessment_of( object_level = VALUE #( level = 'C' findings_c = 1 findings_successor = 1 )
                                      executions   = 0 ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = assessment-next_step
                                        exp = zif_ccr_assessor=>next_step-retire
                                        msg = `An object that is not used goes, whatever its findings` ).
  ENDMETHOD.


  METHOD when_never_ran_then_delete.
    " ACT
    DATA(assessment) = assessment_of( object_level = VALUE #( level = 'C' findings_c = 3 findings_successor = 1 )
                                      executions   = 10
                                      never_ran    = 2 ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = assessment-next_step
                                        exp = zif_ccr_assessor=>next_step-delete_procedure
                                        msg = `Deleting a procedure that never ran comes first` ).
    cl_abap_unit_assert=>assert_equals( act = assessment-findings_never_ran
                                        exp = 2
                                        msg = `The findings in procedures that never ran` ).
  ENDMETHOD.


  METHOD when_successor_then_use_it.
    " ACT
    DATA(assessment) = assessment_of( object_level = VALUE #( level = 'C' findings_c = 1
                                                              findings_successor = 1 potential_score = 3 )
                                      executions   = 10 ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = assessment-next_step
                                        exp = zif_ccr_assessor=>next_step-use_successor
                                        msg = `SAP names a successor` ).
    cl_abap_unit_assert=>assert_equals( act = assessment-potential_score
                                        exp = 3
                                        msg = `The potential score comes from the classifier` ).
  ENDMETHOD.


  METHOD when_level_d_then_remediate.
    " ACT
    DATA(assessment) = assessment_of( object_level = VALUE #( level = 'D' findings_d = 1 )
                                      executions   = 10 ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = assessment-next_step
                                        exp = zif_ccr_assessor=>next_step-remediate
                                        msg = `Level D without a successor` ).
  ENDMETHOD.


  METHOD when_level_a_then_none.
    " ACT
    DATA(assessment) = assessment_of( object_level = VALUE #( level = 'A' )
                                      executions   = 10 ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = assessment-next_step
                                        exp = zif_ccr_assessor=>next_step-none
                                        msg = `Nothing to do at level A` ).
  ENDMETHOD.


  METHOD when_unknown_then_no_never_ran.
    " ACT a CDS view cannot be measured: "never ran" says nothing
    DATA(assessment) = assessment_of( object_type  = 'DDLS'
                                      object_level = VALUE #( level = 'C' findings_c = 1 )
                                      executions   = 0
                                      never_ran    = 1 ).

    " ASSERT
    cl_abap_unit_assert=>assert_initial( act = assessment-findings_never_ran
                                         msg = `Only objects that ran` ).
    cl_abap_unit_assert=>assert_equals( act = assessment-next_step
                                        exp = zif_ccr_assessor=>next_step-remediate
                                        msg = `Usage unknown at level C: remediate` ).
  ENDMETHOD.


  METHOD when_summarized_then_potential.
    " ARRANGE
    DATA(assessments) = VALUE zif_ccr_assessor=>assessments(
      ( object_type = 'CLAS' object_name = 'ZCL_1' level = 'C' potential_score = 3 )
      ( object_type = 'CLAS' object_name = 'ZCL_2' level = 'C' potential_score = 10 ) ).

    " ACT
    DATA(summary) = cut->summarize( assessments ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = summary[ level = zif_ccr_level_rules=>level-c ]-potential
                                        exp = 13
                                        msg = `The potential of a level is the sum of its objects` ).
  ENDMETHOD.

ENDCLASS.


"! A service binding ZUI_ORDER_O4 that was called exposes ZC_ORDER. ZC_ORDER reads ZI_ORDER,
"! ZI_ORDER reads ZR_ORDER and points to ZI_CUSTOMER. ZI_LONELY has no relation.
CLASS ltc_view_stack DEFINITION FINAL FOR TESTING
  RISK LEVEL HARMLESS
  DURATION SHORT.

  PRIVATE SECTION.
    DATA cut TYPE REF TO zif_ccr_assessor.
    DATA object_levels TYPE zif_ccr_classifier=>object_levels.
    DATA usages TYPE zif_ccr_assessor=>object_usages.
    DATA relations TYPE zif_ccr_assessor=>object_relations.

    METHODS setup.

    METHODS relate
      IMPORTING object   TYPE zif_ccr_level_rules=>object_name
                relation TYPE zif_ccr_assessor=>relation_code
                target   TYPE zif_ccr_level_rules=>object_name.

    METHODS assessed
      IMPORTING object_name   TYPE zif_ccr_level_rules=>object_name
      RETURNING VALUE(result) TYPE zif_ccr_assessor=>assessment.

    METHODS when_read_by_used_view_derived FOR TESTING.
    METHODS when_stack_then_all_derived FOR TESTING.
    METHODS when_reader_idle_then_unknown FOR TESTING.
    METHODS when_service_and_view_service FOR TESTING.
    METHODS when_only_association_unknown FOR TESTING.
    METHODS when_assoc_idle_then_no_reason FOR TESTING.
    METHODS when_no_relation_no_consumer FOR TESTING.
    METHODS when_enho_has_class_then_named FOR TESTING.
    METHODS when_class_idle_not_marked FOR TESTING.
    METHODS when_function_used_amdp_used FOR TESTING.
    METHODS when_function_idle_amdp_kept FOR TESTING.
    METHODS when_amdp_referrer_ran_unknown FOR TESTING.

ENDCLASS.


CLASS ltc_view_stack IMPLEMENTATION.

  METHOD setup.
    cut = NEW zcl_ccr_assessor( ).
    object_levels = VALUE #( ( object_type = 'DDLS' object_name = 'ZC_ORDER' level = zif_ccr_level_rules=>level-a )
                             ( object_type = 'DDLS' object_name = 'ZI_CUSTOMER' level = zif_ccr_level_rules=>level-a )
                             ( object_type = 'DDLS' object_name = 'ZI_LONELY' level = zif_ccr_level_rules=>level-a )
                             ( object_type = 'DDLS' object_name = 'ZI_ORDER' level = zif_ccr_level_rules=>level-c )
                             ( object_type = 'DDLS' object_name = 'ZR_ORDER' level = zif_ccr_level_rules=>level-a ) ).
    usages = VALUE #( ( object_type = 'SRVB' object_name = 'ZUI_ORDER_O4' executions = 12 last_used = '20261126' ) ).
    INSERT VALUE #( object_type = 'DDLS' object_name = 'ZC_ORDER' relation = zif_ccr_assessor=>relation-service
                    target_type = 'SRVB' target_name = 'ZUI_ORDER_O4' ) INTO TABLE relations.
    relate( object = 'ZI_ORDER' relation = zif_ccr_assessor=>relation-cds target = 'ZC_ORDER' ).
    relate( object = 'ZR_ORDER' relation = zif_ccr_assessor=>relation-cds target = 'ZI_ORDER' ).
    relate( object = 'ZI_CUSTOMER' relation = zif_ccr_assessor=>relation-association target = 'ZI_ORDER' ).
  ENDMETHOD.


  METHOD relate.
    INSERT VALUE #( object_type = 'DDLS'
                    object_name = object
                    relation    = relation
                    target_type = 'DDLS'
                    target_name = target ) INTO TABLE relations.
  ENDMETHOD.


  METHOD assessed.
    DATA(assessments) = cut->assess( object_levels = object_levels
                                     usages        = usages
                                     relations     = relations ).
    result = assessments[ object_name = object_name ].
  ENDMETHOD.


  METHOD when_read_by_used_view_derived.
    " ACT
    DATA(view) = assessed( 'ZI_ORDER' ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = view-usage_state
                                        exp = zif_ccr_assessor=>usage_state-derived
                                        msg = `A view in use reads the view` ).
    cl_abap_unit_assert=>assert_equals( act = view-related_by
                                        exp = zif_ccr_assessor=>relation-cds
                                        msg = `The reason is CDS` ).
    cl_abap_unit_assert=>assert_equals( act = view-related_object
                                        exp = 'ZC_ORDER'
                                        msg = `The row names the view that reads it` ).
    cl_abap_unit_assert=>assert_equals( act = view-last_used
                                        exp = '20261126'
                                        msg = `Last use comes down the stack from the service` ).
    cl_abap_unit_assert=>assert_equals( act = view-proposal
                                        exp = zif_ccr_assessor=>proposal-remediate
                                        msg = `In use at level C: remediate` ).
  ENDMETHOD.


  METHOD when_stack_then_all_derived.
    " ACT
    DATA(base_view) = assessed( 'ZR_ORDER' ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = base_view-usage_state
                                        exp = zif_ccr_assessor=>usage_state-derived
                                        msg = `Service, projection, interface view, base view: the whole stack` ).
    cl_abap_unit_assert=>assert_equals( act = base_view-related_object
                                        exp = 'ZI_ORDER'
                                        msg = `Each view names the one above it` ).
  ENDMETHOD.


  METHOD when_reader_idle_then_unknown.
    " ARRANGE the service was never called
    CLEAR usages.

    " ACT
    DATA(view) = assessed( 'ZI_ORDER' ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = view-usage_state
                                        exp = zif_ccr_assessor=>usage_state-unknown
                                        msg = `Read by a view that is not in use: still unknown` ).
    cl_abap_unit_assert=>assert_initial( act = view-related_by
                                         msg = `It has a consumer, so no marker` ).
  ENDMETHOD.


  METHOD when_service_and_view_service.
    " ARRANGE ZI_ORDER is exposed itself too
    INSERT VALUE #( object_type = 'DDLS' object_name = 'ZI_ORDER' relation = zif_ccr_assessor=>relation-service
                    target_type = 'SRVB' target_name = 'ZUI_ORDER_O4' ) INTO TABLE relations.

    " ACT
    DATA(view) = assessed( 'ZI_ORDER' ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = view-related_by
                                        exp = zif_ccr_assessor=>relation-service
                                        msg = `A called service is the stronger reason` ).
  ENDMETHOD.


  METHOD when_only_association_unknown.
    " ACT
    DATA(target) = assessed( 'ZI_CUSTOMER' ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = target-usage_state
                                        exp = zif_ccr_assessor=>usage_state-unknown
                                        msg = `An association is read only when a consumer follows it` ).
    cl_abap_unit_assert=>assert_equals( act = target-related_by
                                        exp = zif_ccr_assessor=>relation-association
                                        msg = `The row gives the reason` ).
    cl_abap_unit_assert=>assert_equals( act = target-related_object
                                        exp = 'ZI_ORDER'
                                        msg = `The row names the view in use that points to it` ).
    cl_abap_unit_assert=>assert_equals( act = target-proposal
                                        exp = zif_ccr_assessor=>proposal-keep
                                        msg = `Unknown is never Retire` ).
  ENDMETHOD.


  METHOD when_assoc_idle_then_no_reason.
    " ARRANGE the service was never called, so the view that points to ZI_CUSTOMER is not in use
    CLEAR usages.

    " ACT
    DATA(target) = assessed( 'ZI_CUSTOMER' ).

    " ASSERT
    cl_abap_unit_assert=>assert_initial( act = target-related_by
                                         msg = `Named by a view that is not in use: neither reason nor marker` ).
  ENDMETHOD.


  METHOD when_no_relation_no_consumer.
    " ACT
    DATA(lonely) = assessed( 'ZI_LONELY' ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = lonely-usage_state
                                        exp = zif_ccr_assessor=>usage_state-unknown
                                        msg = `Not measured, so not Retire` ).
    cl_abap_unit_assert=>assert_equals( act = lonely-related_by
                                        exp = zif_ccr_assessor=>relation-no_consumer
                                        msg = `Nothing names the view: the first to review` ).
    cl_abap_unit_assert=>assert_initial( act = lonely-related_object
                                         msg = `No object to name` ).
  ENDMETHOD.


  METHOD when_enho_has_class_then_named.
    " ARRANGE an enhancement implementation whose BAdI class did not run
    object_levels = VALUE #( ( object_type = 'CLAS' object_name = 'ZCL_BADI' level = zif_ccr_level_rules=>level-a )
                             ( object_type = 'ENHO' object_name = 'ZEI_ORDER' level = zif_ccr_level_rules=>level-a ) ).
    relations = VALUE #( ( object_type = 'CLAS' object_name = 'ZCL_BADI'
                           relation = zif_ccr_assessor=>relation-enhancement
                           target_type = 'ENHO' target_name = 'ZEI_ORDER' ) ).

    " ACT
    DATA(enhancement) = assessed( 'ZEI_ORDER' ).

    " ASSERT
    cl_abap_unit_assert=>assert_initial( act = enhancement-related_by
                                         msg = `Its BAdI class names the enhancement implementation: no marker` ).
  ENDMETHOD.


  METHOD when_class_idle_not_marked.
    " ARRANGE a class without usage row and without relation
    object_levels = VALUE #( ( object_type = 'CLAS' object_name = 'ZCL_IDLE' level = zif_ccr_level_rules=>level-a ) ).

    " ACT
    DATA(idle) = assessed( 'ZCL_IDLE' ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = idle-usage_state
                                        exp = zif_ccr_assessor=>usage_state-not_used
                                        msg = `Measured and did not run` ).
    cl_abap_unit_assert=>assert_initial( act = idle-related_by
                                         msg = `The marker is for objects whose usage cannot be measured` ).
  ENDMETHOD.


  METHOD when_function_used_amdp_used.
    " ARRANGE ZI_ORDER reads a table function, implemented in an AMDP class without usage row
    INSERT VALUE #( object_type = 'DDLS' object_name = 'ZTF_ORDER' level = zif_ccr_level_rules=>level-a )
           INTO TABLE object_levels.
    INSERT VALUE #( object_type = 'CLAS' object_name = 'ZCL_ORDER_AMDP' level = zif_ccr_level_rules=>level-c )
           INTO TABLE object_levels.
    relate( object = 'ZTF_ORDER' relation = zif_ccr_assessor=>relation-cds target = 'ZI_ORDER' ).
    INSERT VALUE #( object_type = 'CLAS' object_name = 'ZCL_ORDER_AMDP' relation = zif_ccr_assessor=>relation-amdp
                    target_type = 'INTF' target_name = 'IF_AMDP_MARKER_HDB' ) INTO TABLE relations.
    INSERT VALUE #( object_type = 'CLAS' object_name = 'ZCL_ORDER_AMDP' relation = zif_ccr_assessor=>relation-cds
                    target_type = 'DDLS' target_name = 'ZTF_ORDER' ) INTO TABLE relations.

    " ACT
    DATA(amdp_class) = assessed( 'ZCL_ORDER_AMDP' ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = amdp_class-usage_state
                                        exp = zif_ccr_assessor=>usage_state-derived
                                        msg = `The table function is in use, so its database procedure runs` ).
    cl_abap_unit_assert=>assert_equals( act = amdp_class-related_by
                                        exp = zif_ccr_assessor=>relation-cds
                                        msg = `The reason is CDS` ).
    cl_abap_unit_assert=>assert_equals( act = amdp_class-related_object
                                        exp = 'ZTF_ORDER'
                                        msg = `The row names the table function` ).
    cl_abap_unit_assert=>assert_equals( act = amdp_class-proposal
                                        exp = zif_ccr_assessor=>proposal-remediate
                                        msg = `In use at level C: remediate` ).
  ENDMETHOD.


  METHOD when_function_idle_amdp_kept.
    " ARRANGE no view reads the table function
    INSERT VALUE #( object_type = 'DDLS' object_name = 'ZTF_ORDER' level = zif_ccr_level_rules=>level-a )
           INTO TABLE object_levels.
    INSERT VALUE #( object_type = 'CLAS' object_name = 'ZCL_ORDER_AMDP' level = zif_ccr_level_rules=>level-c )
           INTO TABLE object_levels.
    INSERT VALUE #( object_type = 'CLAS' object_name = 'ZCL_ORDER_AMDP' relation = zif_ccr_assessor=>relation-amdp
                    target_type = 'INTF' target_name = 'IF_AMDP_MARKER_HDB' ) INTO TABLE relations.
    INSERT VALUE #( object_type = 'CLAS' object_name = 'ZCL_ORDER_AMDP' relation = zif_ccr_assessor=>relation-cds
                    target_type = 'DDLS' target_name = 'ZTF_ORDER' ) INTO TABLE relations.

    " ACT
    DATA(amdp_class) = assessed( 'ZCL_ORDER_AMDP' ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = amdp_class-usage_state
                                        exp = zif_ccr_assessor=>usage_state-unknown
                                        msg = `The table function is not in use: as before` ).
    cl_abap_unit_assert=>assert_equals( act = amdp_class-related_by
                                        exp = zif_ccr_assessor=>relation-amdp
                                        msg = `Related by AMDP, as before` ).
  ENDMETHOD.


  METHOD when_amdp_referrer_ran_unknown.
    " ARRANGE an AMDP class without table function, referred to by a class that ran
    INSERT VALUE #( object_type = 'CLAS' object_name = 'ZCL_ORDER_AMDP' level = zif_ccr_level_rules=>level-c )
           INTO TABLE object_levels.
    INSERT VALUE #( object_type = 'CLAS' object_name = 'ZCL_ORDER_AMDP' relation = zif_ccr_assessor=>relation-amdp
                    target_type = 'INTF' target_name = 'IF_AMDP_MARKER_HDB' ) INTO TABLE relations.
    INSERT VALUE #( object_type = 'CLAS' object_name = 'ZCL_ORDER_AMDP' relation = zif_ccr_assessor=>relation-referrer
                    target_type = 'CLAS' target_name = 'ZCL_CALLER' ) INTO TABLE relations.
    INSERT VALUE #( object_type = 'CLAS' object_name = 'ZCL_CALLER' executions = 3 last_used = '20261110' )
           INTO TABLE usages.

    " ACT
    DATA(amdp_class) = assessed( 'ZCL_ORDER_AMDP' ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = amdp_class-usage_state
                                        exp = zif_ccr_assessor=>usage_state-unknown
                                        msg = `Only its table function makes an AMDP class used (derived)` ).
  ENDMETHOD.

ENDCLASS.


"! ZCL_IDLE and the CDS view ZI_IDLE can be transported; the program ZTEST_CALLER in $TMP
"! refers to both and ran.
CLASS ltc_local_referrer DEFINITION FINAL FOR TESTING
  RISK LEVEL HARMLESS
  DURATION SHORT.

  PRIVATE SECTION.
    DATA cut TYPE REF TO zif_ccr_assessor.
    DATA object_levels TYPE zif_ccr_classifier=>object_levels.
    DATA usages TYPE zif_ccr_assessor=>object_usages.
    DATA relations TYPE zif_ccr_assessor=>object_relations.

    METHODS setup.

    METHODS assessed
      IMPORTING object_name   TYPE zif_ccr_level_rules=>object_name
      RETURNING VALUE(result) TYPE zif_ccr_assessor=>assessment.

    METHODS when_local_ran_then_retire FOR TESTING.
    METHODS when_idle_referrer_then_named FOR TESTING.
    METHODS when_referrer_ran_then_kept FOR TESTING.
    METHODS when_view_then_not_derived FOR TESTING.
    METHODS when_view_read_then_derived FOR TESTING.

ENDCLASS.


CLASS ltc_local_referrer IMPLEMENTATION.

  METHOD setup.
    cut = NEW zcl_ccr_assessor( ).
    object_levels = VALUE #( ( object_type = 'CLAS' object_name = 'ZCL_IDLE' level = zif_ccr_level_rules=>level-c )
                             ( object_type = 'DDLS' object_name = 'ZI_IDLE' level = zif_ccr_level_rules=>level-a ) ).
    usages = VALUE #( ( object_type = 'PROG' object_name = 'ZTEST_CALLER' executions = 8 last_used = '20261130' ) ).
    relations = VALUE #( ( object_type = 'CLAS' object_name = 'ZCL_IDLE'
                           relation = zif_ccr_assessor=>relation-local_referrer
                           target_type = 'PROG' target_name = 'ZTEST_CALLER' )
                         ( object_type = 'DDLS' object_name = 'ZI_IDLE'
                           relation = zif_ccr_assessor=>relation-local_referrer
                           target_type = 'PROG' target_name = 'ZTEST_CALLER' ) ).
  ENDMETHOD.


  METHOD assessed.
    DATA(assessments) = cut->assess( object_levels = object_levels
                                     usages        = usages
                                     relations     = relations ).
    result = assessments[ object_name = object_name ].
  ENDMETHOD.


  METHOD when_local_ran_then_retire.
    " ACT
    DATA(idle) = assessed( 'ZCL_IDLE' ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = idle-usage_state
                                        exp = zif_ccr_assessor=>usage_state-not_used
                                        msg = `Local code cannot exist in production: it does not keep the class` ).
    cl_abap_unit_assert=>assert_equals( act = idle-proposal
                                        exp = zif_ccr_assessor=>proposal-retire
                                        msg = `Retire` ).
    cl_abap_unit_assert=>assert_equals( act = idle-related_by
                                        exp = zif_ccr_assessor=>relation-local_referrer
                                        msg = `The row shows the local referrer` ).
    cl_abap_unit_assert=>assert_equals( act = idle-related_object
                                        exp = 'ZTEST_CALLER'
                                        msg = `And names it` ).
  ENDMETHOD.


  METHOD when_idle_referrer_then_named.
    " ARRANGE a class that did not run either refers to ZCL_IDLE
    INSERT VALUE #( object_type = 'CLAS' object_name = 'ZCL_PARTNER' level = zif_ccr_level_rules=>level-a )
           INTO TABLE object_levels.
    INSERT VALUE #( object_type = 'CLAS' object_name = 'ZCL_IDLE' relation = zif_ccr_assessor=>relation-referrer
                    target_type = 'CLAS' target_name = 'ZCL_PARTNER' ) INTO TABLE relations.

    " ACT
    DATA(idle) = assessed( 'ZCL_IDLE' ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = idle-usage_state
                                        exp = zif_ccr_assessor=>usage_state-not_used
                                        msg = `Still Retire` ).
    cl_abap_unit_assert=>assert_equals( act = idle-related_object
                                        exp = 'ZCL_PARTNER'
                                        msg = `Idle code that goes with the class comes before the local referrer` ).
  ENDMETHOD.


  METHOD when_referrer_ran_then_kept.
    " ARRANGE a class that can be transported refers to ZCL_IDLE and ran
    INSERT VALUE #( object_type = 'CLAS' object_name = 'ZCL_IDLE' relation = zif_ccr_assessor=>relation-referrer
                    target_type = 'CLAS' target_name = 'ZCL_CALLER' ) INTO TABLE relations.
    INSERT VALUE #( object_type = 'CLAS' object_name = 'ZCL_CALLER' executions = 3 last_used = '20261110' )
           INTO TABLE usages.

    " ACT
    DATA(idle) = assessed( 'ZCL_IDLE' ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = idle-usage_state
                                        exp = zif_ccr_assessor=>usage_state-unknown
                                        msg = `Other code that ran keeps the class, as before` ).
    cl_abap_unit_assert=>assert_equals( act = idle-related_by
                                        exp = zif_ccr_assessor=>relation-referrer
                                        msg = `Related by the referrer that counts` ).
  ENDMETHOD.


  METHOD when_view_then_not_derived.
    " ACT
    DATA(view) = assessed( 'ZI_IDLE' ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = view-usage_state
                                        exp = zif_ccr_assessor=>usage_state-unknown
                                        msg = `Local code that ran does not make a view used (derived)` ).
    cl_abap_unit_assert=>assert_equals( act = view-related_by
                                        exp = zif_ccr_assessor=>relation-local_referrer
                                        msg = `The row shows the local referrer, not NO CONSUMER` ).
    cl_abap_unit_assert=>assert_equals( act = view-related_object
                                        exp = 'ZTEST_CALLER'
                                        msg = `And names it` ).
  ENDMETHOD.


  METHOD when_view_read_then_derived.
    " ARRANGE a class that ran refers to the view too
    INSERT VALUE #( object_type = 'DDLS' object_name = 'ZI_IDLE' relation = zif_ccr_assessor=>relation-referrer
                    target_type = 'CLAS' target_name = 'ZCL_CALLER' ) INTO TABLE relations.
    INSERT VALUE #( object_type = 'CLAS' object_name = 'ZCL_CALLER' executions = 3 last_used = '20261110' )
           INTO TABLE usages.

    " ACT
    DATA(view) = assessed( 'ZI_IDLE' ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = view-usage_state
                                        exp = zif_ccr_assessor=>usage_state-derived
                                        msg = `Other evidence still counts` ).
    cl_abap_unit_assert=>assert_equals( act = view-related_object
                                        exp = 'ZCL_CALLER'
                                        msg = `The row names the referrer that counts` ).
  ENDMETHOD.

ENDCLASS.


"! Five classes that did not run. ZCL_A and ZCL_B refer to each other through ZCL_C; ZCL_X
"! refers to ZCL_Y; ZCL_SINGLE stands alone.
CLASS ltc_retire_clusters DEFINITION FINAL FOR TESTING
  RISK LEVEL HARMLESS
  DURATION SHORT.

  PRIVATE SECTION.
    DATA cut TYPE REF TO zif_ccr_assessor.
    DATA object_levels TYPE zif_ccr_classifier=>object_levels.
    DATA usages TYPE zif_ccr_assessor=>object_usages.
    DATA relations TYPE zif_ccr_assessor=>object_relations.

    METHODS setup.

    METHODS refer
      IMPORTING referrer TYPE zif_ccr_level_rules=>object_name
                object   TYPE zif_ccr_level_rules=>object_name.

    METHODS cluster_of
      IMPORTING object_name   TYPE zif_ccr_level_rules=>object_name
      RETURNING VALUE(result) TYPE i.

    METHODS when_chain_then_one_cluster FOR TESTING.
    METHODS when_second_group_then_next FOR TESTING.
    METHODS when_alone_then_no_cluster FOR TESTING.
    METHODS when_referrer_kept_no_cluster FOR TESTING.
    METHODS when_local_referrer_no_cluster FOR TESTING.

ENDCLASS.


CLASS ltc_retire_clusters IMPLEMENTATION.

  METHOD setup.
    cut = NEW zcl_ccr_assessor( ).
    object_levels = VALUE #( ( object_type = 'CLAS' object_name = 'ZCL_A' level = zif_ccr_level_rules=>level-a )
                             ( object_type = 'CLAS' object_name = 'ZCL_B' level = zif_ccr_level_rules=>level-c )
                             ( object_type = 'CLAS' object_name = 'ZCL_C' level = zif_ccr_level_rules=>level-a )
                             ( object_type = 'CLAS' object_name = 'ZCL_SINGLE' level = zif_ccr_level_rules=>level-a )
                             ( object_type = 'CLAS' object_name = 'ZCL_X' level = zif_ccr_level_rules=>level-a )
                             ( object_type = 'CLAS' object_name = 'ZCL_Y' level = zif_ccr_level_rules=>level-a ) ).
    " listed against the order of the names, so that the labels have to travel
    refer( referrer = 'ZCL_X' object = 'ZCL_Y' ).
    refer( referrer = 'ZCL_C' object = 'ZCL_B' ).
    refer( referrer = 'ZCL_A' object = 'ZCL_C' ).
  ENDMETHOD.


  METHOD refer.
    INSERT VALUE #( object_type = 'CLAS'
                    object_name = object
                    relation    = zif_ccr_assessor=>relation-referrer
                    target_type = 'CLAS'
                    target_name = referrer ) INTO TABLE relations.
  ENDMETHOD.


  METHOD cluster_of.
    DATA(assessments) = cut->assess( object_levels = object_levels
                                     usages        = usages
                                     relations     = relations ).
    result = assessments[ object_name = object_name ]-retire_cluster.
  ENDMETHOD.


  METHOD when_chain_then_one_cluster.
    cl_abap_unit_assert=>assert_equals( act = cluster_of( 'ZCL_A' )
                                        exp = 1
                                        msg = `ZCL_A refers to ZCL_C` ).
    cl_abap_unit_assert=>assert_equals( act = cluster_of( 'ZCL_B' )
                                        exp = 1
                                        msg = `ZCL_B is reached through ZCL_C: the same cluster` ).
    cl_abap_unit_assert=>assert_equals( act = cluster_of( 'ZCL_C' )
                                        exp = 1
                                        msg = `The class in the middle` ).
  ENDMETHOD.


  METHOD when_second_group_then_next.
    cl_abap_unit_assert=>assert_equals( act = cluster_of( 'ZCL_X' )
                                        exp = 2
                                        msg = `Clusters are numbered in the order of the objects` ).
    cl_abap_unit_assert=>assert_equals( act = cluster_of( 'ZCL_Y' )
                                        exp = 2
                                        msg = `Both ends of a reference` ).
  ENDMETHOD.


  METHOD when_alone_then_no_cluster.
    cl_abap_unit_assert=>assert_equals( act = cluster_of( 'ZCL_SINGLE' )
                                        exp = 0
                                        msg = `An object that nothing idle refers to can go alone` ).
  ENDMETHOD.


  METHOD when_referrer_kept_no_cluster.
    " ARRANGE ZCL_X ran: it keeps ZCL_Y, which is then no object to retire
    usages = VALUE #( ( object_type = 'CLAS' object_name = 'ZCL_X' executions = 4 last_used = '20261201' ) ).

    cl_abap_unit_assert=>assert_equals( act = cluster_of( 'ZCL_Y' )
                                        exp = 0
                                        msg = `Only objects to retire form clusters` ).
    cl_abap_unit_assert=>assert_equals( act = cluster_of( 'ZCL_A' )
                                        exp = 1
                                        msg = `The other cluster stays` ).
  ENDMETHOD.


  METHOD when_local_referrer_no_cluster.
    " ARRANGE a local program refers to ZCL_SINGLE and to ZCL_X
    INSERT VALUE #( object_type = 'CLAS' object_name = 'ZCL_SINGLE'
                    relation = zif_ccr_assessor=>relation-local_referrer
                    target_type = 'CLAS' target_name = 'ZCL_X' ) INTO TABLE relations.

    cl_abap_unit_assert=>assert_equals( act = cluster_of( 'ZCL_SINGLE' )
                                        exp = 0
                                        msg = `A local referrer ties nothing together` ).
  ENDMETHOD.

ENDCLASS.


CLASS ltc_packages DEFINITION FINAL FOR TESTING
  RISK LEVEL HARMLESS
  DURATION SHORT.

  PRIVATE SECTION.
    METHODS when_two_packages_then_rows FOR TESTING.
    METHODS when_object_unknown_no_package FOR TESTING.

ENDCLASS.


CLASS ltc_packages IMPLEMENTATION.

  METHOD when_two_packages_then_rows.
    " ARRANGE four objects of ZSALES, one of ZSTOCK
    DATA(objects) = VALUE zif_ccr_classifier=>object_keys(
      ( object_type = 'CLAS' object_name = 'ZCL_A' package = 'ZSALES' )
      ( object_type = 'CLAS' object_name = 'ZCL_B' package = 'ZSALES' )
      ( object_type = 'CLAS' object_name = 'ZCL_C' package = 'ZSALES' )
      ( object_type = 'DDLS' object_name = 'ZI_D' package = 'ZSALES' )
      ( object_type = 'PROG' object_name = 'ZSTOCK_E' package = 'ZSTOCK' ) ).
    DATA(assessments) = VALUE zif_ccr_assessor=>assessments(
      ( object_type = 'CLAS' object_name = 'ZCL_A' level = 'A' usage_state = zif_ccr_assessor=>usage_state-used )
      ( object_type = 'CLAS' object_name = 'ZCL_B' level = 'C' usage_state = zif_ccr_assessor=>usage_state-derived
        debt_score = 6 potential_score = 3 )
      ( object_type = 'CLAS' object_name = 'ZCL_C' level = 'D' usage_state = zif_ccr_assessor=>usage_state-not_used
        debt_score = 10 )
      ( object_type = 'DDLS' object_name = 'ZI_D' level = 'B' usage_state = zif_ccr_assessor=>usage_state-unknown
        debt_score = 1 )
      ( object_type = 'PROG' object_name = 'ZSTOCK_E' level = 'A' usage_state = zif_ccr_assessor=>usage_state-used ) ).

    " ACT
    DATA(packages) = CAST zif_ccr_assessor( NEW zcl_ccr_assessor( ) )->summarize_packages( assessments = assessments
                                                                                           objects     = objects ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals(
      act = packages
      exp = VALUE zif_ccr_assessor=>package_summaries(
              ( package = 'ZSALES' objects = 4 clean = 2 share = '50.0' debt_score = 17 potential_score = 3
                used = 2 unknown = 1 not_used = 1 )
              ( package = 'ZSTOCK' objects = 1 clean = 1 share = '100.0' used = 1 ) )
      msg = `Per package: objects, share of level A and B, debt, potential, and who uses them` ).
  ENDMETHOD.


  METHOD when_object_unknown_no_package.
    " ARRANGE an assessment without an entry in the object list
    DATA(assessments) = VALUE zif_ccr_assessor=>assessments(
      ( object_type = 'CLAS' object_name = 'ZCL_A' level = 'A' usage_state = zif_ccr_assessor=>usage_state-used ) ).

    " ACT
    DATA(packages) = CAST zif_ccr_assessor( NEW zcl_ccr_assessor( ) )->summarize_packages(
                       assessments = assessments
                       objects     = VALUE #( ) ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = packages[ 1 ]-objects
                                        exp = 1
                                        msg = `It counts for the package without a name` ).
  ENDMETHOD.

ENDCLASS.
