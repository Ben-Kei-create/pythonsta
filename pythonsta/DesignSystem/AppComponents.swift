//
//  AppComponents.swift
//  pythonsta
//
//  Created by 茂木史明 on 2026/06/05.
//

import SwiftUI

// MARK: - Layout

enum AppLayout {
    static let readableMaxWidth: CGFloat = 720
}

extension View {
    /// Keeps lesson and dashboard content readable on iPad without stretching.
    func readableWidth(_ maxWidth: CGFloat = AppLayout.readableMaxWidth) -> some View {
        frame(maxWidth: maxWidth)
            .frame(maxWidth: .infinity)
    }
}

// MARK: - PillButton

struct PillButton: View {
    let title: String
    let color: Color
    let textColor: Color
    let action: () -> Void

    init(title: String, color: Color, textColor: Color = .textDark, action: @escaping () -> Void) {
        self.title = title
        self.color = color
        self.textColor = textColor
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(AppFonts.headline)
                .foregroundColor(textColor)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(color)
                .clipShape(Capsule())
        }
    }
}

// MARK: - FloatingCard

struct FloatingCard<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .background(Color.white)
            .cornerRadius(20)
            .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 4)
    }
}

// MARK: - RoundedProgressBar

struct RoundedProgressBar: View {
    let value: Double
    let color: Color
    var height: CGFloat = 8

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(color.opacity(0.15))
                    .frame(height: height)
                Capsule()
                    .fill(color)
                    .frame(width: geo.size.width * min(max(value, 0), 1), height: height)
                    .animation(.easeInOut(duration: 0.35), value: value)
            }
        }
        .frame(height: height)
        .accessibilityValue("\(Int((min(max(value, 0), 1) * 100).rounded()))パーセント")
    }
}

// MARK: - Progress rings

struct ProgressRing: View {
    let value: Double
    var lineWidth: CGFloat = 10
    var tint: Color = .primaryPurple
    var track: Color = Color.primaryPurple.opacity(0.12)
    var label: String? = nil
    var caption: String? = nil
    var labelColor: Color = .textDark
    var captionColor: Color = .textGray

    private var clamped: Double { min(max(value, 0), 1) }

    var body: some View {
        ZStack {
            Circle()
                .stroke(track, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
            Circle()
                .trim(from: 0, to: clamped)
                .stroke(tint, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 0.6), value: clamped)

            VStack(spacing: 2) {
                if let label {
                    Text(label)
                        .font(.system(.headline, design: .rounded).weight(.bold))
                        .foregroundColor(labelColor)
                        .minimumScaleFactor(0.7)
                        .lineLimit(1)
                }
                if let caption {
                    Text(caption)
                        .font(.system(.caption2, design: .rounded).weight(.medium))
                        .foregroundColor(captionColor)
                        .minimumScaleFactor(0.7)
                        .lineLimit(1)
                }
            }
            .padding(lineWidth + 6)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(caption ?? "進捗")
        .accessibilityValue("\(Int((clamped * 100).rounded()))パーセント")
    }
}

// MARK: - Mascot

struct MascotBadge: View {
    var size: CGFloat = 72
    var fill: Color = Color.snakeGreen.opacity(0.14)
    var symbolColor: Color = .snakeGreen

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.28, style: .continuous)
                .fill(fill)
            Image(systemName: "lizard.fill")
                .font(.system(size: size * 0.42, weight: .semibold))
                .foregroundColor(symbolColor)
                .accessibilityHidden(true)
        }
        .frame(width: size, height: size)
        .accessibilityLabel("PythonSta マスコット")
    }
}

struct MascotPlaceholder: View {
    let size: CGFloat

    var body: some View {
        MascotBadge(size: size, fill: Color.white.opacity(0.14), symbolColor: .pythonLime)
    }
}

// MARK: - Achievement glyph

struct AchievementGlyph: View {
    let id: Int
    var earned: Bool = true
    var size: CGFloat = 56

    private var symbol: String {
        switch id {
        case 0: return "chevron.left.forwardslash.chevron.right"
        case 1, 5, 12: return "flame.fill"
        case 2, 9: return "star.fill"
        case 3, 10: return "checkmark.seal.fill"
        case 4: return "shippingbox.fill"
        case 6: return "function"
        case 7: return "arrow.triangle.branch"
        case 8: return "repeat"
        case 11: return "crown.fill"
        case 13: return "target"
        default: return "rosette"
        }
    }

