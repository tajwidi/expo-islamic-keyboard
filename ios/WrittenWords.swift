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
    let isCapital: Bool
    /// "Ibn", "bint", "abu" and "umm": whose name comes next isn't who it's about. "Abu Muhammad" isn't Muhammad.
    fileprivate(set) var isKin = false
    /// "Ibn" as it's written after a first name. What begins with it isn't a name of its own: "Nafi bin Umar" isn't Ibn
    /// Umar.
    fileprivate(set) var isInsideName = false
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
          word = Word(
            folded: "", start: bracket ?? index, isInBrackets: bracket != nil,
            isCapital: scalar.properties.isUppercase)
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
      case .comma:
        (bracket, end) = (nil, nil)
        words.append(Word(folded: ",", start: index, isInBrackets: false, isCapital: false))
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
    let written = word.folded
    let isAfterCapital = words.last?.isCapital == true
    var word = word
    word.folded = Self.usual(written)
    word.isKin =
      ([word.folded] + Self.withoutPrefixes(word.folded)).contains(where: Self.kin.contains)
      && (isAfterCapital || !Self.kinOrWord.contains(written))
    word.isInsideName =
      Self.insideNames.contains(written) || word.folded == "ibn" && isAfterCapital && !word.isCapital
    guard let last = words.last?.folded else { return words.append(word) }
    // "Umar ibn al-Khattab" and "Umar bin Khattab".
    if Self.takesArticle.contains(last), Self.articles.contains(word.folded) { return }
    // Some write these two with a space after them, and some without. An "and" can stand before them.
    if ([last] + Self.withoutPrefixes(last)).contains(where: { $0 == Self.abd || $0 == Self.abu }) {
      return join(last + word.folded)
    }
    // "Abd Allah" and "Abdul-lah".
    if Self.beginsAbdullah.contains(last), word.folded == "allah" || word.folded == "lah" { return join("abdullah") }
    words.append(word)
  }

  /// Makes one word of the last one and the one after it.
  private mutating func join(_ folded: String) {
    let last = words.removeLast()
    words.append(Word(folded: folded, start: last.start, isInBrackets: last.isInBrackets, isCapital: last.isCapital))
  }

  /// The way the list writes a word that has more than one, also behind the "and" that Arabic writes in one with it.
  private static func usual(_ word: String) -> String {
    if let one = same[word] { return one }
    for rest in withoutPrefixes(word) where word.hasSuffix(rest) {
      if let one = same[rest] { return word.dropLast(rest.count) + one }
    }
    return word
  }

  /// An Arabic word without what is written in one with it: "and", "so", "with", "to" and "like", up to two of them.
  static func withoutPrefixes(_ word: String) -> [String] {
    guard let first = word.unicodeScalars.first, (0x600...0x6FF).contains(first.value) else { return [] }
    var rest = Substring(word)
    var all: [String] = []
    for _ in 1...2 {
      // In "li-n-nabī" the article has lost its alif.
      if rest.hasPrefix("\u{644}\u{644}") { all.append("\u{627}" + rest.dropFirst()) }
      guard let first = rest.unicodeScalars.first,
        "\u{648}\u{641}\u{628}\u{644}\u{643}".unicodeScalars.contains(first)
      else { break }
      rest = rest.dropFirst()
      all.append(String(rest))
    }
    return all
  }

  // MARK: - Words that are written in more than one way

  private static let abd = "\u{639}\u{628}\u{62F}"
  private static let abu = "\u{627}\u{628}\u{648}"
  /// French writes these in one word with the name: "la mère d'Ali".
  private static let elided: Set = ["d", "l", "qu"]
  private static let beginsAbdullah: Set = ["abd", "abdu", "abdul", "abdal"]
  private static let kin: Set = [
    "ibn", "bint", "abu", "umm", "\u{628}\u{646}", "\u{628}\u{646}\u{62A}", "\u{627}\u{628}\u{646}\u{647}",
    "\u{627}\u{645}",
    Bengali.ibn, Bengali.bint, Bengali.abu, Bengali.umm, "ブン", "イブン", "ビント", "アブー", "アビー", "ウンム",
  ]
  /// "Bin" is "am" in German and "ben" is "I" in Turkish. After a name, both are "ibn".
  private static let kinOrWord: Set = ["b", "ben", "bin"]
  /// Arabic writes "ibn" without its alif there.
  private static let insideNames: Set = ["b", "ben", "bin", "bn", "\u{628}\u{646}"]
  private static let takesArticle: Set = ["ibn", "abu", "umm", Bengali.ibn, Bengali.abu, Bengali.umm]
  static let articles: Set = [
    "al", "el", "l", "ul", "ar", "er", "as", "es", "ash", "esh", "asch", "ach", "at", "et", "ath", "ad", "ed", "d",
    "adh",
    "an", "en", "az", "ez", "\u{986}\u{9B2}",
  ]
  private static let same: [String: String] = {
    let ways: [String: [String]] = [
      "ibn": ["bin", "ben", "b", "bn", "ibni", "ibnu", "ibnul"],
      "bint": ["binti", "binte"],
      "abu": ["abi", "abo", "abou", "aboe", "ebu", "ebi"],
      "umm": ["ummu", "oum", "oumm", "oem", "oemm"],
      "abdullah": ["abdallah", "abdoullah", "abdillah", "abdoellah", "abdellah", "abdulah", "abdoulah"],
      "\u{628}\u{646}": ["\u{627}\u{628}\u{646}"],
      abu: ["\u{627}\u{628}\u{64A}", "\u{627}\u{628}\u{649}", "\u{627}\u{628}\u{627}"],
      Bengali.ibn: [
        Bengali.ibn + "\u{9C1}", Bengali.ibn + "\u{9C7}", Bengali.ibn + "\u{9C1}\u{9B2}", "\u{9AC}\u{9BF}\u{9A8}",
      ],
      Bengali.bint: [Bengali.bint + "\u{9C7}"],
      Bengali.abu: ["\u{986}\u{9AC}\u{9BF}"],
      Bengali.umm: ["\u{989}\u{9AE}\u{9AE}\u{9C7}", "\u{989}\u{9AE}\u{9AE}"],
    ]
    return ways.reduce(into: [:]) { all, one in for way in one.value { all[way] = one.key } }
  }()

  private enum Bengali {
    static let ibn = "\u{987}\u{9AC}\u{9A8}"
    static let bint = "\u{9AC}\u{9BF}\u{9A8}\u{9A4}"
    static let abu = "\u{986}\u{9AC}\u{9C1}"
    static let umm = "\u{989}\u{9AE}\u{9AE}\u{9C1}"
  }
}

