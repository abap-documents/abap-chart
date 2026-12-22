"! <p class="shorttext synchronized">chart - bar chart</p>
"! Bars: a band per category and a bar per series in it, from the line at
"! zero up for a positive value and down for a negative one - or, stacked,
"! one bar per category with the series on top of each other: the
"! positive values up from zero, the negative ones down from it. With
"! horizontal set, the categories stand one below the other on the left
"! and the bars grow to the right (and left). Called by
"! zabapdoc_cl_adoc_chart=>draw( ) for the type bar.
CLASS zabapdoc_cl_adoc_chart_bar DEFINITION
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
        data   TYPE zabapdoc_cl_adoc_chart=>ty_s_data
        config TYPE zabapdoc_cl_adoc_chart=>ty_s_config
        canvas TYPE REF TO zabapdoc_if_adoc_chart_draw
        font   TYPE REF TO zabapdoc_if_adoc_chart_font.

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
    TYPES ty_t_segment TYPE STANDARD TABLE OF ty_s_segment WITH DEFAULT KEY.

    "! The bars of the data: grouped, a slot per series, or stacked, one
    "! slot with the series on top of each other
    CLASS-METHODS segments
      IMPORTING
        data          TYPE zabapdoc_cl_adoc_chart=>ty_s_data
        stacked       TYPE abap_bool
      RETURNING
        VALUE(result) TYPE ty_t_segment.

  PROTECTED SECTION.

  PRIVATE SECTION.

ENDCLASS.


