CLASS ltcl_scale DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    TYPES ty_t_tick TYPE zabapdoc_cl_adoc_chart_scale=>ty_t_tick.

    "! The ticks of a range, with 5 steps wanted
    METHODS ticks
      IMPORTING
        !min          TYPE f
        !max          TYPE f
        zero          TYPE abap_bool DEFAULT abap_false
        !count        TYPE i DEFAULT 5
      RETURNING
        VALUE(result) TYPE ty_t_tick.

    METHODS zero_to_hundred FOR TESTING.
    METHODS zero_to_seven FOR TESTING.
    METHODS negative_to_positive FOR TESTING.
    METHODS negative_only FOR TESTING.
    METHODS negative_with_zero FOR TESTING.
    METHODS zero_only FOR TESTING.
    METHODS one_value FOR TESTING.
    METHODS small FOR TESTING.
    METHODS narrow FOR TESTING.
    METHODS large FOR TESTING.
    METHODS far_from_zero FOR TESTING.
    METHODS tiny_around_zero FOR TESTING.
    METHODS zero_included FOR TESTING.
    METHODS count_reached FOR TESTING.
    METHODS reversed FOR TESTING.
    METHODS position FOR TESTING.
    METHODS bands_one FOR TESTING.
    METHODS bands_three FOR TESTING.
    METHODS bands_twelve FOR TESTING.

ENDCLASS.


