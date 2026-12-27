import UIKit

/// Limits a field's length in its delegate, as React Native's `maxLength` does.
private final class MaxLength: NSObject, UITextViewDelegate, UITextFieldDelegate {
  var most = 1000

  func textView(_ view: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
    allows(view.text, range, text)
  }

  func textField(_ field: UITextField, shouldChangeCharactersIn range: NSRange, replacementString text: String) -> Bool
  {
    allows(field.text, range, text)
  }

  private func allows(_ old: String?, _ range: NSRange, _ new: String) -> Bool {
    (old ?? "").utf16.count - range.length + new.utf16.count <= most
  }
}

@MainActor
final class KeyboardTests {
  private let one: UITextField
  private let many: UITextView
  /// Turns the screen on its side, or upright again.
  private let turn: (Bool) -> Void
  private let limit = MaxLength()
  private let controller = KeyboardController()
  private let english = layout("en")
  private var failures = 0
  private var kind = ""

  init(one: UITextField, many: UITextView, turn: @escaping (Bool) -> Void) {
    self.one = one
    self.many = many
    self.turn = turn
    one.delegate = limit
    many.delegate = limit
  }

  func run() async {
    expect("the typeface is found", KeyboardFonts(nil).arabic.fontName, "ScheherazadeNew-Regular")
    fillsRows()
    knowsNames()
    controller.setLayout(english)
    // An iPad gives no field the focus while the app is still opening.
    await wait()
    for field in [one, many] as [any KeyboardField] {
      kind = field is UITextField ? "one line: " : "many lines: "
      await appears(on: field)
      writes(in: field)
      suggests(in: field)
      await opens(on: field)
      await comesBack(to: field)
    }
    kind = ""
    await turns()
    await losesStrip()
    await losesSuggestions()
    await moves()
    await goes()
    await stepsAside()
    print(failures == 0 ? "passed: all" : "passed: all but \(failures)")
  }

  // MARK: - Tests

  private func fillsRows() {
    let keys = #"{"id":"a","face":"a"},{"id":"b","face":"b","span":2},{"id":"c","face":"c","span":2}"#
    let json = #"{"columns":4,"keys":[\#(keys)]}"#
    let group = try! JSONDecoder().decode(KeyboardLayout.Group.self, from: Data(json.utf8))
    expect("a wide key goes where its columns are free", group.rows.map { $0.map(\.id) }, [["a", "b"], ["c"]])
  }

