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

    CREATE OBJECT mo_svg.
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

    DATA temp1 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
    DATA temp2 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
    DATA temp3 TYPE string_table.
    CLEAR temp1.
    temp1-stroke = `#dddddd`.
    mo_canvas->line( x1    = 10
                     y1    = 20
                     x2    = 30
                     y2    = 20
                     style = temp1 ).
    CLEAR temp2.
    temp2-stroke = `#000000`.
    temp2-stroke_width = 2.
    mo_canvas->line( x1    = 0
                     y1    = 0
                     x2    = 1
                     y2    = 1
                     style = temp2 ).
    CLEAR temp3.
    INSERT `<line x1="10" y1="20" x2="30" y2="20" stroke="#DDDDDD" stroke-width="1"/>` INTO TABLE temp3.
    INSERT `<line x1="0" y1="0" x2="1" y2="1" stroke="#000000" stroke-width="2"/>` INTO TABLE temp3.
    cl_abap_unit_assert=>assert_equals(
        exp = temp3
        act = body( ) ).

  ENDMETHOD.

  METHOD rect.

    DATA temp5 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
    DATA temp6 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
    DATA temp7 TYPE string_table.
    CLEAR temp5.
    temp5-fill = `#FFFFFF`.
    mo_canvas->rect( x      = 0
                     y      = 0
                     width  = 640
                     height = 400
                     style  = temp5 ).
    CLEAR temp6.
    temp6-stroke = `#000000`.
    mo_canvas->rect( x      = 10
                     y      = 10
                     width  = 5
                     height = 5
                     style  = temp6 ).
    CLEAR temp7.
    INSERT `<rect x="0" y="0" width="640" height="400" fill="#FFFFFF"/>` INTO TABLE temp7.
    INSERT `<rect x="10" y="10" width="5" height="5" fill="none" stroke="#000000" stroke-width="1"/>` INTO TABLE temp7.
    cl_abap_unit_assert=>assert_equals(
        exp = temp7
        act = body( ) ).

  ENDMETHOD.

  METHOD path.

    " a quarter of a circle around 100, 100
    DATA temp9 TYPE zabapdoc_if_adoc_chart_draw=>ty_t_segment.
    DATA temp10 LIKE LINE OF temp9.
    DATA temp1 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
    DATA temp11 TYPE zabapdoc_if_adoc_chart_draw=>ty_t_segment.
    DATA temp12 LIKE LINE OF temp11.
    DATA temp2 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
    DATA temp13 TYPE string_table.
    CLEAR temp9.
    CLEAR temp10.
    temp10-command = zabapdoc_if_adoc_chart_draw=>command-move.
    temp10-x = 100.
    temp10-y = 100.
    INSERT temp10 INTO TABLE temp9.
    CLEAR temp10.
    temp10-command = zabapdoc_if_adoc_chart_draw=>command-line.
    temp10-x = 100.
    temp10-y = 50.
    INSERT temp10 INTO TABLE temp9.
    CLEAR temp10.
    temp10-command = zabapdoc_if_adoc_chart_draw=>command-arc.
    temp10-x = 150.
    temp10-y = 100.
    temp10-radius = 50.
    temp10-sweep = abap_true.
    INSERT temp10 INTO TABLE temp9.
    CLEAR temp10.
    temp10-command = zabapdoc_if_adoc_chart_draw=>command-close.
    INSERT temp10 INTO TABLE temp9.
    CLEAR temp1.
    temp1-fill = `#004488`.
    temp1-stroke = `#FFFFFF`.
    mo_canvas->path(
        segments = temp9
        style    = temp1 ).
    CLEAR temp11.
    CLEAR temp12.
    temp12-command = zabapdoc_if_adoc_chart_draw=>command-move.
    temp12-x = 0.
    temp12-y = 0.
    INSERT temp12 INTO TABLE temp11.
    CLEAR temp12.
    temp12-command = zabapdoc_if_adoc_chart_draw=>command-arc.
    temp12-x = 10.
    temp12-y = 0.
    temp12-radius = 5.
    temp12-large = abap_true.
    INSERT temp12 INTO TABLE temp11.
    CLEAR temp2.
    temp2-stroke = `#000000`.
    mo_canvas->path(
        segments = temp11
        style    = temp2 ).
    CLEAR temp13.
    INSERT `<path d="M 100 100 L 100 50 A 50 50 0 0 1 150 100 Z" fill="#004488" stroke="#FFFFFF" stroke-width="1"/>` INTO TABLE temp13.
    INSERT `<path d="M 0 0 A 5 5 0 1 0 10 0" fill="none" stroke="#000000" stroke-width="1"/>` INTO TABLE temp13.
    cl_abap_unit_assert=>assert_equals(
        exp = temp13
        act = body( ) ).

  ENDMETHOD.

  METHOD text.

    DATA temp15 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
    DATA temp16 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
    DATA temp17 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
    DATA temp18 TYPE string_table.
    DATA temp3 LIKE LINE OF temp18.
    CLEAR temp15.
    temp15-fill = `#222222`.
    temp15-font_size = 16.
    temp15-bold = abap_true.
    temp15-anchor = zabapdoc_if_adoc_chart_draw=>anchor-middle.
    mo_canvas->text( x     = 320
                     y     = 24
                     val   = `Revenue per quarter`
                     style = temp15 ).
    CLEAR temp16.
    temp16-fill = `#555555`.
    temp16-font_size = 12.
    temp16-anchor = zabapdoc_if_adoc_chart_draw=>anchor-start.
    mo_canvas->text( x     = 10
                     y     = 50
                     val   = `Q1`
                     style = temp16 ).
    CLEAR temp17.
    temp17-fill = `#555555`.
    temp17-font_size = '11.5'.
    temp17-anchor = zabapdoc_if_adoc_chart_draw=>anchor-end.
    mo_canvas->text( x     = 60
                     y     = 50
                     val   = `100`
                     style = temp17 ).
    CLEAR temp18.
    temp3 = `<text x="320" y="24" font-size="16" font-weight="bold" text-anchor="middle" fill="#222222">`
