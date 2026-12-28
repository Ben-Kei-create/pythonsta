//
//  HomeView.swift
//  pythonsta
//
//  Created by 茂木史明 on 2026/06/05.
//

import SwiftUI

// MARK: - Data models

private struct LessonNode: Identifiable {
    let id: Int
    let label: String
    let sublabel: String
    let state: NodeState
}

private enum NodeState {
    case completed, current, locked
    case perfect
}

private struct LessonSection: Identifiable {
    let id: Int
    let title: String
    let nodes: [LessonNode]
}

// MARK: - HomeView

struct HomeView: View {
    @EnvironmentObject var appState: AppState
    @State private var selectedTab: Int = 0

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.appBackground.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    HomeHeader(displayName: appState.progress.displayName)
                        .padding(.horizontal, 20)
                        .padding(.top, 16)

                    DailyProgressCard(progress: appState.progress)
                        .padding(.horizontal, 20)

                    ReviewQueueCard(
                        reviewCount: appState.progress.reviewQuestionIDs.count,
                        onStartReview: { appState.startReview() }
                    )
                    .padding(.horizontal, 20)

                    BookmarkedQuestionsCard(
                        bookmarkCount: appState.progress.bookmarkedQuestionIDs.count,
                        onViewBookmarks: { appState.startBookmarkPractice() }
                    )
                    .padding(.horizontal, 20)

                    if appState.progress.completedLessons >= LessonDataSource.totalLessonCount {
                        CourseCompletionCard(
                            reviewCount: appState.progress.reviewQuestionIDs.count,
                            onReview: { appState.startReview() }
                        )
                        .padding(.horizontal, 20)
                    }

                    ForEach(LessonDataSource.courses) { course in
                        LearningPathSection(
                            course: course,
                            completedCount: appState.progress.completedLessons,
                            onStartLesson: { lesson in appState.startLesson(lesson) }
                        )
                        .padding(.horizontal, 20)
                    }

                    AchievementsSection(
                        achievements: AchievementCatalog.profileAchievements(
                            unlockedIDs: appState.progress.unlockedAchievementIDs
                        )
                    )

                    Spacer().frame(height: 100)
                }
                .readableWidth()
            }

            AppTabBar(selectedIndex: selectedTab) { index in
                switch index {
                case 1: appState.navigate(to: .ranking)
                case 2: appState.navigate(to: .collection)
                case 3: appState.navigate(to: .profile)
                default: selectedTab = index
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 28)
            .readableWidth()
        }
    }
}

// MARK: - Header

private struct HomeHeader: View {
    let displayName: String

    var body: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 2) {
                Text("おかえり、\(displayName)さん")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(.textDark)
                    .minimumScaleFactor(0.8)
                    .lineLimit(1)
                Text("今日も学ぼう！")
                    .font(.system(size: 14, weight: .regular, design: .rounded))
                    .foregroundColor(.textGray)
            }

            Spacer()

            MascotBadge(size: 56)
        }
    }
}

// MARK: - Daily Progress Card

private struct DailyProgressCard: View {
    let progress: UserProgress

    private var dailyGoal: Int { max(progress.dailyGoal, 1) }

    private var dailyFraction: Double {
        min(Double(progress.dailyCompletedQuestions) / Double(dailyGoal), 1.0)
    }

    private var courseFraction: Double {
        let total = max(LessonDataSource.totalLessonCount, 1)
        return min(Double(progress.completedLessons) / Double(total), 1.0)
    }

