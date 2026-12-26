"! <p class="shorttext synchronized">chart - drawing interface</p>
"! What a chart draws with: lines, rectangles, paths and texts. The core
"! of the chart classes computes a chart and draws it against this
"! interface; zabapdoc_cl_adoc_chart_svg writes what is drawn as SVG, and
"! another writer can implement it without a change to the core.
"!
"! Coordinates are pixels of the picture, from its top left corner, x to
"! the right and y down. A text stands on its baseline and is never
"! turned.
INTERFACE zabapdoc_if_adoc_chart_draw
  PUBLIC.

  TYPES:
    "! How a shape or a text is drawn
    BEGIN OF ty_s_style,
      "! the colour inside, #RRGGBB; empty: nothing filled. The colour
      "! of a text
      fill         TYPE string,
      "! the colour of the outline, #RRGGBB; empty: no outline
      stroke       TYPE string,
      "! the width of the outline in pixels; 0 is 1 when there is one
      stroke_width TYPE f,
      "! the size of a text in pixels
      font_size    TYPE f,
      "! a text in bold
      bold         TYPE abap_bool,
      "! where x of a text is: start, middle or end of the text (anchor);
      "! empty is start
      anchor       TYPE string,
    END OF ty_s_style.

  TYPES:
    "! One step of a path
    BEGIN OF ty_s_segment,
      "! M move to, L line to, A circular arc to, Z close (command)
      command TYPE string,
      "! the point the step goes to; not used by Z
      x       TYPE f,
      y       TYPE f,
      "! A: the radius of the circle the arc is a part of
      radius  TYPE f,
      "! A: the longer one of the two arcs between the points
      large   TYPE abap_bool,
      "! A: clockwise on the screen (with y down)
      sweep   TYPE abap_bool,
    END OF ty_s_segment.
  TYPES ty_t_segment TYPE STANDARD TABLE OF ty_s_segment WITH DEFAULT KEY.

  TYPES:
    "! A rectangle of the picture: the plot, the room of a legend
    BEGIN OF ty_s_box,
      "! the left edge
      x      TYPE f,
      "! the top edge
      y      TYPE f,
      width  TYPE f,
      height TYPE f,
    END OF ty_s_box.

  CONSTANTS:
    "! The commands of a path segment
    BEGIN OF command,
      move  TYPE string VALUE `M`,
      line  TYPE string VALUE `L`,
      arc   TYPE string VALUE `A`,
      close TYPE string VALUE `Z`,
    END OF command.

  CONSTANTS:
    "! Where x of a text is
    BEGIN OF anchor,
      start  TYPE string VALUE `start`,
      middle TYPE string VALUE `middle`,
      end    TYPE string VALUE `end`,
    END OF anchor.

  "! The picture starts: its size and what it shows, for screen readers
  "! @parameter width       | the width in pixels
  "! @parameter height      | the height in pixels
  "! @parameter title       | the title of the picture
  "! @parameter description | what the picture shows, in words
  METHODS begin
    IMPORTING
      width       TYPE f
      height      TYPE f
      title       TYPE string
      description TYPE string.

  "! A straight line; only the stroke of the style is used
  METHODS line
    IMPORTING
      x1     TYPE f
      y1     TYPE f
      x2     TYPE f
      y2     TYPE f
      !style TYPE ty_s_style.

  "! A rectangle
  "! @parameter x      | the left edge
  "! @parameter y      | the top edge
  "! @parameter width  | the width, 0 or more
  "! @parameter height | the height, 0 or more
  METHODS rect
    IMPORTING
      x      TYPE f
      y      TYPE f
      width  TYPE f
      height TYPE f
      !style TYPE ty_s_style.

  "! A path of segments; it starts with a move
  METHODS path
    IMPORTING
      segments TYPE ty_t_segment
      !style   TYPE ty_s_style.

  "! A text on one line
  "! @parameter x   | where the anchor of the style is
  "! @parameter y   | the baseline
  "! @parameter val | the text; a line break counts as a blank
  METHODS text
    IMPORTING
      x      TYPE f
      y      TYPE f
      val    TYPE string
      !style TYPE ty_s_style.

  "! The picture is complete
  METHODS end.

ENDINTERFACE.
