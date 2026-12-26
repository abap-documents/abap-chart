"! Text metrics that are easy to count: every character is half the
"! size wide - 6 pixels at the label size of 12 - a line 1.2 times the size
CLASS ltd_font DEFINITION FINAL
  FOR TESTING.

  PUBLIC SECTION.
    INTERFACES zabapdoc_if_adoc_chart_font.

ENDCLASS.


CLASS ltd_font IMPLEMENTATION.

  METHOD zabapdoc_if_adoc_chart_font~width.

    result = strlen( val ) * size / 2.

  ENDMETHOD.

  METHOD zabapdoc_if_adoc_chart_font~height.

    result = size * '1.2'.

  ENDMETHOD.

ENDCLASS.


CLASS ltcl_layout DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    "! a size in pixels, to the thousandth
    TYPES ty_pixels TYPE p LENGTH 10 DECIMALS 3.
    TYPES:
      BEGIN OF ty_s_box,
        x      TYPE ty_pixels,
        y      TYPE ty_pixels,
        width  TYPE ty_pixels,
        height TYPE ty_pixels,
      END OF ty_s_box.

    DATA mo_font TYPE REF TO zabapdoc_if_adoc_chart_font.

    METHODS setup.

    "! A layout of a value axis 0 to 100 on the left and three quarters
    "! along the bottom
    METHODS layout
      IMPORTING
        width         TYPE f
        height        TYPE f
        title         TYPE string OPTIONAL
        legend        TYPE abap_bool DEFAULT abap_false
        left_title    TYPE string OPTIONAL
        bottom_title  TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO zabapdoc_cl_adoc_chart_layout.

    "! A box to the thousandth of a pixel
    METHODS rounded
      IMPORTING
        box           TYPE zabapdoc_if_adoc_chart_draw=>ty_s_box
      RETURNING
        VALUE(result) TYPE ty_s_box.

    "! The box lies within the picture and is not empty
    METHODS assert_inside
      IMPORTING
        box    TYPE zabapdoc_if_adoc_chart_draw=>ty_s_box
        width  TYPE f
        height TYPE f.

    METHODS plot_alone FOR TESTING.
    METHODS plot_with_all FOR TESTING.
    METHODS area FOR TESTING.
    METHODS title_shortened FOR TESTING.
    METHODS small_chart FOR TESTING.
    METHODS draw FOR TESTING.

ENDCLASS.


