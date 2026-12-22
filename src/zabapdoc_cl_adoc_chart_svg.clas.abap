"! <p class="shorttext synchronized">chart - SVG writer</p>
"! Writes what is drawn as an SVG file - only the elements and attributes
"! zabapdoc_cl_adoc_pdf_svg of abap-pdf reads, so that a chart can be
"! placed in a PDF as it is (AGENTS.md, "The SVG subset").
"!
"!   DATA(lo_svg) = NEW zabapdoc_cl_adoc_chart_svg( ).
"!   zabapdoc_cl_adoc_chart=>draw( data   = lt_data
"!                                  config = ls_config
"!                                  canvas = lo_svg ).
"!   DATA(lv_svg) = lo_svg->result( ).
CLASS zabapdoc_cl_adoc_chart_svg DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    INTERFACES zabapdoc_if_adoc_chart_draw.

    "! The font family the texts name. abap-pdf draws them in Helvetica
    "! whatever they name; a browser takes the first family it has
    CONSTANTS font_family TYPE string VALUE `Helvetica, Arial, sans-serif`.

    "! The SVG file: one element per line, a line feed at the end
    METHODS result
      RETURNING
        VALUE(result) TYPE string.

    "! A number as SVG has it here: at most 2 decimals, rounded half away
    "! from zero, a dot, no trailing zeros, a minus sign in front, no
    "! exponent - 12, -0.5, 1234.57
    CLASS-METHODS number
      IMPORTING
        val           TYPE f
      RETURNING
        VALUE(result) TYPE string.

    "! A text as the content of an element: &amp;, &lt;, &gt;, &quot; and
    "! &apos; - the entities abap-pdf decodes; a line break or a tab
    "! becomes a blank
    CLASS-METHODS escape
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE string.

  PROTECTED SECTION.

  PRIVATE SECTION.

    DATA mt_line TYPE string_table.

    "! The attributes fill, stroke and stroke-width of a shape
    CLASS-METHODS paint
      IMPORTING
        !style        TYPE zabapdoc_if_adoc_chart_draw=>ty_s_style
        filled        TYPE abap_bool DEFAULT abap_true
      RETURNING
        VALUE(result) TYPE string.

    "! A colour as written: #RRGGBB in upper case, none for empty
    CLASS-METHODS color
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE string.

ENDCLASS.


