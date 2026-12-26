CLASS ltcl_trend DEFINITION FINAL FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.
  PRIVATE SECTION.
    METHODS dates FOR TESTING.
    METHODS duplicate FOR TESTING.
    METHODS no_date FOR TESTING.
    METHODS one_date FOR TESTING.
    METHODS long_titles FOR TESTING.
    METHODS background FOR TESTING.
ENDCLASS.

CLASS ltcl_trend IMPLEMENTATION.

  METHOD dates.
    DATA temp1 TYPE zabapdoc_cl_adoc_chart_trend=>ty_t_points.
    DATA temp2 LIKE LINE OF temp1.
    DATA lv_svg TYPE string.
    DATA temp3 TYPE xsdboolean.
    DATA temp4 TYPE xsdboolean.
    CLEAR temp1.
    CLEAR temp2.
    temp2-day = '20260101'.
    temp2-volume = 1000.
    temp2-rate = 0.
    INSERT temp2 INTO TABLE temp1.
    CLEAR temp2.
    temp2-day = '20260102'.
    temp2-volume = 2000.
    temp2-rate_gap = abap_true.
    INSERT temp2 INTO TABLE temp1.
    CLEAR temp2.
    temp2-day = '20260105'.
    temp2-volume_gap = abap_true.
    temp2-rate = 5.
    INSERT temp2 INTO TABLE temp1.
    lv_svg = zabapdoc_cl_adoc_chart_trend=>svg( temp1 ).
    temp3 = boolc( lv_svg CS `2026-01-02` AND lv_svg CS `x="250"` ).
    cl_abap_unit_assert=>assert_true( temp3 ).
    temp4 = boolc( lv_svg NS `stroke="#A53445"` AND lv_svg CS `x="97"` ).
    cl_abap_unit_assert=>assert_true( temp4 ).
  ENDMETHOD.

  METHOD long_titles.
    " a title wider than the picture is shortened, as the titles of the other
    " charts are; the titles of the two scales share the width between them
    DATA lv_title TYPE string.
    DATA temp3 TYPE zabapdoc_cl_adoc_chart_trend=>ty_t_points.
    DATA temp4 LIKE LINE OF temp3.
    DATA lv_svg TYPE string.
    DATA lo_font TYPE REF TO zabapdoc_cl_adoc_chart_text.
    DATA lv_short TYPE string.
    DATA temp5 TYPE xsdboolean.
    DATA temp6 TYPE xsdboolean.
    DATA temp7 TYPE xsdboolean.
    DATA temp8 TYPE xsdboolean.
    DATA temp9 TYPE xsdboolean.
    DATA temp10 TYPE xsdboolean.
    lv_title = repeat( val = `Daily shipments `
                             occ = 8 ).
    CLEAR temp3.
    temp4-day = '20260101'.
    temp4-volume = 1.
    temp4-rate = 1.
    INSERT temp4 INTO TABLE temp3.
    temp4-day = '20260102'.
    temp4-volume = 2.
    temp4-rate = 2.
    INSERT temp4 INTO TABLE temp3.
    lv_svg = zabapdoc_cl_adoc_chart_trend=>svg(
        points      = temp3
        title       = lv_title
        left_title  = repeat( val = `Shipments ` occ = 12 )
        right_title = repeat( val = `Returns ` occ = 12 ) ).
    CREATE OBJECT lo_font TYPE zabapdoc_cl_adoc_chart_text.
    lv_short = zabapdoc_cl_adoc_chart_text=>fit( font  = lo_font
                                                       val   = lv_title
                                                       width = 760
                                                       size  = 18
                                                       bold  = abap_true ).
    temp5 = boolc( strlen( lv_short ) < strlen( lv_title ) ).
    cl_abap_unit_assert=>assert_true( temp5 ).
    temp6 = boolc( lv_svg CS |>{ lv_short }</text>| ).
    cl_abap_unit_assert=>assert_true( temp6 ).
    temp7 = boolc( lv_svg NS |>{ lv_title }</text>| ).
    cl_abap_unit_assert=>assert_true( temp7 ).
    temp8 = boolc( lv_svg CS |>{ zabapdoc_cl_adoc_chart_text=>fit( font = lo_font
val = repeat( val = `Shipments ` occ = 12 )
width = 370
size = 14 ) }</text>| ).
    cl_abap_unit_assert=>assert_true( temp8 ).
    temp9 = boolc( lv_svg CS |>{ zabapdoc_cl_adoc_chart_text=>fit( font = lo_font
val = repeat( val = `Returns ` occ = 12 )
width = 370
size = 14 ) }</text>| ).
    cl_abap_unit_assert=>assert_true( temp9 ).
    " the whole title stays in the title element, for a reader of the picture
    temp10 = boolc( lv_svg CS |<title>{ lv_title }</title>| ).
    cl_abap_unit_assert=>assert_true( temp10 ).
  ENDMETHOD.

  METHOD background.
    " white below everything, as in the other charts: the dark texts stay readable on a dark page
    DATA temp5 TYPE zabapdoc_cl_adoc_chart_trend=>ty_t_points.
    DATA temp6 LIKE LINE OF temp5.
    DATA lv_svg TYPE string.
    CLEAR temp5.
    temp6-day = '20260101'.
    temp6-volume = 1.
    INSERT temp6 INTO TABLE temp5.
    temp6-day = '20260102'.
    temp6-volume = 2.
    INSERT temp6 INTO TABLE temp5.
    lv_svg = zabapdoc_cl_adoc_chart_trend=>svg( temp5 ).
    cl_abap_unit_assert=>assert_char_cp( exp = `*</desc>*<rect x="0" y="0" width="800" height="380" fill="##FFFFFF"/>*<text*`
                                         act = lv_svg ).
  ENDMETHOD.

  METHOD no_date.
        DATA temp7 TYPE zabapdoc_cl_adoc_chart_trend=>ty_t_points.
        DATA temp8 LIKE LINE OF temp7.
        DATA lx_error TYPE REF TO zabapdoc_cx_adoc_chart_error.
    " the 30th of February stands between its neighbours as text, but is no date
    TRY.
        CLEAR temp7.
        temp8-day = '20260227'.
        INSERT temp8 INTO TABLE temp7.
        temp8-day = '20260230'.
        INSERT temp8 INTO TABLE temp7.
        temp8-day = '20260301'.
        INSERT temp8 INTO TABLE temp7.
        zabapdoc_cl_adoc_chart_trend=>svg( temp7 ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabapdoc_cx_adoc_chart_error INTO lx_error.
        cl_abap_unit_assert=>assert_equals( exp = `Trend: 20260230 is no date`
                                            act = lx_error->get_text( ) ).
    ENDTRY.
  ENDMETHOD.

  METHOD one_date.
        DATA temp9 TYPE zabapdoc_cl_adoc_chart_trend=>ty_t_points.
        DATA temp10 LIKE LINE OF temp9.
        DATA lx_error TYPE REF TO zabapdoc_cx_adoc_chart_error.
    TRY.
        CLEAR temp9.
        temp10-day = '20260101'.
        temp10-volume = 1.
        INSERT temp10 INTO TABLE temp9.
        zabapdoc_cl_adoc_chart_trend=>svg( temp9 ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabapdoc_cx_adoc_chart_error INTO lx_error.
        cl_abap_unit_assert=>assert_equals( exp = `Trend needs at least two dates`
                                            act = lx_error->get_text( ) ).
    ENDTRY.
  ENDMETHOD.

  METHOD duplicate.
        DATA temp11 TYPE zabapdoc_cl_adoc_chart_trend=>ty_t_points.
        DATA temp12 LIKE LINE OF temp11.
    TRY.
        CLEAR temp11.
        temp12-day = '20260101'.
        INSERT temp12 INTO TABLE temp11.
        temp12-day = '20260101'.
        INSERT temp12 INTO TABLE temp11.
        zabapdoc_cl_adoc_chart_trend=>svg( temp11 ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabapdoc_cx_adoc_chart_error.
        RETURN.
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
