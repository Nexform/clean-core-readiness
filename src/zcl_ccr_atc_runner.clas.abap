"! <p class="shorttext synchronized" lang="EN">Starts the ATC run series of the assessment</p>
"! Adapter of ZIF_CCR_ATC_RUNNER. It does what SAP's own code does (function modules
"! /SDF/CCA_CREATE_ATC_SERIE and /SDF/CCA_SCHEDULE_ATC_RUN of ST-PI, Z_CCR_PROBE_RUN 1.1 and
"! 1.2): a series configuration with a package query (CL_SATC_CI_CFG_SERIES_PKG_SLCT), stored
"! in the series repository (CL_SATC_CI_CFG_SERIES_RPSTRY, table SATC_CI_CFG_SRIE), and the
"! scheduling report SATC_CI_CFG_SERIES_SCHEDULE in a background job. That report builds the
"! ATC project and starts it in a second job, ATC:<run title>. The series classes are not a
"! released API: the behavior of the series is set by name, as SAP's code does, so that a
"! setting a release does not have ends in a message, not in a short dump.
CLASS zcl_ccr_atc_runner DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES zif_ccr_atc_runner.

    "! The runner with the rules of the series
    METHODS constructor.

  PRIVATE SECTION.
    CONSTANTS schedule_report TYPE c LENGTH 30 VALUE 'SATC_CI_CFG_SERIES_SCHEDULE'.
    "! Job status in TBTCO: cancelled
    CONSTANTS job_cancelled TYPE c LENGTH 1 VALUE 'A'.
    "! Exemptions in the code: the value transaction ATC stores for a new series (probe 1.2)
    CONSTANTS code_based_exemptions TYPE c LENGTH 2 VALUE 'SP'.

    DATA rules TYPE REF TO zif_ccr_series_rules.

    "! The series repository as transaction ATC uses it: owner ATC. Without an owner the
    "! repository stores a new series with an empty owner, reads that as ATC later and then
    "! refuses to store the series again ("must not be changed").
    METHODS repository
      RETURNING VALUE(result) TYPE REF TO if_satc_ci_cfg_series_rpstry.

    "! Sets one setting of the behavior of a series, e.g. BASELINE-CONSIDER_BASELINE.
    "!
    "! @parameter series              | The series
    "! @parameter path                | Components below BEHAVIOR, separated by -
    "! @parameter value               | The value
    "! @raising   zcx_ccr_run_failure | This release has no such setting
    METHODS set_behavior
      IMPORTING series TYPE REF TO cl_satc_ci_cfg_series
                path   TYPE string
                value  TYPE simple
      RAISING   zcx_ccr_run_failure.

    "! Stores the series: a package query with the packages, each package by itself.
    METHODS store
      IMPORTING name  TYPE zif_ccr_series_rules=>series_name
                setup TYPE zif_ccr_series_rules=>series_setup
                title TYPE zif_ccr_series_rules=>run_title
      RAISING   zcx_ccr_run_failure.

    "! Starts the scheduling report for the series in a job that starts at once.
    METHODS schedule
      IMPORTING name          TYPE zif_ccr_series_rules=>series_name
                central       TYPE abap_bool
      RETURNING VALUE(result) TYPE zif_ccr_atc_runner=>started_run
      RAISING   zcx_ccr_run_failure.

    "! Whether the job of ATC for the run was cancelled: ATC:<run title>, cut to 32 characters,
    "! started after the start of the run.
    METHODS atc_job_cancelled
      IMPORTING run           TYPE zif_ccr_atc_runner=>started_run
      RETURNING VALUE(result) TYPE abap_bool.

    "! The text of the message the system raised last (SY-MSG...)
    METHODS last_message
      RETURNING VALUE(result) TYPE string.

ENDCLASS.


