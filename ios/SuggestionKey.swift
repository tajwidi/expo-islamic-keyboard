import SwiftUI

/// What goes with the words just written, spelled out in a row of its own like the words that iOS suggests.
@available(iOS 17.0, *)
struct SuggestionKey: View {
  let key: KeyboardLayout.Key
  let fonts: KeyboardFonts
  weak var actions: KeyboardActions?

  var body: some View {
    Button {
      actions?.write(key, as: .words)
    } label: {
      // Both parts at one scale, the largest at which they fit side by side.
      ViewThatFits(in: .horizontal) {
        ForEach([1, 0.92, 0.84, 0.76], id: \.self) { scale in spelledOut(scale) }
      }
      .padding(.horizontal, 12)
      .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    .buttonStyle(BarKeyStyle { actions?.click() })
    .named(key)
  }

  private func spelledOut(_ scale: CGFloat) -> some View {
    HStack(spacing: 8) {
      if key.isPhrase {
        let words = ArabicShape(key.face, font: fonts.arabic, size: 21 * scale, alignment: .words)
        words.frame(width: words.width, height: 34)
      } else {
        ArabicShape(key.face, font: fonts.arabic, size: 25).frame(width: 34, height: 30)
      }
      if let said = key.said {
        Text(said).font(fonts.words(17 * scale)).lineLimit(1)
      }
    }
  }
}

extension KeyboardLayout.Key {
  /// Words in one line, and not a sign or words one under the other.
  fileprivate var isPhrase: Bool { face.contains(" ") }
}
