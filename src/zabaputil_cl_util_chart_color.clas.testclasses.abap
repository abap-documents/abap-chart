CLASS ltcl_color DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS cycle FOR TESTING.
    METHODS own_palette FOR TESTING.
    METHODS text_on_fill FOR TESTING.
    METHODS grey FOR TESTING.
    METHODS greyscale_apart FOR TESTING.
    METHODS luminance FOR TESTING.
    METHODS tint FOR TESTING.

ENDCLASS.


CLASS ltcl_color IMPLEMENTATION.

  METHOD cycle.

    DATA(lt_palette) = zabaputil_cl_util_chart_color=>palette( ).
    cl_abap_unit_assert=>assert_equals( exp = 8
                                        act = lines( lt_palette ) ).
    cl_abap_unit_assert=>assert_equals( exp = `#004488`
                                        act = zabaputil_cl_util_chart_color=>series( 1 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `#DDAA33`
                                        act = zabaputil_cl_util_chart_color=>series( 2 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `#AA4499`
                                        act = zabaputil_cl_util_chart_color=>series( 8 ) ).
    " the ninth series starts the palette again
    cl_abap_unit_assert=>assert_equals( exp = `#004488`
                                        act = zabaputil_cl_util_chart_color=>series( 9 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `#BB5566`
                                        act = zabaputil_cl_util_chart_color=>series( 19 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `#004488`
                                        act = zabaputil_cl_util_chart_color=>series( 0 ) ).

  ENDMETHOD.

  METHOD own_palette.

    DATA(lt_palette) = VALUE string_table( ( `#000000` ) ( `#777777` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `#777777`
                                        act = zabaputil_cl_util_chart_color=>series( index   = 2
                                                                                     palette = lt_palette ) ).
    cl_abap_unit_assert=>assert_equals( exp = `#000000`
                                        act = zabaputil_cl_util_chart_color=>series( index   = 3
                                                                                     palette = lt_palette ) ).

  ENDMETHOD.

  METHOD text_on_fill.

    cl_abap_unit_assert=>assert_equals( exp = zabaputil_cl_util_chart_color=>ink-light
                                        act = zabaputil_cl_util_chart_color=>on( `#004488` ) ).
    cl_abap_unit_assert=>assert_equals( exp = zabaputil_cl_util_chart_color=>ink-dark
                                        act = zabaputil_cl_util_chart_color=>on( `#DDAA33` ) ).
    cl_abap_unit_assert=>assert_equals( exp = zabaputil_cl_util_chart_color=>ink-light
                                        act = zabaputil_cl_util_chart_color=>on( `#BB5566` ) ).
    cl_abap_unit_assert=>assert_equals( exp = zabaputil_cl_util_chart_color=>ink-dark
                                        act = zabaputil_cl_util_chart_color=>on( `#88CCEE` ) ).
    cl_abap_unit_assert=>assert_equals( exp = zabaputil_cl_util_chart_color=>ink-dark
                                        act = zabaputil_cl_util_chart_color=>on( `#ffffff` ) ).
    cl_abap_unit_assert=>assert_equals( exp = zabaputil_cl_util_chart_color=>ink-light
                                        act = zabaputil_cl_util_chart_color=>on( `#000000` ) ).

  ENDMETHOD.

  METHOD grey.

    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = zabaputil_cl_util_chart_color=>grey( `#000000` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 255
                                        act = zabaputil_cl_util_chart_color=>grey( `#FFFFFF` ) ).
    " 0.587 * 255
    cl_abap_unit_assert=>assert_equals( exp = 150
                                        act = zabaputil_cl_util_chart_color=>grey( `#00ff00` ) ).

  ENDMETHOD.

  METHOD greyscale_apart.

    " the first three colours print as three greys, 50 or more apart
    DATA(lv_first) = zabaputil_cl_util_chart_color=>grey( zabaputil_cl_util_chart_color=>series( 1 ) ).
    DATA(lv_second) = zabaputil_cl_util_chart_color=>grey( zabaputil_cl_util_chart_color=>series( 2 ) ).
    DATA(lv_third) = zabaputil_cl_util_chart_color=>grey( zabaputil_cl_util_chart_color=>series( 3 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 55
                                        act = lv_first ).
    cl_abap_unit_assert=>assert_equals( exp = 172
                                        act = lv_second ).
    cl_abap_unit_assert=>assert_equals( exp = 117
                                        act = lv_third ).
    cl_abap_unit_assert=>assert_true( xsdbool( abs( lv_first - lv_second ) >= 50
                                               AND abs( lv_first - lv_third ) >= 50
                                               AND abs( lv_second - lv_third ) >= 50 ) ).
    " and none of them is close to the white of the background
    cl_abap_unit_assert=>assert_true( xsdbool( lv_second <= 205 ) ).

  ENDMETHOD.

  METHOD tint.

    " 60 % white: 0 becomes 153, 0x44 = 68 becomes 180
    cl_abap_unit_assert=>assert_equals( exp = `#99B4CF`
                                        act = zabaputil_cl_util_chart_color=>tint( `#004488` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `#004488`
                                        act = zabaputil_cl_util_chart_color=>tint( val   = `#004488`
                                                                                   share = 0 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `#FFFFFF`
                                        act = zabaputil_cl_util_chart_color=>tint( val   = `#004488`
                                                                                   share = 1 ) ).

  ENDMETHOD.

  METHOD luminance.

    DATA lv_luminance TYPE p LENGTH 8 DECIMALS 4.

    lv_luminance = zabaputil_cl_util_chart_color=>luminance( `#FFFFFF` ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lv_luminance ).
    lv_luminance = zabaputil_cl_util_chart_color=>luminance( `#000000` ).
    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = lv_luminance ).
    " a grey: ( ( 128 / 255 + 0.055 ) / 1.055 ) ^ 2.4
    lv_luminance = zabaputil_cl_util_chart_color=>luminance( `#808080` ).
    cl_abap_unit_assert=>assert_equals( exp = '0.2159'
                                        act = lv_luminance ).

  ENDMETHOD.

ENDCLASS.
