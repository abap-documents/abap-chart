# TODO

The tasks this repository is built by, in their order. [README.md](README.md) says what the
result is; this file says how to get there. It is written so that it can be worked through
without further questions.

## How to work with this list

- **One task, one pull request.** Tick the task in the same change.
- **In the order given.** A task may rely on everything above it.
- **Everything is in English**: code, comments, commit messages, documentation.
- **A task is done when its "Done when" holds and `npm test` is green.** Say which checks ran.
  What runs without an SAP system proves that the code parses, lints and runs under the
  transpiler - not that a system activates it.
- **Where a task leaves a choice open**, take the simplest that meets "Done when" and write the
  decision into `AGENTS.md` under "Decisions".
- **Names are fixed here**, see "Names". Do not invent others.
- **Do not widen the scope.** What README lists under "Not supported" stays out.

## Names

| Object | Name | Contents |
| --- | --- | --- |
| Facade | `zabapdoc_cl_adoc_chart` | `svg( )`, `draw( )`, `read( )`, the types of the configuration and of the data |
| Drawing interface | `zabapdoc_if_adoc_chart_draw` | `begin( )`, `line( )`, `rect( )`, `path( )`, `text( )`, `end( )` and the type of a style |
| SVG writer | `zabapdoc_cl_adoc_chart_svg` | Implements the drawing interface, returns the SVG |
| Text metrics interface | `zabapdoc_if_adoc_chart_font` | `width( )` and `height( )` of a text - for a caller with real metrics |
| Text widths | `zabapdoc_cl_adoc_chart_text` | The table of character widths, implements the metrics interface; fitting a text into a width |
| Numbers | `zabapdoc_cl_adoc_chart_format` | A number as text: decimals, separators, prefix and suffix |
| Scales | `zabapdoc_cl_adoc_chart_scale` | Linear scale with "nice" ticks; bands for categories |
| Colours | `zabapdoc_cl_adoc_chart_color` | The default palette, a colour per series, the text colour on a fill |
| Axes | `zabapdoc_cl_adoc_chart_axis` | A value axis and a category axis: room, ticks, labels, grid lines |
| Legend | `zabapdoc_cl_adoc_chart_legend` | The legend: room, rows, entries |
| Layout | `zabapdoc_cl_adoc_chart_layout` | Title, legend and axes take their room; the plot is what is left |
| Bar chart | `zabapdoc_cl_adoc_chart_bar` | Vertical and horizontal, grouped and stacked |
| Line chart | `zabapdoc_cl_adoc_chart_line` | Line, and area (phase 4) |
| Pie chart | `zabapdoc_cl_adoc_chart_pie` | Pie, and donut (phase 4) |
| Scatter chart | `zabapdoc_cl_adoc_chart_point` | Points by two values (phase 4) |
| Combined chart | `zabapdoc_cl_adoc_chart_combo` | Bars and lines in one plot, a second value axis (phase 5) |
| Time axis | `zabapdoc_cl_adoc_chart_time` | Dates on an axis: ticks and labels (phase 6) |
| Annotations | `zabapdoc_cl_adoc_chart_note` | Value labels, reference lines, notes (phase 7) |
| Demo | `zabapdoc_cl_adoc_chart_demo` | Sample data and one chart of every type (phase 9) |
| Context | `zabapdoc_cl_adoc_chart_ctx` | Copy of the context class of abap-util/technical-api |
| Exception | `zabapdoc_cx_adoc_chart_error` | Copy of the exception of abap-util/technical-api |
| System calls | `zabapdoc_cl_adoc_chart_sys` | Only if a call is missing in technical-api: one small method per call |

A class or interface name has at most 30 characters, a table name at most 16. The context copy
is `..._ctx`: under the first prefix of the family a name ending in `_context` had 31. The prefix can be swapped as a
whole later (`npm run rename` checks that every class still lints after the swap) - so build
with these.

## Rules that hold for every task

1. `main` is Standard ABAP from 7.50 on and ABAP Cloud; the branch `702` is generated. Never
   commit to `702`, never commit downported source to `main`.
2. No statement that only one of the two language versions knows. Never `RETURNING` together
   with `EXPORTING` or `CHANGING` in one method.