&& `Revenue per quarter</text>`.
    INSERT temp3 INTO TABLE temp18.
    INSERT `<text x="10" y="50" font-size="12" fill="#555555">Q1</text>` INTO TABLE temp18.
    INSERT `<text x="60" y="50" font-size="11.5" text-anchor="end" fill="#555555">100</text>` INTO TABLE temp18.
    cl_abap_unit_assert=>assert_equals(
        exp = temp18
        act = body( ) ).

  ENDMETHOD.

  METHOD text_escaped.

    DATA temp20 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
    DATA temp21 TYPE string_table.
    DATA temp4 LIKE LINE OF temp21.
    CLEAR temp20.
    temp20-fill = `#000000`.
    temp20-font_size = 12.
    mo_canvas->text( x     = 0
                     y     = 10
                     val   = |R&D <"North"> 'East'\nWest|
                     style = temp20 ).
    CLEAR temp21.
    temp4 = `<text x="0" y="10" font-size="12" fill="#000000">`
&& `R&amp;D &lt;&quot;North&quot;&gt; &apos;East&apos; West</text>`.
    INSERT temp4 INTO TABLE temp21.
    cl_abap_unit_assert=>assert_equals(
        exp = temp21
        act = body( ) ).

  ENDMETHOD.

  METHOD negative_fractional.

    DATA temp23 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
    DATA temp24 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
    DATA temp25 TYPE string_table.
    CLEAR temp23.
    temp23-fill = `#BB5566`.
    mo_canvas->rect( x      = '-10.25'
                     y      = '0.333'
                     width  = '2.005'
                     height = '99.999'
                     style  = temp23 ).
    CLEAR temp24.
    temp24-stroke = `#000000`.
    temp24-stroke_width = '0.5'.
    mo_canvas->line( x1    = '-0.5'
                     y1    = '-1'
                     x2    = '1.5'
                     y2    = '2.25'
                     style = temp24 ).
    CLEAR temp25.
    INSERT `<rect x="-10.25" y="0.33" width="2.01" height="100" fill="#BB5566"/>` INTO TABLE temp25.
    INSERT `<line x1="-0.5" y1="-1" x2="1.5" y2="2.25" stroke="#000000" stroke-width="0.5"/>` INTO TABLE temp25.
    cl_abap_unit_assert=>assert_equals(
        exp = temp25
        act = body( ) ).

  ENDMETHOD.

  METHOD subset.

    " every element and attribute the writer writes is one of the list in
    " AGENTS.md, "The SVG subset"
    DATA temp27 TYPE string_table.
    DATA lt_allowed LIKE temp27.
    DATA temp29 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
    DATA temp30 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
    DATA temp31 TYPE zabapdoc_if_adoc_chart_draw=>ty_t_segment.
    DATA temp32 LIKE LINE OF temp31.
    DATA temp5 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
    DATA temp33 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
    DATA lt_line TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
    DATA lv_line LIKE LINE OF lt_line.
      DATA lv_tag TYPE string.
      DATA temp34 TYPE string_table.
      DATA lv_head TYPE string.
      DATA lt_part TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
      DATA lv_part LIKE LINE OF lt_part.
          DATA lv_name TYPE string.
    CLEAR temp27.
    INSERT `svg xmlns` INTO TABLE temp27.
    INSERT `svg width` INTO TABLE temp27.
    INSERT `svg height` INTO TABLE temp27.
    INSERT `svg viewBox` INTO TABLE temp27.
    INSERT `svg role` INTO TABLE temp27.
    INSERT `svg font-family` INTO TABLE temp27.
    INSERT `title` INTO TABLE temp27.
    INSERT `desc` INTO TABLE temp27.
    INSERT `rect x` INTO TABLE temp27.
    INSERT `rect y` INTO TABLE temp27.
    INSERT `rect width` INTO TABLE temp27.
    INSERT `rect height` INTO TABLE temp27.
    INSERT `rect fill` INTO TABLE temp27.
    INSERT `rect stroke` INTO TABLE temp27.
    INSERT `rect stroke-width` INTO TABLE temp27.
    INSERT `line x1` INTO TABLE temp27.
    INSERT `line y1` INTO TABLE temp27.
    INSERT `line x2` INTO TABLE temp27.
    INSERT `line y2` INTO TABLE temp27.
    INSERT `line stroke` INTO TABLE temp27.
    INSERT `line stroke-width` INTO TABLE temp27.
    INSERT `path d` INTO TABLE temp27.
    INSERT `path fill` INTO TABLE temp27.
    INSERT `path stroke` INTO TABLE temp27.
    INSERT `path stroke-width` INTO TABLE temp27.
    INSERT `text x` INTO TABLE temp27.
    INSERT `text y` INTO TABLE temp27.
    INSERT `text font-size` INTO TABLE temp27.
    INSERT `text font-weight` INTO TABLE temp27.
    INSERT `text text-anchor` INTO TABLE temp27.
    INSERT `text fill` INTO TABLE temp27.
    lt_allowed = temp27.

    CLEAR temp29.
    temp29-fill = `#000000`.
    temp29-stroke = `#000000`.
    mo_canvas->rect( x      = 0
                     y      = 0
                     width  = 1
                     height = 1
                     style  = temp29 ).
    CLEAR temp30.
    temp30-stroke = `#000000`.
    mo_canvas->line( x1    = 0
                     y1    = 0
                     x2    = 1
                     y2    = 1
                     style = temp30 ).
    CLEAR temp31.
    temp32-command = zabapdoc_if_adoc_chart_draw=>command-move.
    INSERT temp32 INTO TABLE temp31.
    CLEAR temp5.
    temp5-fill = `#000000`.
    temp5-stroke = `#000000`.
    mo_canvas->path( segments = temp31
                     style    = temp5 ).
    CLEAR temp33.
    temp33-fill = `#000000`.
    temp33-bold = abap_true.
    temp33-anchor = zabapdoc_if_adoc_chart_draw=>anchor-end.
    mo_canvas->text( x     = 0
                     y     = 0
                     val   = `a`
                     style = temp33 ).
    mo_canvas->end( ).

    SPLIT mo_svg->result( ) AT |\n| INTO TABLE lt_line.
    LOOP AT lt_line INTO lv_line WHERE table_line CP `<*` AND NOT table_line CP `</*`.
      " the element, then name="value" pairs
      lv_tag = substring_before( val   = substring_after( val = lv_line
                                                                sub = `<` )
                                       regex = `[ />]` ).
      CLEAR temp34.
      INSERT `svg` INTO TABLE temp34.
      INSERT `title` INTO TABLE temp34.
      INSERT `desc` INTO TABLE temp34.
      INSERT `rect` INTO TABLE temp34.
      INSERT `line` INTO TABLE temp34.
      INSERT `path` INTO TABLE temp34.
      INSERT `text` INTO TABLE temp34.
      cl_abap_unit_assert=>assert_table_contains( line  = lv_tag
                                                  table = temp34 ).
      lv_head = substring_before( val = lv_line
                                        sub = `>` ).
      SPLIT lv_head AT `"` INTO TABLE lt_part.
      LOOP AT lt_part INTO lv_part.
        " the names stand before the odd quotes
        IF sy-tabix MOD 2 = 1 AND lv_part CS `=`.
          lv_name = segment( val   = condense( substring_before( val = lv_part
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