    private var tint: Color {
        earned ? .primaryPurple : Color.textGray.opacity(0.45)
    }

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.28, style: .continuous)
                .fill(earned ? Color.primaryPurple.opacity(0.12) : Color.textGray.opacity(0.08))
            Image(systemName: symbol)
                .font(.system(size: size * 0.38, weight: .semibold))
                .foregroundColor(tint)
            if !earned {
                Image(systemName: "lock.fill")
                    .font(.system(size: size * 0.22, weight: .bold))
                    .foregroundColor(Color.textGray.opacity(0.55))
                    .offset(x: size * 0.28, y: size * 0.28)
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

// MARK: - Empty / completion state

struct EmptyStateCard: View {
    let icon: String
    let title: String
    let message: String
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(Color.primaryPurple.opacity(0.10))
                    .frame(width: 72, height: 72)
                Image(systemName: icon)
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundColor(.primaryPurple)
            }

            Text(title)
                .font(.system(.headline, design: .rounded))
                .foregroundColor(.textDark)
                .multilineTextAlignment(.center)

            Text(message)
                .font(.system(.subheadline, design: .rounded))
                .foregroundColor(.textGray)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

            if let actionTitle, let action {
                Button(action: action) {
                    Text(actionTitle)
                        .font(.system(.subheadline, design: .rounded).weight(.bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .background(Color.primaryPurple)
                        .clipShape(Capsule())
                }
                .padding(.top, 4)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 28)
        .padding(.horizontal, 20)
    }
}

// MARK: - StatChip

struct StatChip: View {
    let icon: String
    let value: String
    let color: Color

    var body: some View {
        HStack(spacing: 4) {
            Text(icon)
                .font(.system(size: 14))
            Text(value)
                .font(AppFonts.caption)
                .foregroundColor(.textDark)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(color.opacity(0.15))
        .clipShape(Capsule())
    }
}

// MARK: - RewardChip

struct RewardChip: View {
    let icon: String
    let label: String
    let color: Color

    var body: some View {
        HStack(spacing: 6) {
            Text(icon)
                .font(.system(size: 18))
            Text(label)
                .font(AppFonts.headline)
                .foregroundColor(color)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(color.opacity(0.12))
        .cornerRadius(12)
    }
}

// MARK: - AppTabBar

struct AppTabBar: View {
    let selectedIndex: Int
    let onSelect: (Int) -> Void

    private let tabs: [(icon: String, label: String)] = [
        ("house.fill",  "ホーム"),
        ("chart.bar.fill", "記録"),
        ("bag.fill",    "コレクション"),
        ("person.fill", "プロフィール"),
    ]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(tabs.enumerated()), id: \.offset) { index, tab in
                Button {
                    AppHaptics.select()
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        onSelect(index)
                    }
                } label: {
                    VStack(spacing: 4) {
                        ZStack {
                            if selectedIndex == index {
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.primaryPurple.opacity(0.12))
                                    .frame(width: 44, height: 34)
                            }
                            Image(systemName: tab.icon)
                                .font(.system(size: 20))
                                .foregroundColor(
                                    selectedIndex == index ? .primaryPurple : .textGray.opacity(0.5)
                                )
                        }
                        Text(tab.label)
                            .font(.system(size: 10, weight: .medium, design: .rounded))
                            .foregroundColor(
                                selectedIndex == index ? .primaryPurple : .textGray.opacity(0.5)
                            )
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .frame(maxWidth: .infinity)
                }
                .accessibilityLabel(tab.label)
                .accessibilityAddTraits(selectedIndex == index ? .isSelected : [])
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 28)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.10), radius: 20, x: 0, y: 8)
        )
    }
}

enum AppLinks {
    static let support = URL(string: "https://www.givetex.org/apps/pythonsta/support/")!
    static let privacy = URL(string: "https://www.givetex.org/apps/pythonsta/privacy/")!
    static let home    = URL(string: "https://www.givetex.org/apps/pythonsta/")!

    static let trademarkNotice =
        "PythonSta は独立した教育アプリです。Python Software Foundation とは関係ありません。Python は Python Software Foundation の商標です。"
}
