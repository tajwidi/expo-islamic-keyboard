import Foundation

/// The words a text ends in, each as it's looked up: without what makes no difference between two ways to write a name.
struct WrittenWords {
  struct Word {
    /// In small letters, without accents, vowel marks and apostrophes.
    var folded: String
    /// The part before its last apostrophe: "Muhammad" in "Muhammad's".
    var stem: String?
    /// With the bracket that opens right before it.
    let start: String.Index
    let isInBrackets: Bool
  }

  /// What stands between the last word and the caret, besides spaces.
  enum End {
    case nothing, dot, openingBracket, closingBracket
  }

  private(set) var words: [Word] = []
  /// Nil when something else stands there: then the writer has gone on.
  private(set) var end: End? = .nothing
  private(set) var spaces = 0
  private let text: String

  init(_ text: String) {
    self.text = text
    var word: Word?
    var bracket: String.Index?
    for index in text.unicodeScalars.indices {
      let scalar = text.unicodeScalars[index]
      let sign = Sign(scalar)
      if case .letter(let folded) = sign {
        if word == nil {
          // What stands in brackets belongs to the name before it, and nothing after them does.
          if end == .closingBracket { words = [] }
          word = Word(folded: "", start: bracket ?? index, isInBrackets: bracket != nil)
          (bracket, end, spaces) = (nil, .nothing, 0)
        }
        word?.folded += folded
        continue
      }
      if sign == .mark { continue }
      if sign == .apostrophe {
        guard let written = word else { continue }
        if Self.elided.contains(written.folded) {
          add(written)
          word = nil
        } else {
          word?.stem = written.folded
        }
        continue
      }
      if let written = word { add(written) }
      word = nil
      spaces = sign == .space ? spaces + 1 : 0
      switch sign {
      case .opening: (bracket, end) = (index, .openingBracket)
      case .closing: (bracket, end) = (nil, .closingBracket)
      case .dot: (bracket, end) = (nil, end == .nothing ? .dot : nil)
      case .hyphen: (bracket, end) = (nil, nil)
      case .other: (bracket, end, words) = (nil, nil, [])
      default: break
      }
    }
    if let written = word { add(written) }
  }

  var joined: String { words.map(\.folded).joined(separator: " ") }

  /// How many characters there are from a word to the spaces before the caret.
  func length(from word: Int) -> Int { text.distance(from: words[word].start, to: text.endIndex) - spaces }

  private mutating func add(_ word: Word) {
    var word = word
    word.folded = Self.same[word.folded] ?? word.folded
    guard let last = words.last?.folded else { return words.append(word) }
    // "Umar ibn al-Khattab" and "Umar bin Khattab".
    if Self.takesArticle.contains(last), Self.articles.contains(word.folded) { return }
    // Some write these two with a space after them, and some without. An "and" can stand before them.
    if last.hasSuffix(Self.abd) || last.hasSuffix(Self.abu), last.count <= 5 {
      words[words.count - 1].folded += word.folded
      words[words.count - 1].stem = nil
      return
    }
    words.append(word)
  }

  // MARK: - Words that are written in more than one way

  private static let abd = "\u{639}\u{628}\u{62F}"
  private static let abu = "\u{627}\u{628}\u{648}"
  /// French writes these in one word with the name: "la mère d'Ali".
  private static let elided: Set = ["d", "l", "qu"]
  private static let takesArticle: Set = ["ibn", "abu", "umm"]
  private static let articles: Set = [
    "al", "el", "l", "ul", "ar", "er", "as", "es", "ash", "esh", "asch", "ach", "at", "et", "ath", "ad", "ed", "d",
    "adh",
    "an", "en", "az", "ez",
  ]
  private static let same: [String: String] = {
    let ways: [String: [String]] = [
      "ibn": ["bin", "ben", "b", "bn", "ibni", "ibnu", "ibnul"],
      "bint": ["binti", "binte"],
      "abu": ["abi", "abo", "abou", "aboe", "ebu", "ebi"],
      "umm": ["ummu", "oum", "oumm", "oem"],
      "\u{628}\u{646}": ["\u{627}\u{628}\u{646}"],
      abu: ["\u{627}\u{628}\u{64A}", "\u{627}\u{628}\u{649}", "\u{627}\u{628}\u{627}"],
    ]
    return ways.reduce(into: [:]) { all, one in for way in one.value { all[way] = one.key } }
  }()
}

/// What a character is to someone who looks for names.
private enum Sign: Equatable {
  /// With what it's looked up as.
  case letter(String)
  case apostrophe
  /// A vowel mark, or a character that isn't seen.
  case mark
  case space, hyphen, dot, opening, closing, other

  init(_ scalar: Unicode.Scalar) {
    switch scalar {
    case "a"..."z", "0"..."9": self = .letter(String(scalar))
    case "A"..."Z": self = .letter(String(scalar).lowercased())
    // The last one stands between two words in Persian, and isn't seen.
    case " ", "\u{A0}", "\u{200C}": self = .space
    case ".": self = .dot
    case "-", "\u{2010}", "\u{2011}", "·", "・", "･", "＝", "=": self = .hyphen
    case "'", "’", "‘", "`", "´", "ʿ", "ʾ", "ʻ", "ʼ", "′": self = .apostrophe
    case "(", "[", "（": self = .opening
    case ")", "]", "）": self = .closing
    case "\u{640}", "\u{200B}"..."\u{200F}", "\u{2066}"..."\u{2069}", "\u{FEFF}": self = .mark
    default:
      let folded = String(scalar).lowercased().decomposedStringWithCanonicalMapping.unicodeScalars
        .filter { !Self.isMark($0) }.map(Self.plain).joined()
      if !folded.isEmpty {
        self = Self.isWritten(scalar) ? .letter(folded) : .other
      } else {
        self = .mark
      }
    }
  }

  /// The accents of Latin letters, and the vowel marks and hamzahs of Arabic ones.
  private static func isMark(_ scalar: Unicode.Scalar) -> Bool {
    switch scalar.value {
    case 0x300...0x36F, 0x610...0x61A, 0x64B...0x65F, 0x670, 0x6D6...0x6ED: true
    default: false
    }
  }

  private static func isWritten(_ scalar: Unicode.Scalar) -> Bool {
    switch scalar.properties.generalCategory {
    // In Bengali a word has marks that are as good as letters.
    case .nonspacingMark, .spacingMark, .decimalNumber: true
    default: scalar.properties.isAlphabetic
    }
  }

  /// One form for the letters that Arabic, Persian and Urdu write differently.
  private static func plain(_ scalar: Unicode.Scalar) -> String {
    switch scalar {
    case "ı": "i"
    case "\u{671}": "\u{627}"
    case "\u{6CC}": "\u{64A}"
    case "\u{6A9}": "\u{643}"
    case "\u{629}", "\u{6C1}", "\u{6BE}", "\u{6C3}", "\u{6D5}": "\u{647}"
    default: String(scalar)
    }
  }
}
