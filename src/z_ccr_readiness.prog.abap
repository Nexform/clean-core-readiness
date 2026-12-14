*###################################################################*
*#-----------------------------------------------------------------#*
*#      |\\/\\//\|        -----------------------------------      #*
*#      |        |       /      Report: Z_CCR_READINESS      \     #*
*#      |  (*) (*)      /                                     \    #*
*#      |       __)    /        Version: 1.36 ()               \   #*
*#     (C    _____\   /         Magic. Do not touch.            \  #*
*#       \  (__(   --{-------------------------------------------} #*
*#       |    /       \         Created By : George Drakos      /  #*
*#       /====\        \        Created On : 26/11/2026        /   #*
*#      /     o\        \       SAP Version: S4CORE 109       /    #*
*#     /       o\        \                                   /     #*
*#    /         o\        \     S4HANA ON PREMISE 2025      /      #*
*#   /           o\        \                               /       #*
*#  /             o\        -------------------------------        #*
*#-----------------------------------------------------------------#*
*###################################################################*
*&--------------------------------------------------------------------&*
*&              M O D I F I C A T I O N    L O G                      &*
*&--------------------------------------------------------------------&*
*& Description    : Clean core readiness of custom objects: level A-D *
*&                  from an ATC run, usage from SUSG, a proposal per   *
*&                  object (keep, remediate, retire). Read-only.       *
*& Author         : George Drakos                                      *
*& Date           : 26/11/2026                                         *
*& Change Request :                                                    *
*&--------------------------------------------------------------------&*
*& Description    : Value helps: ID columns with a dictionary type;    *
*&                  failure of the value help told apart from no values*
*& Author         : George Drakos                                      *
*& Date           : 26/11/2026                                         *
*& Change Request :                                                    *
*&--------------------------------------------------------------------&*
*& Description    : Pushbuttons for the steps to run ATC and a jump to *
*&                  transaction ATC; required fields checked in the    *
*&                  report, so the buttons work on an empty screen     *
*& Author         : George Drakos                                      *
*& Date           : 27/11/2026                                         *
*& Change Request :                                                    *
*&--------------------------------------------------------------------&*
*& Description    : Packages and object types are the scope: findings *
*&                  of objects outside them are left out               *
*& Author         : George Drakos                                      *
*& Date           : 27/11/2026                                         *
*& Change Request :                                                    *
*&--------------------------------------------------------------------&*
*& Description    : The run must have checked this system: system of  *
*&                  the run in the value help and the list header, stop*
*&                  for a run of another system or object provider     *
*& Author         : George Drakos                                      *
*& Date           : 29/11/2026                                         *
*& Change Request :                                                    *
*&--------------------------------------------------------------------&*
*& Description    : Retire safety: where-used of the objects proposed  *
*&                  for retirement and the usage of their referrers;   *
*&                  AMDP classes are never "not used"                  *
*& Author         : George Drakos                                      *
*& Date           : 29/11/2026                                         *
*& Change Request :                                                    *
*&--------------------------------------------------------------------&*
*& Description    : Parts of larger objects: maintenance dialogs are   *
*&                  never "not used", BAdI implementation classes are  *
*&                  retired with their enhancement implementation      *
*& Author         : George Drakos                                      *
*& Date           : 29/11/2026                                         *
*& Change Request :                                                    *
*&--------------------------------------------------------------------&*
*& Description    : Findings that break at upgrade: count in the list, *
*&                  flag in the popup, loaded changelog in the header  *
*& Author         : George Drakos                                      *
*& Date           : 29/11/2026                                         *
*& Change Request :                                                    *
*&--------------------------------------------------------------------&*
*& Description    : Technical debt score per object and level, clean   *
*&                  core share in the total line                       *
*& Author         : George Drakos                                      *
*& Date           : 29/11/2026                                         *
*& Change Request :                                                    *
*&--------------------------------------------------------------------&*
*& Description    : Used (derived): CDS views of called services, and  *
*&                  definitions, interfaces, enhancements, CDS views   *
*&                  used by code that is in use                        *
*& Author         : George Drakos                                      *
*& Date           : 29/11/2026                                         *
*& Change Request :                                                    *
*&--------------------------------------------------------------------&*
*& Description    : Findings popup: procedure of each finding, whether *
*&                  it ran, hint to delete a procedure that never ran  *
*& Author         : George Drakos                                      *
*& Date           : 29/11/2026                                         *
*& Change Request :                                                    *
*&--------------------------------------------------------------------&*
*& Description    : Worklist: successor findings, potential score,    *
*&                  findings that never ran, next step; objects in use *
*&                  with the highest debt first                        *
*& Author         : George Drakos                                      *
*& Date           : 29/11/2026                                         *
*& Change Request :                                                    *
*&--------------------------------------------------------------------&*
*& Description    : Output choice; impact view by SAP object with the  *
*&                  custom objects that use it                         *
*& Author         : George Drakos                                      *
*& Date           : 29/11/2026                                         *
*& Change Request :                                                    *
*&--------------------------------------------------------------------&*
*& Description    : Compare with a previous ATC run: level then, new   *
*&                  and fixed findings, better or worse                *
*& Author         : George Drakos                                      *
*& Date           : 29/11/2026                                         *
*& Change Request :                                                    *
*&--------------------------------------------------------------------&*
*& Description    : Download as JSON file or HTML summary              *
*& Author         : George Drakos                                      *
*& Date           : 29/11/2026                                         *
*& Change Request :                                                    *
*&--------------------------------------------------------------------&*
*& Description    : The assessment runs in ZCL_CCR_ASSESSMENT; the     *
*&                  report keeps screen, value helps, lists, download  *
*& Author         : George Drakos                                      *
*& Date           : 06/12/2026                                         *
*& Change Request :                                                    *
*&--------------------------------------------------------------------&*
*& Description    : CDS view stack: Related by CDS, ASSOCIATION and    *
*&                  NO CONSUMER (rules in the core, no change here)    *
*& Author         : George Drakos                                      *
*& Date           : 06/12/2026                                         *
*& Change Request :                                                    *
*&--------------------------------------------------------------------&*
*& Description    : Referrers in local packages: LOCAL REFERRER        *
*&                  (rules in the core and the reader, no change here) *
*& Author         : George Drakos                                      *
*& Date           : 06/12/2026                                         *
*& Change Request :                                                    *
*&--------------------------------------------------------------------&*
*& Description    : Column Cluster: objects to retire that refer to    *
*&                  each other, sorted together                        *
*& Author         : George Drakos                                      *
*& Date           : 06/12/2026                                         *
*& Change Request :                                                    *
*&--------------------------------------------------------------------&*
*& Description    : Further usage data sets (S_MORE); the header       *
*&                  lists every data set                               *
*& Author         : George Drakos                                      *
*& Date           : 06/12/2026                                         *
*& Change Request :                                                    *
*&--------------------------------------------------------------------&*
*& Description    : Output "By package"; column Author in the list     *
*& Author         : George Drakos                                      *
*& Date           : 07/12/2026                                         *
*& Change Request :                                                    *
*&--------------------------------------------------------------------&*
*& Description    : JSON file with the findings of each object         *
*&                  (schema version 2)                                 *
*& Author         : George Drakos                                      *
*& Date           : 07/12/2026                                         *
*& Change Request :                                                    *
*&--------------------------------------------------------------------&*
*& Description    : Without a previous run on the screen: comparison   *
*&                  with the run before this one in its run series     *
*& Author         : George Drakos                                      *
*& Date           : 07/12/2026                                         *
*& Change Request :                                                    *
*&--------------------------------------------------------------------&*
*& Description    : The note on local usage data stays when every      *
*&                  data set comes from this system                    *
*& Author         : George Drakos                                      *
*& Date           : 07/12/2026                                         *
*& Change Request :                                                    *
*&--------------------------------------------------------------------&*
*& Description    : Columns Usage and Related by keep the width of     *
*&                  their longest value                                *
*& Author         : George Drakos                                      *
*& Date           : 07/12/2026                                         *
*& Change Request :                                                    *
*&--------------------------------------------------------------------&*
*& Description    : Debt weights per level on the selection screen;    *
*&                  unused share in the header                         *
*& Author         : George Drakos                                      *
*& Date           : 07/12/2026                                         *
*& Change Request :                                                    *
*&--------------------------------------------------------------------&*
*& Description    : By package rolled up to a depth of the package     *
*&                  tree                                               *
*& Author         : George Drakos                                      *
*& Date           : 07/12/2026                                         *
*& Change Request :                                                    *
*&--------------------------------------------------------------------&*
*& Description    : Trend over the runs of the ATC run series in the   *
*&                  header, the JSON file and the HTML page            *
*& Author         : George Drakos                                      *
*& Date           : 07/12/2026                                         *
*& Change Request :                                                    *
*&--------------------------------------------------------------------&*
*& Description    : Entry points of an object: double click on         *
*&                  Usage, Executions or Last used; in the JSON file   *
*& Author         : George Drakos                                      *
*& Date           : 07/12/2026                                         *
*& Change Request :                                                    *
*&--------------------------------------------------------------------&*
*& Description    : Brief of an object to the clipboard: double click  *
*&                  on Proposal or Next step                           *
*& Author         : George Drakos                                      *
*& Date           : 07/12/2026                                         *
*& Change Request :                                                    *
*&--------------------------------------------------------------------&*
*& Description    : Output By function module; successor names in the  *
*&                  findings popup without the label of ATC            *
*& Author         : George Drakos                                      *
*& Date           : 07/12/2026                                         *
*& Change Request :                                                    *
*&--------------------------------------------------------------------&*
*& Description    : ABAP Doc comments where the syntax check accepts   *
*&                  them; no change in behavior                        *
*& Author         : George Drakos                                      *
*& Date           : 07/12/2026                                         *
*& Change Request :                                                    *
*&--------------------------------------------------------------------&*
*& Description    : Authorization check (S_DEVELOP, display) before    *
*&                  the run; transaction Z_CCR starts the report       *
*& Author         : George Drakos                                      *
*& Date           : 07/12/2026                                         *
*& Change Request :                                                    *
*&--------------------------------------------------------------------&*
*& Description    : Block Run ATC: start the run series of the         *
*&                  packages, in the background or waiting for it;     *
*&                  packages of the run from its run series            *
*& Author         : George Drakos                                      *
*& Date           : 13/12/2026                                         *
*& Change Request :                                                    *
*&--------------------------------------------------------------------&*
REPORT z_ccr_readiness.
" the function code of the selection screen: a run that the report waited for goes on to the
" assessment as if Execute had been pressed
TABLES sscrfields.
*&---------------------------------------------------------------------*
*& GLOBAL DATA DECLARATION
*&---------------------------------------------------------------------*
DATA package_name TYPE devclass.
DATA object_type TYPE trobjtype.
DATA usage_key TYPE sysuuid_c32.

*&----------------------------------------------------------------------*
*&CLASS lcl_value_help DEFINITION
*&----------------------------------------------------------------------*
"! Value helps of the selection screen: the runs of the check variant and the usage data sets.
CLASS lcl_value_help DEFINITION FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    "! Offers the complete runs of the check variant on the screen and puts the chosen one there.
    CLASS-METHODS choose_run.

    "! The same for the previous run, to compare with.
    CLASS-METHODS choose_previous_run.

    "! Offers the usage data sets and puts the chosen one on the screen.
    CLASS-METHODS choose_data_set.

    "! The same for the first of the further usage data sets.
    CLASS-METHODS choose_further_data_set.

    "! Offers the run series that have complete runs of the check variant, newest run first.
    CLASS-METHODS choose_series.

  PRIVATE SECTION.
    "! The value help reads its columns from the dictionary, so the ID column has a dictionary type
    TYPES hex_id TYPE sysuuid_c32.
    TYPES: BEGIN OF run_value,
             result_id      TYPE hex_id,
             title          TYPE satc_ac_resulth-title,
             run_series     TYPE satc_ac_resulth-run_series_name,
             scheduled_on   TYPE satc_ac_resulth-scheduled_on_ts,
             checked_system TYPE satc_ac_sys-system_id,
           END OF run_value.
    TYPES run_values TYPE STANDARD TABLE OF run_value WITH EMPTY KEY.
    TYPES: BEGIN OF series_value,
             run_series   TYPE satc_ac_resulth-run_series_name,
             title        TYPE satc_ac_resulth-title,
             scheduled_on TYPE satc_ac_resulth-scheduled_on_ts,
           END OF series_value.
    TYPES series_values TYPE STANDARD TABLE OF series_value WITH EMPTY KEY.
    TYPES: BEGIN OF data_set_value,
             usage_id    TYPE hex_id,
             system_id   TYPE susg_admin-sysid,
             kind        TYPE susg_admin-kind,
             date_from   TYPE susg_admin-date_from,
             date_to     TYPE susg_admin-date_to,
             description TYPE susg_admin-description,
           END OF data_set_value.
    TYPES data_set_values TYPE STANDARD TABLE OF data_set_value WITH EMPTY KEY.
    TYPES screen_values TYPE STANDARD TABLE OF dynpread WITH EMPTY KEY.

    CONSTANTS: BEGIN OF screen_field,
                 check_variant TYPE dynpread-fieldname VALUE 'P_CHKV',
                 run           TYPE dynpread-fieldname VALUE 'P_RUN',
                 previous_run  TYPE dynpread-fieldname VALUE 'P_PREV',
                 data_set      TYPE dynpread-fieldname VALUE 'P_USAGE',
                 further_set   TYPE dynpread-fieldname VALUE 'S_MORE-LOW',
                 series        TYPE dynpread-fieldname VALUE 'P_SERIE',
               END OF screen_field.
    CONSTANTS: BEGIN OF value_column,
                 run      TYPE dfies-fieldname VALUE 'RESULT_ID',
                 data_set TYPE dfies-fieldname VALUE 'USAGE_ID',
                 series   TYPE dfies-fieldname VALUE 'RUN_SERIES',
               END OF value_column.
    CONSTANTS single_value TYPE ddbool_d VALUE 'S'.

    "! The check variant as typed on the screen - a value help event does not transport it.
    CLASS-METHODS check_variant_on_screen
      RETURNING VALUE(result) TYPE zif_ccr_atc_reader=>check_variant.

    "! Offers the complete runs of the check variant on the screen for a screen field.
    CLASS-METHODS offer_runs
      IMPORTING screen_field TYPE dynpread-fieldname.

    "! Offers the usage data sets for a screen field.
    CLASS-METHODS offer_data_sets
      IMPORTING screen_field TYPE dynpread-fieldname.

    CLASS-METHODS offer
      IMPORTING value_column TYPE dfies-fieldname
                screen_field TYPE dynpread-fieldname
      CHANGING  values       TYPE STANDARD TABLE.

