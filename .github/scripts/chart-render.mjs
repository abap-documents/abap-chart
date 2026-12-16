#!/usr/bin/env node
/*
 * chart-render - every sample chart checked as a file and as a picture.
 *
 * The unit tests compare the SVG of the samples with test/svg/; whether
 * that SVG is a good picture they cannot say. This script writes the SVG of
 * every sample with the transpiled classes (run `npm run auto_transpile`
 * first) - the samples of ltcl_samples, the local test class of
 * zabaputil_cl_util_chart - into a folder and checks each file:
 *
 *   1. parsed as XML (saxes, strict XML 1.0);
 *   2. within the SVG subset of AGENTS.md: the elements, the attributes, the
 *      form of their values, the way an attribute is written (` name="v"`),
 *      no character references - what zabaputil_cl_util_pdf_svg of abap-pdf
 *      reads;
 *   3. rendered by one pinned renderer (@resvg/resvg-js, the exact version
 *      of package.json) with Liberation Sans, a font with the metrics of
 *      Helvetica and Arial: every text inside the picture, no two texts on
 *      each other, every shape inside the picture - measured on the glyphs
 *      the renderer draws, not on the widths the classes assume.
 *
 * Beside each <name>.svg it writes <name>.png, and report.txt with every
 * finding. Before the samples, every run gives the checks four files broken
 * on purpose - not well-formed, outside the subset, a text cut off, two
 * texts on each other - and fails unless each is rejected for its reason:
 * a run cannot be green because a check matched nothing.
 *
 *   node .github/scripts/chart-render.mjs <folder> [--fonts <dir>]
 *
 * The fonts are LiberationSans-Regular.ttf and -Bold.ttf from <dir>
 * (default /usr/share/fonts/truetype/liberation, the Debian package
 * fonts-liberation). Exit 1 on any finding.
 */
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { SaxesParser } from 'saxes';
import { Resvg } from '@resvg/resvg-js';

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..', '..');
const args = process.argv.slice(2);
const folder = args.find((a, i) => !a.startsWith('--') && args[i - 1] !== '--fonts');
const fonts = args.includes('--fonts') ? args[args.indexOf('--fonts') + 1] : '/usr/share/fonts/truetype/liberation';
if (!folder) {
  console.error('usage: node .github/scripts/chart-render.mjs <folder> [--fonts <dir>]');
  process.exit(2);
}
const FONT_FILES = ['LiberationSans-Regular.ttf', 'LiberationSans-Bold.ttf'].map((f) => path.join(fonts, f));
for (const f of FONT_FILES) {
  if (!fs.existsSync(f)) {
    console.error(`chart-render: no font ${f} - install fonts-liberation or pass --fonts <dir>`);
    process.exit(2);
  }
}
const RENDER = {
  font: { loadSystemFonts: false, fontFiles: FONT_FILES, defaultFontFamily: 'Liberation Sans', sansSerifFamily: 'Liberation Sans' },
};

