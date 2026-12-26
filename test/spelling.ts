/** How each letter of the transliteration is written in Arabic. */
const LETTERS = new Map(
  Object.entries({
    b: 0x628,
    t: 0x62a,
    j: 0x62c,
    ḥ: 0x62d,
    d: 0x62f,
    r: 0x631,
    z: 0x632,
    s: 0x633,
    ṣ: 0x635,
    ḍ: 0x636,
    ṭ: 0x637,
    ẓ: 0x638,
    ʿ: 0x639,
    f: 0x641,
    q: 0x642,
    k: 0x643,
    l: 0x644,
    m: 0x645,
    n: 0x646,
    h: 0x647,
    w: 0x648,
    y: 0x64a,
    ā: 0x627,
  }).map(([latin, arabic]) => [latin.normalize('NFC'), String.fromCodePoint(arabic)])
);
const ALIF = String.fromCodePoint(0x627);
const TA = String.fromCodePoint(0x62a);

/** An Arabic word without its vowels and other marks. */
export const withoutMarks = (word: string) => word.normalize('NFC').replace(/\p{M}|\u0640/gu, '');

/** The letters of a transliterated word, in Arabic. Short vowels and hamza aren't written. */
export function spell(latin: string): string {
  const word = latin
    .normalize('NFC')
    .toLowerCase()
    // Allah's name: it begins with an alif that isn't said here, and its long ā isn't written.
    .replace(/^ll(ā)h/u, 'āllh')
    // The article is said like the letter after it, and written as itself: s-salām.
    .replace(/(\p{L})-\1/gu, 'āl$1')
    // A doubled letter is written once.
    .replace(/(?<!^ā?)(\p{L})\1/gu, '$1');
  return [...word]
    .filter((character) => !/[aiu\u02be-]/u.test(character))
    .map((character) => {
      const letter = LETTERS.get(character);
      if (letter === undefined) throw new Error(`${latin}: no Arabic letter for ${character}`);
      return letter;
    })
    .join('');
}

/** An Arabic word as `spell` writes it: every alif alike, and tāʾ marbūṭah as a tāʾ. */
export const plain = (word: string) =>
  withoutMarks(word)
    .replace(/[\u0622\u0623\u0625\u0649\u0671]/gu, ALIF)
    .replace(/\u0629/gu, TA);
