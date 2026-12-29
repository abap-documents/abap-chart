"! A date series with independently scaled columns and line.
CLASS zabapdoc_cl_adoc_chart_trend DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    TYPES:
      BEGIN OF ty_s_point,
        day        TYPE d,
        volume     TYPE f,
        rate       TYPE f,
        volume_gap TYPE abap_bool,
        rate_gap   TYPE abap_bool,
      END OF ty_s_point.
    TYPES ty_t_points TYPE STANDARD TABLE OF ty_s_point WITH EMPTY KEY.

    "! Two or more dates in increasing order. The left axis measures volume.
    "! @parameter points      | a row per date; volume_gap and rate_gap mark a
    "!                          value that is missing
    "! @parameter title       | the title above the chart
    "! @parameter left_title  | the title of the scale of the volume
    "! @parameter right_title | the title of the scale of the rate
    "! @raising zabapdoc_cx_adoc_chart_error | fewer than two dates, a date
    "!                                          that is none or not after the
    "!                                          one before it, a value of
    "!                                          10^21 or more in size
    CLASS-METHODS svg
      IMPORTING
        points        TYPE ty_t_points
        title         TYPE string DEFAULT `Daily performance`
        left_title    TYPE string DEFAULT `Volume`
        right_title   TYPE string DEFAULT `Rate (%)`
      RETURNING
        VALUE(result) TYPE string.

  PRIVATE SECTION.
    CONSTANTS blue TYPE string VALUE `#236490`.
    CONSTANTS red TYPE string VALUE `#A53445`.
    "! The room of the numbers of a scale: from the plot to the edge of the
    "! picture, a little less
    CONSTANTS label_room TYPE f VALUE 72.
    CLASS-METHODS axis
      IMPORTING
        canvas TYPE REF TO zabapdoc_if_adoc_chart_draw
        font   TYPE REF TO zabapdoc_if_adoc_chart_font
        scale  TYPE REF TO zabapdoc_cl_adoc_chart_scale
        x      TYPE f
        color  TYPE string
        anchor TYPE string.
ENDCLASS.

