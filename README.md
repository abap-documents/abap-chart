# abap-chart

Create charts purely in ABAP – bar, line, area, pie, donut and scatter charts as SVG, ready for
PDF and the browser.

A report, a PDF form, an e-mail: sooner or later a program has to show numbers as a picture. A
chart control of the GUI, a front-end library or a service outside the system cannot be used by
a background job, a PDF or an e-mail attachment. This library computes the chart in plain ABAP
and writes it as an SVG file: a text, small, sharp at every size, readable by every browser and
by [abap-pdf](https://github.com/abap-documents/abap-pdf). No add-on, no cloud service, no front end.

![Revenue per quarter: grouped bars of two companies](test/svg/readme.svg)

## Chart Editor

Change the sample data, preview the chart and export the ABAP code that builds it.

**[Try it in the browser](https://abap-documents.github.io/app-chart-editor/)** without an SAP login.
For installation instructions and source code, see [app-chart-editor](https://github.com/abap-documents/app-chart-editor).

## Install

Pull the repository with [abapGit](https://abapgit.org) into a package of your system:

- **`main`** for ABAP Cloud and Standard ABAP from 7.50 on;
- **`702`** for older releases down to 7.02 - generated from `main`, never changed by hand.

abapGit installs it alone: there is no dependency. The classes start with
`zabapdoc_cl_adoc_chart`; the prefix can be swapped as a whole for a namespace of your own.

## A chart in a few lines

The data is an internal table. The configuration says which component is the category and which
components are the values - one series per component - and returns the chart as an SVG string:

```abap
TYPES: BEGIN OF ty_s_revenue,
         quarter TYPE string,
         acme    TYPE p LENGTH 15 DECIMALS 2,
         example TYPE p LENGTH 15 DECIMALS 2,
       END OF ty_s_revenue.
DATA lt_revenue TYPE STANDARD TABLE OF ty_s_revenue WITH EMPTY KEY.

lt_revenue = VALUE #( ( quarter = `Q1` acme = `1200.50` example = `980.00` )
                      ( quarter = `Q2` acme = `1430.00` example = `1105.25` )
                      ( quarter = `Q3` acme = `1310.75` example = `1240.00` )
                      ( quarter = `Q4` acme = `1625.00` example = `1390.50` ) ).

" grouped bars, one series per company
DATA(lv_svg) = zabapdoc_cl_adoc_chart=>svg(
  data   = lt_revenue
  config = VALUE #( type     = zabapdoc_cl_adoc_chart=>type-bar
                    category = `QUARTER`
                    t_series = VALUE #( ( field = `ACME`    label = `ACME GmbH` )
                                        ( field = `EXAMPLE` label = `Example AG` ) )
                    title    = `Revenue per quarter`
                    y_title  = `EUR`
                    format   = VALUE #( group = `.` decimal = `,` ) ) ).
```

This example runs as a unit test (`ltcl_samples=>readme( )` in the test class of
`zabapdoc_cl_adoc_chart`); the picture above is its SVG.

## The chart types

`type` is one of the constants `zabapdoc_cl_adoc_chart=>type`:

| Type | What it shows | Options |
| --- | --- | --- |
| `bar` | A band per category, a bar per series | `horizontal` - categories on the left; `stacked` - the series on top of each other, positive values up and negative ones down from zero |
| `line` | A line per series through the categories, a marker on every point | |
| `area` | Lines with the room below them filled in a lighter tint | `stacked` |
| `pie` | The first series as slices, clockwise from the top; the percentage in a slice where it fits, every share in the legend | |
| `donut` | A pie with a hole and the total in it | `hole` - per cent of the radius |
| `scatter` | Points by two values: the category component is the number along the bottom | |

| | | |
| --- | --- | --- |
| ![Stacked bars](test/svg/bar-stacked-negative.svg) | ![Horizontal bars](test/svg/bar-horizontal-grouped.svg) | ![Lines](test/svg/line-four-series.svg) |
| ![Stacked areas](test/svg/area-stacked.svg) | ![Donut](test/svg/donut-eight.svg) | ![Scatter](test/svg/scatter-negative.svg) |

Every sample chart of the tests is in [test/svg/](test/svg/). To try the classes on a system,
`zabapdoc_cl_adoc_chart_demo=>chart( type )` draws one chart of a type from sample data, and
`charts( )` one of every type.

## The configuration

`zabapdoc_cl_adoc_chart=>ty_s_config`, filled with `VALUE #( )`:

| Field | Meaning | Default |
| --- | --- | --- |
| `type` | the chart type | - |
| `category` | the component that holds the category of a row | the row numbers |
| `t_series` | the series: `field` (the component), `label` (its name in the legend), `color` (`#RRGGBB`) | at least one; label = component, colour from the palette |
| `title` | the title above the chart, and the title of the SVG | none |
| `description` | what the chart shows, in words, for screen readers | written from the data |
| `x_title`, `y_title` | the titles of the category and the value axis, wherever they stand | none |
| `width`, `height` | the size in pixels | 640 x 400 |
| `format` | how numbers are written, see below | |
| `t_color` | the palette, `#RRGGBB` each | the default palette |
| `no_legend` | no legend | a legend for more than one series, and for a pie or donut |
| `horizontal`, `stacked` | see the chart types | off |
| `hole` | the hole of a donut, per cent of the radius | 55 |

The component names are not case-sensitive. A value that is no number, or a component the row
does not have, raises `zabapdoc_cx_adoc_chart_error`; so does a negative value in a pie. A table
without rows gives a chart that says "No data".

### Numbers

`format` (`ty_s_format`) decides how ticks, totals and the description write a number:

| Field | Meaning | Default |
| --- | --- | --- |
| `decimals` with `fixed` | always so many decimals | an axis takes those its step needs, a value at most 2 |
| `decimal` | the decimal separator | `.` |
| `group` | the separator between thousands | none |
| `prefix`, `suffix` | before and after the number: `$`, ` EUR`, ` %` | none |

No setting of the user or the system is read - the separators come from the caller.

### Colours

The default palette takes the qualitative schemes of the SRON technical note on colour schemes:
its first three colours stay apart for the common forms of colour blindness and in greyscale
print (one dark, one light, one in between); line, area and scatter charts add a marker shape per
series. A caller gives its own palette in `t_color`, or a colour per series - each as
`#RRGGBB`; anything else is refused with an exception. Nothing is
transparent: an area is filled in a lighter tint of its colour.

## How the labels fit

The width of a text is taken from the font metrics of Helvetica - the font abap-pdf draws an SVG
text in, close to Arial and the sans-serif fonts of a browser. With them the charts keep their
labels apart:

- a value axis takes fewer ticks until its labels fit, and its ticks are "nice" (0, 20, 40 ...);
- a category axis along the bottom wraps a long label into two lines, shortens it with `...`,
  and shows only every n-th label when even that leaves too little room;
- the labels of horizontal bars take at most a third of the width;
- no text is turned - abap-pdf would not turn it.

A caller that has the real metrics of the font its charts are shown in passes them as an
implementation of `zabapdoc_if_adoc_chart_font` to `svg( )`.

## Into a PDF

[abap-pdf](https://github.com/abap-documents/abap-pdf) places the SVG on a page as it is - lines,
curves and texts, sharp at every size. abap-pdf is no dependency of this repository; these are
its classes:

```abap
DATA(lo_pdf) = zabapdoc_cl_adoc_pdf=>create( orientation = `L` ).   " A4 landscape, in points
DATA(lo_page) = lo_pdf->add_page( ).

zabapdoc_cl_adoc_pdf_svg=>create( lv_svg )->draw( pdf  = lo_pdf
                                                   page = lo_page
                                                   x    = 36
                                                   y    = 36
                                                   w    = 770 ).   " the height follows

DATA(lv_file) = lo_pdf->render( ).   " the PDF as an xstring
```

The SVG writer uses only the elements and attributes `zabapdoc_cl_adoc_pdf_svg` reads - listed
in [AGENTS.md](AGENTS.md) - so nothing of a chart is lost on the way. These are the calls the
workflow `chart_render` makes for every sample chart, with abap-pdf at a pinned commit.

## Other outputs

The charts are computed once and drawn against `zabapdoc_if_adoc_chart_draw` - lines,
rectangles, paths of lines and circular arcs, texts. `zabapdoc_cl_adoc_chart=>svg( )` draws on
the SVG writer `zabapdoc_cl_adoc_chart_svg`; `draw( data config canvas )` draws the same chart on
any other implementation of the interface.

## Accessibility

Every SVG carries `role="img"`, a `<title>` (the title of the chart) and a `<desc>`: what the
configuration says, or a sentence written from the data - the chart type, the categories, the
series and the range of the values; for a pie or donut those of the one series it shows.

## The classes

| Class | Does |
| --- | --- |
| `zabapdoc_cl_adoc_chart` | The facade: `svg( )`, `draw( )`, `read( )`, `describe( )`, `compact( )`, the types |
| `zabapdoc_cl_adoc_chart_bar`, `_line`, `_pie`, `_point` | The chart types |
| `zabapdoc_cl_adoc_chart_trend` | The daily performance report: dated columns and a line, see below |
| `zabapdoc_cl_adoc_chart_axis`, `_legend`, `_layout` | Axes, legend, the room of each part |
| `zabapdoc_cl_adoc_chart_scale`, `_format`, `_color`, `_text` | Ticks, numbers, colours, text widths |
| `zabapdoc_if_adoc_chart_draw`, `zabapdoc_cl_adoc_chart_svg` | The drawing interface and the SVG writer |
| `zabapdoc_if_adoc_chart_font` | Text metrics of the caller |
| `zabapdoc_cl_adoc_chart_demo` | Sample data and one chart of every type |
| `zabapdoc_cl_adoc_chart_ctx`, `zabapdoc_cx_adoc_chart_error` | Copies of the context class and the exception of [technical-api](https://github.com/abap-util/technical-api) |

## Daily performance report

Use the trend class for a fixed 800 × 380 SVG with one column series and one line. The left scale measures volume and the right scale measures rate. Pass at least two valid, strictly increasing dates - anything else raises `zabapdoc_cx_adoc_chart_error`. The x distance is proportional to the elapsed days. A title too long for its room is shortened with `...`.

```abap
DATA(lv_report) = zabapdoc_cl_adoc_chart_trend=>svg(
    points = VALUE #( ( day = '20260101' volume = 1000 rate = 3 )
                      ( day = '20260102' volume = 1100 rate = 4 )
                      ( day = '20260105' volume = 850 rate_gap = abap_true )
                      ( day = '20260106' volume_gap = abap_true rate = 0 ) )
    title = `Daily shipments and returns`
    left_title = `Shipments` right_title = `Returns (%)` ).
```

A missing rate interrupts the line. A missing volume suppresses that column. An explicit zero remains a measurement.

## Compact reports

`compact( )` draws a table of label and amount pairs, 1 to 100 rows, as a small SVG 640 pixels wide:

```abap
DATA(lv_waterfall) = zabapdoc_cl_adoc_chart=>compact(
    steps = VALUE #( ( label = `Revenue` amount = '1200.00' )
                     ( label = `Costs`   amount = '-850.00' ) )
    kind  = `WATERFALL` ).
```

| `kind` | Shows |
| --- | --- |
| `HORIZONTAL` | A bar per row, all from a shared zero |
| `WATERFALL` | The signed amounts one after the other, each from the sum of those before it |
| `KPI` | The sum as a number |
| `SPARKLINE` | A line through the amounts, evenly spaced, from the smallest at the foot to the largest at the top |

`theme` is `OCEAN` (the default) or `WINE`; case does not matter for either. The report has no
background, so that it can stand on a coloured card. A label too long for the room before its bar is shortened
with `...`. Another `kind`, no row or more than 100 rows return an empty string.

## Not supported

- **Interactive charts** (tooltips, zoom, clicks), **animations**, **3D**.
- **Raster output** (PNG, JPEG): the SVG is the output; a browser or a PDF draws it.
- The generic chart configuration has one value axis and treats initial values as zero. Use the dedicated trend report above for dated columns, a line and gaps.
- Labels on individual marks, reference lines and notes remain open.
- **Scripts without Latin letters** are measured with the width of a digit per character, Chinese,
  Japanese and Korean ones with a full square - give real metrics for exact widths.
- **A long legend**: at most half of the room below the title; the entries beyond it are counted at
  its end (`+12`).

## Checked without an SAP system

- abaplint at 7.50, as ABAP Cloud and downported to 7.02; the ABAP Unit tests under the
  transpiler, as `main` ships and after the downport. The tests check the numbers (the ticks of
  given ranges, the width of texts, the paths of slices) and compare the SVG of every sample chart
  with its file under `test/svg/`.
- **Every sample chart is checked as a picture** in the workflow `chart_render`: parsed as XML,
  checked against the subset abap-pdf reads, rendered by one pinned renderer with a font of the
  metrics of Helvetica - no text may leave the picture or overlap another - and placed in a PDF
  by abap-pdf, which must leave nothing out. The pictures are uploaded with the run and were
  looked at.

A green run proves that the classes parse, lint and run under the transpiler and that the SVG is
drawn as the checks expect - not that a system activates the classes, nor that every viewer
shows a chart alike.

## Contributing

[AGENTS.md](AGENTS.md) holds the rules, the decisions and how to build and check;
[TODO.md](TODO.md) the tasks, done and to come.

## License

MIT - see [LICENSE](LICENSE). The work of others in this repository is listed in
[LICENSES-THIRD-PARTY.txt](LICENSES-THIRD-PARTY.txt).

[Version history, public API and upgrade policy](CHANGELOG.md)
