"! <p class="shorttext synchronized">chart - scales</p>
"! How a value becomes a position. A linear scale for values: from the
"! smallest and largest value and the number of ticks wanted, a "nice"
"! step - 1, 2 or 5 times a power of ten - and a domain rounded outward
"! to it, so that the ticks read 0, 20, 40 and not 0, 17.3, 34.6. And bands
"! for categories: a band per category, with room between them.
"!
"!   DATA(lo_scale) = zabapdoc_cl_adoc_chart_scale=>linear( min   = -35
"!                                                           max   = 80
"!                                                           count = 5 ).
"!   " ticks -40, -20, 0, ..., 80
"!   lo_scale->set_range( from = 300
"!                        to   = 20 ).
"!   DATA(lv_y) = lo_scale->position( 0 ).
CLASS zabapdoc_cl_adoc_chart_scale DEFINITION
  PUBLIC
  FINAL
  CREATE PRIVATE.

  PUBLIC SECTION.

    TYPES ty_t_tick TYPE STANDARD TABLE OF f WITH DEFAULT KEY.

    TYPES:
      "! The room of a category
      BEGIN OF ty_s_band,
        "! where the band starts
        start       TYPE f,
        "! how wide the band is
        width       TYPE f,
        "! where the marks in it start, after the padding
        inner_start TYPE f,
        "! how wide the marks in it are together
        inner_width TYPE f,
        "! the middle of the band
        center      TYPE f,
      END OF ty_s_band.
    TYPES ty_t_band TYPE STANDARD TABLE OF ty_s_band WITH DEFAULT KEY.

    "! A linear scale with "nice" ticks
    "! @parameter min   | the smallest value
    "! @parameter max   | the largest value
    "! @parameter count | about how many steps; at least 1
    "! @parameter zero  | the domain includes zero
    CLASS-METHODS linear
      IMPORTING
        !min          TYPE f
        !max          TYPE f
        !count        TYPE i DEFAULT 5
        zero          TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result) TYPE REF TO zabapdoc_cl_adoc_chart_scale.

    "! Bands of equal width, one per category, side by side
    "! @parameter count   | the number of categories
    "! @parameter from    | where the first band starts
    "! @parameter to      | where the last band ends
    "! @parameter padding | the share of a band left free, half on each side
    CLASS-METHODS bands
      IMPORTING
        !count        TYPE i
        from          TYPE f
        !to           TYPE f
        padding       TYPE f DEFAULT '0.2'
      RETURNING
        VALUE(result) TYPE ty_t_band.

    "! The ticks, from the lowest to the highest - the first and the last
    "! are the ends of the domain
    METHODS ticks
      RETURNING
        VALUE(result) TYPE ty_t_tick.

    "! The step between two ticks
    METHODS step
      RETURNING
        VALUE(result) TYPE f.

    "! The lower end of the domain
    METHODS minimum
      RETURNING
        VALUE(result) TYPE f.

    "! The upper end of the domain
    METHODS maximum
      RETURNING
        VALUE(result) TYPE f.

    "! Where the domain lies in pixels: the lower end at from, the upper
    "! at to - for a vertical axis to is above from
    METHODS set_range
      IMPORTING
        from TYPE f
        !to  TYPE f.

    "! The position of a value in pixels
    METHODS position
      IMPORTING
        val           TYPE f
      RETURNING
        VALUE(result) TYPE f.

  PROTECTED SECTION.

  PRIVATE SECTION.

    "! how close to a whole number a quotient counts as one
    CONSTANTS epsilon TYPE f VALUE '1E-9'.

    DATA mt_tick  TYPE ty_t_tick.
    DATA mv_step  TYPE f.
    DATA mv_from  TYPE f.
    DATA mv_to    TYPE f VALUE 1.

    "! 10 to the power of a whole number
    CLASS-METHODS power
      IMPORTING
        val           TYPE i
      RETURNING
        VALUE(result) TYPE f.

ENDCLASS.


