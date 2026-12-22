CLASS ltcl_line DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    "! The commands of a path, joined
    METHODS commands
      IMPORTING
        path          TYPE zabapdoc_if_adoc_chart_draw=>ty_t_segment
      RETURNING
        VALUE(result) TYPE string.

    METHODS circle FOR TESTING.
    METHODS square FOR TESTING.
    METHODS triangle_and_diamond FOR TESTING.
    METHODS shapes_repeat FOR TESTING.

ENDCLASS.


CLASS ltcl_line IMPLEMENTATION.

  METHOD commands.

    DATA ls_segment LIKE LINE OF path.
    LOOP AT path INTO ls_segment.
      result = result && ls_segment-command.
    ENDLOOP.

  ENDMETHOD.

  METHOD circle.

    " two half circles around 100, 50
    DATA temp1 TYPE zabapdoc_if_adoc_chart_draw=>ty_t_segment.
    DATA temp2 LIKE LINE OF temp1.
    CLEAR temp1.
    CLEAR temp2.
    temp2-command = `M`.
    temp2-x = 96.
    temp2-y = 50.
    INSERT temp2 INTO TABLE temp1.
    CLEAR temp2.
    temp2-command = `A`.
    temp2-x = 104.
    temp2-y = 50.
    temp2-radius = 4.
    temp2-sweep = abap_true.
    INSERT temp2 INTO TABLE temp1.
    CLEAR temp2.
    temp2-command = `A`.
    temp2-x = 96.
    temp2-y = 50.
    temp2-radius = 4.
    temp2-sweep = abap_true.
    INSERT temp2 INTO TABLE temp1.
    CLEAR temp2.
    temp2-command = `Z`.
    INSERT temp2 INTO TABLE temp1.
    cl_abap_unit_assert=>assert_equals(
        exp = temp1
        act = zabapdoc_cl_adoc_chart_line=>marker( x      = 100
                                                    y      = 50
                                                    series = 1 ) ).

  ENDMETHOD.

  METHOD square.

    DATA lt_path TYPE zabapdoc_if_adoc_chart_draw=>ty_t_segment.
    DATA temp3 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_segment.
    FIELD-SYMBOLS <temp1> LIKE LINE OF lt_path.
    DATA temp2 LIKE sy-tabix.
    DATA temp4 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_segment.
    FIELD-SYMBOLS <temp3> LIKE LINE OF lt_path.
    DATA temp5 LIKE sy-tabix.
    lt_path = zabapdoc_cl_adoc_chart_line=>marker( x      = 100
                                                          y      = 50
                                                          series = 2
                                                          size   = 10 ).
    cl_abap_unit_assert=>assert_equals( exp = `MLLLZ`
                                        act = commands( lt_path ) ).
    " 85 % of the size: a square looks larger than a circle of its size
    CLEAR temp3.
    temp3-command = `M`.
    temp3-x = '91.5'.
    temp3-y = '41.5'.
    temp2 = sy-tabix.
    READ TABLE lt_path INDEX 1 ASSIGNING <temp1>.
    sy-tabix = temp2.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = temp3
                                        act = <temp1> ).
    CLEAR temp4.
    temp4-command = `L`.
    temp4-x = '108.5'.
    temp4-y = '58.5'.
    temp5 = sy-tabix.
    READ TABLE lt_path INDEX 3 ASSIGNING <temp3>.
    sy-tabix = temp5.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = temp4
                                        act = <temp3> ).

  ENDMETHOD.

  METHOD triangle_and_diamond.

    DATA lt_triangle TYPE zabapdoc_if_adoc_chart_draw=>ty_t_segment.
    DATA temp5 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_segment.
    FIELD-SYMBOLS <temp6> LIKE LINE OF lt_triangle.
    DATA temp7 LIKE sy-tabix.
    DATA lt_diamond TYPE zabapdoc_if_adoc_chart_draw=>ty_t_segment.
    DATA temp6 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_segment.
    FIELD-SYMBOLS <temp8> LIKE LINE OF lt_diamond.
    DATA temp9 LIKE sy-tabix.
    lt_triangle = zabapdoc_cl_adoc_chart_line=>marker( x      = 0
                                                              y      = 0
                                                              series = 3
                                                              size   = 10 ).
    cl_abap_unit_assert=>assert_equals( exp = `MLLZ`
                                        act = commands( lt_triangle ) ).
    CLEAR temp5.
    temp5-command = `M`.
    temp5-x = 0.
    temp5-y = '-11.5'.
    temp7 = sy-tabix.
    READ TABLE lt_triangle INDEX 1 ASSIGNING <temp6>.
    sy-tabix = temp7.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = temp5
                                        act = <temp6> ).
    lt_diamond = zabapdoc_cl_adoc_chart_line=>marker( x      = 0
                                                             y      = 0
                                                             series = 4
                                                             size   = 10 ).
    cl_abap_unit_assert=>assert_equals( exp = `MLLLZ`
                                        act = commands( lt_diamond ) ).
    CLEAR temp6.
    temp6-command = `L`.
    temp6-x = 12.
    temp6-y = 0.
    temp9 = sy-tabix.
    READ TABLE lt_diamond INDEX 2 ASSIGNING <temp8>.
    sy-tabix = temp9.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = temp6
                                        act = <temp8> ).

  ENDMETHOD.

  METHOD shapes_repeat.

    " the fifth series is a circle again
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_chart_line=>marker( x      = 1
                                                                                    y      = 2
                                                                                    series = 1 )
                                        act = zabapdoc_cl_adoc_chart_line=>marker( x      = 1
                                                                                    y      = 2
                                                                                    series = 5 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `MAAZ`
                                        act = commands( zabapdoc_cl_adoc_chart_line=>marker( x      = 1
                                                                                              y      = 2
                                                                                              series = 0 ) ) ).

  ENDMETHOD.

ENDCLASS.
