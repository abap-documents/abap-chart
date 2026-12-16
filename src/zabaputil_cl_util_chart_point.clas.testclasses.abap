CLASS ltcl_point DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS positions FOR TESTING.
    METHODS position_no_number FOR TESTING.

ENDCLASS.


CLASS ltcl_point IMPLEMENTATION.

  METHOD positions.

    cl_abap_unit_assert=>assert_equals(
        exp = VALUE zabaputil_cl_util_chart=>ty_t_value( ( '12.5' ) ( '-8' ) ( '0' ) )
        act = zabaputil_cl_util_chart_point=>positions( VALUE #( ( `12.50` ) ( `-8` ) ( `0` ) ) ) ).

  ENDMETHOD.

  METHOD position_no_number.

    TRY.
        zabaputil_cl_util_chart_point=>positions( VALUE #( ( `1` ) ( `Q2` ) ) ).
        cl_abap_unit_assert=>fail( `no exception` ).
      CATCH zabaputil_cx_util_chart_error INTO DATA(lx_error).
        " the text, then that of the conversion error it was caused by
        cl_abap_unit_assert=>assert_char_cp( exp = `Chart: a scatter chart needs a number as category, not Q2*`
                                             act = lx_error->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

ENDCLASS.
