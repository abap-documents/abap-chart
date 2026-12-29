"! <p class="shorttext synchronized">chart - legend</p>
"! The legend of a chart: an entry per series (per category of a pie),
"! a swatch in its colour and its label, side by side and wrapped into
"! rows by the width at hand, each row centred. A label too long for a
"! row of its own is shortened with .... The entry of a line is a short
"! line with the marker of its series; that of a scatter chart the
"! marker alone.
CLASS zabapdoc_cl_adoc_chart_legend DEFINITION
  PUBLIC
  FINAL
  CREATE PRIVATE.

  PUBLIC SECTION.

    "! The font size of the labels
    CONSTANTS label_size TYPE f VALUE 12.

    "! The width and height of a swatch
    CONSTANTS swatch TYPE f VALUE 10.

    "! The room between a swatch and its label
    CONSTANTS spacing TYPE f VALUE 6.

    "! The room between two entries of a row
    CONSTANTS gap TYPE f VALUE 18.

    "! The width of the line of an entry with a marker
    CONSTANTS line_swatch TYPE f VALUE 20.

    TYPES:
      "! An entry
      BEGIN OF ty_s_entry,
        label  TYPE string,
        "! #RRGGBB
        color  TYPE string,
        "! a line with the marker of this series (zabapdoc_cl_adoc_chart_line);
        "! 0 for a square
        marker TYPE i,
        "! the marker alone, without the line - points of a scatter chart
        points TYPE abap_bool,
      END OF ty_s_entry.
    TYPES ty_t_entry TYPE STANDARD TABLE OF ty_s_entry WITH DEFAULT KEY.

    TYPES:
      "! An entry as it is placed
      BEGIN OF ty_s_placed,
        "! the entry, from 1; 0 for the number of entries left out
        index TYPE i,
        "! the row, from 1
        row   TYPE i,
        "! where the swatch starts, from the left of the row
        x     TYPE f,
        "! the label, shortened where needed
        label TYPE string,
        "! swatch, spacing and label
        width TYPE f,
      END OF ty_s_placed.
    TYPES ty_t_placed TYPE STANDARD TABLE OF ty_s_placed WITH DEFAULT KEY.

    "! A legend
    "! @parameter entries | the entries, in their order
    "! @parameter font    | the text metrics
    CLASS-METHODS create
      IMPORTING
        entries       TYPE ty_t_entry
        font          TYPE REF TO zabapdoc_if_adoc_chart_font
      RETURNING
        VALUE(result) TYPE REF TO zabapdoc_cl_adoc_chart_legend.

    "! Places the entries in rows of a width. Entries beyond the height are
    "! counted at the end of the last row: +12
    "! @parameter width  | the width of a row
    "! @parameter height | the height the rows may take, a row at least; 0: any
    METHODS fit
      IMPORTING
        width  TYPE f
        height TYPE f DEFAULT 0.

    "! The height the rows take; 0 without entries
    METHODS height
      RETURNING
        VALUE(result) TYPE f.

    "! The entries as fit( ) placed them
    METHODS placed
      RETURNING
        VALUE(result) TYPE ty_t_placed.

    "! Draws the legend into a box: the rows from its top, each centred
    METHODS draw
      IMPORTING
        canvas TYPE REF TO zabapdoc_if_adoc_chart_draw
        box    TYPE zabapdoc_if_adoc_chart_draw=>ty_s_box.

  PROTECTED SECTION.

  PRIVATE SECTION.

    DATA mt_entry  TYPE ty_t_entry.
    DATA mo_font   TYPE REF TO zabapdoc_if_adoc_chart_font.
    DATA mt_placed TYPE ty_t_placed.

    "! Leaves out the entries behind a number of rows and writes how many
    "! they are at the end of the last one
    METHODS shorten
      IMPORTING
        width TYPE f
        !rows TYPE i.

    "! The width of the swatch of an entry
    CLASS-METHODS swatch_width
      IMPORTING
        entry         TYPE ty_s_entry
      RETURNING
        VALUE(result) TYPE f.

    "! The width of a row: from the first swatch to the end of the last
    "! label
    METHODS row_width
      IMPORTING
        !row          TYPE i
      RETURNING
        VALUE(result) TYPE f.

