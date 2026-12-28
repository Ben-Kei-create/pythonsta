//
//  AppState.swift
//  pythonsta
//
//  Created by 茂木史明 on 2026/06/05.
//

import SwiftUI
import Combine

enum Screen {
    case splash, welcome, onboarding, home, lesson, result, profile, ranking, collection, shop, settings, review, bookmarks
}

enum CompletedSessionKind {
    case lesson, review, bookmark
}

final class AppState: ObservableObject {
    @Published var currentScreen: Screen = .splash
    @Published var currentResult: LessonResult = .preview
    @Published var currentLesson: Lesson = LessonDataSource.defaultLesson
    @Published private(set) var progress: UserProgress
    @Published private(set) var lastSessionKind: CompletedSessionKind = .lesson

    private(set) var previousScreen: Screen = .home

    private let store = UserProgressStore()
    private var cloudObserver: NSObjectProtocol?

    init() {
        let saved = store.load()
        self.progress = saved
        checkStreakOnLaunch()
        observeCloudChanges()
    }

    // MARK: - Navigation

    func navigate(to screen: Screen) {
        previousScreen = (currentScreen == .lesson) ? .home : currentScreen
        withAnimation(.easeInOut(duration: 0.3)) {
            currentScreen = screen
        }
    }

    func startLesson(_ lesson: Lesson) {
        currentLesson = lesson
        navigate(to: .lesson)
    }

    func startNextLessonIfAvailable() {
        lastSessionKind = .lesson
        let nextOrder = progress.completedLessons
        if let lesson = LessonDataSource.allLessons.first(where: { $0.order == nextOrder }) {
            startLesson(lesson)
        } else {
            navigate(to: .home)
        }
    }

    func navigateAfterWelcome() {
        navigate(to: progress.hasCompletedOnboarding ? .home : .onboarding)
    }

    func completeOnboarding(learningPurpose: String, dailyGoal: Int = 10) {
        progress.learningPurpose = learningPurpose
        progress.dailyGoal = max(5, dailyGoal)
        progress.hasCompletedOnboarding = true
        save()
        navigate(to: .home)
    }

    func updateDailyGoal(_ goal: Int) {
        progress.dailyGoal = max(5, min(goal, 30))
        save()
    }

    func updateDisplayName(_ name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        progress.displayName = trimmed.isEmpty ? "学習者" : String(trimmed.prefix(20))
        save()
    }

    // MARK: - Lesson completion

    func completeLesson(result: LessonResult) {
        progress.totalXP += result.xpEarned
        progress.levelCurrentXP += result.xpEarned
        applyLevelUps()
        progress.gems = max(0, progress.gems + result.gemsEarned)
        progress.completedLessons += 1
        progress.totalLearningSeconds += max(result.elapsedSeconds, 0)
        recordActivity(questionCount: currentLesson.questions.count)

        var celebration: LessonResult.DailyGoalCelebration? = nil
        let today = isoDate(Date())
        if progress.dailyGoal > 0,
           progress.dailyCompletedQuestions >= progress.dailyGoal,
           progress.dailyGoalCelebrationDateString != today {
            progress.dailyGoalCelebrationDateString = today
            let bonusXP = 20
            let bonusGems = 5
            progress.totalXP += bonusXP
            progress.levelCurrentXP += bonusXP
            applyLevelUps()
            progress.gems = max(0, progress.gems + bonusGems)
            celebration = .init(bonusXP: bonusXP, bonusGems: bonusGems)
        }

        let newIDs = AchievementCatalog.newlyUnlocked(progress: progress, result: result)
        for id in newIDs where !progress.unlockedAchievementIDs.contains(id) {
            progress.unlockedAchievementIDs.append(id)
        }

        save()

        let enrichedResult = newIDs
            .compactMap { AchievementCatalog.definition(for: $0) }
            .first
            .map { def in
                result.with(unlockedAchievement: .init(title: def.title, description: def.description))
            } ?? result
        let leveled = enrichedResult.withLevel(
            currentLevel: progress.currentLevel,
            currentXP: progress.levelCurrentXP,
            levelMaxXP: progress.currentLevelMaxXP
        )
        let finalResult = leveled.with(dailyGoalCelebration: celebration)

        AdManager.shared.showInterstitialIfReady(reason: .lessonCompletion)

        lastSessionKind = .lesson
        currentResult = finalResult
        withAnimation(.easeInOut(duration: 0.3)) {
            currentScreen = .result
        }
    }

    func finishReviewSession(result: LessonResult, earnedXP: Int) {
        if earnedXP > 0 {
            progress.totalXP += earnedXP
            progress.levelCurrentXP += earnedXP
            applyLevelUps()
        }
        progress.totalLearningSeconds += max(result.elapsedSeconds, 0)
        save()
        lastSessionKind = .review
        currentResult = result.withLevel(
            currentLevel: progress.currentLevel,
            currentXP: progress.levelCurrentXP,
            levelMaxXP: progress.currentLevelMaxXP
        )
        navigate(to: .result)
    }

    func finishBookmarkSession(result: LessonResult) {
        progress.totalLearningSeconds += max(result.elapsedSeconds, 0)
        save()
        lastSessionKind = .bookmark
        currentResult = result.withLevel(
            currentLevel: progress.currentLevel,
            currentXP: progress.levelCurrentXP,
            levelMaxXP: progress.currentLevelMaxXP
        )
        navigate(to: .result)
    }