ENDCLASS.

*&----------------------------------------------------------------------*
*&CLASS lcl_atc_guide DEFINITION
*&----------------------------------------------------------------------*
"! Help for users who run ATC themselves: the steps to run ATC with the clean core variant, and
"! a jump to transaction ATC. The block Run ATC starts the run from the report (LCL_ATC_START).
CLASS lcl_atc_guide DEFINITION FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    CONSTANTS: BEGIN OF command,
                 show_steps TYPE sy-ucomm VALUE 'ATC_STEPS',
                 open_atc   TYPE sy-ucomm VALUE 'ATC_OPEN',
               END OF command.

    "! Reacts to the pushbuttons of the selection screen; other commands are left alone.
    CLASS-METHODS on_command
      IMPORTING command TYPE sy-ucomm.

  PRIVATE SECTION.
    TYPES: BEGIN OF step,
             step TYPE i,
             text TYPE string,
           END OF step.
    TYPES steps TYPE STANDARD TABLE OF step WITH EMPTY KEY.

    CONSTANTS atc_transaction TYPE sy-tcode VALUE 'ATC'.

    "! Shows the steps in a popup list.
    CLASS-METHODS show_steps.

    CLASS-METHODS open_atc.

ENDCLASS.

*&----------------------------------------------------------------------*
*&CLASS lcl_atc_start DEFINITION
*&----------------------------------------------------------------------*
"! Block Run ATC: stores the run series of the packages on the screen and starts it
"! (ZIF_CCR_ATC_RUNNER). The series checks the packages with all their subpackages, each by
"! itself. In the background the report returns at once and Refresh shows the state; in the
"! foreground it waits for the run, enters it as ATC run and goes on to the assessment. A series
"! that checks something else changes only after a question.
CLASS lcl_atc_start DEFINITION FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    CONSTANTS: BEGIN OF command,
                 start   TYPE sy-ucomm VALUE 'ATC_START',
                 refresh TYPE sy-ucomm VALUE 'ATC_STATE',
               END OF command.
    TYPES: BEGIN OF screen_input,
             check_variant TYPE zif_ccr_series_rules=>check_variant,
             packages      TYPE zif_ccr_atc_reader=>package_range,
             series        TYPE zif_ccr_series_rules=>series_name,
             foreground    TYPE abap_bool,
             wait_minutes  TYPE i,
             usage_id      TYPE sysuuid_c32,
           END OF screen_input.
    TYPES: BEGIN OF screen_output,
             "! The name of the series to show on the screen; initial: the field stays as it is
             series  TYPE zif_ccr_series_rules=>series_name,
             "! A complete run to enter as ATC run; initial: none
             run_id  TYPE sysuuid_c32,
             "! Go on to the assessment, as with Execute
             execute TYPE abap_bool,
           END OF screen_output.

    "! Reacts to the pushbuttons Start ATC run and Refresh; other commands are left alone.
    CLASS-METHODS on_command
      IMPORTING command       TYPE sy-ucomm
                input         TYPE screen_input
      RETURNING VALUE(result) TYPE screen_output.

    "! The runner, created at run time: the report then activates also where the classes of the
    "! ATC run series do not exist, and only the block Run ATC does not work. Initial when it
    "! cannot be created.
    CLASS-METHODS runner
      RETURNING VALUE(result) TYPE REF TO zif_ccr_atc_runner.

  PRIVATE SECTION.
    CONSTANTS runner_class TYPE seoclsname VALUE 'ZCL_CCR_ATC_RUNNER'.
    "! Seconds between two looks at the state of a run in the foreground
    CONSTANTS poll_seconds TYPE i VALUE 10.
    "! More packages than this: a question before the start, as a pattern such as * reaches
    "! every package of the system
    CONSTANTS many_packages TYPE i VALUE 1000.
    "! Answers of POPUP_TO_CONFIRM
    CONSTANTS yes_answer TYPE c LENGTH 1 VALUE '1'.
    CONSTANTS no_button TYPE c LENGTH 1 VALUE '2'.

    CLASS-DATA created_runner TYPE REF TO zif_ccr_atc_runner.
    "! The run started last in this session, for Refresh
    CLASS-DATA last_start TYPE zif_ccr_atc_runner=>started_run.

    CLASS-METHODS start
      IMPORTING input         TYPE screen_input
      RETURNING VALUE(result) TYPE screen_output.

    "! A runner exists, check variant and packages are entered, and the user may schedule a
    "! central or a team run. Gives a message otherwise.
    CLASS-METHODS can_start
      IMPORTING input         TYPE screen_input
      RETURNING VALUE(result) TYPE abap_bool.

    "! The name on the screen, or the proposed one when the field is empty; initial after a
    "! message when the name cannot be used.
    CLASS-METHODS series_name
      IMPORTING input         TYPE screen_input
      RETURNING VALUE(result) TYPE zif_ccr_series_rules=>series_name.

    "! The check variant and the packages with all their subpackages; no package after a message.
    CLASS-METHODS wanted_setup
      IMPORTING input         TYPE screen_input
      RETURNING VALUE(result) TYPE zif_ccr_series_rules=>series_setup.

    "! After the questions: starts the series and follows it in the background or the foreground.
    CLASS-METHODS launched
      IMPORTING input         TYPE screen_input
                name          TYPE zif_ccr_series_rules=>series_name
                setup         TYPE zif_ccr_series_rules=>series_setup
      RETURNING VALUE(result) TYPE screen_output.

    "! Asks before a series that checks something else changes, and before a start with very
    "! many packages.
    CLASS-METHODS start_confirmed
      IMPORTING name          TYPE zif_ccr_series_rules=>series_name
                setup         TYPE zif_ccr_series_rules=>series_setup
      RETURNING VALUE(result) TYPE abap_bool.

    CLASS-METHODS confirmed
      IMPORTING question      TYPE string
      RETURNING VALUE(result) TYPE abap_bool.

    "! Stores and starts the series, as a central run when the user may start one.
    CLASS-METHODS started
      IMPORTING name          TYPE zif_ccr_series_rules=>series_name
                setup         TYPE zif_ccr_series_rules=>series_setup
      RETURNING VALUE(result) TYPE abap_bool.

    "! Waits for the run started last, at most the minutes on the screen within the limits of
    "! ZIF_CCR_SERIES_RULES, and goes on to the assessment when it is complete and a usage data
    "! set is entered.
    CLASS-METHODS waited
      IMPORTING input         TYPE screen_input
      RETURNING VALUE(result) TYPE screen_output.

    "! The state of the run started last, as a message; the run to enter once it is complete.
    CLASS-METHODS outcome_of
      IMPORTING status        TYPE zif_ccr_atc_runner=>run_status
      RETURNING VALUE(result) TYPE screen_output.

    "! The state of the run started last, if it belongs to the series on the screen; else the
    "! newest complete run of that series.
    CLASS-METHODS refresh
      IMPORTING input         TYPE screen_input
      RETURNING VALUE(result) TYPE screen_output.

    CLASS-METHODS newest_run
      IMPORTING input         TYPE screen_input
      RETURNING VALUE(result) TYPE screen_output.

ENDCLASS.

*&----------------------------------------------------------------------*
*&CLASS lcl_alv DEFINITION
*&----------------------------------------------------------------------*
"! Shows the assessment as ALV list. Above it: the ATC run and the system it checked, the usage
"! period and the system of the usage data, a note when the usage data is weak ground for
"! retirement, and the number of objects per level and usage state. The ALV toolbar exports the
"! list to a spreadsheet. A click on the object name opens the object, a double click on a row
"! shows its clean core findings in a popup, and a double click on a finding opens the source at
"! its line - in a new window each time.
CLASS lcl_alv DEFINITION FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    TYPES:
      "! The previous run and the changes since then, when the list compares two runs
      BEGIN OF comparison,
        run     TYPE zif_ccr_atc_reader=>run,
        changes TYPE zif_ccr_comparison=>object_changes,
      END OF comparison.

    METHODS display
      IMPORTING assessments TYPE zif_ccr_assessor=>assessments
                summary     TYPE zif_ccr_assessor=>summary
                run         TYPE zif_ccr_atc_reader=>run
                data_sets   TYPE zif_ccr_usage_reader=>data_set_list
                atc_reader  TYPE REF TO zif_ccr_atc_reader
                flow        TYPE REF TO zif_ccr_assessment
                objects     TYPE zif_ccr_classifier=>object_keys
                changelogs  TYPE zif_ccr_atc_reader=>changelog_list
                weights     TYPE zif_ccr_level_rules=>debt_weights
                trend       TYPE zif_ccr_export=>trend_points
                comparison  TYPE comparison OPTIONAL.

  PRIVATE SECTION.
    "! A row of the list: the assessment with the color of its level
    TYPES BEGIN OF output_row.
    INCLUDE TYPE zif_ccr_assessor=>assessment.
    TYPES package TYPE zif_ccr_classifier=>package_name.
    "! Order of the worklist: 1 objects in use, 2 usage unknown, 3 not used
    TYPES work_group TYPE i.
    "! Compared with a previous run: level then, new and fixed findings, better or worse
    TYPES previous_level TYPE zif_ccr_level_rules=>clean_core_level.
    TYPES findings_new TYPE i.
    TYPES findings_fixed TYPE i.
    TYPES change TYPE zif_ccr_comparison=>change_code.
    "! Number of the cluster of objects to retire; empty for an object that can go alone
    TYPES cluster TYPE c LENGTH 6.
    TYPES author TYPE zif_ccr_classifier=>author_name.
    TYPES colors TYPE lvc_t_scol.
    TYPES END OF output_row.
    TYPES output_rows TYPE STANDARD TABLE OF output_row WITH EMPTY KEY.
    TYPES:
      "! SHORT is for a narrow column; without it the first 10 characters of TEXT are used
      BEGIN OF column_text,
        name  TYPE lvc_fname,
        text  TYPE scrtext_m,
        short TYPE scrtext_s,
      END OF column_text.
    TYPES column_texts TYPE STANDARD TABLE OF column_text WITH EMPTY KEY.
    "! Width of the columns Usage and Related by: their longest values, NOT USED and
    "! LOCAL REFERRER, with the length of the type behind the column
    CONSTANTS usage_width TYPE lvc_outlen VALUE '000008'.
    CONSTANTS relation_width TYPE lvc_outlen VALUE '000015'.
    "! A clean core finding of one object, as the popup shows it
    TYPES BEGIN OF finding_row.
    TYPES level TYPE zif_ccr_level_rules=>clean_core_level.
    TYPES kind_text TYPE string.
    INCLUDE TYPE zif_ccr_atc_reader=>finding_detail.
    "! The SAP object of the finding is deleted in an upgrade (changelog of SAP objects)
    TYPES breaks_at_upgrade TYPE abap_bool.
    "! The procedure the finding lies in, whether it ran and how often
    TYPES procedure_class TYPE zif_ccr_procedures=>class_name.
    TYPES procedure_name TYPE zif_ccr_procedures=>procedure_name.
    TYPES ran TYPE string.
    TYPES procedure_runs TYPE zif_ccr_assessor=>execution_count.
    TYPES hint TYPE string.
    TYPES ran_code TYPE zif_ccr_procedures=>ran_code.
    TYPES colors TYPE lvc_t_scol.
    TYPES END OF finding_row.
    TYPES finding_rows TYPE STANDARD TABLE OF finding_row WITH EMPTY KEY.

    "! Workbench types to open a source: include of a class, include of a program
    CONSTANTS class_include TYPE string VALUE `CINC`.
    CONSTANTS program_include TYPE string VALUE `PROG`.
    CONSTANTS class_type TYPE zif_ccr_level_rules=>object_type VALUE 'CLAS'.
    CONSTANTS:
      "! ALV colors of the levels: A green, B yellow, C orange, D red
      BEGIN OF level_color,
        a TYPE lvc_col VALUE '5',
        b TYPE lvc_col VALUE '3',
        c TYPE lvc_col VALUE '7',
        d TYPE lvc_col VALUE '6',
      END OF level_color.
    "! Usage data of less than a year can miss jobs that run once a year
    CONSTANTS days_of_a_year TYPE i VALUE 365.
    "! Kind of a usage data set collected in this system (SUSG_ADMIN-KIND)
    CONSTANTS local_data TYPE susg_admin-kind VALUE 'L'.

    "! The rows the ALV shows - they live as long as the list
    DATA rows TYPE output_rows.
    "! The rows of the findings popup - they live as long as the popup
    DATA finding_list TYPE finding_rows.
    "! The object whose findings the popup shows
    DATA popup_object TYPE zif_ccr_assessor=>assessment.
    "! The rows of the entry point popup - they live as long as the popup
    DATA entry_point_list TYPE zif_ccr_assessor=>entry_point_list.
    DATA reader TYPE REF TO zif_ccr_atc_reader.
    "! The assessment the list shows: it finds the procedure of a finding and whether it ran
    DATA flow TYPE REF TO zif_ccr_assessment.
    DATA level_rules TYPE REF TO zif_ccr_level_rules.

    METHODS name_columns
      IMPORTING columns TYPE REF TO cl_salv_columns_table
                texts   TYPE column_texts.

    "! Fits every column to its content, except Usage and Related by: the ALV fits a column
    "! to the rows of the first page, so a longer value further down showed cut after a filter.
    METHODS size_columns
      IMPORTING columns TYPE REF TO cl_salv_columns_table.

    "! 1 for an object in use, 2 for usage unknown, 3 for not used
    METHODS work_group_of
      IMPORTING usage_state   TYPE zif_ccr_assessor=>usage_state_code
      RETURNING VALUE(result) TYPE i.

    "! The cell color of the column LEVEL for a level
    METHODS colors_of
      IMPORTING level         TYPE zif_ccr_level_rules=>clean_core_level
      RETURNING VALUE(result) TYPE lvc_t_scol.

    "! Functions, look, layouts and column names of the list; the columns of the comparison only
    "! when two runs are compared
    METHODS prepare_list
      IMPORTING alv      TYPE REF TO cl_salv_table
                compared TYPE abap_bool.

    "! The level before, new and fixed findings, and the change of each row.
    METHODS add_changes
      IMPORTING changes TYPE zif_ccr_comparison=>object_changes.

    "! The title of the previous run, then "3 objects better, 1 worse; 12 findings new, 40 fixed";
    "! empty without a comparison
    METHODS comparison_text
      IMPORTING comparison    TYPE comparison
      RETURNING VALUE(result) TYPE string.

    "! Zebra pattern and the level colors, the same in list and popup
    METHODS set_look
      IMPORTING alv TYPE REF TO cl_salv_table.

    "! A double click on the usage of an object - Usage, Executions, Last used - shows how the
    "! object is reached; on what to do with it - Proposal, Next step - copies its brief to the
    "! clipboard; anywhere else in the row, it shows its findings.
    METHODS on_double_click
      FOR EVENT double_click OF cl_salv_events_table
      IMPORTING row column.

    "! The entry points of an object in a popup: what started its code, how often and when
    "! last. A message when the usage data has none for it.
    METHODS show_entry_points
      IMPORTING assessment TYPE zif_ccr_assessor=>assessment.

    "! The brief of an object on the clipboard, for a ticket or an AI chat: what it is, its
    "! level and usage, the next step, how it is reached and where its findings are.
    METHODS copy_brief
      IMPORTING assessment TYPE zif_ccr_assessor=>assessment.

    METHODS on_object_click
      FOR EVENT link_click OF cl_salv_events_table
      IMPORTING row.

    METHODS on_finding_double_click
      FOR EVENT double_click OF cl_salv_events_table
      IMPORTING row.

    "! Opens an object in the ABAP Workbench in a new window, at a line if one is given
    METHODS open
      IMPORTING object_type TYPE string
                object_name TYPE string
                line        TYPE i OPTIONAL.

    "! The clean core findings of one object, with their level, worst first
    METHODS clean_core_findings
      IMPORTING assessment    TYPE zif_ccr_assessor=>assessment
      RETURNING VALUE(result) TYPE finding_rows.

    "! Procedure of each finding and whether it ran - for an object whose usage is measured: an
    "! object that ran or did not run at all. A finding of an object that ran, in a procedure
    "! that never ran, gets the hint to delete the procedure.
    METHODS add_procedures
      IMPORTING assessment TYPE zif_ccr_assessor=>assessment
      CHANGING  findings   TYPE finding_rows.

    METHODS show_findings
      IMPORTING assessment TYPE zif_ccr_assessor=>assessment.

    "! Look and column names of the findings popup
    METHODS prepare_popup
      IMPORTING popup TYPE REF TO cl_salv_table
      RAISING   cx_salv_not_found.

    METHODS list_header
      IMPORTING run           TYPE zif_ccr_atc_reader=>run
                data_sets     TYPE zif_ccr_usage_reader=>data_set_list
                summary       TYPE zif_ccr_assessor=>summary
                changelogs    TYPE zif_ccr_atc_reader=>changelog_list
                weights       TYPE zif_ccr_level_rules=>debt_weights
                trend         TYPE zif_ccr_export=>trend_points
                comparison    TYPE string
      RETURNING VALUE(result) TYPE REF TO cl_salv_form_layout_grid.

    "! Writes the trend below a row: the number of runs, the date of the first, and clean core
    "! share and debt score from the first run to the assessed one.
    "!
    "! @parameter result | The number of lines written: none without a trend
    METHODS trend_line
      IMPORTING trend         TYPE zif_ccr_export=>trend_points
                grid          TYPE REF TO cl_salv_form_layout_grid
                after_row     TYPE i
      RETURNING VALUE(result) TYPE i.

    "! Writes the notes on the usage data below a row: both weaken a proposal to retire.
    "!
    "! @parameter result | The number of lines written
    "! One line per usage data set, from row 2 on; returns the number of lines.
    METHODS usage_lines
      IMPORTING data_sets     TYPE zif_ccr_usage_reader=>data_set_list
                grid          TYPE REF TO cl_salv_form_layout_grid
      RETURNING VALUE(result) TYPE i.

    METHODS note_lines
      IMPORTING data_sets     TYPE zif_ccr_usage_reader=>data_set_list
                grid          TYPE REF TO cl_salv_form_layout_grid
                after_row     TYPE i
      RETURNING VALUE(result) TYPE i.

    "! "2023 SP 0000 - 2025 SP 0001" for the newest changelog, or a note that none is loaded
    METHODS changelog_text
      IMPORTING changelogs    TYPE zif_ccr_atc_reader=>changelog_list
      RETURNING VALUE(result) TYPE string.

    "! Writes the summary below the other lines of the header: one line per level, a total
    "! line with the two shares, and the weights behind the debt score. A grid nested in the
    "! header shows only one cell per row, so each line is one text.
    METHODS summary_lines
      IMPORTING summary   TYPE zif_ccr_assessor=>summary
                weights   TYPE zif_ccr_level_rules=>debt_weights
                grid      TYPE REF TO cl_salv_form_layout_grid
                first_row TYPE i.

    "! One line of the summary: "8 objects: 6 used, 1 usage unknown, 1 not used"
    METHODS summary_text
      IMPORTING line          TYPE zif_ccr_assessor=>summary_line
      RETURNING VALUE(result) TYPE string.

