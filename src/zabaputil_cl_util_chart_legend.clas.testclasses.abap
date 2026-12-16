"! Text metrics that are easy to count: every character is half the
"! size wide - 6 pixels at the label size of 12 - a line 1.2 times the size
CLASS ltd_font DEFINITION FINAL
  FOR TESTING.

  PUBLIC SECTION.
    INTERFACES zabaputil_if_util_chart_font.

ENDCLASS.


CLASS ltd_font IMPLEMENTATION.

  METHOD zabaputil_if_util_chart_font~width.

    result = strlen( val ) * size / 2.

  ENDMETHOD.

  METHOD zabaputil_if_util_chart_font~height.

    result = size * '1.2'.

  ENDMETHOD.

ENDCLASS.


CLASS ltcl_legend DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    "! a size in pixels, to the thousandth
    TYPES ty_pixels TYPE p LENGTH 10 DECIMALS 3.

    DATA mo_font TYPE REF TO zabaputil_if_util_chart_font.

    METHODS setup.

    METHODS one_row FOR TESTING.
    METHODS two_rows FOR TESTING.
    METHODS wider_than_chart FOR TESTING.
    METHODS empty FOR TESTING.
    METHODS draw FOR TESTING.

ENDCLASS.


CLASS ltcl_legend IMPLEMENTATION.

  METHOD setup.

    mo_font = NEW ltd_font( ).

  ENDMETHOD.

  METHOD one_row.

    " ACME GmbH 54 and Example AG 60, each with swatch and spacing: 70, 76
    DATA(lo_legend) = zabaputil_cl_util_chart_legend=>create(
                          entries = VALUE #( ( label = `ACME GmbH` color = `#004488` )
                                             ( label = `Example AG` color = `#DDAA33` ) )
                          font    = mo_font ).
    lo_legend->fit( 600 ).
    cl_abap_unit_assert=>assert_equals(
        exp = VALUE zabaputil_cl_util_chart_legend=>ty_t_placed(
                  ( index = 1 row = 1 x = 0  label = `ACME GmbH`  width = 70 )
                  ( index = 2 row = 1 x = 88 label = `Example AG` width = 76 ) )
        act = lo_legend->placed( ) ).
    cl_abap_unit_assert=>assert_equals( exp = '14.4'
                                        act = CONV ty_pixels( lo_legend->height( ) ) ).

  ENDMETHOD.

  METHOD two_rows.

    " 70 + 18 + 76 = 164 do not fit 150: the second entry starts a row
    DATA(lo_legend) = zabaputil_cl_util_chart_legend=>create(
                          entries = VALUE #( ( label = `ACME GmbH` color = `#004488` )
                                             ( label = `Example AG` color = `#DDAA33` )
                                             ( label = `Q3` color = `#BB5566` ) )
                          font    = mo_font ).
    lo_legend->fit( 150 ).
    cl_abap_unit_assert=>assert_equals(
        exp = VALUE zabaputil_cl_util_chart_legend=>ty_t_placed(
                  ( index = 1 row = 1 x = 0  label = `ACME GmbH`  width = 70 )
                  ( index = 2 row = 2 x = 0  label = `Example AG` width = 76 )
                  ( index = 3 row = 2 x = 94 label = `Q3`         width = 28 ) )
        act = lo_legend->placed( ) ).
    cl_abap_unit_assert=>assert_equals( exp = '28.8'
                                        act = CONV ty_pixels( lo_legend->height( ) ) ).

  ENDMETHOD.

  METHOD wider_than_chart.

    " 100 wide: 84 for the label, 14 characters with ...
    DATA(lo_legend) = zabaputil_cl_util_chart_legend=>create(
                          entries = VALUE #( ( label = `Donaudampfschifffahrt Holding GmbH` color = `#004488` ) )
                          font    = mo_font ).
    lo_legend->fit( 100 ).
    DATA(lt_placed) = lo_legend->placed( ).
    cl_abap_unit_assert=>assert_equals( exp = `Donaudampfs...`
                                        act = lt_placed[ 1 ]-label ).
    cl_abap_unit_assert=>assert_true( xsdbool( lt_placed[ 1 ]-width <= 100 ) ).

  ENDMETHOD.

  METHOD empty.

    DATA(lo_legend) = zabaputil_cl_util_chart_legend=>create( entries = VALUE #( )
                                                              font    = mo_font ).
    lo_legend->fit( 600 ).
    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = CONV ty_pixels( lo_legend->height( ) ) ).

  ENDMETHOD.

  METHOD draw.

    DATA(lo_svg) = NEW zabaputil_cl_util_chart_svg( ).
    DATA(lo_canvas) = CAST zabaputil_if_util_chart_draw( lo_svg ).
    DATA(lo_legend) = zabaputil_cl_util_chart_legend=>create(
                          entries = VALUE #( ( label = `ACME GmbH` color = `#004488` )
                                             ( label = `Example AG` color = `#DDAA33` ) )
                          font    = mo_font ).
    lo_legend->fit( 600 ).
    lo_canvas->begin( width       = 640
                      height      = 400
                      title       = ``
                      description = `` ).
    " the row of 164 centred in 600 from 20: it starts at 238
    lo_legend->draw( canvas = lo_canvas
                     box    = VALUE #( x = 20 y = 370 width = 600 height = '14.4' ) ).
    lo_canvas->end( ).
    SPLIT lo_svg->result( ) AT |\n| INTO TABLE DATA(lt_line).
    cl_abap_unit_assert=>assert_equals(
        exp = VALUE string_table( ( `<rect x="238" y="372.2" width="10" height="10" fill="#004488"/>` )
                                  ( `<text x="254" y="381.51" font-size="12" fill="#444444">ACME GmbH</text>` )
                                  ( `<rect x="326" y="372.2" width="10" height="10" fill="#DDAA33"/>` )
                                  ( `<text x="342" y="381.51" font-size="12" fill="#444444">Example AG</text>` ) )
        act = VALUE string_table( FOR lv_line IN lt_line WHERE ( table_line CP `<rect*` OR table_line CP `<text*` )
                                  ( lv_line ) ) ).

  ENDMETHOD.

ENDCLASS.
