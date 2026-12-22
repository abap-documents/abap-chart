CLASS ltcl_trend DEFINITION FINAL FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.
  PRIVATE SECTION.
    METHODS dates FOR TESTING.
    METHODS duplicate FOR TESTING.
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
  METHOD duplicate.
        DATA temp3 TYPE zabapdoc_cl_adoc_chart_trend=>ty_t_points.
        DATA temp4 LIKE LINE OF temp3.
    TRY.
        CLEAR temp3.
        temp4-day = '20260101'.
        INSERT temp4 INTO TABLE temp3.
        temp4-day = '20260101'.
        INSERT temp4 INTO TABLE temp3.
        zabapdoc_cl_adoc_chart_trend=>svg( temp3 ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabapdoc_cx_adoc_chart_error.
        RETURN.
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