CLASS zcl_ccr_atc_runner IMPLEMENTATION.

  METHOD constructor.
    rules = NEW zcl_ccr_series_rules( ).
  ENDMETHOD.


  METHOD zif_ccr_atc_runner~may_schedule.
    " the checks of SATC_CI_CFG_SERIES_SCHEDULE at its start (probe 1.2)
    DATA(control) = cl_satc_access_control_factory=>get_run_access_control( ).
    TRY.
        control->schedule_central_run( ).
        result-central = abap_true.
      CATCH cx_satc_root ##NO_HANDLER.
        " not allowed: stays false
    ENDTRY.
    TRY.
        control->schedule_team_run( ).
        result-team = abap_true.
      CATCH cx_satc_root ##NO_HANDLER.
        " not allowed: stays false
    ENDTRY.
  ENDMETHOD.


  METHOD zif_ccr_atc_runner~series_of.
    SELECT SINGLE FROM satc_ci_cfg_srie FIELDS name
      WHERE name = @name
      INTO @DATA(stored_name).
    IF sy-subrc <> 0 OR stored_name IS INITIAL.
      RETURN.
    ENDIF.
    result-found = abap_true.

    DATA series TYPE REF TO cl_satc_ci_cfg_series.
    TRY.
        series = repository( )->read_series( name ).
      CATCH cx_satc_root INTO DATA(failure).
        RAISE EXCEPTION NEW zcx_ccr_run_failure( reason   = failure->get_text( )
                                                 previous = failure ).
    ENDTRY.

    result-setup-check_variant = series->check_variant.
    IF series IS INSTANCE OF cl_satc_ci_cfg_series_pkg_slct.
      result-by_packages = abap_true.
      DATA(query) = CAST cl_satc_ci_cfg_series_pkg_slct( series ).
      result-packages = CORRESPONDING #( query->range-package_name ).
      " a pattern counts as a name of its own: it differs from the single packages of a selection
      LOOP AT query->range-package_name ASSIGNING FIELD-SYMBOL(<option>).
        APPEND CONV zif_ccr_classifier=>package_name( <option>-low ) TO result-setup-packages.
      ENDLOOP.
    ENDIF.
  ENDMETHOD.


  METHOD zif_ccr_atc_runner~start.
    DATA(title) = rules->run_title_of( name ).
    store( name  = name
           setup = setup
           title = title ).
    result = schedule( name    = name
                       central = central ).
    result-title = title.
  ENDMETHOD.


  METHOD zif_ccr_atc_runner~status_of.
    " the result of the series that ATC stored after the start
    SELECT FROM satc_ac_resulth
      FIELDS display_id, is_complete
      WHERE run_series_name = @run-series
        AND scheduled_on_ts >= @run-started_at
      ORDER BY scheduled_on_ts DESCENDING
      INTO TABLE @DATA(results)
      UP TO 1 ROWS.
    IF results IS NOT INITIAL.
      DATA(newest) = results[ 1 ].
      result-result_id = newest-display_id.
      result-state     = COND #( WHEN newest-is_complete = abap_true
                                 THEN zif_ccr_atc_runner=>run_state-complete
                                 ELSE zif_ccr_atc_runner=>run_state-running ).
      RETURN.
    ENDIF.

    SELECT SINGLE FROM tbtco FIELDS status
      WHERE jobname = @run-job_name AND jobcount = @run-job_count
      INTO @DATA(status).
    IF sy-subrc = 0 AND status = job_cancelled.
      result-state  = zif_ccr_atc_runner=>run_state-failed.
      result-reason = |Job { run-job_name } was cancelled|.
      RETURN.
    ENDIF.
    IF atc_job_cancelled( run ) = abap_true.
      result-state  = zif_ccr_atc_runner=>run_state-failed.
      result-reason = |Job ATC:{ run-title } was cancelled|.
      RETURN.
    ENDIF.
    result-state = zif_ccr_atc_runner=>run_state-waiting.
  ENDMETHOD.


  METHOD repository.
    result = NEW cl_satc_ci_cfg_series_rpstry( i_client = if_satc_ci_cfg_series_rpstry=>co_client-atc ).
  ENDMETHOD.


  METHOD store.
    DATA(series) = NEW cl_satc_ci_cfg_series_pkg_slct( ).
    series->range-package_name = VALUE #( FOR package IN setup-packages
                                          ( sign = 'I' option = 'EQ' low = package ) ).
    series->check_variant = setup-check_variant.
    series->run_title     = title.

    " the settings transaction ATC stores for a new series (probe 1.2), with Consider Baseline
    " off: findings accepted in a baseline are counted too
    set_behavior( series = series path = `OWN_CODE-COLLECT_OBJECTS` value = abap_true ).
    set_behavior( series = series path = `OWN_CODE-ANALYZE` value = abap_true ).
    set_behavior( series = series path = `ENHANCED_CODE-COLLECT_OBJECTS` value = abap_true ).
    set_behavior( series = series path = `ENHANCED_CODE-ANALYZE` value = abap_true ).
    set_behavior( series = series path = `MODIFIED_CODE-ANALYZE` value = abap_true ).
    set_behavior( series = series path = `AUNIT_TEST_CODE-ANALYZE` value = abap_true ).
    set_behavior( series = series path = `ITEM_STATUS-UPDATE_NEW_FINDINGS` value = abap_true ).
    set_behavior( series = series path = `ITEM_STATUS-UPDATE_EXISTING_FINDINGS` value = abap_true ).
    set_behavior( series = series path = `CODE_BASED_EXEMPTIONS` value = code_based_exemptions ).
    set_behavior( series = series path = `BASELINE-CONSIDER_BASELINE` value = abap_false ).

    TRY.
        repository( )->store_series( i_series = series
                                     i_name   = name ).
      CATCH cx_satc_root INTO DATA(failure).
        RAISE EXCEPTION NEW zcx_ccr_run_failure( reason   = failure->get_text( )
                                                 previous = failure ).
    ENDTRY.
    " the job reads the series from the database
    COMMIT WORK AND WAIT.
  ENDMETHOD.


  METHOD set_behavior.
    DATA parts TYPE STANDARD TABLE OF string WITH EMPTY KEY.
    FIELD-SYMBOLS <setting> TYPE any.

    ASSIGN series->('BEHAVIOR') TO <setting>.
    IF sy-subrc <> 0.
      RAISE EXCEPTION NEW zcx_ccr_run_failure( reason = `The ATC run series of this release has no behavior` ).
    ENDIF.
    SPLIT path AT '-' INTO TABLE parts.
    LOOP AT parts INTO DATA(part).
      ASSIGN COMPONENT part OF STRUCTURE <setting> TO <setting>.
      IF sy-subrc <> 0.
        RAISE EXCEPTION NEW zcx_ccr_run_failure(
          reason = |The ATC run series of this release has no setting { path }| ).
      ENDIF.
    ENDLOOP.
    <setting> = value.
  ENDMETHOD.


  METHOD schedule.
    result-series   = name.
    result-job_name = |CCR_ATC_{ name }|.
    GET TIME STAMP FIELD result-started_at.

    CALL FUNCTION 'JOB_OPEN'
      EXPORTING
        jobname          = result-job_name
      IMPORTING
        jobcount         = result-job_count
      EXCEPTIONS
        cant_create_job  = 1
        invalid_job_data = 2
        jobname_missing  = 3
        OTHERS           = 4.
    IF sy-subrc <> 0.
      RAISE EXCEPTION NEW zcx_ccr_run_failure( reason = last_message( ) ).
    ENDIF.

    " as /SDF/CCA_SCHEDULE_ATC_RUN does; the life span of the results stays the default of ATC
    SUBMIT (schedule_report)
      WITH p_serie  = name
      WITH p_cntral = central
      WITH p_active = abap_false
      VIA JOB result-job_name NUMBER result-job_count
      AND RETURN.
    IF sy-subrc <> 0.
      RAISE EXCEPTION NEW zcx_ccr_run_failure(
        reason = |{ schedule_report } could not be put into job { result-job_name }| ).
    ENDIF.

    DATA released TYPE c LENGTH 1.
    CALL FUNCTION 'JOB_CLOSE'
      EXPORTING
        jobname          = result-job_name
        jobcount         = result-job_count
        strtimmed        = abap_true
      IMPORTING
        job_was_released = released
      EXCEPTIONS
        OTHERS           = 1.
    IF sy-subrc <> 0.
      RAISE EXCEPTION NEW zcx_ccr_run_failure( reason = last_message( ) ).
    ENDIF.
    IF released <> abap_true.
      " the job exists but waits: releasing a job needs authorization (S_BTCH_JOB)
      RAISE EXCEPTION NEW zcx_ccr_run_failure(
        reason = |Job { result-job_name } was created but not released: no authorization to release jobs| ).
    ENDIF.
  ENDMETHOD.


  METHOD atc_job_cancelled.
    DATA zone TYPE tznzone.
    DATA start_date TYPE d.
    DATA start_time TYPE t.

    " jobs keep the date and time of the system
    CALL FUNCTION 'GET_SYSTEM_TIMEZONE'
      IMPORTING
        timezone = zone
      EXCEPTIONS
        OTHERS   = 1.
    IF sy-subrc <> 0.
      zone = sy-zonlo.
    ENDIF.
    CONVERT TIME STAMP run-started_at TIME ZONE zone INTO DATE start_date TIME start_time.

    DATA(atc_job) = CONV zif_ccr_atc_runner=>job_name( |ATC:{ run-title }| ).
    SELECT FROM tbtco FIELDS strtdate, strttime
      WHERE jobname = @atc_job
        AND status  = @job_cancelled
        AND strtdate >= @start_date
      ORDER BY strtdate, strttime
      INTO TABLE @DATA(cancelled).
    LOOP AT cancelled TRANSPORTING NO FIELDS WHERE strtdate > start_date OR strttime >= start_time.
      result = abap_true.
      RETURN.
    ENDLOOP.
  ENDMETHOD.


  METHOD last_message.
    MESSAGE ID sy-msgid TYPE 'S' NUMBER sy-msgno
      WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4
      INTO result.
  ENDMETHOD.

ENDCLASS.
