"! <p class="shorttext synchronized" lang="EN">Starts the ATC run series of the assessment</p>
"! Stores the run series of a selection and starts it, the way transaction ATC_SCHEDULE_RUNS
"! does, and reads the state of the run it started. ATC runs a series in a background job; the
"! result carries the name of the series, so the report finds the previous run and the trend.
"! Everything the tool writes to ATC goes through this interface; ZIF_CCR_ATC_READER only reads.
INTERFACE zif_ccr_atc_runner PUBLIC.

  TYPES job_name TYPE c LENGTH 32.
  TYPES job_count TYPE c LENGTH 8.
  "! State of a started run: one of the values of RUN_STATE
  TYPES run_state_code TYPE c LENGTH 8.

  TYPES:
    "! What the user may start: a central run (as the nightly series) or a team run
    BEGIN OF permissions,
      central TYPE abap_bool,
      team    TYPE abap_bool,
    END OF permissions.

  TYPES package_range TYPE RANGE OF devclass.

  TYPES:
    "! A stored series. BY_PACKAGES is false for a series of another kind (a Code Inspector
    "! object set): the report then treats it as one that checks something else. PACKAGES is
    "! its package query as stored, with patterns; SETUP has each entry as a name of its own.
    BEGIN OF stored_series,
      found       TYPE abap_bool,
      by_packages TYPE abap_bool,
      setup       TYPE zif_ccr_series_rules=>series_setup,
      packages    TYPE package_range,
    END OF stored_series.

  TYPES:
    "! A run the runner started: the job that schedules it, the title of its runs and the time
    "! of the start (UTC), after which its result appears
    BEGIN OF started_run,
      series     TYPE zif_ccr_series_rules=>series_name,
      title      TYPE zif_ccr_series_rules=>run_title,
      job_name   TYPE job_name,
      job_count  TYPE job_count,
      started_at TYPE timestamp,
    END OF started_run.

  TYPES:
    "! The state of a started run. RESULT_ID is the run to assess once the state is COMPLETE;
    "! REASON says why when the state is FAILED.
    BEGIN OF run_status,
      state     TYPE run_state_code,
      result_id TYPE satc_d_result_id,
      reason    TYPE string,
    END OF run_status.

  CONSTANTS: BEGIN OF run_state,
               "! The job that schedules the run has not finished, or ATC has not stored a result yet
               waiting  TYPE run_state_code VALUE 'WAITING',
               "! ATC has stored a result that is not complete yet
               running  TYPE run_state_code VALUE 'RUNNING',
               complete TYPE run_state_code VALUE 'COMPLETE',
               "! A job of the run was cancelled
               failed   TYPE run_state_code VALUE 'FAILED',
             END OF run_state.

  "! What the user may start, as the scheduling of ATC asks it (the run access control of ATC).
  "!
  "! @parameter result | Central and team run; both false when the user may start neither
  METHODS may_schedule
    RETURNING VALUE(result) TYPE permissions.

  "! The stored series of a name.
  "!
  "! @parameter name               | Name of the series
  "! @parameter result             | FOUND is false when there is none
  "! @raising   zcx_ccr_run_failure | The series exists but cannot be read
  METHODS series_of
    IMPORTING name          TYPE zif_ccr_series_rules=>series_name
    RETURNING VALUE(result) TYPE stored_series
    RAISING   zcx_ccr_run_failure.

  "! Stores the series with the packages and the check variant, Consider Baseline off, and starts
  "! it at once in a background job, as a central run when CENTRAL is set, else as a team run.
  "! The results keep the life span ATC gives them by default; they do not become the active
  "! result of the developers.
  "!
  "! @parameter name               | Name of the series
  "! @parameter setup              | Check variant and packages, each package by itself
  "! @parameter central            | Central run (needs the permission for it)
  "! @parameter result             | The started run, for STATUS_OF
  "! @raising   zcx_ccr_run_failure | The series cannot be stored or the job cannot be started
  METHODS start
    IMPORTING name          TYPE zif_ccr_series_rules=>series_name
              setup         TYPE zif_ccr_series_rules=>series_setup
              central       TYPE abap_bool
    RETURNING VALUE(result) TYPE started_run
    RAISING   zcx_ccr_run_failure.

  "! The state of a run that START started.
  "!
  "! @parameter run    | As START returned it
  "! @parameter result | The state, with the run to assess once it is complete
  METHODS status_of
    IMPORTING run           TYPE started_run
    RETURNING VALUE(result) TYPE run_status.

ENDINTERFACE.
