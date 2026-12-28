//
//  ShopView.swift
//  pythonsta
//
//  LOCAL PURCHASES (gem-spending only; no StoreKit / IAP):
//    • Heart Restore  — 30 gems  → restoreHeart(1),  max 5
//    • Full Refill    — 120 gems → resetHearts(),     sets to 5
//

import SwiftUI

struct ShopView: View {
    @EnvironmentObject var appState: AppState

    private var gems: Int   { appState.progress.gems }
    private var hearts: Int { appState.progress.hearts }

    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    ShopHeader(onBack: { appState.navigate(to: appState.previousScreen) })
                        .padding(.horizontal, 20)
                        .padding(.top, 16)

                    GemBalanceCard(gems: gems, hearts: hearts)
                        .padding(.horizontal, 20)

                    ShopSectionLabel(title: "ハート回復", icon: "heart.fill", color: .errorRed)
                        .padding(.horizontal, 20)

                    HeartRestoreCard(
                        hearts: hearts,
                        gems: gems,
                        onBuy: {
                            if appState.spendGems(30) {
                                appState.restoreHeart()
                                AppHaptics.success()
                            }
                        }
                    )
                    .padding(.horizontal, 20)

                    FullHeartRefillCard(
                        hearts: hearts,
                        gems: gems,
                        onBuy: {
                            if appState.spendGems(120) {
                                appState.resetHearts()
                                AppHaptics.success()
                            }
                        }
                    )
                    .padding(.horizontal, 20)

                    FloatingCard {
                        EmptyStateCard(
                            icon: "diamond",
                            title: "ジェムはレッスンで貯まります",
                            message: "問題に正解するとジェムが増えます。ハート回復以外の課金アイテムはありません。"
                        )
                    }
                    .padding(.horizontal, 20)

                    Spacer().frame(height: 40)
                }
                .readableWidth()
            }
        }
    }
}

private struct ShopHeader: View {
    let onBack: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            Button(action: onBack) {
                ZStack {
                    Circle()
                        .fill(Color.white)
                        .frame(width: 40, height: 40)
                        .shadow(color: .black.opacity(0.06), radius: 6, x: 0, y: 2)
                    Image(systemName: "chevron.left")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.textDark)
                }
            }

            Text("ジェムショップ")
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundColor(.textDark)

            Spacer()
        }
    }
}

private struct GemBalanceCard: View {
    let gems: Int
    let hearts: Int

    var body: some View {
        FloatingCard {
            HStack(spacing: 0) {
                VStack(spacing: 4) {
                    HStack(spacing: 6) {
                        Text("💎")
                            .font(.system(size: 28))
                        Text("\(gems)")
                            .font(.system(size: 36, weight: .bold, design: .rounded))
                            .foregroundColor(.textDark)
                    }
                    Text("現在のジェム")
                        .font(.system(size: 11, weight: .regular, design: .rounded))
                        .foregroundColor(.textGray)
                }
                .frame(maxWidth: .infinity)

                Rectangle()
                    .fill(Color.appBackground)
                    .frame(width: 1, height: 52)

                VStack(spacing: 6) {
                    HStack(spacing: 3) {
                        ForEach(0..<5, id: \.self) { i in
                            Image(systemName: i < hearts ? "heart.fill" : "heart")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundColor(i < hearts ? .errorRed : Color.textGray.opacity(0.25))
                        }
                    }
                    Text("ハート \(hearts) / 5")
                        .font(.system(size: 11, weight: .regular, design: .rounded))
                        .foregroundColor(.textGray)
                }
                .frame(maxWidth: .infinity)
            }
            .padding(.vertical, 22)
        }
    }
}

private struct ShopSectionLabel: View {
    let title: String
    let icon: String
    let color: Color

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(color)
            Text(title)
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundColor(.textDark)
            Spacer()
        }
    }
}

private struct HeartRestoreCard: View {
    let hearts: Int
    let gems: Int
    let onBuy: () -> Void

    private var heartsAreFull: Bool { hearts >= 5 }
    private var canAfford: Bool     { gems >= 30 }
    private var isEnabled: Bool     { !heartsAreFull && canAfford }

    var body: some View {
        FloatingCard {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color.errorRed.opacity(isEnabled ? 0.10 : 0.05))
                        .frame(width: 56, height: 56)
                    Image(systemName: "heart.fill")
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundColor(isEnabled ? .errorRed : .textGray.opacity(0.35))
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("ハートを1つ回復")
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundColor(isEnabled ? .textDark : .textGray)
                    Text(heartsAreFull ? "ハートは満タンです" : "ハートを1つ追加 (最大5)")
                        .font(.system(size: 12, weight: .regular, design: .rounded))
                        .foregroundColor(.textGray)
                        .lineLimit(1)
                }

                Spacer(minLength: 8)

                PurchaseButton(cost: "30", isEnabled: isEnabled, onTap: onBuy)
            }
            .padding(16)
        }
    }
}

private struct FullHeartRefillCard: View {
    let hearts: Int
    let gems: Int
    let onBuy: () -> Void

    private var heartsAreFull: Bool { hearts >= 5 }
    private var canAfford: Bool     { gems >= 120 }
    private var isEnabled: Bool     { !heartsAreFull && canAfford }

    var body: some View {
        FloatingCard {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color.errorRed.opacity(isEnabled ? 0.10 : 0.05))
                        .frame(width: 56, height: 56)
                    Image(systemName: "heart.circle.fill")
                        .font(.system(size: 28, weight: .semibold))
                        .foregroundColor(isEnabled ? .errorRed : .textGray.opacity(0.35))
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("ハートを全回復")
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundColor(isEnabled ? .textDark : .textGray)
                    Text(heartsAreFull ? "ハートは満タンです" : "ハートを5つ全て回復")
                        .font(.system(size: 12, weight: .regular, design: .rounded))
                        .foregroundColor(.textGray)
                        .lineLimit(1)
                }

                Spacer(minLength: 8)

                PurchaseButton(cost: "120", isEnabled: isEnabled, onTap: onBuy)
            }
            .padding(16)
        }
    }
}

private struct PurchaseButton: View {
    let cost: String
    let isEnabled: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 4) {
                Text("💎")
                    .font(.system(size: 13))
                Text(cost)
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundColor(isEnabled ? .textDark : .textGray)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(isEnabled ? Color.pythonLime : Color(hex: "#E4E7EF"))
            .clipShape(Capsule())
        }
        .disabled(!isEnabled)
    }
}

#Preview {
    ShopView()
        .environmentObject(AppState())
}
