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


CLASS ltcl_axis DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    DATA mo_font TYPE REF TO zabapdoc_if_adoc_chart_font.

    METHODS setup.

    "! The lines of the labels, one row per label, lines joined with /
    METHODS texts
      IMPORTING
        axis          TYPE REF TO zabapdoc_cl_adoc_chart_axis
      RETURNING
        VALUE(result) TYPE string_table.

    "! Labels Category 1, Category 2, ...
    METHODS numbered
      IMPORTING
        !count        TYPE i
        prefix        TYPE string
      RETURNING
        VALUE(result) TYPE string_table.

    METHODS value_room FOR TESTING.
    METHODS value_short_and_long FOR TESTING.
    METHODS value_fewer_ticks FOR TESTING.
    METHODS value_short_axis FOR TESTING.
    METHODS value_position FOR TESTING.
    METHODS value_negative_base FOR TESTING.
    METHODS category_three FOR TESTING.
    METHODS category_three_wrapped FOR TESTING.
    METHODS category_twelve_short FOR TESTING.
    METHODS category_sixty_thin FOR TESTING.
    METHODS category_left FOR TESTING.
    METHODS category_left_short FOR TESTING.
    METHODS category_left_thin FOR TESTING.
    METHODS category_empty FOR TESTING.
    METHODS category_no_length FOR TESTING.
    METHODS draw FOR TESTING.

ENDCLASS.


