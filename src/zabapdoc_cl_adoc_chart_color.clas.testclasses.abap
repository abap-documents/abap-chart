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

    DATA lt_palette TYPE string_table.
    lt_palette = zabapdoc_cl_adoc_chart_color=>palette( ).
    cl_abap_unit_assert=>assert_equals( exp = 8
                                        act = lines( lt_palette ) ).
    cl_abap_unit_assert=>assert_equals( exp = `#004488`
                                        act = zabapdoc_cl_adoc_chart_color=>series( 1 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `#DDAA33`
                                        act = zabapdoc_cl_adoc_chart_color=>series( 2 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `#AA4499`
                                        act = zabapdoc_cl_adoc_chart_color=>series( 8 ) ).
    " the ninth series starts the palette again
    cl_abap_unit_assert=>assert_equals( exp = `#004488`
                                        act = zabapdoc_cl_adoc_chart_color=>series( 9 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `#BB5566`
                                        act = zabapdoc_cl_adoc_chart_color=>series( 19 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `#004488`
                                        act = zabapdoc_cl_adoc_chart_color=>series( 0 ) ).

  ENDMETHOD.

  METHOD own_palette.

    DATA temp1 TYPE string_table.
    DATA lt_palette LIKE temp1.
    CLEAR temp1.
    INSERT `#000000` INTO TABLE temp1.
    INSERT `#777777` INTO TABLE temp1.
    lt_palette = temp1.
    cl_abap_unit_assert=>assert_equals( exp = `#777777`
                                        act = zabapdoc_cl_adoc_chart_color=>series( index   = 2
                                                                                     palette = lt_palette ) ).
    cl_abap_unit_assert=>assert_equals( exp = `#000000`
                                        act = zabapdoc_cl_adoc_chart_color=>series( index   = 3
                                                                                     palette = lt_palette ) ).

  ENDMETHOD.

  METHOD text_on_fill.

    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_chart_color=>ink-light
                                        act = zabapdoc_cl_adoc_chart_color=>on( `#004488` ) ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_chart_color=>ink-dark
                                        act = zabapdoc_cl_adoc_chart_color=>on( `#DDAA33` ) ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_chart_color=>ink-light
                                        act = zabapdoc_cl_adoc_chart_color=>on( `#BB5566` ) ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_chart_color=>ink-dark
                                        act = zabapdoc_cl_adoc_chart_color=>on( `#88CCEE` ) ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_chart_color=>ink-dark
                                        act = zabapdoc_cl_adoc_chart_color=>on( `#ffffff` ) ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_chart_color=>ink-light
                                        act = zabapdoc_cl_adoc_chart_color=>on( `#000000` ) ).

  ENDMETHOD.

  METHOD grey.

    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = zabapdoc_cl_adoc_chart_color=>grey( `#000000` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 255
                                        act = zabapdoc_cl_adoc_chart_color=>grey( `#FFFFFF` ) ).
    " 0.587 * 255
    cl_abap_unit_assert=>assert_equals( exp = 150
                                        act = zabapdoc_cl_adoc_chart_color=>grey( `#00ff00` ) ).

  ENDMETHOD.

  METHOD greyscale_apart.

    " the first three colours print as three greys, 50 or more apart
    DATA lv_first TYPE i.
    DATA lv_second TYPE i.
    DATA lv_third TYPE i.
    DATA temp1 TYPE xsdboolean.
    DATA temp2 TYPE xsdboolean.
    lv_first = zabapdoc_cl_adoc_chart_color=>grey( zabapdoc_cl_adoc_chart_color=>series( 1 ) ).
    lv_second = zabapdoc_cl_adoc_chart_color=>grey( zabapdoc_cl_adoc_chart_color=>series( 2 ) ).
    lv_third = zabapdoc_cl_adoc_chart_color=>grey( zabapdoc_cl_adoc_chart_color=>series( 3 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 55
                                        act = lv_first ).
    cl_abap_unit_assert=>assert_equals( exp = 172
                                        act = lv_second ).
    cl_abap_unit_assert=>assert_equals( exp = 117
                                        act = lv_third ).
    temp1 = boolc( abs( lv_first - lv_second ) >= 50
AND abs( lv_first - lv_third ) >= 50
AND abs( lv_second - lv_third ) >= 50 ).
    cl_abap_unit_assert=>assert_true( temp1 ).
    " and none of them is close to the white of the background
    temp2 = boolc( lv_second <= 205 ).
    cl_abap_unit_assert=>assert_true( temp2 ).

  ENDMETHOD.

  METHOD tint.

    " 60 % white: 0 becomes 153, 0x44 = 68 becomes 180
    cl_abap_unit_assert=>assert_equals( exp = `#99B4CF`
                                        act = zabapdoc_cl_adoc_chart_color=>tint( `#004488` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `#004488`
                                        act = zabapdoc_cl_adoc_chart_color=>tint( val   = `#004488`
                                                                                   share = 0 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `#FFFFFF`
                                        act = zabapdoc_cl_adoc_chart_color=>tint( val   = `#004488`
                                                                                   share = 1 ) ).

  ENDMETHOD.

  METHOD luminance.

    DATA lv_luminance TYPE p LENGTH 8 DECIMALS 4.

    lv_luminance = zabapdoc_cl_adoc_chart_color=>luminance( `#FFFFFF` ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lv_luminance ).
    lv_luminance = zabapdoc_cl_adoc_chart_color=>luminance( `#000000` ).
    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = lv_luminance ).
    " a grey: ( ( 128 / 255 + 0.055 ) / 1.055 ) ^ 2.4
    lv_luminance = zabapdoc_cl_adoc_chart_color=>luminance( `#808080` ).
    cl_abap_unit_assert=>assert_equals( exp = '0.2159'
                                        act = lv_luminance ).

  ENDMETHOD.

ENDCLASS.