    // MARK: - Individual mutations (each saves immediately)

    func addXP(_ amount: Int) {
        progress.totalXP += amount
        progress.levelCurrentXP += amount
        applyLevelUps()
        save()
    }

    func addGems(_ amount: Int) {
        progress.gems = max(0, progress.gems + amount)
        save()
    }

    func addQuestionToReview(_ questionID: Int) {
        guard !progress.reviewQuestionIDs.contains(questionID) else { return }
        progress.reviewQuestionIDs.append(questionID)
        save()
    }

    func startReview() {
        navigate(to: .review)
    }

    func removeQuestionFromReview(_ questionID: Int) {
        guard let index = progress.reviewQuestionIDs.firstIndex(of: questionID) else { return }
        progress.reviewQuestionIDs.remove(at: index)
        save()
    }

    func toggleQuestionBookmark(_ questionID: Int) {
        if let index = progress.bookmarkedQuestionIDs.firstIndex(of: questionID) {
            progress.bookmarkedQuestionIDs.remove(at: index)
        } else {
            progress.bookmarkedQuestionIDs.append(questionID)
        }
        save()
    }

    func isQuestionBookmarked(_ questionID: Int) -> Bool {
        progress.bookmarkedQuestionIDs.contains(questionID)
    }

    func startBookmarkPractice() {
        navigate(to: .bookmarks)
    }

    func unlockAchievement(id: Int) {
        guard !progress.unlockedAchievementIDs.contains(id) else { return }
        progress.unlockedAchievementIDs.append(id)
        save()
    }

    func loseHeart() {
        guard progress.hearts > 0 else { return }
        progress.hearts -= 1
        save()
    }

    func restoreHeart(_ count: Int = 1) {
        progress.hearts = min(5, progress.hearts + max(count, 0))
        save()
    }

    func resetHearts() {
        progress.hearts = 5
        save()
    }

    @discardableResult
    func spendGems(_ amount: Int) -> Bool {
        guard progress.gems >= amount else { return false }
        progress.gems -= amount
        save()
        return true
    }

    func updateStreakIfNeeded() {
        recordActivity(questionCount: 0)
        save()
    }

    // MARK: - Debug utilities

    #if DEBUG
    func resetAllProgress() {
        store.reset()
        progress = .newUser
        currentLesson = LessonDataSource.defaultLesson
        currentResult = .preview
        navigate(to: .welcome)
    }
    #endif

    // MARK: - Computed UserProfile

    var userProfile: UserProfile {
        UserProfile(
            displayName: progress.displayName,
            username: "この端末の学習記録",
            level: progress.currentLevel,
            totalXP: progress.totalXP,
            levelCurrentXP: progress.levelCurrentXP,
            levelMaxXP: progress.currentLevelMaxXP,
            currentStreak: progress.currentStreak,
            gems: progress.gems,
            totalLearningMinutes: progress.totalLearningMinutes,
            completedLessons: progress.completedLessons,
            totalLessons: LessonDataSource.totalLessonCount,
            achievements: AchievementCatalog.profileAchievements(unlockedIDs: progress.unlockedAchievementIDs)
        )
    }

    var nextLesson: Lesson? {
        LessonDataSource.allLessons.first { $0.order == progress.completedLessons }
    }

    // MARK: - Private

    private func observeCloudChanges() {
        cloudObserver = NotificationCenter.default.addObserver(
            forName: NSUbiquitousKeyValueStore.didChangeExternallyNotification,
            object: NSUbiquitousKeyValueStore.default,
            queue: .main
        ) { [weak self] _ in
            guard let self else { return }
            if let remote = self.store.applyRemoteSnapshotIfNewer(than: self.progress) {
                self.progress = remote
            }
        }
    }

    private func checkStreakOnLaunch() {
        guard !progress.lastActiveDateString.isEmpty else { return }
        let today = isoDate(Date())
        guard progress.lastActiveDateString != today else { return }

        var dirty = false

        if progress.dailyCompletedQuestions != 0 {
            progress.dailyCompletedQuestions = 0
            dirty = true
        }

        let yesterday = isoDate(Calendar.current.date(byAdding: .day, value: -1, to: Date())!)
        if progress.lastActiveDateString != yesterday, progress.currentStreak != 0 {
            progress.currentStreak = 0
            dirty = true
        }

        if dirty { save() }
    }

    private func recordActivity(questionCount: Int) {
        let today = isoDate(Date())

        if progress.lastActiveDateString == today {
            progress.dailyCompletedQuestions += questionCount
            return
        }

        let yesterday = isoDate(Calendar.current.date(byAdding: .day, value: -1, to: Date())!)
        if progress.lastActiveDateString == yesterday {
            progress.currentStreak += 1
        } else {
            progress.currentStreak = 1
        }

        progress.lastActiveDateString = today
        progress.dailyCompletedQuestions += questionCount
    }

    private func applyLevelUps() {
        while progress.levelCurrentXP >= progress.currentLevelMaxXP {
            progress.levelCurrentXP -= progress.currentLevelMaxXP
            progress.currentLevel += 1
        }
    }

    private func isoDate(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.locale = Locale(identifier: "en_US_POSIX")
        return f.string(from: date)
    }

    private func save() {
        store.save(progress)
        progress.savedAt = Date().timeIntervalSince1970
    }
}
