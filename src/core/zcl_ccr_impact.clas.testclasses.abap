CLASS ltc_impact DEFINITION FINAL FOR TESTING
  RISK LEVEL HARMLESS
  DURATION SHORT.

  PRIVATE SECTION.
    DATA cut TYPE REF TO zif_ccr_impact.

    METHODS setup.

    METHODS when_two_users_then_one_row FOR TESTING.
    METHODS when_twice_then_object_once FOR TESTING.
    METHODS when_in_use_then_first FOR TESTING.
    METHODS when_successor_then_shown FOR TESTING.
    METHODS when_weights_then_debt FOR TESTING.

ENDCLASS.


CLASS ltc_impact IMPLEMENTATION.

  METHOD setup.
    cut = NEW zcl_ccr_impact( ).
  ENDMETHOD.


  METHOD when_two_users_then_one_row.
    " ARRANGE two classes read table BSEG, one of them ran
    DATA(uses) = VALUE zif_ccr_impact=>sap_object_uses(
      ( object_type = 'CLAS' object_name = 'ZCL_RAN' level = 'C' ref_object_type = `TABL` ref_object_name = `BSEG` )
      ( object_type = 'CLAS' object_name = 'ZCL_IDLE' level = 'D' ref_object_type = `TABL` ref_object_name = `BSEG` ) ).
    DATA(assessments) = VALUE zif_ccr_assessor=>assessments(
      ( object_type = 'CLAS' object_name = 'ZCL_IDLE' usage_state = zif_ccr_assessor=>usage_state-not_used )
      ( object_type = 'CLAS' object_name = 'ZCL_RAN' usage_state = zif_ccr_assessor=>usage_state-used ) ).

    " ACT
    DATA(impacts) = cut->impacts_of( uses        = uses
                                     assessments = assessments ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = impacts
                                        exp = VALUE zif_ccr_impact=>impacts(
                                                ( ref_object_type = `TABL` ref_object_name = `BSEG`
                                                  level = 'D' findings = 2 debt_score = 13
                                                  objects = 2 objects_in_use = 1 ) )
                                        msg = `One row for BSEG, worst level D, 3 + 10 debt` ).
  ENDMETHOD.


  METHOD when_twice_then_object_once.
    " ARRANGE one class with two findings for the same function module
    DATA(uses) = VALUE zif_ccr_impact=>sap_object_uses(
      ( object_type = 'CLAS' object_name = 'ZCL_A' level = 'C' ref_object_type = `FUNC` ref_object_name = `POPUP` )
      ( object_type = 'CLAS' object_name = 'ZCL_A' level = 'C' ref_object_type = `FUNC` ref_object_name = `POPUP` ) ).

    " ACT
    DATA(impacts) = cut->impacts_of( uses        = uses
                                     assessments = VALUE #( ) ).

    " ASSERT
    DATA(impact) = impacts[ 1 ].
    cl_abap_unit_assert=>assert_equals( act = impact-objects
                                        exp = 1
                                        msg = `The class counts once` ).
    cl_abap_unit_assert=>assert_equals( act = impact-findings
                                        exp = 2
                                        msg = `Both findings count` ).
  ENDMETHOD.


  METHOD when_in_use_then_first.
    " ARRANGE MARA is used by two idle classes, BKPF by one that ran
    DATA(uses) = VALUE zif_ccr_impact=>sap_object_uses(
      ( object_type = 'CLAS' object_name = 'ZCL_1' level = 'D' ref_object_type = `TABL` ref_object_name = `MARA` )
      ( object_type = 'CLAS' object_name = 'ZCL_2' level = 'D' ref_object_type = `TABL` ref_object_name = `MARA` )
      ( object_type = 'CLAS' object_name = 'ZCL_3' level = 'B' ref_object_type = `TABL` ref_object_name = `BKPF` ) ).
    DATA(assessments) = VALUE zif_ccr_assessor=>assessments(
      ( object_type = 'CLAS' object_name = 'ZCL_3' usage_state = zif_ccr_assessor=>usage_state-used ) ).

    " ACT
    DATA(impacts) = cut->impacts_of( uses        = uses
                                     assessments = assessments ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = impacts[ 1 ]-ref_object_name
                                        exp = `BKPF`
                                        msg = `Code in use comes first, whatever the debt of idle code` ).
  ENDMETHOD.


  METHOD when_successor_then_shown.
    " ARRANGE
    DATA(uses) = VALUE zif_ccr_impact=>sap_object_uses(
      ( object_type = 'CLAS' object_name = 'ZCL_A' level = 'C' ref_object_type = `TABL` ref_object_name = `T001` )
      ( object_type = 'CLAS' object_name = 'ZCL_B' level = 'C' ref_object_type = `TABL` ref_object_name = `T001`
        successor = `I_COMPANYCODE` ) ).

    " ACT
    DATA(impacts) = cut->impacts_of( uses        = uses
                                     assessments = VALUE #( ) ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = impacts[ 1 ]-successor
                                        exp = `I_COMPANYCODE`
                                        msg = `The successor of any of its findings` ).
  ENDMETHOD.


  METHOD when_weights_then_debt.
    " ARRANGE weights 2, 5 and 20; a class at level B and one at level D read table BSEG
    cut = NEW zcl_ccr_impact( VALUE #( b = 2 c = 5 d = 20 ) ).
    DATA(uses) = VALUE zif_ccr_impact=>sap_object_uses(
      ( object_type = 'CLAS' object_name = 'ZCL_ONE' level = 'B' ref_object_type = `TABL` ref_object_name = `BSEG` )
      ( object_type = 'CLAS' object_name = 'ZCL_TWO' level = 'D' ref_object_type = `TABL` ref_object_name = `BSEG` ) ).

    " ACT
    DATA(impacts) = cut->impacts_of( uses        = uses
                                     assessments = VALUE #( ) ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = impacts[ 1 ]-debt_score
                                        exp = 22
                                        msg = `2 for the use at B, 20 for the one at D` ).
  ENDMETHOD.

ENDCLASS.
