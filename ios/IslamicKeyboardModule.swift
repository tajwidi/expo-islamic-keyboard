import ExpoModulesCore

public final class IslamicKeyboardModule: Module {
  public func definition() -> ModuleDefinition {
    Name("ExpoIslamicKeyboard")

    /// The language the reader has chosen for this app, or else for the iPhone.
    Constant("language") { Locale.preferredLanguages.first }

    Constant("isAvailable") { () -> Bool in
      if #available(iOS 17.0, *) { true } else { false }
    }

    View(IslamicKeyboardView.self) {
      Prop("field") { (view: IslamicKeyboardView, field: String) in view.field = field }
      Prop("layout") { (view: IslamicKeyboardView, layout: String) in view.setLayout(layout) }
      OnViewDidUpdateProps { view in view.attach() }
    }
  }
}
