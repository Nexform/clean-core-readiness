CLASS ltc_series_rules DEFINITION FINAL FOR TESTING
  RISK LEVEL HARMLESS
  DURATION SHORT.

  PRIVATE SECTION.
    DATA cut TYPE REF TO zif_ccr_series_rules.

    METHODS setup.

    METHODS when_namespace_then_last_part FOR TESTING.
    METHODS when_pattern_then_no_wildcard FOR TESTING.
    METHODS when_long_then_cut_to_16 FOR TESTING.
    METHODS when_lower_case_then_upper FOR TESTING.
    METHODS when_only_namespace_then_it FOR TESTING.
    METHODS when_nothing_left_then_zccr FOR TESTING.
    METHODS when_local_then_no_dollar FOR TESTING.
    METHODS when_name_ok_then_no_problem FOR TESTING.
    METHODS when_name_empty_then_problem FOR TESTING.
    METHODS when_dollar_then_reserved FOR TESTING.
    METHODS when_other_signs_then_problem FOR TESTING.
    METHODS when_not_found_then_new FOR TESTING.
    METHODS when_same_set_then_same FOR TESTING.
    METHODS when_other_package_then_change FOR TESTING.
    METHODS when_other_variant_then_change FOR TESTING.
    METHODS when_title_then_placeholders FOR TESTING.
    METHODS when_wait_limits FOR TESTING.

ENDCLASS.


