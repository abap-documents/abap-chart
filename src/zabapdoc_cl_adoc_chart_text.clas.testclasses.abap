CLASS ltcl_text DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    TYPES ty_width TYPE p LENGTH 10 DECIMALS 3.

    DATA mo_font TYPE REF TO zabapdoc_if_adoc_chart_font.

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
    METHODS width_wide FOR TESTING.
    METHODS fit_pair FOR TESTING.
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

    CREATE OBJECT mo_font TYPE zabapdoc_cl_adoc_chart_text.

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

  METHOD width_wide.

    " an ideograph, a kana, a Hangul syllable and a full-width letter are a
    " square each
    cl_abap_unit_assert=>assert_equals( exp = 40
                                        act = width( val  = |東カ한Ａ|
                                                     size = 10 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 10
                                        act = width( val  = |東|
                                                     size = 10
                                                     bold = abap_true ) ).

  ENDMETHOD.

  METHOD fit_pair.

    " A 6.67, a pair 11.12, ... 8.34: the room for half of the second pair
    " does not cut it in two
    cl_abap_unit_assert=>assert_equals( exp = |A😀...|
                                        act = zabapdoc_cl_adoc_chart_text=>fit( font  = mo_font
                                                                                val   = |A😀😀😀|
                                                                                width = 32
                                                                                size  = 10 ) ).
    cl_abap_unit_assert=>assert_equals( exp = |A...|
                                        act = zabapdoc_cl_adoc_chart_text=>fit( font  = mo_font
                                                                                val   = |A😀😀😀|
                                                                                width = 21
                                                                                size  = 10 ) ).

  ENDMETHOD.

  METHOD width_empty.

    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = width( val  = ``
                                                     size = 12 ) ).

  ENDMETHOD.

  METHOD height.

    DATA temp1 TYPE ty_width.
    temp1 = mo_font->height( 12 ).
    cl_abap_unit_assert=>assert_equals( exp = '14.4'
                                        act = temp1 ).

  ENDMETHOD.

  METHOD fit_unchanged.

    " 22.78 wide
    cl_abap_unit_assert=>assert_equals( exp = `Hello`
                                        act = zabapdoc_cl_adoc_chart_text=>fit( font  = mo_font
                                                                                val   = `Hello`
                                                                                width = '22.78'
                                                                                size  = 10 ) ).

  ENDMETHOD.

  METHOD fit_edge.

    " Revenue is 40.02 wide at 10; ... is 8.34: Reven... 37.24, Reve... 31.68
    cl_abap_unit_assert=>assert_equals( exp = `Revenue`
                                        act = zabapdoc_cl_adoc_chart_text=>fit( font  = mo_font
                                                                                val   = `Revenue`
                                                                                width = '40.02'
                                                                                size  = 10 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Reven...`
                                        act = zabapdoc_cl_adoc_chart_text=>fit( font  = mo_font
                                                                                val   = `Revenue`
                                                                                width = '40.01'
                                                                                size  = 10 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Reven...`
                                        act = zabapdoc_cl_adoc_chart_text=>fit( font  = mo_font
                                                                                val   = `Revenue`
                                                                                width = '37.24'
                                                                                size  = 10 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Reve...`
                                        act = zabapdoc_cl_adoc_chart_text=>fit( font  = mo_font
                                                                                val   = `Revenue`
                                                                                width = '37.23'
                                                                                size  = 10 ) ).
    " a blank before the cut is not kept: North ...
    cl_abap_unit_assert=>assert_equals( exp = `North...`
                                        act = zabapdoc_cl_adoc_chart_text=>fit( font  = mo_font
                                                                                val   = `North East`
                                                                                width = 40
                                                                                size  = 10 ) ).

  ENDMETHOD.

  METHOD fit_nothing.

    " not even ... fits
    cl_abap_unit_assert=>assert_equals( exp = ``
                                        act = zabapdoc_cl_adoc_chart_text=>fit( font  = mo_font
                                                                                val   = `Hello`
                                                                                width = 5
                                                                                size  = 10 ) ).
    " ... alone
    cl_abap_unit_assert=>assert_equals( exp = `...`
                                        act = zabapdoc_cl_adoc_chart_text=>fit( font  = mo_font
                                                                                val   = `Hello`
                                                                                width = 9
                                                                                size  = 10 ) ).

  ENDMETHOD.

  METHOD fit_empty.

    cl_abap_unit_assert=>assert_equals( exp = ``
                                        act = zabapdoc_cl_adoc_chart_text=>fit( font  = mo_font
                                                                                val   = ``
                                                                                width = 10
                                                                                size  = 10 ) ).

  ENDMETHOD.

  METHOD wrap_two_lines.

    " Example AG is 56.13 wide at 10: one line of 60; Example AG Holding needs two
    DATA temp2 TYPE string_table.
    DATA temp4 TYPE string_table.
    CLEAR temp2.
    INSERT `Example AG` INTO TABLE temp2.
    cl_abap_unit_assert=>assert_equals( exp = temp2
                                        act = zabapdoc_cl_adoc_chart_text=>wrap( font  = mo_font
                                                                                 val   = `Example AG`
                                                                                 width = 60
                                                                                 size  = 10 ) ).
    CLEAR temp4.
    INSERT `Example AG` INTO TABLE temp4.
    INSERT `Holding` INTO TABLE temp4.
    cl_abap_unit_assert=>assert_equals( exp = temp4
                                        act = zabapdoc_cl_adoc_chart_text=>wrap( font  = mo_font
                                                                                 val   = `Example AG Holding`
                                                                                 width = 60
                                                                                 size  = 10 ) ).

  ENDMETHOD.

  METHOD wrap_long_word.

    " a word wider than the width stands on its line, shortened
    DATA temp6 TYPE string_table.
    CLEAR temp6.
    INSERT `Interna...` INTO TABLE temp6.
    INSERT `GmbH` INTO TABLE temp6.
    cl_abap_unit_assert=>assert_equals(
        exp = temp6
        act = zabapdoc_cl_adoc_chart_text=>wrap( font  = mo_font
                                                 val   = `Internationalization GmbH`
                                                 width = 40
                                                 size  = 10 ) ).

  ENDMETHOD.

  METHOD wrap_rest_shortened.

    " three lines of words into two: the second line takes the rest
    DATA temp8 TYPE string_table.
    CLEAR temp8.
    INSERT `ACME GmbH` INTO TABLE temp8.
    INSERT `North East R...` INTO TABLE temp8.
    cl_abap_unit_assert=>assert_equals(
        exp = temp8
        act = zabapdoc_cl_adoc_chart_text=>wrap( font  = mo_font
                                                 val   = `ACME GmbH   North East Region`
                                                 width = 70
                                                 size  = 10 ) ).

  ENDMETHOD.

  METHOD wrap_one_line.

    DATA temp10 TYPE string_table.
    CLEAR temp10.
    INSERT `ACME G...` INTO TABLE temp10.
    cl_abap_unit_assert=>assert_equals(
        exp = temp10
        act = zabapdoc_cl_adoc_chart_text=>wrap( font  = mo_font
                                                 val   = `ACME GmbH North`
                                                 width = 50
                                                 size  = 10
                                                 lines = 1 ) ).

  ENDMETHOD.

  METHOD wrap_empty.

    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_chart_text=>wrap( font  = mo_font
                                                                            val   = ``
                                                                            width = 50
                                                                            size  = 10 ) ).

  ENDMETHOD.

ENDCLASS.
