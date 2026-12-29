# AGENTS.md

Single source of truth for whoever changes this repository: charts computed in plain ABAP and
written as SVG - for a report in a PDF, an e-mail attachment, a document - without an add-on, a
cloud service or a front end. [README.md](README.md) says what the result is,
[TODO.md](TODO.md) lists the tasks it is built by, in their order. Everything is in English:
code, comments, commit messages, documentation.

## The classes

| Object | Name | Contents |
| --- | --- | --- |
| Facade | `zabapdoc_cl_adoc_chart` | `svg( )`, `draw( )`, `read( )`, `describe( )`, `compact( )`, the types of the configuration and of the data |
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
| Line chart | `zabapdoc_cl_adoc_chart_line` | Line and area |
| Pie chart | `zabapdoc_cl_adoc_chart_pie` | Pie and donut |
| Scatter chart | `zabapdoc_cl_adoc_chart_point` | Points by two values |
| Trend report | `zabapdoc_cl_adoc_chart_trend` | Dated columns and a line with a scale each, a fixed picture |
| Combined chart | `zabapdoc_cl_adoc_chart_combo` | Bars and lines in one plot, a second value axis (phase 5) |
| Time axis | `zabapdoc_cl_adoc_chart_time` | Dates on an axis (phase 6) |
| Annotations | `zabapdoc_cl_adoc_chart_note` | Value labels, reference lines, notes (phase 7) |
| Demo | `zabapdoc_cl_adoc_chart_demo` | Sample data and one chart of every type |
| Context | `zabapdoc_cl_adoc_chart_ctx` | Copy of the context class of abap-util/technical-api |
| Exception | `zabapdoc_cx_adoc_chart_error` | Copy of the exception of abap-util/technical-api |
| System calls | `zabapdoc_cl_adoc_chart_sys` | Only if a call is missing in technical-api |

The names are fixed by TODO.md; do not invent others. A class or interface name has at most 30
characters (the context copy is `..._ctx`, see "Decisions"), a table name at most 16. The
prefix can be swapped as a whole (`npm run rename` checks that every class still lints after the
swap `zabapdoc_<type>_adoc_` -> `znamespace_<type>_`, tables `zabapdoc_` -> `znamespace_`).

## How a chart is made

The core computes, a writer draws. The facade reads the internal table into categories and
series, the layout gives the title, the legend and the axes their room, the scales map values
to pixels, and the chart class draws its marks - all against `zabapdoc_if_adoc_chart_draw`.
`zabapdoc_cl_adoc_chart_svg` implements that interface; a second writer implements it too and
needs no change in the core.

- **Coordinates** are pixels of the picture, from the top left; a text stands on its baseline.
- **Text widths** come from `zabapdoc_if_adoc_chart_font`: by default the widths of Helvetica,
  the font abap-pdf draws an SVG text in; a caller with real metrics passes its own.
- **No text is turned.** abap-pdf places a turned text at the turned point but writes it
  horizontally. Long labels are wrapped, shortened with `...` or thinned out instead; the title
  of a value axis stands above it, not along it.
- **No transparency, no dashes, no gradients**: abap-pdf draws none of them as a browser does
  (see the subset below). A lighter area is a lighter colour.

## The SVG subset

