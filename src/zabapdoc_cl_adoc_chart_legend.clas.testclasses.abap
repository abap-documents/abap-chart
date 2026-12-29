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


CLASS ltcl_legend DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    "! a size in pixels, to the thousandth
    TYPES ty_pixels TYPE p LENGTH 10 DECIMALS 3.

    DATA mo_font TYPE REF TO zabapdoc_if_adoc_chart_font.

    METHODS setup.

    METHODS one_row FOR TESTING.
    METHODS two_rows FOR TESTING.
    METHODS wider_than_chart FOR TESTING.
    METHODS higher_than_room FOR TESTING.
    METHODS empty FOR TESTING.
    METHODS draw FOR TESTING.

ENDCLASS.


CLASS ltcl_legend IMPLEMENTATION.

  METHOD setup.

    CREATE OBJECT mo_font TYPE ltd_font.

  ENDMETHOD.

  METHOD one_row.

    " ACME GmbH 54 and Example AG 60, each with swatch and spacing: 70, 76
    DATA temp1 TYPE zabapdoc_cl_adoc_chart_legend=>ty_t_entry.
    DATA temp2 LIKE LINE OF temp1.
    DATA lo_legend TYPE REF TO zabapdoc_cl_adoc_chart_legend.
    DATA temp3 TYPE zabapdoc_cl_adoc_chart_legend=>ty_t_placed.
    DATA temp4 LIKE LINE OF temp3.
    DATA temp5 TYPE ty_pixels.
    CLEAR temp1.
    temp2-label = `ACME GmbH`.
    temp2-color = `#004488`.
    INSERT temp2 INTO TABLE temp1.
    temp2-label = `Example AG`.
    temp2-color = `#DDAA33`.
    INSERT temp2 INTO TABLE temp1.
    lo_legend = zabapdoc_cl_adoc_chart_legend=>create(
                          entries = temp1
                          font    = mo_font ).
    lo_legend->fit( 600 ).
    CLEAR temp3.
    temp4-index = 1.
    temp4-row = 1.
    temp4-x = 0.
    temp4-label = `ACME GmbH`.
    temp4-width = 70.
    INSERT temp4 INTO TABLE temp3.
    temp4-index = 2.
    temp4-row = 1.
    temp4-x = 88.
    temp4-label = `Example AG`.
    temp4-width = 76.
    INSERT temp4 INTO TABLE temp3.
    cl_abap_unit_assert=>assert_equals(
        exp = temp3
        act = lo_legend->placed( ) ).
    temp5 = lo_legend->height( ).
    cl_abap_unit_assert=>assert_equals( exp = '14.4'
                                        act = temp5 ).

  ENDMETHOD.

  METHOD two_rows.

    " 70 + 18 + 76 = 164 do not fit 150: the second entry starts a row
    DATA temp6 TYPE zabapdoc_cl_adoc_chart_legend=>ty_t_entry.
    DATA temp7 LIKE LINE OF temp6.
    DATA lo_legend TYPE REF TO zabapdoc_cl_adoc_chart_legend.
    DATA temp8 TYPE zabapdoc_cl_adoc_chart_legend=>ty_t_placed.
    DATA temp9 LIKE LINE OF temp8.
    DATA temp10 TYPE ty_pixels.
    CLEAR temp6.
    temp7-label = `ACME GmbH`.
    temp7-color = `#004488`.
    INSERT temp7 INTO TABLE temp6.
    temp7-label = `Example AG`.
    temp7-color = `#DDAA33`.
    INSERT temp7 INTO TABLE temp6.
    temp7-label = `Q3`.
    temp7-color = `#BB5566`.
    INSERT temp7 INTO TABLE temp6.
    lo_legend = zabapdoc_cl_adoc_chart_legend=>create(
                          entries = temp6
                          font    = mo_font ).
    lo_legend->fit( 150 ).
    CLEAR temp8.
    temp9-index = 1.
    temp9-row = 1.
    temp9-x = 0.
    temp9-label = `ACME GmbH`.
    temp9-width = 70.
    INSERT temp9 INTO TABLE temp8.
    temp9-index = 2.
    temp9-row = 2.
    temp9-x = 0.
    temp9-label = `Example AG`.
    temp9-width = 76.
    INSERT temp9 INTO TABLE temp8.
    temp9-index = 3.
    temp9-row = 2.
    temp9-x = 94.
    temp9-label = `Q3`.
    temp9-width = 28.
    INSERT temp9 INTO TABLE temp8.
    cl_abap_unit_assert=>assert_equals(
        exp = temp8
        act = lo_legend->placed( ) ).
    temp10 = lo_legend->height( ).
    cl_abap_unit_assert=>assert_equals( exp = '28.8'
                                        act = temp10 ).

  ENDMETHOD.

  METHOD wider_than_chart.

    " 100 wide: 84 for the label, 14 characters with ...
    DATA temp11 TYPE zabapdoc_cl_adoc_chart_legend=>ty_t_entry.
    DATA temp12 LIKE LINE OF temp11.
    DATA lo_legend TYPE REF TO zabapdoc_cl_adoc_chart_legend.
    DATA lt_placed TYPE zabapdoc_cl_adoc_chart_legend=>ty_t_placed.
    FIELD-SYMBOLS <temp13> LIKE LINE OF lt_placed.
    DATA temp14 LIKE sy-tabix.
    FIELD-SYMBOLS <temp15> LIKE LINE OF lt_placed.
    DATA temp16 LIKE sy-tabix.
    DATA temp1 TYPE xsdboolean.
    CLEAR temp11.
    temp12-label = `Internationalization Holding GmbH`.
    temp12-color = `#004488`.
    INSERT temp12 INTO TABLE temp11.
    lo_legend = zabapdoc_cl_adoc_chart_legend=>create(
                          entries = temp11
                          font    = mo_font ).
    lo_legend->fit( 100 ).
    lt_placed = lo_legend->placed( ).
    temp14 = sy-tabix.
    READ TABLE lt_placed INDEX 1 ASSIGNING <temp13>.
    sy-tabix = temp14.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Internation...`
                                        act = <temp13>-label ).
    temp16 = sy-tabix.
    READ TABLE lt_placed INDEX 1 ASSIGNING <temp15>.
    sy-tabix = temp16.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp1 = boolc( <temp15>-width <= 100 ).
    cl_abap_unit_assert=>assert_true( temp1 ).

  ENDMETHOD.

  METHOD higher_than_room.

    " 40 entries of 28 and 34, 5 in a row of 200; three rows of 14.4 fit in 50:
    " the last one ends with the number of the others in place of an entry
    DATA lt_entry TYPE zabapdoc_cl_adoc_chart_legend=>ty_t_entry.
      DATA temp17 TYPE zabapdoc_cl_adoc_chart_legend=>ty_s_entry.
    DATA lo_legend TYPE REF TO zabapdoc_cl_adoc_chart_legend.
    DATA lt_placed TYPE zabapdoc_cl_adoc_chart_legend=>ty_t_placed.
    DATA ls_last LIKE LINE OF lt_placed.
    FIELD-SYMBOLS <temp1> LIKE LINE OF lt_placed.
    DATA temp2 LIKE sy-tabix.
    DATA temp3 TYPE xsdboolean.
    DATA temp18 TYPE ty_pixels.
    DATA temp19 TYPE ty_pixels.
    DO 40 TIMES.
      CLEAR temp17.
      temp17-label = |A{ sy-index }|.
      temp17-color = `#004488`.
      INSERT temp17 INTO TABLE lt_entry.
    ENDDO.
    lo_legend = zabapdoc_cl_adoc_chart_legend=>create( entries = lt_entry
                                                             font    = mo_font ).
    lo_legend->fit( width  = 200
                    height = 50 ).
    lt_placed = lo_legend->placed( ).
    temp2 = sy-tabix.
    READ TABLE lt_placed INDEX lines( lt_placed ) ASSIGNING <temp1>.
    sy-tabix = temp2.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_last = <temp1>.
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = ls_last-row ).
    cl_abap_unit_assert=>assert_equals( exp = |+{ 40 - lines( lt_placed ) + 1 }|
                                        act = ls_last-label ).
    temp3 = boolc( ls_last-index = 0 AND ls_last-x + ls_last-width <= 200 ).
    cl_abap_unit_assert=>assert_true( temp3 ).
    temp18 = lo_legend->height( ).
    cl_abap_unit_assert=>assert_equals( exp = '43.2'
                                        act = temp18 ).
    " a room below a row still has a row
    lo_legend->fit( width  = 200
                    height = 5 ).
    temp19 = lo_legend->height( ).
    cl_abap_unit_assert=>assert_equals( exp = '14.4'
                                        act = temp19 ).

  ENDMETHOD.

  METHOD empty.

    DATA temp20 TYPE zabapdoc_cl_adoc_chart_legend=>ty_t_entry.
    DATA lo_legend TYPE REF TO zabapdoc_cl_adoc_chart_legend.
    DATA temp21 TYPE ty_pixels.
    CLEAR temp20.
    lo_legend = zabapdoc_cl_adoc_chart_legend=>create( entries = temp20
                                                             font    = mo_font ).
    lo_legend->fit( 600 ).
    temp21 = lo_legend->height( ).
    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = temp21 ).

  ENDMETHOD.

  METHOD draw.

    DATA lo_svg TYPE REF TO zabapdoc_cl_adoc_chart_svg.
    DATA temp22 TYPE REF TO zabapdoc_if_adoc_chart_draw.
    DATA lo_canvas LIKE temp22.
    DATA temp23 TYPE zabapdoc_cl_adoc_chart_legend=>ty_t_entry.
    DATA temp24 LIKE LINE OF temp23.
    DATA lo_legend TYPE REF TO zabapdoc_cl_adoc_chart_legend.
    DATA temp25 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_box.
    TYPES temp1 TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
