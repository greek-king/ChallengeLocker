// Views/ContentView.swift
import SwiftUI

struct ContentView: View {
    @EnvironmentObject var store: AppStore
    @State private var selectedTab: Int = 0

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            if store.isDoingChallenge, let app = store.activeChallenge {
                ChallengeView(app: app)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .zIndex(10)
            } else {
                TabView(selection: $selectedTab) {
                    HomeView()
                        .tabItem {
                            Label("Apps", systemImage: "lock.app.dashed")
                        }
                        .tag(0)

                    StatsView()
                        .tabItem {
                            Label("Stats", systemImage: "chart.bar.fill")
                        }
                        .tag(1)

                    HistoryView()
                        .tabItem {
                            Label("History", systemImage: "clock.fill")
                        }
                        .tag(2)
                }
                .tint(Color(hex: "#FF3B30"))
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.85), value: store.isDoingChallenge)
    }
}
