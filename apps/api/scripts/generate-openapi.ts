import { readFile, writeFile } from 'node:fs/promises';
import { buildOpenApiDocument } from '../src/openapi/document.js';

const target = new URL('../../../docs/openapi.json', import.meta.url);
const content = `${JSON.stringify(buildOpenApiDocument(), null, 2)}\n`;

if (process.argv.includes('--check')) {
  const current = await readFile(target, 'utf8').catch(() => '');
  if (current !== content) {
    console.error('docs/openapi.json is out of date. Run: npm run openapi -w @kafalati/api');
    process.exit(1);
  }
} else {
  await writeFile(target, content);
}