CLASS zabapdoc_cl_adoc_chart_bar IMPLEMENTATION.

  METHOD segments.

    DATA lv_up   TYPE f.
    DATA lv_down TYPE f.

    DATA lv_count TYPE i.
      DATA lv_category LIKE sy-index.
      DATA ls_series LIKE LINE OF data-t_series.
        DATA lv_series LIKE sy-tabix.
        DATA lv_value TYPE f.
        FIELD-SYMBOLS <temp5> LIKE LINE OF ls_series-t_value.
        DATA temp8 LIKE sy-tabix.
          DATA temp5 TYPE zabapdoc_cl_adoc_chart_bar=>ty_s_segment.
          DATA temp6 TYPE zabapdoc_cl_adoc_chart_bar=>ty_s_segment.
          DATA temp7 TYPE zabapdoc_cl_adoc_chart_bar=>ty_s_segment.
    lv_count = lines( data-t_series ).
    DO lines( data-t_category ) TIMES.
      lv_category = sy-index.
      CLEAR lv_up.
      CLEAR lv_down.
      LOOP AT data-t_series INTO ls_series.
        lv_series = sy-tabix.
        temp8 = sy-tabix.
        READ TABLE ls_series-t_value INDEX lv_category ASSIGNING <temp5>.
        sy-tabix = temp8.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lv_value = <temp5>.
        IF stacked = abap_false.
          CLEAR temp5.
          temp5-category = lv_category.
          temp5-series = lv_series.
          temp5-from = 0.
          temp5-to = lv_value.
          temp5-slot = lv_series.
          temp5-slots = lv_count.
          INSERT temp5 INTO TABLE result.
        ELSEIF lv_value >= 0.
          CLEAR temp6.
          temp6-category = lv_category.
          temp6-series = lv_series.
          temp6-from = lv_up.
          temp6-to = lv_up + lv_value.
          temp6-slot = 1.
          temp6-slots = 1.
          INSERT temp6 INTO TABLE result.
          lv_up = lv_up + lv_value.
        ELSE.
          CLEAR temp7.
          temp7-category = lv_category.
          temp7-series = lv_series.
          temp7-from = lv_down.
          temp7-to = lv_down + lv_value.
          temp7-slot = 1.
          temp7-slots = 1.
          INSERT temp7 INTO TABLE result.
          lv_down = lv_down + lv_value.
        ENDIF.
      ENDLOOP.
    ENDDO.

  ENDMETHOD.

  METHOD draw.

    DATA lv_min TYPE f.
    DATA lv_max TYPE f.

    " the range of the bars
    DATA lt_segment TYPE zabapdoc_cl_adoc_chart_bar=>ty_t_segment.
    DATA ls_segment LIKE LINE OF lt_segment.
    DATA lv_horizontal LIKE config-horizontal.
    DATA temp8 TYPE string.
    DATA lo_value TYPE REF TO zabapdoc_cl_adoc_chart_axis.
    DATA temp9 TYPE string.
    DATA lo_category TYPE REF TO zabapdoc_cl_adoc_chart_axis.
    DATA temp10 TYPE f.
    DATA temp15 TYPE f.
    DATA lo_layout TYPE REF TO zabapdoc_cl_adoc_chart_layout.
      DATA temp11 TYPE zabapdoc_cl_adoc_chart_legend=>ty_t_entry.
      DATA ls_entry LIKE LINE OF data-t_series.
        DATA temp12 LIKE LINE OF temp11.
    DATA lt_band TYPE zabapdoc_cl_adoc_chart_scale=>ty_t_band.
      DATA ls_band LIKE LINE OF lt_band.
      FIELD-SYMBOLS <temp16> LIKE LINE OF lt_band.
      DATA temp17 LIKE sy-tabix.
      DATA lv_width TYPE zabapdoc_cl_adoc_chart_scale=>ty_s_band-inner_width.
      DATA temp13 TYPE f.
      DATA lv_space LIKE temp13.
      DATA lv_from TYPE f.
      DATA lv_to TYPE f.
      DATA lv_slot TYPE zabapdoc_cl_adoc_chart_scale=>ty_s_band-inner_start.
      DATA temp14 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
      FIELD-SYMBOLS <temp18> LIKE LINE OF data-t_series.
      DATA temp19 LIKE sy-tabix.
      DATA ls_fill LIKE temp14.
    lt_segment = segments( data    = data
                                 stacked = config-stacked ).
    LOOP AT lt_segment INTO ls_segment.
      lv_min = nmin( val1 = lv_min
                     val2 = nmin( val1 = ls_segment-from
                                  val2 = ls_segment-to ) ).
      lv_max = nmax( val1 = lv_max
                     val2 = nmax( val1 = ls_segment-from
                                  val2 = ls_segment-to ) ).
    ENDLOOP.

    " vertical: values on the left, categories along the bottom;
    " horizontal: the other way round
    lv_horizontal = config-horizontal.
    IF lv_horizontal = abap_true.
      temp8 = zabapdoc_cl_adoc_chart_axis=>side-bottom.
    ELSE.
      temp8 = zabapdoc_cl_adoc_chart_axis=>side-left.
    ENDIF.
    lo_value = zabapdoc_cl_adoc_chart_axis=>value(
                         min    = lv_min
                         max    = lv_max
                         side   = temp8
                         font   = font
                         format = config-format ).
    IF lv_horizontal = abap_true.
      temp9 = zabapdoc_cl_adoc_chart_axis=>side-left.
    ELSE.
      temp9 = zabapdoc_cl_adoc_chart_axis=>side-bottom.
    ENDIF.
    lo_category = zabapdoc_cl_adoc_chart_axis=>category(
                            labels   = data-t_category
                            side     = temp9
                            font     = font
                            max_room = config-width * label_share ).

    temp10 = config-width.
    temp15 = config-height.
    lo_layout = zabapdoc_cl_adoc_chart_layout=>create( width  = temp10
                                                              height = temp15
                                                              font   = font
                                                              title  = config-title ).
    IF config-no_legend = abap_false AND lines( data-t_series ) > 1.
      CLEAR temp11.
      LOOP AT data-t_series INTO ls_entry.
        temp12-label = ls_entry-label.
        temp12-color = ls_entry-color.
        INSERT temp12 INTO TABLE temp11.
      ENDLOOP.
      lo_layout->set_legend( zabapdoc_cl_adoc_chart_legend=>create(
                                 entries = temp11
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
    lt_band = lo_category->bands( padding ).
    LOOP AT lt_segment INTO ls_segment.
      temp17 = sy-tabix.
      READ TABLE lt_band INDEX ls_segment-category ASSIGNING <temp16>.
      sy-tabix = temp17.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      ls_band = <temp16>.
      lv_width = ls_band-inner_width / ls_segment-slots.
      " a pixel between two bars of a group, where they are wide enough
      IF ls_segment-slots > 1 AND lv_width > 4.
        temp13 = 1.
      ELSE.
        temp13 = 0.
      ENDIF.
      lv_space = temp13.
      lv_from = lo_value->position( ls_segment-from ).
      lv_to = lo_value->position( ls_segment-to ).
      IF abs( lv_to - lv_from ) < tiny.
        CONTINUE.
      ENDIF.
      lv_slot = ls_band-inner_start + ( ls_segment-slot - 1 ) * lv_width + lv_space / 2.
      CLEAR temp14.
      temp19 = sy-tabix.
      READ TABLE data-t_series INDEX ls_segment-series ASSIGNING <temp18>.
      sy-tabix = temp19.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      temp14-fill = <temp18>-color.
      ls_fill = temp14.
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
