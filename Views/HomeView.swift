// Views/HomeView.swift
import SwiftUI

struct HomeView: View {
    @EnvironmentObject var store: AppStore
    @State private var showAddSheet = false
    @State private var editingApp: LockedApp? = nil
    @State private var headerPulse = false

    var body: some View {
        NavigationView {
            ZStack {
                // Background gradient
                LinearGradient(
                    colors: [Color(hex: "#1A0000"), Color.black],
                    startPoint: .top, endPoint: .bottom
                ).ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {

                        // Header
                        VStack(spacing: 8) {
                            ZStack {
                                Circle()
                                    .fill(Color(hex: "#FF3B30").opacity(0.15))
                                    .frame(width: 80, height: 80)
                                    .scaleEffect(headerPulse ? 1.1 : 1.0)
                                    .animation(.easeInOut(duration: 2).repeatForever(autoreverses: true), value: headerPulse)
                                Image(systemName: "figure.strengthtraining.traditional")
                                    .font(.system(size: 36))
                                    .foregroundColor(Color(hex: "#FF3B30"))
                            }
                            Text("ChallengeLock")
                                .font(.system(size: 28, weight: .black, design: .rounded))
                                .foregroundStyle(LinearGradient(
                                    colors: [Color(hex: "#FF3B30"), Color(hex: "#FF6B6B")],
                                    startPoint: .leading, endPoint: .trailing
                                ))
                            Text("Earn your screen time")
                                .font(.system(size: 14))
                                .foregroundColor(Color(hex: "#FF3B30").opacity(0.6))
                        }
                        .padding(.top, 20)
                        .padding(.bottom, 28)
                        .onAppear { headerPulse = true }

                        // Today's stats strip
                        HStack(spacing: 12) {
                            MiniStat(label: "Today", value: "\(store.stats.todayReps)", unit: "reps", color: "#FF3B30")
                            MiniStat(label: "Streak", value: "\(store.stats.currentStreak)", unit: "days", color: "#FF9500")
                            MiniStat(label: "Unlocks", value: "\(store.stats.totalUnlocks)", unit: "total", color: "#34C759")
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 24)

                        // Locked apps list
                        VStack(spacing: 12) {
                            ForEach(store.lockedApps) { app in
                                LockedAppCard(app: app)
                                    .onTapGesture { store.startChallenge(for: app) }
                                    .contextMenu {
                                        Button {
                                            editingApp = app
                                        } label: {
                                            Label("Edit", systemImage: "pencil")
                                        }
                                        Button(role: .destructive) {
                                            store.removeApp(id: app.id)
                                        } label: {
                                            Label("Remove", systemImage: "trash")
                                        }
                                    }
                            }
                        }
                        .padding(.horizontal, 20)

                        // Add button
                        Button(action: { showAddSheet = true }) {
                            HStack(spacing: 10) {
                                Image(systemName: "plus.circle.fill")
                                    .font(.system(size: 20))
                                Text("Add App to Lock")
                                    .font(.system(size: 16, weight: .bold))
                            }
                            .foregroundColor(Color(hex: "#FF3B30"))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color(hex: "#FF3B30").opacity(0.08))
                                    .overlay(RoundedRectangle(cornerRadius: 16)
                                        .strokeBorder(Color(hex: "#FF3B30").opacity(0.2), lineWidth: 1,
                                                      style: StrokeStyle(dash: [6, 3])))
                            )
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 16)
                        .padding(.bottom, 40)
                    }
                }
            }
            .navigationBarHidden(true)
        }
        .sheet(isPresented: $showAddSheet) {
            AddAppSheet()
        }
        .sheet(item: $editingApp) { app in
            EditAppSheet(app: app)
        }
    }
}

// MARK: - Locked App Card
struct LockedAppCard: View {
    @EnvironmentObject var store: AppStore
    let app: LockedApp
    @State private var pressed = false

    var body: some View {
        HStack(spacing: 16) {
            // App icon
            ZStack {
                RoundedRectangle(cornerRadius: 14)
                    .fill(app.challengeType.color.opacity(0.15))
                    .frame(width: 56, height: 56)
                Image(systemName: app.appIcon)
                    .font(.system(size: 24))
                    .foregroundColor(app.challengeType.color)
            }

            // Info
            VStack(alignment: .leading, spacing: 4) {
                Text(app.appName)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)

                HStack(spacing: 6) {
                    Image(systemName: app.challengeType.icon)
                        .font(.system(size: 11))
                        .foregroundColor(app.challengeType.color)
                    Text("\(app.requiredCount) \(app.challengeType.rawValue)")
                        .font(.system(size: 13))
                        .foregroundColor(Color.white.opacity(0.5))
                }

                if app.totalUnlocks > 0 {
                    Text("\(app.totalUnlocks) unlocks total")
                        .font(.system(size: 11))
                        .foregroundColor(Color.white.opacity(0.3))
                }
            }

            Spacer()

            // Lock indicator + toggle
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(app.isEnabled ? Color(hex: "#FF3B30").opacity(0.15) : Color.white.opacity(0.05))
                        .frame(width: 36, height: 36)
                    Image(systemName: app.isEnabled ? "lock.fill" : "lock.open.fill")
                        .font(.system(size: 16))
                        .foregroundColor(app.isEnabled ? Color(hex: "#FF3B30") : Color.white.opacity(0.3))
                }

                Toggle("", isOn: Binding(
                    get: { app.isEnabled },
                    set: { _ in store.toggleApp(id: app.id) }
                ))
                .labelsHidden()
                .scaleEffect(0.8)
                .tint(Color(hex: "#FF3B30"))
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color.white.opacity(0.04))
                .overlay(RoundedRectangle(cornerRadius: 18)
                    .strokeBorder(
                        app.isEnabled
                            ? Color(hex: "#FF3B30").opacity(0.15)
                            : Color.white.opacity(0.06),
                        lineWidth: 1
                    ))
        )
        .scaleEffect(pressed ? 0.97 : 1.0)
        .animation(.easeInOut(duration: 0.1), value: pressed)
        .onLongPressGesture(minimumDuration: 0, pressing: { p in pressed = p }, perform: {})
    }
}

// MARK: - Mini Stat
struct MiniStat: View {
    let label: String
    let value: String
    let unit: String
    let color: String

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 22, weight: .black, design: .rounded))
                .foregroundColor(Color(hex: color))
            Text(unit)
                .font(.system(size: 10, weight: .semibold))
                .foregroundColor(Color(hex: color).opacity(0.5))
                .tracking(1)
            Text(label)
                .font(.system(size: 11))
                .foregroundColor(Color.white.opacity(0.4))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color(hex: color).opacity(0.06))
                .overlay(RoundedRectangle(cornerRadius: 14)
                    .strokeBorder(Color(hex: color).opacity(0.12), lineWidth: 0.5))
        )
    }
}
