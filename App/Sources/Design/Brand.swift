import SwiftUI
import UIKit

/// The Musicless brand, from musicless.ieasybooks.com: ink on warm paper, hairlines, pill buttons and
/// no accent colour. Light is the site's palette; dark is the same palette on ink.
extension ShapeStyle where Self == Color {
    /// The page.
    static var paper: Color { Color(.brandPaper) }
    /// Panels and grouped rows on the page.
    static var soft: Color { Color(.brandSoft) }
    /// Hairlines and outlines.
    static var line: Color { Color(.brandLine) }
    /// Text, icons and filled buttons.
    static var ink: Color { Color(.brandInk) }
    /// Secondary text.
    static var muted: Color { Color(.brandMuted) }
    /// The headline's second line; large text only.
    static var quiet: Color { Color(.brandQuiet) }
    /// A switch that is on, and other fills under a white symbol.
    static var switchOn: Color { Color(.brandSwitch) }
    /// Errors.
    static var alert: Color { Color(.brandAlert) }
}

@MainActor
enum Brand {
    static let cornerRadius: CGFloat = 12

    /// Ink and paper that stay the same in light and dark, for what sits on a picture.
    static let pictureInk = Color(red: 0x1F / 255, green: 0x1D / 255, blue: 0x1A / 255)
    static let picturePaper = Color(red: 0xF4 / 255, green: 0xED / 255, blue: 0xE0 / 255)

    /// The language the app shows, which picks the wordmark.
    static let isArabic = Bundle.main.preferredLocalizations.first?.hasPrefix("ar") == true

    /// Letter spacing for the app's own headings. None in Arabic, where it breaks the joined letters;
    /// for the same reason it's never used on titles from YouTube, which can be in any language.
    static func tracking(_ value: CGFloat) -> CGFloat { isArabic ? 0 : value }

    /// What SwiftUI can't set: the navigation titles' ink.
    static func applyAppearance() {
        let title: [NSAttributedString.Key: Any] = [.foregroundColor: UIColor(resource: .brandInk)]
        UINavigationBar.appearance().titleTextAttributes = title
        UINavigationBar.appearance().largeTitleTextAttributes = title
    }
}

extension View {
    /// The page's paper behind a list or any other screen content.
    func paperPage() -> some View {
        scrollContentBackground(.hidden)
            .background(Color.paper.ignoresSafeArea())
    }

    /// A control on the video: a round button with a comfortable touch area.
    func playerCircle(_ size: CGFloat) -> some View {
        frame(width: size, height: size)
            .background(Color.soft.opacity(0.85), in: Circle())
            .overlay(Circle().strokeBorder(Color.quiet.opacity(0.6)))
            .frame(minWidth: 44, minHeight: 44)
            .contentShape(Rectangle())
    }
}

/// The site's buttons: filled for the main action, outlined for the others.
struct PillButtonStyle: ButtonStyle {
    var filled = true

    func makeBody(configuration: Configuration) -> some View {
        PillBody(configuration: configuration, filled: filled)
    }

    private struct PillBody: View {
        let configuration: Configuration
        let filled: Bool
        @Environment(\.isEnabled) private var isEnabled
        @Environment(\.accessibilityReduceMotion) private var reduceMotion

        var body: some View {
            configuration.label
                .font(.subheadline.weight(.medium))
                .foregroundStyle(filled ? Color.paper : Color.ink)
                .padding(.horizontal, 17)
                .padding(.vertical, 10)
                .frame(minHeight: 44)
                .background(filled ? Color.ink : Color.clear, in: Capsule())
                .overlay { if !filled { Capsule().strokeBorder(Color.line) } }
                .contentShape(Capsule())
                .opacity(!isEnabled ? 0.45 : configuration.isPressed ? 0.8 : 1)
                .scaleEffect(configuration.isPressed && !reduceMotion ? 0.97 : 1)
                .animation(reduceMotion ? nil : .easeOut(duration: 0.16), value: configuration.isPressed)
        }
    }
}

/// A switch in the brand's colour; its label keeps the page's tint. Not for toggles in a menu.
struct BrandSwitchStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        Toggle(isOn: configuration.$isOn) { configuration.label.tint(.ink) }
            .toggleStyle(.switch)
            .tint(.switchOn)
    }
}

extension ToggleStyle where Self == BrandSwitchStyle {
    static var brand: BrandSwitchStyle { BrandSwitchStyle() }
}

extension ButtonStyle where Self == PillButtonStyle {
    static var pill: PillButtonStyle { PillButtonStyle() }
    static var pillOutlined: PillButtonStyle { PillButtonStyle(filled: false) }
}

/// The logo with its name, in the app's language.
struct Wordmark: View {
    var height: CGFloat = 24

    var body: some View {
        Image(Brand.isArabic ? .brandWordmarkArabic : .brandWordmark)
            .resizable()
            .scaledToFit()
            .frame(height: height)
            .foregroundStyle(.ink)
            .accessibilityLabel(Text(verbatim: "Musicless"))
    }
}

