import Foundation

/// Finds the key that goes with what has just been written: what is said after a name, or the phrase that stands there in
/// other letters.
struct Suggestions {
  struct Found: Equatable {
    let key: KeyboardLayout.Key
    /// How many characters its words take the place of, up to the spaces before the caret. After a name, none.
    let replaces: Int
    /// The spaces between those and the caret. They stay behind its words, so that the writer goes on from there.
    let spaces: Int
  }

  private enum Entry {
    /// The key's words come after it.
    case name(String)
    /// The key's words take its place.
    case spelling(String)
    /// No key goes with it, though one goes with a part of it.
    case nothing
  }

  private let keys: [String: KeyboardLayout.Key]
  private let entries: [String: Entry]
  private let short: Set<String>
  private let and: Set<String>
  private let forms: [KeyboardLayout.Forms]
  /// How many words the longest entry has.
  private let longest: Int

  init(_ known: KeyboardLayout.Suggestions, in layout: KeyboardLayout) {
    let words = layout.pages.filter { $0.kind == .words }.flatMap { page in page.groups.flatMap(\.keys) }
    keys = Dictionary(words.map { ($0.id, $0) }) { first, _ in first }
    var entries: [String: Entry] = [:]
    for (key, names) in known.names { for name in names { entries[WrittenWords(name).joined] = .name(key) } }
    for (key, ways) in known.spellings { for way in ways { entries[WrittenWords(way).joined] = .spelling(key) } }
    // A key's own words can end in a name: Allah's, in "may Allah have mercy on him".
    for name in known.except + words.map(\.text) { entries[WrittenWords(name).joined] = .nothing }
    self.entries = entries
    short = Set(known.short.map { WrittenWords($0).joined })
    and = Set(known.and.map { WrittenWords($0).joined })
    forms = known.forms
    longest = (Array(entries.keys) + short).map { $0.split(separator: " ").count }.max() ?? 0
  }

  /// The key for the end of `text`. Of all the names and spellings it ends in, the longest counts.
  func find(in text: String) -> Found? {
    let written = WrittenWords(text)
    guard let end = written.end, let last = written.words.last else { return nil }
    if end != .openingBracket, let found = shortForm(in: written) { return found }
    guard let (entry, start, _) = entry(atEndOf: written.words[...]) else { return nil }
    switch entry {
    case .name where end == .nothing || end == .openingBracket:
      return key(after: written.words[...]).map { Found(key: $0, replaces: 0, spaces: written.spaces) }
    // The dot belongs to "p.b.u.h.", but ends the sentence after "inshallah".
    case .spelling(let id) where end == .nothing || end == .dot && last.folded.count == 1:
      return keys[id].map { Found(key: $0, replaces: written.length(from: start), spaces: written.spaces) }
    default:
      return nil
    }
  }

  /// "Musa pbuh" and "Umar (ra)": the name says which words the short form stands for.
  private func shortForm(in written: WrittenWords) -> Found? {
    for count in stride(from: min(longest, written.words.count - 1), to: 0, by: -1) {
      let form = written.words.suffix(count)
      guard short.contains(form.map(\.folded).joined(separator: " ")),
        written.end != .closingBracket || form.first?.isInBrackets == true,
        let key = key(after: written.words.dropLast(count))
      else { continue }
      return Found(key: key, replaces: written.length(from: form.startIndex), spaces: written.spaces)
    }
    return nil
  }

  /// The key for the name that the words end in. After "Abu Bakr and Umar" it's for both of them.
  private func key(after words: ArraySlice<WrittenWords.Word>) -> KeyboardLayout.Key? {
    guard case (.name(let id), var start, var isWhole)? = entry(atEndOf: words) else { return nil }
    guard let forms = forms.first(where: { $0.people(in: id) != nil }), var people = forms.people(in: id) else {
      return keys[id]
    }
    var isHers = id == forms.her
    var isLast = true
    while let before = Self.words(before: start, isWhole, in: words, and: and, orComma: !isLast),
      case (.name(let id), let nextStart, let isNextWhole)? = entry(atEndOf: before), let more = forms.people(in: id)
    {
      people += more
      isHers = isHers && id == forms.her
      (start, isWhole, isLast) = (nextStart, isNextWhole, false)
    }
    if isLast { return keys[id] }
    // There's no key for three women.
    return people == 2 ? keys[forms.both] : isHers ? nil : keys[forms.them]
  }

