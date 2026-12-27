import SwiftUI
import UIKit

/// What is showing now, for the SwiftUI views.
@available(iOS 17.0, *)
@MainActor @Observable
final class KeyboardState {
  /// Whether the pages stand in the letters' place.
  fileprivate(set) var isOpen = false
  /// Whether a sentence begins at the caret. The bar's letters are capitals then, as iOS's own are.
  fileprivate(set) var isCapital = false
  /// What goes with the words just written.
  private(set) var suggestion: Suggestions.Found?
  /// The page chosen last. Until one is: the one with the key that is suggested, or else the first.
  private var chosen: String?

  func suggest(_ found: Suggestions.Found?) {
    if found != suggestion { suggestion = found }
  }

  func choose(_ page: KeyboardLayout.Page?) { chosen = page?.id }
  func page(of layout: KeyboardLayout) -> KeyboardLayout.Page? {
    layout.pages.first { $0.id == chosen } ?? layout.pages.first { $0.has(suggestion?.key) } ?? layout.pages.first
  }
}

/// What a key can do.
@MainActor
protocol KeyboardActions: AnyObject {
  func write(_ key: KeyboardLayout.Key, as kind: KeyboardLayout.Kind)
  func space()
  func delete()
  /// Swaps the letters and the pages.
  func toggle()
  /// iOS's own key sound, for a key going down.
  func click()
}

/// A keyboard that can be put on a text field.
@MainActor
protocol Keyboard: AnyObject {
  func setLayout(_ layout: KeyboardLayout?)
  func attach(to field: any KeyboardField)
  func detach()
}

/// Puts the keyboard on a text field: the bar above iOS's letters, and the pages in their place.
///
/// Keys write through the field itself, as typing does, so its undo, `maxLength` and `onChangeText` keep working.
///
/// Its SwiftUI needs iOS 17. On an older iPhone a field keeps iOS's own keyboard.
@available(iOS 17.0, *)
@MainActor
final class KeyboardController: NSObject, Keyboard, KeyboardActions {
  let state = KeyboardState()
  private weak var field: (any KeyboardField)?
  private var layout: KeyboardLayout?
  private var suggestions: Suggestions?
  /// Made for the first field that asks, like the pages: until then a keyboard at the root of an app costs nothing.
  private(set) var bar: UIView?
  private var pages: PagesContainer? { didSet { oldValue?.empty() } }
  private var observers: [NSObjectProtocol] = []
  private var caret: [NSKeyValueObservation] = []
  /// How often iOS has been asked to put the bar and the pages together again since they last were.
  private var tries = 0

  deinit { DispatchQueue.main.async { [pages] in pages?.empty() } }

  /// Changes what the keyboard holds. A field that has it now gets the new one.
  func setLayout(_ layout: KeyboardLayout?) {
    guard layout != self.layout else { return }
    let field = field
    detach()
    self.layout = layout
    suggestions = nil
    bar = nil
    pages = nil
    if let field { attach(to: field) }
  }

  private func makeViews() {
    guard let layout else { return }
    let fonts = KeyboardFonts(layout.fonts)
    let direction: LayoutDirection = layout.rightToLeft ? .rightToLeft : .leftToRight
    suggestions = layout.suggestions.map { Suggestions($0, in: layout) }
    bar = BarContainer(
      BarView(layout: layout, fonts: fonts, state: state, actions: self).environment(\.layoutDirection, direction))
    pages = PagesContainer(
      PagesView(layout: layout, fonts: fonts, state: state, actions: self).environment(\.layoutDirection, direction))
  }

  func attach(to field: any KeyboardField) {
    if bar == nil { makeViews() }
    // React Native empties a text view when it's unmounted and may use it again: the same field can be without its bar.
    guard let bar, field !== self.field || field.inputAccessoryView !== wanted else { return }
    detach()
    self.field = field
    field.inputAccessoryView = wanted
    // A field can ask for a dark keyboard in a light app, and the other way round.
    let style = UIUserInterfaceStyle(field.keyboardAppearance ?? .default)
    bar.overrideUserInterfaceStyle = style
    pages?.overrideUserInterfaceStyle = style
    reload(field)
    observe(field)
    read()
  }

  /// The bar, unless the app's own keyboard extension is open: that one has these keys too.
  private var wanted: UIView? {
    guard let language = layout?.extensionLanguage else { return bar }
    return field?.textInputMode?.primaryLanguage == language ? nil : bar
  }

  /// Takes the bar off the field or puts it back, after the writer has chosen another keyboard.
  private func place() {
    guard let field, field.inputAccessoryView !== wanted else { return }
    field.inputAccessoryView = wanted
    reload(field)
  }

  /// Leaves the field with iOS's own keyboard.
  func detach() {
    observers.forEach(NotificationCenter.default.removeObserver)
    observers = []
    caret = []
    if state.isOpen { state.isOpen = false }
    guard let field else { return }
    self.field = nil
    if field.inputAccessoryView === bar { field.inputAccessoryView = nil }
    if field.inputView === pages { field.inputView = nil }
    reload(field)
  }

  /// Shows what the field has now, if it's being written in.
  ///
  /// Not at once: UIKit isn't re-entrant here. When this is called while it is still working out its keyboard, as it is
  /// when a field has just taken the focus, it ends with what it began with, and the bar is missing.
  ///
  /// And always: a bar that is on the screen already may be there for the field the writer has just left.
  private func reload(_ field: any KeyboardField) {
    DispatchQueue.main.async { [weak field] in
      guard let field, field.isFirstResponder else { return }
      field.reloadInputViews()
    }
  }

