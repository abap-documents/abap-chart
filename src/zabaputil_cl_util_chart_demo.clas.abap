"! <p class="shorttext synchronized">chart - demo</p>
"! Sample data and one chart of every type, to try the chart classes with:
"!
"!   DATA(lv_svg) = zabaputil_cl_util_chart_demo=>chart( zabaputil_cl_util_chart=>type-donut ).
"!
"! The data is made up. The configuration of each chart in chart( ) shows
"! how a chart of that type is asked for.
CLASS zabaputil_cl_util_chart_demo DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    TYPES:
      "! Revenue of three companies in a month
      BEGIN OF ty_s_month,
        month   TYPE string,
        acme    TYPE p LENGTH 15 DECIMALS 2,
        example TYPE p LENGTH 15 DECIMALS 2,
        sample  TYPE p LENGTH 15 DECIMALS 2,
      END OF ty_s_month.
    TYPES ty_t_month TYPE STANDARD TABLE OF ty_s_month WITH EMPTY KEY.

    TYPES:
      "! A share of a whole
      BEGIN OF ty_s_share,
        name  TYPE string,
        value TYPE p LENGTH 15 DECIMALS 2,
      END OF ty_s_share.
    TYPES ty_t_share TYPE STANDARD TABLE OF ty_s_share WITH EMPTY KEY.

    TYPES:
      "! A measurement: a price and the units sold of two products at it
      BEGIN OF ty_s_point,
        price TYPE p LENGTH 15 DECIMALS 2,
        pumps TYPE i,
        valves TYPE i,
      END OF ty_s_point.
    TYPES ty_t_point TYPE STANDARD TABLE OF ty_s_point WITH EMPTY KEY.

    TYPES:
      "! A chart of the demo
      BEGIN OF ty_s_chart,
        "! the type, one of zabaputil_cl_util_chart=>type
        type TYPE string,
        "! the chart as SVG
        svg  TYPE string,
      END OF ty_s_chart.
    TYPES ty_t_chart TYPE STANDARD TABLE OF ty_s_chart WITH EMPTY KEY.

    "! Revenue of three companies over six months, one of them at a loss
    "! in one month
    CLASS-METHODS months
      RETURNING
        VALUE(result) TYPE ty_t_month.

    "! Costs by type: five shares
    CLASS-METHODS shares
      RETURNING
        VALUE(result) TYPE ty_t_share.

    "! Units sold of two products by price
    CLASS-METHODS points
      RETURNING
        VALUE(result) TYPE ty_t_point.

    "! The chart of a type, drawn from the sample data
    "! @parameter type | one of zabaputil_cl_util_chart=>type
    "! @raising zabaputil_cx_util_chart_error | a type the library does not know
    CLASS-METHODS chart
      IMPORTING
        !type         TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! One chart of every type
    CLASS-METHODS charts
      RETURNING
        VALUE(result) TYPE ty_t_chart.

  PROTECTED SECTION.

  PRIVATE SECTION.

    "! The three companies as series
    CLASS-METHODS companies
      RETURNING
        VALUE(result) TYPE zabaputil_cl_util_chart=>ty_t_series.

ENDCLASS.


