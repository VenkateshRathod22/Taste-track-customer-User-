// Widget extension "RapidOrderLiveActivity" (iOS 16.1+): the lock-screen card
// and Dynamic Island for a live order. State comes from the app
// (LiveActivityChannel) and from APNs `liveactivity` pushes; every label is
// translated on the server (LiveOrderUpdates::card), so the extension has no
// strings of its own.
import ActivityKit
import SwiftUI
import UIKit
import WidgetKit

struct RapidOrderLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: RapidOrderAttributes.self) { context in
            LockScreenCard(context: context)
                .activityBackgroundTint(Palette.card)
                .activitySystemActionForegroundColor(Palette.fill)
                .widgetURL(orderURL(context.attributes))
        } dynamicIsland: { context in
            let state = context.state
            return DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    StoreMark(attributes: context.attributes, size: 34, corner: 10)
                        .padding(.leading, 4)
                }
                DynamicIslandExpandedRegion(.center) {
                    VStack(alignment: .leading, spacing: 1) {
                        Text(context.attributes.store)
                            .font(.system(size: 12))
                            .foregroundColor(Palette.dark.muted)
                            .lineLimit(1)
                        Text(headline(state))
                            .font(.system(size: 17, weight: .bold))
                            .foregroundColor(.white)
                            .lineLimit(1)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    // The countdown; the region is narrow, so it gets its width.
                    BigTime(state: state, size: 24, color: Palette.dark.accent)
                        .frame(width: 76, alignment: .trailing)
                        .padding(.trailing, 4)
                        .padding(.top, 8)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    VStack(alignment: .leading, spacing: 6) {
                        if state.resolvedStage != "cancelled" {
                            Track(state: state, colors: Palette.dark, node: 16, labels: true)
                        }
                        // Inset: the island's corners curve in at this row.
                        IslandFooter(context: context)
                            .padding(.horizontal, 10)
                    }
                    .padding(.horizontal, 4)
                }
            } compactLeading: {
                StoreMark(attributes: context.attributes, size: 24, corner: 12)
            } compactTrailing: {
                CompactTrailing(state: state)
            } minimal: {
                MinimalRing(state: state)
            }
            .keylineTint(Palette.fill)
            .widgetURL(orderURL(context.attributes))
        }
    }
}

/// Opens the order's tracking screen (the app's `rapidmart://order/<id>` link).
private func orderURL(_ attributes: RapidOrderAttributes, rate: Int? = nil) -> URL? {
    URL(string: "rapidmart://order/\(attributes.orderId)" + (rate.map { "?rate=\($0)" } ?? ""))
}

// MARK: - Colours

/// The card follows the lock screen's appearance; the Dynamic Island is
/// always black, so it uses the dark set.
private enum Palette {
    struct Set {
        let fg: Color
        let muted: Color
        let track: Color
        let avatar: Color
        let accent: Color
        let ok: Color
    }

    static let fill = adaptive(dark: 0xF26A1F, light: 0xE8590C)
    static let card = adaptive(dark: 0x121214, light: 0xFFFFFF)

    static let dark = Set(
        fg: .white, muted: rgb(0xA1A1AA), track: rgb(0x2A2A2F),
        avatar: rgb(0x2E2E34), accent: rgb(0xFF8A4C), ok: rgb(0x3DDC84)
    )
    static let light = Set(
        fg: rgb(0x101828), muted: rgb(0x5B6472), track: rgb(0xEEEFF2),
        avatar: rgb(0xF1E7DF), accent: rgb(0xC2410C), ok: rgb(0x15803D)
    )

    static func rgb(_ hex: UInt32) -> Color { Color(uiColor(hex)) }

    private static func uiColor(_ hex: UInt32) -> UIColor {
        UIColor(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: 1
        )
    }

    private static func adaptive(dark: UInt32, light: UInt32) -> Color {
        Color(UIColor { $0.userInterfaceStyle == .dark ? uiColor(dark) : uiColor(light) })
    }
}

// MARK: - What each stage shows

/// The stages with a countdown to arrival.
private func hasCountdown(_ state: RapidOrderAttributes.ContentState) -> Bool {
    guard let eta = state.eta, eta > Date() else { return false }
    return ["preparing", "ready", "on_the_way"].contains(state.resolvedStage)
}

