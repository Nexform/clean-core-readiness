"! <p class="shorttext synchronized" lang="EN">Rules for the ATC run series the report starts</p>
"! The report starts ATC as a run series, so that every run of the same packages belongs to one
"! series: the comparison with the previous run and the trend need that. These are the rules
"! around the series that need no system: its name, whether a stored series has to change, the
"! title of its runs, and how long the report waits for a run in the foreground.
INTERFACE zif_ccr_series_rules PUBLIC.

  "! Name of a run series: at most 16 characters (SATC_D_CI_CONFIG_SERIE_NAME)
  TYPES series_name TYPE c LENGTH 16.
  "! Title of the runs of a series: at most 70 characters (SATC_D_AC_RUN_TITLE)
  TYPES run_title TYPE c LENGTH 70.
  TYPES check_variant TYPE c LENGTH 30.
  TYPES package_names TYPE STANDARD TABLE OF zif_ccr_classifier=>package_name WITH EMPTY KEY.
  "! What a start does to a stored series: one of the values of CHANGE
  TYPES change_code TYPE c LENGTH 7.
  "! Why a series name cannot be used: one of the values of NAME_PROBLEM, initial when it can
  TYPES name_problem_code TYPE c LENGTH 8.

  TYPES:
    "! What a series checks: the check variant and the packages, each package by itself
    BEGIN OF series_setup,
      check_variant TYPE check_variant,
      packages      TYPE package_names,
    END OF series_setup.

  CONSTANTS: BEGIN OF change,
               "! No series of this name yet: the start creates it
               new     TYPE change_code VALUE 'NEW',
               "! The series checks the same: the start runs it again
               same    TYPE change_code VALUE 'SAME',
               "! The series checks other packages or another variant: ask before changing it
               changed TYPE change_code VALUE 'CHANGED',
             END OF change.

  CONSTANTS: BEGIN OF name_problem,
               empty    TYPE name_problem_code VALUE 'EMPTY',
               "! Names that start with $ belong to SAP (owner SYCM in the series repository)
               reserved TYPE name_problem_code VALUE 'RESERVED',
               "! Only A-Z, 0-9 and _
               chars    TYPE name_problem_code VALUE 'CHARS',
             END OF name_problem.

  CONSTANTS: BEGIN OF wait_minutes,
               default TYPE i VALUE 30,
               "! A dialog step may run 60 minutes on the test system: leave room for the list
               maximum TYPE i VALUE 55,
             END OF wait_minutes.

  CONSTANTS name_prefix TYPE string VALUE `ZCCR_`.

  "! The name the report proposes for the series of a selection: ZCCR_ and the last part of the
  "! first package without its namespace, wildcards and other signs, at most 16 characters.
  "! /ACME/SALES_ORD* gives ZCCR_SALES_ORD; a pattern with nothing left gives ZCCR.
  "!
  "! @parameter first_package | The first package or pattern of the selection
  "! @parameter result        | The proposed name, upper case
  METHODS proposed_name
    IMPORTING first_package TYPE csequence
    RETURNING VALUE(result) TYPE series_name.

  "! Whether the report may use a name for a series.
  "!
  "! @parameter name   | The name on the selection screen
  "! @parameter result | Initial when the name can be used, else one of the values of NAME_PROBLEM
  METHODS name_problem_of
    IMPORTING name          TYPE csequence
    RETURNING VALUE(result) TYPE name_problem_code.

  "! What a start does to the stored series. Packages compare as sets: order and duplicates do
  "! not count; case does.
  "!
  "! @parameter found    | Whether a series of the name exists
  "! @parameter stored   | What the stored series checks
  "! @parameter wanted   | What the selection asks for
  "! @parameter result   | One of the values of CHANGE
  METHODS change_of
    IMPORTING found         TYPE abap_bool
              stored        TYPE series_setup OPTIONAL
              wanted        TYPE series_setup
    RETURNING VALUE(result) TYPE change_code.

  "! The title of the runs of a series. ATC replaces &SYS&, &DOW&, &CW& and &YEAR& at each run;
  "! the title shows in the value help of the runs and names the job of the run (ATC:...).
  "!
  "! @parameter name   | Name of the series
  "! @parameter result | The title
  METHODS run_title_of
    IMPORTING name          TYPE csequence
    RETURNING VALUE(result) TYPE run_title.

  "! How long the report waits for a run in the foreground.
  "!
  "! @parameter minutes | Minutes on the selection screen
  "! @parameter result  | The default for 0 or less, the maximum above it, else the minutes
  METHODS wait_limit
    IMPORTING minutes       TYPE i
    RETURNING VALUE(result) TYPE i.

ENDINTERFACE.
