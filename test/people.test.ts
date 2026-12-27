import assert from 'node:assert/strict';
import { test } from 'node:test';

import { islamicLayout } from '../src/islamicLayout';
import { people } from '../src/people';
import { except, short, spellings } from '../src/spellings';

const everyone = Object.entries(people).flatMap(([said, all]) =>
  all.map((one) => ({ ...one, said }))
);
const keys = new Set(
  islamicLayout('en')
    .pages.filter((page) => page.kind === 'words')
    .flatMap((page) => page.groups)
    .flatMap((group) => group.keys)
    .map((key) => key.id)
);

test('what is said after a name has a key, and so have the words that are spelled in other letters', () => {
  for (const id of [...Object.keys(people), ...Object.keys(spellings)]) assert.ok(keys.has(id), id);
});

test('everyone is here once, with names in more than one script and where they are from', () => {
  assert.equal(new Set(everyone.map((one) => one.who)).size, everyone.length);
  for (const { who, names, wikidata } of everyone) {
    assert.ok(names.length > 0, who);
    for (const item of wikidata) assert.match(item, /^Q\d+$/, who);
    if (names.some((name) => !/^\p{Script=Latin}/u.test(name))) assert.ok(wikidata.length > 0, who);
  }
});

test('no name, spelling or short form is given twice', () => {
  const written = [
    ...everyone.flatMap((one) => one.names),
    ...Object.values(spellings).flat(),
    ...except,
  ];
  for (const all of [written, short]) {
    const twice = all.filter((one, index) => all.indexOf(one) !== index);
    assert.deepEqual(twice, []);
  }
});
