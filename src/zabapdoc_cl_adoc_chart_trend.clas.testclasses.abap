CLASS ltcl_trend DEFINITION FINAL FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.
  PRIVATE SECTION.
    METHODS dates FOR TESTING.
    METHODS duplicate FOR TESTING.
ENDCLASS.
CLASS ltcl_trend IMPLEMENTATION.
  METHOD dates.
    DATA(lv_svg) = zabapdoc_cl_adoc_chart_trend=>svg( VALUE #(
        ( day = '20260101' volume = 1000 rate = 0 )
        ( day = '20260102' volume = 2000 rate_gap = abap_true )
        ( day = '20260105' volume_gap = abap_true rate = 5 ) ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_svg CS `2026-01-02` AND lv_svg CS `x="250"` ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_svg NS `stroke="#A53445"` AND lv_svg CS `x="97"` ) ).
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
