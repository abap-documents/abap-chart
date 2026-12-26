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

    cl_abap_unit_assert=>assert_equals( exp = VALUE ty_t_tick( ( '0' ) ( '20' ) ( '40' ) ( '60' ) ( '80' ) ( '100' ) )
                                        act = ticks( min = 0
                                                     max = 100 ) ).

  ENDMETHOD.

  METHOD zero_to_seven.

    cl_abap_unit_assert=>assert_equals( exp = VALUE ty_t_tick( ( '0' ) ( '1' ) ( '2' ) ( '3' ) ( '4' ) ( '5' ) ( '6' ) ( '7' ) )
                                        act = ticks( min = 0
                                                     max = 7 ) ).

  ENDMETHOD.

  METHOD negative_to_positive.

    cl_abap_unit_assert=>assert_equals( exp = VALUE ty_t_tick( ( '-40' ) ( '-20' ) ( '0' ) ( '20' ) ( '40' ) ( '60' ) ( '80' ) )
                                        act = ticks( min = -35
                                                     max = 80 ) ).

  ENDMETHOD.

  METHOD negative_only.

    cl_abap_unit_assert=>assert_equals(
        exp = VALUE ty_t_tick( ( '-80' ) ( '-70' ) ( '-60' ) ( '-50' ) ( '-40' ) ( '-30' ) ( '-20' ) ( '-10' ) )
        act = ticks( min = -80
                     max = -10 ) ).

  ENDMETHOD.

  METHOD negative_with_zero.

    cl_abap_unit_assert=>assert_equals( exp = VALUE ty_t_tick( ( '-80' ) ( '-60' ) ( '-40' ) ( '-20' ) ( '0' ) )
                                        act = ticks( min  = -80
                                                     max  = -10
                                                     zero = abap_true ) ).

  ENDMETHOD.

  METHOD zero_only.

    " nothing but zero: 0 to 1
    cl_abap_unit_assert=>assert_equals(
        exp = VALUE ty_t_tick( ( '0' ) ( '0.2' ) ( '0.4' ) ( '0.6' ) ( '0.8' ) ( '1' ) )
        act = ticks( min = 0
                     max = 0 ) ).

  ENDMETHOD.

  METHOD one_value.

    " a single value is shown against zero
    cl_abap_unit_assert=>assert_equals( exp = VALUE ty_t_tick( ( '0' ) ( '10' ) ( '20' ) ( '30' ) ( '40' ) ( '50' ) )
                                        act = ticks( min = 42
                                                     max = 42 ) ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE ty_t_tick( ( '-50' ) ( '-40' ) ( '-30' ) ( '-20' ) ( '-10' ) ( '0' ) )
                                        act = ticks( min = -42
                                                     max = -42 ) ).

  ENDMETHOD.

  METHOD small.

    cl_abap_unit_assert=>assert_equals(
        exp = VALUE ty_t_tick( ( '0' ) ( '0.002' ) ( '0.004' ) ( '0.006' ) ( '0.008' ) ( '0.01' ) )
        act = ticks( min = '0.001'
                     max = '0.009' ) ).

  ENDMETHOD.

  METHOD narrow.

    " no tick reads 1.5200000000000002
    cl_abap_unit_assert=>assert_equals(
        exp = VALUE ty_t_tick( ( '1.5' ) ( '1.52' ) ( '1.54' ) ( '1.56' ) ( '1.58' ) ( '1.6' ) )
        act = ticks( min = '1.5'
                     max = '1.6' ) ).

  ENDMETHOD.

  METHOD large.

    cl_abap_unit_assert=>assert_equals(
        exp = VALUE ty_t_tick( ( '0' ) ( '2E11' ) ( '4E11' ) ( '6E11' ) ( '8E11' ) ( '1E12' ) )
        act = ticks( min = 0
                     max = '1E12' ) ).

  ENDMETHOD.

  METHOD far_from_zero.

    " a narrow range far from zero - a scatter chart of large numbers: the
    " first tick is more steps from zero than a whole number of 4 bytes holds
    cl_abap_unit_assert=>assert_equals(
        exp = VALUE ty_t_tick( ( '3000000000' ) ( '3000000000.5' ) ( '3000000001' ) ( '3000000001.5' )
                               ( '3000000002' ) ( '3000000002.5' ) ( '3000000003' ) )
        act = ticks( min = '3000000000'
                     max = '3000000003' ) ).

  ENDMETHOD.

  METHOD tiny_around_zero.

    cl_abap_unit_assert=>assert_equals(
        exp = VALUE ty_t_tick( ( '-3E-5' ) ( '-2E-5' ) ( '-1E-5' ) ( '0' ) ( '1E-5' ) ( '2E-5' ) ( '3E-5' ) )
        act = ticks( min = '-2.5E-5'
                     max = '2.5E-5' ) ).

  ENDMETHOD.

  METHOD zero_included.

    cl_abap_unit_assert=>assert_equals( exp = VALUE ty_t_tick( ( '0' ) ( '20' ) ( '40' ) ( '60' ) ( '80' ) ( '100' ) )
                                        act = ticks( min  = 30
                                                     max  = 100
                                                     zero = abap_true ) ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE ty_t_tick( ( '30' ) ( '40' ) ( '50' ) ( '60' ) ( '70' ) ( '80' ) ( '90' ) ( '100' ) )
                                        act = ticks( min = 30
                                                     max = 100 ) ).

  ENDMETHOD.

  METHOD count_reached.

    " fewer steps wanted, a larger step
    cl_abap_unit_assert=>assert_equals( exp = VALUE ty_t_tick( ( '0' ) ( '50' ) ( '100' ) )
                                        act = ticks( min   = 0
                                                     max   = 100
                                                     count = 2 ) ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE ty_t_tick( ( '0' ) ( '100' ) )
                                        act = ticks( min   = 0
                                                     max   = 100
                                                     count = 1 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 11
                                        act = lines( ticks( min   = 0
                                                            max   = 100
                                                            count = 10 ) ) ).
    " no steps wanted counts as one
    cl_abap_unit_assert=>assert_equals( exp = VALUE ty_t_tick( ( '0' ) ( '100' ) )
                                        act = ticks( min   = 0
                                                     max   = 100
                                                     count = 0 ) ).

  ENDMETHOD.

  METHOD reversed.

    " minimum and maximum the wrong way round
    cl_abap_unit_assert=>assert_equals( exp = VALUE ty_t_tick( ( '0' ) ( '20' ) ( '40' ) ( '60' ) ( '80' ) ( '100' ) )
                                        act = ticks( min = 100
                                                     max = 0 ) ).

  ENDMETHOD.

  METHOD position.

    DATA(lo_scale) = zabapdoc_cl_adoc_chart_scale=>linear( min = -35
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

    cl_abap_unit_assert=>assert_equals(
        exp = VALUE zabapdoc_cl_adoc_chart_scale=>ty_t_band(
                  ( start = 50 width = 500 inner_start = 100 inner_width = 400 center = 300 ) )
        act = zabapdoc_cl_adoc_chart_scale=>bands( count = 1
                                                   from  = 50
                                                   to    = 550 ) ).

  ENDMETHOD.

  METHOD bands_three.

    cl_abap_unit_assert=>assert_equals(
        exp = VALUE zabapdoc_cl_adoc_chart_scale=>ty_t_band(
                  ( start = 0   width = 100 inner_start = 10  inner_width = 80 center = 50 )
                  ( start = 100 width = 100 inner_start = 110 inner_width = 80 center = 150 )
                  ( start = 200 width = 100 inner_start = 210 inner_width = 80 center = 250 ) )
        act = zabapdoc_cl_adoc_chart_scale=>bands( count = 3
                                                   from  = 0
                                                   to    = 300 ) ).

  ENDMETHOD.

  METHOD bands_twelve.

    DATA(lt_band) = zabapdoc_cl_adoc_chart_scale=>bands( count   = 12
                                                         from    = 40
                                                         to      = 640
                                                         padding = '0.5' ).
    cl_abap_unit_assert=>assert_equals( exp = 12
                                        act = lines( lt_band ) ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE zabapdoc_cl_adoc_chart_scale=>ty_s_band(
                                                        start       = 590
                                                        width       = 50
                                                        inner_start = '602.5'
                                                        inner_width = 25
                                                        center      = 615 )
                                        act = lt_band[ 12 ] ).
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_chart_scale=>bands( count = 0
                                                                              from  = 0
                                                                              to    = 100 ) ).

  ENDMETHOD.

ENDCLASS.