  private func knowsNames() {
    let known = english.suggestions!
    let suggestions = Suggestions(known, in: english)
    func isFound(_ key: String, _ text: String, replaces: Int) -> Bool {
      let found = suggestions.find(in: text)
      return found?.key.id == key && found?.replaces == replaces
    }
    let names = known.names.flatMap { key, names in names.filter { !isFound(key, "of \($0)", replaces: 0) } }
    expect("every name brings its key", names, [])
    let spellings = known.spellings.flatMap { key, all in all.filter { !isFound(key, $0, replaces: $0.count) } }
    expect("every spelling gives way to its key", spellings, [])
    expect("and what has none brings nothing", known.except.filter { suggestions.find(in: $0) != nil }, [])
    let words = english.pages.filter { $0.kind == .words }.flatMap { $0.groups.flatMap(\.keys) }.map(\.text)
    expect("nor do a key's own words", words.filter { suggestions.find(in: "Umar \($0) ") != nil }, [])

    let (prophet, peace) = ("ṣallā llāhu ʿalayhi wa-sallam", "ʿalayhi s-salām")
    let (him, her, both) = ("raḍiya llāhu ʿanhu", "raḍiya llāhu ʿanhā", "raḍiya llāhu ʿanhumā")
    let them = "raḍiya llāhu ʿanhum"
    // In Arabic, without typing it here.
    func arabic(_ key: String, _ isIt: (String) -> Bool) -> String {
      known.names[key]!.first { (0x600...0x6FF).contains($0.unicodeScalars.first!.value) && isIt($0) }!
    }
    let muhammad = arabic(prophet) { _ in true }
    let ibn = "\u{627}\u{628}\u{646}"
    let ibnAbbas = arabic(both) { $0.hasPrefix(ibn) }
    let umar = arabic(him) { $0.hasPrefix("\u{639}\u{645}\u{631}") }
    let ali = arabic(him) { $0.hasPrefix("\u{639}\u{644}\u{64A}") }
    for (text, key, replaces) in [
      ("our Prophet Muhammad ", prophet, 0), ("Muhammad's", prophet, 0), ("Hz. Muhammed'in", prophet, 0),
      ("la naissance de Muhammad ", prophet, 0), ("la fille d’Abou Bakr", him, 0), ("Allah, qu'Ali", him, 0),
      ("Muhammad (", prophet, 0), ("Muhammad (saw)", prophet, 5), ("Muhammad saw ", prophet, 3),
      ("P.B.U.H.", prophet, 8),
      ("MOÏSE", peace, 0), ("Musa pbuh", peace, 4), ("Musa peace be upon him", peace, 17), ("Prophet Job", peace, 0),
      ("Abu Musa", him, 0), ("Umar bin Khattab", him, 0), ("Umar (r.a.)", him, 6), ("Ibn Umar", both, 0),
      ("ʿĀʾisha", her, 0), ("Aisha ra", her, 2), ("Umar ibn Abd al-Aziz", "raḥimahu llāh", 0),
      ("Insha'Allah ", "In shāʾa llāh", 11), ("he said in sha Allah", "In shāʾa llāh", 12),
      // "And", "to" and "and with" are one word with the name in Arabic.
      ("\u{648}\(muhammad)", prophet, 0), ("\u{644}\(muhammad)", prophet, 0), ("\u{648}\u{628}\(muhammad)", prophet, 0),
      ("\(muhammad) (\u{635})", prophet, 3), ("\(muhammad)\u{627}", prophet, 0),
      ("\u{648}\(ibnAbbas)", both, 0),
      // Someone who is named with a father who gets one too.
      ("Hudhayfah", him, 0), ("Hudhayfah ibn al-Yaman", both, 0), ("Aisha bint Abi Bakr", both, 0),
      ("Imran ibn Husayn", both, 0), ("Abd Allah bin Umar", both, 0), ("Abdul-lah ibn Abbas", both, 0),
      ("by ibn Umar", both, 0), ("Ömer b. Hattâb", him, 0),
      // More than one.
      ("Abu Bakr and Umar", both, 0), ("Abu Bakr and Umar (ra)", both, 4), ("al-Hasan et al-Husayn", both, 0),
      ("Abu Bakr, Umar and Uthman", them, 0), ("Abu Bakr, Umar, and Uthman", them, 0), ("Abu Bakr, Umar", him, 0),
      ("Abu Hurayra and Ibn Abbas", them, 0), ("the Prophet and Abu Bakr", him, 0), ("Musa and Umar", him, 0),
      ("Ibrahim ve İsmail", "ʿalayhimā s-salām", 0), ("Jesus, son of Mary", peace, 0),
      ("Jesus the son of Mary", peace, 0), ("the Prophet of Allah", prophet, 0),
      ("the companions of the Prophet", prophet, 0), ("the Companions", them, 0),
      ("\(umar) \u{648}\(ali)", both, 0), ("\(umar) \u{648} \(ali)", both, 0),
      // "I am": not a father's name.
      ("Bilin ki ben Rasûlullah", prophet, 0), ("dass ich bin Ali", him, 0),
      ("それからウマル", him, 0), ("預言者", prophet, 0),
    ] {
      let found = suggestions.find(in: text)
      expect("“\(text)” brings", found?.key.id, key)
      expect("and \(replaces) characters give way", found?.replaces, replaces)
    }
    for text in [
      "", "Muhammad,", "Muhammad. ", "Muhammad\n", "Muhammad \u{fdfa}", "Muhammad was", "I saw", "a new job", "he said",
      "a Muslim", "inshallah.", "Muhammad Ali", "Abd Allah", "\u{639}\u{644}\u{649}",
      // Somebody else's father, son or mother.
      "Abu Muhammad", "Umm Muhammad", "Ahmad bin Muhammad", "Nafi ibn Umar", "Nafi bin Umar", "Urwah ibn al-Zubayr",
      "\(muhammad) \(ibnAbbas.replacingOccurrences(of: ibn, with: "\u{628}\u{646}"))",
      "Don't shoot the messenger",
      // There's no key for three women.
      "Aisha, Hafsa and Umm Salama",
      // "Mary" and "diary" end in what is Ali in Japanese.
      "メアリー", "ダイアリー",
    ] {
      expect("“\(text)” brings nothing", suggestions.find(in: text)?.key.id, nil)
    }
  }

