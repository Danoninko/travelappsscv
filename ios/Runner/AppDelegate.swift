import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "TravelappNativeLiquidGlass") {
      let messenger = registrar.messenger()
      registrar.register(
        NativeLiquidGlassTabBarFactory(messenger: messenger),
        withId: "travelapp/native_tab_bar"
      )
      registrar.register(
        NativeLiquidGlassSurfaceFactory(),
        withId: "travelapp/native_glass_surface"
      )
      registrar.register(
        NativeLiquidGlassButtonFactory(messenger: messenger),
        withId: "travelapp/native_glass_button"
      )
      registrar.register(
        NativeLiquidGlassSegmentedControlFactory(messenger: messenger),
        withId: "travelapp/native_segmented_control"
      )
    }
  }
}

private func uiColor(fromArgb argb: Int) -> UIColor {
  let alpha = CGFloat((argb >> 24) & 0xFF) / 255.0
  let red = CGFloat((argb >> 16) & 0xFF) / 255.0
  let green = CGFloat((argb >> 8) & 0xFF) / 255.0
  let blue = CGFloat(argb & 0xFF) / 255.0
  return UIColor(red: red, green: green, blue: blue, alpha: alpha)
}

// MARK: - Native UITabBar (iOS 26+ Liquid Glass floating capsule & droplet)

final class NativeLiquidGlassTabBarFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger

  init(messenger: FlutterBinaryMessenger) {
    self.messenger = messenger
    super.init()
  }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    return FlutterStandardMessageCodec.sharedInstance()
  }

  func create(
    withFrame frame: CGRect,
    viewIdentifier viewId: Int64,
    arguments args: Any?
  ) -> FlutterPlatformView {
    return NativeLiquidGlassTabBarPlatformView(
      frame: frame,
      viewId: viewId,
      args: args as? [String: Any],
      messenger: messenger
    )
  }
}

final class NativeLiquidGlassTabBarPlatformView: NSObject, FlutterPlatformView, UITabBarDelegate {
  private let containerView: UIView
  private let tabBar: UITabBar
  private let channel: FlutterMethodChannel

  init(
    frame: CGRect,
    viewId: Int64,
    args: [String: Any]?,
    messenger: FlutterBinaryMessenger
  ) {
    containerView = UIView(frame: frame)
    containerView.backgroundColor = .clear
    containerView.isOpaque = false
    containerView.clipsToBounds = false

    tabBar = UITabBar(frame: .zero)
    tabBar.translatesAutoresizingMaskIntoConstraints = false
    tabBar.tintColor = .systemBlue

    channel = FlutterMethodChannel(
      name: "travelapp/native_tab_bar_\(viewId)",
      binaryMessenger: messenger
    )

    super.init()

    tabBar.delegate = self
    containerView.addSubview(tabBar)

    NSLayoutConstraint.activate([
      tabBar.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
      tabBar.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
      tabBar.topAnchor.constraint(equalTo: containerView.topAnchor),
      tabBar.bottomAnchor.constraint(equalTo: containerView.bottomAnchor),
    ])

    let rawItems = args?["items"] as? [[String: Any]] ?? []
    var builtItems: [UITabBarItem] = []
    for (index, dict) in rawItems.enumerated() {
      let title = dict["title"] as? String ?? ""
      let sfSymbol = dict["sfSymbol"] as? String ?? "circle"
      let selectedSymbol = dict["selectedSfSymbol"] as? String ?? sfSymbol
      let item = UITabBarItem(
        title: title,
        image: UIImage(systemName: sfSymbol),
        selectedImage: UIImage(systemName: selectedSymbol)
      )
      item.tag = index
      builtItems.append(item)
    }
    tabBar.items = builtItems

    let selectedIndex = args?["selectedIndex"] as? Int ?? 0
    if selectedIndex >= 0 && selectedIndex < builtItems.count {
      tabBar.selectedItem = builtItems[selectedIndex]
    }

    channel.setMethodCallHandler { [weak self] call, result in
      guard let self = self else {
        result(nil)
        return
      }
      if call.method == "setSelectedIndex",
         let index = call.arguments as? Int,
         let items = self.tabBar.items,
         index >= 0 && index < items.count {
        self.tabBar.selectedItem = items[index]
        result(nil)
      } else {
        result(FlutterMethodNotImplemented)
      }
    }
  }

  func view() -> UIView {
    return containerView
  }

  func tabBar(_ tabBar: UITabBar, didSelect item: UITabBarItem) {
    channel.invokeMethod("onTabSelected", arguments: item.tag)
  }
}

// MARK: - Native UIGlassEffect Surface

final class NativeLiquidGlassSurfaceFactory: NSObject, FlutterPlatformViewFactory {
  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    return FlutterStandardMessageCodec.sharedInstance()
  }

  func create(
    withFrame frame: CGRect,
    viewIdentifier viewId: Int64,
    arguments args: Any?
  ) -> FlutterPlatformView {
    return NativeLiquidGlassSurfacePlatformView(
      frame: frame,
      args: args as? [String: Any]
    )
  }
}

