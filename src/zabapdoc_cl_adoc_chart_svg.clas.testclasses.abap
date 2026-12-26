CLASS ltcl_svg DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    DATA mo_svg    TYPE REF TO zabapdoc_cl_adoc_chart_svg.
    DATA mo_canvas TYPE REF TO zabapdoc_if_adoc_chart_draw.

    METHODS setup.

    "! The lines between the head - the root, title and desc - and the end
    METHODS body
      RETURNING
        VALUE(result) TYPE string_table.

    METHODS number FOR TESTING.
    METHODS escape FOR TESTING.
    METHODS head FOR TESTING.
    METHODS line FOR TESTING.
    METHODS rect FOR TESTING.
    METHODS path FOR TESTING.
    METHODS text FOR TESTING.
    METHODS text_escaped FOR TESTING.
    METHODS negative_fractional FOR TESTING.
    METHODS subset FOR TESTING.

ENDCLASS.


CLASS ltcl_svg IMPLEMENTATION.

  METHOD setup.

    mo_svg = NEW #( ).
    mo_canvas = mo_svg.
    mo_canvas->begin( width       = 640
                      height      = 400
                      title       = `Revenue`
                      description = `A bar chart` ).

  ENDMETHOD.

  METHOD body.

    mo_canvas->end( ).
    SPLIT mo_svg->result( ) AT |\n| INTO TABLE result.
    " the head, </svg> and the empty line after the last line feed
    DELETE result TO 3.
    DELETE result WHERE table_line = `</svg>` OR table_line IS INITIAL.

  ENDMETHOD.

  METHOD number.

    cl_abap_unit_assert=>assert_equals( exp = `0`
                                        act = zabapdoc_cl_adoc_chart_svg=>number( 0 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `12`
                                        act = zabapdoc_cl_adoc_chart_svg=>number( 12 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `-0.5`
                                        act = zabapdoc_cl_adoc_chart_svg=>number( '-0.5' ) ).
    cl_abap_unit_assert=>assert_equals( exp = `1234.57`
                                        act = zabapdoc_cl_adoc_chart_svg=>number( '1234.5678' ) ).
    cl_abap_unit_assert=>assert_equals( exp = `0.13`
                                        act = zabapdoc_cl_adoc_chart_svg=>number( '0.125' ) ).
    cl_abap_unit_assert=>assert_equals( exp = `-0.13`
                                        act = zabapdoc_cl_adoc_chart_svg=>number( '-0.125' ) ).
    cl_abap_unit_assert=>assert_equals( exp = `0`
                                        act = zabapdoc_cl_adoc_chart_svg=>number( '-0.004' ) ).
    cl_abap_unit_assert=>assert_equals( exp = `0.05`
                                        act = zabapdoc_cl_adoc_chart_svg=>number( '0.05' ) ).
    cl_abap_unit_assert=>assert_equals( exp = `1000000`
                                        act = zabapdoc_cl_adoc_chart_svg=>number( 1000000 ) ).

  ENDMETHOD.

  METHOD escape.

    cl_abap_unit_assert=>assert_equals(
        exp = `a &lt;b&gt; &amp; &quot;c&quot; &apos;d&apos;`
        act = zabapdoc_cl_adoc_chart_svg=>escape( `a <b> & "c" 'd'` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `&amp;amp;`
                                        act = zabapdoc_cl_adoc_chart_svg=>escape( `&amp;` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `one two  three`
                                        act = zabapdoc_cl_adoc_chart_svg=>escape( |one\ntwo\r\nthree| ) ).
    " a form feed out of an old long text is no character of XML at all
    cl_abap_unit_assert=>assert_equals(
        exp = `one two`
        act = zabapdoc_cl_adoc_chart_svg=>escape( |one{ cl_abap_char_utilities=>form_feed }two| ) ).

  ENDMETHOD.

  METHOD head.

    mo_canvas->end( ).
    cl_abap_unit_assert=>assert_equals(
        exp = |<svg xmlns="http://www.w3.org/2000/svg" width="640" height="400" viewBox="0 0 640 400" role="img"|
           && | font-family="Helvetica, Arial, sans-serif">\n|
           && |<title>Revenue</title>\n|
           && |<desc>A bar chart</desc>\n|
           && |</svg>\n|
        act = mo_svg->result( ) ).

  ENDMETHOD.

  METHOD line.

    mo_canvas->line( x1    = 10
                     y1    = 20
                     x2    = 30
                     y2    = 20
                     style = VALUE #( stroke = `#dddddd` ) ).
    mo_canvas->line( x1    = 0
                     y1    = 0
                     x2    = 1
                     y2    = 1
                     style = VALUE #( stroke = `#000000` stroke_width = 2 ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = VALUE string_table( ( `<line x1="10" y1="20" x2="30" y2="20" stroke="#DDDDDD" stroke-width="1"/>` )
                                  ( `<line x1="0" y1="0" x2="1" y2="1" stroke="#000000" stroke-width="2"/>` ) )
        act = body( ) ).

  ENDMETHOD.

  METHOD rect.

    mo_canvas->rect( x      = 0
                     y      = 0
                     width  = 640
                     height = 400
                     style  = VALUE #( fill = `#FFFFFF` ) ).
    mo_canvas->rect( x      = 10
                     y      = 10
                     width  = 5
                     height = 5
                     style  = VALUE #( stroke = `#000000` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = VALUE string_table( ( `<rect x="0" y="0" width="640" height="400" fill="#FFFFFF"/>` )
                                  ( `<rect x="10" y="10" width="5" height="5" fill="none" stroke="#000000" stroke-width="1"/>` ) )
        act = body( ) ).

  ENDMETHOD.

  METHOD path.

    " a quarter of a circle around 100, 100
    mo_canvas->path(
        segments = VALUE #( ( command = zabapdoc_if_adoc_chart_draw=>command-move x = 100 y = 100 )
                            ( command = zabapdoc_if_adoc_chart_draw=>command-line x = 100 y = 50 )
                            ( command = zabapdoc_if_adoc_chart_draw=>command-arc x = 150 y = 100 radius = 50
                              sweep = abap_true )
                            ( command = zabapdoc_if_adoc_chart_draw=>command-close ) )
        style    = VALUE #( fill = `#004488` stroke = `#FFFFFF` ) ).
    mo_canvas->path(
        segments = VALUE #( ( command = zabapdoc_if_adoc_chart_draw=>command-move x = 0 y = 0 )
                            ( command = zabapdoc_if_adoc_chart_draw=>command-arc x = 10 y = 0 radius = 5
                              large = abap_true ) )
        style    = VALUE #( stroke = `#000000` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = VALUE string_table(
                  ( `<path d="M 100 100 L 100 50 A 50 50 0 0 1 150 100 Z" fill="#004488" stroke="#FFFFFF" stroke-width="1"/>` )
                  ( `<path d="M 0 0 A 5 5 0 1 0 10 0" fill="none" stroke="#000000" stroke-width="1"/>` ) )
        act = body( ) ).

  ENDMETHOD.

  METHOD text.

    mo_canvas->text( x     = 320
                     y     = 24
                     val   = `Revenue per quarter`
                     style = VALUE #( fill      = `#222222`
                                      font_size = 16
                                      bold      = abap_true
                                      anchor    = zabapdoc_if_adoc_chart_draw=>anchor-middle ) ).
    mo_canvas->text( x     = 10
                     y     = 50
                     val   = `Q1`
                     style = VALUE #( fill      = `#555555`
                                      font_size = 12
                                      anchor    = zabapdoc_if_adoc_chart_draw=>anchor-start ) ).
    mo_canvas->text( x     = 60
                     y     = 50
                     val   = `100`
                     style = VALUE #( fill      = `#555555`
                                      font_size = '11.5'
                                      anchor    = zabapdoc_if_adoc_chart_draw=>anchor-end ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = VALUE string_table(
                  ( `<text x="320" y="24" font-size="16" font-weight="bold" text-anchor="middle" fill="#222222">`
                    && `Revenue per quarter</text>` )
                  ( `<text x="10" y="50" font-size="12" fill="#555555">Q1</text>` )
                  ( `<text x="60" y="50" font-size="11.5" text-anchor="end" fill="#555555">100</text>` ) )
        act = body( ) ).

  ENDMETHOD.

  METHOD text_escaped.

    mo_canvas->text( x     = 0
                     y     = 10
                     val   = |R&D <"North"> 'East'\nWest|
                     style = VALUE #( fill = `#000000` font_size = 12 ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = VALUE string_table(
                  ( `<text x="0" y="10" font-size="12" fill="#000000">`
                    && `R&amp;D &lt;&quot;North&quot;&gt; &apos;East&apos; West</text>` ) )
        act = body( ) ).

  ENDMETHOD.

  METHOD negative_fractional.

    mo_canvas->rect( x      = '-10.25'
                     y      = '0.333'
                     width  = '2.005'
                     height = '99.999'
                     style  = VALUE #( fill = `#BB5566` ) ).
    mo_canvas->line( x1    = '-0.5'
                     y1    = '-1'
                     x2    = '1.5'
                     y2    = '2.25'
                     style = VALUE #( stroke = `#000000` stroke_width = '0.5' ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = VALUE string_table(
                  ( `<rect x="-10.25" y="0.33" width="2.01" height="100" fill="#BB5566"/>` )
                  ( `<line x1="-0.5" y1="-1" x2="1.5" y2="2.25" stroke="#000000" stroke-width="0.5"/>` ) )
        act = body( ) ).

  ENDMETHOD.

  METHOD subset.

    " every element and attribute the writer writes is one of the list in
    " AGENTS.md, "The SVG subset"
    DATA(lt_allowed) = VALUE string_table(
        ( `svg xmlns` ) ( `svg width` ) ( `svg height` ) ( `svg viewBox` ) ( `svg role` ) ( `svg font-family` )
        ( `title` ) ( `desc` )
        ( `rect x` ) ( `rect y` ) ( `rect width` ) ( `rect height` )
        ( `rect fill` ) ( `rect stroke` ) ( `rect stroke-width` )
        ( `line x1` ) ( `line y1` ) ( `line x2` ) ( `line y2` ) ( `line stroke` ) ( `line stroke-width` )
        ( `path d` ) ( `path fill` ) ( `path stroke` ) ( `path stroke-width` )
        ( `text x` ) ( `text y` ) ( `text font-size` ) ( `text font-weight` ) ( `text text-anchor` )
        ( `text fill` ) ).

    mo_canvas->rect( x      = 0
                     y      = 0
                     width  = 1
                     height = 1
                     style  = VALUE #( fill = `#000000` stroke = `#000000` ) ).
    mo_canvas->line( x1    = 0
                     y1    = 0
                     x2    = 1
                     y2    = 1
                     style = VALUE #( stroke = `#000000` ) ).
    mo_canvas->path( segments = VALUE #( ( command = zabapdoc_if_adoc_chart_draw=>command-move ) )
                     style    = VALUE #( fill = `#000000` stroke = `#000000` ) ).
    mo_canvas->text( x     = 0
                     y     = 0
                     val   = `a`
                     style = VALUE #( fill   = `#000000`
                                      bold   = abap_true
                                      anchor = zabapdoc_if_adoc_chart_draw=>anchor-end ) ).
    mo_canvas->end( ).

    SPLIT mo_svg->result( ) AT |\n| INTO TABLE DATA(lt_line).
    LOOP AT lt_line INTO DATA(lv_line) WHERE table_line CP `<*` AND NOT table_line CP `</*`.
      " the element, then name="value" pairs
      DATA(lv_tag) = substring_before( val   = substring_after( val = lv_line
                                                                sub = `<` )
                                       regex = `[ />]` ).
      cl_abap_unit_assert=>assert_table_contains( line  = lv_tag
                                                  table = VALUE string_table( ( `svg` ) ( `title` ) ( `desc` )
                                                                              ( `rect` ) ( `line` ) ( `path` )
                                                                              ( `text` ) ) ).
      DATA(lv_head) = substring_before( val = lv_line
                                        sub = `>` ).
      SPLIT lv_head AT `"` INTO TABLE DATA(lt_part).
      LOOP AT lt_part INTO DATA(lv_part).
        " the names stand before the odd quotes
        IF sy-tabix MOD 2 = 1 AND lv_part CS `=`.
          DATA(lv_name) = segment( val   = condense( substring_before( val = lv_part
                                                                       sub = `=` ) )
                                   index = -1
                                   sep   = ` ` ).
          cl_abap_unit_assert=>assert_table_contains( line  = |{ lv_tag } { lv_name }|
                                                      table = lt_allowed ).
        ENDIF.
      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
