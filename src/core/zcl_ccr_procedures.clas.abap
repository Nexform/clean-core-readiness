"! <p class="shorttext synchronized" lang="EN">Procedure of a finding and whether it ran</p>
"! Reads the procedure of a finding from the source of its include and joins it with the usage
"! data per procedure. Confirmed on SAP S/4HANA 2025 (probes 1.6, 1.7): SUSG names a method
"! with CLASSNAME = the class (global or local) and SUB_NAME = the method, an interface method
"! as INTERFACE~METHOD.
CLASS zcl_ccr_procedures DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES zif_ccr_procedures.

  PRIVATE SECTION.
    "! The first characters of a class include are the class, padded with = to this length
    CONSTANTS padded_length TYPE i VALUE 30.
    "! Suffix of the include of a method of a global class
    CONSTANTS method_include TYPE string VALUE `^CM[0-9A-Z]{3}$`.

    "! First word and second word of a statement line, in upper case without the period;
    "! empty for a comment line.
    TYPES: BEGIN OF statement_start,
             keyword TYPE string,
             operand TYPE string,
           END OF statement_start.

    METHODS start_of
      IMPORTING source_line   TYPE string
      RETURNING VALUE(result) TYPE statement_start.

    "! The class of a method at a line: the CLASS ... IMPLEMENTATION before it, else the
    "! global class of the include.
    METHODS class_at
      IMPORTING source        TYPE zif_ccr_procedures=>source_lines
                line          TYPE i
                include       TYPE zif_ccr_procedures=>include_name
      RETURNING VALUE(result) TYPE zif_ccr_procedures=>class_name.

    METHODS global_class_of
      IMPORTING include       TYPE zif_ccr_procedures=>include_name
      RETURNING VALUE(result) TYPE zif_ccr_procedures=>class_name.

ENDCLASS.


CLASS zcl_ccr_procedures IMPLEMENTATION.

  METHOD zif_ccr_procedures~procedure_at.
    DATA(index) = nmin( val1 = line
                        val2 = lines( source ) ).
    WHILE index > 0.
      DATA(start) = start_of( source[ index ] ).
      CASE start-keyword.
        WHEN `ENDMETHOD` OR `ENDFORM` OR `ENDFUNCTION` OR `ENDMODULE` OR `MODULE`.
          " the line lies after a procedure, or in a dialog module
          RETURN.
        WHEN `METHOD`.
          result = VALUE #( class_name = class_at( source  = source
                                                   line    = index
                                                   include = include )
                            name       = start-operand ).
          RETURN.
        WHEN `FORM` OR `FUNCTION`.
          result-name = start-operand.
          RETURN.
      ENDCASE.
      index -= 1.
    ENDWHILE.
  ENDMETHOD.


  METHOD zif_ccr_procedures~run_of.
    IF procedure IS INITIAL.
      RETURN.
    ENDIF.
    result-ran = zif_ccr_procedures=>ran_state-no.
    LOOP AT usages REFERENCE INTO DATA(usage)
         WHERE name = procedure-name.
      IF procedure-class_name IS INITIAL OR usage->class_name = procedure-class_name.
        result-ran = zif_ccr_procedures=>ran_state-yes.
        result-executions += usage->executions.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.


  METHOD start_of.
    DATA(text) = to_upper( condense( source_line ) ).
    IF text IS INITIAL OR source_line CP '#**'.
      RETURN.
    ENDIF.
    SPLIT text AT ` ` INTO result-keyword DATA(operand) DATA(rest) ##NEEDED.
    result-keyword = replace( val  = result-keyword
                              sub  = `.`
                              with = `` ).
    result-operand = replace( val  = operand
                              sub  = `.`
                              with = `` ).
  ENDMETHOD.


  METHOD class_at.
    DATA(index) = line - 1.
    WHILE index > 0.
      DATA(start) = start_of( source[ index ] ).
      IF start-keyword = `ENDCLASS`.
        EXIT.
      ELSEIF start-keyword = `CLASS` AND source[ index ] CS ` IMPLEMENTATION`.
        result = start-operand.
        RETURN.
      ENDIF.
      index -= 1.
    ENDWHILE.
    result = global_class_of( include ).
  ENDMETHOD.


  METHOD global_class_of.
    DATA(name) = CONV string( include ).
    IF strlen( name ) <= padded_length.
      RETURN.
    ENDIF.
    DATA(suffix) = substring( val = name
                              off = padded_length ).
    FIND PCRE method_include IN suffix.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    result = replace( val  = substring( val = name
                                        len = padded_length )
                      pcre = `=+$`
                      with = `` ).
  ENDMETHOD.

ENDCLASS.
