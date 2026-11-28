import Flutter
import UIKit
import FirebaseCore
import FirebaseAuth
import GoogleMaps
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    if let mapsApiKey = Bundle.main.object(forInfoDictionaryKey: "GMSApiKey") as? String,
       !mapsApiKey.isEmpty,
       mapsApiKey != "$(GOOGLE_MAPS_API_KEY)" {
      GMSServices.provideAPIKey(mapsApiKey)
    }

    // flutter_local_notifications: foreground banners (and taps on them)
    // are delivered through the app delegate (FlutterAppDelegate implements
    // UNUserNotificationCenterDelegate and forwards to the plugins).
    UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  // firebase_messaging starts once both the plugins and the scene exist
  // (see startFirebaseMessagingIfReady); either can come first.
  private var messagingRegistry: FlutterPluginRegistry?
  private var sceneConnected = false
  private var launchNotification: [AnyHashable: Any]?

  // UIScene lifecycle: the engine is created with the scene's
  // FlutterViewController, after didFinishLaunching — plugins and app
  // channels register here.
  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    messagingRegistry = engineBridge.pluginRegistry
    startFirebaseMessagingIfReady()

    // The live order on the lock screen (LiveActivityBridge ↔ ActivityKit).
    if #available(iOS 16.1, *) {
      LiveActivityChannel.register(with: engineBridge.applicationRegistrar.messenger())
    }
  }

  /// Called by SceneDelegate once the scene connects, with the push whose
  /// tap launched the app (UIScene hands it to the scene, not to
  /// didFinishLaunching).
  func sceneDidConnect(launchNotification: [AnyHashable: Any]?) {
    self.launchNotification = launchNotification
    sceneConnected = true
    startFirebaseMessagingIfReady()
  }

  // firebase_messaging 15.x sets up push handling (foreground messages,
  // taps, APNs registration) when it sees UIApplicationDidFinishLaunching.
  // Under UIScene plugins register after that has fired, so none of it ran.
  // Hand it the notification now, with the launching push if there was one
  // (getInitialMessage). firebase_messaging 16.5+ does this itself; drop
  // this when upgrading.
  private func startFirebaseMessagingIfReady() {
    guard sceneConnected, let registry = messagingRegistry else {
      return
    }
    messagingRegistry = nil
    let setup = NSSelectorFromString("application_onDidFinishLaunchingNotification:")
    guard let plugin = registry.valuePublished(byPlugin: "FLTFirebaseMessagingPlugin") as? NSObject,
          plugin.responds(to: setup) else {
      return
    }
    let launch = launchNotification.map { [UIApplication.LaunchOptionsKey.remoteNotification: $0] }
    plugin.perform(setup, with: NSNotification(
      name: UIApplication.didFinishLaunchingNotification,
      object: UIApplication.shared,
      userInfo: launch
    ))
  }

  // Firebase phone sign-in. With the UIScene lifecycle Firebase's automatic
  // app-delegate hooks don't see everything, so forward explicitly: its
  // silent verification push (and the "is forwarding wired?" probe it sends
  // before every code), the APNs token, and the reCAPTCHA return URL (the
  // scene path for that is SceneDelegate below). Guarded on FirebaseApp:
  // Dart configures Firebase, and a push can arrive before it has.
  override func application(
    _ application: UIApplication,
    didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data
  ) {
    if FirebaseApp.app() != nil {
      Auth.auth().setAPNSToken(deviceToken, type: .unknown)
    }
    super.application(application, didRegisterForRemoteNotificationsWithDeviceToken: deviceToken)
  }

  override func application(
    _ application: UIApplication,
    didReceiveRemoteNotification userInfo: [AnyHashable: Any],
    fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void
  ) {
    if FirebaseApp.app() != nil, Auth.auth().canHandleNotification(userInfo) {
      completionHandler(.noData)
      return
    }
    // FlutterAppDelegate only implements this through plugins; with none
    // listening, answer iOS ourselves so the handler is always called.
    if super.responds(to: Self.remoteNotificationSelector) {
      super.application(application, didReceiveRemoteNotification: userInfo, fetchCompletionHandler: completionHandler)
    } else {
      completionHandler(.noData)
    }
  }

  // FlutterAppDelegate says it handles background pushes only when a plugin
  // does. Under UIScene firebase_messaging registers late (see
  // startFirebaseMessagingIfReady), and until it has, Firebase Auth skips its
  // forwarding probe and phone sign-in fails with "remote notifications ...
  // need to be forwarded". The override above handles them, so say so.
  private static let remoteNotificationSelector =
    #selector(UIApplicationDelegate.application(_:didReceiveRemoteNotification:fetchCompletionHandler:))

  override func responds(to aSelector: Selector!) -> Bool {
    if aSelector == Self.remoteNotificationSelector {
      return true
    }
    return super.responds(to: aSelector)
  }

  override func application(
    _ app: UIApplication,
    open url: URL,
    options: [UIApplication.OpenURLOptionsKey: Any] = [:]
  ) -> Bool {
    if FirebaseApp.app() != nil, Auth.auth().canHandle(url) {
      return true
    }
    return super.application(app, open: url, options: options)
  }
}

/// The scene delegate named in Info.plist. URLs opened while the app runs go
/// to the scene, not the app delegate: let Firebase Auth take its reCAPTCHA
/// return URL first, everything else (rapidmart:// links, Google sign-in)
/// continues to Flutter as before. It also tells AppDelegate when the scene
/// connects, with the push that launched the app, if any.
class SceneDelegate: FlutterSceneDelegate {
  override func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    super.scene(scene, willConnectTo: session, options: connectionOptions)
    (UIApplication.shared.delegate as? AppDelegate)?.sceneDidConnect(
      launchNotification: connectionOptions.notificationResponse?.notification.request.content.userInfo
    )
  }

  override func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
    let rest = URLContexts.filter { context in
      !(FirebaseApp.app() != nil && Auth.auth().canHandle(context.url))
    }
    if !rest.isEmpty {
      super.scene(scene, openURLContexts: rest)
    }
  }
}
