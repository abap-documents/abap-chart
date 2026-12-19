CLASS ltcl_point DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS positions FOR TESTING.
    METHODS position_no_number FOR TESTING.

ENDCLASS.


CLASS ltcl_point IMPLEMENTATION.

  METHOD positions.

    DATA temp1 TYPE zabapdoc_cl_adoc_chart=>ty_t_value.
    DATA temp2 LIKE LINE OF temp1.
    DATA temp3 TYPE string_table.
    CLEAR temp1.
    temp2 = '12.5'.
    INSERT temp2 INTO TABLE temp1.
    temp2 = '-8'.
    INSERT temp2 INTO TABLE temp1.
    temp2 = '0'.
    INSERT temp2 INTO TABLE temp1.
    CLEAR temp3.
    INSERT `12.50` INTO TABLE temp3.
    INSERT `-8` INTO TABLE temp3.
    INSERT `0` INTO TABLE temp3.
    cl_abap_unit_assert=>assert_equals(
        exp = temp1
        act = zabapdoc_cl_adoc_chart_point=>positions( temp3 ) ).

  ENDMETHOD.

  METHOD position_no_number.
        DATA temp3 TYPE string_table.
        DATA lx_error TYPE REF TO zabapdoc_cx_adoc_chart_error.

    TRY.
        CLEAR temp3.
        INSERT `1` INTO TABLE temp3.
        INSERT `Q2` INTO TABLE temp3.
        zabapdoc_cl_adoc_chart_point=>positions( temp3 ).
        cl_abap_unit_assert=>fail( `no exception` ).
      CATCH zabapdoc_cx_adoc_chart_error INTO lx_error.
        " the text, then that of the conversion error it was caused by
        cl_abap_unit_assert=>assert_char_cp( exp = `Chart: a scatter chart needs a number as category, not Q2*`
                                             act = lx_error->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

ENDCLASS.