final class NativeLiquidGlassSurfacePlatformView: NSObject, FlutterPlatformView {
  private let containerView: UIView

  init(frame: CGRect, args: [String: Any]?) {
    containerView = UIView(frame: frame)
    containerView.backgroundColor = .clear
    containerView.isOpaque = false
    containerView.isUserInteractionEnabled = false

    super.init()

    let style = args?["style"] as? String ?? "regular"
    let isInteractive = args?["isInteractive"] as? Bool ?? false
    let isCapsule = args?["isCapsule"] as? Bool ?? false
    let topOnly = args?["topOnly"] as? Bool ?? false
    let cornerRadius = CGFloat(args?["cornerRadius"] as? Double ?? 28.0)
    let tintArgb = args?["tintArgb"] as? Int

    let effectView: UIVisualEffectView
    if #available(iOS 26.0, *) {
      let glass = UIGlassEffect(style: style == "clear" ? .clear : .regular)
      glass.isInteractive = isInteractive
      if let tintArgb = tintArgb {
        glass.tintColor = uiColor(fromArgb: tintArgb)
      }
      effectView = UIVisualEffectView(effect: glass)
      if isCapsule {
        effectView.cornerConfiguration = .capsule()
      } else if topOnly {
        let topRadius = UICornerRadius.fixed(cornerRadius)
        effectView.cornerConfiguration = .corners(
          topLeftRadius: topRadius,
          topRightRadius: topRadius,
          bottomLeftRadius: .fixed(0),
          bottomRightRadius: .fixed(0)
        )
      } else {
        effectView.cornerConfiguration = .corners(radius: .fixed(cornerRadius))
      }
    } else {
      effectView = UIVisualEffectView(effect: UIBlurEffect(style: .systemThinMaterial))
      effectView.clipsToBounds = true
      effectView.layer.cornerRadius = isCapsule ? (frame.height / 2.0) : cornerRadius
      if topOnly {
        effectView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
      }
      if let tintArgb = tintArgb {
        effectView.contentView.backgroundColor = uiColor(fromArgb: tintArgb)
      }
    }

    effectView.translatesAutoresizingMaskIntoConstraints = false
    effectView.isUserInteractionEnabled = false
    containerView.addSubview(effectView)

    NSLayoutConstraint.activate([
      effectView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
      effectView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
      effectView.topAnchor.constraint(equalTo: containerView.topAnchor),
      effectView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor),
    ])
  }

  func view() -> UIView {
    return containerView
  }
}

// MARK: - Native UIButton.Configuration.glass() / .prominentGlass()

final class NativeLiquidGlassButtonFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger

  init(messenger: FlutterBinaryMessenger) {
    self.messenger = messenger
    super.init()
  }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    return FlutterStandardMessageCodec.sharedInstance()
  }

  func create(
    withFrame frame: CGRect,
    viewIdentifier viewId: Int64,
    arguments args: Any?
  ) -> FlutterPlatformView {
    return NativeLiquidGlassButtonPlatformView(
      frame: frame,
      viewId: viewId,
      args: args as? [String: Any],
      messenger: messenger
    )
  }
}

final class NativeLiquidGlassButtonPlatformView: NSObject, FlutterPlatformView {
  private let containerView: UIView
  private let button: UIButton
  private let channel: FlutterMethodChannel

