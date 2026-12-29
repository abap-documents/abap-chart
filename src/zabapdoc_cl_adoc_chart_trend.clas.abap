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
    TYPES ty_t_points TYPE STANDARD TABLE OF ty_s_point WITH DEFAULT KEY.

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
    DATA lv_decimals TYPE i.
    DATA temp15 TYPE zabapdoc_cl_adoc_chart_scale=>ty_t_tick.
    DATA lv_tick LIKE LINE OF temp15.
    DATA temp16 TYPE f.
    DATA lv_size LIKE temp16.
    DATA temp17 TYPE zabapdoc_cl_adoc_chart_scale=>ty_t_tick.
      DATA temp18 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
    scale->set_range( from = 326
                      to   = 82 ).
    lv_decimals = zabapdoc_cl_adoc_chart_format=>tick_decimals( scale->step( ) ).
    " numbers too long for the room beside the plot are written smaller
    temp15 = scale->ticks( ).
    LOOP AT temp15 INTO lv_tick.
      lv_widest = nmax( val1 = lv_widest
                        val2 = font->width( val  = zabapdoc_cl_adoc_chart_format=>number( val = lv_tick decimals = lv_decimals )
                                            size = 12 ) ).
    ENDLOOP.
    temp16 = 12.
    lv_size = temp16.
    IF lv_widest > label_room.
      lv_size = 12 * label_room / lv_widest.
    ENDIF.
    temp17 = scale->ticks( ).
    LOOP AT temp17 INTO lv_tick.
      CLEAR temp18.
      temp18-fill = color.
      temp18-font_size = lv_size.
      temp18-anchor = anchor.
      canvas->text( x     = x
                    y     = scale->position( lv_tick ) + 4
                    val   = zabapdoc_cl_adoc_chart_format=>number( val = lv_tick decimals = lv_decimals )
                    style = temp18 ).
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
    DATA lv_start TYPE zabapdoc_cl_adoc_chart_trend=>ty_s_point-day.
    FIELD-SYMBOLS <temp1> LIKE LINE OF points.
    DATA temp2 LIKE sy-tabix.
    DATA lv_end TYPE zabapdoc_cl_adoc_chart_trend=>ty_s_point-day.
    FIELD-SYMBOLS <temp3> LIKE LINE OF points.
    DATA temp4 LIKE sy-tabix.
    DATA temp19 TYPE i.
    DATA lv_days LIKE temp19.
    DATA ls_point LIKE LINE OF points.
        DATA temp20 TYPE i.
        DATA lv_gap LIKE temp20.
        DATA temp21 TYPE f.
    DATA lo_left TYPE REF TO zabapdoc_cl_adoc_chart_scale.
    DATA lo_right TYPE REF TO zabapdoc_cl_adoc_chart_scale.
    DATA lo_svg TYPE REF TO zabapdoc_cl_adoc_chart_svg.
    DATA lo_canvas TYPE REF TO zabapdoc_if_adoc_chart_draw.
    DATA temp22 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
    DATA lo_font TYPE REF TO zabapdoc_if_adoc_chart_font.
    DATA temp23 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
    DATA temp24 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
    DATA temp25 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
    DATA lv_base TYPE f.
    DATA temp26 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
      DATA temp27 TYPE i.
      DATA lv_offset LIKE temp27.
      DATA temp28 TYPE f.
      DATA lv_x TYPE f.
        DATA lv_y TYPE f.
        DATA temp29 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
        DATA temp30 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
      DATA temp31 TYPE f.
        DATA temp32 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
      DATA temp33 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
    IF lines( points ) < 2.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_chart_error EXPORTING val = `Trend needs at least two dates`.
    ENDIF.
    temp2 = sy-tabix.
    READ TABLE points INDEX 1 ASSIGNING <temp1>.
    sy-tabix = temp2.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    lv_start = <temp1>-day.
    temp4 = sy-tabix.
    READ TABLE points INDEX lines( points ) ASSIGNING <temp3>.
    sy-tabix = temp4.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    lv_end = <temp3>-day.
    temp19 = lv_end - lv_start.
    lv_days = temp19.
    LOOP AT points INTO ls_point.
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
        temp20 = ls_point-day - lv_previous.
        lv_gap = temp20.
        temp21 = lv_gap.
        lv_width = nmin( val1 = lv_width
                         val2 = 400 * temp21 / lv_days ).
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
    lo_left = zabapdoc_cl_adoc_chart_scale=>linear( min  = lv_volume_min
                                                          max  = lv_volume_max
                                                          zero = abap_true ).
    lo_right = zabapdoc_cl_adoc_chart_scale=>linear( min  = lv_rate_min
                                                           max  = lv_rate_max
                                                           zero = abap_true ).
    CREATE OBJECT lo_svg TYPE zabapdoc_cl_adoc_chart_svg.
    lo_canvas = lo_svg.
    lo_canvas->begin( width       = 800
                      height      = 380
                      title       = title
                      description = |{ left_title } in columns, { right_title } as a line by date| ).
    CLEAR temp22.
    temp22-fill = zabapdoc_cl_adoc_chart_color=>ink-background.
    lo_canvas->rect( x      = 0
                     y      = 0
                     width  = 800
                     height = 380
                     style  = temp22 ).
    " the titles shortened to their room: the title to the width of the picture, the titles of the
    " scales to half of it each, with a gap between them
    CREATE OBJECT lo_font TYPE zabapdoc_cl_adoc_chart_text.
    CLEAR temp23.
    temp23-fill = `#202936`.
    temp23-font_size = 18.
    temp23-bold = abap_true.
    lo_canvas->text( x     = 20
                     y     = 28
                     val   = zabapdoc_cl_adoc_chart_text=>fit( font = lo_font val = title width = 760 size = 18
                                                             bold = abap_true )
                     style = temp23 ).
    CLEAR temp24.
    temp24-fill = blue.
    temp24-font_size = 14.
    lo_canvas->text( x     = 20
                     y     = 56
                     val   = zabapdoc_cl_adoc_chart_text=>fit( font = lo_font val = left_title width = 370 size = 14 )
                     style = temp24 ).
    CLEAR temp25.
    temp25-fill = red.
    temp25-font_size = 14.
    temp25-anchor = `end`.
    lo_canvas->text( x     = 780
                     y     = 56
                     val   = zabapdoc_cl_adoc_chart_text=>fit( font = lo_font val = right_title width = 370 size = 14 )
                     style = temp25 ).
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
    lv_base = lo_left->position( 0 ).
    CLEAR temp26.
    temp26-stroke = `#A5B6C5`.
    lo_canvas->line( x1    = 80
                     x2    = 720
                     y1    = lv_base
                     y2    = lv_base
                     style = temp26 ).
    LOOP AT points INTO ls_point.
      temp27 = ls_point-day - lv_start.
      lv_offset = temp27.
      temp28 = lv_offset.
      lv_x = 100 + 600 * temp28 / lv_days.
      IF ls_point-volume_gap = abap_false.
        lv_y = lo_left->position( ls_point-volume ).
        CLEAR temp29.
        temp29-fill = blue.
        lo_canvas->rect( x      = lv_x - lv_width / 2
                         y      = nmin( val1 = lv_y val2 = lv_base )
                         width  = lv_width
                         height = abs( lv_y - lv_base )
                         style  = temp29 ).
      ENDIF.
      IF ls_point-day = lv_end OR ( lv_x - lv_last_label >= 86 AND lv_x <= 614 ).
        CLEAR temp30.
        temp30-fill = `#202936`.
        temp30-font_size = 12.
        temp30-anchor = `middle`.
        lo_canvas->text( x     = lv_x
                         y     = 356
                         val   = |{ ls_point-day DATE = ISO }|
                         style = temp30 ).
        lv_last_label = lv_x.
      ENDIF.
    ENDLOOP.
    LOOP AT points INTO ls_point.
      IF ls_point-rate_gap = abap_true.
        lv_connected = abap_false.
        CONTINUE.
      ENDIF.
      lv_offset = ls_point-day - lv_start.
      temp31 = lv_offset.
      lv_x = 100 + 600 * temp31 / lv_days.
      lv_y = lo_right->position( ls_point-rate ).
      IF lv_connected = abap_true.
        CLEAR temp32.
        temp32-stroke = red.
        temp32-stroke_width = 2.
        lo_canvas->line( x1    = lv_previous_x
                         y1    = lv_previous_y
                         x2    = lv_x
                         y2    = lv_y
                         style = temp32 ).
      ENDIF.
      CLEAR temp33.
      temp33-fill = red.
      lo_canvas->rect( x      = lv_x - 3
                       y      = lv_y - 3
                       width  = 6
                       height = 6
                       style  = temp33 ).
      lv_previous_x = lv_x.
      lv_previous_y = lv_y.
      lv_connected = abap_true.
    ENDLOOP.
    lo_canvas->end( ).
    result = lo_svg->result( ).
  ENDMETHOD.
ENDCLASS.
