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

    CREATE OBJECT mo_font TYPE ltd_font.

  ENDMETHOD.

  METHOD layout.
      DATA temp1 TYPE zabapdoc_cl_adoc_chart_legend=>ty_t_entry.
      DATA temp2 LIKE LINE OF temp1.
    DATA temp3 TYPE string_table.

    result = zabapdoc_cl_adoc_chart_layout=>create( width  = width
                                                     height = height
                                                     font   = mo_font
                                                     title  = title ).
    IF legend = abap_true.
      CLEAR temp1.
      temp2-label = `ACME GmbH`.
      temp2-color = `#004488`.
      INSERT temp2 INTO TABLE temp1.
      temp2-label = `Example AG`.
      temp2-color = `#DDAA33`.
      INSERT temp2 INTO TABLE temp1.
      result->set_legend( zabapdoc_cl_adoc_chart_legend=>create(
                              entries = temp1
                              font    = mo_font ) ).
    ENDIF.
    CLEAR temp3.
    INSERT `Q1` INTO TABLE temp3.
    INSERT `Q2` INTO TABLE temp3.
    INSERT `Q3` INTO TABLE temp3.
    result->set_axes( left         = zabapdoc_cl_adoc_chart_axis=>value(
                                         min  = 0
                                         max  = 100
                                         side = zabapdoc_cl_adoc_chart_axis=>side-left
                                         font = mo_font )
                      bottom       = zabapdoc_cl_adoc_chart_axis=>category(
                                         labels = temp3
                                         side   = zabapdoc_cl_adoc_chart_axis=>side-bottom
                                         font   = mo_font )
                      left_title   = left_title
                      bottom_title = bottom_title ).

  ENDMETHOD.

  METHOD rounded.

    CLEAR result.
    result-x = box-x.
    result-y = box-y.
    result-width = box-width.
    result-height = box-height.

  ENDMETHOD.

  METHOD assert_inside.

    DATA temp1 TYPE xsdboolean.
    DATA temp2 TYPE xsdboolean.
    DATA temp3 TYPE xsdboolean.
    temp1 = boolc( box-x >= 0 AND box-y >= 0 ).
    cl_abap_unit_assert=>assert_true( temp1 ).
    temp2 = boolc( box-x + box-width <= width AND box-y + box-height <= height ).
    cl_abap_unit_assert=>assert_true( temp2 ).
    temp3 = boolc( box-width > 0 AND box-height > 0 ).
    cl_abap_unit_assert=>assert_true( temp3 ).

  ENDMETHOD.

  METHOD plot_alone.

    " the margin and the labels of 100 (18 and the gap) on the left; half
    " a capital above; a line of labels below (capitals, descenders, gap)
    DATA temp5 TYPE ty_s_box.
    CLEAR temp5.
    temp5-x = 36.
    temp5-y = '16.308'.
    temp5-width = 592.
    temp5-height = '354.076'.
    cl_abap_unit_assert=>assert_equals( exp = temp5
                                        act = rounded( layout( width  = 640
                                                               height = 400 )->plot( ) ) ).

  ENDMETHOD.

  METHOD plot_with_all.

    " the title takes a line of 16 and the gap; the left axis title a line
    " of 12 and its gap; the legend a row and the gap; the bottom axis title
    " a line and its gap
    DATA temp6 TYPE ty_s_box.
    CLEAR temp6.
    temp6-x = 36.
    temp6-y = '65.908'.
    temp6-width = 592.
    temp6-height = '259.676'.
    cl_abap_unit_assert=>assert_equals( exp = temp6
                                        act = rounded( layout( width        = 640
                                                               height       = 400
                                                               title        = `Revenue`
                                                               legend       = abap_true
                                                               left_title   = `EUR`
                                                               bottom_title = `Quarter` )->plot( ) ) ).

  ENDMETHOD.

  METHOD area.

    " without axes: between title and legend, within the margins
    DATA lo_layout TYPE REF TO zabapdoc_cl_adoc_chart_layout.
    DATA temp7 TYPE zabapdoc_cl_adoc_chart_legend=>ty_t_entry.
    DATA temp8 LIKE LINE OF temp7.
    DATA temp9 TYPE ty_s_box.
    DATA temp10 TYPE ty_s_box.
    lo_layout = zabapdoc_cl_adoc_chart_layout=>create( width  = 640
                                                              height = 400
                                                              font   = mo_font
                                                              title  = `Share` ).
    CLEAR temp7.
    temp8-label = `North`.
    temp8-color = `#004488`.
    INSERT temp8 INTO TABLE temp7.
    lo_layout->set_legend( zabapdoc_cl_adoc_chart_legend=>create(
                               entries = temp7
                               font    = mo_font ) ).
    CLEAR temp9.
    temp9-x = 12.
    temp9-y = '41.2'.
    temp9-width = 616.
    temp9-height = '322.4'.
    cl_abap_unit_assert=>assert_equals( exp = temp9
                                        act = rounded( lo_layout->area( ) ) ).
    CLEAR temp10.
    temp10-x = 12.
    temp10-y = '373.6'.
    temp10-width = 616.
    temp10-height = '14.4'.
    cl_abap_unit_assert=>assert_equals( exp = temp10
                                        act = rounded( lo_layout->legend_box( ) ) ).

  ENDMETHOD.

  METHOD title_shortened.

    " 176 pixels for a bold title of 16: 22 characters with ...
    DATA lo_layout TYPE REF TO zabapdoc_cl_adoc_chart_layout.
    lo_layout = zabapdoc_cl_adoc_chart_layout=>create(
                          width  = 200
                          height = 120
                          font   = mo_font
                          title  = `Revenue per quarter and region, in thousands` ).
    cl_abap_unit_assert=>assert_equals( exp = `Revenue per quarter...`
                                        act = lo_layout->title( ) ).

  ENDMETHOD.

  METHOD small_chart.

    DATA lo_layout TYPE REF TO zabapdoc_cl_adoc_chart_layout.
    DATA temp4 TYPE xsdboolean.
    lo_layout = layout( width        = 200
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
    temp4 = boolc( mo_font->width( val = lo_layout->title( )
size = 16 ) <= 176 ).
    cl_abap_unit_assert=>assert_true( temp4 ).

  ENDMETHOD.

  METHOD draw.

    DATA lo_svg TYPE REF TO zabapdoc_cl_adoc_chart_svg.
    DATA temp11 TYPE REF TO zabapdoc_if_adoc_chart_draw.
    DATA lo_canvas LIKE temp11.
    DATA lo_layout TYPE REF TO zabapdoc_cl_adoc_chart_layout.
    TYPES temp1 TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
DATA lt_line TYPE temp1.
    FIELD-SYMBOLS <temp12> LIKE LINE OF lt_line.
    DATA temp13 LIKE sy-tabix.
    FIELD-SYMBOLS <temp14> LIKE LINE OF lt_line.
    DATA temp15 LIKE sy-tabix.
    FIELD-SYMBOLS <temp16> LIKE LINE OF lt_line.
    DATA temp17 LIKE sy-tabix.
    CREATE OBJECT lo_svg TYPE zabapdoc_cl_adoc_chart_svg.
    temp11 ?= lo_svg.
    lo_canvas = temp11.
    lo_layout = layout( width        = 640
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
    SPLIT lo_svg->result( ) AT |\n| INTO TABLE lt_line.

    temp13 = sy-tabix.
    READ TABLE lt_line INDEX 4 ASSIGNING <temp12>.
    sy-tabix = temp13.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `<rect x="0" y="0" width="640" height="400" fill="#FFFFFF"/>`
                                        act = <temp12> ).
    temp15 = sy-tabix.
    READ TABLE lt_line INDEX 5 ASSIGNING <temp14>.
    sy-tabix = temp15.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals(
        exp = `<text x="320" y="23.49" font-size="16" font-weight="bold" text-anchor="middle" fill="#222222">Revenue</text>`
        act = <temp14> ).
    temp17 = sy-tabix.
    READ TABLE lt_line INDEX 6 ASSIGNING <temp16>.
    sy-tabix = temp17.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `<text x="12" y="49.82" font-size="12" font-weight="bold" fill="#444444">EUR</text>`
                                        act = <temp16> ).
    cl_abap_unit_assert=>assert_table_contains(
        line  = `<text x="332" y="382.22" font-size="12" font-weight="bold" text-anchor="middle" fill="#444444">Quarter</text>`
        table = lt_line ).

  ENDMETHOD.

ENDCLASS.
