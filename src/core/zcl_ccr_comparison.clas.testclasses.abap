"! Answers with the level that a test wrote into the kind of the finding.
CLASS ltd_level_rules DEFINITION FINAL FOR TESTING.

  PUBLIC SECTION.
    INTERFACES zif_ccr_level_rules.

ENDCLASS.


CLASS ltd_level_rules IMPLEMENTATION.

  METHOD zif_ccr_level_rules~level_of.
    result = finding-kind.
  ENDMETHOD.

  METHOD zif_ccr_level_rules~breaks_at_upgrade.
    result = abap_false.
  ENDMETHOD.

  METHOD zif_ccr_level_rules~has_successor.
    result = abap_false.
  ENDMETHOD.

ENDCLASS.


CLASS ltc_comparison DEFINITION FINAL FOR TESTING
  RISK LEVEL HARMLESS
  DURATION SHORT.

  PRIVATE SECTION.
    DATA cut TYPE REF TO zif_ccr_comparison.

    METHODS setup.

    METHODS when_fixed_then_better FOR TESTING.
    METHODS when_new_then_worse FOR TESTING.
    METHODS when_moved_then_same FOR TESTING.
    METHODS when_other_check_then_ignored FOR TESTING.
    METHODS when_new_object_then_from_a FOR TESTING.

ENDCLASS.


CLASS ltc_comparison IMPLEMENTATION.

  METHOD setup.
    cut = NEW zcl_ccr_comparison( NEW ltd_level_rules( ) ).
  ENDMETHOD.


  METHOD when_fixed_then_better.
    " ARRANGE the finding at D was fixed, the one at B is left
    DATA(previous_findings) = VALUE zif_ccr_level_rules=>findings(
      ( object_type = 'CLAS' object_name = 'ZCL_A' check_name = 'API' code = 'NO_API' kind = 'D' )
      ( object_type = 'CLAS' object_name = 'ZCL_A' check_name = 'API' code = 'CLSSIC' kind = 'B' ) ).
    DATA(current_findings) = VALUE zif_ccr_level_rules=>findings(
      ( object_type = 'CLAS' object_name = 'ZCL_A' check_name = 'API' code = 'CLSSIC' kind = 'B' ) ).

    " ACT
    DATA(changes) = cut->compare(
      current           = VALUE #( ( object_type = 'CLAS' object_name = 'ZCL_A' level = 'B' ) )
      previous          = VALUE #( ( object_type = 'CLAS' object_name = 'ZCL_A' level = 'D' ) )
      current_findings  = current_findings
      previous_findings = previous_findings ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = changes[ object_name = 'ZCL_A' ]
                                        exp = VALUE zif_ccr_comparison=>object_change(
                                                object_type    = 'CLAS'
                                                object_name    = 'ZCL_A'
                                                previous_level = 'D'
                                                findings_fixed = 1
                                                change         = zif_ccr_comparison=>change-better )
                                        msg = `From D to B, one finding fixed` ).
  ENDMETHOD.


  METHOD when_new_then_worse.
    " ARRANGE
    DATA(current_findings) = VALUE zif_ccr_level_rules=>findings(
      ( object_type = 'PROG' object_name = 'ZREP' check_name = 'API' code = 'INTRNL' kind = 'C' )
      ( object_type = 'PROG' object_name = 'ZREP' check_name = 'API' code = 'INTRNL' kind = 'C' ) ).

    " ACT
    DATA(changes) = cut->compare(
      current           = VALUE #( ( object_type = 'PROG' object_name = 'ZREP' level = 'C' ) )
      previous          = VALUE #( ( object_type = 'PROG' object_name = 'ZREP' level = 'A' ) )
      current_findings  = current_findings
      previous_findings = VALUE #( ) ).

    " ASSERT
    DATA(change) = changes[ object_name = 'ZREP' ].
    cl_abap_unit_assert=>assert_equals( act = change-change
                                        exp = zif_ccr_comparison=>change-worse
                                        msg = `From A to C` ).
    cl_abap_unit_assert=>assert_equals( act = change-findings_new
                                        exp = 2
                                        msg = `Two new findings` ).
  ENDMETHOD.


  METHOD when_moved_then_same.
    " ARRANGE the same finding, its line moved (the line is not compared)
    DATA(findings) = VALUE zif_ccr_level_rules=>findings(
      ( object_type = 'CLAS' object_name = 'ZCL_A' check_name = 'API' code = 'INTRNL' kind = 'C' ) ).

    " ACT
    DATA(changes) = cut->compare(
      current           = VALUE #( ( object_type = 'CLAS' object_name = 'ZCL_A' level = 'C' ) )
      previous          = VALUE #( ( object_type = 'CLAS' object_name = 'ZCL_A' level = 'C' ) )
      current_findings  = findings
      previous_findings = findings ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = changes[ object_name = 'ZCL_A' ]-change
                                        exp = zif_ccr_comparison=>change-same
                                        msg = `Nothing new, nothing fixed` ).
    cl_abap_unit_assert=>assert_initial( act = changes[ object_name = 'ZCL_A' ]-findings_new
                                         msg = `No new finding` ).
  ENDMETHOD.


  METHOD when_other_check_then_ignored.
    " ARRANGE a finding of another check (no level) is gone
    DATA(previous_findings) = VALUE zif_ccr_level_rules=>findings(
      ( object_type = 'CLAS' object_name = 'ZCL_A' check_name = 'PERF' code = 'SELECT' kind = ' ' ) ).

    " ACT
    DATA(changes) = cut->compare(
      current           = VALUE #( ( object_type = 'CLAS' object_name = 'ZCL_A' level = 'A' ) )
      previous          = VALUE #( ( object_type = 'CLAS' object_name = 'ZCL_A' level = 'A' ) )
      current_findings  = VALUE #( )
      previous_findings = previous_findings ).

    " ASSERT
    cl_abap_unit_assert=>assert_initial( act = changes[ object_name = 'ZCL_A' ]-findings_fixed
                                         msg = `Only clean core findings count` ).
  ENDMETHOD.


  METHOD when_new_object_then_from_a.
    " ACT an object that the previous run did not have
    DATA(changes) = cut->compare(
      current           = VALUE #( ( object_type = 'CLAS' object_name = 'ZCL_NEW' level = 'D' ) )
      previous          = VALUE #( )
      current_findings  = VALUE #( )
      previous_findings = VALUE #( ) ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = changes[ object_name = 'ZCL_NEW' ]-previous_level
                                        exp = zif_ccr_level_rules=>level-a
                                        msg = `Counted from level A` ).
  ENDMETHOD.

ENDCLASS.
