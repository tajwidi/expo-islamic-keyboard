// The keyboard's texts. Every one has its source, and `SOURCES.md` lists them for reading: run `npm run sources` after a
// change here. To correct a text, see CONTRIBUTING.md.

/** What is said after a name. */
export interface Honorific {
  /** The one-piece sign for it, shown on its key. Null where Unicode has none. */
  sign: string | null;
  /** Its words, without vowels, as they stand in a sentence. */
  arabic: string;
  /** How it's said. */
  latin: string;
  meaning: string;
  /** Which of its words tells it apart from the others in its row, counted from 0. */
  apart: number;
  /** Whom it's said for, where the words change with that. */
  whom?: 'him' | 'her' | 'both' | 'them';
  /** Keys of `sources`. */
  sources: readonly string[];
}

export interface Phrase {
  /** With its vowels. */
  arabic: string;
  latin: string;
  meaning: string;
  sources: readonly string[];
}

export interface Source {
  work: string;
  place?: string;
  url: string;
}

/** By whom they're said for. "dead" is someone who has died. */
export const honorifics: Record<
  'allah' | 'prophet' | 'prophets' | 'companions' | 'dead',
  readonly Honorific[]
> = {
  allah: [
    {
      sign: '﷾',
      arabic: 'سبحانه وتعالى',
      latin: 'subḥānahu wa-taʿālā',
      meaning: 'Glorified and exalted is He',
      apart: 0,
      sources: ['shinqiti-253-13'],
    },
    {
      sign: '﷿',
      arabic: 'عز وجل',
      latin: 'ʿazza wa-jall',
      meaning: 'Mighty and majestic is He',
      apart: 0,
      sources: ['shinqiti-253-13'],
    },
    {
      sign: 'ﷻ',
      arabic: 'جل جلاله',
      latin: 'jalla jalāluhu',
      meaning: 'Exalted is His majesty',
      apart: 0,
      sources: ['U+FDFB'],
    },
    {
      sign: '﵎',
      arabic: 'تبارك وتعالى',
      latin: 'tabāraka wa-taʿālā',
      meaning: 'Blessed and exalted is He',
      apart: 0,
      sources: ['muyassar-42-5'],
    },
  ],
  prophet: [
    {
      sign: 'ﷺ',
      arabic: 'صلى الله عليه وسلم',
      latin: 'ṣallā llāhu ʿalayhi wa-sallam',
      meaning: 'May Allah bless him and give him peace',
      apart: 3,
      sources: ['U+FDFA'],
    },
    {
      sign: '﵌',
      arabic: 'صلى الله عليه وآله وسلم',
      latin: 'ṣallā llāhu ʿalayhi wa-ālihi wa-sallam',
      meaning: 'May Allah bless him and his family and give him peace',
      apart: 3,
      sources: ['U+FDFA', 'abbad-123-5-title'],
    },
    {
      sign: '﵊',
      arabic: 'عليه الصلاة والسلام',
      latin: 'ʿalayhi ṣ-ṣalātu wa-s-salām',
      meaning: 'Blessings and peace be upon him',
      apart: 1,
      sources: ['ibn-baz-4-281'],
    },
  ],
  prophets: [
    {
      sign: '﵇',
      arabic: 'عليه السلام',
      latin: 'ʿalayhi s-salām',
      meaning: 'Peace be upon him',
      apart: 0,
      whom: 'him',
      sources: ['nawawi-656-end'],
    },
    {
      sign: '﵍',
      arabic: 'عليها السلام',
      latin: 'ʿalayhā s-salām',
      meaning: 'Peace be upon her',
      apart: 0,
      whom: 'her',
      sources: ['nawawi-656-end'],
    },
    {
      sign: '﵉',
      arabic: 'عليهما السلام',
      latin: 'ʿalayhimā s-salām',
      meaning: 'Peace be upon them both',
      apart: 0,
      whom: 'both',
      sources: ['nawawi-656'],
    },
    {
      sign: '﵈',
      arabic: 'عليهم السلام',
      latin: 'ʿalayhimu s-salām',
      meaning: 'Peace be upon them',
      apart: 0,
      whom: 'them',
      sources: ['muyassar-6-10'],
    },
  ],
  companions: [
    {
      sign: '﵁',
      arabic: 'رضي الله عنه',
      latin: 'raḍiya llāhu ʿanhu',
      meaning: 'May Allah be pleased with him',
      apart: 2,
      whom: 'him',
      sources: ['nawawi-655'],
    },
    {
      sign: '﵂',
      arabic: 'رضي الله عنها',
      latin: 'raḍiya llāhu ʿanhā',
      meaning: 'May Allah be pleased with her',
      apart: 2,
      whom: 'her',
      sources: ['sabuni-2-327'],
    },
    {
      sign: '﵄',
      arabic: 'رضي الله عنهما',
      latin: 'raḍiya llāhu ʿanhumā',
      meaning: 'May Allah be pleased with them both',
      apart: 2,
      whom: 'both',
      sources: ['nawawi-655'],
    },
    {
      sign: '﵃',
      arabic: 'رضي الله عنهم',
      latin: 'raḍiya llāhu ʿanhum',
      meaning: 'May Allah be pleased with them',
      apart: 2,
      whom: 'them',
      sources: ['abbad-123-5'],
    },
  ],
  dead: [
    {
      sign: '﵀',
      arabic: 'رحمه الله',
      latin: 'raḥimahu llāh',
      meaning: 'May Allah have mercy on him',
      apart: 0,
      whom: 'him',
      sources: ['nawawi-655'],
    },
    {
      sign: null,
      arabic: 'رحمها الله',
      latin: 'raḥimahā llāh',
      meaning: 'May Allah have mercy on her',
      apart: 0,
      whom: 'her',
      sources: ['aydarus-301'],
    },
    {
      sign: null,
      arabic: 'رحمهما الله',
      latin: 'raḥimahumā llāh',
      meaning: 'May Allah have mercy on them both',
      apart: 0,
      whom: 'both',
      sources: ['buhayri-2'],
    },
    {
      sign: '﵏',
      arabic: 'رحمهم الله',
      latin: 'raḥimahumu llāh',
      meaning: 'May Allah have mercy on them',
      apart: 0,
      whom: 'them',
      sources: ['faruqi-28'],
    },
  ],
};