  private func suggests(in field: any KeyboardField) {
    let her = key("raḍiya llāhu ʿanhā")
    let words = her.text
    set("Aisha ", in: field)
    expect("what is said after her name is suggested", controller.state.suggestion?.key, her)
    expect("and is on the page that opens", controller.state.page(of: english)?.id, "blessings")
    controller.write(her, as: .words)
    expect("its words go after her name, before the space", text(of: field), "Aisha \(words) ")
    expect("and then nothing is suggested", controller.state.suggestion, nil)
    set("Aisha", in: field)
    controller.write(her, as: .words)
    expect("a space that isn't there isn't added", text(of: field), "Aisha \(words)")
    set("Aisha said", in: field)
    select(6, 0, in: field)
    controller.write(her, as: .words)
    expect("in the middle of a sentence too", text(of: field), "Aisha \(words) said")

    set("She said: Aisha (ra) ", in: field)
    controller.write(her, as: .words)
    expect("the words take the short form's place", text(of: field), "She said: Aisha \(words) ")
    field.undoManager?.undo()
    expect("which can be undone", text(of: field), "She said: Aisha (ra) ")

    let phrase = key("In shāʾa llāh")
    set("inshallah tomorrow", in: field)
    select(9, 0, in: field)
    controller.write(phrase, as: .words)
    expect("a phrase takes the place of its spelling", text(of: field), "\(phrase.face) tomorrow")

    set("Umar ra", in: field)
    limit.most = 10
    controller.write(key("raḍiya llāhu ʿanhu"), as: .words)
    expect("nothing goes over maxLength there either", text(of: field), "Umar ra")
    limit.most = 1000
    controller.write(key("ʿalayhi s-salām"), as: .words)
    expect("another key leaves what is written", text(of: field).hasPrefix("Umar ra "), true)
  }

  private func appears(on field: any KeyboardField) async {
    controller.attach(to: field)
    field.becomeFirstResponder()
    await wait()
    expect("the bar is on the screen", field.inputAccessoryView?.window != nil, true)
    controller.detach()
    await wait()
    expect("and gone when it's taken off", field.inputAccessoryView == nil, true)
    // As when a field takes the focus first and the keyboard comes after it.
    controller.attach(to: field)
    await wait()
    expect("it comes to a field that is being written in", field.inputAccessoryView?.window != nil, true)
  }

