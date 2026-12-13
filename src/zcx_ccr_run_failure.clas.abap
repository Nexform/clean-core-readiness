"! <p class="shorttext synchronized" lang="EN">The ATC run could not be started</p>
"! The runner could not store or start the run series, or read its state. The runner wraps the
"! exception of the system at its boundary, so that the report deals with this class only.
CLASS zcx_ccr_run_failure DEFINITION
  PUBLIC
  INHERITING FROM cx_static_check
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    "! What the system said about the failure; empty when it said nothing
    DATA reason TYPE string READ-ONLY.

    "! @parameter reason   | What the system said about the failure
    "! @parameter previous | The exception of the system, if there is one
    METHODS constructor
      IMPORTING reason   TYPE string OPTIONAL
                previous TYPE REF TO cx_root OPTIONAL.

ENDCLASS.


CLASS zcx_ccr_run_failure IMPLEMENTATION.

  METHOD constructor ##ADT_SUPPRESS_GENERATION.
    super->constructor( previous = previous ).
    me->reason = reason.
  ENDMETHOD.

ENDCLASS.