The SVG writer writes only what `zabapdoc_cl_adoc_pdf_svg` of
[abap-pdf](https://github.com/abap-documents/abap-pdf) reads, so that every chart can be placed in a
PDF as it is. Checked against abap-pdf at `71680a371b078e2f4ae4a3965694b867db82a0ba`; the
method named is the one of `zabapdoc_cl_adoc_pdf_svg` that reads it.

| Element | Attributes | Where abap-pdf reads it |
| --- | --- | --- |
| `svg` | `width`, `height`, `viewBox` | `create( )`: the size from `viewBox` (four numbers), else from `width` and `height` |
| `svg` | `xmlns`, `role`, `font-family` | not read - for browsers and screen readers; the root keeps the state of `draw( )` (black fill, no stroke) whatever it says. abap-pdf draws every text in Helvetica, the family `font-family` names first |
| `title`, `desc` | - (text only) | `draw( )` skips both with everything inside |
| `rect` | `x`, `y`, `width`, `height` | `shape( )`, `WHEN 'rect'` - nothing for a width or height of 0 |
| `line` | `x1`, `y1`, `x2`, `y2` | `shape( )`, `WHEN 'line'` - stroked only, never filled |
| `path` | `d` with `M`, `L`, `A`, `Z` (upper case, absolute) | `shape( )`, `WHEN 'path'` -> `path( )`, `tokens( )`, `arc( )` |
| `text` | `x`, `y` | `draw( )`: where the words start; the baseline is `y` |
| `rect`, `line`, `path`, `text` | `fill` | `state_of( )` -> `color( )`: `#RRGGBB` or `none` |
| `rect`, `line`, `path` | `stroke`, `stroke-width` | `state_of( )` -> `color( )`, `number( )` |
| `text` | `font-size`, `font-weight`, `text-anchor` | `state_of( )`: the size, bold when `bold`, `start` / `middle` / `end` |

How the values are written, so that `attribute( )` and `numbers( )` of abap-pdf read them:

- An attribute is written ` name="value"`: one blank before the name, no blank around `=`,
  double quotes. `attribute( )` finds it by exactly that.
- Numbers have at most 2 decimals, a dot, a minus sign in front and no exponent.
- Colours are `#RRGGBB` in upper case, or `none`. A shape without `fill` would be filled black,
  so `fill="none"` is written where nothing is filled.
- Text content is escaped with the five entities `&lt;` `&gt;` `&amp;` `&quot;` `&apos;`,
  which `scan( )` decodes; no numeric character references. A line break or another control
  character becomes a blank (`scan( )` would make it one anyway).
- Every element stands on a line of its own, `<title>` and `<desc>` first, then the shapes in the
  order they were drawn. No `<g>`, no `style` attribute, no CSS, no `<defs>`.

Not written, because abap-pdf does not draw it or draws it otherwise: `opacity`, `fill-opacity`,
`stroke-opacity`, `stroke-dasharray`, `transform` on text (the text is not turned), gradients,
patterns, clip paths, markers, `<use>`, `<image>`, `<tspan>`, `dominant-baseline`, CSS classes.

A new element or attribute is checked against `zabapdoc_cl_adoc_pdf_svg` first and added to
this table in the same change; the check of phase 3 rejects whatever is not in it.

## What it needs: the context class

The classes reach the system only through a context class and raise one exception - both are
technical-api's, and this repository carries copies:

| Here | Master in technical-api |
| --- | --- |
| `zabapdoc_cl_adoc_chart_ctx` - trimmed to what the classes here name | `zabaputil_cl_util_util_context` |
| `zabapdoc_cx_adoc_chart_error` | `zabaputil_cx_util_util_error` |

- **The copies are never edited here.** A fix or a method the classes need is made in
  technical-api (with its test there) and taken over with
  `npx adoc-vendor-context <technical-api checkout>`: it keeps the members the
  classes here and their tests name (`zabapdoc_cl_adoc_chart_ctx=>name`), the
  `class_constructor` and everything those name in turn - and what the exception needs - under
  the names of this repository. Then move `commit` in `.github/abap-util.json` to the
  technical-api commit they were taken from.
- The charts are arithmetic and strings; the exception is what needs the context class (its
  texts, its report). Before writing a system call, look it up in technical-api's `API.md`. Run
  the script again whenever a class here names a new member of the context class - the copy
  holds only what is named.
- The workflow `sync` checks the copies against that commit with technical-api's `sync-check`
  (a change made only here fails) and reports what its `main` has more.
- Nothing else is a dependency: abapGit installs this repository alone. Nothing under `src/`
  names a class of abap-pdf.

### Needed in technical-api

What the classes here need and the context class lacks. Until it is added there (with its test)
and taken over, it lives in ONE class of this repository, `zabapdoc_cl_adoc_chart_sys`, one
small method per missing call - no system call anywhere else. Each entry names the signature it
should get in technical-api.

- (none yet)

## The work of others

`LICENSES-THIRD-PARTY.txt` lists what of the work of others is **in** this repository, with its
notice and its licence. **Whoever takes something over adds it there in the same change.** What
the charts are only checked with in a workflow (the renderer, the font) is no part of the
repository and is not listed there.

## Build & Validation

```bash
npm ci
npm run lint                  # Standard ABAP (v750)
npm run lint:cloud            # ABAP Cloud
npm run rename                # the prefix swap: zabapdoc_<type>_adoc_ -> znamespace_<type>_, 0 issues
npm run auto_transpile        # ABAP -> JS
npm run unit                  # the unit tests in Node.js
npm test                      # all of the above, and the expected files in sync
npm run samples               # after auto_transpile: the SVG of every sample into test/svg/
npm run expected              # test/svg/*.svg into the test class of zabapdoc_cl_adoc_chart
npm run render                # after auto_transpile: every sample checked and rendered into output/render/
npm run downport              # rewrites src/ to 7.02 syntax - never commit the result
```

**Samples and expected files.** The sample charts are in `ltcl_samples` of the test class of
`zabapdoc_cl_adoc_chart`: `names( )` lists them, `svg( name )` draws one - one place for the
unit tests and the scripts. A new sample is added there, and nowhere else. The unit test
compares the SVG of every sample with `test/svg/<name>.svg`. An ABAP unit test cannot read
them (abapGit installs `src/` only), so `npm run expected` writes them into
`ltcl_samples=>expected( )`, between `" BEGIN GENERATED` and `" END GENERATED`; `npm test`
fails when the two differ. A change of the classes that changes a chart: `npm run
auto_transpile && npm run samples` writes the files anew - look at the pictures (see "The
render check"), read the diff, then `npm run expected`.

**The render check.** `npm run render` (`.github/scripts/chart-render.mjs <folder>`, after
`npm run auto_transpile`) writes the SVG of every sample and checks it: parsed as XML (saxes,
strict); within the subset of "The SVG subset" - elements, attributes, the form of every
value, the way a tag is written, no character references (the script holds the subset as a
table; a change of the subset changes both, in one commit); rendered by @resvg/resvg-js,
the exact version of `package.json`, with Liberation Sans (metric-compatible with Helvetica
and Arial): every text measured alone on its glyphs must lie inside the picture and no two
texts may overlap; the shapes must lie inside the picture. It writes `<name>.png` beside each
SVG and `report.txt`, and exits 1 on any finding. Every run first gives the checks four files
broken on purpose (not well-formed, outside the subset, a text cut off, two texts on each
other) and fails unless each is rejected for its reason. The fonts are those of the Debian
package `fonts-liberation` (`/usr/share/fonts/truetype/liberation`, or `--fonts <dir>`).
A green check is no proof of a good picture: look at the pictures when a chart changes.

**The PDF check.** `node .github/scripts/chart-pdf.mjs <abap-pdf checkout> <folder>` places
every `<name>.svg` of the folder (what `npm run render` wrote) on an A4 page of its own with
`zabapdoc_cl_adoc_pdf_svg` of abap-pdf and writes `<name>.pdf` and `report-pdf.txt`. A chart
fails when abap-pdf raises or `skipped( )` names anything - abap-pdf would leave a part of the
picture out. Every run first gives it an SVG with a gradient, broken on purpose, and fails
unless `skipped( )` names it. The abap-pdf checkout needs `npm ci && npm run auto_transpile`
first; it is no dependency - nothing under `src/` names it.

`npm run downport` rewrites `src/` in place: run it on a copy, or restore `src/` with git
afterwards.

**The downport and conditions.** The downport computes an expression of a condition that
needs a helper variable (`sqrt( CONV f( 10 ) )`) in a statement before the condition - for an
`ELSEIF` that is the end of the branch before, so the value is not there when the `ELSEIF` is
reached. Compute such a value before the `IF`. `test_unit (702)` runs the unit tests after
the downport and catches it.

**The rules of abaplint.** `abaplint.jsonc` names every rule of the installed version: on, on with
an option, or `false` with the reason beside it. A rule that finds something in the copies of
technical-api excludes those two files. After an update of `@abaplint/cli`, add its new rules the
same way.

CI on every pull request and push to `main`: the lints for Standard ABAP and ABAP Cloud
(`ABAP_STANDARD`, `ABAP_CLOUD`), the rename check (`test_rename`), the transpiled unit tests
twice (`test_unit`: as `main` ships and after the downport, linted at v702) and `sync`.
`auto_downport` pushes the downport to the branch `702` on every push to `main`, `ABAP_702`
lints it. Every action is pinned to a commit sha with the tag as a comment.

`chart_render` (pull request and push to `main`) runs the render check on the runner: it
downloads the package `fonts-liberation` 1:2.1.5-3 from the Ubuntu archive, checks it by its
sha256 and unpacks the fonts from it (not those of the runner image), transpiles, runs
`chart-render.mjs` and uploads the SVG and PNG files and `report.txt` as the artifact
`chart-render`, also when the check fails. To move the font, change version, URL and sha256
in the `env` of the workflow together and say so in the change. After the render check the
workflow checks out abap-pdf at `ABAP_PDF_COMMIT`, transpiles it, runs `chart-pdf.mjs` on the
files of the render check and turns each PDF page into `<name>-pdf.png` with poppler's
`pdftoppm` (the runner's, installed if missing - only the pictures depend on it, not the
check). Locally the fonts of the
same package version, installed, give the same glyphs.

What runs without an SAP system proves that the code parses, lints and runs under the
transpiler - not that a system activates it. Say which checks ran.

## Where the numbers come from

- **Character widths** of `zabapdoc_cl_adoc_chart_text`: the AFM files of Helvetica and
  Helvetica-Bold (Adobe Core 14), as `zabapdoc_cl_adoc_pdf_font_std` of abap-pdf holds them;
  the characters 32 to 126. Notice in `LICENSES-THIRD-PARTY.txt`.
- **The default palette** of `zabapdoc_cl_adoc_chart_color`: the qualitative schemes of the
  SRON technical note on colour schemes for data (SRON/EPS/TN/09-002) - "high contrast" for
  the first three colours (`#004488`, `#DDAA33`, `#BB5566`: designed to stay apart for the
  common forms of colour blindness and in greyscale print), then five of "muted" (`#88CCEE`,
  `#117733`, `#882255`, `#999933`, `#AA4499`). Colour values only - no text or code of the
  note. In greyscale (ITU-R BT.601 weights) the first three are 55, 172 and 117 - a unit
  test keeps them 50 or more apart; from the fourth on series differ by colour alone, a line
  chart adds the shape of its markers.
- **Text on a fill**: light or dark by the contrast ratio of WCAG 2 (relative luminance with
  the sRGB curve).

## Rules

1. **Releases**: `main` is Standard ABAP from 7.50 on and ABAP Cloud; the branch `702` is
   generated - never commit to it, never commit downported source to `main`.
2. **No statement that only one of the two language versions knows; never `RETURNING`
   together with `EXPORTING` or `CHANGING`** in one method (`mix_returning`): it does not
   compile before 7.40.
3. **No SAP API in the classes** - everything system-specific goes through
   `zabapdoc_cl_adoc_chart_ctx`; a call it lacks goes into `zabapdoc_cl_adoc_chart_sys` and is
   listed under "Needed in technical-api".
4. **No dependency** - abapGit installs this repository alone. What is taken over from a sibling
   is a renamed copy, with its notice in `LICENSES-THIRD-PARTY.txt` in the same change.
5. **The SVG is the subset abap-pdf reads** - see "The SVG subset".
6. **No text is turned** - see "How a chart is made".
7. **Numbers come from tests, not from memory**: the ticks of a range, the width of a text, the
   path of a slice. Every computed number a picture depends on has a unit test.
8. String literals use backticks; `xsdbool( )`; `NEW #( )`.
9. Every public method has ABAP Doc and a unit test.
10. **One task, one change**, in the order of TODO.md, the task ticked in the same change. Where
    a task leaves a choice open, take the simplest that meets its "Done when" and write the
    decision under "Decisions".
11. Do not widen the scope: what README lists under "Not supported" stays out.
12. No file, comment or commit names who wrote it or how; sample data is made up (`ACME GmbH`,
    `Example AG`).

## Decisions

Choices TODO.md left open, and what was taken.

- **The context copy (0.3)** is named `zabapdoc_cl_adoc_chart_ctx`: under the first prefix of
  the family the name ending in `_context` had 31 characters, and the name kept `_ctx` when the
  prefix became `zabapdoc_<type>_adoc_` (one character shorter). It is taken over
  although the charts make no system call: the exception of the family needs it.
- **The drawing interface (1.1)**: coordinates and sizes are `f`; a colour is `#RRGGBB` and
  empty means none - for a fill as for a stroke, and for a text too (a text always gets its
  colour). An arc is circular (one radius): slices, rings and markers need no more, and a
  second writer has less to translate. The test double `ltd_canvas` in the test class of the
  facade writes every call down as a line.
- **The SVG writer (1.2)**: `font-family="Helvetica, Arial, sans-serif"` on the root, so a
  browser draws the texts in the font their widths were measured in, or the nearest; abap-pdf
  draws Helvetica anyway. A colour is written in upper case. A stroke without a width gets
  `stroke-width="1"` written out. `text-anchor` is written for `middle` and `end` only.
  Numbers are rounded to hundredths by the assignment to a packed number (half away from
  zero), so `0.125` is `0.13`.
- **Text widths (1.3)**: only the printable ASCII characters (32 to 126) have their own
  width; every other character counts 556 (bold 611) per 1000 of the size - the width of a
  digit, near the average of Latin letters -, those of East Asian scripts and full-width forms
  1000 (`is_wide( )` compares the code unit with the ends of the ranges, characters of the
  source that keep their code when a tool normalises it). A character is found in a constant string of the
  95 characters, so no code page conversion (a system call) is needed. `fit( )` cuts at a
  character, not between the halves of a surrogate pair, and drops blanks before `...`; it finds
  the length by halving, which takes for granted that a start is not wider than a longer one; `wrap( )` breaks at blanks only. The height of a
  line is 1.2 times the size, the height of a capital `cap_height` (0.718, the CapHeight of
  the AFM) - what labels are centred on.
- **Numbers (1.4)**: `ty_s_format` has `decimals` with a flag `fixed` - an initial format
  must give sensible numbers, and 0 decimals is a real choice. Without `fixed`, an axis passes
  the decimals of its step and a value is written with at most 2 decimals, trailing zeros
  dropped. The sign stands before the prefix (`-$5`). The whole part and the decimals are
  rounded apart, each as a whole number of at most 16 digits - the transpiler holds a packed
  number as a JavaScript number, which is exact up to 2^53 only; a number of 10^21 or more
  raises. A rounding at the ninth decimal comes first, so `1.005` is `1.01`.
- **Scales (1.5)**: the step is the one of 1, 2 or 5 times a power of ten nearest to the raw
  step on a logarithmic scale (bounds at the square roots of 2, 10 and 50), so the number of
  ticks is near the count wanted, not at most that. A single value, or all values equal, is
  shown against zero (42 gives 0 to 50); nothing but zero gives 0 to 1. A quotient within
  10^-9 of a whole number counts as one when the domain is rounded outward. The bands have a
  padding of a fifth by default, half on each side.
- **Colours (1.6)**: besides the palette, the colours of what is not data are fixed
  constants (`ink`): background white, title `#222222`, text `#444444`, axis and zero line
  `#666666`, grid `#DDDDDD`. A caller's palette replaces the default as a whole; it is used
  as given, in its order, and repeated.
- **Layout (1.9)**: a margin of 12 all round; the title bold in 16 pixels, centred, a line
  and a gap of 10 below it; the legend at the bottom with a gap of 10 above, at most half
  of the room below the title (the rest of the entries is counted: `+12`); the title of the
  left axis bold in 12 at the left margin above the plot, that of the bottom axis centred
  under the plot below the labels - both shortened to the width. The plot leaves room for the
  labels of both axes and for what they reach beyond its ends (the top label of a value axis,
  the last label of a bottom value axis). The axes are fitted three times to the plot - the
  room of one changes the length of the other - and once more to the final plot. A plot never
  gets a width or height below 1; in a very small picture labels may then crowd, but nothing
  leaves the picture. The background is a white rectangle over the whole picture.
- **Bar chart and facade (2.1)**: `svg( )` draws on a new `zabapdoc_cl_adoc_chart_svg`,
  `draw( )` does the work on any canvas: the defaults (640 x 400, the type in upper case, the
  text widths of Helvetica), `read( )`, `begin( )` with the description, the chart, `end( )`.
  A type that is not built raises before anything is drawn. A table without rows gives the
  background, the title and `No data` in the middle. The value axis of bars always includes
  zero. A bar of zero is not drawn; bars of a group stand a pixel apart when they are wider
  than 4. The legend is shown for more than one series unless `no_legend` is set. The
  description, when the caller gives none: the type, the number of categories with the first
  and the last, the series by label, the smallest and the largest value in the caller's
  format - with the decimals of a step as large as their distance when two decimals would
  write both alike (0.0001 to 0.0003), unless the caller fixed the decimals.
- **Line chart (2.4)**: lines 2 pixels wide through the centres of the bands; the value axis
  includes zero, as for bars. All lines are drawn first, then all markers, so no line covers a
  marker. A marker is a path filled in the colour of its series with a white outline: circle,
  square, triangle, diamond by series, repeated from the fifth. The legend shows a short line
  with the marker for a line chart (`marker` of the legend entry). A single category gives
  markers only - a line needs two points.
- **Pie chart (2.5)**: the first series only; a slice per category takes the colour of the
  category's place in the palette (a pie has one series, so the colours go by category), with
  a white outline that parts it from the next. A slice is a path of move, line, arc, close; a
  slice of 100 % is a whole circle of two half arcs, and one of 99 % or more has two arcs as
  well: the ends of a single one would round to nearly - or exactly - the same point, and an
  arc between equal points is not drawn. The percentage (0 decimals, the caller's
  decimal separator, `<1 %` below a half, `>99 %` where a slice short of the circle would round to 100) stands at 65 % of the radius when the box of the
  text, 2 pixels larger all round, lies inside the slice - within the circle and within its
  angles; else only the legend has it. The legend names every slice as `Category (42 %)`.
  Zero values are left out of slices and legend; a negative value raises with its category;
  all zero gives `No data`. The radius is half the shorter side of the area less 4 pixels.
- **The render check (3.1)**: the renderer is resvg (@resvg/resvg-js) - a library of
  npm, pinned by its exact version and the integrity hash of `package-lock.json`, so the run
  here and in the workflow is the same, and it measures the glyphs it draws (`getBBox( )`).
  A text is measured alone, in an SVG of its own with the root's size and font family; two
  texts overlap when their glyph boxes share more than half a pixel each way. XML is parsed
  with saxes (strict XML 1.0, no undefined entities) - a dev dependency, as the renderer; no
  ABAP depends on either.
- **The workflow (3.2)**: the font is the package `fonts-liberation` 1:2.1.5-3, downloaded
  from the Ubuntu archive and pinned by its sha256. The first run took the fonts of the runner
  image and checked them by the sha256 of the files: `LiberationSans-Regular.ttf` of the image
  is not the one of the package, so the image's fonts are not used. The files broken on purpose are part of
  every run of the script, so the workflow needs no step of its own for them.
- **Donut (4.2)**: in the pie class; `hole` of the configuration is the hole in per cent of
  the radius (1 to 95, 55 when 0). A segment of the ring is one path: along the outer circle
  clockwise, a line in, back along the inner circle; a whole ring is the outer circle
  clockwise and the inner one the other way round - empty under the nonzero rule, which
  abap-pdf fills by (it does not know the even-odd rule). The percentages stand in the middle
  of the ring where they fit; in the hole the total of the series, bold in 16 and written in
  the caller's format, with the label of the series below - left out where the hole is too
  small for them.
- **Scatter (4.3)**: `zabapdoc_cl_adoc_chart_point`; the categories, read as text, are
  turned back into numbers (`positions( )`) - one that is no number raises. Each series gives
  one point per row. Both axes are value axes without zero forced in, each padded by 2 % of
  the span beyond the outermost points before the ticks are rounded, so that no marker sits
  on the edge of the plot. The line at zero (or the nearest end of a domain) is drawn on both
  axes. The legend shows the marker alone (`points` of the legend entry). The description
  counts points per series instead of naming a first and a last category.
- **Every sample in a PDF (8.1)**: a step of `chart_render`, not a workflow of its own, so
  the PDFs and their pictures land in the same artifact as the pictures of the render check.
  abap-pdf is pinned to the commit the SVG subset was checked against
  (`71680a371b078e2f4ae4a3965694b867db82a0ba`). A page is A4 landscape, the chart 770 pt wide
  at 36 pt from the top left. The case "broken on purpose" is a gradient - an element that
  `skipped( )` names; an element abap-pdf does not know at all it ignores without a word, so
  the subset check of the render check stays the first guard.
- **README (9.1)**: the documentation of what exists replaces the plan - install, the example
  (still `ltcl_samples=>readme( )`), the chart types with pictures from `test/svg/` (GitHub
  shows an SVG of the repository as an image), the configuration and the number format as
  tables, colours, how labels fit, PDF, other outputs, accessibility, the classes, what is not
  supported, the checks. The phases and open questions of the plan live on in TODO.md.
- **The demo (9.2)**: `zabapdoc_cl_adoc_chart_demo` has its own made-up data (months,
  shares, points), `chart( type )` - one chart of each type, its configuration the example of
  how such a chart is asked for - and `charts( )`. It implements no console interface of the
  system (that would be an SAP API in the classes). The six demo charts are samples too
  (`demo-<type>`), so the expected files, the render check and the PDF check cover them.
- **The prefix `zabapdoc_<type>_adoc_`**: every object took it in one change, the rest of each
  name unchanged. The copies of technical-api keep coming from its originals, which are still
  named `zabaputil_cl_util_util_context` and `zabaputil_cx_util_util_error`
  (`.github/abap-util.json` maps them). abap-pdf took the same prefix at the commit
  `chart_render` pins (`f759d2a`); the workflow, its scripts and the prose call abap-pdf's
  classes by those names (`zabapdoc_cl_adoc_pdf...`).
- **Placeholder of task 0.1**: the facade itself, with a constant `product` (a constant called
  `name` does not transpile - it clashes with the `name` of a JavaScript class).
