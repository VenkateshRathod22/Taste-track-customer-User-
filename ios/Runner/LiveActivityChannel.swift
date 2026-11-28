// Runner target: the `rapidmart/live_activity` method channel behind
// LiveActivityBridge (lib/core/notifications/live_order_notification.dart),
// registered in AppDelegate. The widget itself is the RapidOrderLiveActivity
// extension (ios/RapidOrderLiveActivity/).
import ActivityKit
import Flutter
import Foundation
import UIKit

@available(iOS 16.1, *)
enum LiveActivityChannel {
    /// How long `start` waits for APNs to hand out the activity's push token.
    private static let tokenTimeout: TimeInterval = 10

    /// A finished order's card stays this long so "Delivered · Rate" is seen
    /// (the server's `dismissal-date` does the same).
    private static let endedLinger: TimeInterval = 3600

    static func register(with messenger: FlutterBinaryMessenger) {
        let channel = FlutterMethodChannel(name: "rapidmart/live_activity", binaryMessenger: messenger)
        channel.setMethodCallHandler { call, result in
            let args = call.arguments as? [String: Any] ?? [:]
            switch call.method {
            case "start": start(args, reply: ReplyOnce(result))
            case "update": update(args, reply: ReplyOnce(result))
            case "end": end(args, reply: ReplyOnce(result))
            default: result(FlutterMethodNotImplemented)
            }
        }
    }

    /// Starts (or finds) the order's activity and answers its push token
    /// (hex), "" when it runs without one, or nil when Live Activities are off.
    private static func start(_ args: [String: Any], reply: ReplyOnce) {
        guard ActivityAuthorizationInfo().areActivitiesEnabled, let orderId = args["orderId"] as? Int else {
            reply.send(nil)
            return
        }
        // One activity per order: reuse it if it's already running.
        if let running = activity(for: orderId) {
            sendToken(of: running, reply: reply)
            return
        }
        fetchLogo(args["logoUrl"] as? String) { logo in
            let attributes = RapidOrderAttributes(
                orderId: orderId,
                number: args["number"] as? String ?? "",
                store: args["store"] as? String ?? "",
                logo: logo
            )
            guard let activity = activity(for: orderId) ?? request(attributes, state(args)) else {
                reply.send(nil)
                return
            }
            sendToken(of: activity, reply: reply)
        }
    }

    private static func sendToken(of activity: Activity<RapidOrderAttributes>, reply: ReplyOnce) {
        if let token = activity.pushToken {
            reply.send(hex(token))
            return
        }
        let watcher = Task {
            for await token in activity.pushTokenUpdates {
                reply.send(hex(token))
                break
            }
        }
        // Running without a token (push off, a simulator): "" tells the app
        // to read the state itself instead of registering.
        DispatchQueue.main.asyncAfter(deadline: .now() + tokenTimeout) {
            watcher.cancel()
            reply.send("")
        }
    }

