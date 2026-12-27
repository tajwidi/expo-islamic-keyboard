import SwiftUI
import UIKit

/// Holds the bar above the keyboard. `UIInputViewAudioFeedback` is what lets its keys click.
final class BarContainer: UIView, UIInputViewAudioFeedback {
  private static let height = Metrics.bar + 2 * Metrics.barMargin

  var enableInputClicksWhenVisible: Bool { true }

  /// With a hardware keyboard the bar stands alone at the bottom of the screen, clear of its edge.
  override var intrinsicContentSize: CGSize {
    CGSize(width: UIView.noIntrinsicMetric, height: Self.height + safeAreaInsets.bottom)
  }

  override func safeAreaInsetsDidChange() {
    super.safeAreaInsetsDidChange()
    invalidateIntrinsicContentSize()
  }

  init(_ view: some View) {
    let content = UIHostingConfiguration { view }.margins(.all, 0).makeContentView()
    super.init(frame: CGRect(x: 0, y: 0, width: 320, height: Self.height))
    autoresizingMask = [.flexibleWidth, .flexibleHeight]
    content.translatesAutoresizingMaskIntoConstraints = false
    content.backgroundColor = .clear
    addSubview(content)
    NSLayoutConstraint.activate([
      content.leadingAnchor.constraint(equalTo: safeAreaLayoutGuide.leadingAnchor),
      content.trailingAnchor.constraint(equalTo: safeAreaLayoutGuide.trailingAnchor),
      content.topAnchor.constraint(equalTo: topAnchor),
      content.heightAnchor.constraint(equalToConstant: Self.height),
    ])
  }

  @available(*, unavailable) required init?(coder: NSCoder) { nil }
}

extension UIView {
  /// Whether the screen it's on lies on its side.
  var isOnItsSide: Bool? { window?.windowScene?.effectiveGeometry.interfaceOrientation.isLandscape }
}

/// Holds the pages in the letters' place. A `UIInputView` stands on the same background as iOS's own keyboard.
@available(iOS 17.0, *)
final class PagesContainer: UIInputView, UIInputViewAudioFeedback {
  /// How much room iOS's letters take under the bar, with the screen upright (`false`) and on its side (`true`).
  private var letters: [Bool: CGFloat] = [:]
  private var wasOnItsSide = false
  /// The part of that room which stays iOS's own. An iPad keeps a strip with undo and paste above the pages too, and an
  /// iPhone with iOS 26.2 a low one with nothing in it.
  var strip: CGFloat = UIDevice.current.userInterfaceIdiom == .pad ? 55 : 0 {
    didSet {
      guard strip != oldValue else { return }
      top?.constant = margin
      invalidateIntrinsicContentSize()
    }
  }
  private var top: NSLayoutConstraint?

  /// Takes the pages out. iOS 26 never frees a view that has stood in the letters' place, nor what is in it.
  func empty() { for view in subviews { view.removeFromSuperview() } }

  /// Above the keys. The keyboard of iOS 26 has round corners, which they stay clear of. Where an iPhone leaves a strip
  /// above the pages, that does it already.
  private var margin: CGFloat {
    guard #available(iOS 26.0, *) else { return Metrics.gap }
    return UIDevice.current.userInterfaceIdiom == .pad ? 12 : max(12 - strip, 0)
  }

  var enableInputClicksWhenVisible: Bool { true }

  override var intrinsicContentSize: CGSize {
    // The letters' usual height, for when they haven't shown yet.
    let usual: CGFloat = traitCollection.verticalSizeClass == .compact ? 200 : 291
    let room = letters[isOnItsSide ?? wasOnItsSide] ?? usual
    return CGSize(width: UIView.noIntrinsicMetric, height: room - strip)
  }

  /// The pages will take this much room under the bar, as the letters do now.
  func setRoom(_ room: CGFloat, isOnItsSide: Bool) {
    wasOnItsSide = isOnItsSide
    guard letters[isOnItsSide] != room else { return }
    letters[isOnItsSide] = room
    invalidateIntrinsicContentSize()
  }

  /// How far below the bar the pages begin. Less than nothing where the bar covers them, and nil when they don't show.
  func gap(under bar: UIView) -> CGFloat? {
    // The two can be in different windows.
    guard let screen = window?.screen.coordinateSpace, bar.window != nil else { return nil }
    return convert(bounds, to: screen).minY - bar.convert(bar.bounds, to: screen).maxY
  }

  /// An iPad that is turned has the same size classes as before.
  override func layoutSubviews() {
    super.layoutSubviews()
    guard let isOnItsSide, isOnItsSide != wasOnItsSide else { return }
    wasOnItsSide = isOnItsSide
    invalidateIntrinsicContentSize()
  }

  init(_ view: some View) {
    let content = UIHostingConfiguration { view }.margins(.all, 0).makeContentView()
    super.init(frame: CGRect(x: 0, y: 0, width: 320, height: 291), inputViewStyle: .keyboard)
    allowsSelfSizing = true
    translatesAutoresizingMaskIntoConstraints = false
    content.translatesAutoresizingMaskIntoConstraints = false
    content.backgroundColor = .clear
    addSubview(content)
    let bottom = content.bottomAnchor.constraint(equalTo: safeAreaLayoutGuide.bottomAnchor)
    bottom.priority = .defaultHigh
    let top = content.topAnchor.constraint(equalTo: topAnchor, constant: margin)
    self.top = top
    NSLayoutConstraint.activate([
      content.leadingAnchor.constraint(equalTo: safeAreaLayoutGuide.leadingAnchor),
      content.trailingAnchor.constraint(equalTo: safeAreaLayoutGuide.trailingAnchor),
      top,
      bottom,
      // An iPhone with a home button has no safe area there: the keys stay off the screen's edge.
      content.bottomAnchor.constraint(lessThanOrEqualTo: bottomAnchor, constant: -4),
    ])
    registerForTraitChanges([UITraitVerticalSizeClass.self]) { (view: PagesContainer, _) in
      view.invalidateIntrinsicContentSize()
    }
  }

  @available(*, unavailable) required init?(coder: NSCoder) { nil }
}
