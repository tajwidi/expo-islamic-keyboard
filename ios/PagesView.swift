import SwiftUI

/// What stands in the letters' place: a page of keys, and under it a space bar and delete.
@available(iOS 17.0, *)
struct PagesView: View {
  let layout: KeyboardLayout
  let fonts: KeyboardFonts
  let state: KeyboardState
  weak var actions: KeyboardActions?

  var body: some View {
    VStack(spacing: Metrics.gap) {
      if let page = state.page(of: layout) {
        PageView(page: page, fonts: fonts, suggestion: state.suggestion?.key, actions: actions)
          .id(page.id)
          .transition(.opacity)
          .frame(maxHeight: .infinity)
          .animation(.easeOut(duration: 0.15), value: page.id)
      }
      bottomRow
    }
    .foregroundStyle(.primary)
  }

  private var bottomRow: some View {
    HStack(spacing: Metrics.gap) {
      Button {
        actions?.space()
      } label: {
        Color.clear
      }
      .buttonStyle(KeyStyle { actions?.click() })
      .accessibilityLabel(layout.names.space)
      .accessibilityAddTraits(.isKeyboardKey)

      DeleteKey(name: layout.names.delete, actions: actions).frame(width: 84)
    }
    .frame(height: Metrics.bottomRow)
    .padding(.horizontal, Metrics.gap)
  }
}

/// Deletes on, for as long as it's held.
@available(iOS 17.0, *)
struct DeleteKey: View {
  let name: String
  weak var actions: KeyboardActions?

  var body: some View {
    Button {
      actions?.delete()
    } label: {
      Image(systemName: "delete.backward").font(.system(size: 18))
    }
    .buttonStyle(KeyStyle { actions?.click() })
    .buttonRepeatBehavior(.enabled)
    .accessibilityLabel(name)
    .accessibilityAddTraits(.isKeyboardKey)
  }
}

/// The rows of a page share its height. When that makes them too low for a finger, rows of words stand two by two if the
/// page is wide enough. When it isn't, the page scrolls.
///
/// What goes with the words just written stands above the rows, which keep their height and scroll. Not above letters:
/// those have to stay where they are while someone types.
@available(iOS 17.0, *)
struct PageView: View {
  let page: KeyboardLayout.Page
  let fonts: KeyboardFonts
  let suggestion: KeyboardLayout.Key?
  weak var actions: KeyboardActions?

  @Environment(\.layoutDirection) private var direction

  private struct Row: Identifiable {
    let id: Int
    let title: String?
    let columns: Int
    let keys: [KeyboardLayout.Key]
  }

  private var rows: [Row] {
    page.groups
      .flatMap { group in group.rows.map { (group.title, group.columns, $0) } }
      .enumerated()
      .map { Row(id: $0, title: $1.0, columns: $1.1, keys: $1.2) }
  }

  /// The rows as they stand from top to bottom, with one or two of them side by side.
  private func lines(in room: CGSize) -> [[Row]] {
    let rows = rows
    let isLow = height(of: rows.count, in: room) < lowest
    let across = isLow && page.kind == .words && room.width >= Metrics.pairedRows ? 2 : 1
    return stride(from: 0, to: rows.count, by: across).map { Array(rows[$0..<min($0 + across, rows.count)]) }
  }

  /// The height of each of so many lines when they share the page.
  private func height(of count: Int, in room: CGSize) -> CGFloat {
    (room.height + Metrics.gap) / CGFloat(max(count, 1)) - Metrics.gap
  }

  /// The height of a line when the page scrolls. The last one in sight is always cut through: if it were whole, the page
  /// would seem to end there.
  private func scrollingHeight(in room: CGSize) -> CGFloat {
    let inSight = room.height / (Metrics.scrollingRow + Metrics.gap)
    let whole = inSight.rounded(.down)
    let part = min(max(inSight - whole, 0.5), 0.75)
    return room.height / (whole + part) - Metrics.gap
  }

  private var lowest: CGFloat { page.kind == .letters ? Metrics.letterRow : Metrics.wordRow }

  var body: some View {
    GeometryReader { room in
      let lines = lines(in: room.size)
      let shared = height(of: lines.count, in: room.size)
      let isShared = shared >= lowest
      let suggestion = page.kind == .words ? suggestion : nil
      let fits = isShared && suggestion == nil
      ScrollView {
        VStack(spacing: Metrics.gap) {
          if let suggestion {
            SuggestionKey(key: suggestion, fonts: fonts, actions: actions)
              .frame(height: Metrics.suggestion)
              .transition(.opacity)
          }
          ForEach(lines, id: \.first?.id) { line in
            HStack(spacing: Metrics.gap) {
              ForEach(line, content: view)
              // A last row on its own keeps the width of those above.
              if line.count < lines[0].count { Color.clear.frame(maxWidth: .infinity) }
            }
            .frame(height: isShared ? shared : scrollingHeight(in: room.size))
          }
        }
        .padding(.horizontal, Metrics.gap)
        .padding(.bottom, fits ? 0 : Metrics.fade)
      }
      .scrollIndicators(.hidden)
      .scrollDisabled(fits)
      .mask {
        VStack(spacing: 0) {
          Color.black
          LinearGradient(colors: [.black, .clear], startPoint: .top, endPoint: .bottom)
            .frame(height: fits ? 0 : Metrics.fade)
        }
      }
      .animation(.easeOut(duration: 0.2), value: suggestion?.id)
    }
  }

