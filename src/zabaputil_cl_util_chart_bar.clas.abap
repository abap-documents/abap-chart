"! <p class="shorttext synchronized">chart - bar chart</p>
"! Bars: a band per category and a bar per series in it, from the line at
"! zero up for a positive value and down for a negative one. Called by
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

  PROTECTED SECTION.

  PRIVATE SECTION.

ENDCLASS.


CLASS zabaputil_cl_util_chart_bar IMPLEMENTATION.

  METHOD draw.

    DATA lv_min TYPE f.
    DATA lv_max TYPE f.

    " the range of the values
    LOOP AT data-t_series INTO DATA(ls_series).
      LOOP AT ls_series-t_value INTO DATA(lv_value).
        lv_min = nmin( val1 = lv_min
                       val2 = lv_value ).
        lv_max = nmax( val1 = lv_max
                       val2 = lv_value ).
      ENDLOOP.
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
                                 entries = VALUE #( FOR ls_entry IN data-t_series
                                                    ( label = ls_entry-label color = ls_entry-color ) )
                                 font    = font ) ).
    ENDIF.
    lo_layout->set_axes( left         = lo_value
                         bottom       = lo_category
                         left_title   = config-y_title
                         bottom_title = config-x_title ).
    lo_layout->plot( ).
    lo_layout->draw( canvas ).

    " a bar per series side by side in the band of each category
    DATA(lv_base) = lo_value->base( ).
    DATA(lv_count) = lines( data-t_series ).
    LOOP AT lo_category->bands( padding ) INTO DATA(ls_band).
      DATA(lv_category) = sy-tabix.
      DATA(lv_width) = ls_band-inner_width / lv_count.
      " a pixel between two bars of a group, where they are wide enough
      DATA(lv_space) = COND f( WHEN lv_count > 1 AND lv_width > 4 THEN 1 ELSE 0 ).
      LOOP AT data-t_series INTO ls_series.
        DATA(lv_at) = lo_value->position( ls_series-t_value[ lv_category ] ).
        IF abs( lv_at - lv_base ) < tiny.
          CONTINUE.
        ENDIF.
        canvas->rect( x      = ls_band-inner_start + ( sy-tabix - 1 ) * lv_width + lv_space / 2
                      y      = nmin( val1 = lv_at
                                     val2 = lv_base )
                      width  = lv_width - lv_space
                      height = abs( lv_at - lv_base )
                      style  = VALUE #( fill = ls_series-color ) ).
      ENDLOOP.
    ENDLOOP.

    lo_layout->draw_base( canvas ).

  ENDMETHOD.

ENDCLASS.
