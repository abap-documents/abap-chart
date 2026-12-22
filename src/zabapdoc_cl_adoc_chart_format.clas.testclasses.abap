CLASS ltcl_format DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS zero FOR TESTING.
    METHODS automatic FOR TESTING.
    METHODS fixed FOR TESTING.
    METHODS axis_decimals FOR TESTING.
    METHODS negative FOR TESTING.
    METHODS rounding FOR TESTING.
    METHODS groups FOR TESTING.
    METHODS prefix_suffix FOR TESTING.
    METHODS large FOR TESTING.
    METHODS small FOR TESTING.
    METHODS too_large FOR TESTING.
    METHODS tick_decimals FOR TESTING.

ENDCLASS.


CLASS ltcl_format IMPLEMENTATION.

  METHOD zero.
    DATA temp1 TYPE zabapdoc_cl_adoc_chart=>ty_s_format.

    cl_abap_unit_assert=>assert_equals( exp = `0`
                                        act = zabapdoc_cl_adoc_chart_format=>number( 0 ) ).
    CLEAR temp1.
    temp1-fixed = abap_true.
    temp1-decimals = 2.
    cl_abap_unit_assert=>assert_equals( exp = `0.00`
                                        act = zabapdoc_cl_adoc_chart_format=>number(
                                                  val    = 0
                                                  format = temp1 ) ).

  ENDMETHOD.

  METHOD automatic.
    DATA temp2 TYPE f.

    " at most 2 decimals, no trailing zeros
    cl_abap_unit_assert=>assert_equals( exp = `1.5`
                                        act = zabapdoc_cl_adoc_chart_format=>number( '1.5' ) ).
    cl_abap_unit_assert=>assert_equals( exp = `2`
                                        act = zabapdoc_cl_adoc_chart_format=>number( '2.001' ) ).
    temp2 = 1.
    cl_abap_unit_assert=>assert_equals( exp = `0.33`
                                        act = zabapdoc_cl_adoc_chart_format=>number( temp2 / 3 ) ).

  ENDMETHOD.

  METHOD fixed.

    DATA temp3 TYPE zabapdoc_cl_adoc_chart=>ty_s_format.
    DATA temp4 TYPE zabapdoc_cl_adoc_chart=>ty_s_format.
    DATA temp5 TYPE zabapdoc_cl_adoc_chart=>ty_s_format.
    CLEAR temp3.
    temp3-fixed = abap_true.
    temp3-decimals = 3.
    cl_abap_unit_assert=>assert_equals( exp = `1.500`
                                        act = zabapdoc_cl_adoc_chart_format=>number(
                                                  val    = '1.5'
                                                  format = temp3 ) ).
    CLEAR temp4.
    temp4-fixed = abap_true.
    cl_abap_unit_assert=>assert_equals( exp = `1235`
                                        act = zabapdoc_cl_adoc_chart_format=>number(
                                                  val    = '1234.5'
                                                  format = temp4 ) ).
    " the format wins over the decimals of an axis
    CLEAR temp5.
    temp5-fixed = abap_true.
    temp5-decimals = 1.
    cl_abap_unit_assert=>assert_equals( exp = `20.0`
                                        act = zabapdoc_cl_adoc_chart_format=>number(
                                                  val      = 20
                                                  format   = temp5
                                                  decimals = 0 ) ).

  ENDMETHOD.

  METHOD axis_decimals.

    " every tick of an axis with the decimals of its step
    cl_abap_unit_assert=>assert_equals( exp = `0.50`
                                        act = zabapdoc_cl_adoc_chart_format=>number( val      = '0.5'
                                                                                      decimals = 2 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `20`
                                        act = zabapdoc_cl_adoc_chart_format=>number( val      = 20
                                                                                      decimals = 0 ) ).

  ENDMETHOD.

  METHOD negative.

    DATA temp6 TYPE zabapdoc_cl_adoc_chart=>ty_s_format.
    CLEAR temp6.
    temp6-fixed = abap_true.
    temp6-decimals = 2.
    temp6-decimal = `,`.
    temp6-group = `.`.
    cl_abap_unit_assert=>assert_equals( exp = `-1.234,50`
                                        act = zabapdoc_cl_adoc_chart_format=>number(
                                                  val    = '-1234.5'
                                                  format = temp6 ) ).
    " what rounds to zero has no sign
    cl_abap_unit_assert=>assert_equals( exp = `0`
                                        act = zabapdoc_cl_adoc_chart_format=>number( '-0.001' ) ).

  ENDMETHOD.

  METHOD rounding.

    " half away from zero
    cl_abap_unit_assert=>assert_equals( exp = `3`
                                        act = zabapdoc_cl_adoc_chart_format=>number( val      = '2.5'
                                                                                      decimals = 0 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `-3`
                                        act = zabapdoc_cl_adoc_chart_format=>number( val      = '-2.5'
                                                                                      decimals = 0 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `0.13`
                                        act = zabapdoc_cl_adoc_chart_format=>number( '0.125' ) ).
    cl_abap_unit_assert=>assert_equals( exp = `1.01`
                                        act = zabapdoc_cl_adoc_chart_format=>number( '1.005' ) ).

  ENDMETHOD.

  METHOD groups.

    DATA temp7 TYPE zabapdoc_cl_adoc_chart=>ty_s_format.
    DATA temp8 TYPE zabapdoc_cl_adoc_chart=>ty_s_format.
    DATA temp9 TYPE zabapdoc_cl_adoc_chart=>ty_s_format.
    DATA temp10 TYPE zabapdoc_cl_adoc_chart=>ty_s_format.
    CLEAR temp7.
    temp7-group = `,`.
    cl_abap_unit_assert=>assert_equals( exp = `1,234,567`
                                        act = zabapdoc_cl_adoc_chart_format=>number(
                                                  val    = 1234567
                                                  format = temp7 ) ).
    CLEAR temp8.
    temp8-group = `,`.
    cl_abap_unit_assert=>assert_equals( exp = `999`
                                        act = zabapdoc_cl_adoc_chart_format=>number(
                                                  val    = 999
                                                  format = temp8 ) ).
    CLEAR temp9.
    temp9-group = ` `.
    cl_abap_unit_assert=>assert_equals( exp = `1 000`
                                        act = zabapdoc_cl_adoc_chart_format=>number(
                                                  val    = 1000
                                                  format = temp9 ) ).
    CLEAR temp10.
    temp10-group = `'`.
    cl_abap_unit_assert=>assert_equals( exp = `-12'500'000.5`
                                        act = zabapdoc_cl_adoc_chart_format=>number(
                                                  val    = '-12500000.5'
                                                  format = temp10 ) ).

  ENDMETHOD.

  METHOD prefix_suffix.

    DATA temp11 TYPE zabapdoc_cl_adoc_chart=>ty_s_format.
    DATA temp12 TYPE zabapdoc_cl_adoc_chart=>ty_s_format.
    DATA temp13 TYPE zabapdoc_cl_adoc_chart=>ty_s_format.
    CLEAR temp11.
    temp11-prefix = `$`.
    cl_abap_unit_assert=>assert_equals( exp = `-$5`
                                        act = zabapdoc_cl_adoc_chart_format=>number(
                                                  val    = -5
                                                  format = temp11 ) ).
    CLEAR temp12.
    temp12-suffix = ` %`.
    cl_abap_unit_assert=>assert_equals( exp = `42 %`
                                        act = zabapdoc_cl_adoc_chart_format=>number(
                                                  val    = 42
                                                  format = temp12 ) ).
    CLEAR temp13.
    temp13-fixed = abap_true.
    temp13-decimals = 2.
    temp13-decimal = `,`.
    temp13-group = `.`.
    temp13-suffix = ` EUR`.
    cl_abap_unit_assert=>assert_equals( exp = `1.200,00 EUR`
                                        act = zabapdoc_cl_adoc_chart_format=>number(
                                                  val    = 1200
                                                  format = temp13 ) ).

  ENDMETHOD.

  METHOD large.
    DATA temp14 TYPE zabapdoc_cl_adoc_chart=>ty_s_format.

    cl_abap_unit_assert=>assert_equals( exp = `1000000000000000`
                                        act = zabapdoc_cl_adoc_chart_format=>number( 1000000000000000 ) ).
    CLEAR temp14.
    temp14-group = `.`.
    cl_abap_unit_assert=>assert_equals( exp = `1.000.000.000.000.000`
                                        act = zabapdoc_cl_adoc_chart_format=>number(
                                                  val    = 1000000000000000
                                                  format = temp14 ) ).

  ENDMETHOD.

  METHOD small.

    cl_abap_unit_assert=>assert_equals( exp = `0.000001`
                                        act = zabapdoc_cl_adoc_chart_format=>number( val      = '0.000001'
                                                                                      decimals = 6 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `-0.000025`
                                        act = zabapdoc_cl_adoc_chart_format=>number( val      = '-0.000025'
                                                                                      decimals = 6 ) ).
    " too small for 2 decimals
    cl_abap_unit_assert=>assert_equals( exp = `0`
                                        act = zabapdoc_cl_adoc_chart_format=>number( '0.000001' ) ).

  ENDMETHOD.

  METHOD too_large.
        DATA lx_error TYPE REF TO zabapdoc_cx_adoc_chart_error.

    TRY.
        zabapdoc_cl_adoc_chart_format=>number( val      = '1E25'
                                                decimals = 0 ).
        cl_abap_unit_assert=>fail( `no exception` ).
      CATCH zabapdoc_cx_adoc_chart_error INTO lx_error.
        cl_abap_unit_assert=>assert_char_cp( exp = `Number too large*`
                                             act = lx_error->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD tick_decimals.
    DATA temp15 TYPE f.

    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = zabapdoc_cl_adoc_chart_format=>tick_decimals( 20 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = zabapdoc_cl_adoc_chart_format=>tick_decimals( 200000000000 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = zabapdoc_cl_adoc_chart_format=>tick_decimals( '0.5' ) ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = zabapdoc_cl_adoc_chart_format=>tick_decimals( '0.025' ) ).
    temp15 = 1.
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = zabapdoc_cl_adoc_chart_format=>tick_decimals( temp15 / 10 * 3 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 5
                                        act = zabapdoc_cl_adoc_chart_format=>tick_decimals( '0.00001' ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = zabapdoc_cl_adoc_chart_format=>tick_decimals( 0 ) ).

  ENDMETHOD.

ENDCLASS.
