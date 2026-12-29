"! <p class="shorttext synchronized">chart - text widths</p>
"! The width of a text in Helvetica - the font abap-pdf draws an SVG text
"! in, and close to Arial and the other sans-serif fonts a browser takes
"! for it. The widths of the printable ASCII characters are those of the
"! font metrics (AFM) of Helvetica and Helvetica-Bold; every other
"! character counts as wide as a digit.
"!
"! fit( ) and wrap( ) make a text fit a width - with any implementation
"! of zabapdoc_if_adoc_chart_font.
CLASS zabapdoc_cl_adoc_chart_text DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    INTERFACES zabapdoc_if_adoc_chart_font.

    "! The height of a capital letter for a font size of 1: what a label
    "! is centred on
    CONSTANTS cap_height TYPE f VALUE '0.718'.

    "! The height of a line for a font size of 1
    CONSTANTS line_height TYPE f VALUE '1.2'.

    "! What stands for the part of a text that was cut off
    CONSTANTS ellipsis TYPE string VALUE `...`.

    "! Reads the character widths of the two fonts
    CLASS-METHODS class_constructor.

    "! A text shortened to a width: as it is when it fits, else as many
    "! characters as fit followed by ...; empty when not even ... fits
    "! @parameter font  | the metrics
    "! @parameter val   | the text
    "! @parameter width | the width in pixels
    "! @parameter size  | the font size in pixels
    "! @parameter bold  | in bold
    CLASS-METHODS fit
      IMPORTING
        font          TYPE REF TO zabapdoc_if_adoc_chart_font
        val           TYPE string
        width         TYPE f
        !size         TYPE f
        bold          TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result) TYPE string.

    "! A text broken at blanks into lines of a width: each line as many
    "! words as fit; a word wider than the width, and the last line when
    "! there are more words than lines, shortened with fit( )
    "! @parameter font  | the metrics
    "! @parameter val   | the text
    "! @parameter width | the width in pixels
    "! @parameter size  | the font size in pixels
    "! @parameter bold  | in bold
    "! @parameter lines | the most lines, at least 1
    CLASS-METHODS wrap
      IMPORTING
        font          TYPE REF TO zabapdoc_if_adoc_chart_font
        val           TYPE string
        width         TYPE f
        !size         TYPE f
        bold          TYPE abap_bool DEFAULT abap_false
        !lines        TYPE i DEFAULT 2
      RETURNING
        VALUE(result) TYPE string_table.

  PROTECTED SECTION.

  PRIVATE SECTION.

    "! the characters 32 to 126, in their order
    CONSTANTS ascii TYPE string
      VALUE ` !"#$%&'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[\]^_``abcdefghijklmnopqrstuvwxyz{|}~`.

    "! the width of a character that is not in the table, per 1000 of the size
    CONSTANTS other_regular TYPE i VALUE 556.
    CONSTANTS other_bold TYPE i VALUE 611.

    "! The width of a character of an East Asian script, a full square
    CONSTANTS wide TYPE i VALUE 1000.

    TYPES ty_t_width TYPE STANDARD TABLE OF i WITH DEFAULT KEY.

    CLASS-DATA gt_regular TYPE ty_t_width.
    CLASS-DATA gt_bold    TYPE ty_t_width.

    "! The widths of a font: a list of numbers, per 1000 of the size
    "! A character of an East Asian script, or a full-width form
    CLASS-METHODS is_wide
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! The start of a text without blanks at its ends; a character of two
    "! halves (a surrogate pair) is not cut between them
    CLASS-METHODS start_of
      IMPORTING
        val           TYPE string
        len           TYPE i
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS widths
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE ty_t_width.

ENDCLASS.


CLASS zabapdoc_cl_adoc_chart_text IMPLEMENTATION.

  METHOD class_constructor.

    " Helvetica and Helvetica-Bold, AFM, the characters 32 to 126
    gt_regular = widths( `278 278 355 556 556 889 667 191 333 333 389 584 278 333 278 278 556 556 556 556 ` &&
                         `556 556 556 556 556 556 278 278 584 584 584 556 1015 667 667 722 722 667 611 778 ` &&
                         `722 278 500 667 556 833 722 778 667 778 722 667 611 722 667 944 667 667 611 278 ` &&
                         `278 278 469 556 333 556 556 500 556 556 278 556 556 222 222 500 222 833 556 556 ` &&
                         `556 556 333 500 278 556 500 722 500 500 500 334 260 334 584` ).
    gt_bold = widths( `278 333 474 556 556 889 722 238 333 333 389 584 278 333 278 278 556 556 556 556 ` &&
                      `556 556 556 556 556 556 333 333 584 584 584 611 975 722 722 722 722 667 611 778 ` &&
                      `722 278 556 722 611 833 722 778 667 778 722 667 611 722 667 944 667 667 611 333 ` &&
                      `278 333 584 556 333 556 611 556 611 556 333 611 611 278 278 556 278 889 611 611 ` &&
                      `611 611 389 556 333 611 556 778 556 556 500 389 280 389 584` ).

  ENDMETHOD.

  METHOD widths.

    TYPES temp1 TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