private func headline(_ state: RapidOrderAttributes.ContentState) -> String {
    if let headline = state.headline, !headline.isEmpty { return headline }
    return state.body
}

/// The line under the big number, from the server's strings.
private func detailLine(_ state: RapidOrderAttributes.ContentState) -> String {
    switch state.resolvedStage {
    case "preparing":
        let items = state.items ?? ""
        return items.isEmpty ? state.body : "\(headline(state)) · \(items)"
    case "on_the_way":
        // The arrival time is drawn beside it, from the phone's own clock.
        return headline(state)
    case "delivered":
        return state.timeLabel?.isEmpty == false ? state.timeLabel! : state.body
    default:
        return state.body
    }
}

private func stageSymbol(_ stage: String) -> String {
    switch stage {
    case "preparing": return "flame.fill"
    case "ready": return "bag.fill"
    case "on_the_way": return "scooter"
    case "delivered": return "checkmark"
    case "cancelled": return "xmark"
    default: return "bag.fill"
    }
}

// MARK: - Lock screen

private struct LockScreenCard: View {
    let context: ActivityViewContext<RapidOrderAttributes>
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let state = context.state
        let stage = state.resolvedStage
        let colors = scheme == .dark ? Palette.dark : Palette.light

        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                StoreMark(attributes: context.attributes, size: 26, corner: 7)
                (Text(context.attributes.store).fontWeight(.semibold)
                    + Text(context.attributes.number.isEmpty ? "" : " · \(context.attributes.number)")
                    .foregroundColor(colors.muted))
                    .font(.system(size: 13))
                    .foregroundColor(colors.fg)
                    .lineLimit(1)
                Spacer(minLength: 0)
            }

            HStack(alignment: .bottom, spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    if hasCountdown(state), let eta = state.eta {
                        // The lock screen hides a timer's seconds ("9:--"), so
                        // it shows when the order arrives; the island counts down.
                        (Text((state.arrivesWord ?? "").isEmpty ? "" : "\(state.arrivesWord!) ")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(colors.muted)
                            + Text(eta, style: .time)
                            .font(.system(size: 30, weight: .heavy, design: .rounded))
                            .foregroundColor(bigColor(stage, colors)))
                            .monospacedDigit()
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    } else {
                        BigTime(state: state, size: 30, color: bigColor(stage, colors))
                    }
                    Text(detailLine(state))
                        .font(.system(size: 13))
                        .foregroundColor(colors.muted)
                        .lineLimit(1)
                }
                Spacer(minLength: 0)
                if stage == "on_the_way", let rider = state.rider, !rider.isEmpty {
                    RiderBadge(name: rider, line: state.riderLine ?? "", colors: colors)
                } else if stage == "placed", let eta = state.eta, eta > Date() {
                    ArrivalText(word: state.arrivesWord, eta: eta, size: 13, weight: .semibold)
                        .foregroundColor(colors.fg)
                        .lineLimit(1)
                }
            }

            switch stage {
            case "delivered":
                RateRow(context: context, colors: colors)
            case "cancelled":
                EmptyView()
            default:
                Track(state: state, colors: colors, node: 22, labels: false)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }

    private func bigColor(_ stage: String, _ colors: Palette.Set) -> Color {
        switch stage {
        case "delivered": return colors.ok
        case "cancelled": return colors.muted
        default: return colors.fg
        }
    }
}

/// The countdown to arrival while one is running; otherwise the headline
/// ("Order placed", "Delivered").
private struct BigTime: View {
    let state: RapidOrderAttributes.ContentState
    let size: CGFloat
    let color: Color

    var body: some View {
        if hasCountdown(state), let eta = state.eta {
            Text(timerInterval: Date()...eta, countsDown: true, showsHours: false)
                .font(.system(size: size, weight: .heavy, design: .rounded))
                .monospacedDigit()
                .foregroundColor(color)
                .multilineTextAlignment(.leading)
                .lineLimit(1)
        } else {
            Text(headline(state))
                .font(.system(size: size * 0.74, weight: .heavy, design: .rounded))
                .foregroundColor(color)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
    }
}

/// "Arrives 7:42 PM": the server's word, the phone's clock.
private struct ArrivalText: View {
    let word: String?
    let eta: Date
    let size: CGFloat
    let weight: Font.Weight

