"! <p class="shorttext synchronized">chart - demo</p>
"! Sample data and one chart of every type, to try the chart classes with:
"!
"!   DATA(lv_svg) = zabapdoc_cl_adoc_chart_demo=>chart( zabapdoc_cl_adoc_chart=>type-donut ).
"!
"! The data is made up. The configuration of each chart in chart( ) shows
"! how a chart of that type is asked for.
CLASS zabapdoc_cl_adoc_chart_demo DEFINITION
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
    TYPES ty_t_month TYPE STANDARD TABLE OF ty_s_month WITH DEFAULT KEY.

    TYPES:
      "! A share of a whole
      BEGIN OF ty_s_share,
        name  TYPE string,
        value TYPE p LENGTH 15 DECIMALS 2,
      END OF ty_s_share.
    TYPES ty_t_share TYPE STANDARD TABLE OF ty_s_share WITH DEFAULT KEY.

    TYPES:
      "! A measurement: a price and the units sold of two products at it
      BEGIN OF ty_s_point,
        price TYPE p LENGTH 15 DECIMALS 2,
        pumps TYPE i,
        valves TYPE i,
      END OF ty_s_point.
    TYPES ty_t_point TYPE STANDARD TABLE OF ty_s_point WITH DEFAULT KEY.

    TYPES:
      "! A chart of the demo
      BEGIN OF ty_s_chart,
        "! the type, one of zabapdoc_cl_adoc_chart=>type
        type TYPE string,
        "! the chart as SVG
        svg  TYPE string,
      END OF ty_s_chart.
    TYPES ty_t_chart TYPE STANDARD TABLE OF ty_s_chart WITH DEFAULT KEY.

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
    "! @parameter type | one of zabapdoc_cl_adoc_chart=>type
    "! @raising zabapdoc_cx_adoc_chart_error | a type the library does not know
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
        VALUE(result) TYPE zabapdoc_cl_adoc_chart=>ty_t_series.

ENDCLASS.


