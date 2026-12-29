CLASS ltcl_trend DEFINITION FINAL FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.
  PRIVATE SECTION.
    METHODS dates FOR TESTING.
    METHODS large_numbers FOR TESTING.
    METHODS duplicate FOR TESTING.
    METHODS no_date FOR TESTING.
    METHODS one_date FOR TESTING.
    METHODS long_titles FOR TESTING.
    METHODS background FOR TESTING.
ENDCLASS.

CLASS ltcl_trend IMPLEMENTATION.

  METHOD large_numbers.
    " 5000000000000 is 86.74 wide at 12, the room beside the plot is 72
    DATA(lv_svg) = zabapdoc_cl_adoc_chart_trend=>svg( VALUE #(
        ( day = '20260101' volume = 5000000000000 rate = 1 )
        ( day = '20260102' volume = 2000 rate = 2 ) ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_svg CS `font-size="9.96" text-anchor="end" fill="#236490">5000000000000<` ) ).
  ENDMETHOD.

  METHOD dates.
    DATA(lv_svg) = zabapdoc_cl_adoc_chart_trend=>svg( VALUE #(
        ( day = '20260101' volume = 1000 rate = 0 )
        ( day = '20260102' volume = 2000 rate_gap = abap_true )
        ( day = '20260105' volume_gap = abap_true rate = 5 ) ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_svg CS `2026-01-02` AND lv_svg CS `x="250"` ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_svg NS `stroke="#A53445"` AND lv_svg CS `x="97"` ) ).
  ENDMETHOD.

  METHOD long_titles.
    " a title wider than the picture is shortened, as the titles of the other
    " charts are; the titles of the two scales share the width between them
    DATA(lv_title) = repeat( val = `Daily shipments `
                             occ = 8 ).
    DATA(lv_svg) = zabapdoc_cl_adoc_chart_trend=>svg(
        points      = VALUE #( ( day = '20260101' volume = 1 rate = 1 ) ( day = '20260102' volume = 2 rate = 2 ) )
        title       = lv_title
        left_title  = repeat( val = `Shipments ` occ = 12 )
        right_title = repeat( val = `Returns ` occ = 12 ) ).
    DATA(lo_font) = NEW zabapdoc_cl_adoc_chart_text( ).
    DATA(lv_short) = zabapdoc_cl_adoc_chart_text=>fit( font  = lo_font
                                                       val   = lv_title
                                                       width = 760
                                                       size  = 18
                                                       bold  = abap_true ).
    cl_abap_unit_assert=>assert_true( xsdbool( strlen( lv_short ) < strlen( lv_title ) ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_svg CS |>{ lv_short }</text>| ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_svg NS |>{ lv_title }</text>| ) ).
    cl_abap_unit_assert=>assert_true( xsdbool(
        lv_svg CS |>{ zabapdoc_cl_adoc_chart_text=>fit( font  = lo_font
                                                        val   = repeat( val = `Shipments ` occ = 12 )
                                                        width = 370
                                                        size  = 14 ) }</text>| ) ).
    cl_abap_unit_assert=>assert_true( xsdbool(
        lv_svg CS |>{ zabapdoc_cl_adoc_chart_text=>fit( font  = lo_font
                                                        val   = repeat( val = `Returns ` occ = 12 )
                                                        width = 370
                                                        size  = 14 ) }</text>| ) ).
    " the whole title stays in the title element, for a reader of the picture
    cl_abap_unit_assert=>assert_true( xsdbool( lv_svg CS |<title>{ lv_title }</title>| ) ).
  ENDMETHOD.

  METHOD background.
    " white below everything, as in the other charts: the dark texts stay readable on a dark page
    DATA(lv_svg) = zabapdoc_cl_adoc_chart_trend=>svg( VALUE #( ( day = '20260101' volume = 1 ) ( day = '20260102' volume = 2 ) ) ).
    cl_abap_unit_assert=>assert_char_cp( exp = `*</desc>*<rect x="0" y="0" width="800" height="380" fill="##FFFFFF"/>*<text*`
                                         act = lv_svg ).
  ENDMETHOD.

  METHOD no_date.
    " the 30th of February stands between its neighbours as text, but is no date
    TRY.
        zabapdoc_cl_adoc_chart_trend=>svg( VALUE #( ( day = '20260227' ) ( day = '20260230' ) ( day = '20260301' ) ) ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabapdoc_cx_adoc_chart_error INTO DATA(lx_error).
        cl_abap_unit_assert=>assert_equals( exp = `Trend: 20260230 is no date`
                                            act = lx_error->get_text( ) ).
    ENDTRY.
  ENDMETHOD.

  METHOD one_date.
    TRY.
        zabapdoc_cl_adoc_chart_trend=>svg( VALUE #( ( day = '20260101' volume = 1 ) ) ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabapdoc_cx_adoc_chart_error INTO DATA(lx_error).
        cl_abap_unit_assert=>assert_equals( exp = `Trend needs at least two dates`
                                            act = lx_error->get_text( ) ).
    ENDTRY.
  ENDMETHOD.

  METHOD duplicate.
    TRY.
        zabapdoc_cl_adoc_chart_trend=>svg( VALUE #( ( day = '20260101' ) ( day = '20260101' ) ) ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabapdoc_cx_adoc_chart_error.
        RETURN.
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
