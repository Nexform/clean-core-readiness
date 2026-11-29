"! <p class="shorttext synchronized" lang="EN">Compares the clean core findings of two ATC runs</p>
"! Progress between two ATC runs of the same objects: per object the level then and now, the
"! findings that are new and those that are fixed.
INTERFACE zif_ccr_comparison PUBLIC.

  "! How the level of an object changed: one of the values of CHANGE
  TYPES change_code TYPE c LENGTH 8.

  "! One object in both runs. Findings are matched by check and message code, not by line:
  "! a finding that moved with the code is neither new nor fixed.
  TYPES: BEGIN OF object_change,
           object_type    TYPE zif_ccr_level_rules=>object_type,
           object_name    TYPE zif_ccr_level_rules=>object_name,
           previous_level TYPE zif_ccr_level_rules=>clean_core_level,
           findings_new   TYPE i,
           findings_fixed TYPE i,
           change         TYPE change_code,
         END OF object_change.
  "! One row per object
  TYPES object_changes TYPE SORTED TABLE OF object_change WITH UNIQUE KEY object_type object_name.

  "! BETTER: the level is better than before; WORSE: worse; SAME: unchanged
  CONSTANTS: BEGIN OF change,
               better TYPE change_code VALUE 'BETTER',
               worse  TYPE change_code VALUE 'WORSE',
               same   TYPE change_code VALUE 'SAME',
             END OF change.

  "! Compares the clean core findings of the objects in two runs.
  "!
  "! @parameter current  | Objects with their level in the current run
  "! @parameter previous | The same objects with their level in the previous run
  "! @parameter current_findings  | Findings of the current run, of all checks
  "! @parameter previous_findings | Findings of the previous run, of all checks
  "! @parameter result   | One row per object of CURRENT; an object missing in PREVIOUS counts
  "!                       as level A without findings then
  METHODS compare
    IMPORTING current           TYPE zif_ccr_classifier=>object_levels
              previous          TYPE zif_ccr_classifier=>object_levels
              current_findings  TYPE zif_ccr_level_rules=>findings
              previous_findings TYPE zif_ccr_level_rules=>findings
    RETURNING VALUE(result)     TYPE object_changes.

ENDINTERFACE.
