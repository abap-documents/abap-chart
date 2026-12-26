"! The sample charts: one place for the unit tests, which compare their SVG
"! with the files of test/svg/, and for the scripts, which write and
"! render them (.github/scripts/chart-samples.mjs)
CLASS ltcl_samples DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PUBLIC SECTION.

    TYPES:
      BEGIN OF ty_s_revenue,
        quarter TYPE string,
        acme    TYPE p LENGTH 15 DECIMALS 2,
        example TYPE p LENGTH 15 DECIMALS 2,
        sample  TYPE p LENGTH 15 DECIMALS 2,
      END OF ty_s_revenue.
    TYPES ty_t_revenue TYPE STANDARD TABLE OF ty_s_revenue WITH DEFAULT KEY.

    TYPES:
      BEGIN OF ty_s_profit,
        month   TYPE string,
        acme    TYPE p LENGTH 15 DECIMALS 2,
        example TYPE p LENGTH 15 DECIMALS 2,
      END OF ty_s_profit.
    TYPES ty_t_profit TYPE STANDARD TABLE OF ty_s_profit WITH DEFAULT KEY.

    TYPES:
      BEGIN OF ty_s_region,
        region  TYPE string,
        acme    TYPE p LENGTH 15 DECIMALS 2,
        example TYPE p LENGTH 15 DECIMALS 2,
        sample  TYPE p LENGTH 15 DECIMALS 2,
      END OF ty_s_region.
    TYPES ty_t_region TYPE STANDARD TABLE OF ty_s_region WITH DEFAULT KEY.

    TYPES:
      BEGIN OF ty_s_orders,
        month TYPE string,
        north TYPE i,
        south TYPE i,
        east  TYPE i,
        west  TYPE i,
      END OF ty_s_orders.
    TYPES ty_t_orders TYPE STANDARD TABLE OF ty_s_orders WITH DEFAULT KEY.

    TYPES:
      BEGIN OF ty_s_share,
        name  TYPE string,
        value TYPE p LENGTH 15 DECIMALS 2,
      END OF ty_s_share.
    TYPES ty_t_share TYPE STANDARD TABLE OF ty_s_share WITH DEFAULT KEY.

    TYPES:
      BEGIN OF ty_s_measure,
        x     TYPE p LENGTH 15 DECIMALS 2,
        one   TYPE p LENGTH 15 DECIMALS 2,
        two   TYPE p LENGTH 15 DECIMALS 2,
        three TYPE p LENGTH 15 DECIMALS 2,
      END OF ty_s_measure.
    TYPES ty_t_measure TYPE STANDARD TABLE OF ty_s_measure WITH DEFAULT KEY.

    TYPES:
      BEGIN OF ty_s_product,
        product TYPE string,
        units   TYPE i,
      END OF ty_s_product.
    TYPES ty_t_product TYPE STANDARD TABLE OF ty_s_product WITH DEFAULT KEY.

    "! The names of the samples - the names of their files, without .svg
    CLASS-METHODS names
      RETURNING
        VALUE(result) TYPE string_table.

    "! The SVG of a sample, as the classes write it now
    CLASS-METHODS svg
      IMPORTING
        name          TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! The SVG of a sample as test/svg/ holds it
    CLASS-METHODS expected
      IMPORTING
        name          TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! Revenue of three companies per quarter
    CLASS-METHODS revenue
      RETURNING
        VALUE(result) TYPE ty_t_revenue.

    "! Profit of two companies per month, some months at a loss
    CLASS-METHODS profit
      RETURNING
        VALUE(result) TYPE ty_t_profit.

    "! Revenue of three companies in five regions with long names
    CLASS-METHODS regions
      RETURNING
        VALUE(result) TYPE ty_t_region.

    "! Orders per month in four regions
    CLASS-METHODS orders
      RETURNING
        VALUE(result) TYPE ty_t_orders.

    "! Units sold of twelve products with long names
    CLASS-METHODS products
      RETURNING
        VALUE(result) TYPE ty_t_product.

    "! The example of README.md, as it stands there
    CLASS-METHODS readme
      RETURNING
        VALUE(result) TYPE string.

    "! The series of the revenue
    CLASS-METHODS companies
      RETURNING
        VALUE(result) TYPE zabapdoc_cl_adoc_chart=>ty_t_series.

  PRIVATE SECTION.
    METHODS all FOR TESTING.

ENDCLASS.


