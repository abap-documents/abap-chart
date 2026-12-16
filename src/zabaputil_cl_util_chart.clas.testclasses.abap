CLASS ltcl_chart DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS product FOR TESTING.

ENDCLASS.


CLASS ltcl_chart IMPLEMENTATION.

  METHOD product.

    cl_abap_unit_assert=>assert_equals( exp = `abap-chart`
                                        act = zabaputil_cl_util_chart=>product ).

  ENDMETHOD.

ENDCLASS.
