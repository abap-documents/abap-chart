"! <p class="shorttext synchronized">chart - bar chart</p>
"! Bars: a band per category and a bar per series in it, from the line at
"! zero up for a positive value and down for a negative one - or, stacked,
"! one bar per category with the series on top of each other: the
"! positive values up from zero, the negative ones down from it. With
"! horizontal set, the categories stand one below the other on the left
"! and the bars grow to the right (and left). Called by
"! zabaputil_cl_util_chart=>draw( ) for the type bar.
CLASS zabaputil_cl_util_chart_bar DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    "! The share of a band left free between two groups of bars
    CONSTANTS padding TYPE f VALUE '0.2'.

    "! A bar lower than this is not drawn: a value of zero
    CONSTANTS tiny TYPE f VALUE '0.01'.

    "! The share of the width the category labels of horizontal bars may
    "! take at most
    CONSTANTS label_share TYPE f VALUE '0.33'.

    "! Draws the bar chart of the data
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

    TYPES:
      "! A bar or a part of a stacked bar, in values
      BEGIN OF ty_s_segment,
        "! the category, from 1
        category TYPE i,
        "! the series, from 1
        series   TYPE i,
        "! where it starts and where it ends
        from     TYPE f,
        !to      TYPE f,
        "! its place in the band: slot of slots
        slot     TYPE i,
        slots    TYPE i,
      END OF ty_s_segment.
    TYPES ty_t_segment TYPE STANDARD TABLE OF ty_s_segment WITH EMPTY KEY.

    "! The bars of the data: grouped, a slot per series, or stacked, one
    "! slot with the series on top of each other
    CLASS-METHODS segments
      IMPORTING
        data          TYPE zabaputil_cl_util_chart=>ty_s_data
        stacked       TYPE abap_bool
      RETURNING
        VALUE(result) TYPE ty_t_segment.

  PROTECTED SECTION.

  PRIVATE SECTION.

ENDCLASS.


CLASS zabaputil_cl_util_chart_bar IMPLEMENTATION.

  METHOD segments.

    DATA lv_up   TYPE f.
    DATA lv_down TYPE f.

    DATA(lv_count) = lines( data-t_series ).
    DO lines( data-t_category ) TIMES.
      DATA(lv_category) = sy-index.
      CLEAR lv_up.
      CLEAR lv_down.
      LOOP AT data-t_series INTO DATA(ls_series).
        DATA(lv_series) = sy-tabix.
        DATA(lv_value) = ls_series-t_value[ lv_category ].
        IF stacked = abap_false.
          INSERT VALUE #( category = lv_category
                          series   = lv_series
                          from     = 0
                          to       = lv_value
                          slot     = lv_series
                          slots    = lv_count ) INTO TABLE result.
        ELSEIF lv_value >= 0.
          INSERT VALUE #( category = lv_category
                          series   = lv_series
                          from     = lv_up
                          to       = lv_up + lv_value
                          slot     = 1
                          slots    = 1 ) INTO TABLE result.
          lv_up = lv_up + lv_value.
        ELSE.
          INSERT VALUE #( category = lv_category
                          series   = lv_series
                          from     = lv_down
                          to       = lv_down + lv_value
                          slot     = 1
                          slots    = 1 ) INTO TABLE result.
          lv_down = lv_down + lv_value.
        ENDIF.
      ENDLOOP.
    ENDDO.

  ENDMETHOD.

  METHOD draw.

    DATA lv_min TYPE f.
    DATA lv_max TYPE f.

    " the range of the bars
    DATA(lt_segment) = segments( data    = data
                                 stacked = config-stacked ).
    LOOP AT lt_segment INTO DATA(ls_segment).
      lv_min = nmin( val1 = lv_min
                     val2 = nmin( val1 = ls_segment-from
                                  val2 = ls_segment-to ) ).
      lv_max = nmax( val1 = lv_max
                     val2 = nmax( val1 = ls_segment-from
                                  val2 = ls_segment-to ) ).
    ENDLOOP.

    " vertical: values on the left, categories along the bottom;
    " horizontal: the other way round
    DATA(lv_horizontal) = config-horizontal.
    DATA(lo_value) = zabaputil_cl_util_chart_axis=>value(
                         min    = lv_min
                         max    = lv_max
                         side   = COND #( WHEN lv_horizontal = abap_true
                                          THEN zabaputil_cl_util_chart_axis=>side-bottom
                                          ELSE zabaputil_cl_util_chart_axis=>side-left )
                         font   = font
                         format = config-format ).
    DATA(lo_category) = zabaputil_cl_util_chart_axis=>category(
                            labels   = data-t_category
                            side     = COND #( WHEN lv_horizontal = abap_true
                                               THEN zabaputil_cl_util_chart_axis=>side-left
                                               ELSE zabaputil_cl_util_chart_axis=>side-bottom )
                            font     = font
                            max_room = config-width * label_share ).

    DATA(lo_layout) = zabaputil_cl_util_chart_layout=>create( width  = CONV f( config-width )
                                                              height = CONV f( config-height )
                                                              font   = font
                                                              title  = config-title ).
    IF config-no_legend = abap_false AND lines( data-t_series ) > 1.
      lo_layout->set_legend( zabaputil_cl_util_chart_legend=>create(
                                 entries = VALUE #( FOR ls_entry IN data-t_series
                                                    ( label = ls_entry-label color = ls_entry-color ) )
                                 font    = font ) ).
    ENDIF.
    IF lv_horizontal = abap_true.
      lo_layout->set_axes( left         = lo_category
                           bottom       = lo_value
                           left_title   = config-x_title
                           bottom_title = config-y_title ).
    ELSE.
      lo_layout->set_axes( left         = lo_value
                           bottom       = lo_category
                           left_title   = config-y_title
                           bottom_title = config-x_title ).
    ENDIF.
    lo_layout->plot( ).
    lo_layout->draw( canvas ).

    " each bar in its slot of the band of its category
    DATA(lt_band) = lo_category->bands( padding ).
    LOOP AT lt_segment INTO ls_segment.
      DATA(ls_band) = lt_band[ ls_segment-category ].
      DATA(lv_width) = ls_band-inner_width / ls_segment-slots.
      " a pixel between two bars of a group, where they are wide enough
      DATA(lv_space) = COND f( WHEN ls_segment-slots > 1 AND lv_width > 4 THEN 1 ELSE 0 ).
      DATA(lv_from) = lo_value->position( ls_segment-from ).
      DATA(lv_to) = lo_value->position( ls_segment-to ).
      IF abs( lv_to - lv_from ) < tiny.
        CONTINUE.
      ENDIF.
      DATA(lv_slot) = ls_band-inner_start + ( ls_segment-slot - 1 ) * lv_width + lv_space / 2.
      DATA(ls_fill) = VALUE zabaputil_if_util_chart_draw=>ty_s_style( fill = data-t_series[ ls_segment-series ]-color ).
      IF lv_horizontal = abap_true.
        canvas->rect( x      = nmin( val1 = lv_from
                                     val2 = lv_to )
                      y      = lv_slot
                      width  = abs( lv_to - lv_from )
                      height = lv_width - lv_space
                      style  = ls_fill ).
      ELSE.
        canvas->rect( x      = lv_slot
                      y      = nmin( val1 = lv_from
                                     val2 = lv_to )
                      width  = lv_width - lv_space
                      height = abs( lv_to - lv_from )
                      style  = ls_fill ).
      ENDIF.
    ENDLOOP.

    lo_layout->draw_base( canvas ).

  ENDMETHOD.

ENDCLASS.
