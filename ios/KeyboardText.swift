import Foundation

/// What a key writes depends on the text before the caret.
enum KeyboardText {
  /// Whether a sentence begins here: at the start of the text, on a new line, or after the end of another sentence.
  static func startsSentence(after text: some StringProtocol) -> Bool {
    guard let last = text.last else { return true }
    if last.isNewline { return true }
    guard last.isWhitespace else { return false }
    return text.last { !$0.isWhitespace || $0.isNewline }.map { $0.isNewline || ".?!؟".contains($0) } ?? true
  }

  /// The word with a space before it, unless there is one already or the text ends in an opening bracket or quote.
  static func spaced(_ word: String, after text: some StringProtocol) -> String {
    guard let last = text.last, !last.isWhitespace, !"([{«“‘\"'-–—/".contains(last) else { return word }
    return " " + word
  }
}
