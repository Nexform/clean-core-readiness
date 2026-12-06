"! <p class="shorttext synchronized" lang="EN">What a CDS DDL source defines and uses</p>
"! Reads the text of a DDL source: the entity it defines, the entities it reads and those it
"! only points to. Names are not checked against the system; the caller keeps those it knows.
INTERFACE zif_ccr_ddl_scan PUBLIC.

  TYPES use_kind TYPE c LENGTH 1.

  "! How a DDL source uses a name
  CONSTANTS: BEGIN OF kind,
               "! Data source: FROM, JOIN, PROJECTION ON, SOURCE of a hierarchy
               selection   TYPE use_kind VALUE 'S',
               "! Target of an association or composition, also of a redirection
               association TYPE use_kind VALUE 'A',
               "! Class of the method that implements a table function
               method      TYPE use_kind VALUE 'M',
             END OF kind.

  TYPES: BEGIN OF named_use,
           name TYPE zif_ccr_level_rules=>object_name,
           kind TYPE use_kind,
         END OF named_use.
  TYPES named_uses TYPE SORTED TABLE OF named_use WITH UNIQUE KEY name kind.

  TYPES: BEGIN OF ddl_content,
           "! The entity after DEFINE; empty for an extension
           entity TYPE zif_ccr_level_rules=>object_name,
           uses   TYPE named_uses,
         END OF ddl_content.

  "! Comments and text literals are left out. A name is the word after a keyword, so a word
  "! that is no entity can come back (a table, an alias): the caller drops what it does not
  "! know.
  "!
  "! @parameter source | The DDL source as one text
  "! @parameter result | Entity and uses, names in upper case
  METHODS content_of
    IMPORTING source        TYPE string
    RETURNING VALUE(result) TYPE ddl_content.

ENDINTERFACE.
