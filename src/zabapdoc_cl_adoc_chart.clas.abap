"! <p class="shorttext synchronized">chart - charts as SVG</p>
"! Charts computed in plain ABAP: the data is an internal table, the
"! chart comes back as SVG.
"!
"!   DATA(lv_svg) = zabapdoc_cl_adoc_chart=>svg(
"!     data   = lt_revenue
"!     config = VALUE #( type     = zabapdoc_cl_adoc_chart=>type-bar
"!                       category = `QUARTER`
"!                       t_series = VALUE #( ( field = `ACME` label = `ACME GmbH` ) )
"!                       title    = `Revenue per quarter` ) ).
"!
"! draw( ) draws the same chart on any implementation of
"! zabapdoc_if_adoc_chart_draw; read( ) is what the charts see of the table.
CLASS zabapdoc_cl_adoc_chart DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    TYPES: BEGIN OF ty_step,
             label  TYPE string,
             amount TYPE p LENGTH 12 DECIMALS 2,
           END OF ty_step,
           ty_steps TYPE STANDARD TABLE OF ty_step WITH EMPTY KEY.
    "! Draw up to 100 observations as a compact report using a shared zero axis;
    "! a sparkline runs from the smallest to the largest amount. The report has
    "! no background, so that it can stand on a coloured card.
    "! @parameter steps  | the observations, 1 to 100
    "! @parameter kind   | HORIZONTAL, WATERFALL, KPI or SPARKLINE; case does not matter
    "! @parameter theme  | OCEAN or WINE; case does not matter
    "! @parameter result | the SVG; empty for another kind, no observation
    "!                     or more than 100
    CLASS-METHODS compact
      IMPORTING
        steps         TYPE ty_steps
        kind          TYPE string
        theme         TYPE string DEFAULT `OCEAN`
      RETURNING
        VALUE(result) TYPE string.

    "! The name of the package, for a caller that asks what is installed
    CONSTANTS product TYPE string VALUE `abap-chart`.

    TYPES:
      "! How a number is written - on an axis, in a label, in the legend
      BEGIN OF ty_s_format,
        "! the number of decimals when fixed is set, 0 to 9
        decimals TYPE i,
        "! always the decimals above; else an axis takes those its step
        "! needs, a value at most 2 without trailing zeros
        fixed    TYPE abap_bool,
        "! the decimal separator; empty: a dot
        decimal  TYPE string,
        "! the separator between thousands; empty: none
        group    TYPE string,
        "! before the number, after its sign: $
        prefix   TYPE string,
        "! after the number: ` EUR`, ` %`
        suffix   TYPE string,
      END OF ty_s_format.

    CONSTANTS:
      "! The chart types
      BEGIN OF type,
        "! bars; horizontal and stacked by the flags of the configuration
        bar     TYPE string VALUE `BAR`,
        "! a line per series
        line    TYPE string VALUE `LINE`,
        "! the first series as slices of a circle
        pie     TYPE string VALUE `PIE`,
        "! lines with the area below them filled; stacked by the flag
        area    TYPE string VALUE `AREA`,
        "! a pie with a hole and the total in it
        donut   TYPE string VALUE `DONUT`,
        "! points by two values: the category component is the number x
        scatter TYPE string VALUE `SCATTER`,
      END OF type.

    TYPES:
      "! A series of the chart: a value component of the table
      BEGIN OF ty_s_series,
        "! the name of the component, as in the table; case does not matter
        field TYPE string,
        "! its name in the legend; empty: the name of the component
        label TYPE string,
        "! its colour, #RRGGBB; empty: from the palette
        color TYPE string,
      END OF ty_s_series.
    TYPES ty_t_series TYPE STANDARD TABLE OF ty_s_series WITH EMPTY KEY.

    TYPES:
      "! What the chart is to show and how
      BEGIN OF ty_s_config,
        "! the chart type, one of the constants type
        type        TYPE string,
        "! the component that holds the category of a row; empty: the
        "! categories are the row numbers
        category    TYPE string,
        "! the series, one per value component, at least one
        t_series    TYPE ty_t_series,
        "! the title above the chart, and the title of the SVG
        title       TYPE string,
        "! what the chart shows, in words, for screen readers; empty: a
        "! description is written from the data
        description TYPE string,
        "! the title of the category axis - along the bottom, or on the
        "! left for horizontal bars
        x_title     TYPE string,
        "! the title of the value axis - on the left, or along the bottom
        "! for horizontal bars
        y_title     TYPE string,
        "! the width in pixels; 0: 640
        width       TYPE i,
        "! the height in pixels; 0: 400
        height      TYPE i,
        "! how numbers are written
        format      TYPE ty_s_format,
        "! the palette, #RRGGBB each; empty: the default palette
        t_color     TYPE string_table,
        "! no legend; by default a chart with more than one series, and a
        "! pie or donut, has one
        no_legend   TYPE abap_bool,
        "! bars from the left, categories one below the other
        horizontal  TYPE abap_bool,
        "! the series of a category on top of each other
        stacked     TYPE abap_bool,
        "! a donut: the hole, per cent of the radius, 1 to 95; 0: 55
        hole        TYPE i,
      END OF ty_s_config.

    TYPES ty_t_value TYPE STANDARD TABLE OF f WITH EMPTY KEY.

    TYPES:
      "! A series as read from the table
      BEGIN OF ty_s_data_series,
        label   TYPE string,
        "! #RRGGBB
        color   TYPE string,
        "! a value per category
        t_value TYPE ty_t_value,
      END OF ty_s_data_series.
    TYPES ty_t_data_series TYPE STANDARD TABLE OF ty_s_data_series WITH EMPTY KEY.

    TYPES:
      "! The table as a chart sees it
      BEGIN OF ty_s_data,
        "! a category per row, as text
        t_category TYPE string_table,
        "! the series, in the order of the configuration
        t_series   TYPE ty_t_data_series,
      END OF ty_s_data.

    "! The default width of a chart in pixels
    CONSTANTS default_width TYPE i VALUE 640.

    "! The default height of a chart in pixels
    CONSTANTS default_height TYPE i VALUE 400.

    "! The chart as SVG - only what abap-pdf reads, so that it can be placed
    "! in a PDF as it is
    "! @parameter data   | any internal table with a structured row
    "! @parameter config | what the chart shows and how
    "! @parameter font   | the text metrics; not bound: those of Helvetica
    "! @raising zabapdoc_cx_adoc_chart_error | see read( ); a type not
    "!                                          built; a negative value of
    "!                                          a pie or donut; a category
    "!                                          of a scatter chart that is
    "!                                          no number; a value of
    "!                                          10^21 or more in size
    CLASS-METHODS svg
      IMPORTING
        data          TYPE ANY TABLE
        config        TYPE ty_s_config
        font          TYPE REF TO zabapdoc_if_adoc_chart_font OPTIONAL
      RETURNING
        VALUE(result) TYPE string.

    "! Draws the chart on a canvas: begin( ), the chart, end( )
    "! @parameter data   | any internal table with a structured row
    "! @parameter config | what the chart shows and how
    "! @parameter canvas | where it is drawn
    "! @parameter font   | the text metrics; not bound: those of Helvetica
    "! @raising zabapdoc_cx_adoc_chart_error | see read( ); a type not
    "!                                          built; a negative value of
    "!                                          a pie or donut; a category
    "!                                          of a scatter chart that is
    "!                                          no number; a value of
    "!                                          10^21 or more in size
    CLASS-METHODS draw
      IMPORTING
        data   TYPE ANY TABLE
        config TYPE ty_s_config
        canvas TYPE REF TO zabapdoc_if_adoc_chart_draw
        font   TYPE REF TO zabapdoc_if_adoc_chart_font OPTIONAL.

    "! What a chart shows, in words - the description of the SVG when the
    "! configuration has none
    "! @parameter data   | the data, read
    "! @parameter config | the configuration
    CLASS-METHODS describe
      IMPORTING
        data          TYPE ty_s_data
        config        TYPE ty_s_config
      RETURNING
        VALUE(result) TYPE string.

    "! Reads an internal table: a category per row, the values of each
    "! series as numbers; the label and the colour of each series
    "! @parameter data   | any internal table with a structured row
    "! @parameter config | which component is the category and which are
    "!                     the series
    "! @raising zabapdoc_cx_adoc_chart_error | no series, a component the
    "!                                          row does not have, a value
    "!                                          that is no number, a colour
    "!                                          that is not #RRGGBB
    CLASS-METHODS read
      IMPORTING
        data          TYPE ANY TABLE
        config        TYPE ty_s_config
      RETURNING
        VALUE(result) TYPE ty_s_data.

  PRIVATE SECTION.

    "! Refuses a colour that is not #RRGGBB: it is written into the picture
    "! as it is
    "! @parameter val | the colour of the caller
    "! @parameter of  | whose it is, for the message
    "! @raising zabapdoc_cx_adoc_chart_error | not # and six hexadecimal digits
    CLASS-METHODS check_color
      IMPORTING
        val TYPE string
        of  TYPE string.

