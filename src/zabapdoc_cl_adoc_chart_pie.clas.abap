"! <p class="shorttext synchronized">chart - pie chart</p>
"! A pie: the first series, a slice per category, clockwise from the top,
"! each in the colour of its category's place in the palette and parted
"! from the next by a white line. The percentage stands in a slice where
"! it fits; the legend names every category with its percentage, so that
"! no share is lost when a slice is too narrow for its text. Zero values
"! are left out, negative values raise - a pie cannot show them. A donut
"! is the same with a hole - its size by the configuration (hole, per cent
"! of the radius) - and the total in the middle. Called by
"! zabapdoc_cl_adoc_chart=>draw( ) for the types pie and donut.
CLASS zabapdoc_cl_adoc_chart_pie DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    "! The font size of the percentages in the slices
    CONSTANTS label_size TYPE f VALUE 12.

    "! Where the percentage stands, as a share of the radius
    CONSTANTS label_radius TYPE f VALUE '0.65'.

    CONSTANTS pi TYPE f VALUE '3.14159265358979'.

    CONSTANTS half TYPE f VALUE '0.5'.

    "! From this share of the circle on a slice is drawn with two arcs: the
    "! ends of one would lie so close together that the two decimals of the
    "! SVG displace it, or make them one point - then it is not drawn at all
    CONSTANTS nearly_whole TYPE f VALUE '0.99'.

    "! The hole of a donut when the configuration gives none, per cent of
    "! the radius
    CONSTANTS default_hole TYPE i VALUE 55.

    "! The font size of the total in a donut
    CONSTANTS total_size TYPE f VALUE 16.

    TYPES:
      "! A slice
      BEGIN OF ty_s_slice,
        "! the category, from 1
        category TYPE i,
        "! where it starts and ends, as shares of the circle from the top,
        "! clockwise: 0 to 1
        from     TYPE f,
        !to      TYPE f,
        "! its share in per cent
        percent  TYPE f,
      END OF ty_s_slice.
    TYPES ty_t_slice TYPE STANDARD TABLE OF ty_s_slice WITH DEFAULT KEY.

    "! Draws the pie or donut chart of the data
    "! @parameter data   | the data, read
    "! @parameter config | the configuration, with its defaults
    "! @parameter canvas | where it is drawn, begun
    "! @parameter font   | the text metrics
    "! @raising zabapdoc_cx_adoc_chart_error | a negative value
    CLASS-METHODS draw
      IMPORTING
        data   TYPE zabapdoc_cl_adoc_chart=>ty_s_data
        config TYPE zabapdoc_cl_adoc_chart=>ty_s_config
        canvas TYPE REF TO zabapdoc_if_adoc_chart_draw
        font   TYPE REF TO zabapdoc_if_adoc_chart_font.

    "! The slices of the values: a slice per value above zero
    "! @parameter values     | the values, one per category
    "! @parameter categories | the categories, for the message of a
    "!                         negative value
    "! @raising zabapdoc_cx_adoc_chart_error | a negative value
    CLASS-METHODS slices
      IMPORTING
        !values       TYPE zabapdoc_cl_adoc_chart=>ty_t_value
        categories    TYPE string_table OPTIONAL
      RETURNING
        VALUE(result) TYPE ty_t_slice.

    "! The path of a slice: from the centre to the circle, along it
    "! clockwise, back to the centre; a whole circle without the lines, a
    "! nearly whole one with two arcs.
    "! With an inner radius a segment of a ring: along the outer circle
    "! clockwise, back along the inner one; a whole ring is the outer
    "! circle clockwise and the inner one the other way round, so that it
    "! stays empty under the nonzero rule
    "! @parameter cx     | the centre
    "! @parameter cy     | the centre
    "! @parameter radius | the radius
    "! @parameter from   | where it starts, a share of the circle from the top
    "! @parameter to     | where it ends
    "! @parameter inner  | the radius of the hole; 0 for a slice of a pie
    CLASS-METHODS path
      IMPORTING
        cx            TYPE f
        cy            TYPE f
        radius        TYPE f
        from          TYPE f
        !to           TYPE f
        inner         TYPE f DEFAULT 0
      RETURNING
        VALUE(result) TYPE zabapdoc_if_adoc_chart_draw=>ty_t_segment.

    "! The point at a share of the circle from the top, clockwise
    CLASS-METHODS point
      IMPORTING
        cx     TYPE f
        cy     TYPE f
        radius TYPE f
        share  TYPE f
      EXPORTING
        x      TYPE f
        y      TYPE f.

    "! A percentage as text, without decimals: 42 %; above zero and
    "! below a half, which would round to 0 %: <1 %; below 100 and rounded
    "! to it: >99 %. Each is rounded on its own, so that equal slices show
    "! the same number; their sum can be 99 or 101 %
    CLASS-METHODS percent
      IMPORTING
        val           TYPE f
        format        TYPE zabapdoc_cl_adoc_chart=>ty_s_format OPTIONAL
      RETURNING
        VALUE(result) TYPE string.

  PROTECTED SECTION.

  PRIVATE SECTION.

    "! Makes two arcs of one of a path, the first to a point between
    "! @parameter index    | the place of the arc in the path
    "! @parameter cx       | the centre
    "! @parameter cy       | the centre
    "! @parameter share    | where the first one ends, a share of the circle
    "!                       from the top
    "! @parameter segments | the path
    CLASS-METHODS halve_arc
      IMPORTING
        !index   TYPE i
        cx       TYPE f
        cy       TYPE f
        share    TYPE f
      CHANGING
        segments TYPE zabapdoc_if_adoc_chart_draw=>ty_t_segment.

    "! A text box lies inside a slice: its corners within the circle, out
    "! of the hole and within the angles of the slice
    CLASS-METHODS inside
      IMPORTING
        cx            TYPE f
        cy            TYPE f
        radius        TYPE f
        inner         TYPE f
        slice         TYPE ty_s_slice
        x             TYPE f
        y             TYPE f
        width         TYPE f
        height        TYPE f
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! The share of the circle from the top, clockwise, a point is at
    CLASS-METHODS share_of
      IMPORTING
        dx            TYPE f
        dy            TYPE f
      RETURNING
        VALUE(result) TYPE f.