/// What a character is to someone who looks for names.
private enum Sign: Equatable {
  /// With what it's looked up as.
  case letter(String)
  case apostrophe
  /// A vowel mark, or a character that isn't seen.
  case mark
  case space, hyphen, dot, comma, opening, closing, other

  init(_ scalar: Unicode.Scalar) {
    switch scalar {
    case "a"..."z", "0"..."9": self = .letter(String(scalar))
    case "A"..."Z": self = .letter(String(scalar).lowercased())
    // The last one stands between two words in Persian, and isn't seen.
    case " ", "\u{A0}", "\u{200C}": self = .space
    case ".": self = .dot
    case ",", "\u{60C}", "、", "，": self = .comma
    case "-", "\u{2010}", "\u{2011}", "·", "・", "･", "＝", "=": self = .hyphen
    case "'", "’", "‘", "`", "´", "ʿ", "ʾ", "ʻ", "ʼ", "′": self = .apostrophe
    case "(", "[", "（": self = .opening
    case ")", "]", "）": self = .closing
    case "\u{640}", "\u{200B}"..."\u{200F}", "\u{2066}"..."\u{2069}", "\u{FEFF}": self = .mark
    case _ where Self.isMark(scalar): self = .mark
    // Arabic and Bengali letters that are looked up as they are. Taking a letter apart is much slower.
    case "\u{627}", "\u{628}", "\u{62A}"..."\u{63A}", "\u{641}"..."\u{64A}", "\u{985}"..."\u{987}",
      "\u{98F}"..."\u{9B9}", "\u{9BE}", "\u{9BF}", "\u{9C1}", "\u{9C7}":
      self = .letter(String(scalar))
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

  /// The accents of Latin letters, the vowel marks and hamzahs of Arabic ones, and what ties two consonants in Bengali.
  private static func isMark(_ scalar: Unicode.Scalar) -> Bool {
    switch scalar.value {
    case 0x300...0x36F, 0x610...0x61A, 0x64B...0x65F, 0x670, 0x6D6...0x6ED, 0x9CD: true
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

  /// One form for the letters that Arabic, Persian and Urdu write differently, and for a short and a long vowel in
  /// Bengali.
  private static func plain(_ scalar: Unicode.Scalar) -> String {
    switch scalar {
    case "ı": "i"
    case "\u{671}": "\u{627}"
    case "\u{6CC}": "\u{64A}"
    case "\u{6A9}": "\u{643}"
    case "\u{629}", "\u{6C1}", "\u{6BE}", "\u{6C3}", "\u{6D5}": "\u{647}"
    case "\u{988}": "\u{987}"
    case "\u{98A}": "\u{989}"
    case "\u{9C0}": "\u{9BF}"
    case "\u{9C2}": "\u{9C1}"
    default: String(scalar)
    }
  }
}