    var body: some View {
        FloatingCard {
            VStack(alignment: .leading, spacing: 18) {
                Text("今日の進捗")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundColor(.textGray)

                HStack(spacing: 16) {
                    ProgressRing(
                        value: dailyFraction,
                        lineWidth: 11,
                        tint: .primaryPurple,
                        label: "\(progress.dailyCompletedQuestions)",
                        caption: "/ \(dailyGoal)問"
                    )
                    .frame(width: 108, height: 108)

                    VStack(alignment: .leading, spacing: 12) {
                        RingStatRow(
                            icon: "flame.fill",
                            tint: Color(hex: "#FF8C42"),
                            title: "連続学習",
                            value: "\(progress.currentStreak)日",
                            fraction: min(Double(progress.currentStreak) / 7.0, 1.0)
                        )
                        RingStatRow(
                            icon: "flag.checkered",
                            tint: .snakeGreen,
                            title: "コース進捗",
                            value: "\(progress.completedLessons)/\(LessonDataSource.totalLessonCount)",
                            fraction: courseFraction
                        )
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                RoundedProgressBar(value: dailyFraction, color: .primaryPurple, height: 10)

                HStack(spacing: 0) {
                    StatItem(icon: "🔥", value: "\(progress.currentStreak)日", label: "連続")
                    Divider().frame(height: 32)
                    StatItem(icon: "⭐", value: "\(progress.totalXP)",         label: "XP")
                    Divider().frame(height: 32)
                    StatItem(icon: "💎", value: "\(progress.gems)",            label: "ジェム")
                }
                .padding(.top, 4)
            }
            .padding(20)
        }
    }
}

private struct RingStatRow: View {
    let icon: String
    let tint: Color
    let title: String
    let value: String
    let fraction: Double

    var body: some View {
        HStack(spacing: 10) {
            ProgressRing(value: fraction, lineWidth: 5, tint: tint, track: tint.opacity(0.15))
                .frame(width: 36, height: 36)
            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundColor(.textGray)
                Text(value)
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(.textDark)
            }
            Spacer(minLength: 0)
            Image(systemName: icon)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(tint)
        }
    }
}

private struct StatItem: View {
    let icon: String
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 2) {
            HStack(spacing: 4) {
                Text(icon).font(.system(size: 16))
                Text(value)
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .foregroundColor(.textDark)
            }
            Text(label)
                .font(.system(size: 11, weight: .regular, design: .rounded))
                .foregroundColor(.textGray)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Review Queue

private struct ReviewQueueCard: View {
    let reviewCount: Int
    let onStartReview: () -> Void

    var body: some View {
        FloatingCard {
            VStack(alignment: .leading, spacing: 14) {
                Text("今日の復習")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundColor(.textGray)

                if reviewCount > 0 {
                    HStack(alignment: .center, spacing: 16) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("復習が必要な問題があります")
                                .font(.system(size: 15, weight: .bold, design: .rounded))
                                .foregroundColor(.textDark)
                            Text("\(reviewCount)問")
                                .font(.system(size: 22, weight: .bold, design: .rounded))
                                .foregroundColor(.primaryPurple)
                        }

                        Spacer()

                        Button(action: onStartReview) {
                            Text("復習する")
                                .font(.system(size: 14, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                                .padding(.horizontal, 20)
                                .padding(.vertical, 12)
                                .background(Color.primaryPurple)
                                .clipShape(Capsule())
                        }
                    }
                } else {
                    EmptyStateCard(
                        icon: "checkmark.circle",
                        title: "復習はありません",
                        message: "間違えた問題はここに集まります。いまは新しいレッスンに進みましょう。"
                    )
                }
            }
            .padding(reviewCount > 0 ? 20 : 8)
        }
    }
}

// MARK: - Bookmarked Questions

private struct BookmarkedQuestionsCard: View {
    let bookmarkCount: Int
    let onViewBookmarks: () -> Void

    var body: some View {
        FloatingCard {
            VStack(alignment: .leading, spacing: 14) {
                Text("保存した問題")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundColor(.textGray)

                if bookmarkCount > 0 {
                    HStack(alignment: .center, spacing: 16) {
                        Text("\(bookmarkCount)問")
                            .font(.system(size: 22, weight: .bold, design: .rounded))
                            .foregroundColor(.primaryPurple)

                        Spacer()

                        Button(action: onViewBookmarks) {
                            Text("見る")
                                .font(.system(size: 14, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                                .padding(.horizontal, 20)
                                .padding(.vertical, 12)
                                .background(Color.primaryPurple)
                                .clipShape(Capsule())
                        }
                    }
                } else {
                    EmptyStateCard(
                        icon: "bookmark",
                        title: "保存した問題はありません",
                        message: "レッスン中のブックマークから、あとで見返したい問題を残せます。"
                    )
                }
            }
            .padding(bookmarkCount > 0 ? 20 : 8)
        }
    }
}

private struct CourseCompletionCard: View {
    let reviewCount: Int
    let onReview: () -> Void

    var body: some View {
        FloatingCard {
            EmptyStateCard(
                icon: "flag.checkered",
                title: "公開中のレッスンをすべて完了しました",
                message: "復習と保存した問題で定着させましょう。新しいコースは今後追加されます。",
                actionTitle: reviewCount > 0 ? "復習する" : nil,
                action: reviewCount > 0 ? onReview : nil
            )
        }
    }
}

// MARK: - Learning Path

private struct LearningPathSection: View {
    let course: Course
    let completedCount: Int
    let onStartLesson: (Lesson) -> Void

    private let offsets: [CGFloat] = [-44, 0, 44, 0, -44, 0, 44, 0, -44, 0]

    private var sections: [LessonSection] {
        var categoryOrder: [String] = []
        var categoryMap: [String: [Lesson]] = [:]
        for lesson in course.lessons {
            if categoryMap[lesson.category] == nil {
                categoryOrder.append(lesson.category)
                categoryMap[lesson.category] = []
            }
            categoryMap[lesson.category]!.append(lesson)
        }
        return categoryOrder.enumerated().map { sectionIndex, category in
            let lessons = categoryMap[category] ?? []
            let nodes = lessons.map { lesson in
                LessonNode(
                    id: lesson.id,
                    label: lesson.shortLabel,
                    sublabel: lesson.subtitle,
                    state: nodeState(for: lesson.order)
                )
            }
            return LessonSection(id: sectionIndex, title: category, nodes: nodes)
        }
    }

    private func nodeState(for order: Int) -> NodeState {
        if order < completedCount { return .completed }
        if order == completedCount { return .current }
        return .locked
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(course.title)
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundColor(.textDark)
                    Text(course.subtitle)
                        .font(.system(size: 12, weight: .regular, design: .rounded))
                        .foregroundColor(.textGray)
                }
                Spacer()
            }
            .padding(.bottom, 16)

            ForEach(Array(sections.enumerated()), id: \.offset) { sIndex, section in
                SectionLabel(title: section.title)
                    .padding(.bottom, 20)

                ForEach(Array(section.nodes.enumerated()), id: \.element.id) { nIndex, node in
                    let globalIndex = sections.prefix(sIndex).flatMap { $0.nodes }.count + nIndex
                    let xOffset = offsets[min(globalIndex, offsets.count - 1)]
                    let isLast = (nIndex == section.nodes.count - 1) && (sIndex == sections.count - 1)

                    VStack(spacing: 0) {
                        LessonNodeView(node: node, onTap: {
                            if node.state == .current {
                                if let lesson = course.lessons.first(where: { $0.id == node.id }) {
                                    onStartLesson(lesson)
                                }
                            }
                        })
                        .offset(x: xOffset)

                        if !isLast {
                            ConnectorLine(
                                fromOffset: xOffset,
                                toOffset: offsets[min(globalIndex + 1, offsets.count - 1)]
                            )
                        }
                    }
                }

                if sIndex < sections.count - 1 {
                    Spacer().frame(height: 8)
                }
            }
        }
    }
}

private struct SectionLabel: View {
    let title: String