DATA lt_line TYPE temp1.
    DATA temp26 TYPE string_table.
    DATA temp3 TYPE string_table.
    DATA lv_line LIKE LINE OF lt_line.
    CREATE OBJECT lo_svg TYPE zabapdoc_cl_adoc_chart_svg.
    temp22 ?= lo_svg.
    lo_canvas = temp22.
    CLEAR temp23.
    temp24-label = `ACME GmbH`.
    temp24-color = `#004488`.
    INSERT temp24 INTO TABLE temp23.
    temp24-label = `Example AG`.
    temp24-color = `#DDAA33`.
    INSERT temp24 INTO TABLE temp23.
    lo_legend = zabapdoc_cl_adoc_chart_legend=>create(
                          entries = temp23
                          font    = mo_font ).
    lo_legend->fit( 600 ).
    lo_canvas->begin( width       = 640
                      height      = 400
                      title       = ``
                      description = `` ).
    " the row of 164 centred in 600 from 20: it starts at 238
    CLEAR temp25.
    temp25-x = 20.
    temp25-y = 370.
    temp25-width = 600.
    temp25-height = '14.4'.
    lo_legend->draw( canvas = lo_canvas
                     box    = temp25 ).
    lo_canvas->end( ).
    SPLIT lo_svg->result( ) AT |\n| INTO TABLE lt_line.
    CLEAR temp26.
    INSERT `<rect x="238" y="372.2" width="10" height="10" fill="#004488"/>` INTO TABLE temp26.
    INSERT `<text x="254" y="381.51" font-size="12" fill="#444444">ACME GmbH</text>` INTO TABLE temp26.
    INSERT `<rect x="326" y="372.2" width="10" height="10" fill="#DDAA33"/>` INTO TABLE temp26.
    INSERT `<text x="342" y="381.51" font-size="12" fill="#444444">Example AG</text>` INTO TABLE temp26.
    CLEAR temp3.
    LOOP AT lt_line INTO lv_line WHERE table_line CP `<rect*` OR table_line CP `<text*`.
      INSERT lv_line INTO TABLE temp3.
    ENDLOOP.
    cl_abap_unit_assert=>assert_equals(
        exp = temp26
        act = temp3 ).

  ENDMETHOD.

ENDCLASS.
