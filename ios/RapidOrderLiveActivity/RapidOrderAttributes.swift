// Shared by the Runner app and the RapidOrderLiveActivity widget extension
// (a member of both targets). The ContentState keys match the APNs
// `content-state` the server sends (FcmPushService::sendLiveActivity).
import ActivityKit
import Foundation

@available(iOS 16.1, *)
struct RapidOrderAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var step: Int
        var steps: Int
        var title: String
        var body: String
        /// Unix seconds; 0 = no promise.
        var etaEpoch: Int
        var ended: Bool

        // The card's layout (LiveOrderUpdates::card), every label already
        // translated. Optional, so a push from an older server still decodes.

        /// placed, preparing, ready, on_the_way, delivered or cancelled.
        var stage: String?
        var pickup: Bool?
        var headline: String?
        /// "Arrives 7:42 PM", or "Delivered at 7:39 PM" once it has.
        var timeLabel: String?
        /// The rider's first name and vehicle, while one has the order.
        var rider: String?
        var riderLine: String?
        /// "3 items".
        var items: String?
        /// The four step names under the progress track.
        var track: [String]?
        var ratePrompt: String?
        /// "Arrives", beside the arrival time the widget formats itself.
        var arrivesWord: String?
        /// Unix seconds the last leg started (pickup); 0 = unknown.
        var legStartEpoch: Int?

        var eta: Date? { etaEpoch > 0 ? Date(timeIntervalSince1970: TimeInterval(etaEpoch)) : nil }

        var legStart: Date? {
            guard let epoch = legStartEpoch, epoch > 0 else { return nil }
            return Date(timeIntervalSince1970: TimeInterval(epoch))
        }

        /// The stage, or one worked out from the step for an older push.
        var resolvedStage: String {
            if let stage, !stage.isEmpty { return stage }
            if ended { return step >= steps ? "delivered" : "cancelled" }
            return ["placed", "preparing", "ready", "on_the_way", "delivered"][min(max(step, 0), 4)]
        }
    }

    var orderId: Int
    var number: String
    var store: String
    /// The store's logo as a small JPEG (LiveActivityChannel shrinks it to
    /// fit ActivityKit's 4 KB); nil draws the store's initial instead.
    var logo: Data?
}