    var body: some View {
        HStack {
            Spacer()
            Text(title)
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .foregroundColor(.primaryPurple)
                .padding(.horizontal, 14)
                .padding(.vertical, 6)
                .background(Color.primaryPurple.opacity(0.1))
                .clipShape(Capsule())
            Spacer()
        }
    }
}

private struct ConnectorLine: View {
    let fromOffset: CGFloat
    let toOffset: CGFloat

    var body: some View {
        GeometryReader { geo in
            let midX = geo.size.width / 2
            let startX = midX + fromOffset
            let endX   = midX + toOffset
            let height = geo.size.height

            Path { path in
                path.move(to: CGPoint(x: startX, y: 0))
                path.addCurve(
                    to: CGPoint(x: endX, y: height),
                    control1: CGPoint(x: startX, y: height * 0.5),
                    control2: CGPoint(x: endX,   y: height * 0.5)
                )
            }
            .stroke(
                Color.primaryPurple.opacity(0.2),
                style: StrokeStyle(lineWidth: 3, lineCap: .round, dash: [6, 5])
            )
        }
        .frame(height: 48)
    }
}

private struct LessonNodeView: View {
    let node: LessonNode
    let onTap: () -> Void

    @State private var pulsing = false
    @State private var pressed = false

    private let size: CGFloat = 80