CLASS zabapdoc_cl_adoc_chart_trend IMPLEMENTATION.
  METHOD axis.
    DATA lv_widest TYPE f.
    scale->set_range( from = 326
                      to   = 82 ).
    DATA(lv_decimals) = zabapdoc_cl_adoc_chart_format=>tick_decimals( scale->step( ) ).
    " numbers too long for the room beside the plot are written smaller
    LOOP AT scale->ticks( ) INTO DATA(lv_tick).
      lv_widest = nmax( val1 = lv_widest
                        val2 = font->width( val  = zabapdoc_cl_adoc_chart_format=>number( val = lv_tick decimals = lv_decimals )
                                            size = 12 ) ).
    ENDLOOP.
    DATA(lv_size) = CONV f( 12 ).
    IF lv_widest > label_room.
      lv_size = 12 * label_room / lv_widest.
    ENDIF.
    LOOP AT scale->ticks( ) INTO lv_tick.
      canvas->text( x     = x
                    y     = scale->position( lv_tick ) + 4
                    val   = zabapdoc_cl_adoc_chart_format=>number( val = lv_tick decimals = lv_decimals )
                    style = VALUE #( fill = color font_size = lv_size anchor = anchor ) ).
    ENDLOOP.
  ENDMETHOD.

  METHOD svg.
    DATA lv_volume_min TYPE f.
    DATA lv_volume_max TYPE f.
    DATA lv_rate_min TYPE f.
    DATA lv_rate_max TYPE f.
    DATA lv_number TYPE i.
    DATA lv_day TYPE d.
    DATA lv_previous TYPE d.
    DATA lv_previous_x TYPE f.
    DATA lv_previous_y TYPE f.
    DATA lv_connected TYPE abap_bool.
    DATA lv_last_label TYPE f VALUE -100.
    DATA lv_width TYPE f VALUE 28.
    IF lines( points ) < 2.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_chart_error EXPORTING val = `Trend needs at least two dates`.
    ENDIF.
    DATA(lv_start) = points[ 1 ]-day.
    DATA(lv_end) = points[ lines( points ) ]-day.
    DATA(lv_days) = CONV i( lv_end - lv_start ).
    LOOP AT points INTO DATA(ls_point).
      " text such as 20260230 sorts between two dates, but has no place on the axis
      lv_number = ls_point-day.
      lv_day = lv_number.
      IF lv_day <> ls_point-day.
        RAISE EXCEPTION TYPE zabapdoc_cx_adoc_chart_error EXPORTING val = |Trend: { ls_point-day } is no date|.
      ENDIF.
      IF ls_point-day <= lv_previous OR lv_days <= 0 OR ls_point-day IS INITIAL.
        RAISE EXCEPTION TYPE zabapdoc_cx_adoc_chart_error EXPORTING val = `Trend dates must increase`.
      ENDIF.
      IF lv_previous IS NOT INITIAL.
        DATA(lv_gap) = CONV i( ls_point-day - lv_previous ).
        lv_width = nmin( val1 = lv_width
                         val2 = 400 * CONV f( lv_gap ) / lv_days ).
      ENDIF.
      lv_previous = ls_point-day.
      IF ls_point-volume_gap = abap_false.
        lv_volume_min = nmin( val1 = lv_volume_min
                              val2 = ls_point-volume ).
        lv_volume_max = nmax( val1 = lv_volume_max
                              val2 = ls_point-volume ).
      ENDIF.
      IF ls_point-rate_gap = abap_false.
        lv_rate_min = nmin( val1 = lv_rate_min
                            val2 = ls_point-rate ).
        lv_rate_max = nmax( val1 = lv_rate_max
                            val2 = ls_point-rate ).
      ENDIF.
    ENDLOOP.
    DATA(lo_left) = zabapdoc_cl_adoc_chart_scale=>linear( min  = lv_volume_min
                                                          max  = lv_volume_max
                                                          zero = abap_true ).
    DATA(lo_right) = zabapdoc_cl_adoc_chart_scale=>linear( min  = lv_rate_min
                                                           max  = lv_rate_max
                                                           zero = abap_true ).
    DATA(lo_svg) = NEW zabapdoc_cl_adoc_chart_svg( ).
    DATA lo_canvas TYPE REF TO zabapdoc_if_adoc_chart_draw.
    lo_canvas = lo_svg.
    lo_canvas->begin( width       = 800
                      height      = 380
                      title       = title
                      description = |{ left_title } in columns, { right_title } as a line by date| ).
    lo_canvas->rect( x      = 0
                     y      = 0
                     width  = 800
                     height = 380
                     style  = VALUE #( fill = zabapdoc_cl_adoc_chart_color=>ink-background ) ).
    " the titles shortened to their room: the title to the width of the picture, the titles of the
    " scales to half of it each, with a gap between them
    DATA lo_font TYPE REF TO zabapdoc_if_adoc_chart_font.
    lo_font = NEW zabapdoc_cl_adoc_chart_text( ).
    lo_canvas->text( x     = 20
                     y     = 28
                     val   = zabapdoc_cl_adoc_chart_text=>fit( font = lo_font val = title width = 760 size = 18
                                                             bold = abap_true )
                     style = VALUE #( fill = `#202936` font_size = 18 bold = abap_true ) ).
    lo_canvas->text( x     = 20
                     y     = 56
                     val   = zabapdoc_cl_adoc_chart_text=>fit( font = lo_font val = left_title width = 370 size = 14 )
                     style = VALUE #( fill = blue font_size = 14 ) ).
    lo_canvas->text( x     = 780
                     y     = 56
                     val   = zabapdoc_cl_adoc_chart_text=>fit( font = lo_font val = right_title width = 370 size = 14 )
                     style = VALUE #( fill = red font_size = 14 anchor = `end` ) ).
    axis( canvas = lo_canvas
          font   = lo_font
          scale  = lo_left
          x      = 76
          color  = blue
          anchor = `end` ).
    axis( canvas = lo_canvas
          font   = lo_font
          scale  = lo_right
          x      = 724
          color  = red
          anchor = `start` ).
    DATA(lv_base) = lo_left->position( 0 ).
    lo_canvas->line( x1    = 80
                     x2    = 720
                     y1    = lv_base
                     y2    = lv_base
                     style = VALUE #( stroke = `#A5B6C5` ) ).
    LOOP AT points INTO ls_point.
      DATA(lv_offset) = CONV i( ls_point-day - lv_start ).
      DATA(lv_x) = 100 + 600 * CONV f( lv_offset ) / lv_days.
      IF ls_point-volume_gap = abap_false.
        DATA(lv_y) = lo_left->position( ls_point-volume ).
        lo_canvas->rect( x      = lv_x - lv_width / 2
                         y      = nmin( val1 = lv_y val2 = lv_base )
                         width  = lv_width
                         height = abs( lv_y - lv_base )
                         style  = VALUE #( fill = blue ) ).
      ENDIF.
      IF ls_point-day = lv_end OR ( lv_x - lv_last_label >= 86 AND lv_x <= 614 ).
        lo_canvas->text( x     = lv_x
                         y     = 356
                         val   = |{ ls_point-day DATE = ISO }|
                         style = VALUE #( fill = `#202936` font_size = 12 anchor = `middle` ) ).
        lv_last_label = lv_x.
      ENDIF.
    ENDLOOP.
    LOOP AT points INTO ls_point.
      IF ls_point-rate_gap = abap_true.
        lv_connected = abap_false.
        CONTINUE.
      ENDIF.
      lv_offset = ls_point-day - lv_start.
      lv_x = 100 + 600 * CONV f( lv_offset ) / lv_days.
      lv_y = lo_right->position( ls_point-rate ).
      IF lv_connected = abap_true.
        lo_canvas->line( x1    = lv_previous_x
                         y1    = lv_previous_y
                         x2    = lv_x
                         y2    = lv_y
                         style = VALUE #( stroke = red stroke_width = 2 ) ).
      ENDIF.
      lo_canvas->rect( x      = lv_x - 3
                       y      = lv_y - 3
                       width  = 6
                       height = 6
                       style  = VALUE #( fill = red ) ).
      lv_previous_x = lv_x.
      lv_previous_y = lv_y.
      lv_connected = abap_true.
    ENDLOOP.
    lo_canvas->end( ).
    result = lo_svg->result( ).
  ENDMETHOD.
ENDCLASS.
