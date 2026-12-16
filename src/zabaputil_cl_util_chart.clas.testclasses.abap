"! A canvas that writes down what is drawn on it, one line per call;
"! coordinates rounded to whole pixels
CLASS ltd_canvas DEFINITION FINAL
  FOR TESTING.

  PUBLIC SECTION.
    INTERFACES zabaputil_if_util_chart_draw.

    DATA mt_call TYPE string_table.

  PRIVATE SECTION.
    METHODS style
      IMPORTING
        val           TYPE zabaputil_if_util_chart_draw=>ty_s_style
      RETURNING
        VALUE(result) TYPE string.

ENDCLASS.


CLASS ltd_canvas IMPLEMENTATION.

  METHOD zabaputil_if_util_chart_draw~begin.

    INSERT |begin { CONV i( width ) } { CONV i( height ) } { title } / { description }| INTO TABLE mt_call.

  ENDMETHOD.

  METHOD zabaputil_if_util_chart_draw~line.

    INSERT |line { CONV i( x1 ) } { CONV i( y1 ) } { CONV i( x2 ) } { CONV i( y2 ) }{ style( style ) }| INTO TABLE mt_call.

  ENDMETHOD.

  METHOD zabaputil_if_util_chart_draw~rect.

    INSERT |rect { CONV i( x ) } { CONV i( y ) } { CONV i( width ) } { CONV i( height ) }{ style( style ) }| INTO TABLE mt_call.

  ENDMETHOD.

  METHOD zabaputil_if_util_chart_draw~path.

    DATA lv_path TYPE string.

    LOOP AT segments INTO DATA(ls_segment).
      lv_path = |{ lv_path } { ls_segment-command }|.
      IF ls_segment-command <> zabaputil_if_util_chart_draw=>command-close.
        lv_path = |{ lv_path } { CONV i( ls_segment-x ) } { CONV i( ls_segment-y ) }|.
      ENDIF.
    ENDLOOP.
    INSERT |path{ lv_path }{ style( style ) }| INTO TABLE mt_call.

  ENDMETHOD.

  METHOD zabaputil_if_util_chart_draw~text.

    INSERT |text { CONV i( x ) } { CONV i( y ) } { val }{ style( style ) }| INTO TABLE mt_call.

  ENDMETHOD.

  METHOD zabaputil_if_util_chart_draw~end.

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
    TYPES ty_t_revenue TYPE STANDARD TABLE OF ty_s_revenue WITH EMPTY KEY.

    METHODS product FOR TESTING.
    METHODS canvas_records FOR TESTING.
    METHODS read FOR TESTING.
    METHODS read_label_and_color FOR TESTING.
    METHODS read_row_numbers FOR TESTING.
    METHODS read_empty FOR TESTING.
    METHODS read_hashed FOR TESTING.
    METHODS read_no_series FOR TESTING.
    METHODS read_unknown_component FOR TESTING.
    METHODS read_no_number FOR TESTING.

ENDCLASS.


