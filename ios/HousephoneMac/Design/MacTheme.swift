import AppKit
import SwiftUI

/// Design tokens of the jorisconrad design language for the Mac app, the
/// same values the iPhone app uses (`Theme`): a near-desaturated cool gray
/// scale with true black as the dark canvas, one teal accent, semantic
/// colors that mean the same thing everywhere, a 4-pt spacing scale and
/// small radii. Dark first; light mode is fully specified.
enum MacTheme {
    // MARK: Color

    private static func dynamic(light: UInt32, dark: UInt32) -> Color {
        Color(nsColor: NSColor(name: nil) { appearance in
            let isDark = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            return NSColor(hex: isDark ? dark : light)
        })
    }

    /// The canvas: true black in dark mode.
    static let bg = dynamic(light: 0xFFFFFF, dark: 0x000000)
    /// Resting plane: sidebar, raised content.
    static let surface = dynamic(light: 0xFAFAFA, dark: 0x121214)
    static let raised = dynamic(light: 0xF2F2F3, dark: 0x1A1A1D)
    /// Inputs and controls.
    static let input = dynamic(light: 0xE9E9EB, dark: 0x212124)
    static let hover = dynamic(light: 0xE0E0E3, dark: 0x29292D)
    static let hairline = dynamic(light: 0xE0E0E3, dark: 0x29292D)

    static let text = dynamic(light: 0x3A3A3F, dark: 0xD1D1D6)
    static let textStrong = dynamic(light: 0x17171A, dark: 0xFDFDFD)
    static let textSecondary = dynamic(light: 0x5C5C63, dark: 0xA6A6AE)
    static let textMuted = dynamic(light: 0x78787F, dark: 0x86868F)

    /// The one accent: fills (primary actions, selection).
    static let accent = Color(nsColor: NSColor(hex: 0x0D9488))
    /// Accent for text on the canvas, AA-safe.
    static let accentText = dynamic(light: 0x0B6B63, dark: 0x5EEAD4)
    static let accentTint = dynamic(light: 0xCCFBF1, dark: 0x0B3D38)

    /// Starting or accepting a call.
    static let call = Color(nsColor: NSColor(hex: 0x2EA043))
    /// Ending or declining a call, destructive actions.
    static let danger = Color(nsColor: NSColor(hex: 0xE5484D))
    /// Missed calls, errors, as text.
    static let dangerText = dynamic(light: 0xC62A2F, dark: 0xFF9592)
    static let warning = Color(nsColor: NSColor(hex: 0xD29922))

    // MARK: Space and radius

    enum Space {
        static let s1: CGFloat = 4
        static let s2: CGFloat = 8
        static let s3: CGFloat = 12
        static let s4: CGFloat = 16
        static let s5: CGFloat = 20
        static let s6: CGFloat = 24
        static let s8: CGFloat = 32
        static let s10: CGFloat = 40
    }

    enum Radius {
        static let sm: CGFloat = 6
        static let md: CGFloat = 8
        static let lg: CGFloat = 12
    }

    // MARK: Motion

    static let standard = Animation.spring(duration: 0.35, bounce: 0)
    static let snappy = Animation.spring(duration: 0.2, bounce: 0)
    static let pressedScale: CGFloat = 0.96
}

private extension NSColor {
    convenience init(hex: UInt32) {
        self.init(
            srgbRed: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: 1
        )
    }
}

// MARK: - Type

extension View {
    /// Page heading (23 pt, 600, tightened).
    func pageTitle() -> some View {
        font(.system(size: 23, weight: .semibold)).tracking(-0.23).foregroundStyle(MacTheme.textStrong)
    }

    /// Row title (14 pt, 500).
    func rowTitle() -> some View {
        font(.system(size: 14, weight: .medium)).foregroundStyle(MacTheme.text)
    }

    /// Identifiers and numbers: mono, tabular.
    func numberStyle(size: CGFloat = 12) -> some View {
        font(.system(size: size, design: .monospaced)).monospacedDigit().foregroundStyle(MacTheme.textMuted)
    }

