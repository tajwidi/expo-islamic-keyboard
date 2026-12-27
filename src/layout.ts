// What the keyboard holds. `islamicLayout` makes one, and an app can change it or make its own.
// `ios/KeyboardLayout.swift` reads the same shape.

export interface KeyboardKey {
  /** Its own name, unlike any other on its page. */
  id: string;
  /** What the key shows: a letter, a one-piece sign, or words one under the other (`'\n'`). */
  face: string;
  /** What it writes, when that isn't its face. */
  writes?: string;
  /** What it writes at the start of a sentence. */
  capital?: string;
  /** A small line under its face. */
  caption?: string;
  /** All of it in letters that the reader knows. Stands beside its face where there's room: when it's suggested. */
  said?: string;
  /** What VoiceOver reads first, in an Arabic voice. */
  arabic?: string;
  /** What VoiceOver reads after that, in the interface's language. */
  label?: string;
  /** How many of its row's columns it takes, when that isn't one. */
  span?: number;
}

/**
 * `words` get a space before them where one is missing. `letters` are written right at the caret.
 */
export type KeyboardKind = 'words' | 'letters';

export interface KeyboardGroup {
  /** Stands at the start of the group's row: whom its keys are for. */
  title?: string;
  columns: number;
  keys: readonly KeyboardKey[];
}

export interface KeyboardPage {
  id: string;
  title: string;
  kind: KeyboardKind;
  groups: readonly KeyboardGroup[];
}

/**
 * What the keyboard knows of names and phrases. When one has just been written, it suggests what goes with it.
 *
 * Each needs one spelling for all that differ only in capitals, accents, vowel marks, apostrophes or hyphens.
 */
export interface KeyboardSuggestions {
  /** Names, by the `id` of the key for what is said after them. */
  names: Readonly<Record<string, readonly string[]>>;
  /** Other ways to write what a key writes, by its `id`. The key's words take their place: `inshallah`. */
  spellings: Readonly<Record<string, readonly string[]>>;
  /** What stands after a name for the words themselves: `pbuh`. The words that go with the name take its place. */
  short: readonly string[];
  /** Names that no key goes with, though one goes with a part of them: `Muhammad Ali`. */
  except: readonly string[];
  /** "And" between two names. What is suggested after the last one is then said of everyone in the row. */
  and: readonly string[];
  /** The keys that say the same of one person and of more. */
  forms: readonly KeyboardForms[];
}

/** The keys that say the same of a man, a woman, two people and more, each by its `id`. */
export interface KeyboardForms {
  him: string;
  her: string;
  both: string;
  them: string;
}

export interface KeyboardLayout {
  /** Always in reach, at the start of the bar. */
  first: KeyboardKey;
  /** The keys beside it. They scroll when they don't all fit. */
  bar: { kind: KeyboardKind; keys: readonly KeyboardKey[] };
  /** What stands in the letters' place. */
  pages: readonly KeyboardPage[];
  /** What VoiceOver calls the keyboard's own buttons. */
  names: {
    /** Opens the pages. */
    open: string;
    /** Brings the letters back. */
    close: string;
    space: string;
    delete: string;
  };
  /** Without them, it suggests nothing. */
  suggestions?: KeyboardSuggestions;
  /** Typefaces, by the names your app has loaded them under. */
  fonts?: {
    /** Draws the signs and the vowelled Arabic. Without one: Scheherazade New, which comes with the keyboard. */
    arabic?: string;
    /** The page names, titles and captions. Without one: iOS's own font. */
    words?: string;
  };
  rightToLeft: boolean;
  /**
   * If your app has these keys in a keyboard extension too: the `PrimaryLanguage` of its Info.plist. While that keyboard
   * is open, the bar would show everything twice, so it goes.
   */
  extensionLanguage?: string;
}
