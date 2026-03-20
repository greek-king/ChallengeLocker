// ViewModels/AppStore.swift
import Foundation
import SwiftUI
import Combine
import CoreMotion

class AppStore: ObservableObject {

    // MARK: - Published State
    @Published var lockedApps: [LockedApp] = []
    @Published var sessions: [ChallengeSession] = []
    @Published var activeChallenge: LockedApp? = nil
    @Published var isDoingChallenge: Bool = false
    @Published var challengeCompleted: Bool = false
    @Published var stats: AppStats = AppStats(
        totalUnlocks: 0, totalReps: 0, currentStreak: 0,
        longestStreak: 0, todayReps: 0, favoriteChallenge: nil,
        weeklyData: Array(repeating: 0, count: 7)
    )

    // MARK: - Storage Keys
    private let appsKey    = "locked_apps_v2"
    private let sessionsKey = "challenge_sessions_v2"

    init() {
        loadData()
        if lockedApps.isEmpty { addDefaultApps() }
        computeStats()
    }

    // MARK: - App Management

    func addApp(_ app: LockedApp) {
        lockedApps.append(app)
        saveData()
    }

    func removeApp(id: UUID) {
        lockedApps.removeAll { $0.id == id }
        saveData()
    }

    func updateApp(_ app: LockedApp) {
        if let i = lockedApps.firstIndex(where: { $0.id == app.id }) {
            lockedApps[i] = app
            saveData()
        }
    }

    func toggleApp(id: UUID) {
        if let i = lockedApps.firstIndex(where: { $0.id == id }) {
            lockedApps[i].isEnabled.toggle()
            saveData()
        }
    }

    // MARK: - Challenge Flow

    func startChallenge(for app: LockedApp) {
        activeChallenge = app
        isDoingChallenge = true
        challengeCompleted = false
    }

    func completeChallenge(reps: Int, duration: Double) {
        guard let app = activeChallenge,
              let i = lockedApps.firstIndex(where: { $0.id == app.id }) else { return }

        let success = reps >= app.requiredCount

        // Record session
        let session = ChallengeSession(
            id: UUID(),
            appName: app.appName,
            challengeType: app.challengeType,
            requiredCount: app.requiredCount,
            completedCount: reps,
            date: Date(),
            success: success,
            durationSeconds: duration
        )
        sessions.insert(session, at: 0)
        if sessions.count > 200 { sessions = Array(sessions.prefix(200)) }

        if success {
            lockedApps[i].totalUnlocks += 1
            lockedApps[i].lastUnlockDate = Date()
            lockedApps[i].completedToday += reps
            challengeCompleted = true
        }

        computeStats()
        saveData()

        if success {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) { [weak self] in
                self?.isDoingChallenge = false
                self?.activeChallenge = nil
                self?.challengeCompleted = false
            }
        }
    }

    func cancelChallenge() {
        isDoingChallenge = false
        activeChallenge = nil
        challengeCompleted = false
    }

    // MARK: - Stats

    func computeStats() {
        let totalUnlocks = lockedApps.reduce(0) { $0 + $1.totalUnlocks }

        var repsByChallenge: [ChallengeType: Int] = [:]
        var weeklyData = Array(repeating: 0, count: 7)
        var todayReps = 0

        let cal = Calendar.current
        let now = Date()

        for session in sessions where session.success {
            repsByChallenge[session.challengeType, default: 0] += session.completedCount

            // Weekly data
            if let daysAgo = cal.dateComponents([.day], from: session.date, to: now).day,
               daysAgo >= 0 && daysAgo < 7 {
                weeklyData[6 - daysAgo] += session.completedCount
            }

            // Today
            if cal.isDateInToday(session.date) {
                todayReps += session.completedCount
            }
        }

        let totalReps = repsByChallenge.values.reduce(0, +)
        let favorite = repsByChallenge.max(by: { $0.value < $1.value })?.key

        // Streak calculation
        var streak = 0
        var checkDate = cal.startOfDay(for: now)
        var hasSessionOnDate: Bool

        repeat {
            hasSessionOnDate = sessions.contains { session in
                session.success && cal.isDate(session.date, inSameDayAs: checkDate)
            }
            if hasSessionOnDate {
                streak += 1
                checkDate = cal.date(byAdding: .day, value: -1, to: checkDate) ?? checkDate
            }
        } while hasSessionOnDate && streak < 365

        stats = AppStats(
            totalUnlocks: totalUnlocks,
            totalReps: totalReps,
            currentStreak: streak,
            longestStreak: max(streak, stats.longestStreak),
            todayReps: todayReps,
            favoriteChallenge: favorite,
            weeklyData: weeklyData
        )
    }

    // MARK: - Defaults

    private func addDefaultApps() {
        lockedApps = [
            LockedApp(appName: "TikTok",    appBundleID: "com.zhiliaoapp.musically", appIcon: "music.note",        challengeType: .pushups,      requiredCount: 10),
            LockedApp(appName: "Instagram", appBundleID: "com.burbn.instagram",      appIcon: "camera.fill",       challengeType: .squats,       requiredCount: 15),
            LockedApp(appName: "YouTube",   appBundleID: "com.google.ios.youtube",   appIcon: "play.rectangle.fill", challengeType: .jumpingJacks, requiredCount: 20),
        ]
        saveData()
    }

    // MARK: - Persistence

    private func saveData() {
        if let d = try? JSONEncoder().encode(lockedApps) {
            UserDefaults.standard.set(d, forKey: appsKey)
        }
        if let d = try? JSONEncoder().encode(sessions) {
            UserDefaults.standard.set(d, forKey: sessionsKey)
        }
    }

    private func loadData() {
        if let d = UserDefaults.standard.data(forKey: appsKey),
           let apps = try? JSONDecoder().decode([LockedApp].self, from: d) {
            lockedApps = apps
        }
        if let d = UserDefaults.standard.data(forKey: sessionsKey),
           let s = try? JSONDecoder().decode([ChallengeSession].self, from: d) {
            sessions = s
        }
    }
}
