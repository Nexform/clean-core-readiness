CLASS ltc_ddl_scan DEFINITION FINAL FOR TESTING
  RISK LEVEL HARMLESS
  DURATION SHORT.

  PRIVATE SECTION.
    DATA cut TYPE REF TO zif_ccr_ddl_scan.

    METHODS setup.

    METHODS uses_of
      IMPORTING source        TYPE string
      RETURNING VALUE(result) TYPE zif_ccr_ddl_scan=>named_uses.

    METHODS when_view_then_entity_and_uses FOR TESTING.
    METHODS when_projection_then_selection FOR TESTING.
    METHODS when_redirected_then_assoc FOR TESTING.
    METHODS when_to_parent_then_assoc FOR TESTING.
    METHODS when_cardinality_words_assoc FOR TESTING.
    METHODS when_join_condition_then_none FOR TESTING.
    METHODS when_union_then_both FOR TESTING.
    METHODS when_comment_then_ignored FOR TESTING.
    METHODS when_literal_then_ignored FOR TESTING.
    METHODS when_table_function_then_class FOR TESTING.
    METHODS when_hierarchy_then_source FOR TESTING.
    METHODS when_namespace_then_kept FOR TESTING.
    METHODS when_classic_view_then_entity FOR TESTING.
    METHODS when_extension_then_no_entity FOR TESTING.
    METHODS when_parameters_then_name FOR TESTING.
    METHODS when_custom_entity_then_no_use FOR TESTING.
    METHODS when_empty_then_nothing FOR TESTING.

ENDCLASS.


