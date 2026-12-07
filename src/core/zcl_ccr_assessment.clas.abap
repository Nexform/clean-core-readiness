"! <p class="shorttext synchronized" lang="EN">Clean core assessment of one ATC run</p>
"! Runs the assessment with what the two readers deliver; every rule lies in the classes it
"! calls (level rules, classifier, assessor, procedures, comparison).
CLASS zcl_ccr_assessment DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES zif_ccr_assessment.

    "! @parameter atc_reader   | Reads the ATC run; it keeps the findings of the assessed run
    "! @parameter usage_reader | Reads the usage data
    METHODS constructor
      IMPORTING atc_reader   TYPE REF TO zif_ccr_atc_reader
                usage_reader TYPE REF TO zif_ccr_usage_reader.

  PRIVATE SECTION.
    TYPES: BEGIN OF include_source,
             include TYPE zif_ccr_procedures=>include_name,
             lines   TYPE zif_ccr_procedures=>source_lines,
           END OF include_source.

    TYPES:
      "! What the DDL source of a CDS object defines and uses
      BEGIN OF scanned_source,
        entity   TYPE zif_ccr_level_rules=>object_name,
        ddl_name TYPE zif_ccr_level_rules=>object_name,
        uses     TYPE zif_ccr_ddl_scan=>named_uses,
      END OF scanned_source.
    TYPES scanned_sources TYPE SORTED TABLE OF scanned_source WITH NON-UNIQUE KEY entity.

    CONSTANTS class_type TYPE zif_ccr_level_rules=>object_type VALUE 'CLAS'.
    CONSTANTS view_type TYPE zif_ccr_level_rules=>object_type VALUE 'DDLS'.
    "! First character of the name of a local package, e.g. $TMP
    CONSTANTS local_package_prefix TYPE c LENGTH 1 VALUE '$'.

    DATA atc_reader TYPE REF TO zif_ccr_atc_reader.
    DATA usage_reader TYPE REF TO zif_ccr_usage_reader.
    DATA level_rules TYPE REF TO zif_ccr_level_rules.
    DATA assessor TYPE REF TO zif_ccr_assessor.
    DATA procedures TYPE REF TO zif_ccr_procedures.
    "! The usage data sets of the assessment
    DATA usage_ids TYPE zif_ccr_assessment=>usage_ids.
    "! Depth of the package tree to which the figures per package are rolled up; 0 for none
    DATA package_depth TYPE i.
    "! The objects of the packages and object types, with their package
    DATA scope_objects TYPE zif_ccr_classifier=>object_keys.
    "! The findings of the assessed run, for the comparison with a previous run
    DATA run_findings TYPE zif_ccr_level_rules=>findings.
    "! The result of the assessment
    DATA assessments TYPE zif_ccr_assessor=>assessments.
    "! The procedures with clean core findings that never ran, per object in use
    DATA idle_objects TYPE zif_ccr_export=>object_details.
    "! Sources read so far, one per include
    DATA sources TYPE HASHED TABLE OF include_source WITH UNIQUE KEY include.

    "! Forgets the last assessment and takes the usage data sets, the debt weights and the
    "! package depth of the scope.
    METHODS start_over
      IMPORTING scope TYPE zif_ccr_assessment=>scope.

    "! The objects with the package they count in: their own, or the package above it at the
    "! package depth of the scope.
    METHODS rolled_up
      IMPORTING objects       TYPE zif_ccr_classifier=>object_keys
      RETURNING VALUE(result) TYPE zif_ccr_classifier=>object_keys.

    "! The package itself when it lies at the package depth or above, else the package above
    "! it at that depth.
    METHODS package_at_depth
      IMPORTING package       TYPE zif_ccr_classifier=>package_name
                tree          TYPE zif_ccr_atc_reader=>superpackage_list
      RETURNING VALUE(result) TYPE zif_ccr_classifier=>package_name.

    "! The relations of the objects from the reader, with those between the CDS objects.
    METHODS scope_relations
      RETURNING VALUE(result) TYPE zif_ccr_assessor=>object_relations.

    "! Relations between the CDS objects, from their DDL sources: CDS for a view that another
    "! view reads and for the class of a table function, ASSOCIATION for a view that another
    "! view only points to. Only the sources of the assessed objects are read: a view of
    "! another package is no consumer here.
    METHODS view_relations
      RETURNING VALUE(result) TYPE zif_ccr_assessor=>object_relations.

    "! The relation that one use in a DDL source stands for; initial when the name is no
    "! assessed CDS object or the view names itself.
    METHODS relation_of
      IMPORTING named_use     TYPE zif_ccr_ddl_scan=>named_use
                user          TYPE scanned_source
                contents      TYPE scanned_sources
      RETURNING VALUE(result) TYPE zif_ccr_assessor=>object_relation.

    "! Usage of the objects in all data sets: executions added up, the newest last use.
    METHODS usages_of
      IMPORTING objects       TYPE zif_ccr_classifier=>object_keys
      RETURNING VALUE(result) TYPE zif_ccr_assessor=>object_usages.

    "! Usage per procedure of the objects in all data sets, one row per procedure.
    METHODS procedure_usages_of
      IMPORTING objects       TYPE zif_ccr_classifier=>object_keys
      RETURNING VALUE(result) TYPE zif_ccr_procedures=>procedure_usages.

    "! The calls of services in all data sets, one after the other.
    METHODS service_calls_of
      RETURNING VALUE(result) TYPE zif_ccr_assessor=>service_calls.

    "! What the usage data sets cover, for the export.
    METHODS usage_context_of
      IMPORTING data_sets     TYPE zif_ccr_usage_reader=>data_set_list
      RETURNING VALUE(result) TYPE zif_ccr_export=>report_context.

    "! Usage of the service bindings that expose CDS views, from the calls of their services.
    METHODS service_usages
      IMPORTING relations     TYPE zif_ccr_assessor=>object_relations
      RETURNING VALUE(result) TYPE zif_ccr_assessor=>object_usages.

    "! Usage of the targets of relations - referrers, implementing classes - whose usage is not
    "! read yet.
    METHODS target_usages
      IMPORTING relations     TYPE zif_ccr_assessor=>object_relations
                usages        TYPE zif_ccr_assessor=>object_usages
      RETURNING VALUE(result) TYPE zif_ccr_assessor=>object_usages.

    "! The code that refers to the objects. A referrer in a local package counts as one for an
    "! object that is local itself: only an object that can be transported loses it.
    METHODS referrers_of
      IMPORTING candidates    TYPE zif_ccr_classifier=>object_keys
      RETURNING VALUE(result) TYPE zif_ccr_assessor=>object_relations.

    "! The assessed objects that are neither used nor used (derived).
    METHODS objects_not_in_use
      RETURNING VALUE(result) TYPE zif_ccr_classifier=>object_keys.

    "! For the objects that ran: their clean core findings in procedures that never ran.
    METHODS never_ran_counts
      RETURNING VALUE(result) TYPE zif_ccr_assessor=>finding_counts.

    "! The procedures among the places that never ran, each once, as CLASS=>METHOD or by name.
    METHODS idle_procedures_of
      IMPORTING places        TYPE zif_ccr_assessment=>places
      RETURNING VALUE(result) TYPE string_table.

    "! Package, author, idle procedures and - when asked for - the findings and the entry
    "! points of every object.
    METHODS details_of
      IMPORTING with_findings TYPE abap_bool
      RETURNING VALUE(result) TYPE zif_ccr_export=>object_details.

    "! Package, author and idle procedures of one object, and its findings when asked for.
    METHODS detail_of
      IMPORTING assessment    TYPE zif_ccr_assessor=>assessment
                with_findings TYPE abap_bool
      RETURNING VALUE(result) TYPE zif_ccr_export=>object_detail.

    "! Gives the objects that ran their entry points with the most executions, at most
    "! EXPORT_ENTRY_POINTS each.
    METHODS add_entry_points
      CHANGING details TYPE zif_ccr_export=>object_details.

    "! The objects of the assessment with executions of their own.
    METHODS objects_that_ran
      RETURNING VALUE(result) TYPE zif_ccr_classifier=>object_keys.

    "! The kind of an entry point in words, by its root type; the code itself when unknown.
    METHODS kind_of
      IMPORTING root_type     TYPE zif_ccr_assessor=>entry_point-root_type
      RETURNING VALUE(result) TYPE zif_ccr_assessor=>entry_point-kind.

    "! The clean core findings of an object with the SAP object each one uses, in the order of
    "! include and line.
    METHODS findings_of
      IMPORTING assessment    TYPE zif_ccr_assessor=>assessment
      RETURNING VALUE(result) TYPE zif_ccr_export=>findings.

    TYPES:
      "! Where the findings of a function group count: its function modules by the name of
      "! their include, as the findings name it
      BEGIN OF module_include,
        function_group  TYPE zif_ccr_level_rules=>object_name,
        include         TYPE zif_ccr_procedures=>include_name,
        function_module TYPE zif_ccr_level_rules=>object_name,
      END OF module_include.
    TYPES module_includes TYPE SORTED TABLE OF module_include WITH UNIQUE KEY function_group include.

    CONSTANTS: BEGIN OF object_kind,
                 function_group  TYPE zif_ccr_level_rules=>object_type VALUE 'FUGR',
                 function_module TYPE zif_ccr_level_rules=>object_type VALUE 'FUNC',
               END OF object_kind.

    "! The function groups of the assessment.
    METHODS assessed_groups
      RETURNING VALUE(result) TYPE zif_ccr_classifier=>object_keys.

    "! The name of the include of a function module: L, the name of the group and U with the
    "! number, after the namespace of the group if it has one - /ACME/LORDERSU01.
    METHODS include_of
      IMPORTING module        TYPE zif_ccr_atc_reader=>group_function
      RETURNING VALUE(result) TYPE zif_ccr_procedures=>include_name.

    "! The levels of the function modules and, for the findings in no function module, of the
    "! groups: the findings of the run counted where their include says.
    METHODS module_levels
      IMPORTING modules       TYPE zif_ccr_atc_reader=>group_function_list
                groups        TYPE zif_ccr_classifier=>object_keys
      RETURNING VALUE(result) TYPE zif_ccr_classifier=>object_levels.

    "! One row of the function module list: a function module, or with an empty name the rest
    "! of its group.
    METHODS module_row
      IMPORTING function_group  TYPE zif_ccr_level_rules=>object_name
                function_module TYPE zif_ccr_level_rules=>object_name OPTIONAL
                levels          TYPE zif_ccr_classifier=>object_levels
                usages          TYPE zif_ccr_procedures=>procedure_usages
      RETURNING VALUE(result)   TYPE zif_ccr_assessment=>function_module_row.

    "! Include and line of the findings of one object that stand for a level.
    METHODS clean_core_places
      IMPORTING object_type   TYPE zif_ccr_level_rules=>object_type
                object_name   TYPE zif_ccr_level_rules=>object_name
                all_places    TYPE zif_ccr_atc_reader=>finding_place_list
      RETURNING VALUE(result) TYPE zif_ccr_assessment=>places.

    METHODS source_of
      IMPORTING include       TYPE zif_ccr_procedures=>include_name
      RETURNING VALUE(result) TYPE zif_ccr_procedures=>source_lines.

    "! The object and the global classes of the procedures, to read their usage: a finding can
    "! lie in an include of another class (probe 1.6); a local class has no object of its own,
    "! its usage rows belong to the object.
    METHODS owners_of
      IMPORTING object_type   TYPE zif_ccr_level_rules=>object_type
                object_name   TYPE zif_ccr_level_rules=>object_name
                places        TYPE zif_ccr_assessment=>places
      RETURNING VALUE(result) TYPE zif_ccr_classifier=>object_keys.

    "! The runs of the run series of a run that checked the same system before it, the newest
    "! first; empty for a run without a run series.
    METHODS runs_before
      IMPORTING run           TYPE zif_ccr_atc_reader=>run
                runs          TYPE zif_ccr_atc_reader=>run_list
      RETURNING VALUE(result) TYPE zif_ccr_atc_reader=>run_list.

    "! The levels and findings per level of the assessed objects by the findings of a run.
    METHODS levels_by
      IMPORTING findings      TYPE zif_ccr_level_rules=>findings
      RETURNING VALUE(result) TYPE zif_ccr_classifier=>object_levels.

    "! Clean core share and debt of the assessed objects at the levels of one run.
    METHODS trend_point_of
      IMPORTING run           TYPE zif_ccr_atc_reader=>run
                levels        TYPE zif_ccr_classifier=>object_levels
      RETURNING VALUE(result) TYPE zif_ccr_export=>trend_point.

    "! A level other than A among the levels: the run has a clean core finding for the objects.
    METHODS has_finding
      IMPORTING object_levels TYPE zif_ccr_classifier=>object_levels
      RETURNING VALUE(result) TYPE abap_bool.

