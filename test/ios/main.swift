import UIKit

/// A page with one text field of each kind.
final class TestPage: UIViewController {
  /// Whether the screen is to lie on its side.
  private var isOnItsSide = false

  override var supportedInterfaceOrientations: UIInterfaceOrientationMask { isOnItsSide ? .landscapeRight : .portrait }

  func turn(onItsSide: Bool) {
    isOnItsSide = onItsSide
    setNeedsUpdateOfSupportedInterfaceOrientations()
    view.window?.windowScene?.requestGeometryUpdate(.iOS(interfaceOrientations: supportedInterfaceOrientations))
  }

  let one = UITextField(frame: CGRect(x: 20, y: 80, width: 300, height: 44))
  let many = UITextView(frame: CGRect(x: 20, y: 140, width: 300, height: 160))

  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor = .systemBackground
    view.addSubview(one)
    view.addSubview(many)
  }

  override func viewDidAppear(_ animated: Bool) {
    super.viewDidAppear(animated)
    Task {
      await KeyboardTests(one: one, many: many, turn: turn).run()
      exit(0)
    }
  }
}

final class AppDelegate: NSObject, UIApplicationDelegate {
  var window: UIWindow?

  func application(
    _ application: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    window = UIWindow(frame: UIScreen.main.bounds)
    window?.rootViewController = TestPage()
    window?.makeKeyAndVisible()
    return true
  }
}

setvbuf(stdout, nil, _IONBF, 0)
UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(AppDelegate.self))