CLASS ltc_ddl_scan IMPLEMENTATION.

  METHOD setup.
    cut = NEW zcl_ccr_ddl_scan( ).
  ENDMETHOD.


  METHOD uses_of.
    result = cut->content_of( source )-uses.
  ENDMETHOD.


  METHOD when_view_then_entity_and_uses.
    " ARRANGE
    DATA(source) = |@AccessControl.authorizationCheck: #CHECK\n| &&
                   |define root view entity ZI_Order\n| &&
                   |  as select from ZI_OrderBase as Base\n| &&
                   |    inner join   ZI_Customer  as Customer on Customer.Id = Base.CustomerId\n| &&
                   |  composition [0..*] of ZI_OrderItem as _Item\n| &&
                   |  association [0..1] to ZI_Currency as _Currency on $projection.Currency = _Currency.Code\n| &&
                   |\{ key Base.Id as Id, Base.Currency as Currency, _Item, _Currency \}|.

    " ACT
    DATA(content) = cut->content_of( source ).

    " ASSERT
    cl_abap_unit_assert=>assert_equals( act = content-entity
                                        exp = 'ZI_ORDER'
                                        msg = `The entity is the name after DEFINE ROOT VIEW ENTITY` ).
    cl_abap_unit_assert=>assert_equals(
      act = content-uses
      exp = VALUE zif_ccr_ddl_scan=>named_uses( ( name = 'ZI_CURRENCY' kind = zif_ccr_ddl_scan=>kind-association )
                                                ( name = 'ZI_CUSTOMER' kind = zif_ccr_ddl_scan=>kind-selection )
                                                ( name = 'ZI_ORDERBASE' kind = zif_ccr_ddl_scan=>kind-selection )
                                                ( name = 'ZI_ORDERITEM' kind = zif_ccr_ddl_scan=>kind-association ) )
      msg = `FROM and JOIN read, composition and association point to` ).
  ENDMETHOD.


  METHOD when_projection_then_selection.
    DATA(uses) = uses_of( |define root view entity ZC_Order provider contract transactional_query\n| &&
                          |  as projection on ZI_Order \{ key Id \}| ).

    cl_abap_unit_assert=>assert_equals(
      act = uses
      exp = VALUE zif_ccr_ddl_scan=>named_uses( ( name = 'ZI_ORDER' kind = zif_ccr_ddl_scan=>kind-selection ) )
      msg = `A projection reads the view it projects` ).
  ENDMETHOD.


  METHOD when_redirected_then_assoc.
    DATA(uses) = uses_of( |define root view entity ZC_Order as projection on ZI_Order\n| &&
                          |\{ key Id,\n| &&
                          |  _Item     : redirected to composition child ZC_OrderItem,\n| &&
                          |  _Customer : redirected to ZC_Customer \}| ).

    cl_abap_unit_assert=>assert_equals(
      act = uses
      exp = VALUE zif_ccr_ddl_scan=>named_uses( ( name = 'ZC_CUSTOMER' kind = zif_ccr_ddl_scan=>kind-association )
                                                ( name = 'ZC_ORDERITEM' kind = zif_ccr_ddl_scan=>kind-association )
                                                ( name = 'ZI_ORDER' kind = zif_ccr_ddl_scan=>kind-selection ) )
      msg = `A redirection points to its target` ).
  ENDMETHOD.


  METHOD when_to_parent_then_assoc.
    DATA(uses) = uses_of( |define view entity ZI_OrderItem as select from zorder_item\n| &&
                          |  association to parent ZI_Order as _Order on $projection.OrderId = _Order.Id\n| &&
                          |\{ key order_id as OrderId, _Order \}| ).

    cl_abap_unit_assert=>assert_true(
      act = xsdbool( line_exists( uses[ name = 'ZI_ORDER' kind = zif_ccr_ddl_scan=>kind-association ] ) )
      msg = `The parent is the target of an association` ).
    cl_abap_unit_assert=>assert_true(
      act = xsdbool( line_exists( uses[ name = 'ZORDER_ITEM' kind = zif_ccr_ddl_scan=>kind-selection ] ) )
      msg = `A table comes back like an entity; the caller drops what it does not know` ).
  ENDMETHOD.


  METHOD when_cardinality_words_assoc.
    DATA(uses) = uses_of( |define view entity ZI_Order as select from zorder\n| &&
                          |  association of many to one ZI_Customer as _Customer on 1 = 1\n| &&
                          |  composition of exact one to many ZI_OrderItem as _Item\n| &&
                          |\{ key id \}| ).

    cl_abap_unit_assert=>assert_true(
      act = xsdbool( line_exists( uses[ name = 'ZI_CUSTOMER' kind = zif_ccr_ddl_scan=>kind-association ] ) )
      msg = `ASSOCIATION OF MANY TO ONE: the words of the cardinality are skipped` ).
    cl_abap_unit_assert=>assert_true(
      act = xsdbool( line_exists( uses[ name = 'ZI_ORDERITEM' kind = zif_ccr_ddl_scan=>kind-association ] ) )
      msg = `COMPOSITION OF EXACT ONE TO MANY: the words of the cardinality are skipped` ).
    cl_abap_unit_assert=>assert_equals( act = lines( uses )
                                        exp = 3
                                        msg = `Each target once, although OF and TO both lead to it` ).
  ENDMETHOD.


  METHOD when_join_condition_then_none.
    DATA(uses) = uses_of( |define view entity ZI_A as select from ZI_B as B\n| &&
                          |  left outer join ZI_C as C on ZI_D.Id = B.Id \{ key B.Id \}| ).

    cl_abap_unit_assert=>assert_false(
      act = xsdbool( line_exists( uses[ name = 'ZI_D' ] ) )
      msg = `ON starts a join condition; only PROJECTION ON names a data source` ).
    cl_abap_unit_assert=>assert_equals( act = lines( uses )
                                        exp = 2
                                        msg = `ZI_B and ZI_C` ).
  ENDMETHOD.


  METHOD when_union_then_both.
    DATA(uses) = uses_of( |define view entity ZI_All as select from ZI_Open \{ key Id \}\n| &&
                          |  union all select from ZI_Closed \{ key Id \}| ).

    cl_abap_unit_assert=>assert_equals(
      act = uses
      exp = VALUE zif_ccr_ddl_scan=>named_uses( ( name = 'ZI_CLOSED' kind = zif_ccr_ddl_scan=>kind-selection )
                                                ( name = 'ZI_OPEN' kind = zif_ccr_ddl_scan=>kind-selection ) )
      msg = `Every branch of a union reads` ).
  ENDMETHOD.


  METHOD when_comment_then_ignored.
    DATA(uses) = uses_of( |// don't select from ZI_Hidden1\n| &&
                          |/* was: inner join ZI_Hidden2\n| &&
                          |   association to ZI_Hidden3 */\n| &&
                          |define view entity ZI_A as select from ZI_B -- not from ZI_Hidden4\n| &&
                          |\{ key Id \}| ).

    cl_abap_unit_assert=>assert_equals(
      act = uses
      exp = VALUE zif_ccr_ddl_scan=>named_uses( ( name = 'ZI_B' kind = zif_ccr_ddl_scan=>kind-selection ) )
      msg = `Line comments, also with an apostrophe, and block comments are left out` ).
  ENDMETHOD.


  METHOD when_literal_then_ignored.
    DATA(uses) = uses_of( |@EndUserText.label: 'Orders from ZI_Hidden1 -- joined to ZI_Hidden2'\n| &&
                          |@Consumption.valueHelpDefinition: [\{ entity: \{ name: 'ZI_Hidden3' \} \}]\n| &&
                          |define view entity ZI_A as select from ZI_B \{ key Id, 'to ZI_Hidden4' as Note \}| ).

    cl_abap_unit_assert=>assert_equals(
      act = uses
      exp = VALUE zif_ccr_ddl_scan=>named_uses( ( name = 'ZI_B' kind = zif_ccr_ddl_scan=>kind-selection ) )
      msg = `Text literals are left out, and what follows them is still read` ).
  ENDMETHOD.


  METHOD when_table_function_then_class.
    DATA(content) = cut->content_of( |define table function ZTF_Orders\n| &&
                                     |  with parameters p_date : abap.dats\n| &&
                                     |  returns \{ client : abap.clnt; id : abap.char(10); \}\n| &&
                                     |  implemented by method ZCL_ORDERS_AMDP=>read_orders;| ).

    cl_abap_unit_assert=>assert_equals( act = content-entity
                                        exp = 'ZTF_ORDERS'
                                        msg = `The entity after DEFINE TABLE FUNCTION` ).
    cl_abap_unit_assert=>assert_equals(
      act = content-uses
      exp = VALUE zif_ccr_ddl_scan=>named_uses( ( name = 'ZCL_ORDERS_AMDP' kind = zif_ccr_ddl_scan=>kind-method ) )
      msg = `The class of the implementing method` ).
  ENDMETHOD.


  METHOD when_hierarchy_then_source.
    DATA(content) = cut->content_of( |define hierarchy ZI_OrgHierarchy\n| &&
                                     |  as parent child hierarchy(\n| &&
                                     |    source ZI_OrgNode\n| &&
                                     |    child to parent association _Parent\n| &&
                                     |    start where ParentId is initial\n| &&
                                     |    siblings order by Id )\n| &&
                                     |\{ key Id, ParentId \}| ).

    cl_abap_unit_assert=>assert_equals( act = content-entity
                                        exp = 'ZI_ORGHIERARCHY'
                                        msg = `The entity after DEFINE HIERARCHY` ).
    cl_abap_unit_assert=>assert_true(
      act = xsdbool( line_exists( content-uses[ name = 'ZI_ORGNODE' kind = zif_ccr_ddl_scan=>kind-selection ] ) )
      msg = `A hierarchy reads its source` ).
  ENDMETHOD.


  METHOD when_namespace_then_kept.
    DATA(content) = cut->content_of( |define view entity /HEC1/I_Order as select from /hec1/i_orderbase\n| &&
                                     |\{ key id, amount / 100 as Amount \}| ).

    cl_abap_unit_assert=>assert_equals( act = content-entity
                                        exp = '/HEC1/I_ORDER'
                                        msg = `A name keeps its namespace` ).
    cl_abap_unit_assert=>assert_equals(
      act = content-uses
      exp = VALUE zif_ccr_ddl_scan=>named_uses( ( name = '/HEC1/I_ORDERBASE'
                                                  kind = zif_ccr_ddl_scan=>kind-selection ) )
      msg = `Upper case, with namespace; a division is no name` ).
  ENDMETHOD.


  METHOD when_classic_view_then_entity.
    DATA(content) = cut->content_of( |@AbapCatalog.sqlViewName: 'ZVORDER'\n| &&
                                     |define view ZI_OldOrder as select from ZI_Order \{ key Id, Flag as Define \}| ).

    cl_abap_unit_assert=>assert_equals( act = content-entity
                                        exp = 'ZI_OLDORDER'
                                        msg = `The entity of a view with an SQL view is the name after DEFINE VIEW` ).
  ENDMETHOD.


  METHOD when_extension_then_no_entity.
    DATA(content) = cut->content_of( |extend view entity ZI_Order with\n| &&
                                     |  association [1] to ZI_Plant as _Plant on _Plant.Id = Base.Plant\n| &&
                                     |\{ Base.Plant, _Plant \}| ).

    cl_abap_unit_assert=>assert_initial( act = content-entity
                                         msg = `An extension defines no entity` ).
    cl_abap_unit_assert=>assert_true(
      act = xsdbool( line_exists( content-uses[ name = 'ZI_PLANT' kind = zif_ccr_ddl_scan=>kind-association ] ) )
      msg = `Its association is read` ).
  ENDMETHOD.


  METHOD when_parameters_then_name.
    DATA(uses) = uses_of( |define view entity ZI_A with parameters p_from : abap.dats\n| &&
                          |  as select from ZI_B( p_date: $parameters.p_from ) as B \{ key B.Id \}| ).

    cl_abap_unit_assert=>assert_equals(
      act = uses
      exp = VALUE zif_ccr_ddl_scan=>named_uses( ( name = 'ZI_B' kind = zif_ccr_ddl_scan=>kind-selection ) )
      msg = `The name ends at the bracket of the parameters` ).
  ENDMETHOD.


  METHOD when_custom_entity_then_no_use.
    DATA(content) = cut->content_of( |@ObjectModel.query.implementedBy: 'ABAP:ZCL_ORDER_QUERY'\n| &&
                                     |define custom entity ZCE_Order \{ key Id : abap.char(10); \}| ).

    cl_abap_unit_assert=>assert_equals( act = content-entity
                                        exp = 'ZCE_ORDER'
                                        msg = `The entity after DEFINE CUSTOM ENTITY` ).
    cl_abap_unit_assert=>assert_initial( act = content-uses
                                         msg = `The query class runs as ABAP and has usage data of its own` ).
  ENDMETHOD.


  METHOD when_empty_then_nothing.
    cl_abap_unit_assert=>assert_initial( act = cut->content_of( `` )
                                         msg = `Nothing in, nothing out` ).
  ENDMETHOD.

ENDCLASS.
