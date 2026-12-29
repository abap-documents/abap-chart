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
    METHODS value_fixed_decimals FOR TESTING.
    METHODS value_too_wide FOR TESTING.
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

    mo_font = NEW ltd_font( ).

  ENDMETHOD.

  METHOD texts.

    LOOP AT axis->labels( ) INTO DATA(ls_label).
      INSERT concat_lines_of( table = ls_label-t_line
                              sep   = `/` ) INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD numbered.

    DO count TIMES.
      INSERT |{ prefix } { sy-index }| INTO TABLE result.
    ENDDO.

  ENDMETHOD.

  METHOD value_room.

    DATA(lo_axis) = zabapdoc_cl_adoc_chart_axis=>value( min  = 0
                                                        max  = 100
                                                        side = zabapdoc_cl_adoc_chart_axis=>side-left
                                                        font = mo_font ).
    " 300 pixels: 6 steps wanted, 20 each
    lo_axis->fit( 300 ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `0` ) ( `20` ) ( `40` ) ( `60` ) ( `80` ) ( `100` ) )
                                        act = texts( lo_axis ) ).
    " 100 is 18 wide, and the gap
    cl_abap_unit_assert=>assert_equals( exp = 24
                                        act = lo_axis->room( ) ).
    " the top label stands half a capital above the axis
    cl_abap_unit_assert=>assert_equals( exp = '4.308'
                                        act = lo_axis->overhang_start( ) ).

  ENDMETHOD.

  METHOD value_short_and_long.

    DATA(lo_axis) = zabapdoc_cl_adoc_chart_axis=>value( min  = 0
                                                        max  = 100
                                                        side = zabapdoc_cl_adoc_chart_axis=>side-left
                                                        font = mo_font ).
    lo_axis->fit( 100 ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `0` ) ( `50` ) ( `100` ) )
                                        act = texts( lo_axis ) ).
    lo_axis->fit( 500 ).
    cl_abap_unit_assert=>assert_equals( exp = 11
                                        act = lines( lo_axis->ticks( ) ) ).

  ENDMETHOD.

  METHOD value_fewer_ticks.

    " along the bottom: 200 pixels want 4 steps of 200,000 - but 1,000,000
    " is 54 wide and its neighbour 42, 40 apart; 500,000 steps fit
    DATA(lo_axis) = zabapdoc_cl_adoc_chart_axis=>value( min    = 0
                                                        max    = 1000000
                                                        side   = zabapdoc_cl_adoc_chart_axis=>side-bottom
                                                        font   = mo_font
                                                        format = VALUE #( group = `,` ) ).
    lo_axis->fit( 200 ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `0` ) ( `500,000` ) ( `1,000,000` ) )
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
    DATA(lo_axis) = zabapdoc_cl_adoc_chart_axis=>value( min  = 0
                                                        max  = 1625
                                                        side = zabapdoc_cl_adoc_chart_axis=>side-left
                                                        font = mo_font ).
    lo_axis->fit( 66 ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `0` ) ( `1000` ) ( `2000` ) )
                                        act = texts( lo_axis ) ).
    " 20 pixels: two steps overlap, one is left
    lo_axis->fit( 20 ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lo_axis->ticks( ) ) ).

  ENDMETHOD.

  METHOD value_too_wide.

    " 13 characters of 6 are 78 wide, the ticks 70 apart
    DATA(lo_axis) = zabapdoc_cl_adoc_chart_axis=>value( min  = 0
                                                        max  = 1300000000000
                                                        side = zabapdoc_cl_adoc_chart_axis=>side-bottom
                                                        font = mo_font ).
    lo_axis->fit( 140 ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lines( lo_axis->ticks( ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `0` ) ( `1000000000000` ) )
                                        act = texts( lo_axis ) ).

  ENDMETHOD.

  METHOD value_fixed_decimals.

    " 0 to 2 in steps of 0.5 would be written 0, 1, 1, 2, 2 without decimals
    DATA(lo_axis) = zabapdoc_cl_adoc_chart_axis=>value( min    = 0
                                                        max    = 2
                                                        side   = zabapdoc_cl_adoc_chart_axis=>side-left
                                                        font   = mo_font
                                                        format = VALUE #( fixed = abap_true ) ).
    lo_axis->fit( 200 ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `0` ) ( `1` ) ( `2` ) )
                                        act = texts( lo_axis ) ).

  ENDMETHOD.

  METHOD value_position.

    DATA(lo_axis) = zabapdoc_cl_adoc_chart_axis=>value( min  = 0
                                                        max  = 100
                                                        side = zabapdoc_cl_adoc_chart_axis=>side-left
                                                        font = mo_font ).
    lo_axis->fit( 200 ).
    lo_axis->place( VALUE #( x = 50 y = 20 width = 300 height = 200 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 220
                                        act = lo_axis->position( 0 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 20
                                        act = lo_axis->position( 100 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 220
                                        act = lo_axis->base( ) ).

  ENDMETHOD.

  METHOD value_negative_base.

    " values below zero only: the base is zero, at the top
    DATA(lo_axis) = zabapdoc_cl_adoc_chart_axis=>value( min  = -80
                                                        max  = -10
                                                        side = zabapdoc_cl_adoc_chart_axis=>side-left
                                                        font = mo_font ).
    lo_axis->fit( 200 ).
    lo_axis->place( VALUE #( x = 50 y = 20 width = 300 height = 200 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 20
                                        act = lo_axis->base( ) ).
    " without zero, the base is the end of the domain nearest to it
    lo_axis = zabapdoc_cl_adoc_chart_axis=>value( min  = 10
                                                  max  = 80
                                                  zero = abap_false
                                                  side = zabapdoc_cl_adoc_chart_axis=>side-left
                                                  font = mo_font ).
    lo_axis->fit( 200 ).
    lo_axis->place( VALUE #( x = 50 y = 20 width = 300 height = 200 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 220
                                        act = lo_axis->base( ) ).

  ENDMETHOD.

  METHOD category_three.

    " 600 pixels, bands of 200: 27 characters are 162 wide, one line
    DATA(lt_label) = VALUE string_table( ( `ACME GmbH North East Region` ) ( `Example AG` ) ( `Q3` ) ).
    DATA(lo_axis) = zabapdoc_cl_adoc_chart_axis=>category( labels = lt_label
                                                           side   = zabapdoc_cl_adoc_chart_axis=>side-bottom
                                                           font   = mo_font ).
    lo_axis->fit( 600 ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_chart_axis=>modes-full
                                        act = lo_axis->mode( ) ).
    cl_abap_unit_assert=>assert_equals( exp = lt_label
                                        act = texts( lo_axis ) ).
    DATA(lt_placed) = lo_axis->labels( ).
    cl_abap_unit_assert=>assert_equals( exp = 300
                                        act = lt_placed[ 2 ]-position ).
    " the capitals, a quarter of the size below the baseline, the gap
    cl_abap_unit_assert=>assert_equals( exp = '17.616'
                                        act = lo_axis->room( ) ).

  ENDMETHOD.

  METHOD category_three_wrapped.

    " bands of 100, 94 for a label: two lines, nothing cut off
    DATA(lo_axis) = zabapdoc_cl_adoc_chart_axis=>category(
                        labels = VALUE #( ( `ACME GmbH North East Region` ) ( `Example AG` ) ( `Q3` ) )
                        side   = zabapdoc_cl_adoc_chart_axis=>side-bottom
                        font   = mo_font ).
    lo_axis->fit( 300 ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_chart_axis=>modes-wrap
                                        act = lo_axis->mode( ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = VALUE string_table( ( `ACME GmbH North/East Region` ) ( `Example AG` ) ( `Q3` ) )
        act = texts( lo_axis ) ).
    " a second line
    cl_abap_unit_assert=>assert_equals( exp = '32.016'
                                        act = lo_axis->room( ) ).

  ENDMETHOD.

  METHOD category_twelve_short.

    " bands of 50, 44 for a label - 7 characters a line
    DATA(lo_axis) = zabapdoc_cl_adoc_chart_axis=>category( labels = numbered( count  = 12
                                                                              prefix = `Region North East` )
                                                            side  = zabapdoc_cl_adoc_chart_axis=>side-bottom
                                                            font  = mo_font ).
    lo_axis->fit( 600 ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_chart_axis=>modes-short
                                        act = lo_axis->mode( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 12
                                        act = lines( lo_axis->labels( ) ) ).
    DATA(lt_text) = texts( lo_axis ).
    cl_abap_unit_assert=>assert_equals( exp = `Region/Nort...`
                                        act = lt_text[ 1 ] ).
    " no label wider than its band
    LOOP AT lo_axis->labels( ) INTO DATA(ls_label).
      cl_abap_unit_assert=>assert_true( xsdbool( ls_label-extent * 2 <= 44 ) ).
    ENDLOOP.

  ENDMETHOD.

  METHOD category_sixty_thin.

    " bands of 10: every fifth label, with the room of five bands
    DATA(lo_axis) = zabapdoc_cl_adoc_chart_axis=>category( labels = numbered( count  = 60
                                                                              prefix = `Day` )
                                                            side  = zabapdoc_cl_adoc_chart_axis=>side-bottom
                                                            font  = mo_font ).
    lo_axis->fit( 600 ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_chart_axis=>modes-thin
                                        act = lo_axis->mode( ) ).
    DATA(lt_label) = lo_axis->labels( ).
    cl_abap_unit_assert=>assert_equals( exp = 12
                                        act = lines( lt_label ) ).
    cl_abap_unit_assert=>assert_equals( exp = 6
                                        act = lt_label[ 2 ]-index ).
    DATA(lt_text) = texts( lo_axis ).
    cl_abap_unit_assert=>assert_equals( exp = `Day 6`
                                        act = lt_text[ 2 ] ).
    " the labels shown do not overlap
    LOOP AT lt_label INTO DATA(ls_label) FROM 2.
      DATA(ls_before) = lt_label[ sy-tabix - 1 ].
      cl_abap_unit_assert=>assert_true(
          xsdbool( ls_label-position - ls_before-position >= ls_label-extent + ls_before-extent ) ).
    ENDLOOP.

  ENDMETHOD.

  METHOD category_left.

    DATA(lo_axis) = zabapdoc_cl_adoc_chart_axis=>category( labels   = VALUE #( ( `Example AG` ) ( `ACME` ) )
                                                           side     = zabapdoc_cl_adoc_chart_axis=>side-left
                                                           font     = mo_font
                                                           max_room = 100 ).
    lo_axis->fit( 300 ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_chart_axis=>modes-full
                                        act = lo_axis->mode( ) ).
    " Example AG is 60 wide, and the gap
    cl_abap_unit_assert=>assert_equals( exp = 66
                                        act = lo_axis->room( ) ).
    DATA(lt_placed) = lo_axis->labels( ).
    cl_abap_unit_assert=>assert_equals( exp = 75
                                        act = lt_placed[ 1 ]-position ).

  ENDMETHOD.

  METHOD category_left_short.

    " at most 100 for the room, 94 for a label: 15 characters a line, two
    " lines where a band is high enough
    DATA(lo_axis) = zabapdoc_cl_adoc_chart_axis=>category(
                        labels   = VALUE #( ( `Internationalization Holding GmbH` ) ( `ACME GmbH North East Region` ) )
                        side     = zabapdoc_cl_adoc_chart_axis=>side-left
                        font     = mo_font
                        max_room = 100 ).
    lo_axis->fit( 300 ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_chart_axis=>modes-short
                                        act = lo_axis->mode( ) ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `Internationa.../Holding GmbH` )
                                                                  ( `ACME GmbH North/East Region` ) )
                                        act = texts( lo_axis ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( lo_axis->room( ) <= 100 ) ).

  ENDMETHOD.

  METHOD category_left_thin.

    " bands of 5 pixels, a line is 14.4: every third label
    DATA(lo_axis) = zabapdoc_cl_adoc_chart_axis=>category( labels   = numbered( count  = 60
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

    DATA(lo_axis) = zabapdoc_cl_adoc_chart_axis=>category( labels = VALUE #( )
                                                           side   = zabapdoc_cl_adoc_chart_axis=>side-bottom
                                                           font   = mo_font ).
    lo_axis->fit( 300 ).
    cl_abap_unit_assert=>assert_initial( lo_axis->labels( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = lo_axis->room( ) ).

  ENDMETHOD.

  METHOD category_no_length.

    " an axis without a length has no label - and divides nothing by it
    DATA(lt_side) = VALUE string_table( ( zabapdoc_cl_adoc_chart_axis=>side-bottom )
                                        ( zabapdoc_cl_adoc_chart_axis=>side-left ) ).
    LOOP AT lt_side INTO DATA(lv_side).
      DATA(lo_axis) = zabapdoc_cl_adoc_chart_axis=>category( labels = VALUE #( ( `North` ) ( `South` ) )
                                                             side   = lv_side
                                                             font   = mo_font ).
      lo_axis->fit( 0 ).
      cl_abap_unit_assert=>assert_initial( lo_axis->labels( ) ).
      cl_abap_unit_assert=>assert_equals( exp = 0
                                          act = lo_axis->room( ) ).
    ENDLOOP.

  ENDMETHOD.

  METHOD draw.

    DATA(lo_svg) = NEW zabapdoc_cl_adoc_chart_svg( ).
    DATA(lo_canvas) = CAST zabapdoc_if_adoc_chart_draw( lo_svg ).
    DATA(lo_axis) = zabapdoc_cl_adoc_chart_axis=>value( min  = -50
                                                        max  = 100
                                                        side = zabapdoc_cl_adoc_chart_axis=>side-left
                                                        font = mo_font ).
    lo_axis->fit( 150 ).
    lo_axis->place( VALUE #( x = 50 y = 20 width = 300 height = 150 ) ).
    lo_canvas->begin( width       = 400
                      height      = 200
                      title       = ``
                      description = `` ).
    lo_axis->draw( lo_canvas ).
    lo_axis->draw_base( lo_canvas ).
    lo_canvas->end( ).

    SPLIT lo_svg->result( ) AT |\n| INTO TABLE DATA(lt_line).
    " ticks -50, 0, 50, 100: three grid lines, the one at zero is the base
    cl_abap_unit_assert=>assert_equals(
        exp = VALUE string_table(
                  ( `<line x1="50" y1="170" x2="350" y2="170" stroke="#DDDDDD" stroke-width="1"/>` )
                  ( `<line x1="50" y1="70" x2="350" y2="70" stroke="#DDDDDD" stroke-width="1"/>` )
                  ( `<line x1="50" y1="20" x2="350" y2="20" stroke="#DDDDDD" stroke-width="1"/>` )
                  ( `<text x="44" y="174.31" font-size="12" text-anchor="end" fill="#444444">-50</text>` )
                  ( `<text x="44" y="124.31" font-size="12" text-anchor="end" fill="#444444">0</text>` )
                  ( `<text x="44" y="74.31" font-size="12" text-anchor="end" fill="#444444">50</text>` )
                  ( `<text x="44" y="24.31" font-size="12" text-anchor="end" fill="#444444">100</text>` )
                  ( `<line x1="50" y1="120" x2="350" y2="120" stroke="#666666" stroke-width="1"/>` ) )
        act = VALUE string_table( FOR lv_line IN lt_line WHERE ( table_line CP `<line*` OR table_line CP `<text*` )
                                  ( lv_line ) ) ).

  ENDMETHOD.

ENDCLASS.
