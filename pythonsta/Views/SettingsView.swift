//
//  SettingsView.swift
//  pythonsta
//
//  Real settings only: display name, daily goal, support, privacy, about.
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.openURL) private var openURL

    @State private var showResetAlert = false
    @State private var draftName: String = ""
    @State private var draftGoal: Int = 10

    private let goalChoices = [5, 10, 15, 20]

    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    SettingsHeader(onBack: { appState.navigate(to: appState.previousScreen) })
                        .padding(.horizontal, 20)
                        .padding(.top, 16)

                    SettingsSectionLabel(title: "アカウント")
                        .padding(.horizontal, 20)

                    FloatingCard {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("表示名")
                                .font(.system(size: 13, weight: .semibold, design: .rounded))
                                .foregroundColor(.textGray)
                            TextField("学習者", text: $draftName)
                                .font(.system(size: 16, weight: .semibold, design: .rounded))
                                .textInputAutocapitalization(.never)
                                .padding(12)
                                .background(Color.appBackground)
                                .cornerRadius(12)
                            Button("表示名を保存") {
                                appState.updateDisplayName(draftName)
                                draftName = appState.progress.displayName
                                AppHaptics.success()
                            }
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(.primaryPurple)
                        }
                        .padding(16)
                    }
                    .padding(.horizontal, 20)

                    SettingsSectionLabel(title: "学習設定")
                        .padding(.horizontal, 20)

                    FloatingCard {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("1日の目標")
                                .font(.system(size: 13, weight: .semibold, design: .rounded))
                                .foregroundColor(.textGray)
                            HStack(spacing: 8) {
                                ForEach(goalChoices, id: \.self) { goal in
                                    Button {
                                        draftGoal = goal
                                        appState.updateDailyGoal(goal)
                                        AppHaptics.select()
                                    } label: {
                                        Text("\(goal)問")
                                            .font(.system(size: 14, weight: .bold, design: .rounded))
                                            .foregroundColor(draftGoal == goal ? .white : .textDark)
                                            .frame(maxWidth: .infinity)
                                            .frame(height: 40)
                                            .background(draftGoal == goal ? Color.primaryPurple : Color.appBackground)
                                            .clipShape(Capsule())
                                    }
                                }
                            }
                            Text("目標は目安です。達成後も学習を続けられます。")
                                .font(.system(size: 12, weight: .regular, design: .rounded))
                                .foregroundColor(.textGray)
                        }
                        .padding(16)
                    }
                    .padding(.horizontal, 20)

                    #if DEBUG
                    SettingsSectionLabel(title: "開発者")
                        .padding(.horizontal, 20)

                    FloatingCard {
                        SettingsDestructiveRow(
                            icon: "arrow.counterclockwise.circle.fill",
                            label: "進捗をリセット",
                            action: { showResetAlert = true }
                        )
                    }
                    .padding(.horizontal, 20)
                    #endif

                    SettingsSectionLabel(title: "サポート")
                        .padding(.horizontal, 20)

                    FloatingCard {
                        VStack(spacing: 0) {
                            SettingsActionRow(
                                icon: "questionmark.circle.fill",
                                iconColor: .primaryPurple,
                                label: "サポート",
                                action: { openURL(AppLinks.support) }
                            )
                            SettingsDivider()
                            SettingsActionRow(
                                icon: "hand.raised.fill",
                                iconColor: .textGray,
                                label: "プライバシーポリシー",
                                action: { openURL(AppLinks.privacy) }
                            )
                            SettingsDivider()
                            SettingsActionRow(
                                icon: "info.circle.fill",
                                iconColor: .snakeGreen,
                                label: "アプリについて",
                                action: { openURL(AppLinks.home) }
                            )
                        }
                    }
                    .padding(.horizontal, 20)

                    Text(AppLinks.trademarkNotice)
                        .font(.system(size: 11, weight: .regular, design: .rounded))
                        .foregroundColor(.textGray)
                        .multilineTextAlignment(.leading)
                        .padding(.horizontal, 24)

                    Text("学習記録は端末内に保存され、同じ Apple ID の iCloud キーバリュー領域へ同期されることがあります。開発者のサーバーへは送信しません。")
                        .font(.system(size: 11, weight: .regular, design: .rounded))
                        .foregroundColor(.textGray)
                        .padding(.horizontal, 24)

                    Spacer().frame(height: 40)
                }
                .readableWidth()
            }
        }
        .onAppear {
            draftName = appState.progress.displayName
            draftGoal = appState.progress.dailyGoal
        }
        #if DEBUG
        .alert("進捗をリセット", isPresented: $showResetAlert) {
            Button("リセット", role: .destructive) {
                appState.resetAllProgress()
            }
            Button("キャンセル", role: .cancel) { }
        } message: {
            Text("すべての学習データ、XP、ジェム、連続記録が削除されます。この操作は取り消せません。")
        }
        #endif
    }
}

private struct SettingsHeader: View {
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

            Text("設定")
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundColor(.textDark)

            Spacer()
        }
    }
}

private struct SettingsSectionLabel: View {
    let title: String

    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundColor(.textGray)
            Spacer()
        }
    }
}

private struct SettingsDivider: View {
    var body: some View {
        Rectangle()
            .fill(Color.appBackground)
            .frame(height: 1)
            .padding(.horizontal, 16)
    }
}

private struct SettingsActionRow: View {
    let icon: String
    let iconColor: Color
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                SettingsIcon(name: icon, color: iconColor)
                Text(label)
                    .font(.system(size: 15, weight: .regular, design: .rounded))
                    .foregroundColor(.textDark)
                Spacer(minLength: 8)
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(Color.textGray.opacity(0.45))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

private struct SettingsDestructiveRow: View {
    let icon: String
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                SettingsIcon(name: icon, color: .errorRed)
                Text(label)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundColor(.errorRed)
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

private struct SettingsIcon: View {
    let name: String
    let color: Color

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(color.opacity(0.12))
                .frame(width: 34, height: 34)
            Image(systemName: name)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(color)
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(AppState())
}
