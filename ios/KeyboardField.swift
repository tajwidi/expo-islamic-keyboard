import UIKit

/// A text field as the keyboard needs it. UIKit has two kinds, with one line and with many; React Native uses both.
@MainActor
protocol KeyboardField: UIView, UITextInput {
  var inputView: UIView? { get set }
  var inputAccessoryView: UIView? { get set }

  /// Whether the field's delegate lets this text in. UIKit asks it about what is typed, but not about what code inserts,
  /// and that is where React Native keeps `maxLength`.
  func accepts(_ text: String) -> Bool

  /// Calls `moved` each time the caret moves, by a finger or by code.
  func observeCaret(_ moved: @escaping @Sendable () -> Void) -> [NSKeyValueObservation]

  static var didBegin: Notification.Name { get }
  static var didChange: Notification.Name { get }
  static var didEnd: Notification.Name { get }
}

extension KeyboardField {
  /// The end of the text before the caret, long enough to tell what stands there.
  var textBeforeCaret: String {
    guard let caret = selectedTextRange?.start else { return "" }
    let start = position(from: caret, offset: -96) ?? beginningOfDocument
    return textRange(from: start, to: caret).flatMap { text(in: $0) } ?? ""
  }
}

extension UITextView: KeyboardField {
  func accepts(_ text: String) -> Bool {
    delegate?.textView?(self, shouldChangeTextIn: selectedRange, replacementText: text) ?? true
  }

  func observeCaret(_ moved: @escaping @Sendable () -> Void) -> [NSKeyValueObservation] {
    // A finger sets one of these, code the other.
    [observe(\.selectedTextRange) { _, _ in moved() }, observe(\.selectedRange) { _, _ in moved() }]
  }

  static var didBegin: Notification.Name { textDidBeginEditingNotification }
  static var didChange: Notification.Name { textDidChangeNotification }
  static var didEnd: Notification.Name { textDidEndEditingNotification }
}

extension UITextField: KeyboardField {
  func accepts(_ text: String) -> Bool {
    guard let selected = selectedTextRange else { return true }
    let range = NSRange(
      location: offset(from: beginningOfDocument, to: selected.start),
      length: offset(from: selected.start, to: selected.end))
    return delegate?.textField?(self, shouldChangeCharactersIn: range, replacementString: text) ?? true
  }

  func observeCaret(_ moved: @escaping @Sendable () -> Void) -> [NSKeyValueObservation] {
    [observe(\.selectedTextRange) { _, _ in moved() }]
  }

  static var didBegin: Notification.Name { textDidBeginEditingNotification }
  static var didChange: Notification.Name { textDidChangeNotification }
  static var didEnd: Notification.Name { textDidEndEditingNotification }
}