  /// The words before the "and" in front of a name. In Arabic it's one word with the name. Between the names before the
  /// last one, a comma does as well.
  private static func words(
    before start: Int, _ isWhole: Bool, in words: ArraySlice<WrittenWords.Word>, and: Set<String>, orComma: Bool
  ) -> ArraySlice<WrittenWords.Word>? {
    var before = words[..<start]
    if !isWhole { return words[start].folded.hasPrefix("\u{648}") ? before : nil }
    // "Al-Hasan and al-Husayn".
    if let last = before.last?.folded, !and.contains(last), WrittenWords.articles.contains(last) { before.removeLast() }
    guard let last = before.last?.folded, and.contains(last) || orComma && last == "," else { return nil }
    before.removeLast()
    // "Abu Bakr, Umar, and Uthman".
    if last != ",", before.last?.folded == "," { before.removeLast() }
    return before
  }

  /// The longest entry that the words end in, and the word it begins with. It isn't all of that word when something is
  /// written in one with it.
  private func entry(atEndOf words: ArraySlice<WrittenWords.Word>) -> (entry: Entry, start: Int, isWhole: Bool)? {
    for count in stride(from: min(longest, words.count), to: 0, by: -1) {
      let part = words.suffix(count)
      guard let (entry, isWhole) = entry(of: part) else { continue }
      if isWhole, case .name = entry, let before = words.dropLast(count).last {
        if part.first?.isInsideName == true { continue }
        if before.isKin { return (.nothing, part.startIndex, true) }
      }
      return (entry, part.startIndex, isWhole)
    }
    return nil
  }

  /// The entry that these words are, and whether that is all of the first one.
  private func entry(of words: ArraySlice<WrittenWords.Word>) -> (Entry, isWhole: Bool)? {
    guard let last = words.last else { return nil }
    var folded = words.map(\.folded)
    for ending in [last.folded, last.stem, Self.withoutCase(last.folded)] {
      guard let ending else { continue }
      folded[folded.count - 1] = ending
      if let entry = entries[folded.joined(separator: " ")] { return (entry, true) }
      for beginning in Self.withoutPrefix(folded[0]) {
        let name = ([beginning] + folded.dropFirst()).joined(separator: " ")
        if case .name(let id)? = entries[name] { return (.name(id), false) }
      }
    }
    return nil
  }

  /// An Arabic name as the object of a sentence has an alif more: "Muḥammadan".
  private static func withoutCase(_ word: String) -> String? {
    word.hasSuffix("\u{627}") && word.count > 3 ? String(word.dropLast()) : nil
  }

  /// A word without what other languages write before a name with a space between: "and" or "to" in Arabic, and anything
  /// in Japanese. There a name in katakana begins where the katakana does: Ali isn't in the Japanese for "diary".
  private static func withoutPrefix(_ word: String) -> [String] {
    let letters = word.unicodeScalars
    switch letters.first?.value ?? 0 {
    case 0x600...0x6FF:
      return WrittenWords.withoutPrefixes(word)
    case 0x3040...0x30FF, 0x4E00...0x9FFF:
      return zip(letters.indices, letters.indices.dropFirst())
        .filter { !(isKatakana(letters[$0]) && isKatakana(letters[$1])) }
        .map { String(letters[$1...]) }
    default:
      return []
    }
  }

  private static func isKatakana(_ letter: Unicode.Scalar) -> Bool { (0x30A0...0x30FF).contains(letter.value) }
}

extension KeyboardLayout.Forms {
  /// How many people a key is said of, with three for more than two. Nil for a key of another kind.
  fileprivate func people(in id: String) -> Int? {
    switch id {
    case him, her: 1
    case both: 2
    case them: 3
    default: nil
    }
  }
}