ENDCLASS.

*&----------------------------------------------------------------------*
*&CLASS lcl_impact_alv DEFINITION
*&----------------------------------------------------------------------*
"! Shows the impact view: one row per SAP object that custom code uses, those used by most
"! objects in use first. A double click shows the custom objects that use it.
CLASS lcl_impact_alv DEFINITION FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    METHODS display
      IMPORTING impacts     TYPE zif_ccr_impact=>impacts
                uses        TYPE zif_ccr_impact=>sap_object_uses
                assessments TYPE zif_ccr_assessor=>assessments
                run         TYPE zif_ccr_atc_reader=>run.

  PRIVATE SECTION.
    TYPES:
      "! A custom object that uses the SAP object of the popup
      BEGIN OF user_row,
        object_type TYPE zif_ccr_level_rules=>object_type,
        object_name TYPE zif_ccr_level_rules=>object_name,
        level       TYPE zif_ccr_level_rules=>clean_core_level,
        findings    TYPE i,
        usage_state TYPE zif_ccr_assessor=>usage_state_code,
        next_step   TYPE zif_ccr_assessor=>next_step_code,
      END OF user_row.
    TYPES user_rows TYPE STANDARD TABLE OF user_row WITH EMPTY KEY.

    "! The rows of the list and of the popup - they live as long as the list
    DATA impact_rows TYPE zif_ccr_impact=>impacts.
    DATA user_list TYPE user_rows.
    DATA all_uses TYPE zif_ccr_impact=>sap_object_uses.
    DATA all_assessments TYPE zif_ccr_assessor=>assessments.

    METHODS on_double_click
      FOR EVENT double_click OF cl_salv_events_table
      IMPORTING row.

    "! The custom objects that use an SAP object, with their level and usage
    METHODS users_of
      IMPORTING impact        TYPE zif_ccr_impact=>impact
      RETURNING VALUE(result) TYPE user_rows.

    METHODS name_columns
      IMPORTING columns TYPE REF TO cl_salv_columns_table
      RAISING   cx_salv_not_found.

ENDCLASS.

*&----------------------------------------------------------------------*
*&CLASS lcl_download DEFINITION
*&----------------------------------------------------------------------*
"! Saves a text as a file on the PC, UTF-8, after the user chose where, or puts it on the
"! clipboard of the PC.
CLASS lcl_download DEFINITION FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    "! @parameter content   | The text of the file
    "! @parameter file_name | Proposed name, with the extension
    CLASS-METHODS save
      IMPORTING content   TYPE string
                file_name TYPE string.

    "! Puts a text on the clipboard, one line per line feed.
    "!
    "! @parameter text   | The text
    "! @parameter result | Whether the SAP GUI took it
    CLASS-METHODS copy
      IMPORTING text          TYPE string
      RETURNING VALUE(result) TYPE abap_bool.

  PRIVATE SECTION.
    "! A line of the clipboard: the frontend takes a table of character lines
    TYPES clipboard_line TYPE c LENGTH 1024.
    TYPES clipboard_lines TYPE STANDARD TABLE OF clipboard_line WITH EMPTY KEY.

    "! SAP code page of UTF-8
    CONSTANTS utf_8 TYPE abap_encoding VALUE '4110'.

ENDCLASS.

*&----------------------------------------------------------------------*
*&CLASS lcl_package_alv DEFINITION
*&----------------------------------------------------------------------*
"! The assessment per package: objects, clean core share, debt and usage, the highest debt first.
CLASS lcl_package_alv DEFINITION FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    "! @parameter depth | Depth of the package tree the packages are rolled up to; 0 for none
    METHODS display
      IMPORTING packages TYPE zif_ccr_assessor=>package_summaries
                run      TYPE zif_ccr_atc_reader=>run
                depth    TYPE i.

  PRIVATE SECTION.
    TYPES package_rows TYPE STANDARD TABLE OF zif_ccr_assessor=>package_summary WITH EMPTY KEY.

    DATA rows TYPE package_rows.

    METHODS name_columns
      IMPORTING columns TYPE REF TO cl_salv_columns_table
      RAISING   cx_salv_not_found.

ENDCLASS.

*&----------------------------------------------------------------------*
*&CLASS lcl_function_alv DEFINITION
*&----------------------------------------------------------------------*
"! The function modules of the assessed function groups, each with its own level and usage, the
"! highest debt first.
CLASS lcl_function_alv DEFINITION FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    METHODS display
      IMPORTING function_modules TYPE zif_ccr_assessment=>function_module_rows
                run              TYPE zif_ccr_atc_reader=>run.

  PRIVATE SECTION.
    DATA rows TYPE zif_ccr_assessment=>function_module_rows.

    METHODS name_columns
      IMPORTING columns TYPE REF TO cl_salv_columns_table
      RAISING   cx_salv_not_found.

ENDCLASS.

*&----------------------------------------------------------------------*
*&CLASS lcl_application DEFINITION
*&----------------------------------------------------------------------*
"! Composition root: checks the selection, lets ZCL_CCR_ASSESSMENT assess the run with the two
"! readers, and shows the result in the output chosen on the screen.
CLASS lcl_application DEFINITION FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    TYPES usage_range TYPE RANGE OF sysuuid_c32.
    TYPES: BEGIN OF screen_selection,
             check_variant TYPE zif_ccr_atc_reader=>check_variant,
             run_id        TYPE sysuuid_c32,
             "! A previous run of the same objects, to compare with; optional
             previous_id   TYPE sysuuid_c32,
             packages      TYPE zif_ccr_atc_reader=>package_range,
             object_types  TYPE zif_ccr_atc_reader=>object_type_range,
             usage_id      TYPE sysuuid_c32,
             "! Further usage data sets as single values; optional
             further_usage TYPE usage_range,
             debt_weights  TYPE zif_ccr_level_rules=>debt_weights,
             package_depth TYPE i,
             output        TYPE c LENGTH 1,
           END OF screen_selection.

    CONSTANTS:
      "! What the report shows: the worklist, the impact by SAP object, or a file to download
      BEGIN OF output,
        worklist TYPE c LENGTH 1 VALUE 'L',
        impact   TYPE c LENGTH 1 VALUE 'I',
        packages TYPE c LENGTH 1 VALUE 'P',
        modules  TYPE c LENGTH 1 VALUE 'F',
        json     TYPE c LENGTH 1 VALUE 'J',
        html     TYPE c LENGTH 1 VALUE 'H',
      END OF output.

    METHODS constructor
      IMPORTING selection TYPE screen_selection.

    METHODS run.

  PRIVATE SECTION.
    DATA selection TYPE screen_selection.
    DATA atc_reader TYPE REF TO zif_ccr_atc_reader.
    DATA usage_reader TYPE REF TO zif_ccr_usage_reader.
    "! The assessment of the chosen run
    DATA flow TYPE REF TO zif_ccr_assessment.

    "! The user may see ATC results and source (ZIF_CCR_ATC_READER~DISPLAY_ALLOWED). Gives a
    "! message otherwise.
    METHODS user_may_display
      RETURNING VALUE(result) TYPE abap_bool.

    "! Run and usage data set are entered and the debt weights make a score: none below zero,
    "! one above. Gives a message otherwise. The packages may come from the run series.
    METHODS selection_is_complete
      RETURNING VALUE(result) TYPE abap_bool.

    "! The packages of the run: those on the screen, or those of its run series when the screen
    "! has none or only *. Warns when the packages on the screen differ from those of the series.
    "! False after a message when there are none.
    METHODS packages_known
      IMPORTING atc_run       TYPE zif_ccr_atc_reader=>run
      RETURNING VALUE(result) TYPE abap_bool.

    "! The run series of the run as stored now, if it is a package query of the check variant;
    "! initial otherwise.
    METHODS series_of_run
      IMPORTING atc_run       TYPE zif_ccr_atc_reader=>run
      RETURNING VALUE(result) TYPE zif_ccr_atc_runner=>stored_series.

    "! The range is only *: every package of the system, which a run series never meant.
    METHODS only_all_packages
      IMPORTING packages      TYPE zif_ccr_atc_reader=>package_range
      RETURNING VALUE(result) TYPE abap_bool.

    "! The packages on the screen reach other packages than the series, subpackages included.
    METHODS differs_from_series
      IMPORTING series        TYPE zif_ccr_atc_runner=>stored_series
      RETURNING VALUE(result) TYPE abap_bool.

    "! The packages of a range with all their subpackages, as names.
    METHODS names_of
      IMPORTING packages      TYPE zif_ccr_atc_reader=>package_range
      RETURNING VALUE(result) TYPE zif_ccr_series_rules=>package_names.

    "! The chosen run, if it is a complete run of the check variant; initial otherwise.
    METHODS chosen_run
      RETURNING VALUE(result) TYPE zif_ccr_atc_reader=>run.

    "! The chosen usage data set; initial if it does not exist.
    METHODS chosen_data_sets
      RETURNING VALUE(result) TYPE zif_ccr_usage_reader=>data_set_list.

    "! The chosen run, if it is a complete run of the check variant and checked this system;
    "! initial after a message otherwise.
    METHODS checked_run
      RETURNING VALUE(result) TYPE zif_ccr_atc_reader=>run.

    "! The assessment of the run with the selection of the screen; empty after a message when
    "! the findings of the run cannot be read or the packages hold no object of the types.
    METHODS assessed
      IMPORTING atc_run       TYPE zif_ccr_atc_reader=>run
                data_sets     TYPE zif_ccr_usage_reader=>data_set_list
      RETURNING VALUE(result) TYPE zif_ccr_assessor=>assessments.

    "! The run checked this system: its system context names this system, and no object provider
    "! delivered its objects from elsewhere. A run without a system context counts as one of this
    "! system. The object list comes from TADIR of this system, so a run of another system would
    "! be compared with the wrong objects.
    METHODS checks_this_system
      IMPORTING atc_run       TYPE zif_ccr_atc_reader=>run
      RETURNING VALUE(result) TYPE abap_bool.

    "! The previous run on the screen, if it is a complete run of the check variant that checked
    "! this system; initial with a message otherwise.
    METHODS chosen_previous_run
      RETURNING VALUE(result) TYPE zif_ccr_atc_reader=>run.

    "! The changes since the previous run on the screen, or without one since the run before
    "! this one in its run series; initial when there is none, when the run on the screen is
    "! not a complete run of the check variant that checked this system, when the previous
    "! run has no clean core finding for the objects (it checked other packages), or after a
    "! message when its findings cannot be read.
    METHODS comparison_of
      IMPORTING atc_run       TYPE zif_ccr_atc_reader=>run
      RETURNING VALUE(result) TYPE lcl_alv=>comparison.

    "! Clean core share and debt over the runs of the run series of the run; empty for a run
    "! without a run series or without an earlier run in it. Reads every earlier run.
    METHODS trend_of
      IMPORTING atc_run       TYPE zif_ccr_atc_reader=>run
      RETURNING VALUE(result) TYPE zif_ccr_export=>trend_points.

    "! Shows the result in the output chosen on the screen.
    METHODS show
      IMPORTING assessments TYPE zif_ccr_assessor=>assessments
                atc_run     TYPE zif_ccr_atc_reader=>run
                data_sets   TYPE zif_ccr_usage_reader=>data_set_list.

    "! The impact view: the clean core findings of the objects, grouped by the SAP object they use.
    METHODS show_impact
      IMPORTING assessments TYPE zif_ccr_assessor=>assessments
                atc_run     TYPE zif_ccr_atc_reader=>run.

