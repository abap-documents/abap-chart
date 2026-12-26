CLASS ltcl_pie DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    "! to the thousandth
    TYPES ty_rounded TYPE p LENGTH 10 DECIMALS 3.
    TYPES:
      BEGIN OF ty_s_segment,
        command TYPE string,
        x       TYPE ty_rounded,
        y       TYPE ty_rounded,
        radius  TYPE ty_rounded,
        large   TYPE abap_bool,
        sweep   TYPE abap_bool,
      END OF ty_s_segment.
    TYPES ty_t_segment TYPE STANDARD TABLE OF ty_s_segment WITH DEFAULT KEY.

    "! A path to the thousandth of a pixel
    METHODS rounded
      IMPORTING
        path          TYPE zabapdoc_if_adoc_chart_draw=>ty_t_segment
      RETURNING
        VALUE(result) TYPE ty_t_segment.

    METHODS slices FOR TESTING.
    METHODS negative FOR TESTING.
    METHODS all_zero FOR TESTING.
    METHODS quarter FOR TESTING.
    METHODS larger_than_half FOR TESTING.
    METHODS whole FOR TESTING.
    METHODS nearly_whole FOR TESTING.
    METHODS nearly_whole_ring FOR TESTING.
    METHODS percent FOR TESTING.
    METHODS point FOR TESTING.
    METHODS ring_segment FOR TESTING.
    METHODS ring_whole FOR TESTING.

ENDCLASS.