CLASS ltcl_axis IMPLEMENTATION.

  METHOD setup.

    CREATE OBJECT mo_font TYPE ltd_font.

  ENDMETHOD.

  METHOD texts.

    DATA temp1 TYPE zabapdoc_cl_adoc_chart_axis=>ty_t_label.
    DATA ls_label LIKE LINE OF temp1.
      DATA temp2 TYPE string.
    temp1 = axis->labels( ).
    LOOP AT temp1 INTO ls_label.
      temp2 = concat_lines_of( table = ls_label-t_line sep = `/` ).
      INSERT temp2 INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD numbered.
      DATA temp2 LIKE LINE OF result.

    DO count TIMES.
      temp2 = |{ prefix } { sy-index }|.
      INSERT temp2 INTO TABLE result.
    ENDDO.

  ENDMETHOD.

  METHOD value_room.

    DATA lo_axis TYPE REF TO zabapdoc_cl_adoc_chart_axis.
    DATA temp3 TYPE string_table.
    lo_axis = zabapdoc_cl_adoc_chart_axis=>value( min  = 0
                                                        max  = 100
                                                        side = zabapdoc_cl_adoc_chart_axis=>side-left
                                                        font = mo_font ).
    " 300 pixels: 6 steps wanted, 20 each
    lo_axis->fit( 300 ).
    CLEAR temp3.
    INSERT `0` INTO TABLE temp3.
    INSERT `20` INTO TABLE temp3.
    INSERT `40` INTO TABLE temp3.
    INSERT `60` INTO TABLE temp3.
    INSERT `80` INTO TABLE temp3.
    INSERT `100` INTO TABLE temp3.
    cl_abap_unit_assert=>assert_equals( exp = temp3
                                        act = texts( lo_axis ) ).
    " 100 is 18 wide, and the gap
    cl_abap_unit_assert=>assert_equals( exp = 24
                                        act = lo_axis->room( ) ).
    " the top label stands half a capital above the axis
    cl_abap_unit_assert=>assert_equals( exp = '4.308'
                                        act = lo_axis->overhang_start( ) ).

  ENDMETHOD.

  METHOD value_short_and_long.

    DATA lo_axis TYPE REF TO zabapdoc_cl_adoc_chart_axis.
    DATA temp5 TYPE string_table.
    lo_axis = zabapdoc_cl_adoc_chart_axis=>value( min  = 0
                                                        max  = 100
                                                        side = zabapdoc_cl_adoc_chart_axis=>side-left
                                                        font = mo_font ).
    lo_axis->fit( 100 ).
    CLEAR temp5.
    INSERT `0` INTO TABLE temp5.
    INSERT `50` INTO TABLE temp5.
    INSERT `100` INTO TABLE temp5.
    cl_abap_unit_assert=>assert_equals( exp = temp5
                                        act = texts( lo_axis ) ).
    lo_axis->fit( 500 ).
    cl_abap_unit_assert=>assert_equals( exp = 11
                                        act = lines( lo_axis->ticks( ) ) ).

  ENDMETHOD.

  METHOD value_fewer_ticks.

    " along the bottom: 200 pixels want 4 steps of 200,000 - but 1,000,000
    " is 54 wide and its neighbour 42, 40 apart; 500,000 steps fit
    DATA temp7 TYPE zabapdoc_cl_adoc_chart=>ty_s_format.
    DATA lo_axis TYPE REF TO zabapdoc_cl_adoc_chart_axis.
    DATA temp8 TYPE string_table.
    CLEAR temp7.
    temp7-group = `,`.
    lo_axis = zabapdoc_cl_adoc_chart_axis=>value( min    = 0
                                                        max    = 1000000
                                                        side   = zabapdoc_cl_adoc_chart_axis=>side-bottom
                                                        font   = mo_font
                                                        format = temp7 ).
    lo_axis->fit( 200 ).
    CLEAR temp8.
    INSERT `0` INTO TABLE temp8.
    INSERT `500,000` INTO TABLE temp8.
    INSERT `1,000,000` INTO TABLE temp8.
    cl_abap_unit_assert=>assert_equals( exp = temp8
                                        act = texts( lo_axis ) ).
    " the last label stands out by half its width, the first by half of 0
    cl_abap_unit_assert=>assert_equals( exp = 27
                                        act = lo_axis->overhang_end( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lo_axis->overhang_start( ) ).

  ENDMETHOD.

  METHOD value_short_axis.

    " 66 pixels have room for one step of 50 - two are wanted, and the
    " labels 33 apart do not overlap
    DATA lo_axis TYPE REF TO zabapdoc_cl_adoc_chart_axis.
    DATA temp10 TYPE string_table.
    lo_axis = zabapdoc_cl_adoc_chart_axis=>value( min  = 0
                                                        max  = 1625
                                                        side = zabapdoc_cl_adoc_chart_axis=>side-left
                                                        font = mo_font ).
    lo_axis->fit( 66 ).
    CLEAR temp10.
    INSERT `0` INTO TABLE temp10.
    INSERT `1000` INTO TABLE temp10.
    INSERT `2000` INTO TABLE temp10.
    cl_abap_unit_assert=>assert_equals( exp = temp10
                                        act = texts( lo_axis ) ).
    " 20 pixels: two steps overlap, one is left
    lo_axis->fit( 20 ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lo_axis->ticks( ) ) ).

  ENDMETHOD.

  METHOD value_position.

    DATA lo_axis TYPE REF TO zabapdoc_cl_adoc_chart_axis.
    DATA temp12 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_box.
    lo_axis = zabapdoc_cl_adoc_chart_axis=>value( min  = 0
                                                        max  = 100
                                                        side = zabapdoc_cl_adoc_chart_axis=>side-left
                                                        font = mo_font ).
    lo_axis->fit( 200 ).
    CLEAR temp12.
    temp12-x = 50.
    temp12-y = 20.
    temp12-width = 300.
    temp12-height = 200.
    lo_axis->place( temp12 ).
    cl_abap_unit_assert=>assert_equals( exp = 220
                                        act = lo_axis->position( 0 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 20
                                        act = lo_axis->position( 100 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 220
                                        act = lo_axis->base( ) ).

  ENDMETHOD.

  METHOD value_negative_base.

    " values below zero only: the base is zero, at the top
    DATA lo_axis TYPE REF TO zabapdoc_cl_adoc_chart_axis.
    DATA temp13 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_box.
    DATA temp14 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_box.
    lo_axis = zabapdoc_cl_adoc_chart_axis=>value( min  = -80
                                                        max  = -10
                                                        side = zabapdoc_cl_adoc_chart_axis=>side-left
                                                        font = mo_font ).
    lo_axis->fit( 200 ).
    CLEAR temp13.
    temp13-x = 50.
    temp13-y = 20.
    temp13-width = 300.
    temp13-height = 200.
    lo_axis->place( temp13 ).
    cl_abap_unit_assert=>assert_equals( exp = 20
                                        act = lo_axis->base( ) ).
    " without zero, the base is the end of the domain nearest to it
    lo_axis = zabapdoc_cl_adoc_chart_axis=>value( min  = 10
                                                  max  = 80
                                                  zero = abap_false
                                                  side = zabapdoc_cl_adoc_chart_axis=>side-left
                                                  font = mo_font ).
    lo_axis->fit( 200 ).
    CLEAR temp14.
    temp14-x = 50.
    temp14-y = 20.
    temp14-width = 300.
    temp14-height = 200.
    lo_axis->place( temp14 ).
    cl_abap_unit_assert=>assert_equals( exp = 220
                                        act = lo_axis->base( ) ).

  ENDMETHOD.

  METHOD category_three.

    " 600 pixels, bands of 200: 27 characters are 162 wide, one line
    DATA temp15 TYPE string_table.
    DATA lt_label LIKE temp15.
    DATA lo_axis TYPE REF TO zabapdoc_cl_adoc_chart_axis.
    DATA lt_placed TYPE zabapdoc_cl_adoc_chart_axis=>ty_t_label.
    FIELD-SYMBOLS <temp17> LIKE LINE OF lt_placed.
    DATA temp18 LIKE sy-tabix.
    CLEAR temp15.
    INSERT `ACME GmbH North East Region` INTO TABLE temp15.
    INSERT `Example AG` INTO TABLE temp15.
    INSERT `Q3` INTO TABLE temp15.
    lt_label = temp15.
    lo_axis = zabapdoc_cl_adoc_chart_axis=>category( labels = lt_label
                                                           side   = zabapdoc_cl_adoc_chart_axis=>side-bottom
                                                           font   = mo_font ).
    lo_axis->fit( 600 ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_chart_axis=>modes-full
                                        act = lo_axis->mode( ) ).
    cl_abap_unit_assert=>assert_equals( exp = lt_label
                                        act = texts( lo_axis ) ).
    lt_placed = lo_axis->labels( ).
    temp18 = sy-tabix.
    READ TABLE lt_placed INDEX 2 ASSIGNING <temp17>.
    sy-tabix = temp18.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 300
                                        act = <temp17>-position ).
    " the capitals, a quarter of the size below the baseline, the gap
    cl_abap_unit_assert=>assert_equals( exp = '17.616'
                                        act = lo_axis->room( ) ).

  ENDMETHOD.

  METHOD category_three_wrapped.

    " bands of 100, 94 for a label: two lines, nothing cut off
    DATA temp19 TYPE string_table.
    DATA lo_axis TYPE REF TO zabapdoc_cl_adoc_chart_axis.
    DATA temp21 TYPE string_table.
    CLEAR temp19.
    INSERT `ACME GmbH North East Region` INTO TABLE temp19.
    INSERT `Example AG` INTO TABLE temp19.
    INSERT `Q3` INTO TABLE temp19.
    lo_axis = zabapdoc_cl_adoc_chart_axis=>category(
                        labels = temp19
                        side   = zabapdoc_cl_adoc_chart_axis=>side-bottom
                        font   = mo_font ).
    lo_axis->fit( 300 ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_chart_axis=>modes-wrap
                                        act = lo_axis->mode( ) ).
    CLEAR temp21.
    INSERT `ACME GmbH North/East Region` INTO TABLE temp21.
    INSERT `Example AG` INTO TABLE temp21.
    INSERT `Q3` INTO TABLE temp21.
    cl_abap_unit_assert=>assert_equals(
        exp = temp21
        act = texts( lo_axis ) ).
    " a second line
    cl_abap_unit_assert=>assert_equals( exp = '32.016'
                                        act = lo_axis->room( ) ).

  ENDMETHOD.

  METHOD category_twelve_short.

    " bands of 50, 44 for a label - 7 characters a line
    DATA lo_axis TYPE REF TO zabapdoc_cl_adoc_chart_axis.
    DATA lt_text TYPE string_table.
    FIELD-SYMBOLS <temp23> LIKE LINE OF lt_text.
    DATA temp24 LIKE sy-tabix.
    DATA temp25 TYPE zabapdoc_cl_adoc_chart_axis=>ty_t_label.
    DATA ls_label LIKE LINE OF temp25.
      DATA temp1 TYPE xsdboolean.
    lo_axis = zabapdoc_cl_adoc_chart_axis=>category( labels = numbered( count  = 12
                                                                              prefix = `Region North East` )
                                                            side  = zabapdoc_cl_adoc_chart_axis=>side-bottom
                                                            font  = mo_font ).
    lo_axis->fit( 600 ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_chart_axis=>modes-short
                                        act = lo_axis->mode( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 12
                                        act = lines( lo_axis->labels( ) ) ).
    lt_text = texts( lo_axis ).
    temp24 = sy-tabix.
    READ TABLE lt_text INDEX 1 ASSIGNING <temp23>.
    sy-tabix = temp24.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Region/Nort...`
                                        act = <temp23> ).
    " no label wider than its band
    temp25 = lo_axis->labels( ).
    LOOP AT temp25 INTO ls_label.
      temp1 = boolc( ls_label-extent * 2 <= 44 ).
      cl_abap_unit_assert=>assert_true( temp1 ).
    ENDLOOP.

  ENDMETHOD.

  METHOD category_sixty_thin.

    " bands of 10: every fifth label, with the room of five bands
    DATA lo_axis TYPE REF TO zabapdoc_cl_adoc_chart_axis.
    DATA lt_label TYPE zabapdoc_cl_adoc_chart_axis=>ty_t_label.
    FIELD-SYMBOLS <temp26> LIKE LINE OF lt_label.
    DATA temp27 LIKE sy-tabix.
    DATA lt_text TYPE string_table.
    FIELD-SYMBOLS <temp28> LIKE LINE OF lt_text.
    DATA temp29 LIKE sy-tabix.
    DATA ls_label LIKE LINE OF lt_label.
      DATA ls_before LIKE LINE OF lt_label.
      FIELD-SYMBOLS <temp1> LIKE LINE OF lt_label.
      DATA temp2 LIKE sy-tabix.
      DATA temp3 TYPE xsdboolean.
    lo_axis = zabapdoc_cl_adoc_chart_axis=>category( labels = numbered( count  = 60
                                                                              prefix = `Day` )
                                                            side  = zabapdoc_cl_adoc_chart_axis=>side-bottom
                                                            font  = mo_font ).
    lo_axis->fit( 600 ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_chart_axis=>modes-thin
                                        act = lo_axis->mode( ) ).
    lt_label = lo_axis->labels( ).
    cl_abap_unit_assert=>assert_equals( exp = 12
                                        act = lines( lt_label ) ).
    temp27 = sy-tabix.
    READ TABLE lt_label INDEX 2 ASSIGNING <temp26>.
    sy-tabix = temp27.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 6
                                        act = <temp26>-index ).
    lt_text = texts( lo_axis ).
    temp29 = sy-tabix.
    READ TABLE lt_text INDEX 2 ASSIGNING <temp28>.
    sy-tabix = temp29.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Day 6`
                                        act = <temp28> ).
    " the labels shown do not overlap
    LOOP AT lt_label INTO ls_label FROM 2.
      temp2 = sy-tabix.
      READ TABLE lt_label INDEX sy-tabix - 1 ASSIGNING <temp1>.
      sy-tabix = temp2.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      ls_before = <temp1>.
      temp3 = boolc( ls_label-position - ls_before-position >= ls_label-extent + ls_before-extent ).
      cl_abap_unit_assert=>assert_true(
          temp3 ).
    ENDLOOP.

  ENDMETHOD.

  METHOD category_left.

    DATA temp30 TYPE string_table.
    DATA lo_axis TYPE REF TO zabapdoc_cl_adoc_chart_axis.
    DATA lt_placed TYPE zabapdoc_cl_adoc_chart_axis=>ty_t_label.
    FIELD-SYMBOLS <temp32> LIKE LINE OF lt_placed.
    DATA temp33 LIKE sy-tabix.
    CLEAR temp30.
    INSERT `Example AG` INTO TABLE temp30.
    INSERT `ACME` INTO TABLE temp30.
    lo_axis = zabapdoc_cl_adoc_chart_axis=>category( labels   = temp30
                                                           side     = zabapdoc_cl_adoc_chart_axis=>side-left
                                                           font     = mo_font
                                                           max_room = 100 ).
    lo_axis->fit( 300 ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_chart_axis=>modes-full
                                        act = lo_axis->mode( ) ).
    " Example AG is 60 wide, and the gap
    cl_abap_unit_assert=>assert_equals( exp = 66
                                        act = lo_axis->room( ) ).
    lt_placed = lo_axis->labels( ).
    temp33 = sy-tabix.
    READ TABLE lt_placed INDEX 1 ASSIGNING <temp32>.
    sy-tabix = temp33.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 75
                                        act = <temp32>-position ).

  ENDMETHOD.

  METHOD category_left_short.

    " at most 100 for the room, 94 for a label: 15 characters a line, two
    " lines where a band is high enough
    DATA temp34 TYPE string_table.
    DATA lo_axis TYPE REF TO zabapdoc_cl_adoc_chart_axis.
    DATA temp36 TYPE string_table.
    DATA temp4 TYPE xsdboolean.
    CLEAR temp34.
    INSERT `Internationalization Holding GmbH` INTO TABLE temp34.
    INSERT `ACME GmbH North East Region` INTO TABLE temp34.
    lo_axis = zabapdoc_cl_adoc_chart_axis=>category(
                        labels   = temp34
                        side     = zabapdoc_cl_adoc_chart_axis=>side-left
                        font     = mo_font
                        max_room = 100 ).
    lo_axis->fit( 300 ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_chart_axis=>modes-short
                                        act = lo_axis->mode( ) ).
    CLEAR temp36.
    INSERT `Internationa.../Holding GmbH` INTO TABLE temp36.
    INSERT `ACME GmbH North/East Region` INTO TABLE temp36.
    cl_abap_unit_assert=>assert_equals( exp = temp36
                                        act = texts( lo_axis ) ).
    temp4 = boolc( lo_axis->room( ) <= 100 ).
    cl_abap_unit_assert=>assert_true( temp4 ).

  ENDMETHOD.

  METHOD category_left_thin.

    " bands of 5 pixels, a line is 14.4: every third label
    DATA lo_axis TYPE REF TO zabapdoc_cl_adoc_chart_axis.
    lo_axis = zabapdoc_cl_adoc_chart_axis=>category( labels   = numbered( count  = 60
                                                                                prefix = `Day` )
                                                           side     = zabapdoc_cl_adoc_chart_axis=>side-left
                                                           font     = mo_font
                                                           max_room = 100 ).
    lo_axis->fit( 300 ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_chart_axis=>modes-thin
                                        act = lo_axis->mode( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 20
                                        act = lines( lo_axis->labels( ) ) ).

  ENDMETHOD.

  METHOD category_empty.

    DATA temp38 TYPE string_table.
    DATA lo_axis TYPE REF TO zabapdoc_cl_adoc_chart_axis.
    CLEAR temp38.
    lo_axis = zabapdoc_cl_adoc_chart_axis=>category( labels = temp38
                                                           side   = zabapdoc_cl_adoc_chart_axis=>side-bottom
                                                           font   = mo_font ).
    lo_axis->fit( 300 ).
    cl_abap_unit_assert=>assert_initial( lo_axis->labels( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = lo_axis->room( ) ).

  ENDMETHOD.

  METHOD category_no_length.

    " an axis without a length has no label - and divides nothing by it
    DATA temp39 TYPE string_table.
    DATA lt_side LIKE temp39.
    DATA lv_side LIKE LINE OF lt_side.
      DATA temp41 TYPE string_table.
      DATA lo_axis TYPE REF TO zabapdoc_cl_adoc_chart_axis.
    CLEAR temp39.
    INSERT zabapdoc_cl_adoc_chart_axis=>side-bottom INTO TABLE temp39.
    INSERT zabapdoc_cl_adoc_chart_axis=>side-left INTO TABLE temp39.
    lt_side = temp39.
    LOOP AT lt_side INTO lv_side.
      CLEAR temp41.
      INSERT `North` INTO TABLE temp41.
      INSERT `South` INTO TABLE temp41.
      lo_axis = zabapdoc_cl_adoc_chart_axis=>category( labels = temp41
                                                             side   = lv_side
                                                             font   = mo_font ).
      lo_axis->fit( 0 ).
      cl_abap_unit_assert=>assert_initial( lo_axis->labels( ) ).
      cl_abap_unit_assert=>assert_equals( exp = 0
                                          act = lo_axis->room( ) ).
    ENDLOOP.

  ENDMETHOD.

  METHOD draw.

    DATA lo_svg TYPE REF TO zabapdoc_cl_adoc_chart_svg.
    DATA temp43 TYPE REF TO zabapdoc_if_adoc_chart_draw.
    DATA lo_canvas LIKE temp43.
    DATA lo_axis TYPE REF TO zabapdoc_cl_adoc_chart_axis.
    DATA temp44 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_box.
    TYPES temp1 TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
DATA lt_line TYPE temp1.
    DATA temp45 TYPE string_table.
    DATA temp3 TYPE string_table.
    DATA lv_line LIKE LINE OF lt_line.
    CREATE OBJECT lo_svg TYPE zabapdoc_cl_adoc_chart_svg.
    temp43 ?= lo_svg.
    lo_canvas = temp43.
    lo_axis = zabapdoc_cl_adoc_chart_axis=>value( min  = -50
                                                        max  = 100
                                                        side = zabapdoc_cl_adoc_chart_axis=>side-left
                                                        font = mo_font ).
    lo_axis->fit( 150 ).
    CLEAR temp44.
    temp44-x = 50.
    temp44-y = 20.
    temp44-width = 300.
    temp44-height = 150.
    lo_axis->place( temp44 ).
    lo_canvas->begin( width       = 400
                      height      = 200
                      title       = ``
                      description = `` ).
    lo_axis->draw( lo_canvas ).
    lo_axis->draw_base( lo_canvas ).
    lo_canvas->end( ).

    SPLIT lo_svg->result( ) AT |\n| INTO TABLE lt_line.
    " ticks -50, 0, 50, 100: three grid lines, the one at zero is the base
    CLEAR temp45.
    INSERT `<line x1="50" y1="170" x2="350" y2="170" stroke="#DDDDDD" stroke-width="1"/>` INTO TABLE temp45.
    INSERT `<line x1="50" y1="70" x2="350" y2="70" stroke="#DDDDDD" stroke-width="1"/>` INTO TABLE temp45.
    INSERT `<line x1="50" y1="20" x2="350" y2="20" stroke="#DDDDDD" stroke-width="1"/>` INTO TABLE temp45.
    INSERT `<text x="44" y="174.31" font-size="12" text-anchor="end" fill="#444444">-50</text>` INTO TABLE temp45.
    INSERT `<text x="44" y="124.31" font-size="12" text-anchor="end" fill="#444444">0</text>` INTO TABLE temp45.
    INSERT `<text x="44" y="74.31" font-size="12" text-anchor="end" fill="#444444">50</text>` INTO TABLE temp45.
    INSERT `<text x="44" y="24.31" font-size="12" text-anchor="end" fill="#444444">100</text>` INTO TABLE temp45.
    INSERT `<line x1="50" y1="120" x2="350" y2="120" stroke="#666666" stroke-width="1"/>` INTO TABLE temp45.
    CLEAR temp3.
    LOOP AT lt_line INTO lv_line WHERE table_line CP `<line*` OR table_line CP `<text*`.
      INSERT lv_line INTO TABLE temp3.
    ENDLOOP.
    cl_abap_unit_assert=>assert_equals(
        exp = temp45
        act = temp3 ).

  ENDMETHOD.

ENDCLASS.