    var body: some View {
        Button(action: onTap) {
            ZStack {
                if node.state == .current {
                    Circle()
                        .fill(Color.primaryPurple.opacity(pulsing ? 0.18 : 0.06))
                        .frame(width: size + 24, height: size + 24)
                        .animation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true), value: pulsing)
                }

                if node.state == .perfect {
                    Circle()
                        .strokeBorder(Color.warmYellow, lineWidth: 3)
                        .frame(width: size + 8, height: size + 8)
                }

                Circle()
                    .fill(nodeBackground)
                    .frame(width: size, height: size)
                    .shadow(color: nodeShadowColor.opacity(0.3), radius: node.state == .current ? 12 : 6, x: 0, y: 4)

                nodeIcon
            }
        }
        .scaleEffect(pressed ? 0.93 : 1.0)
        .animation(.spring(response: 0.25, dampingFraction: 0.6), value: pressed)
        .buttonStyle(PlainButtonStyle())
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in pressed = true }
                .onEnded   { _ in pressed = false }
        )
        .onAppear {
            if node.state == .current { pulsing = true }
        }
        .disabled(node.state == .locked)
        .accessibilityLabel(accessibilityText)
    }

    private var accessibilityText: String {
        switch node.state {
        case .completed, .perfect: return "\(node.label)、完了"
        case .current: return "\(node.label)、いま挑戦できるレッスン"
        case .locked: return "\(node.label)、ロック中"
        }
    }

    private var nodeBackground: Color {
        switch node.state {
        case .completed: return .successGreen
        case .perfect:   return Color(hex: "#FFB800")
        case .current:   return .primaryPurple
        case .locked:    return Color(hex: "#E4E7EF")
        }
    }

    private var nodeShadowColor: Color {
        switch node.state {
        case .completed: return .successGreen
        case .perfect:   return .warmYellow
        case .current:   return .primaryPurple
        case .locked:    return .clear
        }
    }

    @ViewBuilder
    private var nodeIcon: some View {
        VStack(spacing: 2) {
            switch node.state {
            case .completed:
                Image(systemName: "checkmark")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
            case .perfect:
                Image(systemName: "checkmark")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
            case .current:
                Text(node.label)
                    .font(.system(size: 14, weight: .bold, design: .monospaced))
                    .foregroundColor(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .padding(.horizontal, 6)
            case .locked:
                Image(systemName: "lock.fill")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(Color.textGray.opacity(0.5))
            }

            if node.state == .current {
                Text(node.sublabel)
                    .font(.system(size: 9, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.8))
            }
        }
    }
}

// MARK: - Achievements

private struct AchievementsSection: View {
    let achievements: [ProfileAchievement]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("実績")
                .font(.system(size: 17, weight: .bold, design: .rounded))
                .foregroundColor(.textDark)
                .padding(.horizontal, 20)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    Spacer().frame(width: 8)
                    ForEach(achievements) { achievement in
                        AchievementCard(achievement: achievement)
                    }
                    Spacer().frame(width: 8)
                }
            }
        }
    }
}

private struct AchievementCard: View {
    let achievement: ProfileAchievement

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            AchievementGlyph(id: achievement.id, earned: achievement.isEarned, size: 56)
                .frame(maxWidth: .infinity)

            Text(achievement.title)
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundColor(achievement.isEarned ? .textDark : .textGray)

            Text(achievement.subtitle)
                .font(.system(size: 11, weight: .regular, design: .rounded))
                .foregroundColor(.textGray)
                .lineLimit(2)
        }
        .padding(14)
        .frame(width: 130)
        .background(Color.white)
        .cornerRadius(18)
        .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 4)
        .opacity(achievement.isEarned ? 1 : 0.6)
    }
}

#Preview {
    HomeView()
        .environmentObject(AppState())
}
