CLASS ltcl_demo DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS every_type FOR TESTING.
    METHODS data FOR TESTING.
    METHODS unknown_type FOR TESTING.

ENDCLASS.


CLASS ltcl_demo IMPLEMENTATION.

  METHOD every_type.

    DATA lt_chart TYPE zabapdoc_cl_adoc_chart_demo=>ty_t_chart.
    DATA ls_chart LIKE LINE OF lt_chart.
    lt_chart = zabapdoc_cl_adoc_chart_demo=>charts( ).
    cl_abap_unit_assert=>assert_equals( exp = 6
                                        act = lines( lt_chart ) ).
    LOOP AT lt_chart INTO ls_chart.
      cl_abap_unit_assert=>assert_char_cp( exp = `<svg *<title>*</title>*</svg>*`
                                           act = ls_chart-svg
                                           msg = ls_chart-type ).
      " drawn, not "No data"
      cl_abap_unit_assert=>assert_char_np( exp = `*No data*`
                                           act = ls_chart-svg
                                           msg = ls_chart-type ).
    ENDLOOP.
    " the same chart for the same type, in any case
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_chart_demo=>chart( `PIE` )
                                        act = zabapdoc_cl_adoc_chart_demo=>chart( `pie` ) ).

  ENDMETHOD.

  METHOD data.

    cl_abap_unit_assert=>assert_equals( exp = 6
                                        act = lines( zabapdoc_cl_adoc_chart_demo=>months( ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = 5
                                        act = lines( zabapdoc_cl_adoc_chart_demo=>shares( ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = 7
                                        act = lines( zabapdoc_cl_adoc_chart_demo=>points( ) ) ).

  ENDMETHOD.

  METHOD unknown_type.
        DATA lx_error TYPE REF TO zabapdoc_cx_adoc_chart_error.

    TRY.
        zabapdoc_cl_adoc_chart_demo=>chart( `RADAR` ).
        cl_abap_unit_assert=>fail( `no exception` ).
      CATCH zabapdoc_cx_adoc_chart_error INTO lx_error.
        cl_abap_unit_assert=>assert_equals( exp = `Chart: the demo has no chart of the type RADAR`
                                            act = lx_error->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

ENDCLASS.