  init(
    frame: CGRect,
    viewId: Int64,
    args: [String: Any]?,
    messenger: FlutterBinaryMessenger
  ) {
    containerView = UIView(frame: frame)
    containerView.backgroundColor = .clear
    containerView.isOpaque = false
    containerView.clipsToBounds = false

    button = UIButton(type: .system)
    button.translatesAutoresizingMaskIntoConstraints = false

    channel = FlutterMethodChannel(
      name: "travelapp/native_glass_button_\(viewId)",
      binaryMessenger: messenger
    )

    super.init()

    containerView.addSubview(button)
    NSLayoutConstraint.activate([
      button.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
      button.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
      button.topAnchor.constraint(equalTo: containerView.topAnchor),
      button.bottomAnchor.constraint(equalTo: containerView.bottomAnchor),
    ])

    if let args = args {
      applyConfig(args: args)
    }

    button.addTarget(self, action: #selector(handleTap), for: .touchUpInside)

    channel.setMethodCallHandler { [weak self] call, result in
      guard let self = self else {
        result(nil)
        return
      }
      if call.method == "update", let updatedArgs = call.arguments as? [String: Any] {
        self.applyConfig(args: updatedArgs)
        result(nil)
      } else {
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private func applyConfig(args: [String: Any]) {
    let title = args["title"] as? String
    let sfSymbol = args["sfSymbol"] as? String
    let iconSize = CGFloat(args["iconSize"] as? Double ?? 18.0)
    let prominent = args["prominent"] as? Bool ?? false
    let tintColor = (args["tintArgb"] as? Int).map { uiColor(fromArgb: $0) }
    let foregroundColor = (args["foregroundArgb"] as? Int).map { uiColor(fromArgb: $0) }

    let isIconOnly = (title == nil || title?.isEmpty == true) && sfSymbol != nil

    var config: UIButton.Configuration
    if #available(iOS 26.0, *) {
      config = prominent ? .prominentGlass() : .glass()
    } else {
      config = prominent ? .filled() : .gray()
    }

    config.cornerStyle = .capsule
    if isIconOnly {
      config.contentInsets = .zero
    } else {
      config.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 14, bottom: 0, trailing: 14)
    }

    if let title = title, !title.isEmpty {
      config.title = title
      config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
        var outgoing = incoming
        outgoing.font = UIFont.systemFont(ofSize: 15.5, weight: .semibold)
        return outgoing
      }
    }

    if let sfSymbol = sfSymbol, !sfSymbol.isEmpty {
      let symbolConfig = UIImage.SymbolConfiguration(pointSize: iconSize, weight: .semibold)
      config.image = UIImage(systemName: sfSymbol, withConfiguration: symbolConfig)
      if title != nil && !(title?.isEmpty ?? true) {
        config.imagePadding = 6
      }
    }

    if prominent {
      config.baseBackgroundColor = tintColor ?? .systemBlue
      config.baseForegroundColor = foregroundColor ?? .white
    } else {
      if let tintColor = tintColor {
        config.baseBackgroundColor = tintColor
      }
      if let foregroundColor = foregroundColor {
        config.baseForegroundColor = foregroundColor
      }
    }

    button.configuration = config
  }

  @objc private func handleTap() {
    channel.invokeMethod("onPressed", arguments: nil)
  }

  func view() -> UIView {
    return containerView
  }
}

// MARK: - Native UISegmentedControl (iOS 26+ Liquid Glass sliding pill)

final class NativeLiquidGlassSegmentedControlFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger

  init(messenger: FlutterBinaryMessenger) {
    self.messenger = messenger
    super.init()
  }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    return FlutterStandardMessageCodec.sharedInstance()
  }

  func create(
    withFrame frame: CGRect,
    viewIdentifier viewId: Int64,
    arguments args: Any?
  ) -> FlutterPlatformView {
    return NativeLiquidGlassSegmentedControlPlatformView(
      frame: frame,
      viewId: viewId,
      args: args as? [String: Any],
      messenger: messenger
    )
  }
}

final class NativeLiquidGlassSegmentedControlPlatformView: NSObject, FlutterPlatformView {
  private let containerView: UIView
  private let segmentedControl: UISegmentedControl
  private let channel: FlutterMethodChannel

  init(
    frame: CGRect,
    viewId: Int64,
    args: [String: Any]?,
    messenger: FlutterBinaryMessenger
  ) {
    containerView = UIView(frame: frame)
    containerView.backgroundColor = .clear
    containerView.isOpaque = false

    let labels = args?["labels"] as? [String] ?? []
    let apportionsByContent = args?["apportionsByContent"] as? Bool ?? false
    let initialIndex = args?["selectedIndex"] as? Int ?? 0

    segmentedControl = UISegmentedControl(items: labels)
    segmentedControl.translatesAutoresizingMaskIntoConstraints = false
    segmentedControl.apportionsSegmentWidthsByContent = apportionsByContent
    if initialIndex >= 0 && initialIndex < labels.count {
      segmentedControl.selectedSegmentIndex = initialIndex
    }

    channel = FlutterMethodChannel(
      name: "travelapp/native_segmented_control_\(viewId)",
      binaryMessenger: messenger
    )

    super.init()

    containerView.addSubview(segmentedControl)
    NSLayoutConstraint.activate([
      segmentedControl.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
      segmentedControl.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
      segmentedControl.topAnchor.constraint(equalTo: containerView.topAnchor),
      segmentedControl.bottomAnchor.constraint(equalTo: containerView.bottomAnchor),
    ])

    segmentedControl.addTarget(
      self,
      action: #selector(handleValueChanged),
      for: .valueChanged
    )

    channel.setMethodCallHandler { [weak self] call, result in
      guard let self = self else {
        result(nil)
        return
      }
      if call.method == "setSelectedIndex",
         let index = call.arguments as? Int,
         index >= 0 && index < self.segmentedControl.numberOfSegments {
        self.segmentedControl.selectedSegmentIndex = index
        result(nil)
      } else {
        result(FlutterMethodNotImplemented)
      }
    }
  }

  @objc private func handleValueChanged() {
    channel.invokeMethod("onValueChanged", arguments: segmentedControl.selectedSegmentIndex)
  }

  func view() -> UIView {
    return containerView
  }
}
