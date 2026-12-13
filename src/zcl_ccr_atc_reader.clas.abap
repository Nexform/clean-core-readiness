"! <p class="shorttext synchronized" lang="EN">Reads ATC results through the classic ATC API</p>
"! Adapter of ZIF_CCR_ATC_READER. Runs come from the result header table SATC_AC_RESULTH, the
"! system they checked from their system context in SATC_AC_SYS, findings from
"! CL_SATC_API_FACTORY, their attributes from CL_SATC_API_MAPPINGS, titles of checks and messages
"! from CL_SATC_CI_CHECK_DIRECTORY, objects from TADIR, class categories and behavior definitions
"! from SEOCLASSDF, superclasses from SEOMETAREL, maintenance dialogs from TVDIR, BAdI classes
"! from ENHOBJ, changelogs from SYCM_CHLG_HEADER - as confirmed on S/4HANA 2025 (Z_CCR_PROBE,
"! SE24, SE16). Keeps the findings of the run it read last, so the details of one object are read
"! only when asked for.
CLASS zcl_ccr_atc_reader DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES zif_ccr_atc_reader.

  PRIVATE SECTION.
    TYPES package_names TYPE zif_ccr_atc_reader=>package_list.
    TYPES: BEGIN OF package_link,
             parent TYPE devclass,
             child  TYPE devclass,
           END OF package_link.
    TYPES package_links TYPE SORTED TABLE OF package_link WITH NON-UNIQUE KEY parent.
    TYPES:
      "! Title of a check and text of one of its messages
      BEGIN OF message_text,
        check   TYPE seoclsname,
        code    TYPE sci_errc,
        title   TYPE string,
        message TYPE string,
      END OF message_text.
    TYPES message_texts TYPE HASHED TABLE OF message_text WITH UNIQUE KEY check code.
    TYPES:
      "! An include that refers to an object of the list
      BEGIN OF reference,
        object_type TYPE zif_ccr_level_rules=>object_type,
        object_name TYPE zif_ccr_level_rules=>object_name,
        include     TYPE programm,
      END OF reference.
    TYPES reference_list TYPE STANDARD TABLE OF reference WITH EMPTY KEY.
    TYPES:
      "! An object a referring include belongs to; an include of several main programs belongs to
      "! each of their objects. An unknown object has an initial type and the include as name.
      BEGIN OF include_owner,
        include     TYPE programm,
        object_type TYPE zif_ccr_level_rules=>object_type,
        object_name TYPE zif_ccr_level_rules=>object_name,
      END OF include_owner.
    TYPES include_owner_list TYPE SORTED TABLE OF include_owner WITH NON-UNIQUE KEY include.
    TYPES: BEGIN OF include_row,
             include TYPE programm,
           END OF include_row.
    TYPES include_list TYPE SORTED TABLE OF include_row WITH UNIQUE KEY include.
    TYPES: BEGIN OF program_kind,
             name TYPE trdir-name,
             subc TYPE trdir-subc,
           END OF program_kind.
    TYPES program_kind_list TYPE SORTED TABLE OF program_kind WITH UNIQUE KEY name.
    TYPES: BEGIN OF main_program,
             include TYPE d010inc-include,
             master  TYPE d010inc-master,
           END OF main_program.
    TYPES main_program_list TYPE SORTED TABLE OF main_program WITH NON-UNIQUE KEY include.
    TYPES:
      "! A function group and the name of its main program
      BEGIN OF group_program,
        object_type  TYPE zif_ccr_level_rules=>object_type,
        object_name  TYPE zif_ccr_level_rules=>object_name,
        main_program TYPE tfdir-pname,
      END OF group_program.
    TYPES group_program_list TYPE STANDARD TABLE OF group_program WITH EMPTY KEY.
    TYPES:
      "! A behavior pool and its behavior definition
      BEGIN OF pool_definition,
        pool_name TYPE seoclassdf-clsname,
        bdef_name TYPE seoclassdf-refclsname,
      END OF pool_definition.
    TYPES pool_definition_list TYPE SORTED TABLE OF pool_definition WITH UNIQUE KEY pool_name.
    TYPES definition_range TYPE RANGE OF seoclassdf-refclsname.
    TYPES:
      "! The object an include belongs to by its name; TEST_FRAME for a test frame of SE37
      BEGIN OF named_object,
        object_type TYPE zif_ccr_level_rules=>object_type,
        object_name TYPE zif_ccr_level_rules=>object_name,
        test_frame  TYPE abap_bool,
      END OF named_object.

    CONSTANTS:
      "! Names of the finding attributes, as CL_SATC_API_MAPPINGS gives them (probe 1.3)
      BEGIN OF attribute,
        ref_object_type TYPE string VALUE `REF_OBJ_TYPE`,
        ref_object_name TYPE string VALUE `REF_OBJ_NAME`,
        successor       TYPE string VALUE `ADD_INFO`,
      END OF attribute.

    "! The findings of the run FINDINGS read last
    DATA last_findings TYPE scit_rest.
    DATA mappings TYPE REF TO cl_satc_api_mappings.
    DATA check_directory TYPE REF TO if_satc_ci_check_directory.
    "! Texts of the messages asked for so far
    DATA texts TYPE message_texts.

    CONSTANTS whole_object TYPE tadir-pgmid VALUE 'R3TR'.
    "! Packages in one SELECT of the objects: the database takes at most 32767 values in one
    "! statement, and a pattern such as * reaches tens of thousands of packages
    CONSTANTS packages_per_select TYPE i VALUE 1000.
    "! Names of the local packages: $TMP and every other package that starts with $
    CONSTANTS local_packages TYPE c LENGTH 2 VALUE '$%'.
    "! Generation flag of an object that was not generated (domain GENFLAG). X (generated,
    "! preserved in the upgrade) and T (generated, can be deleted in the upgrade) are not
    "! custom code, e.g. the /1BCDWB/* and CLR_* classes in $TMP, so they are not assessed
    CONSTANTS not_generated TYPE tadir-genflag VALUE space.
    CONSTANTS class_type TYPE zif_ccr_level_rules=>object_type VALUE 'CLAS'.
    "! Active version of a class in SEOCLASSDF
    CONSTANTS active_version TYPE seoclassdf-version VALUE '1'.
    "! Category of a behavior pool in SEOCLASSDF: the BPCL classes of probe 1.4 have it; its
    "! REFCLSNAME is the behavior definition (probe 1.6)
    CONSTANTS behavior_pool_category TYPE seoclassdf-category VALUE '06'.
    "! Relation type of a superclass in SEOMETAREL (probe 1.6; 1 is an interface)
    CONSTANTS inheritance TYPE seometarel-reltype VALUE '2'.
    CONSTANTS implementation TYPE seometarel-reltype VALUE '1'.
    "! Interface of every AMDP class (probe 1.8: none of them has usage data)
    CONSTANTS amdp_marker TYPE seometarel-refclsname VALUE 'IF_AMDP_MARKER_HDB'.
    CONSTANTS interface_type TYPE zif_ccr_level_rules=>object_type VALUE 'INTF'.
    CONSTANTS behavior_type TYPE zif_ccr_level_rules=>object_type VALUE 'BDEF'.
    CONSTANTS function_group_type TYPE zif_ccr_level_rules=>object_type VALUE 'FUGR'.
    CONSTANTS program_type TYPE zif_ccr_level_rules=>object_type VALUE 'PROG'.
    CONSTANTS table_type TYPE zif_ccr_level_rules=>object_type VALUE 'TABL'.
    CONSTANTS enhancement_type TYPE zif_ccr_level_rules=>object_type VALUE 'ENHO'.
    CONSTANTS view_type TYPE zif_ccr_level_rules=>object_type VALUE 'DDLS'.
    "! Active version of a DDL source in DDDDLSRC (probe 1.9: not every CDS object has one)
    CONSTANTS active_source TYPE ddddlsrc-as4local VALUE 'A'.
    CONSTANTS service_binding_type TYPE zif_ccr_level_rules=>object_type VALUE 'SRVB'.
    "! ENHOBJ: the class of a BAdI implementation is an element of type CLAS used as USEO
    "! (probe 1.6)
    CONSTANTS badi_class_usage TYPE enhobj-elemusage VALUE 'USEO'.
    "! Activity "display" of the authorization object S_DEVELOP
    CONSTANTS display_activity TYPE c LENGTH 2 VALUE '03'.
    "! CROSS type of a call of a function module (probe 1.7)
    CONSTANTS function_call TYPE cross-type VALUE 'F'.
    CONSTANTS:
      "! Program type (TRDIR-SUBC) of an include, of a behavior definition and of a subroutine pool
      "! such as a test frame of SE37 (probe 1.8): their names are read by the name rule
      BEGIN OF named_kind,
        include    TYPE trdir-subc VALUE 'I',
        behavior   TYPE trdir-subc VALUE 'B',
        subroutine TYPE trdir-subc VALUE 'S',
      END OF named_kind.
    "! Includes of classes, interfaces and behavior definitions: the name padded with = to 30
    "! characters, then one of these suffixes; FT is a test frame of SE37 (probe 1.8)
    CONSTANTS padded_length TYPE i VALUE 30.
    CONSTANTS include_suffixes TYPE string
              VALUE `^(CU|CO|CI|CP|CT|CCDEF|CCIMP|CCMAC|CCAU|CM[0-9A-Z]{3}|IU|IP|BD|FT)$`.
    CONSTANTS test_frame_suffix TYPE string VALUE `FT`.

    "! Title of the check and text of the message, read once per check and message code.
    METHODS text_of
      IMPORTING check         TYPE seoclsname
                code          TYPE sci_errc
      RETURNING VALUE(result) TYPE message_text.

    "! Adds the objects of one block of packages, as OBJECTS selects them.
    METHODS objects_of_block
      IMPORTING block        TYPE zif_ccr_atc_reader=>package_range
                object_types TYPE zif_ccr_atc_reader=>object_type_range
      CHANGING  objects      TYPE zif_ccr_classifier=>object_keys.

    "! The packages of the range and, level by level, all packages below them.
    METHODS with_subpackages
      IMPORTING packages      TYPE zif_ccr_atc_reader=>package_range
      RETURNING VALUE(result) TYPE package_names.

    METHODS pool_relations
      IMPORTING objects       TYPE zif_ccr_classifier=>object_keys
      RETURNING VALUE(result) TYPE zif_ccr_assessor=>object_relations.

    METHODS superclass_relations
      IMPORTING objects       TYPE zif_ccr_classifier=>object_keys
      RETURNING VALUE(result) TYPE zif_ccr_assessor=>object_relations.

    METHODS amdp_relations
      IMPORTING objects       TYPE zif_ccr_classifier=>object_keys
      RETURNING VALUE(result) TYPE zif_ccr_assessor=>object_relations.

    "! The table or view of each function group that is a maintenance dialog (TVDIR-AREA).
    METHODS maintenance_relations
      IMPORTING objects       TYPE zif_ccr_classifier=>object_keys
      RETURNING VALUE(result) TYPE zif_ccr_assessor=>object_relations.

    "! The enhancement implementation of each BAdI implementation class (ENHOBJ).
    METHODS enhancement_relations
      IMPORTING objects       TYPE zif_ccr_classifier=>object_keys
      RETURNING VALUE(result) TYPE zif_ccr_assessor=>object_relations.

    "! The service bindings that expose each CDS view: SRVD_RT_ENTITIES, then SRVB_SERVICES.
    METHODS service_relations
      IMPORTING objects       TYPE zif_ccr_classifier=>object_keys
      RETURNING VALUE(result) TYPE zif_ccr_assessor=>object_relations.

    "! The classes that implement each interface (SEOMETAREL).
    METHODS implementation_relations
      IMPORTING objects       TYPE zif_ccr_classifier=>object_keys
      RETURNING VALUE(result) TYPE zif_ccr_assessor=>object_relations.

    "! The behavior pools of the list with their behavior definitions.
    METHODS pools_of
      IMPORTING objects       TYPE zif_ccr_classifier=>object_keys
      RETURNING VALUE(result) TYPE pool_definition_list.

    "! All pools of the behavior definitions of the pools, also pools outside the list.
    METHODS families_of
      IMPORTING pools         TYPE pool_definition_list
      RETURNING VALUE(result) TYPE pool_definition_list.

    "! Includes that refer to a class, interface, CDS view or behavior definition of the list
    "! (where-used index).
    METHODS index_references
      IMPORTING objects       TYPE zif_ccr_classifier=>object_keys
      RETURNING VALUE(result) TYPE reference_list.

    "! Includes that refer to the behavior definition of a pool.
    METHODS behavior_references
      IMPORTING pools         TYPE pool_definition_list
      RETURNING VALUE(result) TYPE reference_list.

    "! The function groups among the objects, each with the name of its main program.
    METHODS groups_among
      IMPORTING objects       TYPE zif_ccr_classifier=>object_keys
      RETURNING VALUE(result) TYPE group_program_list.

    "! Includes that call a function module of a function group of the list.
    METHODS function_references
      IMPORTING objects       TYPE zif_ccr_classifier=>object_keys
      RETURNING VALUE(result) TYPE reference_list.

    "! Includes that name a program of the list, and main programs of an include program.
    METHODS program_references
      IMPORTING objects       TYPE zif_ccr_classifier=>object_keys
      RETURNING VALUE(result) TYPE reference_list.

    "! The objects the referring includes belong to.
    METHODS owners_of
      IMPORTING references    TYPE reference_list
      RETURNING VALUE(result) TYPE include_owner_list.

    METHODS program_kinds_of
      IMPORTING includes      TYPE include_list
      RETURNING VALUE(result) TYPE program_kind_list.

    METHODS main_programs_of
      IMPORTING includes      TYPE include_list
      RETURNING VALUE(result) TYPE main_program_list.

    "! The objects one include belongs to: by its name, by its main programs, or the program
    "! itself; none for a test frame of SE37.
    METHODS owners_of_include
      IMPORTING include_name  TYPE programm
                kinds         TYPE program_kind_list
                mains         TYPE main_program_list
      RETURNING VALUE(result) TYPE include_owner_list.

    "! The object an include of a class, interface or behavior definition belongs to by its name.
    METHODS object_by_name
      IMPORTING program_name  TYPE csequence
      RETURNING VALUE(result) TYPE named_object.

    "! The object of a main program: a function group when the name is SAPL and the name of
    "! the group, after the namespace if there is one; a class or interface pool; otherwise
    "! the program.
    METHODS object_of_program
      IMPORTING program_name  TYPE csequence
      RETURNING VALUE(result) TYPE named_object.

    "! The main program of a function group: SAPL and the name of the group, after the
    "! namespace of the group if it has one.
    METHODS main_program_of
      IMPORTING group_name    TYPE csequence
      RETURNING VALUE(result) TYPE tfdir-pname.

    "! REFERRER relations from the references, without own includes and, for a behavior pool,
    "! without its behavior definition and the other pools of it.
    METHODS referrer_relations
      IMPORTING references    TYPE reference_list
                owners        TYPE include_owner_list
                families      TYPE pool_definition_list
      RETURNING VALUE(result) TYPE zif_ccr_assessor=>object_relations.

    "! Turns the relations whose referring object lies in a local package into LOCAL REFERRER
    "! relations. The package tells local code apart, names do not (probe 1.9: local test
    "! programs follow no naming rule).
    METHODS mark_local_referrers
      CHANGING relations TYPE zif_ccr_assessor=>object_relations.

    METHODS is_referrer
      IMPORTING reference     TYPE reference
                owner         TYPE include_owner
                families      TYPE pool_definition_list
      RETURNING VALUE(result) TYPE abap_bool.

    "! The children of the parents that are not known yet.
    "!
    "! @parameter known  | Packages found so far - a package seen before is not followed again
    "! @parameter result | The new children
    METHODS children_of
      IMPORTING parents       TYPE package_names
                links         TYPE package_links
                known         TYPE package_names
      RETURNING VALUE(result) TYPE package_names.