  private func writes(in field: any KeyboardField) {
    let sign = english.first
    set("Muhammad", in: field)
    controller.write(sign, as: .words)
    expect("a space goes before a word", text(of: field), "Muhammad \u{fdfa}")
    field.undoManager?.undo()
    expect("it can be undone", text(of: field), "Muhammad")
    field.undoManager?.redo()
    expect("and done again", text(of: field), "Muhammad \u{fdfa}")

    for (before, after) in [
      ("he ", "he \u{fdfa}"), ("(", "(\u{fdfa}"), ("“", "“\u{fdfa}"), ("", "\u{fdfa}"),
    ] {
      set(before, in: field)
      controller.write(sign, as: .words)
      expect("no space after “\(before)”", text(of: field), after)
    }

    set("Hello", in: field)
    limit.most = 6
    controller.write(sign, as: .words)
    expect("nothing goes over maxLength", text(of: field), "Hello")
    limit.most = 7
    controller.write(sign, as: .words)
    expect("and what fits goes in", text(of: field), "Hello \u{fdfa}")
    limit.most = 1000

    var changes = 0
    let observer = NotificationCenter.default.addObserver(
      forName: type(of: field).didChange, object: field, queue: nil
    ) { _ in MainActor.assumeIsolated { changes += 1 } }
    controller.write(sign, as: .words)
    NotificationCenter.default.removeObserver(observer)
    expect("one key is one change", changes, 1)

    set("abc def", in: field)
    select(4, 3, in: field)
    controller.write(sign, as: .words)
    expect("a selection is replaced", text(of: field), "abc \u{fdfa}")

    set("", in: field)
    field.setMarkedText("\u{304b}", selectedRange: NSRange(location: 1, length: 0))
    controller.write(sign, as: .words)
    expect("a word being composed is kept", text(of: field), "\u{304b} \u{fdfa}")

    let her = key("raḍiya llāhu ʿanhā")
    set("Aisha", in: field)
    controller.write(her, as: .words)
    expect("another honorific is written in words", text(of: field), "Aisha \(her.text)")

    set("", in: field)
    controller.write(key("ā"), as: .letters)
    controller.write(key("ā"), as: .letters)
    expect("a sentence begins with a capital", text(of: field), "Āā")
    set("One. two", in: field)
    expect("no capital after a word", controller.state.isCapital, false)
    select(5, 0, in: field)
    expect("a capital where a sentence begins", controller.state.isCapital, true)
    select(8, 0, in: field)
    expect("and none again", controller.state.isCapital, false)

    set("x", in: field)
    controller.write(key("\u{671}"), as: .letters)
    expect("a letter gets no space", text(of: field), "x\u{671}")
    controller.delete()
    controller.space()
    expect("delete and space", text(of: field), "x ")
  }

  private func opens(on field: any KeyboardField) async {
    let letters = keyboardHeight
    controller.toggle()
    await wait()
    await wait(until: { keyboardHeight == letters })
    expect("the pages are on the screen", field.inputView?.window != nil, true)
    expect("as tall as the letters", keyboardHeight, letters)
    controller.toggle()
    await wait()
    expect("the letters come back", field.inputView == nil, true)
    controller.toggle()
    await wait()
    field.resignFirstResponder()
    await wait()
    expect("a field that is left goes back to the letters", field.inputView == nil && !controller.state.isOpen, true)
    expect("and keeps its bar", field.inputAccessoryView != nil, true)
  }

  /// React Native empties a text view when it's unmounted, and may use it again.
  private func comesBack(to field: any KeyboardField) async {
    field.inputAccessoryView = nil
    field.becomeFirstResponder()
    controller.attach(to: field)
    await wait()
    expect("a field that is used again gets its bar again", field.inputAccessoryView?.window != nil, true)
  }

  private func turns() async {
    let upright = keyboardHeight
    controller.toggle()
    await wait()
    for onItsSide in [true, false] {
      turn(onItsSide)
      await wait()
      await wait()
      expect("nothing covers the pages \(onItsSide ? "on its side" : "upright again")", (gap ?? -1) >= 0, true)
      // Where the page is wide, its rows stand two by two if they'd be too low one under the other.
      if onItsSide { expect("fewer than two rows are out of sight", hidden < 2 * 48, true) }
      if UIDevice.current.userInterfaceIdiom == .pad { expect("every row is in sight", hidden <= 0, true) }
    }
    await wait(until: { keyboardHeight == upright })
    expect("as tall as the letters again", keyboardHeight, upright)
    controller.toggle()
    await wait()
  }

