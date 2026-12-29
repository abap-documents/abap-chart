"! <p class="shorttext synchronized">chart - axes</p>
"! An axis of a chart: a value axis with its ticks, grid lines and the
"! line at zero, or a category axis with a label per category. It says
"! how much room its labels take beside the plot, and it places them so
"! that they never overlap and never turn:
"!
"! - a value axis takes fewer ticks until its labels fit;
"! - a category axis along the bottom writes a label on one line, else
"!   wraps it at blanks into two, else shortens it with ..., and when
"!   even that leaves too little room shows only every n-th label;
"! - a category axis on the left gives a label at most max_room, on one
"!   or two lines, and thins out the labels when a band is lower than a
"!   line.
"!
"! The layout asks fit( length ) and room( ) - three times, as the room
"! of one axis changes the length of the other, and once more with the
"! final plot - then place( box ) with the plot; a chart takes
"! position( ) or bands( ) from it.
CLASS zabapdoc_cl_adoc_chart_axis DEFINITION
  PUBLIC
  FINAL
  CREATE PRIVATE.

  PUBLIC SECTION.

    CONSTANTS:
      "! Where an axis stands beside the plot
      BEGIN OF side,
        left   TYPE string VALUE `left`,
        bottom TYPE string VALUE `bottom`,
      END OF side.

    CONSTANTS:
      "! How the labels of a category axis are written
      BEGIN OF modes,
        "! every label on one line
        full  TYPE string VALUE `full`,
        "! labels wrapped into two lines, none shortened
        wrap  TYPE string VALUE `wrap`,
        "! labels shortened with ...
        short TYPE string VALUE `short`,
        "! only every n-th label
        thin  TYPE string VALUE `thin`,
      END OF modes.

    "! The font size of the labels
    CONSTANTS label_size TYPE f VALUE 12.

    "! The room between the plot and its labels, and between two labels
    CONSTANTS gap TYPE f VALUE 6.

    "! How many pixels of an axis one step of a value axis wants
    CONSTANTS step_length TYPE f VALUE 50.

    TYPES:
      "! A label of the axis
      BEGIN OF ty_s_label,
        "! the category or the tick, from 1
        index    TYPE i,
        "! where it stands along the axis, from the start of the axis -
        "! the left end of a bottom axis, the top of a left one
        position TYPE f,
        "! its lines
        t_line   TYPE string_table,
        "! how far it reaches along the axis on each side of position
        extent   TYPE f,
        "! how far it reaches away from the plot
        depth    TYPE f,
      END OF ty_s_label.
    TYPES ty_t_label TYPE STANDARD TABLE OF ty_s_label WITH DEFAULT KEY.

    "! A value axis
    "! @parameter min    | the smallest value
    "! @parameter max    | the largest value
    "! @parameter zero   | the axis includes zero
    "! @parameter side   | left or bottom
    "! @parameter font   | the text metrics
    "! @parameter format | how the ticks are written
    CLASS-METHODS value
      IMPORTING
        !min          TYPE f
        !max          TYPE f
        zero          TYPE abap_bool DEFAULT abap_true
        side          TYPE string
        font          TYPE REF TO zabapdoc_if_adoc_chart_font
        format        TYPE zabapdoc_cl_adoc_chart=>ty_s_format OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO zabapdoc_cl_adoc_chart_axis.

    "! A category axis
    "! @parameter labels   | a label per category, in their order
    "! @parameter side     | left or bottom
    "! @parameter font     | the text metrics
    "! @parameter max_room | left: the most room the labels may take; 0 for
    "!                       no limit
    CLASS-METHODS category
      IMPORTING
        labels        TYPE string_table
        side          TYPE string
        font          TYPE REF TO zabapdoc_if_adoc_chart_font
        max_room      TYPE f DEFAULT 0
      RETURNING
        VALUE(result) TYPE REF TO zabapdoc_cl_adoc_chart_axis.

    "! Places the ticks and labels along an axis of a length
    METHODS fit
      IMPORTING
        !length TYPE f.

    "! The room the labels take beside the plot, the gap included
    METHODS room
      RETURNING
        VALUE(result) TYPE f.

    "! How far the labels reach beyond the start of the axis - left of a
    "! bottom axis, above a left one
    METHODS overhang_start
      RETURNING
        VALUE(result) TYPE f.

    "! How far the labels reach beyond the end of the axis - right of a
    "! bottom axis, below a left one
    METHODS overhang_end
      RETURNING
        VALUE(result) TYPE f.

    "! The plot the axis stands at; after the last fit( )
    METHODS place
      IMPORTING
        box TYPE zabapdoc_if_adoc_chart_draw=>ty_s_box.

    "! A value axis: where a value is in the picture - y for a left axis,
    "! x for a bottom one
    METHODS position
      IMPORTING
        val           TYPE f
      RETURNING
        VALUE(result) TYPE f.

    "! A value axis: where the bars start - zero, or the end of the
    "! domain nearest to it
    METHODS base
      RETURNING
        VALUE(result) TYPE f.

    "! A category axis: the bands in the picture, one per category
    "! @parameter padding | the share of a band left free
    METHODS bands
      IMPORTING
        padding       TYPE f DEFAULT '0.2'
      RETURNING
        VALUE(result) TYPE zabapdoc_cl_adoc_chart_scale=>ty_t_band.

    "! A value axis: the ticks
    METHODS ticks
      RETURNING
        VALUE(result) TYPE zabapdoc_cl_adoc_chart_scale=>ty_t_tick.

    "! The labels as fit( ) placed them
    METHODS labels
      RETURNING
        VALUE(result) TYPE ty_t_label.

    "! A category axis: how its labels are written (modes)
    METHODS mode
      RETURNING
        VALUE(result) TYPE string.

    "! The grid lines of a value axis and the labels; drawn before the
    "! marks of the chart
    METHODS draw
      IMPORTING
        canvas TYPE REF TO zabapdoc_if_adoc_chart_draw.

    "! The line of a value axis at zero (or at its base); drawn after the
    "! marks, so that they do not cover it
    METHODS draw_base
      IMPORTING
        canvas TYPE REF TO zabapdoc_if_adoc_chart_draw.

  PROTECTED SECTION.

  PRIVATE SECTION.

    DATA mv_side     TYPE string.
    DATA mv_category TYPE abap_bool.
    DATA mo_font     TYPE REF TO zabapdoc_if_adoc_chart_font.
    DATA ms_format   TYPE zabapdoc_cl_adoc_chart=>ty_s_format.
    DATA mv_min      TYPE f.
    DATA mv_max      TYPE f.
    DATA mv_zero     TYPE abap_bool.
    DATA mt_text     TYPE string_table.
    DATA mv_max_room TYPE f.
    DATA mv_length   TYPE f.
    DATA mo_scale    TYPE REF TO zabapdoc_cl_adoc_chart_scale.
    DATA mt_label    TYPE ty_t_label.
    DATA mv_mode     TYPE string.
    DATA ms_box      TYPE zabapdoc_if_adoc_chart_draw=>ty_s_box.

    METHODS fit_value.

    METHODS fit_bottom.

    METHODS fit_left.

    "! The labels of the ticks of a scale, along an axis of mv_length
    METHODS tick_labels
      IMPORTING
        scale         TYPE REF TO zabapdoc_cl_adoc_chart_scale
      RETURNING
        VALUE(result) TYPE ty_t_label.

    "! Two neighbouring labels overlap
    METHODS overlap
      IMPORTING
        labels        TYPE ty_t_label
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! The widest line of a label
    METHODS width
      IMPORTING
        !lines        TYPE string_table
      RETURNING
        VALUE(result) TYPE f.

    "! The height of a label of some lines, from the top of its capitals
    "! to its last baseline and a little below
    METHODS depth
      IMPORTING
        !count        TYPE i
      RETURNING
        VALUE(result) TYPE f.

    "! The lines of a category label wrapped to a width; shortened tells
    "! whether a part was cut off
    METHODS wrapped
      IMPORTING
        val       TYPE string
        width     TYPE f
        !lines    TYPE i
      EXPORTING
        result    TYPE string_table
        shortened TYPE abap_bool.

    "! The smallest room a shortened label may have
    METHODS min_width
      RETURNING
        VALUE(result) TYPE f.

    METHODS line_height
      RETURNING
        VALUE(result) TYPE f.

    METHODS cap
      RETURNING
        VALUE(result) TYPE f.

