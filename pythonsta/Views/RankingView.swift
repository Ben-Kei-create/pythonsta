//
//  RankingView.swift
//  pythonsta
//
//  Personal learning record. Online leaderboards are not offered in 1.0,
//  so this screen shows the signed-in device's real progress only.
//

import SwiftUI

struct RankingView: View {
    @EnvironmentObject var appState: AppState

    private var progress: UserProgress { appState.progress }

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.appBackground.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    RankingHeaderView()
                        .padding(.horizontal, 20)
                        .padding(.top, 16)

                    PersonalSummaryCard(progress: progress)
                        .padding(.horizontal, 20)

                    RecordStatsGrid(progress: progress)
                        .padding(.horizontal, 20)

                    FloatingCard {
                        EmptyStateCard(
                            icon: "person.2",
                            title: "オンラインランキングはありません",
                            message: "PythonSta 1.0 では、この端末の学習記録だけを表示します。連続日数と今日の目標を伸ばしていきましょう。"
                        )
                    }
                    .padding(.horizontal, 20)

                    Spacer().frame(height: 100)
                }
                .readableWidth()
            }

            AppTabBar(selectedIndex: 1) { index in
                switch index {
                case 0: appState.navigate(to: .home)
                case 2: appState.navigate(to: .collection)
                case 3: appState.navigate(to: .profile)
                default: break
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 28)
            .readableWidth()
        }
    }
}

private struct RankingHeaderView: View {
    var body: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 2) {
                Text("学習記録")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(.textDark)
                Text("この端末の進捗")
                    .font(.system(size: 13, weight: .regular, design: .rounded))
                    .foregroundColor(.textGray)
            }
            Spacer()
            Image(systemName: "chart.bar.fill")
                .font(.system(size: 18))
                .foregroundColor(.textGray)
                .frame(width: 40, height: 40)
                .background(Color.white)
                .cornerRadius(12)
                .shadow(color: .black.opacity(0.05), radius: 6, x: 0, y: 2)
        }
    }
}

private struct PersonalSummaryCard: View {
    let progress: UserProgress

    private var dailyFraction: Double {
        min(Double(progress.dailyCompletedQuestions) / Double(max(progress.dailyGoal, 1)), 1.0)
    }

    var body: some View {
        FloatingCard {
            HStack(spacing: 18) {
                ProgressRing(
                    value: dailyFraction,
                    lineWidth: 10,
                    tint: .primaryPurple,
                    label: "\(progress.dailyCompletedQuestions)",
                    caption: "今日"
                )
                .frame(width: 96, height: 96)

                VStack(alignment: .leading, spacing: 8) {
                    Text(progress.displayName)
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundColor(.textDark)
                    Text("連続 \(progress.currentStreak)日 · Lv.\(progress.currentLevel)")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundColor(.textGray)
                    Text("累計 \(progress.totalXP) XP")
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundColor(.primaryPurple)
                }
                Spacer(minLength: 0)
            }
            .padding(18)
        }
    }
}

private struct RecordStatsGrid: View {
    let progress: UserProgress

    var body: some View {
        FloatingCard {
            VStack(spacing: 0) {
                HStack(spacing: 0) {
                    RecordStatCell(value: "\(progress.completedLessons)", label: "完了レッスン", color: .primaryPurple)
                    dividerV
                    RecordStatCell(value: "\(progress.currentStreak)日", label: "連続学習", color: Color(hex: "#FF8C42"))
                }
                Rectangle().fill(Color.appBackground).frame(height: 1).padding(.horizontal, 20)
                HStack(spacing: 0) {
                    RecordStatCell(value: "\(progress.gems)", label: "ジェム", color: .appTeal)
                    dividerV
                    RecordStatCell(value: "\(progress.totalLearningMinutes)分", label: "学習時間", color: .snakeGreen)
                }
            }
        }
    }

    private var dividerV: some View {
        Rectangle().fill(Color.appBackground).frame(width: 1).padding(.vertical, 14)
    }
}

private struct RecordStatCell: View {
    let value: String
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundColor(color)
                .minimumScaleFactor(0.75)
                .lineLimit(1)
            Text(label)
                .font(.system(size: 11, weight: .regular, design: .rounded))
                .foregroundColor(.textGray)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
    }
}

#Preview {
    RankingView()
        .environmentObject(AppState())
}