ENDCLASS.

" what the block Run ATC puts on the screen after one of its pushbuttons
DATA atc_output TYPE lcl_atc_start=>screen_output.

*&---------------------------------------------------------------------*
*& SELECTION SCREEN DESIGN
*&---------------------------------------------------------------------*
" no field is OBLIGATORY: a pushbutton would then only work once every field is filled in,
" and the block Run ATC is needed before there is a run to enter
SELECTION-SCREEN BEGIN OF BLOCK b01 WITH FRAME TITLE TEXT-b01.
PARAMETERS p_chkv TYPE satc_ac_resulth-chk_profile_name DEFAULT 'ABAP_CLEAN_CORE_DEVELOPMENT'.
PARAMETERS p_run TYPE sysuuid_c32.
PARAMETERS p_prev TYPE sysuuid_c32.
SELECT-OPTIONS s_pack FOR package_name.
SELECT-OPTIONS s_type FOR object_type.
SELECTION-SCREEN END OF BLOCK b01.

" starts the run series of check variant and packages above; the new run fills ATC run
SELECTION-SCREEN BEGIN OF BLOCK b03 WITH FRAME TITLE TEXT-b03.
" 16 characters, as the series table has them (the results have room for 30)
PARAMETERS p_serie TYPE satc_ci_cfg_srie-name.
PARAMETERS p_back RADIOBUTTON GROUP run DEFAULT 'X' ##NEEDED.
PARAMETERS p_fore RADIOBUTTON GROUP run.
" ZIF_CCR_SERIES_RULES=>WAIT_MINUTES: 30 by default, at most 55
PARAMETERS p_wait TYPE i DEFAULT 30.
SELECTION-SCREEN PUSHBUTTON /1(30) sc_start USER-COMMAND atc_start.
SELECTION-SCREEN PUSHBUTTON 33(30) sc_state USER-COMMAND atc_state.
SELECTION-SCREEN PUSHBUTTON /1(30) sc_steps USER-COMMAND atc_steps.
SELECTION-SCREEN PUSHBUTTON 33(30) sc_atc USER-COMMAND atc_open.
SELECTION-SCREEN END OF BLOCK b03.

SELECTION-SCREEN BEGIN OF BLOCK b02 WITH FRAME TITLE TEXT-b02.
PARAMETERS p_usage TYPE sysuuid_c32.
" further data sets, e.g. of other production systems: single values only
SELECT-OPTIONS s_more FOR usage_key NO INTERVALS.
SELECTION-SCREEN END OF BLOCK b02.

" the weight of one finding per level in the debt score; the defaults are this tool's weights
SELECTION-SCREEN BEGIN OF BLOCK b05 WITH FRAME TITLE TEXT-b05.
PARAMETERS p_wb TYPE i DEFAULT 1.
PARAMETERS p_wc TYPE i DEFAULT 3.
PARAMETERS p_wd TYPE i DEFAULT 10.
SELECTION-SCREEN END OF BLOCK b05.

SELECTION-SCREEN BEGIN OF BLOCK b04 WITH FRAME TITLE TEXT-b04.
PARAMETERS p_list RADIOBUTTON GROUP out DEFAULT 'X' ##NEEDED.
PARAMETERS p_impact RADIOBUTTON GROUP out.
PARAMETERS p_pkg RADIOBUTTON GROUP out.
PARAMETERS p_fm RADIOBUTTON GROUP out.
PARAMETERS p_json RADIOBUTTON GROUP out.
PARAMETERS p_html RADIOBUTTON GROUP out.
" By package, JSON and HTML: packages deeper in the package tree count in the one above them
PARAMETERS p_depth TYPE i DEFAULT 0.
SELECTION-SCREEN END OF BLOCK b04.

*&---------------------------------------------------------------------*
*& INITIALIZATION OF SELECTION SCREEN ELEMENTS
*&---------------------------------------------------------------------*
INITIALIZATION.
  sc_steps = TEXT-p01.
  sc_atc   = TEXT-p02.
  sc_start = TEXT-p03.
  sc_state = TEXT-p04.
  " object types that carry code; other types have no clean core finding and would all be level A
  s_type[] = VALUE #( sign   = 'I'
                      option = 'EQ'
                      ( low = 'CLAS' )
                      ( low = 'INTF' )
                      ( low = 'PROG' )
                      ( low = 'FUGR' )
                      ( low = 'DDLS' )
                      ( low = 'BDEF' )
                      ( low = 'ENHO' ) ).

*&---------------------------------------------------------------------*
*& AT SELECTION SCREEN
*&---------------------------------------------------------------------*
AT SELECTION-SCREEN.
  lcl_atc_guide=>on_command( sy-ucomm ).
  atc_output = lcl_atc_start=>on_command( command = sy-ucomm
                                          input   = VALUE #( check_variant = p_chkv
                                                             packages      = s_pack[]
                                                             series        = p_serie
                                                             foreground    = p_fore
                                                             wait_minutes  = p_wait
                                                             usage_id      = p_usage ) ).
  IF atc_output-series IS NOT INITIAL.
    p_serie = atc_output-series.
  ENDIF.
  IF atc_output-run_id IS NOT INITIAL.
    " the new run is compared with the run before it in its series
    p_run = atc_output-run_id.
    CLEAR p_prev.
  ENDIF.
  IF atc_output-execute = abap_true.
    sscrfields-ucomm = 'ONLI'.
  ENDIF.

*&---------------------------------------------------------------------*
*& AT SELECTION SCREEN ON VALUE REQUESTS (F4)
*&---------------------------------------------------------------------*
AT SELECTION-SCREEN ON VALUE-REQUEST FOR p_run.
  lcl_value_help=>choose_run( ).

AT SELECTION-SCREEN ON VALUE-REQUEST FOR p_prev.
  lcl_value_help=>choose_previous_run( ).

AT SELECTION-SCREEN ON VALUE-REQUEST FOR p_usage.
  lcl_value_help=>choose_data_set( ).

AT SELECTION-SCREEN ON VALUE-REQUEST FOR s_more-low.
  lcl_value_help=>choose_further_data_set( ).

AT SELECTION-SCREEN ON VALUE-REQUEST FOR p_serie.
  lcl_value_help=>choose_series( ).

*&---------------------------------------------------------------------*
*& EXECUTABLE CODE
*&---------------------------------------------------------------------*
START-OF-SELECTION.
  NEW lcl_application( VALUE #( check_variant = p_chkv
                                run_id        = p_run
                                previous_id   = p_prev
                                packages      = s_pack[]
                                object_types  = s_type[]
                                usage_id      = p_usage
                                further_usage = s_more[]
                                debt_weights  = VALUE #( b = p_wb
                                                         c = p_wc
                                                         d = p_wd )
                                package_depth = p_depth
                                output        = COND #( WHEN p_impact = abap_true
                                                        THEN lcl_application=>output-impact
                                                        WHEN p_pkg = abap_true
                                                        THEN lcl_application=>output-packages
                                                        WHEN p_fm = abap_true
                                                        THEN lcl_application=>output-modules
                                                        WHEN p_json = abap_true
                                                        THEN lcl_application=>output-json
                                                        WHEN p_html = abap_true
                                                        THEN lcl_application=>output-html
                                                        ELSE lcl_application=>output-worklist ) ) )->run( ).
*&---------------------------------------------------------------------*
*& END OF EXECUTABLE CODE
*&---------------------------------------------------------------------*

*&---------------------------------------------------------------------*
*& START OF CLASS IMPLEMENTATION
*&---------------------------------------------------------------------*

*&----------------------------------------------------------------------*
*&CLASS lcl_value_help IMPLEMENTATION
*&----------------------------------------------------------------------*
CLASS lcl_value_help IMPLEMENTATION.

  METHOD choose_run.
    offer_runs( screen_field-run ).
  ENDMETHOD.


  METHOD choose_previous_run.
    offer_runs( screen_field-previous_run ).
  ENDMETHOD.


  METHOD offer_runs.
    DATA(atc_reader) = CAST zif_ccr_atc_reader( NEW zcl_ccr_atc_reader( ) ).
    DATA(values) = VALUE run_values( FOR run IN atc_reader->runs( check_variant_on_screen( ) )
                                     ( result_id      = |{ run-result_id }|
                                       title          = run-title
                                       run_series     = run-run_series
                                       scheduled_on   = run-scheduled_on
                                       checked_system = run-checked_system ) ).
    offer( EXPORTING value_column = value_column-run
                     screen_field = screen_field
           CHANGING  values       = values ).
  ENDMETHOD.


  METHOD choose_data_set.
    offer_data_sets( screen_field-data_set ).
  ENDMETHOD.


  METHOD choose_further_data_set.
    offer_data_sets( screen_field-further_set ).
  ENDMETHOD.


  METHOD offer_data_sets.
    DATA(usage_reader) = CAST zif_ccr_usage_reader( NEW zcl_ccr_usage_reader( ) ).
    DATA(values) = VALUE data_set_values( FOR data_set IN usage_reader->data_sets( )
                                          ( usage_id    = |{ data_set-usage_id }|
                                            system_id   = data_set-system_id
                                            kind        = data_set-kind
                                            date_from   = data_set-date_from
                                            date_to     = data_set-date_to
                                            description = data_set-description ) ).
    offer( EXPORTING value_column = value_column-data_set
                     screen_field = screen_field
           CHANGING  values       = values ).
  ENDMETHOD.


  METHOD choose_series.
    DATA values TYPE series_values.

    DATA(atc_reader) = CAST zif_ccr_atc_reader( NEW zcl_ccr_atc_reader( ) ).
    " the runs come newest first: the first run of a series is its newest
    DATA(runs) = atc_reader->runs( check_variant_on_screen( ) ).
    LOOP AT runs INTO DATA(run) WHERE run_series IS NOT INITIAL.
      IF NOT line_exists( values[ run_series = run-run_series ] ).
        INSERT VALUE #( run_series   = run-run_series
                        title        = run-title
                        scheduled_on = run-scheduled_on ) INTO TABLE values.
      ENDIF.
    ENDLOOP.
    offer( EXPORTING value_column = value_column-series
                     screen_field = screen_field-series
           CHANGING  values       = values ).
  ENDMETHOD.


  METHOD check_variant_on_screen.
    DATA(fields) = VALUE screen_values( ( fieldname = screen_field-check_variant ) ).

    CALL FUNCTION 'DYNP_VALUES_READ'
      EXPORTING
        dyname     = sy-repid
        dynumb     = sy-dynnr
      TABLES
        dynpfields = fields
      EXCEPTIONS
        OTHERS     = 1.
    IF sy-subrc = 0 AND fields IS NOT INITIAL.
      result = to_upper( fields[ 1 ]-fieldvalue ).
    ENDIF.
  ENDMETHOD.


  METHOD offer.
    CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST'
      EXPORTING
        retfield        = value_column
        dynpprog        = sy-repid
        dynpnr          = sy-dynnr
        dynprofield     = screen_field
        value_org       = single_value
      TABLES
        value_tab       = values
      EXCEPTIONS
        parameter_error = 1
        no_values_found = 2
        OTHERS          = 3.
    CASE sy-subrc.
      WHEN 0.
        RETURN.
      WHEN 2.
        MESSAGE TEXT-e04 TYPE 'S' DISPLAY LIKE 'E'.
      WHEN OTHERS.
        MESSAGE |{ TEXT-e05 } { sy-subrc }| TYPE 'S' DISPLAY LIKE 'E'.
    ENDCASE.
  ENDMETHOD.

ENDCLASS.

