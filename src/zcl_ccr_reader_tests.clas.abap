"! <p class="shorttext synchronized" lang="EN">Tests of the readers on SQL test doubles</p>
"! Holds no code of its own. Its local test classes run the two readers of the tool against
"! test doubles of the SAP tables they read (CL_OSQL_TEST_ENVIRONMENT), so the tests need no
"! data of the system and change none. They are kept apart from the readers: a test that does
"! not activate on a release must not keep a reader from activating.
CLASS zcl_ccr_reader_tests DEFINITION
  PUBLIC
  FINAL
  CREATE PRIVATE.

ENDCLASS.


CLASS zcl_ccr_reader_tests IMPLEMENTATION.
ENDCLASS.
