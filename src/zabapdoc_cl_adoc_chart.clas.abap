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
           ty_steps TYPE STANDARD TABLE OF ty_step WITH DEFAULT KEY.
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
    TYPES ty_t_series TYPE STANDARD TABLE OF ty_s_series WITH DEFAULT KEY.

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

    TYPES ty_t_value TYPE STANDARD TABLE OF f WITH DEFAULT KEY.

    TYPES:
      "! A series as read from the table
      BEGIN OF ty_s_data_series,
        label   TYPE string,
        "! #RRGGBB
        color   TYPE string,
        "! a value per category
        t_value TYPE ty_t_value,
      END OF ty_s_data_series.
    TYPES ty_t_data_series TYPE STANDARD TABLE OF ty_s_data_series WITH DEFAULT KEY.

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

    DATA lo_svg TYPE REF TO zabapdoc_cl_adoc_chart_svg.
    CREATE OBJECT lo_svg TYPE zabapdoc_cl_adoc_chart_svg.
    draw( data   = data
          config = config
          canvas = lo_svg
          font   = font ).
    result = lo_svg->result( ).

  ENDMETHOD.

  METHOD draw.

    DATA lo_font TYPE REF TO zabapdoc_if_adoc_chart_font.

    DATA ls_config LIKE config.
    DATA ls_data TYPE zabapdoc_cl_adoc_chart=>ty_s_data.
    DATA temp159 TYPE f.
    DATA temp142 TYPE f.
    DATA temp103 TYPE string.
      DATA temp160 TYPE f.
      DATA temp143 TYPE f.
      DATA lo_layout TYPE REF TO zabapdoc_cl_adoc_chart_layout.
      DATA ls_area TYPE zabapdoc_if_adoc_chart_draw=>ty_s_box.
      DATA temp161 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
    ls_config = config.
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
      CREATE OBJECT lo_font TYPE zabapdoc_cl_adoc_chart_text.
    ENDIF.

    ls_data = read( data   = data
                          config = ls_config ).

    temp159 = ls_config-width.
    temp142 = ls_config-height.
    IF ls_config-description IS INITIAL.
      temp103 = describe( data = ls_data
config = ls_config ).
    ELSE.
      temp103 = ls_config-description.
    ENDIF.
    canvas->begin( width       = temp159
                   height      = temp142
                   title       = ls_config-title
                   description = temp103 ).

    IF ls_data-t_category IS INITIAL.
      " a chart without data says so
      temp160 = ls_config-width.
      temp143 = ls_config-height.
      lo_layout = zabapdoc_cl_adoc_chart_layout=>create( width  = temp160
                                                               height = temp143
                                                               font   = lo_font
                                                               title  = ls_config-title ).
      lo_layout->draw( canvas ).
      ls_area = lo_layout->area( ).
      CLEAR temp161.
      temp161-fill = zabapdoc_cl_adoc_chart_color=>ink-text.
      temp161-font_size = zabapdoc_cl_adoc_chart_axis=>label_size.
      temp161-anchor = zabapdoc_if_adoc_chart_draw=>anchor-middle.
      canvas->text( x     = ls_area-x + ls_area-width / 2
                    y     = ls_area-y + ls_area-height / 2
                    val   = `No data`
                    style = temp161 ).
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

    DATA temp162 TYPE string.
    DATA temp3 TYPE string.
        DATA temp144 TYPE string.
    DATA lv_count TYPE i.
      DATA temp163 TYPE string.
      FIELD-SYMBOLS <temp164> LIKE LINE OF data-t_category.
      DATA temp165 LIKE sy-tabix.
      FIELD-SYMBOLS <temp166> LIKE LINE OF data-t_category.
      DATA temp167 LIKE sy-tabix.
      FIELD-SYMBOLS <temp145> LIKE LINE OF data-t_category.
      DATA temp146 LIKE sy-tabix.
    DATA lv_shown TYPE i.
    DATA ls_series LIKE LINE OF data-t_series.
      DATA lv_value LIKE LINE OF ls_series-t_value.
    DATA lv_label TYPE string.
    DATA lv_low TYPE string.
    DATA lv_high TYPE string.
      DATA lv_decimals TYPE i.
    temp3 = to_upper( config-type ).
    CASE temp3.
      WHEN type-bar.
        IF config-stacked = abap_true AND config-horizontal = abap_true.
          temp144 = `Stacked horizontal bar chart`.
        ELSEIF config-stacked = abap_true.
          temp144 = `Stacked bar chart`.
        ELSEIF config-horizontal = abap_true.
          temp144 = `Horizontal bar chart`.
        ELSE.
          temp144 = `Bar chart`.
        ENDIF.
        temp162 = temp144.
      WHEN type-line.
        temp162 = `Line chart`.
      WHEN type-pie.
        temp162 = `Pie chart`.
      WHEN type-area.
        temp162 = `Area chart`.
      WHEN type-donut.
        temp162 = `Donut chart`.
      WHEN type-scatter.
        temp162 = `Scatter chart`.
      WHEN OTHERS.
        temp162 = `Chart`.
    ENDCASE.
    result = temp162.
    lv_count = lines( data-t_category ).
    IF lv_count = 0.
      result = |{ result } without data.|.
      RETURN.
    ENDIF.

    IF to_upper( config-type ) = type-scatter.
      " the positions are numbers: no first and last
      IF lv_count = 1.
        temp163 = `point`.
      ELSE.
        temp163 = `points`.
      ENDIF.
      result = |{ result }: { lv_count } { temp163 } per series|.
    ELSEIF lv_count = 1.
      temp165 = sy-tabix.
      READ TABLE data-t_category INDEX 1 ASSIGNING <temp164>.
      sy-tabix = temp165.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      result = |{ result }: 1 category ({ <temp164> })|.
    ELSE.
      temp167 = sy-tabix.
      READ TABLE data-t_category INDEX 1 ASSIGNING <temp166>.
      sy-tabix = temp167.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      temp146 = sy-tabix.
      READ TABLE data-t_category INDEX lv_count ASSIGNING <temp145>.
      sy-tabix = temp146.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      result = |{ result }: { lv_count } categories from { <temp166> } to { <temp145> }|.
    ENDIF.

    " the series and the range of their values; a pie shows the first series only
    lv_shown = lines( data-t_series ).
    IF lv_shown > 1 AND ( to_upper( config-type ) = type-pie OR to_upper( config-type ) = type-donut ).
      lv_shown = 1.
    ENDIF.
    LOOP AT data-t_series INTO ls_series TO lv_shown.
      INSERT ls_series-label INTO TABLE lt_label.
      LOOP AT ls_series-t_value INTO lv_value.
        IF lv_any = abap_false OR lv_value < lv_min.
          lv_min = lv_value.
        ENDIF.
        IF lv_any = abap_false OR lv_value > lv_max.
          lv_max = lv_value.
        ENDIF.
        lv_any = abap_true.
      ENDLOOP.
    ENDLOOP.
    lv_label = concat_lines_of( table = lt_label
                                      sep   = `, ` ).
    result = |{ result }, { lines( lt_label ) } series ({ lv_label })|.

    lv_low = zabapdoc_cl_adoc_chart_format=>number( val    = lv_min
                                                          format = config-format ).
    lv_high = zabapdoc_cl_adoc_chart_format=>number( val    = lv_max
                                                           format = config-format ).
    IF lv_low = lv_high AND lv_min <> lv_max AND config-format-fixed = abap_false.
      " two decimals write both alike: the decimals of a step as large as
      " their distance tell them apart
      lv_decimals = zabapdoc_cl_adoc_chart_format=>tick_decimals(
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
    DATA lv_color LIKE LINE OF config-t_color.
    DATA ls_series LIKE LINE OF config-t_series.
      DATA temp168 TYPE zabapdoc_cl_adoc_chart=>ty_s_data_series.
      DATA temp147 TYPE zabapdoc_cl_adoc_chart=>ty_s_data_series-label.
      DATA temp148 TYPE string.
        DATA temp169 LIKE LINE OF result-t_category.
        DATA temp170 TYPE string.
        DATA temp171 LIKE LINE OF result-t_category.
        DATA lv_series LIKE sy-tabix.
        DATA temp172 TYPE string.
            DATA lx_conversion TYPE REF TO cx_sy_conversion_error.
        FIELD-SYMBOLS <ls_series> TYPE zabapdoc_cl_adoc_chart=>ty_s_data_series.

    IF config-t_series IS INITIAL.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_chart_error
        EXPORTING
          val = `Chart: no series - name at least one value component in t_series`.
    ENDIF.

    LOOP AT config-t_color INTO lv_color.
      check_color( val = lv_color
                   of  = `the palette` ).
    ENDLOOP.

    LOOP AT config-t_series INTO ls_series.
      IF ls_series-color IS NOT INITIAL.
        check_color( val = ls_series-color
                     of  = |the series { ls_series-field }| ).
      ENDIF.
      CLEAR temp168.
      IF ls_series-label IS INITIAL.
        temp147 = ls_series-field.
      ELSE.
        temp147 = ls_series-label.
      ENDIF.
      temp168-label = temp147.
      IF ls_series-color IS INITIAL.
        temp148 = zabapdoc_cl_adoc_chart_color=>series( index = sy-tabix palette = config-t_color ).
      ELSE.
        temp148 = ls_series-color.
      ENDIF.
      temp168-color = to_upper( temp148 ).
      INSERT temp168 INTO TABLE result-t_series.
    ENDLOOP.

    LOOP AT data ASSIGNING <ls_row>.
      " counted, not sy-tabix: that is 0 for every row of a hashed table
      lv_row = lv_row + 1.

      IF config-category IS INITIAL.
        temp169 = |{ lv_row }|.
        INSERT temp169 INTO TABLE result-t_category.
      ELSE.
        UNASSIGN <lv_category>.
        temp170 = to_upper( config-category ).
ASSIGN COMPONENT temp170 OF STRUCTURE <ls_row> TO <lv_category>.
        IF <lv_category> IS NOT ASSIGNED.
          RAISE EXCEPTION TYPE zabapdoc_cx_adoc_chart_error
            EXPORTING
              val = |Chart: the rows have no component { config-category } for the category|.
        ENDIF.
        temp171 = |{ <lv_category> }|.
        INSERT temp171 INTO TABLE result-t_category.
      ENDIF.

      LOOP AT config-t_series INTO ls_series.
        lv_series = sy-tabix.
        UNASSIGN <lv_value>.
        temp172 = to_upper( ls_series-field ).
ASSIGN COMPONENT temp172 OF STRUCTURE <ls_row> TO <lv_value>.
        IF <lv_value> IS NOT ASSIGNED.
          RAISE EXCEPTION TYPE zabapdoc_cx_adoc_chart_error
            EXPORTING
              val = |Chart: the rows have no component { ls_series-field } for a series|.
        ENDIF.
        TRY.
            lv_value = <lv_value>.
          CATCH cx_sy_conversion_error INTO lx_conversion.
            RAISE EXCEPTION TYPE zabapdoc_cx_adoc_chart_error
              EXPORTING
                val      = |Chart: the value of { ls_series-field } in row { lv_row } is no number: { <lv_value> }|
                previous = lx_conversion.
        ENDTRY.
        READ TABLE result-t_series INDEX lv_series ASSIGNING <ls_series>.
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

    DATA lv_kind TYPE string.
    DATA temp173 TYPE string.
    DATA lv_accent LIKE temp173.
    DATA temp174 TYPE i.
    DATA lv_height LIKE temp174.
    DATA temp175 TYPE string.
    DATA lv_noun LIKE temp175.
    DATA temp176 TYPE f.
      FIELD-SYMBOLS <temp177> LIKE LINE OF steps.
      DATA temp178 LIKE sy-tabix.
      FIELD-SYMBOLS <temp179> LIKE LINE OF steps.
      DATA temp180 LIKE sy-tabix.
    DATA ls_step LIKE LINE OF steps.
      DATA temp181 TYPE f.
      DATA lv_value LIKE temp181.
    DATA lv_span TYPE f.
      DATA temp182 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
      DATA temp183 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
        DATA lv_index TYPE i.
        DATA temp184 TYPE f.
        DATA lv_amount LIKE temp184.
          DATA temp185 TYPE f.
          DATA lv_x TYPE f.
          DATA lv_y TYPE f.
            DATA temp186 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
            DATA temp187 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
          DATA lv_left TYPE f.
          DATA lv_width TYPE f.
          DATA temp188 TYPE f.
          DATA lv_top LIKE temp188.
          DATA temp189 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
          DATA temp190 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
          DATA temp149 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style-fill.
    lv_kind = to_upper( kind ).
    IF steps IS INITIAL OR lines( steps ) > 100 OR
       ( lv_kind <> `HORIZONTAL` AND lv_kind <> `WATERFALL` AND lv_kind <> `KPI` AND lv_kind <> `SPARKLINE` ).
      RETURN.
    ENDIF.

    CREATE OBJECT lo_svg.
    lo_canvas = lo_svg.
    IF to_upper( theme ) = `WINE`.
      temp173 = `#963742`.
    ELSE.
      temp173 = `#176657`.
    ENDIF.
    lv_accent = temp173.
    IF lv_kind = `KPI` OR lv_kind = `SPARKLINE`.
      temp174 = 120.
    ELSE.
      temp174 = lines( steps ) * 32 + 20.
    ENDIF.
    lv_height = temp174.
    IF lines( steps ) = 1.
      temp175 = `observation`.
    ELSE.
      temp175 = `observations`.
    ENDIF.
    lv_noun = temp175.
    temp176 = lv_height.
    lo_canvas->begin( width       = 640
                      height      = temp176
                      title       = lv_kind
                      description = |{ lines( steps ) } { lv_noun }| ).

    " the range, zero included but for the course of a sparkline
    IF lv_kind = `SPARKLINE`.
      temp178 = sy-tabix.
      READ TABLE steps INDEX 1 ASSIGNING <temp177>.
      sy-tabix = temp178.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_low = <temp177>-amount.
      temp180 = sy-tabix.
      READ TABLE steps INDEX 1 ASSIGNING <temp179>.
      sy-tabix = temp180.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_high = <temp179>-amount.
    ENDIF.
    LOOP AT steps INTO ls_step.
      lv_total = lv_total + ls_step-amount.
      IF lv_kind = `WATERFALL`.
        temp181 = lv_total.
      ELSE.
        temp181 = ls_step-amount.
      ENDIF.
      lv_value = temp181.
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
    lv_span = lv_high - lv_low.
    IF lv_span = 0.
      lv_span = 1.
    ENDIF.

    IF lv_kind = `KPI`.
      CLEAR temp182.
      temp182-fill = lv_accent.
      temp182-font_size = 16.
      lo_canvas->text( x     = 24
                       y     = 34
                       val   = `Total`
                       style = temp182 ).
      CLEAR temp183.
      temp183-fill = lv_accent.
      temp183-font_size = 30.
      temp183-bold = abap_true.
      lo_canvas->text( x     = 24
                       y     = 86
                       val   = |{ lv_total NUMBER = RAW }|
                       style = temp183 ).
    ELSE.
      CREATE OBJECT lo_font TYPE zabapdoc_cl_adoc_chart_text.
      LOOP AT steps INTO ls_step.
        lv_index = sy-tabix - 1.
        temp184 = ls_step-amount.
        lv_amount = temp184.
        IF lv_kind = `SPARKLINE`.
          temp185 = lv_index.
          lv_x = 10 + 620 * temp185 / nmax( val1 = 1
                                                             val2 = lines( steps ) - 1 ).
          lv_y = 110 - 100 * ( lv_amount - lv_low ) / lv_span.
          IF lv_index > 0.
            CLEAR temp186.
            temp186-stroke = lv_accent.
            temp186-stroke_width = 2.
            lo_canvas->line( x1    = lv_x_last
                             x2    = lv_x
                             y1    = lv_y_last
                             y2    = lv_y
                             style = temp186 ).
          ELSE.
            CLEAR temp187.
            temp187-fill = lv_accent.
            lo_canvas->rect( x      = lv_x
                             y      = lv_y
                             width  = 3
                             height = 3
                             style  = temp187 ).
          ENDIF.
          lv_x_last = lv_x.
          lv_y_last = lv_y.
        ELSE.
          lv_left = 164 + ( lv_offset - lv_low ) * 456 / lv_span.
          lv_width = abs( lv_amount ) * 456 / lv_span.
          IF lv_amount < 0.
            lv_left = lv_left - lv_width.
          ENDIF.
          temp188 = 10 + lv_index * 32.
          lv_top = temp188.
          " the label shortened to the room before the bars
          CLEAR temp189.
          temp189-fill = `#253447`.
          temp189-font_size = 12.
          lo_canvas->text( x     = 4
                           y     = lv_top + 16
                           val   = zabapdoc_cl_adoc_chart_text=>fit( font  = lo_font
                                                                     val   = ls_step-label
                                                                     width = 156
                                                                     size  = 12 )
                           style = temp189 ).
          CLEAR temp190.
          IF lv_amount < 0.
            temp149 = `#B86018`.
          ELSE.
            temp149 = lv_accent.
          ENDIF.
          temp190-fill = temp149.
          lo_canvas->rect( x      = lv_left
                           y      = lv_top
                           width  = lv_width
                           height = 22
                           style  = temp190 ).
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
