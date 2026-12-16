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
    METHODS product FOR TESTING.
    METHODS canvas_records FOR TESTING.

ENDCLASS.


CLASS ltcl_chart IMPLEMENTATION.

  METHOD product.

    cl_abap_unit_assert=>assert_equals( exp = `abap-chart`
                                        act = zabaputil_cl_util_chart=>product ).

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
