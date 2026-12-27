@preconcurrency import CoreGraphics
import CoreText
import SwiftUI

/// Arabic drawn as one outline and placed by its ink.
///
/// An Arabic typeface leaves room above and below its letters for their marks, so as `Text` a sign sits too high on a key
/// and gets cut off. An outline can be centred, and made smaller when it's too wide or too tall for its key.
struct ArabicShape: Shape {
  enum Alignment {
    /// The ink in the middle, for a sign or a mark.
    case ink
    /// On a shared line with the keys beside it, for a mark on its circle.
    case baseline
    /// On a shared line and at one size with the keys beside it, for words.
    case words
  }

  private let outline: CGPath
  private let scale: CGFloat
  private let alignment: Alignment
  private let em: CGFloat

  init(_ text: String, font: UIFont, size: CGFloat, alignment: Alignment = .ink) {
    outline = Self.outline(of: text, font)
    scale = size / font.pointSize
    self.alignment = alignment
    em = font.pointSize
  }

  /// How wide it is at its own size.
  var width: CGFloat { outline.boundingBoxOfPath.width * scale }

  /// SwiftUI mirrors shapes in a right-to-left interface, which would turn the writing around.
  @available(iOS 17.0, *)
  var layoutDirectionBehavior: LayoutDirectionBehavior { .fixed }

  func path(in rect: CGRect) -> Path {
    let box = outline.boundingBoxOfPath
    guard !box.isNull, box.width > 0, box.height > 0 else { return Path() }
    // Words are made smaller together: each counts as tall as a line of vowelled words, 1.58 em.
    let height = alignment == .words ? max(box.height, em * 1.58) : box.height
    let scale = min(scale, rect.width / box.width, rect.height / height)
    let half = rect.height / scale / 2
    // 0.27 em above the baseline is the middle of a line of vowelled words. It gives way to marks that need the room.
    let middle = alignment == .ink ? box.midY : min(max(em * 0.27, box.maxY - half), box.minY + half)
    return Path(outline).applying(
      CGAffineTransform(translationX: rect.midX, y: rect.midY)
        .scaledBy(x: scale, y: -scale)
        .translatedBy(x: -box.midX, y: -middle))
  }

  /// Lines stand one under the other, centred, and as close together as the words within a sign.
  private static func outline(of text: String, _ font: UIFont) -> CGPath {
    let lines = text.split(separator: "\n").map { line(String($0), font) }
    if lines.count == 1 { return lines[0] }
    let whole = CGMutablePath()
    var bottom: CGFloat = 0
    for line in lines {
      let box = line.boundingBoxOfPath
      whole.addPath(line, transform: CGAffineTransform(translationX: -box.midX, y: bottom - box.maxY))
      bottom -= box.height + font.pointSize * 0.04
    }
    return whole
  }

  private static func line(_ text: String, _ font: UIFont) -> CGPath {
    let line = CTLineCreateWithAttributedString(NSAttributedString(string: text, attributes: [.font: font]))
    let path = CGMutablePath()
    for run in CTLineGetGlyphRuns(line) as? [CTRun] ?? [] {
      let count = CTRunGetGlyphCount(run)
      var glyphs = [CGGlyph](repeating: 0, count: count)
      var positions = [CGPoint](repeating: .zero, count: count)
      CTRunGetGlyphs(run, CFRange(location: 0, length: 0), &glyphs)
      CTRunGetPositions(run, CFRange(location: 0, length: 0), &positions)
      // The font that draws this run: for a letter the typeface lacks, the one iOS has put in its place.
      guard let used = (CTRunGetAttributes(run) as NSDictionary)[kCTFontAttributeName] else { continue }
      for (glyph, position) in zip(glyphs, positions) {
        guard let outline = CTFontCreatePathForGlyph(used as! CTFont, glyph, nil) else { continue }
        path.addPath(outline, transform: CGAffineTransform(translationX: position.x, y: position.y))
      }
    }
    return path
  }
}
