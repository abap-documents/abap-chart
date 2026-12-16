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

    cl_abap_unit_assert=>assert_equals( exp = `0`
                                        act = zabaputil_cl_util_chart_format=>number( 0 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `0.00`
                                        act = zabaputil_cl_util_chart_format=>number(
                                                  val    = 0
                                                  format = VALUE #( fixed = abap_true decimals = 2 ) ) ).

  ENDMETHOD.

  METHOD automatic.

    " at most 2 decimals, no trailing zeros
    cl_abap_unit_assert=>assert_equals( exp = `1.5`
                                        act = zabaputil_cl_util_chart_format=>number( '1.5' ) ).
    cl_abap_unit_assert=>assert_equals( exp = `2`
                                        act = zabaputil_cl_util_chart_format=>number( '2.001' ) ).
    cl_abap_unit_assert=>assert_equals( exp = `0.33`
                                        act = zabaputil_cl_util_chart_format=>number( CONV f( 1 ) / 3 ) ).

  ENDMETHOD.

  METHOD fixed.

    cl_abap_unit_assert=>assert_equals( exp = `1.500`
                                        act = zabaputil_cl_util_chart_format=>number(
                                                  val    = '1.5'
                                                  format = VALUE #( fixed = abap_true decimals = 3 ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = `1235`
                                        act = zabaputil_cl_util_chart_format=>number(
                                                  val    = '1234.5'
                                                  format = VALUE #( fixed = abap_true ) ) ).
    " the format wins over the decimals of an axis
    cl_abap_unit_assert=>assert_equals( exp = `20.0`
                                        act = zabaputil_cl_util_chart_format=>number(
                                                  val      = 20
                                                  format   = VALUE #( fixed = abap_true decimals = 1 )
                                                  decimals = 0 ) ).

  ENDMETHOD.

  METHOD axis_decimals.

    " every tick of an axis with the decimals of its step
    cl_abap_unit_assert=>assert_equals( exp = `0.50`
                                        act = zabaputil_cl_util_chart_format=>number( val      = '0.5'
                                                                                      decimals = 2 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `20`
                                        act = zabaputil_cl_util_chart_format=>number( val      = 20
                                                                                      decimals = 0 ) ).

  ENDMETHOD.

  METHOD negative.

    cl_abap_unit_assert=>assert_equals( exp = `-1.234,50`
                                        act = zabaputil_cl_util_chart_format=>number(
                                                  val    = '-1234.5'
                                                  format = VALUE #( fixed    = abap_true
                                                                    decimals = 2
                                                                    decimal  = `,`
                                                                    group    = `.` ) ) ).
    " what rounds to zero has no sign
    cl_abap_unit_assert=>assert_equals( exp = `0`
                                        act = zabaputil_cl_util_chart_format=>number( '-0.001' ) ).

  ENDMETHOD.

  METHOD rounding.

    " half away from zero
    cl_abap_unit_assert=>assert_equals( exp = `3`
                                        act = zabaputil_cl_util_chart_format=>number( val      = '2.5'
                                                                                      decimals = 0 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `-3`
                                        act = zabaputil_cl_util_chart_format=>number( val      = '-2.5'
                                                                                      decimals = 0 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `0.13`
                                        act = zabaputil_cl_util_chart_format=>number( '0.125' ) ).
    cl_abap_unit_assert=>assert_equals( exp = `1.01`
                                        act = zabaputil_cl_util_chart_format=>number( '1.005' ) ).

  ENDMETHOD.

  METHOD groups.

    cl_abap_unit_assert=>assert_equals( exp = `1,234,567`
                                        act = zabaputil_cl_util_chart_format=>number(
                                                  val    = 1234567
                                                  format = VALUE #( group = `,` ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = `999`
                                        act = zabaputil_cl_util_chart_format=>number(
                                                  val    = 999
                                                  format = VALUE #( group = `,` ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = `1 000`
                                        act = zabaputil_cl_util_chart_format=>number(
                                                  val    = 1000
                                                  format = VALUE #( group = ` ` ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = `-12'500'000.5`
                                        act = zabaputil_cl_util_chart_format=>number(
                                                  val    = '-12500000.5'
                                                  format = VALUE #( group = `'` ) ) ).

  ENDMETHOD.

  METHOD prefix_suffix.

    cl_abap_unit_assert=>assert_equals( exp = `-$5`
                                        act = zabaputil_cl_util_chart_format=>number(
                                                  val    = -5
                                                  format = VALUE #( prefix = `$` ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = `42 %`
                                        act = zabaputil_cl_util_chart_format=>number(
                                                  val    = 42
                                                  format = VALUE #( suffix = ` %` ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = `1.200,00 EUR`
                                        act = zabaputil_cl_util_chart_format=>number(
                                                  val    = 1200
                                                  format = VALUE #( fixed    = abap_true
                                                                    decimals = 2
                                                                    decimal  = `,`
                                                                    group    = `.`
                                                                    suffix   = ` EUR` ) ) ).

  ENDMETHOD.

  METHOD large.

    cl_abap_unit_assert=>assert_equals( exp = `1000000000000000`
                                        act = zabaputil_cl_util_chart_format=>number( 1000000000000000 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `1.000.000.000.000.000`
                                        act = zabaputil_cl_util_chart_format=>number(
                                                  val    = 1000000000000000
                                                  format = VALUE #( group = `.` ) ) ).

  ENDMETHOD.

  METHOD small.

    cl_abap_unit_assert=>assert_equals( exp = `0.000001`
                                        act = zabaputil_cl_util_chart_format=>number( val      = '0.000001'
                                                                                      decimals = 6 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `-0.000025`
                                        act = zabaputil_cl_util_chart_format=>number( val      = '-0.000025'
                                                                                      decimals = 6 ) ).
    " too small for 2 decimals
    cl_abap_unit_assert=>assert_equals( exp = `0`
                                        act = zabaputil_cl_util_chart_format=>number( '0.000001' ) ).

  ENDMETHOD.

  METHOD too_large.

    TRY.
        zabaputil_cl_util_chart_format=>number( val      = '1E25'
                                                decimals = 0 ).
        cl_abap_unit_assert=>fail( `no exception` ).
      CATCH zabaputil_cx_util_chart_error INTO DATA(lx_error).
        cl_abap_unit_assert=>assert_char_cp( exp = `Number too large*`
                                             act = lx_error->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD tick_decimals.

    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = zabaputil_cl_util_chart_format=>tick_decimals( 20 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = zabaputil_cl_util_chart_format=>tick_decimals( 200000000000 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = zabaputil_cl_util_chart_format=>tick_decimals( '0.5' ) ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = zabaputil_cl_util_chart_format=>tick_decimals( '0.025' ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = zabaputil_cl_util_chart_format=>tick_decimals( CONV f( 1 ) / 10 * 3 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 5
                                        act = zabaputil_cl_util_chart_format=>tick_decimals( '0.00001' ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = zabaputil_cl_util_chart_format=>tick_decimals( 0 ) ).

  ENDMETHOD.

ENDCLASS.
