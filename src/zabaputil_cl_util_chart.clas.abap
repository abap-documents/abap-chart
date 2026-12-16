"! <p class="shorttext synchronized">chart - charts as SVG</p>
"! The facade of the chart classes. Nothing is built yet: the methods
"! svg( ), draw( ) and read( ) and the types of the configuration follow.
CLASS zabaputil_cl_util_chart DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    "! The name of the package, for a caller that asks what is installed
    CONSTANTS product TYPE string VALUE `abap-chart`.

    TYPES:
      "! How a number is written - on an axis, in a label, in the legend
      BEGIN OF ty_s_format,
        "! the number of decimals when fixed is set, 0 to 9
        decimals TYPE i,
        "! always the decimals above; else an axis takes those its step
        "! needs, a value at most 2 without trailing zeros
        fixed    TYPE abap_bool,
        "! the decimal separator; empty: a dot
        decimal  TYPE string,
        "! the separator between thousands; empty: none
        group    TYPE string,
        "! before the number, after its sign: $
        prefix   TYPE string,
        "! after the number: ` EUR`, ` %`
        suffix   TYPE string,
      END OF ty_s_format.

ENDCLASS.


CLASS zabaputil_cl_util_chart IMPLEMENTATION.
ENDCLASS.
