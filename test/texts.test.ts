import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { test } from 'node:test';

import { plain, spell, withoutMarks } from './spelling';
import { markdown } from '../scripts/sources';
import { honorifics, letters, phrases, sources } from '../src/texts';

const all = Object.values(honorifics).flat();

test('the Arabic of an honorific and how it’s said are the same words, letter for letter', () => {
  for (const { arabic, latin } of all) {
    assert.deepEqual(arabic.split(' ').map(plain), latin.split(' ').map(spell), latin);
  }
});

// The transliteration doesn't tell one alif from another, or tāʾ marbūṭah from tāʾ. Their place in the word does.
test('alif maqṣūrah and tāʾ marbūṭah end a word, and alif maddah begins one', () => {
  for (const { arabic, latin } of all) {
    assert.doesNotMatch(arabic, /[\u0649\u0629](?! |$)/u, latin);
    assert.doesNotMatch(arabic, /(?<!(?:^| )\u0648?)\u0622/u, latin);
  }
});

test('a sign that Unicode writes out stands for the same words', () => {
  for (const { sign, arabic } of all) {
    const words = sign?.normalize('NFKC');
    if (words && words !== sign) assert.equal(words, arabic);
  }
});

test('honorifics have no vowels, and every word of a phrase has them', () => {
  for (const { arabic } of all) assert.equal(arabic, withoutMarks(arabic));
  for (const { arabic } of phrases) {
    for (const word of arabic.split(' ')) assert.notEqual(word, withoutMarks(word));
  }
});

test('each honorific of a row is told apart by another word', () => {
  for (const [group, row] of Object.entries(honorifics)) {
    const apart = row.map((one) => one.latin.split(' ')[one.apart]);
    assert.ok(!apart.includes(undefined), group);
    assert.equal(new Set(apart).size, row.length, group);
  }
});

test('every text has a source, and every source is used', () => {
  const texts = [...all, ...phrases];
  for (const text of texts) {
    assert.ok(text.sources.length > 0, text.latin);
    assert.ok(text.meaning, text.latin);
  }
  assert.deepEqual(new Set(texts.flatMap((text) => text.sources)), new Set(Object.keys(sources)));
});

test('the letters fill five rows of ten, each once', () => {
  const characters = Object.values(letters).flat();
  assert.equal(letters.alphabet.length, 28);
  assert.equal(characters.length, 50);
  assert.equal(new Set(characters).size, 50);
});

test('SOURCES.md is up to date (npm run sources)', () => {
  assert.equal(readFileSync(new URL('../SOURCES.md', import.meta.url), 'utf8'), markdown);
});
