//
//  UserProgress.swift
//  pythonsta
//
//  Created by 茂木史明 on 2026/06/05.
//

import Foundation

// Plain value type holding all persisted user progress.
// Owned by AppState; read/written by UserProgressStore.
struct UserProgress: Codable, Equatable {
    var totalXP: Int = 0
    var gems: Int = 0
    var currentStreak: Int = 0
    var completedLessons: Int = 0
    var currentLevel: Int = 1
    var levelCurrentXP: Int = 0
    var unlockedAchievementIDs: [Int] = []
    var dailyCompletedQuestions: Int = 0
    var lastActiveDateString: String = ""
    var hearts: Int = 5
    var dailyGoal: Int = 10
    var hasCompletedOnboarding: Bool = false
    var learningPurpose: String = ""
    var dailyGoalCelebrationDateString: String = ""
    var reviewQuestionIDs: [Int] = []
    var bookmarkedQuestionIDs: [Int] = []
    var displayName: String = "学習者"
    var totalLearningSeconds: Int = 0
    var savedAt: TimeInterval = 0

    static func levelMaxXP(for level: Int) -> Int { max(level, 1) * 100 }

    var currentLevelMaxXP: Int { UserProgress.levelMaxXP(for: currentLevel) }

    var levelProgressFraction: Double {
        Double(levelCurrentXP) / Double(max(currentLevelMaxXP, 1))
    }

    var xpToNextLevel: Int { max(currentLevelMaxXP - levelCurrentXP, 0) }

    var totalLearningMinutes: Int { totalLearningSeconds / 60 }

    static let newUser = UserProgress()

    enum CodingKeys: String, CodingKey {
        case totalXP, gems, currentStreak, completedLessons, currentLevel, levelCurrentXP
        case unlockedAchievementIDs, dailyCompletedQuestions, lastActiveDateString, hearts
        case dailyGoal, hasCompletedOnboarding, learningPurpose, dailyGoalCelebrationDateString
        case reviewQuestionIDs, bookmarkedQuestionIDs, displayName, totalLearningSeconds, savedAt
    }

    init(
        totalXP: Int = 0,
        gems: Int = 0,
        currentStreak: Int = 0,
        completedLessons: Int = 0,
        currentLevel: Int = 1,
        levelCurrentXP: Int = 0,
        unlockedAchievementIDs: [Int] = [],
        dailyCompletedQuestions: Int = 0,
        lastActiveDateString: String = "",
        hearts: Int = 5,
        dailyGoal: Int = 10,
        hasCompletedOnboarding: Bool = false,
        learningPurpose: String = "",
        dailyGoalCelebrationDateString: String = "",
        reviewQuestionIDs: [Int] = [],
        bookmarkedQuestionIDs: [Int] = [],
        displayName: String = "学習者",
        totalLearningSeconds: Int = 0,
        savedAt: TimeInterval = 0
    ) {
        self.totalXP = totalXP
        self.gems = gems
        self.currentStreak = currentStreak
        self.completedLessons = completedLessons
        self.currentLevel = currentLevel
        self.levelCurrentXP = levelCurrentXP
        self.unlockedAchievementIDs = unlockedAchievementIDs
        self.dailyCompletedQuestions = dailyCompletedQuestions
        self.lastActiveDateString = lastActiveDateString
        self.hearts = hearts
        self.dailyGoal = dailyGoal
        self.hasCompletedOnboarding = hasCompletedOnboarding
        self.learningPurpose = learningPurpose
        self.dailyGoalCelebrationDateString = dailyGoalCelebrationDateString
        self.reviewQuestionIDs = reviewQuestionIDs
        self.bookmarkedQuestionIDs = bookmarkedQuestionIDs
        self.displayName = displayName
        self.totalLearningSeconds = totalLearningSeconds
        self.savedAt = savedAt
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        totalXP = try c.decodeIfPresent(Int.self, forKey: .totalXP) ?? 0
        gems = try c.decodeIfPresent(Int.self, forKey: .gems) ?? 0
        currentStreak = try c.decodeIfPresent(Int.self, forKey: .currentStreak) ?? 0
        completedLessons = try c.decodeIfPresent(Int.self, forKey: .completedLessons) ?? 0
        currentLevel = max(try c.decodeIfPresent(Int.self, forKey: .currentLevel) ?? 1, 1)
        levelCurrentXP = try c.decodeIfPresent(Int.self, forKey: .levelCurrentXP) ?? 0
        unlockedAchievementIDs = try c.decodeIfPresent([Int].self, forKey: .unlockedAchievementIDs) ?? []
        dailyCompletedQuestions = try c.decodeIfPresent(Int.self, forKey: .dailyCompletedQuestions) ?? 0
        lastActiveDateString = try c.decodeIfPresent(String.self, forKey: .lastActiveDateString) ?? ""
        hearts = try c.decodeIfPresent(Int.self, forKey: .hearts) ?? 5
        let goal = try c.decodeIfPresent(Int.self, forKey: .dailyGoal) ?? 10
        dailyGoal = goal >= 5 ? goal : 10
        hasCompletedOnboarding = try c.decodeIfPresent(Bool.self, forKey: .hasCompletedOnboarding) ?? false
        learningPurpose = try c.decodeIfPresent(String.self, forKey: .learningPurpose) ?? ""
        dailyGoalCelebrationDateString = try c.decodeIfPresent(String.self, forKey: .dailyGoalCelebrationDateString) ?? ""
        reviewQuestionIDs = try c.decodeIfPresent([Int].self, forKey: .reviewQuestionIDs) ?? []
        bookmarkedQuestionIDs = try c.decodeIfPresent([Int].self, forKey: .bookmarkedQuestionIDs) ?? []
        displayName = try c.decodeIfPresent(String.self, forKey: .displayName) ?? "学習者"
        totalLearningSeconds = try c.decodeIfPresent(Int.self, forKey: .totalLearningSeconds) ?? 0
        savedAt = try c.decodeIfPresent(TimeInterval.self, forKey: .savedAt) ?? 0
    }
}