CLASS zabapdoc_cl_adoc_chart_scale IMPLEMENTATION.

  METHOD linear.

    DATA lv_low      TYPE f.
    DATA lv_high     TYPE f.
    DATA lv_raw      TYPE f.
    DATA lv_exponent TYPE i.
    DATA lv_error    TYPE f.
    DATA lv_mantissa TYPE i.
    DATA lv_first    TYPE f.
    DATA lv_last     TYPE f.
    DATA lv_index    TYPE f.
    DATA lv_ticks    TYPE i.
    DATA lv_bound_10 TYPE f VALUE 50.
    DATA lv_bound_5  TYPE f VALUE 10.
    DATA lv_bound_2  TYPE f VALUE 2.
        DATA temp44 LIKE LINE OF result->mt_tick.
        DATA temp45 LIKE LINE OF result->mt_tick.

    CREATE OBJECT result.

    lv_low = nmin( val1 = min
                   val2 = max ).
    lv_high = nmax( val1 = min
                    val2 = max ).
    " a single value is shown against zero
    IF zero = abap_true OR lv_low = lv_high.
      lv_low = nmin( val1 = lv_low
                     val2 = 0 ).
      lv_high = nmax( val1 = lv_high
                      val2 = 0 ).
    ENDIF.
    IF lv_low = lv_high.
      lv_high = 1.
    ENDIF.

    " the step: 1, 2 or 5 times a power of ten, the one nearest to the raw
    " step on a logarithmic scale (the bounds are the square roots of 2,
    " 10 and 50)
    lv_raw = ( lv_high - lv_low ) / nmax( val1 = 1
                                          val2 = count ).
    lv_exponent = floor( log10( lv_raw ) + epsilon ).
    lv_error = lv_raw / power( lv_exponent ).
    " no expression in an ELSEIF: the downport would compute it in the
    " branch before
    lv_bound_10 = sqrt( lv_bound_10 ).
    lv_bound_5 = sqrt( lv_bound_5 ).
    lv_bound_2 = sqrt( lv_bound_2 ).
    IF lv_error >= lv_bound_10.
      lv_mantissa = 1.
      lv_exponent = lv_exponent + 1.
    ELSEIF lv_error >= lv_bound_5.
      lv_mantissa = 5.
    ELSEIF lv_error >= lv_bound_2.
      lv_mantissa = 2.
    ELSE.
      lv_mantissa = 1.
    ENDIF.
    result->mv_step = lv_mantissa * power( lv_exponent ).

    " the domain, rounded outward to whole steps; a tick is a whole number
    " times the step, divided by a power of ten for a step below 1 - so
    " that 3 times 0.1 is 0.3. The number of the first step is a float: far
    " from zero it is more than a whole number of 4 bytes holds; the ticks
    " are counted, so that the loop ends whatever a float still tells apart
    lv_first = floor( lv_low / result->mv_step + epsilon ).
    lv_last = ceil( lv_high / result->mv_step - epsilon ).
    lv_ticks = lv_last - lv_first + 1.
    DO lv_ticks TIMES.
      lv_index = lv_first + sy-index - 1.
      IF lv_exponent >= 0.
        temp44 = lv_index * lv_mantissa * power( lv_exponent ).
        INSERT temp44 INTO TABLE result->mt_tick.
      ELSE.
        temp45 = lv_index * lv_mantissa / power( 0 - lv_exponent ).
        INSERT temp45 INTO TABLE result->mt_tick.
      ENDIF.
    ENDDO.

  ENDMETHOD.

  METHOD power.

    result = 1.
    DO abs( val ) TIMES.
      result = result * 10.
    ENDDO.
    IF val < 0.
      result = 1 / result.
    ENDIF.

  ENDMETHOD.

  METHOD bands.
    DATA lv_width TYPE f.
      DATA lv_start TYPE f.
      DATA temp46 TYPE zabapdoc_cl_adoc_chart_scale=>ty_s_band.

    IF count <= 0.
      RETURN.
    ENDIF.
    lv_width = ( to - from ) / count.
    DO count TIMES.
      lv_start = from + ( sy-index - 1 ) * lv_width.
      CLEAR temp46.
      temp46-start = lv_start.
      temp46-width = lv_width.
      temp46-inner_start = lv_start + lv_width * padding / 2.
      temp46-inner_width = lv_width * ( 1 - padding ).
      temp46-center = lv_start + lv_width / 2.
      INSERT temp46 INTO TABLE result.
    ENDDO.

  ENDMETHOD.

  METHOD ticks.

    result = mt_tick.

  ENDMETHOD.

  METHOD step.

    result = mv_step.

  ENDMETHOD.

  METHOD minimum.

    FIELD-SYMBOLS <temp47> LIKE LINE OF mt_tick.
    DATA temp48 LIKE sy-tabix.
    temp48 = sy-tabix.
    READ TABLE mt_tick INDEX 1 ASSIGNING <temp47>.
    sy-tabix = temp48.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    result = <temp47>.

  ENDMETHOD.

  METHOD maximum.

    FIELD-SYMBOLS <temp49> LIKE LINE OF mt_tick.
    DATA temp50 LIKE sy-tabix.
    temp50 = sy-tabix.
    READ TABLE mt_tick INDEX lines( mt_tick ) ASSIGNING <temp49>.
    sy-tabix = temp50.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    result = <temp49>.

  ENDMETHOD.

  METHOD set_range.

    mv_from = from.
    mv_to = to.

  ENDMETHOD.

  METHOD position.

    result = mv_from + ( val - minimum( ) ) / ( maximum( ) - minimum( ) ) * ( mv_to - mv_from ).

  ENDMETHOD.

ENDCLASS.
