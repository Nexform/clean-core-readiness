"! <p class="shorttext synchronized" lang="EN">What a CDS DDL source defines and uses</p>
"! Word by word, without a parser: in the DDL sources that probe 1.9 read, every mention of an
"! entity followed one of ten words.
CLASS zcl_ccr_ddl_scan DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES zif_ccr_ddl_scan.

    "! Sets the words that stand between a keyword and a name.
    METHODS constructor.

  PRIVATE SECTION.
    "! Words between DEFINE and the name of the entity
    DATA definition_words TYPE string_table.
    "! Words between TO or OF and the target of an association or composition
    DATA cardinality_words TYPE string_table.

    "! The words of the source in upper case, without comments, text literals and punctuation.
    METHODS words_of
      IMPORTING source        TYPE string
      RETURNING VALUE(result) TYPE string_table.

    "! How the word at a position uses the name after it; initial when it is no such word.
    METHODS use_at
      IMPORTING words         TYPE string_table
                position      TYPE i
      RETURNING VALUE(result) TYPE zif_ccr_ddl_scan=>use_kind.

    "! The first word after a position that is not one of the skipped words.
    METHODS name_after
      IMPORTING words         TYPE string_table
                position      TYPE i
                skipped       TYPE string_table
      RETURNING VALUE(result) TYPE string.

ENDCLASS.


CLASS zcl_ccr_ddl_scan IMPLEMENTATION.

  METHOD constructor.
    definition_words = VALUE #( ( `ROOT` ) ( `VIEW` ) ( `ENTITY` ) ( `TABLE` ) ( `FUNCTION` ) ( `CUSTOM` )
                                ( `ABSTRACT` ) ( `HIERARCHY` ) ( `TRANSIENT` ) ( `EXTERNAL` ) ).
    " association [1] to X, association of many to one X, association to parent X,
    " composition [0..*] of X, composition of exact one to many X,
    " redirected to composition child X
    cardinality_words = VALUE #( ( `EXACT` ) ( `ONE` ) ( `MANY` ) ( `TO` ) ( `PARENT` ) ( `COMPOSITION` )
                                 ( `CHILD` ) ).
  ENDMETHOD.


  METHOD zif_ccr_ddl_scan~content_of.
    DATA(words) = words_of( source ).
    LOOP AT words REFERENCE INTO DATA(word).
      DATA(position) = sy-tabix.
      IF word->* = `DEFINE`.
        IF result-entity IS INITIAL.
          result-entity = name_after( words    = words
                                      position = position
                                      skipped  = definition_words ).
        ENDIF.
        CONTINUE.
      ENDIF.
      DATA(use) = use_at( words    = words
                          position = position ).
      IF use IS INITIAL.
        CONTINUE.
      ENDIF.
      DATA(name) = name_after( words    = words
                               position = position
                               skipped  = cardinality_words ).
      IF name IS NOT INITIAL.
        INSERT VALUE #( name = name
                        kind = use ) INTO TABLE result-uses.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.


  METHOD words_of.
    " comments and text literals first, in one pass from left to right: each can hold the
    " start of the other ("// don't", 'http://...')
    DATA(code) = replace( val  = source
                          pcre = `/\*[\s\S]*?\*/|//[^\n]*|--[^\n]*|'[^']*'`
                          with = ` `
                          occ  = 0 ).
    " a name can have a namespace: /ACME/I_ORDER
    code = replace( val  = code
                    pcre = `[^A-Za-z0-9_/$]+`
                    with = ` `
                    occ  = 0 ).
    SPLIT condense( to_upper( code ) ) AT ` ` INTO TABLE result.
  ENDMETHOD.


  METHOD use_at.
    DATA(word) = words[ position ].
    DATA(previous) = COND string( WHEN position > 1 THEN words[ position - 1 ] ).
    result = COND #(
      WHEN word = `FROM` OR word = `JOIN` OR word = `SOURCE` THEN zif_ccr_ddl_scan=>kind-selection
      " ON alone starts a join condition
      WHEN word = `ON` AND previous = `PROJECTION` THEN zif_ccr_ddl_scan=>kind-selection
      WHEN word = `TO` OR word = `OF` THEN zif_ccr_ddl_scan=>kind-association
      " implemented by method CLASS=>METHOD
      WHEN word = `METHOD` AND previous = `BY` THEN zif_ccr_ddl_scan=>kind-method ).
  ENDMETHOD.


  METHOD name_after.
    LOOP AT words REFERENCE INTO DATA(word) FROM position + 1.
      IF NOT line_exists( skipped[ table_line = word->* ] ).
        result = word->*.
        RETURN.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
