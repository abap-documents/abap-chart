"! <p class="shorttext synchronized">chart - line chart</p>
"! Lines: a line per series through the centre of the band of each
"! category, a marker on every point. The markers differ by series -
"! circle, square, triangle, diamond - so that the series stay apart in
"! greyscale print, where their colours may not. An area chart fills the
"! room between each line and zero in a lighter tint of its colour - no
"! transparency, which abap-pdf and print lose - and with stacked set the
"! series are stacked as stacked bars are: positive values up from zero,
"! negative ones down. Called by zabapdoc_cl_adoc_chart=>draw( ) for the
"! types line and area.
CLASS zabapdoc_cl_adoc_chart_line DEFINITION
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

    "! Draws the line or area chart of the data
    "! @parameter data   | the data, read
    "! @parameter config | the configuration, with its defaults
    "! @parameter canvas | where it is drawn, begun
    "! @parameter font   | the text metrics
    CLASS-METHODS draw
      IMPORTING
        data   TYPE zabapdoc_cl_adoc_chart=>ty_s_data
        config TYPE zabapdoc_cl_adoc_chart=>ty_s_config
        canvas TYPE REF TO zabapdoc_if_adoc_chart_draw
        font   TYPE REF TO zabapdoc_if_adoc_chart_font.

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
        VALUE(result) TYPE zabapdoc_if_adoc_chart_draw=>ty_t_segment.

  PROTECTED SECTION.

  PRIVATE SECTION.

ENDCLASS.