  /// An iPad has a strip above the letters and the pages, unless the app takes it away from a field.
  private func losesStrip() async {
    many.inputAssistantItem.leadingBarButtonGroups = []
    many.inputAssistantItem.trailingBarButtonGroups = []
    many.resignFirstResponder()
    await wait()
    many.becomeFirstResponder()
    await wait()
    let letters = keyboardHeight
    controller.toggle()
    await wait()
    await wait(until: { keyboardHeight == letters })
    expect("as tall as letters without a strip", keyboardHeight, letters)
    controller.toggle()
    await wait()
  }

  /// A field without autocorrection has no suggestions over its letters, so its pages are lower.
  private func losesSuggestions() async {
    many.resignFirstResponder()
    many.autocorrectionType = .no
    many.spellCheckingType = .no
    await wait()
    many.becomeFirstResponder()
    await wait()
    for page in english.pages where page.kind == .words {
      controller.state.choose(page)
      controller.toggle()
      await wait()
      if many.window!.safeAreaInsets.bottom > 0 {
        await wait(until: { hidden <= 0 })
        if hidden > 0 { print("measured: \(measurements)") }
        expect("without suggestions, no part of \(page.id) is out of sight", max(hidden, 0), 0)
      } else {
        // An iPhone SE has no room for them all.
        await wait(until: { (0.4...0.8).contains(cut) })
        expect(
          "without suggestions, the last row in sight of \(page.id) is cut through", (0.4...0.8).contains(cut), true)
      }
      controller.toggle()
      await wait()
    }
  }

  private func moves() async {
    one.becomeFirstResponder()
    controller.attach(to: one)
    await wait()
    expect("the bar moves to another field", one.inputAccessoryView?.window != nil, true)
    expect("and leaves the one before", many.inputAccessoryView == nil, true)
    controller.setLayout(Self.layout("ar"))
    await wait()
    expect("other keys take its place", one.inputAccessoryView?.window != nil, true)
    controller.toggle()
    await wait()
    expect("in Arabic too", one.inputView?.window != nil, true)
    controller.detach()
    await wait()
    expect("and all of it goes", one.inputView == nil && one.inputAccessoryView == nil, true)
  }

  /// iOS 26 keeps the view that stood in the letters' place for good, so nothing of ours may be left in it.
  private func goes() async {
    weak var state: KeyboardState?
    let field = UITextView(frame: many.frame)
    many.superview?.addSubview(field)
    await open(on: field) { state = $0 }
    field.resignFirstResponder()
    field.removeFromSuperview()
    await wait(until: { state == nil })
    expect("a keyboard that has gone leaves nothing behind", state == nil, true)
  }

  /// An app can have these keys in a keyboard extension as well. While that one is open, the bar isn't there.
  private func stepsAside() async {
    many.becomeFirstResponder()
    await wait()
    let controller = KeyboardController()
    let open = many.textInputMode?.primaryLanguage
    expect("iOS says which keyboard is open", open != nil, true)
    for (language, hasBar) in [(open, false), ("mul", true), (nil, true)] {
      controller.setLayout(Self.layout("en", extensionLanguage: language))
      controller.attach(to: many)
      expect("the app's own keyboard is \(language ?? "nowhere")", many.inputAccessoryView != nil, hasBar)
    }
    controller.detach()
  }

  /// A keyboard of its own for a field, with its pages open.
  private func open(on field: UITextView, _ tell: (KeyboardState) -> Void) async {
    let controller = KeyboardController()
    tell(controller.state)
    controller.setLayout(english)
    controller.attach(to: field)
    field.becomeFirstResponder()
    await wait()
    controller.toggle()
    await wait()
    expect("another keyboard's pages are on the screen", field.inputView?.window != nil, true)
    controller.detach()
  }