ENDCLASS.


CLASS zabapdoc_cl_adoc_chart_pie IMPLEMENTATION.

  METHOD slices.

    DATA lv_total TYPE f.
    DATA lv_sum   TYPE f.

    DATA lv_value LIKE LINE OF values.
        DATA lv_index LIKE sy-tabix.
        DATA temp22 TYPE string.
          FIELD-SYMBOLS <temp8> LIKE LINE OF categories.
          DATA temp9 LIKE sy-tabix.
      DATA temp23 TYPE zabapdoc_cl_adoc_chart_pie=>ty_s_slice.
    LOOP AT values INTO lv_value.
      IF lv_value < 0.
        lv_index = sy-tabix.
        IF lv_index <= lines( categories ).
          temp9 = sy-tabix.
          READ TABLE categories INDEX lv_index ASSIGNING <temp8>.
          sy-tabix = temp9.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          temp22 = <temp8>.
        ELSE.
          temp22 = |row { lv_index }|.
        ENDIF.
        RAISE EXCEPTION TYPE zabapdoc_cx_adoc_chart_error
          EXPORTING
            val = |Chart: a pie cannot show the negative value { zabapdoc_cl_adoc_chart_format=>number( lv_value )
                  } of { temp22 }|.
      ENDIF.
      lv_total = lv_total + lv_value.
    ENDLOOP.
    IF lv_total <= 0.
      RETURN.
    ENDIF.

    LOOP AT values INTO lv_value.
      IF lv_value = 0.
        CONTINUE.
      ENDIF.
      CLEAR temp23.
      temp23-category = sy-tabix.
      temp23-from = lv_sum / lv_total.
      temp23-to = ( lv_sum + lv_value ) / lv_total.
      temp23-percent = lv_value / lv_total * 100.
      INSERT temp23 INTO TABLE result.
      lv_sum = lv_sum + lv_value.
    ENDLOOP.

  ENDMETHOD.

  METHOD point.

    " from the top, clockwise on the screen (y grows downwards)
    DATA lv_angle TYPE f.
    lv_angle = share * 2 * pi - pi / 2.
    x = cx + radius * cos( lv_angle ).
    y = cy + radius * sin( lv_angle ).

  ENDMETHOD.

  METHOD path.

    DATA lv_x1   TYPE f.
    DATA lv_y1   TYPE f.
    DATA lv_x2   TYPE f.
    DATA lv_y2   TYPE f.
    DATA lv_x3   TYPE f.
    DATA lv_y3   TYPE f.
    DATA lv_x4   TYPE f.
    DATA lv_y4   TYPE f.
    DATA lv_span TYPE f.
      DATA temp24 TYPE zabapdoc_if_adoc_chart_draw=>ty_t_segment.
      DATA temp25 LIKE LINE OF temp24.
        DATA temp26 TYPE zabapdoc_if_adoc_chart_draw=>ty_t_segment.
        DATA temp27 LIKE LINE OF temp26.
      DATA temp28 TYPE zabapdoc_if_adoc_chart_draw=>ty_t_segment.
      DATA temp29 LIKE LINE OF temp28.
      DATA temp1 TYPE xsdboolean.
    DATA temp30 TYPE zabapdoc_if_adoc_chart_draw=>ty_t_segment.
    DATA temp31 LIKE LINE OF temp30.
    DATA temp2 TYPE xsdboolean.
    DATA temp3 TYPE xsdboolean.

    " a whole circle: two halves, no line to the centre
    lv_span = to - from.
    IF lv_span >= 1.
      CLEAR temp24.
      CLEAR temp25.
      temp25-command = zabapdoc_if_adoc_chart_draw=>command-move.
      temp25-x = cx.
      temp25-y = cy - radius.
      INSERT temp25 INTO TABLE temp24.
      CLEAR temp25.
      temp25-command = zabapdoc_if_adoc_chart_draw=>command-arc.
      temp25-x = cx.
      temp25-y = cy + radius.
      temp25-radius = radius.
      temp25-sweep = abap_true.
      INSERT temp25 INTO TABLE temp24.
      CLEAR temp25.
      temp25-command = zabapdoc_if_adoc_chart_draw=>command-arc.
      temp25-x = cx.
      temp25-y = cy - radius.
      temp25-radius = radius.
      temp25-sweep = abap_true.
      INSERT temp25 INTO TABLE temp24.
      CLEAR temp25.
      temp25-command = zabapdoc_if_adoc_chart_draw=>command-close.
      INSERT temp25 INTO TABLE temp24.
      result = temp24.
      IF inner > 0.
        CLEAR temp26.
        CLEAR temp27.
        temp27-command = zabapdoc_if_adoc_chart_draw=>command-move.
        temp27-x = cx.
        temp27-y = cy - inner.
        INSERT temp27 INTO TABLE temp26.
        CLEAR temp27.
        temp27-command = zabapdoc_if_adoc_chart_draw=>command-arc.
        temp27-x = cx.
        temp27-y = cy + inner.
        temp27-radius = inner.
        INSERT temp27 INTO TABLE temp26.
        CLEAR temp27.
        temp27-command = zabapdoc_if_adoc_chart_draw=>command-arc.
        temp27-x = cx.
        temp27-y = cy - inner.
        temp27-radius = inner.
        INSERT temp27 INTO TABLE temp26.
        CLEAR temp27.
        temp27-command = zabapdoc_if_adoc_chart_draw=>command-close.
        INSERT temp27 INTO TABLE temp26.
        INSERT LINES OF temp26 INTO TABLE result.
      ENDIF.
      RETURN.
    ENDIF.

    point( EXPORTING cx     = cx
                     cy     = cy
                     radius = radius
                     share  = from
           IMPORTING x      = lv_x1
                     y      = lv_y1 ).
    point( EXPORTING cx     = cx
                     cy     = cy
                     radius = radius
                     share  = to
           IMPORTING x      = lv_x2
                     y      = lv_y2 ).
    IF inner <= 0.
      CLEAR temp28.
      CLEAR temp29.
      temp29-command = zabapdoc_if_adoc_chart_draw=>command-move.
      temp29-x = cx.
      temp29-y = cy.
      INSERT temp29 INTO TABLE temp28.
      CLEAR temp29.
      temp29-command = zabapdoc_if_adoc_chart_draw=>command-line.
      temp29-x = lv_x1.
      temp29-y = lv_y1.
      INSERT temp29 INTO TABLE temp28.
      CLEAR temp29.
      temp29-command = zabapdoc_if_adoc_chart_draw=>command-arc.
      temp29-x = lv_x2.
      temp29-y = lv_y2.
      temp29-radius = radius.
      temp1 = boolc( lv_span > half ).
      temp29-large = temp1.
      temp29-sweep = abap_true.
      INSERT temp29 INTO TABLE temp28.
      CLEAR temp29.
      temp29-command = zabapdoc_if_adoc_chart_draw=>command-close.
      INSERT temp29 INTO TABLE temp28.
      result = temp28.
      IF lv_span >= nearly_whole.
        halve_arc( EXPORTING index    = 3
                             cx       = cx
                             cy       = cy
                             share    = from + lv_span / 2
                   CHANGING  segments = result ).
      ENDIF.
      RETURN.
    ENDIF.

    point( EXPORTING cx     = cx
                     cy     = cy
                     radius = inner
                     share  = to
           IMPORTING x      = lv_x3
                     y      = lv_y3 ).
    point( EXPORTING cx     = cx
                     cy     = cy
                     radius = inner
                     share  = from
           IMPORTING x      = lv_x4
                     y      = lv_y4 ).
    CLEAR temp30.
    CLEAR temp31.
    temp31-command = zabapdoc_if_adoc_chart_draw=>command-move.
    temp31-x = lv_x1.
    temp31-y = lv_y1.
    INSERT temp31 INTO TABLE temp30.
    CLEAR temp31.
    temp31-command = zabapdoc_if_adoc_chart_draw=>command-arc.
    temp31-x = lv_x2.
    temp31-y = lv_y2.
    temp31-radius = radius.
    temp2 = boolc( lv_span > half ).
    temp31-large = temp2.
    temp31-sweep = abap_true.
    INSERT temp31 INTO TABLE temp30.
    CLEAR temp31.
    temp31-command = zabapdoc_if_adoc_chart_draw=>command-line.
    temp31-x = lv_x3.
    temp31-y = lv_y3.
    INSERT temp31 INTO TABLE temp30.
    CLEAR temp31.
    temp31-command = zabapdoc_if_adoc_chart_draw=>command-arc.
    temp31-x = lv_x4.
    temp31-y = lv_y4.
    temp31-radius = inner.
    temp3 = boolc( lv_span > half ).
    temp31-large = temp3.
    INSERT temp31 INTO TABLE temp30.
    CLEAR temp31.
    temp31-command = zabapdoc_if_adoc_chart_draw=>command-close.
    INSERT temp31 INTO TABLE temp30.
    result = temp30.
    IF lv_span >= nearly_whole.
      " the inner arc first: the outer one stands before it
      halve_arc( EXPORTING index    = 4
                           cx       = cx
                           cy       = cy
                           share    = from + lv_span / 2
                 CHANGING  segments = result ).
      halve_arc( EXPORTING index    = 2
                           cx       = cx
                           cy       = cy
                           share    = from + lv_span / 2
                 CHANGING  segments = result ).
    ENDIF.

  ENDMETHOD.

  METHOD halve_arc.

    DATA ls_arc LIKE LINE OF segments.
    FIELD-SYMBOLS <temp10> LIKE LINE OF segments.
    DATA temp11 LIKE sy-tabix.
    temp11 = sy-tabix.
    READ TABLE segments INDEX index ASSIGNING <temp10>.
    sy-tabix = temp11.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_arc = <temp10>.
    ls_arc-large = abap_false.
    DELETE segments INDEX index.
    " the second half ends where the arc did, the first one stands before it
    INSERT ls_arc INTO segments INDEX index.
    point( EXPORTING cx     = cx
                     cy     = cy
                     radius = ls_arc-radius
                     share  = share
           IMPORTING x      = ls_arc-x
                     y      = ls_arc-y ).
    INSERT ls_arc INTO segments INDEX index.

  ENDMETHOD.

  METHOD percent.
    DATA temp32 TYPE zabapdoc_cl_adoc_chart=>ty_s_format.

    IF val > 0 AND val < half.
      result = `<1 %`.
      RETURN.
    ENDIF.
    IF val < 100 AND val >= 100 - half.
      result = `>99 %`.
      RETURN.
    ENDIF.
    CLEAR temp32.
    temp32-decimal = format-decimal.
    temp32-suffix = ` %`.
    result = zabapdoc_cl_adoc_chart_format=>number( val      = val
                                                    format   = temp32
                                                    decimals = 0 ).

  ENDMETHOD.

  METHOD share_of.

    DATA lv_angle TYPE f.

    " the angle of the point, from the right, clockwise on the screen
    IF dx > 0.
      lv_angle = atan( dy / dx ).
    ELSEIF dx < 0.
      lv_angle = atan( dy / dx ) + pi.
    ELSEIF dy >= 0.
      lv_angle = pi / 2.
    ELSE.
      lv_angle = 0 - pi / 2.
    ENDIF.
    " from the top
    result = ( lv_angle + pi / 2 ) / ( 2 * pi ).
    WHILE result < 0.
      result = result + 1.
    ENDWHILE.
    WHILE result >= 1.
      result = result - 1.
    ENDWHILE.

  ENDMETHOD.

  METHOD inside.

    DATA lv_dx TYPE f.
    DATA lv_dy TYPE f.
      DATA temp33 TYPE f.
      DATA temp34 TYPE f.
      DATA lv_distance TYPE f.
        DATA lv_share TYPE f.

    result = abap_true.
    DO 4 TIMES.
      IF sy-index = 1 OR sy-index = 4.
        temp33 = 0 - width / 2.
      ELSE.
        temp33 = width / 2.
      ENDIF.
      lv_dx = x - cx + temp33.
      IF sy-index <= 2.
        temp34 = 0 - height / 2.
      ELSE.
        temp34 = height / 2.
      ENDIF.
      lv_dy = y - cy + temp34.
      " within the circle and out of the hole, a little away from the edges
      lv_distance = sqrt( lv_dx * lv_dx + lv_dy * lv_dy ).
      IF lv_distance > radius - 2 OR ( inner > 0 AND lv_distance < inner + 2 ).
        result = abap_false.
        RETURN.
      ENDIF.
      " within the angles of the slice
      IF slice-to - slice-from < 1.
        lv_share = share_of( dx = lv_dx
                                   dy = lv_dy ).
        IF lv_share < slice-from.
          lv_share = lv_share + 1.
        ENDIF.
        IF lv_share > slice-to.
          result = abap_false.
          RETURN.
        ENDIF.
      ENDIF.
    ENDDO.

  ENDMETHOD.

  METHOD draw.

    DATA lv_x     TYPE f.
    DATA lv_y     TYPE f.
    DATA lv_inner TYPE f.
    DATA lv_total TYPE f.

    DATA lt_value TYPE zabapdoc_cl_adoc_chart=>ty_t_value.
    FIELD-SYMBOLS <temp12> LIKE LINE OF data-t_series.
    DATA temp13 LIKE sy-tabix.
    DATA lt_slice TYPE zabapdoc_cl_adoc_chart_pie=>ty_t_slice.
    DATA temp35 TYPE f.
    DATA temp14 TYPE f.
    DATA lo_layout TYPE REF TO zabapdoc_cl_adoc_chart_layout.
      DATA temp36 TYPE zabapdoc_cl_adoc_chart_legend=>ty_t_entry.
      DATA ls_entry LIKE LINE OF lt_slice.
        DATA temp37 LIKE LINE OF temp36.
        FIELD-SYMBOLS <temp15> LIKE LINE OF data-t_category.
        DATA temp16 LIKE sy-tabix.
    DATA ls_area TYPE zabapdoc_if_adoc_chart_draw=>ty_s_box.
    DATA lv_cx TYPE zabapdoc_if_adoc_chart_draw=>ty_s_box-x.
    DATA lv_cy TYPE zabapdoc_if_adoc_chart_draw=>ty_s_box-y.
    DATA lv_radius TYPE zabapdoc_if_adoc_chart_draw=>ty_s_box-width.
      DATA temp38 TYPE i.
      DATA temp39 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
    DATA ls_slice LIKE LINE OF lt_slice.
      DATA temp40 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
      DATA lv_text TYPE string.
      DATA lv_width TYPE f.
      DATA lv_cap TYPE f.
        DATA temp41 TYPE f.
      DATA temp42 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
    DATA lv_value LIKE LINE OF lt_value.
    DATA lv_room TYPE f.
    DATA lv_sum TYPE string.
    DATA lv_name TYPE string.
    FIELD-SYMBOLS <temp17> LIKE LINE OF data-t_series.
    DATA temp18 LIKE sy-tabix.
    DATA lv_top TYPE zabapdoc_if_adoc_chart_draw=>ty_s_box-y.
      DATA temp43 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
    DATA temp44 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
    temp13 = sy-tabix.
    READ TABLE data-t_series INDEX 1 ASSIGNING <temp12>.
    sy-tabix = temp13.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    lt_value = <temp12>-t_value.
    lt_slice = slices( values     = lt_value
                             categories = data-t_category ).

    temp35 = config-width.
    temp14 = config-height.
    lo_layout = zabapdoc_cl_adoc_chart_layout=>create( width  = temp35
                                                             height = temp14
                                                             font   = font
                                                             title  = config-title ).
    IF config-no_legend = abap_false AND lt_slice IS NOT INITIAL.
      CLEAR temp36.
      LOOP AT lt_slice INTO ls_entry.
        temp16 = sy-tabix.
        READ TABLE data-t_category INDEX ls_entry-category ASSIGNING <temp15>.
        sy-tabix = temp16.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        temp37-label = |{ <temp15> } ({
percent( val = ls_entry-percent
format = config-format ) })|.
        temp37-color = zabapdoc_cl_adoc_chart_color=>series(
index = ls_entry-category
palette = config-t_color ).
        INSERT temp37 INTO TABLE temp36.
      ENDLOOP.
      lo_layout->set_legend( zabapdoc_cl_adoc_chart_legend=>create(
                                 entries = temp36
                                 font    = font ) ).
    ENDIF.
    lo_layout->draw( canvas ).

    ls_area = lo_layout->area( ).
    lv_cx = ls_area-x + ls_area-width / 2.
    lv_cy = ls_area-y + ls_area-height / 2.
    lv_radius = nmax( val1 = 1
                            val2 = nmin( val1 = ls_area-width
                                         val2 = ls_area-height ) / 2 - 4 ).
    IF to_upper( config-type ) = zabapdoc_cl_adoc_chart=>type-donut.
      IF config-hole > 0.
        temp38 = config-hole.
      ELSE.
        temp38 = default_hole.
      ENDIF.
      lv_inner = lv_radius * nmax( val1 = 0
                                   val2 = nmin( val1 = 95
                                                val2 = temp38 ) ) / 100.
    ENDIF.

    IF lt_slice IS INITIAL.
      CLEAR temp39.
      temp39-fill = zabapdoc_cl_adoc_chart_color=>ink-text.
      temp39-font_size = label_size.
      temp39-anchor = zabapdoc_if_adoc_chart_draw=>anchor-middle.
      canvas->text( x     = lv_cx
                    y     = lv_cy
                    val   = `No data`
                    style = temp39 ).
      RETURN.
    ENDIF.

    LOOP AT lt_slice INTO ls_slice.
      CLEAR temp40.
      temp40-fill = zabapdoc_cl_adoc_chart_color=>series( index = ls_slice-category palette = config-t_color ).
      temp40-stroke = zabapdoc_cl_adoc_chart_color=>ink-background.
      canvas->path( segments = path( cx     = lv_cx
                                     cy     = lv_cy
                                     radius = lv_radius
                                     from   = ls_slice-from
                                     to     = ls_slice-to
                                     inner  = lv_inner )
                    style    = temp40 ).
    ENDLOOP.

    " the percentages, where they fit
    LOOP AT lt_slice INTO ls_slice.
      lv_text = percent( val    = ls_slice-percent
                               format = config-format ).
      lv_width = font->width( val  = lv_text
                                    size = label_size ).
      lv_cap = label_size * zabapdoc_cl_adoc_chart_text=>cap_height.
      IF ls_slice-to - ls_slice-from >= 1 AND lv_inner <= 0.
        lv_x = lv_cx.
        lv_y = lv_cy.
      ELSE.
        " in a pie at two thirds of the radius, in a ring in its middle
        IF lv_inner > 0.
          temp41 = ( lv_radius + lv_inner ) / 2.
        ELSE.
          temp41 = lv_radius * label_radius.
        ENDIF.
        point( EXPORTING cx     = lv_cx
                         cy     = lv_cy
                         radius = temp41
                         share  = ( ls_slice-from + ls_slice-to ) / 2
               IMPORTING x      = lv_x
                         y      = lv_y ).
      ENDIF.
      IF inside( cx     = lv_cx
                 cy     = lv_cy
                 radius = lv_radius
                 inner  = lv_inner
                 slice  = ls_slice
                 x      = lv_x
                 y      = lv_y
                 width  = lv_width + 4
                 height = lv_cap + 4 ) = abap_false.
        CONTINUE.
      ENDIF.
      CLEAR temp42.
      temp42-fill = zabapdoc_cl_adoc_chart_color=>on( zabapdoc_cl_adoc_chart_color=>series( index = ls_slice-category palette = config-t_color ) ).
      temp42-font_size = label_size.
      temp42-anchor = zabapdoc_if_adoc_chart_draw=>anchor-middle.
      canvas->text( x     = lv_x
                    y     = lv_y + lv_cap / 2
                    val   = lv_text
                    style = temp42 ).
    ENDLOOP.

    " a donut: the total in the middle, the name of the series below it -
    " each only where it fits the hole
    IF lv_inner <= 0.
      RETURN.
    ENDIF.
    LOOP AT lt_value INTO lv_value.
      lv_total = lv_total + lv_value.
    ENDLOOP.
    lv_room = lv_inner * '1.6'.
    lv_sum = zabapdoc_cl_adoc_chart_format=>number( val    = lv_total
                                                          format = config-format ).
    temp18 = sy-tabix.
    READ TABLE data-t_series INDEX 1 ASSIGNING <temp17>.
    sy-tabix = temp18.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    lv_name = zabapdoc_cl_adoc_chart_text=>fit( font  = font
                                                      val   = <temp17>-label
                                                      width = lv_room
                                                      size  = label_size ).
    IF font->width( val  = lv_sum
                    size = total_size
                    bold = abap_true ) > lv_room
        OR lv_inner < total_size + label_size.
      RETURN.
    ENDIF.
    lv_top = lv_cy + total_size * zabapdoc_cl_adoc_chart_text=>cap_height / 2.
    IF lv_name IS NOT INITIAL.
      lv_top = lv_cy - 3.
      CLEAR temp43.
      temp43-fill = zabapdoc_cl_adoc_chart_color=>ink-text.
      temp43-font_size = label_size.
      temp43-anchor = zabapdoc_if_adoc_chart_draw=>anchor-middle.
      canvas->text( x     = lv_cx
                    y     = lv_cy + 5 + label_size * zabapdoc_cl_adoc_chart_text=>cap_height
                    val   = lv_name
                    style = temp43 ).
    ENDIF.
    CLEAR temp44.
    temp44-fill = zabapdoc_cl_adoc_chart_color=>ink-title.
    temp44-font_size = total_size.
    temp44-bold = abap_true.
    temp44-anchor = zabapdoc_if_adoc_chart_draw=>anchor-middle.
    canvas->text( x     = lv_cx
                  y     = lv_top
                  val   = lv_sum
                  style = temp44 ).

  ENDMETHOD.

ENDCLASS.
