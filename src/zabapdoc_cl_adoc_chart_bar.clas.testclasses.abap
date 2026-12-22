CLASS ltcl_bar DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    "! Two categories, three series: 10, -5, 20 and 0, 30, -15
    METHODS data
      RETURNING
        VALUE(result) TYPE zabapdoc_cl_adoc_chart=>ty_s_data.

    METHODS grouped FOR TESTING.
    METHODS stacked FOR TESTING.

ENDCLASS.


CLASS ltcl_bar IMPLEMENTATION.

  METHOD data.
    DATA temp1 TYPE string_table.
    DATA temp3 TYPE zabapdoc_cl_adoc_chart=>ty_t_data_series.
    DATA temp4 LIKE LINE OF temp3.
    DATA temp2 TYPE zabapdoc_cl_adoc_chart=>ty_t_value.
    DATA temp5 LIKE LINE OF temp2.
    DATA temp6 TYPE zabapdoc_cl_adoc_chart=>ty_t_value.
    DATA temp7 LIKE LINE OF temp6.
    DATA temp8 TYPE zabapdoc_cl_adoc_chart=>ty_t_value.
    DATA temp9 LIKE LINE OF temp8.

    CLEAR result.
    CLEAR temp1.
    INSERT `A` INTO TABLE temp1.
    INSERT `B` INTO TABLE temp1.
    result-t_category = temp1.
    CLEAR temp3.
    temp4-label = `one`.
    CLEAR temp2.
    temp5 = '10'.
    INSERT temp5 INTO TABLE temp2.
    temp5 = '0'.
    INSERT temp5 INTO TABLE temp2.
    temp4-t_value = temp2.
    INSERT temp4 INTO TABLE temp3.
    temp4-label = `two`.
    CLEAR temp6.
    temp7 = '-5'.
    INSERT temp7 INTO TABLE temp6.
    temp7 = '30'.
    INSERT temp7 INTO TABLE temp6.
    temp4-t_value = temp6.
    INSERT temp4 INTO TABLE temp3.
    temp4-label = `three`.
    CLEAR temp8.
    temp9 = '20'.
    INSERT temp9 INTO TABLE temp8.
    temp9 = '-15'.
    INSERT temp9 INTO TABLE temp8.
    temp4-t_value = temp8.
    INSERT temp4 INTO TABLE temp3.
    result-t_series = temp3.

  ENDMETHOD.

  METHOD grouped.

    DATA temp1 TYPE zabapdoc_cl_adoc_chart_bar=>ty_t_segment.
    DATA temp2 LIKE LINE OF temp1.
    CLEAR temp1.
    temp2-category = 1.
    temp2-series = 1.
    temp2-from = 0.
    temp2-to = '10'.
    temp2-slot = 1.
    temp2-slots = 3.
    INSERT temp2 INTO TABLE temp1.
    temp2-category = 1.
    temp2-series = 2.
    temp2-from = 0.
    temp2-to = '-5'.
    temp2-slot = 2.
    temp2-slots = 3.
    INSERT temp2 INTO TABLE temp1.
    temp2-category = 1.
    temp2-series = 3.
    temp2-from = 0.
    temp2-to = '20'.
    temp2-slot = 3.
    temp2-slots = 3.
    INSERT temp2 INTO TABLE temp1.
    temp2-category = 2.
    temp2-series = 1.
    temp2-from = 0.
    temp2-to = '0'.
    temp2-slot = 1.
    temp2-slots = 3.
    INSERT temp2 INTO TABLE temp1.
    temp2-category = 2.
    temp2-series = 2.
    temp2-from = 0.
    temp2-to = '30'.
    temp2-slot = 2.
    temp2-slots = 3.
    INSERT temp2 INTO TABLE temp1.
    temp2-category = 2.
    temp2-series = 3.
    temp2-from = 0.
    temp2-to = '-15'.
    temp2-slot = 3.
    temp2-slots = 3.
    INSERT temp2 INTO TABLE temp1.
    cl_abap_unit_assert=>assert_equals(
        exp = temp1
        act = zabapdoc_cl_adoc_chart_bar=>segments( data    = data( )
                                                     stacked = abap_false ) ).

  ENDMETHOD.

  METHOD stacked.

    " positive values up from zero, negative ones down from it
    DATA temp3 TYPE zabapdoc_cl_adoc_chart_bar=>ty_t_segment.
    DATA temp4 LIKE LINE OF temp3.
    CLEAR temp3.
    temp4-category = 1.
    temp4-series = 1.
    temp4-from = '0'.
    temp4-to = '10'.
    temp4-slot = 1.
    temp4-slots = 1.
    INSERT temp4 INTO TABLE temp3.
    temp4-category = 1.
    temp4-series = 2.
    temp4-from = '0'.
    temp4-to = '-5'.
    temp4-slot = 1.
    temp4-slots = 1.
    INSERT temp4 INTO TABLE temp3.
    temp4-category = 1.
    temp4-series = 3.
    temp4-from = '10'.
    temp4-to = '30'.
    temp4-slot = 1.
    temp4-slots = 1.
    INSERT temp4 INTO TABLE temp3.
    temp4-category = 2.
    temp4-series = 1.
    temp4-from = '0'.
    temp4-to = '0'.
    temp4-slot = 1.
    temp4-slots = 1.
    INSERT temp4 INTO TABLE temp3.
    temp4-category = 2.
    temp4-series = 2.
    temp4-from = '0'.
    temp4-to = '30'.
    temp4-slot = 1.
    temp4-slots = 1.
    INSERT temp4 INTO TABLE temp3.
    temp4-category = 2.
    temp4-series = 3.
    temp4-from = '0'.
    temp4-to = '-15'.
    temp4-slot = 1.
    temp4-slots = 1.
    INSERT temp4 INTO TABLE temp3.
    cl_abap_unit_assert=>assert_equals(
        exp = temp3
        act = zabapdoc_cl_adoc_chart_bar=>segments( data    = data( )
                                                     stacked = abap_true ) ).

  ENDMETHOD.

ENDCLASS.
