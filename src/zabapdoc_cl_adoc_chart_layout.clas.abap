"! <p class="shorttext synchronized">chart - layout</p>
"! The chart as boxes. A margin all round; the title on top, bold and
"! shortened to the width; the legend at the bottom; the title of the
"! left axis above it and that of the bottom axis below its labels - both
"! horizontal, no text is turned; the labels of the axes beside the plot.
"! The plot is what is left.
"!
"!   DATA(lo_layout) = zabapdoc_cl_adoc_chart_layout=>create( width  = 640
"!                                                             height = 400
"!                                                             font   = lo_font
"!                                                             title  = `Revenue` ).
"!   lo_layout->set_legend( lo_legend ).
"!   lo_layout->set_axes( left = lo_value bottom = lo_category ).
"!   DATA(ls_plot) = lo_layout->plot( ).
"!   lo_layout->draw( lo_canvas ).       " background, title, legend, axes
"!   " ... the marks of the chart in ls_plot
"!   lo_layout->draw_base( lo_canvas ).  " the line at zero
CLASS zabapdoc_cl_adoc_chart_layout DEFINITION
  PUBLIC
  FINAL
  CREATE PRIVATE.

  PUBLIC SECTION.

    "! The room between the edge of the picture and what is in it
    CONSTANTS margin TYPE f VALUE 12.

    "! The font size of the title
    CONSTANTS title_size TYPE f VALUE 16.

    "! The font size of the axis titles
    CONSTANTS axis_title_size TYPE f VALUE 12.

    "! The room below the title and above the legend
    CONSTANTS gap TYPE f VALUE 10.

    "! The room between an axis title and the plot or the labels
    CONSTANTS title_gap TYPE f VALUE 6.

    "! A layout
    "! @parameter width  | the width of the picture
    "! @parameter height | the height of the picture
    "! @parameter font   | the text metrics
    "! @parameter title  | the title; empty for none
    CLASS-METHODS create
      IMPORTING
        width         TYPE f
        height        TYPE f
        font          TYPE REF TO zabapdoc_if_adoc_chart_font
        title         TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO zabapdoc_cl_adoc_chart_layout.

    "! The legend below the plot; not bound for none
    METHODS set_legend
      IMPORTING
        legend TYPE REF TO zabapdoc_cl_adoc_chart_legend.

    "! The axes of a chart with a plot
    "! @parameter left         | the axis on the left
    "! @parameter bottom       | the axis at the bottom
    "! @parameter left_title   | the title of the left axis, above it
    "! @parameter bottom_title | the title of the bottom axis, below it
    METHODS set_axes
      IMPORTING
        !left        TYPE REF TO zabapdoc_cl_adoc_chart_axis
        bottom       TYPE REF TO zabapdoc_cl_adoc_chart_axis
        left_title   TYPE string OPTIONAL
        bottom_title TYPE string OPTIONAL.

    "! The box of the plot: fits the axes to it and places them there
    METHODS plot
      RETURNING
        VALUE(result) TYPE zabapdoc_if_adoc_chart_draw=>ty_s_box.

    "! The box left between title and legend, within the margins - for a
    "! chart without axes
    METHODS area
      RETURNING
        VALUE(result) TYPE zabapdoc_if_adoc_chart_draw=>ty_s_box.

    "! The box of the legend; its height 0 without one
    METHODS legend_box
      RETURNING
        VALUE(result) TYPE zabapdoc_if_adoc_chart_draw=>ty_s_box.

    "! The title as it is written: shortened to the width
    METHODS title
      RETURNING
        VALUE(result) TYPE string.

    "! What comes before the marks: the background, the title, the legend,
    "! the axis titles, the grid lines and the labels of the axes
    METHODS draw
      IMPORTING
        canvas TYPE REF TO zabapdoc_if_adoc_chart_draw.

    "! What comes after the marks: the lines of the axes at zero
    METHODS draw_base
      IMPORTING
        canvas TYPE REF TO zabapdoc_if_adoc_chart_draw.

  PROTECTED SECTION.

  PRIVATE SECTION.

    DATA mv_width        TYPE f.
    DATA mv_height       TYPE f.
    DATA mo_font         TYPE REF TO zabapdoc_if_adoc_chart_font.
    DATA mv_title        TYPE string.
    DATA mo_legend       TYPE REF TO zabapdoc_cl_adoc_chart_legend.
    DATA mo_left         TYPE REF TO zabapdoc_cl_adoc_chart_axis.
    DATA mo_bottom       TYPE REF TO zabapdoc_cl_adoc_chart_axis.
    DATA mv_left_title   TYPE string.
    DATA mv_bottom_title TYPE string.
    DATA ms_plot         TYPE zabapdoc_if_adoc_chart_draw=>ty_s_box.

    "! Where the title of the left axis has its baseline
    DATA mv_left_title_y   TYPE f.
    "! Where the title of the bottom axis has its baseline
    DATA mv_bottom_title_y TYPE f.

    "! The top of what follows the title
    METHODS top
      RETURNING
        VALUE(result) TYPE f.

    "! The bottom of what stands above the legend
    METHODS bottom
      RETURNING
        VALUE(result) TYPE f.

    "! The plot for the axes as they are fitted now
    METHODS box
      RETURNING
        VALUE(result) TYPE zabapdoc_if_adoc_chart_draw=>ty_s_box.

    METHODS axis_line
      RETURNING
        VALUE(result) TYPE f.

