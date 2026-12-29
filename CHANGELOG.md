# Changelog

## 0.6.1

Fixes.

- A colour of a series or of the palette that is not `#RRGGBB` raises `zabapdoc_cx_adoc_chart_error`. It was written into the SVG as it stood: a name such as `red` or a short form such as `#ABC` gave a picture outside of what abap-pdf reads, and a quotation mark in it gave further attributes or no XML at all. **Migration**: write every colour as `#` and six hexadecimal digits; upper and lower case are both taken.
- A value axis that does not start at zero - a scatter chart - no longer ends with an overflow for a narrow range of large numbers (3 000 000 000 to 3 000 000 003): the number of the first tick was held as a whole number of 4 bytes.
- The description of a chart (`<desc>`) no longer says `values from 0 to 0` for values that differ beyond the second decimal (0.0001 to 0.0003): it keeps the decimals that tell the smallest and the largest value apart. Decimals fixed by the caller stay.
- The trend report shortens a title that is wider than the picture with `...`, and the titles of its two scales to half the width each. A long title ran out of the picture, and two long scale titles were written on each other. The `<title>` element keeps the whole title.
- A slice of a pie or donut of nearly 100 % is drawn. With one in a million left over, the two ends of its arc were the same point in the SVG, and a viewer drew nothing; from 99 % on the slice now has two arcs.
- A control character in a title, a label or a category - a form feed out of an old text - becomes a blank. Only line breaks and tabs did; any other one made the SVG unreadable as XML.
- `read( )` numbers the rows of a hashed table when no category is given. Every category was `0`, and an error named row 0.
- The description of a pie or donut names the one series it shows and the range of its values. It named every series of the configuration.
- The trend report raises for a date that is none, such as `20260230`. It sorted between its neighbours, and the columns came out with a negative width.
- `compact( )` shortens a label to its room with `...`. It was cut after 16 characters without a sign, however narrow, and wide ones ran into the bar.
- A sparkline of `compact( )` runs from its smallest to its largest amount. It started at zero, so 100 to 102 was a flat line at the top. `kind` and `theme` may be written in lower case; a `kpi` gave an empty string.
- The trend report has a white background, as the charts of `svg( )` have. Its dark texts were unreadable on a dark page.
- A slice of a pie or donut that is nearly the whole circle shows `>99 %`. It showed `100 %` next to a slice of `<1 %`.
- A legend takes at most half of the room below the title. Entries beyond it are counted at the end of its last row (`+12`). The legend of a pie with some dozens of categories left no room for the pie and ran out of the picture.
- Chinese, Japanese and Korean characters and full-width letters are measured as a full square each. They were measured as wide as a digit, so labels overlapped and ran into the bars of `compact( )`.
- A shortened text is not cut inside a character of two halves, such as an emoji. The half left over made the SVG invalid UTF-8.
- An axis whose decimals are fixed takes steps these decimals can write. 0 to 2 without decimals had the labels `0`, `1`, `1`, `2`, `2`. Where no step can be written, the decimals of the caller stay.
- Numbers of a horizontal value axis that are too wide even for a single step are no longer written over each other: every label that would overlap the one before it is left out.
- The trend report writes the numbers of a scale smaller when they are wider than the room beside the plot. They were cut at the edge of the picture from about 12 digits on.
- Shortening a very long text is much faster.

## 0.6.0

Add horizontal bars, waterfall, sparklines and KPI cards in native ABAP.

## 0.5.0

SVG charts and a dated combination report with separate scales and explicit gaps.

This is the first tagged version. There is no earlier tagged API to migrate from.

## API and update policy

Start with zabapdoc_cl_adoc_chart, zabapdoc_cl_adoc_chart_trend. Public methods and types documented for these entry points and the objects they return are the supported integration surface. Context copies, test classes, demos and build scripts are internal.

Versions follow Semantic Versioning. During 0.x, incompatible API changes require a minor version bump and migration notes. Patches retain the documented API. From 1.0, incompatible changes require a major version bump. Pin a tag when installing with abapGit.

Install a release by its tag `vX.Y.Z`, or by `vX.Y.Z-702` for the matching generated 7.02 source. The build checks syntax and runs transpiled ABAP Unit tests. SAP system activation and runtime behavior are unverified.