  // MARK: - Help

  private static func layout(_ language: String, extensionLanguage: String? = nil) -> KeyboardLayout {
    let file = Bundle.main.url(forResource: language, withExtension: "json")!
    var json = try! JSONSerialization.jsonObject(with: Data(contentsOf: file)) as! [String: Any]
    json["extensionLanguage"] = extensionLanguage
    return try! JSONDecoder().decode(KeyboardLayout.self, from: JSONSerialization.data(withJSONObject: json))
  }

  private func key(_ id: String) -> KeyboardLayout.Key {
    (english.bar.keys + english.pages.flatMap { $0.groups.flatMap(\.keys) }).first { $0.id == id }!
  }

  private var keyboardHeight: CGFloat {
    guard let bar = controller.bar, let window = bar.window else { return 0 }
    return window.bounds.height - bar.convert(bar.bounds, to: window).maxY
  }

  private var gap: CGFloat? {
    guard let bar = controller.bar, let pages = many.inputView, let screen = pages.window?.screen else { return nil }
    return pages.convert(pages.bounds, to: screen.coordinateSpace).minY
      - bar.convert(bar.bounds, to: screen.coordinateSpace).maxY
  }

  private var page: UIScrollView? {
    func scrollView(in view: UIView) -> UIScrollView? {
      view as? UIScrollView ?? view.subviews.lazy.compactMap(scrollView).first
    }
    return many.inputView.flatMap(scrollView)
  }

  /// How far one has to scroll to see the whole page.
  private var hidden: CGFloat {
    guard let page else { return .infinity }
    return page.contentSize.height - page.bounds.height
  }

  /// What the height of a page follows from.
  private var measurements: String {
    guard let pages = many.inputView as? PagesContainer, let bar = controller.bar else { return "no pages" }
    let gap = pages.gap(under: bar).map { "\($0)" } ?? "none"
    return "bar \(bar.bounds.height), gap \(gap), strip \(pages.strip), pages \(pages.bounds.height)"
      + " of \(pages.intrinsicContentSize.height), page \(page?.bounds.height ?? 0)"
  }

  /// How much of the last row in sight shows, when a page of five rows scrolls.
  private var cut: CGFloat {
    guard let page else { return 0 }
    let row = (page.contentSize.height - Metrics.fade + Metrics.gap) / 5
    return (page.bounds.height / row).truncatingRemainder(dividingBy: 1)
  }

  private func wait() async { try? await Task.sleep(for: .milliseconds(700)) }

  /// For what iOS settles in more than one step, five seconds at most. The first time the pages open on iOS 26.2, they
  /// learn about the strip above them only then, and GitHub's computers can take longer than a moment for that.
  private func wait(until hasSettled: () -> Bool) async {
    for _ in 0..<50 where !hasSettled() { try? await Task.sleep(for: .milliseconds(100)) }
  }

  private func text(of field: any KeyboardField) -> String {
    field.textRange(from: field.beginningOfDocument, to: field.endOfDocument).flatMap { field.text(in: $0) } ?? ""
  }

  private func set(_ text: String, in field: any KeyboardField) {
    if let field = field as? UITextField { field.text = text }
    if let field = field as? UITextView { field.text = text }
    // What was written before this can't be undone in another text.
    field.undoManager?.removeAllActions()
    select(text.utf16.count, 0, in: field)
  }

  private func select(_ location: Int, _ length: Int, in field: any KeyboardField) {
    let start = field.position(from: field.beginningOfDocument, offset: location)!
    field.selectedTextRange = field.textRange(from: start, to: field.position(from: start, offset: length)!)
  }

  private func expect<Value: Equatable>(_ what: String, _ value: Value, _ expected: Value) {
    if value == expected { return print("ok \(kind)\(what)") }
    failures += 1
    print("FAILED \(kind)\(what): \(value), not \(expected)")
  }
}
