"! <p class="shorttext synchronized" lang="EN">Reads ATC results for the clean core assessment</p>
"! Reads what the assessment needs from ATC: the runs of a check variant, the findings of one
"! run, and the custom objects of the packages the run checked - an ATC result does not list them.
INTERFACE zif_ccr_atc_reader PUBLIC.

  TYPES:
    "! One complete ATC run of a check variant, with the system it checked: the system ID of its
    "! system context, and the object provider when the objects came from a remote system
    BEGIN OF run,
      result_id       TYPE satc_d_result_id,
      title           TYPE satc_ac_resulth-title,
      run_series      TYPE satc_ac_resulth-run_series_name,
      scheduled_on    TYPE satc_ac_resulth-scheduled_on_ts,
      is_central      TYPE satc_ac_resulth-is_central_run,
      checked_system  TYPE satc_ac_sys-system_id,
      object_provider TYPE satc_ac_resulth-data_source_id,
    END OF run.
  "! Runs, newest first
  TYPES run_list TYPE STANDARD TABLE OF run WITH EMPTY KEY.
  TYPES check_variant TYPE satc_ac_resulth-chk_profile_name.
  TYPES package_range TYPE RANGE OF devclass.
  "! Package names, each once
  TYPES package_list TYPE SORTED TABLE OF devclass WITH UNIQUE KEY table_line.
  TYPES:
    "! One finding of an object with what its remediation needs: where it is and which SAP
    "! object it uses, with the successor of that object if SAP names one
    BEGIN OF finding_detail,
      check_name      TYPE zif_ccr_level_rules=>check_name,
      check_title     TYPE string,
      code            TYPE zif_ccr_level_rules=>message_code,
      message         TYPE string,
      kind            TYPE zif_ccr_level_rules=>finding_kind_code,
      sub_object      TYPE string,
      line            TYPE i,
      ref_object_type TYPE string,
      ref_object_name TYPE string,
      successor       TYPE string,
    END OF finding_detail.
  TYPES finding_detail_list TYPE STANDARD TABLE OF finding_detail WITH EMPTY KEY.
  "! Where a finding is: the include and the line, with what the classification needs
  TYPES BEGIN OF finding_place.
  INCLUDE TYPE zif_ccr_level_rules=>finding.
  TYPES include TYPE zif_ccr_procedures=>include_name.
  TYPES line TYPE i.
  TYPES END OF finding_place.
  TYPES finding_place_list TYPE SORTED TABLE OF finding_place WITH NON-UNIQUE KEY object_type object_name.
  TYPES object_type_range TYPE RANGE OF trobjtype.
  TYPES:
    "! A changelog of SAP objects loaded in the system: the upgrade it describes
    BEGIN OF changelog,
      release_from     TYPE sycm_chlg_header-release_from,
      patch_level_from TYPE sycm_chlg_header-patch_level_from,
      release_to       TYPE sycm_chlg_header-release_to,
      patch_level_to   TYPE sycm_chlg_header-patch_level_to,
    END OF changelog.
  TYPES changelog_list TYPE STANDARD TABLE OF changelog WITH EMPTY KEY.

  TYPES:
    "! The DDL source of a CDS object as one text
    BEGIN OF ddl_source,
      name   TYPE zif_ccr_level_rules=>object_name,
      source TYPE string,
    END OF ddl_source.
  TYPES ddl_source_list TYPE STANDARD TABLE OF ddl_source WITH EMPTY KEY.

  TYPES:
    "! A function module of a function group. INCLUDE_NUMBER is the number of its include in
    "! the group, two digits: the include is named L, the name of the group, U and this number.
    BEGIN OF group_function,
      function_group  TYPE zif_ccr_level_rules=>object_name,
      function_module TYPE zif_ccr_level_rules=>object_name,
      include_number  TYPE c LENGTH 2,
    END OF group_function.
  TYPES group_function_list TYPE STANDARD TABLE OF group_function WITH EMPTY KEY.

  TYPES:
    "! A package with the package it lies in
    BEGIN OF superpackage,
      package TYPE zif_ccr_classifier=>package_name,
      parent  TYPE zif_ccr_classifier=>package_name,
    END OF superpackage.
  TYPES superpackage_list TYPE SORTED TABLE OF superpackage WITH UNIQUE KEY package.

  "! The complete runs of a check variant, to choose the run to assess. A run without a system
  "! context has an empty CHECKED_SYSTEM.
  "!
  "! @parameter check_variant | Check variant of the runs, e.g. ABAP_CLEAN_CORE_DEVELOPMENT
  "! @parameter result        | Complete runs, newest first
  METHODS runs
    IMPORTING check_variant TYPE check_variant
    RETURNING VALUE(result) TYPE run_list.

  "! Whether the user may see ATC results and the source they point to. Transaction ATC asks
  "! at its start for the display of development objects (S_DEVELOP, activity 03); the tool
  "! shows the same and asks for the same.
  METHODS display_allowed
    RETURNING VALUE(result) TYPE abap_bool.

  "! All findings of one run, of every check of its variant.
  "!
  "! @parameter result_id            | The run, as listed by RUNS
  "! @parameter result               | Its findings
  "! @raising   zcx_ccr_read_failure | The result of the run cannot be read
  METHODS findings
    IMPORTING result_id     TYPE satc_d_result_id
    RETURNING VALUE(result) TYPE zif_ccr_level_rules=>findings
    RAISING   zcx_ccr_read_failure.

  "! The repository objects of the packages and of all their subpackages, without the objects
  "! the system generated.
  "!
  "! @parameter packages     | The packages the ATC run checked; empty gives no object
  "! @parameter object_types | Object types to take; empty takes every type
  "! @parameter result       | The objects
  METHODS objects
    IMPORTING packages      TYPE package_range
              object_types  TYPE object_type_range OPTIONAL
    RETURNING VALUE(result) TYPE zif_ccr_classifier=>object_keys.

  "! The packages of a range with all packages below them, as OBJECTS takes them.
  "!
  "! @parameter packages | Packages and patterns; empty gives no package
  "! @parameter result   | The packages that exist, each once
  METHODS packages
    IMPORTING packages      TYPE package_range
    RETURNING VALUE(result) TYPE package_list.

  "! The findings of one object in the run that FINDINGS read last, with their details.
  "!
  "! @parameter object_type | Type of the object, e.g. CLAS
  "! @parameter object_name | Name of the object
  "! @parameter result      | Its findings of every check; empty when FINDINGS was not called
  METHODS finding_details
    IMPORTING object_type   TYPE zif_ccr_level_rules=>object_type
              object_name   TYPE zif_ccr_level_rules=>object_name
    RETURNING VALUE(result) TYPE finding_detail_list.

  "! The relations of the objects of a list: the behavior definition of each behavior pool,
  "! the superclass of each class, the AMDP marker interface of each AMDP class, the
  "! enhancement implementation of each BAdI implementation class, the table or view of each
  "! function group that is a maintenance dialog, the service bindings that expose each CDS
  "! view, the classes that implement each interface.
  "!
  "! @parameter objects | Objects of any type - only classes, function groups, CDS views and
  "!                      interfaces are looked at
  "! @parameter result  | Their relations; a behavior pool has a BEHAVIOR_DEFINITION relation
  METHODS relations
    IMPORTING objects       TYPE zif_ccr_classifier=>object_keys
    RETURNING VALUE(result) TYPE zif_ccr_assessor=>object_relations.

  "! The changelogs of SAP objects loaded in the system. Without one, ATC reports no finding
  "! for SAP objects that an upgrade deletes (codes DFUNC, DMETH, DTYPE ...).
  "!
  "! @parameter result | The loaded changelogs, the one for the newest target release first
  METHODS changelogs
    RETURNING VALUE(result) TYPE changelog_list.

  "! Other code that refers to the objects of a list - meant for the objects proposed for
  "! retirement and those whose usage cannot be measured. For a class, an interface, a CDS view
  "! and a behavior definition the where-used index (WBCROSSGT), for a function group the callers
  "! of its function modules and for a program the entries that name it (CROSS), for an include
  "! program its main programs (D010INC); for a behavior pool also the code that refers to its
  "! behavior definition. Left out: the object's own includes, the behavior definition and the
  "! other pools of a behavior pool, and the test frames that SE37 generates.
  "!
  "! @parameter objects | Objects of any type - only classes, interfaces, CDS views, behavior
  "!                      definitions, function groups and programs are looked at
  "! @parameter result  | REFERRER relations to the objects the referring includes belong to;
  "!                      TARGET_TYPE is initial and TARGET_NAME the include when that object is
  "!                      not known. LOCAL REFERRER instead when the referring object lies in a
  "!                      local package ($...), which cannot be transported to production
  METHODS referrers
    IMPORTING objects       TYPE zif_ccr_classifier=>object_keys
    RETURNING VALUE(result) TYPE zif_ccr_assessor=>object_relations.

  "! Where the findings of the run that FINDINGS read last are: include and line, without
  "! unpacking their attributes.
  "!
  "! @parameter result | One row per finding; empty when FINDINGS was not called
  METHODS finding_places
    RETURNING VALUE(result) TYPE finding_place_list.

  "! The source of the include a finding lies in (SUB_OBJECT of FINDING_DETAILS), to find the
  "! procedure of the finding.
  "!
  "! @parameter include | Name of the include
  "! @parameter result  | Its lines; empty when the include has no source
  METHODS source_of
    IMPORTING include       TYPE zif_ccr_procedures=>include_name
    RETURNING VALUE(result) TYPE zif_ccr_procedures=>source_lines.

  "! The active DDL sources of the CDS objects (type DDLS) among the objects, to find the views
  "! that read each other (ZIF_CCR_DDL_SCAN).
  "!
  "! @parameter objects | Objects of the assessment
  "! @parameter result  | One row per CDS object with an active source
  METHODS ddl_sources
    IMPORTING objects       TYPE zif_ccr_classifier=>object_keys
    RETURNING VALUE(result) TYPE ddl_source_list.

  "! The function modules of the function groups among the objects.
  "!
  "! @parameter objects | Objects of any type - only function groups are looked at
  "! @parameter result  | One row per function module
  METHODS function_modules
    IMPORTING objects       TYPE zif_ccr_classifier=>object_keys
    RETURNING VALUE(result) TYPE group_function_list.

  "! The package tree, to count the objects of a package with those of the packages below it.
  "!
  "! @parameter result | One row per package that lies in another package
  METHODS package_tree
    RETURNING VALUE(result) TYPE superpackage_list.

ENDINTERFACE.
