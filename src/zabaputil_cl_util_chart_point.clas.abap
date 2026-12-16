"! <p class="shorttext synchronized">chart - scatter chart</p>
"! Points by two values: the category component is a number too - the
"! position along the bottom (x) - and each series gives a point per row
"! at its value (y). Two value axes, neither forced to include zero; the
"! markers differ by series as in a line chart, so that the series stay
"! apart in greyscale. Called by zabaputil_cl_util_chart=>draw( ) for the
"! type scatter.
CLASS zabaputil_cl_util_chart_point DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    "! The room beyond the outermost points, a share of the span
    CONSTANTS padding TYPE f VALUE '0.02'.

    "! Draws the scatter chart of the data
    "! @parameter data   | the data, read; the categories are numbers
    "! @parameter config | the configuration, with its defaults
    "! @parameter canvas | where it is drawn, begun
    "! @parameter font   | the text metrics
    "! @raising zabaputil_cx_util_chart_error | a category that is no number
    CLASS-METHODS draw
      IMPORTING
        data   TYPE zabaputil_cl_util_chart=>ty_s_data
        config TYPE zabaputil_cl_util_chart=>ty_s_config
        canvas TYPE REF TO zabaputil_if_util_chart_draw
        font   TYPE REF TO zabaputil_if_util_chart_font.

    "! The categories as numbers: the x of each row
    "! @raising zabaputil_cx_util_chart_error | a category that is no number
    CLASS-METHODS positions
      IMPORTING
        categories    TYPE string_table
      RETURNING
        VALUE(result) TYPE zabaputil_cl_util_chart=>ty_t_value.

  PROTECTED SECTION.

  PRIVATE SECTION.

ENDCLASS.


CLASS zabaputil_cl_util_chart_point IMPLEMENTATION.

  METHOD positions.

    DATA lv_x TYPE f.

    LOOP AT categories INTO DATA(lv_category).
      TRY.
          lv_x = lv_category.
        CATCH cx_sy_conversion_error INTO DATA(lx_conversion).
          RAISE EXCEPTION TYPE zabaputil_cx_util_chart_error
            EXPORTING
              val      = |Chart: a scatter chart needs a number as category, not { lv_category }|
              previous = lx_conversion.
      ENDTRY.
      INSERT lv_x INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD draw.

    DATA lv_x_min TYPE f.
    DATA lv_x_max TYPE f.
    DATA lv_y_min TYPE f.
    DATA lv_y_max TYPE f.

    DATA(lt_x) = positions( data-t_category ).
    LOOP AT lt_x INTO DATA(lv_x).
      IF sy-tabix = 1 OR lv_x < lv_x_min.
        lv_x_min = lv_x.
      ENDIF.
      IF sy-tabix = 1 OR lv_x > lv_x_max.
        lv_x_max = lv_x.
      ENDIF.
    ENDLOOP.
    DATA(lv_first) = abap_true.
    LOOP AT data-t_series INTO DATA(ls_series).
      LOOP AT ls_series-t_value INTO DATA(lv_y).
        IF lv_first = abap_true OR lv_y < lv_y_min.
          lv_y_min = lv_y.
        ENDIF.
        IF lv_first = abap_true OR lv_y > lv_y_max.
          lv_y_max = lv_y.
        ENDIF.
        lv_first = abap_false.
      ENDLOOP.
    ENDLOOP.

    " a little room beyond the outermost points, so that no marker sits
    " on the edge of the plot when a value is the end of the domain
    DATA(lv_pad) = ( lv_x_max - lv_x_min ) * padding.
    lv_x_min = lv_x_min - lv_pad.
    lv_x_max = lv_x_max + lv_pad.
    lv_pad = ( lv_y_max - lv_y_min ) * padding.
    lv_y_min = lv_y_min - lv_pad.
    lv_y_max = lv_y_max + lv_pad.

    DATA(lo_left) = zabaputil_cl_util_chart_axis=>value( min    = lv_y_min
                                                         max    = lv_y_max
                                                         zero   = abap_false
                                                         side   = zabaputil_cl_util_chart_axis=>side-left
                                                         font   = font
                                                         format = config-format ).
    DATA(lo_bottom) = zabaputil_cl_util_chart_axis=>value( min    = lv_x_min
                                                           max    = lv_x_max
                                                           zero   = abap_false
                                                           side   = zabaputil_cl_util_chart_axis=>side-bottom
                                                           font   = font
                                                           format = config-format ).

    DATA(lo_layout) = zabaputil_cl_util_chart_layout=>create( width  = CONV f( config-width )
                                                              height = CONV f( config-height )
                                                              font   = font
                                                              title  = config-title ).
    IF config-no_legend = abap_false AND lines( data-t_series ) > 1.
      lo_layout->set_legend( zabaputil_cl_util_chart_legend=>create(
                                 entries = VALUE #( FOR ls_entry IN data-t_series INDEX INTO lv_index
                                                    ( label  = ls_entry-label
                                                      color  = ls_entry-color
                                                      marker = lv_index
                                                      points = abap_true ) )
                                 font    = font ) ).
    ENDIF.
    lo_layout->set_axes( left         = lo_left
                         bottom       = lo_bottom
                         left_title   = config-y_title
                         bottom_title = config-x_title ).
    lo_layout->plot( ).
    lo_layout->draw( canvas ).
    lo_layout->draw_base( canvas ).

    LOOP AT data-t_series INTO ls_series.
      DATA(lv_series) = sy-tabix.
      LOOP AT ls_series-t_value INTO lv_y.
        canvas->path( segments = zabaputil_cl_util_chart_line=>marker( x      = lo_bottom->position( lt_x[ sy-tabix ] )
                                                                       y      = lo_left->position( lv_y )
                                                                       series = lv_series )
                      style    = VALUE #( fill   = ls_series-color
                                          stroke = zabaputil_cl_util_chart_color=>ink-background ) ).
      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
