"! <p class="shorttext synchronized" lang="EN">Impact of SAP objects on custom code</p>
"! Turns the findings around: per SAP object that custom code uses, how many custom objects use
"! it, how many of them are in use, and the successor SAP names. One decision per SAP object
"! (switch to the successor, wrap it, ask SAP) settles the findings of all its users.
INTERFACE zif_ccr_impact PUBLIC.

  "! One clean core finding: a custom object uses an SAP object
  TYPES: BEGIN OF sap_object_use,
           object_type     TYPE zif_ccr_level_rules=>object_type,
           object_name     TYPE zif_ccr_level_rules=>object_name,
           level           TYPE zif_ccr_level_rules=>clean_core_level,
           ref_object_type TYPE string,
           ref_object_name TYPE string,
           successor       TYPE string,
         END OF sap_object_use.
  TYPES sap_object_uses TYPE STANDARD TABLE OF sap_object_use WITH EMPTY KEY.

  "! One SAP object with the custom code that uses it. LEVEL is the worst level of its
  "! findings; DEBT_SCORE their debt (B 1, C 3, D 10)
  TYPES: BEGIN OF impact,
           ref_object_type TYPE string,
           ref_object_name TYPE string,
           successor       TYPE string,
           level           TYPE zif_ccr_level_rules=>clean_core_level,
           findings        TYPE i,
           debt_score      TYPE i,
           "! Custom objects that use it, and those of them in use (used or used derived)
           objects         TYPE i,
           objects_in_use  TYPE i,
         END OF impact.
  "! The SAP objects used by most custom objects in use first
  TYPES impacts TYPE STANDARD TABLE OF impact WITH EMPTY KEY.

  "! Groups the findings by the SAP object they use. A finding without an SAP object (a
  "! critical statement, a modification) is grouped under an empty name.
  "!
  "! @parameter uses        | Clean core findings with the SAP object each one uses
  "! @parameter assessments | The assessed objects, for their usage
  "! @parameter result      | One row per SAP object; those used by most objects in use first,
  "!                          then by debt
  METHODS impacts_of
    IMPORTING uses          TYPE sap_object_uses
              assessments   TYPE zif_ccr_assessor=>assessments
    RETURNING VALUE(result) TYPE impacts.

ENDINTERFACE.