CLASS ltcl_layout IMPLEMENTATION.

  METHOD setup.

    mo_font = NEW ltd_font( ).

  ENDMETHOD.

  METHOD layout.

    result = zabapdoc_cl_adoc_chart_layout=>create( width  = width
                                                    height = height
                                                    font   = mo_font
                                                    title  = title ).
    IF legend = abap_true.
      result->set_legend( zabapdoc_cl_adoc_chart_legend=>create(
                              entries = VALUE #( ( label = `ACME GmbH` color = `#004488` )
                                                 ( label = `Example AG` color = `#DDAA33` ) )
                              font    = mo_font ) ).
    ENDIF.
    result->set_axes( left         = zabapdoc_cl_adoc_chart_axis=>value(
                                         min  = 0
                                         max  = 100
                                         side = zabapdoc_cl_adoc_chart_axis=>side-left
                                         font = mo_font )
                      bottom       = zabapdoc_cl_adoc_chart_axis=>category(
                                         labels = VALUE #( ( `Q1` ) ( `Q2` ) ( `Q3` ) )
                                         side   = zabapdoc_cl_adoc_chart_axis=>side-bottom
                                         font   = mo_font )
                      left_title   = left_title
                      bottom_title = bottom_title ).

  ENDMETHOD.

  METHOD rounded.

    result = VALUE #( x      = box-x
                      y      = box-y
                      width  = box-width
                      height = box-height ).

  ENDMETHOD.

  METHOD assert_inside.

    cl_abap_unit_assert=>assert_true( xsdbool( box-x >= 0 AND box-y >= 0 ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( box-x + box-width <= width AND box-y + box-height <= height ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( box-width > 0 AND box-height > 0 ) ).

  ENDMETHOD.

  METHOD plot_alone.

    " the margin and the labels of 100 (18 and the gap) on the left; half
    " a capital above; a line of labels below (capitals, descenders, gap)
    cl_abap_unit_assert=>assert_equals( exp = VALUE ty_s_box( x      = 36
                                                              y      = '16.308'
                                                              width  = 592
                                                              height = '354.076' )
                                        act = rounded( layout( width  = 640
                                                               height = 400 )->plot( ) ) ).

  ENDMETHOD.

  METHOD plot_with_all.

    " the title takes a line of 16 and the gap; the left axis title a line
    " of 12 and its gap; the legend a row and the gap; the bottom axis title
    " a line and its gap
    cl_abap_unit_assert=>assert_equals( exp = VALUE ty_s_box( x      = 36
                                                              y      = '65.908'
                                                              width  = 592
                                                              height = '259.676' )
                                        act = rounded( layout( width        = 640
                                                               height       = 400
                                                               title        = `Revenue`
                                                               legend       = abap_true
                                                               left_title   = `EUR`
                                                               bottom_title = `Quarter` )->plot( ) ) ).

  ENDMETHOD.

  METHOD area.

    " without axes: between title and legend, within the margins
    DATA(lo_layout) = zabapdoc_cl_adoc_chart_layout=>create( width  = 640
                                                             height = 400
                                                             font   = mo_font
                                                             title  = `Share` ).
    lo_layout->set_legend( zabapdoc_cl_adoc_chart_legend=>create(
                               entries = VALUE #( ( label = `North` color = `#004488` ) )
                               font    = mo_font ) ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE ty_s_box( x      = 12
                                                              y      = '41.2'
                                                              width  = 616
                                                              height = '322.4' )
                                        act = rounded( lo_layout->area( ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE ty_s_box( x      = 12
                                                              y      = '373.6'
                                                              width  = 616
                                                              height = '14.4' )
                                        act = rounded( lo_layout->legend_box( ) ) ).

  ENDMETHOD.

  METHOD title_shortened.

    " 176 pixels for a bold title of 16: 22 characters with ...
    DATA(lo_layout) = zabapdoc_cl_adoc_chart_layout=>create(
                          width  = 200
                          height = 120
                          font   = mo_font
                          title  = `Revenue per quarter and region, in thousands` ).
    cl_abap_unit_assert=>assert_equals( exp = `Revenue per quarter...`
                                        act = lo_layout->title( ) ).

  ENDMETHOD.

  METHOD small_chart.

    DATA(lo_layout) = layout( width        = 200
                              height       = 120
                              title        = `Revenue per quarter and region`
                              legend       = abap_true
                              left_title   = `Thousands of EUR`
                              bottom_title = `Quarter` ).
    assert_inside( box    = lo_layout->plot( )
                   width  = 200
                   height = 120 ).
    assert_inside( box    = lo_layout->legend_box( )
                   width  = 200
                   height = 120 ).
    cl_abap_unit_assert=>assert_true( xsdbool( mo_font->width( val  = lo_layout->title( )
                                                               size = 16 ) <= 176 ) ).

  ENDMETHOD.

  METHOD draw.

    DATA lt_first TYPE string_table.

    DATA(lo_svg) = NEW zabapdoc_cl_adoc_chart_svg( ).
    DATA(lo_canvas) = CAST zabapdoc_if_adoc_chart_draw( lo_svg ).
    DATA(lo_layout) = layout( width        = 640
                              height       = 400
                              title        = `Revenue`
                              left_title   = `EUR`
                              bottom_title = `Quarter` ).
    lo_layout->plot( ).
    lo_canvas->begin( width       = 640
                      height      = 400
                      title       = `Revenue`
                      description = `` ).
    lo_layout->draw( lo_canvas ).
    lo_layout->draw_base( lo_canvas ).
    lo_canvas->end( ).
    SPLIT lo_svg->result( ) AT |\n| INTO TABLE DATA(lt_line).

    " after the head - the root, title and desc - come the background, the
    " title and the title of the left axis
    LOOP AT lt_line INTO DATA(lv_line) FROM 4 TO 6.
      INSERT lv_line INTO TABLE lt_first.
    ENDLOOP.
    cl_abap_unit_assert=>assert_equals(
        exp = VALUE string_table(
                  ( `<rect x="0" y="0" width="640" height="400" fill="#FFFFFF"/>` )
                  ( `<text x="320" y="23.49" font-size="16" font-weight="bold" text-anchor="middle" fill="#222222">Revenue</text>` )
                  ( `<text x="12" y="49.82" font-size="12" font-weight="bold" fill="#444444">EUR</text>` ) )
        act = lt_first ).
    cl_abap_unit_assert=>assert_table_contains(
        line  = `<text x="332" y="382.22" font-size="12" font-weight="bold" text-anchor="middle" fill="#444444">Quarter</text>`
        table = lt_line ).

  ENDMETHOD.

ENDCLASS.
