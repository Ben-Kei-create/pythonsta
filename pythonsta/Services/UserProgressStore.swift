//
//  UserProgressStore.swift
//  pythonsta
//
//  Created by 茂木史明 on 2026/06/05.
//
//  Local UserDefaults is the source of truth. When iCloud Key-Value Storage
//  is available, the same snapshot is mirrored so progress can follow the
//  signed-in Apple ID. Merge uses last-write-wins via `savedAt`.
//

import Foundation

struct UserProgressStore {
    private let defaults: UserDefaults
    private let cloud: NSUbiquitousKeyValueStore

    init(
        defaults: UserDefaults = .standard,
        cloud: NSUbiquitousKeyValueStore = .default
    ) {
        self.defaults = defaults
        self.cloud = cloud
    }

    private enum Key {
        static let hasData            = "progress.hasData"
        static let totalXP            = "progress.totalXP"
        static let gems               = "progress.gems"
        static let currentStreak      = "progress.currentStreak"
        static let completedLessons   = "progress.completedLessons"
        static let currentLevel       = "progress.currentLevel"
        static let levelCurrentXP     = "progress.levelCurrentXP"
        static let achievementIDs     = "progress.achievementIDs"
        static let dailyQuestions     = "progress.dailyQuestions"
        static let lastActiveDate     = "progress.lastActiveDate"
        static let hearts             = "progress.hearts"
        static let dailyGoal          = "progress.dailyGoal"
        static let hasCompletedOnboarding = "progress.hasCompletedOnboarding"
        static let learningPurpose    = "progress.learningPurpose"
        static let dailyGoalCelebrationDate = "progress.dailyGoalCelebrationDate"
        static let reviewQuestionIDs = "progress.reviewQuestionIDs"
        static let bookmarkedQuestionIDs = "progress.bookmarkedQuestionIDs"
        static let displayName        = "progress.displayName"
        static let totalLearningSeconds = "progress.totalLearningSeconds"
        static let savedAt            = "progress.savedAt"
        static let snapshot           = "progress.snapshot"
    }

    func load() -> UserProgress {
        cloud.synchronize()
        let local = loadLocal()
        let remote = loadCloud()

        switch (local, remote) {
        case (nil, nil):
            return .newUser
        case (let local?, nil):
            return local
        case (nil, let remote?):
            persistLocal(remote)
            return remote
        case (let local?, let remote?):
            if remote.savedAt > local.savedAt {
                persistLocal(remote)
                return remote
            }
            if local.savedAt > remote.savedAt {
                persistCloud(local)
            }
            return local
        }
    }

    func save(_ progress: UserProgress) {
        var stamped = progress
        stamped.savedAt = Date().timeIntervalSince1970
        persistLocal(stamped)
        persistCloud(stamped)
    }

    func applyRemoteSnapshotIfNewer(than current: UserProgress) -> UserProgress? {
        guard let remote = loadCloud(), remote.savedAt > current.savedAt else { return nil }
        persistLocal(remote)
        return remote
    }

    #if DEBUG
    func reset() {
        [
            Key.hasData, Key.totalXP, Key.gems, Key.currentStreak, Key.completedLessons,
            Key.currentLevel, Key.levelCurrentXP, Key.achievementIDs, Key.dailyQuestions,
            Key.lastActiveDate, Key.hearts, Key.dailyGoal,
            Key.hasCompletedOnboarding, Key.learningPurpose,
            Key.dailyGoalCelebrationDate, Key.reviewQuestionIDs,
            Key.bookmarkedQuestionIDs, Key.displayName, Key.totalLearningSeconds,
            Key.savedAt, Key.snapshot
        ].forEach { defaults.removeObject(forKey: $0) }
        cloud.removeObject(forKey: Key.snapshot)
        cloud.synchronize()
    }
    #endif

    // MARK: - Local

