import ExpoModulesCore
import UIKit

/// An empty view that puts the keyboard on the text fields that ask for it: those whose `inputAccessoryViewID` is
/// `field`. It works for as long as it is on the screen.
final class IslamicKeyboardView: ExpoView {
  var field = ""
  /// Nil before iOS 17.
  private let keyboard: (any Keyboard)? = {
    guard #available(iOS 17.0, *) else { return nil }
    return KeyboardController()
  }()
  private var observers: [NSObjectProtocol] = []

  func setLayout(_ json: String) {
    do {
      keyboard?.setLayout(try JSONDecoder().decode(KeyboardLayout.self, from: Data(json.utf8)))
    } catch {
      keyboard?.setLayout(nil)
      log.error("@tajwidi/expo-islamic-keyboard can't read its layout: \(error)")
    }
  }

  /// Puts the keyboard on a field that is here already: on the one being written in, or else on the nearest, so that its
  /// bar comes up together with the letters.
  func attach() {
    guard window != nil, let keyboard else { return }
    let fields = fieldsAround()
    guard let field = fields.first(where: { $0.isFirstResponder }) ?? fields.first else { return }
    keyboard.attach(to: field)
  }

  override func didMoveToWindow() {
    super.didMoveToWindow()
    observers.forEach(NotificationCenter.default.removeObserver)
    observers = []
    guard let keyboard else { return }
    guard window != nil else { return keyboard.detach() }
    attach()
    // Any other field gets it when it takes the focus.
    observers = [UITextView.didBegin, UITextField.didBegin].map { name in
      NotificationCenter.default.addObserver(forName: name, object: nil, queue: .main) { [weak self] note in
        guard let field = note.object as? any KeyboardField else { return }
        MainActor.assumeIsolated {
          guard let self, self.asks(field) else { return }
          self.keyboard?.attach(to: field)
        }
      }
    }
  }

  private func asks(_ text: any KeyboardField) -> Bool {
    let id = Selector(("inputAccessoryViewID"))
    guard text.responds(to: id) else { return false }
    return text.perform(id)?.takeUnretainedValue() as? String == field
  }

  /// The fields that ask for this keyboard, from the nearest outwards.
  private func fieldsAround() -> [any KeyboardField] {
    var fields: [any KeyboardField] = []
    var inside: UIView = self
    while let around = inside.superview {
      for view in around.subviews where view !== inside { fields += fieldsIn(view) }
      inside = around
    }
    return fields
  }

  private func fieldsIn(_ view: UIView) -> [any KeyboardField] {
    if let text = view as? any KeyboardField { return asks(text) ? [text] : [] }
    return view.subviews.flatMap(fieldsIn)
  }
}