CLASS zabapdoc_cl_adoc_chart_line IMPLEMENTATION.

  METHOD marker.

    DATA lv_shape TYPE i.
        DATA temp7 TYPE zabapdoc_if_adoc_chart_draw=>ty_t_segment.
        DATA temp8 LIKE LINE OF temp7.
        DATA lv_half TYPE f.
        DATA temp9 TYPE zabapdoc_if_adoc_chart_draw=>ty_t_segment.
        DATA temp10 LIKE LINE OF temp9.
        DATA temp11 TYPE zabapdoc_if_adoc_chart_draw=>ty_t_segment.
        DATA temp12 LIKE LINE OF temp11.
        DATA lv_tip TYPE f.
        DATA temp13 TYPE zabapdoc_if_adoc_chart_draw=>ty_t_segment.
        DATA temp14 LIKE LINE OF temp13.
    lv_shape = ( nmax( val1 = 1
                             val2 = series ) - 1 ) MOD 4 + 1.
    CASE lv_shape.
      WHEN shape-circle.
        " two half circles
        CLEAR temp7.
        CLEAR temp8.
        temp8-command = zabapdoc_if_adoc_chart_draw=>command-move.
        temp8-x = x - size.
        temp8-y = y.
        INSERT temp8 INTO TABLE temp7.
        CLEAR temp8.
        temp8-command = zabapdoc_if_adoc_chart_draw=>command-arc.
        temp8-x = x + size.
        temp8-y = y.
        temp8-radius = size.
        temp8-sweep = abap_true.
        INSERT temp8 INTO TABLE temp7.
        CLEAR temp8.
        temp8-command = zabapdoc_if_adoc_chart_draw=>command-arc.
        temp8-x = x - size.
        temp8-y = y.
        temp8-radius = size.
        temp8-sweep = abap_true.
        INSERT temp8 INTO TABLE temp7.
        CLEAR temp8.
        temp8-command = zabapdoc_if_adoc_chart_draw=>command-close.
        INSERT temp8 INTO TABLE temp7.
        result = temp7.
      WHEN shape-square.
        " a little smaller: a square of the same size looks larger
        lv_half = size * '0.85'.
        CLEAR temp9.
        CLEAR temp10.
        temp10-command = zabapdoc_if_adoc_chart_draw=>command-move.
        temp10-x = x - lv_half.
        temp10-y = y - lv_half.
        INSERT temp10 INTO TABLE temp9.
        CLEAR temp10.
        temp10-command = zabapdoc_if_adoc_chart_draw=>command-line.
        temp10-x = x + lv_half.
        temp10-y = y - lv_half.
        INSERT temp10 INTO TABLE temp9.
        CLEAR temp10.
        temp10-command = zabapdoc_if_adoc_chart_draw=>command-line.
        temp10-x = x + lv_half.
        temp10-y = y + lv_half.
        INSERT temp10 INTO TABLE temp9.
        CLEAR temp10.
        temp10-command = zabapdoc_if_adoc_chart_draw=>command-line.
        temp10-x = x - lv_half.
        temp10-y = y + lv_half.
        INSERT temp10 INTO TABLE temp9.
        CLEAR temp10.
        temp10-command = zabapdoc_if_adoc_chart_draw=>command-close.
        INSERT temp10 INTO TABLE temp9.
        result = temp9.
      WHEN shape-triangle.
        CLEAR temp11.
        CLEAR temp12.
        temp12-command = zabapdoc_if_adoc_chart_draw=>command-move.
        temp12-x = x.
        temp12-y = y - size * '1.15'.
        INSERT temp12 INTO TABLE temp11.
        CLEAR temp12.
        temp12-command = zabapdoc_if_adoc_chart_draw=>command-line.
        temp12-x = x + size.
        temp12-y = y + size * '0.85'.
        INSERT temp12 INTO TABLE temp11.
        CLEAR temp12.
        temp12-command = zabapdoc_if_adoc_chart_draw=>command-line.
        temp12-x = x - size.
        temp12-y = y + size * '0.85'.
        INSERT temp12 INTO TABLE temp11.
        CLEAR temp12.
        temp12-command = zabapdoc_if_adoc_chart_draw=>command-close.
        INSERT temp12 INTO TABLE temp11.
        result = temp11.
      WHEN OTHERS.
        lv_tip = size * '1.2'.
        CLEAR temp13.
        CLEAR temp14.
        temp14-command = zabapdoc_if_adoc_chart_draw=>command-move.
        temp14-x = x.
        temp14-y = y - lv_tip.
        INSERT temp14 INTO TABLE temp13.
        CLEAR temp14.
        temp14-command = zabapdoc_if_adoc_chart_draw=>command-line.
        temp14-x = x + lv_tip.
        temp14-y = y.
        INSERT temp14 INTO TABLE temp13.
        CLEAR temp14.
        temp14-command = zabapdoc_if_adoc_chart_draw=>command-line.
        temp14-x = x.
        temp14-y = y + lv_tip.
        INSERT temp14 INTO TABLE temp13.
        CLEAR temp14.
        temp14-command = zabapdoc_if_adoc_chart_draw=>command-line.
        temp14-x = x - lv_tip.
        temp14-y = y.
        INSERT temp14 INTO TABLE temp13.
        CLEAR temp14.
        temp14-command = zabapdoc_if_adoc_chart_draw=>command-close.
        INSERT temp14 INTO TABLE temp13.
        result = temp13.
    ENDCASE.

  ENDMETHOD.

  METHOD draw.

    DATA lv_min  TYPE f.
    DATA lv_max  TYPE f.
    DATA lt_path TYPE zabapdoc_if_adoc_chart_draw=>ty_t_segment.

    " the values each point stands at: as they are, or stacked
    DATA lv_area TYPE abap_bool.
    DATA temp1 TYPE xsdboolean.
    DATA lt_segment TYPE zabapdoc_cl_adoc_chart_bar=>ty_t_segment.
    DATA temp2 TYPE xsdboolean.
    DATA ls_segment LIKE LINE OF lt_segment.
    DATA lo_value TYPE REF TO zabapdoc_cl_adoc_chart_axis.
    DATA lo_category TYPE REF TO zabapdoc_cl_adoc_chart_axis.
    DATA temp15 TYPE f.
    DATA temp10 TYPE f.
    DATA lo_layout TYPE REF TO zabapdoc_cl_adoc_chart_layout.
      DATA temp16 TYPE zabapdoc_cl_adoc_chart_legend=>ty_t_entry.
      DATA ls_entry LIKE LINE OF data-t_series.
        DATA lv_index LIKE sy-tabix.
        DATA temp17 LIKE LINE OF temp16.
    DATA lt_band TYPE zabapdoc_cl_adoc_chart_scale=>ty_t_band.
      DATA ls_series LIKE LINE OF data-t_series.
        DATA lv_series LIKE sy-tabix.
          DATA temp18 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_segment.
          DATA temp11 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_segment-command.
          FIELD-SYMBOLS <temp12> LIKE LINE OF lt_band.
          DATA temp13 LIKE sy-tabix.
        DATA lv_back TYPE i.
          FIELD-SYMBOLS <temp19> LIKE LINE OF lt_segment.
          DATA temp20 LIKE sy-tabix.
            DATA temp21 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_segment.
            FIELD-SYMBOLS <temp14> LIKE LINE OF lt_band.
            DATA temp19 LIKE sy-tabix.
        DATA temp22 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_segment.
        DATA temp23 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
        DATA temp24 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_segment.
        DATA temp27 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_segment-command.
        FIELD-SYMBOLS <temp28> LIKE LINE OF lt_band.
        DATA temp29 LIKE sy-tabix.
        DATA temp25 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
        DATA temp26 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
        FIELD-SYMBOLS <temp30> LIKE LINE OF lt_band.
        DATA temp31 LIKE sy-tabix.
    temp1 = boolc( to_upper( config-type ) = zabapdoc_cl_adoc_chart=>type-area ).
    lv_area = temp1.
    temp2 = boolc( lv_area = abap_true
AND config-stacked = abap_true ).
    lt_segment = zabapdoc_cl_adoc_chart_bar=>segments( data    = data
                                                              stacked = temp2 ).
    LOOP AT lt_segment INTO ls_segment.
      lv_min = nmin( val1 = lv_min
                     val2 = nmin( val1 = ls_segment-from
                                  val2 = ls_segment-to ) ).
      lv_max = nmax( val1 = lv_max
                     val2 = nmax( val1 = ls_segment-from
                                  val2 = ls_segment-to ) ).
    ENDLOOP.

    lo_value = zabapdoc_cl_adoc_chart_axis=>value( min    = lv_min
                                                          max    = lv_max
                                                          side   = zabapdoc_cl_adoc_chart_axis=>side-left
                                                          font   = font
                                                          format = config-format ).
    lo_category = zabapdoc_cl_adoc_chart_axis=>category( labels = data-t_category
                                                                side   = zabapdoc_cl_adoc_chart_axis=>side-bottom
                                                                font   = font ).

    temp15 = config-width.
    temp10 = config-height.
    lo_layout = zabapdoc_cl_adoc_chart_layout=>create( width  = temp15
                                                              height = temp10
                                                              font   = font
                                                              title  = config-title ).
    IF config-no_legend = abap_false AND lines( data-t_series ) > 1.
      CLEAR temp16.
      LOOP AT data-t_series INTO ls_entry.
        lv_index = sy-tabix.
        temp17-label = ls_entry-label.
        temp17-color = ls_entry-color.
        temp17-marker = lv_index.
        INSERT temp17 INTO TABLE temp16.
      ENDLOOP.
      lo_layout->set_legend( zabapdoc_cl_adoc_chart_legend=>create(
                                 entries = temp16
                                 font    = font ) ).
    ENDIF.
    lo_layout->set_axes( left         = lo_value
                         bottom       = lo_category
                         left_title   = config-y_title
                         bottom_title = config-x_title ).
    lo_layout->plot( ).
    lo_layout->draw( canvas ).

    lt_band = lo_category->bands( ).

    " the areas: the line of each series and back along where it starts
    IF lv_area = abap_true AND lines( lt_band ) > 1.
      LOOP AT data-t_series INTO ls_series.
        lv_series = sy-tabix.
        CLEAR lt_path.
        LOOP AT lt_segment INTO ls_segment WHERE series = lv_series.
          CLEAR temp18.
          IF lt_path IS INITIAL.
            temp11 = zabapdoc_if_adoc_chart_draw=>command-move.
          ELSE.
            temp11 = zabapdoc_if_adoc_chart_draw=>command-line.
          ENDIF.
          temp18-command = temp11.
          temp13 = sy-tabix.
          READ TABLE lt_band INDEX ls_segment-category ASSIGNING <temp12>.
          sy-tabix = temp13.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          temp18-x = <temp12>-center.
          temp18-y = lo_value->position( ls_segment-to ).
          INSERT temp18 INTO TABLE lt_path.
        ENDLOOP.
        lv_back = lines( lt_segment ).
        WHILE lv_back > 0.
          temp20 = sy-tabix.
          READ TABLE lt_segment INDEX lv_back ASSIGNING <temp19>.
          sy-tabix = temp20.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          ls_segment = <temp19>.
          IF ls_segment-series = lv_series.
            CLEAR temp21.
            temp21-command = zabapdoc_if_adoc_chart_draw=>command-line.
            temp19 = sy-tabix.
            READ TABLE lt_band INDEX ls_segment-category ASSIGNING <temp14>.
            sy-tabix = temp19.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
            temp21-x = <temp14>-center.
            temp21-y = lo_value->position( ls_segment-from ).
            INSERT temp21 INTO TABLE lt_path.
          ENDIF.
          lv_back = lv_back - 1.
        ENDWHILE.
        CLEAR temp22.
        temp22-command = zabapdoc_if_adoc_chart_draw=>command-close.
        INSERT temp22 INTO TABLE lt_path.
        CLEAR temp23.
        temp23-fill = zabapdoc_cl_adoc_chart_color=>tint( ls_series-color ).
        canvas->path( segments = lt_path
                      style    = temp23 ).
      ENDLOOP.
    ENDIF.
    lo_layout->draw_base( canvas ).

    " the lines first, then the markers on top of all of them
    LOOP AT data-t_series INTO ls_series.
      lv_series = sy-tabix.
      CLEAR lt_path.
      LOOP AT lt_segment INTO ls_segment WHERE series = lv_series.
        CLEAR temp24.
        IF lt_path IS INITIAL.
          temp27 = zabapdoc_if_adoc_chart_draw=>command-move.
        ELSE.
          temp27 = zabapdoc_if_adoc_chart_draw=>command-line.
        ENDIF.
        temp24-command = temp27.
        temp29 = sy-tabix.
        READ TABLE lt_band INDEX ls_segment-category ASSIGNING <temp28>.
        sy-tabix = temp29.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        temp24-x = <temp28>-center.
        temp24-y = lo_value->position( ls_segment-to ).
        INSERT temp24 INTO TABLE lt_path.
      ENDLOOP.
      IF lines( lt_path ) > 1.
        CLEAR temp25.
        temp25-stroke = ls_series-color.
        temp25-stroke_width = line_width.
        canvas->path( segments = lt_path
                      style    = temp25 ).
      ENDIF.
    ENDLOOP.
    LOOP AT data-t_series INTO ls_series.
      lv_series = sy-tabix.
      LOOP AT lt_segment INTO ls_segment WHERE series = lv_series.
        CLEAR temp26.
        temp26-fill = ls_series-color.
        temp26-stroke = zabapdoc_cl_adoc_chart_color=>ink-background.
        temp31 = sy-tabix.
        READ TABLE lt_band INDEX ls_segment-category ASSIGNING <temp30>.
        sy-tabix = temp31.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        canvas->path( segments = marker( x      = <temp30>-center
                                         y      = lo_value->position( ls_segment-to )
                                         series = lv_series )
                      style    = temp26 ).
      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
