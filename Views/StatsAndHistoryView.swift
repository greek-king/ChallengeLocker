// Views/StatsView.swift
import SwiftUI

struct StatsView: View {
    @EnvironmentObject var store: AppStore
    @State private var animateBars = false

    var body: some View {
        NavigationView {
            ZStack {
                Color.black.ignoresSafeArea()
                LinearGradient(
                    colors: [Color(hex: "#1A0000"), Color.black],
                    startPoint: .top, endPoint: .center
                ).ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {

                        // Hero stat
                        VStack(spacing: 6) {
                            Text("\(store.stats.totalReps)")
                                .font(.system(size: 72, weight: .black, design: .rounded))
                                .foregroundStyle(LinearGradient(
                                    colors: [Color(hex: "#FF3B30"), Color(hex: "#FF8080")],
                                    startPoint: .top, endPoint: .bottom
                                ))
                            Text("Total Reps Completed")
                                .font(.system(size: 14))
                                .foregroundColor(Color.white.opacity(0.4))
                        }
                        .padding(.top, 24)

                        // Stats grid
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                            StatCard(
                                icon: "flame.fill",
                                label: "Current Streak",
                                value: "\(store.stats.currentStreak)",
                                unit: "days",
                                color: "#FF9500"
                            )
                            StatCard(
                                icon: "trophy.fill",
                                label: "Longest Streak",
                                value: "\(store.stats.longestStreak)",
                                unit: "days",
                                color: "#FFCC00"
                            )
                            StatCard(
                                icon: "lock.open.fill",
                                label: "Total Unlocks",
                                value: "\(store.stats.totalUnlocks)",
                                unit: "times",
                                color: "#34C759"
                            )
                            StatCard(
                                icon: "sun.max.fill",
                                label: "Today",
                                value: "\(store.stats.todayReps)",
                                unit: "reps",
                                color: "#FF3B30"
                            )
                        }
                        .padding(.horizontal, 20)

                        // Weekly chart
                        VStack(alignment: .leading, spacing: 12) {
                            Text("LAST 7 DAYS")
                                .font(.system(size: 10, weight: .black))
                                .foregroundColor(Color(hex: "#FF3B30").opacity(0.5))
                                .tracking(1.5)
                                .padding(.horizontal, 20)

                            WeeklyChart(data: store.stats.weeklyData, animate: animateBars)
                                .frame(height: 120)
                                .padding(.horizontal, 20)
                        }

                        // Per-app breakdown
                        if !store.lockedApps.isEmpty {
                            VStack(alignment: .leading, spacing: 10) {
                                Text("PER APP")
                                    .font(.system(size: 10, weight: .black))
                                    .foregroundColor(Color(hex: "#FF3B30").opacity(0.5))
                                    .tracking(1.5)
                                    .padding(.horizontal, 20)

                                ForEach(store.lockedApps.sorted { $0.totalUnlocks > $1.totalUnlocks }) { app in
                                    AppStatRow(app: app)
                                        .padding(.horizontal, 20)
                                }
                            }
                        }

                        // Favorite exercise
                        if let fav = store.stats.favoriteChallenge {
                            VStack(spacing: 8) {
                                Text("FAVORITE EXERCISE")
                                    .font(.system(size: 10, weight: .black))
                                    .foregroundColor(Color(hex: "#FF3B30").opacity(0.5))
                                    .tracking(1.5)

                                HStack(spacing: 12) {
                                    Image(systemName: fav.icon)
                                        .font(.system(size: 28))
                                        .foregroundColor(fav.color)
                                        .shadow(color: fav.color.opacity(0.5), radius: 6)
                                    Text(fav.rawValue)
                                        .font(.system(size: 20, weight: .bold))
                                        .foregroundColor(.white)
                                }
                                .padding(20)
                                .background(
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(fav.color.opacity(0.08))
                                        .overlay(RoundedRectangle(cornerRadius: 16)
                                            .strokeBorder(fav.color.opacity(0.15), lineWidth: 0.5))
                                )
                            }
                            .padding(.horizontal, 20)
                        }

                        Spacer().frame(height: 40)
                    }
                }
            }
            .navigationTitle("Stats")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark)
        }
        .onAppear {
            store.computeStats()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                withAnimation(.easeOut(duration: 0.8)) { animateBars = true }
            }
        }
    }
}

// MARK: - Stat Card
struct StatCard: View {
    let icon: String
    let label: String
    let value: String
    let unit: String
    let color: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(Color(hex: color))
                .shadow(color: Color(hex: color).opacity(0.5), radius: 4)
            Spacer()
            Text(value)
                .font(.system(size: 32, weight: .black, design: .rounded))
                .foregroundColor(.white)
            Text(label)
                .font(.system(size: 11))
                .foregroundColor(Color.white.opacity(0.35))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(hex: color).opacity(0.06))
                .overlay(RoundedRectangle(cornerRadius: 16)
                    .strokeBorder(Color(hex: color).opacity(0.12), lineWidth: 0.5))
        )
    }
}

