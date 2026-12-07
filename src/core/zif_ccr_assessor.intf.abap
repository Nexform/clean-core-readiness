"! <p class="shorttext synchronized" lang="EN">Proposal for custom objects: keep, remediate, retire</p>
"! Joins the clean core level of custom objects with their usage and proposes what to do
"! with each of them.
INTERFACE zif_ccr_assessor PUBLIC.

  "! How often the code of an object ran in the period the usage data covers
  TYPES execution_count TYPE p LENGTH 16 DECIMALS 0.
  "! State of the usage of an object: one of the values of USAGE_STATE
  TYPES usage_state_code TYPE c LENGTH 8.
  "! What to do with an object: one of the values of PROPOSAL
  TYPES proposal_code TYPE c LENGTH 16.
  "! The first thing to do with an object: one of the values of NEXT_STEP
  TYPES next_step_code TYPE c LENGTH 16.
  "! Share of objects in percent, one decimal
  TYPES share_percent TYPE p LENGTH 4 DECIMALS 1.

  "! Usage of one object, summed over its procedures
  TYPES: BEGIN OF object_usage,
           object_type TYPE zif_ccr_level_rules=>object_type,
           object_name TYPE zif_ccr_level_rules=>object_name,
           executions  TYPE execution_count,
           last_used   TYPE d,
         END OF object_usage.
  "! One row per object that ran
  TYPES object_usages TYPE SORTED TABLE OF object_usage WITH UNIQUE KEY object_type object_name.

  "! How an object is tied to another one: one of the values of RELATION
  TYPES relation_code TYPE c LENGTH 15.
  "! An object tied to another one: a behavior pool to its behavior definition, a class to its
  "! superclass, an AMDP class to the AMDP marker interface, an object to other code that refers
  "! to it. TARGET_TYPE is initial when the type of the other object is not known.
  TYPES: BEGIN OF object_relation,
           object_type TYPE zif_ccr_level_rules=>object_type,
           object_name TYPE zif_ccr_level_rules=>object_name,
           relation    TYPE relation_code,
           target_type TYPE zif_ccr_level_rules=>object_type,
           target_name TYPE zif_ccr_level_rules=>object_name,
         END OF object_relation.
  "! Relations of the objects; an object can have several
  TYPES object_relations TYPE SORTED TABLE OF object_relation WITH NON-UNIQUE KEY object_type object_name.

  "! A custom object with its level, its usage and the proposal that follows from both
  TYPES: BEGIN OF assessment,
           object_type        TYPE zif_ccr_level_rules=>object_type,
           object_name        TYPE zif_ccr_level_rules=>object_name,
           level              TYPE zif_ccr_level_rules=>clean_core_level,
           findings_b         TYPE i,
           findings_c         TYPE i,
           findings_d         TYPE i,
           "! Findings that use an SAP object deleted in an upgrade (changelog of SAP objects)
           findings_upgrade   TYPE i,
           "! Findings weighted by level: B 1, C 3, D 10 (DEBT_WEIGHT)
           debt_score         TYPE i,
           "! Findings whose SAP object has a successor, and their debt score: what a switch to
           "! the successors removes
           findings_successor TYPE i,
           potential_score    TYPE i,
           "! Findings of an object that ran, in procedures that never ran
           findings_never_ran TYPE i,
           usage_state        TYPE usage_state_code,
           executions         TYPE execution_count,
           last_used          TYPE d,
           proposal           TYPE proposal_code,
           next_step          TYPE next_step_code,
           "! For an object that did not run but whose usage is unknown: the relation to the
           "! object that ran or cannot be judged, and that object - for a behavior pool its
           "! behavior definition. For an object proposed for retirement: code that refers to it
           "! and did not run either, to retire with it
           related_by         TYPE relation_code,
           related_object     TYPE zif_ccr_level_rules=>object_name,
           "! Number of the group of objects to retire that refer to each other; 0 for an
           "! object that can go alone
           retire_cluster     TYPE i,
         END OF assessment.
  "! One row per custom object
  TYPES assessments TYPE SORTED TABLE OF assessment WITH UNIQUE KEY object_type object_name.

  "! Number of findings of an object
  TYPES: BEGIN OF finding_count,
           object_type TYPE zif_ccr_level_rules=>object_type,
           object_name TYPE zif_ccr_level_rules=>object_name,
           findings    TYPE i,
         END OF finding_count.
  TYPES finding_counts TYPE SORTED TABLE OF finding_count WITH UNIQUE KEY object_type object_name.

  "! Number of objects of one level, by usage state
  TYPES: BEGIN OF summary_line,
           level      TYPE zif_ccr_level_rules=>clean_core_level,
           "! Objects in use, measured or derived
           used       TYPE i,
           "! Part of USED that is derived from related objects
           derived    TYPE i,
           unknown    TYPE i,
           not_used   TYPE i,
           total      TYPE i,
           debt_score TYPE i,
           "! Sum of the potential scores: the debt that switches to successors remove
           potential  TYPE i,
         END OF summary_line.
  "! One line per level, A to D
  TYPES summary TYPE STANDARD TABLE OF summary_line WITH EMPTY KEY.

  "! Calls of one OData entry point in the usage data: ROOT_NAME names the service binding or
  "! gateway service, EXECUTIONS are the runs of the object that ran most often under it
  TYPES: BEGIN OF service_call,
           root_type  TYPE c LENGTH 1,
           root_name  TYPE c LENGTH 60,
           executions TYPE execution_count,
           last_used  TYPE d,
         END OF service_call.
  "! One row per entry point
  TYPES service_calls TYPE STANDARD TABLE OF service_call WITH EMPTY KEY.

  "! What started code of an object in the usage data: a transaction, a report, a job, a
  "! service, a remote call. ROOT_TYPE is the code of the usage data, KIND says it in words;
  "! EXECUTIONS are the runs of the procedures of the object under this entry point.
  TYPES: BEGIN OF entry_point,
           object_type TYPE zif_ccr_level_rules=>object_type,
           object_name TYPE zif_ccr_level_rules=>object_name,
           root_type   TYPE c LENGTH 1,
           root_name   TYPE c LENGTH 60,
           kind        TYPE c LENGTH 20,
           executions  TYPE execution_count,
           last_used   TYPE d,
         END OF entry_point.
  "! The entry points of an object together, the one with the most executions first
  TYPES entry_point_list TYPE STANDARD TABLE OF entry_point WITH EMPTY KEY.

  "! UNKNOWN is the state of an object whose usage cannot be measured: usage data exists for
  "! classes, function groups and programs only. DERIVED is "used (derived)": an object whose
  "! usage cannot be measured, but a related object that uses it is in use.
  CONSTANTS: BEGIN OF usage_state,
               used     TYPE usage_state_code VALUE 'USED',
               derived  TYPE usage_state_code VALUE 'DERIVED',
               not_used TYPE usage_state_code VALUE 'NOT USED',
               unknown  TYPE usage_state_code VALUE 'UNKNOWN',
             END OF usage_state.

  "! BEHAVIOR_DEFINITION ties a behavior pool to its behavior definition; SUPERCLASS ties a
  "! class to the class it inherits from; AMDP marks a class with database procedures, which
  "! the usage data does not show; REFERRER ties an object to other code that refers to it;
  "! MAINTENANCE ties the function group of a maintenance dialog to its table or view;
  "! ENHANCEMENT ties a BAdI implementation class to its enhancement implementation.
  "! SERVICE ties a CDS view to a service binding that exposes it; IMPLEMENTATION ties an
  "! interface to a class that implements it. BEHAVIOR_POOL, BADI_CLASS and ENTITY only name
  "! why an object is used (derived): one of the pools of a behavior definition or one of the
  "! classes of an enhancement implementation ran, or the behavior definition or CDS view of
  "! the same name is used.
  "! CDS ties a CDS view to a view that reads it (FROM, JOIN, projection), and the class of a
  "! table function to that table function; ASSOCIATION ties a CDS view to a view that only
  "! points to it with an association or composition. NO_CONSUMER is no relation: it marks an
  "! object whose usage cannot be measured and that has no relation at all. LOCAL_REFERRER ties
  "! an object to code in a local package that refers to it: such code cannot exist in
  "! production, so it neither keeps the object nor makes it used; the row only shows it.
  CONSTANTS: BEGIN OF relation,
               behavior_definition TYPE relation_code VALUE 'BDEF',
               superclass          TYPE relation_code VALUE 'SUPERCLASS',
               amdp                TYPE relation_code VALUE 'AMDP',
               referrer            TYPE relation_code VALUE 'REFERRER',
               maintenance         TYPE relation_code VALUE 'MAINTAINS',
               enhancement         TYPE relation_code VALUE 'ENHO',
               service             TYPE relation_code VALUE 'SERVICE',
               implementation      TYPE relation_code VALUE 'IMPL CLASS',
               behavior_pool       TYPE relation_code VALUE 'POOL',
               badi_class          TYPE relation_code VALUE 'BADI CLASS',
               entity              TYPE relation_code VALUE 'ENTITY',
               cds                 TYPE relation_code VALUE 'CDS',
               association         TYPE relation_code VALUE 'ASSOCIATION',
               no_consumer         TYPE relation_code VALUE 'NO CONSUMER',
               local_referrer      TYPE relation_code VALUE 'LOCAL REFERRER',
             END OF relation.

  "! Weight of one finding in the technical debt score: the worse the level, the more effort it
  "! stands for. This tool's weights, after the key figures of the custom code migration
  "! (software-heroes.com, "CCM - Calculate key figures"); SAP Cloud ALM computes its own score.
  "! They are the default: weights of type ZIF_CCR_LEVEL_RULES=>DEBT_WEIGHTS can replace them.
  CONSTANTS: BEGIN OF debt_weight,
               b TYPE i VALUE 1,
               c TYPE i VALUE 3,
               d TYPE i VALUE 10,
             END OF debt_weight.

  "! RETIRE marks a candidate: the owner of the object decides, nothing is deleted.
  "! RETIRE WITH BDEF is a behavior pool that did not run: it cannot go without its behavior
  "! definition, so the two are retired together or not at all. RETIRE WITH ENHO is the same
  "! for a BAdI implementation class and its enhancement implementation.
  CONSTANTS: BEGIN OF proposal,
               keep             TYPE proposal_code VALUE 'KEEP',
               remediate        TYPE proposal_code VALUE 'REMEDIATE',
               remediate_first  TYPE proposal_code VALUE 'REMEDIATE FIRST',
               retire           TYPE proposal_code VALUE 'RETIRE',
               retire_with_bdef TYPE proposal_code VALUE 'RETIRE WITH BDEF',
               retire_with_enho TYPE proposal_code VALUE 'RETIRE WITH ENHO',
             END OF proposal.

  "! The first step with an object: RETIRE it when it is not used; DELETE PROCEDURE for an
  "! object in use with findings in procedures that never ran; USE SUCCESSOR when SAP names a
  "! successor for a finding; REMEDIATE at level C or D; NONE otherwise.
  CONSTANTS: BEGIN OF next_step,
               retire           TYPE next_step_code VALUE 'RETIRE',
               delete_procedure TYPE next_step_code VALUE 'DELETE PROCEDURE',
               use_successor    TYPE next_step_code VALUE 'USE SUCCESSOR',
               remediate        TYPE next_step_code VALUE 'REMEDIATE',
               none             TYPE next_step_code VALUE 'NONE',
             END OF next_step.

  "! Proposes for every object: RETIRE when it can be measured and did not run; otherwise
  "! KEEP at level A or B, REMEDIATE at level C, REMEDIATE FIRST at level D. An object whose
  "! usage is unknown is never proposed for retirement. A behavior pool that did not run is
  "! proposed RETIRE WITH BDEF instead of RETIRE, a BAdI implementation class RETIRE WITH ENHO.
  "!
  "! An object that did not run is not "not used" when a related object keeps it: SUSG records
  "! the class whose code ran, so a class whose code is inherited, or a behavior pool whose
  "! behavior definition another pool serves, can be in use without a row of its own; SUSG does
  "! not show database procedures (AMDP); a maintenance dialog runs only when someone maintains
  "! its table, often once and in another system; another class of the same enhancement
  "! implementation may run; and code that refers to the object may run. Its usage
  "! is unknown, and the row names the relation and the related object. A referrer keeps the
  "! object when it ran, when its usage cannot be measured or its type is not known, or when it
  "! is one of the assessed objects and is kept itself. When only referrers that did not run
  "! refer to an object, it stays "not used" and the row names one of them: they go together.
  "!
  "! An object whose usage cannot be measured is "used (derived)" when an object that uses it
  "! is in use: a CDS view exposed in a service binding that was called or whose behavior
  "! definition is used, a behavior definition one of whose pools ran or whose CDS view is
  "! used, an enhancement implementation one of
  "! whose BAdI classes ran, an interface that a class which ran implements, and any of them
  "! when code that refers to it is in use, measured or derived. A CDS view is also used
  "! (derived) when a view in use reads it, down the whole view stack, and so is the class of a
  "! table function in use, whose database procedure leaves no usage row. The row names the
  "! relation and the object, and LAST_USED is the last use of that object.
  "!
  "! What stays usage unknown without a relation gets a reason where there is one: ASSOCIATION
  "! and the view, when a view in use only points to it - an association is read only when a
  "! consumer follows it; NO CONSUMER, when the relations name nothing that uses the object.
  "!
  "! Objects that did not run and refer to each other go together: deleting one breaks the
  "! others. Each such group gets a number in RETIRE_CLUSTER, counted from 1 in the order of
  "! the objects.
  "!
  "! @parameter object_levels | Custom objects with their clean core level
  "! @parameter usages        | Usage of the objects that ran, also of referrers and
  "!                            implementing classes that are not assessed, and of the service
  "!                            bindings (type SRVB, see SERVICE_USAGES) - other objects have no row
  "! @parameter relations     | Behavior definition of each behavior pool, superclass of each
  "!                            class, AMDP classes, referrers, the table of a maintenance dialog,
  "!                            the enhancement of a BAdI class, the service bindings of a CDS
  "!                            view, the classes of an interface, the views that read or
  "!                            point to a CDS view - a behavior pool is a class with a
  "!                            BEHAVIOR_DEFINITION relation
  "! @parameter never_ran     | For objects that ran: their findings in procedures that never
  "!                            ran (see ZIF_CCR_PROCEDURES)
  "! @parameter result        | The objects of OBJECT_LEVELS with usage, proposal and next step
  METHODS assess
    IMPORTING object_levels TYPE zif_ccr_classifier=>object_levels
              usages        TYPE object_usages
              relations     TYPE object_relations OPTIONAL
              never_ran     TYPE finding_counts OPTIONAL
    RETURNING VALUE(result) TYPE assessments.

  "! Counts the assessed objects per level and usage state, and sums their debt score: how
  "! much custom code there is on each level, and how much of it is in use.
  "!
  "! @parameter assessments | Assessed objects
  "! @parameter result      | One line for each level A to D, also for a level without objects
  METHODS summarize
    IMPORTING assessments   TYPE assessments
    RETURNING VALUE(result) TYPE summary.

  "! Usage of service bindings from the calls of OData entry points. An entry point belongs to a
  "! binding when its name holds /<namespace>/<binding>/ or ends with /<namespace>/<binding>,
  "! the namespace without slashes and SAP for a binding without one: OData V4
  "! /SAP/OPU/ODATA4/<namespace>/<binding>/<repository>, OData V2 /<namespace>/<binding>/<version>
  "! (probes 1.5, 1.6). A name cut at the front can miss; the binding then has no row.
  "!
  "! @parameter services | Service bindings, type SRVB
  "! @parameter calls    | Calls of the OData entry points in the usage data
  "! @parameter result   | One row per binding that was called: executions summed, last use
  METHODS service_usages
    IMPORTING services      TYPE zif_ccr_classifier=>object_keys
              calls         TYPE service_calls
    RETURNING VALUE(result) TYPE object_usages.

  "! The objects of one package: how many, how clean, how much debt and who still uses them
  TYPES: BEGIN OF package_summary,
           package         TYPE zif_ccr_classifier=>package_name,
           objects         TYPE i,
           "! Objects at level A or B
           clean           TYPE i,
           "! CLEAN in percent of OBJECTS
           share           TYPE share_percent,
           debt_score      TYPE i,
           potential_score TYPE i,
           "! Used, measured or derived
           used            TYPE i,
           unknown         TYPE i,
           not_used        TYPE i,
         END OF package_summary.
  TYPES package_summaries TYPE SORTED TABLE OF package_summary WITH UNIQUE KEY package.

  "! The assessments per package.
  "!
  "! @parameter assessments | Result of ASSESS
  "! @parameter objects     | The objects with their package; an object that is missing counts
  "!                          for the package without a name
  "! @parameter result      | One row per package
  METHODS summarize_packages
    IMPORTING assessments   TYPE assessments
              objects       TYPE zif_ccr_classifier=>object_keys
    RETURNING VALUE(result) TYPE package_summaries.

  "! Clean core share: the objects at level A or B, in percent of all objects - the KPI SAP
  "! Cloud ALM reports for the extensibility of a system.
  "!
  "! @parameter summary | Summary of the assessed objects
  "! @parameter result  | Share in percent; 0 without objects
  METHODS clean_core_share
    IMPORTING summary       TYPE summary
    RETURNING VALUE(result) TYPE share_percent.

  "! Unused share: the objects that did not run, in percent of all objects. Objects whose
  "! usage is unknown do not count as unused.
  "!
  "! @parameter summary | Summary of the assessed objects
  "! @parameter result  | Share in percent; 0 without objects
  METHODS unused_share
    IMPORTING summary       TYPE summary
    RETURNING VALUE(result) TYPE share_percent.

  "! The weights this assessor gives a finding per level in the debt score.
  METHODS applied_weights
    RETURNING VALUE(result) TYPE zif_ccr_level_rules=>debt_weights.

ENDINTERFACE.