CLASS ltcl_samples IMPLEMENTATION.

  METHOD names.

    DATA temp1 TYPE string_table.
    CLEAR temp1.
    INSERT `bar-one-series` INTO TABLE temp1.
    INSERT `bar-three-series` INTO TABLE temp1.
    INSERT `bar-negative` INTO TABLE temp1.
    INSERT `bar-long-labels` INTO TABLE temp1.
    INSERT `bar-empty` INTO TABLE temp1.
    INSERT `bar-stacked` INTO TABLE temp1.
    INSERT `bar-stacked-negative` INTO TABLE temp1.
    INSERT `bar-horizontal` INTO TABLE temp1.
    INSERT `bar-horizontal-grouped` INTO TABLE temp1.
    INSERT `bar-horizontal-stacked` INTO TABLE temp1.
    INSERT `line-one-series` INTO TABLE temp1.
    INSERT `line-four-series` INTO TABLE temp1.
    INSERT `line-negative` INTO TABLE temp1.
    INSERT `line-single` INTO TABLE temp1.
    INSERT `pie-three` INTO TABLE temp1.
    INSERT `pie-eight` INTO TABLE temp1.
    INSERT `pie-whole` INTO TABLE temp1.
    INSERT `pie-small` INTO TABLE temp1.
    INSERT `readme` INTO TABLE temp1.
    INSERT `bar-small` INTO TABLE temp1.
    INSERT `line-sixty-days` INTO TABLE temp1.
    INSERT `area-one-series` INTO TABLE temp1.
    INSERT `area-stacked` INTO TABLE temp1.
    INSERT `area-negative` INTO TABLE temp1.
    INSERT `donut-three` INTO TABLE temp1.
    INSERT `donut-eight` INTO TABLE temp1.
    INSERT `scatter-one-series` INTO TABLE temp1.
    INSERT `scatter-three-series` INTO TABLE temp1.
    INSERT `scatter-negative` INTO TABLE temp1.
    INSERT `demo-bar` INTO TABLE temp1.
    INSERT `demo-line` INTO TABLE temp1.
    INSERT `demo-area` INTO TABLE temp1.
    INSERT `demo-pie` INTO TABLE temp1.
    INSERT `demo-donut` INTO TABLE temp1.
    INSERT `demo-scatter` INTO TABLE temp1.
    result = temp1.

  ENDMETHOD.

  METHOD revenue.

    DATA temp3 TYPE ltcl_samples=>ty_t_revenue.
    DATA temp4 LIKE LINE OF temp3.
    CLEAR temp3.
    temp4-quarter = `Q1`.
    temp4-acme = '1200.50'.
    temp4-example = '980.00'.
    temp4-sample = '640.00'.
    INSERT temp4 INTO TABLE temp3.
    temp4-quarter = `Q2`.
    temp4-acme = '1430.00'.
    temp4-example = '1105.25'.
    temp4-sample = '720.50'.
    INSERT temp4 INTO TABLE temp3.
    temp4-quarter = `Q3`.
    temp4-acme = '1310.75'.
    temp4-example = '1240.00'.
    temp4-sample = '690.00'.
    INSERT temp4 INTO TABLE temp3.
    temp4-quarter = `Q4`.
    temp4-acme = '1625.00'.
    temp4-example = '1390.50'.
    temp4-sample = '810.25'.
    INSERT temp4 INTO TABLE temp3.
    result = temp3.

  ENDMETHOD.

  METHOD profit.

    DATA temp5 TYPE ltcl_samples=>ty_t_profit.
    DATA temp6 LIKE LINE OF temp5.
    CLEAR temp5.
    temp6-month = `January`.
    temp6-acme = '120.00'.
    temp6-example = '90.00'.
    INSERT temp6 INTO TABLE temp5.
    temp6-month = `February`.
    temp6-acme = '-45.00'.
    temp6-example = '30.00'.
    INSERT temp6 INTO TABLE temp5.
    temp6-month = `March`.
    temp6-acme = '80.00'.
    temp6-example = '-60.00'.
    INSERT temp6 INTO TABLE temp5.
    temp6-month = `April`.
    temp6-acme = '-110.00'.
    temp6-example = '-20.00'.
    INSERT temp6 INTO TABLE temp5.
    temp6-month = `May`.
    temp6-acme = '60.00'.
    temp6-example = '110.00'.
    INSERT temp6 INTO TABLE temp5.
    temp6-month = `June`.
    temp6-acme = '150.00'.
    temp6-example = '95.00'.
    INSERT temp6 INTO TABLE temp5.
    result = temp5.

  ENDMETHOD.

  METHOD regions.

    DATA temp7 TYPE ltcl_samples=>ty_t_region.
    DATA temp8 LIKE LINE OF temp7.
    CLEAR temp7.
    temp8-region = `Northern Europe and the Baltic states`.
    temp8-acme = 420.
    temp8-example = 310.
    temp8-sample = 150.
    INSERT temp8 INTO TABLE temp7.
    temp8-region = `Central Europe`.
    temp8-acme = 610.
    temp8-example = 450.
    temp8-sample = 220.
    INSERT temp8 INTO TABLE temp7.
    temp8-region = `Southern Europe, Mediterranean coast and islands`.
    temp8-acme = 380.
    temp8-example = 290.
    temp8-sample = 260.
    INSERT temp8 INTO TABLE temp7.
    temp8-region = `Western Europe`.
    temp8-acme = 520.
    temp8-example = 480.
    temp8-sample = 190.
    INSERT temp8 INTO TABLE temp7.
    temp8-region = `Eastern Europe`.
    temp8-acme = 290.
    temp8-example = 240.
    temp8-sample = 120.
    INSERT temp8 INTO TABLE temp7.
    result = temp7.

  ENDMETHOD.

  METHOD orders.

    DATA temp9 TYPE ltcl_samples=>ty_t_orders.
    DATA temp10 LIKE LINE OF temp9.
    CLEAR temp9.
    temp10-month = `Jan`.
    temp10-north = 120.
    temp10-south = 90.
    temp10-east = 60.
    temp10-west = 150.
    INSERT temp10 INTO TABLE temp9.
    temp10-month = `Feb`.
    temp10-north = 135.
    temp10-south = 95.
    temp10-east = 72.
    temp10-west = 140.
    INSERT temp10 INTO TABLE temp9.
    temp10-month = `Mar`.
    temp10-north = 150.
    temp10-south = 110.
    temp10-east = 70.
    temp10-west = 145.
    INSERT temp10 INTO TABLE temp9.
    temp10-month = `Apr`.
    temp10-north = 148.
    temp10-south = 125.
    temp10-east = 85.
    temp10-west = 138.
    INSERT temp10 INTO TABLE temp9.
    temp10-month = `May`.
    temp10-north = 160.
    temp10-south = 130.
    temp10-east = 90.
    temp10-west = 150.
    INSERT temp10 INTO TABLE temp9.
    temp10-month = `Jun`.
    temp10-north = 172.
    temp10-south = 128.
    temp10-east = 100.
    temp10-west = 155.
    INSERT temp10 INTO TABLE temp9.
    temp10-month = `Jul`.
    temp10-north = 168.
    temp10-south = 140.
    temp10-east = 110.
    temp10-west = 150.
    INSERT temp10 INTO TABLE temp9.
    temp10-month = `Aug`.
    temp10-north = 180.
    temp10-south = 150.
    temp10-east = 105.
    temp10-west = 160.
    INSERT temp10 INTO TABLE temp9.
    temp10-month = `Sep`.
    temp10-north = 175.
    temp10-south = 145.
    temp10-east = 120.
    temp10-west = 165.
    INSERT temp10 INTO TABLE temp9.
    temp10-month = `Oct`.
    temp10-north = 190.
    temp10-south = 160.
    temp10-east = 118.
    temp10-west = 158.
    INSERT temp10 INTO TABLE temp9.
    temp10-month = `Nov`.
    temp10-north = 205.
    temp10-south = 158.
    temp10-east = 130.
    temp10-west = 170.
    INSERT temp10 INTO TABLE temp9.
    temp10-month = `Dec`.
    temp10-north = 220.
    temp10-south = 170.
    temp10-east = 140.
    temp10-west = 175.
    INSERT temp10 INTO TABLE temp9.
    result = temp9.

  ENDMETHOD.

  METHOD products.

    DATA temp11 TYPE ltcl_samples=>ty_t_product.
    DATA temp12 LIKE LINE OF temp11.
    CLEAR temp11.
    temp12-product = `Centrifugal pump CP-100 stainless`.
    temp12-units = 340.
    INSERT temp12 INTO TABLE temp11.
    temp12-product = `Submersible pump SP-20`.
    temp12-units = 125.
    INSERT temp12 INTO TABLE temp11.
    temp12-product = `Valve block VB-7 with sensor`.
    temp12-units = 210.
    INSERT temp12 INTO TABLE temp11.
    temp12-product = `Pressure gauge PG-1`.
    temp12-units = 480.
    INSERT temp12 INTO TABLE temp11.
    temp12-product = `Flow meter FM-300 digital`.
    temp12-units = 95.
    INSERT temp12 INTO TABLE temp11.
    temp12-product = `Pipe fitting set, 24 parts`.
    temp12-units = 620.
    INSERT temp12 INTO TABLE temp11.
    temp12-product = `Control unit CU-5 with display`.
    temp12-units = 150.
    INSERT temp12 INTO TABLE temp11.
    temp12-product = `Seal kit SK-12`.
    temp12-units = 710.
    INSERT temp12 INTO TABLE temp11.
    temp12-product = `Filter cartridge FC-80 fine`.
    temp12-units = 390.
    INSERT temp12 INTO TABLE temp11.
    temp12-product = `Motor M-1.5 kW three-phase`.
    temp12-units = 60.
    INSERT temp12 INTO TABLE temp11.
    temp12-product = `Mounting bracket MB-2`.
    temp12-units = 275.
    INSERT temp12 INTO TABLE temp11.
    temp12-product = `Service contract, one year`.
    temp12-units = 45.
    INSERT temp12 INTO TABLE temp11.
    result = temp11.

  ENDMETHOD.

  METHOD readme.

    TYPES: BEGIN OF ty_s_revenue,
             quarter TYPE string,
             acme    TYPE p LENGTH 15 DECIMALS 2,
             example TYPE p LENGTH 15 DECIMALS 2,
           END OF ty_s_revenue.
    DATA lt_revenue TYPE STANDARD TABLE OF ty_s_revenue WITH DEFAULT KEY.

    DATA temp13 LIKE lt_revenue.
    DATA temp14 LIKE LINE OF temp13.
    DATA temp15 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
    DATA temp1 TYPE zabapdoc_cl_adoc_chart=>ty_t_series.
    DATA temp2 LIKE LINE OF temp1.
    DATA lv_svg TYPE string.
    CLEAR temp13.
    temp14-quarter = `Q1`.
    temp14-acme = `1200.50`.
    temp14-example = `980.00`.
    INSERT temp14 INTO TABLE temp13.
    temp14-quarter = `Q2`.
    temp14-acme = `1430.00`.
    temp14-example = `1105.25`.
    INSERT temp14 INTO TABLE temp13.
    temp14-quarter = `Q3`.
    temp14-acme = `1310.75`.
    temp14-example = `1240.00`.
    INSERT temp14 INTO TABLE temp13.
    temp14-quarter = `Q4`.
    temp14-acme = `1625.00`.
    temp14-example = `1390.50`.
    INSERT temp14 INTO TABLE temp13.
    lt_revenue = temp13.

    " grouped bars, one series per company
    CLEAR temp15.
    temp15-type = zabapdoc_cl_adoc_chart=>type-bar.
    temp15-category = `QUARTER`.
    CLEAR temp1.
    temp2-field = `ACME`.
    temp2-label = `ACME GmbH`.
    INSERT temp2 INTO TABLE temp1.
    temp2-field = `EXAMPLE`.
    temp2-label = `Example AG`.
    INSERT temp2 INTO TABLE temp1.
    temp15-t_series = temp1.
    temp15-title = `Revenue per quarter`.
    temp15-y_title = `EUR`.
    CLEAR temp15-format.
    temp15-format-group = `.`.
    temp15-format-decimal = `,`.
    lv_svg = zabapdoc_cl_adoc_chart=>svg(
      data   = lt_revenue
      config = temp15 ).

    result = lv_svg.

  ENDMETHOD.

  METHOD companies.

    DATA temp16 TYPE zabapdoc_cl_adoc_chart=>ty_t_series.
    DATA temp17 LIKE LINE OF temp16.
    CLEAR temp16.
    temp17-field = `ACME`.
    temp17-label = `ACME GmbH`.
    INSERT temp17 INTO TABLE temp16.
    temp17-field = `EXAMPLE`.
    temp17-label = `Example AG`.
    INSERT temp17 INTO TABLE temp16.
    temp17-field = `SAMPLE`.
    temp17-label = `Sample Corp.`.
    INSERT temp17 INTO TABLE temp16.
    result = temp16.

  ENDMETHOD.

  METHOD svg.

    DATA lt_revenue TYPE ty_t_revenue.

    DATA temp18 TYPE zabapdoc_cl_adoc_chart=>ty_s_format.
    DATA ls_euro LIKE temp18.
        DATA temp19 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
        DATA temp3 TYPE zabapdoc_cl_adoc_chart=>ty_t_series.
        DATA temp4 LIKE LINE OF temp3.
        DATA temp20 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
        DATA temp21 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
        DATA temp5 TYPE zabapdoc_cl_adoc_chart=>ty_t_series.
        DATA temp6 LIKE LINE OF temp5.
        DATA temp22 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
        DATA temp7 TYPE zabapdoc_cl_adoc_chart=>ty_t_series.
        DATA temp8 LIKE LINE OF temp7.
        DATA temp23 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
        DATA temp24 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
        DATA temp9 TYPE zabapdoc_cl_adoc_chart=>ty_t_series.
        DATA temp10 LIKE LINE OF temp9.
        DATA temp25 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
        DATA temp11 TYPE zabapdoc_cl_adoc_chart=>ty_t_series.
        DATA temp12 LIKE LINE OF temp11.
        DATA temp26 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
        DATA temp27 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
        DATA temp28 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
        DATA temp13 TYPE zabapdoc_cl_adoc_chart=>ty_t_series.
        DATA temp14 LIKE LINE OF temp13.
        DATA temp29 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
        DATA temp15 TYPE zabapdoc_cl_adoc_chart=>ty_t_series.
        DATA temp16 LIKE LINE OF temp15.
        DATA temp30 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
        DATA temp17 TYPE zabapdoc_cl_adoc_chart=>ty_t_series.
        DATA temp32 LIKE LINE OF temp17.
        DATA lt_quarter TYPE ltcl_samples=>ty_t_revenue.
        DATA temp31 TYPE ty_t_revenue.
        FIELD-SYMBOLS <temp33> LIKE LINE OF lt_quarter.
        DATA temp59 LIKE sy-tabix.
        DATA lt_first LIKE temp31.
        DATA temp33 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
        DATA temp34 TYPE ty_t_share.
        DATA temp35 LIKE LINE OF temp34.
        DATA temp60 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
        DATA temp1 TYPE zabapdoc_cl_adoc_chart=>ty_t_series.
        DATA temp2 LIKE LINE OF temp1.
        DATA temp36 TYPE ty_t_share.
        DATA temp37 LIKE LINE OF temp36.
        DATA temp61 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
        DATA temp77 TYPE zabapdoc_cl_adoc_chart=>ty_t_series.
        DATA temp78 LIKE LINE OF temp77.
        DATA temp38 TYPE ty_t_share.
        DATA temp39 LIKE LINE OF temp38.
        DATA temp62 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
        DATA temp79 TYPE zabapdoc_cl_adoc_chart=>ty_t_series.
        DATA temp80 LIKE LINE OF temp79.
        DATA temp40 TYPE ty_t_share.
        DATA temp41 LIKE LINE OF temp40.
        DATA temp63 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
        DATA temp81 TYPE zabapdoc_cl_adoc_chart=>ty_t_series.
        DATA temp82 LIKE LINE OF temp81.
        DATA temp42 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
        DATA lt_days TYPE ty_t_orders.
          DATA temp43 TYPE ltcl_samples=>ty_s_orders.
        DATA temp44 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
        DATA temp64 TYPE zabapdoc_cl_adoc_chart=>ty_t_series.
        DATA temp65 LIKE LINE OF temp64.
        DATA temp45 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
        DATA temp66 TYPE zabapdoc_cl_adoc_chart=>ty_t_series.
        DATA temp67 LIKE LINE OF temp66.
        DATA temp46 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
        DATA temp68 TYPE zabapdoc_cl_adoc_chart=>ty_t_series.
        DATA temp69 LIKE LINE OF temp68.
        DATA temp47 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
        DATA temp70 TYPE zabapdoc_cl_adoc_chart=>ty_t_series.
        DATA temp71 LIKE LINE OF temp70.
        DATA temp48 TYPE ty_t_share.
        DATA temp49 LIKE LINE OF temp48.
        DATA temp72 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
        DATA temp83 TYPE zabapdoc_cl_adoc_chart=>ty_t_series.
        DATA temp84 LIKE LINE OF temp83.
        DATA temp50 TYPE ty_t_share.
        DATA temp51 LIKE LINE OF temp50.
        DATA temp73 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
        DATA temp85 TYPE zabapdoc_cl_adoc_chart=>ty_t_series.
        DATA temp86 LIKE LINE OF temp85.
        DATA temp52 TYPE ty_t_measure.
        DATA temp53 LIKE LINE OF temp52.
        DATA temp74 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
        DATA temp87 TYPE zabapdoc_cl_adoc_chart=>ty_t_series.
        DATA temp88 LIKE LINE OF temp87.
        DATA temp54 TYPE ty_t_measure.
        DATA temp55 LIKE LINE OF temp54.
        DATA temp75 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
        DATA temp89 TYPE zabapdoc_cl_adoc_chart=>ty_t_series.
        DATA temp90 LIKE LINE OF temp89.
        DATA temp56 TYPE ty_t_measure.
        DATA temp57 LIKE LINE OF temp56.
        DATA temp76 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
        DATA temp91 TYPE zabapdoc_cl_adoc_chart=>ty_t_series.
        DATA temp92 LIKE LINE OF temp91.
        DATA temp58 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
    CLEAR temp18.
    temp18-group = `.`.
    temp18-decimal = `,`.
    ls_euro = temp18.

    CASE name.
      WHEN `bar-one-series`.
        CLEAR temp19.
        temp19-type = zabapdoc_cl_adoc_chart=>type-bar.
        temp19-category = `QUARTER`.
        CLEAR temp3.
        temp4-field = `ACME`.
        temp4-label = `ACME GmbH`.
        INSERT temp4 INTO TABLE temp3.
        temp19-t_series = temp3.
        temp19-title = `Revenue of ACME GmbH per quarter`.
        temp19-y_title = `EUR`.
        temp19-format = ls_euro.
        result = zabapdoc_cl_adoc_chart=>svg(
                     data   = revenue( )
                     config = temp19 ).
      WHEN `bar-three-series`.
        CLEAR temp20.
        temp20-type = zabapdoc_cl_adoc_chart=>type-bar.
        temp20-category = `QUARTER`.
        temp20-t_series = companies( ).
        temp20-title = `Revenue per quarter`.
        temp20-y_title = `EUR`.
        temp20-format = ls_euro.
        result = zabapdoc_cl_adoc_chart=>svg( data   = revenue( )
                                              config = temp20 ).
      WHEN `bar-negative`.
        CLEAR temp21.
        temp21-type = zabapdoc_cl_adoc_chart=>type-bar.
        temp21-category = `MONTH`.
        CLEAR temp5.
        temp6-field = `ACME`.
        temp6-label = `ACME GmbH`.
        INSERT temp6 INTO TABLE temp5.
        temp6-field = `EXAMPLE`.
        temp6-label = `Example AG`.
        INSERT temp6 INTO TABLE temp5.
        temp21-t_series = temp5.
        temp21-title = `Profit per month`.
        temp21-y_title = `EUR thousand`.
        result = zabapdoc_cl_adoc_chart=>svg(
                     data   = profit( )
                     config = temp21 ).
      WHEN `bar-long-labels`.
        CLEAR temp22.
        temp22-type = zabapdoc_cl_adoc_chart=>type-bar.
        temp22-category = `PRODUCT`.
        CLEAR temp7.
        temp8-field = `UNITS`.
        temp8-label = `Units`.
        INSERT temp8 INTO TABLE temp7.
        temp22-t_series = temp7.
        temp22-title = `Units sold per product`.
        temp22-x_title = `Product`.
        temp22-y_title = `Units`.
        result = zabapdoc_cl_adoc_chart=>svg( data   = products( )
                                              config = temp22 ).
      WHEN `bar-stacked`.
        CLEAR temp23.
        temp23-type = zabapdoc_cl_adoc_chart=>type-bar.
        temp23-stacked = abap_true.
        temp23-category = `QUARTER`.
        temp23-t_series = companies( ).
        temp23-title = `Revenue per quarter, all companies`.
        temp23-y_title = `EUR`.
        temp23-format = ls_euro.
        result = zabapdoc_cl_adoc_chart=>svg( data   = revenue( )
                                              config = temp23 ).
      WHEN `bar-stacked-negative`.
        CLEAR temp24.
        temp24-type = zabapdoc_cl_adoc_chart=>type-bar.
        temp24-stacked = abap_true.
        temp24-category = `MONTH`.
        CLEAR temp9.
        temp10-field = `ACME`.
        temp10-label = `ACME GmbH`.
        INSERT temp10 INTO TABLE temp9.
        temp10-field = `EXAMPLE`.
        temp10-label = `Example AG`.
        INSERT temp10 INTO TABLE temp9.
        temp24-t_series = temp9.
        temp24-title = `Profit per month, both companies`.
        temp24-y_title = `EUR thousand`.
        result = zabapdoc_cl_adoc_chart=>svg(
                     data   = profit( )
                     config = temp24 ).
      WHEN `bar-horizontal`.
        CLEAR temp25.
        temp25-type = zabapdoc_cl_adoc_chart=>type-bar.
        temp25-horizontal = abap_true.
        temp25-category = `PRODUCT`.
        CLEAR temp11.
        temp12-field = `UNITS`.
        temp12-label = `Units`.
        INSERT temp12 INTO TABLE temp11.
        temp25-t_series = temp11.
        temp25-title = `Units sold per product`.
        temp25-y_title = `Units`.
        result = zabapdoc_cl_adoc_chart=>svg( data   = products( )
                                              config = temp25 ).
      WHEN `bar-horizontal-grouped`.
        CLEAR temp26.
        temp26-type = zabapdoc_cl_adoc_chart=>type-bar.
        temp26-horizontal = abap_true.
        temp26-category = `REGION`.
        temp26-t_series = companies( ).
        temp26-title = `Revenue per region`.
        temp26-y_title = `EUR thousand`.
        result = zabapdoc_cl_adoc_chart=>svg( data   = regions( )
                                              config = temp26 ).
      WHEN `bar-horizontal-stacked`.
        CLEAR temp27.
        temp27-type = zabapdoc_cl_adoc_chart=>type-bar.
        temp27-horizontal = abap_true.
        temp27-stacked = abap_true.
        temp27-category = `REGION`.
        temp27-t_series = companies( ).
        temp27-title = `Revenue per region, all companies`.
        temp27-x_title = `Region`.
        temp27-y_title = `EUR thousand`.
        result = zabapdoc_cl_adoc_chart=>svg( data   = regions( )
                                              config = temp27 ).
      WHEN `line-one-series`.
        CLEAR temp28.
        temp28-type = zabapdoc_cl_adoc_chart=>type-line.
        temp28-category = `QUARTER`.
        CLEAR temp13.
        temp14-field = `ACME`.
        temp14-label = `ACME GmbH`.
        INSERT temp14 INTO TABLE temp13.
        temp28-t_series = temp13.
        temp28-title = `Revenue of ACME GmbH per quarter`.
        temp28-y_title = `EUR`.
        temp28-format = ls_euro.
        result = zabapdoc_cl_adoc_chart=>svg(
                     data   = revenue( )
                     config = temp28 ).
      WHEN `line-four-series`.
        CLEAR temp29.
        temp29-type = zabapdoc_cl_adoc_chart=>type-line.
        temp29-category = `MONTH`.
        CLEAR temp15.
        temp16-field = `NORTH`.
        temp16-label = `North`.
        INSERT temp16 INTO TABLE temp15.
        temp16-field = `SOUTH`.
        temp16-label = `South`.
        INSERT temp16 INTO TABLE temp15.
        temp16-field = `EAST`.
        temp16-label = `East`.
        INSERT temp16 INTO TABLE temp15.
        temp16-field = `WEST`.
        temp16-label = `West`.
        INSERT temp16 INTO TABLE temp15.
        temp29-t_series = temp15.
        temp29-title = `Orders per month and region`.
        temp29-x_title = `Month`.
        temp29-y_title = `Orders`.
        result = zabapdoc_cl_adoc_chart=>svg(
                     data   = orders( )
                     config = temp29 ).
      WHEN `line-negative`.
        CLEAR temp30.
        temp30-type = zabapdoc_cl_adoc_chart=>type-line.
        temp30-category = `MONTH`.
        CLEAR temp17.
        temp32-field = `ACME`.
        temp32-label = `ACME GmbH`.
        INSERT temp32 INTO TABLE temp17.
        temp32-field = `EXAMPLE`.
        temp32-label = `Example AG`.
        INSERT temp32 INTO TABLE temp17.
        temp30-t_series = temp17.
        temp30-title = `Profit per month`.
        temp30-y_title = `EUR thousand`.
        result = zabapdoc_cl_adoc_chart=>svg(
                     data   = profit( )
                     config = temp30 ).
      WHEN `line-single`.
        lt_quarter = revenue( ).
        CLEAR temp31.
        temp59 = sy-tabix.
        READ TABLE lt_quarter INDEX 1 ASSIGNING <temp33>.
        sy-tabix = temp59.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        INSERT <temp33> INTO TABLE temp31.
        lt_first = temp31.
        CLEAR temp33.
        temp33-type = zabapdoc_cl_adoc_chart=>type-line.
        temp33-category = `QUARTER`.
        temp33-t_series = companies( ).
        temp33-title = `Revenue in the first quarter`.
        temp33-y_title = `EUR`.
        temp33-format = ls_euro.
        result = zabapdoc_cl_adoc_chart=>svg( data   = lt_first
                                              config = temp33 ).
      WHEN `pie-three`.
        CLEAR temp34.
        temp35-name = `ACME GmbH`.
        temp35-value = 45.
        INSERT temp35 INTO TABLE temp34.
        temp35-name = `Example AG`.
        temp35-value = 35.
        INSERT temp35 INTO TABLE temp34.
        temp35-name = `Sample Corp.`.
        temp35-value = 20.
        INSERT temp35 INTO TABLE temp34.
        CLEAR temp60.
        temp60-type = zabapdoc_cl_adoc_chart=>type-pie.
        temp60-category = `NAME`.
        CLEAR temp1.
        temp2-field = `VALUE`.
        temp2-label = `Market share`.
        INSERT temp2 INTO TABLE temp1.
        temp60-t_series = temp1.
        temp60-title = `Market share`.
        result = zabapdoc_cl_adoc_chart=>svg(
                     data   = temp34
                     config = temp60 ).
      WHEN `pie-eight`.
        CLEAR temp36.
        temp37-name = `Personnel`.
        temp37-value = 4200.
        INSERT temp37 INTO TABLE temp36.
        temp37-name = `Material`.
        temp37-value = 3100.
        INSERT temp37 INTO TABLE temp36.
        temp37-name = `Energy`.
        temp37-value = 1250.
        INSERT temp37 INTO TABLE temp36.
        temp37-name = `Rent`.
        temp37-value = 980.
        INSERT temp37 INTO TABLE temp36.
        temp37-name = `IT`.
        temp37-value = 760.
        INSERT temp37 INTO TABLE temp36.
        temp37-name = `Marketing`.
        temp37-value = 610.
        INSERT temp37 INTO TABLE temp36.
        temp37-name = `Travel`.
        temp37-value = 420.
        INSERT temp37 INTO TABLE temp36.
        temp37-name = `Other`.
        temp37-value = 290.
        INSERT temp37 INTO TABLE temp36.
        CLEAR temp61.
        temp61-type = zabapdoc_cl_adoc_chart=>type-pie.
        temp61-category = `NAME`.
        CLEAR temp77.
        temp78-field = `VALUE`.
        temp78-label = `Costs`.
        INSERT temp78 INTO TABLE temp77.
        temp61-t_series = temp77.
        temp61-title = `Costs by type`.
        temp61-format = ls_euro.
        result = zabapdoc_cl_adoc_chart=>svg(
                     data   = temp36
                     config = temp61 ).
      WHEN `pie-whole`.
        CLEAR temp38.
        temp39-name = `Pumps`.
        temp39-value = 1200.
        INSERT temp39 INTO TABLE temp38.
        temp39-name = `Valves`.
        temp39-value = 0.
        INSERT temp39 INTO TABLE temp38.
        CLEAR temp62.
        temp62-type = zabapdoc_cl_adoc_chart=>type-pie.
        temp62-category = `NAME`.
        CLEAR temp79.
        temp80-field = `VALUE`.
        temp80-label = `Revenue`.
        INSERT temp80 INTO TABLE temp79.
        temp62-t_series = temp79.
        temp62-title = `Revenue by product group`.
        result = zabapdoc_cl_adoc_chart=>svg(
                     data   = temp38
                     config = temp62 ).
      WHEN `pie-small`.
        CLEAR temp40.
        temp41-name = `Germany`.
        temp41-value = 960.
        INSERT temp41 INTO TABLE temp40.
        temp41-name = `Austria`.
        temp41-value = 25.
        INSERT temp41 INTO TABLE temp40.
        temp41-name = `Switzerland`.
        temp41-value = 8.
        INSERT temp41 INTO TABLE temp40.
        temp41-name = `Liechtenstein`.
        temp41-value = 4.
        INSERT temp41 INTO TABLE temp40.
        temp41-name = `Luxembourg`.
        temp41-value = 2.
        INSERT temp41 INTO TABLE temp40.
        temp41-name = `Belgium`.
        temp41-value = 1.
        INSERT temp41 INTO TABLE temp40.
        CLEAR temp63.
        temp63-type = zabapdoc_cl_adoc_chart=>type-pie.
        temp63-category = `NAME`.
        CLEAR temp81.
        temp82-field = `VALUE`.
        temp82-label = `Customers`.
        INSERT temp82 INTO TABLE temp81.
        temp63-t_series = temp81.
        temp63-title = `Customers by country`.
        result = zabapdoc_cl_adoc_chart=>svg(
                     data   = temp40
                     config = temp63 ).
      WHEN `readme`.
        result = readme( ).
      WHEN `bar-small`.
        CLEAR temp42.
        temp42-type = zabapdoc_cl_adoc_chart=>type-bar.
        temp42-category = `QUARTER`.
        temp42-t_series = companies( ).
        temp42-title = `Revenue per quarter of the three companies, in EUR`.
        temp42-y_title = `EUR`.
        temp42-width = 320.
        temp42-height = 200.
        temp42-format = ls_euro.
        result = zabapdoc_cl_adoc_chart=>svg( data   = revenue( )
                                              config = temp42 ).
      WHEN `line-sixty-days`.
        DO 60 TIMES.
          CLEAR temp43.
          temp43-month = |Day { sy-index }|.
          temp43-north = 100 + ( sy-index MOD 7 ) * 12 + sy-index.
          temp43-south = 80 + ( sy-index MOD 5 ) * 9.
          INSERT temp43 INTO TABLE lt_days.
        ENDDO.
        CLEAR temp44.
        temp44-type = zabapdoc_cl_adoc_chart=>type-line.
        temp44-category = `MONTH`.
        CLEAR temp64.
        temp65-field = `NORTH`.
        temp65-label = `North`.
        INSERT temp65 INTO TABLE temp64.
        temp65-field = `SOUTH`.
        temp65-label = `South`.
        INSERT temp65 INTO TABLE temp64.
        temp44-t_series = temp64.
        temp44-title = `Orders per day`.
        temp44-y_title = `Orders`.
        result = zabapdoc_cl_adoc_chart=>svg( data   = lt_days
                                              config = temp44 ).
      WHEN `area-one-series`.
        CLEAR temp45.
        temp45-type = zabapdoc_cl_adoc_chart=>type-area.
        temp45-category = `MONTH`.
        CLEAR temp66.
        temp67-field = `NORTH`.
        temp67-label = `North`.
        INSERT temp67 INTO TABLE temp66.
        temp45-t_series = temp66.
        temp45-title = `Orders per month in the north`.
        temp45-y_title = `Orders`.
        result = zabapdoc_cl_adoc_chart=>svg(
                     data   = orders( )
                     config = temp45 ).
      WHEN `area-stacked`.
        CLEAR temp46.
        temp46-type = zabapdoc_cl_adoc_chart=>type-area.
        temp46-stacked = abap_true.
        temp46-category = `MONTH`.
        CLEAR temp68.
        temp69-field = `NORTH`.
        temp69-label = `North`.
        INSERT temp69 INTO TABLE temp68.
        temp69-field = `SOUTH`.
        temp69-label = `South`.
        INSERT temp69 INTO TABLE temp68.
        temp69-field = `EAST`.
        temp69-label = `East`.
        INSERT temp69 INTO TABLE temp68.
        temp46-t_series = temp68.
        temp46-title = `Orders per month, three regions`.
        temp46-x_title = `Month`.
        temp46-y_title = `Orders`.
        result = zabapdoc_cl_adoc_chart=>svg(
                     data   = orders( )
                     config = temp46 ).
      WHEN `area-negative`.
        CLEAR temp47.
        temp47-type = zabapdoc_cl_adoc_chart=>type-area.
        temp47-category = `MONTH`.
        CLEAR temp70.
        temp71-field = `ACME`.
        temp71-label = `ACME GmbH`.
        INSERT temp71 INTO TABLE temp70.
        temp47-t_series = temp70.
        temp47-title = `Profit of ACME GmbH per month`.
        temp47-y_title = `EUR thousand`.
        result = zabapdoc_cl_adoc_chart=>svg(
                     data   = profit( )
                     config = temp47 ).
      WHEN `donut-three`.
        CLEAR temp48.
        temp49-name = `ACME GmbH`.
        temp49-value = 45.
        INSERT temp49 INTO TABLE temp48.
        temp49-name = `Example AG`.
        temp49-value = 35.
        INSERT temp49 INTO TABLE temp48.
        temp49-name = `Sample Corp.`.
        temp49-value = 20.
        INSERT temp49 INTO TABLE temp48.
        CLEAR temp72.
        temp72-type = zabapdoc_cl_adoc_chart=>type-donut.
        temp72-category = `NAME`.
        CLEAR temp83.
        temp84-field = `VALUE`.
        temp84-label = `Market share`.
        INSERT temp84 INTO TABLE temp83.
        temp72-t_series = temp83.
        temp72-title = `Market share`.
        CLEAR temp72-format.
        temp72-format-suffix = ` %`.
        result = zabapdoc_cl_adoc_chart=>svg(
                     data   = temp48
                     config = temp72 ).
      WHEN `donut-eight`.
        CLEAR temp50.
        temp51-name = `Personnel`.
        temp51-value = 4200.
        INSERT temp51 INTO TABLE temp50.
        temp51-name = `Material`.
        temp51-value = 3100.
        INSERT temp51 INTO TABLE temp50.
        temp51-name = `Energy`.
        temp51-value = 1250.
        INSERT temp51 INTO TABLE temp50.
        temp51-name = `Rent`.
        temp51-value = 980.
        INSERT temp51 INTO TABLE temp50.
        temp51-name = `IT`.
        temp51-value = 760.
        INSERT temp51 INTO TABLE temp50.
        temp51-name = `Marketing`.
        temp51-value = 610.
        INSERT temp51 INTO TABLE temp50.
        temp51-name = `Travel`.
        temp51-value = 420.
        INSERT temp51 INTO TABLE temp50.
        temp51-name = `Other`.
        temp51-value = 290.
        INSERT temp51 INTO TABLE temp50.
        CLEAR temp73.
        temp73-type = zabapdoc_cl_adoc_chart=>type-donut.
        temp73-category = `NAME`.
        CLEAR temp85.
        temp86-field = `VALUE`.
        temp86-label = `Costs in EUR`.
        INSERT temp86 INTO TABLE temp85.
        temp73-t_series = temp85.
        temp73-title = `Costs by type`.
        temp73-hole = 45.
        temp73-format = ls_euro.
        result = zabapdoc_cl_adoc_chart=>svg(
                     data   = temp50
                     config = temp73 ).
      WHEN `scatter-one-series`.
        CLEAR temp52.
        temp53-x = '12.5'.
        temp53-one = 340.
        INSERT temp53 INTO TABLE temp52.
        temp53-x = 18.
        temp53-one = 280.
        INSERT temp53 INTO TABLE temp52.
        temp53-x = 22.
        temp53-one = 210.
        INSERT temp53 INTO TABLE temp52.
        temp53-x = '9.9'.
        temp53-one = 450.
        INSERT temp53 INTO TABLE temp52.
        temp53-x = 35.
        temp53-one = 120.
        INSERT temp53 INTO TABLE temp52.
        temp53-x = '27.5'.
        temp53-one = 160.
        INSERT temp53 INTO TABLE temp52.
        temp53-x = 15.
        temp53-one = 300.
        INSERT temp53 INTO TABLE temp52.
        temp53-x = 40.
        temp53-one = 95.
        INSERT temp53 INTO TABLE temp52.
        temp53-x = '6.5'.
        temp53-one = 520.
        INSERT temp53 INTO TABLE temp52.
        temp53-x = 30.
        temp53-one = 150.
        INSERT temp53 INTO TABLE temp52.
        CLEAR temp74.
        temp74-type = zabapdoc_cl_adoc_chart=>type-scatter.
        temp74-category = `X`.
        CLEAR temp87.
        temp88-field = `ONE`.
        temp88-label = `Units sold`.
        INSERT temp88 INTO TABLE temp87.
        temp74-t_series = temp87.
        temp74-title = `Units sold by price`.
        temp74-x_title = `Price in EUR`.
        temp74-y_title = `Units`.
        result = zabapdoc_cl_adoc_chart=>svg(
                     data   = temp52
                     config = temp74 ).
      WHEN `scatter-three-series`.
        CLEAR temp54.
        temp55-x = 10.
        temp55-one = 52.
        temp55-two = 38.
        temp55-three = 20.
        INSERT temp55 INTO TABLE temp54.
        temp55-x = 20.
        temp55-one = 61.
        temp55-two = 45.
        temp55-three = 31.
        INSERT temp55 INTO TABLE temp54.
        temp55-x = 30.
        temp55-one = 70.
        temp55-two = 49.
        temp55-three = 37.
        INSERT temp55 INTO TABLE temp54.
        temp55-x = 40.
        temp55-one = 74.
        temp55-two = 58.
        temp55-three = 46.
        INSERT temp55 INTO TABLE temp54.
        temp55-x = 50.
        temp55-one = 83.
        temp55-two = 61.
        temp55-three = 52.
        INSERT temp55 INTO TABLE temp54.
        temp55-x = 60.
        temp55-one = 88.
        temp55-two = 70.
        temp55-three = 63.
        INSERT temp55 INTO TABLE temp54.
        CLEAR temp75.
        temp75-type = zabapdoc_cl_adoc_chart=>type-scatter.
        temp75-category = `X`.
        CLEAR temp89.
        temp90-field = `ONE`.
        temp90-label = `Pump CP-100`.
        INSERT temp90 INTO TABLE temp89.
        temp90-field = `TWO`.
        temp90-label = `Pump SP-20`.
        INSERT temp90 INTO TABLE temp89.
        temp90-field = `THREE`.
        temp90-label = `Pump MP-5`.
        INSERT temp90 INTO TABLE temp89.
        temp75-t_series = temp89.
        temp75-title = `Flow by power`.
        temp75-x_title = `Power in kW`.
        temp75-y_title = `Flow in m3/h`.
        result = zabapdoc_cl_adoc_chart=>svg(
                     data   = temp54
                     config = temp75 ).
      WHEN `scatter-negative`.
        CLEAR temp56.
        temp57-x = -8.
        temp57-one = 14.
        temp57-two = 9.
        INSERT temp57 INTO TABLE temp56.
        temp57-x = -5.
        temp57-one = 9.
        temp57-two = 7.
        INSERT temp57 INTO TABLE temp56.
        temp57-x = -2.
        temp57-one = 4.
        temp57-two = 2.
        INSERT temp57 INTO TABLE temp56.
        temp57-x = 0.
        temp57-one = 1.
        temp57-two = 1.
        INSERT temp57 INTO TABLE temp56.
        temp57-x = 3.
        temp57-one = -3.
        temp57-two = -1.
        INSERT temp57 INTO TABLE temp56.
        temp57-x = 6.
        temp57-one = -7.
        temp57-two = -4.
        INSERT temp57 INTO TABLE temp56.
        temp57-x = 9.
        temp57-one = -11.
        temp57-two = -6.
        INSERT temp57 INTO TABLE temp56.
        temp57-x = 12.
        temp57-one = -15.
        temp57-two = -9.
        INSERT temp57 INTO TABLE temp56.
        temp57-x = '-6.5'.
        temp57-one = 11.
        temp57-two = 8.
        INSERT temp57 INTO TABLE temp56.
        temp57-x = '4.5'.
        temp57-one = -6.
        temp57-two = -2.
        INSERT temp57 INTO TABLE temp56.
        CLEAR temp76.
        temp76-type = zabapdoc_cl_adoc_chart=>type-scatter.
        temp76-category = `X`.
        CLEAR temp91.
        temp92-field = `ONE`.
        temp92-label = `Energy`.
        INSERT temp92 INTO TABLE temp91.
        temp92-field = `TWO`.
        temp92-label = `Water`.
        INSERT temp92 INTO TABLE temp91.
        temp76-t_series = temp91.
        temp76-title = `Change of demand by temperature`.
        temp76-x_title = `Difference to the mean in degrees`.
        temp76-y_title = `Change of demand in %`.
        result = zabapdoc_cl_adoc_chart=>svg(
                     data   = temp56
                     config = temp76 ).
      WHEN `demo-bar` OR `demo-line` OR `demo-area` OR `demo-pie` OR `demo-donut` OR `demo-scatter`.
        result = zabapdoc_cl_adoc_chart_demo=>chart( substring_after( val = name
                                                                      sub = `-` ) ).
      WHEN `bar-empty`.
        CLEAR temp58.
        temp58-type = zabapdoc_cl_adoc_chart=>type-bar.
        temp58-category = `QUARTER`.
        temp58-t_series = companies( ).
        temp58-title = `Revenue per quarter`.
        result = zabapdoc_cl_adoc_chart=>svg( data   = lt_revenue
                                              config = temp58 ).
    ENDCASE.

  ENDMETHOD.

  METHOD expected.

    " BEGIN GENERATED - npm run expected writes this from test/svg/*.svg
    CASE name.
      WHEN `area-negative`.
        result = `<svg xmlns="http://www.w3.org/2000/svg" width="640" height="400" viewBox="0 0 640 400" role="img" font-family="Helvetica`.
        result = result && `, Arial, sans-serif">` && |\n|.
        result = result && `<title>Profit of ACME GmbH per month</title>` && |\n|.
        result = result && `<desc>Area chart: 6 categories from January to June, 1 series (ACME GmbH), values from -110 to 150.</desc>` && |\n|.
        result = result && `<rect x="0" y="0" width="640" height="400" fill="#FFFFFF"/>` && |\n|.
        result = result && `<text x="320" y="23.49" font-size="16" font-weight="bold" text-anchor="middle" fill="#222222">Profit of ACME GmbH per mo`.
        result = result && `nth</text>` && |\n|.
        result = result && `<text x="12" y="49.82" font-size="12" font-weight="bold" fill="#444444">EUR thousand</text>` && |\n|.
        result = result && `<line x1="42.01" y1="370.38" x2="628" y2="370.38" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="42.01" y1="319.64" x2="628" y2="319.64" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="42.01" y1="268.89" x2="628" y2="268.89" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="42.01" y1="167.4" x2="628" y2="167.4" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="42.01" y1="116.65" x2="628" y2="116.65" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="42.01" y1="65.91" x2="628" y2="65.91" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<text x="36.01" y="374.69" font-size="12" text-anchor="end" fill="#444444">-150</text>` && |\n|.
        result = result && `<text x="36.01" y="323.95" font-size="12" text-anchor="end" fill="#444444">-100</text>` && |\n|.
        result = result && `<text x="36.01" y="273.2" font-size="12" text-anchor="end" fill="#444444">-50</text>` && |\n|.
        result = result && `<text x="36.01" y="222.45" font-size="12" text-anchor="end" fill="#444444">0</text>` && |\n|.
        result = result && `<text x="36.01" y="171.71" font-size="12" text-anchor="end" fill="#444444">50</text>` && |\n|.
        result = result && `<text x="36.01" y="120.96" font-size="12" text-anchor="end" fill="#444444">100</text>` && |\n|.
        result = result && `<text x="36.01" y="70.22" font-size="12" text-anchor="end" fill="#444444">150</text>` && |\n|.
        result = result && `<text x="90.84" y="385" font-size="12" text-anchor="middle" fill="#444444">January</text>` && |\n|.
        result = result && `<text x="188.51" y="385" font-size="12" text-anchor="middle" fill="#444444">February</text>` && |\n|.
        result = result && `<text x="286.17" y="385" font-size="12" text-anchor="middle" fill="#444444">March</text>` && |\n|.
        result = result && `<text x="383.84" y="385" font-size="12" text-anchor="middle" fill="#444444">April</text>` && |\n|.
        result = result && `<text x="481.5" y="385" font-size="12" text-anchor="middle" fill="#444444">May</text>` && |\n|.
        result = result && `<text x="579.17" y="385" font-size="12" text-anchor="middle" fill="#444444">June</text>` && |\n|.
        result = result && `<path d="M 90.84 96.36 L 188.51 263.82 L 286.17 136.95 L 383.84 329.79 L 481.5 157.25 L 579.17 65.91 L 579.17 218.15 L 4`.
        result = result && `81.5 218.15 L 383.84 218.15 L 286.17 218.15 L 188.51 218.15 L 90.84 218.15 Z" fill="#99B4CF"/>` && |\n|.
        result = result && `<line x1="42.01" y1="218.15" x2="628" y2="218.15" stroke="#666666" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 90.84 96.36 L 188.51 263.82 L 286.17 136.95 L 383.84 329.79 L 481.5 157.25 L 579.17 65.91" fill="none" stroke`.
        result = result && `="#004488" stroke-width="2"/>` && |\n|.
        result = result && `<path d="M 86.84 96.36 A 4 4 0 0 1 94.84 96.36 A 4 4 0 0 1 86.84 96.36 Z" fill="#004488" stroke="#FFFFFF" stroke-width="`.
        result = result && `1"/>` && |\n|.
        result = result && `<path d="M 184.51 263.82 A 4 4 0 0 1 192.51 263.82 A 4 4 0 0 1 184.51 263.82 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 282.17 136.95 A 4 4 0 0 1 290.17 136.95 A 4 4 0 0 1 282.17 136.95 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 379.84 329.79 A 4 4 0 0 1 387.84 329.79 A 4 4 0 0 1 379.84 329.79 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 477.5 157.25 A 4 4 0 0 1 485.5 157.25 A 4 4 0 0 1 477.5 157.25 Z" fill="#004488" stroke="#FFFFFF" stroke-widt`.
        result = result && `h="1"/>` && |\n|.
        result = result && `<path d="M 575.17 65.91 A 4 4 0 0 1 583.17 65.91 A 4 4 0 0 1 575.17 65.91 Z" fill="#004488" stroke="#FFFFFF" stroke-widt`.
        result = result && `h="1"/>` && |\n|.
        result = result && `</svg>` && |\n|.
      WHEN `area-one-series`.
        result = `<svg xmlns="http://www.w3.org/2000/svg" width="640" height="400" viewBox="0 0 640 400" role="img" font-family="Helvetica`.
        result = result && `, Arial, sans-serif">` && |\n|.
        result = result && `<title>Orders per month in the north</title>` && |\n|.
        result = result && `<desc>Area chart: 12 categories from Jan to Dec, 1 series (North), values from 120 to 220.</desc>` && |\n|.
        result = result && `<rect x="0" y="0" width="640" height="400" fill="#FFFFFF"/>` && |\n|.
        result = result && `<text x="320" y="23.49" font-size="16" font-weight="bold" text-anchor="middle" fill="#222222">Orders per month in the no`.
        result = result && `rth</text>` && |\n|.
        result = result && `<text x="12" y="49.82" font-size="12" font-weight="bold" fill="#444444">Orders</text>` && |\n|.
        result = result && `<line x1="38.02" y1="309.49" x2="628" y2="309.49" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="38.02" y1="248.59" x2="628" y2="248.59" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="38.02" y1="187.7" x2="628" y2="187.7" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="38.02" y1="126.8" x2="628" y2="126.8" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="38.02" y1="65.91" x2="628" y2="65.91" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<text x="32.02" y="374.69" font-size="12" text-anchor="end" fill="#444444">0</text>` && |\n|.
        result = result && `<text x="32.02" y="313.8" font-size="12" text-anchor="end" fill="#444444">50</text>` && |\n|.
        result = result && `<text x="32.02" y="252.9" font-size="12" text-anchor="end" fill="#444444">100</text>` && |\n|.
        result = result && `<text x="32.02" y="192.01" font-size="12" text-anchor="end" fill="#444444">150</text>` && |\n|.
        result = result && `<text x="32.02" y="131.11" font-size="12" text-anchor="end" fill="#444444">200</text>` && |\n|.
        result = result && `<text x="32.02" y="70.22" font-size="12" text-anchor="end" fill="#444444">250</text>` && |\n|.
        result = result && `<text x="62.6" y="385" font-size="12" text-anchor="middle" fill="#444444">Jan</text>` && |\n|.
        result = result && `<text x="111.76" y="385" font-size="12" text-anchor="middle" fill="#444444">Feb</text>` && |\n|.
        result = result && `<text x="160.93" y="385" font-size="12" text-anchor="middle" fill="#444444">Mar</text>` && |\n|.
        result = result && `<text x="210.09" y="385" font-size="12" text-anchor="middle" fill="#444444">Apr</text>` && |\n|.
        result = result && `<text x="259.26" y="385" font-size="12" text-anchor="middle" fill="#444444">May</text>` && |\n|.
        result = result && `<text x="308.43" y="385" font-size="12" text-anchor="middle" fill="#444444">Jun</text>` && |\n|.
        result = result && `<text x="357.59" y="385" font-size="12" text-anchor="middle" fill="#444444">Jul</text>` && |\n|.
        result = result && `<text x="406.76" y="385" font-size="12" text-anchor="middle" fill="#444444">Aug</text>` && |\n|.
        result = result && `<text x="455.92" y="385" font-size="12" text-anchor="middle" fill="#444444">Sep</text>` && |\n|.
        result = result && `<text x="505.09" y="385" font-size="12" text-anchor="middle" fill="#444444">Oct</text>` && |\n|.
        result = result && `<text x="554.25" y="385" font-size="12" text-anchor="middle" fill="#444444">Nov</text>` && |\n|.
        result = result && `<text x="603.42" y="385" font-size="12" text-anchor="middle" fill="#444444">Dec</text>` && |\n|.
        result = result && `<path d="M 62.6 224.24 L 111.76 205.97 L 160.93 187.7 L 210.09 190.13 L 259.26 175.52 L 308.43 160.9 L 357.59 165.78 L 4`.
        result = result && `06.76 151.16 L 455.92 157.25 L 505.09 138.98 L 554.25 120.71 L 603.42 102.45 L 603.42 370.38 L 554.25 370.38 L 505.09 37`.
        result = result && `0.38 L 455.92 370.38 L 406.76 370.38 L 357.59 370.38 L 308.43 370.38 L 259.26 370.38 L 210.09 370.38 L 160.93 370.38 L 1`.
        result = result && `11.76 370.38 L 62.6 370.38 Z" fill="#99B4CF"/>` && |\n|.
        result = result && `<line x1="38.02" y1="370.38" x2="628" y2="370.38" stroke="#666666" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 62.6 224.24 L 111.76 205.97 L 160.93 187.7 L 210.09 190.13 L 259.26 175.52 L 308.43 160.9 L 357.59 165.78 L 4`.
        result = result && `06.76 151.16 L 455.92 157.25 L 505.09 138.98 L 554.25 120.71 L 603.42 102.45" fill="none" stroke="#004488" stroke-width=`.
        result = result && `"2"/>` && |\n|.
        result = result && `<path d="M 58.6 224.24 A 4 4 0 0 1 66.6 224.24 A 4 4 0 0 1 58.6 224.24 Z" fill="#004488" stroke="#FFFFFF" stroke-width="`.
        result = result && `1"/>` && |\n|.
        result = result && `<path d="M 107.76 205.97 A 4 4 0 0 1 115.76 205.97 A 4 4 0 0 1 107.76 205.97 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 156.93 187.7 A 4 4 0 0 1 164.93 187.7 A 4 4 0 0 1 156.93 187.7 Z" fill="#004488" stroke="#FFFFFF" stroke-widt`.
        result = result && `h="1"/>` && |\n|.
        result = result && `<path d="M 206.09 190.13 A 4 4 0 0 1 214.09 190.13 A 4 4 0 0 1 206.09 190.13 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 255.26 175.52 A 4 4 0 0 1 263.26 175.52 A 4 4 0 0 1 255.26 175.52 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 304.43 160.9 A 4 4 0 0 1 312.43 160.9 A 4 4 0 0 1 304.43 160.9 Z" fill="#004488" stroke="#FFFFFF" stroke-widt`.
        result = result && `h="1"/>` && |\n|.
        result = result && `<path d="M 353.59 165.78 A 4 4 0 0 1 361.59 165.78 A 4 4 0 0 1 353.59 165.78 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 402.76 151.16 A 4 4 0 0 1 410.76 151.16 A 4 4 0 0 1 402.76 151.16 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 451.92 157.25 A 4 4 0 0 1 459.92 157.25 A 4 4 0 0 1 451.92 157.25 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 501.09 138.98 A 4 4 0 0 1 509.09 138.98 A 4 4 0 0 1 501.09 138.98 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 550.25 120.71 A 4 4 0 0 1 558.25 120.71 A 4 4 0 0 1 550.25 120.71 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 599.42 102.45 A 4 4 0 0 1 607.42 102.45 A 4 4 0 0 1 599.42 102.45 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `</svg>` && |\n|.
      WHEN `area-stacked`.
        result = `<svg xmlns="http://www.w3.org/2000/svg" width="640" height="400" viewBox="0 0 640 400" role="img" font-family="Helvetica`.
        result = result && `, Arial, sans-serif">` && |\n|.
        result = result && `<title>Orders per month, three regions</title>` && |\n|.
        result = result && `<desc>Area chart: 12 categories from Jan to Dec, 3 series (North, South, East), values from 60 to 220.</desc>` && |\n|.
        result = result && `<rect x="0" y="0" width="640" height="400" fill="#FFFFFF"/>` && |\n|.
        result = result && `<text x="320" y="23.49" font-size="16" font-weight="bold" text-anchor="middle" fill="#222222">Orders per month, three re`.
        result = result && `gions</text>` && |\n|.
        result = result && `<line x1="220.65" y1="380.8" x2="240.65" y2="380.8" stroke="#004488" stroke-width="2"/>` && |\n|.
        result = result && `<path d="M 226.65 380.8 A 4 4 0 0 1 234.65 380.8 A 4 4 0 0 1 226.65 380.8 Z" fill="#004488" stroke="#FFFFFF" stroke-widt`.
        result = result && `h="1"/>` && |\n|.
        result = result && `<text x="246.65" y="385.11" font-size="12" fill="#444444">North</text>` && |\n|.
        result = result && `<line x1="293.99" y1="380.8" x2="313.99" y2="380.8" stroke="#DDAA33" stroke-width="2"/>` && |\n|.
        result = result && `<path d="M 300.59 377.4 L 307.39 377.4 L 307.39 384.2 L 300.59 384.2 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width="1"`.
        result = result && `/>` && |\n|.
        result = result && `<text x="319.99" y="385.11" font-size="12" fill="#444444">South</text>` && |\n|.
        result = result && `<line x1="369.34" y1="380.8" x2="389.34" y2="380.8" stroke="#BB5566" stroke-width="2"/>` && |\n|.
        result = result && `<path d="M 379.34 376.2 L 383.34 384.2 L 375.34 384.2 Z" fill="#BB5566" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<text x="395.34" y="385.11" font-size="12" fill="#444444">East</text>` && |\n|.
        result = result && `<text x="12" y="49.82" font-size="12" font-weight="bold" fill="#444444">Orders</text>` && |\n|.
        result = result && `<text x="333.01" y="357.82" font-size="12" font-weight="bold" text-anchor="middle" fill="#444444">Month</text>` && |\n|.
        result = result && `<line x1="38.02" y1="282.3" x2="628" y2="282.3" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="38.02" y1="239.03" x2="628" y2="239.03" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="38.02" y1="195.75" x2="628" y2="195.75" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="38.02" y1="152.47" x2="628" y2="152.47" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="38.02" y1="109.19" x2="628" y2="109.19" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="38.02" y1="65.91" x2="628" y2="65.91" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<text x="32.02" y="329.89" font-size="12" text-anchor="end" fill="#444444">0</text>` && |\n|.
        result = result && `<text x="32.02" y="286.61" font-size="12" text-anchor="end" fill="#444444">100</text>` && |\n|.
        result = result && `<text x="32.02" y="243.33" font-size="12" text-anchor="end" fill="#444444">200</text>` && |\n|.
        result = result && `<text x="32.02" y="200.05" font-size="12" text-anchor="end" fill="#444444">300</text>` && |\n|.
        result = result && `<text x="32.02" y="156.77" font-size="12" text-anchor="end" fill="#444444">400</text>` && |\n|.
        result = result && `<text x="32.02" y="113.5" font-size="12" text-anchor="end" fill="#444444">500</text>` && |\n|.
        result = result && `<text x="32.02" y="70.22" font-size="12" text-anchor="end" fill="#444444">600</text>` && |\n|.
        result = result && `<text x="62.6" y="340.2" font-size="12" text-anchor="middle" fill="#444444">Jan</text>` && |\n|.
        result = result && `<text x="111.76" y="340.2" font-size="12" text-anchor="middle" fill="#444444">Feb</text>` && |\n|.
        result = result && `<text x="160.93" y="340.2" font-size="12" text-anchor="middle" fill="#444444">Mar</text>` && |\n|.
        result = result && `<text x="210.09" y="340.2" font-size="12" text-anchor="middle" fill="#444444">Apr</text>` && |\n|.
        result = result && `<text x="259.26" y="340.2" font-size="12" text-anchor="middle" fill="#444444">May</text>` && |\n|.
        result = result && `<text x="308.43" y="340.2" font-size="12" text-anchor="middle" fill="#444444">Jun</text>` && |\n|.
        result = result && `<text x="357.59" y="340.2" font-size="12" text-anchor="middle" fill="#444444">Jul</text>` && |\n|.
        result = result && `<text x="406.76" y="340.2" font-size="12" text-anchor="middle" fill="#444444">Aug</text>` && |\n|.
        result = result && `<text x="455.92" y="340.2" font-size="12" text-anchor="middle" fill="#444444">Sep</text>` && |\n|.
        result = result && `<text x="505.09" y="340.2" font-size="12" text-anchor="middle" fill="#444444">Oct</text>` && |\n|.
        result = result && `<text x="554.25" y="340.2" font-size="12" text-anchor="middle" fill="#444444">Nov</text>` && |\n|.
        result = result && `<text x="603.42" y="340.2" font-size="12" text-anchor="middle" fill="#444444">Dec</text>` && |\n|.
        result = result && `<path d="M 62.6 273.65 L 111.76 267.16 L 160.93 260.67 L 210.09 261.53 L 259.26 256.34 L 308.43 251.14 L 357.59 252.87 L`.
        result = result && ` 406.76 247.68 L 455.92 249.85 L 505.09 243.35 L 554.25 236.86 L 603.42 230.37 L 603.42 325.58 L 554.25 325.58 L 505.09 `.
        result = result && `325.58 L 455.92 325.58 L 406.76 325.58 L 357.59 325.58 L 308.43 325.58 L 259.26 325.58 L 210.09 325.58 L 160.93 325.58 L`.
        result = result && ` 111.76 325.58 L 62.6 325.58 Z" fill="#99B4CF"/>` && |\n|.
        result = result && `<path d="M 62.6 234.7 L 111.76 226.04 L 160.93 213.06 L 210.09 207.43 L 259.26 200.07 L 308.43 195.75 L 357.59 192.28 L `.
        result = result && `406.76 182.76 L 455.92 187.09 L 505.09 174.11 L 554.25 168.48 L 603.42 156.79 L 603.42 230.37 L 554.25 236.86 L 505.09 2`.
        result = result && `43.35 L 455.92 249.85 L 406.76 247.68 L 357.59 252.87 L 308.43 251.14 L 259.26 256.34 L 210.09 261.53 L 160.93 260.67 L `.
        result = result && `111.76 267.16 L 62.6 273.65 Z" fill="#F1DDAD"/>` && |\n|.
        result = result && `<path d="M 62.6 208.73 L 111.76 194.88 L 160.93 182.76 L 210.09 170.64 L 259.26 161.12 L 308.43 152.47 L 357.59 144.68 L`.
        result = result && ` 406.76 137.32 L 455.92 135.15 L 505.09 123.04 L 554.25 112.22 L 603.42 96.2 L 603.42 156.79 L 554.25 168.48 L 505.09 17`.
        result = result && `4.11 L 455.92 187.09 L 406.76 182.76 L 357.59 192.28 L 308.43 195.75 L 259.26 200.07 L 210.09 207.43 L 160.93 213.06 L 1`.
        result = result && `11.76 226.04 L 62.6 234.7 Z" fill="#E4BBC2"/>` && |\n|.
        result = result && `<line x1="38.02" y1="325.58" x2="628" y2="325.58" stroke="#666666" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 62.6 273.65 L 111.76 267.16 L 160.93 260.67 L 210.09 261.53 L 259.26 256.34 L 308.43 251.14 L 357.59 252.87 L`.
        result = result && ` 406.76 247.68 L 455.92 249.85 L 505.09 243.35 L 554.25 236.86 L 603.42 230.37" fill="none" stroke="#004488" stroke-widt`.
        result = result && `h="2"/>` && |\n|.
        result = result && `<path d="M 62.6 234.7 L 111.76 226.04 L 160.93 213.06 L 210.09 207.43 L 259.26 200.07 L 308.43 195.75 L 357.59 192.28 L `.
        result = result && `406.76 182.76 L 455.92 187.09 L 505.09 174.11 L 554.25 168.48 L 603.42 156.79" fill="none" stroke="#DDAA33" stroke-width`.
        result = result && `="2"/>` && |\n|.
        result = result && `<path d="M 62.6 208.73 L 111.76 194.88 L 160.93 182.76 L 210.09 170.64 L 259.26 161.12 L 308.43 152.47 L 357.59 144.68 L`.
        result = result && ` 406.76 137.32 L 455.92 135.15 L 505.09 123.04 L 554.25 112.22 L 603.42 96.2" fill="none" stroke="#BB5566" stroke-width=`.
        result = result && `"2"/>` && |\n|.
        result = result && `<path d="M 58.6 273.65 A 4 4 0 0 1 66.6 273.65 A 4 4 0 0 1 58.6 273.65 Z" fill="#004488" stroke="#FFFFFF" stroke-width="`.
        result = result && `1"/>` && |\n|.
        result = result && `<path d="M 107.76 267.16 A 4 4 0 0 1 115.76 267.16 A 4 4 0 0 1 107.76 267.16 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 156.93 260.67 A 4 4 0 0 1 164.93 260.67 A 4 4 0 0 1 156.93 260.67 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 206.09 261.53 A 4 4 0 0 1 214.09 261.53 A 4 4 0 0 1 206.09 261.53 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 255.26 256.34 A 4 4 0 0 1 263.26 256.34 A 4 4 0 0 1 255.26 256.34 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 304.43 251.14 A 4 4 0 0 1 312.43 251.14 A 4 4 0 0 1 304.43 251.14 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 353.59 252.87 A 4 4 0 0 1 361.59 252.87 A 4 4 0 0 1 353.59 252.87 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 402.76 247.68 A 4 4 0 0 1 410.76 247.68 A 4 4 0 0 1 402.76 247.68 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 451.92 249.85 A 4 4 0 0 1 459.92 249.85 A 4 4 0 0 1 451.92 249.85 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 501.09 243.35 A 4 4 0 0 1 509.09 243.35 A 4 4 0 0 1 501.09 243.35 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 550.25 236.86 A 4 4 0 0 1 558.25 236.86 A 4 4 0 0 1 550.25 236.86 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 599.42 230.37 A 4 4 0 0 1 607.42 230.37 A 4 4 0 0 1 599.42 230.37 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 59.2 231.3 L 66 231.3 L 66 238.1 L 59.2 238.1 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 108.36 222.64 L 115.16 222.64 L 115.16 229.44 L 108.36 229.44 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 157.53 209.66 L 164.33 209.66 L 164.33 216.46 L 157.53 216.46 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 206.69 204.03 L 213.49 204.03 L 213.49 210.83 L 206.69 210.83 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 255.86 196.67 L 262.66 196.67 L 262.66 203.47 L 255.86 203.47 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 305.03 192.35 L 311.83 192.35 L 311.83 199.15 L 305.03 199.15 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 354.19 188.88 L 360.99 188.88 L 360.99 195.68 L 354.19 195.68 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 403.36 179.36 L 410.16 179.36 L 410.16 186.16 L 403.36 186.16 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 452.52 183.69 L 459.32 183.69 L 459.32 190.49 L 452.52 190.49 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 501.69 170.71 L 508.49 170.71 L 508.49 177.51 L 501.69 177.51 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 550.85 165.08 L 557.65 165.08 L 557.65 171.88 L 550.85 171.88 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 600.02 153.39 L 606.82 153.39 L 606.82 160.19 L 600.02 160.19 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 62.6 204.13 L 66.6 212.13 L 58.6 212.13 Z" fill="#BB5566" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 111.76 190.28 L 115.76 198.28 L 107.76 198.28 Z" fill="#BB5566" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 160.93 178.16 L 164.93 186.16 L 156.93 186.16 Z" fill="#BB5566" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 210.09 166.04 L 214.09 174.04 L 206.09 174.04 Z" fill="#BB5566" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 259.26 156.52 L 263.26 164.52 L 255.26 164.52 Z" fill="#BB5566" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 308.43 147.87 L 312.43 155.87 L 304.43 155.87 Z" fill="#BB5566" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 357.59 140.08 L 361.59 148.08 L 353.59 148.08 Z" fill="#BB5566" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 406.76 132.72 L 410.76 140.72 L 402.76 140.72 Z" fill="#BB5566" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 455.92 130.55 L 459.92 138.55 L 451.92 138.55 Z" fill="#BB5566" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 505.09 118.44 L 509.09 126.44 L 501.09 126.44 Z" fill="#BB5566" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 554.25 107.62 L 558.25 115.62 L 550.25 115.62 Z" fill="#BB5566" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 603.42 91.6 L 607.42 99.6 L 599.42 99.6 Z" fill="#BB5566" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `</svg>` && |\n|.
      WHEN `bar-empty`.
        result = `<svg xmlns="http://www.w3.org/2000/svg" width="640" height="400" viewBox="0 0 640 400" role="img" font-family="Helvetica`.
        result = result && `, Arial, sans-serif">` && |\n|.
        result = result && `<title>Revenue per quarter</title>` && |\n|.
        result = result && `<desc>Bar chart without data.</desc>` && |\n|.
        result = result && `<rect x="0" y="0" width="640" height="400" fill="#FFFFFF"/>` && |\n|.
        result = result && `<text x="320" y="23.49" font-size="16" font-weight="bold" text-anchor="middle" fill="#222222">Revenue per quarter</text>` && |\n|.
        result = result && `<text x="320" y="214.6" font-size="12" text-anchor="middle" fill="#444444">No data</text>` && |\n|.
        result = result && `</svg>` && |\n|.
      WHEN `bar-horizontal-grouped`.
        result = `<svg xmlns="http://www.w3.org/2000/svg" width="640" height="400" viewBox="0 0 640 400" role="img" font-family="Helvetica`.
        result = result && `, Arial, sans-serif">` && |\n|.
        result = result && `<title>Revenue per region</title>` && |\n|.
        result = result && `<desc>Horizontal bar chart: 5 categories from Northern Europe and the Baltic states to Eastern Europe, 3 series (ACME Gm`.
        result = result && `bH, Example AG, Sample Corp.), values from 120 to 610.</desc>` && |\n|.
        result = result && `<rect x="0" y="0" width="640" height="400" fill="#FFFFFF"/>` && |\n|.
        result = result && `<text x="320" y="23.49" font-size="16" font-weight="bold" text-anchor="middle" fill="#222222">Revenue per region</text>` && |\n|.
        result = result && `<rect x="171.31" y="375.8" width="10" height="10" fill="#004488"/>` && |\n|.
        result = result && `<text x="187.31" y="385.11" font-size="12" fill="#444444">ACME GmbH</text>` && |\n|.
        result = result && `<rect x="277.98" y="375.8" width="10" height="10" fill="#DDAA33"/>` && |\n|.
        result = result && `<text x="293.98" y="385.11" font-size="12" fill="#444444">Example AG</text>` && |\n|.
        result = result && `<rect x="379.34" y="375.8" width="10" height="10" fill="#BB5566"/>` && |\n|.
        result = result && `<text x="395.34" y="385.11" font-size="12" fill="#444444">Sample Corp.</text>` && |\n|.
        result = result && `<text x="418.05" y="357.82" font-size="12" font-weight="bold" text-anchor="middle" fill="#444444">EUR thousand</text>` && |\n|.
        result = result && `<text x="212.1" y="73.95" font-size="12" text-anchor="end" fill="#444444">Northern Europe and the Baltic states</text>` && |\n|.
        result = result && `<text x="212.1" y="130.82" font-size="12" text-anchor="end" fill="#444444">Central Europe</text>` && |\n|.
        result = result && `<text x="212.1" y="180.5" font-size="12" text-anchor="end" fill="#444444">Southern Europe, Mediterranean</text>` && |\n|.
        result = result && `<text x="212.1" y="194.9" font-size="12" text-anchor="end" fill="#444444">coast and islands</text>` && |\n|.
        result = result && `<text x="212.1" y="244.58" font-size="12" text-anchor="end" fill="#444444">Western Europe</text>` && |\n|.
        result = result && `<text x="212.1" y="301.45" font-size="12" text-anchor="end" fill="#444444">Eastern Europe</text>` && |\n|.
        result = result && `<line x1="275.23" y1="41.2" x2="275.23" y2="325.58" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="332.35" y1="41.2" x2="332.35" y2="325.58" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="389.48" y1="41.2" x2="389.48" y2="325.58" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="446.61" y1="41.2" x2="446.61" y2="325.58" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="503.74" y1="41.2" x2="503.74" y2="325.58" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="560.86" y1="41.2" x2="560.86" y2="325.58" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="617.99" y1="41.2" x2="617.99" y2="325.58" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<text x="218.1" y="340.2" font-size="12" text-anchor="middle" fill="#444444">0</text>` && |\n|.
        result = result && `<text x="275.23" y="340.2" font-size="12" text-anchor="middle" fill="#444444">100</text>` && |\n|.
        result = result && `<text x="332.35" y="340.2" font-size="12" text-anchor="middle" fill="#444444">200</text>` && |\n|.
        result = result && `<text x="389.48" y="340.2" font-size="12" text-anchor="middle" fill="#444444">300</text>` && |\n|.
        result = result && `<text x="446.61" y="340.2" font-size="12" text-anchor="middle" fill="#444444">400</text>` && |\n|.
        result = result && `<text x="503.74" y="340.2" font-size="12" text-anchor="middle" fill="#444444">500</text>` && |\n|.
        result = result && `<text x="560.86" y="340.2" font-size="12" text-anchor="middle" fill="#444444">600</text>` && |\n|.
        result = result && `<text x="617.99" y="340.2" font-size="12" text-anchor="middle" fill="#444444">700</text>` && |\n|.
        result = result && `<rect x="218.1" y="47.39" width="239.94" height="14.17" fill="#004488"/>` && |\n|.
        result = result && `<rect x="218.1" y="62.55" width="177.1" height="14.17" fill="#DDAA33"/>` && |\n|.
        result = result && `<rect x="218.1" y="77.72" width="85.69" height="14.17" fill="#BB5566"/>` && |\n|.
        result = result && `<rect x="218.1" y="104.26" width="348.48" height="14.17" fill="#004488"/>` && |\n|.
        result = result && `<rect x="218.1" y="119.43" width="257.07" height="14.17" fill="#DDAA33"/>` && |\n|.
        result = result && `<rect x="218.1" y="134.6" width="125.68" height="14.17" fill="#BB5566"/>` && |\n|.
        result = result && `<rect x="218.1" y="161.14" width="217.08" height="14.17" fill="#004488"/>` && |\n|.
        result = result && `<rect x="218.1" y="176.31" width="165.67" height="14.17" fill="#DDAA33"/>` && |\n|.
        result = result && `<rect x="218.1" y="191.48" width="148.53" height="14.17" fill="#BB5566"/>` && |\n|.
        result = result && `<rect x="218.1" y="218.02" width="297.06" height="14.17" fill="#004488"/>` && |\n|.
        result = result && `<rect x="218.1" y="233.19" width="274.21" height="14.17" fill="#DDAA33"/>` && |\n|.
        result = result && `<rect x="218.1" y="248.35" width="108.54" height="14.17" fill="#BB5566"/>` && |\n|.
        result = result && `<rect x="218.1" y="274.89" width="165.67" height="14.17" fill="#004488"/>` && |\n|.
        result = result && `<rect x="218.1" y="290.06" width="137.11" height="14.17" fill="#DDAA33"/>` && |\n|.
        result = result && `<rect x="218.1" y="305.23" width="68.55" height="14.17" fill="#BB5566"/>` && |\n|.
        result = result && `<line x1="218.1" y1="41.2" x2="218.1" y2="325.58" stroke="#666666" stroke-width="1"/>` && |\n|.
        result = result && `</svg>` && |\n|.
      WHEN `bar-horizontal-stacked`.
        result = `<svg xmlns="http://www.w3.org/2000/svg" width="640" height="400" viewBox="0 0 640 400" role="img" font-family="Helvetica`.
        result = result && `, Arial, sans-serif">` && |\n|.
        result = result && `<title>Revenue per region, all companies</title>` && |\n|.
        result = result && `<desc>Stacked horizontal bar chart: 5 categories from Northern Europe and the Baltic states to Eastern Europe, 3 series `.
        result = result && `(ACME GmbH, Example AG, Sample Corp.), values from 120 to 610.</desc>` && |\n|.
        result = result && `<rect x="0" y="0" width="640" height="400" fill="#FFFFFF"/>` && |\n|.
        result = result && `<text x="320" y="23.49" font-size="16" font-weight="bold" text-anchor="middle" fill="#222222">Revenue per region, all co`.
        result = result && `mpanies</text>` && |\n|.
        result = result && `<rect x="171.31" y="375.8" width="10" height="10" fill="#004488"/>` && |\n|.
        result = result && `<text x="187.31" y="385.11" font-size="12" fill="#444444">ACME GmbH</text>` && |\n|.
        result = result && `<rect x="277.98" y="375.8" width="10" height="10" fill="#DDAA33"/>` && |\n|.
        result = result && `<text x="293.98" y="385.11" font-size="12" fill="#444444">Example AG</text>` && |\n|.
        result = result && `<rect x="379.34" y="375.8" width="10" height="10" fill="#BB5566"/>` && |\n|.
        result = result && `<text x="395.34" y="385.11" font-size="12" fill="#444444">Sample Corp.</text>` && |\n|.
        result = result && `<text x="12" y="49.82" font-size="12" font-weight="bold" fill="#444444">Region</text>` && |\n|.
        result = result && `<text x="416.38" y="357.82" font-size="12" font-weight="bold" text-anchor="middle" fill="#444444">EUR thousand</text>` && |\n|.
        result = result && `<text x="212.1" y="92.31" font-size="12" text-anchor="end" fill="#444444">Northern Europe and the Baltic states</text>` && |\n|.
        result = result && `<text x="212.1" y="145.1" font-size="12" text-anchor="end" fill="#444444">Central Europe</text>` && |\n|.
        result = result && `<text x="212.1" y="190.7" font-size="12" text-anchor="end" fill="#444444">Southern Europe, Mediterranean</text>` && |\n|.
        result = result && `<text x="212.1" y="205.1" font-size="12" text-anchor="end" fill="#444444">coast and islands</text>` && |\n|.
        result = result && `<text x="212.1" y="250.7" font-size="12" text-anchor="end" fill="#444444">Western Europe</text>` && |\n|.
        result = result && `<text x="212.1" y="303.49" font-size="12" text-anchor="end" fill="#444444">Eastern Europe</text>` && |\n|.
        result = result && `<line x1="274.75" y1="61.6" x2="274.75" y2="325.58" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="331.4" y1="61.6" x2="331.4" y2="325.58" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="388.05" y1="61.6" x2="388.05" y2="325.58" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="444.7" y1="61.6" x2="444.7" y2="325.58" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="501.35" y1="61.6" x2="501.35" y2="325.58" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="558.01" y1="61.6" x2="558.01" y2="325.58" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="614.66" y1="61.6" x2="614.66" y2="325.58" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<text x="218.1" y="340.2" font-size="12" text-anchor="middle" fill="#444444">0</text>` && |\n|.
        result = result && `<text x="274.75" y="340.2" font-size="12" text-anchor="middle" fill="#444444">200</text>` && |\n|.
        result = result && `<text x="331.4" y="340.2" font-size="12" text-anchor="middle" fill="#444444">400</text>` && |\n|.
        result = result && `<text x="388.05" y="340.2" font-size="12" text-anchor="middle" fill="#444444">600</text>` && |\n|.
        result = result && `<text x="444.7" y="340.2" font-size="12" text-anchor="middle" fill="#444444">800</text>` && |\n|.
        result = result && `<text x="501.35" y="340.2" font-size="12" text-anchor="middle" fill="#444444">1000</text>` && |\n|.
        result = result && `<text x="558.01" y="340.2" font-size="12" text-anchor="middle" fill="#444444">1200</text>` && |\n|.
        result = result && `<text x="614.66" y="340.2" font-size="12" text-anchor="middle" fill="#444444">1400</text>` && |\n|.
        result = result && `<rect x="218.1" y="66.88" width="118.97" height="42.24" fill="#004488"/>` && |\n|.
        result = result && `<rect x="337.07" y="66.88" width="87.81" height="42.24" fill="#DDAA33"/>` && |\n|.
        result = result && `<rect x="424.88" y="66.88" width="42.49" height="42.24" fill="#BB5566"/>` && |\n|.
        result = result && `<rect x="218.1" y="119.68" width="172.79" height="42.24" fill="#004488"/>` && |\n|.
        result = result && `<rect x="390.89" y="119.68" width="127.46" height="42.24" fill="#DDAA33"/>` && |\n|.
        result = result && `<rect x="518.35" y="119.68" width="62.32" height="42.24" fill="#BB5566"/>` && |\n|.
        result = result && `<rect x="218.1" y="172.47" width="107.64" height="42.24" fill="#004488"/>` && |\n|.
        result = result && `<rect x="325.74" y="172.47" width="82.14" height="42.24" fill="#DDAA33"/>` && |\n|.
        result = result && `<rect x="407.88" y="172.47" width="73.65" height="42.24" fill="#BB5566"/>` && |\n|.
        result = result && `<rect x="218.1" y="225.27" width="147.29" height="42.24" fill="#004488"/>` && |\n|.
        result = result && `<rect x="365.39" y="225.27" width="135.96" height="42.24" fill="#DDAA33"/>` && |\n|.
        result = result && `<rect x="501.35" y="225.27" width="53.82" height="42.24" fill="#BB5566"/>` && |\n|.
        result = result && `<rect x="218.1" y="278.07" width="82.14" height="42.24" fill="#004488"/>` && |\n|.
        result = result && `<rect x="300.24" y="278.07" width="67.98" height="42.24" fill="#DDAA33"/>` && |\n|.
        result = result && `<rect x="368.22" y="278.07" width="33.99" height="42.24" fill="#BB5566"/>` && |\n|.
        result = result && `<line x1="218.1" y1="61.6" x2="218.1" y2="325.58" stroke="#666666" stroke-width="1"/>` && |\n|.
        result = result && `</svg>` && |\n|.
      WHEN `bar-horizontal`.
        result = `<svg xmlns="http://www.w3.org/2000/svg" width="640" height="400" viewBox="0 0 640 400" role="img" font-family="Helvetica`.
        result = result && `, Arial, sans-serif">` && |\n|.
        result = result && `<title>Units sold per product</title>` && |\n|.
        result = result && `<desc>Horizontal bar chart: 12 categories from Centrifugal pump CP-100 stainless to Service contract, one year, 1 series`.
        result = result && ` (Units), values from 45 to 710.</desc>` && |\n|.
        result = result && `<rect x="0" y="0" width="640" height="400" fill="#FFFFFF"/>` && |\n|.
        result = result && `<text x="320" y="23.49" font-size="16" font-weight="bold" text-anchor="middle" fill="#222222">Units sold per product</te`.
        result = result && `xt>` && |\n|.
        result = result && `<text x="410.7" y="382.22" font-size="12" font-weight="bold" text-anchor="middle" fill="#444444">Units</text>` && |\n|.
        result = result && `<text x="197.4" y="58.37" font-size="12" text-anchor="end" fill="#444444">Centrifugal pump CP-100 stainless</text>` && |\n|.
        result = result && `<text x="197.4" y="84.11" font-size="12" text-anchor="end" fill="#444444">Submersible pump SP-20</text>` && |\n|.
        result = result && `<text x="197.4" y="109.84" font-size="12" text-anchor="end" fill="#444444">Valve block VB-7 with sensor</text>` && |\n|.
        result = result && `<text x="197.4" y="135.57" font-size="12" text-anchor="end" fill="#444444">Pressure gauge PG-1</text>` && |\n|.
        result = result && `<text x="197.4" y="161.3" font-size="12" text-anchor="end" fill="#444444">Flow meter FM-300 digital</text>` && |\n|.
        result = result && `<text x="197.4" y="187.03" font-size="12" text-anchor="end" fill="#444444">Pipe fitting set, 24 parts</text>` && |\n|.
        result = result && `<text x="197.4" y="212.77" font-size="12" text-anchor="end" fill="#444444">Control unit CU-5 with display</text>` && |\n|.
        result = result && `<text x="197.4" y="238.5" font-size="12" text-anchor="end" fill="#444444">Seal kit SK-12</text>` && |\n|.
        result = result && `<text x="197.4" y="264.23" font-size="12" text-anchor="end" fill="#444444">Filter cartridge FC-80 fine</text>` && |\n|.
        result = result && `<text x="197.4" y="289.96" font-size="12" text-anchor="end" fill="#444444">Motor M-1.5 kW three-phase</text>` && |\n|.
        result = result && `<text x="197.4" y="315.69" font-size="12" text-anchor="end" fill="#444444">Mounting bracket MB-2</text>` && |\n|.
        result = result && `<text x="197.4" y="341.43" font-size="12" text-anchor="end" fill="#444444">Service contract, one year</text>` && |\n|.
        result = result && `<line x1="255.22" y1="41.2" x2="255.22" y2="349.98" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="307.05" y1="41.2" x2="307.05" y2="349.98" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="358.87" y1="41.2" x2="358.87" y2="349.98" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="410.7" y1="41.2" x2="410.7" y2="349.98" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="462.52" y1="41.2" x2="462.52" y2="349.98" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="514.34" y1="41.2" x2="514.34" y2="349.98" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="566.17" y1="41.2" x2="566.17" y2="349.98" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="617.99" y1="41.2" x2="617.99" y2="349.98" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<text x="203.4" y="364.6" font-size="12" text-anchor="middle" fill="#444444">0</text>` && |\n|.
        result = result && `<text x="255.22" y="364.6" font-size="12" text-anchor="middle" fill="#444444">100</text>` && |\n|.
        result = result && `<text x="307.05" y="364.6" font-size="12" text-anchor="middle" fill="#444444">200</text>` && |\n|.
        result = result && `<text x="358.87" y="364.6" font-size="12" text-anchor="middle" fill="#444444">300</text>` && |\n|.
        result = result && `<text x="410.7" y="364.6" font-size="12" text-anchor="middle" fill="#444444">400</text>` && |\n|.
        result = result && `<text x="462.52" y="364.6" font-size="12" text-anchor="middle" fill="#444444">500</text>` && |\n|.
        result = result && `<text x="514.34" y="364.6" font-size="12" text-anchor="middle" fill="#444444">600</text>` && |\n|.
        result = result && `<text x="566.17" y="364.6" font-size="12" text-anchor="middle" fill="#444444">700</text>` && |\n|.
        result = result && `<text x="617.99" y="364.6" font-size="12" text-anchor="middle" fill="#444444">800</text>` && |\n|.
        result = result && `<rect x="203.4" y="43.77" width="176.2" height="20.59" fill="#004488"/>` && |\n|.
        result = result && `<rect x="203.4" y="69.51" width="64.78" height="20.59" fill="#004488"/>` && |\n|.
        result = result && `<rect x="203.4" y="95.24" width="108.83" height="20.59" fill="#004488"/>` && |\n|.
        result = result && `<rect x="203.4" y="120.97" width="248.76" height="20.59" fill="#004488"/>` && |\n|.
        result = result && `<rect x="203.4" y="146.7" width="49.23" height="20.59" fill="#004488"/>` && |\n|.
        result = result && `<rect x="203.4" y="172.43" width="321.31" height="20.59" fill="#004488"/>` && |\n|.
        result = result && `<rect x="203.4" y="198.17" width="77.74" height="20.59" fill="#004488"/>` && |\n|.
        result = result && `<rect x="203.4" y="223.9" width="367.95" height="20.59" fill="#004488"/>` && |\n|.
        result = result && `<rect x="203.4" y="249.63" width="202.11" height="20.59" fill="#004488"/>` && |\n|.
        result = result && `<rect x="203.4" y="275.36" width="31.09" height="20.59" fill="#004488"/>` && |\n|.
        result = result && `<rect x="203.4" y="301.09" width="142.52" height="20.59" fill="#004488"/>` && |\n|.
        result = result && `<rect x="203.4" y="326.83" width="23.32" height="20.59" fill="#004488"/>` && |\n|.
        result = result && `<line x1="203.4" y1="41.2" x2="203.4" y2="349.98" stroke="#666666" stroke-width="1"/>` && |\n|.
        result = result && `</svg>` && |\n|.
      WHEN `bar-long-labels`.
        result = `<svg xmlns="http://www.w3.org/2000/svg" width="640" height="400" viewBox="0 0 640 400" role="img" font-family="Helvetica`.
        result = result && `, Arial, sans-serif">` && |\n|.
        result = result && `<title>Units sold per product</title>` && |\n|.
        result = result && `<desc>Bar chart: 12 categories from Centrifugal pump CP-100 stainless to Service contract, one year, 1 series (Units), v`.
        result = result && `alues from 45 to 710.</desc>` && |\n|.
        result = result && `<rect x="0" y="0" width="640" height="400" fill="#FFFFFF"/>` && |\n|.
        result = result && `<text x="320" y="23.49" font-size="16" font-weight="bold" text-anchor="middle" fill="#222222">Units sold per product</te`.
        result = result && `xt>` && |\n|.
        result = result && `<text x="12" y="49.82" font-size="12" font-weight="bold" fill="#444444">Units</text>` && |\n|.
        result = result && `<text x="333.01" y="382.22" font-size="12" font-weight="bold" text-anchor="middle" fill="#444444">Product</text>` && |\n|.
        result = result && `<line x1="38.02" y1="268.17" x2="628" y2="268.17" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="38.02" y1="200.75" x2="628" y2="200.75" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="38.02" y1="133.33" x2="628" y2="133.33" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="38.02" y1="65.91" x2="628" y2="65.91" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<text x="32.02" y="339.89" font-size="12" text-anchor="end" fill="#444444">0</text>` && |\n|.
        result = result && `<text x="32.02" y="272.47" font-size="12" text-anchor="end" fill="#444444">200</text>` && |\n|.
        result = result && `<text x="32.02" y="205.05" font-size="12" text-anchor="end" fill="#444444">400</text>` && |\n|.
        result = result && `<text x="32.02" y="137.64" font-size="12" text-anchor="end" fill="#444444">600</text>` && |\n|.
        result = result && `<text x="32.02" y="70.22" font-size="12" text-anchor="end" fill="#444444">800</text>` && |\n|.
        result = result && `<text x="62.6" y="350.2" font-size="12" text-anchor="middle" fill="#444444">Centri...</text>` && |\n|.
        result = result && `<text x="62.6" y="364.6" font-size="12" text-anchor="middle" fill="#444444">pump...</text>` && |\n|.
        result = result && `<text x="111.76" y="350.2" font-size="12" text-anchor="middle" fill="#444444">Subm...</text>` && |\n|.
        result = result && `<text x="111.76" y="364.6" font-size="12" text-anchor="middle" fill="#444444">pump...</text>` && |\n|.
        result = result && `<text x="160.93" y="350.2" font-size="12" text-anchor="middle" fill="#444444">Valve</text>` && |\n|.
        result = result && `<text x="160.93" y="364.6" font-size="12" text-anchor="middle" fill="#444444">block...</text>` && |\n|.
        result = result && `<text x="210.09" y="350.2" font-size="12" text-anchor="middle" fill="#444444">Press...</text>` && |\n|.
        result = result && `<text x="210.09" y="364.6" font-size="12" text-anchor="middle" fill="#444444">gaug...</text>` && |\n|.
        result = result && `<text x="259.26" y="350.2" font-size="12" text-anchor="middle" fill="#444444">Flow</text>` && |\n|.
        result = result && `<text x="259.26" y="364.6" font-size="12" text-anchor="middle" fill="#444444">meter...</text>` && |\n|.
        result = result && `<text x="308.43" y="350.2" font-size="12" text-anchor="middle" fill="#444444">Pipe</text>` && |\n|.
        result = result && `<text x="308.43" y="364.6" font-size="12" text-anchor="middle" fill="#444444">fitting...</text>` && |\n|.
        result = result && `<text x="357.59" y="350.2" font-size="12" text-anchor="middle" fill="#444444">Control</text>` && |\n|.
        result = result && `<text x="357.59" y="364.6" font-size="12" text-anchor="middle" fill="#444444">unit C...</text>` && |\n|.
        result = result && `<text x="406.76" y="350.2" font-size="12" text-anchor="middle" fill="#444444">Seal kit</text>` && |\n|.
        result = result && `<text x="406.76" y="364.6" font-size="12" text-anchor="middle" fill="#444444">SK-12</text>` && |\n|.
        result = result && `<text x="455.92" y="350.2" font-size="12" text-anchor="middle" fill="#444444">Filter</text>` && |\n|.
        result = result && `<text x="455.92" y="364.6" font-size="12" text-anchor="middle" fill="#444444">cartri...</text>` && |\n|.
        result = result && `<text x="505.09" y="350.2" font-size="12" text-anchor="middle" fill="#444444">Motor</text>` && |\n|.
        result = result && `<text x="505.09" y="364.6" font-size="12" text-anchor="middle" fill="#444444">M-1.5...</text>` && |\n|.
        result = result && `<text x="554.25" y="350.2" font-size="12" text-anchor="middle" fill="#444444">Moun...</text>` && |\n|.
        result = result && `<text x="554.25" y="364.6" font-size="12" text-anchor="middle" fill="#444444">brack...</text>` && |\n|.
        result = result && `<text x="603.42" y="350.2" font-size="12" text-anchor="middle" fill="#444444">Service</text>` && |\n|.
        result = result && `<text x="603.42" y="364.6" font-size="12" text-anchor="middle" fill="#444444">contr...</text>` && |\n|.
        result = result && `<rect x="42.93" y="220.97" width="39.33" height="114.61" fill="#004488"/>` && |\n|.
        result = result && `<rect x="92.1" y="293.45" width="39.33" height="42.14" fill="#004488"/>` && |\n|.
        result = result && `<rect x="141.26" y="264.79" width="39.33" height="70.79" fill="#004488"/>` && |\n|.
        result = result && `<rect x="190.43" y="173.78" width="39.33" height="161.81" fill="#004488"/>` && |\n|.
        result = result && `<rect x="239.59" y="303.56" width="39.33" height="32.02" fill="#004488"/>` && |\n|.
        result = result && `<rect x="288.76" y="126.59" width="39.33" height="209" fill="#004488"/>` && |\n|.
        result = result && `<rect x="337.92" y="285.02" width="39.33" height="50.56" fill="#004488"/>` && |\n|.
        result = result && `<rect x="387.09" y="96.25" width="39.33" height="239.34" fill="#004488"/>` && |\n|.
        result = result && `<rect x="436.26" y="204.12" width="39.33" height="131.47" fill="#004488"/>` && |\n|.
        result = result && `<rect x="485.42" y="315.36" width="39.33" height="20.23" fill="#004488"/>` && |\n|.
        result = result && `<rect x="534.59" y="242.88" width="39.33" height="92.7" fill="#004488"/>` && |\n|.
        result = result && `<rect x="583.75" y="320.41" width="39.33" height="15.17" fill="#004488"/>` && |\n|.
        result = result && `<line x1="38.02" y1="335.58" x2="628" y2="335.58" stroke="#666666" stroke-width="1"/>` && |\n|.
        result = result && `</svg>` && |\n|.
      WHEN `bar-negative`.
        result = `<svg xmlns="http://www.w3.org/2000/svg" width="640" height="400" viewBox="0 0 640 400" role="img" font-family="Helvetica`.
        result = result && `, Arial, sans-serif">` && |\n|.
        result = result && `<title>Profit per month</title>` && |\n|.
        result = result && `<desc>Bar chart: 6 categories from January to June, 2 series (ACME GmbH, Example AG), values from -110 to 150.</desc>` && |\n|.
        result = result && `<rect x="0" y="0" width="640" height="400" fill="#FFFFFF"/>` && |\n|.
        result = result && `<text x="320" y="23.49" font-size="16" font-weight="bold" text-anchor="middle" fill="#222222">Profit per month</text>` && |\n|.
        result = result && `<rect x="224.99" y="375.8" width="10" height="10" fill="#004488"/>` && |\n|.
        result = result && `<text x="240.99" y="385.11" font-size="12" fill="#444444">ACME GmbH</text>` && |\n|.
        result = result && `<rect x="331.66" y="375.8" width="10" height="10" fill="#DDAA33"/>` && |\n|.
        result = result && `<text x="347.66" y="385.11" font-size="12" fill="#444444">Example AG</text>` && |\n|.
        result = result && `<text x="12" y="49.82" font-size="12" font-weight="bold" fill="#444444">EUR thousand</text>` && |\n|.
        result = result && `<line x1="42.01" y1="345.98" x2="628" y2="345.98" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="42.01" y1="299.3" x2="628" y2="299.3" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="42.01" y1="252.63" x2="628" y2="252.63" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="42.01" y1="159.27" x2="628" y2="159.27" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="42.01" y1="112.59" x2="628" y2="112.59" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="42.01" y1="65.91" x2="628" y2="65.91" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<text x="36.01" y="350.29" font-size="12" text-anchor="end" fill="#444444">-150</text>` && |\n|.
        result = result && `<text x="36.01" y="303.61" font-size="12" text-anchor="end" fill="#444444">-100</text>` && |\n|.
        result = result && `<text x="36.01" y="256.93" font-size="12" text-anchor="end" fill="#444444">-50</text>` && |\n|.
        result = result && `<text x="36.01" y="210.25" font-size="12" text-anchor="end" fill="#444444">0</text>` && |\n|.
        result = result && `<text x="36.01" y="163.57" font-size="12" text-anchor="end" fill="#444444">50</text>` && |\n|.
        result = result && `<text x="36.01" y="116.9" font-size="12" text-anchor="end" fill="#444444">100</text>` && |\n|.
        result = result && `<text x="36.01" y="70.22" font-size="12" text-anchor="end" fill="#444444">150</text>` && |\n|.
        result = result && `<text x="90.84" y="360.6" font-size="12" text-anchor="middle" fill="#444444">January</text>` && |\n|.
        result = result && `<text x="188.51" y="360.6" font-size="12" text-anchor="middle" fill="#444444">February</text>` && |\n|.
        result = result && `<text x="286.17" y="360.6" font-size="12" text-anchor="middle" fill="#444444">March</text>` && |\n|.
        result = result && `<text x="383.84" y="360.6" font-size="12" text-anchor="middle" fill="#444444">April</text>` && |\n|.
        result = result && `<text x="481.5" y="360.6" font-size="12" text-anchor="middle" fill="#444444">May</text>` && |\n|.
        result = result && `<text x="579.17" y="360.6" font-size="12" text-anchor="middle" fill="#444444">June</text>` && |\n|.
        result = result && `<rect x="52.28" y="93.92" width="38.07" height="112.03" fill="#004488"/>` && |\n|.
        result = result && `<rect x="91.34" y="121.92" width="38.07" height="84.02" fill="#DDAA33"/>` && |\n|.
        result = result && `<rect x="149.94" y="205.95" width="38.07" height="42.01" fill="#004488"/>` && |\n|.
        result = result && `<rect x="189.01" y="177.94" width="38.07" height="28.01" fill="#DDAA33"/>` && |\n|.
        result = result && `<rect x="247.61" y="131.26" width="38.07" height="74.69" fill="#004488"/>` && |\n|.
        result = result && `<rect x="286.67" y="205.95" width="38.07" height="56.02" fill="#DDAA33"/>` && |\n|.
        result = result && `<rect x="345.27" y="205.95" width="38.07" height="102.69" fill="#004488"/>` && |\n|.
        result = result && `<rect x="384.34" y="205.95" width="38.07" height="18.67" fill="#DDAA33"/>` && |\n|.
        result = result && `<rect x="442.94" y="149.93" width="38.07" height="56.02" fill="#004488"/>` && |\n|.
        result = result && `<rect x="482" y="103.25" width="38.07" height="102.69" fill="#DDAA33"/>` && |\n|.
        result = result && `<rect x="540.6" y="65.91" width="38.07" height="140.04" fill="#004488"/>` && |\n|.
        result = result && `<rect x="579.67" y="117.26" width="38.07" height="88.69" fill="#DDAA33"/>` && |\n|.
        result = result && `<line x1="42.01" y1="205.95" x2="628" y2="205.95" stroke="#666666" stroke-width="1"/>` && |\n|.
        result = result && `</svg>` && |\n|.
      WHEN `bar-one-series`.
        result = `<svg xmlns="http://www.w3.org/2000/svg" width="640" height="400" viewBox="0 0 640 400" role="img" font-family="Helvetica`.
        result = result && `, Arial, sans-serif">` && |\n|.
        result = result && `<title>Revenue of ACME GmbH per quarter</title>` && |\n|.
        result = result && `<desc>Bar chart: 4 categories from Q1 to Q4, 1 series (ACME GmbH), values from 1.200,5 to 1.625.</desc>` && |\n|.
        result = result && `<rect x="0" y="0" width="640" height="400" fill="#FFFFFF"/>` && |\n|.
        result = result && `<text x="320" y="23.49" font-size="16" font-weight="bold" text-anchor="middle" fill="#222222">Revenue of ACME GmbH per q`.
        result = result && `uarter</text>` && |\n|.
        result = result && `<text x="12" y="49.82" font-size="12" font-weight="bold" fill="#444444">EUR</text>` && |\n|.
        result = result && `<line x1="48.02" y1="336.55" x2="628" y2="336.55" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="48.02" y1="302.72" x2="628" y2="302.72" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="48.02" y1="268.89" x2="628" y2="268.89" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="48.02" y1="235.06" x2="628" y2="235.06" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="48.02" y1="201.23" x2="628" y2="201.23" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="48.02" y1="167.4" x2="628" y2="167.4" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="48.02" y1="133.57" x2="628" y2="133.57" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="48.02" y1="99.74" x2="628" y2="99.74" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="48.02" y1="65.91" x2="628" y2="65.91" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<text x="42.02" y="374.69" font-size="12" text-anchor="end" fill="#444444">0</text>` && |\n|.
        result = result && `<text x="42.02" y="340.86" font-size="12" text-anchor="end" fill="#444444">200</text>` && |\n|.
        result = result && `<text x="42.02" y="307.03" font-size="12" text-anchor="end" fill="#444444">400</text>` && |\n|.
        result = result && `<text x="42.02" y="273.2" font-size="12" text-anchor="end" fill="#444444">600</text>` && |\n|.
        result = result && `<text x="42.02" y="239.37" font-size="12" text-anchor="end" fill="#444444">800</text>` && |\n|.
        result = result && `<text x="42.02" y="205.54" font-size="12" text-anchor="end" fill="#444444">1.000</text>` && |\n|.
        result = result && `<text x="42.02" y="171.71" font-size="12" text-anchor="end" fill="#444444">1.200</text>` && |\n|.
        result = result && `<text x="42.02" y="137.88" font-size="12" text-anchor="end" fill="#444444">1.400</text>` && |\n|.
        result = result && `<text x="42.02" y="104.05" font-size="12" text-anchor="end" fill="#444444">1.600</text>` && |\n|.
        result = result && `<text x="42.02" y="70.22" font-size="12" text-anchor="end" fill="#444444">1.800</text>` && |\n|.
        result = result && `<text x="120.52" y="385" font-size="12" text-anchor="middle" fill="#444444">Q1</text>` && |\n|.
        result = result && `<text x="265.52" y="385" font-size="12" text-anchor="middle" fill="#444444">Q2</text>` && |\n|.
        result = result && `<text x="410.51" y="385" font-size="12" text-anchor="middle" fill="#444444">Q3</text>` && |\n|.
        result = result && `<text x="555.5" y="385" font-size="12" text-anchor="middle" fill="#444444">Q4</text>` && |\n|.
        result = result && `<rect x="62.52" y="167.32" width="116" height="203.07" fill="#004488"/>` && |\n|.
        result = result && `<rect x="207.52" y="128.49" width="116" height="241.89" fill="#004488"/>` && |\n|.
        result = result && `<rect x="352.51" y="148.67" width="116" height="221.72" fill="#004488"/>` && |\n|.
        result = result && `<rect x="497.51" y="95.51" width="116" height="274.87" fill="#004488"/>` && |\n|.
        result = result && `<line x1="48.02" y1="370.38" x2="628" y2="370.38" stroke="#666666" stroke-width="1"/>` && |\n|.
        result = result && `</svg>` && |\n|.
      WHEN `bar-small`.
        result = `<svg xmlns="http://www.w3.org/2000/svg" width="320" height="200" viewBox="0 0 320 200" role="img" font-family="Helvetica`.
        result = result && `, Arial, sans-serif">` && |\n|.
        result = result && `<title>Revenue per quarter of the three companies, in EUR</title>` && |\n|.
        result = result && `<desc>Bar chart: 4 categories from Q1 to Q4, 3 series (ACME GmbH, Example AG, Sample Corp.), values from 640 to 1.625.</`.
        result = result && `desc>` && |\n|.
        result = result && `<rect x="0" y="0" width="320" height="200" fill="#FFFFFF"/>` && |\n|.
        result = result && `<text x="160" y="23.49" font-size="16" font-weight="bold" text-anchor="middle" fill="#222222">Revenue per quarter of the`.
        result = result && ` three co...</text>` && |\n|.
        result = result && `<rect x="64.99" y="161.4" width="10" height="10" fill="#004488"/>` && |\n|.
        result = result && `<text x="80.99" y="170.71" font-size="12" fill="#444444">ACME GmbH</text>` && |\n|.
        result = result && `<rect x="171.66" y="161.4" width="10" height="10" fill="#DDAA33"/>` && |\n|.
        result = result && `<text x="187.66" y="170.71" font-size="12" fill="#444444">Example AG</text>` && |\n|.
        result = result && `<rect x="115.32" y="175.8" width="10" height="10" fill="#BB5566"/>` && |\n|.
        result = result && `<text x="131.32" y="185.11" font-size="12" fill="#444444">Sample Corp.</text>` && |\n|.
        result = result && `<text x="12" y="49.82" font-size="12" font-weight="bold" fill="#444444">EUR</text>` && |\n|.
        result = result && `<line x1="48.02" y1="98.75" x2="308" y2="98.75" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="48.02" y1="65.91" x2="308" y2="65.91" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<text x="42.02" y="135.89" font-size="12" text-anchor="end" fill="#444444">0</text>` && |\n|.
        result = result && `<text x="42.02" y="103.05" font-size="12" text-anchor="end" fill="#444444">1.000</text>` && |\n|.
        result = result && `<text x="42.02" y="70.22" font-size="12" text-anchor="end" fill="#444444">2.000</text>` && |\n|.
        result = result && `<text x="80.52" y="146.2" font-size="12" text-anchor="middle" fill="#444444">Q1</text>` && |\n|.
        result = result && `<text x="145.51" y="146.2" font-size="12" text-anchor="middle" fill="#444444">Q2</text>` && |\n|.
        result = result && `<text x="210.51" y="146.2" font-size="12" text-anchor="middle" fill="#444444">Q3</text>` && |\n|.
        result = result && `<text x="275.5" y="146.2" font-size="12" text-anchor="middle" fill="#444444">Q4</text>` && |\n|.
        result = result && `<rect x="55.02" y="92.16" width="16.33" height="39.42" fill="#004488"/>` && |\n|.
        result = result && `<rect x="72.36" y="99.4" width="16.33" height="32.18" fill="#DDAA33"/>` && |\n|.
        result = result && `<rect x="89.69" y="110.57" width="16.33" height="21.02" fill="#BB5566"/>` && |\n|.
        result = result && `<rect x="120.02" y="84.63" width="16.33" height="46.96" fill="#004488"/>` && |\n|.
        result = result && `<rect x="137.35" y="95.29" width="16.33" height="36.29" fill="#DDAA33"/>` && |\n|.
        result = result && `<rect x="154.68" y="107.92" width="16.33" height="23.66" fill="#BB5566"/>` && |\n|.
        result = result && `<rect x="185.01" y="88.54" width="16.33" height="43.04" fill="#004488"/>` && |\n|.
        result = result && `<rect x="202.34" y="90.86" width="16.33" height="40.72" fill="#DDAA33"/>` && |\n|.
        result = result && `<rect x="219.67" y="108.93" width="16.33" height="22.66" fill="#BB5566"/>` && |\n|.
        result = result && `<rect x="250.01" y="78.22" width="16.33" height="53.36" fill="#004488"/>` && |\n|.
        result = result && `<rect x="267.34" y="85.92" width="16.33" height="45.66" fill="#DDAA33"/>` && |\n|.
        result = result && `<rect x="284.67" y="104.98" width="16.33" height="26.61" fill="#BB5566"/>` && |\n|.
        result = result && `<line x1="48.02" y1="131.58" x2="308" y2="131.58" stroke="#666666" stroke-width="1"/>` && |\n|.
        result = result && `</svg>` && |\n|.
      WHEN `bar-stacked-negative`.
        result = `<svg xmlns="http://www.w3.org/2000/svg" width="640" height="400" viewBox="0 0 640 400" role="img" font-family="Helvetica`.
        result = result && `, Arial, sans-serif">` && |\n|.
        result = result && `<title>Profit per month, both companies</title>` && |\n|.
        result = result && `<desc>Stacked bar chart: 6 categories from January to June, 2 series (ACME GmbH, Example AG), values from -110 to 150.</`.
        result = result && `desc>` && |\n|.
        result = result && `<rect x="0" y="0" width="640" height="400" fill="#FFFFFF"/>` && |\n|.
        result = result && `<text x="320" y="23.49" font-size="16" font-weight="bold" text-anchor="middle" fill="#222222">Profit per month, both com`.
        result = result && `panies</text>` && |\n|.
        result = result && `<rect x="224.99" y="375.8" width="10" height="10" fill="#004488"/>` && |\n|.
        result = result && `<text x="240.99" y="385.11" font-size="12" fill="#444444">ACME GmbH</text>` && |\n|.
        result = result && `<rect x="331.66" y="375.8" width="10" height="10" fill="#DDAA33"/>` && |\n|.
        result = result && `<text x="347.66" y="385.11" font-size="12" fill="#444444">Example AG</text>` && |\n|.
        result = result && `<text x="12" y="49.82" font-size="12" font-weight="bold" fill="#444444">EUR thousand</text>` && |\n|.
        result = result && `<line x1="42.01" y1="345.98" x2="628" y2="345.98" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="42.01" y1="289.97" x2="628" y2="289.97" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="42.01" y1="177.94" x2="628" y2="177.94" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="42.01" y1="121.92" x2="628" y2="121.92" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="42.01" y1="65.91" x2="628" y2="65.91" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<text x="36.01" y="350.29" font-size="12" text-anchor="end" fill="#444444">-200</text>` && |\n|.
        result = result && `<text x="36.01" y="294.28" font-size="12" text-anchor="end" fill="#444444">-100</text>` && |\n|.
        result = result && `<text x="36.01" y="238.26" font-size="12" text-anchor="end" fill="#444444">0</text>` && |\n|.
        result = result && `<text x="36.01" y="182.25" font-size="12" text-anchor="end" fill="#444444">100</text>` && |\n|.
        result = result && `<text x="36.01" y="126.23" font-size="12" text-anchor="end" fill="#444444">200</text>` && |\n|.
        result = result && `<text x="36.01" y="70.22" font-size="12" text-anchor="end" fill="#444444">300</text>` && |\n|.
        result = result && `<text x="90.84" y="360.6" font-size="12" text-anchor="middle" fill="#444444">January</text>` && |\n|.
        result = result && `<text x="188.51" y="360.6" font-size="12" text-anchor="middle" fill="#444444">February</text>` && |\n|.
        result = result && `<text x="286.17" y="360.6" font-size="12" text-anchor="middle" fill="#444444">March</text>` && |\n|.
        result = result && `<text x="383.84" y="360.6" font-size="12" text-anchor="middle" fill="#444444">April</text>` && |\n|.
        result = result && `<text x="481.5" y="360.6" font-size="12" text-anchor="middle" fill="#444444">May</text>` && |\n|.
        result = result && `<text x="579.17" y="360.6" font-size="12" text-anchor="middle" fill="#444444">June</text>` && |\n|.
        result = result && `<rect x="51.78" y="166.74" width="78.13" height="67.22" fill="#004488"/>` && |\n|.
        result = result && `<rect x="51.78" y="116.32" width="78.13" height="50.41" fill="#DDAA33"/>` && |\n|.
        result = result && `<rect x="149.44" y="233.95" width="78.13" height="25.21" fill="#004488"/>` && |\n|.
        result = result && `<rect x="149.44" y="217.15" width="78.13" height="16.8" fill="#DDAA33"/>` && |\n|.
        result = result && `<rect x="247.11" y="189.14" width="78.13" height="44.81" fill="#004488"/>` && |\n|.
        result = result && `<rect x="247.11" y="233.95" width="78.13" height="33.61" fill="#DDAA33"/>` && |\n|.
        result = result && `<rect x="344.77" y="233.95" width="78.13" height="61.62" fill="#004488"/>` && |\n|.
        result = result && `<rect x="344.77" y="295.57" width="78.13" height="11.2" fill="#DDAA33"/>` && |\n|.
        result = result && `<rect x="442.44" y="200.34" width="78.13" height="33.61" fill="#004488"/>` && |\n|.
        result = result && `<rect x="442.44" y="138.73" width="78.13" height="61.62" fill="#DDAA33"/>` && |\n|.
        result = result && `<rect x="540.1" y="149.93" width="78.13" height="84.02" fill="#004488"/>` && |\n|.
        result = result && `<rect x="540.1" y="96.72" width="78.13" height="53.21" fill="#DDAA33"/>` && |\n|.
        result = result && `<line x1="42.01" y1="233.95" x2="628" y2="233.95" stroke="#666666" stroke-width="1"/>` && |\n|.
        result = result && `</svg>` && |\n|.
      WHEN `bar-stacked`.
        result = `<svg xmlns="http://www.w3.org/2000/svg" width="640" height="400" viewBox="0 0 640 400" role="img" font-family="Helvetica`.
        result = result && `, Arial, sans-serif">` && |\n|.
        result = result && `<title>Revenue per quarter, all companies</title>` && |\n|.
        result = result && `<desc>Stacked bar chart: 4 categories from Q1 to Q4, 3 series (ACME GmbH, Example AG, Sample Corp.), values from 640 to `.
        result = result && `1.625.</desc>` && |\n|.
        result = result && `<rect x="0" y="0" width="640" height="400" fill="#FFFFFF"/>` && |\n|.
        result = result && `<text x="320" y="23.49" font-size="16" font-weight="bold" text-anchor="middle" fill="#222222">Revenue per quarter, all c`.
        result = result && `ompanies</text>` && |\n|.
        result = result && `<rect x="171.31" y="375.8" width="10" height="10" fill="#004488"/>` && |\n|.
        result = result && `<text x="187.31" y="385.11" font-size="12" fill="#444444">ACME GmbH</text>` && |\n|.
        result = result && `<rect x="277.98" y="375.8" width="10" height="10" fill="#DDAA33"/>` && |\n|.
        result = result && `<text x="293.98" y="385.11" font-size="12" fill="#444444">Example AG</text>` && |\n|.
        result = result && `<rect x="379.34" y="375.8" width="10" height="10" fill="#BB5566"/>` && |\n|.
        result = result && `<text x="395.34" y="385.11" font-size="12" fill="#444444">Sample Corp.</text>` && |\n|.
        result = result && `<text x="12" y="49.82" font-size="12" font-weight="bold" fill="#444444">EUR</text>` && |\n|.
        result = result && `<line x1="48.02" y1="275.97" x2="628" y2="275.97" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="48.02" y1="205.95" x2="628" y2="205.95" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="48.02" y1="135.93" x2="628" y2="135.93" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="48.02" y1="65.91" x2="628" y2="65.91" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<text x="42.02" y="350.29" font-size="12" text-anchor="end" fill="#444444">0</text>` && |\n|.
        result = result && `<text x="42.02" y="280.27" font-size="12" text-anchor="end" fill="#444444">1.000</text>` && |\n|.
        result = result && `<text x="42.02" y="210.25" font-size="12" text-anchor="end" fill="#444444">2.000</text>` && |\n|.
        result = result && `<text x="42.02" y="140.24" font-size="12" text-anchor="end" fill="#444444">3.000</text>` && |\n|.
        result = result && `<text x="42.02" y="70.22" font-size="12" text-anchor="end" fill="#444444">4.000</text>` && |\n|.
        result = result && `<text x="120.52" y="360.6" font-size="12" text-anchor="middle" fill="#444444">Q1</text>` && |\n|.
        result = result && `<text x="265.52" y="360.6" font-size="12" text-anchor="middle" fill="#444444">Q2</text>` && |\n|.
        result = result && `<text x="410.51" y="360.6" font-size="12" text-anchor="middle" fill="#444444">Q3</text>` && |\n|.
        result = result && `<text x="555.5" y="360.6" font-size="12" text-anchor="middle" fill="#444444">Q4</text>` && |\n|.
        result = result && `<rect x="62.52" y="261.93" width="116" height="84.06" fill="#004488"/>` && |\n|.
        result = result && `<rect x="62.52" y="193.31" width="116" height="68.62" fill="#DDAA33"/>` && |\n|.
        result = result && `<rect x="62.52" y="148.5" width="116" height="44.81" fill="#BB5566"/>` && |\n|.
        result = result && `<rect x="207.52" y="245.86" width="116" height="100.13" fill="#004488"/>` && |\n|.
        result = result && `<rect x="207.52" y="168.47" width="116" height="77.39" fill="#DDAA33"/>` && |\n|.
        result = result && `<rect x="207.52" y="118.02" width="116" height="50.45" fill="#BB5566"/>` && |\n|.
        result = result && `<rect x="352.51" y="254.21" width="116" height="91.78" fill="#004488"/>` && |\n|.
        result = result && `<rect x="352.51" y="167.38" width="116" height="86.82" fill="#DDAA33"/>` && |\n|.
        result = result && `<rect x="352.51" y="119.07" width="116" height="48.31" fill="#BB5566"/>` && |\n|.
        result = result && `<rect x="497.51" y="232.2" width="116" height="113.78" fill="#004488"/>` && |\n|.
        result = result && `<rect x="497.51" y="134.84" width="116" height="97.36" fill="#DDAA33"/>` && |\n|.
        result = result && `<rect x="497.51" y="78.11" width="116" height="56.73" fill="#BB5566"/>` && |\n|.
        result = result && `<line x1="48.02" y1="345.98" x2="628" y2="345.98" stroke="#666666" stroke-width="1"/>` && |\n|.
        result = result && `</svg>` && |\n|.
      WHEN `bar-three-series`.
        result = `<svg xmlns="http://www.w3.org/2000/svg" width="640" height="400" viewBox="0 0 640 400" role="img" font-family="Helvetica`.
        result = result && `, Arial, sans-serif">` && |\n|.
        result = result && `<title>Revenue per quarter</title>` && |\n|.
        result = result && `<desc>Bar chart: 4 categories from Q1 to Q4, 3 series (ACME GmbH, Example AG, Sample Corp.), values from 640 to 1.625.</`.
        result = result && `desc>` && |\n|.
        result = result && `<rect x="0" y="0" width="640" height="400" fill="#FFFFFF"/>` && |\n|.
        result = result && `<text x="320" y="23.49" font-size="16" font-weight="bold" text-anchor="middle" fill="#222222">Revenue per quarter</text>` && |\n|.
        result = result && `<rect x="171.31" y="375.8" width="10" height="10" fill="#004488"/>` && |\n|.
        result = result && `<text x="187.31" y="385.11" font-size="12" fill="#444444">ACME GmbH</text>` && |\n|.
        result = result && `<rect x="277.98" y="375.8" width="10" height="10" fill="#DDAA33"/>` && |\n|.
        result = result && `<text x="293.98" y="385.11" font-size="12" fill="#444444">Example AG</text>` && |\n|.
        result = result && `<rect x="379.34" y="375.8" width="10" height="10" fill="#BB5566"/>` && |\n|.
        result = result && `<text x="395.34" y="385.11" font-size="12" fill="#444444">Sample Corp.</text>` && |\n|.
        result = result && `<text x="12" y="49.82" font-size="12" font-weight="bold" fill="#444444">EUR</text>` && |\n|.
        result = result && `<line x1="48.02" y1="275.97" x2="628" y2="275.97" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="48.02" y1="205.95" x2="628" y2="205.95" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="48.02" y1="135.93" x2="628" y2="135.93" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="48.02" y1="65.91" x2="628" y2="65.91" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<text x="42.02" y="350.29" font-size="12" text-anchor="end" fill="#444444">0</text>` && |\n|.
        result = result && `<text x="42.02" y="280.27" font-size="12" text-anchor="end" fill="#444444">500</text>` && |\n|.
        result = result && `<text x="42.02" y="210.25" font-size="12" text-anchor="end" fill="#444444">1.000</text>` && |\n|.
        result = result && `<text x="42.02" y="140.24" font-size="12" text-anchor="end" fill="#444444">1.500</text>` && |\n|.
        result = result && `<text x="42.02" y="70.22" font-size="12" text-anchor="end" fill="#444444">2.000</text>` && |\n|.
        result = result && `<text x="120.52" y="360.6" font-size="12" text-anchor="middle" fill="#444444">Q1</text>` && |\n|.
        result = result && `<text x="265.52" y="360.6" font-size="12" text-anchor="middle" fill="#444444">Q2</text>` && |\n|.
        result = result && `<text x="410.51" y="360.6" font-size="12" text-anchor="middle" fill="#444444">Q3</text>` && |\n|.
        result = result && `<text x="555.5" y="360.6" font-size="12" text-anchor="middle" fill="#444444">Q4</text>` && |\n|.
        result = result && `<rect x="63.02" y="177.87" width="37.67" height="168.12" fill="#004488"/>` && |\n|.
        result = result && `<rect x="101.69" y="208.75" width="37.67" height="137.24" fill="#DDAA33"/>` && |\n|.
        result = result && `<rect x="140.35" y="256.36" width="37.67" height="89.62" fill="#BB5566"/>` && |\n|.
        result = result && `<rect x="208.02" y="145.73" width="37.67" height="200.25" fill="#004488"/>` && |\n|.
        result = result && `<rect x="246.68" y="191.21" width="37.67" height="154.78" fill="#DDAA33"/>` && |\n|.
        result = result && `<rect x="285.35" y="245.09" width="37.67" height="100.9" fill="#BB5566"/>` && |\n|.
        result = result && `<rect x="353.01" y="162.43" width="37.67" height="183.55" fill="#004488"/>` && |\n|.
        result = result && `<rect x="391.68" y="172.34" width="37.67" height="173.65" fill="#DDAA33"/>` && |\n|.
        result = result && `<rect x="430.34" y="249.36" width="37.67" height="96.63" fill="#BB5566"/>` && |\n|.
        result = result && `<rect x="498.01" y="118.42" width="37.67" height="227.56" fill="#004488"/>` && |\n|.
        result = result && `<rect x="536.67" y="151.26" width="37.67" height="194.72" fill="#DDAA33"/>` && |\n|.
        result = result && `<rect x="575.34" y="232.52" width="37.67" height="113.47" fill="#BB5566"/>` && |\n|.
        result = result && `<line x1="48.02" y1="345.98" x2="628" y2="345.98" stroke="#666666" stroke-width="1"/>` && |\n|.
        result = result && `</svg>` && |\n|.
      WHEN `demo-area`.
        result = `<svg xmlns="http://www.w3.org/2000/svg" width="640" height="400" viewBox="0 0 640 400" role="img" font-family="Helvetica`.
        result = result && `, Arial, sans-serif">` && |\n|.
        result = result && `<title>Revenue per month, two companies</title>` && |\n|.
        result = result && `<desc>Area chart: 6 categories from January to June, 2 series (ACME GmbH, Example AG), values from 95,5 to 162,25.</desc`.
        result = result && `>` && |\n|.
        result = result && `<rect x="0" y="0" width="640" height="400" fill="#FFFFFF"/>` && |\n|.
        result = result && `<text x="320" y="23.49" font-size="16" font-weight="bold" text-anchor="middle" fill="#222222">Revenue per month, two com`.
        result = result && `panies</text>` && |\n|.
        result = result && `<line x1="214.99" y1="380.8" x2="234.99" y2="380.8" stroke="#004488" stroke-width="2"/>` && |\n|.
        result = result && `<path d="M 220.99 380.8 A 4 4 0 0 1 228.99 380.8 A 4 4 0 0 1 220.99 380.8 Z" fill="#004488" stroke="#FFFFFF" stroke-widt`.
        result = result && `h="1"/>` && |\n|.
        result = result && `<text x="240.99" y="385.11" font-size="12" fill="#444444">ACME GmbH</text>` && |\n|.
        result = result && `<line x1="331.66" y1="380.8" x2="351.66" y2="380.8" stroke="#DDAA33" stroke-width="2"/>` && |\n|.
        result = result && `<path d="M 338.26 377.4 L 345.06 377.4 L 345.06 384.2 L 338.26 384.2 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width="1"`.
        result = result && `/>` && |\n|.
        result = result && `<text x="357.66" y="385.11" font-size="12" fill="#444444">Example AG</text>` && |\n|.
        result = result && `<text x="12" y="49.82" font-size="12" font-weight="bold" fill="#444444">EUR thousand</text>` && |\n|.
        result = result && `<line x1="38.02" y1="299.3" x2="628" y2="299.3" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="38.02" y1="252.63" x2="628" y2="252.63" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="38.02" y1="205.95" x2="628" y2="205.95" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="38.02" y1="159.27" x2="628" y2="159.27" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="38.02" y1="112.59" x2="628" y2="112.59" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="38.02" y1="65.91" x2="628" y2="65.91" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<text x="32.02" y="350.29" font-size="12" text-anchor="end" fill="#444444">0</text>` && |\n|.
        result = result && `<text x="32.02" y="303.61" font-size="12" text-anchor="end" fill="#444444">50</text>` && |\n|.
        result = result && `<text x="32.02" y="256.93" font-size="12" text-anchor="end" fill="#444444">100</text>` && |\n|.
        result = result && `<text x="32.02" y="210.25" font-size="12" text-anchor="end" fill="#444444">150</text>` && |\n|.
        result = result && `<text x="32.02" y="163.57" font-size="12" text-anchor="end" fill="#444444">200</text>` && |\n|.
        result = result && `<text x="32.02" y="116.9" font-size="12" text-anchor="end" fill="#444444">250</text>` && |\n|.
        result = result && `<text x="32.02" y="70.22" font-size="12" text-anchor="end" fill="#444444">300</text>` && |\n|.
        result = result && `<text x="87.18" y="360.6" font-size="12" text-anchor="middle" fill="#444444">January</text>` && |\n|.
        result = result && `<text x="185.51" y="360.6" font-size="12" text-anchor="middle" fill="#444444">February</text>` && |\n|.
        result = result && `<text x="283.84" y="360.6" font-size="12" text-anchor="middle" fill="#444444">March</text>` && |\n|.
        result = result && `<text x="382.17" y="360.6" font-size="12" text-anchor="middle" fill="#444444">April</text>` && |\n|.
        result = result && `<text x="480.5" y="360.6" font-size="12" text-anchor="middle" fill="#444444">May</text>` && |\n|.
        result = result && `<text x="578.83" y="360.6" font-size="12" text-anchor="middle" fill="#444444">June</text>` && |\n|.
        result = result && `<path d="M 87.18 233.95 L 185.51 222.28 L 283.84 214.35 L 382.17 216.45 L 480.5 205.95 L 578.83 194.51 L 578.83 345.98 L`.
        result = result && ` 480.5 345.98 L 382.17 345.98 L 283.84 345.98 L 185.51 345.98 L 87.18 345.98 Z" fill="#99B4CF"/>` && |\n|.
        result = result && `<path d="M 87.18 144.8 L 185.51 127.99 L 283.84 122.62 L 382.17 113.75 L 480.5 95.32 L 578.83 81.55 L 578.83 194.51 L 48`.
        result = result && `0.5 205.95 L 382.17 216.45 L 283.84 214.35 L 185.51 222.28 L 87.18 233.95 Z" fill="#F1DDAD"/>` && |\n|.
        result = result && `<line x1="38.02" y1="345.98" x2="628" y2="345.98" stroke="#666666" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 87.18 233.95 L 185.51 222.28 L 283.84 214.35 L 382.17 216.45 L 480.5 205.95 L 578.83 194.51" fill="none" stro`.
        result = result && `ke="#004488" stroke-width="2"/>` && |\n|.
        result = result && `<path d="M 87.18 144.8 L 185.51 127.99 L 283.84 122.62 L 382.17 113.75 L 480.5 95.32 L 578.83 81.55" fill="none" stroke=`.
        result = result && `"#DDAA33" stroke-width="2"/>` && |\n|.
        result = result && `<path d="M 83.18 233.95 A 4 4 0 0 1 91.18 233.95 A 4 4 0 0 1 83.18 233.95 Z" fill="#004488" stroke="#FFFFFF" stroke-widt`.
        result = result && `h="1"/>` && |\n|.
        result = result && `<path d="M 181.51 222.28 A 4 4 0 0 1 189.51 222.28 A 4 4 0 0 1 181.51 222.28 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 279.84 214.35 A 4 4 0 0 1 287.84 214.35 A 4 4 0 0 1 279.84 214.35 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 378.17 216.45 A 4 4 0 0 1 386.17 216.45 A 4 4 0 0 1 378.17 216.45 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 476.5 205.95 A 4 4 0 0 1 484.5 205.95 A 4 4 0 0 1 476.5 205.95 Z" fill="#004488" stroke="#FFFFFF" stroke-widt`.
        result = result && `h="1"/>` && |\n|.
        result = result && `<path d="M 574.83 194.51 A 4 4 0 0 1 582.83 194.51 A 4 4 0 0 1 574.83 194.51 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 83.78 141.4 L 90.58 141.4 L 90.58 148.2 L 83.78 148.2 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 182.11 124.59 L 188.91 124.59 L 188.91 131.39 L 182.11 131.39 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 280.44 119.22 L 287.24 119.22 L 287.24 126.02 L 280.44 126.02 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 378.77 110.35 L 385.57 110.35 L 385.57 117.15 L 378.77 117.15 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 477.1 91.92 L 483.9 91.92 L 483.9 98.72 L 477.1 98.72 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 575.43 78.15 L 582.23 78.15 L 582.23 84.95 L 575.43 84.95 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width="1"`.
        result = result && `/>` && |\n|.
        result = result && `</svg>` && |\n|.
      WHEN `demo-bar`.
        result = `<svg xmlns="http://www.w3.org/2000/svg" width="640" height="400" viewBox="0 0 640 400" role="img" font-family="Helvetica`.
        result = result && `, Arial, sans-serif">` && |\n|.
        result = result && `<title>Revenue per month</title>` && |\n|.
        result = result && `<desc>Bar chart: 6 categories from January to June, 3 series (ACME GmbH, Example AG, Sample Corp.), values from -12,5 to`.
        result = result && ` 162,25.</desc>` && |\n|.
        result = result && `<rect x="0" y="0" width="640" height="400" fill="#FFFFFF"/>` && |\n|.
        result = result && `<text x="320" y="23.49" font-size="16" font-weight="bold" text-anchor="middle" fill="#222222">Revenue per month</text>` && |\n|.
        result = result && `<rect x="171.31" y="375.8" width="10" height="10" fill="#004488"/>` && |\n|.
        result = result && `<text x="187.31" y="385.11" font-size="12" fill="#444444">ACME GmbH</text>` && |\n|.
        result = result && `<rect x="277.98" y="375.8" width="10" height="10" fill="#DDAA33"/>` && |\n|.
        result = result && `<text x="293.98" y="385.11" font-size="12" fill="#444444">Example AG</text>` && |\n|.
        result = result && `<rect x="379.34" y="375.8" width="10" height="10" fill="#BB5566"/>` && |\n|.
        result = result && `<text x="395.34" y="385.11" font-size="12" fill="#444444">Sample Corp.</text>` && |\n|.
        result = result && `<text x="12" y="49.82" font-size="12" font-weight="bold" fill="#444444">EUR thousand</text>` && |\n|.
        result = result && `<line x1="38.02" y1="345.98" x2="628" y2="345.98" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="38.02" y1="233.95" x2="628" y2="233.95" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="38.02" y1="177.94" x2="628" y2="177.94" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="38.02" y1="121.92" x2="628" y2="121.92" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="38.02" y1="65.91" x2="628" y2="65.91" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<text x="32.02" y="350.29" font-size="12" text-anchor="end" fill="#444444">-50</text>` && |\n|.
        result = result && `<text x="32.02" y="294.28" font-size="12" text-anchor="end" fill="#444444">0</text>` && |\n|.
        result = result && `<text x="32.02" y="238.26" font-size="12" text-anchor="end" fill="#444444">50</text>` && |\n|.
        result = result && `<text x="32.02" y="182.25" font-size="12" text-anchor="end" fill="#444444">100</text>` && |\n|.
        result = result && `<text x="32.02" y="126.23" font-size="12" text-anchor="end" fill="#444444">150</text>` && |\n|.
        result = result && `<text x="32.02" y="70.22" font-size="12" text-anchor="end" fill="#444444">200</text>` && |\n|.
        result = result && `<text x="87.18" y="360.6" font-size="12" text-anchor="middle" fill="#444444">January</text>` && |\n|.
        result = result && `<text x="185.51" y="360.6" font-size="12" text-anchor="middle" fill="#444444">February</text>` && |\n|.
        result = result && `<text x="283.84" y="360.6" font-size="12" text-anchor="middle" fill="#444444">March</text>` && |\n|.
        result = result && `<text x="382.17" y="360.6" font-size="12" text-anchor="middle" fill="#444444">April</text>` && |\n|.
        result = result && `<text x="480.5" y="360.6" font-size="12" text-anchor="middle" fill="#444444">May</text>` && |\n|.
        result = result && `<text x="578.83" y="360.6" font-size="12" text-anchor="middle" fill="#444444">June</text>` && |\n|.
        result = result && `<rect x="48.35" y="155.53" width="25.22" height="134.44" fill="#004488"/>` && |\n|.
        result = result && `<rect x="74.57" y="182.98" width="25.22" height="106.99" fill="#DDAA33"/>` && |\n|.
        result = result && `<rect x="100.79" y="245.16" width="25.22" height="44.81" fill="#BB5566"/>` && |\n|.
        result = result && `<rect x="146.68" y="141.53" width="25.22" height="148.44" fill="#004488"/>` && |\n|.
        result = result && `<rect x="172.9" y="176.82" width="25.22" height="113.15" fill="#DDAA33"/>` && |\n|.
        result = result && `<rect x="199.12" y="289.97" width="25.22" height="14" fill="#BB5566"/>` && |\n|.
        result = result && `<rect x="245.01" y="132.01" width="25.22" height="157.96" fill="#004488"/>` && |\n|.
        result = result && `<rect x="271.23" y="179.9" width="25.22" height="110.07" fill="#DDAA33"/>` && |\n|.
        result = result && `<rect x="297.45" y="265.32" width="25.22" height="24.65" fill="#BB5566"/>` && |\n|.
        result = result && `<rect x="343.34" y="134.53" width="25.22" height="155.44" fill="#004488"/>` && |\n|.
        result = result && `<rect x="369.56" y="166.74" width="25.22" height="123.23" fill="#DDAA33"/>` && |\n|.
        result = result && `<rect x="395.78" y="250.2" width="25.22" height="39.77" fill="#BB5566"/>` && |\n|.
        result = result && `<rect x="441.67" y="121.92" width="25.22" height="168.05" fill="#004488"/>` && |\n|.
        result = result && `<rect x="467.89" y="157.21" width="25.22" height="132.76" fill="#DDAA33"/>` && |\n|.
        result = result && `<rect x="494.11" y="244.04" width="25.22" height="45.93" fill="#BB5566"/>` && |\n|.
        result = result && `<rect x="540" y="108.2" width="25.22" height="181.77" fill="#004488"/>` && |\n|.
        result = result && `<rect x="566.22" y="154.41" width="25.22" height="135.56" fill="#DDAA33"/>` && |\n|.
        result = result && `<rect x="592.45" y="235.35" width="25.22" height="54.61" fill="#BB5566"/>` && |\n|.
        result = result && `<line x1="38.02" y1="289.97" x2="628" y2="289.97" stroke="#666666" stroke-width="1"/>` && |\n|.
        result = result && `</svg>` && |\n|.
      WHEN `demo-donut`.
        result = `<svg xmlns="http://www.w3.org/2000/svg" width="640" height="400" viewBox="0 0 640 400" role="img" font-family="Helvetica`.
        result = result && `, Arial, sans-serif">` && |\n|.
        result = result && `<title>Costs by type</title>` && |\n|.
        result = result && `<desc>Donut chart: 5 categories from Personnel to Other, 1 series (EUR thousand), values from 670 to 4.200.</desc>` && |\n|.
        result = result && `<rect x="0" y="0" width="640" height="400" fill="#FFFFFF"/>` && |\n|.
        result = result && `<text x="320" y="23.49" font-size="16" font-weight="bold" text-anchor="middle" fill="#222222">Costs by type</text>` && |\n|.
        result = result && `<rect x="55.61" y="375.8" width="10" height="10" fill="#004488"/>` && |\n|.
        result = result && `<text x="71.61" y="385.11" font-size="12" fill="#444444">Personnel (41 %)</text>` && |\n|.
        result = result && `<rect x="182.31" y="375.8" width="10" height="10" fill="#DDAA33"/>` && |\n|.
        result = result && `<text x="198.31" y="385.11" font-size="12" fill="#444444">Material (30 %)</text>` && |\n|.
        result = result && `<rect x="297.66" y="375.8" width="10" height="10" fill="#BB5566"/>` && |\n|.
        result = result && `<text x="313.66" y="385.11" font-size="12" fill="#444444">Energy (12 %)</text>` && |\n|.
        result = result && `<rect x="408.35" y="375.8" width="10" height="10" fill="#88CCEE"/>` && |\n|.
        result = result && `<text x="424.35" y="385.11" font-size="12" fill="#444444">Rent (10 %)</text>` && |\n|.
        result = result && `<rect x="506.37" y="375.8" width="10" height="10" fill="#117733"/>` && |\n|.
        result = result && `<text x="522.37" y="385.11" font-size="12" fill="#444444">Other (7 %)</text>` && |\n|.
        result = result && `<path d="M 320 45.2 A 157.2 157.2 0 0 1 402.76 336.05 L 365.52 275.91 A 86.46 86.46 0 0 0 320 115.94 Z" fill="#004488" s`.
        result = result && `troke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 402.76 336.05 A 157.2 157.2 0 0 1 166.44 236.03 L 235.54 220.9 A 86.46 86.46 0 0 0 365.52 275.91 Z" fill="#DD`.
        result = result && `AA33" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 166.44 236.03 A 157.2 157.2 0 0 1 186.35 119.64 L 246.49 156.88 A 86.46 86.46 0 0 0 235.54 220.9 Z" fill="#BB`.
        result = result && `5566" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 186.35 119.64 A 157.2 157.2 0 0 1 256.95 58.4 L 285.32 123.2 A 86.46 86.46 0 0 0 246.49 156.88 Z" fill="#88CC`.
        result = result && `EE" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 256.95 58.4 A 157.2 157.2 0 0 1 320 45.2 L 320 115.94 A 86.46 86.46 0 0 0 285.32 123.2 Z" fill="#117733" stro`.
        result = result && `ke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<text x="437.18" y="173.37" font-size="12" text-anchor="middle" fill="#FFFFFF">41 %</text>` && |\n|.
        result = result && `<text x="272.51" y="318.9" font-size="12" text-anchor="middle" fill="#222222">30 %</text>` && |\n|.
        result = result && `<text x="199.91" y="186.17" font-size="12" text-anchor="middle" fill="#FFFFFF">12 %</text>` && |\n|.
        result = result && `<text x="240.17" y="114.68" font-size="12" text-anchor="middle" fill="#222222">10 %</text>` && |\n|.
        result = result && `<text x="295.04" y="87.46" font-size="12" text-anchor="middle" fill="#FFFFFF">7 %</text>` && |\n|.
        result = result && `<text x="320" y="216.02" font-size="12" text-anchor="middle" fill="#444444">EUR thousand</text>` && |\n|.
        result = result && `<text x="320" y="199.4" font-size="16" font-weight="bold" text-anchor="middle" fill="#222222">10.200</text>` && |\n|.
        result = result && `</svg>` && |\n|.
      WHEN `demo-line`.
        result = `<svg xmlns="http://www.w3.org/2000/svg" width="640" height="400" viewBox="0 0 640 400" role="img" font-family="Helvetica`.
        result = result && `, Arial, sans-serif">` && |\n|.
        result = result && `<title>Revenue per month</title>` && |\n|.
        result = result && `<desc>Line chart: 6 categories from January to June, 3 series (ACME GmbH, Example AG, Sample Corp.), values from -12,5 t`.
        result = result && `o 162,25.</desc>` && |\n|.
        result = result && `<rect x="0" y="0" width="640" height="400" fill="#FFFFFF"/>` && |\n|.
        result = result && `<text x="320" y="23.49" font-size="16" font-weight="bold" text-anchor="middle" fill="#222222">Revenue per month</text>` && |\n|.
        result = result && `<line x1="156.31" y1="380.8" x2="176.31" y2="380.8" stroke="#004488" stroke-width="2"/>` && |\n|.
        result = result && `<path d="M 162.31 380.8 A 4 4 0 0 1 170.31 380.8 A 4 4 0 0 1 162.31 380.8 Z" fill="#004488" stroke="#FFFFFF" stroke-widt`.
        result = result && `h="1"/>` && |\n|.
        result = result && `<text x="182.31" y="385.11" font-size="12" fill="#444444">ACME GmbH</text>` && |\n|.
        result = result && `<line x1="272.98" y1="380.8" x2="292.98" y2="380.8" stroke="#DDAA33" stroke-width="2"/>` && |\n|.
        result = result && `<path d="M 279.58 377.4 L 286.38 377.4 L 286.38 384.2 L 279.58 384.2 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width="1"`.
        result = result && `/>` && |\n|.
        result = result && `<text x="298.98" y="385.11" font-size="12" fill="#444444">Example AG</text>` && |\n|.
        result = result && `<line x1="384.34" y1="380.8" x2="404.34" y2="380.8" stroke="#BB5566" stroke-width="2"/>` && |\n|.
        result = result && `<path d="M 394.34 376.2 L 398.34 384.2 L 390.34 384.2 Z" fill="#BB5566" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<text x="410.34" y="385.11" font-size="12" fill="#444444">Sample Corp.</text>` && |\n|.
        result = result && `<text x="12" y="49.82" font-size="12" font-weight="bold" fill="#444444">EUR thousand</text>` && |\n|.
        result = result && `<line x1="38.02" y1="345.98" x2="628" y2="345.98" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="38.02" y1="233.95" x2="628" y2="233.95" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="38.02" y1="177.94" x2="628" y2="177.94" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="38.02" y1="121.92" x2="628" y2="121.92" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="38.02" y1="65.91" x2="628" y2="65.91" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<text x="32.02" y="350.29" font-size="12" text-anchor="end" fill="#444444">-50</text>` && |\n|.
        result = result && `<text x="32.02" y="294.28" font-size="12" text-anchor="end" fill="#444444">0</text>` && |\n|.
        result = result && `<text x="32.02" y="238.26" font-size="12" text-anchor="end" fill="#444444">50</text>` && |\n|.
        result = result && `<text x="32.02" y="182.25" font-size="12" text-anchor="end" fill="#444444">100</text>` && |\n|.
        result = result && `<text x="32.02" y="126.23" font-size="12" text-anchor="end" fill="#444444">150</text>` && |\n|.
        result = result && `<text x="32.02" y="70.22" font-size="12" text-anchor="end" fill="#444444">200</text>` && |\n|.
        result = result && `<text x="87.18" y="360.6" font-size="12" text-anchor="middle" fill="#444444">January</text>` && |\n|.
        result = result && `<text x="185.51" y="360.6" font-size="12" text-anchor="middle" fill="#444444">February</text>` && |\n|.
        result = result && `<text x="283.84" y="360.6" font-size="12" text-anchor="middle" fill="#444444">March</text>` && |\n|.
        result = result && `<text x="382.17" y="360.6" font-size="12" text-anchor="middle" fill="#444444">April</text>` && |\n|.
        result = result && `<text x="480.5" y="360.6" font-size="12" text-anchor="middle" fill="#444444">May</text>` && |\n|.
        result = result && `<text x="578.83" y="360.6" font-size="12" text-anchor="middle" fill="#444444">June</text>` && |\n|.
        result = result && `<line x1="38.02" y1="289.97" x2="628" y2="289.97" stroke="#666666" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 87.18 155.53 L 185.51 141.53 L 283.84 132.01 L 382.17 134.53 L 480.5 121.92 L 578.83 108.2" fill="none" strok`.
        result = result && `e="#004488" stroke-width="2"/>` && |\n|.
        result = result && `<path d="M 87.18 182.98 L 185.51 176.82 L 283.84 179.9 L 382.17 166.74 L 480.5 157.21 L 578.83 154.41" fill="none" strok`.
        result = result && `e="#DDAA33" stroke-width="2"/>` && |\n|.
        result = result && `<path d="M 87.18 245.16 L 185.51 303.97 L 283.84 265.32 L 382.17 250.2 L 480.5 244.04 L 578.83 235.35" fill="none" strok`.
        result = result && `e="#BB5566" stroke-width="2"/>` && |\n|.
        result = result && `<path d="M 83.18 155.53 A 4 4 0 0 1 91.18 155.53 A 4 4 0 0 1 83.18 155.53 Z" fill="#004488" stroke="#FFFFFF" stroke-widt`.
        result = result && `h="1"/>` && |\n|.
        result = result && `<path d="M 181.51 141.53 A 4 4 0 0 1 189.51 141.53 A 4 4 0 0 1 181.51 141.53 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 279.84 132.01 A 4 4 0 0 1 287.84 132.01 A 4 4 0 0 1 279.84 132.01 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 378.17 134.53 A 4 4 0 0 1 386.17 134.53 A 4 4 0 0 1 378.17 134.53 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 476.5 121.92 A 4 4 0 0 1 484.5 121.92 A 4 4 0 0 1 476.5 121.92 Z" fill="#004488" stroke="#FFFFFF" stroke-widt`.
        result = result && `h="1"/>` && |\n|.
        result = result && `<path d="M 574.83 108.2 A 4 4 0 0 1 582.83 108.2 A 4 4 0 0 1 574.83 108.2 Z" fill="#004488" stroke="#FFFFFF" stroke-widt`.
        result = result && `h="1"/>` && |\n|.
        result = result && `<path d="M 83.78 179.58 L 90.58 179.58 L 90.58 186.38 L 83.78 186.38 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width="1"`.
        result = result && `/>` && |\n|.
        result = result && `<path d="M 182.11 173.42 L 188.91 173.42 L 188.91 180.22 L 182.11 180.22 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 280.44 176.5 L 287.24 176.5 L 287.24 183.3 L 280.44 183.3 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width="1"`.
        result = result && `/>` && |\n|.
        result = result && `<path d="M 378.77 163.34 L 385.57 163.34 L 385.57 170.14 L 378.77 170.14 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 477.1 153.81 L 483.9 153.81 L 483.9 160.61 L 477.1 160.61 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width="1"`.
        result = result && `/>` && |\n|.
        result = result && `<path d="M 575.43 151.01 L 582.23 151.01 L 582.23 157.81 L 575.43 157.81 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 87.18 240.56 L 91.18 248.56 L 83.18 248.56 Z" fill="#BB5566" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 185.51 299.37 L 189.51 307.37 L 181.51 307.37 Z" fill="#BB5566" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 283.84 260.72 L 287.84 268.72 L 279.84 268.72 Z" fill="#BB5566" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 382.17 245.6 L 386.17 253.6 L 378.17 253.6 Z" fill="#BB5566" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 480.5 239.44 L 484.5 247.44 L 476.5 247.44 Z" fill="#BB5566" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 578.83 230.75 L 582.83 238.75 L 574.83 238.75 Z" fill="#BB5566" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `</svg>` && |\n|.
      WHEN `demo-pie`.
        result = `<svg xmlns="http://www.w3.org/2000/svg" width="640" height="400" viewBox="0 0 640 400" role="img" font-family="Helvetica`.
        result = result && `, Arial, sans-serif">` && |\n|.
        result = result && `<title>Costs by type</title>` && |\n|.
        result = result && `<desc>Pie chart: 5 categories from Personnel to Other, 1 series (Costs), values from 670 to 4.200.</desc>` && |\n|.
        result = result && `<rect x="0" y="0" width="640" height="400" fill="#FFFFFF"/>` && |\n|.
        result = result && `<text x="320" y="23.49" font-size="16" font-weight="bold" text-anchor="middle" fill="#222222">Costs by type</text>` && |\n|.
        result = result && `<rect x="55.61" y="375.8" width="10" height="10" fill="#004488"/>` && |\n|.
        result = result && `<text x="71.61" y="385.11" font-size="12" fill="#444444">Personnel (41 %)</text>` && |\n|.
        result = result && `<rect x="182.31" y="375.8" width="10" height="10" fill="#DDAA33"/>` && |\n|.
        result = result && `<text x="198.31" y="385.11" font-size="12" fill="#444444">Material (30 %)</text>` && |\n|.
        result = result && `<rect x="297.66" y="375.8" width="10" height="10" fill="#BB5566"/>` && |\n|.
        result = result && `<text x="313.66" y="385.11" font-size="12" fill="#444444">Energy (12 %)</text>` && |\n|.
        result = result && `<rect x="408.35" y="375.8" width="10" height="10" fill="#88CCEE"/>` && |\n|.
        result = result && `<text x="424.35" y="385.11" font-size="12" fill="#444444">Rent (10 %)</text>` && |\n|.
        result = result && `<rect x="506.37" y="375.8" width="10" height="10" fill="#117733"/>` && |\n|.
        result = result && `<text x="522.37" y="385.11" font-size="12" fill="#444444">Other (7 %)</text>` && |\n|.
        result = result && `<path d="M 320 202.4 L 320 45.2 A 157.2 157.2 0 0 1 402.76 336.05 Z" fill="#004488" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 320 202.4 L 402.76 336.05 A 157.2 157.2 0 0 1 166.44 236.03 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width="`.
        result = result && `1"/>` && |\n|.
        result = result && `<path d="M 320 202.4 L 166.44 236.03 A 157.2 157.2 0 0 1 186.35 119.64 Z" fill="#BB5566" stroke="#FFFFFF" stroke-width="`.
        result = result && `1"/>` && |\n|.
        result = result && `<path d="M 320 202.4 L 186.35 119.64 A 157.2 157.2 0 0 1 256.95 58.4 Z" fill="#88CCEE" stroke="#FFFFFF" stroke-width="1"`.
        result = result && `/>` && |\n|.
        result = result && `<path d="M 320 202.4 L 256.95 58.4 A 157.2 157.2 0 0 1 320 45.2 Z" fill="#117733" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<text x="418.28" y="178.75" font-size="12" text-anchor="middle" fill="#FFFFFF">41 %</text>` && |\n|.
        result = result && `<text x="280.17" y="300.81" font-size="12" text-anchor="middle" fill="#222222">30 %</text>` && |\n|.
        result = result && `<text x="219.28" y="189.48" font-size="12" text-anchor="middle" fill="#FFFFFF">12 %</text>` && |\n|.
        result = result && `<text x="253.04" y="129.52" font-size="12" text-anchor="middle" fill="#222222">10 %</text>` && |\n|.
        result = result && `<text x="299.06" y="106.7" font-size="12" text-anchor="middle" fill="#FFFFFF">7 %</text>` && |\n|.
        result = result && `</svg>` && |\n|.
      WHEN `demo-scatter`.
        result = `<svg xmlns="http://www.w3.org/2000/svg" width="640" height="400" viewBox="0 0 640 400" role="img" font-family="Helvetica`.
        result = result && `, Arial, sans-serif">` && |\n|.
        result = result && `<title>Units sold by price</title>` && |\n|.
        result = result && `<desc>Scatter chart: 7 points per series, 2 series (Pumps, Valves), values from 120 to 520.</desc>` && |\n|.
        result = result && `<rect x="0" y="0" width="640" height="400" fill="#FFFFFF"/>` && |\n|.
        result = result && `<text x="320" y="23.49" font-size="16" font-weight="bold" text-anchor="middle" fill="#222222">Units sold by price</text>` && |\n|.
        result = result && `<path d="M 259.32 380.8 A 4 4 0 0 1 267.32 380.8 A 4 4 0 0 1 259.32 380.8 Z" fill="#004488" stroke="#FFFFFF" stroke-widt`.
        result = result && `h="1"/>` && |\n|.
        result = result && `<text x="274.32" y="385.11" font-size="12" fill="#444444">Pumps</text>` && |\n|.
        result = result && `<path d="M 331.27 377.4 L 338.07 377.4 L 338.07 384.2 L 331.27 384.2 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width="1"`.
        result = result && `/>` && |\n|.
        result = result && `<text x="345.67" y="385.11" font-size="12" fill="#444444">Valves</text>` && |\n|.
        result = result && `<text x="12" y="49.82" font-size="12" font-weight="bold" fill="#444444">Units</text>` && |\n|.
        result = result && `<text x="329.67" y="357.82" font-size="12" font-weight="bold" text-anchor="middle" fill="#444444">Price in EUR</text>` && |\n|.
        result = result && `<line x1="38.02" y1="273.65" x2="621.33" y2="273.65" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="38.02" y1="221.71" x2="621.33" y2="221.71" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="38.02" y1="169.78" x2="621.33" y2="169.78" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="38.02" y1="117.84" x2="621.33" y2="117.84" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="38.02" y1="65.91" x2="621.33" y2="65.91" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<text x="32.02" y="329.89" font-size="12" text-anchor="end" fill="#444444">100</text>` && |\n|.
        result = result && `<text x="32.02" y="277.96" font-size="12" text-anchor="end" fill="#444444">200</text>` && |\n|.
        result = result && `<text x="32.02" y="226.02" font-size="12" text-anchor="end" fill="#444444">300</text>` && |\n|.
        result = result && `<text x="32.02" y="174.09" font-size="12" text-anchor="end" fill="#444444">400</text>` && |\n|.
        result = result && `<text x="32.02" y="122.15" font-size="12" text-anchor="end" fill="#444444">500</text>` && |\n|.
        result = result && `<text x="32.02" y="70.22" font-size="12" text-anchor="end" fill="#444444">600</text>` && |\n|.
        result = result && `<line x1="79.68" y1="65.91" x2="79.68" y2="325.58" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="121.35" y1="65.91" x2="121.35" y2="325.58" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="163.01" y1="65.91" x2="163.01" y2="325.58" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="204.68" y1="65.91" x2="204.68" y2="325.58" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="246.34" y1="65.91" x2="246.34" y2="325.58" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="288.01" y1="65.91" x2="288.01" y2="325.58" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="329.67" y1="65.91" x2="329.67" y2="325.58" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="371.34" y1="65.91" x2="371.34" y2="325.58" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="413" y1="65.91" x2="413" y2="325.58" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="454.67" y1="65.91" x2="454.67" y2="325.58" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="496.33" y1="65.91" x2="496.33" y2="325.58" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="538" y1="65.91" x2="538" y2="325.58" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="579.66" y1="65.91" x2="579.66" y2="325.58" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="621.33" y1="65.91" x2="621.33" y2="325.58" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<text x="38.02" y="340.2" font-size="12" text-anchor="middle" fill="#444444">8</text>` && |\n|.
        result = result && `<text x="79.68" y="340.2" font-size="12" text-anchor="middle" fill="#444444">10</text>` && |\n|.
        result = result && `<text x="121.35" y="340.2" font-size="12" text-anchor="middle" fill="#444444">12</text>` && |\n|.
        result = result && `<text x="163.01" y="340.2" font-size="12" text-anchor="middle" fill="#444444">14</text>` && |\n|.
        result = result && `<text x="204.68" y="340.2" font-size="12" text-anchor="middle" fill="#444444">16</text>` && |\n|.
        result = result && `<text x="246.34" y="340.2" font-size="12" text-anchor="middle" fill="#444444">18</text>` && |\n|.
        result = result && `<text x="288.01" y="340.2" font-size="12" text-anchor="middle" fill="#444444">20</text>` && |\n|.
        result = result && `<text x="329.67" y="340.2" font-size="12" text-anchor="middle" fill="#444444">22</text>` && |\n|.
        result = result && `<text x="371.34" y="340.2" font-size="12" text-anchor="middle" fill="#444444">24</text>` && |\n|.
        result = result && `<text x="413" y="340.2" font-size="12" text-anchor="middle" fill="#444444">26</text>` && |\n|.
        result = result && `<text x="454.67" y="340.2" font-size="12" text-anchor="middle" fill="#444444">28</text>` && |\n|.
        result = result && `<text x="496.33" y="340.2" font-size="12" text-anchor="middle" fill="#444444">30</text>` && |\n|.
        result = result && `<text x="538" y="340.2" font-size="12" text-anchor="middle" fill="#444444">32</text>` && |\n|.
        result = result && `<text x="579.66" y="340.2" font-size="12" text-anchor="middle" fill="#444444">34</text>` && |\n|.
        result = result && `<text x="621.33" y="340.2" font-size="12" text-anchor="middle" fill="#444444">36</text>` && |\n|.
        result = result && `<line x1="38.02" y1="325.58" x2="621.33" y2="325.58" stroke="#666666" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="38.02" y1="65.91" x2="38.02" y2="325.58" stroke="#666666" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 73.6 107.46 A 4 4 0 0 1 81.6 107.46 A 4 4 0 0 1 73.6 107.46 Z" fill="#004488" stroke="#FFFFFF" stroke-width="`.
        result = result && `1"/>` && |\n|.
        result = result && `<path d="M 127.76 141.21 A 4 4 0 0 1 135.76 141.21 A 4 4 0 0 1 127.76 141.21 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 179.84 174.97 A 4 4 0 0 1 187.84 174.97 A 4 4 0 0 1 179.84 174.97 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 281.92 221.71 A 4 4 0 0 1 289.92 221.71 A 4 4 0 0 1 281.92 221.71 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 377.75 252.87 A 4 4 0 0 1 385.75 252.87 A 4 4 0 0 1 377.75 252.87 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 490.25 284.04 A 4 4 0 0 1 498.25 284.04 A 4 4 0 0 1 490.25 284.04 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 586.08 315.2 A 4 4 0 0 1 594.08 315.2 A 4 4 0 0 1 586.08 315.2 Z" fill="#004488" stroke="#FFFFFF" stroke-widt`.
        result = result && `h="1"/>` && |\n|.
        result = result && `<path d="M 74.2 161.18 L 81 161.18 L 81 167.98 L 74.2 167.98 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 128.36 176.77 L 135.16 176.77 L 135.16 183.57 L 128.36 183.57 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 180.44 192.35 L 187.24 192.35 L 187.24 199.15 L 180.44 199.15 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 282.52 213.12 L 289.32 213.12 L 289.32 219.92 L 282.52 219.92 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 378.35 233.89 L 385.15 233.89 L 385.15 240.69 L 378.35 240.69 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 490.85 246.88 L 497.65 246.88 L 497.65 253.68 L 490.85 253.68 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 586.68 270.25 L 593.48 270.25 L 593.48 277.05 L 586.68 277.05 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `</svg>` && |\n|.
      WHEN `donut-eight`.
        result = `<svg xmlns="http://www.w3.org/2000/svg" width="640" height="400" viewBox="0 0 640 400" role="img" font-family="Helvetica`.
        result = result && `, Arial, sans-serif">` && |\n|.
        result = result && `<title>Costs by type</title>` && |\n|.
        result = result && `<desc>Donut chart: 8 categories from Personnel to Other, 1 series (Costs in EUR), values from 290 to 4.200.</desc>` && |\n|.
        result = result && `<rect x="0" y="0" width="640" height="400" fill="#FFFFFF"/>` && |\n|.
        result = result && `<text x="320" y="23.49" font-size="16" font-weight="bold" text-anchor="middle" fill="#222222">Costs by type</text>` && |\n|.
        result = result && `<rect x="68.62" y="361.4" width="10" height="10" fill="#004488"/>` && |\n|.
        result = result && `<text x="84.62" y="370.71" font-size="12" fill="#444444">Personnel (36 %)</text>` && |\n|.
        result = result && `<rect x="195.32" y="361.4" width="10" height="10" fill="#DDAA33"/>` && |\n|.
        result = result && `<text x="211.32" y="370.71" font-size="12" fill="#444444">Material (27 %)</text>` && |\n|.
        result = result && `<rect x="310.67" y="361.4" width="10" height="10" fill="#BB5566"/>` && |\n|.
        result = result && `<text x="326.67" y="370.71" font-size="12" fill="#444444">Energy (11 %)</text>` && |\n|.
        result = result && `<rect x="421.36" y="361.4" width="10" height="10" fill="#88CCEE"/>` && |\n|.
        result = result && `<text x="437.36" y="370.71" font-size="12" fill="#444444">Rent (8 %)</text>` && |\n|.
        result = result && `<rect x="512.71" y="361.4" width="10" height="10" fill="#117733"/>` && |\n|.
        result = result && `<text x="528.71" y="370.71" font-size="12" fill="#444444">IT (7 %)</text>` && |\n|.
        result = result && `<rect x="171.98" y="375.8" width="10" height="10" fill="#882255"/>` && |\n|.
        result = result && `<text x="187.98" y="385.11" font-size="12" fill="#444444">Marketing (5 %)</text>` && |\n|.
        result = result && `<rect x="290.66" y="375.8" width="10" height="10" fill="#999933"/>` && |\n|.
        result = result && `<text x="306.66" y="385.11" font-size="12" fill="#444444">Travel (4 %)</text>` && |\n|.
        result = result && `<rect x="390" y="375.8" width="10" height="10" fill="#AA4499"/>` && |\n|.
        result = result && `<text x="406" y="385.11" font-size="12" fill="#444444">Other (2 %)</text>` && |\n|.
        result = result && `<path d="M 320 45.2 A 150 150 0 0 1 434.51 292.08 L 371.53 238.8 A 67.5 67.5 0 0 0 320 127.7 Z" fill="#004488" stroke="#`.
        result = result && `FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 434.51 292.08 A 150 150 0 0 1 211.45 298.73 L 271.15 241.79 A 67.5 67.5 0 0 0 371.53 238.8 Z" fill="#DDAA33" `.
        result = result && `stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 211.45 298.73 A 150 150 0 0 1 170.54 207.97 L 252.75 200.95 A 67.5 67.5 0 0 0 271.15 241.79 Z" fill="#BB5566"`.
        result = result && ` stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 170.54 207.97 A 150 150 0 0 1 184.62 130.61 L 259.08 166.14 A 67.5 67.5 0 0 0 252.75 200.95 Z" fill="#88CCEE"`.
        result = result && ` stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 184.62 130.61 A 150 150 0 0 1 221.73 81.87 L 275.78 144.2 A 67.5 67.5 0 0 0 259.08 166.14 Z" fill="#117733" s`.
        result = result && `troke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 221.73 81.87 A 150 150 0 0 1 263.77 56.14 L 294.7 132.62 A 67.5 67.5 0 0 0 275.78 144.2 Z" fill="#882255" str`.
        result = result && `oke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 263.77 56.14 A 150 150 0 0 1 296.55 47.04 L 309.45 128.53 A 67.5 67.5 0 0 0 294.7 132.62 Z" fill="#999933" st`.
        result = result && `roke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 296.55 47.04 A 150 150 0 0 1 320 45.2 L 320 127.7 A 67.5 67.5 0 0 0 309.45 128.53 Z" fill="#AA4499" stroke="#`.
        result = result && `FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<text x="418.65" y="153.75" font-size="12" text-anchor="middle" fill="#FFFFFF">36 %</text>` && |\n|.
        result = result && `<text x="323.24" y="308.21" font-size="12" text-anchor="middle" fill="#222222">27 %</text>` && |\n|.
        result = result && `<text x="220.86" y="244.2" font-size="12" text-anchor="middle" fill="#FFFFFF">11 %</text>` && |\n|.
        result = result && `<text x="213.01" y="180.04" font-size="12" text-anchor="middle" fill="#222222">8 %</text>` && |\n|.
        result = result && `<text x="233.48" y="133.63" font-size="12" text-anchor="middle" fill="#FFFFFF">7 %</text>` && |\n|.
        result = result && `<text x="263.22" y="106.76" font-size="12" text-anchor="middle" fill="#FFFFFF">5 %</text>` && |\n|.
        result = result && `<text x="320" y="208.82" font-size="12" text-anchor="middle" fill="#444444">Costs in EUR</text>` && |\n|.
        result = result && `<text x="320" y="192.2" font-size="16" font-weight="bold" text-anchor="middle" fill="#222222">11.610</text>` && |\n|.
        result = result && `</svg>` && |\n|.
      WHEN `donut-three`.
        result = `<svg xmlns="http://www.w3.org/2000/svg" width="640" height="400" viewBox="0 0 640 400" role="img" font-family="Helvetica`.
        result = result && `, Arial, sans-serif">` && |\n|.
        result = result && `<title>Market share</title>` && |\n|.
        result = result && `<desc>Donut chart: 3 categories from ACME GmbH to Sample Corp., 1 series (Market share), values from 20 % to 45 %.</desc`.
        result = result && `>` && |\n|.
        result = result && `<rect x="0" y="0" width="640" height="400" fill="#FFFFFF"/>` && |\n|.
        result = result && `<text x="320" y="23.49" font-size="16" font-weight="bold" text-anchor="middle" fill="#222222">Market share</text>` && |\n|.
        result = result && `<rect x="113.29" y="375.8" width="10" height="10" fill="#004488"/>` && |\n|.
        result = result && `<text x="129.29" y="385.11" font-size="12" fill="#444444">ACME GmbH (45 %)</text>` && |\n|.
        result = result && `<rect x="258.64" y="375.8" width="10" height="10" fill="#DDAA33"/>` && |\n|.
        result = result && `<text x="274.64" y="385.11" font-size="12" fill="#444444">Example AG (35 %)</text>` && |\n|.
        result = result && `<rect x="398.67" y="375.8" width="10" height="10" fill="#BB5566"/>` && |\n|.
        result = result && `<text x="414.67" y="385.11" font-size="12" fill="#444444">Sample Corp. (20 %)</text>` && |\n|.
        result = result && `<path d="M 320 45.2 A 157.2 157.2 0 0 1 368.58 351.91 L 346.72 284.63 A 86.46 86.46 0 0 0 320 115.94 Z" fill="#004488" s`.
        result = result && `troke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 368.58 351.91 A 157.2 157.2 0 0 1 170.49 153.82 L 237.77 175.68 A 86.46 86.46 0 0 0 346.72 284.63 Z" fill="#D`.
        result = result && `DAA33" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 170.49 153.82 A 157.2 157.2 0 0 1 320 45.2 L 320 115.94 A 86.46 86.46 0 0 0 237.77 175.68 Z" fill="#BB5566" s`.
        result = result && `troke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<text x="440.33" y="187.65" font-size="12" text-anchor="middle" fill="#FFFFFF">45 %</text>` && |\n|.
        result = result && `<text x="233.85" y="292.85" font-size="12" text-anchor="middle" fill="#222222">35 %</text>` && |\n|.
        result = result && `<text x="248.39" y="108.15" font-size="12" text-anchor="middle" fill="#FFFFFF">20 %</text>` && |\n|.
        result = result && `<text x="320" y="216.02" font-size="12" text-anchor="middle" fill="#444444">Market share</text>` && |\n|.
        result = result && `<text x="320" y="199.4" font-size="16" font-weight="bold" text-anchor="middle" fill="#222222">100 %</text>` && |\n|.
        result = result && `</svg>` && |\n|.
      WHEN `line-four-series`.
        result = `<svg xmlns="http://www.w3.org/2000/svg" width="640" height="400" viewBox="0 0 640 400" role="img" font-family="Helvetica`.
        result = result && `, Arial, sans-serif">` && |\n|.
        result = result && `<title>Orders per month and region</title>` && |\n|.
        result = result && `<desc>Line chart: 12 categories from Jan to Dec, 4 series (North, South, East, West), values from 60 to 220.</desc>` && |\n|.
        result = result && `<rect x="0" y="0" width="640" height="400" fill="#FFFFFF"/>` && |\n|.
        result = result && `<text x="320" y="23.49" font-size="16" font-weight="bold" text-anchor="middle" fill="#222222">Orders per month and regio`.
        result = result && `n</text>` && |\n|.
        result = result && `<line x1="184.98" y1="380.8" x2="204.98" y2="380.8" stroke="#004488" stroke-width="2"/>` && |\n|.
        result = result && `<path d="M 190.98 380.8 A 4 4 0 0 1 198.98 380.8 A 4 4 0 0 1 190.98 380.8 Z" fill="#004488" stroke="#FFFFFF" stroke-widt`.
        result = result && `h="1"/>` && |\n|.
        result = result && `<text x="210.98" y="385.11" font-size="12" fill="#444444">North</text>` && |\n|.
        result = result && `<line x1="258.32" y1="380.8" x2="278.32" y2="380.8" stroke="#DDAA33" stroke-width="2"/>` && |\n|.
        result = result && `<path d="M 264.92 377.4 L 271.72 377.4 L 271.72 384.2 L 264.92 384.2 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width="1"`.
        result = result && `/>` && |\n|.
        result = result && `<text x="284.32" y="385.11" font-size="12" fill="#444444">South</text>` && |\n|.
        result = result && `<line x1="333.67" y1="380.8" x2="353.67" y2="380.8" stroke="#BB5566" stroke-width="2"/>` && |\n|.
        result = result && `<path d="M 343.67 376.2 L 347.67 384.2 L 339.67 384.2 Z" fill="#BB5566" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<text x="359.67" y="385.11" font-size="12" fill="#444444">East</text>` && |\n|.
        result = result && `<line x1="401.69" y1="380.8" x2="421.69" y2="380.8" stroke="#88CCEE" stroke-width="2"/>` && |\n|.
        result = result && `<path d="M 411.69 376 L 416.49 380.8 L 411.69 385.6 L 406.89 380.8 Z" fill="#88CCEE" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<text x="427.69" y="385.11" font-size="12" fill="#444444">West</text>` && |\n|.
        result = result && `<text x="12" y="49.82" font-size="12" font-weight="bold" fill="#444444">Orders</text>` && |\n|.
        result = result && `<text x="333.01" y="357.82" font-size="12" font-weight="bold" text-anchor="middle" fill="#444444">Month</text>` && |\n|.
        result = result && `<line x1="38.02" y1="273.65" x2="628" y2="273.65" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="38.02" y1="221.71" x2="628" y2="221.71" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="38.02" y1="169.78" x2="628" y2="169.78" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="38.02" y1="117.84" x2="628" y2="117.84" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="38.02" y1="65.91" x2="628" y2="65.91" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<text x="32.02" y="329.89" font-size="12" text-anchor="end" fill="#444444">0</text>` && |\n|.
        result = result && `<text x="32.02" y="277.96" font-size="12" text-anchor="end" fill="#444444">50</text>` && |\n|.
        result = result && `<text x="32.02" y="226.02" font-size="12" text-anchor="end" fill="#444444">100</text>` && |\n|.
        result = result && `<text x="32.02" y="174.09" font-size="12" text-anchor="end" fill="#444444">150</text>` && |\n|.
        result = result && `<text x="32.02" y="122.15" font-size="12" text-anchor="end" fill="#444444">200</text>` && |\n|.
        result = result && `<text x="32.02" y="70.22" font-size="12" text-anchor="end" fill="#444444">250</text>` && |\n|.
        result = result && `<text x="62.6" y="340.2" font-size="12" text-anchor="middle" fill="#444444">Jan</text>` && |\n|.
        result = result && `<text x="111.76" y="340.2" font-size="12" text-anchor="middle" fill="#444444">Feb</text>` && |\n|.
        result = result && `<text x="160.93" y="340.2" font-size="12" text-anchor="middle" fill="#444444">Mar</text>` && |\n|.
        result = result && `<text x="210.09" y="340.2" font-size="12" text-anchor="middle" fill="#444444">Apr</text>` && |\n|.
        result = result && `<text x="259.26" y="340.2" font-size="12" text-anchor="middle" fill="#444444">May</text>` && |\n|.
        result = result && `<text x="308.43" y="340.2" font-size="12" text-anchor="middle" fill="#444444">Jun</text>` && |\n|.
        result = result && `<text x="357.59" y="340.2" font-size="12" text-anchor="middle" fill="#444444">Jul</text>` && |\n|.
        result = result && `<text x="406.76" y="340.2" font-size="12" text-anchor="middle" fill="#444444">Aug</text>` && |\n|.
        result = result && `<text x="455.92" y="340.2" font-size="12" text-anchor="middle" fill="#444444">Sep</text>` && |\n|.
        result = result && `<text x="505.09" y="340.2" font-size="12" text-anchor="middle" fill="#444444">Oct</text>` && |\n|.
        result = result && `<text x="554.25" y="340.2" font-size="12" text-anchor="middle" fill="#444444">Nov</text>` && |\n|.
        result = result && `<text x="603.42" y="340.2" font-size="12" text-anchor="middle" fill="#444444">Dec</text>` && |\n|.
        result = result && `<line x1="38.02" y1="325.58" x2="628" y2="325.58" stroke="#666666" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 62.6 200.94 L 111.76 185.36 L 160.93 169.78 L 210.09 171.86 L 259.26 159.39 L 308.43 146.93 L 357.59 151.08 L`.
        result = result && ` 406.76 138.62 L 455.92 143.81 L 505.09 128.23 L 554.25 112.65 L 603.42 97.07" fill="none" stroke="#004488" stroke-width`.
        result = result && `="2"/>` && |\n|.
        result = result && `<path d="M 62.6 232.1 L 111.76 226.91 L 160.93 211.33 L 210.09 195.75 L 259.26 190.55 L 308.43 192.63 L 357.59 180.17 L `.
        result = result && `406.76 169.78 L 455.92 174.97 L 505.09 159.39 L 554.25 161.47 L 603.42 149" fill="none" stroke="#DDAA33" stroke-width="2`.
        result = result && `"/>` && |\n|.
        result = result && `<path d="M 62.6 263.26 L 111.76 250.8 L 160.93 252.87 L 210.09 237.29 L 259.26 232.1 L 308.43 221.71 L 357.59 211.33 L 4`.
        result = result && `06.76 216.52 L 455.92 200.94 L 505.09 203.02 L 554.25 190.55 L 603.42 180.17" fill="none" stroke="#BB5566" stroke-width=`.
        result = result && `"2"/>` && |\n|.
        result = result && `<path d="M 62.6 169.78 L 111.76 180.17 L 160.93 174.97 L 210.09 182.24 L 259.26 169.78 L 308.43 164.58 L 357.59 169.78 L`.
        result = result && ` 406.76 159.39 L 455.92 154.2 L 505.09 161.47 L 554.25 149 L 603.42 143.81" fill="none" stroke="#88CCEE" stroke-width="2`.
        result = result && `"/>` && |\n|.
        result = result && `<path d="M 58.6 200.94 A 4 4 0 0 1 66.6 200.94 A 4 4 0 0 1 58.6 200.94 Z" fill="#004488" stroke="#FFFFFF" stroke-width="`.
        result = result && `1"/>` && |\n|.
        result = result && `<path d="M 107.76 185.36 A 4 4 0 0 1 115.76 185.36 A 4 4 0 0 1 107.76 185.36 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 156.93 169.78 A 4 4 0 0 1 164.93 169.78 A 4 4 0 0 1 156.93 169.78 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 206.09 171.86 A 4 4 0 0 1 214.09 171.86 A 4 4 0 0 1 206.09 171.86 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 255.26 159.39 A 4 4 0 0 1 263.26 159.39 A 4 4 0 0 1 255.26 159.39 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 304.43 146.93 A 4 4 0 0 1 312.43 146.93 A 4 4 0 0 1 304.43 146.93 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 353.59 151.08 A 4 4 0 0 1 361.59 151.08 A 4 4 0 0 1 353.59 151.08 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 402.76 138.62 A 4 4 0 0 1 410.76 138.62 A 4 4 0 0 1 402.76 138.62 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 451.92 143.81 A 4 4 0 0 1 459.92 143.81 A 4 4 0 0 1 451.92 143.81 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 501.09 128.23 A 4 4 0 0 1 509.09 128.23 A 4 4 0 0 1 501.09 128.23 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 550.25 112.65 A 4 4 0 0 1 558.25 112.65 A 4 4 0 0 1 550.25 112.65 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 599.42 97.07 A 4 4 0 0 1 607.42 97.07 A 4 4 0 0 1 599.42 97.07 Z" fill="#004488" stroke="#FFFFFF" stroke-widt`.
        result = result && `h="1"/>` && |\n|.
        result = result && `<path d="M 59.2 228.7 L 66 228.7 L 66 235.5 L 59.2 235.5 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 108.36 223.51 L 115.16 223.51 L 115.16 230.31 L 108.36 230.31 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 157.53 207.93 L 164.33 207.93 L 164.33 214.73 L 157.53 214.73 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 206.69 192.35 L 213.49 192.35 L 213.49 199.15 L 206.69 199.15 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 255.86 187.15 L 262.66 187.15 L 262.66 193.95 L 255.86 193.95 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 305.03 189.23 L 311.83 189.23 L 311.83 196.03 L 305.03 196.03 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 354.19 176.77 L 360.99 176.77 L 360.99 183.57 L 354.19 183.57 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 403.36 166.38 L 410.16 166.38 L 410.16 173.18 L 403.36 173.18 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 452.52 171.57 L 459.32 171.57 L 459.32 178.37 L 452.52 178.37 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 501.69 155.99 L 508.49 155.99 L 508.49 162.79 L 501.69 162.79 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 550.85 158.07 L 557.65 158.07 L 557.65 164.87 L 550.85 164.87 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 600.02 145.6 L 606.82 145.6 L 606.82 152.4 L 600.02 152.4 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width="1"`.
        result = result && `/>` && |\n|.
        result = result && `<path d="M 62.6 258.66 L 66.6 266.66 L 58.6 266.66 Z" fill="#BB5566" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 111.76 246.2 L 115.76 254.2 L 107.76 254.2 Z" fill="#BB5566" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 160.93 248.27 L 164.93 256.27 L 156.93 256.27 Z" fill="#BB5566" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 210.09 232.69 L 214.09 240.69 L 206.09 240.69 Z" fill="#BB5566" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 259.26 227.5 L 263.26 235.5 L 255.26 235.5 Z" fill="#BB5566" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 308.43 217.11 L 312.43 225.11 L 304.43 225.11 Z" fill="#BB5566" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 357.59 206.73 L 361.59 214.73 L 353.59 214.73 Z" fill="#BB5566" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 406.76 211.92 L 410.76 219.92 L 402.76 219.92 Z" fill="#BB5566" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 455.92 196.34 L 459.92 204.34 L 451.92 204.34 Z" fill="#BB5566" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 505.09 198.42 L 509.09 206.42 L 501.09 206.42 Z" fill="#BB5566" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 554.25 185.95 L 558.25 193.95 L 550.25 193.95 Z" fill="#BB5566" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 603.42 175.57 L 607.42 183.57 L 599.42 183.57 Z" fill="#BB5566" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 62.6 164.98 L 67.4 169.78 L 62.6 174.58 L 57.8 169.78 Z" fill="#88CCEE" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 111.76 175.37 L 116.56 180.17 L 111.76 184.97 L 106.96 180.17 Z" fill="#88CCEE" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 160.93 170.17 L 165.73 174.97 L 160.93 179.77 L 156.13 174.97 Z" fill="#88CCEE" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 210.09 177.44 L 214.89 182.24 L 210.09 187.04 L 205.29 182.24 Z" fill="#88CCEE" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 259.26 164.98 L 264.06 169.78 L 259.26 174.58 L 254.46 169.78 Z" fill="#88CCEE" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 308.43 159.78 L 313.23 164.58 L 308.43 169.38 L 303.63 164.58 Z" fill="#88CCEE" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 357.59 164.98 L 362.39 169.78 L 357.59 174.58 L 352.79 169.78 Z" fill="#88CCEE" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 406.76 154.59 L 411.56 159.39 L 406.76 164.19 L 401.96 159.39 Z" fill="#88CCEE" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 455.92 149.4 L 460.72 154.2 L 455.92 159 L 451.12 154.2 Z" fill="#88CCEE" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 505.09 156.67 L 509.89 161.47 L 505.09 166.27 L 500.29 161.47 Z" fill="#88CCEE" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 554.25 144.2 L 559.05 149 L 554.25 153.8 L 549.45 149 Z" fill="#88CCEE" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 603.42 139.01 L 608.22 143.81 L 603.42 148.61 L 598.62 143.81 Z" fill="#88CCEE" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `</svg>` && |\n|.
      WHEN `line-negative`.
        result = `<svg xmlns="http://www.w3.org/2000/svg" width="640" height="400" viewBox="0 0 640 400" role="img" font-family="Helvetica`.
        result = result && `, Arial, sans-serif">` && |\n|.
        result = result && `<title>Profit per month</title>` && |\n|.
        result = result && `<desc>Line chart: 6 categories from January to June, 2 series (ACME GmbH, Example AG), values from -110 to 150.</desc>` && |\n|.
        result = result && `<rect x="0" y="0" width="640" height="400" fill="#FFFFFF"/>` && |\n|.
        result = result && `<text x="320" y="23.49" font-size="16" font-weight="bold" text-anchor="middle" fill="#222222">Profit per month</text>` && |\n|.
        result = result && `<line x1="214.99" y1="380.8" x2="234.99" y2="380.8" stroke="#004488" stroke-width="2"/>` && |\n|.
        result = result && `<path d="M 220.99 380.8 A 4 4 0 0 1 228.99 380.8 A 4 4 0 0 1 220.99 380.8 Z" fill="#004488" stroke="#FFFFFF" stroke-widt`.
        result = result && `h="1"/>` && |\n|.
        result = result && `<text x="240.99" y="385.11" font-size="12" fill="#444444">ACME GmbH</text>` && |\n|.
        result = result && `<line x1="331.66" y1="380.8" x2="351.66" y2="380.8" stroke="#DDAA33" stroke-width="2"/>` && |\n|.
        result = result && `<path d="M 338.26 377.4 L 345.06 377.4 L 345.06 384.2 L 338.26 384.2 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width="1"`.
        result = result && `/>` && |\n|.
        result = result && `<text x="357.66" y="385.11" font-size="12" fill="#444444">Example AG</text>` && |\n|.
        result = result && `<text x="12" y="49.82" font-size="12" font-weight="bold" fill="#444444">EUR thousand</text>` && |\n|.
        result = result && `<line x1="42.01" y1="345.98" x2="628" y2="345.98" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="42.01" y1="299.3" x2="628" y2="299.3" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="42.01" y1="252.63" x2="628" y2="252.63" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="42.01" y1="159.27" x2="628" y2="159.27" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="42.01" y1="112.59" x2="628" y2="112.59" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="42.01" y1="65.91" x2="628" y2="65.91" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<text x="36.01" y="350.29" font-size="12" text-anchor="end" fill="#444444">-150</text>` && |\n|.
        result = result && `<text x="36.01" y="303.61" font-size="12" text-anchor="end" fill="#444444">-100</text>` && |\n|.
        result = result && `<text x="36.01" y="256.93" font-size="12" text-anchor="end" fill="#444444">-50</text>` && |\n|.
        result = result && `<text x="36.01" y="210.25" font-size="12" text-anchor="end" fill="#444444">0</text>` && |\n|.
        result = result && `<text x="36.01" y="163.57" font-size="12" text-anchor="end" fill="#444444">50</text>` && |\n|.
        result = result && `<text x="36.01" y="116.9" font-size="12" text-anchor="end" fill="#444444">100</text>` && |\n|.
        result = result && `<text x="36.01" y="70.22" font-size="12" text-anchor="end" fill="#444444">150</text>` && |\n|.
        result = result && `<text x="90.84" y="360.6" font-size="12" text-anchor="middle" fill="#444444">January</text>` && |\n|.
        result = result && `<text x="188.51" y="360.6" font-size="12" text-anchor="middle" fill="#444444">February</text>` && |\n|.
        result = result && `<text x="286.17" y="360.6" font-size="12" text-anchor="middle" fill="#444444">March</text>` && |\n|.
        result = result && `<text x="383.84" y="360.6" font-size="12" text-anchor="middle" fill="#444444">April</text>` && |\n|.
        result = result && `<text x="481.5" y="360.6" font-size="12" text-anchor="middle" fill="#444444">May</text>` && |\n|.
        result = result && `<text x="579.17" y="360.6" font-size="12" text-anchor="middle" fill="#444444">June</text>` && |\n|.
        result = result && `<line x1="42.01" y1="205.95" x2="628" y2="205.95" stroke="#666666" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 90.84 93.92 L 188.51 247.96 L 286.17 131.26 L 383.84 308.64 L 481.5 149.93 L 579.17 65.91" fill="none" stroke`.
        result = result && `="#004488" stroke-width="2"/>` && |\n|.
        result = result && `<path d="M 90.84 121.92 L 188.51 177.94 L 286.17 261.96 L 383.84 224.62 L 481.5 103.25 L 579.17 117.26" fill="none" stro`.
        result = result && `ke="#DDAA33" stroke-width="2"/>` && |\n|.
        result = result && `<path d="M 86.84 93.92 A 4 4 0 0 1 94.84 93.92 A 4 4 0 0 1 86.84 93.92 Z" fill="#004488" stroke="#FFFFFF" stroke-width="`.
        result = result && `1"/>` && |\n|.
        result = result && `<path d="M 184.51 247.96 A 4 4 0 0 1 192.51 247.96 A 4 4 0 0 1 184.51 247.96 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 282.17 131.26 A 4 4 0 0 1 290.17 131.26 A 4 4 0 0 1 282.17 131.26 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 379.84 308.64 A 4 4 0 0 1 387.84 308.64 A 4 4 0 0 1 379.84 308.64 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 477.5 149.93 A 4 4 0 0 1 485.5 149.93 A 4 4 0 0 1 477.5 149.93 Z" fill="#004488" stroke="#FFFFFF" stroke-widt`.
        result = result && `h="1"/>` && |\n|.
        result = result && `<path d="M 575.17 65.91 A 4 4 0 0 1 583.17 65.91 A 4 4 0 0 1 575.17 65.91 Z" fill="#004488" stroke="#FFFFFF" stroke-widt`.
        result = result && `h="1"/>` && |\n|.
        result = result && `<path d="M 87.44 118.52 L 94.24 118.52 L 94.24 125.32 L 87.44 125.32 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width="1"`.
        result = result && `/>` && |\n|.
        result = result && `<path d="M 185.11 174.54 L 191.91 174.54 L 191.91 181.34 L 185.11 181.34 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 282.77 258.56 L 289.57 258.56 L 289.57 265.36 L 282.77 265.36 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 380.44 221.22 L 387.24 221.22 L 387.24 228.02 L 380.44 228.02 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 478.1 99.85 L 484.9 99.85 L 484.9 106.65 L 478.1 106.65 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 575.77 113.86 L 582.57 113.86 L 582.57 120.66 L 575.77 120.66 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `</svg>` && |\n|.
      WHEN `line-one-series`.
        result = `<svg xmlns="http://www.w3.org/2000/svg" width="640" height="400" viewBox="0 0 640 400" role="img" font-family="Helvetica`.
        result = result && `, Arial, sans-serif">` && |\n|.
        result = result && `<title>Revenue of ACME GmbH per quarter</title>` && |\n|.
        result = result && `<desc>Line chart: 4 categories from Q1 to Q4, 1 series (ACME GmbH), values from 1.200,5 to 1.625.</desc>` && |\n|.
        result = result && `<rect x="0" y="0" width="640" height="400" fill="#FFFFFF"/>` && |\n|.
        result = result && `<text x="320" y="23.49" font-size="16" font-weight="bold" text-anchor="middle" fill="#222222">Revenue of ACME GmbH per q`.
        result = result && `uarter</text>` && |\n|.
        result = result && `<text x="12" y="49.82" font-size="12" font-weight="bold" fill="#444444">EUR</text>` && |\n|.
        result = result && `<line x1="48.02" y1="336.55" x2="628" y2="336.55" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="48.02" y1="302.72" x2="628" y2="302.72" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="48.02" y1="268.89" x2="628" y2="268.89" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="48.02" y1="235.06" x2="628" y2="235.06" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="48.02" y1="201.23" x2="628" y2="201.23" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="48.02" y1="167.4" x2="628" y2="167.4" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="48.02" y1="133.57" x2="628" y2="133.57" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="48.02" y1="99.74" x2="628" y2="99.74" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="48.02" y1="65.91" x2="628" y2="65.91" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<text x="42.02" y="374.69" font-size="12" text-anchor="end" fill="#444444">0</text>` && |\n|.
        result = result && `<text x="42.02" y="340.86" font-size="12" text-anchor="end" fill="#444444">200</text>` && |\n|.
        result = result && `<text x="42.02" y="307.03" font-size="12" text-anchor="end" fill="#444444">400</text>` && |\n|.
        result = result && `<text x="42.02" y="273.2" font-size="12" text-anchor="end" fill="#444444">600</text>` && |\n|.
        result = result && `<text x="42.02" y="239.37" font-size="12" text-anchor="end" fill="#444444">800</text>` && |\n|.
        result = result && `<text x="42.02" y="205.54" font-size="12" text-anchor="end" fill="#444444">1.000</text>` && |\n|.
        result = result && `<text x="42.02" y="171.71" font-size="12" text-anchor="end" fill="#444444">1.200</text>` && |\n|.
        result = result && `<text x="42.02" y="137.88" font-size="12" text-anchor="end" fill="#444444">1.400</text>` && |\n|.
        result = result && `<text x="42.02" y="104.05" font-size="12" text-anchor="end" fill="#444444">1.600</text>` && |\n|.
        result = result && `<text x="42.02" y="70.22" font-size="12" text-anchor="end" fill="#444444">1.800</text>` && |\n|.
        result = result && `<text x="120.52" y="385" font-size="12" text-anchor="middle" fill="#444444">Q1</text>` && |\n|.
        result = result && `<text x="265.52" y="385" font-size="12" text-anchor="middle" fill="#444444">Q2</text>` && |\n|.
        result = result && `<text x="410.51" y="385" font-size="12" text-anchor="middle" fill="#444444">Q3</text>` && |\n|.
        result = result && `<text x="555.5" y="385" font-size="12" text-anchor="middle" fill="#444444">Q4</text>` && |\n|.
        result = result && `<line x1="48.02" y1="370.38" x2="628" y2="370.38" stroke="#666666" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 120.52 167.32 L 265.52 128.49 L 410.51 148.67 L 555.5 95.51" fill="none" stroke="#004488" stroke-width="2"/>` && |\n|.
        result = result && `<path d="M 116.52 167.32 A 4 4 0 0 1 124.52 167.32 A 4 4 0 0 1 116.52 167.32 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 261.52 128.49 A 4 4 0 0 1 269.52 128.49 A 4 4 0 0 1 261.52 128.49 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 406.51 148.67 A 4 4 0 0 1 414.51 148.67 A 4 4 0 0 1 406.51 148.67 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 551.5 95.51 A 4 4 0 0 1 559.5 95.51 A 4 4 0 0 1 551.5 95.51 Z" fill="#004488" stroke="#FFFFFF" stroke-width="`.
        result = result && `1"/>` && |\n|.
        result = result && `</svg>` && |\n|.
      WHEN `line-single`.
        result = `<svg xmlns="http://www.w3.org/2000/svg" width="640" height="400" viewBox="0 0 640 400" role="img" font-family="Helvetica`.
        result = result && `, Arial, sans-serif">` && |\n|.
        result = result && `<title>Revenue in the first quarter</title>` && |\n|.
        result = result && `<desc>Line chart: 1 category (Q1), 3 series (ACME GmbH, Example AG, Sample Corp.), values from 640 to 1.200,5.</desc>` && |\n|.
        result = result && `<rect x="0" y="0" width="640" height="400" fill="#FFFFFF"/>` && |\n|.
        result = result && `<text x="320" y="23.49" font-size="16" font-weight="bold" text-anchor="middle" fill="#222222">Revenue in the first quart`.
        result = result && `er</text>` && |\n|.
        result = result && `<line x1="156.31" y1="380.8" x2="176.31" y2="380.8" stroke="#004488" stroke-width="2"/>` && |\n|.
        result = result && `<path d="M 162.31 380.8 A 4 4 0 0 1 170.31 380.8 A 4 4 0 0 1 162.31 380.8 Z" fill="#004488" stroke="#FFFFFF" stroke-widt`.
        result = result && `h="1"/>` && |\n|.
        result = result && `<text x="182.31" y="385.11" font-size="12" fill="#444444">ACME GmbH</text>` && |\n|.
        result = result && `<line x1="272.98" y1="380.8" x2="292.98" y2="380.8" stroke="#DDAA33" stroke-width="2"/>` && |\n|.
        result = result && `<path d="M 279.58 377.4 L 286.38 377.4 L 286.38 384.2 L 279.58 384.2 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width="1"`.
        result = result && `/>` && |\n|.
        result = result && `<text x="298.98" y="385.11" font-size="12" fill="#444444">Example AG</text>` && |\n|.
        result = result && `<line x1="384.34" y1="380.8" x2="404.34" y2="380.8" stroke="#BB5566" stroke-width="2"/>` && |\n|.
        result = result && `<path d="M 394.34 376.2 L 398.34 384.2 L 390.34 384.2 Z" fill="#BB5566" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<text x="410.34" y="385.11" font-size="12" fill="#444444">Sample Corp.</text>` && |\n|.
        result = result && `<text x="12" y="49.82" font-size="12" font-weight="bold" fill="#444444">EUR</text>` && |\n|.
        result = result && `<line x1="48.02" y1="305.97" x2="628" y2="305.97" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="48.02" y1="265.96" x2="628" y2="265.96" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="48.02" y1="225.95" x2="628" y2="225.95" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="48.02" y1="185.94" x2="628" y2="185.94" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="48.02" y1="145.93" x2="628" y2="145.93" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="48.02" y1="105.92" x2="628" y2="105.92" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="48.02" y1="65.91" x2="628" y2="65.91" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<text x="42.02" y="350.29" font-size="12" text-anchor="end" fill="#444444">0</text>` && |\n|.
        result = result && `<text x="42.02" y="310.28" font-size="12" text-anchor="end" fill="#444444">200</text>` && |\n|.
        result = result && `<text x="42.02" y="270.27" font-size="12" text-anchor="end" fill="#444444">400</text>` && |\n|.
        result = result && `<text x="42.02" y="230.26" font-size="12" text-anchor="end" fill="#444444">600</text>` && |\n|.
        result = result && `<text x="42.02" y="190.25" font-size="12" text-anchor="end" fill="#444444">800</text>` && |\n|.
        result = result && `<text x="42.02" y="150.24" font-size="12" text-anchor="end" fill="#444444">1.000</text>` && |\n|.
        result = result && `<text x="42.02" y="110.23" font-size="12" text-anchor="end" fill="#444444">1.200</text>` && |\n|.
        result = result && `<text x="42.02" y="70.22" font-size="12" text-anchor="end" fill="#444444">1.400</text>` && |\n|.
        result = result && `<text x="338.01" y="360.6" font-size="12" text-anchor="middle" fill="#444444">Q1</text>` && |\n|.
        result = result && `<line x1="48.02" y1="345.98" x2="628" y2="345.98" stroke="#666666" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 334.01 105.82 A 4 4 0 0 1 342.01 105.82 A 4 4 0 0 1 334.01 105.82 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 334.61 146.53 L 341.41 146.53 L 341.41 153.33 L 334.61 153.33 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 338.01 213.35 L 342.01 221.35 L 334.01 221.35 Z" fill="#BB5566" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `</svg>` && |\n|.
      WHEN `line-sixty-days`.
        result = `<svg xmlns="http://www.w3.org/2000/svg" width="640" height="400" viewBox="0 0 640 400" role="img" font-family="Helvetica`.
        result = result && `, Arial, sans-serif">` && |\n|.
        result = result && `<title>Orders per day</title>` && |\n|.
        result = result && `<desc>Line chart: 60 categories from Day 1 to Day 60, 2 series (North, South), values from 80 to 227.</desc>` && |\n|.
        result = result && `<rect x="0" y="0" width="640" height="400" fill="#FFFFFF"/>` && |\n|.
        result = result && `<text x="320" y="23.49" font-size="16" font-weight="bold" text-anchor="middle" fill="#222222">Orders per day</text>` && |\n|.
        result = result && `<line x1="254.65" y1="380.8" x2="274.65" y2="380.8" stroke="#004488" stroke-width="2"/>` && |\n|.
        result = result && `<path d="M 260.65 380.8 A 4 4 0 0 1 268.65 380.8 A 4 4 0 0 1 260.65 380.8 Z" fill="#004488" stroke="#FFFFFF" stroke-widt`.
        result = result && `h="1"/>` && |\n|.
        result = result && `<text x="280.65" y="385.11" font-size="12" fill="#444444">North</text>` && |\n|.
        result = result && `<line x1="327.99" y1="380.8" x2="347.99" y2="380.8" stroke="#DDAA33" stroke-width="2"/>` && |\n|.
        result = result && `<path d="M 334.59 377.4 L 341.39 377.4 L 341.39 384.2 L 334.59 384.2 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width="1"`.
        result = result && `/>` && |\n|.
        result = result && `<text x="353.99" y="385.11" font-size="12" fill="#444444">South</text>` && |\n|.
        result = result && `<text x="12" y="49.82" font-size="12" font-weight="bold" fill="#444444">Orders</text>` && |\n|.
        result = result && `<line x1="38.02" y1="289.97" x2="628" y2="289.97" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="38.02" y1="233.95" x2="628" y2="233.95" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="38.02" y1="177.94" x2="628" y2="177.94" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="38.02" y1="121.92" x2="628" y2="121.92" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="38.02" y1="65.91" x2="628" y2="65.91" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<text x="32.02" y="350.29" font-size="12" text-anchor="end" fill="#444444">0</text>` && |\n|.
        result = result && `<text x="32.02" y="294.28" font-size="12" text-anchor="end" fill="#444444">50</text>` && |\n|.
        result = result && `<text x="32.02" y="238.26" font-size="12" text-anchor="end" fill="#444444">100</text>` && |\n|.
        result = result && `<text x="32.02" y="182.25" font-size="12" text-anchor="end" fill="#444444">150</text>` && |\n|.
        result = result && `<text x="32.02" y="126.23" font-size="12" text-anchor="end" fill="#444444">200</text>` && |\n|.
        result = result && `<text x="32.02" y="70.22" font-size="12" text-anchor="end" fill="#444444">250</text>` && |\n|.
        result = result && `<text x="42.93" y="360.6" font-size="12" text-anchor="middle" fill="#444444">Day 1</text>` && |\n|.
        result = result && `<text x="92.1" y="360.6" font-size="12" text-anchor="middle" fill="#444444">Day 6</text>` && |\n|.
        result = result && `<text x="141.26" y="360.6" font-size="12" text-anchor="middle" fill="#444444">Day 11</text>` && |\n|.
        result = result && `<text x="190.43" y="360.6" font-size="12" text-anchor="middle" fill="#444444">Day 16</text>` && |\n|.
        result = result && `<text x="239.59" y="360.6" font-size="12" text-anchor="middle" fill="#444444">Day 21</text>` && |\n|.
        result = result && `<text x="288.76" y="360.6" font-size="12" text-anchor="middle" fill="#444444">Day 26</text>` && |\n|.
        result = result && `<text x="337.92" y="360.6" font-size="12" text-anchor="middle" fill="#444444">Day 31</text>` && |\n|.
        result = result && `<text x="387.09" y="360.6" font-size="12" text-anchor="middle" fill="#444444">Day 36</text>` && |\n|.
        result = result && `<text x="436.26" y="360.6" font-size="12" text-anchor="middle" fill="#444444">Day 41</text>` && |\n|.
        result = result && `<text x="485.42" y="360.6" font-size="12" text-anchor="middle" fill="#444444">Day 46</text>` && |\n|.
        result = result && `<text x="534.59" y="360.6" font-size="12" text-anchor="middle" fill="#444444">Day 51</text>` && |\n|.
        result = result && `<text x="583.75" y="360.6" font-size="12" text-anchor="middle" fill="#444444">Day 56</text>` && |\n|.
        result = result && `<line x1="38.02" y1="345.98" x2="628" y2="345.98" stroke="#666666" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 42.93 219.39 L 52.77 204.83 L 62.6 190.26 L 72.43 175.7 L 82.26 161.13 L 92.1 146.57 L 101.93 226.11 L 111.76`.
        result = result && ` 211.55 L 121.6 196.98 L 131.43 182.42 L 141.26 167.86 L 151.1 153.29 L 160.93 138.73 L 170.76 218.27 L 180.6 203.71 L 1`.
        result = result && `90.43 189.14 L 200.26 174.58 L 210.09 160.01 L 219.93 145.45 L 229.76 130.89 L 239.59 210.43 L 249.43 195.86 L 259.26 18`.
        result = result && `1.3 L 269.09 166.74 L 278.93 152.17 L 288.76 137.61 L 298.59 123.04 L 308.43 202.59 L 318.26 188.02 L 328.09 173.46 L 33`.
        result = result && `7.92 158.89 L 347.76 144.33 L 357.59 129.77 L 367.42 115.2 L 377.26 194.74 L 387.09 180.18 L 396.92 165.62 L 406.76 151.`.
        result = result && `05 L 416.59 136.49 L 426.42 121.92 L 436.26 107.36 L 446.09 186.9 L 455.92 172.34 L 465.75 157.77 L 475.59 143.21 L 485.`.
        result = result && `42 128.65 L 495.25 114.08 L 505.09 99.52 L 514.92 179.06 L 524.75 164.49 L 534.59 149.93 L 544.42 135.37 L 554.25 120.8 `.
        result = result && `L 564.09 106.24 L 573.92 91.67 L 583.75 171.22 L 593.58 156.65 L 603.42 142.09 L 613.25 127.52 L 623.08 112.96" fill="no`.
        result = result && `ne" stroke="#004488" stroke-width="2"/>` && |\n|.
        result = result && `<path d="M 42.93 246.28 L 52.77 236.19 L 62.6 226.11 L 72.43 216.03 L 82.26 256.36 L 92.1 246.28 L 101.93 236.19 L 111.7`.
        result = result && `6 226.11 L 121.6 216.03 L 131.43 256.36 L 141.26 246.28 L 151.1 236.19 L 160.93 226.11 L 170.76 216.03 L 180.6 256.36 L `.
        result = result && `190.43 246.28 L 200.26 236.19 L 210.09 226.11 L 219.93 216.03 L 229.76 256.36 L 239.59 246.28 L 249.43 236.19 L 259.26 2`.
        result = result && `26.11 L 269.09 216.03 L 278.93 256.36 L 288.76 246.28 L 298.59 236.19 L 308.43 226.11 L 318.26 216.03 L 328.09 256.36 L `.
        result = result && `337.92 246.28 L 347.76 236.19 L 357.59 226.11 L 367.42 216.03 L 377.26 256.36 L 387.09 246.28 L 396.92 236.19 L 406.76 2`.
        result = result && `26.11 L 416.59 216.03 L 426.42 256.36 L 436.26 246.28 L 446.09 236.19 L 455.92 226.11 L 465.75 216.03 L 475.59 256.36 L `.
        result = result && `485.42 246.28 L 495.25 236.19 L 505.09 226.11 L 514.92 216.03 L 524.75 256.36 L 534.59 246.28 L 544.42 236.19 L 554.25 2`.
        result = result && `26.11 L 564.09 216.03 L 573.92 256.36 L 583.75 246.28 L 593.58 236.19 L 603.42 226.11 L 613.25 216.03 L 623.08 256.36" f`.
        result = result && `ill="none" stroke="#DDAA33" stroke-width="2"/>` && |\n|.
        result = result && `<path d="M 38.93 219.39 A 4 4 0 0 1 46.93 219.39 A 4 4 0 0 1 38.93 219.39 Z" fill="#004488" stroke="#FFFFFF" stroke-widt`.
        result = result && `h="1"/>` && |\n|.
        result = result && `<path d="M 48.77 204.83 A 4 4 0 0 1 56.77 204.83 A 4 4 0 0 1 48.77 204.83 Z" fill="#004488" stroke="#FFFFFF" stroke-widt`.
        result = result && `h="1"/>` && |\n|.
        result = result && `<path d="M 58.6 190.26 A 4 4 0 0 1 66.6 190.26 A 4 4 0 0 1 58.6 190.26 Z" fill="#004488" stroke="#FFFFFF" stroke-width="`.
        result = result && `1"/>` && |\n|.
        result = result && `<path d="M 68.43 175.7 A 4 4 0 0 1 76.43 175.7 A 4 4 0 0 1 68.43 175.7 Z" fill="#004488" stroke="#FFFFFF" stroke-width="`.
        result = result && `1"/>` && |\n|.
        result = result && `<path d="M 78.26 161.13 A 4 4 0 0 1 86.26 161.13 A 4 4 0 0 1 78.26 161.13 Z" fill="#004488" stroke="#FFFFFF" stroke-widt`.
        result = result && `h="1"/>` && |\n|.
        result = result && `<path d="M 88.1 146.57 A 4 4 0 0 1 96.1 146.57 A 4 4 0 0 1 88.1 146.57 Z" fill="#004488" stroke="#FFFFFF" stroke-width="`.
        result = result && `1"/>` && |\n|.
        result = result && `<path d="M 97.93 226.11 A 4 4 0 0 1 105.93 226.11 A 4 4 0 0 1 97.93 226.11 Z" fill="#004488" stroke="#FFFFFF" stroke-wid`.
        result = result && `th="1"/>` && |\n|.
        result = result && `<path d="M 107.76 211.55 A 4 4 0 0 1 115.76 211.55 A 4 4 0 0 1 107.76 211.55 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 117.6 196.98 A 4 4 0 0 1 125.6 196.98 A 4 4 0 0 1 117.6 196.98 Z" fill="#004488" stroke="#FFFFFF" stroke-widt`.
        result = result && `h="1"/>` && |\n|.
        result = result && `<path d="M 127.43 182.42 A 4 4 0 0 1 135.43 182.42 A 4 4 0 0 1 127.43 182.42 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 137.26 167.86 A 4 4 0 0 1 145.26 167.86 A 4 4 0 0 1 137.26 167.86 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 147.1 153.29 A 4 4 0 0 1 155.1 153.29 A 4 4 0 0 1 147.1 153.29 Z" fill="#004488" stroke="#FFFFFF" stroke-widt`.
        result = result && `h="1"/>` && |\n|.
        result = result && `<path d="M 156.93 138.73 A 4 4 0 0 1 164.93 138.73 A 4 4 0 0 1 156.93 138.73 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 166.76 218.27 A 4 4 0 0 1 174.76 218.27 A 4 4 0 0 1 166.76 218.27 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 176.6 203.71 A 4 4 0 0 1 184.6 203.71 A 4 4 0 0 1 176.6 203.71 Z" fill="#004488" stroke="#FFFFFF" stroke-widt`.
        result = result && `h="1"/>` && |\n|.
        result = result && `<path d="M 186.43 189.14 A 4 4 0 0 1 194.43 189.14 A 4 4 0 0 1 186.43 189.14 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 196.26 174.58 A 4 4 0 0 1 204.26 174.58 A 4 4 0 0 1 196.26 174.58 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 206.09 160.01 A 4 4 0 0 1 214.09 160.01 A 4 4 0 0 1 206.09 160.01 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 215.93 145.45 A 4 4 0 0 1 223.93 145.45 A 4 4 0 0 1 215.93 145.45 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 225.76 130.89 A 4 4 0 0 1 233.76 130.89 A 4 4 0 0 1 225.76 130.89 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 235.59 210.43 A 4 4 0 0 1 243.59 210.43 A 4 4 0 0 1 235.59 210.43 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 245.43 195.86 A 4 4 0 0 1 253.43 195.86 A 4 4 0 0 1 245.43 195.86 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 255.26 181.3 A 4 4 0 0 1 263.26 181.3 A 4 4 0 0 1 255.26 181.3 Z" fill="#004488" stroke="#FFFFFF" stroke-widt`.
        result = result && `h="1"/>` && |\n|.
        result = result && `<path d="M 265.09 166.74 A 4 4 0 0 1 273.09 166.74 A 4 4 0 0 1 265.09 166.74 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 274.93 152.17 A 4 4 0 0 1 282.93 152.17 A 4 4 0 0 1 274.93 152.17 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 284.76 137.61 A 4 4 0 0 1 292.76 137.61 A 4 4 0 0 1 284.76 137.61 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 294.59 123.04 A 4 4 0 0 1 302.59 123.04 A 4 4 0 0 1 294.59 123.04 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 304.43 202.59 A 4 4 0 0 1 312.43 202.59 A 4 4 0 0 1 304.43 202.59 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 314.26 188.02 A 4 4 0 0 1 322.26 188.02 A 4 4 0 0 1 314.26 188.02 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 324.09 173.46 A 4 4 0 0 1 332.09 173.46 A 4 4 0 0 1 324.09 173.46 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 333.92 158.89 A 4 4 0 0 1 341.92 158.89 A 4 4 0 0 1 333.92 158.89 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 343.76 144.33 A 4 4 0 0 1 351.76 144.33 A 4 4 0 0 1 343.76 144.33 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 353.59 129.77 A 4 4 0 0 1 361.59 129.77 A 4 4 0 0 1 353.59 129.77 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 363.42 115.2 A 4 4 0 0 1 371.42 115.2 A 4 4 0 0 1 363.42 115.2 Z" fill="#004488" stroke="#FFFFFF" stroke-widt`.
        result = result && `h="1"/>` && |\n|.
        result = result && `<path d="M 373.26 194.74 A 4 4 0 0 1 381.26 194.74 A 4 4 0 0 1 373.26 194.74 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 383.09 180.18 A 4 4 0 0 1 391.09 180.18 A 4 4 0 0 1 383.09 180.18 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 392.92 165.62 A 4 4 0 0 1 400.92 165.62 A 4 4 0 0 1 392.92 165.62 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 402.76 151.05 A 4 4 0 0 1 410.76 151.05 A 4 4 0 0 1 402.76 151.05 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 412.59 136.49 A 4 4 0 0 1 420.59 136.49 A 4 4 0 0 1 412.59 136.49 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 422.42 121.92 A 4 4 0 0 1 430.42 121.92 A 4 4 0 0 1 422.42 121.92 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 432.26 107.36 A 4 4 0 0 1 440.26 107.36 A 4 4 0 0 1 432.26 107.36 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 442.09 186.9 A 4 4 0 0 1 450.09 186.9 A 4 4 0 0 1 442.09 186.9 Z" fill="#004488" stroke="#FFFFFF" stroke-widt`.
        result = result && `h="1"/>` && |\n|.
        result = result && `<path d="M 451.92 172.34 A 4 4 0 0 1 459.92 172.34 A 4 4 0 0 1 451.92 172.34 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 461.75 157.77 A 4 4 0 0 1 469.75 157.77 A 4 4 0 0 1 461.75 157.77 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 471.59 143.21 A 4 4 0 0 1 479.59 143.21 A 4 4 0 0 1 471.59 143.21 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 481.42 128.65 A 4 4 0 0 1 489.42 128.65 A 4 4 0 0 1 481.42 128.65 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 491.25 114.08 A 4 4 0 0 1 499.25 114.08 A 4 4 0 0 1 491.25 114.08 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 501.09 99.52 A 4 4 0 0 1 509.09 99.52 A 4 4 0 0 1 501.09 99.52 Z" fill="#004488" stroke="#FFFFFF" stroke-widt`.
        result = result && `h="1"/>` && |\n|.
        result = result && `<path d="M 510.92 179.06 A 4 4 0 0 1 518.92 179.06 A 4 4 0 0 1 510.92 179.06 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 520.75 164.49 A 4 4 0 0 1 528.75 164.49 A 4 4 0 0 1 520.75 164.49 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 530.59 149.93 A 4 4 0 0 1 538.59 149.93 A 4 4 0 0 1 530.59 149.93 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 540.42 135.37 A 4 4 0 0 1 548.42 135.37 A 4 4 0 0 1 540.42 135.37 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 550.25 120.8 A 4 4 0 0 1 558.25 120.8 A 4 4 0 0 1 550.25 120.8 Z" fill="#004488" stroke="#FFFFFF" stroke-widt`.
        result = result && `h="1"/>` && |\n|.
        result = result && `<path d="M 560.09 106.24 A 4 4 0 0 1 568.09 106.24 A 4 4 0 0 1 560.09 106.24 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 569.92 91.67 A 4 4 0 0 1 577.92 91.67 A 4 4 0 0 1 569.92 91.67 Z" fill="#004488" stroke="#FFFFFF" stroke-widt`.
        result = result && `h="1"/>` && |\n|.
        result = result && `<path d="M 579.75 171.22 A 4 4 0 0 1 587.75 171.22 A 4 4 0 0 1 579.75 171.22 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 589.58 156.65 A 4 4 0 0 1 597.58 156.65 A 4 4 0 0 1 589.58 156.65 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 599.42 142.09 A 4 4 0 0 1 607.42 142.09 A 4 4 0 0 1 599.42 142.09 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 609.25 127.52 A 4 4 0 0 1 617.25 127.52 A 4 4 0 0 1 609.25 127.52 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 619.08 112.96 A 4 4 0 0 1 627.08 112.96 A 4 4 0 0 1 619.08 112.96 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 39.53 242.88 L 46.33 242.88 L 46.33 249.68 L 39.53 249.68 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width="1"`.
        result = result && `/>` && |\n|.
        result = result && `<path d="M 49.37 232.79 L 56.17 232.79 L 56.17 239.59 L 49.37 239.59 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width="1"`.
        result = result && `/>` && |\n|.
        result = result && `<path d="M 59.2 222.71 L 66 222.71 L 66 229.51 L 59.2 229.51 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 69.03 212.63 L 75.83 212.63 L 75.83 219.43 L 69.03 219.43 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width="1"`.
        result = result && `/>` && |\n|.
        result = result && `<path d="M 78.86 252.96 L 85.66 252.96 L 85.66 259.76 L 78.86 259.76 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width="1"`.
        result = result && `/>` && |\n|.
        result = result && `<path d="M 88.7 242.88 L 95.5 242.88 L 95.5 249.68 L 88.7 249.68 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 98.53 232.79 L 105.33 232.79 L 105.33 239.59 L 98.53 239.59 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width="`.
        result = result && `1"/>` && |\n|.
        result = result && `<path d="M 108.36 222.71 L 115.16 222.71 L 115.16 229.51 L 108.36 229.51 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 118.2 212.63 L 125 212.63 L 125 219.43 L 118.2 219.43 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 128.03 252.96 L 134.83 252.96 L 134.83 259.76 L 128.03 259.76 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 137.86 242.88 L 144.66 242.88 L 144.66 249.68 L 137.86 249.68 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 147.7 232.79 L 154.5 232.79 L 154.5 239.59 L 147.7 239.59 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width="1"`.
        result = result && `/>` && |\n|.
        result = result && `<path d="M 157.53 222.71 L 164.33 222.71 L 164.33 229.51 L 157.53 229.51 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 167.36 212.63 L 174.16 212.63 L 174.16 219.43 L 167.36 219.43 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 177.2 252.96 L 184 252.96 L 184 259.76 L 177.2 259.76 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 187.03 242.88 L 193.83 242.88 L 193.83 249.68 L 187.03 249.68 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 196.86 232.79 L 203.66 232.79 L 203.66 239.59 L 196.86 239.59 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 206.69 222.71 L 213.49 222.71 L 213.49 229.51 L 206.69 229.51 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 216.53 212.63 L 223.33 212.63 L 223.33 219.43 L 216.53 219.43 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 226.36 252.96 L 233.16 252.96 L 233.16 259.76 L 226.36 259.76 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 236.19 242.88 L 242.99 242.88 L 242.99 249.68 L 236.19 249.68 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 246.03 232.79 L 252.83 232.79 L 252.83 239.59 L 246.03 239.59 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 255.86 222.71 L 262.66 222.71 L 262.66 229.51 L 255.86 229.51 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 265.69 212.63 L 272.49 212.63 L 272.49 219.43 L 265.69 219.43 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 275.53 252.96 L 282.33 252.96 L 282.33 259.76 L 275.53 259.76 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 285.36 242.88 L 292.16 242.88 L 292.16 249.68 L 285.36 249.68 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 295.19 232.79 L 301.99 232.79 L 301.99 239.59 L 295.19 239.59 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 305.03 222.71 L 311.83 222.71 L 311.83 229.51 L 305.03 229.51 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 314.86 212.63 L 321.66 212.63 L 321.66 219.43 L 314.86 219.43 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 324.69 252.96 L 331.49 252.96 L 331.49 259.76 L 324.69 259.76 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 334.52 242.88 L 341.32 242.88 L 341.32 249.68 L 334.52 249.68 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 344.36 232.79 L 351.16 232.79 L 351.16 239.59 L 344.36 239.59 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 354.19 222.71 L 360.99 222.71 L 360.99 229.51 L 354.19 229.51 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 364.02 212.63 L 370.82 212.63 L 370.82 219.43 L 364.02 219.43 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 373.86 252.96 L 380.66 252.96 L 380.66 259.76 L 373.86 259.76 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 383.69 242.88 L 390.49 242.88 L 390.49 249.68 L 383.69 249.68 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 393.52 232.79 L 400.32 232.79 L 400.32 239.59 L 393.52 239.59 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 403.36 222.71 L 410.16 222.71 L 410.16 229.51 L 403.36 229.51 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 413.19 212.63 L 419.99 212.63 L 419.99 219.43 L 413.19 219.43 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 423.02 252.96 L 429.82 252.96 L 429.82 259.76 L 423.02 259.76 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 432.86 242.88 L 439.66 242.88 L 439.66 249.68 L 432.86 249.68 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 442.69 232.79 L 449.49 232.79 L 449.49 239.59 L 442.69 239.59 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 452.52 222.71 L 459.32 222.71 L 459.32 229.51 L 452.52 229.51 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 462.35 212.63 L 469.15 212.63 L 469.15 219.43 L 462.35 219.43 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 472.19 252.96 L 478.99 252.96 L 478.99 259.76 L 472.19 259.76 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 482.02 242.88 L 488.82 242.88 L 488.82 249.68 L 482.02 249.68 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 491.85 232.79 L 498.65 232.79 L 498.65 239.59 L 491.85 239.59 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 501.69 222.71 L 508.49 222.71 L 508.49 229.51 L 501.69 229.51 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 511.52 212.63 L 518.32 212.63 L 518.32 219.43 L 511.52 219.43 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 521.35 252.96 L 528.15 252.96 L 528.15 259.76 L 521.35 259.76 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 531.19 242.88 L 537.99 242.88 L 537.99 249.68 L 531.19 249.68 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 541.02 232.79 L 547.82 232.79 L 547.82 239.59 L 541.02 239.59 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 550.85 222.71 L 557.65 222.71 L 557.65 229.51 L 550.85 229.51 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 560.69 212.63 L 567.49 212.63 L 567.49 219.43 L 560.69 219.43 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 570.52 252.96 L 577.32 252.96 L 577.32 259.76 L 570.52 259.76 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 580.35 242.88 L 587.15 242.88 L 587.15 249.68 L 580.35 249.68 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 590.18 232.79 L 596.98 232.79 L 596.98 239.59 L 590.18 239.59 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 600.02 222.71 L 606.82 222.71 L 606.82 229.51 L 600.02 229.51 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 609.85 212.63 L 616.65 212.63 L 616.65 219.43 L 609.85 219.43 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 619.68 252.96 L 626.48 252.96 L 626.48 259.76 L 619.68 259.76 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `</svg>` && |\n|.
      WHEN `pie-eight`.
        result = `<svg xmlns="http://www.w3.org/2000/svg" width="640" height="400" viewBox="0 0 640 400" role="img" font-family="Helvetica`.
        result = result && `, Arial, sans-serif">` && |\n|.
        result = result && `<title>Costs by type</title>` && |\n|.
        result = result && `<desc>Pie chart: 8 categories from Personnel to Other, 1 series (Costs), values from 290 to 4.200.</desc>` && |\n|.
        result = result && `<rect x="0" y="0" width="640" height="400" fill="#FFFFFF"/>` && |\n|.
        result = result && `<text x="320" y="23.49" font-size="16" font-weight="bold" text-anchor="middle" fill="#222222">Costs by type</text>` && |\n|.
        result = result && `<rect x="68.62" y="361.4" width="10" height="10" fill="#004488"/>` && |\n|.
        result = result && `<text x="84.62" y="370.71" font-size="12" fill="#444444">Personnel (36 %)</text>` && |\n|.
        result = result && `<rect x="195.32" y="361.4" width="10" height="10" fill="#DDAA33"/>` && |\n|.
        result = result && `<text x="211.32" y="370.71" font-size="12" fill="#444444">Material (27 %)</text>` && |\n|.
        result = result && `<rect x="310.67" y="361.4" width="10" height="10" fill="#BB5566"/>` && |\n|.
        result = result && `<text x="326.67" y="370.71" font-size="12" fill="#444444">Energy (11 %)</text>` && |\n|.
        result = result && `<rect x="421.36" y="361.4" width="10" height="10" fill="#88CCEE"/>` && |\n|.
        result = result && `<text x="437.36" y="370.71" font-size="12" fill="#444444">Rent (8 %)</text>` && |\n|.
        result = result && `<rect x="512.71" y="361.4" width="10" height="10" fill="#117733"/>` && |\n|.
        result = result && `<text x="528.71" y="370.71" font-size="12" fill="#444444">IT (7 %)</text>` && |\n|.
        result = result && `<rect x="171.98" y="375.8" width="10" height="10" fill="#882255"/>` && |\n|.
        result = result && `<text x="187.98" y="385.11" font-size="12" fill="#444444">Marketing (5 %)</text>` && |\n|.
        result = result && `<rect x="290.66" y="375.8" width="10" height="10" fill="#999933"/>` && |\n|.
        result = result && `<text x="306.66" y="385.11" font-size="12" fill="#444444">Travel (4 %)</text>` && |\n|.
        result = result && `<rect x="390" y="375.8" width="10" height="10" fill="#AA4499"/>` && |\n|.
        result = result && `<text x="406" y="385.11" font-size="12" fill="#444444">Other (2 %)</text>` && |\n|.
        result = result && `<path d="M 320 195.2 L 320 45.2 A 150 150 0 0 1 434.51 292.08 Z" fill="#004488" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 320 195.2 L 434.51 292.08 A 150 150 0 0 1 211.45 298.73 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 320 195.2 L 211.45 298.73 A 150 150 0 0 1 170.54 207.97 Z" fill="#BB5566" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 320 195.2 L 170.54 207.97 A 150 150 0 0 1 184.62 130.61 Z" fill="#88CCEE" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 320 195.2 L 184.62 130.61 A 150 150 0 0 1 221.73 81.87 Z" fill="#117733" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 320 195.2 L 221.73 81.87 A 150 150 0 0 1 263.77 56.14 Z" fill="#882255" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 320 195.2 L 263.77 56.14 A 150 150 0 0 1 296.55 47.04 Z" fill="#999933" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 320 195.2 L 296.55 47.04 A 150 150 0 0 1 320 45.2 Z" fill="#AA4499" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<text x="408.45" y="158.48" font-size="12" text-anchor="middle" fill="#FFFFFF">36 %</text>` && |\n|.
        result = result && `<text x="322.9" y="296.96" font-size="12" text-anchor="middle" fill="#222222">27 %</text>` && |\n|.
        result = result && `<text x="231.11" y="239.57" font-size="12" text-anchor="middle" fill="#FFFFFF">11 %</text>` && |\n|.
        result = result && `<text x="224.07" y="182.06" font-size="12" text-anchor="middle" fill="#222222">8 %</text>` && |\n|.
        result = result && `<text x="242.43" y="140.44" font-size="12" text-anchor="middle" fill="#FFFFFF">7 %</text>` && |\n|.
        result = result && `<text x="269.1" y="116.35" font-size="12" text-anchor="middle" fill="#FFFFFF">5 %</text>` && |\n|.
        result = result && `</svg>` && |\n|.
      WHEN `pie-small`.
        result = `<svg xmlns="http://www.w3.org/2000/svg" width="640" height="400" viewBox="0 0 640 400" role="img" font-family="Helvetica`.
        result = result && `, Arial, sans-serif">` && |\n|.
        result = result && `<title>Customers by country</title>` && |\n|.
        result = result && `<desc>Pie chart: 6 categories from Germany to Belgium, 1 series (Customers), values from 1 to 960.</desc>` && |\n|.
        result = result && `<rect x="0" y="0" width="640" height="400" fill="#FFFFFF"/>` && |\n|.
        result = result && `<text x="320" y="23.49" font-size="16" font-weight="bold" text-anchor="middle" fill="#222222">Customers by country</text`.
        result = result && `>` && |\n|.
        result = result && `<rect x="80.45" y="361.4" width="10" height="10" fill="#004488"/>` && |\n|.
        result = result && `<text x="96.45" y="370.71" font-size="12" fill="#444444">Germany (96 %)</text>` && |\n|.
        result = result && `<rect x="202.47" y="361.4" width="10" height="10" fill="#DDAA33"/>` && |\n|.
        result = result && `<text x="218.47" y="370.71" font-size="12" fill="#444444">Austria (3 %)</text>` && |\n|.
        result = result && `<rect x="305.82" y="361.4" width="10" height="10" fill="#BB5566"/>` && |\n|.
        result = result && `<text x="321.82" y="370.71" font-size="12" fill="#444444">Switzerland (1 %)</text>` && |\n|.
        result = result && `<rect x="433.84" y="361.4" width="10" height="10" fill="#88CCEE"/>` && |\n|.
        result = result && `<text x="449.84" y="370.71" font-size="12" fill="#444444">Liechtenstein (&lt;1 %)</text>` && |\n|.
        result = result && `<rect x="200.97" y="375.8" width="10" height="10" fill="#117733"/>` && |\n|.
        result = result && `<text x="216.97" y="385.11" font-size="12" fill="#444444">Luxembourg (&lt;1 %)</text>` && |\n|.
        result = result && `<rect x="340.68" y="375.8" width="10" height="10" fill="#882255"/>` && |\n|.
        result = result && `<text x="356.68" y="385.11" font-size="12" fill="#444444">Belgium (&lt;1 %)</text>` && |\n|.
        result = result && `<path d="M 320 195.2 L 320 45.2 A 150 150 0 1 1 282.7 49.91 Z" fill="#004488" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 320 195.2 L 282.7 49.91 A 150 150 0 0 1 305.88 45.87 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 320 195.2 L 305.88 45.87 A 150 150 0 0 1 313.4 45.35 Z" fill="#BB5566" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 320 195.2 L 313.4 45.35 A 150 150 0 0 1 317.17 45.23 Z" fill="#88CCEE" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 320 195.2 L 317.17 45.23 A 150 150 0 0 1 319.06 45.2 Z" fill="#117733" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 320 195.2 L 319.06 45.2 A 150 150 0 0 1 320 45.2 Z" fill="#882255" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<text x="332.22" y="296.24" font-size="12" text-anchor="middle" fill="#FFFFFF">96 %</text>` && |\n|.
        result = result && `</svg>` && |\n|.
      WHEN `pie-three`.
        result = `<svg xmlns="http://www.w3.org/2000/svg" width="640" height="400" viewBox="0 0 640 400" role="img" font-family="Helvetica`.
        result = result && `, Arial, sans-serif">` && |\n|.
        result = result && `<title>Market share</title>` && |\n|.
        result = result && `<desc>Pie chart: 3 categories from ACME GmbH to Sample Corp., 1 series (Market share), values from 20 to 45.</desc>` && |\n|.
        result = result && `<rect x="0" y="0" width="640" height="400" fill="#FFFFFF"/>` && |\n|.
        result = result && `<text x="320" y="23.49" font-size="16" font-weight="bold" text-anchor="middle" fill="#222222">Market share</text>` && |\n|.
        result = result && `<rect x="113.29" y="375.8" width="10" height="10" fill="#004488"/>` && |\n|.
        result = result && `<text x="129.29" y="385.11" font-size="12" fill="#444444">ACME GmbH (45 %)</text>` && |\n|.
        result = result && `<rect x="258.64" y="375.8" width="10" height="10" fill="#DDAA33"/>` && |\n|.
        result = result && `<text x="274.64" y="385.11" font-size="12" fill="#444444">Example AG (35 %)</text>` && |\n|.
        result = result && `<rect x="398.67" y="375.8" width="10" height="10" fill="#BB5566"/>` && |\n|.
        result = result && `<text x="414.67" y="385.11" font-size="12" fill="#444444">Sample Corp. (20 %)</text>` && |\n|.
        result = result && `<path d="M 320 202.4 L 320 45.2 A 157.2 157.2 0 0 1 368.58 351.91 Z" fill="#004488" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 320 202.4 L 368.58 351.91 A 157.2 157.2 0 0 1 170.49 153.82 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width="`.
        result = result && `1"/>` && |\n|.
        result = result && `<path d="M 320 202.4 L 170.49 153.82 A 157.2 157.2 0 0 1 320 45.2 Z" fill="#BB5566" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<text x="420.92" y="190.72" font-size="12" text-anchor="middle" fill="#FFFFFF">45 %</text>` && |\n|.
        result = result && `<text x="247.75" y="278.96" font-size="12" text-anchor="middle" fill="#222222">35 %</text>` && |\n|.
        result = result && `<text x="259.94" y="124.04" font-size="12" text-anchor="middle" fill="#FFFFFF">20 %</text>` && |\n|.
        result = result && `</svg>` && |\n|.
      WHEN `pie-whole`.
        result = `<svg xmlns="http://www.w3.org/2000/svg" width="640" height="400" viewBox="0 0 640 400" role="img" font-family="Helvetica`.
        result = result && `, Arial, sans-serif">` && |\n|.
        result = result && `<title>Revenue by product group</title>` && |\n|.
        result = result && `<desc>Pie chart: 2 categories from Pumps to Valves, 1 series (Revenue), values from 0 to 1200.</desc>` && |\n|.
        result = result && `<rect x="0" y="0" width="640" height="400" fill="#FFFFFF"/>` && |\n|.
        result = result && `<text x="320" y="23.49" font-size="16" font-weight="bold" text-anchor="middle" fill="#222222">Revenue by product group</`.
        result = result && `text>` && |\n|.
        result = result && `<rect x="270.65" y="375.8" width="10" height="10" fill="#004488"/>` && |\n|.
        result = result && `<text x="286.65" y="385.11" font-size="12" fill="#444444">Pumps (100 %)</text>` && |\n|.
        result = result && `<path d="M 320 45.2 A 157.2 157.2 0 0 1 320 359.6 A 157.2 157.2 0 0 1 320 45.2 Z" fill="#004488" stroke="#FFFFFF" stroke`.
        result = result && `-width="1"/>` && |\n|.
        result = result && `<text x="320" y="206.71" font-size="12" text-anchor="middle" fill="#FFFFFF">100 %</text>` && |\n|.
        result = result && `</svg>` && |\n|.
      WHEN `readme`.
        result = `<svg xmlns="http://www.w3.org/2000/svg" width="640" height="400" viewBox="0 0 640 400" role="img" font-family="Helvetica`.
        result = result && `, Arial, sans-serif">` && |\n|.
        result = result && `<title>Revenue per quarter</title>` && |\n|.
        result = result && `<desc>Bar chart: 4 categories from Q1 to Q4, 2 series (ACME GmbH, Example AG), values from 980 to 1.625.</desc>` && |\n|.
        result = result && `<rect x="0" y="0" width="640" height="400" fill="#FFFFFF"/>` && |\n|.
        result = result && `<text x="320" y="23.49" font-size="16" font-weight="bold" text-anchor="middle" fill="#222222">Revenue per quarter</text>` && |\n|.
        result = result && `<rect x="224.99" y="375.8" width="10" height="10" fill="#004488"/>` && |\n|.
        result = result && `<text x="240.99" y="385.11" font-size="12" fill="#444444">ACME GmbH</text>` && |\n|.
        result = result && `<rect x="331.66" y="375.8" width="10" height="10" fill="#DDAA33"/>` && |\n|.
        result = result && `<text x="347.66" y="385.11" font-size="12" fill="#444444">Example AG</text>` && |\n|.
        result = result && `<text x="12" y="49.82" font-size="12" font-weight="bold" fill="#444444">EUR</text>` && |\n|.
        result = result && `<line x1="48.02" y1="275.97" x2="628" y2="275.97" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="48.02" y1="205.95" x2="628" y2="205.95" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="48.02" y1="135.93" x2="628" y2="135.93" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="48.02" y1="65.91" x2="628" y2="65.91" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<text x="42.02" y="350.29" font-size="12" text-anchor="end" fill="#444444">0</text>` && |\n|.
        result = result && `<text x="42.02" y="280.27" font-size="12" text-anchor="end" fill="#444444">500</text>` && |\n|.
        result = result && `<text x="42.02" y="210.25" font-size="12" text-anchor="end" fill="#444444">1.000</text>` && |\n|.
        result = result && `<text x="42.02" y="140.24" font-size="12" text-anchor="end" fill="#444444">1.500</text>` && |\n|.
        result = result && `<text x="42.02" y="70.22" font-size="12" text-anchor="end" fill="#444444">2.000</text>` && |\n|.
        result = result && `<text x="120.52" y="360.6" font-size="12" text-anchor="middle" fill="#444444">Q1</text>` && |\n|.
        result = result && `<text x="265.52" y="360.6" font-size="12" text-anchor="middle" fill="#444444">Q2</text>` && |\n|.
        result = result && `<text x="410.51" y="360.6" font-size="12" text-anchor="middle" fill="#444444">Q3</text>` && |\n|.
        result = result && `<text x="555.5" y="360.6" font-size="12" text-anchor="middle" fill="#444444">Q4</text>` && |\n|.
        result = result && `<rect x="63.02" y="177.87" width="57" height="168.12" fill="#004488"/>` && |\n|.
        result = result && `<rect x="121.02" y="208.75" width="57" height="137.24" fill="#DDAA33"/>` && |\n|.
        result = result && `<rect x="208.02" y="145.73" width="57" height="200.25" fill="#004488"/>` && |\n|.
        result = result && `<rect x="266.02" y="191.21" width="57" height="154.78" fill="#DDAA33"/>` && |\n|.
        result = result && `<rect x="353.01" y="162.43" width="57" height="183.55" fill="#004488"/>` && |\n|.
        result = result && `<rect x="411.01" y="172.34" width="57" height="173.65" fill="#DDAA33"/>` && |\n|.
        result = result && `<rect x="498.01" y="118.42" width="57" height="227.56" fill="#004488"/>` && |\n|.
        result = result && `<rect x="556" y="151.26" width="57" height="194.72" fill="#DDAA33"/>` && |\n|.
        result = result && `<line x1="48.02" y1="345.98" x2="628" y2="345.98" stroke="#666666" stroke-width="1"/>` && |\n|.
        result = result && `</svg>` && |\n|.
      WHEN `scatter-negative`.
        result = `<svg xmlns="http://www.w3.org/2000/svg" width="640" height="400" viewBox="0 0 640 400" role="img" font-family="Helvetica`.
        result = result && `, Arial, sans-serif">` && |\n|.
        result = result && `<title>Change of demand by temperature</title>` && |\n|.
        result = result && `<desc>Scatter chart: 10 points per series, 2 series (Energy, Water), values from -15 to 14.</desc>` && |\n|.
        result = result && `<rect x="0" y="0" width="640" height="400" fill="#FFFFFF"/>` && |\n|.
        result = result && `<text x="320" y="23.49" font-size="16" font-weight="bold" text-anchor="middle" fill="#222222">Change of demand by temper`.
        result = result && `ature</text>` && |\n|.
        result = result && `<path d="M 260.99 380.8 A 4 4 0 0 1 268.99 380.8 A 4 4 0 0 1 260.99 380.8 Z" fill="#004488" stroke="#FFFFFF" stroke-widt`.
        result = result && `h="1"/>` && |\n|.
        result = result && `<text x="275.99" y="385.11" font-size="12" fill="#444444">Energy</text>` && |\n|.
        result = result && `<path d="M 333.61 377.4 L 340.41 377.4 L 340.41 384.2 L 333.61 384.2 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width="1"`.
        result = result && `/>` && |\n|.
        result = result && `<text x="348.01" y="385.11" font-size="12" fill="#444444">Water</text>` && |\n|.
        result = result && `<text x="12" y="49.82" font-size="12" font-weight="bold" fill="#444444">Change of demand in %</text>` && |\n|.
        result = result && `<text x="328.33" y="357.82" font-size="12" font-weight="bold" text-anchor="middle" fill="#444444">Difference to the mean`.
        result = result && ` in degrees</text>` && |\n|.
        result = result && `<line x1="35.34" y1="325.58" x2="621.33" y2="325.58" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="35.34" y1="288.49" x2="621.33" y2="288.49" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="35.34" y1="251.39" x2="621.33" y2="251.39" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="35.34" y1="214.29" x2="621.33" y2="214.29" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="35.34" y1="140.1" x2="621.33" y2="140.1" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="35.34" y1="103" x2="621.33" y2="103" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="35.34" y1="65.91" x2="621.33" y2="65.91" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<text x="29.34" y="329.89" font-size="12" text-anchor="end" fill="#444444">-20</text>` && |\n|.
        result = result && `<text x="29.34" y="292.8" font-size="12" text-anchor="end" fill="#444444">-15</text>` && |\n|.
        result = result && `<text x="29.34" y="255.7" font-size="12" text-anchor="end" fill="#444444">-10</text>` && |\n|.
        result = result && `<text x="29.34" y="218.6" font-size="12" text-anchor="end" fill="#444444">-5</text>` && |\n|.
        result = result && `<text x="29.34" y="181.51" font-size="12" text-anchor="end" fill="#444444">0</text>` && |\n|.
        result = result && `<text x="29.34" y="144.41" font-size="12" text-anchor="end" fill="#444444">5</text>` && |\n|.
        result = result && `<text x="29.34" y="107.31" font-size="12" text-anchor="end" fill="#444444">10</text>` && |\n|.
        result = result && `<text x="29.34" y="70.22" font-size="12" text-anchor="end" fill="#444444">15</text>` && |\n|.
        result = result && `<line x1="35.34" y1="65.91" x2="35.34" y2="325.58" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="84.17" y1="65.91" x2="84.17" y2="325.58" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="133" y1="65.91" x2="133" y2="325.58" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="181.84" y1="65.91" x2="181.84" y2="325.58" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="230.67" y1="65.91" x2="230.67" y2="325.58" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="328.33" y1="65.91" x2="328.33" y2="325.58" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="377.17" y1="65.91" x2="377.17" y2="325.58" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="426" y1="65.91" x2="426" y2="325.58" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="474.83" y1="65.91" x2="474.83" y2="325.58" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="523.66" y1="65.91" x2="523.66" y2="325.58" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="572.5" y1="65.91" x2="572.5" y2="325.58" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="621.33" y1="65.91" x2="621.33" y2="325.58" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<text x="35.34" y="340.2" font-size="12" text-anchor="middle" fill="#444444">-10</text>` && |\n|.
        result = result && `<text x="84.17" y="340.2" font-size="12" text-anchor="middle" fill="#444444">-8</text>` && |\n|.
        result = result && `<text x="133" y="340.2" font-size="12" text-anchor="middle" fill="#444444">-6</text>` && |\n|.
        result = result && `<text x="181.84" y="340.2" font-size="12" text-anchor="middle" fill="#444444">-4</text>` && |\n|.
        result = result && `<text x="230.67" y="340.2" font-size="12" text-anchor="middle" fill="#444444">-2</text>` && |\n|.
        result = result && `<text x="279.5" y="340.2" font-size="12" text-anchor="middle" fill="#444444">0</text>` && |\n|.
        result = result && `<text x="328.33" y="340.2" font-size="12" text-anchor="middle" fill="#444444">2</text>` && |\n|.
        result = result && `<text x="377.17" y="340.2" font-size="12" text-anchor="middle" fill="#444444">4</text>` && |\n|.
        result = result && `<text x="426" y="340.2" font-size="12" text-anchor="middle" fill="#444444">6</text>` && |\n|.
        result = result && `<text x="474.83" y="340.2" font-size="12" text-anchor="middle" fill="#444444">8</text>` && |\n|.
        result = result && `<text x="523.66" y="340.2" font-size="12" text-anchor="middle" fill="#444444">10</text>` && |\n|.
        result = result && `<text x="572.5" y="340.2" font-size="12" text-anchor="middle" fill="#444444">12</text>` && |\n|.
        result = result && `<text x="621.33" y="340.2" font-size="12" text-anchor="middle" fill="#444444">14</text>` && |\n|.
        result = result && `<line x1="35.34" y1="177.2" x2="621.33" y2="177.2" stroke="#666666" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="279.5" y1="65.91" x2="279.5" y2="325.58" stroke="#666666" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 80.17 73.33 A 4 4 0 0 1 88.17 73.33 A 4 4 0 0 1 80.17 73.33 Z" fill="#004488" stroke="#FFFFFF" stroke-width="`.
        result = result && `1"/>` && |\n|.
        result = result && `<path d="M 153.42 110.42 A 4 4 0 0 1 161.42 110.42 A 4 4 0 0 1 153.42 110.42 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 226.67 147.52 A 4 4 0 0 1 234.67 147.52 A 4 4 0 0 1 226.67 147.52 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 275.5 169.78 A 4 4 0 0 1 283.5 169.78 A 4 4 0 0 1 275.5 169.78 Z" fill="#004488" stroke="#FFFFFF" stroke-widt`.
        result = result && `h="1"/>` && |\n|.
        result = result && `<path d="M 348.75 199.46 A 4 4 0 0 1 356.75 199.46 A 4 4 0 0 1 348.75 199.46 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 422 229.13 A 4 4 0 0 1 430 229.13 A 4 4 0 0 1 422 229.13 Z" fill="#004488" stroke="#FFFFFF" stroke-width="1"/`.
        result = result && `>` && |\n|.
        result = result && `<path d="M 495.25 258.81 A 4 4 0 0 1 503.25 258.81 A 4 4 0 0 1 495.25 258.81 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 568.5 288.49 A 4 4 0 0 1 576.5 288.49 A 4 4 0 0 1 568.5 288.49 Z" fill="#004488" stroke="#FFFFFF" stroke-widt`.
        result = result && `h="1"/>` && |\n|.
        result = result && `<path d="M 116.8 95.59 A 4 4 0 0 1 124.8 95.59 A 4 4 0 0 1 116.8 95.59 Z" fill="#004488" stroke="#FFFFFF" stroke-width="`.
        result = result && `1"/>` && |\n|.
        result = result && `<path d="M 385.37 221.71 A 4 4 0 0 1 393.37 221.71 A 4 4 0 0 1 385.37 221.71 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 80.77 107.02 L 87.57 107.02 L 87.57 113.82 L 80.77 113.82 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width="1"`.
        result = result && `/>` && |\n|.
        result = result && `<path d="M 154.02 121.86 L 160.82 121.86 L 160.82 128.66 L 154.02 128.66 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 227.27 158.96 L 234.07 158.96 L 234.07 165.76 L 227.27 165.76 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 276.1 166.38 L 282.9 166.38 L 282.9 173.18 L 276.1 173.18 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width="1"`.
        result = result && `/>` && |\n|.
        result = result && `<path d="M 349.35 181.22 L 356.15 181.22 L 356.15 188.02 L 349.35 188.02 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 422.6 203.47 L 429.4 203.47 L 429.4 210.27 L 422.6 210.27 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width="1"`.
        result = result && `/>` && |\n|.
        result = result && `<path d="M 495.85 218.31 L 502.65 218.31 L 502.65 225.11 L 495.85 225.11 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 569.1 240.57 L 575.9 240.57 L 575.9 247.37 L 569.1 247.37 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width="1"`.
        result = result && `/>` && |\n|.
        result = result && `<path d="M 117.4 114.44 L 124.2 114.44 L 124.2 121.24 L 117.4 121.24 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width="1"`.
        result = result && `/>` && |\n|.
        result = result && `<path d="M 385.97 188.64 L 392.77 188.64 L 392.77 195.44 L 385.97 195.44 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `</svg>` && |\n|.
      WHEN `scatter-one-series`.
        result = `<svg xmlns="http://www.w3.org/2000/svg" width="640" height="400" viewBox="0 0 640 400" role="img" font-family="Helvetica`.
        result = result && `, Arial, sans-serif">` && |\n|.
        result = result && `<title>Units sold by price</title>` && |\n|.
        result = result && `<desc>Scatter chart: 10 points per series, 1 series (Units sold), values from 95 to 520.</desc>` && |\n|.
        result = result && `<rect x="0" y="0" width="640" height="400" fill="#FFFFFF"/>` && |\n|.
        result = result && `<text x="320" y="23.49" font-size="16" font-weight="bold" text-anchor="middle" fill="#222222">Units sold by price</text>` && |\n|.
        result = result && `<text x="12" y="49.82" font-size="12" font-weight="bold" fill="#444444">Units</text>` && |\n|.
        result = result && `<text x="329.67" y="382.22" font-size="12" font-weight="bold" text-anchor="middle" fill="#444444">Price in EUR</text>` && |\n|.
        result = result && `<line x1="38.02" y1="302.64" x2="621.33" y2="302.64" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="38.02" y1="255.29" x2="621.33" y2="255.29" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="38.02" y1="207.95" x2="621.33" y2="207.95" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="38.02" y1="160.6" x2="621.33" y2="160.6" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="38.02" y1="113.25" x2="621.33" y2="113.25" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="38.02" y1="65.91" x2="621.33" y2="65.91" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<text x="32.02" y="354.29" font-size="12" text-anchor="end" fill="#444444">0</text>` && |\n|.
        result = result && `<text x="32.02" y="306.95" font-size="12" text-anchor="end" fill="#444444">100</text>` && |\n|.
        result = result && `<text x="32.02" y="259.6" font-size="12" text-anchor="end" fill="#444444">200</text>` && |\n|.
        result = result && `<text x="32.02" y="212.25" font-size="12" text-anchor="end" fill="#444444">300</text>` && |\n|.
        result = result && `<text x="32.02" y="164.91" font-size="12" text-anchor="end" fill="#444444">400</text>` && |\n|.
        result = result && `<text x="32.02" y="117.56" font-size="12" text-anchor="end" fill="#444444">500</text>` && |\n|.
        result = result && `<text x="32.02" y="70.22" font-size="12" text-anchor="end" fill="#444444">600</text>` && |\n|.
        result = result && `<line x1="110.93" y1="65.91" x2="110.93" y2="349.98" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="183.84" y1="65.91" x2="183.84" y2="349.98" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="256.76" y1="65.91" x2="256.76" y2="349.98" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="329.67" y1="65.91" x2="329.67" y2="349.98" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="402.59" y1="65.91" x2="402.59" y2="349.98" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="475.5" y1="65.91" x2="475.5" y2="349.98" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="548.41" y1="65.91" x2="548.41" y2="349.98" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="621.33" y1="65.91" x2="621.33" y2="349.98" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<text x="38.02" y="364.6" font-size="12" text-anchor="middle" fill="#444444">5</text>` && |\n|.
        result = result && `<text x="110.93" y="364.6" font-size="12" text-anchor="middle" fill="#444444">10</text>` && |\n|.
        result = result && `<text x="183.84" y="364.6" font-size="12" text-anchor="middle" fill="#444444">15</text>` && |\n|.
        result = result && `<text x="256.76" y="364.6" font-size="12" text-anchor="middle" fill="#444444">20</text>` && |\n|.
        result = result && `<text x="329.67" y="364.6" font-size="12" text-anchor="middle" fill="#444444">25</text>` && |\n|.
        result = result && `<text x="402.59" y="364.6" font-size="12" text-anchor="middle" fill="#444444">30</text>` && |\n|.
        result = result && `<text x="475.5" y="364.6" font-size="12" text-anchor="middle" fill="#444444">35</text>` && |\n|.
        result = result && `<text x="548.41" y="364.6" font-size="12" text-anchor="middle" fill="#444444">40</text>` && |\n|.
        result = result && `<text x="621.33" y="364.6" font-size="12" text-anchor="middle" fill="#444444">45</text>` && |\n|.
        result = result && `<line x1="38.02" y1="349.98" x2="621.33" y2="349.98" stroke="#666666" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="38.02" y1="65.91" x2="38.02" y2="349.98" stroke="#666666" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 143.39 189.01 A 4 4 0 0 1 151.39 189.01 A 4 4 0 0 1 143.39 189.01 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 223.59 217.42 A 4 4 0 0 1 231.59 217.42 A 4 4 0 0 1 223.59 217.42 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 281.92 250.56 A 4 4 0 0 1 289.92 250.56 A 4 4 0 0 1 281.92 250.56 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 105.47 136.93 A 4 4 0 0 1 113.47 136.93 A 4 4 0 0 1 105.47 136.93 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 471.5 293.17 A 4 4 0 0 1 479.5 293.17 A 4 4 0 0 1 471.5 293.17 Z" fill="#004488" stroke="#FFFFFF" stroke-widt`.
        result = result && `h="1"/>` && |\n|.
        result = result && `<path d="M 362.13 274.23 A 4 4 0 0 1 370.13 274.23 A 4 4 0 0 1 362.13 274.23 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 179.84 207.95 A 4 4 0 0 1 187.84 207.95 A 4 4 0 0 1 179.84 207.95 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 544.41 305.01 A 4 4 0 0 1 552.41 305.01 A 4 4 0 0 1 544.41 305.01 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 55.89 103.78 A 4 4 0 0 1 63.89 103.78 A 4 4 0 0 1 55.89 103.78 Z" fill="#004488" stroke="#FFFFFF" stroke-widt`.
        result = result && `h="1"/>` && |\n|.
        result = result && `<path d="M 398.59 278.97 A 4 4 0 0 1 406.59 278.97 A 4 4 0 0 1 398.59 278.97 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `</svg>` && |\n|.
      WHEN `scatter-three-series`.
        result = `<svg xmlns="http://www.w3.org/2000/svg" width="640" height="400" viewBox="0 0 640 400" role="img" font-family="Helvetica`.
        result = result && `, Arial, sans-serif">` && |\n|.
        result = result && `<title>Flow by power</title>` && |\n|.
        result = result && `<desc>Scatter chart: 6 points per series, 3 series (Pump CP-100, Pump SP-20, Pump MP-5), values from 20 to 88.</desc>` && |\n|.
        result = result && `<rect x="0" y="0" width="640" height="400" fill="#FFFFFF"/>` && |\n|.
        result = result && `<text x="320" y="23.49" font-size="16" font-weight="bold" text-anchor="middle" fill="#222222">Flow by power</text>` && |\n|.
        result = result && `<path d="M 175.63 380.8 A 4 4 0 0 1 183.63 380.8 A 4 4 0 0 1 175.63 380.8 Z" fill="#004488" stroke="#FFFFFF" stroke-widt`.
        result = result && `h="1"/>` && |\n|.
        result = result && `<text x="190.63" y="385.11" font-size="12" fill="#444444">Pump CP-100</text>` && |\n|.
        result = result && `<path d="M 285.59 377.4 L 292.39 377.4 L 292.39 384.2 L 285.59 384.2 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width="1"`.
        result = result && `/>` && |\n|.
        result = result && `<text x="299.99" y="385.11" font-size="12" fill="#444444">Pump SP-20</text>` && |\n|.
        result = result && `<path d="M 391.02 376.2 L 395.02 384.2 L 387.02 384.2 Z" fill="#BB5566" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<text x="402.02" y="385.11" font-size="12" fill="#444444">Pump MP-5</text>` && |\n|.
        result = result && `<text x="12" y="49.82" font-size="12" font-weight="bold" fill="#444444">Flow in m3/h</text>` && |\n|.
        result = result && `<text x="329.67" y="357.82" font-size="12" font-weight="bold" text-anchor="middle" fill="#444444">Power in kW</text>` && |\n|.
        result = result && `<line x1="38.02" y1="273.65" x2="621.33" y2="273.65" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="38.02" y1="221.71" x2="621.33" y2="221.71" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="38.02" y1="169.78" x2="621.33" y2="169.78" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="38.02" y1="117.84" x2="621.33" y2="117.84" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="38.02" y1="65.91" x2="621.33" y2="65.91" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<text x="32.02" y="329.89" font-size="12" text-anchor="end" fill="#444444">0</text>` && |\n|.
        result = result && `<text x="32.02" y="277.96" font-size="12" text-anchor="end" fill="#444444">20</text>` && |\n|.
        result = result && `<text x="32.02" y="226.02" font-size="12" text-anchor="end" fill="#444444">40</text>` && |\n|.
        result = result && `<text x="32.02" y="174.09" font-size="12" text-anchor="end" fill="#444444">60</text>` && |\n|.
        result = result && `<text x="32.02" y="122.15" font-size="12" text-anchor="end" fill="#444444">80</text>` && |\n|.
        result = result && `<text x="32.02" y="70.22" font-size="12" text-anchor="end" fill="#444444">100</text>` && |\n|.
        result = result && `<line x1="86.63" y1="65.91" x2="86.63" y2="325.58" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="135.23" y1="65.91" x2="135.23" y2="325.58" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="183.84" y1="65.91" x2="183.84" y2="325.58" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="232.45" y1="65.91" x2="232.45" y2="325.58" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="281.06" y1="65.91" x2="281.06" y2="325.58" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="329.67" y1="65.91" x2="329.67" y2="325.58" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="378.28" y1="65.91" x2="378.28" y2="325.58" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="426.89" y1="65.91" x2="426.89" y2="325.58" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="475.5" y1="65.91" x2="475.5" y2="325.58" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="524.11" y1="65.91" x2="524.11" y2="325.58" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="572.72" y1="65.91" x2="572.72" y2="325.58" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="621.33" y1="65.91" x2="621.33" y2="325.58" stroke="#DDDDDD" stroke-width="1"/>` && |\n|.
        result = result && `<text x="38.02" y="340.2" font-size="12" text-anchor="middle" fill="#444444">5</text>` && |\n|.
        result = result && `<text x="86.63" y="340.2" font-size="12" text-anchor="middle" fill="#444444">10</text>` && |\n|.
        result = result && `<text x="135.23" y="340.2" font-size="12" text-anchor="middle" fill="#444444">15</text>` && |\n|.
        result = result && `<text x="183.84" y="340.2" font-size="12" text-anchor="middle" fill="#444444">20</text>` && |\n|.
        result = result && `<text x="232.45" y="340.2" font-size="12" text-anchor="middle" fill="#444444">25</text>` && |\n|.
        result = result && `<text x="281.06" y="340.2" font-size="12" text-anchor="middle" fill="#444444">30</text>` && |\n|.
        result = result && `<text x="329.67" y="340.2" font-size="12" text-anchor="middle" fill="#444444">35</text>` && |\n|.
        result = result && `<text x="378.28" y="340.2" font-size="12" text-anchor="middle" fill="#444444">40</text>` && |\n|.
        result = result && `<text x="426.89" y="340.2" font-size="12" text-anchor="middle" fill="#444444">45</text>` && |\n|.
        result = result && `<text x="475.5" y="340.2" font-size="12" text-anchor="middle" fill="#444444">50</text>` && |\n|.
        result = result && `<text x="524.11" y="340.2" font-size="12" text-anchor="middle" fill="#444444">55</text>` && |\n|.
        result = result && `<text x="572.72" y="340.2" font-size="12" text-anchor="middle" fill="#444444">60</text>` && |\n|.
        result = result && `<text x="621.33" y="340.2" font-size="12" text-anchor="middle" fill="#444444">65</text>` && |\n|.
        result = result && `<line x1="38.02" y1="325.58" x2="621.33" y2="325.58" stroke="#666666" stroke-width="1"/>` && |\n|.
        result = result && `<line x1="38.02" y1="65.91" x2="38.02" y2="325.58" stroke="#666666" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 82.63 190.55 A 4 4 0 0 1 90.63 190.55 A 4 4 0 0 1 82.63 190.55 Z" fill="#004488" stroke="#FFFFFF" stroke-widt`.
        result = result && `h="1"/>` && |\n|.
        result = result && `<path d="M 179.84 167.18 A 4 4 0 0 1 187.84 167.18 A 4 4 0 0 1 179.84 167.18 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 277.06 143.81 A 4 4 0 0 1 285.06 143.81 A 4 4 0 0 1 277.06 143.81 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 374.28 133.42 A 4 4 0 0 1 382.28 133.42 A 4 4 0 0 1 374.28 133.42 Z" fill="#004488" stroke="#FFFFFF" stroke-w`.
        result = result && `idth="1"/>` && |\n|.
        result = result && `<path d="M 471.5 110.05 A 4 4 0 0 1 479.5 110.05 A 4 4 0 0 1 471.5 110.05 Z" fill="#004488" stroke="#FFFFFF" stroke-widt`.
        result = result && `h="1"/>` && |\n|.
        result = result && `<path d="M 568.72 97.07 A 4 4 0 0 1 576.72 97.07 A 4 4 0 0 1 568.72 97.07 Z" fill="#004488" stroke="#FFFFFF" stroke-widt`.
        result = result && `h="1"/>` && |\n|.
        result = result && `<path d="M 83.23 223.51 L 90.03 223.51 L 90.03 230.31 L 83.23 230.31 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width="1"`.
        result = result && `/>` && |\n|.
        result = result && `<path d="M 180.44 205.33 L 187.24 205.33 L 187.24 212.13 L 180.44 212.13 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 277.66 194.94 L 284.46 194.94 L 284.46 201.74 L 277.66 201.74 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 374.88 171.57 L 381.68 171.57 L 381.68 178.37 L 374.88 178.37 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 472.1 163.78 L 478.9 163.78 L 478.9 170.58 L 472.1 170.58 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width="1"`.
        result = result && `/>` && |\n|.
        result = result && `<path d="M 569.32 140.41 L 576.12 140.41 L 576.12 147.21 L 569.32 147.21 Z" fill="#DDAA33" stroke="#FFFFFF" stroke-width`.
        result = result && `="1"/>` && |\n|.
        result = result && `<path d="M 86.63 269.05 L 90.63 277.05 L 82.63 277.05 Z" fill="#BB5566" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 183.84 240.48 L 187.84 248.48 L 179.84 248.48 Z" fill="#BB5566" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 281.06 224.9 L 285.06 232.9 L 277.06 232.9 Z" fill="#BB5566" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 378.28 201.53 L 382.28 209.53 L 374.28 209.53 Z" fill="#BB5566" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 475.5 185.95 L 479.5 193.95 L 471.5 193.95 Z" fill="#BB5566" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `<path d="M 572.72 157.39 L 576.72 165.39 L 568.72 165.39 Z" fill="#BB5566" stroke="#FFFFFF" stroke-width="1"/>` && |\n|.
        result = result && `</svg>` && |\n|.
      WHEN OTHERS.
        CLEAR result.
    ENDCASE.
    " END GENERATED

  ENDMETHOD.

  METHOD all.

    DATA temp59 TYPE string_table.
    DATA lv_name LIKE LINE OF temp59.
    temp59 = names( ).
    LOOP AT temp59 INTO lv_name.
      cl_abap_unit_assert=>assert_equals( exp = expected( lv_name )
                                          act = svg( lv_name )
                                          msg = |sample { lv_name }: the SVG differs from test/svg/{ lv_name }.svg| ).
    ENDLOOP.

  ENDMETHOD.

ENDCLASS.


"! A canvas that writes down what is drawn on it, one line per call;
"! coordinates rounded to whole pixels
CLASS ltd_canvas DEFINITION FINAL
  FOR TESTING.

  PUBLIC SECTION.
    INTERFACES zabapdoc_if_adoc_chart_draw.

    DATA mt_call TYPE string_table READ-ONLY.

  PRIVATE SECTION.
    METHODS style
      IMPORTING
        val           TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style
      RETURNING
        VALUE(result) TYPE string.

ENDCLASS.


CLASS ltd_canvas IMPLEMENTATION.

  METHOD zabapdoc_if_adoc_chart_draw~begin.

    DATA temp60 TYPE i.
    DATA temp77 TYPE i.
    DATA temp93 LIKE LINE OF mt_call.
    temp60 = width.
    temp77 = height.
    temp93 = |begin { temp60 } { temp77 } { title } / { description }|.
    INSERT temp93 INTO TABLE mt_call.

  ENDMETHOD.

  METHOD zabapdoc_if_adoc_chart_draw~line.

    DATA temp61 TYPE i.
    DATA temp78 TYPE i.
    DATA temp94 TYPE i.
    DATA temp1 TYPE i.
    DATA temp2 LIKE LINE OF mt_call.
    temp61 = x1.
    temp78 = y1.
    temp94 = x2.
    temp1 = y2.
    temp2 = |line { temp61 } { temp78 } { temp94 } { temp1 }{ style( style ) }|.
    INSERT temp2 INTO TABLE mt_call.

  ENDMETHOD.

  METHOD zabapdoc_if_adoc_chart_draw~rect.

    DATA temp62 TYPE i.
    DATA temp79 TYPE i.
    DATA temp95 TYPE i.
    DATA temp2 TYPE i.
    DATA temp3 LIKE LINE OF mt_call.
    temp62 = x.
    temp79 = y.
    temp95 = width.
    temp2 = height.
    temp3 = |rect { temp62 } { temp79 } { temp95 } { temp2 }{ style( style ) }|.
    INSERT temp3 INTO TABLE mt_call.

  ENDMETHOD.

  METHOD zabapdoc_if_adoc_chart_draw~path.

    DATA lv_path TYPE string.

    DATA ls_segment LIKE LINE OF segments.
        DATA temp63 TYPE i.
        DATA temp80 TYPE i.
    DATA temp64 LIKE LINE OF mt_call.
    LOOP AT segments INTO ls_segment.
      lv_path = |{ lv_path } { ls_segment-command }|.
      IF ls_segment-command <> zabapdoc_if_adoc_chart_draw=>command-close.
        temp63 = ls_segment-x.
        temp80 = ls_segment-y.
        lv_path = |{ lv_path } { temp63 } { temp80 }|.
      ENDIF.
    ENDLOOP.
    temp64 = |path{ lv_path }{ style( style ) }|.
    INSERT temp64 INTO TABLE mt_call.

  ENDMETHOD.

  METHOD zabapdoc_if_adoc_chart_draw~text.

    DATA temp65 TYPE i.
    DATA temp81 TYPE i.
    DATA temp96 LIKE LINE OF mt_call.
    temp65 = x.
    temp81 = y.
    temp96 = |text { temp65 } { temp81 } { val }{ style( style ) }|.
    INSERT temp96 INTO TABLE mt_call.

  ENDMETHOD.

  METHOD zabapdoc_if_adoc_chart_draw~end.

    INSERT `end` INTO TABLE mt_call.

  ENDMETHOD.

  METHOD style.

    IF val-fill IS NOT INITIAL.
      result = | fill { val-fill }|.
    ENDIF.
    IF val-stroke IS NOT INITIAL.
      result = |{ result } stroke { val-stroke }|.
    ENDIF.
    IF val-anchor IS NOT INITIAL.
      result = |{ result } { val-anchor }|.
    ENDIF.

  ENDMETHOD.

ENDCLASS.


CLASS ltcl_chart DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    TYPES:
      BEGIN OF ty_s_revenue,
        quarter TYPE string,
        acme    TYPE p LENGTH 15 DECIMALS 2,
        example TYPE i,
        other   TYPE f,
        text    TYPE c LENGTH 10,
      END OF ty_s_revenue.
    TYPES ty_t_revenue TYPE STANDARD TABLE OF ty_s_revenue WITH DEFAULT KEY.

    METHODS product FOR TESTING.
    METHODS canvas_records FOR TESTING.
    METHODS read FOR TESTING.
    METHODS read_label_and_color FOR TESTING.
    METHODS read_row_numbers FOR TESTING.
    METHODS read_empty FOR TESTING.
    METHODS read_hashed FOR TESTING.
    METHODS read_hashed_row_numbers FOR TESTING.
    METHODS read_no_series FOR TESTING.
    METHODS color_refused FOR TESTING.
    METHODS palette_refused FOR TESTING.
    METHODS read_unknown_component FOR TESTING.
    METHODS read_no_number FOR TESTING.
    METHODS describe FOR TESTING.
    METHODS describe_empty FOR TESTING.
    METHODS describe_close_values FOR TESTING.
    METHODS describe_scatter FOR TESTING.
    METHODS describe_pie FOR TESTING.
    METHODS type_not_built FOR TESTING.
    METHODS type_missing FOR TESTING.
    METHODS draw_on_canvas FOR TESTING.

ENDCLASS.


CLASS ltcl_chart IMPLEMENTATION.

  METHOD product.

    cl_abap_unit_assert=>assert_equals( exp = `abap-chart`
                                        act = zabapdoc_cl_adoc_chart=>product ).

  ENDMETHOD.

  METHOD read.

    DATA temp66 TYPE ty_t_revenue.
    DATA temp67 LIKE LINE OF temp66.
    DATA lt_revenue LIKE temp66.
    DATA temp68 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
    DATA temp82 TYPE zabapdoc_cl_adoc_chart=>ty_t_series.
    DATA temp83 LIKE LINE OF temp82.
    DATA ls_data TYPE zabapdoc_cl_adoc_chart=>ty_s_data.
    DATA temp69 TYPE string_table.
    DATA temp71 TYPE zabapdoc_cl_adoc_chart=>ty_t_data_series.
    DATA temp72 LIKE LINE OF temp71.
    DATA temp84 TYPE zabapdoc_cl_adoc_chart=>ty_t_value.
    DATA temp85 LIKE LINE OF temp84.
    DATA temp86 TYPE zabapdoc_cl_adoc_chart=>ty_t_value.
    DATA temp87 LIKE LINE OF temp86.
    DATA temp88 TYPE zabapdoc_cl_adoc_chart=>ty_t_value.
    DATA temp89 LIKE LINE OF temp88.
    DATA temp90 TYPE zabapdoc_cl_adoc_chart=>ty_t_value.
    DATA temp91 LIKE LINE OF temp90.
    CLEAR temp66.
    temp67-quarter = `Q1`.
    temp67-acme = '1200.50'.
    temp67-example = 980.
    temp67-other = '0.5'.
    temp67-text = `12.5`.
    INSERT temp67 INTO TABLE temp66.
    temp67-quarter = `Q2`.
    temp67-acme = '-30.25'.
    temp67-example = -5.
    temp67-other = 3.
    temp67-text = `-7`.
    INSERT temp67 INTO TABLE temp66.
    lt_revenue = temp66.
    CLEAR temp68.
    temp68-category = `quarter`.
    CLEAR temp82.
    temp83-field = `ACME`.
    INSERT temp83 INTO TABLE temp82.
    temp83-field = `example`.
    INSERT temp83 INTO TABLE temp82.
    temp83-field = `OTHER`.
    INSERT temp83 INTO TABLE temp82.
    temp83-field = `TEXT`.
    INSERT temp83 INTO TABLE temp82.
    temp68-t_series = temp82.
    ls_data = zabapdoc_cl_adoc_chart=>read(
                        data   = lt_revenue
                        config = temp68 ).
    CLEAR temp69.
    INSERT `Q1` INTO TABLE temp69.
    INSERT `Q2` INTO TABLE temp69.
    cl_abap_unit_assert=>assert_equals( exp = temp69
                                        act = ls_data-t_category ).
    cl_abap_unit_assert=>assert_equals( exp = 4
                                        act = lines( ls_data-t_series ) ).
    CLEAR temp71.
    temp72-label = `ACME`.
    temp72-color = `#004488`.
    CLEAR temp84.
    temp85 = '1200.5'.
    INSERT temp85 INTO TABLE temp84.
    temp85 = '-30.25'.
    INSERT temp85 INTO TABLE temp84.
    temp72-t_value = temp84.
    INSERT temp72 INTO TABLE temp71.
    temp72-label = `example`.
    temp72-color = `#DDAA33`.
    CLEAR temp86.
    temp87 = '980'.
    INSERT temp87 INTO TABLE temp86.
    temp87 = '-5'.
    INSERT temp87 INTO TABLE temp86.
    temp72-t_value = temp86.
    INSERT temp72 INTO TABLE temp71.
    temp72-label = `OTHER`.
    temp72-color = `#BB5566`.
    CLEAR temp88.
    temp89 = '0.5'.
    INSERT temp89 INTO TABLE temp88.
    temp89 = '3'.
    INSERT temp89 INTO TABLE temp88.
    temp72-t_value = temp88.
    INSERT temp72 INTO TABLE temp71.
    temp72-label = `TEXT`.
    temp72-color = `#88CCEE`.
    CLEAR temp90.
    temp91 = '12.5'.
    INSERT temp91 INTO TABLE temp90.
    temp91 = '-7'.
    INSERT temp91 INTO TABLE temp90.
    temp72-t_value = temp90.
    INSERT temp72 INTO TABLE temp71.
    cl_abap_unit_assert=>assert_equals(
        exp = temp71
        act = ls_data-t_series ).

  ENDMETHOD.

  METHOD read_label_and_color.

    DATA temp73 TYPE ty_t_revenue.
    DATA temp74 LIKE LINE OF temp73.
    DATA lt_revenue LIKE temp73.
    DATA temp75 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
    DATA temp92 TYPE zabapdoc_cl_adoc_chart=>ty_t_series.
    DATA temp93 LIKE LINE OF temp92.
    DATA temp94 TYPE string_table.
    DATA ls_data TYPE zabapdoc_cl_adoc_chart=>ty_s_data.
    FIELD-SYMBOLS <temp76> LIKE LINE OF ls_data-t_series.
    DATA temp77 LIKE sy-tabix.
    FIELD-SYMBOLS <temp78> LIKE LINE OF ls_data-t_series.
    DATA temp79 LIKE sy-tabix.
    FIELD-SYMBOLS <temp80> LIKE LINE OF ls_data-t_series.
    DATA temp81 LIKE sy-tabix.
    CLEAR temp73.
    temp74-quarter = `Q1`.
    temp74-acme = 1.
    temp74-example = 2.
    INSERT temp74 INTO TABLE temp73.
    lt_revenue = temp73.
    CLEAR temp75.
    temp75-category = `QUARTER`.
    CLEAR temp92.
    CLEAR temp93.
    temp93-field = `ACME`.
    temp93-label = `ACME GmbH`.
    temp93-color = `#00ff00`.
    INSERT temp93 INTO TABLE temp92.
    CLEAR temp93.
    temp93-field = `EXAMPLE`.
    temp93-label = `Example AG`.
    INSERT temp93 INTO TABLE temp92.
    temp75-t_series = temp92.
    CLEAR temp94.
    INSERT `#111111` INTO TABLE temp94.
    INSERT `#222222` INTO TABLE temp94.
    temp75-t_color = temp94.
    ls_data = zabapdoc_cl_adoc_chart=>read(
                        data   = lt_revenue
                        config = temp75 ).
    temp77 = sy-tabix.
    READ TABLE ls_data-t_series INDEX 1 ASSIGNING <temp76>.
    sy-tabix = temp77.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `ACME GmbH`
                                        act = <temp76>-label ).
    temp79 = sy-tabix.
    READ TABLE ls_data-t_series INDEX 1 ASSIGNING <temp78>.
    sy-tabix = temp79.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `#00FF00`
                                        act = <temp78>-color ).
    " the second series takes the second colour of the caller's palette
    temp81 = sy-tabix.
    READ TABLE ls_data-t_series INDEX 2 ASSIGNING <temp80>.
    sy-tabix = temp81.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `#222222`
                                        act = <temp80>-color ).

  ENDMETHOD.

  METHOD read_row_numbers.

    DATA temp82 TYPE ty_t_revenue.
    DATA temp83 LIKE LINE OF temp82.
    DATA lt_revenue LIKE temp82.
    DATA temp84 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
    DATA temp96 TYPE zabapdoc_cl_adoc_chart=>ty_t_series.
    DATA temp97 LIKE LINE OF temp96.
    DATA ls_data TYPE zabapdoc_cl_adoc_chart=>ty_s_data.
    DATA temp85 TYPE string_table.
    CLEAR temp82.
    temp83-acme = 1.
    INSERT temp83 INTO TABLE temp82.
    temp83-acme = 2.
    INSERT temp83 INTO TABLE temp82.
    temp83-acme = 3.
    INSERT temp83 INTO TABLE temp82.
    lt_revenue = temp82.
    CLEAR temp84.
    CLEAR temp96.
    temp97-field = `ACME`.
    INSERT temp97 INTO TABLE temp96.
    temp84-t_series = temp96.
    ls_data = zabapdoc_cl_adoc_chart=>read( data   = lt_revenue
                                                  config = temp84 ).
    CLEAR temp85.
    INSERT `1` INTO TABLE temp85.
    INSERT `2` INTO TABLE temp85.
    INSERT `3` INTO TABLE temp85.
    cl_abap_unit_assert=>assert_equals( exp = temp85
                                        act = ls_data-t_category ).

  ENDMETHOD.

  METHOD read_empty.

    DATA lt_revenue TYPE ty_t_revenue.

    DATA temp87 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
    DATA temp98 TYPE zabapdoc_cl_adoc_chart=>ty_t_series.
    DATA temp99 LIKE LINE OF temp98.
    DATA ls_data TYPE zabapdoc_cl_adoc_chart=>ty_s_data.
    FIELD-SYMBOLS <temp88> LIKE LINE OF ls_data-t_series.
    DATA temp89 LIKE sy-tabix.
    CLEAR temp87.
    temp87-category = `QUARTER`.
    CLEAR temp98.
    temp99-field = `ACME`.
    INSERT temp99 INTO TABLE temp98.
    temp87-t_series = temp98.
    ls_data = zabapdoc_cl_adoc_chart=>read( data   = lt_revenue
                                                  config = temp87 ).
    cl_abap_unit_assert=>assert_initial( ls_data-t_category ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( ls_data-t_series ) ).
    temp89 = sy-tabix.
    READ TABLE ls_data-t_series INDEX 1 ASSIGNING <temp88>.
    sy-tabix = temp89.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_initial( <temp88>-t_value ).

  ENDMETHOD.

  METHOD read_hashed.

    DATA lt_revenue TYPE HASHED TABLE OF ty_s_revenue WITH UNIQUE KEY quarter.

    DATA temp90 TYPE ltcl_chart=>ty_s_revenue.
    DATA temp91 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
    DATA temp100 TYPE zabapdoc_cl_adoc_chart=>ty_t_series.
    DATA temp101 LIKE LINE OF temp100.
    DATA ls_data TYPE zabapdoc_cl_adoc_chart=>ty_s_data.
    DATA temp92 TYPE zabapdoc_cl_adoc_chart=>ty_t_value.
    DATA temp93 LIKE LINE OF temp92.
    FIELD-SYMBOLS <temp102> LIKE LINE OF ls_data-t_series.
    DATA temp103 LIKE sy-tabix.
    CLEAR temp90.
    temp90-quarter = `Q1`.
    temp90-acme = 5.
    INSERT temp90 INTO TABLE lt_revenue.
    CLEAR temp91.
    temp91-category = `QUARTER`.
    CLEAR temp100.
    temp101-field = `ACME`.
    INSERT temp101 INTO TABLE temp100.
    temp91-t_series = temp100.
    ls_data = zabapdoc_cl_adoc_chart=>read( data   = lt_revenue
                                                  config = temp91 ).
    CLEAR temp92.
    temp93 = '5'.
    INSERT temp93 INTO TABLE temp92.
    temp103 = sy-tabix.
    READ TABLE ls_data-t_series INDEX 1 ASSIGNING <temp102>.
    sy-tabix = temp103.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = temp92
                                        act = <temp102>-t_value ).

  ENDMETHOD.

  METHOD read_hashed_row_numbers.

    " a hashed table has no index - its rows are numbered all the same
    DATA lt_revenue TYPE HASHED TABLE OF ty_s_revenue WITH UNIQUE KEY quarter.

    DATA temp94 TYPE ltcl_chart=>ty_s_revenue.
    DATA temp95 TYPE ltcl_chart=>ty_s_revenue.
    DATA temp96 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
    DATA temp104 TYPE zabapdoc_cl_adoc_chart=>ty_t_series.
    DATA temp105 LIKE LINE OF temp104.
    DATA ls_data TYPE zabapdoc_cl_adoc_chart=>ty_s_data.
    DATA temp97 TYPE string_table.
    CLEAR temp94.
    temp94-quarter = `Q1`.
    temp94-acme = 5.
    INSERT temp94 INTO TABLE lt_revenue.
    CLEAR temp95.
    temp95-quarter = `Q2`.
    temp95-acme = 6.
    INSERT temp95 INTO TABLE lt_revenue.
    CLEAR temp96.
    CLEAR temp104.
    temp105-field = `ACME`.
    INSERT temp105 INTO TABLE temp104.
    temp96-t_series = temp104.
    ls_data = zabapdoc_cl_adoc_chart=>read( data   = lt_revenue
                                                  config = temp96 ).
    CLEAR temp97.
    INSERT `1` INTO TABLE temp97.
    INSERT `2` INTO TABLE temp97.
    cl_abap_unit_assert=>assert_equals( exp = temp97
                                        act = ls_data-t_category ).

  ENDMETHOD.

  METHOD color_refused.

    " a colour is written into the picture as it is: a name, a short form
    " or a quotation mark in it would leave the SVG outside of what is read,
    " or no XML at all
    DATA temp99 TYPE string_table.
    DATA lt_color LIKE temp99.
    DATA lv_color LIKE LINE OF lt_color.
          DATA temp101 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
          DATA temp106 TYPE zabapdoc_cl_adoc_chart=>ty_t_series.
          DATA temp107 LIKE LINE OF temp106.
          DATA lx_error TYPE REF TO zabapdoc_cx_adoc_chart_error.
    CLEAR temp99.
    INSERT `red` INTO TABLE temp99.
    INSERT `#ABC` INTO TABLE temp99.
    INSERT `#12345G` INTO TABLE temp99.
    INSERT `#FFF" x="` INTO TABLE temp99.
    lt_color = temp99.
    LOOP AT lt_color INTO lv_color.
      TRY.
          CLEAR temp101.
          temp101-type = zabapdoc_cl_adoc_chart=>type-bar.
          temp101-category = `QUARTER`.
          CLEAR temp106.
          temp107-field = `ACME`.
          temp107-color = lv_color.
          INSERT temp107 INTO TABLE temp106.
          temp101-t_series = temp106.
          zabapdoc_cl_adoc_chart=>svg( data   = ltcl_samples=>revenue( )
                                       config = temp101 ).
          cl_abap_unit_assert=>fail( |no exception for { lv_color }| ).
        CATCH zabapdoc_cx_adoc_chart_error INTO lx_error.
          cl_abap_unit_assert=>assert_equals( exp = |Chart: the colour { lv_color } of the series ACME is not #RRGGBB|
                                              act = lx_error->get_text( ) ).
      ENDTRY.
    ENDLOOP.

  ENDMETHOD.

  METHOD palette_refused.
        DATA temp102 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
        DATA temp108 TYPE zabapdoc_cl_adoc_chart=>ty_t_series.
        DATA temp109 LIKE LINE OF temp108.
        DATA temp110 TYPE string_table.
        DATA lx_error TYPE REF TO zabapdoc_cx_adoc_chart_error.

    " the palette too - a pie takes its colours from it without a series
    TRY.
        CLEAR temp102.
        temp102-type = zabapdoc_cl_adoc_chart=>type-pie.
        temp102-category = `QUARTER`.
        CLEAR temp108.
        temp109-field = `ACME`.
        INSERT temp109 INTO TABLE temp108.
        temp102-t_series = temp108.
        CLEAR temp110.
        INSERT `#004488` INTO TABLE temp110.
        INSERT `blue` INTO TABLE temp110.
        temp102-t_color = temp110.
        zabapdoc_cl_adoc_chart=>svg( data   = ltcl_samples=>revenue( )
                                     config = temp102 ).
        cl_abap_unit_assert=>fail( `no exception` ).
      CATCH zabapdoc_cx_adoc_chart_error INTO lx_error.
        cl_abap_unit_assert=>assert_equals( exp = `Chart: the colour blue of the palette is not #RRGGBB`
                                            act = lx_error->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD read_no_series.

    DATA temp103 TYPE ty_t_revenue.
    DATA temp104 LIKE LINE OF temp103.
    DATA lt_revenue LIKE temp103.
        DATA temp105 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
        DATA lx_error TYPE REF TO zabapdoc_cx_adoc_chart_error.
    CLEAR temp103.
    temp104-quarter = `Q1`.
    INSERT temp104 INTO TABLE temp103.
    lt_revenue = temp103.
    TRY.
        CLEAR temp105.
        temp105-category = `QUARTER`.
        zabapdoc_cl_adoc_chart=>read( data   = lt_revenue
                                      config = temp105 ).
        cl_abap_unit_assert=>fail( `no exception` ).
      CATCH zabapdoc_cx_adoc_chart_error INTO lx_error.
        cl_abap_unit_assert=>assert_char_cp( exp = `Chart: no series*`
                                             act = lx_error->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD read_unknown_component.

    DATA temp106 TYPE ty_t_revenue.
    DATA temp107 LIKE LINE OF temp106.
    DATA lt_revenue LIKE temp106.
        DATA temp108 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
        DATA temp112 TYPE zabapdoc_cl_adoc_chart=>ty_t_series.
        DATA temp113 LIKE LINE OF temp112.
        DATA lx_error TYPE REF TO zabapdoc_cx_adoc_chart_error.
        DATA temp109 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
        DATA temp114 TYPE zabapdoc_cl_adoc_chart=>ty_t_series.
        DATA temp115 LIKE LINE OF temp114.
    CLEAR temp106.
    temp107-quarter = `Q1`.
    INSERT temp107 INTO TABLE temp106.
    lt_revenue = temp106.
    TRY.
        CLEAR temp108.
        temp108-category = `MONTH`.
        CLEAR temp112.
        temp113-field = `ACME`.
        INSERT temp113 INTO TABLE temp112.
        temp108-t_series = temp112.
        zabapdoc_cl_adoc_chart=>read( data   = lt_revenue
                                      config = temp108 ).
        cl_abap_unit_assert=>fail( `no exception` ).
      CATCH zabapdoc_cx_adoc_chart_error INTO lx_error.
        cl_abap_unit_assert=>assert_char_cp( exp = `*no component MONTH*`
                                             act = lx_error->get_text( ) ).
    ENDTRY.
    TRY.
        CLEAR temp109.
        temp109-category = `QUARTER`.
        CLEAR temp114.
        temp115-field = `PROFIT`.
        INSERT temp115 INTO TABLE temp114.
        temp109-t_series = temp114.
        zabapdoc_cl_adoc_chart=>read( data   = lt_revenue
                                      config = temp109 ).
        cl_abap_unit_assert=>fail( `no exception` ).
      CATCH zabapdoc_cx_adoc_chart_error INTO lx_error.
        cl_abap_unit_assert=>assert_char_cp( exp = `*no component PROFIT*`
                                             act = lx_error->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD read_no_number.

    DATA temp110 TYPE ty_t_revenue.
    DATA temp111 LIKE LINE OF temp110.
    DATA lt_revenue LIKE temp110.
        DATA temp112 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
        DATA temp116 TYPE zabapdoc_cl_adoc_chart=>ty_t_series.
        DATA temp117 LIKE LINE OF temp116.
        DATA lx_error TYPE REF TO zabapdoc_cx_adoc_chart_error.
    CLEAR temp110.
    temp111-quarter = `Q1`.
    temp111-text = `12`.
    INSERT temp111 INTO TABLE temp110.
    temp111-quarter = `Q2`.
    temp111-text = `n/a`.
    INSERT temp111 INTO TABLE temp110.
    lt_revenue = temp110.
    TRY.
        CLEAR temp112.
        temp112-category = `QUARTER`.
        CLEAR temp116.
        temp117-field = `TEXT`.
        INSERT temp117 INTO TABLE temp116.
        temp112-t_series = temp116.
        zabapdoc_cl_adoc_chart=>read( data   = lt_revenue
                                      config = temp112 ).
        cl_abap_unit_assert=>fail( `no exception` ).
      CATCH zabapdoc_cx_adoc_chart_error INTO lx_error.
        cl_abap_unit_assert=>assert_char_cp( exp = `*TEXT in row 2 is no number: n/a*`
                                             act = lx_error->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD describe.

    DATA temp113 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
    DATA ls_config LIKE temp113.
    DATA temp114 TYPE zabapdoc_cl_adoc_chart=>ty_t_series.
    DATA temp115 LIKE LINE OF temp114.
    DATA temp116 TYPE ltcl_samples=>ty_t_revenue.
    DATA temp117 LIKE LINE OF temp116.
    CLEAR temp113.
    temp113-type = zabapdoc_cl_adoc_chart=>type-bar.
    temp113-category = `QUARTER`.
    temp113-t_series = ltcl_samples=>companies( ).
    CLEAR temp113-format.
    temp113-format-group = `.`.
    temp113-format-decimal = `,`.
    ls_config = temp113.
    cl_abap_unit_assert=>assert_equals(
        exp = `Bar chart: 4 categories from Q1 to Q4, 3 series (ACME GmbH, Example AG, Sample Corp.), `
           && `values from 640 to 1.625.`
        act = zabapdoc_cl_adoc_chart=>describe( data   = zabapdoc_cl_adoc_chart=>read( data   = ltcl_samples=>revenue( )
                                                                                       config = ls_config )
                                                config = ls_config ) ).
    ls_config-stacked = abap_true.
    CLEAR temp114.
    temp115-field = `ACME`.
    temp115-label = `ACME GmbH`.
    INSERT temp115 INTO TABLE temp114.
    ls_config-t_series = temp114.
    CLEAR temp116.
    temp117-quarter = `Q1`.
    temp117-acme = '1200.50'.
    INSERT temp117 INTO TABLE temp116.
    cl_abap_unit_assert=>assert_equals(
        exp = `Stacked bar chart: 1 category (Q1), 1 series (ACME GmbH), values from 1.200,5 to 1.200,5.`
        act = zabapdoc_cl_adoc_chart=>describe(
                  data   = zabapdoc_cl_adoc_chart=>read( data   = temp116
                                                         config = ls_config )
                  config = ls_config ) ).

  ENDMETHOD.

  METHOD describe_scatter.

    DATA temp118 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
    DATA temp121 TYPE zabapdoc_cl_adoc_chart=>ty_t_series.
    DATA temp122 LIKE LINE OF temp121.
    DATA ls_config LIKE temp118.
    DATA temp119 TYPE ltcl_samples=>ty_t_measure.
    DATA temp120 LIKE LINE OF temp119.
    CLEAR temp118.
    temp118-type = zabapdoc_cl_adoc_chart=>type-scatter.
    temp118-category = `X`.
    CLEAR temp121.
    temp122-field = `ONE`.
    temp122-label = `Energy`.
    INSERT temp122 INTO TABLE temp121.
    temp118-t_series = temp121.
    ls_config = temp118.
    CLEAR temp119.
    temp120-x = -8.
    temp120-one = 14.
    INSERT temp120 INTO TABLE temp119.
    temp120-x = 3.
    temp120-one = -3.
    INSERT temp120 INTO TABLE temp119.
    cl_abap_unit_assert=>assert_equals(
        exp = `Scatter chart: 2 points per series, 1 series (Energy), values from -3 to 14.`
        act = zabapdoc_cl_adoc_chart=>describe(
                  data   = zabapdoc_cl_adoc_chart=>read( data   = temp119
                                                         config = ls_config )
                  config = ls_config ) ).

  ENDMETHOD.

  METHOD describe_pie.

    " a pie shows the first series only: the others and their values are not
    " in the picture
    DATA temp121 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
    DATA ls_config LIKE temp121.
    DATA ls_data TYPE zabapdoc_cl_adoc_chart=>ty_s_data.
    CLEAR temp121.
    temp121-type = zabapdoc_cl_adoc_chart=>type-pie.
    temp121-category = `QUARTER`.
    temp121-t_series = ltcl_samples=>companies( ).
    ls_config = temp121.
    ls_data = zabapdoc_cl_adoc_chart=>read( data   = ltcl_samples=>revenue( )
                                                  config = ls_config ).
    cl_abap_unit_assert=>assert_equals(
        exp = `Pie chart: 4 categories from Q1 to Q4, 1 series (ACME GmbH), values from 1200.5 to 1625.`
        act = zabapdoc_cl_adoc_chart=>describe( data   = ls_data
                                                config = ls_config ) ).

  ENDMETHOD.

  METHOD describe_close_values.

    " the smallest and the largest value differ, but not in two decimals:
    " the description keeps the decimals that tell them apart
    DATA temp122 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
    DATA ls_config LIKE temp122.
    DATA temp123 TYPE zabapdoc_cl_adoc_chart=>ty_s_data.
    DATA temp126 TYPE string_table.
    DATA temp128 TYPE zabapdoc_cl_adoc_chart=>ty_t_data_series.
    DATA temp129 LIKE LINE OF temp128.
    DATA temp97 TYPE zabapdoc_cl_adoc_chart=>ty_t_value.
    DATA temp98 LIKE LINE OF temp97.
    DATA temp124 TYPE zabapdoc_cl_adoc_chart=>ty_s_data.
    DATA temp130 TYPE string_table.
    DATA temp132 TYPE zabapdoc_cl_adoc_chart=>ty_t_data_series.
    DATA temp133 LIKE LINE OF temp132.
    DATA temp99 TYPE zabapdoc_cl_adoc_chart=>ty_t_value.
    DATA temp100 LIKE LINE OF temp99.
    DATA temp125 TYPE zabapdoc_cl_adoc_chart=>ty_s_data.
    DATA temp134 TYPE string_table.
    DATA temp136 TYPE zabapdoc_cl_adoc_chart=>ty_t_data_series.
    DATA temp137 LIKE LINE OF temp136.
    DATA temp101 TYPE zabapdoc_cl_adoc_chart=>ty_t_value.
    DATA temp102 LIKE LINE OF temp101.
    CLEAR temp122.
    temp122-type = zabapdoc_cl_adoc_chart=>type-line.
    ls_config = temp122.
    CLEAR temp123.
    CLEAR temp126.
    INSERT `A` INTO TABLE temp126.
    INSERT `B` INTO TABLE temp126.
    temp123-t_category = temp126.
    CLEAR temp128.
    temp129-label = `Rate`.
    CLEAR temp97.
    temp98 = '0.0001'.
    INSERT temp98 INTO TABLE temp97.
    temp98 = '0.0003'.
    INSERT temp98 INTO TABLE temp97.
    temp129-t_value = temp97.
    INSERT temp129 INTO TABLE temp128.
    temp123-t_series = temp128.
    cl_abap_unit_assert=>assert_equals(
        exp = `Line chart: 2 categories from A to B, 1 series (Rate), values from 0.0001 to 0.0003.`
        act = zabapdoc_cl_adoc_chart=>describe(
                  data   = temp123
                  config = ls_config ) ).
    CLEAR temp124.
    CLEAR temp130.
    INSERT `A` INTO TABLE temp130.
    INSERT `B` INTO TABLE temp130.
    temp124-t_category = temp130.
    CLEAR temp132.
    temp133-label = `Level`.
    CLEAR temp99.
    temp100 = '1000000.001'.
    INSERT temp100 INTO TABLE temp99.
    temp100 = '1000000.004'.
    INSERT temp100 INTO TABLE temp99.
    temp133-t_value = temp99.
    INSERT temp133 INTO TABLE temp132.
    temp124-t_series = temp132.
    cl_abap_unit_assert=>assert_equals(
        exp = `Line chart: 2 categories from A to B, 1 series (Level), values from 1000000.001 to 1000000.004.`
        act = zabapdoc_cl_adoc_chart=>describe(
                  data   = temp124
                  config = ls_config ) ).
    " decimals the caller fixed stay as they are
    CLEAR ls_config-format.
    ls_config-format-decimals = 1.
    ls_config-format-fixed = abap_true.
    CLEAR temp125.
    CLEAR temp134.
    INSERT `A` INTO TABLE temp134.
    INSERT `B` INTO TABLE temp134.
    temp125-t_category = temp134.
    CLEAR temp136.
    temp137-label = `Rate`.
    CLEAR temp101.
    temp102 = '0.0001'.
    INSERT temp102 INTO TABLE temp101.
    temp102 = '0.0003'.
    INSERT temp102 INTO TABLE temp101.
    temp137-t_value = temp101.
    INSERT temp137 INTO TABLE temp136.
    temp125-t_series = temp136.
    cl_abap_unit_assert=>assert_equals(
        exp = `Line chart: 2 categories from A to B, 1 series (Rate), values from 0.0 to 0.0.`
        act = zabapdoc_cl_adoc_chart=>describe(
                  data   = temp125
                  config = ls_config ) ).

  ENDMETHOD.

  METHOD describe_empty.

    DATA lt_revenue TYPE ltcl_samples=>ty_t_revenue.

    DATA temp126 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
    DATA ls_config LIKE temp126.
    CLEAR temp126.
    temp126-type = zabapdoc_cl_adoc_chart=>type-bar.
    temp126-t_series = ltcl_samples=>companies( ).
    ls_config = temp126.
    cl_abap_unit_assert=>assert_equals( exp = `Bar chart without data.`
                                        act = zabapdoc_cl_adoc_chart=>describe(
                                                  data   = zabapdoc_cl_adoc_chart=>read( data   = lt_revenue
                                                                                         config = ls_config )
                                                  config = ls_config ) ).

  ENDMETHOD.

  METHOD type_not_built.
        DATA temp127 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
        DATA lx_error TYPE REF TO zabapdoc_cx_adoc_chart_error.

    TRY.
        CLEAR temp127.
        temp127-type = `RADAR`.
        temp127-category = `QUARTER`.
        temp127-t_series = ltcl_samples=>companies( ).
        zabapdoc_cl_adoc_chart=>svg( data   = ltcl_samples=>revenue( )
                                     config = temp127 ).
        cl_abap_unit_assert=>fail( `no exception` ).
      CATCH zabapdoc_cx_adoc_chart_error INTO lx_error.
        cl_abap_unit_assert=>assert_equals( exp = `Chart: the type RADAR is not built`
                                            act = lx_error->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD type_missing.
        DATA temp128 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
        DATA lx_error TYPE REF TO zabapdoc_cx_adoc_chart_error.

    TRY.
        CLEAR temp128.
        temp128-category = `QUARTER`.
        temp128-t_series = ltcl_samples=>companies( ).
        zabapdoc_cl_adoc_chart=>svg( data   = ltcl_samples=>revenue( )
                                     config = temp128 ).
        cl_abap_unit_assert=>fail( `no exception` ).
      CATCH zabapdoc_cx_adoc_chart_error INTO lx_error.
        cl_abap_unit_assert=>assert_equals( exp = `Chart: no type - set type to one of the constants type`
                                            act = lx_error->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD draw_on_canvas.

    " the same chart on another canvas: begun, drawn, ended
    DATA lo_double TYPE REF TO ltd_canvas.
    DATA temp129 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
    FIELD-SYMBOLS <temp130> LIKE LINE OF lo_double->mt_call.
    DATA temp131 LIKE sy-tabix.
    FIELD-SYMBOLS <temp132> LIKE LINE OF lo_double->mt_call.
    DATA temp133 LIKE sy-tabix.
    DATA temp134 TYPE string_table.
    DATA lv_call LIKE LINE OF lo_double->mt_call.
    CREATE OBJECT lo_double TYPE ltd_canvas.
    CLEAR temp129.
    temp129-type = `bar`.
    temp129-category = `QUARTER`.
    temp129-t_series = ltcl_samples=>companies( ).
    temp129-title = `Revenue`.
    temp129-width = 300.
    temp129-height = 200.
    zabapdoc_cl_adoc_chart=>draw( data   = ltcl_samples=>revenue( )
                                  config = temp129
                                  canvas = lo_double ).
    temp131 = sy-tabix.
    READ TABLE lo_double->mt_call INDEX 1 ASSIGNING <temp130>.
    sy-tabix = temp131.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_char_cp( exp = `begin 300 200 Revenue / Bar chart: 4 categories*`
                                         act = <temp130> ).
    temp133 = sy-tabix.
    READ TABLE lo_double->mt_call INDEX lines( lo_double->mt_call ) ASSIGNING <temp132>.
    sy-tabix = temp133.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `end`
                                        act = <temp132> ).
    " a bar per series and quarter, the background and the swatches of the legend
    CLEAR temp134.
    LOOP AT lo_double->mt_call INTO lv_call WHERE table_line CP `rect*`.
      INSERT lv_call INTO TABLE temp134.
    ENDLOOP.
    cl_abap_unit_assert=>assert_equals( exp = 16
                                        act = lines( temp134 ) ).

  ENDMETHOD.

  METHOD canvas_records.

    DATA lo_double TYPE REF TO ltd_canvas.
    DATA lo_canvas TYPE REF TO zabapdoc_if_adoc_chart_draw.
    DATA temp136 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
    DATA temp137 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
    DATA temp138 TYPE zabapdoc_if_adoc_chart_draw=>ty_t_segment.
    DATA temp139 LIKE LINE OF temp138.
    DATA temp141 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
    DATA temp140 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
    FIELD-SYMBOLS <temp141> LIKE LINE OF lo_double->mt_call.
    DATA temp142 LIKE sy-tabix.
    FIELD-SYMBOLS <temp143> LIKE LINE OF lo_double->mt_call.
    DATA temp144 LIKE sy-tabix.

    CREATE OBJECT lo_double.
    lo_canvas = lo_double.
    lo_canvas->begin( width       = 100
                      height      = 50
                      title       = `T`
                      description = `D` ).
    CLEAR temp136.
    temp136-stroke = `#000000`.
    lo_canvas->line( x1    = 0
                     y1    = 1
                     x2    = 2
                     y2    = 3
                     style = temp136 ).
    CLEAR temp137.
    temp137-fill = `#FFFFFF`.
    lo_canvas->rect( x      = 1
                     y      = 2
                     width  = 3
                     height = 4
                     style  = temp137 ).
    CLEAR temp138.
    CLEAR temp139.
    temp139-command = zabapdoc_if_adoc_chart_draw=>command-move.
    temp139-x = 1.
    temp139-y = 1.
    INSERT temp139 INTO TABLE temp138.
    CLEAR temp139.
    temp139-command = zabapdoc_if_adoc_chart_draw=>command-line.
    temp139-x = 2.
    temp139-y = 2.
    INSERT temp139 INTO TABLE temp138.
    CLEAR temp139.
    temp139-command = zabapdoc_if_adoc_chart_draw=>command-close.
    INSERT temp139 INTO TABLE temp138.
    CLEAR temp141.
    temp141-fill = `#FF0000`.
    lo_canvas->path( segments = temp138
                     style    = temp141 ).
    CLEAR temp140.
    temp140-fill = `#000000`.
    temp140-anchor = zabapdoc_if_adoc_chart_draw=>anchor-end.
    lo_canvas->text( x     = 5
                     y     = 6
                     val   = `abc`
                     style = temp140 ).
    lo_canvas->end( ).

    cl_abap_unit_assert=>assert_equals( exp = 6
                                        act = lines( lo_double->mt_call ) ).
    temp142 = sy-tabix.
    READ TABLE lo_double->mt_call INDEX 4 ASSIGNING <temp141>.
    sy-tabix = temp142.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `path M 1 1 L 2 2 Z fill #FF0000`
                                        act = <temp141> ).
    temp144 = sy-tabix.
    READ TABLE lo_double->mt_call INDEX 5 ASSIGNING <temp143>.
    sy-tabix = temp144.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `text 5 6 abc fill #000000 end`
                                        act = <temp143> ).

  ENDMETHOD.

ENDCLASS.

CLASS ltcl_compact DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS compact FOR TESTING.
    METHODS refused FOR TESTING.
    METHODS long_label FOR TESTING.
    METHODS all_zero FOR TESTING.
    METHODS lower_case FOR TESTING.
    METHODS sparkline_range FOR TESTING.
ENDCLASS.

CLASS ltcl_compact IMPLEMENTATION.

  METHOD compact.

    DATA temp145 TYPE zabapdoc_cl_adoc_chart=>ty_steps.
    DATA temp146 LIKE LINE OF temp145.
    DATA lt_step LIKE temp145.
    CLEAR temp145.
    temp146-label = `A`.
    temp146-amount = 2.
    INSERT temp146 INTO TABLE temp145.
    temp146-label = `B`.
    temp146-amount = -1.
    INSERT temp146 INTO TABLE temp145.
    lt_step = temp145.
    cl_abap_unit_assert=>assert_char_cp( act = zabapdoc_cl_adoc_chart=>compact( steps = lt_step kind = `WATERFALL` )
                                         exp = `*x="392" y="42" width="228"*` ).
    cl_abap_unit_assert=>assert_char_cp( act = zabapdoc_cl_adoc_chart=>compact( steps = lt_step kind = `HORIZONTAL` )
                                         exp = `*x="164" y="42" width="152"*` ).
    cl_abap_unit_assert=>assert_char_cp( act = zabapdoc_cl_adoc_chart=>compact( steps = lt_step kind = `KPI` theme = `WINE` )
                                         exp = `*#963742*1.00*` ).
    cl_abap_unit_assert=>assert_char_cp( act = zabapdoc_cl_adoc_chart=>compact( steps = lt_step kind = `SPARKLINE` )
                                         exp = `*<line*630*110*` ).

  ENDMETHOD.

  METHOD refused.

    " an unknown kind, no step and more than 100 steps give nothing
    DATA lt_step TYPE zabapdoc_cl_adoc_chart=>ty_steps.
      DATA temp147 TYPE zabapdoc_cl_adoc_chart=>ty_step.
    DATA temp148 TYPE zabapdoc_cl_adoc_chart=>ty_step.

    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_chart=>compact( steps = lt_step
                                                                          kind  = `KPI` ) ).
    DO 100 TIMES.
      CLEAR temp147.
      temp147-label = `A`.
      temp147-amount = 1.
      INSERT temp147 INTO TABLE lt_step.
    ENDDO.
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_chart=>compact( steps = lt_step
                                                                          kind  = `RADAR` ) ).
    cl_abap_unit_assert=>assert_char_cp( exp = `*>100 observations<*>100.00<*`
                                         act = zabapdoc_cl_adoc_chart=>compact( steps = lt_step
                                                                                kind  = `KPI` ) ).
    CLEAR temp148.
    temp148-label = `A`.
    temp148-amount = 1.
    INSERT temp148 INTO TABLE lt_step.
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_chart=>compact( steps = lt_step
                                                                          kind  = `KPI` ) ).

  ENDMETHOD.

  METHOD long_label.

    " shortened to the room before the bars, not cut without a sign; one that
    " fits stays whole however many characters it has
    DATA temp149 TYPE zabapdoc_cl_adoc_chart=>ty_steps.
    DATA temp150 LIKE LINE OF temp149.
    DATA lv_svg TYPE string.
    CLEAR temp149.
    temp150-label = `MAXIMUM WARMWASSER MWH`.
    temp150-amount = 2.
    INSERT temp150 INTO TABLE temp149.
    temp150-label = `little fill, still ok`.
    temp150-amount = 1.
    INSERT temp150 INTO TABLE temp149.
    lv_svg = zabapdoc_cl_adoc_chart=>compact(
                       steps = temp149
                       kind  = `HORIZONTAL` ).
    cl_abap_unit_assert=>assert_char_cp( exp = `*>MAXIMUM WARMWASSE...</text>*`
                                         act = lv_svg ).
    cl_abap_unit_assert=>assert_char_cp( exp = `*>little fill, still ok</text>*`
                                         act = lv_svg ).

  ENDMETHOD.

  METHOD lower_case.

    " as the type of a chart
    DATA temp151 TYPE zabapdoc_cl_adoc_chart=>ty_steps.
    DATA temp152 LIKE LINE OF temp151.
    DATA lt_step LIKE temp151.
    CLEAR temp151.
    temp152-label = `A`.
    temp152-amount = 2.
    INSERT temp152 INTO TABLE temp151.
    temp152-label = `B`.
    temp152-amount = 1.
    INSERT temp152 INTO TABLE temp151.
    lt_step = temp151.
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_chart=>compact( steps = lt_step
                                                                               kind  = `KPI`
                                                                               theme = `WINE` )
                                        act = zabapdoc_cl_adoc_chart=>compact( steps = lt_step
                                                                               kind  = `kpi`
                                                                               theme = `Wine` ) ).

  ENDMETHOD.

  METHOD sparkline_range.

    " it shows the course of the amounts, without an axis: 100 to 102 fills
    " the height, where from zero on it was a flat line
    DATA temp153 TYPE zabapdoc_cl_adoc_chart=>ty_steps.
    DATA temp154 LIKE LINE OF temp153.
    DATA lt_step LIKE temp153.
    DATA temp155 TYPE zabapdoc_cl_adoc_chart=>ty_steps.
    DATA temp156 LIKE LINE OF temp155.
    CLEAR temp153.
    temp154-label = `A`.
    temp154-amount = 100.
    INSERT temp154 INTO TABLE temp153.
    temp154-label = `B`.
    temp154-amount = 102.
    INSERT temp154 INTO TABLE temp153.
    temp154-label = `C`.
    temp154-amount = 101.
    INSERT temp154 INTO TABLE temp153.
    lt_step = temp153.
    cl_abap_unit_assert=>assert_char_cp( exp = `*x1="10" y1="110" x2="320" y2="10"*x1="320" y1="10" x2="630" y2="60"*`
                                         act = zabapdoc_cl_adoc_chart=>compact( steps = lt_step
                                                                                kind  = `SPARKLINE` ) ).
    " below zero alike
    CLEAR temp155.
    temp156-label = `A`.
    temp156-amount = -100.
    INSERT temp156 INTO TABLE temp155.
    temp156-label = `B`.
    temp156-amount = -102.
    INSERT temp156 INTO TABLE temp155.
    lt_step = temp155.
    cl_abap_unit_assert=>assert_char_cp( exp = `*x1="10" y1="10" x2="630" y2="110"*`
                                         act = zabapdoc_cl_adoc_chart=>compact( steps = lt_step
                                                                                kind  = `SPARKLINE` ) ).

  ENDMETHOD.

  METHOD all_zero.

    " no division by a span of zero; one step is one observation
    DATA temp157 TYPE zabapdoc_cl_adoc_chart=>ty_steps.
    DATA temp158 LIKE LINE OF temp157.
    DATA lt_step LIKE temp157.
    CLEAR temp157.
    temp158-label = `A`.
    INSERT temp158 INTO TABLE temp157.
    lt_step = temp157.
    cl_abap_unit_assert=>assert_char_cp( exp = `*<desc>1 observation</desc>*x="164" y="10" width="0"*`
                                         act = zabapdoc_cl_adoc_chart=>compact( steps = lt_step
                                                                                kind  = `WATERFALL` ) ).
    cl_abap_unit_assert=>assert_char_cp( exp = `*x="10" y="110" width="3"*`
                                         act = zabapdoc_cl_adoc_chart=>compact( steps = lt_step
                                                                                kind  = `SPARKLINE` ) ).

  ENDMETHOD.

ENDCLASS.
