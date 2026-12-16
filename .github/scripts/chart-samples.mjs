#!/usr/bin/env node
/*
 * chart-samples - the SVG of every sample chart, as the classes write it now.
 *
 * The samples are those of ltcl_samples, the local test class of
 * zabaputil_cl_util_chart - one place for the unit tests and for the
 * scripts. This script runs the transpiled classes (run `npm run
 * auto_transpile` first) and writes one file per sample, <name>.svg, into a
 * folder:
 *
 *   node .github/scripts/chart-samples.mjs <folder>
 *
 * `npm run samples` writes them into test/svg/, the expected files of the
 * unit tests: look at what changed, then `npm run expected` takes them into
 * the test class.
 */
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..', '..');
const folder = process.argv[2];
if (!folder) {
  console.error('usage: node .github/scripts/chart-samples.mjs <folder>');
  process.exit(2);
}
const output = path.join(ROOT, 'node', 'output');
if (!fs.existsSync(path.join(output, 'init.mjs'))) {
  console.error('chart-samples: run npm run auto_transpile first');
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
for (const name of names) {
  const svg = (await samples.svg({ name: str(name) })).get();
  if (!svg) throw new Error(`chart-samples: the sample ${name} has no SVG`);
  fs.writeFileSync(path.join(folder, `${name}.svg`), svg);
}
console.log(`chart-samples: ${names.length} files in ${folder}`);
