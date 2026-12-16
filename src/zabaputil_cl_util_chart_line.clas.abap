"! <p class="shorttext synchronized">chart - line chart</p>
"! Lines: a line per series through the centre of the band of each
"! category, a marker on every point. The markers differ by series -
"! circle, square, triangle, diamond - so that the series stay apart in
"! greyscale print, where their colours may not. An area chart fills the
"! room between each line and zero in a lighter tint of its colour - no
"! transparency, which abap-pdf and print lose - and with stacked set the
"! series are stacked as stacked bars are: positive values up from zero,
"! negative ones down. Called by zabaputil_cl_util_chart=>draw( ) for the
"! types line and area.
CLASS zabaputil_cl_util_chart_line DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    "! The width of a line
    CONSTANTS line_width TYPE f VALUE 2.

    "! Half the size of a marker
    CONSTANTS marker_size TYPE f VALUE 4.

    CONSTANTS:
      "! The shapes of the markers, in the order of the series
      BEGIN OF shape,
        circle   TYPE i VALUE 1,
        square   TYPE i VALUE 2,
        triangle TYPE i VALUE 3,
        diamond  TYPE i VALUE 4,
      END OF shape.

    "! Draws the line chart of the data
    "! @parameter data   | the data, read
    "! @parameter config | the configuration, with its defaults
    "! @parameter canvas | where it is drawn, begun
    "! @parameter font   | the text metrics
    CLASS-METHODS draw
      IMPORTING
        data   TYPE zabaputil_cl_util_chart=>ty_s_data
        config TYPE zabaputil_cl_util_chart=>ty_s_config
        canvas TYPE REF TO zabaputil_if_util_chart_draw
        font   TYPE REF TO zabaputil_if_util_chart_font.

    "! The marker of a series as a path: its shape by the series, the
    "! shapes repeated after the fourth
    "! @parameter x      | the centre
    "! @parameter y      | the centre
    "! @parameter series | the series, from 1
    "! @parameter size   | half its size
    CLASS-METHODS marker
      IMPORTING
        x             TYPE f
        y             TYPE f
        series        TYPE i
        !size         TYPE f DEFAULT marker_size
      RETURNING
        VALUE(result) TYPE zabaputil_if_util_chart_draw=>ty_t_segment.

  PROTECTED SECTION.

  PRIVATE SECTION.

ENDCLASS.


