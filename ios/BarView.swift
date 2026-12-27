import SwiftUI

/// The bar above the keyboard: ﷺ at its start, more keys beside it, and at its end the button that opens the pages. While
/// they're open, their names take the keys' place. What a layout doesn't have, the bar doesn't show: it can be ﷺ alone.
///
/// After a name, what is said after it takes the place of the keys until the writer goes on.
@available(iOS 17.0, *)
struct BarView: View {
  let layout: KeyboardLayout
  let fonts: KeyboardFonts
  let state: KeyboardState
  weak var actions: KeyboardActions?

  var body: some View {
    GlassGroup {
      HStack(spacing: 8) {
        if let suggestion {
          keys(after: suggestion)
            .id(suggestion.id)
            .frame(height: Metrics.bar)
            .glass(.capsule)
        } else {
          first
          if layout.bar.keys.isEmpty && !state.isOpen {
            Spacer(minLength: 0)
          } else {
            middle.glass(.capsule)
          }
        }
        if !layout.pages.isEmpty { toggle }
      }
      .animation(.spring(duration: 0.3, bounce: 0), value: suggestion?.id)
    }
    .foregroundStyle(.primary)
    .padding(.horizontal, 10)
    .padding(.vertical, Metrics.barMargin)
  }

  /// With the pages open, it stands above their keys.
  private var suggestion: KeyboardLayout.Key? { state.isOpen ? nil : state.suggestion?.key }

  private var first: some View {
    Button {
      actions?.write(layout.first, as: .words)
    } label: {
      ArabicShape(layout.first.face, font: fonts.arabic, size: 27)
        .frame(width: 58, height: Metrics.bar)
    }
    .buttonStyle(BarKeyStyle { actions?.click() })
    .glass(.capsule)
    .named(layout.first)
  }

  private var middle: some View {
    ZStack {
      if state.isOpen {
        PageNames(layout: layout, fonts: fonts, state: state).transition(.swap)
      } else {
        keys().transition(.swap)
      }
    }
    .frame(height: Metrics.bar)
    .animation(.easeOut(duration: 0.2), value: state.isOpen)
  }

  /// The keys, or a suggestion with the first key looking out from behind it.
  private func keys(after suggestion: KeyboardLayout.Key? = nil) -> some View {
    ScrollView(.horizontal) {
      HStack(spacing: 0) {
        if let suggestion {
          SuggestionKey(key: suggestion, fonts: fonts, actions: actions)
            .containerRelativeFrame(.horizontal) { room, _ in layout.bar.keys.isEmpty ? room : room - 48 }
          if !layout.bar.keys.isEmpty {
            Rectangle().fill(.primary.opacity(0.2)).frame(width: 1, height: 22)
          }
        }
        ForEach(layout.bar.keys) { key in
          Button {
            actions?.write(key, as: layout.bar.kind)
          } label: {
            face(of: key)
              .containerRelativeFrame(.horizontal) { room, _ in width(in: room) }
              .frame(height: Metrics.bar)
          }
          .buttonStyle(BarKeyStyle { actions?.click() })
          .named(key)
        }
      }
      .padding(.leading, suggestion == nil ? Self.inset : 0)
      .padding(.trailing, Self.inset)
    }
    .scrollIndicators(.hidden)
    // The keys fade out under the round ends.
    .mask {
      HStack(spacing: 0) {
        LinearGradient(colors: [.clear, .black], startPoint: .leading, endPoint: .trailing).frame(width: 14)
        Color.black
        LinearGradient(colors: [.black, .clear], startPoint: .leading, endPoint: .trailing).frame(width: 14)
      }
    }
  }

  private static let inset: CGFloat = 6

  /// The keys share the room. When they don't all fit, the last one in sight is always cut at 0.7 of its width, on every
  /// iPhone: that shows there are more.
  private func width(in room: CGFloat) -> CGFloat {
    let least: CGFloat = layout.bar.kind == .words ? 48 : 37
    let shared = (room - 2 * Self.inset) / CGFloat(max(layout.bar.keys.count, 1))
    if shared >= least { return shared }
    let row = room - Self.inset
    let cut: CGFloat = 0.7
    return row / (max(1, (row / least - cut).rounded(.down)) + cut)
  }

