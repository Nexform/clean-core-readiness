"! The object list of the ATC reader: TADIR entries of the packages and their subpackages
CLASS ltc_objects DEFINITION FINAL FOR TESTING
  RISK LEVEL HARMLESS
  DURATION MEDIUM.

  PRIVATE SECTION.
    CLASS-DATA environment TYPE REF TO if_osql_test_environment.

    DATA cut TYPE REF TO zif_ccr_atc_reader.

    "! Package ZCCR_T_SALES with subpackage ZCCR_T_SALES_SUB, and package ZCCR_T_OTHER. A class
    "! in the package and a program in the subpackage; beside them a generated class, a deleted
    "! class, and a class in the other package.
    CLASS-METHODS class_setup.
    CLASS-METHODS class_teardown.
    METHODS setup.

    METHODS when_package_then_subpackage FOR TESTING.
    METHODS when_types_then_only_those FOR TESTING.
    METHODS when_no_package_then_no_object FOR TESTING.
    METHODS when_tree_then_parents FOR TESTING.

ENDCLASS.


CLASS ltc_objects IMPLEMENTATION.

  METHOD class_setup.
    DATA packages TYPE STANDARD TABLE OF tdevc WITH EMPTY KEY.
    DATA entries TYPE STANDARD TABLE OF tadir WITH EMPTY KEY.

    environment = cl_osql_test_environment=>create( i_dependency_list = VALUE #( ( 'TDEVC' ) ( 'TADIR' ) ) ).
    packages = VALUE #( ( devclass = 'ZCCR_T_SALES' )
                        ( devclass = 'ZCCR_T_SALES_SUB' parentcl = 'ZCCR_T_SALES' )
                        ( devclass = 'ZCCR_T_OTHER' ) ).
    environment->insert_test_data( packages ).
    entries = VALUE #(
      ( pgmid = 'R3TR' object = 'CLAS' obj_name = 'ZCL_CCR_T_TOP' devclass = 'ZCCR_T_SALES' author = 'DEV_ANNA' )
      ( pgmid = 'R3TR' object = 'PROG' obj_name = 'ZCCR_T_REPORT' devclass = 'ZCCR_T_SALES_SUB' author = 'DEV_BEN' )
      ( pgmid = 'R3TR' object = 'CLAS' obj_name = 'ZCL_CCR_T_GENERATED' devclass = 'ZCCR_T_SALES' genflag = 'X' )
      ( pgmid = 'R3TR' object = 'CLAS' obj_name = 'ZCL_CCR_T_DELETED' devclass = 'ZCCR_T_SALES' delflag = 'X' )
      ( pgmid = 'R3TR' object = 'CLAS' obj_name = 'ZCL_CCR_T_ELSEWHERE' devclass = 'ZCCR_T_OTHER' ) ).
    environment->insert_test_data( entries ).
  ENDMETHOD.


  METHOD class_teardown.
    environment->destroy( ).
  ENDMETHOD.


  METHOD setup.
    cut = NEW zcl_ccr_atc_reader( ).
  ENDMETHOD.


  METHOD when_package_then_subpackage.
    " ACT
    DATA(objects) = cut->objects( VALUE #( ( sign = 'I' option = 'EQ' low = 'ZCCR_T_SALES' ) ) ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals(
      act = objects
      exp = VALUE zif_ccr_classifier=>object_keys(
              ( object_type = 'CLAS' object_name = 'ZCL_CCR_T_TOP' package = 'ZCCR_T_SALES' author = 'DEV_ANNA' )
              ( object_type = 'PROG' object_name = 'ZCCR_T_REPORT' package = 'ZCCR_T_SALES_SUB'
                author = 'DEV_BEN' ) )
      msg = `The objects of the package and of its subpackage, with package and author; no generated ` &&
            `object, no deleted one, none of another package` ).
  ENDMETHOD.


  METHOD when_types_then_only_those.
    " ACT
    DATA(objects) = cut->objects( packages     = VALUE #( ( sign = 'I' option = 'EQ' low = 'ZCCR_T_SALES' ) )
                                  object_types = VALUE #( ( sign = 'I' option = 'EQ' low = 'PROG' ) ) ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = lines( objects )
                                        exp = 1
                                        msg = `Only the objects of the types asked for` ).
  ENDMETHOD.


  METHOD when_no_package_then_no_object.
    " ACT
    DATA(of_no_package) = cut->objects( VALUE #( ) ).
    DATA(of_unknown_package) = cut->objects( VALUE #( ( sign = 'I' option = 'EQ' low = 'ZCCR_T_NOWHERE' ) ) ).

    " ASSERT
    cl_abap_unit_assert=>assert_initial( act = of_no_package
                                         msg = `No package entered: no object, not those of the whole system` ).
    cl_abap_unit_assert=>assert_initial( act = of_unknown_package
                                         msg = `A package that does not exist has no object` ).
  ENDMETHOD.


  METHOD when_tree_then_parents.
    " ACT
    DATA(tree) = cut->package_tree( ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals(
      act = tree
      exp = VALUE zif_ccr_atc_reader=>superpackage_list( ( package = 'ZCCR_T_SALES_SUB' parent = 'ZCCR_T_SALES' ) )
      msg = `One row per package that lies in another package` ).
  ENDMETHOD.

ENDCLASS.


"! The function modules of function groups, with and without a namespace
CLASS ltc_function_modules DEFINITION FINAL FOR TESTING
  RISK LEVEL HARMLESS
  DURATION MEDIUM.

  PRIVATE SECTION.
    CLASS-DATA environment TYPE REF TO if_osql_test_environment.

    DATA cut TYPE REF TO zif_ccr_atc_reader.

    "! Group ZCCR_T_GROUP with two function modules, group ORDERS in the namespace /CCRT/ with
    "! one, and a function module of a group that is not asked for.
    CLASS-METHODS class_setup.
    CLASS-METHODS class_teardown.
    METHODS setup.

    METHODS when_groups_then_their_modules FOR TESTING.
    METHODS when_no_group_then_no_module FOR TESTING.

ENDCLASS.


CLASS ltc_function_modules IMPLEMENTATION.

  METHOD class_setup.
    DATA modules TYPE STANDARD TABLE OF tfdir WITH EMPTY KEY.

    environment = cl_osql_test_environment=>create( i_dependency_list = VALUE #( ( 'TFDIR' ) ) ).
    modules = VALUE #( ( funcname = 'Z_CCR_T_READ' pname = 'SAPLZCCR_T_GROUP' include = '01' )
                       ( funcname = 'Z_CCR_T_WRITE' pname = 'SAPLZCCR_T_GROUP' include = '02' )
                       ( funcname = '/CCRT/ORDER_READ' pname = '/CCRT/SAPLORDERS' include = '01' )
                       ( funcname = 'Z_CCR_T_ELSEWHERE' pname = 'SAPLZCCR_T_OTHER' include = '01' ) ).
    environment->insert_test_data( modules ).
  ENDMETHOD.


  METHOD class_teardown.
    environment->destroy( ).
  ENDMETHOD.


  METHOD setup.
    cut = NEW zcl_ccr_atc_reader( ).
  ENDMETHOD.


  METHOD when_groups_then_their_modules.
    " ACT
    DATA(modules) = cut->function_modules( VALUE #( ( object_type = 'FUGR' object_name = '/CCRT/ORDERS' )
                                                    ( object_type = 'FUGR' object_name = 'ZCCR_T_GROUP' )
                                                    ( object_type = 'CLAS' object_name = 'ZCL_CCR_T_TOP' ) ) ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals(
      act = modules
      exp = VALUE zif_ccr_atc_reader=>group_function_list(
              ( function_group = '/CCRT/ORDERS' function_module = '/CCRT/ORDER_READ' include_number = '01' )
              ( function_group = 'ZCCR_T_GROUP' function_module = 'Z_CCR_T_READ' include_number = '01' )
              ( function_group = 'ZCCR_T_GROUP' function_module = 'Z_CCR_T_WRITE' include_number = '02' ) )
      msg = `The function modules of each group with the number of their include; the main program of ` &&
            `a group in a namespace has the namespace in front` ).
  ENDMETHOD.


  METHOD when_no_group_then_no_module.
    " ACT
    DATA(modules) = cut->function_modules( VALUE #( ( object_type = 'CLAS' object_name = 'ZCL_CCR_T_TOP' ) ) ).

    " ASSERT
    cl_abap_unit_assert=>assert_initial( act = modules
                                         msg = `No function group among the objects: no function module` ).
  ENDMETHOD.

ENDCLASS.


"! Relations of classes and interfaces: behavior definition, superclass, AMDP, implementing class
CLASS ltc_class_relations DEFINITION FINAL FOR TESTING
  RISK LEVEL HARMLESS
  DURATION MEDIUM.

  PRIVATE SECTION.
    CLASS-DATA environment TYPE REF TO if_osql_test_environment.

    DATA cut TYPE REF TO zif_ccr_atc_reader.

    "! A behavior pool of ZR_CCR_T_ORDER, a class with a superclass, an AMDP class, a class
    "! that implements ZIF_CCR_T_API, and an inactive class with a superclass.
    CLASS-METHODS class_setup.
    CLASS-METHODS class_teardown.
    METHODS setup.

    METHODS when_classes_then_relations FOR TESTING.

ENDCLASS.


CLASS ltc_class_relations IMPLEMENTATION.

  METHOD class_setup.
    DATA classes TYPE STANDARD TABLE OF seoclassdf WITH EMPTY KEY.
    DATA relations TYPE STANDARD TABLE OF seometarel WITH EMPTY KEY.

    environment = cl_osql_test_environment=>create(
                    i_dependency_list = VALUE #( ( 'SEOCLASSDF' ) ( 'SEOMETAREL' ) ) ).
    classes = VALUE #( ( clsname = 'ZBP_CCR_T_ORDER' version = '1' category = '06' refclsname = 'ZR_CCR_T_ORDER' )
                       ( clsname = 'ZCL_CCR_T_CHILD' version = '1' category = '00' ) ).
    environment->insert_test_data( classes ).
    relations = VALUE #(
      ( clsname = 'ZCL_CCR_T_CHILD' refclsname = 'ZCL_CCR_T_PARENT' version = '1' reltype = '2' )
      ( clsname = 'ZCL_CCR_T_DRAFT' refclsname = 'ZCL_CCR_T_PARENT' version = '0' reltype = '2' )
      ( clsname = 'ZCL_CCR_T_AMDP' refclsname = 'IF_AMDP_MARKER_HDB' version = '1' reltype = '1' )
      ( clsname = 'ZCL_CCR_T_IMPL' refclsname = 'ZIF_CCR_T_API' version = '1' reltype = '1' ) ).
    environment->insert_test_data( relations ).
  ENDMETHOD.


  METHOD class_teardown.
    environment->destroy( ).
  ENDMETHOD.


  METHOD setup.
    cut = NEW zcl_ccr_atc_reader( ).
  ENDMETHOD.


  METHOD when_classes_then_relations.
    " ACT
    DATA(relations) = cut->relations( VALUE #( ( object_type = 'CLAS' object_name = 'ZBP_CCR_T_ORDER' )
                                               ( object_type = 'CLAS' object_name = 'ZCL_CCR_T_AMDP' )
                                               ( object_type = 'CLAS' object_name = 'ZCL_CCR_T_CHILD' )
                                               ( object_type = 'CLAS' object_name = 'ZCL_CCR_T_DRAFT' )
                                               ( object_type = 'INTF' object_name = 'ZIF_CCR_T_API' ) ) ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals(
      act = relations
      exp = VALUE zif_ccr_assessor=>object_relations(
              ( object_type = 'CLAS' object_name = 'ZBP_CCR_T_ORDER'
                relation = zif_ccr_assessor=>relation-behavior_definition
                target_type = 'BDEF' target_name = 'ZR_CCR_T_ORDER' )
              ( object_type = 'CLAS' object_name = 'ZCL_CCR_T_AMDP' relation = zif_ccr_assessor=>relation-amdp
                target_type = 'INTF' target_name = 'IF_AMDP_MARKER_HDB' )
              ( object_type = 'CLAS' object_name = 'ZCL_CCR_T_CHILD'
                relation = zif_ccr_assessor=>relation-superclass
                target_type = 'CLAS' target_name = 'ZCL_CCR_T_PARENT' )
              ( object_type = 'INTF' object_name = 'ZIF_CCR_T_API'
                relation = zif_ccr_assessor=>relation-implementation
                target_type = 'CLAS' target_name = 'ZCL_CCR_T_IMPL' ) )
      msg = `Behavior definition of the pool, superclass, AMDP marker and implementing class; nothing ` &&
            `for the inactive version of a class` ).
  ENDMETHOD.

ENDCLASS.


"! The active DDL sources of CDS objects
CLASS ltc_ddl_sources DEFINITION FINAL FOR TESTING
  RISK LEVEL HARMLESS
  DURATION MEDIUM.

  PRIVATE SECTION.
    CLASS-DATA environment TYPE REF TO if_osql_test_environment.

    DATA cut TYPE REF TO zif_ccr_atc_reader.

    "! CDS object ZCCR_T_VIEW with an active source, ZCCR_T_DRAFT with an inactive one only.
    CLASS-METHODS class_setup.
    CLASS-METHODS class_teardown.
    METHODS setup.

    METHODS when_views_then_active_source FOR TESTING.

ENDCLASS.


CLASS ltc_ddl_sources IMPLEMENTATION.

  METHOD class_setup.
    DATA sources TYPE STANDARD TABLE OF ddddlsrc WITH EMPTY KEY.

    environment = cl_osql_test_environment=>create( i_dependency_list = VALUE #( ( 'DDDDLSRC' ) ) ).
    sources = VALUE #( ( ddlname = 'ZCCR_T_VIEW' as4local = 'A' source = `define view entity ZCCR_T_VIEW` )
                       ( ddlname = 'ZCCR_T_DRAFT' as4local = 'N' source = `define view entity ZCCR_T_DRAFT` ) ).
    environment->insert_test_data( sources ).
  ENDMETHOD.


  METHOD class_teardown.
    environment->destroy( ).
  ENDMETHOD.


  METHOD setup.
    cut = NEW zcl_ccr_atc_reader( ).
  ENDMETHOD.


  METHOD when_views_then_active_source.
    " ACT a class named like the view is no CDS object
    DATA(sources) = cut->ddl_sources( VALUE #( ( object_type = 'CLAS' object_name = 'ZCCR_T_VIEW' )
                                               ( object_type = 'DDLS' object_name = 'ZCCR_T_DRAFT' )
                                               ( object_type = 'DDLS' object_name = 'ZCCR_T_VIEW' ) ) ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals(
      act = sources
      exp = VALUE zif_ccr_atc_reader=>ddl_source_list(
              ( name = 'ZCCR_T_VIEW' source = `define view entity ZCCR_T_VIEW` ) )
      msg = `The active source of each CDS object; none for an inactive source, none for other types` ).
  ENDMETHOD.

ENDCLASS.


"! Usage of objects, of their procedures and their entry points
CLASS ltc_usage DEFINITION FINAL FOR TESTING
  RISK LEVEL HARMLESS
  DURATION MEDIUM.

  PRIVATE SECTION.
    CONSTANTS local_data TYPE susg_admin-usgid VALUE '0000000000000000000000000000A001'.
    CONSTANTS other_data TYPE susg_admin-usgid VALUE '0000000000000000000000000000A002'.

    CLASS-DATA environment TYPE REF TO if_osql_test_environment.

    DATA cut TYPE REF TO zif_ccr_usage_reader.

    "! In the local data, method READ of class ZCL_CCR_T_TOP ran 30 times under a transaction
    "! and 8 times under a report, method WRITE 12 times under the report. Another data set
    "! has 1000 runs of READ; program ZCCR_T_REPORT ran 5 times.
    CLASS-METHODS class_setup.
    CLASS-METHODS class_teardown.
    METHODS setup.

    METHODS when_object_then_sum FOR TESTING.
    METHODS when_procedures_then_each FOR TESTING.
    METHODS when_entry_points_then_roots FOR TESTING.

ENDCLASS.


CLASS ltc_usage IMPLEMENTATION.

  METHOD class_setup.
    DATA rows TYPE STANDARD TABLE OF susg_i_data WITH EMPTY KEY.

    environment = cl_osql_test_environment=>create( i_dependency_list = VALUE #( ( 'SUSG_I_DATA' ) ) ).
    rows = VALUE #(
      ( usgid = local_data obj_type = 'CLAS' obj_name = 'ZCL_CCR_T_TOP' classname = 'ZCL_CCR_T_TOP'
        sub_name = 'READ' roottype = 'T' rootname = 'ZCCR_T_TCODE' counter = 30 last_used = '20261001' )
      ( usgid = local_data obj_type = 'CLAS' obj_name = 'ZCL_CCR_T_TOP' classname = 'ZCL_CCR_T_TOP'
        sub_name = 'READ' roottype = 'S' rootname = 'ZCCR_T_REPORT' counter = 8 last_used = '20261020' )
      ( usgid = local_data obj_type = 'CLAS' obj_name = 'ZCL_CCR_T_TOP' classname = 'ZCL_CCR_T_TOP'
        sub_name = 'WRITE' roottype = 'S' rootname = 'ZCCR_T_REPORT' counter = 12 last_used = '20261021' )
      ( usgid = other_data obj_type = 'CLAS' obj_name = 'ZCL_CCR_T_TOP' classname = 'ZCL_CCR_T_TOP'
        sub_name = 'READ' roottype = 'T' rootname = 'ZCCR_T_TCODE' counter = 1000 last_used = '20261203' )
      ( usgid = local_data obj_type = 'PROG' obj_name = 'ZCCR_T_REPORT' sub_name = 'MAIN' roottype = 'S'
        rootname = 'ZCCR_T_REPORT' counter = 5 last_used = '20261021' ) ).
    environment->insert_test_data( rows ).
  ENDMETHOD.


  METHOD class_teardown.
    environment->destroy( ).
  ENDMETHOD.


  METHOD setup.
    cut = NEW zcl_ccr_usage_reader( ).
  ENDMETHOD.


  METHOD when_object_then_sum.
    " ACT
    DATA(usages) = cut->usages( usage_id = local_data
                                objects  = VALUE #( ( object_type = 'CLAS' object_name = 'ZCL_CCR_T_IDLE' )
                                                    ( object_type = 'CLAS' object_name = 'ZCL_CCR_T_TOP' ) ) ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals(
      act = usages
      exp = VALUE zif_ccr_assessor=>object_usages(
              ( object_type = 'CLAS' object_name = 'ZCL_CCR_T_TOP' executions = 50 last_used = '20261021' ) )
      msg = `The executions of the procedures of the object in this data set added up, the newest last ` &&
            `use; no row for an object that did not run, none for an object not asked for` ).
  ENDMETHOD.


  METHOD when_procedures_then_each.
    " ACT
    DATA(procedures) = cut->procedure_usages(
                         usage_id = local_data
                         objects  = VALUE #( ( object_type = 'CLAS' object_name = 'ZCL_CCR_T_TOP' ) ) ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals(
      act = procedures
      exp = VALUE zif_ccr_procedures=>procedure_usages(
              ( class_name = 'ZCL_CCR_T_TOP' name = 'READ' executions = 38 last_used = '20261020' )
              ( class_name = 'ZCL_CCR_T_TOP' name = 'WRITE' executions = 12 last_used = '20261021' ) )
      msg = `One row per procedure, its executions under every entry point added up` ).
  ENDMETHOD.


  METHOD when_entry_points_then_roots.
    " ACT
    DATA(entry_points) = cut->entry_points(
                           usage_id = local_data
                           objects  = VALUE #( ( object_type = 'CLAS' object_name = 'ZCL_CCR_T_TOP' ) ) ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals(
      act = entry_points
      exp = VALUE zif_ccr_assessor=>entry_point_list(
              ( object_type = 'CLAS' object_name = 'ZCL_CCR_T_TOP' root_type = 'S' root_name = 'ZCCR_T_REPORT'
                executions = 20 last_used = '20261021' )
              ( object_type = 'CLAS' object_name = 'ZCL_CCR_T_TOP' root_type = 'T' root_name = 'ZCCR_T_TCODE'
                executions = 30 last_used = '20261001' ) )
      msg = `One row per entry point of the object, the executions of its procedures under it added up` ).
  ENDMETHOD.

ENDCLASS.


"! The usage data sets, the one with the latest data first
CLASS ltc_data_sets DEFINITION FINAL FOR TESTING
  RISK LEVEL HARMLESS
  DURATION MEDIUM.

  PRIVATE SECTION.
    CLASS-DATA environment TYPE REF TO if_osql_test_environment.

    "! Two data sets: the local data up to 6 December, an imported one up to 21 September.
    CLASS-METHODS class_setup.
    CLASS-METHODS class_teardown.

    METHODS when_two_sets_then_latest FOR TESTING.

ENDCLASS.


CLASS ltc_data_sets IMPLEMENTATION.

  METHOD class_setup.
    DATA sets TYPE STANDARD TABLE OF susg_admin WITH EMPTY KEY.

    environment = cl_osql_test_environment=>create( i_dependency_list = VALUE #( ( 'SUSG_ADMIN' ) ) ).
    sets = VALUE #( ( usgid = '0000000000000000000000000000A002' kind = 'A' sysid = 'PRD'
                      date_from = '20260920' date_to = '20260921' )
                    ( usgid = '0000000000000000000000000000A001' kind = 'L' sysid = 'DEV'
                      date_from = '20251207' date_to = '20261206' ) ).
    environment->insert_test_data( sets ).
  ENDMETHOD.


  METHOD class_teardown.
    environment->destroy( ).
  ENDMETHOD.


  METHOD when_two_sets_then_latest.
    " ACT
    DATA(data_sets) = CAST zif_ccr_usage_reader( NEW zcl_ccr_usage_reader( ) )->data_sets( ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = lines( data_sets )
                                        exp = 2
                                        msg = `Every data set` ).
    cl_abap_unit_assert=>assert_equals( act = data_sets[ 1 ]-system_id
                                        exp = 'DEV'
                                        msg = `The data set with the latest data comes first` ).
  ENDMETHOD.

ENDCLASS.
