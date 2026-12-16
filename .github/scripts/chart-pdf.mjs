#!/usr/bin/env node
/*
 * chart-pdf - every sample chart placed in a PDF with abap-pdf.
 *
 * The SVG writer writes only what zabaputil_cl_util_pdf_svg of abap-pdf
 * reads (AGENTS.md, "The SVG subset"). This script proves it on the real
 * class: it loads the transpiled classes of an abap-pdf checkout (run
 * `npm ci && npm run auto_transpile` there first), places every <name>.svg
 * of a folder - the files chart-render.mjs writes - on a page of its own,
 * A4 landscape, and writes <name>.pdf beside it. A chart fails when
 * zabaputil_cl_util_pdf_svg raises or when its skipped( ) names anything:
 * then abap-pdf would leave out a part of the picture.
 *
 * Before the samples, every run gives the check an SVG broken on purpose -
 * a gradient, which abap-pdf does not fill - and fails unless skipped( )
 * names it: a run cannot be green because the check saw nothing.
 *
 *   node .github/scripts/chart-pdf.mjs <abap-pdf checkout> <folder>
 *
 * abap-pdf is no dependency of this repository: nothing under src/ names it,
 * and the workflow checks it out at the commit chart_render.yaml pins.
 * Exit 1 on any finding.
 */
import fs from 'node:fs';
import path from 'node:path';
import { pathToFileURL } from 'node:url';

const [checkout, folder] = process.argv.slice(2);
if (!checkout || !folder) {
  console.error('usage: node .github/scripts/chart-pdf.mjs <abap-pdf checkout> <folder>');
  process.exit(2);
}
const output = path.resolve(checkout, 'node', 'output');
if (!fs.existsSync(path.join(output, 'init.mjs'))) {
  console.error('chart-pdf: run npm ci && npm run auto_transpile in the abap-pdf checkout first');
  process.exit(2);
}

const init = await import(pathToFileURL(path.join(output, 'init.mjs')).href);
await init.initializeABAP();
const load = async (name) => (await import(pathToFileURL(path.join(output, 'project', `${name}.clas.mjs`)).href))[name];
const pdfClass = await load('zabaputil_cl_util_pdf');
const svgClass = await load('zabaputil_cl_util_pdf_svg');

const str = (value) => {
  const result = new abap.types.String();
  result.set(value);
  return result;
};
const num = (value) => {
  const result = new abap.types.Float();
  result.set(value);
  return result;
};

// A4 landscape in points; the chart 36 pt from the top left, 770 pt wide
async function place(svgText) {
  const pdf = await pdfClass.create({ unit: str('pt'), format: str('A4'), orientation: str('L') });
  const page = await pdf.get().add_page();
  const svg = await svgClass.create({ val: str(svgText) });
  await svg.get().draw({ pdf, page, x: num(36), y: num(36), w: num(770) });
  const skipped = (await svg.get().skipped()).array().map((row) => row.get());
  const bytes = Buffer.from((await pdf.get().render()).get(), 'hex');
  return { skipped, bytes };
}

let failed = false;
const report = [];

const broken = '<svg xmlns="http://www.w3.org/2000/svg" width="200" height="100" viewBox="0 0 200 100">\n'
  + '<defs><linearGradient id="g"><stop offset="0" stop-color="#004488"/></linearGradient></defs>\n'
  + '<rect x="10" y="10" width="100" height="50" fill="url(#g)"/>\n</svg>\n';
const check = await place(broken);
const caught = check.skipped.length > 0;
report.push(`broken on purpose, a gradient: ${caught ? `rejected (skipped: ${check.skipped.join(', ')})` : 'NOT REJECTED'}`);
if (!caught) failed = true;

const files = fs.readdirSync(folder).filter((f) => f.endsWith('.svg')).sort();
if (files.length === 0) {
  report.push(`no SVG files in ${folder}`);
  failed = true;
}
for (const file of files) {
  const name = file.slice(0, -4);
  try {
    const { skipped, bytes } = await place(fs.readFileSync(path.join(folder, file), 'utf8'));
    fs.writeFileSync(path.join(folder, `${name}.pdf`), bytes);
    if (skipped.length) {
      report.push(`${name}: abap-pdf leaves out ${skipped.join(', ')}`);
      failed = true;
    } else {
      report.push(`${name}: ok, ${bytes.length} bytes`);
    }
  } catch (e) {
    report.push(`${name}: abap-pdf raised: ${e?.message ?? e}`);
    failed = true;
  }
}

report.push(`${files.length} samples placed in a PDF with abap-pdf from ${checkout}`);
fs.writeFileSync(path.join(folder, 'report-pdf.txt'), `${report.join('\n')}\n`);
console.log(report.join('\n'));
if (failed) {
  console.error('chart-pdf: findings - see above');
  process.exit(1);
}