3. **No SAP API in the classes.** Everything system-specific goes through
   `zabapdoc_cl_adoc_chart_ctx`. Look a call up in technical-api's `API.md` before writing it.
   A call it lacks goes into `zabapdoc_cl_adoc_chart_sys`, one small method per call, and is
   listed under "Needed in technical-api" in `AGENTS.md` with the signature it should get there.
4. **No dependency.** abapGit installs this repository alone. Nothing under `src/` names a class
   of abap-pdf. What is taken over from a sibling is a renamed copy, with its notice in
   `LICENSES-THIRD-PARTY.txt` in the same change.
5. **The SVG is the subset abap-pdf reads.** The SVG writer writes only the elements and
   attributes listed in `AGENTS.md` ("The SVG subset"), each as `zabapdoc_cl_adoc_pdf_svg`
   of abap-pdf reads it. A new element or attribute is checked against that class first and
   added to the list in the same change.
6. **No text is turned.** abap-pdf places a turned text at the turned point but writes it
   horizontally - labels are wrapped, shortened or thinned out instead.
7. **Numbers come from tests, not from memory**: the ticks of a range, the width of a text, the
   path of a slice. Every computed number that a picture depends on has a unit test.
8. String literals use backticks; `xsdbool( )`; `NEW #( )`.
9. Every public method has ABAP Doc and a unit test.
10. No file, comment or commit names who wrote it or how; sample data is made up (`ACME GmbH`,
    `Example AG`).

## 0 - The repository

