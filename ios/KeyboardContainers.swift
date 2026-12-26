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
  /// The part of that room which stays iOS's own: an iPad keeps a strip with undo and paste above the pages too.
  var strip: CGFloat = UIDevice.current.userInterfaceIdiom == .pad ? 55 : 0 {
    didSet { if strip != oldValue { invalidateIntrinsicContentSize() } }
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
    NSLayoutConstraint.activate([
      content.leadingAnchor.constraint(equalTo: safeAreaLayoutGuide.leadingAnchor),
      content.trailingAnchor.constraint(equalTo: safeAreaLayoutGuide.trailingAnchor),
      content.topAnchor.constraint(equalTo: topAnchor),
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
