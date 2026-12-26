"! <p class="shorttext synchronized">chart - colours</p>
"! The colours of a chart. The default palette takes the qualitative
"! schemes of the SRON technical note on colour schemes (AGENTS.md): its
"! first three colours ("high contrast") stay apart for the common forms
"! of colour blindness and in greyscale print - one dark, one light, one
"! in between; the five after them ("muted") stay apart for colour-blind
"! readers. A caller gives its own palette as a list of #RRGGBB.
CLASS zabapdoc_cl_adoc_chart_color DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    CONSTANTS:
      "! The colours of what is not data
      BEGIN OF ink,
        "! the background of the picture
        background TYPE string VALUE `#FFFFFF`,
        "! the title
        title      TYPE string VALUE `#222222`,
        "! labels, legend, axis titles
        text       TYPE string VALUE `#444444`,
        "! the line of an axis and of zero
        axis       TYPE string VALUE `#666666`,
        "! the grid lines
        grid       TYPE string VALUE `#DDDDDD`,
        "! a text on a dark fill
        light      TYPE string VALUE `#FFFFFF`,
        "! a text on a light fill
        dark       TYPE string VALUE `#222222`,
      END OF ink.

    "! The default palette
    CLASS-METHODS palette
      RETURNING
        VALUE(result) TYPE string_table.

    "! The colour of a series: its place in the palette, the palette
    "! repeated when there are more series than colours
    "! @parameter index   | the series, from 1
    "! @parameter palette | the caller's palette; empty: the default
    CLASS-METHODS series
      IMPORTING
        !index        TYPE i
        palette       TYPE string_table OPTIONAL
      RETURNING
        VALUE(result) TYPE string.

    "! The colour of a text on a fill: light or dark, whichever has the
    "! higher contrast (WCAG 2)
    "! @parameter fill | #RRGGBB
    CLASS-METHODS on
      IMPORTING
        fill          TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! A lighter colour: the colour mixed with white, without transparency
    "! - what an area is filled with
    "! @parameter val   | #RRGGBB
    "! @parameter share | how much white, 0 to 1
    CLASS-METHODS tint
      IMPORTING
        val           TYPE string
        share         TYPE f DEFAULT '0.6'
      RETURNING
        VALUE(result) TYPE string.

    "! The grey a colour prints as, 0 black to 255 white: 0.299 red,
    "! 0.587 green, 0.114 blue (ITU-R BT.601)
    "! @parameter val | #RRGGBB
    CLASS-METHODS grey
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE i.

    "! The relative luminance of a colour, 0 to 1 (WCAG 2)
    "! @parameter val | #RRGGBB
    CLASS-METHODS luminance
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE f.

  PROTECTED SECTION.

  PRIVATE SECTION.

    "! One of the three parts of #RRGGBB, 0 to 255
    CLASS-METHODS channel
      IMPORTING
        val           TYPE string
        !index        TYPE i
      RETURNING
        VALUE(result) TYPE i.

    "! The contrast of two luminances, 1 to 21
    CLASS-METHODS contrast
      IMPORTING
        one           TYPE f
        other         TYPE f
      RETURNING
        VALUE(result) TYPE f.

ENDCLASS.


