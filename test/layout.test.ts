import assert from 'node:assert/strict';
import { test } from 'node:test';

import { islamicLayout, LANGUAGES } from '../src/islamicLayout';
import type { KeyboardLayout, KeyboardKey } from '../src/layout';
import { names } from '../src/names';

const english = islamicLayout('en');
const written = (key: KeyboardKey) => key.writes ?? key.face;

function groupsOf(layout: KeyboardLayout, id: string) {
  const page = layout.pages.find((one) => one.id === id);
  assert.ok(page, id);
  return page.groups;
}
const keysOf = (layout: KeyboardLayout, id: string) =>
  groupsOf(layout, id).flatMap((group) => group.keys);

test('ﷺ comes first in every language, and is written as one sign', () => {
  for (const language of LANGUAGES) {
    const { first } = islamicLayout(language);
    assert.equal(first.face, '\ufdfa', language);
    assert.equal(written(first), '\ufdfa', language);
  }
});

test('every other honorific is written in words', () => {
  for (const key of keysOf(english, 'blessings')) {
    if (key.id === english.first.id) continue;
    assert.match(written(key), /^\p{Script=Arabic}+( \p{Script=Arabic}+)+$/u);
    assert.doesNotMatch(written(key), /[\ufb50-\ufdff]/u, key.id);
  }
});

test('without a sign, a key shows its words one under the other, Allah’s name on top', () => {
  const stacked = keysOf(english, 'blessings').filter((key) => key.face.includes('\n'));
  assert.deepEqual(
    stacked.map((key) => key.id),
    ['raḥimahā llāh', 'raḥimahumā llāh']
  );
  for (const { face, writes } of stacked) {
    assert.equal(face.split('\n').reverse().join(' '), writes);
  }
});

test('the bar has letters for a Latin script, with their capitals', () => {
  const { kind, keys } = english.bar;
  assert.equal(kind, 'letters');
  for (const { face, capital } of keys) {
    assert.equal(capital, /[ʿʾ]/u.test(face) ? undefined : face.toUpperCase());
  }
});

test('the bar has five honorifics for a script of its own', () => {
  for (const language of ['ar', 'fa', 'ur', 'bn', 'ja'] as const) {
    const { bar } = islamicLayout(language);
    assert.equal(bar.kind, 'words', language);
    assert.equal(bar.keys.length, 5, language);
  }
});

test('the keys of a row have different captions in every language', () => {
  for (const language of LANGUAGES) {
    for (const { title, keys } of groupsOf(islamicLayout(language), 'blessings')) {
      const captions = new Set(keys.map((key) => key.caption));
      assert.equal(captions.size, keys.length, `${language}: ${title}`);
    }
  }
});

test('every name is there in every language', () => {
  for (const language of LANGUAGES) {
    assert.deepEqual(Object.keys(names[language]), Object.keys(names.en), language);
    for (const [key, name] of Object.entries(names[language])) {
      assert.equal(name.trim(), name, `${language}: ${key}`);
      assert.ok(name, `${language}: ${key}`);
    }
  }
});

test('VoiceOver has Arabic to read for every key on a page', () => {
  for (const language of LANGUAGES) {
    for (const page of islamicLayout(language).pages) {
      for (const key of page.groups.flatMap((group) => group.keys)) {
        assert.ok(key.arabic, `${language}: ${key.id}`);
      }
    }
  }
  const her = keysOf(english, 'blessings').find((key) => key.id === 'raḍiya llāhu ʿanhā');
  assert.equal(her?.label, 'A Companion, her');
});

test('no two keys of a page share an id', () => {
  for (const page of english.pages) {
    const ids = page.groups.flatMap((group) => group.keys.map((key) => key.id));
    assert.equal(new Set(ids).size, ids.length, page.id);
  }
});

test('a locale finds its language, and an unknown one gets English', () => {
  assert.deepEqual(islamicLayout('fr-CA'), islamicLayout('fr'));
  assert.deepEqual(islamicLayout('ar_EG'), islamicLayout('ar'));
  assert.deepEqual(islamicLayout('sw'), english);
  assert.equal(islamicLayout('ur-PK').rightToLeft, true);
  assert.equal(english.rightToLeft, false);
});