ENDCLASS.


CLASS zabapdoc_cl_adoc_chart IMPLEMENTATION.

  METHOD svg.

    DATA(lo_svg) = NEW zabapdoc_cl_adoc_chart_svg( ).
    draw( data   = data
          config = config
          canvas = lo_svg
          font   = font ).
    result = lo_svg->result( ).

  ENDMETHOD.

  METHOD draw.

    DATA lo_font TYPE REF TO zabapdoc_if_adoc_chart_font.

    DATA(ls_config) = config.
    ls_config-type = to_upper( ls_config-type ).
    IF ls_config-width <= 0.
      ls_config-width = default_width.
    ENDIF.
    IF ls_config-height <= 0.
      ls_config-height = default_height.
    ENDIF.
    IF ls_config-type IS INITIAL.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_chart_error
        EXPORTING
          val = `Chart: no type - set type to one of the constants type`.
    ENDIF.
    IF ls_config-type <> type-bar AND ls_config-type <> type-line AND ls_config-type <> type-pie
        AND ls_config-type <> type-area AND ls_config-type <> type-donut AND ls_config-type <> type-scatter.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_chart_error
        EXPORTING
          val = |Chart: the type { config-type } is not built|.
    ENDIF.
    lo_font = font.
    IF lo_font IS NOT BOUND.
      lo_font = NEW zabapdoc_cl_adoc_chart_text( ).
    ENDIF.

    DATA(ls_data) = read( data   = data
                          config = ls_config ).

    canvas->begin( width       = CONV f( ls_config-width )
                   height      = CONV f( ls_config-height )
                   title       = ls_config-title
                   description = COND #( WHEN ls_config-description IS INITIAL
                                         THEN describe( data   = ls_data
                                                        config = ls_config )
                                         ELSE ls_config-description ) ).

    IF ls_data-t_category IS INITIAL.
      " a chart without data says so
      DATA(lo_layout) = zabapdoc_cl_adoc_chart_layout=>create( width  = CONV f( ls_config-width )
                                                               height = CONV f( ls_config-height )
                                                               font   = lo_font
                                                               title  = ls_config-title ).
      lo_layout->draw( canvas ).
      DATA(ls_area) = lo_layout->area( ).
      canvas->text( x     = ls_area-x + ls_area-width / 2
                    y     = ls_area-y + ls_area-height / 2
                    val   = `No data`
                    style = VALUE #( fill      = zabapdoc_cl_adoc_chart_color=>ink-text
                                     font_size = zabapdoc_cl_adoc_chart_axis=>label_size
                                     anchor    = zabapdoc_if_adoc_chart_draw=>anchor-middle ) ).
    ELSEIF ls_config-type = type-scatter.
      zabapdoc_cl_adoc_chart_point=>draw( data   = ls_data
                                          config = ls_config
                                          canvas = canvas
                                          font   = lo_font ).
    ELSEIF ls_config-type = type-pie OR ls_config-type = type-donut.
      zabapdoc_cl_adoc_chart_pie=>draw( data   = ls_data
                                        config = ls_config
                                        canvas = canvas
                                        font   = lo_font ).
    ELSEIF ls_config-type = type-line OR ls_config-type = type-area.
      zabapdoc_cl_adoc_chart_line=>draw( data   = ls_data
                                         config = ls_config
                                         canvas = canvas
                                         font   = lo_font ).
    ELSE.
      zabapdoc_cl_adoc_chart_bar=>draw( data   = ls_data
                                        config = ls_config
                                        canvas = canvas
                                        font   = lo_font ).
    ENDIF.

    canvas->end( ).

  ENDMETHOD.

  METHOD describe.

    DATA lv_min   TYPE f.
    DATA lv_max   TYPE f.
    DATA lv_any   TYPE abap_bool.
    DATA lt_label TYPE string_table.

    result = SWITCH #( to_upper( config-type )
                       WHEN type-bar THEN COND #( WHEN config-stacked = abap_true AND config-horizontal = abap_true
                                                  THEN `Stacked horizontal bar chart`
                                                  WHEN config-stacked = abap_true
                                                  THEN `Stacked bar chart`
                                                  WHEN config-horizontal = abap_true
                                                  THEN `Horizontal bar chart`
                                                  ELSE `Bar chart` )
                       WHEN type-line THEN `Line chart`
                       WHEN type-pie THEN `Pie chart`
                       WHEN type-area THEN `Area chart`
                       WHEN type-donut THEN `Donut chart`
                       WHEN type-scatter THEN `Scatter chart`
                       ELSE `Chart` ).
    DATA(lv_count) = lines( data-t_category ).
    IF lv_count = 0.
      result = |{ result } without data.|.
      RETURN.
    ENDIF.

    IF to_upper( config-type ) = type-scatter.
      " the positions are numbers: no first and last
      result = |{ result }: { lv_count } { COND #( WHEN lv_count = 1 THEN `point` ELSE `points` ) } per series|.
    ELSEIF lv_count = 1.
      result = |{ result }: 1 category ({ data-t_category[ 1 ] })|.
    ELSE.
      result = |{ result }: { lv_count } categories from { data-t_category[ 1 ] } to { data-t_category[ lv_count ] }|.
    ENDIF.

    " the series and the range of their values; a pie shows the first series only
    DATA(lv_shown) = lines( data-t_series ).
    IF lv_shown > 1 AND ( to_upper( config-type ) = type-pie OR to_upper( config-type ) = type-donut ).
      lv_shown = 1.
    ENDIF.
    LOOP AT data-t_series INTO DATA(ls_series) TO lv_shown.
      INSERT ls_series-label INTO TABLE lt_label.
      LOOP AT ls_series-t_value INTO DATA(lv_value).
        IF lv_any = abap_false OR lv_value < lv_min.
          lv_min = lv_value.
        ENDIF.
        IF lv_any = abap_false OR lv_value > lv_max.
          lv_max = lv_value.
        ENDIF.
        lv_any = abap_true.
      ENDLOOP.
    ENDLOOP.
    DATA(lv_label) = concat_lines_of( table = lt_label
                                      sep   = `, ` ).
    result = |{ result }, { lines( lt_label ) } series ({ lv_label })|.

    DATA(lv_low) = zabapdoc_cl_adoc_chart_format=>number( val    = lv_min
                                                          format = config-format ).
    DATA(lv_high) = zabapdoc_cl_adoc_chart_format=>number( val    = lv_max
                                                           format = config-format ).
    IF lv_low = lv_high AND lv_min <> lv_max AND config-format-fixed = abap_false.
      " two decimals write both alike: the decimals of a step as large as
      " their distance tell them apart
      DATA(lv_decimals) = zabapdoc_cl_adoc_chart_format=>tick_decimals(
                              zabapdoc_cl_adoc_chart_scale=>linear( min   = lv_min
                                                                    max   = lv_max
                                                                    count = 1 )->step( ) ).
      lv_low = zabapdoc_cl_adoc_chart_format=>number( val      = lv_min
                                                      format   = config-format
                                                      decimals = lv_decimals ).
      lv_high = zabapdoc_cl_adoc_chart_format=>number( val      = lv_max
                                                       format   = config-format
                                                       decimals = lv_decimals ).
    ENDIF.
    result = |{ result }, values from { lv_low } to { lv_high }.|.

  ENDMETHOD.

  METHOD read.

    FIELD-SYMBOLS <ls_row>      TYPE any.
    FIELD-SYMBOLS <lv_category> TYPE any.
    FIELD-SYMBOLS <lv_value>    TYPE any.

    DATA lv_value TYPE f.
    DATA lv_row   TYPE i.

    IF config-t_series IS INITIAL.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_chart_error
        EXPORTING
          val = `Chart: no series - name at least one value component in t_series`.
    ENDIF.

    LOOP AT config-t_color INTO DATA(lv_color).
      check_color( val = lv_color
                   of  = `the palette` ).
    ENDLOOP.

    LOOP AT config-t_series INTO DATA(ls_series).
      IF ls_series-color IS NOT INITIAL.
        check_color( val = ls_series-color
                     of  = |the series { ls_series-field }| ).
      ENDIF.
      INSERT VALUE #( label = COND #( WHEN ls_series-label IS INITIAL THEN ls_series-field ELSE ls_series-label )
                      color = to_upper( COND #( WHEN ls_series-color IS INITIAL
                                                THEN zabapdoc_cl_adoc_chart_color=>series( index   = sy-tabix
                                                                                           palette = config-t_color )
                                                ELSE ls_series-color ) ) ) INTO TABLE result-t_series.
    ENDLOOP.

    LOOP AT data ASSIGNING <ls_row>.
      " counted, not sy-tabix: that is 0 for every row of a hashed table
      lv_row = lv_row + 1.

      IF config-category IS INITIAL.
        INSERT |{ lv_row }| INTO TABLE result-t_category.
      ELSE.
        UNASSIGN <lv_category>.
        ASSIGN COMPONENT to_upper( config-category ) OF STRUCTURE <ls_row> TO <lv_category>.
        IF <lv_category> IS NOT ASSIGNED.
          RAISE EXCEPTION TYPE zabapdoc_cx_adoc_chart_error
            EXPORTING
              val = |Chart: the rows have no component { config-category } for the category|.
        ENDIF.
        INSERT |{ <lv_category> }| INTO TABLE result-t_category.
      ENDIF.

      LOOP AT config-t_series INTO ls_series.
        DATA(lv_series) = sy-tabix.
        UNASSIGN <lv_value>.
        ASSIGN COMPONENT to_upper( ls_series-field ) OF STRUCTURE <ls_row> TO <lv_value>.
        IF <lv_value> IS NOT ASSIGNED.
          RAISE EXCEPTION TYPE zabapdoc_cx_adoc_chart_error
            EXPORTING
              val = |Chart: the rows have no component { ls_series-field } for a series|.
        ENDIF.
        TRY.
            lv_value = <lv_value>.
          CATCH cx_sy_conversion_error INTO DATA(lx_conversion).
            RAISE EXCEPTION TYPE zabapdoc_cx_adoc_chart_error
              EXPORTING
                val      = |Chart: the value of { ls_series-field } in row { lv_row } is no number: { <lv_value> }|
                previous = lx_conversion.
        ENDTRY.
        ASSIGN result-t_series[ lv_series ] TO FIELD-SYMBOL(<ls_series>).
        INSERT lv_value INTO TABLE <ls_series>-t_value.
      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.

  METHOD check_color.

    IF strlen( val ) <> 7 OR substring( val = val
                                        len = 1 ) <> `#`
        OR to_upper( val ) CN `#0123456789ABCDEF`.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_chart_error
        EXPORTING
          val = |Chart: the colour { val } of { of } is not #RRGGBB|.
    ENDIF.

  ENDMETHOD.

  METHOD compact.

    DATA lo_svg    TYPE REF TO zabapdoc_cl_adoc_chart_svg.
    DATA lo_canvas TYPE REF TO zabapdoc_if_adoc_chart_draw.
    DATA lo_font   TYPE REF TO zabapdoc_if_adoc_chart_font.
    DATA lv_total  TYPE p LENGTH 16 DECIMALS 2.
    DATA lv_low    TYPE f.
    DATA lv_high   TYPE f.
    DATA lv_offset TYPE f.
    DATA lv_x_last TYPE f.
    DATA lv_y_last TYPE f.

    DATA(lv_kind) = to_upper( kind ).
    IF steps IS INITIAL OR lines( steps ) > 100 OR
       ( lv_kind <> `HORIZONTAL` AND lv_kind <> `WATERFALL` AND lv_kind <> `KPI` AND lv_kind <> `SPARKLINE` ).
      RETURN.
    ENDIF.

    lo_svg = NEW #( ).
    lo_canvas = lo_svg.
    DATA(lv_accent) = COND string( WHEN to_upper( theme ) = `WINE` THEN `#963742` ELSE `#176657` ).
    DATA(lv_height) = COND i( WHEN lv_kind = `KPI` OR lv_kind = `SPARKLINE` THEN 120 ELSE lines( steps ) * 32 + 20 ).
    DATA(lv_noun) = COND string( WHEN lines( steps ) = 1 THEN `observation` ELSE `observations` ).
    lo_canvas->begin( width       = 640
                      height      = CONV #( lv_height )
                      title       = lv_kind
                      description = |{ lines( steps ) } { lv_noun }| ).

    " the range, zero included but for the course of a sparkline
    IF lv_kind = `SPARKLINE`.
      lv_low = steps[ 1 ]-amount.
      lv_high = steps[ 1 ]-amount.
    ENDIF.
    LOOP AT steps INTO DATA(ls_step).
      lv_total = lv_total + ls_step-amount.
      DATA(lv_value) = COND f( WHEN lv_kind = `WATERFALL` THEN lv_total ELSE ls_step-amount ).
      IF lv_value < lv_low.
        lv_low = lv_value.
      ENDIF.
      IF lv_value > lv_high.
        lv_high = lv_value.
      ENDIF.
    ENDLOOP.
    IF lv_low = lv_high.
      " amounts all alike: a line at the top, at zero or below it at the foot
      lv_low = nmin( val1 = lv_low
                     val2 = 0 ).
      lv_high = nmax( val1 = lv_high
                      val2 = 0 ).
    ENDIF.
    DATA(lv_span) = lv_high - lv_low.
    IF lv_span = 0.
      lv_span = 1.
    ENDIF.

    IF lv_kind = `KPI`.
      lo_canvas->text( x     = 24
                       y     = 34
                       val   = `Total`
                       style = VALUE #( fill = lv_accent font_size = 16 ) ).
      lo_canvas->text( x     = 24
                       y     = 86
                       val   = |{ lv_total NUMBER = RAW }|
                       style = VALUE #( fill = lv_accent font_size = 30 bold = abap_true ) ).
    ELSE.
      lo_font = NEW zabapdoc_cl_adoc_chart_text( ).
      LOOP AT steps INTO ls_step.
        DATA(lv_index) = sy-tabix - 1.
        DATA(lv_amount) = CONV f( ls_step-amount ).
        IF lv_kind = `SPARKLINE`.
          DATA(lv_x) = 10 + 620 * CONV f( lv_index ) / nmax( val1 = 1
                                                             val2 = lines( steps ) - 1 ).
          DATA(lv_y) = 110 - 100 * ( lv_amount - lv_low ) / lv_span.
          IF lv_index > 0.
            lo_canvas->line( x1    = lv_x_last
                             x2    = lv_x
                             y1    = lv_y_last
                             y2    = lv_y
                             style = VALUE #( stroke = lv_accent stroke_width = 2 ) ).
          ELSE.
            lo_canvas->rect( x      = lv_x
                             y      = lv_y
                             width  = 3
                             height = 3
                             style  = VALUE #( fill = lv_accent ) ).
          ENDIF.
          lv_x_last = lv_x.
          lv_y_last = lv_y.
        ELSE.
          DATA(lv_left) = 164 + ( lv_offset - lv_low ) * 456 / lv_span.
          DATA(lv_width) = abs( lv_amount ) * 456 / lv_span.
          IF lv_amount < 0.
            lv_left = lv_left - lv_width.
          ENDIF.
          DATA(lv_top) = CONV f( 10 + lv_index * 32 ).
          " the label shortened to the room before the bars
          lo_canvas->text( x     = 4
                           y     = lv_top + 16
                           val   = zabapdoc_cl_adoc_chart_text=>fit( font  = lo_font
                                                                     val   = ls_step-label
                                                                     width = 156
                                                                     size  = 12 )
                           style = VALUE #( fill = `#253447` font_size = 12 ) ).
          lo_canvas->rect( x      = lv_left
                           y      = lv_top
                           width  = lv_width
                           height = 22
                           style  = VALUE #( fill = COND #( WHEN lv_amount < 0 THEN `#B86018` ELSE lv_accent ) ) ).
          IF lv_kind = `WATERFALL`.
            lv_offset = lv_offset + lv_amount.
          ENDIF.
        ENDIF.
      ENDLOOP.
    ENDIF.

    lo_canvas->end( ).
    result = lo_svg->result( ).

  ENDMETHOD.

ENDCLASS.