  @ViewBuilder
  private func face(of key: KeyboardLayout.Key) -> some View {
    if layout.bar.kind == .words {
      ArabicShape(key.face, font: fonts.arabic, size: 25).padding(.horizontal, 4)
    } else if key.isRaised {
      ArabicShape(key.face, font: .systemFont(ofSize: 48, weight: .light), size: 40)
    } else {
      Text(state.isCapital ? key.capital ?? key.face : key.face).font(.system(size: 21))
    }
  }

  /// A plus opens the pages, a keyboard brings the letters back.
  private var toggle: some View {
    Button {
      actions?.toggle()
    } label: {
      Image(systemName: state.isOpen ? "keyboard" : "plus")
        .font(.system(size: state.isOpen ? 18 : 21, weight: .light))
        .contentTransition(.symbolEffect(.replace))
        .animation(.easeOut(duration: 0.2), value: state.isOpen)
        .frame(width: Metrics.bar, height: Metrics.bar)
    }
    .buttonStyle(BarKeyStyle { actions?.click() })
    .glass(.circle)
    .accessibilityLabel(state.isOpen ? layout.names.close : layout.names.open)
  }
}

/// The names of the pages, with the one that is open on a ground of its own.
@available(iOS 17.0, *)
struct PageNames: View {
  let layout: KeyboardLayout
  let fonts: KeyboardFonts
  let state: KeyboardState

  @Namespace private var selection
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  /// All names at one size, the largest at which they fit side by side.
  var body: some View {
    ViewThatFits(in: .horizontal) {
      ForEach([15, 14, 13, 12], id: \.self) { size in names(size) }
    }
  }

  private func names(_ size: CGFloat) -> some View {
    let selected = state.page(of: layout)?.id
    return SharedWidths {
      ForEach(layout.pages) { page in
        Button {
          state.choose(page)
        } label: {
          Text(page.title)
            .font(fonts.words(size))
            .lineLimit(1)
            .minimumScaleFactor(0.75)
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background {
              if page.id == selected {
                Capsule().fill(.primary.opacity(0.09)).padding(4).matchedGeometryEffect(id: "selected", in: selection)
              }
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(page.id == selected ? .isSelected : [])
      }
    }
    .animation(reduceMotion ? nil : .spring(duration: 0.3, bounce: 0), value: selected)
  }
}

/// Side by side: each as wide as it needs to be, and what room is left shared out equally.
private struct SharedWidths: Layout {
  func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) -> CGSize {
    let ideal = subviews.map { $0.sizeThatFits(.unspecified) }
    return CGSize(
      width: proposal.width ?? ideal.map(\.width).reduce(0, +),
      height: proposal.height ?? ideal.map(\.height).max() ?? 0)
  }

  func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) {
    let ideal = subviews.map { $0.sizeThatFits(.unspecified).width }
    let extra = (bounds.width - ideal.reduce(0, +)) / CGFloat(max(ideal.count, 1))
    var x = bounds.minX
    for (view, width) in zip(subviews, ideal) {
      view.place(
        at: CGPoint(x: x, y: bounds.minY), proposal: ProposedViewSize(width: width + extra, height: bounds.height))
      x += width + extra
    }
  }
}

extension AnyTransition {
  /// Two things that change places: the old one is gone before the new one can be read.
  fileprivate static var swap: AnyTransition {
    .asymmetric(
      insertion: .opacity.animation(.easeOut(duration: 0.18).delay(0.06)),
      removal: .opacity.animation(.easeOut(duration: 0.08)))
  }
}

private struct GlassGroup<Content: View>: View {
  @ViewBuilder let content: Content

  var body: some View {
    if #available(iOS 26.0, *) {
      GlassEffectContainer(spacing: 8) { content }
    } else {
      content
    }
  }
}

private enum GlassShape { case capsule, circle }

extension View {
  /// Liquid Glass on iOS 26, and before it the material that iOS's bars were made of.
  @ViewBuilder
  fileprivate func glass(_ shape: GlassShape) -> some View {
    let shape: AnyShape = shape == .circle ? AnyShape(.circle) : AnyShape(.capsule)
    if #available(iOS 26.0, *) {
      clipShape(shape).glassEffect(.regular.interactive(), in: shape)
    } else {
      clipShape(shape)
        .background(.regularMaterial, in: shape)
        .overlay(shape.stroke(.primary.opacity(0.08), lineWidth: 0.5))
    }
  }
}
