import Foundation

/// What the keyboard holds, decoded from the JSON that JavaScript sends: the keys on the bar, and the pages of keys that
/// take the letters' place. `src/layout.ts` has the same shape, and `test/shape.test.ts` fails when the two differ.
struct KeyboardLayout: Decodable, Equatable {
  struct Key: Decodable, Equatable, Identifiable {
    let id: String
    /// What the key shows: a letter, a one-piece sign, or words one under the other ("\n").
    let face: String
    /// What it writes, when that isn't its face.
    let writes: String?
    /// What it writes at the start of a sentence.
    let capital: String?
    /// The small line under its face.
    let caption: String?
    /// What VoiceOver reads first, in an Arabic voice.
    let arabic: String?
    /// What VoiceOver reads after that, in the interface's language.
    let label: String?
    /// How many of its row's columns it takes, when that isn't one.
    let span: Int?
  }

  enum Kind: String, Decodable {
    /// Whole words: a space goes before them where one is missing.
    case words
    /// Letters and marks, written right at the caret.
    case letters
  }

  /// Keys in rows of `columns`. With a title, the title stands at the start of the row.
  struct Group: Decodable, Equatable {
    let title: String?
    let columns: Int
    let keys: [Key]
  }

  struct Page: Decodable, Equatable, Identifiable {
    let id: String
    let title: String
    let kind: Kind
    let groups: [Group]
  }

  struct Bar: Decodable, Equatable {
    let kind: Kind
    let keys: [Key]
  }

  /// What VoiceOver calls the keyboard's own buttons.
  struct Names: Decodable, Equatable {
    let open: String
    let close: String
    let space: String
    let delete: String
  }

  /// Typefaces by name, as the app has loaded them.
  struct Fonts: Decodable, Equatable {
    /// Draws the signs and the vowelled Arabic. Without one: Scheherazade New, which comes with the keyboard.
    let arabic: String?
    /// The interface's. Without one: iOS's own.
    let words: String?
  }

  let first: Key
  let bar: Bar
  let pages: [Page]
  let names: Names
  let fonts: Fonts?
  let rightToLeft: Bool
}
