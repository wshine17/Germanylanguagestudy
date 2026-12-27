import AppKit
import SwiftUI

/// Centralized Apple-native macOS 15 Sequoia design system for Lernraum.
/// Calm neutral architectural surfaces + accessible German Genus semantic triad + SF Pro / New York typography.
public enum DS {
    // MARK: - 4pt Spacing Grid
    public enum Spacing {
        public static let xxs: CGFloat = 4
        public static let xs: CGFloat = 8
        public static let sm: CGFloat = 12
        public static let md: CGFloat = 16
        public static let lg: CGFloat = 24
        public static let xl: CGFloat = 32
        public static let xxl: CGFloat = 48
    }

    // MARK: - Continuous Corner Radii
    public enum Radius {
        public static let sm: CGFloat = 8
        public static let md: CGFloat = 12
        public static let lg: CGFloat = 16
        public static let xl: CGFloat = 22
        public static let pill: CGFloat = 999
    }

    // MARK: - Typography
    public enum FontStyle {
        public static let hero = Font.system(size: 28, weight: .bold, design: .default)
        public static let title = Font.system(size: 21, weight: .semibold, design: .default)
        public static let section = Font.system(size: 15, weight: .semibold, design: .default)
        public static let cardWord = Font.system(size: 34, weight: .semibold, design: .default)
        public static let body = Font.system(size: 14, weight: .regular, design: .default)
        public static let bodyMedium = Font.system(size: 14, weight: .medium, design: .default)
        public static let callout = Font.system(size: 13, weight: .regular, design: .default)
        public static let caption = Font.system(size: 12, weight: .regular, design: .default)
        public static let captionMedium = Font.system(size: 12, weight: .medium, design: .default)
        public static let micro = Font.system(size: 11, weight: .medium, design: .default)
        public static let metric = Font.system(size: 28, weight: .semibold, design: .rounded)
        public static let metricSmall = Font.system(size: 20, weight: .semibold, design: .rounded)
        public static let readerTitle = Font.system(size: 26, weight: .semibold, design: .serif)
        public static let readerBody = Font.system(size: 19, weight: .regular, design: .serif)
        public static let mono = Font.system(size: 12, weight: .medium, design: .monospaced)
        public static let kbd = Font.system(size: 11, weight: .semibold, design: .monospaced)
    }

    // MARK: - Adaptive macOS Colors (Light & Dark)
    public enum Colors {
        public static let canvas = Color.adaptive(light: 0xF5F5F7, dark: 0x161618)
        public static let surface = Color.adaptive(light: 0xFFFFFF, dark: 0x222225)
        public static let subSurface = Color.adaptive(light: 0xFAFAFC, dark: 0x1C1C1F)
        public static let hover = Color.adaptive(light: 0xECEEF2, dark: 0x2C2C30)
        public static let hairline = Color.adaptive(light: 0x000000, lightAlpha: 0.08, dark: 0xFFFFFF, darkAlpha: 0.09)
        public static let hairlineStrong = Color.adaptive(light: 0x000000, lightAlpha: 0.14, dark: 0xFFFFFF, darkAlpha: 0.16)

        public static let primaryText = Color.adaptive(light: 0x1D1D1F, dark: 0xF5F5F7)
        public static let secondaryText = Color.adaptive(light: 0x515154, dark: 0xA1A1A6)
        public static let tertiaryText = Color.adaptive(light: 0x86868B, dark: 0x6E6E73)

        /// Primary brand action accent — calm Apple Berlin Cobalt
        public static let accent = Color.adaptive(light: 0x1D5FD6, dark: 0x4F8BFF)
        public static let accentSoft = Color.adaptive(light: 0x1D5FD6, lightAlpha: 0.10, dark: 0x4F8BFF, darkAlpha: 0.16)

        /// German grammatical gender semantic triad (calibrated for Light & Dark readability)
        public static let masculine = Color.adaptive(light: 0x1E5FAF, dark: 0x63A4FF)
        public static let feminine = Color.adaptive(light: 0xBF2C52, dark: 0xFF6B8B)
        public static let neuter = Color.adaptive(light: 0x1C7C54, dark: 0x4ADE80)
        public static let plural = Color.adaptive(light: 0x6366F1, dark: 0xA5B4FC)
        public static let verbOchre = Color.adaptive(light: 0xA45B12, dark: 0xF5B041)

        /// Review feedback semantics
        public static let again = Color.adaptive(light: 0xD12C38, dark: 0xFF6B72)
        public static let hard = Color.adaptive(light: 0xC26D13, dark: 0xFBBF24)
        public static let good = Color.adaptive(light: 0x1C7C54, dark: 0x34D399)
        public static let easy = Color.adaptive(light: 0x1D5FD6, dark: 0x60A5FA)

        public static func forGender(_ gender: GermanGender) -> Color {
            switch gender {
            case .masculine: return masculine
            case .feminine: return feminine
            case .neuter: return neuter
            case .plural: return plural
            case .none: return verbOchre
            }
        }

        public static func forLevel(_ level: CEFRLevel) -> Color {
            switch level {
            case .a1: return neuter
            case .a2: return accent
            case .b1: return verbOchre
            case .b2: return feminine
            case .c1: return plural
            case .c2: return primaryText
            }
        }

        public static func forRating(_ rating: FSRSRating) -> Color {
            switch rating {
            case .again: return again
            case .hard: return hard
            case .good: return good
            case .easy: return easy
            }
        }
    }
}

