# Stand-ins for SAP dictionary types

Only for the off-stack unit tests (`npm test`). abapGit does not read this folder: the
installation starts at `/src/`.

The reader interfaces `ZIF_CCR_ATC_READER` and `ZIF_CCR_USAGE_READER` name SAP dictionary
types (`SATC_D_RESULT_ID`, fields of `SATC_AC_RESULTH`, `SATC_AC_SYS`, `SYCM_CHLG_HEADER` and
`SUSG_ADMIN`, `TROBJTYPE`). The transpiler has no SAP system, so these files give it a type
for each name. In a system the real types apply.

| Stand-in | Confirmed by a probe | Placeholder |
|---|---|---|
| `SATC_D_RESULT_ID`, `SATC_AC_RESULTH-DISPLAY_ID` | RAW(16) | |
| `SUSG_ADMIN-USGID` | RAW(16) | |
| `SATC_AC_SYS-SYSTEM_ID` | CHAR(8) | |
| `TROBJTYPE` | CHAR(4), SAP standard | |
| Other fields of `SATC_AC_RESULTH`, `SUSG_ADMIN`, `SYCM_CHLG_HEADER` | | Length and type |

A placeholder is long enough for the test data and says nothing about the real field. Tests
must not depend on the length of a placeholder. The tables are structures here (`INTTAB`): no
test reads a database.

A new SAP type in a reader interface needs a file here, or the transpile step stops with an
unknown type.