CLASS zabaputil_cl_util_chart_demo IMPLEMENTATION.

  METHOD months.

    result = VALUE #( ( month = `January`  acme = '120.00' example = '95.50'  sample = '40.00' )
                      ( month = `February` acme = '132.50' example = '101.00' sample = '-12.50' )
                      ( month = `March`    acme = '141.00' example = '98.25'  sample = '22.00' )
                      ( month = `April`    acme = '138.75' example = '110.00' sample = '35.50' )
                      ( month = `May`      acme = '150.00' example = '118.50' sample = '41.00' )
                      ( month = `June`     acme = '162.25' example = '121.00' sample = '48.75' ) ).

  ENDMETHOD.

  METHOD shares.

    result = VALUE #( ( name = `Personnel` value = 4200 )
                      ( name = `Material`  value = 3100 )
                      ( name = `Energy`    value = 1250 )
                      ( name = `Rent`      value = 980 )
                      ( name = `Other`     value = 670 ) ).

  ENDMETHOD.

  METHOD points.

    result = VALUE #( ( price = '9.90'  pumps = 520 valves = 410 )
                      ( price = '12.50' pumps = 455 valves = 380 )
                      ( price = '15.00' pumps = 390 valves = 350 )
                      ( price = '19.90' pumps = 300 valves = 310 )
                      ( price = '24.50' pumps = 240 valves = 270 )
                      ( price = '29.90' pumps = 180 valves = 245 )
                      ( price = '34.50' pumps = 120 valves = 200 ) ).

  ENDMETHOD.

  METHOD companies.

    result = VALUE #( ( field = `ACME`    label = `ACME GmbH` )
                      ( field = `EXAMPLE` label = `Example AG` )
                      ( field = `SAMPLE`  label = `Sample Corp.` ) ).

  ENDMETHOD.

  METHOD chart.

    DATA(ls_euro) = VALUE zabaputil_cl_util_chart=>ty_s_format( group = `.` decimal = `,` ).

    CASE to_upper( type ).
      WHEN zabaputil_cl_util_chart=>type-bar.
        result = zabaputil_cl_util_chart=>svg( data   = months( )
                                               config = VALUE #( type     = zabaputil_cl_util_chart=>type-bar
                                                                 category = `MONTH`
                                                                 t_series = companies( )
                                                                 title    = `Revenue per month`
                                                                 y_title  = `EUR thousand`
                                                                 format   = ls_euro ) ).
      WHEN zabaputil_cl_util_chart=>type-line.
        result = zabaputil_cl_util_chart=>svg( data   = months( )
                                               config = VALUE #( type     = zabaputil_cl_util_chart=>type-line
                                                                 category = `MONTH`
                                                                 t_series = companies( )
                                                                 title    = `Revenue per month`
                                                                 y_title  = `EUR thousand`
                                                                 format   = ls_euro ) ).
      WHEN zabaputil_cl_util_chart=>type-area.
        result = zabaputil_cl_util_chart=>svg(
                     data   = months( )
                     config = VALUE #( type     = zabaputil_cl_util_chart=>type-area
                                       stacked  = abap_true
                                       category = `MONTH`
                                       t_series = VALUE #( ( field = `ACME` label = `ACME GmbH` )
                                                           ( field = `EXAMPLE` label = `Example AG` ) )
                                       title    = `Revenue per month, two companies`
                                       y_title  = `EUR thousand`
                                       format   = ls_euro ) ).
      WHEN zabaputil_cl_util_chart=>type-pie.
        result = zabaputil_cl_util_chart=>svg( data   = shares( )
                                               config = VALUE #( type     = zabaputil_cl_util_chart=>type-pie
                                                                 category = `NAME`
                                                                 t_series = VALUE #( ( field = `VALUE` label = `Costs` ) )
                                                                 title    = `Costs by type`
                                                                 format   = ls_euro ) ).
      WHEN zabaputil_cl_util_chart=>type-donut.
        result = zabaputil_cl_util_chart=>svg( data   = shares( )
                                               config = VALUE #( type     = zabaputil_cl_util_chart=>type-donut
                                                                 category = `NAME`
                                                                 t_series = VALUE #( ( field = `VALUE` label = `EUR thousand` ) )
                                                                 title    = `Costs by type`
                                                                 format   = ls_euro ) ).
      WHEN zabaputil_cl_util_chart=>type-scatter.
        result = zabaputil_cl_util_chart=>svg( data   = points( )
                                               config = VALUE #( type     = zabaputil_cl_util_chart=>type-scatter
                                                                 category = `PRICE`
                                                                 t_series = VALUE #( ( field = `PUMPS` label = `Pumps` )
                                                                                     ( field = `VALVES` label = `Valves` ) )
                                                                 title    = `Units sold by price`
                                                                 x_title  = `Price in EUR`
                                                                 y_title  = `Units`
                                                                 format   = ls_euro ) ).
      WHEN OTHERS.
        RAISE EXCEPTION TYPE zabaputil_cx_util_chart_error
          EXPORTING
            val = |Chart: the demo has no chart of the type { type }|.
    ENDCASE.

  ENDMETHOD.

  METHOD charts.

    DATA(lt_type) = VALUE string_table( ( zabaputil_cl_util_chart=>type-bar )
                                        ( zabaputil_cl_util_chart=>type-line )
                                        ( zabaputil_cl_util_chart=>type-area )
                                        ( zabaputil_cl_util_chart=>type-pie )
                                        ( zabaputil_cl_util_chart=>type-donut )
                                        ( zabaputil_cl_util_chart=>type-scatter ) ).
    LOOP AT lt_type INTO DATA(lv_type).
      INSERT VALUE #( type = lv_type
                      svg  = chart( lv_type ) ) INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
