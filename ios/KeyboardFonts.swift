import CoreText
import SwiftUI
import UIKit

/// The keyboard's typefaces.
struct KeyboardFonts {
  /// Draws the one-piece signs and the vowelled Arabic. iOS's own fonts have ﷺ, but show an empty box for the newer signs.
  let arabic: UIFont
  private let words: String?

  init(_ fonts: KeyboardLayout.Fonts?) {
    arabic = fonts?.arabic.flatMap { UIFont(name: Self.postScriptName($0), size: 48) } ?? Self.scheherazade
    words = fonts?.words.map(Self.postScriptName)
  }

  func words(_ size: CGFloat) -> Font {
    words.map { .custom($0, fixedSize: size) } ?? .system(size: size)
  }

  /// expo-font registers a typeface under the name the app gives it, as a family of one.
  private static func postScriptName(_ name: String) -> String {
    UIFont.fontNames(forFamilyName: name).first ?? name
  }

  /// Read from the file and never registered, so it can't get in the way of a copy that the app loads itself.
  private static let scheherazade: UIFont = {
    for bundle in [Bundle(for: BarContainer.self), .main] {
      guard
        let resources = bundle.url(forResource: "ExpoIslamicKeyboard", withExtension: "bundle").flatMap(Bundle.init),
        let file = resources.url(forResource: "ScheherazadeNew-Regular", withExtension: "ttf"),
        let faces = CTFontManagerCreateFontDescriptorsFromURL(file as CFURL) as? [CTFontDescriptor],
        let face = faces.first
      else { continue }
      return CTFontCreateWithFontDescriptor(face, 48, nil) as UIFont
    }
    return .systemFont(ofSize: 48)
  }()
}