/// The site's two-tone headline.
struct BrandHeadline: View {
    @ScaledMetric(relativeTo: .largeTitle) private var size: CGFloat = 40

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Keep the voices.").foregroundStyle(.ink)
            Text("Skip the music.").foregroundStyle(.quiet)
        }
        .font(.system(size: size, weight: .semibold))
        .tracking(Brand.tracking(-1.4))
        .minimumScaleFactor(0.6)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}

/// The site's player button: a note, struck through while the music is removed. It doesn't mirror
/// in Arabic.
struct MusicGlyph: View {
    let removed: Bool

    var body: some View {
        Canvas { context, size in
            let scale = min(size.width, size.height) / 24
            context.scaleBy(x: scale, y: scale)
            context.drawLayer { layer in
                layer.fill(Path(ellipseIn: CGRect(x: 5, y: 13.7, width: 8.4, height: 8.4)), with: .foreground)
                layer.fill(Path(CGRect(x: 11.4, y: 1.9, width: 2, height: 16)), with: .foreground)
                layer.fill(Path(CGRect(x: 11.4, y: 1.9, width: 6.4, height: 4.4)), with: .foreground)
                if removed {
                    // The gap beside the stroke.
                    layer.blendMode = .destinationOut
                    layer.stroke(Self.line(from: CGPoint(x: 3.58, y: 2.12), to: CGPoint(x: 21.58, y: 20.12)), with: .color(.black),
                                 style: StrokeStyle(lineWidth: 3.9, lineCap: .round))
                }
            }
            if removed {
                context.stroke(Self.line(from: CGPoint(x: 3.4, y: 2.3), to: CGPoint(x: 21.4, y: 20.3)), with: .foreground,
                               style: StrokeStyle(lineWidth: 2, lineCap: .round))
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }

    nonisolated private static func line(from start: CGPoint, to end: CGPoint) -> Path {
        Path { path in
            path.move(to: start)
            path.addLine(to: end)
        }
    }
}

/// The glyph in its ink circle, beside text about it.
struct MusicBadge: View {
    let removed: Bool

    var body: some View {
        MusicGlyph(removed: removed)
            .frame(width: 18, height: 18)
            .foregroundStyle(.paper)
            .frame(width: 34, height: 34)
            .background(Color.ink, in: Circle())
    }
}

/// The site's note: the badge and its text between two hairlines.
struct RuledRow<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        content
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .overlay(alignment: .top) { Rectangle().fill(Color.line).frame(height: 1) }
            .overlay(alignment: .bottom) { Rectangle().fill(Color.line).frame(height: 1) }
    }
}

/// Remove music for the video that plays, on its page.
struct RemoveMusicRow: View {
    let player: PlayerModel

    var body: some View {
        RuledRow {
            Toggle(isOn: player.removeMusicBinding) {
                HStack(spacing: 12) {
                    MusicBadge(removed: player.removeMusic)
                    Text("Remove music").font(.subheadline.weight(.medium)).foregroundStyle(.ink)
                }
            }
            .toggleStyle(.brand)
        }
    }
}

/// Remove music on the video itself: one tap for the original sound, another to remove the music.
struct MusicButton: View {
    let player: PlayerModel
    var tapped: () -> Void = {}

    var body: some View {
        Button {
            let on = !player.removeMusic
            Task { await player.setRemoveMusic(on) }
            tapped()
        } label: {
            MusicGlyph(removed: player.removeMusic)
                .frame(width: 19, height: 19)
                .playerCircle(36)
        }
        .sensoryFeedback(.selection, trigger: player.removeMusic)
        .accessibilityRepresentation { Toggle("Remove music", isOn: player.removeMusicBinding) }
    }
}

extension PlayerModel {
    var removeMusicBinding: Binding<Bool> {
        Binding(get: { self.removeMusic }, set: { on in Task { await self.setRemoveMusic(on) } })
    }
}

/// Subscriptions and Home before signing in: the site's opening, and the way to start.
struct WelcomeView: View {
    let signIn: () -> Void
    let search: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                BrandHeadline()
                Text("Musicless removes most background music from YouTube videos and keeps the voices.")
                    .font(.body)
                    .lineSpacing(4)
                    .foregroundStyle(.muted)
                    .padding(.top, 20)
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 8) { actions }
                    VStack(alignment: .leading, spacing: 8) { actions }
                }
                .padding(.top, 26)
                Text("Sign in to see videos from the channels you follow.")
                    .font(.footnote)
                    .foregroundStyle(.muted)
                    .padding(.top, 12)
                RuledRow {
                    HStack(alignment: .top, spacing: 14) {
                        MusicBadge(removed: true)
                        VStack(alignment: .leading, spacing: 3) {
                            Text("You're always in control.").fontWeight(.medium).foregroundStyle(.ink)
                            Text("Use the music-note button in the video to restore the original sound. Press it again to remove the music.")
                                .foregroundStyle(.muted)
                        }
                        .font(.footnote)
                    }
                    .accessibilityElement(children: .combine)
                }
                .padding(.top, 44)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 24)
            .padding(.vertical, 40)
        }
        .scrollBounceBehavior(.basedOnSize)
    }

    @ViewBuilder private var actions: some View {
        Button("Sign in", action: signIn).buttonStyle(.pill)
        Button(action: search) { Label("Search YouTube", systemImage: "magnifyingglass") }.buttonStyle(.pillOutlined)
    }
}
