// The layouts the tests use, as JavaScript would send them: `layouts.ts <folder>`.
import { writeFileSync } from 'node:fs';
import { join } from 'node:path';

import { islamicLayout } from '../../src/islamicLayout';

const folder = process.argv[2];
if (!folder) throw new Error('Where to?');
for (const language of ['en', 'ar'] as const) {
  writeFileSync(join(folder, `${language}.json`), JSON.stringify(islamicLayout(language)));
}