ENDCLASS.


CLASS zcl_ccr_atc_reader IMPLEMENTATION.

  METHOD zif_ccr_atc_reader~runs.
    " SYSTEM_IX of the run is its system context; DATA_SOURCE_ID of the run is the object
    " provider, empty for a run on the objects of this system (Z_CCR_PROBE 1.7 and 1.8)
    SELECT FROM satc_ac_resulth AS run_header
      LEFT OUTER JOIN satc_ac_sys AS system_context
        ON system_context~system_ix = run_header~system_ix
      FIELDS run_header~display_id, run_header~title, run_header~run_series_name,
             run_header~scheduled_on_ts, run_header~is_central_run,
             system_context~system_id, run_header~data_source_id
      WHERE run_header~chk_profile_name = @check_variant
        AND run_header~is_complete      = @abap_true
      ORDER BY run_header~scheduled_on_ts DESCENDING
      INTO TABLE @result.
  ENDMETHOD.


  METHOD zif_ccr_atc_reader~display_allowed.
    AUTHORITY-CHECK OBJECT 'S_DEVELOP'
                    ID 'DEVCLASS' DUMMY
                    ID 'OBJTYPE' DUMMY
                    ID 'OBJNAME' DUMMY
                    ID 'P_GROUP' DUMMY
                    ID 'ACTVT' FIELD display_activity.
    result = xsdbool( sy-subrc = 0 ).
  ENDMETHOD.


  METHOD zif_ccr_atc_reader~findings.
    DATA access TYPE REF TO if_satc_result_access.
    DATA atc_findings TYPE scit_rest.

    TRY.
        access ?= NEW cl_satc_api_factory( )->create_result_access( result_id ).
        access->get_findings( IMPORTING e_findings = atc_findings ).
      CATCH cx_satc_failure INTO DATA(failure).
        " wrapped at the boundary: the core and the report know the exception of the tool only
        RAISE EXCEPTION NEW zcx_ccr_read_failure( reason   = failure->get_text( )
                                                  previous = failure ).
    ENDTRY.
    last_findings = atc_findings.

    result = VALUE #( FOR atc_finding IN atc_findings
                      ( object_type = atc_finding-objtype
                        object_name = atc_finding-objname
                        check_name  = atc_finding-test
                        code        = atc_finding-code
                        kind        = atc_finding-kind ) ).
  ENDMETHOD.


  METHOD zif_ccr_atc_reader~finding_details.
    IF mappings IS NOT BOUND.
      mappings = NEW #( ).
      check_directory = cl_satc_ci_check_directory=>get_check_directory( ).
    ENDIF.

    LOOP AT last_findings REFERENCE INTO DATA(finding)
         WHERE objtype = object_type AND objname = object_name.
      " the attributes are packed in the finding; unpacking them takes a moment, so only here
      DATA(attributes) = mappings->extract_attributes( finding->* ).
      DATA(text) = text_of( check = finding->test
                            code  = finding->code ).
      INSERT VALUE #( check_name      = finding->test
                      check_title     = text-title
                      code            = finding->code
                      message         = text-message
                      kind            = finding->kind
                      sub_object      = finding->sobjname
                      line            = finding->line
                      ref_object_type = VALUE #( attributes[ name = attribute-ref_object_type ]-value OPTIONAL )
                      ref_object_name = VALUE #( attributes[ name = attribute-ref_object_name ]-value OPTIONAL )
                      successor       = VALUE #( attributes[ name = attribute-successor ]-value OPTIONAL ) )
             INTO TABLE result.
    ENDLOOP.
  ENDMETHOD.


  METHOD text_of.
    IF line_exists( texts[ check = check code = code ] ).
      result = texts[ check = check code = code ].
      RETURN.
    ENDIF.

    check_directory->get_check_title_and_message( EXPORTING i_check         = check
                                                            i_check_code    = code
                                                  IMPORTING e_check_title   = DATA(title)
                                                            e_check_message = DATA(message) ).
    result = VALUE #( check   = check
                      code    = code
                      title   = title
                      message = message ).
    INSERT result INTO TABLE texts.
  ENDMETHOD.


  METHOD zif_ccr_atc_reader~relations.
    IF objects IS INITIAL.
      RETURN.
    ENDIF.
    result = pool_relations( objects ).
    INSERT LINES OF superclass_relations( objects ) INTO TABLE result.
    INSERT LINES OF amdp_relations( objects ) INTO TABLE result.
    INSERT LINES OF maintenance_relations( objects ) INTO TABLE result.
    INSERT LINES OF enhancement_relations( objects ) INTO TABLE result.
    INSERT LINES OF service_relations( objects ) INTO TABLE result.
    INSERT LINES OF implementation_relations( objects ) INTO TABLE result.
  ENDMETHOD.


  METHOD service_relations.
    IF objects IS INITIAL.
      RETURN.
    ENDIF.
    " a service definition exposes CDS entities, a service binding publishes the service
    " definition (probe 1.7); the entity has the name of its DDL source
    SELECT FROM @objects AS checked
      INNER JOIN srvd_rt_entities AS exposure
        ON exposure~exposed_artifact = checked~object_name
      INNER JOIN srvb_services AS publication
        ON publication~srvdname = exposure~srvdname
      FIELDS checked~object_type, checked~object_name, publication~srvb_name
      WHERE checked~object_type = @view_type
      GROUP BY checked~object_type, checked~object_name, publication~srvb_name
      ORDER BY checked~object_type, checked~object_name, publication~srvb_name
      INTO TABLE @DATA(exposures).
    result = VALUE #( FOR exposed IN exposures
                      ( object_type = exposed-object_type
                        object_name = exposed-object_name
                        relation    = zif_ccr_assessor=>relation-service
                        target_type = service_binding_type
                        target_name = exposed-srvb_name ) ).
  ENDMETHOD.


  METHOD implementation_relations.
    IF objects IS INITIAL.
      RETURN.
    ENDIF.
    SELECT FROM @objects AS checked INNER JOIN seometarel AS metarel
        ON metarel~refclsname = checked~object_name
      FIELDS checked~object_type, checked~object_name, metarel~clsname
      WHERE checked~object_type = @interface_type
        AND metarel~version     = @active_version
        AND metarel~reltype     = @implementation
      ORDER BY checked~object_type, checked~object_name, metarel~clsname
      INTO TABLE @DATA(implementers).
    result = VALUE #( FOR implementer IN implementers
                      ( object_type = implementer-object_type
                        object_name = implementer-object_name
                        relation    = zif_ccr_assessor=>relation-implementation
                        target_type = class_type
                        target_name = implementer-clsname ) ).
  ENDMETHOD.


  METHOD maintenance_relations.
    IF objects IS INITIAL.
      RETURN.
    ENDIF.
    " TVDIR names the function group of the maintenance dialog of a table or view in AREA
    SELECT FROM @objects AS checked INNER JOIN tvdir AS maintenance_view
        ON maintenance_view~area = checked~object_name
      FIELDS checked~object_type, checked~object_name, maintenance_view~tabname
      WHERE checked~object_type = @function_group_type
      ORDER BY checked~object_type, checked~object_name, maintenance_view~tabname
      INTO TABLE @DATA(maintenance_views).
    result = VALUE #( FOR view_row IN maintenance_views
                      ( object_type = view_row-object_type
                        object_name = view_row-object_name
                        relation    = zif_ccr_assessor=>relation-maintenance
                        target_type = table_type
                        target_name = view_row-tabname ) ).
  ENDMETHOD.


  METHOD enhancement_relations.
    IF objects IS INITIAL.
      RETURN.
    ENDIF.
    SELECT FROM @objects AS checked INNER JOIN enhobj AS enhancement_element
        ON  enhancement_element~obj_type = checked~object_type
        AND enhancement_element~obj_name = checked~object_name
      FIELDS checked~object_type, checked~object_name, enhancement_element~enhname
      WHERE checked~object_type = @class_type
        AND enhancement_element~elemusage   = @badi_class_usage
      GROUP BY checked~object_type, checked~object_name, enhancement_element~enhname
      ORDER BY checked~object_type, checked~object_name, enhancement_element~enhname
      INTO TABLE @DATA(badi_classes).
    result = VALUE #( FOR badi_class IN badi_classes
                      ( object_type = badi_class-object_type
                        object_name = badi_class-object_name
                        relation    = zif_ccr_assessor=>relation-enhancement
                        target_type = enhancement_type
                        target_name = badi_class-enhname ) ).
  ENDMETHOD.


  METHOD pool_relations.
    IF objects IS INITIAL.
      RETURN.
    ENDIF.
    SELECT FROM @objects AS checked INNER JOIN seoclassdf AS class
        ON class~clsname = checked~object_name
      FIELDS checked~object_type, checked~object_name, class~refclsname
      WHERE checked~object_type = @class_type
        AND class~version       = @active_version
        AND class~category      = @behavior_pool_category
      ORDER BY checked~object_type, checked~object_name
      INTO TABLE @DATA(pools).
    result = VALUE #( FOR pool IN pools
                      ( object_type = pool-object_type
                        object_name = pool-object_name
                        relation    = zif_ccr_assessor=>relation-behavior_definition
                        target_type = behavior_type
                        target_name = pool-refclsname ) ).
  ENDMETHOD.


  METHOD superclass_relations.
    IF objects IS INITIAL.
      RETURN.
    ENDIF.
    SELECT FROM @objects AS checked INNER JOIN seometarel AS metarel
        ON metarel~clsname = checked~object_name
      FIELDS checked~object_type, checked~object_name, metarel~refclsname
      WHERE checked~object_type = @class_type
        AND metarel~version     = @active_version
        AND metarel~reltype     = @inheritance
      ORDER BY checked~object_type, checked~object_name
      INTO TABLE @DATA(superclasses).
    result = VALUE #( FOR superclass IN superclasses
                      ( object_type = superclass-object_type
                        object_name = superclass-object_name
                        relation    = zif_ccr_assessor=>relation-superclass
                        target_type = class_type
                        target_name = superclass-refclsname ) ).
  ENDMETHOD.


  METHOD amdp_relations.
    IF objects IS INITIAL.
      RETURN.
    ENDIF.
    SELECT FROM @objects AS checked INNER JOIN seometarel AS metarel
        ON metarel~clsname = checked~object_name
      FIELDS checked~object_type, checked~object_name
      WHERE checked~object_type = @class_type
        AND metarel~version     = @active_version
        AND metarel~reltype     = @implementation
        AND metarel~refclsname  = @amdp_marker
      ORDER BY checked~object_type, checked~object_name
      INTO TABLE @DATA(amdp_classes).
    result = VALUE #( FOR amdp_class IN amdp_classes
                      ( object_type = amdp_class-object_type
                        object_name = amdp_class-object_name
                        relation    = zif_ccr_assessor=>relation-amdp
                        target_type = interface_type
                        target_name = amdp_marker ) ).
  ENDMETHOD.


  METHOD zif_ccr_atc_reader~finding_places.
    result = VALUE #( FOR atc_finding IN last_findings
                      ( object_type = atc_finding-objtype
                        object_name = atc_finding-objname
                        check_name  = atc_finding-test
                        code        = atc_finding-code
                        kind        = atc_finding-kind
                        include     = atc_finding-sobjname
                        line        = atc_finding-line ) ).
  ENDMETHOD.


  METHOD zif_ccr_atc_reader~source_of.
    IF include IS INITIAL.
      RETURN.
    ENDIF.
    READ REPORT include INTO result.
    IF sy-subrc <> 0.
      CLEAR result.
    ENDIF.
  ENDMETHOD.


  METHOD zif_ccr_atc_reader~ddl_sources.
    IF objects IS INITIAL.
      RETURN.
    ENDIF.
    " the name of a CDS object in TADIR is the name of its DDL source (probe 1.9)
    SELECT FROM @objects AS checked INNER JOIN ddddlsrc AS definition
        ON definition~ddlname = checked~object_name
      FIELDS checked~object_name AS name, definition~source
      WHERE checked~object_type = @view_type
        AND definition~as4local = @active_source
      ORDER BY checked~object_name
      INTO CORRESPONDING FIELDS OF TABLE @result.
  ENDMETHOD.


  METHOD zif_ccr_atc_reader~package_tree.
    SELECT FROM tdevc
      FIELDS devclass AS package, parentcl AS parent
      WHERE parentcl <> @space
      ORDER BY devclass
      INTO CORRESPONDING FIELDS OF TABLE @result.
  ENDMETHOD.


  METHOD zif_ccr_atc_reader~changelogs.
    " the changelog is uploaded into the ATC system after note 3758771 (probes 1.5, 1.6)
    SELECT FROM sycm_chlg_header
      FIELDS release_from, patch_level_from, release_to, patch_level_to
      ORDER BY release_to DESCENDING, patch_level_to DESCENDING, release_from, patch_level_from
      INTO TABLE @result.
  ENDMETHOD.


  METHOD zif_ccr_atc_reader~referrers.
    IF objects IS INITIAL.
      RETURN.
    ENDIF.
    DATA(pools) = pools_of( objects ).
    DATA(references) = index_references( objects ).
    INSERT LINES OF behavior_references( pools ) INTO TABLE references.
    INSERT LINES OF function_references( objects ) INTO TABLE references.
    INSERT LINES OF program_references( objects ) INTO TABLE references.
    SORT references BY object_type object_name include.
    DELETE ADJACENT DUPLICATES FROM references COMPARING ALL FIELDS.
    result = referrer_relations( references = references
                                 owners     = owners_of( references )
                                 families   = families_of( pools ) ).
    mark_local_referrers( CHANGING relations = result ).
  ENDMETHOD.


  METHOD mark_local_referrers.
    DATA referring TYPE zif_ccr_classifier=>object_keys.

    LOOP AT relations REFERENCE INTO DATA(relation) WHERE target_type IS NOT INITIAL.
      INSERT VALUE #( object_type = relation->target_type
                      object_name = relation->target_name ) INTO TABLE referring.
    ENDLOOP.
    IF referring IS INITIAL.
      RETURN.
    ENDIF.
    SELECT FROM @referring AS referrer INNER JOIN tadir AS entry
        ON  entry~object   = referrer~object_type
        AND entry~obj_name = referrer~object_name
      FIELDS referrer~object_type, referrer~object_name
      WHERE entry~pgmid     = @whole_object
        AND entry~devclass LIKE @local_packages
      ORDER BY referrer~object_type, referrer~object_name
      INTO TABLE @DATA(local_objects).
    LOOP AT relations REFERENCE INTO relation.
      IF line_exists( local_objects[ object_type = relation->target_type
                                     object_name = relation->target_name ] ).
        relation->relation = zif_ccr_assessor=>relation-local_referrer.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.


  METHOD pools_of.
    IF objects IS INITIAL.
      RETURN.
    ENDIF.
    SELECT FROM @objects AS checked INNER JOIN seoclassdf AS class
        ON class~clsname = checked~object_name
      FIELDS class~clsname, class~refclsname
      WHERE checked~object_type = @class_type
        AND class~version       = @active_version
        AND class~category      = @behavior_pool_category
      ORDER BY class~clsname
      INTO TABLE @result.
  ENDMETHOD.


  METHOD families_of.
    DATA(definitions) = VALUE definition_range( FOR pool IN pools
                                                ( sign   = 'I'
                                                  option = 'EQ'
                                                  low    = pool-bdef_name ) ).
    IF definitions IS INITIAL.
      RETURN.
    ENDIF.
    SELECT FROM seoclassdf
      FIELDS clsname, refclsname
      WHERE refclsname IN @definitions
        AND version     = @active_version
        AND category    = @behavior_pool_category
      ORDER BY clsname
      INTO TABLE @result.
  ENDMETHOD.


  METHOD index_references.
    IF objects IS INITIAL.
      RETURN.
    ENDIF.
    " a component of a class (<class>\ME:...) never shows without a row for the class (probe 1.8);
    " a CDS entity shows by its name, which is the name of its DDL source and of its behavior
    " definition, and its users include behavior definitions (...BD includes, probes 1.6, 1.7)
    SELECT FROM @objects AS checked INNER JOIN wbcrossgt AS used_in
        ON used_in~name = checked~object_name
      FIELDS checked~object_type, checked~object_name, used_in~include
      WHERE checked~object_type = @class_type
         OR checked~object_type = @interface_type
         OR checked~object_type = @view_type
         OR checked~object_type = @behavior_type
      GROUP BY checked~object_type, checked~object_name, used_in~include
      ORDER BY checked~object_type, checked~object_name, used_in~include
      INTO TABLE @result.
  ENDMETHOD.


  METHOD behavior_references.
    IF pools IS INITIAL.
      RETURN.
    ENDIF.
    " the behavior definition has the name of its root entity, which the where-used index files
    SELECT FROM @pools AS pool_row INNER JOIN wbcrossgt AS used_in
        ON used_in~name = pool_row~bdef_name
      FIELDS pool_row~pool_name, used_in~include
      GROUP BY pool_row~pool_name, used_in~include
      ORDER BY pool_row~pool_name, used_in~include
      INTO TABLE @DATA(entries).
    result = VALUE #( FOR entry IN entries
                      ( object_type = class_type
                        object_name = entry-pool_name
                        include     = entry-include ) ).
  ENDMETHOD.


  METHOD zif_ccr_atc_reader~function_modules.
    DATA(groups) = groups_among( objects ).
    IF groups IS INITIAL.
      RETURN.
    ENDIF.
    " TFDIR has the function modules of a main program with the number of their include. The
    " rows are read with the types of the table and moved afterwards: the result has types of
    " its own, which a SELECT into it does not accept
    SELECT FROM @groups AS group_row
      INNER JOIN tfdir AS function_module
        ON function_module~pname = group_row~main_program
      FIELDS group_row~object_name    AS function_group,
             function_module~funcname AS function_module,
             function_module~include  AS include_number
      ORDER BY group_row~object_name, function_module~funcname
      INTO TABLE @DATA(modules).
    result = VALUE #( FOR module IN modules
                      ( function_group  = module-function_group
                        function_module = module-function_module
                        include_number  = module-include_number ) ).
  ENDMETHOD.


  METHOD groups_among.
    result = VALUE #( FOR checked IN objects
                      WHERE ( object_type = function_group_type )
                      ( object_type  = checked-object_type
                        object_name  = checked-object_name
                        main_program = main_program_of( checked-object_name ) ) ).
  ENDMETHOD.


  METHOD function_references.
    DATA(groups) = groups_among( objects ).
    IF groups IS INITIAL.
      RETURN.
    ENDIF.
    " function modules are not in the where-used index, their callers are in CROSS (probe 1.8)
    SELECT FROM @groups AS group_row
      INNER JOIN tfdir AS function_module
        ON function_module~pname = group_row~main_program
      INNER JOIN cross AS caller
        ON caller~name = function_module~funcname
      FIELDS group_row~object_type, group_row~object_name, caller~include
      WHERE caller~type = @function_call
      GROUP BY group_row~object_type, group_row~object_name, caller~include
      ORDER BY group_row~object_type, group_row~object_name, caller~include
      INTO TABLE @result.
  ENDMETHOD.


  METHOD program_references.
    IF objects IS INITIAL.
      RETURN.
    ENDIF.
    " any CROSS entry that names the program: SUBMIT and others
    SELECT FROM @objects AS checked INNER JOIN cross AS caller
        ON caller~name = checked~object_name
      FIELDS checked~object_type, checked~object_name, caller~include
      WHERE checked~object_type = @program_type
      GROUP BY checked~object_type, checked~object_name, caller~include
      ORDER BY checked~object_type, checked~object_name, caller~include
      INTO TABLE @result.
    " an include program runs inside its main programs
    SELECT FROM @objects AS checked INNER JOIN d010inc AS inclusion
        ON inclusion~include = checked~object_name
      FIELDS checked~object_type, checked~object_name, inclusion~master
      WHERE checked~object_type = @program_type
      GROUP BY checked~object_type, checked~object_name, inclusion~master
      ORDER BY checked~object_type, checked~object_name, inclusion~master
      APPENDING TABLE @result.
  ENDMETHOD.


  METHOD owners_of.
    DATA includes TYPE include_list.

    LOOP AT references REFERENCE INTO DATA(reference).
      INSERT VALUE #( include = reference->include ) INTO TABLE includes.
    ENDLOOP.
    IF includes IS INITIAL.
      RETURN.
    ENDIF.
    DATA(kinds) = program_kinds_of( includes ).
    DATA(mains) = main_programs_of( includes ).
    LOOP AT includes REFERENCE INTO DATA(include_row).
      INSERT LINES OF owners_of_include( include_name = include_row->include
                                         kinds        = kinds
                                         mains        = mains ) INTO TABLE result.
    ENDLOOP.
  ENDMETHOD.


  METHOD program_kinds_of.
    IF includes IS INITIAL.
      RETURN.
    ENDIF.
    SELECT FROM @includes AS listed INNER JOIN trdir AS source_program
        ON source_program~name = listed~include
      FIELDS source_program~name, source_program~subc
      ORDER BY source_program~name
      INTO TABLE @result.
  ENDMETHOD.


  METHOD main_programs_of.
    IF includes IS INITIAL.
      RETURN.
    ENDIF.
    SELECT FROM @includes AS listed INNER JOIN d010inc AS inclusion
        ON inclusion~include = listed~include
      FIELDS inclusion~include, inclusion~master
      ORDER BY inclusion~include, inclusion~master
      INTO TABLE @result.
  ENDMETHOD.


  METHOD owners_of_include.
    DATA(kind) = VALUE trdir-subc( kinds[ name = include_name ]-subc OPTIONAL ).
    IF kind IS INITIAL OR kind = named_kind-include OR kind = named_kind-behavior OR kind = named_kind-subroutine.
      DATA(named) = object_by_name( include_name ).
      IF named-test_frame = abap_true.
        RETURN.
      ELSEIF named-object_type IS NOT INITIAL.
        result = VALUE #( ( include     = include_name
                            object_type = named-object_type
                            object_name = named-object_name ) ).
        RETURN.
      ENDIF.
    ENDIF.
    LOOP AT mains REFERENCE INTO DATA(main) WHERE include = include_name.
      DATA(main_object) = object_of_program( main->master ).
      INSERT VALUE #( include     = include_name
                      object_type = main_object-object_type
                      object_name = main_object-object_name ) INTO TABLE result.
    ENDLOOP.
    IF result IS NOT INITIAL.
      RETURN.
    ENDIF.
    " a main program that refers by itself; an include without a main program is not known
    DATA(own_object) = COND named_object( WHEN kind IS NOT INITIAL AND kind <> named_kind-include
                                          THEN object_of_program( include_name )
                                          ELSE VALUE #( object_name = include_name ) ).
    result = VALUE #( ( include     = include_name
                        object_type = own_object-object_type
                        object_name = own_object-object_name ) ).
  ENDMETHOD.


  METHOD object_by_name.
    DATA(name) = CONV string( program_name ).
    IF strlen( name ) <= padded_length.
      RETURN.
    ENDIF.
    DATA(suffix) = substring( val = name
                              off = padded_length ).
    FIND PCRE include_suffixes IN suffix.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    IF suffix = test_frame_suffix.
      result-test_frame = abap_true.
      RETURN.
    ENDIF.
    result-object_name = replace( val  = substring( val = name
                                                    len = padded_length )
                                  pcre = `=+$`
                                  with = `` ).
    result-object_type = COND #( WHEN suffix CP 'C*' THEN class_type
                                 WHEN suffix CP 'I*' THEN interface_type
                                 ELSE behavior_type ).
  ENDMETHOD.


  METHOD object_of_program.
    DATA namespace TYPE string.
    DATA group_name TYPE string.

    FIND PCRE `^(/[^/]+/)?SAPL(.+)$` IN program_name SUBMATCHES namespace group_name.
    IF sy-subrc = 0.
      result = VALUE #( object_type = function_group_type
                        object_name = |{ namespace }{ group_name }| ).
      RETURN.
    ENDIF.
    DATA(named) = object_by_name( program_name ).
    IF named-object_type = class_type OR named-object_type = interface_type.
      result = named.
      RETURN.
    ENDIF.
    result = VALUE #( object_type = program_type
                      object_name = program_name ).
  ENDMETHOD.


  METHOD main_program_of.
    DATA namespace TYPE string.
    DATA name TYPE string.

    FIND PCRE `^(/[^/]+/)?(.+)$` IN group_name SUBMATCHES namespace name.
    result = |{ namespace }SAPL{ name }|.
  ENDMETHOD.


  METHOD referrer_relations.
    LOOP AT references REFERENCE INTO DATA(reference).
      LOOP AT owners REFERENCE INTO DATA(owner)
           WHERE include = reference->include.
        DATA(relation) = VALUE zif_ccr_assessor=>object_relation(
          object_type = reference->object_type
          object_name = reference->object_name
          relation    = zif_ccr_assessor=>relation-referrer
          target_type = owner->object_type
          target_name = owner->object_name ).
        IF is_referrer( reference = reference->* owner = owner->* families = families )
           AND NOT line_exists( result[ table_line = relation ] ).
          INSERT relation INTO TABLE result.
        ENDIF.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.


  METHOD is_referrer.
    IF owner-object_type = reference-object_type AND owner-object_name = reference-object_name.
      " an include of the object itself
      RETURN.
    ENDIF.
    DATA(bdef_name) = VALUE seoclassdf-refclsname( families[ pool_name = reference-object_name ]-bdef_name OPTIONAL ).
    IF reference-object_type <> class_type OR bdef_name IS INITIAL.
      result = abap_true.
      RETURN.
    ENDIF.
    " a behavior pool goes with its behavior definition, next to the other pools of it
    result = xsdbool( NOT (    ( owner-object_type = behavior_type AND owner-object_name = bdef_name )
                            OR ( owner-object_type = class_type
                                 AND line_exists( families[ pool_name = owner-object_name
                                                            bdef_name = bdef_name ] ) ) ) ).
  ENDMETHOD.


  METHOD zif_ccr_atc_reader~objects.
    " an empty range would select the packages of the whole system
    IF packages IS INITIAL.
      RETURN.
    ENDIF.

    " a wide pattern reaches tens of thousands of packages, more values than the database takes
    " in one statement, so the packages are read in blocks
    DATA block TYPE zif_ccr_atc_reader=>package_range.
    LOOP AT with_subpackages( packages ) INTO DATA(package_name).
      INSERT VALUE #( sign   = 'I'
                      option = 'EQ'
                      low    = package_name ) INTO TABLE block.
      IF lines( block ) = packages_per_select.
        objects_of_block( EXPORTING block        = block
                                    object_types = object_types
                          CHANGING  objects      = result ).
        CLEAR block.
      ENDIF.
    ENDLOOP.
    IF block IS NOT INITIAL.
      objects_of_block( EXPORTING block        = block
                                  object_types = object_types
                        CHANGING  objects      = result ).
    ENDIF.
  ENDMETHOD.


  METHOD objects_of_block.
    " each object lies in one package, so the blocks add no object twice
    SELECT FROM tadir
      FIELDS object, obj_name, devclass, author
      WHERE pgmid     = @whole_object
        AND object   IN @object_types
        AND devclass IN @block
        AND delflag   = @abap_false
        AND genflag   = @not_generated
      APPENDING TABLE @objects.
  ENDMETHOD.


  METHOD zif_ccr_atc_reader~packages.
    " an empty range would select the packages of the whole system
    IF packages IS NOT INITIAL.
      result = with_subpackages( packages ).
    ENDIF.
  ENDMETHOD.


  METHOD with_subpackages.
    DATA links TYPE package_links.

    SELECT FROM tdevc
      FIELDS devclass
      WHERE devclass IN @packages
      ORDER BY devclass
      INTO TABLE @result.
    IF result IS INITIAL.
      RETURN.
    ENDIF.

    " the package tree is read once and walked in memory, level by level
    SELECT FROM tdevc
      FIELDS parentcl, devclass
      WHERE parentcl <> @space
      ORDER BY parentcl, devclass
      INTO TABLE @links.

    DATA(parents) = result.
    WHILE parents IS NOT INITIAL.
      parents = children_of( parents = parents
                             links   = links
                             known   = result ).
      INSERT LINES OF parents INTO TABLE result.
    ENDWHILE.
  ENDMETHOD.


  METHOD children_of.
    LOOP AT parents INTO DATA(parent).
      LOOP AT links INTO DATA(link) WHERE parent = parent.
        IF NOT line_exists( known[ table_line = link-child ] ).
          INSERT link-child INTO TABLE result.
        ENDIF.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