    /// Metadata (12 pt).
    func metaStyle() -> some View {
        font(.system(size: 12)).foregroundStyle(MacTheme.textMuted)
    }
}

// MARK: - Controls

/// Physical press: scales down at touch-down, eases back on release.
struct PressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? MacTheme.pressedScale : 1)
            .animation(configuration.isPressed ? .linear(duration: 0.08) : .easeOut(duration: 0.25), value: configuration.isPressed)
    }
}

/// A round control: `fill` behind a glyph or label.
struct RoundButtonStyle: ButtonStyle {
    var fill: Color = MacTheme.input
    var foreground: Color = MacTheme.text
    var size: CGFloat = 64

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(foreground)
            .frame(width: size, height: size)
            .background(Circle().fill(fill))
            .overlay(Circle().fill(.white.opacity(configuration.isPressed ? 0.10 : 0)))
            .scaleEffect(configuration.isPressed ? MacTheme.pressedScale : 1)
            .animation(configuration.isPressed ? .linear(duration: 0.08) : .easeOut(duration: 0.25), value: configuration.isPressed)
    }
}

/// A flat control with a hover wash, for toolbar-like glyphs.
struct GhostStyle: ButtonStyle {
    @State private var hovering = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(MacTheme.textSecondary)
            .frame(width: 30, height: 30)
            .background(RoundedRectangle(cornerRadius: MacTheme.Radius.sm, style: .continuous).fill(hovering || configuration.isPressed ? MacTheme.hover : .clear))
            .onHover { hovering = $0 }
    }
}

/// A hover wash behind a row.
struct HoverRow<Content: View>: View {
    @State private var hovering = false
    @ViewBuilder let content: (Bool) -> Content

    var body: some View {
        content(hovering)
            .padding(.horizontal, MacTheme.Space.s3)
            .padding(.vertical, MacTheme.Space.s2)
            .background(RoundedRectangle(cornerRadius: MacTheme.Radius.md, style: .continuous).fill(hovering ? MacTheme.raised : .clear))
            .contentShape(Rectangle())
            .onHover { hovering = $0 }
    }
}

/// Initials in a circle; a phone glyph when there is no name.
struct Avatar: View {
    let name: String?
    var size: CGFloat = 36

    var body: some View {
        ZStack {
            Circle().fill(MacTheme.input)
            if let initials {
                Text(initials)
                    .font(.system(size: size * 0.38, weight: .medium))
                    .foregroundStyle(MacTheme.textSecondary)
            } else {
                Image(systemName: "phone.fill")
                    .font(.system(size: size * 0.36))
                    .foregroundStyle(MacTheme.textMuted)
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }

    private var initials: String? {
        guard let name, !name.isEmpty else { return nil }
        let parts = name.split(separator: " ").prefix(2).compactMap(\.first)
        return parts.isEmpty ? nil : String(parts).uppercased()
    }
}

/// One status line: a dot and a label.
struct StatusDot: View {
    let color: Color
    let label: LocalizedStringKey

    var body: some View {
        HStack(spacing: MacTheme.Space.s2) {
            Circle().fill(color).frame(width: 7, height: 7)
            Text(label).font(.system(size: 12)).foregroundStyle(MacTheme.textSecondary)
        }
    }
}

/// A discrete object on the canvas: Elevated, with a faint accent ambience.
struct Widget<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        content
            .background {
                RoundedRectangle(cornerRadius: MacTheme.Radius.lg, style: .continuous)
                    .fill(MacTheme.surface)
                    .overlay(
                        RoundedRectangle(cornerRadius: MacTheme.Radius.lg, style: .continuous)
                            .fill(LinearGradient(colors: [MacTheme.accent.opacity(0.14), .clear], startPoint: .topLeading, endPoint: .center))
                    )
                    .shadow(color: .black.opacity(0.20), radius: 2, y: 1)
                    .shadow(color: .black.opacity(0.12), radius: 4, y: 2)
            }
    }
}
