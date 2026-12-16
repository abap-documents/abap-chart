"! <p class="shorttext synchronized">chart - SVG writer</p>
"! Writes what is drawn as an SVG file - only the elements and attributes
"! zabaputil_cl_util_pdf_svg of abap-pdf reads, so that a chart can be
"! placed in a PDF as it is (AGENTS.md, "The SVG subset").
"!
"!   DATA(lo_svg) = NEW zabaputil_cl_util_chart_svg( ).
"!   zabaputil_cl_util_chart=>draw( data   = lt_data
"!                                  config = ls_config
"!                                  canvas = lo_svg ).
"!   DATA(lv_svg) = lo_svg->result( ).
CLASS zabaputil_cl_util_chart_svg DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    INTERFACES zabaputil_if_util_chart_draw.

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
        !style        TYPE zabaputil_if_util_chart_draw=>ty_s_style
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


CLASS zabaputil_cl_util_chart_svg IMPLEMENTATION.

  METHOD result.

    result = concat_lines_of( table = mt_line
                              sep   = |\n| ) && |\n|.

  ENDMETHOD.

  METHOD number.

    DATA lv_hundredths TYPE p LENGTH 16 DECIMALS 0.

    " in hundredths, rounded half away from zero by the assignment
    lv_hundredths = abs( val ) * 100.
    DATA(lv_digits) = |{ lv_hundredths }|.
    IF lv_hundredths = 0.
      result = `0`.
      RETURN.
    ENDIF.
    WHILE strlen( lv_digits ) < 3.
      lv_digits = `0` && lv_digits.
    ENDWHILE.
    DATA(lv_length) = strlen( lv_digits ).
    DATA(lv_whole) = substring( val = lv_digits
                                len = lv_length - 2 ).
    DATA(lv_part) = substring( val = lv_digits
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
      lv_char = SWITCH #( sy-index
                          WHEN 1 THEN |\r|
                          WHEN 2 THEN |\n|
                          ELSE |\t| ).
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

    IF filled = abap_true.
      result = | fill="{ color( style-fill ) }"|.
    ENDIF.
    IF style-stroke IS NOT INITIAL.
      result = |{ result } stroke="{ color( style-stroke ) }" stroke-width="{
               number( COND #( WHEN style-stroke_width > 0 THEN style-stroke_width ELSE 1 ) ) }"|.
    ENDIF.

  ENDMETHOD.

  METHOD zabaputil_if_util_chart_draw~begin.

    CLEAR mt_line.
    DATA(lv_width) = number( width ).
    DATA(lv_height) = number( height ).
    INSERT |<svg xmlns="http://www.w3.org/2000/svg" width="{ lv_width }" height="{ lv_height
           }" viewBox="0 0 { lv_width } { lv_height }" role="img" font-family="{ font_family }">|
           INTO TABLE mt_line.
    INSERT |<title>{ escape( title ) }</title>| INTO TABLE mt_line.
    INSERT |<desc>{ escape( description ) }</desc>| INTO TABLE mt_line.

  ENDMETHOD.

  METHOD zabaputil_if_util_chart_draw~line.

    INSERT |<line x1="{ number( x1 ) }" y1="{ number( y1 ) }" x2="{ number( x2 ) }" y2="{ number( y2 )
           }"{ paint( style  = style
                      filled = abap_false ) }/>| INTO TABLE mt_line.

  ENDMETHOD.

  METHOD zabaputil_if_util_chart_draw~rect.

    INSERT |<rect x="{ number( x ) }" y="{ number( y ) }" width="{ number( width ) }" height="{ number( height )
           }"{ paint( style ) }/>| INTO TABLE mt_line.

  ENDMETHOD.

  METHOD zabaputil_if_util_chart_draw~path.

    DATA lt_part TYPE string_table.

    LOOP AT segments INTO DATA(ls_segment).
      CASE ls_segment-command.
        WHEN zabaputil_if_util_chart_draw=>command-move OR zabaputil_if_util_chart_draw=>command-line.
          INSERT |{ ls_segment-command } { number( ls_segment-x ) } { number( ls_segment-y ) }| INTO TABLE lt_part.
        WHEN zabaputil_if_util_chart_draw=>command-arc.
          DATA(lv_radius) = number( ls_segment-radius ).
          INSERT |A { lv_radius } { lv_radius } 0 { COND #( WHEN ls_segment-large = abap_true THEN `1` ELSE `0` )
                 } { COND #( WHEN ls_segment-sweep = abap_true THEN `1` ELSE `0` )
                 } { number( ls_segment-x ) } { number( ls_segment-y ) }| INTO TABLE lt_part.
        WHEN zabaputil_if_util_chart_draw=>command-close.
          INSERT `Z` INTO TABLE lt_part.
      ENDCASE.
    ENDLOOP.
    INSERT |<path d="{ concat_lines_of( table = lt_part
                                        sep   = ` ` ) }"{ paint( style ) }/>| INTO TABLE mt_line.

  ENDMETHOD.

  METHOD zabaputil_if_util_chart_draw~text.

    DATA(lv_attrs) = |x="{ number( x ) }" y="{ number( y ) }" font-size="{ number( style-font_size ) }"|.
    IF style-bold = abap_true.
      lv_attrs = |{ lv_attrs } font-weight="bold"|.
    ENDIF.
    IF style-anchor = zabaputil_if_util_chart_draw=>anchor-middle OR style-anchor = zabaputil_if_util_chart_draw=>anchor-end.
      lv_attrs = |{ lv_attrs } text-anchor="{ style-anchor }"|.
    ENDIF.
    INSERT |<text { lv_attrs } fill="{ color( style-fill ) }">{ escape( val ) }</text>| INTO TABLE mt_line.

  ENDMETHOD.

  METHOD zabaputil_if_util_chart_draw~end.

    INSERT `</svg>` INTO TABLE mt_line.

  ENDMETHOD.

ENDCLASS.