    var body: some View {
        (Text(word.map { $0.isEmpty ? "" : "\($0) " } ?? "") + Text(eta, style: .time))
            .font(.system(size: size, weight: weight))
            .monospacedDigit()
    }
}

private struct RiderBadge: View {
    let name: String
    let line: String
    let colors: Palette.Set

    var body: some View {
        HStack(spacing: 9) {
            VStack(alignment: .trailing, spacing: 1) {
                Text(name)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(colors.fg)
                if !line.isEmpty {
                    Text(line)
                        .font(.system(size: 12))
                        .foregroundColor(colors.muted)
                }
            }
            .lineLimit(1)
            ZStack(alignment: .bottomTrailing) {
                Text(String(name.prefix(1)).uppercased())
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(colors.fg)
                    .frame(width: 38, height: 38)
                    .background(Circle().fill(colors.avatar))
                Image(systemName: "scooter")
                    .font(.system(size: 8, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 18, height: 18)
                    .background(Circle().fill(Palette.fill))
                    .overlay(Circle().stroke(Palette.card, lineWidth: 2))
                    .offset(x: 3, y: 3)
            }
        }
    }
}

/// Five stars; each opens the order's rating with that many picked.
private struct RateRow: View {
    let context: ActivityViewContext<RapidOrderAttributes>
    let colors: Palette.Set

    var body: some View {
        HStack(spacing: 4) {
            if let prompt = context.state.ratePrompt, !prompt.isEmpty {
                Text(prompt)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(colors.fg)
                    .padding(.trailing, 6)
            }
            ForEach(1...5, id: \.self) { stars in
                Link(destination: orderURL(context.attributes, rate: stars) ?? URL(string: "rapidmart://")!) {
                    Image(systemName: "star")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(colors.accent)
                        .frame(width: 30, height: 30)
                        .background(Circle().fill(colors.track))
                }
            }
        }
    }
}

// MARK: - Progress track

/// Confirmed → preparing → picked up → delivered. The last leg fills live
/// from pickup to the promised time.
private struct Track: View {
    let state: RapidOrderAttributes.ContentState
    let colors: Palette.Set
    let node: CGFloat
    let labels: Bool

    private var step: Int { min(max(state.step, 0), 4) }

    var body: some View {
        VStack(spacing: labels ? 3 : 5) {
            HStack(spacing: 4) {
                dot(0, symbol: "checkmark")
                bar(0)
                dot(1, symbol: "flame.fill")
                bar(1)
                dot(2, symbol: "bag.fill")
                bar(2).layoutPriority(1)
                dot(3, symbol: state.pickup == true ? "hand.raised.fill" : "house.fill")
            }
            if labels, let names = state.track, names.count == 4 {
                HStack {
                    ForEach(0..<4, id: \.self) { index in
                        Text(names[index])
                            .font(.system(size: 10))
                            .foregroundColor(index <= reached ? Palette.dark.fg : Palette.rgb(0x8E8E96))
                            .lineLimit(1)
                        if index < 3 { Spacer(minLength: 2) }
                    }
                }
            }
        }
    }

    /// The last step already reached (delivered counts all four).
    private var reached: Int { state.resolvedStage == "delivered" ? 3 : step - 1 }

    @ViewBuilder
    private func dot(_ index: Int, symbol: String) -> some View {
        let done = index <= reached
        let current = !done && index == reached + 1 && state.resolvedStage != "on_the_way"
        Image(systemName: symbol)
            .font(.system(size: node * 0.45, weight: .bold))
            .foregroundColor(done ? .white : current ? colors.accent : colors.muted)
            .frame(width: node, height: node)
            .background(Circle().fill(done ? Palette.fill : current ? Palette.card : colors.track))
            .overlay(Circle().stroke(current ? Palette.fill : .clear, lineWidth: 2))
    }