// MARK: - Weekly Chart
struct WeeklyChart: View {
    let data: [Int]
    let animate: Bool

    var maxVal: Int { data.max() ?? 1 }
    let days = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]

    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            ForEach(0..<7) { i in
                VStack(spacing: 4) {
                    // Bar
                    RoundedRectangle(cornerRadius: 4)
                        .fill(LinearGradient(
                            colors: [Color(hex: "#FF3B30"), Color(hex: "#FF8080")],
                            startPoint: .bottom, endPoint: .top
                        ))
                        .frame(
                            height: animate
                                ? max(4, CGFloat(data[i]) / CGFloat(max(maxVal, 1)) * 80)
                                : 4
                        )
                        .shadow(color: Color(hex: "#FF3B30").opacity(0.3), radius: 4)
                        .animation(.spring(response: 0.5, dampingFraction: 0.7).delay(Double(i) * 0.06), value: animate)

                    Text(days[i])
                        .font(.system(size: 9, weight: .semibold))
                        .foregroundColor(Color.white.opacity(0.25))
                }
                .frame(maxWidth: .infinity)
            }
        }
    }
}

// MARK: - App Stat Row
struct AppStatRow: View {
    let app: LockedApp

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(app.challengeType.color.opacity(0.12))
                    .frame(width: 42, height: 42)
                Image(systemName: app.appIcon)
                    .font(.system(size: 18))
                    .foregroundColor(app.challengeType.color)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(app.appName)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                Text("\(app.challengeType.rawValue) • \(app.requiredCount) \(app.challengeType.unit)")
                    .font(.system(size: 12))
                    .foregroundColor(Color.white.opacity(0.35))
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text("\(app.totalUnlocks)")
                    .font(.system(size: 18, weight: .black, design: .rounded))
                    .foregroundColor(Color(hex: "#FF3B30"))
                Text("unlocks")
                    .font(.system(size: 10))
                    .foregroundColor(Color.white.opacity(0.25))
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.white.opacity(0.03))
                .overlay(RoundedRectangle(cornerRadius: 14)
                    .strokeBorder(Color.white.opacity(0.06), lineWidth: 0.5))
        )
    }
}

// MARK: - History View
struct HistoryView: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        NavigationView {
            ZStack {
                Color.black.ignoresSafeArea()

                if store.sessions.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "clock.fill")
                            .font(.system(size: 50))
                            .foregroundColor(Color(hex: "#FF3B30").opacity(0.15))
                        Text("No sessions yet")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(Color.white.opacity(0.3))
                        Text("Complete a challenge to see history")
                            .font(.system(size: 13))
                            .foregroundColor(Color.white.opacity(0.2))
                    }
                } else {
                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: 8) {
                            ForEach(store.sessions) { session in
                                SessionRow(session: session)
                                    .padding(.horizontal, 20)
                            }
                            Spacer().frame(height: 30)
                        }
                        .padding(.top, 8)
                    }
                }
            }
            .navigationTitle("History")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark)
        }
    }
}

struct SessionRow: View {
    let session: ChallengeSession

    var body: some View {
        HStack(spacing: 14) {
            // Success/fail indicator
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(session.success
                          ? session.challengeType.color.opacity(0.12)
                          : Color.white.opacity(0.04))
                    .frame(width: 42, height: 42)
                Image(systemName: session.success ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .font(.system(size: 20))
                    .foregroundColor(session.success ? session.challengeType.color : Color.white.opacity(0.2))
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(session.appName)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(session.success ? .white : Color.white.opacity(0.4))
                HStack(spacing: 6) {
                    Text("\(session.completedCount)/\(session.requiredCount) \(session.challengeType.rawValue)")
                        .font(.system(size: 12))
                        .foregroundColor(Color.white.opacity(0.35))
                    Text("•")
                        .foregroundColor(Color.white.opacity(0.15))
                    Text(formatDuration(session.durationSeconds))
                        .font(.system(size: 12))
                        .foregroundColor(Color.white.opacity(0.25))
                }
            }

            Spacer()

            Text(session.formattedDate)
                .font(.system(size: 11))
                .foregroundColor(Color.white.opacity(0.2))
                .multilineTextAlignment(.trailing)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.white.opacity(session.success ? 0.03 : 0.015))
                .overlay(RoundedRectangle(cornerRadius: 14)
                    .strokeBorder(
                        session.success ? Color.white.opacity(0.06) : Color.white.opacity(0.03),
                        lineWidth: 0.5
                    ))
        )
    }

    private func formatDuration(_ seconds: Double) -> String {
        let m = Int(seconds) / 60
        let s = Int(seconds) % 60
        return m > 0 ? "\(m)m \(s)s" : "\(s)s"
    }
}
