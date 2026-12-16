CLASS ltcl_text DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    TYPES ty_width TYPE p LENGTH 10 DECIMALS 3.

    DATA mo_font TYPE REF TO zabaputil_if_util_chart_font.

    METHODS setup.

    "! A width, rounded to thousandths of a pixel
    METHODS width
      IMPORTING
        val           TYPE string
        !size         TYPE f
        bold          TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result) TYPE ty_width.

    METHODS width_regular FOR TESTING.
    METHODS width_bold FOR TESTING.
    METHODS width_other FOR TESTING.
    METHODS width_empty FOR TESTING.
    METHODS height FOR TESTING.
    METHODS fit_unchanged FOR TESTING.
    METHODS fit_edge FOR TESTING.
    METHODS fit_nothing FOR TESTING.
    METHODS fit_empty FOR TESTING.
    METHODS wrap_two_lines FOR TESTING.
    METHODS wrap_long_word FOR TESTING.
    METHODS wrap_rest_shortened FOR TESTING.
    METHODS wrap_one_line FOR TESTING.
    METHODS wrap_empty FOR TESTING.

ENDCLASS.


CLASS ltcl_text IMPLEMENTATION.

  METHOD setup.

    mo_font = NEW zabaputil_cl_util_chart_text( ).

  ENDMETHOD.

  METHOD width.

    result = mo_font->width( val  = val
                             size = size
                             bold = bold ).

  ENDMETHOD.

  METHOD width_regular.

    " AFM Helvetica: H 722, e 556, l 222, l 222, o 556 - 2278 per 1000
    cl_abap_unit_assert=>assert_equals( exp = '22.78'
                                        act = width( val  = `Hello`
                                                              size = 10 ) ).
    " a blank 278, the digits 556 each - 2502 per 1000
    cl_abap_unit_assert=>assert_equals( exp = '30.024'
                                        act = width( val  = `1 200`
                                                              size = 12 ) ).
    " W 944, i 222, ` 333, ~ 584
    cl_abap_unit_assert=>assert_equals( exp = '2.083'
                                        act = width( val  = `Wi``~`
                                                              size = 1 ) ).

  ENDMETHOD.

  METHOD width_bold.

    " AFM Helvetica-Bold: H 722, e 556, l 278, l 278, o 611 - 2445 per 1000
    cl_abap_unit_assert=>assert_equals( exp = '24.45'
                                        act = width( val  = `Hello`
                                                              size = 10
                                                              bold = abap_true ) ).

  ENDMETHOD.

  METHOD width_other.

    " a character outside ASCII is as wide as a digit: 556, bold 611
    cl_abap_unit_assert=>assert_equals( exp = '5.56'
                                        act = width( val  = |ä|
                                                              size = 10 ) ).
    cl_abap_unit_assert=>assert_equals( exp = '6.11'
                                        act = width( val  = |ä|
                                                              size = 10
                                                              bold = abap_true ) ).

  ENDMETHOD.

  METHOD width_empty.

    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = width( val  = ``
                                                              size = 12 ) ).

  ENDMETHOD.

  METHOD height.

    cl_abap_unit_assert=>assert_equals( exp = '14.4'
                                        act = CONV ty_width( mo_font->height( 12 ) ) ).

  ENDMETHOD.

  METHOD fit_unchanged.

    " 22.78 wide
    cl_abap_unit_assert=>assert_equals( exp = `Hello`
                                        act = zabaputil_cl_util_chart_text=>fit( font  = mo_font
                                                                                 val   = `Hello`
                                                                                 width = '22.78'
                                                                                 size  = 10 ) ).

  ENDMETHOD.

  METHOD fit_edge.

    " Revenue is 40.02 wide at 10; ... is 8.34: Reven... 37.24, Reve... 31.68
    cl_abap_unit_assert=>assert_equals( exp = `Revenue`
                                        act = zabaputil_cl_util_chart_text=>fit( font  = mo_font
                                                                                 val   = `Revenue`
                                                                                 width = '40.02'
                                                                                 size  = 10 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Reven...`
                                        act = zabaputil_cl_util_chart_text=>fit( font  = mo_font
                                                                                 val   = `Revenue`
                                                                                 width = '40.01'
                                                                                 size  = 10 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Reven...`
                                        act = zabaputil_cl_util_chart_text=>fit( font  = mo_font
                                                                                 val   = `Revenue`
                                                                                 width = '37.24'
                                                                                 size  = 10 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Reve...`
                                        act = zabaputil_cl_util_chart_text=>fit( font  = mo_font
                                                                                 val   = `Revenue`
                                                                                 width = '37.23'
                                                                                 size  = 10 ) ).
    " a blank before the cut is not kept: North ...
    cl_abap_unit_assert=>assert_equals( exp = `North...`
                                        act = zabaputil_cl_util_chart_text=>fit( font  = mo_font
                                                                                 val   = `North East`
                                                                                 width = 40
                                                                                 size  = 10 ) ).

  ENDMETHOD.

  METHOD fit_nothing.

    " not even ... fits
    cl_abap_unit_assert=>assert_equals( exp = ``
                                        act = zabaputil_cl_util_chart_text=>fit( font  = mo_font
                                                                                 val   = `Hello`
                                                                                 width = 5
                                                                                 size  = 10 ) ).
    " ... alone
    cl_abap_unit_assert=>assert_equals( exp = `...`
                                        act = zabaputil_cl_util_chart_text=>fit( font  = mo_font
                                                                                 val   = `Hello`
                                                                                 width = 9
                                                                                 size  = 10 ) ).

  ENDMETHOD.

  METHOD fit_empty.

    cl_abap_unit_assert=>assert_equals( exp = ``
                                        act = zabaputil_cl_util_chart_text=>fit( font  = mo_font
                                                                                 val   = ``
                                                                                 width = 10
                                                                                 size  = 10 ) ).

  ENDMETHOD.

  METHOD wrap_two_lines.

    " Example AG is 56.13 wide at 10: one line of 60; Example AG Holding needs two
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `Example AG` ) )
                                        act = zabaputil_cl_util_chart_text=>wrap( font  = mo_font
                                                                                  val   = `Example AG`
                                                                                  width = 60
                                                                                  size  = 10 ) ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `Example AG` ) ( `Holding` ) )
                                        act = zabaputil_cl_util_chart_text=>wrap( font  = mo_font
                                                                                  val   = `Example AG Holding`
                                                                                  width = 60
                                                                                  size  = 10 ) ).

  ENDMETHOD.

  METHOD wrap_long_word.

    " a word wider than the width stands on its line, shortened
    cl_abap_unit_assert=>assert_equals(
        exp = VALUE string_table( ( `Donau...` ) ( `GmbH` ) )
        act = zabaputil_cl_util_chart_text=>wrap( font  = mo_font
                                                  val   = `Donaudampfschifffahrt GmbH`
                                                  width = 40
                                                  size  = 10 ) ).

  ENDMETHOD.

  METHOD wrap_rest_shortened.

    " three lines of words into two: the second line takes the rest
    cl_abap_unit_assert=>assert_equals(
        exp = VALUE string_table( ( `ACME GmbH` ) ( `North East R...` ) )
        act = zabaputil_cl_util_chart_text=>wrap( font  = mo_font
                                                  val   = `ACME GmbH   North East Region`
                                                  width = 70
                                                  size  = 10 ) ).

  ENDMETHOD.

  METHOD wrap_one_line.

    cl_abap_unit_assert=>assert_equals(
        exp = VALUE string_table( ( `ACME G...` ) )
        act = zabaputil_cl_util_chart_text=>wrap( font  = mo_font
                                                  val   = `ACME GmbH North`
                                                  width = 50
                                                  size  = 10
                                                  lines = 1 ) ).

  ENDMETHOD.

  METHOD wrap_empty.

    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_chart_text=>wrap( font  = mo_font
                                                                             val   = ``
                                                                             width = 50
                                                                             size  = 10 ) ).

  ENDMETHOD.

ENDCLASS.