    /// Applies a state the app got from the server (or a push); an ended
    /// state finishes the activity.
    private static func update(_ args: [String: Any], reply: ReplyOnce) {
        guard let activity = activity(for: args["orderId"] as? Int) else {
            reply.send(nil)
            return
        }
        let content = state(args)
        Task {
            if content.ended {
                await finish(activity, content, after: endedLinger)
            } else if #available(iOS 16.2, *) {
                await activity.update(ActivityContent(state: content, staleDate: nil))
            } else {
                await activity.update(using: content)
            }
            reply.send(nil)
        }
    }

    /// Removes the order's activity at once (the customer is done with it).
    private static func end(_ args: [String: Any], reply: ReplyOnce) {
        let orderId = args["orderId"] as? Int
        Task {
            for activity in Activity<RapidOrderAttributes>.activities where activity.attributes.orderId == orderId {
                await finish(activity, nil, after: 0)
            }
            reply.send(nil)
        }
    }

    // MARK: - Helpers

    private static func activity(for orderId: Int?) -> Activity<RapidOrderAttributes>? {
        Activity<RapidOrderAttributes>.activities.first { $0.attributes.orderId == orderId }
    }

    /// With a push token so the server can update it; without one (no APNs,
    /// e.g. a simulator without push) the card still shows and the app
    /// updates it.
    private static func request(
        _ attributes: RapidOrderAttributes,
        _ state: RapidOrderAttributes.ContentState
    ) -> Activity<RapidOrderAttributes>? {
        for pushType in [PushType.token, nil] as [PushType?] {
            if #available(iOS 16.2, *) {
                if let activity = try? Activity.request(
                    attributes: attributes,
                    content: ActivityContent(state: state, staleDate: nil),
                    pushType: pushType
                ) {
                    return activity
                }
            } else if let activity = try? Activity.request(attributes: attributes, contentState: state, pushType: pushType) {
                return activity
            }
        }
        return nil
    }

    private static func finish(
        _ activity: Activity<RapidOrderAttributes>,
        _ content: RapidOrderAttributes.ContentState?,
        after seconds: TimeInterval
    ) async {
        let policy: ActivityUIDismissalPolicy = seconds > 0 ? .after(Date().addingTimeInterval(seconds)) : .immediate
        if #available(iOS 16.2, *) {
            await activity.end(content.map { ActivityContent(state: $0, staleDate: nil) }, dismissalPolicy: policy)
        } else {
            await activity.end(using: content, dismissalPolicy: policy)
        }
    }

    private static func state(_ args: [String: Any]) -> RapidOrderAttributes.ContentState {
        RapidOrderAttributes.ContentState(
            step: args["step"] as? Int ?? 0,
            steps: args["steps"] as? Int ?? 4,
            title: args["title"] as? String ?? "",
            body: args["body"] as? String ?? "",
            etaEpoch: args["etaEpoch"] as? Int ?? 0,
            ended: args["ended"] as? Bool ?? false,
            stage: args["stage"] as? String,
            pickup: args["pickup"] as? Bool,
            headline: args["headline"] as? String,
            timeLabel: args["timeLabel"] as? String,
            rider: args["rider"] as? String,
            riderLine: args["riderLine"] as? String,
            items: args["items"] as? String,
            track: args["track"] as? [String],
            ratePrompt: args["ratePrompt"] as? String,
            arrivesWord: args["arrivesWord"] as? String,
            legStartEpoch: args["legStartEpoch"] as? Int
        )
    }

    // MARK: - Store logo

    /// How long `start` waits for the logo before showing the store's initial.
    private static let logoTimeout: TimeInterval = 4

    /// The logo's side in pixels, and the most it may weigh: the activity's
    /// static and dynamic data share ActivityKit's 4 KB.
    private static let logoPixels: CGFloat = 72
    private static let logoMaxBytes = 2200

    /// Downloads and shrinks the store's logo; answers nil (on the main
    /// thread) when there is none, it is slow, or it won't fit.
    private static func fetchLogo(_ url: String?, done: @escaping (Data?) -> Void) {
        guard let url, let source = URL(string: url), source.scheme?.hasPrefix("http") == true else {
            done(nil)
            return
        }
        var request = URLRequest(url: source)
        request.timeoutInterval = logoTimeout
        URLSession.shared.dataTask(with: request) { data, _, _ in
            let logo = data.flatMap(UIImage.init(data:)).flatMap(shrink)
            DispatchQueue.main.async { done(logo) }
        }.resume()
    }

    /// A square JPEG on white (logos with transparency stay legible on the
    /// dark card), as small as it has to be to fit.
    private static func shrink(_ image: UIImage) -> Data? {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        let side = CGSize(width: logoPixels, height: logoPixels)
        let square = UIGraphicsImageRenderer(size: side, format: format).image { context in
            UIColor.white.setFill()
            context.fill(CGRect(origin: .zero, size: side))
            let fit = min(side.width / image.size.width, side.height / image.size.height)
            let drawn = CGSize(width: image.size.width * fit, height: image.size.height * fit)
            image.draw(in: CGRect(
                x: (side.width - drawn.width) / 2,
                y: (side.height - drawn.height) / 2,
                width: drawn.width,
                height: drawn.height
            ))
        }
        for quality in [0.75, 0.55, 0.35] as [CGFloat] {
            if let data = square.jpegData(compressionQuality: quality), data.count <= logoMaxBytes {
                return data
            }
        }
        return nil
    }

    private static func hex(_ token: Data) -> String {
        token.map { String(format: "%02x", $0) }.joined()
    }
}

/// Answers a Flutter call exactly once, on the main thread (the token watcher
/// and the timeout race to answer `start`).
private final class ReplyOnce {
    private var result: FlutterResult?
    private let lock = NSLock()

    init(_ result: @escaping FlutterResult) {
        self.result = result
    }

    func send(_ value: Any?) {
        lock.lock()
        let pending = result
        result = nil
        lock.unlock()
        guard let pending else { return }
        DispatchQueue.main.async { pending(value) }
    }
}