DATA lt_part TYPE temp1.
    DATA lv_part LIKE LINE OF lt_part.
      DATA temp12 LIKE LINE OF result.
    SPLIT val AT ` ` INTO TABLE lt_part.
    LOOP AT lt_part INTO lv_part.
      temp12 = lv_part.
      INSERT temp12 INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD zabapdoc_if_adoc_chart_font~width.

    DATA lv_sum TYPE i.

    DATA lv_length TYPE i.
    DATA lv_index TYPE i.
      DATA lv_char TYPE string.
      DATA lv_at TYPE i.
        DATA temp13 TYPE i.
        FIELD-SYMBOLS <temp14> LIKE LINE OF gt_bold.
        DATA temp15 LIKE sy-tabix.
        FIELD-SYMBOLS <temp16> LIKE LINE OF gt_regular.
        DATA temp17 LIKE sy-tabix.
    lv_length = strlen( val ).
    lv_index = 0.
    WHILE lv_index < lv_length.
      lv_char = substring( val = val
                                 off = lv_index
                                 len = 1 ).
      lv_at = find( val = ascii
                          sub = lv_char ).
      IF lv_at < 0 AND is_wide( lv_char ) = abap_true.
        lv_sum = lv_sum + wide.
      ELSEIF lv_at < 0.
        IF bold = abap_true.
          temp13 = other_bold.
        ELSE.
          temp13 = other_regular.
        ENDIF.
        lv_sum = lv_sum + temp13.
      ELSEIF bold = abap_true.
        temp15 = sy-tabix.
        READ TABLE gt_bold INDEX lv_at + 1 ASSIGNING <temp14>.
        sy-tabix = temp15.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lv_sum = lv_sum + <temp14>.
      ELSE.
        temp17 = sy-tabix.
        READ TABLE gt_regular INDEX lv_at + 1 ASSIGNING <temp16>.
        sy-tabix = temp17.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lv_sum = lv_sum + <temp16>.
      ENDIF.
      lv_index = lv_index + 1.
    ENDWHILE.
    result = lv_sum * size / 1000.

  ENDMETHOD.

  METHOD zabapdoc_if_adoc_chart_font~height.

    result = size * line_height.

  ENDMETHOD.

  METHOD is_wide.

    " by the ranges of the code units: radicals to Hangul syllables (kana and
    " the ideographs between them), compatibility forms, full-width letters
    DATA temp1 TYPE xsdboolean.
    temp1 = boolc( ( val >= `⺀` AND val <= `힣` ) OR ( val >= `︰` AND val <= `﹫` ) OR ( val >= `！` AND val <= `｠` ) ).
    result = temp1.

  ENDMETHOD.

  METHOD start_of.

    DATA lv_length LIKE len.
      DATA lv_last TYPE string.
      DATA lv_next TYPE string.
    lv_length = len.
    " the halves of a pair lie between the Hangul syllables and the ligatures
    IF lv_length > 0 AND lv_length < strlen( val ).
      lv_last = substring( val = val
                                 off = lv_length - 1
                                 len = 1 ).
      lv_next = substring( val = val
                                 off = lv_length
                                 len = 1 ).
      IF lv_last > `힣` AND lv_last < `ﬀ` AND lv_next > `힣` AND lv_next < `ﬀ` AND lv_last < lv_next.
        lv_length = lv_length - 1.
      ENDIF.
    ENDIF.
    result = condense( substring( val = val
                                  len = lv_length ) ).

  ENDMETHOD.

  METHOD fit.
    DATA lv_fits TYPE i.
    DATA lv_over TYPE i.
      DATA lv_length TYPE i.
    DATA lv_start TYPE string.

    IF font->width( val  = val
                    size = size
                    bold = bold ) <= width.
      result = val.
      RETURN.
    ENDIF.

    " the longest start of the text that fits with the ellipsis, found by
    " halving: a start is not wider than a longer one
    lv_fits = 0.
    lv_over = strlen( val ).
    WHILE lv_over - lv_fits > 1.
      lv_length = ( lv_fits + lv_over ) DIV 2.
      IF font->width( val  = start_of( val = val
                                       len = lv_length ) && ellipsis
                      size = size
                      bold = bold ) <= width.
        lv_fits = lv_length.
      ELSE.
        lv_over = lv_length.
      ENDIF.
    ENDWHILE.
    lv_start = start_of( val = val
                               len = lv_fits ).
    IF lv_start IS NOT INITIAL.
      result = lv_start && ellipsis.
      RETURN.
    ENDIF.
    IF font->width( val  = ellipsis
                    size = size
                    bold = bold ) <= width.
      result = ellipsis.
    ENDIF.

  ENDMETHOD.

  METHOD wrap.

    DATA lv_line TYPE string.
    TYPES temp2 TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
DATA lt_word TYPE temp2.
    DATA lv_word LIKE LINE OF lt_word.
      DATA lv_index LIKE sy-tabix.
          DATA lv_rest LIKE LINE OF lt_word.

    IF lines <= 1.
      INSERT fit( font  = font
                  val   = condense( val )
                  width = width
                  size  = size
                  bold  = bold ) INTO TABLE result.
      RETURN.
    ENDIF.

    SPLIT condense( val ) AT ` ` INTO TABLE lt_word.
    LOOP AT lt_word INTO lv_word.
      lv_index = sy-tabix.
      IF lv_line IS INITIAL.
        lv_line = lv_word.
      ELSEIF font->width( val  = |{ lv_line } { lv_word }|
                          size = size
                          bold = bold ) <= width.
        lv_line = |{ lv_line } { lv_word }|.
      ELSE.
        " the line is full; the last line takes the rest of the words
        INSERT fit( font  = font
                    val   = lv_line
                    width = width
                    size  = size
                    bold  = bold ) INTO TABLE result.
        IF lines( result ) = lines - 1.
          CLEAR lv_line.
          LOOP AT lt_word INTO lv_rest FROM lv_index.
            lv_line = condense( |{ lv_line } { lv_rest }| ).
          ENDLOOP.
          EXIT.
        ENDIF.
        lv_line = lv_word.
      ENDIF.
    ENDLOOP.
    IF lv_line IS NOT INITIAL.
      INSERT fit( font  = font
                  val   = lv_line
                  width = width
                  size  = size
                  bold  = bold ) INTO TABLE result.
    ENDIF.

  ENDMETHOD.

ENDCLASS.
