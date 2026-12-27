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
    longest = (Array(entries.keys) + short).map { $0.split(separator: " ").count }.max() ?? 0
  }

  /// The key for the end of `text`. Of all the names and spellings it ends in, the longest counts.
  func find(in text: String) -> Found? {
    let written = WrittenWords(text)
    guard let end = written.end, let last = written.words.last else { return nil }
    if end != .openingBracket, let found = shortForm(in: written) { return found }
    guard let (entry, start) = entry(atEndOf: written.words[...]) else { return nil }
    switch entry {
    case .name(let id) where end == .nothing || end == .openingBracket:
      return keys[id].map { Found(key: $0, replaces: 0, spaces: written.spaces) }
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
        case .name(let id)? = entry(atEndOf: written.words.dropLast(count))?.entry, let key = keys[id]
      else { continue }
      return Found(key: key, replaces: written.length(from: form.startIndex), spaces: written.spaces)
    }
    return nil
  }

  /// The longest entry that the words end in, and the word it begins with.
  private func entry(atEndOf words: ArraySlice<WrittenWords.Word>) -> (entry: Entry, start: Int)? {
    for count in stride(from: min(longest, words.count), to: 0, by: -1) {
      let part = words.suffix(count)
      var folded = part.map(\.folded)
      for ending in [part.last?.folded, part.last?.stem] {
        guard let ending else { continue }
        folded[count - 1] = ending
        if let entry = entries[folded.joined(separator: " ")] { return (entry, part.startIndex) }
        for beginning in Self.withoutPrefix(folded[0]) {
          let name = ([beginning] + folded.dropFirst()).joined(separator: " ")
          if case .name(let id)? = entries[name] { return (.name(id), part.startIndex) }
        }
      }
    }
    return nil
  }

  /// A word without what other languages write before a name with a space between: "and" or "to" in Arabic, and anything
  /// in Japanese.
  private static func withoutPrefix(_ word: String) -> [String] {
    let letters = word.unicodeScalars
    switch letters.first?.value ?? 0 {
    case 0x600...0x6FF:
      var rest = Substring(word)
      var all: [String] = []
      for _ in 1...2 {
        // In لِلنبي the article has lost its alif.
        if rest.hasPrefix("\u{644}\u{644}") { all.append("\u{627}" + rest.dropFirst()) }
        guard let first = rest.unicodeScalars.first,
          "\u{648}\u{641}\u{628}\u{644}\u{643}".unicodeScalars.contains(first)
        else { break }
        rest = rest.dropFirst()
        all.append(String(rest))
      }
      return all
    case 0x3040...0x30FF, 0x4E00...0x9FFF:
      return letters.indices.dropFirst().map { String(letters[$0...]) }
    default:
      return []
    }
  }
}