ENDCLASS.


CLASS zcl_ccr_assessment IMPLEMENTATION.

  METHOD constructor.
    me->atc_reader   = atc_reader.
    me->usage_reader = usage_reader.
    level_rules = NEW zcl_ccr_level_rules( ).
    assessor    = NEW zcl_ccr_assessor( ).
    procedures  = NEW zcl_ccr_procedures( ).
  ENDMETHOD.


  METHOD zif_ccr_assessment~assess.
    start_over( scope ).
    " the packages and object types are the scope; the classifier leaves out findings of
    " objects outside it, and without objects there is nothing to assess
    scope_objects = atc_reader->objects( packages     = scope-packages
                                         object_types = scope-object_types ).
    IF scope_objects IS INITIAL.
      RETURN.
    ENDIF.
    run_findings = atc_reader->findings( scope-result_id ).
    DATA(classifier) = CAST zif_ccr_classifier( NEW zcl_ccr_classifier( rules   = level_rules
                                                                        weights = scope-debt_weights ) ).
    DATA(object_levels) = classifier->classify( findings = run_findings
                                                objects  = scope_objects ).

    " usage is read for every classified object: one missing here would count as not used
    DATA(usages) = usages_of( CORRESPONDING #( object_levels ) ).
    DATA(relations) = scope_relations( ).
    INSERT LINES OF service_usages( relations ) INTO TABLE usages.
    INSERT LINES OF target_usages( relations = relations
                                   usages    = usages ) INTO TABLE usages.
    assessments = assessor->assess( object_levels = object_levels
                                    usages        = usages
                                    relations     = relations ).

    " where-used only for the objects not in use: only their state can change, and reading it
    " for every object would take long
    DATA(referrers) = referrers_of( objects_not_in_use( ) ).
    INSERT LINES OF referrers INTO TABLE relations.
    INSERT LINES OF target_usages( relations = referrers
                                   usages    = usages ) INTO TABLE usages.
    assessments = assessor->assess( object_levels = object_levels
                                    usages        = usages
                                    relations     = relations ).
    " the objects that ran stay so: their findings in procedures that never ran set the next step
    assessments = assessor->assess( object_levels = object_levels
                                    usages        = usages
                                    relations     = relations
                                    never_ran     = never_ran_counts( ) ).
    result = assessments.
  ENDMETHOD.


  METHOD start_over.
    CLEAR assessments.
    usage_ids = scope-usage_ids.
    package_depth = scope-package_depth.
    assessor = NEW zcl_ccr_assessor( scope-debt_weights ).
  ENDMETHOD.


  METHOD zif_ccr_assessment~assessed_objects.
    result = scope_objects.
  ENDMETHOD.


  METHOD zif_ccr_assessment~summary.
    result = assessor->summarize( assessments ).
  ENDMETHOD.


  METHOD zif_ccr_assessment~packages_summary.
    result = assessor->summarize_packages( assessments = assessments
                                           objects     = rolled_up( scope_objects ) ).
  ENDMETHOD.


  METHOD rolled_up.
    result = objects.
    IF package_depth <= 0.
      RETURN.
    ENDIF.
    DATA(tree) = atc_reader->package_tree( ).
    LOOP AT result REFERENCE INTO DATA(object).
      object->package = package_at_depth( package = object->package
                                          tree    = tree ).
    ENDLOOP.
  ENDMETHOD.


  METHOD package_at_depth.
    " the path from the package up to the one that lies in no other; a package met twice ends
    " it, so a loop in the tree cannot hold the walk
    DATA path TYPE STANDARD TABLE OF zif_ccr_classifier=>package_name WITH EMPTY KEY.

    DATA(current) = package.
    WHILE current IS NOT INITIAL AND NOT line_exists( path[ table_line = current ] ).
      INSERT current INTO path INDEX 1.
      current = VALUE #( tree[ package = current ]-parent OPTIONAL ).
    ENDWHILE.
    result = COND #( WHEN lines( path ) > package_depth THEN path[ package_depth ] ELSE package ).
  ENDMETHOD.


  METHOD zif_ccr_assessment~earlier_run.
    IF run-run_series IS INITIAL.
      RETURN.
    ENDIF.
    LOOP AT runs REFERENCE INTO DATA(candidate)
         WHERE     run_series      = run-run_series
               AND checked_system  = run-checked_system
               AND object_provider = run-object_provider
               AND scheduled_on    < run-scheduled_on.
      IF candidate->scheduled_on > result-scheduled_on.
        result = candidate->*.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.


  METHOD zif_ccr_assessment~trend.
    DATA(earlier_runs) = runs_before( run  = run
                                      runs = runs ).
    LOOP AT earlier_runs REFERENCE INTO DATA(earlier) TO zif_ccr_assessment=>trend_runs - 1.
      TRY.
          DATA(levels) = levels_by( history->findings( earlier->result_id ) ).
        CATCH zcx_ccr_read_failure.
          " the trend is shown without the run: the assessment of the chosen run does not need it
          CONTINUE.
      ENDTRY.
      IF has_finding( levels ) = abap_true.
        " the runs come newest first, the trend reads oldest first
        INSERT trend_point_of( run    = earlier->*
                               levels = levels ) INTO result INDEX 1.
      ENDIF.
    ENDLOOP.
    IF result IS INITIAL.
      RETURN.
    ENDIF.
    INSERT trend_point_of( run    = run
                           levels = levels_by( run_findings ) ) INTO TABLE result.
  ENDMETHOD.


  METHOD runs_before.
    IF run-run_series IS INITIAL.
      RETURN.
    ENDIF.
    LOOP AT runs REFERENCE INTO DATA(candidate)
         WHERE     run_series      = run-run_series
               AND checked_system  = run-checked_system
               AND object_provider = run-object_provider
               AND scheduled_on    < run-scheduled_on.
      INSERT candidate->* INTO TABLE result.
    ENDLOOP.
    SORT result BY scheduled_on DESCENDING.
  ENDMETHOD.


  METHOD levels_by.
    DATA(classifier) = CAST zif_ccr_classifier( NEW zcl_ccr_classifier( level_rules ) ).
    result = classifier->classify( findings = findings
                                   objects  = scope_objects ).
  ENDMETHOD.


  METHOD trend_point_of.
    " without usage every object counts the same: share and debt need the levels only
    DATA(summary) = assessor->summarize( assessor->assess( object_levels = levels
                                                           usages        = VALUE #( ) ) ).
    " the time stamp starts with the date, whatever its decimals
    DATA(scheduled_on) = |{ run-scheduled_on }|.
    result = VALUE #( run_date   = COND #( WHEN strlen( scheduled_on ) >= 8 THEN scheduled_on(8) )
                      run_title  = run-title
                      share      = assessor->clean_core_share( summary )
                      debt_score = REDUCE i( INIT sum = 0
                                             FOR line IN summary
                                             NEXT sum = sum + line-debt_score ) ).
  ENDMETHOD.


  METHOD zif_ccr_assessment~changes_since.
    DATA(previous_levels) = levels_by( previous_findings ).
    IF has_finding( previous_levels ) = abap_false.
      RETURN.
    ENDIF.
    DATA(comparison) = CAST zif_ccr_comparison( NEW zcl_ccr_comparison( level_rules ) ).
    result = comparison->compare( current           = CORRESPONDING #( assessments )
                                  previous          = previous_levels
                                  current_findings  = run_findings
                                  previous_findings = previous_findings ).
  ENDMETHOD.


  METHOD zif_ccr_assessment~sap_object_uses.
    " the details unpack the attributes of each finding: only objects with findings
    LOOP AT assessments REFERENCE INTO DATA(assessment) WHERE level <> zif_ccr_level_rules=>level-a.
      DATA(details) = atc_reader->finding_details( object_type = assessment->object_type
                                                   object_name = assessment->object_name ).
      LOOP AT details REFERENCE INTO DATA(detail).
        DATA(level) = level_rules->level_of( VALUE #( object_type = assessment->object_type
                                                      object_name = assessment->object_name
                                                      check_name  = detail->check_name
                                                      code        = detail->code
                                                      kind        = detail->kind ) ).
        IF level <> zif_ccr_level_rules=>level-none.
          INSERT VALUE #( object_type     = assessment->object_type
                          object_name     = assessment->object_name
                          level           = level
                          ref_object_type = detail->ref_object_type
                          ref_object_name = detail->ref_object_name
                          successor       = detail->successor ) INTO TABLE result.
        ENDIF.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.


  METHOD zif_ccr_assessment~procedures_of.
    result = places.
    LOOP AT result REFERENCE INTO DATA(place) WHERE include IS NOT INITIAL.
      DATA(procedure) = procedures->procedure_at( source  = source_of( place->include )
                                                  line    = place->line
                                                  include = place->include ).
      place->procedure_class = procedure-class_name.
      place->procedure_name  = procedure-name.
    ENDLOOP.
    DATA(owners) = owners_of( object_type = object_type
                              object_name = object_name
                              places      = result ).
    DATA(usages) = procedure_usages_of( owners ).
    LOOP AT result REFERENCE INTO place.
      DATA(procedure_run) = procedures->run_of( procedure = VALUE #( class_name = place->procedure_class
                                                                     name       = place->procedure_name )
                                                usages    = usages ).
      place->ran        = procedure_run-ran.
      place->executions = procedure_run-executions.
    ENDLOOP.
  ENDMETHOD.


  METHOD zif_ccr_assessment~export_data.
    DATA(summary) = assessor->summarize( assessments ).
    result = VALUE #( context       = usage_context_of( data_sets )
                      summary       = summary
                      share         = assessor->clean_core_share( summary )
                      unused_share  = assessor->unused_share( summary )
                      debt_weights  = assessor->applied_weights( )
                      package_depth = package_depth
                      packages      = zif_ccr_assessment~packages_summary( )
                      trend         = trend
                      assessments   = assessments
                      details       = details_of( with_findings ) ).
    result-context-tool_version   = zif_ccr_assessment=>tool_version.
    result-context-run_title      = run-title.
    result-context-run_id         = |{ run-result_id }|.
    result-context-checked_system = run-checked_system.
    result-context-created_on     = created_on.
  ENDMETHOD.


  METHOD idle_procedures_of.
    LOOP AT places REFERENCE INTO DATA(place) WHERE ran = zif_ccr_procedures=>ran_state-no.
      DATA(procedure) = COND string( WHEN place->procedure_class IS NOT INITIAL
                                     THEN |{ place->procedure_class }=>{ place->procedure_name }|
                                     ELSE |{ place->procedure_name }| ).
      IF NOT line_exists( result[ table_line = procedure ] ).
        INSERT procedure INTO TABLE result.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.


  METHOD zif_ccr_assessment~function_modules.
    DATA(groups) = assessed_groups( ).
    DATA(modules) = atc_reader->function_modules( groups ).
    IF modules IS INITIAL.
      RETURN.
    ENDIF.
    DATA(levels) = module_levels( modules = modules
                                  groups  = groups ).
    DATA(usages) = procedure_usages_of( groups ).
    LOOP AT modules REFERENCE INTO DATA(module).
      INSERT module_row( function_group  = module->function_group
                         function_module = module->function_module
                         levels          = levels
                         usages          = usages ) INTO TABLE result.
    ENDLOOP.
    " findings in the top include, in forms or in local classes belong to no function module
    LOOP AT levels REFERENCE INTO DATA(rest)
         WHERE object_type = object_kind-function_group AND level <> zif_ccr_level_rules=>level-a.
      INSERT module_row( function_group = rest->object_name
                         levels         = levels
                         usages         = usages ) INTO TABLE result.
    ENDLOOP.
    SORT result BY debt_score DESCENDING function_group function_module.
  ENDMETHOD.


  METHOD assessed_groups.
    LOOP AT scope_objects REFERENCE INTO DATA(object) WHERE object_type = object_kind-function_group.
      INSERT object->* INTO TABLE result.
    ENDLOOP.
  ENDMETHOD.


  METHOD include_of.
    DATA(name) = condense( module-function_group ).
    IF find( val = name
             sub = `/` ) <> 0.
      result = |L{ name }U{ module-include_number }|.
      RETURN.
    ENDIF.
    " /ACME/ORDERS: nothing before the first slash, the namespace, then the name
    SPLIT name AT `/` INTO DATA(nothing) DATA(namespace) DATA(group_name) ##NEEDED.
    result = |/{ namespace }/L{ group_name }U{ module-include_number }|.
  ENDMETHOD.


  METHOD module_levels.
    DATA includes TYPE module_includes.
    DATA findings TYPE zif_ccr_level_rules=>findings.

    DATA(objects) = groups.
    LOOP AT modules REFERENCE INTO DATA(module).
      INSERT VALUE #( function_group  = module->function_group
                      include         = include_of( module->* )
                      function_module = module->function_module ) INTO TABLE includes.
      INSERT VALUE #( object_type = object_kind-function_module
                      object_name = module->function_module ) INTO TABLE objects.
    ENDLOOP.
    DATA(places) = atc_reader->finding_places( ).
    LOOP AT places REFERENCE INTO DATA(place) WHERE object_type = object_kind-function_group.
      DATA(finding) = CORRESPONDING zif_ccr_level_rules=>finding( place->* ).
      IF line_exists( includes[ function_group = place->object_name
                                include        = place->include ] ).
        finding-object_type = object_kind-function_module.
        finding-object_name = includes[ function_group = place->object_name
                                        include        = place->include ]-function_module.
      ENDIF.
      INSERT finding INTO TABLE findings.
    ENDLOOP.
    DATA(classifier) = CAST zif_ccr_classifier( NEW zcl_ccr_classifier( rules   = level_rules
                                                                        weights = assessor->applied_weights( ) ) ).
    result = classifier->classify( findings = findings
                                   objects  = objects ).
  ENDMETHOD.


  METHOD module_row.
    DATA usage TYPE zif_ccr_procedures=>procedure_usage.

    DATA(is_module) = xsdbool( function_module IS NOT INITIAL ).
    DATA(level) = COND zif_ccr_classifier=>object_level(
      WHEN is_module = abap_true
      THEN VALUE #( levels[ object_type = object_kind-function_module
                            object_name = function_module ] OPTIONAL )
      ELSE VALUE #( levels[ object_type = object_kind-function_group
                            object_name = function_group ] OPTIONAL ) ).
    DATA(weights) = assessor->applied_weights( ).
    DATA(group) = VALUE zif_ccr_assessor=>assessment( assessments[ object_type = object_kind-function_group
                                                                   object_name = function_group ] OPTIONAL ).
    " a function module is matched by its name alone, as the procedures of a finding are
    LOOP AT usages REFERENCE INTO DATA(ran) WHERE name = function_module AND name IS NOT INITIAL.
      usage-executions += ran->executions.
      usage-last_used   = COND #( WHEN ran->last_used > usage-last_used THEN ran->last_used ELSE usage-last_used ).
    ENDLOOP.
    result = VALUE #(
      function_group  = function_group
      function_module = function_module
      package         = VALUE #( scope_objects[ object_type = object_kind-function_group
                                                object_name = function_group ]-package OPTIONAL )
      level           = level-level
      findings_b      = level-findings_b
      findings_c      = level-findings_c
      findings_d      = level-findings_d
      debt_score      = level-findings_b * weights-b + level-findings_c * weights-c + level-findings_d * weights-d
      potential_score = level-potential_score
      " a function module that did not run goes with its group when the usage of the group
      " is unknown; the rest of a group has the usage of the group
      usage_state     = COND #( WHEN usage-executions > 0 THEN zif_ccr_assessor=>usage_state-used
                                WHEN is_module = abap_false THEN group-usage_state
                                WHEN group-usage_state = zif_ccr_assessor=>usage_state-unknown
                                THEN zif_ccr_assessor=>usage_state-unknown
                                ELSE zif_ccr_assessor=>usage_state-not_used )
      executions      = usage-executions
      last_used       = usage-last_used ).
  ENDMETHOD.


  METHOD zif_ccr_assessment~entry_points_of.
    LOOP AT usage_ids REFERENCE INTO DATA(usage_id).
      DATA(entry_points) = usage_reader->entry_points( usage_id = usage_id->*
                                                       objects  = objects ).
      LOOP AT entry_points REFERENCE INTO DATA(entry_point).
        IF NOT line_exists( result[ object_type = entry_point->object_type
                                    object_name = entry_point->object_name
                                    root_type   = entry_point->root_type
                                    root_name   = entry_point->root_name ] ).
          entry_point->kind = kind_of( entry_point->root_type ).
          INSERT entry_point->* INTO TABLE result.
          CONTINUE.
        ENDIF.
        DATA(total) = REF #( result[ object_type = entry_point->object_type
                                     object_name = entry_point->object_name
                                     root_type   = entry_point->root_type
                                     root_name   = entry_point->root_name ] ).
        total->executions += entry_point->executions.
        total->last_used   = COND #( WHEN entry_point->last_used > total->last_used
                                     THEN entry_point->last_used
                                     ELSE total->last_used ).
      ENDLOOP.
    ENDLOOP.
    SORT result BY object_type object_name executions DESCENDING root_type root_name.
  ENDMETHOD.


  METHOD kind_of.
    " the fixed values of the root type in the usage data (domain SCMON_ROOTTYPE)
    result = SWITCH #( root_type
                       WHEN 'T' THEN `transaction`
                       WHEN 'S' THEN `report`
                       WHEN 'B' THEN `batch job`
                       WHEN 'C' THEN `remote function call`
                       WHEN 'U' THEN `URL`
                       WHEN 'O' THEN `OData V2 service`
                       WHEN '4' THEN `OData V4 service`
                       WHEN 'V' THEN `update task`
                       WHEN 'D' THEN `daemon`
                       WHEN 'A' THEN `InA service`
                       WHEN 'Q' THEN `SQL service`
                       WHEN 'I' THEN `initial`
                       ELSE root_type ).
  ENDMETHOD.


  METHOD objects_that_ran.
    LOOP AT assessments REFERENCE INTO DATA(assessment) WHERE executions > 0.
      INSERT VALUE #( object_type = assessment->object_type
                      object_name = assessment->object_name ) INTO TABLE result.
    ENDLOOP.
  ENDMETHOD.


  METHOD zif_ccr_assessment~object_report.
    IF NOT line_exists( assessments[ object_type = object_type
                                     object_name = object_name ] ).
      RETURN.
    ENDIF.
    DATA(assessment) = assessments[ object_type = object_type
                                    object_name = object_name ].
    DATA(detail) = detail_of( assessment    = assessment
                              with_findings = abap_true ).
    detail-entry_points = zif_ccr_assessment~entry_points_of( VALUE #( ( object_type = object_type
                                                                         object_name = object_name ) ) ).
    result = VALUE #( assessments = VALUE #( ( assessment ) )
                      details     = VALUE #( ( detail ) ) ).
  ENDMETHOD.


  METHOD details_of.
    LOOP AT assessments REFERENCE INTO DATA(assessment).
      INSERT detail_of( assessment    = assessment->*
                        with_findings = with_findings ) INTO TABLE result.
    ENDLOOP.
    IF with_findings = abap_true.
      add_entry_points( CHANGING details = result ).
    ENDIF.
  ENDMETHOD.


  METHOD detail_of.
    DATA(object) = VALUE zif_ccr_classifier=>object_key(
      scope_objects[ object_type = assessment-object_type
                     object_name = assessment-object_name ] OPTIONAL ).
    result = VALUE #( object_type     = assessment-object_type
                      object_name     = assessment-object_name
                      package         = object-package
                      author          = object-author
                      idle_procedures = VALUE #( idle_objects[ object_type = assessment-object_type
                                                               object_name = assessment-object_name
                                                             ]-idle_procedures OPTIONAL )
                      findings        = COND #( WHEN     with_findings = abap_true
                                                     AND assessment-level <> zif_ccr_level_rules=>level-a
                                                THEN findings_of( assessment ) ) ).
  ENDMETHOD.


  METHOD add_entry_points.
    " one read for all objects that ran; they come sorted, the most executions first
    DATA(entry_points) = zif_ccr_assessment~entry_points_of( objects_that_ran( ) ).
    LOOP AT entry_points REFERENCE INTO DATA(entry_point).
      IF NOT line_exists( details[ object_type = entry_point->object_type
                                   object_name = entry_point->object_name ] ).
        CONTINUE.
      ENDIF.
      DATA(detail) = REF #( details[ object_type = entry_point->object_type
                                     object_name = entry_point->object_name ] ).
      IF lines( detail->entry_points ) < zif_ccr_assessment=>export_entry_points.
        INSERT entry_point->* INTO TABLE detail->entry_points.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.


  METHOD findings_of.
    DATA(details) = atc_reader->finding_details( object_type = assessment-object_type
                                                 object_name = assessment-object_name ).
    LOOP AT details REFERENCE INTO DATA(detail).
      DATA(level) = level_rules->level_of( VALUE #( object_type = assessment-object_type
                                                    object_name = assessment-object_name
                                                    check_name  = detail->check_name
                                                    code        = detail->code
                                                    kind        = detail->kind ) ).
      IF level <> zif_ccr_level_rules=>level-none.
        INSERT VALUE #( check_name      = detail->check_name
                        code            = detail->code
                        level           = level
                        include         = detail->sub_object
                        line            = detail->line
                        message         = detail->message
                        sap_object_type = detail->ref_object_type
                        sap_object_name = detail->ref_object_name
                        successor       = zif_ccr_assessment~successor_names( detail->successor ) )
               INTO TABLE result.
      ENDIF.
    ENDLOOP.
    SORT result BY include line.
  ENDMETHOD.


  METHOD zif_ccr_assessment~successor_names.
    DATA unique TYPE string_table.

    DATA(names) = text.
    IF find( val = names
             sub = `: ` ) >= 0.
      names = substring_after( val = names
                               sub = `: ` ).
    ENDIF.
    SPLIT names AT `,` INTO TABLE DATA(parts).
    LOOP AT parts REFERENCE INTO DATA(part).
      DATA(name) = condense( part->* ).
      IF name IS NOT INITIAL AND NOT line_exists( unique[ table_line = name ] ).
        INSERT name INTO TABLE unique.
      ENDIF.
    ENDLOOP.
    result = concat_lines_of( table = unique
                              sep   = `, ` ).
  ENDMETHOD.


  METHOD usage_context_of.
    DATA descriptions TYPE string_table.
    DATA systems TYPE string_table.

    LOOP AT data_sets REFERENCE INTO DATA(data_set).
      INSERT |{ data_set->description }| INTO TABLE descriptions.
      IF NOT line_exists( systems[ table_line = |{ data_set->system_id }| ] ).
        INSERT |{ data_set->system_id }| INTO TABLE systems.
      ENDIF.
      IF result-usage_from IS INITIAL OR data_set->date_from < result-usage_from.
        result-usage_from = data_set->date_from.
      ENDIF.
      IF data_set->date_to > result-usage_to.
        result-usage_to = data_set->date_to.
      ENDIF.
      " periods can overlap, so the days are not added up: the longest data set counts
      IF data_set->days_available > result-usage_days.
        result-usage_days = data_set->days_available.
      ENDIF.
    ENDLOOP.
    result-usage_description = concat_lines_of( table = descriptions
                                                sep   = ` + ` ).
    result-usage_system      = concat_lines_of( table = systems
                                                sep   = ` + ` ).
  ENDMETHOD.


  METHOD usages_of.
    LOOP AT usage_ids REFERENCE INTO DATA(usage_id).
      DATA(usages) = usage_reader->usages( usage_id = usage_id->*
                                           objects  = objects ).
      LOOP AT usages REFERENCE INTO DATA(usage).
        IF NOT line_exists( result[ object_type = usage->object_type
                                    object_name = usage->object_name ] ).
          INSERT usage->* INTO TABLE result.
          CONTINUE.
        ENDIF.
        DATA(total) = REF #( result[ object_type = usage->object_type
                                     object_name = usage->object_name ] ).
        total->executions += usage->executions.
        total->last_used   = COND #( WHEN usage->last_used > total->last_used
                                     THEN usage->last_used
                                     ELSE total->last_used ).
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.


  METHOD procedure_usages_of.
    LOOP AT usage_ids REFERENCE INTO DATA(usage_id).
      DATA(usages) = usage_reader->procedure_usages( usage_id = usage_id->*
                                                     objects  = objects ).
      LOOP AT usages REFERENCE INTO DATA(usage).
        IF NOT line_exists( result[ class_name = usage->class_name
                                    name       = usage->name ] ).
          INSERT usage->* INTO TABLE result.
          CONTINUE.
        ENDIF.
        DATA(total) = REF #( result[ class_name = usage->class_name
                                     name       = usage->name ] ).
        total->executions += usage->executions.
        total->last_used   = COND #( WHEN usage->last_used > total->last_used
                                     THEN usage->last_used
                                     ELSE total->last_used ).
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.


  METHOD service_calls_of.
    LOOP AT usage_ids REFERENCE INTO DATA(usage_id).
      DATA(calls) = usage_reader->service_calls( usage_id->* ).
      INSERT LINES OF calls INTO TABLE result.
    ENDLOOP.
  ENDMETHOD.


  METHOD scope_relations.
    result = atc_reader->relations( scope_objects ).
    INSERT LINES OF view_relations( ) INTO TABLE result.
  ENDMETHOD.


  METHOD view_relations.
    DATA contents TYPE scanned_sources.

    DATA(scanner) = CAST zif_ccr_ddl_scan( NEW zcl_ccr_ddl_scan( ) ).
    DATA(sources) = atc_reader->ddl_sources( scope_objects ).
    LOOP AT sources REFERENCE INTO DATA(source).
      DATA(content) = scanner->content_of( source->source ).
      INSERT VALUE #( entity   = content-entity
                      ddl_name = source->name
                      uses     = content-uses ) INTO TABLE contents.
    ENDLOOP.
    LOOP AT contents REFERENCE INTO DATA(user).
      LOOP AT user->uses REFERENCE INTO DATA(named_use).
        DATA(relation) = relation_of( named_use = named_use->*
                                      user      = user->*
                                      contents  = contents ).
        IF relation IS NOT INITIAL.
          INSERT relation INTO TABLE result.
        ENDIF.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.


  METHOD relation_of.
    IF named_use-kind = zif_ccr_ddl_scan=>kind-method.
      " the class of a table function: its database procedure runs when the function is read
      result = VALUE #( object_type = class_type
                        object_name = named_use-name
                        relation    = zif_ccr_assessor=>relation-cds
                        target_type = view_type
                        target_name = user-ddl_name ).
      RETURN.
    ENDIF.
    " the entity names the DDL source that defines it; a table or an alias names none
    IF NOT line_exists( contents[ entity = named_use-name ] ).
      RETURN.
    ENDIF.
    DATA(used_ddl) = contents[ entity = named_use-name ]-ddl_name.
    IF used_ddl = user-ddl_name.
      RETURN.
    ENDIF.
    result = VALUE #( object_type = view_type
                      object_name = used_ddl
                      relation    = COND #( WHEN named_use-kind = zif_ccr_ddl_scan=>kind-selection
                                            THEN zif_ccr_assessor=>relation-cds
                                            ELSE zif_ccr_assessor=>relation-association )
                      target_type = view_type
                      target_name = user-ddl_name ).
  ENDMETHOD.


  METHOD service_usages.
    DATA services TYPE zif_ccr_classifier=>object_keys.

    LOOP AT relations REFERENCE INTO DATA(relation)
         WHERE relation = zif_ccr_assessor=>relation-service.
      INSERT VALUE #( object_type = relation->target_type
                      object_name = relation->target_name ) INTO TABLE services.
    ENDLOOP.
    " the calls are read from many rows: only when a checked CDS view is exposed
    IF services IS INITIAL.
      RETURN.
    ENDIF.
    result = assessor->service_usages( services = services
                                       calls    = service_calls_of( ) ).
  ENDMETHOD.


  METHOD target_usages.
    DATA targets TYPE zif_ccr_classifier=>object_keys.

    " the usage of the checked objects is read already; an object without a row did not run
    LOOP AT relations REFERENCE INTO DATA(relation)
         WHERE    relation = zif_ccr_assessor=>relation-referrer
               OR relation = zif_ccr_assessor=>relation-implementation.
      IF     relation->target_type IS NOT INITIAL
         AND NOT line_exists( scope_objects[ object_type = relation->target_type
                                             object_name = relation->target_name ] )
         AND NOT line_exists( usages[ object_type = relation->target_type
                                      object_name = relation->target_name ] ).
        INSERT VALUE #( object_type = relation->target_type
                        object_name = relation->target_name ) INTO TABLE targets.
      ENDIF.
    ENDLOOP.
    IF targets IS INITIAL.
      RETURN.
    ENDIF.
    result = usages_of( targets ).
  ENDMETHOD.


  METHOD referrers_of.
    result = atc_reader->referrers( candidates ).
    LOOP AT result REFERENCE INTO DATA(relation)
         WHERE relation = zif_ccr_assessor=>relation-local_referrer.
      DATA(package) = VALUE zif_ccr_classifier=>package_name(
        scope_objects[ object_type = relation->object_type
                       object_name = relation->object_name ]-package OPTIONAL ).
      IF package IS NOT INITIAL AND package(1) = local_package_prefix.
        relation->relation = zif_ccr_assessor=>relation-referrer.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.


  METHOD objects_not_in_use.
    LOOP AT assessments REFERENCE INTO DATA(assessment)
         WHERE     usage_state <> zif_ccr_assessor=>usage_state-used
               AND usage_state <> zif_ccr_assessor=>usage_state-derived.
      INSERT VALUE #( object_type = assessment->object_type
                      object_name = assessment->object_name ) INTO TABLE result.
    ENDLOOP.
  ENDMETHOD.


  METHOD never_ran_counts.
    DATA(all_places) = atc_reader->finding_places( ).
    CLEAR idle_objects.
    LOOP AT assessments REFERENCE INTO DATA(assessment)
         WHERE usage_state = zif_ccr_assessor=>usage_state-used
           AND level      <> zif_ccr_level_rules=>level-a.
      DATA(object_places) = zif_ccr_assessment~procedures_of(
        object_type = assessment->object_type
        object_name = assessment->object_name
        places      = clean_core_places( object_type = assessment->object_type
                                         object_name = assessment->object_name
                                         all_places  = all_places ) ).
      DATA(never_ran) = 0.
      LOOP AT object_places TRANSPORTING NO FIELDS WHERE ran = zif_ccr_procedures=>ran_state-no.
        never_ran += 1.
      ENDLOOP.
      IF never_ran > 0.
        INSERT VALUE #( object_type = assessment->object_type
                        object_name = assessment->object_name
                        findings    = never_ran ) INTO TABLE result.
        INSERT VALUE #( object_type     = assessment->object_type
                        object_name     = assessment->object_name
                        idle_procedures = idle_procedures_of( object_places ) ) INTO TABLE idle_objects.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.


  METHOD clean_core_places.
    LOOP AT all_places REFERENCE INTO DATA(place)
         WHERE object_type = object_type AND object_name = object_name.
      IF level_rules->level_of( CORRESPONDING #( place->* ) ) <> zif_ccr_level_rules=>level-none.
        INSERT VALUE #( include = place->include
                        line    = place->line ) INTO TABLE result.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.


  METHOD source_of.
    IF NOT line_exists( sources[ include = include ] ).
      INSERT VALUE #( include = include
                      lines   = atc_reader->source_of( include ) ) INTO TABLE sources.
    ENDIF.
    result = sources[ include = include ]-lines.
  ENDMETHOD.


  METHOD owners_of.
    result = VALUE #( ( object_type = object_type
                        object_name = object_name ) ).
    LOOP AT places REFERENCE INTO DATA(place) WHERE procedure_class IS NOT INITIAL.
      INSERT VALUE #( object_type = class_type
                      object_name = place->procedure_class ) INTO TABLE result.
    ENDLOOP.
  ENDMETHOD.


  METHOD has_finding.
    LOOP AT object_levels TRANSPORTING NO FIELDS WHERE level <> zif_ccr_level_rules=>level-a.
      result = abap_true.
      RETURN.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