CLASS zabapdoc_cl_adoc_chart_color IMPLEMENTATION.

  METHOD palette.

    DATA temp3 TYPE string_table.
    CLEAR temp3.
    INSERT `#004488` INTO TABLE temp3.
    INSERT `#DDAA33` INTO TABLE temp3.
    INSERT `#BB5566` INTO TABLE temp3.
    INSERT `#88CCEE` INTO TABLE temp3.
    INSERT `#117733` INTO TABLE temp3.
    INSERT `#882255` INTO TABLE temp3.
    INSERT `#999933` INTO TABLE temp3.
    INSERT `#AA4499` INTO TABLE temp3.
    result = temp3.

  ENDMETHOD.

  METHOD series.

    DATA lt_palette LIKE palette.
    FIELD-SYMBOLS <temp5> LIKE LINE OF lt_palette.
    DATA temp6 LIKE sy-tabix.
    lt_palette = palette.
    IF lt_palette IS INITIAL.
      lt_palette = palette( ).
    ENDIF.
    temp6 = sy-tabix.
    READ TABLE lt_palette INDEX ( nmax( val1 = 1 val2 = index ) - 1 ) MOD lines( lt_palette ) + 1 ASSIGNING <temp5>.
    sy-tabix = temp6.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    result = <temp5>.

  ENDMETHOD.

  METHOD channel.

    DATA lv_hex TYPE string.
    DATA lv_high TYPE i.
    DATA lv_low TYPE i.
    lv_hex = to_upper( val ).
    IF strlen( lv_hex ) < 7.
      RETURN.
    ENDIF.
    lv_high = find( val = `0123456789ABCDEF`
                          sub = substring( val = lv_hex
                                           off = index * 2 - 1
                                           len = 1 ) ).
    lv_low = find( val = `0123456789ABCDEF`
                         sub = substring( val = lv_hex
                                          off = index * 2
                                          len = 1 ) ).
    result = nmax( val1 = 0
                   val2 = lv_high ) * 16 + nmax( val1 = 0
                                                 val2 = lv_low ).

  ENDMETHOD.

  METHOD grey.

    DATA lv_grey TYPE f.

    lv_grey = channel( val   = val
                       index = 1 ) * '0.299' + channel( val   = val
                                                        index = 2 ) * '0.587' + channel( val   = val
                                                                                         index = 3 ) * '0.114'.
    result = lv_grey.

  ENDMETHOD.

  METHOD luminance.

    DATA lv_value  TYPE f.
    DATA lv_weight TYPE f.
      DATA temp7 TYPE f.

    DO 3 TIMES.
      lv_value = channel( val   = val
                          index = sy-index ) / 255.
      IF lv_value <= '0.04045'.
        lv_value = lv_value / '12.92'.
      ELSE.
        lv_value = ( ( lv_value + '0.055' ) / '1.055' ) ** '2.4'.
      ENDIF.
      CASE sy-index.
        WHEN 1.
          temp7 = '0.2126'.
        WHEN 2.
          temp7 = '0.7152'.
        WHEN OTHERS.
          temp7 = '0.0722'.
      ENDCASE.
      lv_weight = temp7.
      result = result + lv_weight * lv_value.
    ENDDO.

  ENDMETHOD.

  METHOD contrast.

    result = ( nmax( val1 = one
                     val2 = other ) + '0.05' ) / ( nmin( val1 = one
                                                         val2 = other ) + '0.05' ).

  ENDMETHOD.

  METHOD tint.

    DATA lv_value TYPE f.
    DATA lv_byte  TYPE i.

    result = `#`.
    DO 3 TIMES.
      lv_value = channel( val   = val
                          index = sy-index ).
      lv_value = lv_value + ( 255 - lv_value ) * nmax( val1 = 0
                                                       val2 = nmin( val1 = 1
                                                                    val2 = share ) ).
      " rounded half up, written as two hexadecimal digits
      lv_byte = trunc( lv_value + '0.5' ).
      result = result && substring( val = `0123456789ABCDEF`
                                    off = lv_byte DIV 16
                                    len = 1 ) && substring( val = `0123456789ABCDEF`
                                                            off = lv_byte MOD 16
                                                            len = 1 ).
    ENDDO.

  ENDMETHOD.

  METHOD on.

    DATA lv_fill TYPE f.
    lv_fill = luminance( fill ).
    IF contrast( one   = lv_fill
                 other = luminance( ink-light ) ) >= contrast( one   = lv_fill
                                                               other = luminance( ink-dark ) ).
      result = ink-light.
    ELSE.
      result = ink-dark.
    ENDIF.

  ENDMETHOD.

ENDCLASS.