CLASS ltcl_pie IMPLEMENTATION.

  METHOD rounded.

    DATA ls_segment LIKE LINE OF path.
      DATA temp1 TYPE ltcl_pie=>ty_s_segment.
    LOOP AT path INTO ls_segment.
      CLEAR temp1.
      temp1-command = ls_segment-command.
      temp1-x = ls_segment-x.
      temp1-y = ls_segment-y.
      temp1-radius = ls_segment-radius.
      temp1-large = ls_segment-large.
      temp1-sweep = ls_segment-sweep.
      INSERT temp1 INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD slices.

    " a zero value is left out; the shares add up from the top
    DATA temp2 TYPE zabapdoc_cl_adoc_chart_pie=>ty_t_slice.
    DATA temp3 LIKE LINE OF temp2.
    DATA temp1 TYPE zabapdoc_cl_adoc_chart=>ty_t_value.
    DATA temp4 LIKE LINE OF temp1.
    CLEAR temp2.
    temp3-category = 1.
    temp3-from = 0.
    temp3-to = '0.5'.
    temp3-percent = 50.
    INSERT temp3 INTO TABLE temp2.
    temp3-category = 3.
    temp3-from = '0.5'.
    temp3-to = '0.75'.
    temp3-percent = 25.
    INSERT temp3 INTO TABLE temp2.
    temp3-category = 4.
    temp3-from = '0.75'.
    temp3-to = 1.
    temp3-percent = 25.
    INSERT temp3 INTO TABLE temp2.
    CLEAR temp1.
    temp4 = '60'.
    INSERT temp4 INTO TABLE temp1.
    temp4 = '0'.
    INSERT temp4 INTO TABLE temp1.
    temp4 = '30'.
    INSERT temp4 INTO TABLE temp1.
    temp4 = '30'.
    INSERT temp4 INTO TABLE temp1.
    cl_abap_unit_assert=>assert_equals(
        exp = temp2
        act = zabapdoc_cl_adoc_chart_pie=>slices( temp1 ) ).

  ENDMETHOD.

  METHOD negative.
        DATA temp4 TYPE zabapdoc_cl_adoc_chart=>ty_t_value.
        DATA temp5 LIKE LINE OF temp4.
        DATA temp6 TYPE string_table.
        DATA lx_error TYPE REF TO zabapdoc_cx_adoc_chart_error.

    TRY.
        CLEAR temp4.
        temp5 = '10'.
        INSERT temp5 INTO TABLE temp4.
        temp5 = '-2.5'.
        INSERT temp5 INTO TABLE temp4.
        CLEAR temp6.
        INSERT `North` INTO TABLE temp6.
        INSERT `South` INTO TABLE temp6.
        zabapdoc_cl_adoc_chart_pie=>slices( values     = temp4
                                            categories = temp6 ).
        cl_abap_unit_assert=>fail( `no exception` ).
      CATCH zabapdoc_cx_adoc_chart_error INTO lx_error.
        cl_abap_unit_assert=>assert_equals( exp = `Chart: a pie cannot show the negative value -2.5 of South`
                                            act = lx_error->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD all_zero.

    DATA temp6 TYPE zabapdoc_cl_adoc_chart=>ty_t_value.
    DATA temp7 LIKE LINE OF temp6.
    CLEAR temp6.
    temp7 = '0'.
    INSERT temp7 INTO TABLE temp6.
    temp7 = '0'.
    INSERT temp7 INTO TABLE temp6.
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_chart_pie=>slices( temp6 ) ).

  ENDMETHOD.

  METHOD quarter.

    " the first quarter: from the top to the right, clockwise
    DATA temp8 TYPE ty_t_segment.
    DATA temp9 LIKE LINE OF temp8.
    CLEAR temp8.
    CLEAR temp9.
    temp9-command = `M`.
    temp9-x = 100.
    temp9-y = 100.
    INSERT temp9 INTO TABLE temp8.
    CLEAR temp9.
    temp9-command = `L`.
    temp9-x = 100.
    temp9-y = 50.
    INSERT temp9 INTO TABLE temp8.
    CLEAR temp9.
    temp9-command = `A`.
    temp9-x = 150.
    temp9-y = 100.
    temp9-radius = 50.
    temp9-sweep = abap_true.
    INSERT temp9 INTO TABLE temp8.
    CLEAR temp9.
    temp9-command = `Z`.
    INSERT temp9 INTO TABLE temp8.
    cl_abap_unit_assert=>assert_equals(
        exp = temp8
        act = rounded( zabapdoc_cl_adoc_chart_pie=>path( cx     = 100
                                                         cy     = 100
                                                         radius = 50
                                                         from   = 0
                                                         to     = '0.25' ) ) ).

  ENDMETHOD.

  METHOD larger_than_half.

    " from the bottom round to the right: the longer arc
    DATA temp10 TYPE ty_t_segment.
    DATA temp11 LIKE LINE OF temp10.
    CLEAR temp10.
    CLEAR temp11.
    temp11-command = `M`.
    temp11-x = 100.
    temp11-y = 100.
    INSERT temp11 INTO TABLE temp10.
    CLEAR temp11.
    temp11-command = `L`.
    temp11-x = 100.
    temp11-y = 150.
    INSERT temp11 INTO TABLE temp10.
    CLEAR temp11.
    temp11-command = `A`.
    temp11-x = 150.
    temp11-y = 100.
    temp11-radius = 50.
    temp11-large = abap_true.
    temp11-sweep = abap_true.
    INSERT temp11 INTO TABLE temp10.
    CLEAR temp11.
    temp11-command = `Z`.
    INSERT temp11 INTO TABLE temp10.
    cl_abap_unit_assert=>assert_equals(
        exp = temp10
        act = rounded( zabapdoc_cl_adoc_chart_pie=>path( cx     = 100
                                                         cy     = 100
                                                         radius = 50
                                                         from   = '0.5'
                                                         to     = '1.25' ) ) ).

  ENDMETHOD.

  METHOD whole.

    " two halves, no line to the centre
    DATA temp12 TYPE ty_t_segment.
    DATA temp13 LIKE LINE OF temp12.
    CLEAR temp12.
    CLEAR temp13.
    temp13-command = `M`.
    temp13-x = 100.
    temp13-y = 50.
    INSERT temp13 INTO TABLE temp12.
    CLEAR temp13.
    temp13-command = `A`.
    temp13-x = 100.
    temp13-y = 150.
    temp13-radius = 50.
    temp13-sweep = abap_true.
    INSERT temp13 INTO TABLE temp12.
    CLEAR temp13.
    temp13-command = `A`.
    temp13-x = 100.
    temp13-y = 50.
    temp13-radius = 50.
    temp13-sweep = abap_true.
    INSERT temp13 INTO TABLE temp12.
    CLEAR temp13.
    temp13-command = `Z`.
    INSERT temp13 INTO TABLE temp12.
    cl_abap_unit_assert=>assert_equals(
        exp = temp12
        act = rounded( zabapdoc_cl_adoc_chart_pie=>path( cx     = 100
                                                         cy     = 100
                                                         radius = 50
                                                         from   = 0
                                                         to     = 1 ) ) ).

  ENDMETHOD.

  METHOD ring_segment.

    " the first quarter of a ring from 20 to 50: out along the outer
    " circle clockwise, in, back along the inner one
    DATA temp14 TYPE ty_t_segment.
    DATA temp15 LIKE LINE OF temp14.
    CLEAR temp14.
    CLEAR temp15.
    temp15-command = `M`.
    temp15-x = 100.
    temp15-y = 50.
    INSERT temp15 INTO TABLE temp14.
    CLEAR temp15.
    temp15-command = `A`.
    temp15-x = 150.
    temp15-y = 100.
    temp15-radius = 50.
    temp15-sweep = abap_true.
    INSERT temp15 INTO TABLE temp14.
    CLEAR temp15.
    temp15-command = `L`.
    temp15-x = 120.
    temp15-y = 100.
    INSERT temp15 INTO TABLE temp14.
    CLEAR temp15.
    temp15-command = `A`.
    temp15-x = 100.
    temp15-y = 80.
    temp15-radius = 20.
    INSERT temp15 INTO TABLE temp14.
    CLEAR temp15.
    temp15-command = `Z`.
    INSERT temp15 INTO TABLE temp14.
    cl_abap_unit_assert=>assert_equals(
        exp = temp14
        act = rounded( zabapdoc_cl_adoc_chart_pie=>path( cx     = 100
                                                         cy     = 100
                                                         radius = 50
                                                         from   = 0
                                                         to     = '0.25'
                                                         inner  = 20 ) ) ).

  ENDMETHOD.

  METHOD ring_whole.

    " the outer circle clockwise, the inner one the other way round
    DATA temp16 TYPE ty_t_segment.
    DATA temp17 LIKE LINE OF temp16.
    CLEAR temp16.
    CLEAR temp17.
    temp17-command = `M`.
    temp17-x = 100.
    temp17-y = 50.
    INSERT temp17 INTO TABLE temp16.
    CLEAR temp17.
    temp17-command = `A`.
    temp17-x = 100.
    temp17-y = 150.
    temp17-radius = 50.
    temp17-sweep = abap_true.
    INSERT temp17 INTO TABLE temp16.
    CLEAR temp17.
    temp17-command = `A`.
    temp17-x = 100.
    temp17-y = 50.
    temp17-radius = 50.
    temp17-sweep = abap_true.
    INSERT temp17 INTO TABLE temp16.
    CLEAR temp17.
    temp17-command = `Z`.
    INSERT temp17 INTO TABLE temp16.
    CLEAR temp17.
    temp17-command = `M`.
    temp17-x = 100.
    temp17-y = 80.
    INSERT temp17 INTO TABLE temp16.
    CLEAR temp17.
    temp17-command = `A`.
    temp17-x = 100.
    temp17-y = 120.
    temp17-radius = 20.
    INSERT temp17 INTO TABLE temp16.
    CLEAR temp17.
    temp17-command = `A`.
    temp17-x = 100.
    temp17-y = 80.
    temp17-radius = 20.
    INSERT temp17 INTO TABLE temp16.
    CLEAR temp17.
    temp17-command = `Z`.
    INSERT temp17 INTO TABLE temp16.
    cl_abap_unit_assert=>assert_equals(
        exp = temp16
        act = rounded( zabapdoc_cl_adoc_chart_pie=>path( cx     = 100
                                                         cy     = 100
                                                         radius = 50
                                                         from   = 0
                                                         to     = 1
                                                         inner  = 20 ) ) ).

  ENDMETHOD.

  METHOD point.

    DATA lv_x TYPE f.
    DATA lv_y TYPE f.
    DATA lv_x_rounded TYPE ty_rounded.
    DATA lv_y_rounded TYPE ty_rounded.

    " from the top, clockwise on the screen (y down)
    zabapdoc_cl_adoc_chart_pie=>point( EXPORTING cx     = 100
                                                 cy     = 100
                                                 radius = 50
                                                 share  = 0
                                       IMPORTING x      = lv_x
                                                 y      = lv_y ).
    lv_x_rounded = lv_x.
    lv_y_rounded = lv_y.
    cl_abap_unit_assert=>assert_equals( exp = 100
                                        act = lv_x_rounded ).
    cl_abap_unit_assert=>assert_equals( exp = 50
                                        act = lv_y_rounded ).

    zabapdoc_cl_adoc_chart_pie=>point( EXPORTING cx     = 100
                                                 cy     = 100
                                                 radius = 50
                                                 share  = '0.25'
                                       IMPORTING x      = lv_x
                                                 y      = lv_y ).
    lv_x_rounded = lv_x.
    lv_y_rounded = lv_y.
    cl_abap_unit_assert=>assert_equals( exp = 150
                                        act = lv_x_rounded ).
    cl_abap_unit_assert=>assert_equals( exp = 100
                                        act = lv_y_rounded ).

    zabapdoc_cl_adoc_chart_pie=>point( EXPORTING cx     = 100
                                                 cy     = 100
                                                 radius = 50
                                                 share  = '0.75'
                                       IMPORTING x      = lv_x
                                                 y      = lv_y ).
    lv_x_rounded = lv_x.
    lv_y_rounded = lv_y.
    cl_abap_unit_assert=>assert_equals( exp = 50
                                        act = lv_x_rounded ).
    cl_abap_unit_assert=>assert_equals( exp = 100
                                        act = lv_y_rounded ).

  ENDMETHOD.

  METHOD nearly_whole.

    " one in a million is left: the ends of a single arc would be the same
    " point in the SVG, and an arc between them is not drawn at all - two arcs,
    " the first to the point in the middle
    DATA temp18 TYPE ty_t_segment.
    DATA temp19 LIKE LINE OF temp18.
    CLEAR temp18.
    CLEAR temp19.
    temp19-command = `M`.
    temp19-x = 100.
    temp19-y = 100.
    INSERT temp19 INTO TABLE temp18.
    CLEAR temp19.
    temp19-command = `L`.
    temp19-x = 100.
    temp19-y = 50.
    INSERT temp19 INTO TABLE temp18.
    CLEAR temp19.
    temp19-command = `A`.
    temp19-x = 100.
    temp19-y = 150.
    temp19-radius = 50.
    temp19-sweep = abap_true.
    INSERT temp19 INTO TABLE temp18.
    CLEAR temp19.
    temp19-command = `A`.
    temp19-x = 100.
    temp19-y = 50.
    temp19-radius = 50.
    temp19-sweep = abap_true.
    INSERT temp19 INTO TABLE temp18.
    CLEAR temp19.
    temp19-command = `Z`.
    INSERT temp19 INTO TABLE temp18.
    cl_abap_unit_assert=>assert_equals(
        exp = temp18
        act = rounded( zabapdoc_cl_adoc_chart_pie=>path( cx     = 100
                                                         cy     = 100
                                                         radius = 50
                                                         from   = 0
                                                         to     = '0.999999' ) ) ).

  ENDMETHOD.

  METHOD nearly_whole_ring.

    DATA temp20 TYPE ty_t_segment.
    DATA temp21 LIKE LINE OF temp20.
    CLEAR temp20.
    CLEAR temp21.
    temp21-command = `M`.
    temp21-x = 100.
    temp21-y = 50.
    INSERT temp21 INTO TABLE temp20.
    CLEAR temp21.
    temp21-command = `A`.
    temp21-x = 100.
    temp21-y = 150.
    temp21-radius = 50.
    temp21-sweep = abap_true.
    INSERT temp21 INTO TABLE temp20.
    CLEAR temp21.
    temp21-command = `A`.
    temp21-x = 100.
    temp21-y = 50.
    temp21-radius = 50.
    temp21-sweep = abap_true.
    INSERT temp21 INTO TABLE temp20.
    CLEAR temp21.
    temp21-command = `L`.
    temp21-x = 100.
    temp21-y = 80.
    INSERT temp21 INTO TABLE temp20.
    CLEAR temp21.
    temp21-command = `A`.
    temp21-x = 100.
    temp21-y = 120.
    temp21-radius = 20.
    INSERT temp21 INTO TABLE temp20.
    CLEAR temp21.
    temp21-command = `A`.
    temp21-x = 100.
    temp21-y = 80.
    temp21-radius = 20.
    INSERT temp21 INTO TABLE temp20.
    CLEAR temp21.
    temp21-command = `Z`.
    INSERT temp21 INTO TABLE temp20.
    cl_abap_unit_assert=>assert_equals(
        exp = temp20
        act = rounded( zabapdoc_cl_adoc_chart_pie=>path( cx     = 100
                                                         cy     = 100
                                                         radius = 50
                                                         from   = 0
                                                         to     = '0.999999'
                                                         inner  = 20 ) ) ).

  ENDMETHOD.

  METHOD percent.

    cl_abap_unit_assert=>assert_equals( exp = `42 %`
                                        act = zabapdoc_cl_adoc_chart_pie=>percent( '42.4' ) ).
    cl_abap_unit_assert=>assert_equals( exp = `1 %`
                                        act = zabapdoc_cl_adoc_chart_pie=>percent( '0.5' ) ).
    cl_abap_unit_assert=>assert_equals( exp = `1 %`
                                        act = zabapdoc_cl_adoc_chart_pie=>percent( '0.7' ) ).
    cl_abap_unit_assert=>assert_equals( exp = `<1 %`
                                        act = zabapdoc_cl_adoc_chart_pie=>percent( '0.4' ) ).
    cl_abap_unit_assert=>assert_equals( exp = `100 %`
                                        act = zabapdoc_cl_adoc_chart_pie=>percent( 100 ) ).
    " not the whole circle: another slice stands beside it
    cl_abap_unit_assert=>assert_equals( exp = `>99 %`
                                        act = zabapdoc_cl_adoc_chart_pie=>percent( '99.9' ) ).
    cl_abap_unit_assert=>assert_equals( exp = `99 %`
                                        act = zabapdoc_cl_adoc_chart_pie=>percent( '99.4' ) ).

  ENDMETHOD.

ENDCLASS.