ENDCLASS.


CLASS zabapdoc_cl_adoc_chart_legend IMPLEMENTATION.

  METHOD create.

    CREATE OBJECT result.
    result->mt_entry = entries.
    result->mo_font = font.

  ENDMETHOD.

  METHOD fit.

    DATA lv_x   TYPE f.
    DATA lv_row TYPE i VALUE 1.
    DATA ls_entry LIKE LINE OF mt_entry.
      DATA temp28 TYPE ty_s_placed.
      DATA ls_placed LIKE temp28.
      DATA temp29 TYPE i.
      DATA lv_rows TYPE i.

    CLEAR mt_placed.
    LOOP AT mt_entry INTO ls_entry.
      CLEAR temp28.
      temp28-index = sy-tabix.
      temp28-label = zabapdoc_cl_adoc_chart_text=>fit( font = mo_font val = ls_entry-label width = width - swatch_width( ls_entry ) - spacing size = label_size ).
      ls_placed = temp28.
      ls_placed-width = swatch_width( ls_entry ) + spacing + mo_font->width( val  = ls_placed-label
                                                                             size = label_size ).
      " a new row when the entry does not fit behind the last one
      IF lv_x > 0 AND lv_x + gap + ls_placed-width > width.
        lv_row = lv_row + 1.
        lv_x = 0.
      ENDIF.
      IF lv_x > 0.
        lv_x = lv_x + gap.
      ENDIF.
      ls_placed-row = lv_row.
      ls_placed-x = lv_x.
      lv_x = lv_x + ls_placed-width.
      INSERT ls_placed INTO TABLE mt_placed.
    ENDLOOP.

    IF height > 0.
      temp29 = floor( height / mo_font->height( label_size ) ).
      lv_rows = nmax( val1 = 1
                            val2 = temp29 ).
      IF lv_row > lv_rows.
        shorten( width = width
                 rows  = lv_rows ).
      ENDIF.
    ENDIF.

  ENDMETHOD.

  METHOD shorten.

    DATA ls_rest TYPE ty_s_placed.
      DATA lv_left TYPE i.

    DELETE mt_placed WHERE row > rows.
    " the number of the others takes the place of as many entries of the last
    " row as it needs
    DO.
      lv_left = lines( mt_placed ).
      ls_rest-label = |+{ lines( mt_entry ) - lv_left }|.
      ls_rest-width = mo_font->width( val  = ls_rest-label
                                      size = label_size ).
      ls_rest-row = rows.
      ls_rest-x = row_width( rows ).
      IF ls_rest-x > 0.
        ls_rest-x = ls_rest-x + gap.
      ENDIF.
      IF ls_rest-x = 0 OR ls_rest-x + ls_rest-width <= width.
        EXIT.
      ENDIF.
      DELETE mt_placed INDEX lv_left.
    ENDDO.
    INSERT ls_rest INTO TABLE mt_placed.

  ENDMETHOD.

  METHOD swatch_width.

    DATA temp30 TYPE f.
    IF entry-marker > 0 AND entry-points = abap_false.
      temp30 = line_swatch.
    ELSE.
      temp30 = swatch.
    ENDIF.
    result = temp30.

  ENDMETHOD.

  METHOD height.
    FIELD-SYMBOLS <temp31> LIKE LINE OF mt_placed.
    DATA temp32 LIKE sy-tabix.

    IF mt_placed IS INITIAL.
      RETURN.
    ENDIF.
    temp32 = sy-tabix.
    READ TABLE mt_placed INDEX lines( mt_placed ) ASSIGNING <temp31>.
    sy-tabix = temp32.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    result = <temp31>-row * mo_font->height( label_size ).

  ENDMETHOD.

  METHOD placed.

    result = mt_placed.

  ENDMETHOD.

  METHOD row_width.

    DATA ls_placed LIKE LINE OF mt_placed.
    LOOP AT mt_placed INTO ls_placed WHERE row = row.
      result = ls_placed-x + ls_placed-width.
    ENDLOOP.

  ENDMETHOD.

  METHOD draw.

    DATA lv_line TYPE f.
    DATA temp33 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
    DATA ls_text LIKE temp33.
    DATA ls_placed LIKE LINE OF mt_placed.
      DATA lv_left TYPE zabapdoc_if_adoc_chart_draw=>ty_s_box-x.
      DATA lv_middle TYPE zabapdoc_if_adoc_chart_draw=>ty_s_box-y.
      DATA ls_entry LIKE LINE OF mt_entry.
      FIELD-SYMBOLS <temp5> LIKE LINE OF mt_entry.
      DATA temp6 LIKE sy-tabix.
        DATA temp34 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
        DATA temp35 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
        DATA temp36 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
        DATA temp37 TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style.
    lv_line = mo_font->height( label_size ).
    CLEAR temp33.
    temp33-fill = zabapdoc_cl_adoc_chart_color=>ink-text.
    temp33-font_size = label_size.
    ls_text = temp33.
    LOOP AT mt_placed INTO ls_placed.
      lv_left = box-x + ( box-width - row_width( ls_placed-row ) ) / 2 + ls_placed-x.
      lv_middle = box-y + ( ls_placed-row - 1 ) * lv_line + lv_line / 2.
      IF ls_placed-index = 0.
        canvas->text( x     = lv_left
                      y     = lv_middle + label_size * zabapdoc_cl_adoc_chart_text=>cap_height / 2
                      val   = ls_placed-label
                      style = ls_text ).
        CONTINUE.
      ENDIF.
      temp6 = sy-tabix.
      READ TABLE mt_entry INDEX ls_placed-index ASSIGNING <temp5>.
      sy-tabix = temp6.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      ls_entry = <temp5>.
      IF ls_entry-marker > 0 AND ls_entry-points = abap_true.
        CLEAR temp34.
        temp34-fill = ls_entry-color.
        temp34-stroke = zabapdoc_cl_adoc_chart_color=>ink-background.
        canvas->path( segments = zabapdoc_cl_adoc_chart_line=>marker( x      = lv_left + swatch / 2
                                                                      y      = lv_middle
                                                                      series = ls_entry-marker )
                      style    = temp34 ).
      ELSEIF ls_entry-marker > 0.
        CLEAR temp35.
        temp35-stroke = ls_entry-color.
        temp35-stroke_width = zabapdoc_cl_adoc_chart_line=>line_width.
        canvas->line( x1    = lv_left
                      y1    = lv_middle
                      x2    = lv_left + line_swatch
                      y2    = lv_middle
                      style = temp35 ).
        CLEAR temp36.
        temp36-fill = ls_entry-color.
        temp36-stroke = zabapdoc_cl_adoc_chart_color=>ink-background.
        canvas->path( segments = zabapdoc_cl_adoc_chart_line=>marker( x      = lv_left + line_swatch / 2
                                                                      y      = lv_middle
                                                                      series = ls_entry-marker )
                      style    = temp36 ).
      ELSE.
        CLEAR temp37.
        temp37-fill = ls_entry-color.
        canvas->rect( x      = lv_left
                      y      = lv_middle - swatch / 2
                      width  = swatch
                      height = swatch
                      style  = temp37 ).
      ENDIF.
      canvas->text( x     = lv_left + swatch_width( ls_entry ) + spacing
                    y     = lv_middle + label_size * zabapdoc_cl_adoc_chart_text=>cap_height / 2
                    val   = ls_placed-label
                    style = ls_text ).
    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
