# Changelog

## 0.6.1

Fixes.

- A colour of a series or of the palette that is not `#RRGGBB` raises `zabapdoc_cx_adoc_chart_error`. It was written into the SVG as it stood: a name such as `red` or a short form such as `#ABC` gave a picture outside of what abap-pdf reads, and a quotation mark in it gave further attributes or no XML at all. **Migration**: write every colour as `#` and six hexadecimal digits; upper and lower case are both taken.
- A value axis that does not start at zero - a scatter chart - no longer ends with an overflow for a narrow range of large numbers (3 000 000 000 to 3 000 000 003): the number of the first tick was held as a whole number of 4 bytes.
- The description of a chart (`<desc>`) no longer says `values from 0 to 0` for values that differ beyond the second decimal (0.0001 to 0.0003): it keeps the decimals that tell the smallest and the largest value apart. Decimals fixed by the caller stay.
- The trend report shortens a title that is wider than the picture with `...`, and the titles of its two scales to half the width each. A long title ran out of the picture, and two long scale titles were written on each other. The `<title>` element keeps the whole title.

## 0.6.0

Add horizontal bars, waterfall, sparklines and KPI cards in native ABAP.

## 0.5.0

SVG charts and a dated combination report with separate scales and explicit gaps.

This is the first tagged version. There is no earlier tagged API to migrate from.

## API and update policy

Start with zabapdoc_cl_adoc_chart, zabapdoc_cl_adoc_chart_trend. Public methods and types documented for these entry points and the objects they return are the supported integration surface. Context copies, test classes, demos and build scripts are internal.

Versions follow Semantic Versioning. During 0.x, incompatible API changes require a minor version bump and migration notes. Patches retain the documented API. From 1.0, incompatible changes require a major version bump. Pin a tag when installing with abapGit.

Install a release by its tag `vX.Y.Z`, or by `vX.Y.Z-702` for the matching generated 7.02 source. The build checks syntax and runs transpiled ABAP Unit tests. SAP system activation and runtime behavior are unverified.