*&----------------------------------------------------------------------*
*&CLASS lcl_atc_guide IMPLEMENTATION
*&----------------------------------------------------------------------*
CLASS lcl_atc_guide IMPLEMENTATION.

  METHOD on_command.
    CASE command.
      WHEN lcl_atc_guide=>command-show_steps.
        show_steps( ).
      WHEN lcl_atc_guide=>command-open_atc.
        open_atc( ).
      WHEN OTHERS.
        RETURN.
    ENDCASE.
  ENDMETHOD.


  METHOD show_steps.
    DATA(steps) = VALUE steps( ( step = 1 text = TEXT-s01 )
                               ( step = 2 text = TEXT-s02 )
                               ( step = 3 text = TEXT-s03 )
                               ( step = 4 text = TEXT-s04 )
                               ( step = 5 text = TEXT-s05 )
                               ( step = 6 text = TEXT-s06 )
                               ( step = 7 text = TEXT-s07 )
                               ( step = 8 text = TEXT-s08 ) ).
    TRY.
        cl_salv_table=>factory( IMPORTING r_salv_table = DATA(alv)
                                CHANGING  t_table      = steps ).
        alv->get_display_settings( )->set_list_header( CONV #( TEXT-t01 ) ).
        alv->get_columns( )->set_optimize( ).
        alv->get_columns( )->get_column( 'STEP' )->set_medium_text( CONV #( TEXT-c11 ) ).
        alv->get_columns( )->get_column( 'TEXT' )->set_medium_text( CONV #( TEXT-c12 ) ).
        alv->set_screen_popup( start_column = 5
                               end_column   = 150
                               start_line   = 3
                               end_line     = 14 ).
        alv->display( ).
      CATCH cx_salv_msg cx_salv_not_found INTO DATA(failure).
        MESSAGE failure TYPE 'S' DISPLAY LIKE 'E'.
    ENDTRY.
  ENDMETHOD.


  METHOD open_atc.
    TRY.
        CALL TRANSACTION atc_transaction WITH AUTHORITY-CHECK.
      CATCH cx_sy_authorization_error.
        MESSAGE TEXT-e07 TYPE 'S' DISPLAY LIKE 'E'.
    ENDTRY.
  ENDMETHOD.

ENDCLASS.

*&----------------------------------------------------------------------*
*&CLASS lcl_atc_start IMPLEMENTATION
*&----------------------------------------------------------------------*
CLASS lcl_atc_start IMPLEMENTATION.

  METHOD on_command.
    CASE command.
      WHEN lcl_atc_start=>command-start.
        result = start( input ).
      WHEN lcl_atc_start=>command-refresh.
        result = refresh( input ).
      WHEN OTHERS.
        RETURN.
    ENDCASE.
  ENDMETHOD.


  METHOD runner.
    IF created_runner IS NOT BOUND.
      TRY.
          CREATE OBJECT created_runner TYPE (runner_class).
        CATCH cx_sy_create_object_error ##NO_HANDLER.
          " stays initial: the caller says what this means for it
      ENDTRY.
    ENDIF.
    result = created_runner.
  ENDMETHOD.


  METHOD start.
    IF can_start( input ) = abap_false.
      RETURN.
    ENDIF.
    " the name goes to the screen even when the start stops later: a proposal to keep or change
    result-series = series_name( input ).
    IF result-series IS INITIAL.
      RETURN.
    ENDIF.
    DATA(setup) = wanted_setup( input ).
    IF setup-packages IS NOT INITIAL.
      result = VALUE #( BASE launched( input = input
                                       name  = result-series
                                       setup = setup )
                        series = result-series ).
    ENDIF.
  ENDMETHOD.


  METHOD launched.
    IF start_confirmed( name  = name
                        setup = setup ) = abap_false.
      RETURN.
    ENDIF.
    IF started( name  = name
                setup = setup ) = abap_false.
      RETURN.
    ENDIF.
    IF input-foreground = abap_true.
      result = waited( input ).
    ELSE.
      MESSAGE |{ TEXT-a01 } { last_start-series } ({ last_start-job_name }). { TEXT-a02 }| TYPE 'S'.
    ENDIF.
  ENDMETHOD.


  METHOD can_start.
    IF runner( ) IS NOT BOUND.
      MESSAGE TEXT-e25 TYPE 'S' DISPLAY LIKE 'E'.
    ELSEIF input-check_variant IS INITIAL OR input-packages IS INITIAL.
      MESSAGE TEXT-e21 TYPE 'S' DISPLAY LIKE 'E'.
    ELSEIF runner( )->may_schedule( ) IS INITIAL.
      MESSAGE TEXT-e24 TYPE 'S' DISPLAY LIKE 'E'.
    ELSE.
      result = abap_true.
    ENDIF.
  ENDMETHOD.


  METHOD series_name.
    DATA(rules) = CAST zif_ccr_series_rules( NEW zcl_ccr_series_rules( ) ).
    result = input-series.
    IF result IS INITIAL.
      result = rules->proposed_name( input-packages[ 1 ]-low ).
    ENDIF.
    IF rules->name_problem_of( result ) IS NOT INITIAL.
      MESSAGE |{ TEXT-e22 } { result }| TYPE 'S' DISPLAY LIKE 'E'.
      CLEAR result.
    ENDIF.
  ENDMETHOD.


  METHOD wanted_setup.
    DATA(atc_reader) = CAST zif_ccr_atc_reader( NEW zcl_ccr_atc_reader( ) ).
    result = VALUE #( check_variant = input-check_variant
                      packages      = VALUE #( FOR package IN atc_reader->packages( input-packages )
                                               ( package ) ) ).
    IF result-packages IS INITIAL.
      MESSAGE TEXT-e23 TYPE 'S' DISPLAY LIKE 'E'.
    ENDIF.
  ENDMETHOD.


  METHOD start_confirmed.
    TRY.
        DATA(stored) = runner( )->series_of( name ).
      CATCH zcx_ccr_run_failure INTO DATA(failure).
        MESSAGE |{ TEXT-e26 } { failure->reason }| TYPE 'S' DISPLAY LIKE 'E'.
        RETURN.
    ENDTRY.
    DATA(rules) = CAST zif_ccr_series_rules( NEW zcl_ccr_series_rules( ) ).
    DATA(change) = rules->change_of( found  = stored-found
                                     stored = stored-setup
                                     wanted = setup ).
    result = abap_true.
    IF change = zif_ccr_series_rules=>change-changed.
      result = confirmed( |{ TEXT-q02 } { name } { TEXT-q03 }| ).
    ENDIF.
    IF result = abap_true AND lines( setup-packages ) > many_packages.
      result = confirmed( |{ TEXT-q04 } { lines( setup-packages ) } { TEXT-q05 }| ).
    ENDIF.
  ENDMETHOD.


  METHOD confirmed.
    DATA answer TYPE c LENGTH 1.

    CALL FUNCTION 'POPUP_TO_CONFIRM'
      EXPORTING
        titlebar              = TEXT-q01
        text_question         = question
        text_button_1         = TEXT-k04
        text_button_2         = TEXT-k05
        default_button        = no_button
        display_cancel_button = abap_false
      IMPORTING
        answer                = answer
      EXCEPTIONS
        OTHERS                = 1.
    result = xsdbool( sy-subrc = 0 AND answer = yes_answer ).
  ENDMETHOD.


  METHOD started.
    DATA(permissions) = runner( )->may_schedule( ).
    TRY.
        last_start = runner( )->start( name    = name
                                       setup   = setup
                                       central = permissions-central ).
        result = abap_true.
      CATCH zcx_ccr_run_failure INTO DATA(failure).
        MESSAGE |{ TEXT-e26 } { failure->reason }| TYPE 'S' DISPLAY LIKE 'E'.
    ENDTRY.
  ENDMETHOD.


  METHOD waited.
    DATA(rules) = CAST zif_ccr_series_rules( NEW zcl_ccr_series_rules( ) ).
    DATA(limit) = rules->wait_limit( input-wait_minutes ) * 60.
    DATA(seconds) = 0.
    DATA(status) = runner( )->status_of( last_start ).
    WHILE ( status-state = zif_ccr_atc_runner=>run_state-waiting
            OR status-state = zif_ccr_atc_runner=>run_state-running )
          AND seconds < limit.
      cl_progress_indicator=>progress_indicate(
        i_text               = |{ TEXT-a03 } { last_start-series }: { status-state }, { seconds DIV 60 } min|
        i_output_immediately = abap_true ).
      WAIT UP TO poll_seconds SECONDS.
      seconds = seconds + poll_seconds.
      status = runner( )->status_of( last_start ).
    ENDWHILE.
    result = outcome_of( status ).
    result-execute = xsdbool( result-run_id IS NOT INITIAL AND input-usage_id IS NOT INITIAL ).
  ENDMETHOD.


  METHOD outcome_of.
    CASE status-state.
      WHEN zif_ccr_atc_runner=>run_state-complete.
        result-run_id = |{ status-result_id }|.
        MESSAGE TEXT-a04 TYPE 'S'.
      WHEN zif_ccr_atc_runner=>run_state-failed.
        MESSAGE |{ TEXT-e27 } { status-reason }| TYPE 'S' DISPLAY LIKE 'E'.
      WHEN OTHERS.
        MESSAGE |{ TEXT-a03 } { last_start-series }: { status-state }. { TEXT-a02 }| TYPE 'S'.
    ENDCASE.
  ENDMETHOD.


  METHOD refresh.
    IF last_start IS NOT INITIAL AND last_start-series = input-series AND runner( ) IS BOUND.
      result = outcome_of( runner( )->status_of( last_start ) ).
    ELSE.
      result = newest_run( input ).
    ENDIF.
  ENDMETHOD.


  METHOD newest_run.
    IF input-series IS INITIAL.
      MESSAGE TEXT-e28 TYPE 'S' DISPLAY LIKE 'E'.
      RETURN.
    ENDIF.
    DATA(atc_reader) = CAST zif_ccr_atc_reader( NEW zcl_ccr_atc_reader( ) ).
    " the runs come newest first
    DATA(runs) = atc_reader->runs( CONV #( input-check_variant ) ).
    LOOP AT runs INTO DATA(run) WHERE run_series = input-series.
      result-run_id = |{ run-result_id }|.
      MESSAGE TEXT-a04 TYPE 'S'.
      RETURN.
    ENDLOOP.
    MESSAGE |{ TEXT-e29 } { input-series }| TYPE 'S' DISPLAY LIKE 'E'.
  ENDMETHOD.

ENDCLASS.

*&----------------------------------------------------------------------*
*&CLASS lcl_alv IMPLEMENTATION
*&----------------------------------------------------------------------*
CLASS lcl_alv IMPLEMENTATION.

  METHOD display.
    rows = VALUE #( FOR assessment IN assessments
                    ( VALUE #( BASE CORRESPONDING output_row( assessment )
                               package    = VALUE #( objects[ object_type = assessment-object_type
                                                              object_name = assessment-object_name ]-package OPTIONAL )
                               author     = VALUE #( objects[ object_type = assessment-object_type
                                                              object_name = assessment-object_name ]-author OPTIONAL )
                               colors     = colors_of( assessment-level )
                               cluster    = COND #( WHEN assessment-retire_cluster > 0
                                                    THEN |{ assessment-retire_cluster }| )
                               work_group = work_group_of( assessment-usage_state ) ) ) ).
    add_changes( comparison-changes ).
    " the worklist: objects in use with the highest debt first, the ones to retire last, those
    " that can go alone before the clusters that go together
    SORT rows BY work_group retire_cluster debt_score DESCENDING level DESCENDING object_type object_name.
    reader = atc_reader.
    me->flow = flow.
    level_rules = NEW zcl_ccr_level_rules( ).
    TRY.
        cl_salv_table=>factory( IMPORTING r_salv_table = DATA(alv)
                                CHANGING  t_table      = rows ).
        prepare_list( alv      = alv
                      compared = xsdbool( comparison-run IS NOT INITIAL ) ).
        SET HANDLER on_double_click on_object_click FOR alv->get_event( ).
        alv->set_top_of_list( list_header( run        = run
                                           data_sets  = data_sets
                                           summary    = summary
                                           changelogs = changelogs
                                           weights    = weights
                                           trend      = trend
                                           comparison = comparison_text( comparison ) ) ).
        alv->display( ).
      CATCH cx_salv_msg INTO DATA(failure).
        MESSAGE failure TYPE 'S' DISPLAY LIKE 'E'.
    ENDTRY.
  ENDMETHOD.


  METHOD prepare_list.
    alv->get_functions( )->set_all( ).
    size_columns( alv->get_columns( ) ).
    set_look( alv ).
    " layouts (columns, sort, filter) can be saved per user and as default
    alv->get_layout( )->set_key( VALUE #( report = sy-repid ) ).
    alv->get_layout( )->set_save_restriction( if_salv_c_layout=>restrict_none ).
    alv->get_layout( )->set_default( abap_true ).
    " the assessment has own types without dictionary texts, so every column is named here
    name_columns( columns = alv->get_columns( )
                  texts   = VALUE #( ( name = 'OBJECT_TYPE' text = TEXT-c01 )
                                     ( name = 'OBJECT_NAME' text = TEXT-c02 )
                                     ( name = 'LEVEL'       text = TEXT-c03 )
                                     ( name = 'FINDINGS_B'  text = TEXT-c04 )
                                     ( name = 'FINDINGS_C'  text = TEXT-c05 )
                                     ( name = 'FINDINGS_D'  text = TEXT-c06 )
                                     ( name = 'USAGE_STATE' text = TEXT-c07 )
                                     ( name = 'EXECUTIONS'  text = TEXT-c08 )
                                     ( name = 'LAST_USED'   text = TEXT-c09 )
                                     ( name = 'PROPOSAL'    text = TEXT-c10 )
                                     ( name = 'PACKAGE'     text = TEXT-c23 )
                                     ( name = 'RELATED_BY'     text = TEXT-c24 )
                                     ( name = 'RELATED_OBJECT' text = TEXT-c25 short = TEXT-c56 )
                                     ( name = 'FINDINGS_UPGRADE' text = TEXT-c26 short = TEXT-c29 )
                                     ( name = 'DEBT_SCORE' text = TEXT-c28 )
                                     ( name = 'FINDINGS_SUCCESSOR' text = TEXT-c35 short = TEXT-c36 )
                                     ( name = 'POTENTIAL_SCORE'    text = TEXT-c37 short = TEXT-c38 )
                                     ( name = 'FINDINGS_NEVER_RAN' text = TEXT-c39 short = TEXT-c40 )
                                     ( name = 'NEXT_STEP'          text = TEXT-c41 )
                                     ( name = 'PREVIOUS_LEVEL'     text = TEXT-c45 short = TEXT-c46 )
                                     ( name = 'FINDINGS_NEW'       text = TEXT-c47 short = TEXT-c48 )
                                     ( name = 'FINDINGS_FIXED'     text = TEXT-c49 short = TEXT-c50 )
                                     ( name = 'CHANGE'             text = TEXT-c51 )
                                     ( name = 'CLUSTER'            text = TEXT-c60 )
                                     ( name = 'AUTHOR'             text = TEXT-c61 ) ) ).
    TRY.
        alv->get_columns( )->set_column_position( columnname = 'PACKAGE'
                                                  position   = 3 ).
        alv->get_columns( )->get_column( 'WORK_GROUP' )->set_technical( abap_true ).
        " shown as text in CLUSTER, so that an object that goes alone has no 0
        alv->get_columns( )->get_column( 'RETIRE_CLUSTER' )->set_technical( abap_true ).
        IF compared = abap_false.
          alv->get_columns( )->get_column( 'PREVIOUS_LEVEL' )->set_technical( abap_true ).
          alv->get_columns( )->get_column( 'FINDINGS_NEW' )->set_technical( abap_true ).
          alv->get_columns( )->get_column( 'FINDINGS_FIXED' )->set_technical( abap_true ).
          alv->get_columns( )->get_column( 'CHANGE' )->set_technical( abap_true ).
        ENDIF.
        CAST cl_salv_column_table( alv->get_columns( )->get_column( 'OBJECT_NAME' )
          )->set_cell_type( if_salv_c_cell_type=>hotspot ).
      CATCH cx_salv_not_found ##NO_HANDLER.
        " the list works without, the object only does not open on a click
    ENDTRY.
  ENDMETHOD.


  METHOD name_columns.
    LOOP AT texts INTO DATA(text).
      TRY.
          DATA(column) = columns->get_column( text-name ).
          column->set_short_text( COND #( WHEN text-short IS NOT INITIAL THEN text-short
                                          ELSE CONV #( text-text ) ) ).
          column->set_medium_text( text-text ).
          column->set_long_text( CONV #( text-text ) ).
        CATCH cx_salv_not_found.
          " a column that is not in the list needs no name
          CONTINUE.
      ENDTRY.
    ENDLOOP.
  ENDMETHOD.


  METHOD size_columns.
    DATA(all_columns) = columns->get( ).
    LOOP AT all_columns REFERENCE INTO DATA(column).
      CASE column->columnname.
        WHEN 'USAGE_STATE'.
          column->r_column->set_output_length( usage_width ).
        WHEN 'RELATED_BY'.
          column->r_column->set_output_length( relation_width ).
        WHEN OTHERS.
          column->r_column->set_optimized( ).
      ENDCASE.
    ENDLOOP.
  ENDMETHOD.


  METHOD work_group_of.
    result = SWITCH #( usage_state
                       WHEN zif_ccr_assessor=>usage_state-used OR zif_ccr_assessor=>usage_state-derived THEN 1
                       WHEN zif_ccr_assessor=>usage_state-not_used THEN 3
                       ELSE 2 ).
  ENDMETHOD.


  METHOD colors_of.
    DATA(color) = SWITCH lvc_col( level
                                  WHEN zif_ccr_level_rules=>level-a THEN level_color-a
                                  WHEN zif_ccr_level_rules=>level-b THEN level_color-b
                                  WHEN zif_ccr_level_rules=>level-c THEN level_color-c
                                  WHEN zif_ccr_level_rules=>level-d THEN level_color-d ).
    IF color IS INITIAL.
      RETURN.
    ENDIF.
    result = VALUE #( ( fname = 'LEVEL'
                        color = VALUE #( col = color ) ) ).
  ENDMETHOD.


  METHOD set_look.
    alv->get_display_settings( )->set_striped_pattern( abap_true ).
    TRY.
        alv->get_columns( )->set_color_column( 'COLORS' ).
      CATCH cx_salv_data_error.
        " without the color column the list is still complete, only without colors
        RETURN.
    ENDTRY.
  ENDMETHOD.


  METHOD on_double_click.
    IF NOT line_exists( rows[ row ] ).
      RETURN.
    ENDIF.
    CASE column.
      WHEN 'USAGE_STATE' OR 'EXECUTIONS' OR 'LAST_USED'.
        show_entry_points( CORRESPONDING #( rows[ row ] ) ).
      WHEN 'PROPOSAL' OR 'NEXT_STEP'.
        copy_brief( CORRESPONDING #( rows[ row ] ) ).
      WHEN OTHERS.
        show_findings( CORRESPONDING #( rows[ row ] ) ).
    ENDCASE.
  ENDMETHOD.


  METHOD copy_brief.
    DATA(brief) = NEW zcl_ccr_export( )->zif_ccr_export~to_brief(
      report      = flow->object_report( object_type = assessment-object_type
                                         object_name = assessment-object_name )
      object_type = assessment-object_type
      object_name = assessment-object_name ).
    IF lcl_download=>copy( brief ) = abap_true.
      MESSAGE |{ TEXT-m02 } { assessment-object_name }| TYPE 'S'.
    ELSE.
      MESSAGE TEXT-e16 TYPE 'S' DISPLAY LIKE 'E'.
    ENDIF.
  ENDMETHOD.


  METHOD show_entry_points.
    entry_point_list = flow->entry_points_of( VALUE #( ( object_type = assessment-object_type
                                                         object_name = assessment-object_name ) ) ).
    IF entry_point_list IS INITIAL.
      MESSAGE TEXT-e15 TYPE 'S'.
      RETURN.
    ENDIF.
    TRY.
        cl_salv_table=>factory( IMPORTING r_salv_table = DATA(popup)
                                CHANGING  t_table      = entry_point_list ).
        popup->set_screen_popup( start_column = 10
                                 end_column   = 130
                                 start_line   = 3
                                 end_line     = 20 ).
        popup->get_display_settings( )->set_list_header( |{ TEXT-t07 } { assessment-object_name }| ).
        popup->get_display_settings( )->set_striped_pattern( abap_true ).
        popup->get_columns( )->set_optimize( ).
        name_columns( columns = popup->get_columns( )
                      texts   = VALUE #( ( name = 'KIND'       text = TEXT-c67 )
                                         ( name = 'ROOT_NAME'  text = TEXT-c68 )
                                         ( name = 'EXECUTIONS' text = TEXT-c08 )
                                         ( name = 'LAST_USED'  text = TEXT-c09 ) ) ).
        popup->get_columns( )->get_column( 'OBJECT_TYPE' )->set_technical( abap_true ).
        popup->get_columns( )->get_column( 'OBJECT_NAME' )->set_technical( abap_true ).
        popup->get_columns( )->get_column( 'ROOT_TYPE' )->set_technical( abap_true ).
        popup->display( ).
      CATCH cx_salv_msg cx_salv_not_found INTO DATA(failure).
        MESSAGE failure TYPE 'S' DISPLAY LIKE 'E'.
    ENDTRY.
  ENDMETHOD.


  METHOD on_object_click.
    IF NOT line_exists( rows[ row ] ).
      RETURN.
    ENDIF.
    open( object_type = CONV #( rows[ row ]-object_type )
          object_name = CONV #( rows[ row ]-object_name ) ).
  ENDMETHOD.


  METHOD on_finding_double_click.
    IF NOT line_exists( finding_list[ row ] ).
      RETURN.
    ENDIF.
    DATA(finding) = finding_list[ row ].
    IF finding-sub_object IS INITIAL.
      " a finding without source position, e.g. of a CDS view: open the object itself
      open( object_type = CONV #( popup_object-object_type )
            object_name = CONV #( popup_object-object_name ) ).
      RETURN.
    ENDIF.
    " an include of a class opens with type CINC, the workbench finds the class to it
    open( object_type = COND #( WHEN popup_object-object_type = class_type THEN class_include ELSE program_include )
          object_name = finding-sub_object
          line        = finding-line ).
  ENDMETHOD.


  METHOD open.
    CALL FUNCTION 'RS_TOOL_ACCESS'
      EXPORTING
        operation           = 'SHOW'
        object_name         = object_name
        object_type         = object_type
        position            = COND string( WHEN line > 0 THEN |{ line }| )
        in_new_window       = abap_true
      EXCEPTIONS
        not_executed        = 1
        invalid_object_type = 2
        OTHERS              = 3.
    IF sy-subrc <> 0.
      MESSAGE TEXT-e09 TYPE 'S' DISPLAY LIKE 'E'.
    ENDIF.
  ENDMETHOD.


  METHOD clean_core_findings.
    DATA(details) = reader->finding_details( object_type = assessment-object_type
                                             object_name = assessment-object_name ).
    LOOP AT details REFERENCE INTO DATA(detail).
      " only findings that stand for a level: other checks and technical messages stay out
      DATA(level) = level_rules->level_of( VALUE #( object_type = assessment-object_type
                                                    object_name = assessment-object_name
                                                    check_name  = detail->check_name
                                                    code        = detail->code
                                                    kind        = detail->kind ) ).
      IF level = zif_ccr_level_rules=>level-none.
        CONTINUE.
      ENDIF.
      DATA(finding) = CORRESPONDING finding_row( detail->* ).
      finding-successor = flow->successor_names( detail->successor ).
      finding-level = level.
      finding-colors = colors_of( level ).
      finding-breaks_at_upgrade = level_rules->breaks_at_upgrade(
        VALUE #( check_name = detail->check_name
                 code       = detail->code ) ).
      finding-kind_text = SWITCH #( detail->kind
                                    WHEN zif_ccr_level_rules=>finding_kind-note    THEN TEXT-k01
                                    WHEN zif_ccr_level_rules=>finding_kind-warning THEN TEXT-k02
                                    WHEN zif_ccr_level_rules=>finding_kind-error   THEN TEXT-k03
                                    ELSE detail->kind ).
      INSERT finding INTO TABLE result.
    ENDLOOP.
    add_procedures( EXPORTING assessment = assessment
                    CHANGING  findings   = result ).
    SORT result BY level DESCENDING check_title code.
  ENDMETHOD.


  METHOD add_procedures.
    " only measured objects: for an object whose usage is unknown (AMDP, inherited code, a
    " pool of a used behavior definition), "never ran" would say too much
    IF     assessment-usage_state <> zif_ccr_assessor=>usage_state-used
       AND assessment-usage_state <> zif_ccr_assessor=>usage_state-not_used.
      RETURN.
    ENDIF.
    DATA(places) = flow->procedures_of( object_type = assessment-object_type
                                        object_name = assessment-object_name
                                        places      = VALUE #( FOR row IN findings
                                                               ( include = row-sub_object
                                                                 line    = row-line ) ) ).
    LOOP AT findings REFERENCE INTO DATA(finding).
      DATA(place) = places[ sy-tabix ].
      finding->procedure_class = place-procedure_class.
      finding->procedure_name  = place-procedure_name.
      finding->ran_code        = place-ran.
      finding->procedure_runs  = place-executions.
      finding->ran = SWITCH #( place-ran
                               WHEN zif_ccr_procedures=>ran_state-yes THEN TEXT-k04
                               WHEN zif_ccr_procedures=>ran_state-no  THEN TEXT-k05 ).
      " an object that did not run at all is retired as a whole
      IF     place-ran = zif_ccr_procedures=>ran_state-no
         AND assessment-usage_state = zif_ccr_assessor=>usage_state-used.
        finding->hint = TEXT-h20.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.


  METHOD prepare_popup.
    popup->get_columns( )->set_optimize( ).
    set_look( popup ).
    name_columns( columns = popup->get_columns( )
                  texts   = VALUE #( ( name = 'LEVEL'           text = TEXT-c03 )
                                     ( name = 'CHECK_NAME'      text = TEXT-c20 short = TEXT-c57 )
                                     ( name = 'CHECK_TITLE'     text = TEXT-c13 )
                                     ( name = 'CODE'            text = TEXT-c14 )
                                     ( name = 'MESSAGE'         text = TEXT-c22 )
                                     ( name = 'KIND_TEXT'       text = TEXT-c21 )
                                     ( name = 'SUB_OBJECT'      text = TEXT-c15 )
                                     ( name = 'LINE'            text = TEXT-c16 )
                                     ( name = 'REF_OBJECT_TYPE' text = TEXT-c17 )
                                     ( name = 'REF_OBJECT_NAME' text = TEXT-c18 short = TEXT-c58 )
                                     ( name = 'SUCCESSOR'       text = TEXT-c19 )
                                     ( name = 'BREAKS_AT_UPGRADE' text = TEXT-c27 short = TEXT-c59 )
                                     ( name = 'PROCEDURE_CLASS' text = TEXT-c30 short = TEXT-c52 )
                                     ( name = 'PROCEDURE_NAME'  text = TEXT-c31 )
                                     ( name = 'RAN'             text = TEXT-c32 )
                                     ( name = 'PROCEDURE_RUNS'  text = TEXT-c33 short = TEXT-c53 )
                                     ( name = 'HINT'            text = TEXT-c34 ) ) ).
    " the check class is in the title already, and the kind in words
    popup->get_columns( )->get_column( 'CHECK_NAME' )->set_visible( abap_false ).
    popup->get_columns( )->get_column( 'KIND' )->set_visible( abap_false ).
    popup->get_columns( )->get_column( 'RAN_CODE' )->set_technical( abap_true ).
  ENDMETHOD.


  METHOD show_findings.
    popup_object = assessment.
    finding_list = clean_core_findings( assessment ).
    IF finding_list IS INITIAL.
      MESSAGE TEXT-e08 TYPE 'S'.
      RETURN.
    ENDIF.

    TRY.
        cl_salv_table=>factory( IMPORTING r_salv_table = DATA(popup)
                                CHANGING  t_table      = finding_list ).
        popup->set_screen_popup( start_column = 5
                                 end_column   = 180
                                 start_line   = 3
                                 end_line     = 20 ).
        popup->get_display_settings( )->set_list_header( |{ TEXT-t02 } { assessment-object_name }| ).
        prepare_popup( popup ).
        SET HANDLER on_finding_double_click FOR popup->get_event( ).
        popup->display( ).
      CATCH cx_salv_msg cx_salv_not_found INTO DATA(failure).
        MESSAGE failure TYPE 'S' DISPLAY LIKE 'E'.
    ENDTRY.
  ENDMETHOD.


  METHOD list_header.
    result = NEW cl_salv_form_layout_grid( ).
    result->create_label( row    = 1
                          column = 1
                          text   = TEXT-h01 ).
    DATA(checked_system) = COND string( WHEN run-checked_system IS INITIAL THEN TEXT-h14
                                        ELSE run-checked_system ).
    result->create_text( row    = 1
                         column = 2
                         text   = |{ run-title } ({ run-run_series } { run-result_id }), | &&
                                  |{ TEXT-h13 } { checked_system }| ).
    DATA(last_row) = 2 + usage_lines( data_sets = data_sets
                                      grid      = result ).
    result->create_label( row    = last_row
                          column = 1
                          text   = TEXT-h15 ).
    result->create_text( row    = last_row
                         column = 2
                         text   = changelog_text( changelogs ) ).
    IF comparison IS NOT INITIAL.
      last_row += 1.
      result->create_label( row    = last_row
                            column = 1
                            text   = TEXT-h22 ).
      result->create_text( row    = last_row
                           column = 2
                           text   = comparison ).
    ENDIF.

    last_row += trend_line( trend     = trend
                            grid      = result
                            after_row = last_row ).
    last_row += note_lines( data_sets = data_sets
                            grid      = result
                            after_row = last_row ).
    summary_lines( summary   = summary
                   weights   = weights
                   grid      = result
                   first_row = last_row + 1 ).
  ENDMETHOD.


  METHOD add_changes.
    LOOP AT rows REFERENCE INTO DATA(row).
      DATA(object_change) = VALUE zif_ccr_comparison=>object_change( changes[ object_type = row->object_type
                                                                              object_name = row->object_name ]
                                                                     OPTIONAL ).
      row->previous_level = object_change-previous_level.
      row->findings_new   = object_change-findings_new.
      row->findings_fixed = object_change-findings_fixed.
      row->change         = object_change-change.
    ENDLOOP.
  ENDMETHOD.


  METHOD usage_lines.
    LOOP AT data_sets REFERENCE INTO DATA(data_set).
      DATA(row) = 1 + sy-tabix.
      IF sy-tabix = 1.
        grid->create_label( row    = row
                            column = 1
                            text   = TEXT-h02 ).
      ENDIF.
      grid->create_text( row    = row
                         column = 2
                         text   = |{ data_set->description } ({ data_set->system_id }): |
                                && |{ data_set->date_from DATE = USER } - { data_set->date_to DATE = USER }, |
                                && |{ data_set->days_available } days| ).
    ENDLOOP.
    result = lines( data_sets ).
  ENDMETHOD.


  METHOD trend_line.
    IF trend IS INITIAL.
      RETURN.
    ENDIF.
    DATA(first) = trend[ 1 ].
    DATA(last) = trend[ lines( trend ) ].
    grid->create_label( row    = after_row + 1
                        column = 1
                        text   = TEXT-h29 ).
    grid->create_text( row    = after_row + 1
                       column = 2
                       text   = |{ lines( trend ) } { TEXT-h30 } { first-run_date DATE = USER }: { TEXT-h17 } | &&
                                |{ first-share } % -> { last-share } %, { TEXT-h18 } { first-debt_score } -> | &&
                                |{ last-debt_score }| ).
    result = 1.
  ENDMETHOD.


  METHOD note_lines.
    " several data sets: the longest one decides whether a year is covered, and the note on
    " local data holds as long as no data of another system is among them - an imported data
    " set of this system is no evidence from production either
    DATA(longest) = 0.
    DATA(only_local) = abap_true.
    LOOP AT data_sets REFERENCE INTO DATA(data_set).
      IF data_set->days_available > longest.
        longest = data_set->days_available.
      ENDIF.
      IF data_set->kind <> local_data AND data_set->system_id <> sy-sysid.
        only_local = abap_false.
      ENDIF.
    ENDLOOP.
    DATA(notes) = VALUE string_table( ( COND #( WHEN longest < days_of_a_year
                                                THEN CONV #( TEXT-h04 ) ) )
                                      ( COND #( WHEN only_local = abap_true
                                                THEN CONV #( TEXT-h05 ) ) ) ).
    DELETE notes WHERE table_line IS INITIAL.
    LOOP AT notes REFERENCE INTO DATA(note).
      DATA(row) = after_row + sy-tabix.
      IF sy-tabix = 1.
        grid->create_label( row    = row
                            column = 1
                            text   = TEXT-h03 ).
      ENDIF.
      grid->create_text( row    = row
                         column = 2
                         text   = note->* ).
    ENDLOOP.
    result = lines( notes ).
  ENDMETHOD.


  METHOD comparison_text.
    IF comparison-run IS INITIAL.
      RETURN.
    ENDIF.
    DATA(better) = REDUCE i( INIT sum = 0
                             FOR better_change IN comparison-changes
                             WHERE ( change = zif_ccr_comparison=>change-better )
                             NEXT sum = sum + 1 ).
    DATA(worse) = REDUCE i( INIT sum = 0
                            FOR worse_change IN comparison-changes
                            WHERE ( change = zif_ccr_comparison=>change-worse )
                            NEXT sum = sum + 1 ).
    DATA(new) = REDUCE i( INIT sum = 0
                          FOR new_change IN comparison-changes
                          NEXT sum = sum + new_change-findings_new ).
    DATA(fixed) = REDUCE i( INIT sum = 0
                            FOR fixed_change IN comparison-changes
                            NEXT sum = sum + fixed_change-findings_fixed ).
    result = |{ comparison-run-title } ({ comparison-run-result_id }): { better } { TEXT-h23 }, |
          && |{ worse } { TEXT-h24 }; { new } { TEXT-h25 }, { fixed } { TEXT-h26 }|.
  ENDMETHOD.


  METHOD changelog_text.
    IF changelogs IS INITIAL.
      result = TEXT-h16.
      RETURN.
    ENDIF.
    DATA(newest) = changelogs[ 1 ].
    result = |{ newest-release_from } SP { newest-patch_level_from } - |
          && |{ newest-release_to } SP { newest-patch_level_to }|.
  ENDMETHOD.


  METHOD summary_lines.
    DATA(total) = VALUE zif_ccr_assessor=>summary_line( ).
    LOOP AT summary REFERENCE INTO DATA(line).
      DATA(row) = first_row + sy-tabix - 1.
      grid->create_label( row    = row
                          column = 1
                          text   = |{ TEXT-h07 } { line->level }| ).
      grid->create_text( row    = row
                         column = 2
                         text   = summary_text( line->* ) ).
      total-used     += line->used.
      total-unknown  += line->unknown.
      total-not_used += line->not_used.
      total-total    += line->total.
      total-derived  += line->derived.
      total-debt_score += line->debt_score.
      total-potential  += line->potential.
    ENDLOOP.

    DATA(total_row) = first_row + lines( summary ).
    grid->create_label( row    = total_row
                        column = 1
                        text   = TEXT-h12 ).
    DATA(assessor) = CAST zif_ccr_assessor( NEW zcl_ccr_assessor( ) ).
    grid->create_text( row    = total_row
                       column = 2
                       text   = |{ summary_text( total ) }; { TEXT-h17 } { assessor->clean_core_share( summary ) } %, |
                             && |{ TEXT-h27 } { assessor->unused_share( summary ) } %| ).
    grid->create_label( row    = total_row + 1
                        column = 1
                        text   = TEXT-h28 ).
    grid->create_text( row    = total_row + 1
                       column = 2
                       text   = |B { weights-b }, C { weights-c }, D { weights-d }| ).
  ENDMETHOD.


  METHOD summary_text.
    result = |{ line-total } { TEXT-h11 }: { line-used } { TEXT-h08 } ({ line-derived } { TEXT-h19 }), |
          && |{ line-unknown } { TEXT-h09 }, { line-not_used } { TEXT-h10 }; |
          && |{ TEXT-h18 } { line-debt_score }, { TEXT-h21 } { line-potential }|.
  ENDMETHOD.

ENDCLASS.

CLASS lcl_package_alv IMPLEMENTATION.

  METHOD display.
    rows = VALUE #( FOR listed IN packages
                    ( listed ) ).
    SORT rows BY debt_score DESCENDING objects DESCENDING package.
    TRY.
        cl_salv_table=>factory( IMPORTING r_salv_table = DATA(alv)
                                CHANGING  t_table      = rows ).
        alv->get_functions( )->set_all( ).
        alv->get_display_settings( )->set_striped_pattern( abap_true ).
        DATA(rolled_up) = COND string( WHEN depth > 0 THEN |, { TEXT-t06 } { depth }| ).
        " the depth stands in front: a list title holds 70 characters, and a long run title is cut
        alv->get_display_settings( )->set_list_header( |{ TEXT-t05 }{ rolled_up }: { run-title }| ).
        alv->get_columns( )->set_optimize( ).
        name_columns( alv->get_columns( ) ).
        alv->display( ).
      CATCH cx_salv_msg cx_salv_not_found INTO DATA(failure).
        MESSAGE failure TYPE 'S' DISPLAY LIKE 'E'.
    ENDTRY.
  ENDMETHOD.


  METHOD name_columns.
    DATA(texts) = VALUE string_table( ( |PACKAGE;{ TEXT-c23 }| )
                                      ( |OBJECTS;{ TEXT-c54 }| )
                                      ( |CLEAN;{ TEXT-c62 }| )
                                      ( |SHARE;{ TEXT-c63 }| )
                                      ( |DEBT_SCORE;{ TEXT-c28 }| )
                                      ( |POTENTIAL_SCORE;{ TEXT-c37 };{ TEXT-c38 }| )
                                      ( |USED;{ TEXT-c64 }| )
                                      ( |UNKNOWN;{ TEXT-c65 }| )
                                      ( |NOT_USED;{ TEXT-c66 }| ) ).
    LOOP AT texts INTO DATA(text_line).
      SPLIT text_line AT `;` INTO DATA(name) DATA(text) DATA(short_text).
      DATA(column) = columns->get_column( CONV #( name ) ).
      column->set_short_text( CONV #( COND #( WHEN short_text IS NOT INITIAL THEN short_text ELSE text ) ) ).
      column->set_medium_text( CONV #( text ) ).
      column->set_long_text( CONV #( text ) ).
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.


*&----------------------------------------------------------------------*
*&CLASS lcl_function_alv IMPLEMENTATION
*&----------------------------------------------------------------------*
CLASS lcl_function_alv IMPLEMENTATION.

  METHOD display.
    IF function_modules IS INITIAL.
      MESSAGE TEXT-e17 TYPE 'S'.
      RETURN.
    ENDIF.
    rows = function_modules.
    LOOP AT rows REFERENCE INTO DATA(row) WHERE function_module IS INITIAL.
      " the findings of a group that lie in none of its function modules
      row->function_module = TEXT-r01.
    ENDLOOP.
    TRY.
        cl_salv_table=>factory( IMPORTING r_salv_table = DATA(alv)
                                CHANGING  t_table      = rows ).
        alv->get_functions( )->set_all( ).
        alv->get_display_settings( )->set_striped_pattern( abap_true ).
        alv->get_display_settings( )->set_list_header( |{ TEXT-t08 } { run-title }| ).
        alv->get_columns( )->set_optimize( ).
        name_columns( alv->get_columns( ) ).
        alv->display( ).
      CATCH cx_salv_msg cx_salv_not_found INTO DATA(failure).
        MESSAGE failure TYPE 'S' DISPLAY LIKE 'E'.
    ENDTRY.
  ENDMETHOD.


  METHOD name_columns.
    DATA(texts) = VALUE string_table( ( |FUNCTION_GROUP;{ TEXT-c69 };{ TEXT-c70 }| )
                                      ( |FUNCTION_MODULE;{ TEXT-c71 };{ TEXT-c72 }| )
                                      ( |PACKAGE;{ TEXT-c23 }| )
                                      ( |LEVEL;{ TEXT-c03 }| )
                                      ( |FINDINGS_B;{ TEXT-c04 }| )
                                      ( |FINDINGS_C;{ TEXT-c05 }| )
                                      ( |FINDINGS_D;{ TEXT-c06 }| )
                                      ( |DEBT_SCORE;{ TEXT-c28 }| )
                                      ( |POTENTIAL_SCORE;{ TEXT-c37 };{ TEXT-c38 }| )
                                      ( |USAGE_STATE;{ TEXT-c07 }| )
                                      ( |EXECUTIONS;{ TEXT-c08 }| )
                                      ( |LAST_USED;{ TEXT-c09 }| ) ).
    LOOP AT texts INTO DATA(text_line).
      SPLIT text_line AT `;` INTO DATA(name) DATA(text) DATA(short_text).
      DATA(column) = columns->get_column( CONV #( name ) ).
      column->set_short_text( CONV #( COND #( WHEN short_text IS NOT INITIAL THEN short_text ELSE text ) ) ).
      column->set_medium_text( CONV #( text ) ).
      column->set_long_text( CONV #( text ) ).
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.


*&----------------------------------------------------------------------*
*&CLASS lcl_application IMPLEMENTATION
*&----------------------------------------------------------------------*
CLASS lcl_impact_alv IMPLEMENTATION.

  METHOD display.
    impact_rows     = impacts.
    all_uses        = uses.
    all_assessments = assessments.
    TRY.
        cl_salv_table=>factory( IMPORTING r_salv_table = DATA(alv)
                                CHANGING  t_table      = impact_rows ).
        alv->get_functions( )->set_all( ).
        alv->get_display_settings( )->set_striped_pattern( abap_true ).
        alv->get_display_settings( )->set_list_header( |{ TEXT-t03 } { run-title }| ).
        alv->get_columns( )->set_optimize( ).
        name_columns( alv->get_columns( ) ).
        SET HANDLER on_double_click FOR alv->get_event( ).
        alv->display( ).
      CATCH cx_salv_msg cx_salv_not_found INTO DATA(failure).
        MESSAGE failure TYPE 'S' DISPLAY LIKE 'E'.
    ENDTRY.
  ENDMETHOD.


  METHOD name_columns.
    " name, text, and a short text where the first 10 characters of the text do not say it
    DATA(texts) = VALUE string_table( ( |REF_OBJECT_TYPE;{ TEXT-c17 }| )
                                      ( |REF_OBJECT_NAME;{ TEXT-c18 };{ TEXT-c58 }| )
                                      ( |SUCCESSOR;{ TEXT-c19 }| )
                                      ( |LEVEL;{ TEXT-c03 }| )
                                      ( |FINDINGS;{ TEXT-c42 }| )
                                      ( |DEBT_SCORE;{ TEXT-c28 }| )
                                      ( |OBJECTS;{ TEXT-c43 };{ TEXT-c54 }| )
                                      ( |OBJECTS_IN_USE;{ TEXT-c44 };{ TEXT-c55 }| )
                                      ( |OBJECT_TYPE;{ TEXT-c01 }| )
                                      ( |OBJECT_NAME;{ TEXT-c02 }| )
                                      ( |USAGE_STATE;{ TEXT-c07 }| )
                                      ( |NEXT_STEP;{ TEXT-c41 }| ) ).
    LOOP AT texts INTO DATA(text_line).
      SPLIT text_line AT `;` INTO DATA(name) DATA(text) DATA(short_text).
      " a column of the other list does not exist here
      TRY.
          DATA(column) = columns->get_column( CONV #( name ) ).
        CATCH cx_salv_not_found.
          CONTINUE.
      ENDTRY.
      column->set_short_text( CONV #( COND #( WHEN short_text IS NOT INITIAL THEN short_text ELSE text ) ) ).
      column->set_medium_text( CONV #( text ) ).
      column->set_long_text( CONV #( text ) ).
    ENDLOOP.
  ENDMETHOD.


  METHOD on_double_click.
    IF NOT line_exists( impact_rows[ row ] ).
      RETURN.
    ENDIF.
    DATA(impact) = impact_rows[ row ].
    user_list = users_of( impact ).
    TRY.
        cl_salv_table=>factory( IMPORTING r_salv_table = DATA(popup)
                                CHANGING  t_table      = user_list ).
        popup->set_screen_popup( start_column = 10
                                 end_column   = 130
                                 start_line   = 3
                                 end_line     = 20 ).
        popup->get_display_settings( )->set_list_header( |{ TEXT-t04 } { impact-ref_object_name }| ).
        popup->get_columns( )->set_optimize( ).
        name_columns( popup->get_columns( ) ).
        popup->display( ).
      CATCH cx_salv_msg cx_salv_not_found INTO DATA(failure).
        MESSAGE failure TYPE 'S' DISPLAY LIKE 'E'.
    ENDTRY.
  ENDMETHOD.


  METHOD users_of.
    LOOP AT all_uses REFERENCE INTO DATA(use)
         WHERE ref_object_type = impact-ref_object_type AND ref_object_name = impact-ref_object_name.
      IF NOT line_exists( result[ object_type = use->object_type
                                  object_name = use->object_name ] ).
        DATA(assessment) = VALUE zif_ccr_assessor=>assessment( all_assessments[ object_type = use->object_type
                                                                                object_name = use->object_name ]
                                                               OPTIONAL ).
        INSERT VALUE #( object_type = use->object_type
                        object_name = use->object_name
                        level       = assessment-level
                        usage_state = assessment-usage_state
                        next_step   = assessment-next_step ) INTO TABLE result.
      ENDIF.
      ASSIGN result[ object_type = use->object_type
                     object_name = use->object_name ] TO FIELD-SYMBOL(<user>).
      <user>-findings += 1.
    ENDLOOP.
    SORT result BY level DESCENDING object_type object_name.
  ENDMETHOD.

ENDCLASS.


CLASS lcl_download IMPLEMENTATION.

  METHOD copy.
    DATA lines TYPE clipboard_lines.
    DATA return_code TYPE i.

    SPLIT text AT cl_abap_char_utilities=>newline INTO TABLE lines.
    " the table is an exporting parameter of the method, so it is passed with IMPORTING
    cl_gui_frontend_services=>clipboard_export( IMPORTING  data   = lines
                                                CHANGING   rc     = return_code
                                                EXCEPTIONS OTHERS = 1 ).
    result = xsdbool( sy-subrc = 0 AND return_code = 0 ).
  ENDMETHOD.


  METHOD save.
    DATA chosen_name TYPE string.
    DATA chosen_path TYPE string.
    DATA full_path TYPE string.
    DATA user_action TYPE i.

    cl_gui_frontend_services=>file_save_dialog( EXPORTING  default_file_name = file_name
                                                CHANGING   filename          = chosen_name
                                                           path              = chosen_path
                                                           fullpath          = full_path
                                                           user_action       = user_action
                                                EXCEPTIONS OTHERS            = 1 ).
    IF sy-subrc <> 0 OR user_action <> cl_gui_frontend_services=>action_ok.
      RETURN.
    ENDIF.
    " the whole text as one line: JSON and HTML need no line breaks
    DATA(lines) = VALUE string_table( ( content ) ).
    cl_gui_frontend_services=>gui_download( EXPORTING  filename = full_path
                                                       filetype = 'ASC'
                                                       codepage = utf_8
                                            CHANGING   data_tab = lines
                                            EXCEPTIONS OTHERS   = 1 ).
    IF sy-subrc = 0.
      MESSAGE |{ TEXT-m01 } { full_path }| TYPE 'S'.
    ELSE.
      MESSAGE |{ TEXT-e12 } { full_path }| TYPE 'S' DISPLAY LIKE 'E'.
    ENDIF.
  ENDMETHOD.

ENDCLASS.


CLASS lcl_application IMPLEMENTATION.

  METHOD constructor.
    me->selection = selection.
    atc_reader    = NEW zcl_ccr_atc_reader( ).
    usage_reader  = NEW zcl_ccr_usage_reader( ).
    flow          = NEW zcl_ccr_assessment( atc_reader   = atc_reader
                                            usage_reader = usage_reader ).
  ENDMETHOD.


  METHOD run.
    IF user_may_display( ) = abap_false OR selection_is_complete( ) = abap_false.
      RETURN.
    ENDIF.

    DATA(atc_run) = checked_run( ).
    IF atc_run IS INITIAL OR packages_known( atc_run ) = abap_false.
      RETURN.
    ENDIF.

    DATA(data_sets) = chosen_data_sets( ).
    IF data_sets IS INITIAL.
      MESSAGE TEXT-e02 TYPE 'S' DISPLAY LIKE 'E'.
      RETURN.
    ENDIF.

    DATA(assessments) = assessed( atc_run   = atc_run
                                  data_sets = data_sets ).
    IF assessments IS INITIAL.
      RETURN.
    ENDIF.

    show( assessments = assessments
          atc_run     = atc_run
          data_sets   = data_sets ).
  ENDMETHOD.


  METHOD assessed.
    TRY.
        result = flow->assess( VALUE #( result_id     = atc_run-result_id
                                        packages      = selection-packages
                                        object_types  = selection-object_types
                                        usage_ids     = VALUE #( FOR chosen_set IN data_sets
                                                                 ( chosen_set-usage_id ) )
                                        debt_weights  = selection-debt_weights
                                        package_depth = selection-package_depth ) ).
      CATCH zcx_ccr_read_failure INTO DATA(failure).
        " said on the selection screen, with what the system gave as the reason
        MESSAGE |{ TEXT-e19 } { failure->reason }| TYPE 'S' DISPLAY LIKE 'E'.
        RETURN.
    ENDTRY.
    IF result IS INITIAL.
      MESSAGE TEXT-e03 TYPE 'S' DISPLAY LIKE 'E'.
    ENDIF.
  ENDMETHOD.


  METHOD user_may_display.
    result = atc_reader->display_allowed( ).
    IF result = abap_false.
      MESSAGE TEXT-e18 TYPE 'S' DISPLAY LIKE 'E'.
    ENDIF.
  ENDMETHOD.


  METHOD selection_is_complete.
    IF selection-run_id IS INITIAL OR selection-usage_id IS INITIAL.
      MESSAGE TEXT-e06 TYPE 'S' DISPLAY LIKE 'E'.
      RETURN.
    ENDIF.
    " all three zero would stand for the default weights: refused, so the screen shows what counts
    DATA(weights) = selection-debt_weights.
    IF weights-b < 0 OR weights-c < 0 OR weights-d < 0 OR weights IS INITIAL.
      MESSAGE TEXT-e14 TYPE 'S' DISPLAY LIKE 'E'.
      RETURN.
    ENDIF.
    result = abap_true.
  ENDMETHOD.


  METHOD packages_known.
    DATA(series) = series_of_run( atc_run ).
    IF series-packages IS NOT INITIAL
       AND ( selection-packages IS INITIAL OR only_all_packages( selection-packages ) = abap_true ).
      selection-packages = series-packages.
      MESSAGE |{ TEXT-a05 } { atc_run-run_series }| TYPE 'S'.
    ELSEIF series-packages IS NOT INITIAL AND differs_from_series( series ) = abap_true.
      " the list is shown all the same: the user may have meant a part of the series
      MESSAGE |{ TEXT-a06 } { atc_run-run_series }{ TEXT-a07 }| TYPE 'S' DISPLAY LIKE 'W'.
    ENDIF.
    result = xsdbool( selection-packages IS NOT INITIAL ).
    IF result = abap_false.
      MESSAGE TEXT-e06 TYPE 'S' DISPLAY LIKE 'E'.
    ENDIF.
  ENDMETHOD.


  METHOD series_of_run.
    DATA(atc_runner) = lcl_atc_start=>runner( ).
    IF atc_run-run_series IS INITIAL OR atc_runner IS NOT BOUND.
      RETURN.
    ENDIF.
    TRY.
        DATA(stored) = atc_runner->series_of( CONV #( atc_run-run_series ) ).
      CATCH zcx_ccr_run_failure.
        " the packages on the screen count, as without a series
        RETURN.
    ENDTRY.
    " a series changed to another variant may check other packages than this run did
    IF stored-by_packages = abap_true AND stored-setup-check_variant = selection-check_variant.
      result = stored.
    ENDIF.
  ENDMETHOD.


  METHOD only_all_packages.
    IF lines( packages ) = 1.
      DATA(entry) = packages[ 1 ].
      result = xsdbool( entry-sign = 'I' AND entry-low = '*' AND entry-high IS INITIAL
                        AND ( entry-option = 'CP' OR entry-option = 'EQ' ) ).
    ENDIF.
  ENDMETHOD.


  METHOD differs_from_series.
    DATA(rules) = CAST zif_ccr_series_rules( NEW zcl_ccr_series_rules( ) ).
    DATA(change) = rules->change_of(
                     found  = abap_true
                     stored = VALUE #( check_variant = series-setup-check_variant
                                       packages      = names_of( series-packages ) )
                     wanted = VALUE #( check_variant = series-setup-check_variant
                                       packages      = names_of( selection-packages ) ) ).
    result = xsdbool( change = zif_ccr_series_rules=>change-changed ).
  ENDMETHOD.


  METHOD names_of.
    result = VALUE #( FOR package IN atc_reader->packages( packages ) ( package ) ).
  ENDMETHOD.


  METHOD show.
    CASE selection-output.
      WHEN output-impact.
        show_impact( assessments = assessments
                     atc_run     = atc_run ).
      WHEN output-packages.
        NEW lcl_package_alv( )->display( packages = flow->packages_summary( )
                                         run      = atc_run
                                         depth    = selection-package_depth ).
      WHEN output-modules.
        NEW lcl_function_alv( )->display( function_modules = flow->function_modules( )
                                          run              = atc_run ).
      WHEN output-json.
        lcl_download=>save( content   = NEW zcl_ccr_export( )->zif_ccr_export~to_json(
                                          flow->export_data( run           = atc_run
                                                             data_sets     = data_sets
                                                             created_on    = sy-datum
                                                             with_findings = abap_true
                                                             trend         = trend_of( atc_run ) ) )
                            file_name = |clean-core-{ atc_run-result_id }.json| ).
      WHEN output-html.
        lcl_download=>save( content   = NEW zcl_ccr_export( )->zif_ccr_export~to_html(
                                          flow->export_data( run        = atc_run
                                                             data_sets  = data_sets
                                                             created_on = sy-datum
                                                             trend      = trend_of( atc_run ) ) )
                            file_name = |clean-core-{ atc_run-result_id }.html| ).
      WHEN OTHERS.
        NEW lcl_alv( )->display( assessments = assessments
                                 summary     = flow->summary( )
                                 run         = atc_run
                                 data_sets   = data_sets
                                 atc_reader  = atc_reader
                                 flow        = flow
                                 objects     = flow->assessed_objects( )
                                 changelogs  = atc_reader->changelogs( )
                                 weights     = selection-debt_weights
                                 trend       = trend_of( atc_run )
                                 comparison  = comparison_of( atc_run ) ).
    ENDCASE.
  ENDMETHOD.


  METHOD chosen_previous_run.
    DATA previous_id TYPE satc_d_result_id.

    previous_id = selection-previous_id.
    DATA(runs) = atc_reader->runs( selection-check_variant ).
    result = VALUE #( runs[ result_id = previous_id ] OPTIONAL ).
    IF result IS INITIAL OR checks_this_system( result ) = abap_false.
      MESSAGE TEXT-e11 TYPE 'S' DISPLAY LIKE 'W'.
      CLEAR result.
    ENDIF.
  ENDMETHOD.


  METHOD trend_of.
    " a reader of its own: the other one keeps the findings of the chosen run for the popup
    result = flow->trend( run     = atc_run
                          runs    = atc_reader->runs( selection-check_variant )
                          history = NEW zcl_ccr_atc_reader( ) ).
  ENDMETHOD.


  METHOD comparison_of.
    " no run named: the run before this one in its run series, if it has one
    DATA(previous_run) = COND zif_ccr_atc_reader=>run(
      WHEN selection-previous_id IS NOT INITIAL
      THEN chosen_previous_run( )
      ELSE flow->earlier_run( run  = atc_run
                              runs = atc_reader->runs( selection-check_variant ) ) ).
    IF previous_run IS INITIAL.
      RETURN.
    ENDIF.
    " a reader of its own: the other one keeps the findings of the chosen run for the popup
    DATA(previous_reader) = CAST zif_ccr_atc_reader( NEW zcl_ccr_atc_reader( ) ).
    TRY.
        DATA(changes) = flow->changes_since( previous_reader->findings( previous_run-result_id ) ).
      CATCH zcx_ccr_read_failure.
        " the worklist is shown all the same, without the comparison
        MESSAGE TEXT-e20 TYPE 'S' DISPLAY LIKE 'W'.
        RETURN.
    ENDTRY.
    " a run without any clean core finding for these objects most likely checked other packages
    IF changes IS INITIAL.
      " said only when the user named the run
      IF selection-previous_id IS NOT INITIAL.
        MESSAGE TEXT-e13 TYPE 'S' DISPLAY LIKE 'W'.
      ENDIF.
      RETURN.
    ENDIF.
    result = VALUE #( run     = previous_run
                      changes = changes ).
  ENDMETHOD.


  METHOD chosen_run.
    DATA result_id TYPE satc_d_result_id.

    " the screen holds the ID as 32 hex characters
    result_id = selection-run_id.
    DATA(runs) = atc_reader->runs( selection-check_variant ).
    result = VALUE #( runs[ result_id = result_id ] OPTIONAL ).
  ENDMETHOD.


  METHOD checked_run.
    result = chosen_run( ).
    IF result IS INITIAL.
      MESSAGE TEXT-e01 TYPE 'S' DISPLAY LIKE 'E'.
    ELSEIF checks_this_system( result ) = abap_false.
      MESSAGE |{ TEXT-e10 } { result-checked_system } { result-object_provider }| TYPE 'S' DISPLAY LIKE 'E'.
      CLEAR result.
    ENDIF.
  ENDMETHOD.


  METHOD checks_this_system.
    result = xsdbool( atc_run-object_provider IS INITIAL
                      AND ( atc_run-checked_system IS INITIAL OR atc_run-checked_system = sy-sysid ) ).
  ENDMETHOD.


  METHOD chosen_data_sets.
    DATA usage_id TYPE susg_admin-usgid.
    DATA chosen TYPE STANDARD TABLE OF sysuuid_c32 WITH EMPTY KEY.

    INSERT selection-usage_id INTO TABLE chosen.
    LOOP AT selection-further_usage REFERENCE INTO DATA(further) WHERE low IS NOT INITIAL.
      INSERT further->low INTO TABLE chosen.
    ENDLOOP.
    DATA(available) = usage_reader->data_sets( ).
    LOOP AT chosen REFERENCE INTO DATA(chosen_key).
      usage_id = chosen_key->*.
      " one ID that is no data set: none at all, so that the message appears
      IF NOT line_exists( available[ usage_id = usage_id ] ).
        CLEAR result.
        RETURN.
      ENDIF.
      IF NOT line_exists( result[ usage_id = usage_id ] ).
        INSERT available[ usage_id = usage_id ] INTO TABLE result.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.


  METHOD show_impact.
    DATA(uses) = flow->sap_object_uses( ).
    DATA(impact) = CAST zif_ccr_impact( NEW zcl_ccr_impact( selection-debt_weights ) ).
    NEW lcl_impact_alv( )->display( impacts     = impact->impacts_of(
                                                    uses        = uses
                                                    assessments = assessments )
                                    uses        = uses
                                    assessments = assessments
                                    run         = atc_run ).
  ENDMETHOD.

ENDCLASS.
