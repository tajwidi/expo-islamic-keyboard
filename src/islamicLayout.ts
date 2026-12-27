import type { KeyboardLayout, KeyboardGroup, KeyboardKey, KeyboardSuggestions } from './layout.js';
import { names, type Language, type Names } from './names.js';
import { people } from './people.js';
import { and, except, short, spellings } from './spellings.js';
import { honorifics, letters, phrases, type Honorific } from './texts.js';

/** The languages the keys have names in. */
export const LANGUAGES = Object.keys(names) as readonly Language[];

/** ﷺ, the one honorific that iOS draws as one sign wherever it's read. */
const SIGN = '\uFDFA';

const RIGHT_TO_LEFT: ReadonlySet<Language> = new Set(['ar', 'fa', 'ur']);

/** Languages with a script of their own have no use for ā or ḥ. Their bar holds more honorifics instead. */
const OWN_SCRIPT: ReadonlySet<Language> = new Set([...RIGHT_TO_LEFT, 'bn', 'ja']);

/** The honorifics on that bar, the most used first. */
const MOST_USED = [
  'ʿalayhi s-salām',
  'raḍiya llāhu ʿanhu',
  'raḍiya llāhu ʿanhā',
  'subḥānahu wa-taʿālā',
  'raḥimahu llāh',
];

/** The letters a transliteration of Arabic needs. iOS's keyboards hide a few of them under a long press and lack the rest. */
const TRANSLITERATION: readonly KeyboardKey[] = [
  ...['ā', 'ī', 'ū'].map(withCapital),
  { id: 'ʿ', face: 'ʿ', label: 'ʿayn' },
  { id: 'ʾ', face: 'ʾ', label: 'hamzah' },
  ...['ḥ', 'ṣ', 'ḍ', 'ṭ', 'ẓ'].map(withCapital),
];

/** In every language at once: people write in more than one. */
const suggestions: KeyboardSuggestions = {
  names: Object.fromEntries(
    Object.entries(people).map(([said, all]) => [said, all.flatMap((one) => one.names)])
  ),
  spellings,
  short,
  except,
  and,
  forms: [
    {
      him: 'raḍiya llāhu ʿanhu',
      her: 'raḍiya llāhu ʿanhā',
      both: 'raḍiya llāhu ʿanhumā',
      them: 'raḍiya llāhu ʿanhum',
    },
    {
      him: 'ʿalayhi s-salām',
      her: 'ʿalayhā s-salām',
      both: 'ʿalayhimā s-salām',
      them: 'ʿalayhimu s-salām',
    },
    {
      him: 'raḥimahu llāh',
      her: 'raḥimahā llāh',
      both: 'raḥimahumā llāh',
      them: 'raḥimahumu llāh',
    },
  ],
};

function withCapital(letter: string): KeyboardKey {
  return { id: letter, face: letter, capital: letter.toUpperCase(), label: letter };
}

/**
 * The standard keyboard, named in `locale`: a language (`'fr'`) or a locale (`'fr-CA'`). In a language it has no names
 * for, it's in English.
 *
 * It's plain data. To change it, copy it:
 *
 * ```ts
 * const layout = islamicLayout('en');
 * const withoutPhrases = {
 *   ...layout,
 *   pages: layout.pages.filter((page) => page.id !== 'phrases'),
 * };
 * ```
 */
export function islamicLayout(locale: Language | (string & {})): KeyboardLayout {
  const language = languageOf(locale);
  const name = names[language];
  const rightToLeft = RIGHT_TO_LEFT.has(language);

  const row = (title: string, said: readonly Honorific[]): KeyboardGroup => ({
    title,
    columns: 4,
    keys: said.map((one) => honorific(one, title, name, rightToLeft)),
  });
  const groups = [
    row(name.allah, honorifics.allah),
    row(name.prophet, honorifics.prophet),
    row(name.prophets, honorifics.prophets),
    row(name.companions, honorifics.companions),
    row(name.dead, honorifics.dead),
  ];
  const all = groups.flatMap((group) => group.keys);

  return {
    first: { ...groups[1]!.keys[0]!, label: name.prophet },
    bar: OWN_SCRIPT.has(language)
      ? { kind: 'words', keys: MOST_USED.flatMap((id) => all.filter((key) => key.id === id)) }
      : { kind: 'letters', keys: TRANSLITERATION },
    pages: [
      { id: 'blessings', title: name.blessings, kind: 'words', groups },
      {
        id: 'phrases',
        title: name.phrases,
        kind: 'words',
        groups: [
          {
            columns: 2,
            keys: phrases.map(({ arabic, latin }) => ({
              id: latin,
              face: arabic,
              arabic,
              // A reader of Arabic letters doesn't need to be told how it's said.
              ...(rightToLeft ? {} : { caption: latin, said: latin, label: latin }),
            })),
          },
        ],
      },
      {
        id: 'letters',
        title: name.letters,
        kind: 'letters',
        groups: [
          {
            columns: 10,
            keys: [
              ...[...letters.alphabet, ...letters.forms].map(letter),
              ...letters.marks.map(mark),
              ...letters.punctuation.map(letter),
            ],
          },
        ],
      },
    ],
    names: { open: name.keyboard, close: name.back, space: name.space, delete: name.delete },
    suggestions,
    rightToLeft,
  };
}

function languageOf(locale: string): Language {
  const [language] = locale.toLowerCase().split(/[-_]/);
  return LANGUAGES.find((one) => one === language) ?? 'en';
}

/** The key shows the one-piece sign and writes the words: for the newer signs, iOS shows an empty box. */
function honorific(said: Honorific, title: string, name: Names, rightToLeft: boolean): KeyboardKey {
  const caption = captionOf(said, name, rightToLeft);
  const face = said.sign ?? said.arabic.split(' ').reverse().join('\n');
  return {
    id: said.latin,
    face,
    ...(face === SIGN ? {} : { writes: said.arabic }),
    caption,
    said: rightToLeft ? said.arabic : said.latin,
    arabic: said.arabic,
    // In Arabic letters, the caption is one of the words that were just read.
    label: rightToLeft ? title : `${title}, ${caption}`,
  };
}

/** What tells a key apart from the others in its row: whom it's for, or else one of its words. */
function captionOf(said: Honorific, name: Names, rightToLeft: boolean): string {
  if (rightToLeft) return said.arabic.split(' ')[said.apart]!;
  if (said.whom) return name[said.whom];
  // After another word the article loses its vowel (ʿalayhi ṣ-ṣalātu). Alone, it has it back: aṣ-ṣalātu.
  return said.latin.split(' ')[said.apart]!.replace(/^(\p{L})-\1/u, 'a$&');
}

function letter(character: string): KeyboardKey {
  return { id: character, face: character, arabic: character };
}

/** A vowel mark stands on ◌, the sign for "any letter". */
function mark(character: string): KeyboardKey {
  return { id: character, face: `◌${character}`, writes: character, arabic: character };
}