- [x] **0.1 Build setup.** Take the setup of
  [abap-documents/abap-pdf](https://github.com/abap-documents/abap-pdf) as the template: `package.json`
  with its scripts (`lint`, `lint:cloud`, `rename`, `auto_transpile`, `unit`, `test`,
  `downport`), `abaplint.jsonc`, `.github/abaplint/` (ABAP Cloud, 7.02, rename), `node/setup/`,
  `.abapgit.xml`, `.gitignore`.
  *Done when:* `npm ci && npm test` is green with one placeholder class under `src/`.
- [x] **0.2 Workflows.** As abap-pdf has them: the lints for Standard ABAP and ABAP Cloud, the
  rename check, the transpiled unit tests as `main` ships and after the downport, the push of
  the downport to the branch `702`, the lint of `702`. Every action pinned to a commit sha with
  the tag as a comment.
  *Done when:* all workflows that run on a pull request are green. `auto_downport` and
  `ABAP_702` run only after a push to `main` (or to `702`) and cannot be checked on a pull
  request.
- [x] **0.3 The context class.** Take over `zabapdoc_cl_adoc_chart_ctx` and
  `zabapdoc_cx_adoc_chart_error` as copies from abap-util/technical-api, trimmed to the methods
  the classes here name - with `.github/scripts/vendor-context.mjs`, `.github/abap-util.json`
  and the workflow `sync` as in abap-pdf. The copies are never edited here. The exception needs
  the context class even where the charts need no system call.
  *Done when:* the script reproduces the copies, and the sync check fails for a change made
  only here.
- [x] **0.4 `LICENSES-THIRD-PARTY.txt`.** The notice and licence of technical-api for the copies.
- [x] **0.5 `AGENTS.md` and `CLAUDE.md`.** `AGENTS.md` is the single source of truth: what the
  repository is, the classes, the rules above, the SVG subset abap-pdf reads, build and
  checks, the decisions taken. `CLAUDE.md` only points to it.
  *Done when:* the SVG subset in `AGENTS.md` names, for every element and attribute, where
  `zabapdoc_cl_adoc_pdf_svg` reads it.

## 1 - The core

- [x] **1.1 `zabapdoc_if_adoc_chart_draw`.** The drawing interface: `begin( width height title
  description )`, `line( )`, `rect( )`, `path( )`, `text( )`, `end( )`. A style says fill,
  stroke, stroke width, font size, bold and the anchor of a text (`start`, `middle`, `end`); a
  colour is `#RRGGBB` or empty for none. A path is a table of segments: move, line, circular arc,
  close - enough for slices and markers, and nothing that only SVG knows. Coordinates are in
  pixels from the top left; a text stands on its baseline.
  *Done when:* the interface has ABAP Doc for every method and type, and a test double in a
  test class records the calls.
- [x] **1.2 `zabapdoc_cl_adoc_chart_svg`.** Implements the drawing interface and returns the
  SVG as a string: the root with `xmlns`, `width`, `height`, `viewBox` and `role="img"`,
  `<title>` and `<desc>` first, then the shapes in the order they were drawn. Numbers with at
  most 2 decimals, a dot and no exponent; text escaped with the five entities of XML (the
  only ones abap-pdf decodes); line breaks and control characters become a blank.
  *Done when:* unit tests compare the SVG of every method, of a text with `<`, `&`, quotes and
  a line break, and of negative and fractional coordinates; every element and attribute written
  is in the subset of `AGENTS.md`.
- [x] **1.3 Text widths.** `zabapdoc_if_adoc_chart_font` with `width( val size bold )` and
  `height( size )`; `zabapdoc_cl_adoc_chart_text` implements it with the widths of Helvetica
  and Helvetica-Bold for the printable ASCII characters (taken over from abap-pdf, with the
  notice of the font metrics) and one average width for every other character. `fit( val width
  size bold )` shortens a text with `...` to a width; `wrap( val width size bold lines )` breaks
  it at blanks into at most that many lines, the last one shortened.
  *Done when:* tests check the width of known strings against the AFM values, the fitting at the
  edge (one character more does not fit), a text that fits unchanged, an empty text, a word longer
  than the width.
- [x] **1.4 `zabapdoc_cl_adoc_chart_format`.** `ty_s_format` in the facade: decimals (fixed, or
  automatic: those of the tick step), decimal separator, group separator, prefix, suffix.
  `number( val format )` writes a number by it; `tick_decimals( step )` the decimals a step
  needs. No system call: the separators come from the caller, the defaults are `.` and none.
  *Done when:* tests cover 0, negative numbers, rounding half away from zero, group separators
  for millions, prefix and suffix, numbers up to 10^15 and down to 10^-6.
- [x] **1.5 `zabapdoc_cl_adoc_chart_scale`.** A linear scale: from a minimum, a maximum and a
  number of ticks wanted, the "nice" step (1, 2 or 5 times a power of ten), the domain rounded
  outward to it, the ticks, and `position( value )` in pixels. Options: the domain includes
  zero (bars do); a single value or all values equal still give a domain of two or more ticks.
  Ticks are computed as integers times the step, so no tick reads `0.30000000000000004`. A band
  scale for categories: the position and width of a band, with padding.
  *Done when:* tests check the ticks of given ranges: 0 to 100, 0 to 7, -35 to 80, -80 to -10,
  0 to 0, one value (42), 0.001 to 0.009, 1.5 to 1.6, 0 to 1 000 000 000 000 and -2.5e-5 to
  2.5e-5; and the bands of 1, 3 and 12 categories.
- [x] **1.6 `zabapdoc_cl_adoc_chart_color`.** The default palette: distinguishable for the
  common forms of colour blindness, and with the first three apart in greyscale (one dark, one
  light, one in between). `series( index palette )` gives the colour of a series, repeating the
  palette when there are more series; `on( fill )` the colour of a text on that fill (dark or
  white, by the luminance of the fill). The caller may give its own palette.
  *Done when:* tests check the cycle, a caller's palette, the text colour on dark and light
  fills, and the greyscale values of the first three default colours are 50 or more apart; the
  source of the colours is named in `AGENTS.md`.
- [x] **1.7 `zabapdoc_cl_adoc_chart_axis`.** A value axis (left or bottom) and a category axis
  (bottom or left): the room its labels need, the ticks, the labels, the grid lines, the zero
  line. Labels never overlap: a value axis takes fewer ticks until its labels fit; a category
  axis wraps a label at blanks into two lines, shortens it with `...`, and when even that does
  not fit shows only every n-th label.
  *Done when:* tests with fixed text widths check the room, the tick count for a short and a long
  axis, and the three steps of a category axis with 3, 12 and 60 categories and long labels.
- [x] **1.8 `zabapdoc_cl_adoc_chart_legend`.** Entries of a swatch and a label, side by side and
  wrapped into rows by the width at hand, below the plot; a label too long for a row is
  shortened. `height( )` says the room it takes, `draw( )` draws it.
  *Done when:* tests check one row, two rows, and a single entry wider than the chart.
- [x] **1.9 `zabapdoc_cl_adoc_chart_layout`.** The chart as boxes: a white background, the
  title on top (bold, shortened to the width), the legend below, the axes and their titles; the
  plot is what is left. Axis titles stand horizontally: the title of the value axis above it,
  that of the category axis below its labels.
  *Done when:* tests check the plot box with and without title, legend and axis titles, and that
  nothing is placed outside the chart for a chart of 200 x 120 pixels.
- [x] **1.10 The data.** `ty_s_config` in the facade: chart type, category component, series
  (component, label, colour), title, description, axis titles, width and height (default 640 x
  400), number format, palette, legend on or off, the flags `horizontal` and `stacked`.
  `zabapdoc_cl_adoc_chart=>read( data config )` reads any internal table into `ty_s_data`: the
  categories as text, the values of each series as numbers. Raises
  `zabapdoc_cx_adoc_chart_error` for an unknown component or a value that is no number.
  *Done when:* tests read tables with packed, integer, float and character components, an empty
  table, an unknown component and a value that is no number.

## 2 - The first charts

- [x] **2.1 Bar chart, vertical and grouped.** `zabapdoc_cl_adoc_chart=>svg( data config font )`
  returns the SVG, `draw( data config canvas font )` draws on any implementation of the drawing
  interface; the facade dispatches by type and raises for a type not built yet.
  `zabapdoc_cl_adoc_chart_bar` draws a band per category and a bar per series in it, from the
  zero line up or down. An empty table gives a chart that says "No data". The description
  (`<desc>`) is generated when the caller gives none: the type, the categories, the series and
  the range of the values.
  *Done when:* unit tests compare the SVG of samples - one series, three series, negative values,
  12 categories with long labels, an empty table - against expected files under `test/svg/`.
  An ABAP unit test cannot read a file of the repository (abapGit installs `src/` only): `npm
  run expected` writes the files into the test class, and `npm test` fails when the two differ.
  The samples are in one place - a local test class of the facade - for the unit tests and the
  scripts.
- [x] **2.2 Stacked bars.** Positive values stacked up from zero, negative values down from
  zero, per category.
  *Done when:* expected files for a stack of three series, and one with negative values.
- [x] **2.3 Horizontal bars.** Categories on the left, values along the bottom - grouped and
  stacked; long category labels shortened to at most a third of the chart.
  *Done when:* expected files for grouped and stacked horizontal bars with long labels.
- [x] **2.4 `zabapdoc_cl_adoc_chart_line`.** A line per series through the centre of each
  band, a marker on every point - circle, square, triangle, diamond, by series, so that the
  series stay apart in greyscale. The value axis includes zero.
  *Done when:* expected files for one and four series, negative values, and a single category.
- [x] **2.5 `zabapdoc_cl_adoc_chart_pie`.** The first series, one slice per category, clockwise
  from the top; a percentage in a slice where it fits, in the text colour of `on( )`; the legend
  names every category with its percentage. Zero values are left out, negative values raise.
  *Done when:* expected files for 3 and 8 slices, one slice of 100 %, and very small slices;
  a test checks the arc of a slice.
- [x] **2.6 The example of README** runs as a unit test, and its SVG is an expected file.

## 3 - The check in a workflow

- [x] **3.1 `.github/scripts/chart-render.mjs`** writes the SVG of every sample with the
  transpiled classes into a folder and checks each file: parsed as XML; every element and
  attribute in the subset of `AGENTS.md`; rendered to PNG by one pinned renderer (an exact
  version in `package.json`) with a metric-compatible sans-serif font; every text inside the
  picture and no two texts overlapping, measured by that renderer.
  *Done when:* the script runs with `npm run render` and fails for a file broken on purpose.
- [x] **3.2 Workflow `chart_render.yaml`** runs the script on every pull request and push to
  `main` and uploads the SVG and PNG files as the artifact `chart-render`. Every run also gives
  the checks files broken on purpose (not well-formed, outside the subset, a text cut off, two
  texts on each other) and fails unless all of them are rejected.
  *Done when:* the workflow is green and its artifact holds a picture of every sample.
- [x] **3.3 Looked at.** Every picture of 3.2 looked at by a person: labels cut off or
  overlapping, bars outside the plot, a legend on the plot are defects and are fixed in their
  class, with a test that would have caught them.
  *Done when:* `AGENTS.md` says which run was looked at and what was fixed.

## 4 - The remaining chart types

- [x] **4.1 Area.** `type-area` in `zabapdoc_cl_adoc_chart_line`: the area between the line
  and zero filled in a lighter tint of the series colour (no transparency - abap-pdf and print
  both lose it), stacked when `stacked` is set.
  *Done when:* expected files for one series, three stacked series, negative values.
- [x] **4.2 Donut.** `type-donut` in `zabapdoc_cl_adoc_chart_pie`: a ring of a width the
  caller may set; the total in the middle, formatted.
  *Done when:* expected files for 3 and 8 slices; a test checks the path of a ring segment.
- [x] **4.3 `zabapdoc_cl_adoc_chart_point`.** A scatter chart: the category component is a
  number too (x), each series a set of points (y); two value axes; markers by series as in 2.4.
  *Done when:* expected files for one and three series, negative values on both axes.
- [x] **4.4** The samples of phase 4 are in the check of 3.2 and looked at as in 3.3.

## 5 - Combined charts

- [ ] **5.1 `zabapdoc_cl_adoc_chart_combo`.** A type per series (bar or line) in one plot: the
  bars grouped as in 2.1, the lines through the centres of the bands.
  *Done when:* expected files for two bar series and one line.
- [ ] **5.2 A second value axis.** A series may name the right-hand axis; that axis gets its own
  scale, ticks and format. The legend says which axis a series belongs to.
  *Done when:* expected files for bars on the left and a line on the right axis, with ranges a
  thousand times apart.
- [ ] **5.3** Checked and looked at as in 3.2 and 3.3.

## 6 - A time axis

- [ ] **6.1 `zabapdoc_cl_adoc_chart_time`.** A category component of type `d` (or a timestamp)
  is a time axis: positions by date, not by row; ticks at days, weeks, months, quarters or years
  by the span; labels formatted by a pattern the caller may give (default ISO, `2027-01-15`).
  No calendar of the system is needed; if one is, it goes through the context class.
  *Done when:* tests check the ticks of a week, a quarter, three years, one day and a span
  across a leap day.
- [ ] **6.2 Lines and areas on a time axis**, with points at their dates.
  *Done when:* expected files for daily values of a month and monthly values of two years with
  gaps between the dates.
- [ ] **6.3** Checked and looked at as in 3.2 and 3.3.

## 7 - Annotations

- [ ] **7.1 Values on the marks.** On a bar (inside when it fits, above when not), on a point,
  formatted as the axis; left out where they would overlap.
  *Done when:* expected files for grouped and stacked bars and a line.
- [ ] **7.2 Reference lines.** A horizontal line at a value (a target, an average) with a label;
  the scale includes it.
  *Done when:* expected files for a line above and one below all values.
- [ ] **7.3 Notes.** A short text at a category and a value, with a leader line, placed where it
  does not cover a label.
  *Done when:* expected files for two notes.
- [ ] **7.4** Checked and looked at as in 3.2 and 3.3.

## 8 - Together with abap-pdf

- [x] **8.1 Every sample in a PDF.** A script outside `src/` checks out abap-pdf at a pinned
  commit, places the SVG of every sample on a page with `zabapdoc_cl_adoc_pdf_svg`, and fails
  when `skipped( )` names anything. The PDF is rendered to PNG and uploaded beside the pictures
  of 3.2.
  *Done when:* the workflow is green, and a sample with an element outside the subset makes it
  red.
- [x] **8.2 README.** The few lines of ABAP that place a chart in a PDF.

## 9 - Documentation

- [x] **9.1 README.** Replace the plan by the documentation of what exists: the chart types, the
  configuration, the format of numbers, the palette, the use with abap-pdf, what is not
  supported.
- [x] **9.2 `zabapdoc_cl_adoc_chart_demo`.** Sample data and one chart of every type, to try the
  classes with.

- [x] Add horizontal bars, waterfall, sparklines and KPI cards in native ABAP.
