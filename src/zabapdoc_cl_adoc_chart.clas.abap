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
             label TYPE string,
             amount TYPE p LENGTH 12 DECIMALS 2,
           END OF ty_step,
           ty_steps TYPE STANDARD TABLE OF ty_step WITH DEFAULT KEY.
    "! Draw up to 100 observations as a compact report using a shared zero axis.
    CLASS-METHODS compact IMPORTING steps TYPE ty_steps kind TYPE string theme TYPE string DEFAULT `OCEAN`
      RETURNING VALUE(result) TYPE string.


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
    "!                                          that is no number
    CLASS-METHODS read
      IMPORTING
        data          TYPE ANY TABLE
        config        TYPE ty_s_config
      RETURNING
        VALUE(result) TYPE ty_s_data.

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
    DATA temp131 TYPE f.
    DATA temp113 TYPE f.
    DATA temp95 TYPE string.
      DATA temp132 TYPE f.
      DATA temp114 TYPE f.
      DATA lo_layout TYPE REF TO zabapdoc_cl_adoc_chart_layout.
      DATA ls_area TYPE zabapdoc_if_adoc_chart_draw=>ty_s_box.
      DATA temp133 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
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

    temp131 = ls_config-width.
    temp113 = ls_config-height.
    IF ls_config-description IS INITIAL.
      temp95 = describe( data = ls_data
config = ls_config ).
    ELSE.
      temp95 = ls_config-description.
    ENDIF.
    canvas->begin( width       = temp131
                   height      = temp113
                   title       = ls_config-title
                   description = temp95 ).

    IF ls_data-t_category IS INITIAL.
      " a chart without data says so
      temp132 = ls_config-width.
      temp114 = ls_config-height.
      lo_layout = zabapdoc_cl_adoc_chart_layout=>create( width  = temp132
                                                                height = temp114
                                                                font   = lo_font
                                                                title  = ls_config-title ).
      lo_layout->draw( canvas ).
      ls_area = lo_layout->area( ).
      CLEAR temp133.
      temp133-fill = zabapdoc_cl_adoc_chart_color=>ink-text.
      temp133-font_size = zabapdoc_cl_adoc_chart_axis=>label_size.
      temp133-anchor = zabapdoc_if_adoc_chart_draw=>anchor-middle.
      canvas->text( x     = ls_area-x + ls_area-width / 2
                    y     = ls_area-y + ls_area-height / 2
                    val   = `No data`
                    style = temp133 ).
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

    DATA lv_min TYPE f.
    DATA lv_max TYPE f.
    DATA lv_any TYPE abap_bool.

    DATA temp134 TYPE string.
    DATA temp3 TYPE string.
        DATA temp115 TYPE string.
    DATA lv_count TYPE i.
      DATA temp135 TYPE string.
      FIELD-SYMBOLS <temp136> LIKE LINE OF data-t_category.
      DATA temp137 LIKE sy-tabix.
      FIELD-SYMBOLS <temp138> LIKE LINE OF data-t_category.
      DATA temp139 LIKE sy-tabix.
      FIELD-SYMBOLS <temp116> LIKE LINE OF data-t_category.
      DATA temp117 LIKE sy-tabix.
    DATA temp140 TYPE string_table.
    DATA ls_series LIKE LINE OF data-t_series.
    DATA ls_values LIKE LINE OF data-t_series.
      DATA lv_value LIKE LINE OF ls_values-t_value.
    temp3 = to_upper( config-type ).
    CASE temp3.
      WHEN type-bar.
        IF config-stacked = abap_true AND config-horizontal = abap_true.
          temp115 = `Stacked horizontal bar chart`.
        ELSEIF config-stacked = abap_true.
          temp115 = `Stacked bar chart`.
        ELSEIF config-horizontal = abap_true.
          temp115 = `Horizontal bar chart`.
        ELSE.
          temp115 = `Bar chart`.
        ENDIF.
        temp134 = temp115.
      WHEN type-line.
        temp134 = `Line chart`.
      WHEN type-pie.
        temp134 = `Pie chart`.
      WHEN type-area.
        temp134 = `Area chart`.
      WHEN type-donut.
        temp134 = `Donut chart`.
      WHEN type-scatter.
        temp134 = `Scatter chart`.
      WHEN OTHERS.
        temp134 = `Chart`.
    ENDCASE.
    result = temp134.
    lv_count = lines( data-t_category ).
    IF lv_count = 0.
      result = |{ result } without data.|.
      RETURN.
    ENDIF.

    IF to_upper( config-type ) = type-scatter.
      " the positions are numbers: no first and last
      IF lv_count = 1.
        temp135 = `point`.
      ELSE.
        temp135 = `points`.
      ENDIF.
      result = |{ result }: { lv_count } { temp135 } per series|.
    ELSEIF lv_count = 1.
      temp137 = sy-tabix.
      READ TABLE data-t_category INDEX 1 ASSIGNING <temp136>.
      sy-tabix = temp137.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      result = |{ result }: 1 category ({ <temp136> })|.
    ELSE.
      temp139 = sy-tabix.
      READ TABLE data-t_category INDEX 1 ASSIGNING <temp138>.
      sy-tabix = temp139.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      temp117 = sy-tabix.
      READ TABLE data-t_category INDEX lv_count ASSIGNING <temp116>.
      sy-tabix = temp117.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      result = |{ result }: { lv_count } categories from { <temp138> } to { <temp116> }|.
    ENDIF.
    CLEAR temp140.
    LOOP AT data-t_series INTO ls_series.
      INSERT ls_series-label INTO TABLE temp140.
    ENDLOOP.
    result = |{ result }, { lines( data-t_series ) } series (|
          && concat_lines_of( table = temp140
                              sep   = `, ` ) && `)`.

    LOOP AT data-t_series INTO ls_values.
      LOOP AT ls_values-t_value INTO lv_value.
        IF lv_any = abap_false OR lv_value < lv_min.
          lv_min = lv_value.
        ENDIF.
        IF lv_any = abap_false OR lv_value > lv_max.
          lv_max = lv_value.
        ENDIF.
        lv_any = abap_true.
      ENDLOOP.
    ENDLOOP.
    result = |{ result }, values from { zabapdoc_cl_adoc_chart_format=>number( val    = lv_min
                                                                                 format = config-format )
             } to { zabapdoc_cl_adoc_chart_format=>number( val    = lv_max
                                                            format = config-format ) }.|.

  ENDMETHOD.

  METHOD read.

    FIELD-SYMBOLS <row>      TYPE any.
    FIELD-SYMBOLS <category> TYPE any.
    FIELD-SYMBOLS <value>    TYPE any.

    DATA lv_value TYPE f.
    DATA ls_series LIKE LINE OF config-t_series.
      DATA temp142 TYPE zabapdoc_cl_adoc_chart=>ty_s_data_series.
      DATA temp118 TYPE zabapdoc_cl_adoc_chart=>ty_s_data_series-label.
      DATA temp119 TYPE string.
      DATA lv_row LIKE sy-tabix.
        DATA temp143 LIKE LINE OF result-t_category.
        DATA temp144 TYPE string.
        DATA temp145 LIKE LINE OF result-t_category.
        DATA lv_series LIKE sy-tabix.
        DATA temp146 TYPE string.
            DATA lx_conversion TYPE REF TO cx_sy_conversion_error.
        FIELD-SYMBOLS <series> TYPE zabapdoc_cl_adoc_chart=>ty_s_data_series.

    IF config-t_series IS INITIAL.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_chart_error
        EXPORTING
          val = `Chart: no series - name at least one value component in t_series`.
    ENDIF.

    LOOP AT config-t_series INTO ls_series.
      CLEAR temp142.
      IF ls_series-label IS INITIAL.
        temp118 = ls_series-field.
      ELSE.
        temp118 = ls_series-label.
      ENDIF.
      temp142-label = temp118.
      IF ls_series-color IS INITIAL.
        temp119 = zabapdoc_cl_adoc_chart_color=>series( index = sy-tabix palette = config-t_color ).
      ELSE.
        temp119 = ls_series-color.
      ENDIF.
      temp142-color = to_upper( temp119 ).
      INSERT temp142 INTO TABLE result-t_series.
    ENDLOOP.

    LOOP AT data ASSIGNING <row>.
      lv_row = sy-tabix.

      IF config-category IS INITIAL.
        temp143 = |{ lv_row }|.
        INSERT temp143 INTO TABLE result-t_category.
      ELSE.
        UNASSIGN <category>.
        temp144 = to_upper( config-category ).
ASSIGN COMPONENT temp144 OF STRUCTURE <row> TO <category>.
        IF <category> IS NOT ASSIGNED.
          RAISE EXCEPTION TYPE zabapdoc_cx_adoc_chart_error
            EXPORTING
              val = |Chart: the rows have no component { config-category } for the category|.
        ENDIF.
        temp145 = |{ <category> }|.
        INSERT temp145 INTO TABLE result-t_category.
      ENDIF.

      LOOP AT config-t_series INTO ls_series.
        lv_series = sy-tabix.
        UNASSIGN <value>.
        temp146 = to_upper( ls_series-field ).
ASSIGN COMPONENT temp146 OF STRUCTURE <row> TO <value>.
        IF <value> IS NOT ASSIGNED.
          RAISE EXCEPTION TYPE zabapdoc_cx_adoc_chart_error
            EXPORTING
              val = |Chart: the rows have no component { ls_series-field } for a series|.
        ENDIF.
        TRY.
            lv_value = <value>.
          CATCH cx_sy_conversion_error INTO lx_conversion.
            RAISE EXCEPTION TYPE zabapdoc_cx_adoc_chart_error
              EXPORTING
                val      = |Chart: the value of { ls_series-field } in row { lv_row } is no number: { <value> }|
                previous = lx_conversion.
        ENDTRY.
        READ TABLE result-t_series INDEX lv_series ASSIGNING <series>.
        INSERT lv_value INTO TABLE <series>-t_value.
      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.


  METHOD compact.
    DATA writer TYPE REF TO zabapdoc_cl_adoc_chart_svg.
    DATA canvas TYPE REF TO zabapdoc_if_adoc_chart_draw.
    DATA temp147 TYPE string.
    DATA accent LIKE temp147.
    DATA temp148 TYPE i.
    DATA height LIKE temp148.
    DATA temp149 TYPE f.
    DATA total TYPE p LENGTH 16 DECIMALS 2.
    DATA low TYPE f.
    DATA high TYPE f.
    DATA step LIKE LINE OF steps.
      DATA temp150 TYPE f.
      DATA value LIKE temp150.
    DATA span TYPE f.
      DATA temp151 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
      DATA temp152 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
      DATA offset TYPE f.
      DATA last_x TYPE f.
      DATA last_y TYPE f.
        DATA idx TYPE i.
        DATA temp153 TYPE f.
        DATA amount LIKE temp153.
          DATA temp154 TYPE f.
          DATA px TYPE f.
          DATA py TYPE f.
            DATA temp155 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
            DATA temp156 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
          DATA left TYPE f.
          DATA w TYPE f.
          DATA temp157 TYPE f.
          DATA top LIKE temp157.
          DATA temp158 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
          DATA temp159 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
          DATA temp120 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style-fill.
    IF steps IS INITIAL OR lines( steps ) > 100 OR
       ( kind <> `HORIZONTAL` AND kind <> `WATERFALL` AND kind <> `KPI` AND kind <> `SPARKLINE` ).
      RETURN.
    ENDIF.
    CREATE OBJECT writer.
    canvas = writer.
    IF theme = `WINE`.
      temp147 = `#963742`.
    ELSE.
      temp147 = `#176657`.
    ENDIF.
    accent = temp147.
    IF kind = `KPI` OR kind = `SPARKLINE`.
      temp148 = 120.
    ELSE.
      temp148 = lines( steps ) * 32 + 20.
    ENDIF.
    height = temp148.
    temp149 = height.
    canvas->begin( width = 640 height = temp149 title = kind description = |{ lines( steps ) } observations| ).
    LOOP AT steps INTO step.
      total = total + step-amount.
      IF kind = `WATERFALL`.
        temp150 = total.
      ELSE.
        temp150 = step-amount.
      ENDIF.
      value = temp150.
      IF value < low.
        low = value.
      ENDIF.
      IF value > high.
        high = value.
      ENDIF.
    ENDLOOP.
    span = high - low.
    IF span = 0.
      span = 1.
    ENDIF.
    IF kind = `KPI`.
      CLEAR temp151.
      temp151-fill = accent.
      temp151-font_size = 16.
      canvas->text( x = 24 y = 34 val = `Total` style = temp151 ).
      CLEAR temp152.
      temp152-fill = accent.
      temp152-font_size = 30.
      temp152-bold = abap_true.
      canvas->text( x = 24 y = 86 val = |{ total NUMBER = RAW }| style = temp152 ).
    ELSE.
      LOOP AT steps INTO step.
        idx = sy-tabix - 1.
        temp153 = step-amount.
        amount = temp153.
        IF kind = `SPARKLINE`.
          temp154 = idx.
          px = 10 + 620 * temp154 / nmax( val1 = 1 val2 = lines( steps ) - 1 ).
          py = 110 - 100 * ( amount - low ) / span.
          IF idx > 0.
            CLEAR temp155.
            temp155-stroke = accent.
            temp155-stroke_width = 2.
            canvas->line( x1 = last_x x2 = px y1 = last_y y2 = py style = temp155 ).
          ELSE.
            CLEAR temp156.
            temp156-fill = accent.
            canvas->rect( x = px y = py width = 3 height = 3 style = temp156 ).
          ENDIF.
          last_x = px.
          last_y = py.
        ELSE.
          left = 164 + ( offset - low ) * 456 / span.
          w = abs( amount ) * 456 / span.
          IF amount < 0.
            left = left - w.
          ENDIF.
          temp157 = 10 + idx * 32.
          top = temp157.
          CLEAR temp158.
          temp158-fill = `#253447`.
          temp158-font_size = 12.
          canvas->text( x = 4 y = top + 16 val = substring( val = step-label len = nmin( val1 = strlen( step-label ) val2 = 16 ) )
            style = temp158 ).
          CLEAR temp159.
          IF amount < 0.
            temp120 = `#B86018`.
          ELSE.
            temp120 = accent.
          ENDIF.
          temp159-fill = temp120.
          canvas->rect( x = left y = top width = w height = 22
            style = temp159 ).
          IF kind = `WATERFALL`.
            offset = offset + amount.
          ENDIF.
        ENDIF.
      ENDLOOP.
    ENDIF.
    canvas->end( ).
    result = writer->result( ).
  ENDMETHOD.
ENDCLASS.
