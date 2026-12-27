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
    /// All of it in letters that the reader knows. Stands beside its face where there's room: when it's suggested.
    let said: String?
    /// What VoiceOver reads first, in an Arabic voice.
    let arabic: String?
    /// What VoiceOver reads after that, in the interface's language.
    let label: String?
    /// How many of its row's columns it takes, when that isn't one.
    let span: Int?

    var text: String { writes ?? face }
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

    func has(_ key: Key?) -> Bool { groups.contains { group in group.keys.contains { $0 == key } } }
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

  /// What it knows of names and phrases, to suggest what goes with the words just written.
  struct Suggestions: Decodable, Equatable {
    /// Names, by the id of the key for what is said after them.
    let names: [String: [String]]
    /// Other ways to write what a key writes, by its id. The key's words take their place.
    let spellings: [String: [String]]
    /// What stands after a name for the words themselves, like "pbuh".
    let short: [String]
    /// Names that no key goes with, though one goes with a part of them.
    let except: [String]
    /// "And" between two names.
    let and: [String]
    let forms: [Forms]
  }

  /// The keys that say the same of a man, a woman, two people and more, each by its id.
  struct Forms: Decodable, Equatable {
    let him: String
    let her: String
    let both: String
    let them: String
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
  let suggestions: Suggestions?
  let fonts: Fonts?
  let rightToLeft: Bool
  /// `PrimaryLanguage` of the app's own keyboard extension, if that one has these keys too.
  let extensionLanguage: String?
}