CLASS zabapdoc_cl_adoc_chart_demo IMPLEMENTATION.

  METHOD months.

    DATA temp1 TYPE zabapdoc_cl_adoc_chart_demo=>ty_t_month.
    DATA temp2 LIKE LINE OF temp1.
    CLEAR temp1.
    temp2-month = `January`.
    temp2-acme = '120.00'.
    temp2-example = '95.50'.
    temp2-sample = '40.00'.
    INSERT temp2 INTO TABLE temp1.
    temp2-month = `February`.
    temp2-acme = '132.50'.
    temp2-example = '101.00'.
    temp2-sample = '-12.50'.
    INSERT temp2 INTO TABLE temp1.
    temp2-month = `March`.
    temp2-acme = '141.00'.
    temp2-example = '98.25'.
    temp2-sample = '22.00'.
    INSERT temp2 INTO TABLE temp1.
    temp2-month = `April`.
    temp2-acme = '138.75'.
    temp2-example = '110.00'.
    temp2-sample = '35.50'.
    INSERT temp2 INTO TABLE temp1.
    temp2-month = `May`.
    temp2-acme = '150.00'.
    temp2-example = '118.50'.
    temp2-sample = '41.00'.
    INSERT temp2 INTO TABLE temp1.
    temp2-month = `June`.
    temp2-acme = '162.25'.
    temp2-example = '121.00'.
    temp2-sample = '48.75'.
    INSERT temp2 INTO TABLE temp1.
    result = temp1.

  ENDMETHOD.

  METHOD shares.

    DATA temp3 TYPE zabapdoc_cl_adoc_chart_demo=>ty_t_share.
    DATA temp4 LIKE LINE OF temp3.
    CLEAR temp3.
    temp4-name = `Personnel`.
    temp4-value = 4200.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `Material`.
    temp4-value = 3100.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `Energy`.
    temp4-value = 1250.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `Rent`.
    temp4-value = 980.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `Other`.
    temp4-value = 670.
    INSERT temp4 INTO TABLE temp3.
    result = temp3.

  ENDMETHOD.

  METHOD points.

    DATA temp5 TYPE zabapdoc_cl_adoc_chart_demo=>ty_t_point.
    DATA temp6 LIKE LINE OF temp5.
    CLEAR temp5.
    temp6-price = '9.90'.
    temp6-pumps = 520.
    temp6-valves = 410.
    INSERT temp6 INTO TABLE temp5.
    temp6-price = '12.50'.
    temp6-pumps = 455.
    temp6-valves = 380.
    INSERT temp6 INTO TABLE temp5.
    temp6-price = '15.00'.
    temp6-pumps = 390.
    temp6-valves = 350.
    INSERT temp6 INTO TABLE temp5.
    temp6-price = '19.90'.
    temp6-pumps = 300.
    temp6-valves = 310.
    INSERT temp6 INTO TABLE temp5.
    temp6-price = '24.50'.
    temp6-pumps = 240.
    temp6-valves = 270.
    INSERT temp6 INTO TABLE temp5.
    temp6-price = '29.90'.
    temp6-pumps = 180.
    temp6-valves = 245.
    INSERT temp6 INTO TABLE temp5.
    temp6-price = '34.50'.
    temp6-pumps = 120.
    temp6-valves = 200.
    INSERT temp6 INTO TABLE temp5.
    result = temp5.

  ENDMETHOD.

  METHOD companies.

    DATA temp7 TYPE zabapdoc_cl_adoc_chart=>ty_t_series.
    DATA temp8 LIKE LINE OF temp7.
    CLEAR temp7.
    temp8-field = `ACME`.
    temp8-label = `ACME GmbH`.
    INSERT temp8 INTO TABLE temp7.
    temp8-field = `EXAMPLE`.
    temp8-label = `Example AG`.
    INSERT temp8 INTO TABLE temp7.
    temp8-field = `SAMPLE`.
    temp8-label = `Sample Corp.`.
    INSERT temp8 INTO TABLE temp7.
    result = temp7.

  ENDMETHOD.

  METHOD chart.

    DATA temp9 TYPE zabapdoc_cl_adoc_chart=>ty_s_format.
    DATA ls_euro LIKE temp9.
    DATA temp16 TYPE string.
        DATA temp10 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
        DATA temp11 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
        DATA temp12 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
        DATA temp1 TYPE zabapdoc_cl_adoc_chart=>ty_t_series.
        DATA temp2 LIKE LINE OF temp1.
        DATA temp13 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
        DATA temp3 TYPE zabapdoc_cl_adoc_chart=>ty_t_series.
        DATA temp4 LIKE LINE OF temp3.
        DATA temp14 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
        DATA temp5 TYPE zabapdoc_cl_adoc_chart=>ty_t_series.
        DATA temp6 LIKE LINE OF temp5.
        DATA temp15 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
        DATA temp7 TYPE zabapdoc_cl_adoc_chart=>ty_t_series.
        DATA temp8 LIKE LINE OF temp7.
    CLEAR temp9.
    temp9-group = `.`.
    temp9-decimal = `,`.
    ls_euro = temp9.

    temp16 = to_upper( type ).
    CASE temp16.
      WHEN zabapdoc_cl_adoc_chart=>type-bar.
        CLEAR temp10.
        temp10-type = zabapdoc_cl_adoc_chart=>type-bar.
        temp10-category = `MONTH`.
        temp10-t_series = companies( ).
        temp10-title = `Revenue per month`.
        temp10-y_title = `EUR thousand`.
        temp10-format = ls_euro.
        result = zabapdoc_cl_adoc_chart=>svg( data   = months( )
                                               config = temp10 ).
      WHEN zabapdoc_cl_adoc_chart=>type-line.
        CLEAR temp11.
        temp11-type = zabapdoc_cl_adoc_chart=>type-line.
        temp11-category = `MONTH`.
        temp11-t_series = companies( ).
        temp11-title = `Revenue per month`.
        temp11-y_title = `EUR thousand`.
        temp11-format = ls_euro.
        result = zabapdoc_cl_adoc_chart=>svg( data   = months( )
                                               config = temp11 ).
      WHEN zabapdoc_cl_adoc_chart=>type-area.
        CLEAR temp12.
        temp12-type = zabapdoc_cl_adoc_chart=>type-area.
        temp12-stacked = abap_true.
        temp12-category = `MONTH`.
        CLEAR temp1.
        temp2-field = `ACME`.
        temp2-label = `ACME GmbH`.
        INSERT temp2 INTO TABLE temp1.
        temp2-field = `EXAMPLE`.
        temp2-label = `Example AG`.
        INSERT temp2 INTO TABLE temp1.
        temp12-t_series = temp1.
        temp12-title = `Revenue per month, two companies`.
        temp12-y_title = `EUR thousand`.
        temp12-format = ls_euro.
        result = zabapdoc_cl_adoc_chart=>svg(
                     data   = months( )
                     config = temp12 ).
      WHEN zabapdoc_cl_adoc_chart=>type-pie.
        CLEAR temp13.
        temp13-type = zabapdoc_cl_adoc_chart=>type-pie.
        temp13-category = `NAME`.
        CLEAR temp3.
        temp4-field = `VALUE`.
        temp4-label = `Costs`.
        INSERT temp4 INTO TABLE temp3.
        temp13-t_series = temp3.
        temp13-title = `Costs by type`.
        temp13-format = ls_euro.
        result = zabapdoc_cl_adoc_chart=>svg( data   = shares( )
                                               config = temp13 ).
      WHEN zabapdoc_cl_adoc_chart=>type-donut.
        CLEAR temp14.
        temp14-type = zabapdoc_cl_adoc_chart=>type-donut.
        temp14-category = `NAME`.
        CLEAR temp5.
        temp6-field = `VALUE`.
        temp6-label = `EUR thousand`.
        INSERT temp6 INTO TABLE temp5.
        temp14-t_series = temp5.
        temp14-title = `Costs by type`.
        temp14-format = ls_euro.
        result = zabapdoc_cl_adoc_chart=>svg( data   = shares( )
                                               config = temp14 ).
      WHEN zabapdoc_cl_adoc_chart=>type-scatter.
        CLEAR temp15.
        temp15-type = zabapdoc_cl_adoc_chart=>type-scatter.
        temp15-category = `PRICE`.
        CLEAR temp7.
        temp8-field = `PUMPS`.
        temp8-label = `Pumps`.
        INSERT temp8 INTO TABLE temp7.
        temp8-field = `VALVES`.
        temp8-label = `Valves`.
        INSERT temp8 INTO TABLE temp7.
        temp15-t_series = temp7.
        temp15-title = `Units sold by price`.
        temp15-x_title = `Price in EUR`.
        temp15-y_title = `Units`.
        temp15-format = ls_euro.
        result = zabapdoc_cl_adoc_chart=>svg( data   = points( )
                                               config = temp15 ).
      WHEN OTHERS.
        RAISE EXCEPTION TYPE zabapdoc_cx_adoc_chart_error
          EXPORTING
            val = |Chart: the demo has no chart of the type { type }|.
    ENDCASE.

  ENDMETHOD.

  METHOD charts.

    DATA temp16 TYPE string_table.
    DATA lt_type LIKE temp16.
    DATA lv_type LIKE LINE OF lt_type.
      DATA temp18 TYPE zabapdoc_cl_adoc_chart_demo=>ty_s_chart.
    CLEAR temp16.
    INSERT zabapdoc_cl_adoc_chart=>type-bar INTO TABLE temp16.
    INSERT zabapdoc_cl_adoc_chart=>type-line INTO TABLE temp16.
    INSERT zabapdoc_cl_adoc_chart=>type-area INTO TABLE temp16.
    INSERT zabapdoc_cl_adoc_chart=>type-pie INTO TABLE temp16.
    INSERT zabapdoc_cl_adoc_chart=>type-donut INTO TABLE temp16.
    INSERT zabapdoc_cl_adoc_chart=>type-scatter INTO TABLE temp16.
    lt_type = temp16.
    LOOP AT lt_type INTO lv_type.
      CLEAR temp18.
      temp18-type = lv_type.
      temp18-svg = chart( lv_type ).
      INSERT temp18 INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