public extension Color {
    static func adaptive(
        light: UInt32,
        lightAlpha: CGFloat = 1.0,
        dark: UInt32,
        darkAlpha: CGFloat = 1.0
    ) -> Color {
        Color(nsColor: NSColor(name: nil) { appearance in
            let isDark = appearance.bestMatch(from: [.darkAqua, .vibrantDark, .aqua, .vibrantLight]) == .darkAqua
                || appearance.bestMatch(from: [.darkAqua, .vibrantDark, .aqua, .vibrantLight]) == .vibrantDark
            let hex = isDark ? dark : light
            let alpha = isDark ? darkAlpha : lightAlpha
            let r = CGFloat((hex >> 16) & 0xFF) / 255.0
            let g = CGFloat((hex >> 8) & 0xFF) / 255.0
            let b = CGFloat(hex & 0xFF) / 255.0
            return NSColor(srgbRed: r, green: g, blue: b, alpha: alpha)
        })
    }
}

// MARK: - Reusable Apple-Crafted Surface & Badge Components

public struct ElevatedCard<Content: View>: View {
    private let padding: CGFloat
    private let cornerRadius: CGFloat
    private let content: Content

    public init(
        padding: CGFloat = DS.Spacing.lg,
        cornerRadius: CGFloat = DS.Radius.lg,
        @ViewBuilder content: () -> Content
    ) {
        self.padding = padding
        self.cornerRadius = cornerRadius
        self.content = content()
    }

    public var body: some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(DS.Colors.surface)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(DS.Colors.hairline, lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.035), radius: 10, x: 0, y: 2)
    }
}

public struct GenderPill: View {
    public let gender: GermanGender
    public var compact: Bool = false

    public init(gender: GermanGender, compact: Bool = false) {
        self.gender = gender
        self.compact = compact
    }

    public var body: some View {
        if gender != .none {
            let tint = DS.Colors.forGender(gender)
            Text(compact ? gender.article : gender.shortLabel)
                .font(compact ? DS.FontStyle.micro : DS.FontStyle.captionMedium)
                .foregroundStyle(tint)
                .padding(.horizontal, compact ? 7 : 10)
                .padding(.vertical, compact ? 2 : 4)
                .background(
                    Capsule(style: .continuous)
                        .fill(tint.opacity(0.11))
                )
                .overlay(
                    Capsule(style: .continuous)
                        .strokeBorder(tint.opacity(0.22), lineWidth: 0.75)
                )
        }
    }
}

public struct LevelBadge: View {
    public let level: CEFRLevel

    public init(level: CEFRLevel) {
        self.level = level
    }

    public var body: some View {
        let tint = DS.Colors.forLevel(level)
        Text(level.rawValue)
            .font(DS.FontStyle.micro)
            .foregroundStyle(tint)
            .padding(.horizontal, 7)
            .padding(.vertical, 2.5)
            .background(
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(tint.opacity(0.11))
            )
    }
}

public struct KeyCapBadge: View {
    public let label: String
    public var inverted: Bool = false

    public init(_ label: String, inverted: Bool = false) {
        self.label = label
        self.inverted = inverted
    }

    public var body: some View {
        Text(label)
            .font(DS.FontStyle.kbd)
            .foregroundStyle(inverted ? Color.white.opacity(0.95) : DS.Colors.secondaryText)
            .padding(.horizontal, 6)
            .padding(.vertical, 2.5)
            .background(
                RoundedRectangle(cornerRadius: 5, style: .continuous)
                    .fill(inverted ? Color.white.opacity(0.20) : DS.Colors.subSurface)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 5, style: .continuous)
                    .strokeBorder(inverted ? Color.white.opacity(0.32) : DS.Colors.hairlineStrong, lineWidth: 0.75)
            )
    }
}

public struct SpeakButton: View {
    public let text: String
    public let speech: SpeechService
    public var slow: Bool = false
    public var label: String? = nil

    public init(text: String, speech: SpeechService, slow: Bool = false, label: String? = nil) {
        self.text = text
        self.speech = speech
        self.slow = slow
        self.label = label
    }

    private var isPlayingThis: Bool {
        speech.isSpeaking && speech.activeText == text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    public var body: some View {
        Button {
            if isPlayingThis {
                speech.stop()
            } else {
                speech.speak(text, slow: slow)
            }
        } label: {
            HStack(spacing: 5) {
                Image(systemName: isPlayingThis ? "waveform" : (slow ? "tortoise" : "speaker.wave.2"))
                    .symbolEffect(.variableColor.iterative, isActive: isPlayingThis)
                    .font(.system(size: 12, weight: .medium))
                if let label {
                    Text(label)
                        .font(DS.FontStyle.captionMedium)
                        .lineLimit(1)
                }
            }
            .fixedSize(horizontal: true, vertical: false)
            .foregroundStyle(isPlayingThis ? DS.Colors.accent : DS.Colors.secondaryText)
            .padding(.horizontal, label == nil ? 8 : 10)
            .padding(.vertical, 5)
            .background(
                Capsule(style: .continuous)
                    .fill(isPlayingThis ? DS.Colors.accentSoft : DS.Colors.subSurface)
            )
            .overlay(
                Capsule(style: .continuous)
                    .strokeBorder(isPlayingThis ? DS.Colors.accent.opacity(0.35) : DS.Colors.hairline, lineWidth: 0.75)
            )
        }
        .buttonStyle(.plain)
        .help(slow ? "慢速德语朗读 (0.72×)" : "德语朗读 (de-DE)")
    }
}
