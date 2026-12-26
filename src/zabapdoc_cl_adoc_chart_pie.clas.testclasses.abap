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
    TYPES ty_t_segment TYPE STANDARD TABLE OF ty_s_segment WITH EMPTY KEY.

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

    LOOP AT path INTO DATA(ls_segment).
      INSERT VALUE #( command = ls_segment-command
                      x       = ls_segment-x
                      y       = ls_segment-y
                      radius  = ls_segment-radius
                      large   = ls_segment-large
                      sweep   = ls_segment-sweep ) INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD slices.

    " a zero value is left out; the shares add up from the top
    cl_abap_unit_assert=>assert_equals(
        exp = VALUE zabapdoc_cl_adoc_chart_pie=>ty_t_slice(
                  ( category = 1 from = 0      to = '0.5'  percent = 50 )
                  ( category = 3 from = '0.5'  to = '0.75' percent = 25 )
                  ( category = 4 from = '0.75' to = 1      percent = 25 ) )
        act = zabapdoc_cl_adoc_chart_pie=>slices( VALUE #( ( '60' ) ( '0' ) ( '30' ) ( '30' ) ) ) ).

  ENDMETHOD.

  METHOD negative.

    TRY.
        zabapdoc_cl_adoc_chart_pie=>slices( values     = VALUE #( ( '10' ) ( '-2.5' ) )
                                            categories = VALUE #( ( `North` ) ( `South` ) ) ).
        cl_abap_unit_assert=>fail( `no exception` ).
      CATCH zabapdoc_cx_adoc_chart_error INTO DATA(lx_error).
        cl_abap_unit_assert=>assert_equals( exp = `Chart: a pie cannot show the negative value -2.5 of South`
                                            act = lx_error->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD all_zero.

    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_chart_pie=>slices( VALUE #( ( '0' ) ( '0' ) ) ) ).

  ENDMETHOD.

  METHOD quarter.

    " the first quarter: from the top to the right, clockwise
    cl_abap_unit_assert=>assert_equals(
        exp = VALUE ty_t_segment( ( command = `M` x = 100 y = 100 )
                                  ( command = `L` x = 100 y = 50 )
                                  ( command = `A` x = 150 y = 100 radius = 50 sweep = abap_true )
                                  ( command = `Z` ) )
        act = rounded( zabapdoc_cl_adoc_chart_pie=>path( cx     = 100
                                                         cy     = 100
                                                         radius = 50
                                                         from   = 0
                                                         to     = '0.25' ) ) ).

  ENDMETHOD.

  METHOD larger_than_half.

    " from the bottom round to the right: the longer arc
    cl_abap_unit_assert=>assert_equals(
        exp = VALUE ty_t_segment( ( command = `M` x = 100 y = 100 )
                                  ( command = `L` x = 100 y = 150 )
                                  ( command = `A` x = 150 y = 100 radius = 50 large = abap_true sweep = abap_true )
                                  ( command = `Z` ) )
        act = rounded( zabapdoc_cl_adoc_chart_pie=>path( cx     = 100
                                                         cy     = 100
                                                         radius = 50
                                                         from   = '0.5'
                                                         to     = '1.25' ) ) ).

  ENDMETHOD.

  METHOD whole.

    " two halves, no line to the centre
    cl_abap_unit_assert=>assert_equals(
        exp = VALUE ty_t_segment( ( command = `M` x = 100 y = 50 )
                                  ( command = `A` x = 100 y = 150 radius = 50 sweep = abap_true )
                                  ( command = `A` x = 100 y = 50 radius = 50 sweep = abap_true )
                                  ( command = `Z` ) )
        act = rounded( zabapdoc_cl_adoc_chart_pie=>path( cx     = 100
                                                         cy     = 100
                                                         radius = 50
                                                         from   = 0
                                                         to     = 1 ) ) ).

  ENDMETHOD.

  METHOD ring_segment.

    " the first quarter of a ring from 20 to 50: out along the outer
    " circle clockwise, in, back along the inner one
    cl_abap_unit_assert=>assert_equals(
        exp = VALUE ty_t_segment( ( command = `M` x = 100 y = 50 )
                                  ( command = `A` x = 150 y = 100 radius = 50 sweep = abap_true )
                                  ( command = `L` x = 120 y = 100 )
                                  ( command = `A` x = 100 y = 80 radius = 20 )
                                  ( command = `Z` ) )
        act = rounded( zabapdoc_cl_adoc_chart_pie=>path( cx     = 100
                                                         cy     = 100
                                                         radius = 50
                                                         from   = 0
                                                         to     = '0.25'
                                                         inner  = 20 ) ) ).

  ENDMETHOD.

  METHOD ring_whole.

    " the outer circle clockwise, the inner one the other way round
    cl_abap_unit_assert=>assert_equals(
        exp = VALUE ty_t_segment( ( command = `M` x = 100 y = 50 )
                                  ( command = `A` x = 100 y = 150 radius = 50 sweep = abap_true )
                                  ( command = `A` x = 100 y = 50 radius = 50 sweep = abap_true )
                                  ( command = `Z` )
                                  ( command = `M` x = 100 y = 80 )
                                  ( command = `A` x = 100 y = 120 radius = 20 )
                                  ( command = `A` x = 100 y = 80 radius = 20 )
                                  ( command = `Z` ) )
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
    cl_abap_unit_assert=>assert_equals(
        exp = VALUE ty_t_segment( ( command = `M` x = 100 y = 100 )
                                  ( command = `L` x = 100 y = 50 )
                                  ( command = `A` x = 100 y = 150 radius = 50 sweep = abap_true )
                                  ( command = `A` x = 100 y = 50 radius = 50 sweep = abap_true )
                                  ( command = `Z` ) )
        act = rounded( zabapdoc_cl_adoc_chart_pie=>path( cx     = 100
                                                         cy     = 100
                                                         radius = 50
                                                         from   = 0
                                                         to     = '0.999999' ) ) ).

  ENDMETHOD.

  METHOD nearly_whole_ring.

    cl_abap_unit_assert=>assert_equals(
        exp = VALUE ty_t_segment( ( command = `M` x = 100 y = 50 )
                                  ( command = `A` x = 100 y = 150 radius = 50 sweep = abap_true )
                                  ( command = `A` x = 100 y = 50 radius = 50 sweep = abap_true )
                                  ( command = `L` x = 100 y = 80 )
                                  ( command = `A` x = 100 y = 120 radius = 20 )
                                  ( command = `A` x = 100 y = 80 radius = 20 )
                                  ( command = `Z` ) )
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
