"! <p class="shorttext synchronized" lang="EN">Rules for the ATC run series the report starts</p>
"! Implements ZIF_CCR_SERIES_RULES: plain ABAP, no access to the system.
CLASS zcl_ccr_series_rules DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES zif_ccr_series_rules.

  PRIVATE SECTION.
    CONSTANTS allowed_signs TYPE string VALUE `ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_`.

    "! The text with only the signs a series name may have
    METHODS cleaned
      IMPORTING text          TYPE string
      RETURNING VALUE(result) TYPE string.

    "! The packages sorted, each once
    METHODS as_set
      IMPORTING packages      TYPE zif_ccr_series_rules=>package_names
      RETURNING VALUE(result) TYPE zif_ccr_series_rules=>package_names.

ENDCLASS.


CLASS zcl_ccr_series_rules IMPLEMENTATION.

  METHOD zif_ccr_series_rules~proposed_name.
    DATA parts TYPE STANDARD TABLE OF string WITH EMPTY KEY.

    " the last part with a sign left: /ACME/SALES_ORD* -> SALES_ORD, /ACME/* -> ACME
    DATA(text) = to_upper( condense( CONV string( first_package ) ) ).
    SPLIT text AT '/' INTO TABLE parts.
    DATA(last_part) = ``.
    LOOP AT parts INTO DATA(part).
      DATA(signs) = cleaned( part ).
      IF signs IS NOT INITIAL.
        last_part = signs.
      ENDIF.
    ENDLOOP.

    IF last_part IS INITIAL.
      result = `ZCCR`.
    ELSE.
      " the name has 16 characters: a longer text is cut
      result = zif_ccr_series_rules=>name_prefix && last_part.
    ENDIF.
  ENDMETHOD.


  METHOD zif_ccr_series_rules~name_problem_of.
    DATA(text) = condense( CONV string( name ) ).
    IF text IS INITIAL.
      result = zif_ccr_series_rules=>name_problem-empty.
    ELSEIF text(1) = '$'.
      result = zif_ccr_series_rules=>name_problem-reserved.
    ELSEIF text CN allowed_signs.
      result = zif_ccr_series_rules=>name_problem-chars.
    ENDIF.
  ENDMETHOD.


  METHOD zif_ccr_series_rules~change_of.
    IF found = abap_false.
      result = zif_ccr_series_rules=>change-new.
      RETURN.
    ENDIF.

    DATA(stored_packages) = as_set( stored-packages ).
    DATA(wanted_packages) = as_set( wanted-packages ).
    result = zif_ccr_series_rules=>change-same.
    IF stored-check_variant <> wanted-check_variant OR lines( stored_packages ) <> lines( wanted_packages ).
      result = zif_ccr_series_rules=>change-changed.
      RETURN.
    ENDIF.
    " both sorted and of the same length: compare row by row
    LOOP AT stored_packages INTO DATA(stored_package).
      DATA(wanted_package) = wanted_packages[ sy-tabix ].
      IF stored_package <> wanted_package.
        result = zif_ccr_series_rules=>change-changed.
        RETURN.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.


  METHOD zif_ccr_series_rules~run_title_of.
    result = |CCR { condense( CONV string( name ) ) }: &SYS&: &DOW&, CW&CW& &YEAR&|.
  ENDMETHOD.


  METHOD zif_ccr_series_rules~wait_limit.
    IF minutes <= 0.
      result = zif_ccr_series_rules=>wait_minutes-default.
    ELSEIF minutes > zif_ccr_series_rules=>wait_minutes-maximum.
      result = zif_ccr_series_rules=>wait_minutes-maximum.
    ELSE.
      result = minutes.
    ENDIF.
  ENDMETHOD.


  METHOD cleaned.
    DO strlen( text ) TIMES.
      DATA(sign) = substring( val = text off = sy-index - 1 len = 1 ).
      IF sign CO allowed_signs.
        result = result && sign.
      ENDIF.
    ENDDO.
  ENDMETHOD.


  METHOD as_set.
    " a sorted table with a unique key keeps each package once, in order
    DATA set TYPE SORTED TABLE OF zif_ccr_classifier=>package_name WITH UNIQUE KEY table_line.
    LOOP AT packages INTO DATA(package).
      INSERT package INTO TABLE set.
    ENDLOOP.
    result = set.
  ENDMETHOD.

ENDCLASS.