ENDCLASS.


CLASS zabapdoc_cl_adoc_chart_axis IMPLEMENTATION.

  METHOD value.

    CREATE OBJECT result.
    result->mv_side = side.
    result->mo_font = font.
    result->ms_format = format.
    result->mv_min = min.
    result->mv_max = max.
    result->mv_zero = zero.
    result->mo_scale = zabapdoc_cl_adoc_chart_scale=>linear( min  = min
                                                             max  = max
                                                             zero = zero ).

  ENDMETHOD.

  METHOD category.

    CREATE OBJECT result.
    result->mv_category = abap_true.
    result->mv_side = side.
    result->mo_font = font.
    result->mt_text = labels.
    result->mv_max_room = max_room.

  ENDMETHOD.

  METHOD line_height.

    result = mo_font->height( label_size ).

  ENDMETHOD.

  METHOD cap.

    result = label_size * zabapdoc_cl_adoc_chart_text=>cap_height.

  ENDMETHOD.

  METHOD depth.

    " the capitals of the first line, the lines after it, the descenders
    result = cap( ) + ( count - 1 ) * line_height( ) + label_size / 4.

  ENDMETHOD.

  METHOD min_width.

    result = 3 * label_size.

  ENDMETHOD.

  METHOD width.

    DATA lv_line LIKE LINE OF lines.
    LOOP AT lines INTO lv_line.
      result = nmax( val1 = result
                     val2 = mo_font->width( val  = lv_line
                                            size = label_size ) ).
    ENDLOOP.

  ENDMETHOD.

  METHOD wrapped.
    DATA temp2 TYPE xsdboolean.

    result = zabapdoc_cl_adoc_chart_text=>wrap( font  = mo_font
                                                val   = val
                                                width = width
                                                size  = label_size
                                                lines = lines ).
    temp2 = boolc( concat_lines_of( table = result
sep = ` ` ) <> condense( val ) ).
    shortened = temp2.

  ENDMETHOD.

  METHOD fit.

    mv_length = nmax( val1 = 0
                      val2 = length ).
    CLEAR mt_label.
    CLEAR mv_mode.
    IF mv_category = abap_false.
      fit_value( ).
    ELSEIF mv_side = side-bottom.
      fit_bottom( ).
    ELSE.
      fit_left( ).
    ENDIF.

  ENDMETHOD.

  METHOD fit_value.

    DATA lv_first TYPE i.

    " as many steps as the length has room for, at least two, fewer while
    " labels overlap - or while the decimals fixed by the caller write a tick
    " as another number (0.5 as 1)
    DATA temp52 TYPE i.
    DATA lv_count TYPE i.
    DATA lt_label LIKE mt_label.
    DATA ls_label LIKE LINE OF lt_label.
    temp52 = trunc( mv_length / step_length ).
    lv_count = nmax( val1 = 2
                           val2 = temp52 ).
    WHILE lv_count >= 1.
      mo_scale = zabapdoc_cl_adoc_chart_scale=>linear( min   = mv_min
                                                       max   = mv_max
                                                       count = lv_count
                                                       zero  = mv_zero ).
      mt_label = tick_labels( mo_scale ).
      IF overlap( mt_label ) = abap_false.
        IF ms_format-fixed = abap_false OR ms_format-decimals >=
            zabapdoc_cl_adoc_chart_format=>tick_decimals( mo_scale->step( ) ).
          RETURN.
        ELSEIF lv_first = 0.
          lv_first = lv_count.
        ENDIF.
      ENDIF.
      lv_count = lv_count - 1.
    ENDWHILE.
    " no step the decimals can write: the most steps that fit
    IF lv_first > 0.
      mo_scale = zabapdoc_cl_adoc_chart_scale=>linear( min   = mv_min
                                                       max   = mv_max
                                                       count = lv_first
                                                       zero  = mv_zero ).
      mt_label = tick_labels( mo_scale ).
      RETURN.
    ENDIF.
    " numbers too wide even for a single step: a label that overlaps the one
    " before it is left out, its grid line stays
    lt_label = mt_label.
    CLEAR mt_label.
    LOOP AT lt_label INTO ls_label.
      INSERT ls_label INTO TABLE mt_label.
      IF overlap( mt_label ) = abap_true.
        DELETE mt_label INDEX lines( mt_label ).
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD tick_labels.

    DATA lv_decimals TYPE i.
    DATA temp53 TYPE zabapdoc_cl_adoc_chart_scale=>ty_t_tick.
    DATA lv_tick LIKE LINE OF temp53.
      DATA temp54 TYPE ty_s_label.
      DATA ls_label LIKE temp54.
    lv_decimals = zabapdoc_cl_adoc_chart_format=>tick_decimals( scale->step( ) ).
    IF mv_side = side-bottom.
      scale->set_range( from = 0
                        to   = mv_length ).
    ELSE.
      scale->set_range( from = mv_length
                        to   = 0 ).
    ENDIF.
    temp53 = scale->ticks( ).
    LOOP AT temp53 INTO lv_tick.
      CLEAR temp54.
      temp54-index = sy-tabix.
      temp54-position = scale->position( lv_tick ).
      ls_label = temp54.
      INSERT zabapdoc_cl_adoc_chart_format=>number( val      = lv_tick
                                                    format   = ms_format
                                                    decimals = lv_decimals ) INTO TABLE ls_label-t_line.
      IF mv_side = side-bottom.
        ls_label-extent = width( ls_label-t_line ) / 2.
        ls_label-depth = depth( 1 ).
      ELSE.
        ls_label-extent = cap( ) / 2.
        ls_label-depth = width( ls_label-t_line ).
      ENDIF.
      INSERT ls_label INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD overlap.

    DATA lv_before TYPE f.

    DATA ls_label LIKE LINE OF labels.
          FIELD-SYMBOLS <temp55> LIKE LINE OF labels.
          DATA temp56 LIKE sy-tabix.
    LOOP AT labels INTO ls_label.
      IF sy-tabix > 1.
        IF mv_side = side-bottom.
          " side by side: a gap between the texts
          temp56 = sy-tabix.
          READ TABLE labels INDEX sy-tabix - 1 ASSIGNING <temp55>.
          sy-tabix = temp56.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          IF abs( ls_label-position - lv_before ) < ls_label-extent + width( <temp55>-t_line ) / 2 + gap.
            result = abap_true.
            RETURN.
          ENDIF.
        ELSEIF abs( ls_label-position - lv_before ) < line_height( ).
          " one above the other: a line each
          result = abap_true.
          RETURN.
        ENDIF.
      ENDIF.
      lv_before = ls_label-position.
    ENDLOOP.

  ENDMETHOD.

  METHOD fit_bottom.

    DATA lt_line      TYPE string_table.
    DATA lv_shortened TYPE abap_bool.
    DATA lv_any       TYPE abap_bool.

    " no category or no length: no label
    DATA lv_count TYPE i.
    DATA lv_band TYPE f.
    DATA lv_room TYPE f.
    DATA lv_text LIKE LINE OF mt_text.
        DATA temp57 TYPE string.
    DATA lv_every TYPE i.
      DATA lv_index LIKE sy-tabix.
        DATA temp58 TYPE string_table.
      DATA temp60 TYPE zabapdoc_cl_adoc_chart_axis=>ty_s_label.
    lv_count = lines( mt_text ).
    IF lv_count = 0 OR mv_length <= 0.
      RETURN.
    ENDIF.
    lv_band = mv_length / lv_count.
    lv_room = lv_band - gap.

    " every label on one line
    mv_mode = modes-full.
    LOOP AT mt_text INTO lv_text.
      IF mo_font->width( val  = lv_text
                         size = label_size ) > lv_room.
        mv_mode = modes-wrap.
        EXIT.
      ENDIF.
    ENDLOOP.

    " wrapped into two lines, nothing cut off
    IF mv_mode = modes-wrap.
      LOOP AT mt_text INTO lv_text.
        wrapped( EXPORTING val       = lv_text
                           width     = lv_room
                           lines     = 2
                 IMPORTING result    = lt_line
                           shortened = lv_shortened ).
        IF lv_shortened = abap_true.
          lv_any = abap_true.
          EXIT.
        ENDIF.
      ENDLOOP.
      IF lv_any = abap_true.
        IF lv_room >= min_width( ).
          temp57 = modes-short.
        ELSE.
          temp57 = modes-thin.
        ENDIF.
        mv_mode = temp57.
      ENDIF.
    ENDIF.

    " only every n-th label, with the room of n bands
    lv_every = 1.
    IF mv_mode = modes-thin.
      lv_every = ceil( ( min_width( ) + gap ) / lv_band ).
      lv_room = lv_every * lv_band - gap.
    ENDIF.

    LOOP AT mt_text INTO lv_text.
      lv_index = sy-tabix.
      IF ( lv_index - 1 ) MOD lv_every <> 0.
        CONTINUE.
      ENDIF.
      IF mv_mode = modes-full.
        CLEAR temp58.
        INSERT lv_text INTO TABLE temp58.
        lt_line = temp58.
      ELSE.
        wrapped( EXPORTING val    = lv_text
                           width  = lv_room
                           lines  = 2
                 IMPORTING result = lt_line ).
      ENDIF.
      CLEAR temp60.
      temp60-index = lv_index.
      temp60-position = ( lv_index - 1 ) * lv_band + lv_band / 2.
      temp60-t_line = lt_line.
      temp60-extent = width( lt_line ) / 2.
      temp60-depth = depth( lines( lt_line ) ).
      INSERT temp60 INTO TABLE mt_label.
    ENDLOOP.

  ENDMETHOD.

  METHOD fit_left.

    DATA lt_line      TYPE string_table.
    DATA lv_shortened TYPE abap_bool.

    " no category or no length: no label
    DATA lv_count TYPE i.
    DATA lv_band TYPE f.
    DATA temp61 TYPE f.
    DATA lv_room LIKE temp61.
    DATA lv_every TYPE i.
    DATA temp62 TYPE i.
    DATA lv_lines LIKE temp62.
    DATA temp63 TYPE string.
    DATA lv_text LIKE LINE OF mt_text.
      DATA lv_index LIKE sy-tabix.
        DATA temp64 TYPE string_table.
      DATA temp66 TYPE zabapdoc_cl_adoc_chart_axis=>ty_s_label.
    lv_count = lines( mt_text ).
    IF lv_count = 0 OR mv_length <= 0.
      RETURN.
    ENDIF.
    lv_band = mv_length / lv_count.
    IF mv_max_room > 0.
      temp61 = mv_max_room - gap.
    ELSE.
      temp61 = 0.
    ENDIF.
    lv_room = temp61.

    " a line per band at least; else every n-th band
    lv_every = 1.
    IF lv_band < line_height( ).
      lv_every = ceil( line_height( ) / lv_band ).
    ENDIF.
    IF lv_every = 1 AND lv_band >= 2 * line_height( ).
      temp62 = 2.
    ELSE.
      temp62 = 1.
    ENDIF.
    lv_lines = temp62.

    IF lv_every > 1.
      temp63 = modes-thin.
    ELSE.
      temp63 = modes-full.
    ENDIF.
    mv_mode = temp63.
    LOOP AT mt_text INTO lv_text.
      lv_index = sy-tabix.
      IF ( lv_index - 1 ) MOD lv_every <> 0.
        CONTINUE.
      ENDIF.
      IF lv_room <= 0 OR mo_font->width( val  = lv_text
                                         size = label_size ) <= lv_room.
        CLEAR temp64.
        INSERT lv_text INTO TABLE temp64.
        lt_line = temp64.
      ELSE.
        wrapped( EXPORTING val       = lv_text
                           width     = lv_room
                           lines     = lv_lines
                 IMPORTING result    = lt_line
                           shortened = lv_shortened ).
        IF mv_mode <> modes-thin.
          IF lv_shortened = abap_true.
            mv_mode = modes-short.
          ELSEIF mv_mode = modes-full.
            mv_mode = modes-wrap.
          ENDIF.
        ENDIF.
      ENDIF.
      CLEAR temp66.
      temp66-index = lv_index.
      temp66-position = ( lv_index - 1 ) * lv_band + lv_band / 2.
      temp66-t_line = lt_line.
      temp66-extent = ( lines( lt_line ) - 1 ) * line_height( ) / 2 + cap( ) / 2.
      temp66-depth = width( lt_line ).
      INSERT temp66 INTO TABLE mt_label.
    ENDLOOP.

  ENDMETHOD.

  METHOD room.

    DATA ls_label LIKE LINE OF mt_label.
    LOOP AT mt_label INTO ls_label.
      result = nmax( val1 = result
                     val2 = ls_label-depth ).
    ENDLOOP.
    IF result > 0.
      result = result + gap.
    ENDIF.

  ENDMETHOD.

  METHOD overhang_start.

    DATA ls_label LIKE LINE OF mt_label.
    LOOP AT mt_label INTO ls_label.
      result = nmax( val1 = result
                     val2 = ls_label-extent - ls_label-position ).
    ENDLOOP.

  ENDMETHOD.

  METHOD overhang_end.

    DATA ls_label LIKE LINE OF mt_label.
    LOOP AT mt_label INTO ls_label.
      result = nmax( val1 = result
                     val2 = ls_label-position + ls_label-extent - mv_length ).
    ENDLOOP.

  ENDMETHOD.

  METHOD place.

    ms_box = box.
    IF mv_category = abap_true.
      RETURN.
    ENDIF.
    IF mv_side = side-bottom.
      mo_scale->set_range( from = box-x
                           to   = box-x + box-width ).
    ELSE.
      mo_scale->set_range( from = box-y + box-height
                           to   = box-y ).
    ENDIF.

  ENDMETHOD.

  METHOD position.

    result = mo_scale->position( val ).

  ENDMETHOD.

  METHOD base.

    result = mo_scale->position( nmax( val1 = mo_scale->minimum( )
                                       val2 = nmin( val1 = 0
                                                    val2 = mo_scale->maximum( ) ) ) ).

  ENDMETHOD.

  METHOD bands.

    IF mv_side = side-bottom.
      result = zabapdoc_cl_adoc_chart_scale=>bands( count   = lines( mt_text )
                                                    from    = ms_box-x
                                                    to      = ms_box-x + ms_box-width
                                                    padding = padding ).
    ELSE.
      result = zabapdoc_cl_adoc_chart_scale=>bands( count   = lines( mt_text )
                                                    from    = ms_box-y
                                                    to      = ms_box-y + ms_box-height
                                                    padding = padding ).
    ENDIF.

  ENDMETHOD.

  METHOD ticks.

    IF mo_scale IS BOUND.
      result = mo_scale->ticks( ).
    ENDIF.

  ENDMETHOD.

  METHOD labels.

    result = mt_label.

  ENDMETHOD.

  METHOD mode.

    result = mv_mode.

  ENDMETHOD.

  METHOD draw.

    DATA temp67 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
    DATA ls_text LIKE temp67.
    DATA temp68 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
    DATA ls_grid LIKE temp68.
      DATA lv_base TYPE f.
      DATA temp69 TYPE zabapdoc_cl_adoc_chart_scale=>ty_t_tick.
      DATA lv_tick LIKE LINE OF temp69.
        DATA lv_at TYPE f.
    DATA ls_label LIKE LINE OF mt_label.
        DATA lv_x TYPE zabapdoc_if_adoc_chart_draw=>ty_s_box-x.
        DATA lv_y TYPE zabapdoc_if_adoc_chart_draw=>ty_s_box-y.
      DATA lv_line LIKE LINE OF ls_label-t_line.
    CLEAR temp67.
    temp67-fill = zabapdoc_cl_adoc_chart_color=>ink-text.
    temp67-font_size = label_size.
    ls_text = temp67.
    CLEAR temp68.
    temp68-stroke = zabapdoc_cl_adoc_chart_color=>ink-grid.
    ls_grid = temp68.

    " the grid lines of a value axis, but at its base
    IF mv_category = abap_false.
      lv_base = base( ).
      temp69 = mo_scale->ticks( ).
      LOOP AT temp69 INTO lv_tick.
        lv_at = position( lv_tick ).
        IF abs( lv_at - lv_base ) < 1.
          CONTINUE.
        ENDIF.
        IF mv_side = side-bottom.
          canvas->line( x1    = lv_at
                        y1    = ms_box-y
                        x2    = lv_at
                        y2    = ms_box-y + ms_box-height
                        style = ls_grid ).
        ELSE.
          canvas->line( x1    = ms_box-x
                        y1    = lv_at
                        x2    = ms_box-x + ms_box-width
                        y2    = lv_at
                        style = ls_grid ).
        ENDIF.
      ENDLOOP.
    ENDIF.

    " the labels
    LOOP AT mt_label INTO ls_label.
      IF mv_side = side-bottom.
        ls_text-anchor = zabapdoc_if_adoc_chart_draw=>anchor-middle.
        lv_x = ms_box-x + ls_label-position.
        lv_y = ms_box-y + ms_box-height + gap + cap( ).
      ELSE.
        ls_text-anchor = zabapdoc_if_adoc_chart_draw=>anchor-end.
        lv_x = ms_box-x - gap.
        " the lines centred on the position
        lv_y = ms_box-y + ls_label-position - ( lines( ls_label-t_line ) - 1 ) * line_height( ) / 2 + cap( ) / 2.
      ENDIF.
      LOOP AT ls_label-t_line INTO lv_line.
        canvas->text( x     = lv_x
                      y     = lv_y + ( sy-tabix - 1 ) * line_height( )
                      val   = lv_line
                      style = ls_text ).
      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.

  METHOD draw_base.
    DATA temp70 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
    DATA ls_axis LIKE temp70.
    DATA lv_base TYPE f.

    IF mv_category = abap_true.
      RETURN.
    ENDIF.
    CLEAR temp70.
    temp70-stroke = zabapdoc_cl_adoc_chart_color=>ink-axis.
    ls_axis = temp70.
    lv_base = base( ).
    IF mv_side = side-bottom.
      canvas->line( x1    = lv_base
                    y1    = ms_box-y
                    x2    = lv_base
                    y2    = ms_box-y + ms_box-height
                    style = ls_axis ).
    ELSE.
      canvas->line( x1    = ms_box-x
                    y1    = lv_base
                    x2    = ms_box-x + ms_box-width
                    y2    = lv_base
                    style = ls_axis ).
    ENDIF.

  ENDMETHOD.

ENDCLASS.
