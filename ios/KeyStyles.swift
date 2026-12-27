import SwiftUI

enum Metrics {
  /// Between two keys, and around them.
  static let gap: CGFloat = 6
  static let cornerRadius: CGFloat = 9
  /// The bar's keys, and the room around them.
  static let bar: CGFloat = 44
  static let barMargin: CGFloat = 8
  /// The lowest a row of words may be: with it, five fit on an iPhone with Face ID that shows no suggestions above its
  /// letters. Where the rows of a page can't all have it, the page scrolls.
  static let wordRow: CGFloat = 35
  /// The lowest a row of letters may be: as low as iOS's own with the iPhone on its side.
  static let letterRow: CGFloat = 32
  /// About the height of a row on a page that scrolls.
  static let scrollingRow: CGFloat = 48
  /// From this width on, two rows of words fit side by side.
  static let pairedRows: CGFloat = 640
  /// The row of what goes with the words just written.
  static let suggestion: CGFloat = 36
  /// How softly the last row in sight of a page that scrolls disappears.
  static let fade: CGFloat = 16
  /// The space bar and delete.
  static let bottomRow: CGFloat = 44
  /// The title at the start of a row.
  static let title: CGFloat = 96
}

extension ShapeStyle where Self == Color {
  /// Captions and titles. For a reader who doesn't know Arabic, they are all there is to read, so they stay dark enough.
  static var caption: Color { .primary.opacity(0.65) }
}

/// A key like iOS's own: it changes and clicks as the finger goes down, and writes as it's lifted.
@available(iOS 17.0, *)
struct KeyStyle: ButtonStyle {
  let click: () -> Void

  @Environment(\.colorScheme) private var scheme

  func makeBody(configuration: Configuration) -> some View {
    configuration.label
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .background(color(configuration.isPressed), in: .rect(cornerRadius: Metrics.cornerRadius, style: .continuous))
      .contentShape(.rect)
      .onChange(of: configuration.isPressed) { _, isPressed in if isPressed { click() } }
  }

  /// The colours of iOS 26's keys.
  private func color(_ isPressed: Bool) -> Color {
    if scheme == .dark { return .white.opacity(isPressed ? 0.32 : 0.163) }
    return isPressed ? .black.opacity(0.09) : .white
  }
}

/// A key on the bar: its face dims under the finger.
@available(iOS 17.0, *)
struct BarKeyStyle: ButtonStyle {
  let click: () -> Void

  func makeBody(configuration: Configuration) -> some View {
    configuration.label
      .contentShape(.rect)
      .opacity(configuration.isPressed ? 0.4 : 1)
      .onChange(of: configuration.isPressed) { _, isPressed in if isPressed { click() } }
  }
}

extension View {
  /// Tells VoiceOver what a key is. Keys keep their size at the largest text sizes, so there iOS shows the name large
  /// while a key is held.
  func named(_ key: KeyboardLayout.Key) -> some View {
    accessibilityLabel(Text(key.spoken))
      .accessibilityAddTraits(.isKeyboardKey)
      .accessibilityShowsLargeContentViewer { Text(key.label ?? key.face) }
  }
}

extension KeyboardLayout.Key {
  /// ʿ and ʾ are small marks at the top of a line. On a key they're drawn larger, in the middle.
  var isRaised: Bool { face == "ʿ" || face == "ʾ" }

  /// The Arabic in an Arabic voice, then the name in the interface's language.
  fileprivate var spoken: AttributedString {
    guard let arabic else { return AttributedString(label ?? face) }
    var spoken = AttributedString(arabic)
    spoken.languageIdentifier = "ar"
    return label.map { spoken + AttributedString(", \($0)") } ?? spoken
  }
}