CLASS ltcl_chart IMPLEMENTATION.

  METHOD product.

    cl_abap_unit_assert=>assert_equals( exp = `abap-chart`
                                        act = zabaputil_cl_util_chart=>product ).

  ENDMETHOD.

  METHOD read.

    DATA(lt_revenue) = VALUE ty_t_revenue( ( quarter = `Q1` acme = '1200.50' example = 980 other = '0.5' text = `12.5` )
                                           ( quarter = `Q2` acme = '-30.25' example = -5 other = 3 text = `-7` ) ).
    DATA(ls_data) = zabaputil_cl_util_chart=>read(
                        data   = lt_revenue
                        config = VALUE #( category = `quarter`
                                          t_series = VALUE #( ( field = `ACME` ) ( field = `example` )
                                                              ( field = `OTHER` ) ( field = `TEXT` ) ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `Q1` ) ( `Q2` ) )
                                        act = ls_data-t_category ).
    cl_abap_unit_assert=>assert_equals( exp = 4
                                        act = lines( ls_data-t_series ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = VALUE zabaputil_cl_util_chart=>ty_t_data_series(
                  ( label = `ACME`    color = `#004488` t_value = VALUE #( ( '1200.5' ) ( '-30.25' ) ) )
                  ( label = `example` color = `#DDAA33` t_value = VALUE #( ( '980' ) ( '-5' ) ) )
                  ( label = `OTHER`   color = `#BB5566` t_value = VALUE #( ( '0.5' ) ( '3' ) ) )
                  ( label = `TEXT`    color = `#88CCEE` t_value = VALUE #( ( '12.5' ) ( '-7' ) ) ) )
        act = ls_data-t_series ).

  ENDMETHOD.

  METHOD read_label_and_color.

    DATA(lt_revenue) = VALUE ty_t_revenue( ( quarter = `Q1` acme = 1 example = 2 ) ).
    DATA(ls_data) = zabaputil_cl_util_chart=>read(
                        data   = lt_revenue
                        config = VALUE #( category = `QUARTER`
                                          t_series = VALUE #( ( field = `ACME` label = `ACME GmbH` color = `#00ff00` )
                                                              ( field = `EXAMPLE` label = `Example AG` ) )
                                          t_color  = VALUE #( ( `#111111` ) ( `#222222` ) ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = `ACME GmbH`
                                        act = ls_data-t_series[ 1 ]-label ).
    cl_abap_unit_assert=>assert_equals( exp = `#00FF00`
                                        act = ls_data-t_series[ 1 ]-color ).
    " the second series takes the second colour of the caller's palette
    cl_abap_unit_assert=>assert_equals( exp = `#222222`
                                        act = ls_data-t_series[ 2 ]-color ).

  ENDMETHOD.

  METHOD read_row_numbers.

    DATA(lt_revenue) = VALUE ty_t_revenue( ( acme = 1 ) ( acme = 2 ) ( acme = 3 ) ).
    DATA(ls_data) = zabaputil_cl_util_chart=>read( data   = lt_revenue
                                                   config = VALUE #( t_series = VALUE #( ( field = `ACME` ) ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `1` ) ( `2` ) ( `3` ) )
                                        act = ls_data-t_category ).

  ENDMETHOD.

  METHOD read_empty.

    DATA lt_revenue TYPE ty_t_revenue.

    DATA(ls_data) = zabaputil_cl_util_chart=>read( data   = lt_revenue
                                                   config = VALUE #( category = `QUARTER`
                                                                     t_series = VALUE #( ( field = `ACME` ) ) ) ).
    cl_abap_unit_assert=>assert_initial( ls_data-t_category ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( ls_data-t_series ) ).
    cl_abap_unit_assert=>assert_initial( ls_data-t_series[ 1 ]-t_value ).

  ENDMETHOD.

  METHOD read_hashed.

    DATA lt_revenue TYPE HASHED TABLE OF ty_s_revenue WITH UNIQUE KEY quarter.

    INSERT VALUE #( quarter = `Q1` acme = 5 ) INTO TABLE lt_revenue.
    DATA(ls_data) = zabaputil_cl_util_chart=>read( data   = lt_revenue
                                                   config = VALUE #( category = `QUARTER`
                                                                     t_series = VALUE #( ( field = `ACME` ) ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE zabaputil_cl_util_chart=>ty_t_value( ( '5' ) )
                                        act = ls_data-t_series[ 1 ]-t_value ).

  ENDMETHOD.

  METHOD read_no_series.

    DATA(lt_revenue) = VALUE ty_t_revenue( ( quarter = `Q1` ) ).
    TRY.
        zabaputil_cl_util_chart=>read( data   = lt_revenue
                                       config = VALUE #( category = `QUARTER` ) ).
        cl_abap_unit_assert=>fail( `no exception` ).
      CATCH zabaputil_cx_util_chart_error INTO DATA(lx_error).
        cl_abap_unit_assert=>assert_char_cp( exp = `Chart: no series*`
                                             act = lx_error->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD read_unknown_component.

    DATA(lt_revenue) = VALUE ty_t_revenue( ( quarter = `Q1` ) ).
    TRY.
        zabaputil_cl_util_chart=>read( data   = lt_revenue
                                       config = VALUE #( category = `MONTH`
                                                         t_series = VALUE #( ( field = `ACME` ) ) ) ).
        cl_abap_unit_assert=>fail( `no exception` ).
      CATCH zabaputil_cx_util_chart_error INTO DATA(lx_error).
        cl_abap_unit_assert=>assert_char_cp( exp = `*no component MONTH*`
                                             act = lx_error->get_text( ) ).
    ENDTRY.
    TRY.
        zabaputil_cl_util_chart=>read( data   = lt_revenue
                                       config = VALUE #( category = `QUARTER`
                                                         t_series = VALUE #( ( field = `PROFIT` ) ) ) ).
        cl_abap_unit_assert=>fail( `no exception` ).
      CATCH zabaputil_cx_util_chart_error INTO lx_error.
        cl_abap_unit_assert=>assert_char_cp( exp = `*no component PROFIT*`
                                             act = lx_error->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD read_no_number.

    DATA(lt_revenue) = VALUE ty_t_revenue( ( quarter = `Q1` text = `12` ) ( quarter = `Q2` text = `n/a` ) ).
    TRY.
        zabaputil_cl_util_chart=>read( data   = lt_revenue
                                       config = VALUE #( category = `QUARTER`
                                                         t_series = VALUE #( ( field = `TEXT` ) ) ) ).
        cl_abap_unit_assert=>fail( `no exception` ).
      CATCH zabaputil_cx_util_chart_error INTO DATA(lx_error).
        cl_abap_unit_assert=>assert_char_cp( exp = `*TEXT in row 2 is no number: n/a*`
                                             act = lx_error->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD canvas_records.

    DATA lo_double TYPE REF TO ltd_canvas.
    DATA lo_canvas TYPE REF TO zabaputil_if_util_chart_draw.

    lo_double = NEW #( ).
    lo_canvas = lo_double.
    lo_canvas->begin( width       = 100
                      height      = 50
                      title       = `T`
                      description = `D` ).
    lo_canvas->line( x1    = 0
                     y1    = 1
                     x2    = 2
                     y2    = 3
                     style = VALUE #( stroke = `#000000` ) ).
    lo_canvas->rect( x      = 1
                     y      = 2
                     width  = 3
                     height = 4
                     style  = VALUE #( fill = `#FFFFFF` ) ).
    lo_canvas->path( segments = VALUE #( ( command = zabaputil_if_util_chart_draw=>command-move x = 1 y = 1 )
                                         ( command = zabaputil_if_util_chart_draw=>command-line x = 2 y = 2 )
                                         ( command = zabaputil_if_util_chart_draw=>command-close ) )
                     style    = VALUE #( fill = `#FF0000` ) ).
    lo_canvas->text( x     = 5
                     y     = 6
                     val   = `abc`
                     style = VALUE #( fill   = `#000000`
                                      anchor = zabaputil_if_util_chart_draw=>anchor-end ) ).
    lo_canvas->end( ).

    cl_abap_unit_assert=>assert_equals( exp = 6
                                        act = lines( lo_double->mt_call ) ).
    cl_abap_unit_assert=>assert_equals( exp = `path M 1 1 L 2 2 Z fill #FF0000`
                                        act = lo_double->mt_call[ 4 ] ).
    cl_abap_unit_assert=>assert_equals( exp = `text 5 6 abc fill #000000 end`
                                        act = lo_double->mt_call[ 5 ] ).

  ENDMETHOD.

ENDCLASS.
