"! <p class="shorttext synchronized">chart - charts as SVG</p>
"! The facade of the chart classes: the types of the configuration and of
"! the data, and read( ), which reads an internal table into categories
"! and series. svg( ) and draw( ) follow with the first chart.
CLASS zabaputil_cl_util_chart DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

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
        "! lines with the area below them filled (phase 4)
        area    TYPE string VALUE `AREA`,
        "! a pie with a hole (phase 4)
        donut   TYPE string VALUE `DONUT`,
        "! points by two values (phase 4)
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
        "! the title of the category axis
        x_title     TYPE string,
        "! the title of the value axis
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
        "! pie, has one
        no_legend   TYPE abap_bool,
        "! bars from the left, categories one below the other
        horizontal  TYPE abap_bool,
        "! the series of a category on top of each other
        stacked     TYPE abap_bool,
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

    "! Reads an internal table: a category per row, the values of each
    "! series as numbers; the label and the colour of each series
    "! @parameter data   | any internal table with a structured row
    "! @parameter config | which component is the category and which are
    "!                     the series
    "! @raising zabaputil_cx_util_chart_error | no series, a component the
    "!                                          row does not have, a value
    "!                                          that is no number
    CLASS-METHODS read
      IMPORTING
        data          TYPE ANY TABLE
        config        TYPE ty_s_config
      RETURNING
        VALUE(result) TYPE ty_s_data.

ENDCLASS.


CLASS zabaputil_cl_util_chart IMPLEMENTATION.

  METHOD read.

    FIELD-SYMBOLS <row>      TYPE any.
    FIELD-SYMBOLS <category> TYPE any.
    FIELD-SYMBOLS <value>    TYPE any.

    DATA lv_value TYPE f.

    IF config-t_series IS INITIAL.
      RAISE EXCEPTION TYPE zabaputil_cx_util_chart_error
        EXPORTING
          val = `Chart: no series - name at least one value component in t_series`.
    ENDIF.

    LOOP AT config-t_series INTO DATA(ls_series).
      INSERT VALUE #( label = COND #( WHEN ls_series-label IS INITIAL THEN ls_series-field ELSE ls_series-label )
                      color = to_upper( COND #( WHEN ls_series-color IS INITIAL
                                                THEN zabaputil_cl_util_chart_color=>series( index   = sy-tabix
                                                                                            palette = config-t_color )
                                                ELSE ls_series-color ) ) ) INTO TABLE result-t_series.
    ENDLOOP.

    LOOP AT data ASSIGNING <row>.
      DATA(lv_row) = sy-tabix.

      IF config-category IS INITIAL.
        INSERT |{ lv_row }| INTO TABLE result-t_category.
      ELSE.
        UNASSIGN <category>.
        ASSIGN COMPONENT to_upper( config-category ) OF STRUCTURE <row> TO <category>.
        IF <category> IS NOT ASSIGNED.
          RAISE EXCEPTION TYPE zabaputil_cx_util_chart_error
            EXPORTING
              val = |Chart: the rows have no component { config-category } for the category|.
        ENDIF.
        INSERT |{ <category> }| INTO TABLE result-t_category.
      ENDIF.

      LOOP AT config-t_series INTO ls_series.
        DATA(lv_series) = sy-tabix.
        UNASSIGN <value>.
        ASSIGN COMPONENT to_upper( ls_series-field ) OF STRUCTURE <row> TO <value>.
        IF <value> IS NOT ASSIGNED.
          RAISE EXCEPTION TYPE zabaputil_cx_util_chart_error
            EXPORTING
              val = |Chart: the rows have no component { ls_series-field } for a series|.
        ENDIF.
        TRY.
            lv_value = <value>.
          CATCH cx_sy_conversion_error INTO DATA(lx_conversion).
            RAISE EXCEPTION TYPE zabaputil_cx_util_chart_error
              EXPORTING
                val      = |Chart: the value of { ls_series-field } in row { lv_row } is no number: { <value> }|
                previous = lx_conversion.
        ENDTRY.
        ASSIGN result-t_series[ lv_series ] TO FIELD-SYMBOL(<series>).
        INSERT lv_value INTO TABLE <series>-t_value.
      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
