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
  /** Typefaces, by the names your app has loaded them under. */
  fonts?: {
    /** Draws the signs and the vowelled Arabic. Without one: Scheherazade New, which comes with the keyboard. */
    arabic?: string;
    /** The page names, titles and captions. Without one: iOS's own font. */
    words?: string;
  };
  rightToLeft: boolean;
}