    private func loadLocal() -> UserProgress? {
        if let data = defaults.data(forKey: Key.snapshot),
           let decoded = try? JSONDecoder().decode(UserProgress.self, from: data) {
            return decoded
        }

        guard defaults.bool(forKey: Key.hasData) else { return nil }

        let savedGoal = defaults.integer(forKey: Key.dailyGoal)
        let onboardingKey = defaults.object(forKey: Key.hasCompletedOnboarding)
        let hasCompletedOnboarding = onboardingKey != nil
            ? defaults.bool(forKey: Key.hasCompletedOnboarding)
            : true

        return UserProgress(
            totalXP:                defaults.integer(forKey: Key.totalXP),
            gems:                   defaults.integer(forKey: Key.gems),
            currentStreak:          defaults.integer(forKey: Key.currentStreak),
            completedLessons:       defaults.integer(forKey: Key.completedLessons),
            currentLevel:           max(defaults.integer(forKey: Key.currentLevel), 1),
            levelCurrentXP:         defaults.integer(forKey: Key.levelCurrentXP),
            unlockedAchievementIDs: defaults.array(forKey: Key.achievementIDs) as? [Int] ?? [],
            dailyCompletedQuestions: defaults.integer(forKey: Key.dailyQuestions),
            lastActiveDateString:   defaults.string(forKey: Key.lastActiveDate) ?? "",
            hearts:                 defaults.integer(forKey: Key.hearts),
            dailyGoal:              savedGoal >= 5 ? savedGoal : 10,
            hasCompletedOnboarding: hasCompletedOnboarding,
            learningPurpose:        defaults.string(forKey: Key.learningPurpose) ?? "",
            dailyGoalCelebrationDateString: defaults.string(forKey: Key.dailyGoalCelebrationDate) ?? "",
            reviewQuestionIDs: defaults.array(forKey: Key.reviewQuestionIDs) as? [Int] ?? [],
            bookmarkedQuestionIDs: defaults.array(forKey: Key.bookmarkedQuestionIDs) as? [Int] ?? [],
            displayName: defaults.string(forKey: Key.displayName) ?? "学習者",
            totalLearningSeconds: defaults.integer(forKey: Key.totalLearningSeconds),
            savedAt: defaults.double(forKey: Key.savedAt)
        )
    }

    private func persistLocal(_ progress: UserProgress) {
        defaults.set(true,                              forKey: Key.hasData)
        defaults.set(progress.totalXP,                 forKey: Key.totalXP)
        defaults.set(progress.gems,                    forKey: Key.gems)
        defaults.set(progress.currentStreak,           forKey: Key.currentStreak)
        defaults.set(progress.completedLessons,        forKey: Key.completedLessons)
        defaults.set(progress.currentLevel,            forKey: Key.currentLevel)
        defaults.set(progress.levelCurrentXP,          forKey: Key.levelCurrentXP)
        defaults.set(progress.unlockedAchievementIDs,   forKey: Key.achievementIDs)
        defaults.set(progress.dailyCompletedQuestions, forKey: Key.dailyQuestions)
        defaults.set(progress.lastActiveDateString,    forKey: Key.lastActiveDate)
        defaults.set(progress.hearts,                  forKey: Key.hearts)
        defaults.set(progress.dailyGoal,               forKey: Key.dailyGoal)
        defaults.set(progress.hasCompletedOnboarding,  forKey: Key.hasCompletedOnboarding)
        defaults.set(progress.learningPurpose,         forKey: Key.learningPurpose)
        defaults.set(progress.dailyGoalCelebrationDateString, forKey: Key.dailyGoalCelebrationDate)
        defaults.set(progress.reviewQuestionIDs,              forKey: Key.reviewQuestionIDs)
        defaults.set(progress.bookmarkedQuestionIDs,          forKey: Key.bookmarkedQuestionIDs)
        defaults.set(progress.displayName,                    forKey: Key.displayName)
        defaults.set(progress.totalLearningSeconds,           forKey: Key.totalLearningSeconds)
        defaults.set(progress.savedAt,                        forKey: Key.savedAt)
        if let data = try? JSONEncoder().encode(progress) {
            defaults.set(data, forKey: Key.snapshot)
        }
    }

    // MARK: - iCloud KVS

    private func loadCloud() -> UserProgress? {
        guard let data = cloud.data(forKey: Key.snapshot) else { return nil }
        return try? JSONDecoder().decode(UserProgress.self, from: data)
    }

    private func persistCloud(_ progress: UserProgress) {
        guard let data = try? JSONEncoder().encode(progress) else { return }
        cloud.set(data, forKey: Key.snapshot)
        cloud.synchronize()
    }
}