export const phrases: readonly Phrase[] = [
  {
    arabic: 'بِسْمِ اللَّهِ',
    latin: 'Bismi llāh',
    meaning: 'In the name of Allah',
    sources: ['dua-000009'],
  },
  {
    arabic: 'الْحَمْدُ لِلَّهِ',
    latin: 'Al-ḥamdu li-llāh',
    meaning: 'All praise is for Allah',
    sources: ['dua-000119'],
  },
  {
    arabic: 'سُبْحَانَ اللَّهِ',
    latin: 'Subḥāna llāh',
    meaning: 'Glory be to Allah',
    sources: ['dua-000072'],
  },
  {
    arabic: 'اللَّهُ أَكْبَرُ',
    latin: 'Allāhu akbar',
    meaning: 'Allah is the greatest',
    sources: ['dua-000120'],
  },
  {
    arabic: 'لَا إِلَهَ إِلَّا اللَّهُ',
    latin: 'Lā ilāha illā llāh',
    meaning: 'There is no god but Allah',
    sources: ['dua-000160'],
  },
  {
    arabic: 'أَسْتَغْفِرُ اللَّهَ',
    latin: 'Astaghfiru llāh',
    meaning: 'I ask Allah for forgiveness',
    sources: ['dua-000067'],
  },
  {
    arabic: 'إِنْ شَاءَ اللَّهُ',
    latin: 'In shāʾa llāh',
    meaning: 'If Allah wills',
    sources: ['dua-000155'],
  },
  {
    arabic: 'مَا شَاءَ اللَّهُ',
    latin: 'Mā shāʾa llāh',
    meaning: 'What Allah has willed',
    sources: ['dua-000109', 'dua-000155'],
  },
  {
    arabic: 'جَزَاكَ اللَّهُ خَيْرًا',
    latin: 'Jazāka llāhu khayrā',
    meaning: 'May Allah reward you with good',
    sources: ['dua-000210'],
  },
  {
    arabic: 'السَّلَامُ عَلَيْكُمْ',
    latin: 'As-salāmu ʿalaykum',
    meaning: 'Peace be upon you',
    sources: ['dua-000174'],
  },
];

/** The Arabic letters: the alphabet in its order, the other forms of alif, hamza and tāʾ, the vowel marks, and the punctuation. */
export const letters: Record<'alphabet' | 'forms' | 'marks' | 'punctuation', readonly string[]> = {
  alphabet: [
    'ا',
    'ب',
    'ت',
    'ث',
    'ج',
    'ح',
    'خ',
    'د',
    'ذ',
    'ر',
    'ز',
    'س',
    'ش',
    'ص',
    'ض',
    'ط',
    'ظ',
    'ع',
    'غ',
    'ف',
    'ق',
    'ك',
    'ل',
    'م',
    'ن',
    'ه',
    'و',
    'ي',
  ],
  forms: ['ء', 'ى', 'أ', 'إ', 'آ', 'ٱ', 'ؤ', 'ئ', 'ة'],
  marks: ['َ', 'ِ', 'ُ', 'ْ', 'ّ', 'ً', 'ٍ', 'ٌ', 'ٰ', 'ٓ'],
  punctuation: ['،', '؛', '؟'],
};

