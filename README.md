# abap-chart

Create charts purely in ABAP – bar, line and pie charts as SVG, ready for PDF and the browser.

> **Status: phases 0 to 3 built.** What exists: the core (drawing interface, SVG writer, text
> widths, number format, scales and ticks, colours, axes, legend, layout, reading the data),
> bar charts (vertical and horizontal, grouped and stacked), line charts and pie charts, and
> the check in a workflow that parses, checks and renders every sample chart. The rest of this
> file is the plan: area, donut, scatter, combined charts, a time axis and annotations are not
> built yet. [TODO.md](TODO.md) is the list of tasks it is built by, in their order.

## What it is for

A report, a PDF form, an e-mail: sooner or later a program has to show numbers as a picture.
In ABAP that usually means a chart control of the GUI, a front-end library in the browser or a
service outside the system - none of which a background job, a PDF or an e-mail attachment can
use.

This repository computes the chart in plain ABAP and writes it as an SVG file: a text, small,
sharp at every size, readable by every browser and by
[abap-pdf](https://github.com/abap-util/abap-pdf). No add-on, no cloud service, no front end.

## What it does

- **The data is an internal table.** The caller says which component is the category and which
  components are the values - one series per component.
- **The chart comes back as SVG**, a string, to be put into a PDF, an e-mail, a document or a web
  page.
- **The work is done once, for every output format**: scales with "nice" ticks (0, 20, 40 ...,
  not 0, 17.3, 34.6 ...), axes, grid lines, legend, title, labels that do not overlap. The core
  computes the chart and draws it against a small drawing interface - line, rectangle, path,
  text. The SVG writer implements that interface; a second writer can follow later without a
  change to the core.
- **Chart types**: bar (vertical and horizontal, grouped and stacked), line, area, pie and donut,
  scatter. Several series per chart.
- **Text width without a font at hand.** Labels can only be placed when their width is known, and
  SVG has no font metrics at hand. The core uses a table of character widths of a sans-serif font
  (Helvetica, the font a PDF has without embedding one) and aligns text with `text-anchor`; an
  interface lets a caller supply real metrics.
- **Into a PDF as it is.** abap-pdf imports SVG (`zabaputil_cl_util_pdf_svg`). The SVG writer
  uses only the elements and attributes that class reads, so every chart can be placed in a PDF
  unchanged. There is no dependency on abap-pdf for this - the subset is written down in
  [AGENTS.md](AGENTS.md) and checked in a workflow.
- **Readable for everyone**: one default palette that stays distinguishable for colour-blind
  readers and in greyscale print, replaceable by the caller; `<title>` and `<desc>` in the SVG
  for screen readers; numbers formatted as the caller asks (decimals, separators, unit).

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
DATA(lv_svg) = zabaputil_cl_util_chart=>svg(
  data   = lt_revenue
  config = VALUE #( type     = zabaputil_cl_util_chart=>type-bar
                    category = `QUARTER`
                    t_series = VALUE #( ( field = `ACME`    label = `ACME GmbH` )
                                        ( field = `EXAMPLE` label = `Example AG` ) )
                    title    = `Revenue per quarter`
                    y_title  = `EUR`
                    format   = VALUE #( group = `.` decimal = `,` ) ) ).

```

### Into a PDF

[abap-pdf](https://github.com/abap-util/abap-pdf) places the SVG on a page as it is - lines,
curves and texts, sharp at every size. abap-pdf is no dependency of this repository; these are
its classes:

```abap
DATA(lo_pdf) = zabaputil_cl_util_pdf=>create( orientation = `L` ).   " A4 landscape, in points
DATA(lo_page) = lo_pdf->add_page( ).

zabaputil_cl_util_pdf_svg=>create( lv_svg )->draw( pdf  = lo_pdf
                                                   page = lo_page
                                                   x    = 36
                                                   y    = 36
                                                   w    = 770 ).   " the height follows

DATA(lv_file) = lo_pdf->render( ).   " the PDF as an xstring
```

These are the calls the workflow `chart_render` makes for every sample chart
(`.github/scripts/chart-pdf.mjs`, abap-pdf at a pinned commit); it fails when abap-pdf would
leave out a part of a chart.

## How it is built

### A core and a writer

| Part | Does |
| --- | --- |
| Data | Reads the internal table: the categories, one series per value component |
| Scales | Map values to positions: "nice" ticks for a value axis, bands for categories |
| Text | The width of a text in a font size, from a table of character widths - or from the caller |
| Layout | Title, legend, axes and their labels take their room; what is left is the plot |
| Charts | Bar, line, pie and the others: marks in the plot |
| Drawing interface | Line, rectangle, path, text - all a chart draws with |
| SVG writer | Implements the drawing interface; the subset abap-pdf reads |

### No SAP API in the classes

The core is arithmetic and strings. What is system-specific goes through a copy of the context
class of [abap-util/technical-api](https://github.com/abap-util/technical-api), trimmed to what
is needed. abapGit installs this repository alone.

### Releases

`main` runs on ABAP Cloud and on Standard ABAP from 7.50 on; the branch `702` is generated from
it.

## Checked without an SAP system

- abaplint at 7.50, as ABAP Cloud and downported to 7.02; the ABAP Unit tests under the
  transpiler. The tests check the numbers (the ticks of given ranges) and compare the SVG of
  every chart with an expected file.
- **Every SVG the tests write is checked in a workflow**: parsed as XML, checked against the
  subset of elements and attributes abap-pdf reads, and rendered by one pinned renderer. Texts
  that leave the picture or overlap each other fail the run. The pictures are uploaded with the
  run, so a person can look at them.

A green run proves that the SVG is well-formed, within the subset and drawn by that renderer as
the checks expect - not that a system activates the classes, nor that every viewer shows the
chart alike.

## Not in scope

- **Interactive charts**: tooltips, zoom, clicks.
- **Animations.**
- **Raster output** (PNG, JPEG): the SVG is the output; a browser or a PDF draws it.
- **3D charts.**
- **The PDF itself**: that is abap-pdf.

## Phases

The numbers are those of the phases in [TODO.md](TODO.md).

| Phase | What |
| --- | --- |
| 0 | **The repository**: build setup, workflows, the copies of technical-api, the licences, the rules |
| 1 | **The core**: the drawing interface, the SVG writer, text widths, number format, scales and ticks, colours, axes, legend, title and layout, reading the data |
| 2 | **The first charts**: bar (vertical, horizontal, grouped, stacked), line, pie |
| 3 | **The check in a workflow**: every SVG parsed, checked against the subset, rendered and looked at |
| 4 | **The remaining chart types**: area, donut, scatter |
| 5 | **Combined charts**: bars and a line in one chart, a second value axis |
| 6 | **A time axis**: dates as categories, ticks at days, months, quarters, years |
| 7 | **Annotations**: values on the marks, reference lines (a target, an average), notes |
| 8 | **With abap-pdf**: every chart placed in a PDF in a workflow, with nothing skipped |
| 9 | **Documentation**: README for what exists, a demo class |

## Open questions

- **Missing values**: ABAP has no null. Is an initial value a zero or a gap in a line? A flag per
  series, a second component that says "no value", or a value that stands for none?
- **Text widths**: the table is that of Helvetica, the font abap-pdf draws with. A browser
  without Helvetica takes Arial or another sans-serif - close, not equal. How much room is left
  for that, and how are scripts without Latin letters measured?
- **Numbers by the user's settings**: decimal and group separators come from the caller. Should
  the defaults follow the user's settings in the system, which needs a system call?
- **Rotated labels**: abap-pdf places a text at the transformed point but does not turn it, so
  every text stays horizontal. Long category labels are wrapped, shortened or thinned out instead
  - is that enough, or should abap-pdf learn to turn text?
- **A second writer**: which one is worth it - drawing straight onto a page of abap-pdf, or HTML
  with the SVG inline?

## License

MIT - see [LICENSE](LICENSE).