CLASS ltc_series_rules IMPLEMENTATION.

  METHOD setup.
    cut = NEW zcl_ccr_series_rules( ).
  ENDMETHOD.


  METHOD when_namespace_then_last_part.
    cl_abap_unit_assert=>assert_equals( act = cut->proposed_name( `/ACME/SALES` )
                                        exp = 'ZCCR_SALES'
                                        msg = `The namespace is left out` ).
  ENDMETHOD.


  METHOD when_pattern_then_no_wildcard.
    cl_abap_unit_assert=>assert_equals( act = cut->proposed_name( `/ACME/SALES_ORD*` )
                                        exp = 'ZCCR_SALES_ORD'
                                        msg = `The wildcard is left out` ).
  ENDMETHOD.


  METHOD when_long_then_cut_to_16.
    cl_abap_unit_assert=>assert_equals( act = cut->proposed_name( `ZSALES_ORDER_MANAGEMENT` )
                                        exp = 'ZCCR_ZSALES_ORDE'
                                        msg = `The name has 16 characters at most` ).
  ENDMETHOD.


  METHOD when_lower_case_then_upper.
    cl_abap_unit_assert=>assert_equals( act = cut->proposed_name( `  zsales ` )
                                        exp = 'ZCCR_ZSALES'
                                        msg = `Upper case, without blanks` ).
  ENDMETHOD.


  METHOD when_only_namespace_then_it.
    cl_abap_unit_assert=>assert_equals( act = cut->proposed_name( `/ACME/*` )
                                        exp = 'ZCCR_ACME'
                                        msg = `Nothing after the namespace: the namespace` ).
  ENDMETHOD.


  METHOD when_nothing_left_then_zccr.
    cl_abap_unit_assert=>assert_equals( act = cut->proposed_name( `*` )
                                        exp = 'ZCCR'
                                        msg = `Only a wildcard` ).
    cl_abap_unit_assert=>assert_equals( act = cut->proposed_name( `` )
                                        exp = 'ZCCR'
                                        msg = `No package` ).
  ENDMETHOD.


  METHOD when_local_then_no_dollar.
    cl_abap_unit_assert=>assert_equals( act = cut->proposed_name( `$TMP` )
                                        exp = 'ZCCR_TMP'
                                        msg = `$ belongs to SAP's series names` ).
  ENDMETHOD.


  METHOD when_name_ok_then_no_problem.
    cl_abap_unit_assert=>assert_initial( act = cut->name_problem_of( `ZCCR_SALES_01` )
                                         msg = `Letters, digits and _` ).
  ENDMETHOD.


  METHOD when_name_empty_then_problem.
    cl_abap_unit_assert=>assert_equals( act = cut->name_problem_of( `  ` )
                                        exp = zif_ccr_series_rules=>name_problem-empty
                                        msg = `No name` ).
  ENDMETHOD.


  METHOD when_dollar_then_reserved.
    cl_abap_unit_assert=>assert_equals( act = cut->name_problem_of( `$CCR` )
                                        exp = zif_ccr_series_rules=>name_problem-reserved
                                        msg = `$ belongs to SAP` ).
  ENDMETHOD.


  METHOD when_other_signs_then_problem.
    cl_abap_unit_assert=>assert_equals( act = cut->name_problem_of( `ZCCR SALES` )
                                        exp = zif_ccr_series_rules=>name_problem-chars
                                        msg = `A blank inside` ).
    cl_abap_unit_assert=>assert_equals( act = cut->name_problem_of( `ZCCR/SALES` )
                                        exp = zif_ccr_series_rules=>name_problem-chars
                                        msg = `A slash` ).
    cl_abap_unit_assert=>assert_equals( act = cut->name_problem_of( `zccr` )
                                        exp = zif_ccr_series_rules=>name_problem-chars
                                        msg = `Lower case` ).
  ENDMETHOD.


  METHOD when_not_found_then_new.
    cl_abap_unit_assert=>assert_equals(
      act = cut->change_of( found  = abap_false
                            wanted = VALUE #( check_variant = 'ABAP_CLEAN_CORE_DEVELOPMENT'
                                              packages      = VALUE #( ( 'ZSALES' ) ) ) )
      exp = zif_ccr_series_rules=>change-new
      msg = `No series yet` ).
  ENDMETHOD.


  METHOD when_same_set_then_same.
    cl_abap_unit_assert=>assert_equals(
      act = cut->change_of( found  = abap_true
                            stored = VALUE #( check_variant = 'ABAP_CLEAN_CORE_DEVELOPMENT'
                                              packages      = VALUE #( ( 'ZSALES_UI' ) ( 'ZSALES' ) ) )
                            wanted = VALUE #( check_variant = 'ABAP_CLEAN_CORE_DEVELOPMENT'
                                              packages      = VALUE #( ( 'ZSALES' ) ( 'ZSALES_UI' ) ( 'ZSALES' ) ) ) )
      exp = zif_ccr_series_rules=>change-same
      msg = `Order and duplicates do not count` ).
  ENDMETHOD.


  METHOD when_other_package_then_change.
    cl_abap_unit_assert=>assert_equals(
      act = cut->change_of( found  = abap_true
                            stored = VALUE #( check_variant = 'ABAP_CLEAN_CORE_DEVELOPMENT'
                                              packages      = VALUE #( ( 'ZSALES' ) ) )
                            wanted = VALUE #( check_variant = 'ABAP_CLEAN_CORE_DEVELOPMENT'
                                              packages      = VALUE #( ( 'ZSALES' ) ( 'ZSALES_UI' ) ) ) )
      exp = zif_ccr_series_rules=>change-changed
      msg = `A package more` ).
  ENDMETHOD.


  METHOD when_other_variant_then_change.
    cl_abap_unit_assert=>assert_equals(
      act = cut->change_of( found  = abap_true
                            stored = VALUE #( check_variant = 'ZSECURITY'
                                              packages      = VALUE #( ( 'ZSALES' ) ) )
                            wanted = VALUE #( check_variant = 'ABAP_CLEAN_CORE_DEVELOPMENT'
                                              packages      = VALUE #( ( 'ZSALES' ) ) ) )
      exp = zif_ccr_series_rules=>change-changed
      msg = `Another check variant` ).
  ENDMETHOD.


  METHOD when_title_then_placeholders.
    cl_abap_unit_assert=>assert_equals( act = cut->run_title_of( `ZCCR_SALES` )
                                        exp = 'CCR ZCCR_SALES: &SYS&: &DOW&, CW&CW& &YEAR&'
                                        msg = `Series name and ATC's placeholders` ).
  ENDMETHOD.


  METHOD when_wait_limits.
    cl_abap_unit_assert=>assert_equals( act = cut->wait_limit( 0 )
                                        exp = zif_ccr_series_rules=>wait_minutes-default
                                        msg = `0 gives the default` ).
    cl_abap_unit_assert=>assert_equals( act = cut->wait_limit( 90 )
                                        exp = zif_ccr_series_rules=>wait_minutes-maximum
                                        msg = `Above the maximum gives the maximum` ).
    cl_abap_unit_assert=>assert_equals( act = cut->wait_limit( 12 )
                                        exp = 12
                                        msg = `Within the limits as given` ).
  ENDMETHOD.

ENDCLASS.