/** Where the texts were taken from. */
export const sources: Record<string, Source> = {
  'shinqiti-253-13': {
    work: 'al-Shinqīṭī, Sharḥ Zād al-Mustaqniʿ',
    place: 'part 253, p. 13',
    url: 'https://app.turath.io/book/7696?print_page=253%2C13',
  },
  'U+FDFB': {
    work: 'Unicode, the sign U+FDFB written out',
    url: 'https://util.unicode.org/UnicodeJsps/character.jsp?a=FDFB',
  },
  'muyassar-42-5': {
    work: 'al-Tafsīr al-Muyassar',
    place: 'on 42:5',
    url: 'https://quran.com/42:5/tafsirs/ar-tafsir-muyassar',
  },
  'U+FDFA': {
    work: 'Unicode, the sign U+FDFA written out',
    url: 'https://util.unicode.org/UnicodeJsps/character.jsp?a=FDFA',
  },
  'abbad-123-5-title': {
    work: 'al-ʿAbbād, Sharḥ Sunan Abī Dāwūd',
    place: 'part 123, p. 5',
    url: 'https://app.turath.io/book/37052?print_page=123%2C5',
  },
  'ibn-baz-4-281': {
    work: 'Ibn Bāz, Fatāwā Nūr ʿalā al-Darb',
    place: 'vol. 4, p. 281',
    url: 'https://app.turath.io/book/107?print_page=4%2C281',
  },
  'nawawi-656-end': {
    work: 'al-Nawawī, al-Adhkār',
    place: 'p. 227',
    url: 'https://app.turath.io/book/10639?print_page=1%2C227',
  },
  'nawawi-656': {
    work: 'al-Nawawī, al-Adhkār',
    place: 'p. 227',
    url: 'https://app.turath.io/book/10639?print_page=1%2C227',
  },
  'muyassar-6-10': {
    work: 'al-Tafsīr al-Muyassar',
    place: 'on 6:10',
    url: 'https://quran.com/6:10/tafsirs/ar-tafsir-muyassar',
  },
  'nawawi-655': {
    work: 'al-Nawawī, al-Adhkār',
    place: 'p. 227',
    url: 'https://app.turath.io/book/10639?print_page=1%2C227',
  },
  'sabuni-2-327': {
    work: 'al-Ṣābūnī, Rawāʾiʿ al-Bayān',
    place: 'vol. 2, p. 327',
    url: 'https://app.turath.io/book/12347?print_page=2%2C327',
  },
  'abbad-123-5': {
    work: 'al-ʿAbbād, Sharḥ Sunan Abī Dāwūd',
    place: 'part 123, p. 5',
    url: 'https://app.turath.io/book/37052?print_page=123%2C5',
  },
  'aydarus-301': {
    work: 'al-ʿAydarūs, al-Nūr al-Sāfir',
    place: 'p. 301',
    url: 'https://app.turath.io/book/6676?print_page=1%2C301',
  },
  'buhayri-2': {
    work: 'al-Buḥayrī, Tawjīh al-Mutashābih al-Lafẓī',
    place: 'p. 2',
    url: 'https://app.turath.io/book/935?print_page=1%2C2',
  },
  'faruqi-28': {
    work: 'al-Fārūqī, Aḥādīth Ḍiʿāf',
    place: 'p. 28',
    url: 'https://app.turath.io/book/30146?print_page=1%2C28',
  },
  'dua-000009': {
    work: 'Ḥiṣn al-Muslim, OpenDua’s edition',
    place: 'no. 9',
    url: 'https://opendua.org',
  },
  'dua-000119': {
    work: 'Ḥiṣn al-Muslim, OpenDua’s edition',
    place: 'no. 106',
    url: 'https://opendua.org',
  },
  'dua-000072': {
    work: 'Ḥiṣn al-Muslim, OpenDua’s edition',
    place: 'no. 69',
    url: 'https://opendua.org',
  },
  'dua-000120': {
    work: 'Ḥiṣn al-Muslim, OpenDua’s edition',
    place: 'no. 106',
    url: 'https://opendua.org',
  },
  'dua-000160': {
    work: 'Ḥiṣn al-Muslim, OpenDua’s edition',
    place: 'no. 153',
    url: 'https://opendua.org',
  },
  'dua-000067': {
    work: 'Ḥiṣn al-Muslim, OpenDua’s edition',
    place: 'no. 66',
    url: 'https://opendua.org',
  },
  'dua-000155': {
    work: 'Ḥiṣn al-Muslim, OpenDua’s edition',
    place: 'no. 147',
    url: 'https://opendua.org',
  },
  'dua-000109': {
    work: 'Ḥiṣn al-Muslim, OpenDua’s edition',
    place: 'no. 97',
    url: 'https://opendua.org',
  },
  'dua-000210': {
    work: 'Ḥiṣn al-Muslim, OpenDua’s edition',
    place: 'no. 198',
    url: 'https://opendua.org',
  },
  'dua-000174': {
    work: 'Ḥiṣn al-Muslim, OpenDua’s edition',
    place: 'no. 165',
    url: 'https://opendua.org',
  },
};
