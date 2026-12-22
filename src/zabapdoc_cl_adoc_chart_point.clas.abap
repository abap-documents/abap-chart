"! <p class="shorttext synchronized">chart - scatter chart</p>
"! Points by two values: the category component is a number too - the
"! position along the bottom (x) - and each series gives a point per row
"! at its value (y). Two value axes, neither forced to include zero; the
"! markers differ by series as in a line chart, so that the series stay
"! apart in greyscale. Called by zabapdoc_cl_adoc_chart=>draw( ) for the
"! type scatter.
CLASS zabapdoc_cl_adoc_chart_point DEFINITION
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
    "! @raising zabapdoc_cx_adoc_chart_error | a category that is no number
    CLASS-METHODS draw
      IMPORTING
        data   TYPE zabapdoc_cl_adoc_chart=>ty_s_data
        config TYPE zabapdoc_cl_adoc_chart=>ty_s_config
        canvas TYPE REF TO zabapdoc_if_adoc_chart_draw
        font   TYPE REF TO zabapdoc_if_adoc_chart_font.

    "! The categories as numbers: the x of each row
    "! @raising zabapdoc_cx_adoc_chart_error | a category that is no number
    CLASS-METHODS positions
      IMPORTING
        categories    TYPE string_table
      RETURNING
        VALUE(result) TYPE zabapdoc_cl_adoc_chart=>ty_t_value.

  PROTECTED SECTION.

  PRIVATE SECTION.

ENDCLASS.


CLASS zabapdoc_cl_adoc_chart_point IMPLEMENTATION.

  METHOD positions.

    DATA lv_x TYPE f.

    DATA lv_category LIKE LINE OF categories.
          DATA lx_conversion TYPE REF TO cx_sy_conversion_error.
    LOOP AT categories INTO lv_category.
      TRY.
          lv_x = lv_category.
        CATCH cx_sy_conversion_error INTO lx_conversion.
          RAISE EXCEPTION TYPE zabapdoc_cx_adoc_chart_error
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

    DATA lt_x TYPE zabapdoc_cl_adoc_chart=>ty_t_value.
    DATA lv_x LIKE LINE OF lt_x.
    DATA lv_first LIKE abap_true.
    DATA ls_series LIKE LINE OF data-t_series.
      DATA lv_y LIKE LINE OF ls_series-t_value.
    DATA lv_pad TYPE f.
    DATA lo_left TYPE REF TO zabapdoc_cl_adoc_chart_axis.
    DATA lo_bottom TYPE REF TO zabapdoc_cl_adoc_chart_axis.
    DATA temp5 TYPE f.
    DATA temp9 TYPE f.
    DATA lo_layout TYPE REF TO zabapdoc_cl_adoc_chart_layout.
      DATA temp6 TYPE zabapdoc_cl_adoc_chart_legend=>ty_t_entry.
      DATA ls_entry LIKE LINE OF data-t_series.
        DATA lv_index LIKE sy-tabix.
        DATA temp7 LIKE LINE OF temp6.
      DATA lv_series LIKE sy-tabix.
        DATA temp8 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
        FIELD-SYMBOLS <temp10> LIKE LINE OF lt_x.
        DATA temp11 LIKE sy-tabix.
    lt_x = positions( data-t_category ).
    LOOP AT lt_x INTO lv_x.
      IF sy-tabix = 1 OR lv_x < lv_x_min.
        lv_x_min = lv_x.
      ENDIF.
      IF sy-tabix = 1 OR lv_x > lv_x_max.
        lv_x_max = lv_x.
      ENDIF.
    ENDLOOP.
    lv_first = abap_true.
    LOOP AT data-t_series INTO ls_series.
      LOOP AT ls_series-t_value INTO lv_y.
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
    lv_pad = ( lv_x_max - lv_x_min ) * padding.
    lv_x_min = lv_x_min - lv_pad.
    lv_x_max = lv_x_max + lv_pad.
    lv_pad = ( lv_y_max - lv_y_min ) * padding.
    lv_y_min = lv_y_min - lv_pad.
    lv_y_max = lv_y_max + lv_pad.

    lo_left = zabapdoc_cl_adoc_chart_axis=>value( min    = lv_y_min
                                                         max    = lv_y_max
                                                         zero   = abap_false
                                                         side   = zabapdoc_cl_adoc_chart_axis=>side-left
                                                         font   = font
                                                         format = config-format ).
    lo_bottom = zabapdoc_cl_adoc_chart_axis=>value( min    = lv_x_min
                                                           max    = lv_x_max
                                                           zero   = abap_false
                                                           side   = zabapdoc_cl_adoc_chart_axis=>side-bottom
                                                           font   = font
                                                           format = config-format ).

    temp5 = config-width.
    temp9 = config-height.
    lo_layout = zabapdoc_cl_adoc_chart_layout=>create( width  = temp5
                                                              height = temp9
                                                              font   = font
                                                              title  = config-title ).
    IF config-no_legend = abap_false AND lines( data-t_series ) > 1.
      CLEAR temp6.
      LOOP AT data-t_series INTO ls_entry.
        lv_index = sy-tabix.
        temp7-label = ls_entry-label.
        temp7-color = ls_entry-color.
        temp7-marker = lv_index.
        temp7-points = abap_true.
        INSERT temp7 INTO TABLE temp6.
      ENDLOOP.
      lo_layout->set_legend( zabapdoc_cl_adoc_chart_legend=>create(
                                 entries = temp6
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
      lv_series = sy-tabix.
      LOOP AT ls_series-t_value INTO lv_y.
        CLEAR temp8.
        temp8-fill = ls_series-color.
        temp8-stroke = zabapdoc_cl_adoc_chart_color=>ink-background.
        temp11 = sy-tabix.
        READ TABLE lt_x INDEX sy-tabix ASSIGNING <temp10>.
        sy-tabix = temp11.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        canvas->path( segments = zabapdoc_cl_adoc_chart_line=>marker( x      = lo_bottom->position( <temp10> )
                                                                       y      = lo_left->position( lv_y )
                                                                       series = lv_series )
                      style    = temp8 ).
      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
