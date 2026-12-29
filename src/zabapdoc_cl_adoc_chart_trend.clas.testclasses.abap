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
    DATA temp1 TYPE zabapdoc_cl_adoc_chart_trend=>ty_t_points.
    DATA temp2 LIKE LINE OF temp1.
    DATA lv_svg TYPE string.
    DATA temp3 TYPE xsdboolean.
    CLEAR temp1.
    temp2-day = '20260101'.
    temp2-volume = 5000000000000.
    temp2-rate = 1.
    INSERT temp2 INTO TABLE temp1.
    temp2-day = '20260102'.
    temp2-volume = 2000.
    temp2-rate = 2.
    INSERT temp2 INTO TABLE temp1.
    lv_svg = zabapdoc_cl_adoc_chart_trend=>svg( temp1 ).
    temp3 = boolc( lv_svg CS `font-size="9.96" text-anchor="end" fill="#236490">5000000000000<` ).
    cl_abap_unit_assert=>assert_true( temp3 ).
  ENDMETHOD.

  METHOD dates.
    DATA temp3 TYPE zabapdoc_cl_adoc_chart_trend=>ty_t_points.
    DATA temp4 LIKE LINE OF temp3.
    DATA lv_svg TYPE string.
    DATA temp5 TYPE xsdboolean.
    DATA temp6 TYPE xsdboolean.
    CLEAR temp3.
    CLEAR temp4.
    temp4-day = '20260101'.
    temp4-volume = 1000.
    temp4-rate = 0.
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp4.
    temp4-day = '20260102'.
    temp4-volume = 2000.
    temp4-rate_gap = abap_true.
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp4.
    temp4-day = '20260105'.
    temp4-volume_gap = abap_true.
    temp4-rate = 5.
    INSERT temp4 INTO TABLE temp3.
    lv_svg = zabapdoc_cl_adoc_chart_trend=>svg( temp3 ).
    temp5 = boolc( lv_svg CS `2026-01-02` AND lv_svg CS `x="250"` ).
    cl_abap_unit_assert=>assert_true( temp5 ).
    temp6 = boolc( lv_svg NS `stroke="#A53445"` AND lv_svg CS `x="97"` ).
    cl_abap_unit_assert=>assert_true( temp6 ).
  ENDMETHOD.

  METHOD long_titles.
    " a title wider than the picture is shortened, as the titles of the other
    " charts are; the titles of the two scales share the width between them
    DATA lv_title TYPE string.
    DATA temp5 TYPE zabapdoc_cl_adoc_chart_trend=>ty_t_points.
    DATA temp6 LIKE LINE OF temp5.
    DATA lv_svg TYPE string.
    DATA lo_font TYPE REF TO zabapdoc_cl_adoc_chart_text.
    DATA lv_short TYPE string.
    DATA temp7 TYPE xsdboolean.
    DATA temp8 TYPE xsdboolean.
    DATA temp9 TYPE xsdboolean.
    DATA temp10 TYPE xsdboolean.
    DATA temp11 TYPE xsdboolean.
    DATA temp12 TYPE xsdboolean.
    lv_title = repeat( val = `Daily shipments `
                             occ = 8 ).
    CLEAR temp5.
    temp6-day = '20260101'.
    temp6-volume = 1.
    temp6-rate = 1.
    INSERT temp6 INTO TABLE temp5.
    temp6-day = '20260102'.
    temp6-volume = 2.
    temp6-rate = 2.
    INSERT temp6 INTO TABLE temp5.
    lv_svg = zabapdoc_cl_adoc_chart_trend=>svg(
        points      = temp5
        title       = lv_title
        left_title  = repeat( val = `Shipments ` occ = 12 )
        right_title = repeat( val = `Returns ` occ = 12 ) ).
    CREATE OBJECT lo_font TYPE zabapdoc_cl_adoc_chart_text.
    lv_short = zabapdoc_cl_adoc_chart_text=>fit( font  = lo_font
                                                       val   = lv_title
                                                       width = 760
                                                       size  = 18
                                                       bold  = abap_true ).
    temp7 = boolc( strlen( lv_short ) < strlen( lv_title ) ).
    cl_abap_unit_assert=>assert_true( temp7 ).
    temp8 = boolc( lv_svg CS |>{ lv_short }</text>| ).
    cl_abap_unit_assert=>assert_true( temp8 ).
    temp9 = boolc( lv_svg NS |>{ lv_title }</text>| ).
    cl_abap_unit_assert=>assert_true( temp9 ).
    temp10 = boolc( lv_svg CS |>{ zabapdoc_cl_adoc_chart_text=>fit( font = lo_font
val = repeat( val = `Shipments ` occ = 12 )
width = 370
size = 14 ) }</text>| ).
    cl_abap_unit_assert=>assert_true( temp10 ).
    temp11 = boolc( lv_svg CS |>{ zabapdoc_cl_adoc_chart_text=>fit( font = lo_font
val = repeat( val = `Returns ` occ = 12 )
width = 370
size = 14 ) }</text>| ).
    cl_abap_unit_assert=>assert_true( temp11 ).
    " the whole title stays in the title element, for a reader of the picture
    temp12 = boolc( lv_svg CS |<title>{ lv_title }</title>| ).
    cl_abap_unit_assert=>assert_true( temp12 ).
  ENDMETHOD.

  METHOD background.
    " white below everything, as in the other charts: the dark texts stay readable on a dark page
    DATA temp7 TYPE zabapdoc_cl_adoc_chart_trend=>ty_t_points.
    DATA temp8 LIKE LINE OF temp7.
    DATA lv_svg TYPE string.
    CLEAR temp7.
    temp8-day = '20260101'.
    temp8-volume = 1.
    INSERT temp8 INTO TABLE temp7.
    temp8-day = '20260102'.
    temp8-volume = 2.
    INSERT temp8 INTO TABLE temp7.
    lv_svg = zabapdoc_cl_adoc_chart_trend=>svg( temp7 ).
    cl_abap_unit_assert=>assert_char_cp( exp = `*</desc>*<rect x="0" y="0" width="800" height="380" fill="##FFFFFF"/>*<text*`
                                         act = lv_svg ).
  ENDMETHOD.

  METHOD no_date.
        DATA temp9 TYPE zabapdoc_cl_adoc_chart_trend=>ty_t_points.
        DATA temp10 LIKE LINE OF temp9.
        DATA lx_error TYPE REF TO zabapdoc_cx_adoc_chart_error.
    " the 30th of February stands between its neighbours as text, but is no date
    TRY.
        CLEAR temp9.
        temp10-day = '20260227'.
        INSERT temp10 INTO TABLE temp9.
        temp10-day = '20260230'.
        INSERT temp10 INTO TABLE temp9.
        temp10-day = '20260301'.
        INSERT temp10 INTO TABLE temp9.
        zabapdoc_cl_adoc_chart_trend=>svg( temp9 ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabapdoc_cx_adoc_chart_error INTO lx_error.
        cl_abap_unit_assert=>assert_equals( exp = `Trend: 20260230 is no date`
                                            act = lx_error->get_text( ) ).
    ENDTRY.
  ENDMETHOD.

  METHOD one_date.
        DATA temp11 TYPE zabapdoc_cl_adoc_chart_trend=>ty_t_points.
        DATA temp12 LIKE LINE OF temp11.
        DATA lx_error TYPE REF TO zabapdoc_cx_adoc_chart_error.
    TRY.
        CLEAR temp11.
        temp12-day = '20260101'.
        temp12-volume = 1.
        INSERT temp12 INTO TABLE temp11.
        zabapdoc_cl_adoc_chart_trend=>svg( temp11 ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabapdoc_cx_adoc_chart_error INTO lx_error.
        cl_abap_unit_assert=>assert_equals( exp = `Trend needs at least two dates`
                                            act = lx_error->get_text( ) ).
    ENDTRY.
  ENDMETHOD.

  METHOD duplicate.
        DATA temp13 TYPE zabapdoc_cl_adoc_chart_trend=>ty_t_points.
        DATA temp14 LIKE LINE OF temp13.
    TRY.
        CLEAR temp13.
        temp14-day = '20260101'.
        INSERT temp14 INTO TABLE temp13.
        temp14-day = '20260101'.
        INSERT temp14 INTO TABLE temp13.
        zabapdoc_cl_adoc_chart_trend=>svg( temp13 ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabapdoc_cx_adoc_chart_error.
        RETURN.
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
