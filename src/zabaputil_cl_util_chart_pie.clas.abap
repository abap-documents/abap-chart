"! <p class="shorttext synchronized">chart - pie chart</p>
"! A pie: the first series, a slice per category, clockwise from the top,
"! each in the colour of its category's place in the palette and parted
"! from the next by a white line. The percentage stands in a slice where
"! it fits; the legend names every category with its percentage, so that
"! no share is lost when a slice is too narrow for its text. Zero values
"! are left out, negative values raise - a pie cannot show them. Called by
"! zabaputil_cl_util_chart=>draw( ) for the type pie.
CLASS zabaputil_cl_util_chart_pie DEFINITION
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
    TYPES ty_t_slice TYPE STANDARD TABLE OF ty_s_slice WITH EMPTY KEY.

    "! Draws the pie chart of the data
    "! @parameter data   | the data, read
    "! @parameter config | the configuration, with its defaults
    "! @parameter canvas | where it is drawn, begun
    "! @parameter font   | the text metrics
    "! @raising zabaputil_cx_util_chart_error | a negative value
    CLASS-METHODS draw
      IMPORTING
        data   TYPE zabaputil_cl_util_chart=>ty_s_data
        config TYPE zabaputil_cl_util_chart=>ty_s_config
        canvas TYPE REF TO zabaputil_if_util_chart_draw
        font   TYPE REF TO zabaputil_if_util_chart_font.

    "! The slices of the values: a slice per value above zero
    "! @parameter values     | the values, one per category
    "! @parameter categories | the categories, for the message of a
    "!                         negative value
    "! @raising zabaputil_cx_util_chart_error | a negative value
    CLASS-METHODS slices
      IMPORTING
        !values       TYPE zabaputil_cl_util_chart=>ty_t_value
        categories    TYPE string_table OPTIONAL
      RETURNING
        VALUE(result) TYPE ty_t_slice.

    "! The path of a slice: from the centre to the circle, along it
    "! clockwise, back to the centre; a whole circle without the lines
    "! @parameter cx     | the centre
    "! @parameter cy     | the centre
    "! @parameter radius | the radius
    "! @parameter from   | where it starts, a share of the circle from the top
    "! @parameter to     | where it ends
    CLASS-METHODS path
      IMPORTING
        cx            TYPE f
        cy            TYPE f
        radius        TYPE f
        from          TYPE f
        !to           TYPE f
      RETURNING
        VALUE(result) TYPE zabaputil_if_util_chart_draw=>ty_t_segment.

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

    "! A percentage as text: 42 %, below one <1 %
    CLASS-METHODS percent
      IMPORTING
        val           TYPE f
        format        TYPE zabaputil_cl_util_chart=>ty_s_format OPTIONAL
      RETURNING
        VALUE(result) TYPE string.

  PROTECTED SECTION.

  PRIVATE SECTION.

    "! A text box lies inside a slice: its corners within the circle and
    "! within the angles of the slice
    CLASS-METHODS inside
      IMPORTING
        cx            TYPE f
        cy            TYPE f
        radius        TYPE f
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


