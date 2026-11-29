"! <p class="shorttext synchronized" lang="EN">Procedure of a finding and whether it ran</p>
"! Finds the procedure (method, form, function module) a finding lies in, and joins it with the
"! usage data per procedure: a finding in a procedure that never ran is removed by deleting the
"! procedure, not by remediating it.
INTERFACE zif_ccr_procedures PUBLIC.

  "! Name of a class, global or local
  TYPES class_name TYPE c LENGTH 30.
  "! Name of a procedure: a method (an interface method as INTERFACE~METHOD), a form or a
  "! function module
  TYPES procedure_name TYPE c LENGTH 61.
  "! Name of an include program
  TYPES include_name TYPE c LENGTH 40.
  "! Lines of the source of an include
  TYPES source_lines TYPE STANDARD TABLE OF string WITH EMPTY KEY.
  "! Whether a procedure ran: one of the values of RAN_STATE
  TYPES ran_code TYPE c LENGTH 3.

  "! A procedure; CLASS_NAME is the class of a method and initial for a form or a function module
  TYPES: BEGIN OF procedure,
           class_name TYPE class_name,
           name       TYPE procedure_name,
         END OF procedure.

  "! Executions of one procedure in the usage data (SUSG: CLASSNAME and SUB_NAME)
  TYPES: BEGIN OF procedure_usage,
           class_name TYPE class_name,
           name       TYPE procedure_name,
           executions TYPE zif_ccr_assessor=>execution_count,
           last_used  TYPE d,
         END OF procedure_usage.
  "! One row per procedure that ran
  TYPES procedure_usages TYPE STANDARD TABLE OF procedure_usage WITH EMPTY KEY.

  "! The usage of a procedure: YES with its executions, NO, or initial when the procedure is not
  "! known (a finding outside any procedure, in a dialog module or in declarations)
  TYPES: BEGIN OF procedure_run,
           ran        TYPE ran_code,
           executions TYPE zif_ccr_assessor=>execution_count,
         END OF procedure_run.

  CONSTANTS: BEGIN OF ran_state,
               yes     TYPE ran_code VALUE 'YES',
               no      TYPE ran_code VALUE 'NO',
               unknown TYPE ran_code VALUE IS INITIAL,
             END OF ran_state.

  "! The procedure a source line lies in. The source is read backwards from the line to the
  "! nearest METHOD, FORM or FUNCTION statement; the class of a method is the class of the
  "! CLASS ... IMPLEMENTATION before it, or the global class of a class include
  "! (<class padded with = to 30>CMnnn). An ENDMETHOD, ENDFORM, ENDFUNCTION or ENDMODULE on
  "! the way, a MODULE statement, or no statement at all, gives no procedure (probe 1.7).
  "!
  "! @parameter source  | Lines of the include the finding is in
  "! @parameter line    | Line of the finding, counted from 1
  "! @parameter include | Name of the include, for the global class of a method
  "! @parameter result  | The procedure; initial when the line lies outside any procedure
  METHODS procedure_at
    IMPORTING source        TYPE source_lines
              line          TYPE i
              include       TYPE include_name
    RETURNING VALUE(result) TYPE procedure.

  "! Whether a procedure ran: a usage row with its name and, for a method, its class. A form or
  "! function module is matched by its name only.
  "!
  "! @parameter procedure | The procedure; initial gives an unknown state
  "! @parameter usages    | Usage of the procedures of the object that ran
  "! @parameter result    | YES with the executions, NO, or unknown
  METHODS run_of
    IMPORTING procedure     TYPE procedure
              usages        TYPE procedure_usages
    RETURNING VALUE(result) TYPE procedure_run.

ENDINTERFACE.