CLASS zabapdoc_cl_adoc_chart_svg IMPLEMENTATION.

  METHOD result.

    result = concat_lines_of( table = mt_line
                              sep   = |\n| ) && |\n|.

  ENDMETHOD.

  METHOD number.

    DATA lv_hundredths TYPE p LENGTH 16 DECIMALS 0.
    DATA lv_digits TYPE string.
    DATA lv_length TYPE i.
    DATA lv_whole TYPE string.
    DATA lv_part TYPE string.

    " in hundredths, rounded half away from zero by the assignment
    lv_hundredths = abs( val ) * 100.
    lv_digits = |{ lv_hundredths }|.
    IF lv_hundredths = 0.
      result = `0`.
      RETURN.
    ENDIF.
    WHILE strlen( lv_digits ) < 3.
      lv_digits = `0` && lv_digits.
    ENDWHILE.
    lv_length = strlen( lv_digits ).
    lv_whole = substring( val = lv_digits
                                len = lv_length - 2 ).
    lv_part = substring( val = lv_digits
                               off = lv_length - 2 ).
    IF lv_part = `00`.
      result = lv_whole.
    ELSEIF substring( val = lv_part
                      off = 1 ) = `0`.
      result = |{ lv_whole }.{ substring( val = lv_part
                                          len = 1 ) }|.
    ELSE.
      result = |{ lv_whole }.{ lv_part }|.
    ENDIF.
    IF val < 0.
      result = `-` && result.
    ENDIF.

  ENDMETHOD.

  METHOD escape.

    DATA lv_char TYPE string.
      DATA temp36 TYPE string.

    result = replace( val  = val
                      sub  = `&`
                      with = `&amp;`
                      occ  = 0 ).
    result = replace( val  = result
                      sub  = `<`
                      with = `&lt;`
                      occ  = 0 ).
    result = replace( val  = result
                      sub  = `>`
                      with = `&gt;`
                      occ  = 0 ).
    result = replace( val  = result
                      sub  = `"`
                      with = `&quot;`
                      occ  = 0 ).
    result = replace( val  = result
                      sub  = `'`
                      with = `&apos;`
                      occ  = 0 ).
    " the control characters a text of a program has: CR, LF and tab
    DO 3 TIMES.
      CASE sy-index.
        WHEN 1.
          temp36 = |\r|.
        WHEN 2.
          temp36 = |\n|.
        WHEN OTHERS.
          temp36 = |\t|.
      ENDCASE.
      lv_char = temp36.
      result = replace( val  = result
                        sub  = lv_char
                        with = ` `
                        occ  = 0 ).
    ENDDO.

  ENDMETHOD.

  METHOD color.

    IF val IS INITIAL.
      result = `none`.
    ELSE.
      result = to_upper( val ).
    ENDIF.

  ENDMETHOD.

  METHOD paint.
      DATA temp37 TYPE f.

    IF filled = abap_true.
      result = | fill="{ color( style-fill ) }"|.
    ENDIF.
    IF style-stroke IS NOT INITIAL.
      IF style-stroke_width > 0.
        temp37 = style-stroke_width.
      ELSE.
        temp37 = 1.
      ENDIF.
      result = |{ result } stroke="{ color( style-stroke ) }" stroke-width="{
               number( temp37 ) }"|.
    ENDIF.

  ENDMETHOD.

  METHOD zabapdoc_if_adoc_chart_draw~begin.
    DATA lv_width TYPE string.
    DATA lv_height TYPE string.
    DATA temp38 LIKE LINE OF mt_line.
    DATA temp39 LIKE LINE OF mt_line.
    DATA temp40 LIKE LINE OF mt_line.

    CLEAR mt_line.
    lv_width = number( width ).
    lv_height = number( height ).
    temp38 = |<svg xmlns="http://www.w3.org/2000/svg" width="{ lv_width }" height="{ lv_height
}" viewBox="0 0 { lv_width } { lv_height }" role="img" font-family="{ font_family }">|.
    INSERT temp38
           INTO TABLE mt_line.
    temp39 = |<title>{ escape( title ) }</title>|.
    INSERT temp39 INTO TABLE mt_line.
    temp40 = |<desc>{ escape( description ) }</desc>|.
    INSERT temp40 INTO TABLE mt_line.

  ENDMETHOD.

  METHOD zabapdoc_if_adoc_chart_draw~line.

    DATA temp41 LIKE LINE OF mt_line.
    temp41 = |<line x1="{ number( x1 ) }" y1="{ number( y1 ) }" x2="{ number( x2 ) }" y2="{ number( y2 )
}"{ paint( style = style
filled = abap_false ) }/>|.
    INSERT temp41 INTO TABLE mt_line.

  ENDMETHOD.

  METHOD zabapdoc_if_adoc_chart_draw~rect.

    DATA temp42 LIKE LINE OF mt_line.
    temp42 = |<rect x="{ number( x ) }" y="{ number( y ) }" width="{ number( width ) }" height="{ number( height )
}"{ paint( style ) }/>|.
    INSERT temp42 INTO TABLE mt_line.

  ENDMETHOD.

  METHOD zabapdoc_if_adoc_chart_draw~path.

    DATA lt_part TYPE string_table.

    DATA ls_segment LIKE LINE OF segments.
          DATA temp43 LIKE LINE OF lt_part.
          DATA lv_radius TYPE string.
          DATA temp44 TYPE string.
          DATA temp6 TYPE string.
          DATA temp1 LIKE LINE OF lt_part.
    DATA temp45 LIKE LINE OF mt_line.
    LOOP AT segments INTO ls_segment.
      CASE ls_segment-command.
        WHEN zabapdoc_if_adoc_chart_draw=>command-move OR zabapdoc_if_adoc_chart_draw=>command-line.
          temp43 = |{ ls_segment-command } { number( ls_segment-x ) } { number( ls_segment-y ) }|.
          INSERT temp43 INTO TABLE lt_part.
        WHEN zabapdoc_if_adoc_chart_draw=>command-arc.
          lv_radius = number( ls_segment-radius ).
          IF ls_segment-large = abap_true.
            temp44 = `1`.
          ELSE.
            temp44 = `0`.
          ENDIF.
          IF ls_segment-sweep = abap_true.
            temp6 = `1`.
          ELSE.
            temp6 = `0`.
          ENDIF.
          temp1 = |A { lv_radius } { lv_radius } 0 { temp44
} { temp6
} { number( ls_segment-x ) } { number( ls_segment-y ) }|.
          INSERT temp1 INTO TABLE lt_part.
        WHEN zabapdoc_if_adoc_chart_draw=>command-close.
          INSERT `Z` INTO TABLE lt_part.
      ENDCASE.
    ENDLOOP.
    temp45 = |<path d="{ concat_lines_of( table = lt_part
sep = ` ` ) }"{ paint( style ) }/>|.
    INSERT temp45 INTO TABLE mt_line.

  ENDMETHOD.

  METHOD zabapdoc_if_adoc_chart_draw~text.

    DATA lv_attrs TYPE string.
    DATA temp46 LIKE LINE OF mt_line.
    lv_attrs = |x="{ number( x ) }" y="{ number( y ) }" font-size="{ number( style-font_size ) }"|.
    IF style-bold = abap_true.
      lv_attrs = |{ lv_attrs } font-weight="bold"|.
    ENDIF.
    IF style-anchor = zabapdoc_if_adoc_chart_draw=>anchor-middle OR style-anchor = zabapdoc_if_adoc_chart_draw=>anchor-end.
      lv_attrs = |{ lv_attrs } text-anchor="{ style-anchor }"|.
    ENDIF.
    temp46 = |<text { lv_attrs } fill="{ color( style-fill ) }">{ escape( val ) }</text>|.
    INSERT temp46 INTO TABLE mt_line.

  ENDMETHOD.

  METHOD zabapdoc_if_adoc_chart_draw~end.

    INSERT `</svg>` INTO TABLE mt_line.

  ENDMETHOD.

ENDCLASS.