ENDCLASS.


CLASS zabapdoc_cl_adoc_chart_layout IMPLEMENTATION.

  METHOD create.

    result = NEW #( ).
    result->mv_width = width.
    result->mv_height = height.
    result->mo_font = font.
    IF title IS NOT INITIAL.
      result->mv_title = zabapdoc_cl_adoc_chart_text=>fit( font  = font
                                                           val   = title
                                                           width = width - 2 * margin
                                                           size  = title_size
                                                           bold  = abap_true ).
    ENDIF.

  ENDMETHOD.

  METHOD set_legend.

    mo_legend = legend.
    IF mo_legend IS BOUND.
      " at most half of the room below the title, so that the plot keeps the
      " other half
      mo_legend->fit( width  = mv_width - 2 * margin
                      height = nmax( val1 = 1
                                     val2 = ( mv_height - margin - gap - top( ) ) / 2 ) ).
    ENDIF.

  ENDMETHOD.

  METHOD set_axes.

    mo_left = left.
    mo_bottom = bottom.
    mv_left_title = zabapdoc_cl_adoc_chart_text=>fit( font  = mo_font
                                                      val   = left_title
                                                      width = mv_width - 2 * margin
                                                      size  = axis_title_size
                                                      bold  = abap_true ).
    mv_bottom_title = zabapdoc_cl_adoc_chart_text=>fit( font  = mo_font
                                                        val   = bottom_title
                                                        width = mv_width - 2 * margin
                                                        size  = axis_title_size
                                                        bold  = abap_true ).

  ENDMETHOD.

  METHOD title.

    result = mv_title.

  ENDMETHOD.

  METHOD axis_line.

    result = mo_font->height( axis_title_size ).

  ENDMETHOD.

  METHOD top.

    result = margin.
    IF mv_title IS NOT INITIAL.
      result = result + mo_font->height( title_size ) + gap.
    ENDIF.

  ENDMETHOD.

  METHOD bottom.

    result = mv_height - margin.
    IF mo_legend IS BOUND AND mo_legend->height( ) > 0.
      result = result - mo_legend->height( ) - gap.
    ENDIF.

  ENDMETHOD.

  METHOD legend_box.

    IF mo_legend IS NOT BOUND.
      result = VALUE #( x = margin y = mv_height - margin width = mv_width - 2 * margin ).
      RETURN.
    ENDIF.
    result = VALUE #( x      = margin
                      y      = mv_height - margin - mo_legend->height( )
                      width  = mv_width - 2 * margin
                      height = mo_legend->height( ) ).

  ENDMETHOD.

  METHOD area.

    result = VALUE #( x      = margin
                      y      = top( )
                      width  = nmax( val1 = 1
                                     val2 = mv_width - 2 * margin )
                      height = nmax( val1 = 1
                                     val2 = bottom( ) - top( ) ) ).

  ENDMETHOD.

  METHOD box.

    DATA(lv_top) = top( ).
    DATA(lv_bottom) = bottom( ).

    IF mv_left_title IS NOT INITIAL.
      mv_left_title_y = lv_top + axis_title_size * zabapdoc_cl_adoc_chart_text=>cap_height.
      lv_top = lv_top + axis_line( ) + title_gap.
    ENDIF.
    IF mv_bottom_title IS NOT INITIAL.
      lv_bottom = lv_bottom - axis_line( ).
      mv_bottom_title_y = lv_bottom + axis_title_size * zabapdoc_cl_adoc_chart_text=>cap_height.
      lv_bottom = lv_bottom - title_gap.
    ENDIF.

    " the labels of the axes beside the plot, and what they reach beyond it
    DATA(lv_x) = margin + nmax( val1 = mo_left->room( )
                                val2 = mo_bottom->overhang_start( ) ).
    DATA(lv_right) = mv_width - margin - mo_bottom->overhang_end( ).
    DATA(lv_y) = lv_top + mo_left->overhang_start( ).
    lv_bottom = lv_bottom - nmax( val1 = mo_bottom->room( )
                                  val2 = mo_left->overhang_end( ) ).

    result = VALUE #( x      = lv_x
                      y      = lv_y
                      width  = nmax( val1 = 1
                                     val2 = lv_right - lv_x )
                      height = nmax( val1 = 1
                                     val2 = lv_bottom - lv_y ) ).

  ENDMETHOD.

  METHOD plot.

    " a first guess, then three rounds - the room of one axis changes the
    " length of the other - and once more to the final plot
    ms_plot = area( ).
    DO 3 TIMES.
      mo_left->fit( ms_plot-height ).
      mo_bottom->fit( ms_plot-width ).
      ms_plot = box( ).
    ENDDO.
    mo_left->fit( ms_plot-height ).
    mo_bottom->fit( ms_plot-width ).
    mo_left->place( ms_plot ).
    mo_bottom->place( ms_plot ).
    result = ms_plot.

  ENDMETHOD.

  METHOD draw.

    canvas->rect( x      = 0
                  y      = 0
                  width  = mv_width
                  height = mv_height
                  style  = VALUE #( fill = zabapdoc_cl_adoc_chart_color=>ink-background ) ).

    IF mv_title IS NOT INITIAL.
      canvas->text( x     = mv_width / 2
                    y     = margin + title_size * zabapdoc_cl_adoc_chart_text=>cap_height
                    val   = mv_title
                    style = VALUE #( fill      = zabapdoc_cl_adoc_chart_color=>ink-title
                                     font_size = title_size
                                     bold      = abap_true
                                     anchor    = zabapdoc_if_adoc_chart_draw=>anchor-middle ) ).
    ENDIF.

    IF mo_legend IS BOUND.
      mo_legend->draw( canvas = canvas
                       box    = legend_box( ) ).
    ENDIF.

    IF mo_left IS NOT BOUND.
      RETURN.
    ENDIF.

    DATA(ls_title) = VALUE zabapdoc_if_adoc_chart_draw=>ty_s_style( fill      = zabapdoc_cl_adoc_chart_color=>ink-text
                                                                    font_size = axis_title_size
                                                                    bold      = abap_true ).
    IF mv_left_title IS NOT INITIAL.
      canvas->text( x     = margin
                    y     = mv_left_title_y
                    val   = mv_left_title
                    style = ls_title ).
    ENDIF.
    IF mv_bottom_title IS NOT INITIAL.
      ls_title-anchor = zabapdoc_if_adoc_chart_draw=>anchor-middle.
      " centred under the plot, as far as the picture allows
      DATA(lv_half) = mo_font->width( val  = mv_bottom_title
                                      size = axis_title_size
                                      bold = abap_true ) / 2.
      DATA(lv_center) = nmin( val1 = mv_width - margin - lv_half
                              val2 = nmax( val1 = margin + lv_half
                                           val2 = ms_plot-x + ms_plot-width / 2 ) ).
      canvas->text( x     = lv_center
                    y     = mv_bottom_title_y
                    val   = mv_bottom_title
                    style = ls_title ).
    ENDIF.

    mo_left->draw( canvas ).
    mo_bottom->draw( canvas ).

  ENDMETHOD.

  METHOD draw_base.

    IF mo_left IS NOT BOUND.
      RETURN.
    ENDIF.
    mo_left->draw_base( canvas ).
    mo_bottom->draw_base( canvas ).

  ENDMETHOD.

ENDCLASS.