CLASS ltcl_scale IMPLEMENTATION.

  METHOD ticks.

    result = zabapdoc_cl_adoc_chart_scale=>linear( min   = min
                                                   max   = max
                                                   count = count
                                                   zero  = zero )->ticks( ).

  ENDMETHOD.

  METHOD zero_to_hundred.

    DATA temp1 TYPE ty_t_tick.
    DATA temp2 LIKE LINE OF temp1.
    CLEAR temp1.
    temp2 = '0'.
    INSERT temp2 INTO TABLE temp1.
    temp2 = '20'.
    INSERT temp2 INTO TABLE temp1.
    temp2 = '40'.
    INSERT temp2 INTO TABLE temp1.
    temp2 = '60'.
    INSERT temp2 INTO TABLE temp1.
    temp2 = '80'.
    INSERT temp2 INTO TABLE temp1.
    temp2 = '100'.
    INSERT temp2 INTO TABLE temp1.
    cl_abap_unit_assert=>assert_equals( exp = temp1
                                        act = ticks( min = 0
                                                     max = 100 ) ).

  ENDMETHOD.

  METHOD zero_to_seven.

    DATA temp3 TYPE ty_t_tick.
    DATA temp4 LIKE LINE OF temp3.
    CLEAR temp3.
    temp4 = '0'.
    INSERT temp4 INTO TABLE temp3.
    temp4 = '1'.
    INSERT temp4 INTO TABLE temp3.
    temp4 = '2'.
    INSERT temp4 INTO TABLE temp3.
    temp4 = '3'.
    INSERT temp4 INTO TABLE temp3.
    temp4 = '4'.
    INSERT temp4 INTO TABLE temp3.
    temp4 = '5'.
    INSERT temp4 INTO TABLE temp3.
    temp4 = '6'.
    INSERT temp4 INTO TABLE temp3.
    temp4 = '7'.
    INSERT temp4 INTO TABLE temp3.
    cl_abap_unit_assert=>assert_equals( exp = temp3
                                        act = ticks( min = 0
                                                     max = 7 ) ).

  ENDMETHOD.

  METHOD negative_to_positive.

    DATA temp5 TYPE ty_t_tick.
    DATA temp6 LIKE LINE OF temp5.
    CLEAR temp5.
    temp6 = '-40'.
    INSERT temp6 INTO TABLE temp5.
    temp6 = '-20'.
    INSERT temp6 INTO TABLE temp5.
    temp6 = '0'.
    INSERT temp6 INTO TABLE temp5.
    temp6 = '20'.
    INSERT temp6 INTO TABLE temp5.
    temp6 = '40'.
    INSERT temp6 INTO TABLE temp5.
    temp6 = '60'.
    INSERT temp6 INTO TABLE temp5.
    temp6 = '80'.
    INSERT temp6 INTO TABLE temp5.
    cl_abap_unit_assert=>assert_equals( exp = temp5
                                        act = ticks( min = -35
                                                     max = 80 ) ).

  ENDMETHOD.

  METHOD negative_only.

    DATA temp7 TYPE ty_t_tick.
    DATA temp8 LIKE LINE OF temp7.
    CLEAR temp7.
    temp8 = '-80'.
    INSERT temp8 INTO TABLE temp7.
    temp8 = '-70'.
    INSERT temp8 INTO TABLE temp7.
    temp8 = '-60'.
    INSERT temp8 INTO TABLE temp7.
    temp8 = '-50'.
    INSERT temp8 INTO TABLE temp7.
    temp8 = '-40'.
    INSERT temp8 INTO TABLE temp7.
    temp8 = '-30'.
    INSERT temp8 INTO TABLE temp7.
    temp8 = '-20'.
    INSERT temp8 INTO TABLE temp7.
    temp8 = '-10'.
    INSERT temp8 INTO TABLE temp7.
    cl_abap_unit_assert=>assert_equals(
        exp = temp7
        act = ticks( min = -80
                     max = -10 ) ).

  ENDMETHOD.

  METHOD negative_with_zero.

    DATA temp9 TYPE ty_t_tick.
    DATA temp10 LIKE LINE OF temp9.
    CLEAR temp9.
    temp10 = '-80'.
    INSERT temp10 INTO TABLE temp9.
    temp10 = '-60'.
    INSERT temp10 INTO TABLE temp9.
    temp10 = '-40'.
    INSERT temp10 INTO TABLE temp9.
    temp10 = '-20'.
    INSERT temp10 INTO TABLE temp9.
    temp10 = '0'.
    INSERT temp10 INTO TABLE temp9.
    cl_abap_unit_assert=>assert_equals( exp = temp9
                                        act = ticks( min  = -80
                                                     max  = -10
                                                     zero = abap_true ) ).

  ENDMETHOD.

  METHOD zero_only.

    " nothing but zero: 0 to 1
    DATA temp11 TYPE ty_t_tick.
    DATA temp12 LIKE LINE OF temp11.
    CLEAR temp11.
    temp12 = '0'.
    INSERT temp12 INTO TABLE temp11.
    temp12 = '0.2'.
    INSERT temp12 INTO TABLE temp11.
    temp12 = '0.4'.
    INSERT temp12 INTO TABLE temp11.
    temp12 = '0.6'.
    INSERT temp12 INTO TABLE temp11.
    temp12 = '0.8'.
    INSERT temp12 INTO TABLE temp11.
    temp12 = '1'.
    INSERT temp12 INTO TABLE temp11.
    cl_abap_unit_assert=>assert_equals(
        exp = temp11
        act = ticks( min = 0
                     max = 0 ) ).

  ENDMETHOD.

  METHOD one_value.

    " a single value is shown against zero
    DATA temp13 TYPE ty_t_tick.
    DATA temp14 LIKE LINE OF temp13.
    DATA temp15 TYPE ty_t_tick.
    DATA temp16 LIKE LINE OF temp15.
    CLEAR temp13.
    temp14 = '0'.
    INSERT temp14 INTO TABLE temp13.
    temp14 = '10'.
    INSERT temp14 INTO TABLE temp13.
    temp14 = '20'.
    INSERT temp14 INTO TABLE temp13.
    temp14 = '30'.
    INSERT temp14 INTO TABLE temp13.
    temp14 = '40'.
    INSERT temp14 INTO TABLE temp13.
    temp14 = '50'.
    INSERT temp14 INTO TABLE temp13.
    cl_abap_unit_assert=>assert_equals( exp = temp13
                                        act = ticks( min = 42
                                                     max = 42 ) ).
    CLEAR temp15.
    temp16 = '-50'.
    INSERT temp16 INTO TABLE temp15.
    temp16 = '-40'.
    INSERT temp16 INTO TABLE temp15.
    temp16 = '-30'.
    INSERT temp16 INTO TABLE temp15.
    temp16 = '-20'.
    INSERT temp16 INTO TABLE temp15.
    temp16 = '-10'.
    INSERT temp16 INTO TABLE temp15.
    temp16 = '0'.
    INSERT temp16 INTO TABLE temp15.
    cl_abap_unit_assert=>assert_equals( exp = temp15
                                        act = ticks( min = -42
                                                     max = -42 ) ).

  ENDMETHOD.

  METHOD small.

    DATA temp17 TYPE ty_t_tick.
    DATA temp18 LIKE LINE OF temp17.
    CLEAR temp17.
    temp18 = '0'.
    INSERT temp18 INTO TABLE temp17.
    temp18 = '0.002'.
    INSERT temp18 INTO TABLE temp17.
    temp18 = '0.004'.
    INSERT temp18 INTO TABLE temp17.
    temp18 = '0.006'.
    INSERT temp18 INTO TABLE temp17.
    temp18 = '0.008'.
    INSERT temp18 INTO TABLE temp17.
    temp18 = '0.01'.
    INSERT temp18 INTO TABLE temp17.
    cl_abap_unit_assert=>assert_equals(
        exp = temp17
        act = ticks( min = '0.001'
                     max = '0.009' ) ).

  ENDMETHOD.

  METHOD narrow.

    " no tick reads 1.5200000000000002
    DATA temp19 TYPE ty_t_tick.
    DATA temp20 LIKE LINE OF temp19.
    CLEAR temp19.
    temp20 = '1.5'.
    INSERT temp20 INTO TABLE temp19.
    temp20 = '1.52'.
    INSERT temp20 INTO TABLE temp19.
    temp20 = '1.54'.
    INSERT temp20 INTO TABLE temp19.
    temp20 = '1.56'.
    INSERT temp20 INTO TABLE temp19.
    temp20 = '1.58'.
    INSERT temp20 INTO TABLE temp19.
    temp20 = '1.6'.
    INSERT temp20 INTO TABLE temp19.
    cl_abap_unit_assert=>assert_equals(
        exp = temp19
        act = ticks( min = '1.5'
                     max = '1.6' ) ).

  ENDMETHOD.

  METHOD large.

    DATA temp21 TYPE ty_t_tick.
    DATA temp22 LIKE LINE OF temp21.
    CLEAR temp21.
    temp22 = '0'.
    INSERT temp22 INTO TABLE temp21.
    temp22 = '2E11'.
    INSERT temp22 INTO TABLE temp21.
    temp22 = '4E11'.
    INSERT temp22 INTO TABLE temp21.
    temp22 = '6E11'.
    INSERT temp22 INTO TABLE temp21.
    temp22 = '8E11'.
    INSERT temp22 INTO TABLE temp21.
    temp22 = '1E12'.
    INSERT temp22 INTO TABLE temp21.
    cl_abap_unit_assert=>assert_equals(
        exp = temp21
        act = ticks( min = 0
                     max = '1E12' ) ).

  ENDMETHOD.

  METHOD far_from_zero.

    " a narrow range far from zero - a scatter chart of large numbers: the
    " first tick is more steps from zero than a whole number of 4 bytes holds
    DATA temp23 TYPE ty_t_tick.
    DATA temp24 LIKE LINE OF temp23.
    CLEAR temp23.
    temp24 = '3000000000'.
    INSERT temp24 INTO TABLE temp23.
    temp24 = '3000000000.5'.
    INSERT temp24 INTO TABLE temp23.
    temp24 = '3000000001'.
    INSERT temp24 INTO TABLE temp23.
    temp24 = '3000000001.5'.
    INSERT temp24 INTO TABLE temp23.
    temp24 = '3000000002'.
    INSERT temp24 INTO TABLE temp23.
    temp24 = '3000000002.5'.
    INSERT temp24 INTO TABLE temp23.
    temp24 = '3000000003'.
    INSERT temp24 INTO TABLE temp23.
    cl_abap_unit_assert=>assert_equals(
        exp = temp23
        act = ticks( min = '3000000000'
                     max = '3000000003' ) ).

  ENDMETHOD.

  METHOD tiny_around_zero.

    DATA temp25 TYPE ty_t_tick.
    DATA temp26 LIKE LINE OF temp25.
    CLEAR temp25.
    temp26 = '-3E-5'.
    INSERT temp26 INTO TABLE temp25.
    temp26 = '-2E-5'.
    INSERT temp26 INTO TABLE temp25.
    temp26 = '-1E-5'.
    INSERT temp26 INTO TABLE temp25.
    temp26 = '0'.
    INSERT temp26 INTO TABLE temp25.
    temp26 = '1E-5'.
    INSERT temp26 INTO TABLE temp25.
    temp26 = '2E-5'.
    INSERT temp26 INTO TABLE temp25.
    temp26 = '3E-5'.
    INSERT temp26 INTO TABLE temp25.
    cl_abap_unit_assert=>assert_equals(
        exp = temp25
        act = ticks( min = '-2.5E-5'
                     max = '2.5E-5' ) ).

  ENDMETHOD.

  METHOD zero_included.

    DATA temp27 TYPE ty_t_tick.
    DATA temp28 LIKE LINE OF temp27.
    DATA temp29 TYPE ty_t_tick.
    DATA temp30 LIKE LINE OF temp29.
    CLEAR temp27.
    temp28 = '0'.
    INSERT temp28 INTO TABLE temp27.
    temp28 = '20'.
    INSERT temp28 INTO TABLE temp27.
    temp28 = '40'.
    INSERT temp28 INTO TABLE temp27.
    temp28 = '60'.
    INSERT temp28 INTO TABLE temp27.
    temp28 = '80'.
    INSERT temp28 INTO TABLE temp27.
    temp28 = '100'.
    INSERT temp28 INTO TABLE temp27.
    cl_abap_unit_assert=>assert_equals( exp = temp27
                                        act = ticks( min  = 30
                                                     max  = 100
                                                     zero = abap_true ) ).
    CLEAR temp29.
    temp30 = '30'.
    INSERT temp30 INTO TABLE temp29.
    temp30 = '40'.
    INSERT temp30 INTO TABLE temp29.
    temp30 = '50'.
    INSERT temp30 INTO TABLE temp29.
    temp30 = '60'.
    INSERT temp30 INTO TABLE temp29.
    temp30 = '70'.
    INSERT temp30 INTO TABLE temp29.
    temp30 = '80'.
    INSERT temp30 INTO TABLE temp29.
    temp30 = '90'.
    INSERT temp30 INTO TABLE temp29.
    temp30 = '100'.
    INSERT temp30 INTO TABLE temp29.
    cl_abap_unit_assert=>assert_equals( exp = temp29
                                        act = ticks( min = 30
                                                     max = 100 ) ).

  ENDMETHOD.

  METHOD count_reached.

    " fewer steps wanted, a larger step
    DATA temp31 TYPE ty_t_tick.
    DATA temp32 LIKE LINE OF temp31.
    DATA temp33 TYPE ty_t_tick.
    DATA temp34 LIKE LINE OF temp33.
    DATA temp35 TYPE ty_t_tick.
    DATA temp36 LIKE LINE OF temp35.
    CLEAR temp31.
    temp32 = '0'.
    INSERT temp32 INTO TABLE temp31.
    temp32 = '50'.
    INSERT temp32 INTO TABLE temp31.
    temp32 = '100'.
    INSERT temp32 INTO TABLE temp31.
    cl_abap_unit_assert=>assert_equals( exp = temp31
                                        act = ticks( min   = 0
                                                     max   = 100
                                                     count = 2 ) ).
    CLEAR temp33.
    temp34 = '0'.
    INSERT temp34 INTO TABLE temp33.
    temp34 = '100'.
    INSERT temp34 INTO TABLE temp33.
    cl_abap_unit_assert=>assert_equals( exp = temp33
                                        act = ticks( min   = 0
                                                     max   = 100
                                                     count = 1 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 11
                                        act = lines( ticks( min   = 0
                                                            max   = 100
                                                            count = 10 ) ) ).
    " no steps wanted counts as one
    CLEAR temp35.
    temp36 = '0'.
    INSERT temp36 INTO TABLE temp35.
    temp36 = '100'.
    INSERT temp36 INTO TABLE temp35.
    cl_abap_unit_assert=>assert_equals( exp = temp35
                                        act = ticks( min   = 0
                                                     max   = 100
                                                     count = 0 ) ).

  ENDMETHOD.

  METHOD reversed.

    " minimum and maximum the wrong way round
    DATA temp37 TYPE ty_t_tick.
    DATA temp38 LIKE LINE OF temp37.
    CLEAR temp37.
    temp38 = '0'.
    INSERT temp38 INTO TABLE temp37.
    temp38 = '20'.
    INSERT temp38 INTO TABLE temp37.
    temp38 = '40'.
    INSERT temp38 INTO TABLE temp37.
    temp38 = '60'.
    INSERT temp38 INTO TABLE temp37.
    temp38 = '80'.
    INSERT temp38 INTO TABLE temp37.
    temp38 = '100'.
    INSERT temp38 INTO TABLE temp37.
    cl_abap_unit_assert=>assert_equals( exp = temp37
                                        act = ticks( min = 100
                                                     max = 0 ) ).

  ENDMETHOD.

  METHOD position.

    DATA lo_scale TYPE REF TO zabapdoc_cl_adoc_chart_scale.
    lo_scale = zabapdoc_cl_adoc_chart_scale=>linear( min = -35
                                                           max = 80 ).
    cl_abap_unit_assert=>assert_equals( exp = 20
                                        act = lo_scale->step( ) ).
    cl_abap_unit_assert=>assert_equals( exp = -40
                                        act = lo_scale->minimum( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 80
                                        act = lo_scale->maximum( ) ).
    " a vertical axis: -40 at 300, 80 at 60
    lo_scale->set_range( from = 300
                         to   = 60 ).
    cl_abap_unit_assert=>assert_equals( exp = 300
                                        act = lo_scale->position( -40 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 220
                                        act = lo_scale->position( 0 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 60
                                        act = lo_scale->position( 80 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 250
                                        act = lo_scale->position( -15 ) ).

  ENDMETHOD.

  METHOD bands_one.

    DATA temp39 TYPE zabapdoc_cl_adoc_chart_scale=>ty_t_band.
    DATA temp40 LIKE LINE OF temp39.
    CLEAR temp39.
    temp40-start = 50.
    temp40-width = 500.
    temp40-inner_start = 100.
    temp40-inner_width = 400.
    temp40-center = 300.
    INSERT temp40 INTO TABLE temp39.
    cl_abap_unit_assert=>assert_equals(
        exp = temp39
        act = zabapdoc_cl_adoc_chart_scale=>bands( count = 1
                                                   from  = 50
                                                   to    = 550 ) ).

  ENDMETHOD.

  METHOD bands_three.

    DATA temp41 TYPE zabapdoc_cl_adoc_chart_scale=>ty_t_band.
    DATA temp42 LIKE LINE OF temp41.
    CLEAR temp41.
    temp42-start = 0.
    temp42-width = 100.
    temp42-inner_start = 10.
    temp42-inner_width = 80.
    temp42-center = 50.
    INSERT temp42 INTO TABLE temp41.
    temp42-start = 100.
    temp42-width = 100.
    temp42-inner_start = 110.
    temp42-inner_width = 80.
    temp42-center = 150.
    INSERT temp42 INTO TABLE temp41.
    temp42-start = 200.
    temp42-width = 100.
    temp42-inner_start = 210.
    temp42-inner_width = 80.
    temp42-center = 250.
    INSERT temp42 INTO TABLE temp41.
    cl_abap_unit_assert=>assert_equals(
        exp = temp41
        act = zabapdoc_cl_adoc_chart_scale=>bands( count = 3
                                                   from  = 0
                                                   to    = 300 ) ).

  ENDMETHOD.

  METHOD bands_twelve.

    DATA lt_band TYPE zabapdoc_cl_adoc_chart_scale=>ty_t_band.
    DATA temp43 TYPE zabapdoc_cl_adoc_chart_scale=>ty_s_band.
    FIELD-SYMBOLS <temp1> LIKE LINE OF lt_band.
    DATA temp2 LIKE sy-tabix.
    lt_band = zabapdoc_cl_adoc_chart_scale=>bands( count   = 12
                                                         from    = 40
                                                         to      = 640
                                                         padding = '0.5' ).
    cl_abap_unit_assert=>assert_equals( exp = 12
                                        act = lines( lt_band ) ).
    CLEAR temp43.
    temp43-start = 590.
    temp43-width = 50.
    temp43-inner_start = '602.5'.
    temp43-inner_width = 25.
    temp43-center = 615.
    temp2 = sy-tabix.
    READ TABLE lt_band INDEX 12 ASSIGNING <temp1>.
    sy-tabix = temp2.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = temp43
                                        act = <temp1> ).
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_chart_scale=>bands( count = 0
                                                                              from  = 0
                                                                              to    = 100 ) ).

  ENDMETHOD.

ENDCLASS.