    @ViewBuilder
    private func bar(_ index: Int) -> some View {
        if index == 2, state.resolvedStage == "on_the_way", let start = state.legStart, let eta = state.eta, eta > start {
            ProgressView(timerInterval: start...eta, countsDown: false) {
                EmptyView()
            } currentValueLabel: {
                EmptyView()
            }
            .progressViewStyle(.linear)
            .tint(Palette.fill)
        } else {
            Capsule()
                .fill(colors.track)
                .frame(height: 4)
                .overlay(alignment: .leading) {
                    GeometryReader { proxy in
                        Capsule()
                            .fill(Palette.fill)
                            .frame(width: proxy.size.width * fill(index), height: 4)
                    }
                }
        }
    }

    /// How full a bar is: done, under way (a part), or not started. The
    /// last leg without a pickup time shows a part too.
    private func fill(_ index: Int) -> CGFloat {
        let stage = state.resolvedStage
        if stage == "delivered" { return 1 }
        if index == 2, stage == "on_the_way" { return 0.6 }
        if index == 1, stage == "preparing" { return 0.45 }
        return index < step ? 1 : 0
    }
}

// MARK: - Dynamic Island

private struct IslandFooter: View {
    let context: ActivityViewContext<RapidOrderAttributes>

    var body: some View {
        let state = context.state
        HStack(spacing: 8) {
            if state.resolvedStage == "on_the_way", let rider = state.rider, !rider.isEmpty {
                Text(String(rider.prefix(1)).uppercased())
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 22, height: 22)
                    .background(Circle().fill(Palette.dark.avatar))
                (Text(rider).fontWeight(.semibold).foregroundColor(.white)
                    + Text(state.riderLine.map { $0.isEmpty ? "" : " · \($0)" } ?? "").foregroundColor(Palette.dark.muted))
                    .font(.system(size: 12))
                    .lineLimit(1)
                Spacer(minLength: 0)
                Link(destination: orderURL(context.attributes) ?? URL(string: "rapidmart://")!) {
                    Image(systemName: "message.fill")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(width: 34, height: 22)
                        .background(Capsule().fill(Palette.dark.track))
                }
            } else {
                Text(detailLine(state))
                    .font(.system(size: 12))
                    .foregroundColor(Palette.dark.muted)
                    .lineLimit(1)
                Spacer(minLength: 0)
            }
        }
    }
}

private struct CompactTrailing: View {
    let state: RapidOrderAttributes.ContentState

    var body: some View {
        let stage = state.resolvedStage
        HStack(spacing: 4) {
            Image(systemName: stageSymbol(stage))
                .font(.system(size: 12, weight: .bold))
            if hasCountdown(state), let eta = state.eta {
                Text(timerInterval: Date()...eta, countsDown: true, showsHours: false)
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .frame(maxWidth: 44)
            }
        }
        .foregroundColor(stage == "delivered" ? Palette.dark.ok : stage == "cancelled" ? Palette.dark.muted : Palette.dark.accent)
    }
}

/// The order's progress as a ring, for when another activity shares the island.
private struct MinimalRing: View {
    let state: RapidOrderAttributes.ContentState

    var body: some View {
        let stage = state.resolvedStage
        let progress = stage == "delivered" ? 1 : Double(min(max(state.step, 0), 4)) / Double(max(state.steps, 1))
        let tint = stage == "delivered" ? Palette.dark.ok : stage == "cancelled" ? Palette.dark.muted : Palette.fill
        ZStack {
            Circle().stroke(Palette.dark.track, lineWidth: 2.5)
            Circle()
                .trim(from: 0, to: max(progress, 0.08))
                .stroke(tint, style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Image(systemName: stageSymbol(stage))
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(tint)
        }
        .padding(2)
    }
}

// MARK: - Store mark

/// The store's logo (shrunk into the activity at start), or its initial.
private struct StoreMark: View {
    let attributes: RapidOrderAttributes
    let size: CGFloat
    let corner: CGFloat

    var body: some View {
        Group {
            if let data = attributes.logo, let image = UIImage(data: data) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                Text(String(attributes.store.prefix(1)).uppercased())
                    .font(.system(size: size * 0.46, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Palette.fill)
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: corner, style: .continuous))
    }
}

@main
struct RapidOrderWidgets: WidgetBundle {
    var body: some Widget {
        RapidOrderLiveActivity()
    }
}