CLASS zabaputil_cl_util_chart_line IMPLEMENTATION.

  METHOD marker.

    DATA(lv_shape) = ( nmax( val1 = 1
                             val2 = series ) - 1 ) MOD 4 + 1.
    CASE lv_shape.
      WHEN shape-circle.
        " two half circles
        result = VALUE #( ( command = zabaputil_if_util_chart_draw=>command-move x = x - size y = y )
                          ( command = zabaputil_if_util_chart_draw=>command-arc  x = x + size y = y
                            radius  = size sweep = abap_true )
                          ( command = zabaputil_if_util_chart_draw=>command-arc  x = x - size y = y
                            radius  = size sweep = abap_true )
                          ( command = zabaputil_if_util_chart_draw=>command-close ) ).
      WHEN shape-square.
        " a little smaller: a square of the same size looks larger
        DATA(lv_half) = size * '0.85'.
        result = VALUE #( ( command = zabaputil_if_util_chart_draw=>command-move x = x - lv_half y = y - lv_half )
                          ( command = zabaputil_if_util_chart_draw=>command-line x = x + lv_half y = y - lv_half )
                          ( command = zabaputil_if_util_chart_draw=>command-line x = x + lv_half y = y + lv_half )
                          ( command = zabaputil_if_util_chart_draw=>command-line x = x - lv_half y = y + lv_half )
                          ( command = zabaputil_if_util_chart_draw=>command-close ) ).
      WHEN shape-triangle.
        result = VALUE #( ( command = zabaputil_if_util_chart_draw=>command-move x = x y = y - size * '1.15' )
                          ( command = zabaputil_if_util_chart_draw=>command-line x = x + size y = y + size * '0.85' )
                          ( command = zabaputil_if_util_chart_draw=>command-line x = x - size y = y + size * '0.85' )
                          ( command = zabaputil_if_util_chart_draw=>command-close ) ).
      WHEN OTHERS.
        DATA(lv_tip) = size * '1.2'.
        result = VALUE #( ( command = zabaputil_if_util_chart_draw=>command-move x = x y = y - lv_tip )
                          ( command = zabaputil_if_util_chart_draw=>command-line x = x + lv_tip y = y )
                          ( command = zabaputil_if_util_chart_draw=>command-line x = x y = y + lv_tip )
                          ( command = zabaputil_if_util_chart_draw=>command-line x = x - lv_tip y = y )
                          ( command = zabaputil_if_util_chart_draw=>command-close ) ).
    ENDCASE.

  ENDMETHOD.

  METHOD draw.

    DATA lv_min  TYPE f.
    DATA lv_max  TYPE f.
    DATA lt_path TYPE zabaputil_if_util_chart_draw=>ty_t_segment.

    " the values each point stands at: as they are, or stacked
    DATA(lv_area) = xsdbool( to_upper( config-type ) = zabaputil_cl_util_chart=>type-area ).
    DATA(lt_segment) = zabaputil_cl_util_chart_bar=>segments( data    = data
                                                              stacked = xsdbool( lv_area = abap_true
                                                                                 AND config-stacked = abap_true ) ).
    LOOP AT lt_segment INTO DATA(ls_segment).
      lv_min = nmin( val1 = lv_min
                     val2 = nmin( val1 = ls_segment-from
                                  val2 = ls_segment-to ) ).
      lv_max = nmax( val1 = lv_max
                     val2 = nmax( val1 = ls_segment-from
                                  val2 = ls_segment-to ) ).
    ENDLOOP.

    DATA(lo_value) = zabaputil_cl_util_chart_axis=>value( min    = lv_min
                                                          max    = lv_max
                                                          side   = zabaputil_cl_util_chart_axis=>side-left
                                                          font   = font
                                                          format = config-format ).
    DATA(lo_category) = zabaputil_cl_util_chart_axis=>category( labels = data-t_category
                                                                side   = zabaputil_cl_util_chart_axis=>side-bottom
                                                                font   = font ).

    DATA(lo_layout) = zabaputil_cl_util_chart_layout=>create( width  = CONV f( config-width )
                                                              height = CONV f( config-height )
                                                              font   = font
                                                              title  = config-title ).
    IF config-no_legend = abap_false AND lines( data-t_series ) > 1.
      lo_layout->set_legend( zabaputil_cl_util_chart_legend=>create(
                                 entries = VALUE #( FOR ls_entry IN data-t_series INDEX INTO lv_index
                                                    ( label  = ls_entry-label
                                                      color  = ls_entry-color
                                                      marker = lv_index ) )
                                 font    = font ) ).
    ENDIF.
    lo_layout->set_axes( left         = lo_value
                         bottom       = lo_category
                         left_title   = config-y_title
                         bottom_title = config-x_title ).
    lo_layout->plot( ).
    lo_layout->draw( canvas ).

    DATA(lt_band) = lo_category->bands( ).

    " the areas: the line of each series and back along where it starts
    IF lv_area = abap_true AND lines( lt_band ) > 1.
      LOOP AT data-t_series INTO DATA(ls_series).
        DATA(lv_series) = sy-tabix.
        CLEAR lt_path.
        LOOP AT lt_segment INTO ls_segment WHERE series = lv_series.
          INSERT VALUE #( command = COND #( WHEN lt_path IS INITIAL
                                            THEN zabaputil_if_util_chart_draw=>command-move
                                            ELSE zabaputil_if_util_chart_draw=>command-line )
                          x       = lt_band[ ls_segment-category ]-center
                          y       = lo_value->position( ls_segment-to ) ) INTO TABLE lt_path.
        ENDLOOP.
        DATA(lv_back) = lines( lt_segment ).
        WHILE lv_back > 0.
          ls_segment = lt_segment[ lv_back ].
          IF ls_segment-series = lv_series.
            INSERT VALUE #( command = zabaputil_if_util_chart_draw=>command-line
                            x       = lt_band[ ls_segment-category ]-center
                            y       = lo_value->position( ls_segment-from ) ) INTO TABLE lt_path.
          ENDIF.
          lv_back = lv_back - 1.
        ENDWHILE.
        INSERT VALUE #( command = zabaputil_if_util_chart_draw=>command-close ) INTO TABLE lt_path.
        canvas->path( segments = lt_path
                      style    = VALUE #( fill = zabaputil_cl_util_chart_color=>tint( ls_series-color ) ) ).
      ENDLOOP.
    ENDIF.
    lo_layout->draw_base( canvas ).

    " the lines first, then the markers on top of all of them
    LOOP AT data-t_series INTO ls_series.
      lv_series = sy-tabix.
      CLEAR lt_path.
      LOOP AT lt_segment INTO ls_segment WHERE series = lv_series.
        INSERT VALUE #( command = COND #( WHEN lt_path IS INITIAL
                                          THEN zabaputil_if_util_chart_draw=>command-move
                                          ELSE zabaputil_if_util_chart_draw=>command-line )
                        x       = lt_band[ ls_segment-category ]-center
                        y       = lo_value->position( ls_segment-to ) ) INTO TABLE lt_path.
      ENDLOOP.
      IF lines( lt_path ) > 1.
        canvas->path( segments = lt_path
                      style    = VALUE #( stroke       = ls_series-color
                                          stroke_width = line_width ) ).
      ENDIF.
    ENDLOOP.
    LOOP AT data-t_series INTO ls_series.
      lv_series = sy-tabix.
      LOOP AT lt_segment INTO ls_segment WHERE series = lv_series.
        canvas->path( segments = marker( x      = lt_band[ ls_segment-category ]-center
                                         y      = lo_value->position( ls_segment-to )
                                         series = lv_series )
                      style    = VALUE #( fill   = ls_series-color
                                          stroke = zabaputil_cl_util_chart_color=>ink-background ) ).
      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