  private func observe(_ field: any KeyboardField) {
    let center = NotificationCenter.default
    let kind = type(of: field)
    observers = [
      // Also posted when suggestions appear above the letters, and when another language's letters do.
      center.addObserver(forName: UIResponder.keyboardDidChangeFrameNotification, object: nil, queue: .main) {
        [weak self] note in
        let frame = note.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect
        MainActor.assumeIsolated { self?.measure(frame) }
      },
      center.addObserver(forName: UITextInputMode.currentInputModeDidChangeNotification, object: nil, queue: .main) {
        [weak self] _ in
        MainActor.assumeIsolated { self?.place() }
      },
      center.addObserver(forName: kind.didChange, object: field, queue: .main) { [weak self] _ in
        MainActor.assumeIsolated { self?.read() }
      },
      // The next time the field is written in, it begins with the letters.
      center.addObserver(forName: kind.didEnd, object: field, queue: .main) { [weak self] _ in
        MainActor.assumeIsolated { self?.close() }
      },
    ]
    caret = field.observeCaret { [weak self] in
      MainActor.assumeIsolated { self?.read() }
    }
  }

  /// Gives the pages as much room as the letters have, so that nothing above them moves when they change places.
  private func measure(_ keyboard: CGRect?) {
    guard let keyboard, let bar, let pages, let field, field.isFirstResponder else { return }
    // In a moment, for the same reason as in `reload`: what changes while iOS is telling this is lost.
    if state.isOpen { return DispatchQueue.main.async { [weak self] in self?.settle() } }
    let room = keyboard.height - bar.bounds.height
    // Less than this is a keyboard on its way out, or the bar alone above a hardware keyboard.
    if room > 120 { pages.setRoom(room, isOnItsSide: bar.isOnItsSide ?? false) }
  }

  /// Puts the pages right under the bar, or under the strip an iPad keeps there. When the screen turns, iOS leaves the bar
  /// where its own letters would end.
  private func settle() {
    guard state.isOpen, let bar, let pages, let field, let gap = pages.gap(under: bar) else { return }
    guard gap != pages.strip else {
      tries = 0
      return
    }
    if gap >= 0 { pages.strip = gap }
    // Three times at most: what iOS doesn't get right then, it won't.
    guard tries < 3 else { return }
    tries += 1
    field.reloadInputViews()
  }

  private func close() {
    guard state.isOpen else { return }
    state.isOpen = false
    field?.inputView = nil
  }

  /// What the keys show depends on the text before the caret.
  private func read() {
    let text = field?.textBeforeCaret ?? ""
    let isCapital = KeyboardText.startsSentence(after: text)
    if isCapital != state.isCapital { state.isCapital = isCapital }
    state.suggest(suggestions?.find(in: text))
  }

  // MARK: - KeyboardActions

  func toggle() {
    guard let field else { return }
    state.isOpen.toggle()
    // The pages open where the suggested key is.
    if state.isOpen, state.suggestion != nil { state.choose(nil) }
    field.inputView = state.isOpen ? pages : nil
    field.reloadInputViews()
  }

  func write(_ key: KeyboardLayout.Key, as kind: KeyboardLayout.Kind) {
    switch kind {
    case .letters:
      insert(state.isCapital ? key.capital ?? key.text : key.text)
    case .words:
      // Settles a word that is still being composed, so that the space goes after it.
      field?.unmarkText()
      if let layout { state.choose(state.page(of: layout)) }
      let before = field?.textBeforeCaret ?? ""
      let suggestion = state.suggestion.flatMap { $0.key == key ? $0 : nil }
      let words = key.text + before.suffix(suggestion?.spaces ?? 0)
      if let suggestion, suggestion.replaces > 0 {
        replace(suggestion, with: words)
      } else {
        insert(KeyboardText.spaced(words, after: before))
      }
    }
  }

  func space() { insert(" ") }

  func delete() {
    field?.deleteBackward()
    read()
  }

  func click() { UIDevice.current.playInputClick() }

  private func insert(_ text: String) {
    guard let field else { return }
    // Without this, iOS drops a word that is still being composed (Japanese, Pinyin).
    field.unmarkText()
    if field.accepts(text) { field.insertText(text) }
    read()
  }

  /// Puts the words where their short form or another spelling stands.
  private func replace(_ suggestion: Suggestions.Found, with text: String) {
    guard let field, let caret = field.selectedTextRange, caret.isEmpty else { return }
    let before = field.textBeforeCaret
    let start = before.index(before.endIndex, offsetBy: -suggestion.spaces - suggestion.replaces)
    guard let from = field.position(from: caret.start, offset: -before[start...].utf16.count),
      let range = field.textRange(from: from, to: caret.start)
    else { return }
    // Typing over a selection is the one way that a field's undo and delegate both know.
    field.selectedTextRange = range
    if field.accepts(text) { field.insertText(text) } else { field.selectedTextRange = caret }
    read()
  }
}

extension UIUserInterfaceStyle {
  fileprivate init(_ appearance: UIKeyboardAppearance) {
    switch appearance {
    case .dark: self = .dark
    case .light: self = .light
    default: self = .unspecified
    }
  }
}