  private func view(of row: Row) -> some View {
    HStack(spacing: Metrics.gap) {
      if let title = row.title {
        Text(title)
          .font(fonts.words(13))
          .foregroundStyle(.caption)
          .lineLimit(2)
          .minimumScaleFactor(0.8)
          .padding(.leading, 4)
          .frame(width: Metrics.title, alignment: .leading)
          // VoiceOver hears it with every key of the row.
          .accessibilityHidden(true)
      }
      Columns(count: row.columns) {
        ForEach(row.keys) { key in
          Button {
            actions?.write(key, as: page.kind)
          } label: {
            KeyFace(key: key, fonts: fonts, look: look(of: row))
          }
          .buttonStyle(KeyStyle { actions?.click() })
          .named(key)
          .layoutValue(key: Columns.Span.self, value: key.columns)
        }
      }
      // Arabic letters run from the right in every interface.
      .environment(\.layoutDirection, page.isArabicLetters ? .rightToLeft : direction)
    }
  }

  private func look(of row: Row) -> KeyFace.Look {
    if page.kind == .letters { return .letter }
    return row.title == nil ? .phrase : .sign
  }
}

/// Keys side by side in columns of one width, also in a last row that isn't full.
private struct Columns: Layout {
  struct Span: LayoutValueKey { static let defaultValue = 1 }

  let count: Int

  func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) -> CGSize {
    proposal.replacingUnspecifiedDimensions()
  }

  func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) {
    let column = (bounds.width + Metrics.gap) / CGFloat(max(count, 1))
    var x = bounds.minX
    for view in subviews {
      let width = column * CGFloat(view[Span.self])
      view.place(
        at: CGPoint(x: x, y: bounds.minY),
        proposal: ProposedViewSize(width: width - Metrics.gap, height: bounds.height))
      x += width
    }
  }
}

extension KeyboardLayout.Page {
  fileprivate var isArabicLetters: Bool {
    kind == .letters && groups.contains { group in group.keys.contains { $0.arabic != nil } }
  }
}

extension KeyboardLayout.Group {
  /// Its keys, in rows as wide as its columns.
  var rows: [[KeyboardLayout.Key]] {
    var rows: [[KeyboardLayout.Key]] = []
    var free = 0
    for key in keys {
      if key.columns > free {
        rows.append([])
        free = columns
      }
      rows[rows.count - 1].append(key)
      free -= key.columns
    }
    return rows
  }
}

extension KeyboardLayout.Key {
  fileprivate var columns: Int { max(span ?? 1, 1) }
}

private struct KeyFace: View {
  enum Look { case letter, sign, phrase }

  let key: KeyboardLayout.Key
  let fonts: KeyboardFonts
  let look: Look

  var body: some View {
    if look == .sign, key.columns > 1 {
      wide
    } else {
      upright
    }
  }

  /// A key that is wider than the others has room for a larger sign, with its caption beside it.
  private var wide: some View {
    HStack(spacing: 6) {
      ArabicShape(key.face, font: fonts.arabic, size: 29).frame(width: 38).padding(.vertical, 1)
      if let text = key.caption { caption(text, size: 13) }
    }
    .padding(.horizontal, 3)
  }

  // In a low row the Arabic gives way, never the caption: for many it's the only part they can read.
  private var upright: some View {
    VStack(spacing: 1) {
      switch look {
      case .letter where key.isRaised:
        ArabicShape(key.face, font: .systemFont(ofSize: 48, weight: .light), size: 40)
      case .letter where key.writes == nil:
        Text(key.face).font(.system(size: 23))
      case .letter:
        // A vowel mark, shown on the circle that stands for a letter.
        ArabicShape(key.face, font: .systemFont(ofSize: 48, weight: .medium), size: 28, alignment: .baseline)
          .padding(.vertical, 5)
      case .sign:
        ArabicShape(key.face, font: fonts.arabic, size: 21).frame(minHeight: 20, maxHeight: 25)
      case .phrase:
        // Without a caption, the phrase has the room of both.
        ArabicShape(key.face, font: fonts.arabic, size: key.caption == nil ? 22 : 17, alignment: .words)
          .frame(minHeight: 20, maxHeight: key.caption == nil ? 35 : 27)
      }
      if let text = key.caption { caption(text, size: 11).frame(height: 12) }
    }
    .padding(.horizontal, 3)
    .padding(.vertical, 1)
  }

  private func caption(_ text: String, size: CGFloat) -> some View {
    Text(text)
      .font(fonts.words(size))
      .foregroundStyle(.caption)
      .lineLimit(1)
      .minimumScaleFactor(0.75)
      .fixedSize(horizontal: false, vertical: true)
  }
}