// ------------------------------------------------------------------ subset
// The SVG subset of AGENTS.md ("The SVG subset"): element -> attribute -> the
// form of its value. A change there is a change here, in the same commit.
const NUMBER = /^-?\d+(\.\d{1,2})?$/;
const COLOR = /^(#[0-9A-F]{6}|none)$/;
const PATH = /^M -?\d+(\.\d{1,2})? -?\d+(\.\d{1,2})?( (L -?\d+(\.\d{1,2})? -?\d+(\.\d{1,2})?|M -?\d+(\.\d{1,2})? -?\d+(\.\d{1,2})?|A -?\d+(\.\d{1,2})? -?\d+(\.\d{1,2})? 0 [01] [01] -?\d+(\.\d{1,2})? -?\d+(\.\d{1,2})?|Z))*$/;
const SUBSET = {
  svg: {
    xmlns: /^http:\/\/www\.w3\.org\/2000\/svg$/, width: NUMBER, height: NUMBER,
    viewBox: /^0 0 \d+(\.\d{1,2})? \d+(\.\d{1,2})?$/, role: /^img$/, 'font-family': /^Helvetica, Arial, sans-serif$/,
  },
  title: {},
  desc: {},
  rect: { x: NUMBER, y: NUMBER, width: NUMBER, height: NUMBER, fill: COLOR, stroke: COLOR, 'stroke-width': NUMBER },
  line: { x1: NUMBER, y1: NUMBER, x2: NUMBER, y2: NUMBER, stroke: COLOR, 'stroke-width': NUMBER },
  path: { d: PATH, fill: COLOR, stroke: COLOR, 'stroke-width': NUMBER },
  text: { x: NUMBER, y: NUMBER, 'font-size': NUMBER, 'font-weight': /^bold$/, 'text-anchor': /^(middle|end)$/, fill: COLOR },
};
// a tag as abap-pdf's attribute( ) finds its attributes: one blank before a
// name, no blank around =, double quotes
const TAG = /<([a-z]+)((?: [a-zA-Z][a-zA-Z0-9-]*="[^"<>]*")*)(\/?)>/g;

// ------------------------------------------------------------------ checks
function parse(svg) {
  const findings = [];
  const elements = [];
  const stack = [];
  const parser = new SaxesParser({ xmlns: false });
  parser.on('error', (e) => {
    findings.push({ kind: 'xml', text: `not well-formed: ${e.message}` });
    throw e;
  });
  parser.on('opentag', (node) => {
    const element = { name: node.name, attributes: node.attributes, text: '', parent: stack.at(-1)?.name };
    elements.push(element);
    stack.push(element);
  });
  parser.on('text', (text) => {
    if (stack.length) stack.at(-1).text += text;
  });
  parser.on('closetag', () => stack.pop());
  try {
    parser.write(svg).close();
  } catch {
    return { findings, elements: [] };
  }
  return { findings, elements };
}

function subset(svg, elements) {
  const findings = [];
  const bad = (text) => findings.push({ kind: 'subset', text });
  elements.forEach((element, index) => {
    const allowed = SUBSET[element.name];
    if (!allowed) return bad(`element <${element.name}> is not in the subset`);
    if (index === 0 && element.name !== 'svg') bad('the root is not <svg>');
    if (index > 0 && element.parent !== 'svg') bad(`<${element.name}> stands inside <${element.parent}>`);
    if (index === 1 && element.name !== 'title') bad('<title> is not the first element');
    if (index === 2 && element.name !== 'desc') bad('<desc> is not the second element');
    for (const [name, value] of Object.entries(element.attributes)) {
      if (!(name in allowed)) bad(`attribute ${name} of <${element.name}> is not in the subset`);
      else if (!allowed[name].test(value)) bad(`attribute ${name}="${value}" of <${element.name}> is not written as the subset says`);
    }
  });
  for (const m of svg.matchAll(/<[^!?/][^>]*>/g)) {
    TAG.lastIndex = 0;
    const tag = TAG.exec(m[0]);
    if (!tag || tag[0] !== m[0]) bad(`a tag not written as abap-pdf reads it: ${m[0].slice(0, 80)}`);
  }
  if (/&#/.test(svg)) bad('a character reference: abap-pdf decodes the five entities only');
  return findings;
}

function bbox(svg) {
  const box = new Resvg(svg, RENDER).getBBox();
  return box ? { x: box.x, y: box.y, width: box.width, height: box.height } : undefined;
}

function pictures(svg, elements) {
  const findings = [];
  const root = elements[0].attributes;
  const width = Number(root.width);
  const height = Number(root.height);
  const head = `<svg xmlns="http://www.w3.org/2000/svg" width="${root.width}" height="${root.height}" viewBox="${root.viewBox}" font-family="${root['font-family']}">`;
  const lines = svg.split('\n');
  const inside = (box, slack = 0.5) => box.x >= -slack && box.y >= -slack
    && box.x + box.width <= width + slack && box.y + box.height <= height + slack;

  // every text alone, measured on its glyphs
  const texts = [];
  for (const line of lines.filter((l) => l.startsWith('<text '))) {
    const box = bbox(`${head}${line}</svg>`);
    if (!box) continue;
    const label = line.replace(/<[^>]*>/g, '');
    texts.push({ label, box });
    if (!inside(box)) findings.push({ kind: 'cut', text: `text "${label}" leaves the picture: ${JSON.stringify(round(box))}` });
  }
  for (let i = 0; i < texts.length; i++) {
    for (let j = i + 1; j < texts.length; j++) {
      const a = texts[i].box;
      const b = texts[j].box;
      if (a.x < b.x + b.width - 0.5 && b.x < a.x + a.width - 0.5 && a.y < b.y + b.height - 0.5 && b.y < a.y + a.height - 0.5) {
        findings.push({ kind: 'overlap', text: `texts "${texts[i].label}" and "${texts[j].label}" overlap` });
      }
    }
  }

  // the shapes together, without the background
  const shapes = lines.filter((l) => /^<(rect|line|path) /.test(l));
  if (shapes.length > 1) {
    const box = bbox(`${head}${shapes.slice(1).join('')}</svg>`);
    if (box && !inside(box)) findings.push({ kind: 'cut', text: `shapes leave the picture: ${JSON.stringify(round(box))}` });
  }
  return { findings, texts: texts.length };
}

const round = (box) => Object.fromEntries(Object.entries(box).map(([k, v]) => [k, Math.round(v * 10) / 10]));

function check(svg) {
  const parsed = parse(svg);
  if (parsed.findings.length) return { findings: parsed.findings, texts: 0 };
  const findings = subset(svg, parsed.elements);
  if (parsed.elements[0]?.name !== 'svg') return { findings, texts: 0 };
  const rendered = pictures(svg, parsed.elements);
  return { findings: [...findings, ...rendered.findings], texts: rendered.texts };
}

// ------------------------------------------------------- broken on purpose
const HEAD = '<svg xmlns="http://www.w3.org/2000/svg" width="200" height="100" viewBox="0 0 200 100" role="img" font-family="Helvetica, Arial, sans-serif">\n<title>Broken</title>\n<desc>On purpose</desc>\n<rect x="0" y="0" width="200" height="100" fill="#FFFFFF"/>\n';
const TEXT = (x, y, val) => `<text x="${x}" y="${y}" font-size="12" fill="#444444">${val}</text>\n`;
const BROKEN = [
  { kind: 'xml', name: 'not well-formed', svg: `${HEAD}<text x="10" y="50" font-size="12" fill="#444444">open\n</svg>\n` },
  { kind: 'subset', name: 'outside the subset', svg: `${HEAD}<circle cx="50" cy="50" r="10" fill="#004488"/>\n<rect x="10" y="10" width="5" height="5" fill="#004488" opacity="0.5"/>\n</svg>\n` },
  { kind: 'cut', name: 'a text cut off', svg: `${HEAD}${TEXT(-20, 50, 'Cut off')}</svg>\n` },
  { kind: 'overlap', name: 'two texts on each other', svg: `${HEAD}${TEXT(10, 50, 'Revenue')}${TEXT(30, 52, 'Profit')}</svg>\n` },
];

let failed = false;
const report = [];
for (const broken of BROKEN) {
  const { findings } = check(broken.svg);
  const caught = findings.some((f) => f.kind === broken.kind);
  report.push(`broken on purpose, ${broken.name}: ${caught ? 'rejected' : 'NOT REJECTED'}`
    + findings.map((f) => `\n    ${f.kind}: ${f.text}`).join(''));
  if (!caught) failed = true;
}

// ------------------------------------------------------------------ samples
const output = path.join(ROOT, 'node', 'output');
if (!fs.existsSync(path.join(output, 'init.mjs'))) {
  console.error('chart-render: run npm run auto_transpile first');
  process.exit(2);
}
const init = await import(pathToFileURL(path.join(output, 'init.mjs')).href);
await init.initializeABAP();
const { ltcl_samples: samples } = await import(
  pathToFileURL(path.join(output, 'project', 'zabaputil_cl_util_chart.clas.testclasses.mjs')).href);
const str = (value) => {
  const result = new abap.types.String();
  result.set(value);
  return result;
};

fs.mkdirSync(folder, { recursive: true });
const names = (await samples.names()).array().map((row) => row.get());
let count = 0;
for (const name of names) {
  const svg = (await samples.svg({ name: str(name) })).get();
  fs.writeFileSync(path.join(folder, `${name}.svg`), svg);
  const { findings, texts } = check(svg);
  try {
    const png = new Resvg(svg, { ...RENDER, fitTo: { mode: 'zoom', value: 2 } }).render().asPng();
    fs.writeFileSync(path.join(folder, `${name}.png`), png);
  } catch (e) {
    findings.push({ kind: 'render', text: `not rendered: ${e.message}` });
  }
  report.push(`${name}: ${findings.length ? `${findings.length} finding(s)` : 'ok'}, ${texts} texts`
    + findings.map((f) => `\n    ${f.kind}: ${f.text}`).join(''));
  if (findings.length) failed = true;
  count++;
}

const fontNote = FONT_FILES.map((f) => path.basename(f)).join(', ');
report.push(`${count} samples, rendered by @resvg/resvg-js with ${fontNote} from ${fonts}`);
fs.writeFileSync(path.join(folder, 'report.txt'), `${report.join('\n')}\n`);
console.log(report.join('\n'));
if (failed) {
  console.error('chart-render: findings - see above');
  process.exit(1);
}