CLASS zabaputil_cl_util_chart_pie IMPLEMENTATION.

  METHOD slices.

    DATA lv_total TYPE f.
    DATA lv_sum   TYPE f.

    LOOP AT values INTO DATA(lv_value).
      IF lv_value < 0.
        DATA(lv_index) = sy-tabix.
        RAISE EXCEPTION TYPE zabaputil_cx_util_chart_error
          EXPORTING
            val = |Chart: a pie cannot show the negative value { zabaputil_cl_util_chart_format=>number( lv_value )
                  } of { COND #( WHEN lv_index <= lines( categories ) THEN categories[ lv_index ]
                                 ELSE |row { lv_index }| ) }|.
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
      INSERT VALUE #( category = sy-tabix
                      from     = lv_sum / lv_total
                      to       = ( lv_sum + lv_value ) / lv_total
                      percent  = lv_value / lv_total * 100 ) INTO TABLE result.
      lv_sum = lv_sum + lv_value.
    ENDLOOP.

  ENDMETHOD.

  METHOD point.

    " from the top, clockwise on the screen (y grows downwards)
    DATA(lv_angle) = share * 2 * pi - pi / 2.
    x = cx + radius * cos( lv_angle ).
    y = cy + radius * sin( lv_angle ).

  ENDMETHOD.

  METHOD path.

    DATA lv_x1   TYPE f.
    DATA lv_y1   TYPE f.
    DATA lv_span TYPE f.
    DATA lv_x2 TYPE f.
    DATA lv_y2 TYPE f.

    " a whole circle: two halves, no line to the centre
    lv_span = to - from.
    IF lv_span >= 1.
      result = VALUE #( ( command = zabaputil_if_util_chart_draw=>command-move x = cx y = cy - radius )
                        ( command = zabaputil_if_util_chart_draw=>command-arc  x = cx y = cy + radius
                          radius  = radius sweep = abap_true )
                        ( command = zabaputil_if_util_chart_draw=>command-arc  x = cx y = cy - radius
                          radius  = radius sweep = abap_true )
                        ( command = zabaputil_if_util_chart_draw=>command-close ) ).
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
    result = VALUE #( ( command = zabaputil_if_util_chart_draw=>command-move x = cx y = cy )
                      ( command = zabaputil_if_util_chart_draw=>command-line x = lv_x1 y = lv_y1 )
                      ( command = zabaputil_if_util_chart_draw=>command-arc  x = lv_x2 y = lv_y2
                        radius  = radius
                        large   = xsdbool( lv_span > half )
                        sweep   = abap_true )
                      ( command = zabaputil_if_util_chart_draw=>command-close ) ).

  ENDMETHOD.

  METHOD percent.

    IF val > 0 AND val < half.
      result = `<1 %`.
      RETURN.
    ENDIF.
    result = zabaputil_cl_util_chart_format=>number( val      = val
                                                     format   = VALUE #( decimal = format-decimal )
                                                     decimals = 0 ) && ` %`.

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

    result = abap_true.
    DO 4 TIMES.
      lv_dx = x - cx + COND f( WHEN sy-index = 1 OR sy-index = 4 THEN 0 - width / 2 ELSE width / 2 ).
      lv_dy = y - cy + COND f( WHEN sy-index <= 2 THEN 0 - height / 2 ELSE height / 2 ).
      " within the circle, a little away from its edge
      IF sqrt( lv_dx * lv_dx + lv_dy * lv_dy ) > radius - 2.
        result = abap_false.
        RETURN.
      ENDIF.
      " within the angles of the slice
      IF slice-to - slice-from < 1.
        DATA(lv_share) = share_of( dx = lv_dx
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

    DATA lv_x TYPE f.
    DATA lv_y TYPE f.

    DATA(lt_value) = data-t_series[ 1 ]-t_value.
    DATA(lt_slice) = slices( values     = lt_value
                             categories = data-t_category ).

    DATA(lo_layout) = zabaputil_cl_util_chart_layout=>create( width  = CONV f( config-width )
                                                              height = CONV f( config-height )
                                                              font   = font
                                                              title  = config-title ).
    IF config-no_legend = abap_false AND lt_slice IS NOT INITIAL.
      lo_layout->set_legend( zabaputil_cl_util_chart_legend=>create(
                                 entries = VALUE #( FOR ls_entry IN lt_slice
                                                    ( label = |{ data-t_category[ ls_entry-category ] } ({
                                                                 percent( val    = ls_entry-percent
                                                                          format = config-format ) })|
                                                      color = zabaputil_cl_util_chart_color=>series(
                                                                  index   = ls_entry-category
                                                                  palette = config-t_color ) ) )
                                 font    = font ) ).
    ENDIF.
    lo_layout->draw( canvas ).

    DATA(ls_area) = lo_layout->area( ).
    DATA(lv_cx) = ls_area-x + ls_area-width / 2.
    DATA(lv_cy) = ls_area-y + ls_area-height / 2.
    DATA(lv_radius) = nmax( val1 = 1
                            val2 = nmin( val1 = ls_area-width
                                         val2 = ls_area-height ) / 2 - 4 ).

    IF lt_slice IS INITIAL.
      canvas->text( x     = lv_cx
                    y     = lv_cy
                    val   = `No data`
                    style = VALUE #( fill      = zabaputil_cl_util_chart_color=>ink-text
                                     font_size = label_size
                                     anchor    = zabaputil_if_util_chart_draw=>anchor-middle ) ).
      RETURN.
    ENDIF.

    LOOP AT lt_slice INTO DATA(ls_slice).
      canvas->path( segments = path( cx     = lv_cx
                                     cy     = lv_cy
                                     radius = lv_radius
                                     from   = ls_slice-from
                                     to     = ls_slice-to )
                    style    = VALUE #( fill   = zabaputil_cl_util_chart_color=>series( index   = ls_slice-category
                                                                                        palette = config-t_color )
                                        stroke = zabaputil_cl_util_chart_color=>ink-background ) ).
    ENDLOOP.

    " the percentages, where they fit
    LOOP AT lt_slice INTO ls_slice.
      DATA(lv_text) = percent( val    = ls_slice-percent
                               format = config-format ).
      DATA(lv_width) = font->width( val  = lv_text
                                    size = label_size ).
      DATA(lv_cap) = label_size * zabaputil_cl_util_chart_text=>cap_height.
      IF ls_slice-to - ls_slice-from >= 1.
        lv_x = lv_cx.
        lv_y = lv_cy.
      ELSE.
        point( EXPORTING cx     = lv_cx
                         cy     = lv_cy
                         radius = lv_radius * label_radius
                         share  = ( ls_slice-from + ls_slice-to ) / 2
               IMPORTING x      = lv_x
                         y      = lv_y ).
      ENDIF.
      IF inside( cx     = lv_cx
                 cy     = lv_cy
                 radius = lv_radius
                 slice  = ls_slice
                 x      = lv_x
                 y      = lv_y
                 width  = lv_width + 4
                 height = lv_cap + 4 ) = abap_false.
        CONTINUE.
      ENDIF.
      canvas->text( x     = lv_x
                    y     = lv_y + lv_cap / 2
                    val   = lv_text
                    style = VALUE #( fill      = zabaputil_cl_util_chart_color=>on(
                                                     zabaputil_cl_util_chart_color=>series( index   = ls_slice-category
                                                                                            palette = config-t_color ) )
                                     font_size = label_size
                                     anchor    = zabaputil_if_util_chart_draw=>anchor-middle ) ).
    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
