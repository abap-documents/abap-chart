"! <p class="shorttext synchronized">chart - numbers</p>
"! A number as text, the way the caller asks for it: decimals, decimal and
"! group separator, prefix and suffix (zabapdoc_cl_adoc_chart=>ty_s_format).
"! No setting of the system is read - the separators come from the caller,
"! a dot and none by default.
CLASS zabapdoc_cl_adoc_chart_format DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    "! The most decimals a number is written with
    CONSTANTS max_decimals TYPE i VALUE 9.

    "! The size from which on a number is too large to be written: 10^21
    CONSTANTS limit TYPE f VALUE '1E21'.

    "! A number as text: the sign, the prefix, the digits with their
    "! separators, the suffix - -1.234,50 EUR. Rounded half away from
    "! zero; a number that rounds to zero has no sign
    "! @parameter val      | the number, less than 10^21 in size
    "! @parameter format   | how it is written
    "! @parameter decimals | the decimals when the format has none fixed -
    "!                       those of an axis; -1: at most 2, without
    "!                       trailing zeros
    "! @raising zabapdoc_cx_adoc_chart_error | the number is too large
    CLASS-METHODS number
      IMPORTING
        val           TYPE f
        format        TYPE zabapdoc_cl_adoc_chart=>ty_s_format OPTIONAL
        decimals      TYPE i DEFAULT -1
      RETURNING
        VALUE(result) TYPE string.

    "! The decimals a step of an axis needs to be written exactly: 0 for
    "! 20, 1 for 0.5, 3 for 0.025; at most max_decimals
    CLASS-METHODS tick_decimals
      IMPORTING
        step          TYPE f
      RETURNING
        VALUE(result) TYPE i.

  PROTECTED SECTION.

  PRIVATE SECTION.

ENDCLASS.


CLASS zabapdoc_cl_adoc_chart_format IMPLEMENTATION.

  METHOD number.

    DATA lv_abs    TYPE f.
    DATA lv_whole  TYPE p LENGTH 16 DECIMALS 0.
    DATA lv_rest   TYPE p LENGTH 16 DECIMALS 9.
    DATA lv_factor TYPE p LENGTH 16 DECIMALS 0 VALUE 1.
    DATA lv_scaled TYPE p LENGTH 16 DECIMALS 0.
    DATA lv_part   TYPE string.

    DATA lv_trim LIKE abap_false.
    DATA lv_decimals TYPE i.
    DATA lv_digits TYPE string.
      DATA lv_grouped TYPE string.
      DATA temp16 TYPE string.
    lv_trim = abap_false.
    lv_decimals = 2.
    IF format-fixed = abap_true.
      lv_decimals = format-decimals.
    ELSEIF decimals >= 0.
      lv_decimals = decimals.
    ELSE.
      lv_trim = abap_true.
    ENDIF.
    lv_decimals = nmax( val1 = 0
                        val2 = nmin( val1 = max_decimals
                                     val2 = lv_decimals ) ).

    lv_abs = abs( val ).
    IF lv_abs >= limit.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_chart_error
        EXPORTING
          val = |Number too large to be written: { val }|.
    ENDIF.

    " the whole part and the decimals apart, each a whole number - the
    " decimals of 1234.5 with 2 decimals are 50 - rounded half away from
    " zero by the assignment, after a first rounding at the ninth decimal
    lv_whole = trunc( lv_abs ).
    lv_rest = lv_abs - lv_whole.
    DO lv_decimals TIMES.
      lv_factor = lv_factor * 10.
    ENDDO.
    lv_scaled = lv_rest * lv_factor.
    IF lv_scaled >= lv_factor.
      lv_whole = lv_whole + 1.
      lv_scaled = 0.
    ENDIF.

    lv_digits = |{ lv_whole }|.
    IF lv_decimals > 0.
      lv_part = |{ lv_scaled }|.
      WHILE strlen( lv_part ) < lv_decimals.
        lv_part = |0{ lv_part }|.
      ENDWHILE.
    ENDIF.
    IF lv_trim = abap_true.
      WHILE lv_part IS NOT INITIAL AND substring( val = lv_part
                                                  off = strlen( lv_part ) - 1 ) = `0`.
        lv_part = substring( val = lv_part
                             len = strlen( lv_part ) - 1 ).
      ENDWHILE.
    ENDIF.

    " the groups of thousands, from the right
    IF format-group IS NOT INITIAL.
      lv_grouped = ``.
      WHILE strlen( lv_digits ) > 3.
        lv_grouped = format-group && substring( val = lv_digits
                                                off = strlen( lv_digits ) - 3 ) && lv_grouped.
        lv_digits = substring( val = lv_digits
                               len = strlen( lv_digits ) - 3 ).
      ENDWHILE.
      lv_digits = lv_digits && lv_grouped.
    ENDIF.

    result = format-prefix && lv_digits.
    IF lv_part IS NOT INITIAL.
      IF format-decimal IS INITIAL.
        temp16 = `.`.
      ELSE.
        temp16 = format-decimal.
      ENDIF.
      result = result && temp16 && lv_part.
    ENDIF.
    result = result && format-suffix.
    IF val < 0 AND ( lv_whole > 0 OR lv_scaled > 0 ).
      result = |-{ result }|.
    ENDIF.

  ENDMETHOD.

  METHOD tick_decimals.

    DATA lv_scaled TYPE f.

    lv_scaled = abs( step ).
    IF lv_scaled = 0.
      RETURN.
    ENDIF.
    WHILE result < max_decimals.
      " a whole number, within what a float carries
      IF abs( lv_scaled - trunc( lv_scaled + '0.5' ) ) <= lv_scaled / 1000000.
        RETURN.
      ENDIF.
      lv_scaled = lv_scaled * 10.
      result = result + 1.
    ENDWHILE.

  ENDMETHOD.

ENDCLASS.
