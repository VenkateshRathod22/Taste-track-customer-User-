# Live order on the lock screen (iOS)

The live order card (UI_UX_IMPROVEMENTS §4.11) is a Live Activity: the
lock-screen card and the Dynamic Island for an active order. Everything is in
the Xcode project — the `RapidOrderLiveActivity` widget extension (iOS 16.1+,
embedded in Runner like `ImageNotification`):

- `RapidOrderLiveActivity.swift` — the widget (extension target only).
- `RapidOrderAttributes.swift` — the activity's attributes and
  `ContentState`; in **both** the Runner and the extension targets. Its
  `ContentState` keys match the APNs `content-state` the server sends
  (`FcmPushService::sendLiveActivity`).
- `../Runner/LiveActivityChannel.swift` — the `rapidmart/live_activity`
  method channel behind `LiveActivityBridge`
  (`lib/core/notifications/live_order_notification.dart`), registered in
  `AppDelegate`. `Runner/Info.plist` sets `NSSupportsLiveActivities`.

How it flows: the tracking screen calls `LiveActivityBridge.start` once per
visit to an active order → the activity's push token goes to
`PUT /api/orders/{id}/live-activity`, whose reply (the server's state, in the
customer's language) is applied with `LiveActivityBridge.update` → every
status change sends an APNs `liveactivity` push through FCM; a finished order
ends the activity (it stays an hour so "Delivered · Rate" is seen). Without a
push token (push off, a simulator) the channel answers `""` and the app reads
`GET /api/orders/{id}/live-activity` instead, again on every status change
while tracking is open.

What the card draws (`LiveOrderUpdates::card` on the server; every label is
translated there, the extension has no strings of its own):

- `stage` picks the layout: placed, preparing, ready, on_the_way, delivered
  or cancelled. Older pushes without it fall back to `step`.
- Lock screen: the store's logo, name and order number; "Arrives 7:42 PM"
  (the phone formats the time; the lock screen hides a timer's seconds, so no
  countdown there); the rider on the way; a four-step track whose last leg
  fills live from `legStartEpoch` to `etaEpoch`; five stars when delivered,
  each a `rapidmart://order/<id>?rate=<n>` link.
- Dynamic Island: compact = logo + a live countdown; minimal = a progress
  ring; expanded = logo, headline, countdown, the labelled track and the rider
  with a chat button.
- The store logo travels in the activity's attributes as a ~2 KB JPEG
  (`LiveActivityChannel` downloads and shrinks it: widgets can't load web
  images and ActivityKit allows 4 KB). Without one, the store's initial.

Android needs none of this: the silent `order_live` push draws an ongoing
notification (`LiveOrderNotification`).
