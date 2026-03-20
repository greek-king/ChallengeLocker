// Models/Models.swift
import Foundation
import SwiftUI

// MARK: - Challenge Type
enum ChallengeType: String, CaseIterable, Codable, Identifiable {
    case pushups    = "Push-ups"
    case squats     = "Squats"
    case jumpingJacks = "Jumping Jacks"
    case situps     = "Sit-ups"
    case plank      = "Plank"
    case steps      = "Steps"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .pushups:      return "figure.strengthtraining.traditional"
        case .squats:       return "figure.stand"
        case .jumpingJacks: return "figure.jumprope"
        case .situps:       return "figure.core.training"
        case .plank:        return "figure.mind.and.body"
        case .steps:        return "figure.walk"
        }
    }

    var color: Color {
        switch self {
        case .pushups:      return Color(hex: "#FF3B30")
        case .squats:       return Color(hex: "#FF9500")
        case .jumpingJacks: return Color(hex: "#34C759")
        case .situps:       return Color(hex: "#007AFF")
        case .plank:        return Color(hex: "#AF52DE")
        case .steps:        return Color(hex: "#5AC8FA")
        }
    }

    var defaultCount: Int {
        switch self {
        case .pushups:      return 10
        case .squats:       return 15
        case .jumpingJacks: return 20
        case .situps:       return 15
        case .plank:        return 30  // seconds
        case .steps:        return 100
        }
    }

    var isTimeBased: Bool { self == .plank }
    var unit: String { isTimeBased ? "sec" : "reps" }

    var detectionNote: String {
        switch self {
        case .pushups:      return "Hold phone on floor facing up. Camera detects your face going up and down."
        case .squats:       return "Place phone at knee height. Camera detects your movement."
        case .jumpingJacks: return "Place phone facing you. Camera detects arm movement."
        case .situps:       return "Place phone beside you. Camera detects torso movement."
        case .plank:        return "Timer counts down while you hold the position."
        case .steps:        return "Pedometer counts your steps automatically."
        }
    }
}

// MARK: - Locked App
struct LockedApp: Identifiable, Codable {
    let id: UUID
    var appName: String
    var appBundleID: String
    var appIcon: String          // SF Symbol fallback
    var challengeType: ChallengeType
    var requiredCount: Int
    var isEnabled: Bool
    var completedToday: Int
    var lastUnlockDate: Date?
    var totalUnlocks: Int
    var streakDays: Int

    init(
        id: UUID = UUID(),
        appName: String,
        appBundleID: String,
        appIcon: String = "app.fill",
        challengeType: ChallengeType = .pushups,
        requiredCount: Int = 10,
        isEnabled: Bool = true
    ) {
        self.id = id
        self.appName = appName
        self.appBundleID = appBundleID
        self.appIcon = appIcon
        self.challengeType = challengeType
        self.requiredCount = requiredCount
        self.isEnabled = isEnabled
        self.completedToday = 0
        self.lastUnlockDate = nil
        self.totalUnlocks = 0
        self.streakDays = 0
    }
}

// MARK: - Challenge Session
struct ChallengeSession: Identifiable, Codable {
    let id: UUID
    let appName: String
    let challengeType: ChallengeType
    let requiredCount: Int
    let completedCount: Int
    let date: Date
    let success: Bool
    let durationSeconds: Double

    var formattedDate: String {
        let f = DateFormatter()
        f.dateStyle = .short
        f.timeStyle = .short
        return f.string(from: date)
    }
}

// MARK: - Popular Apps (for quick add)
struct PopularApp: Identifiable {
    let id = UUID()
    let name: String
    let bundleID: String
    let icon: String
    let category: String
}

extension PopularApp {
    static let all: [PopularApp] = [
        PopularApp(name: "TikTok",     bundleID: "com.zhiliaoapp.musically", icon: "music.note",        category: "Social"),
        PopularApp(name: "Instagram",  bundleID: "com.burbn.instagram",      icon: "camera.fill",       category: "Social"),
        PopularApp(name: "YouTube",    bundleID: "com.google.ios.youtube",   icon: "play.rectangle.fill", category: "Video"),
        PopularApp(name: "Twitter/X",  bundleID: "com.atebits.Tweetie2",     icon: "bubble.left.fill",   category: "Social"),
        PopularApp(name: "Facebook",   bundleID: "com.facebook.Facebook",    icon: "person.2.fill",      category: "Social"),
        PopularApp(name: "Netflix",    bundleID: "com.netflix.Netflix",      icon: "tv.fill",            category: "Video"),
        PopularApp(name: "Reddit",     bundleID: "com.reddit.Reddit",        icon: "arrow.up.circle.fill", category: "Social"),
        PopularApp(name: "Snapchat",   bundleID: "com.toyopagroup.picaboo",  icon: "ghost.fill",         category: "Social"),
        PopularApp(name: "Games",      bundleID: "com.apple.gamecenter",     icon: "gamecontroller.fill", category: "Games"),
        PopularApp(name: "Safari",     bundleID: "com.apple.mobilesafari",   icon: "safari.fill",        category: "Browser"),
    ]
}

// MARK: - Stats
struct AppStats {
    var totalUnlocks: Int
    var totalReps: Int
    var currentStreak: Int
    var longestStreak: Int
    var todayReps: Int
    var favoriteChallenge: ChallengeType?
    var weeklyData: [Int]  // reps per day last 7 days
}
