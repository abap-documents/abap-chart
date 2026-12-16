"! <p class="shorttext synchronized">chart - text metrics</p>
"! The width and height of a text, which the chart classes need to place
"! labels. zabaputil_cl_util_chart_text implements it with the widths of
"! Helvetica; a caller that has the metrics of the font its charts are
"! shown in implements it and passes it to zabaputil_cl_util_chart=>svg( ).
INTERFACE zabaputil_if_util_chart_font
  PUBLIC.

  "! The width of a text on one line
  "! @parameter val    | the text
  "! @parameter size   | the font size in pixels
  "! @parameter bold   | in bold
  "! @parameter result | the width in pixels
  METHODS width
    IMPORTING
      val           TYPE string
      !size         TYPE f
      bold          TYPE abap_bool DEFAULT abap_false
    RETURNING
      VALUE(result) TYPE f.

  "! The height of a line of text: from one baseline to the next
  "! @parameter size   | the font size in pixels
  "! @parameter result | the height in pixels
  METHODS height
    IMPORTING
      !size         TYPE f
    RETURNING
      VALUE(result) TYPE f.

ENDINTERFACE.
