// Views/ChallengeView.swift
import SwiftUI
import AVFoundation

struct ChallengeView: View {
    @EnvironmentObject var store: AppStore
    @StateObject private var detector = MotionDetector()
    let app: LockedApp

    @State private var startTime: Date? = nil
    @State private var showCancel = false
    @State private var countdownValue = 3
    @State private var isCountingDown = true
    @State private var pulseRing = false
    @State private var repFlash = false
    @State private var showSuccess = false

    var progress: Double {
        guard app.requiredCount > 0 else { return 0 }
        return min(1.0, Double(detector.repCount) / Double(app.requiredCount))
    }

    var remaining: Int {
        max(0, app.requiredCount - detector.repCount)
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Background
                Color(hex: "#0A0000").ignoresSafeArea()
                RadialGradient(
                    colors: [
                        app.challengeType.color.opacity(showSuccess ? 0.3 : 0.15),
                        Color.clear
                    ],
                    center: .center,
                    startRadius: 0,
                    endRadius: geo.size.height * 0.6
                ).ignoresSafeArea()

                if isCountingDown {
                    CountdownView(value: $countdownValue) {
                        isCountingDown = false
                        startTime = Date()
                        detector.start(for: app.challengeType)
                        withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                            pulseRing = true
                        }
                    }
                } else if showSuccess {
                    SuccessOverlay(app: app, repCount: detector.repCount)
                } else {
                    mainContent(geo: geo)
                }
            }
        }
        .ignoresSafeArea()
        .onDisappear { detector.stop() }
        .onChange(of: detector.repCount) { count in
            if count >= app.requiredCount && !showSuccess {
                completeChallenge()
            } else if count > 0 {
                withAnimation(.easeOut(duration: 0.1)) { repFlash = true }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                    withAnimation { repFlash = false }
                }
            }
        }
    }

    // MARK: - Main Exercise UI

    @ViewBuilder
    private func mainContent(geo: GeometryProxy) -> some View {
        let isSmall = geo.size.height < 700

        VStack(spacing: 0) {
            // Top bar
            HStack {
                Button(action: { showCancel = true }) {
                    HStack(spacing: 6) {
                        Image(systemName: "xmark")
                            .font(.system(size: 12, weight: .bold))
                        Text("Cancel")
                            .font(.system(size: 14, weight: .semibold))
                    }
                    .foregroundColor(Color.white.opacity(0.4))
                    .padding(.horizontal, 14).padding(.vertical, 8)
                    .background(Capsule().fill(Color.white.opacity(0.06)))
                }
                Spacer()
                // App being unlocked
                HStack(spacing: 8) {
                    Image(systemName: app.appIcon)
                        .font(.system(size: 14))
                        .foregroundColor(app.challengeType.color)
                    Text("Unlocking \(app.appName)")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(Color.white.opacity(0.5))
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, isSmall ? 50 : 60)

            Spacer()

            // Challenge type label
            VStack(spacing: 6) {
                Image(systemName: app.challengeType.icon)
                    .font(.system(size: isSmall ? 28 : 36))
                    .foregroundColor(app.challengeType.color)
                    .shadow(color: app.challengeType.color.opacity(0.5), radius: 8)
                Text(app.challengeType.rawValue.uppercased())
                    .font(.system(size: 12, weight: .black))
                    .foregroundColor(app.challengeType.color.opacity(0.7))
                    .tracking(2)
            }
            .padding(.bottom, isSmall ? 20 : 28)

            // Main counter ring
            ZStack {
                // Outer pulse ring
                Circle()
                    .strokeBorder(app.challengeType.color.opacity(0.1), lineWidth: 2)
                    .frame(width: isSmall ? 230 : 270, height: isSmall ? 230 : 270)
                    .scaleEffect(pulseRing ? 1.05 : 1.0)

                // Track ring
                Circle()
                    .strokeBorder(Color.white.opacity(0.06), lineWidth: isSmall ? 14 : 18)
                    .frame(width: isSmall ? 200 : 240, height: isSmall ? 200 : 240)

                // Progress ring
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(
                        AngularGradient(
                            colors: [
                                app.challengeType.color.opacity(0.6),
                                app.challengeType.color,
                                app.challengeType.color.opacity(0.8)
                            ],
                            center: .center
                        ),
                        style: StrokeStyle(
                            lineWidth: isSmall ? 14 : 18,
                            lineCap: .round
                        )
                    )
                    .frame(width: isSmall ? 200 : 240, height: isSmall ? 200 : 240)
                    .rotationEffect(.degrees(-90))
                    .shadow(color: app.challengeType.color.opacity(0.4), radius: 8)
                    .animation(.spring(response: 0.3, dampingFraction: 0.7), value: progress)

                // Center content
                VStack(spacing: 4) {
                    Text("\(detector.repCount)")
                        .font(.system(size: isSmall ? 56 : 70, weight: .black, design: .rounded))
                        .foregroundColor(repFlash ? app.challengeType.color : .white)
                        .shadow(color: repFlash ? app.challengeType.color.opacity(0.8) : .clear, radius: 12)
                        .animation(.easeOut(duration: 0.15), value: repFlash)
                        .scaleEffect(repFlash ? 1.12 : 1.0)

                    Text("/ \(app.requiredCount) \(app.challengeType.unit)")
                        .font(.system(size: 14))
                        .foregroundColor(Color.white.opacity(0.35))
                }
            }

            Spacer().frame(height: isSmall ? 24 : 36)

            // Phase label
            Text(detector.currentPhase)
                .font(.system(size: isSmall ? 18 : 22, weight: .bold))
                .foregroundColor(.white)
                .animation(.easeInOut, value: detector.currentPhase)

            Spacer().frame(height: isSmall ? 12 : 16)

            // Remaining label
            if remaining > 0 {
                Text("\(remaining) more to go")
                    .font(.system(size: 14))
                    .foregroundColor(Color.white.opacity(0.3))
            }

            Spacer().frame(height: isSmall ? 24 : 36)

            // Phone placement hint
            VStack(spacing: 8) {
                Image(systemName: "iphone.and.arrow.forward")
                    .font(.system(size: 16))
                    .foregroundColor(app.challengeType.color.opacity(0.4))
                Text(app.challengeType.detectionNote)
                    .font(.system(size: 12))
                    .foregroundColor(Color.white.opacity(0.25))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }

            // Timer
            Text(formattedTime(detector.elapsedSeconds))
                .font(.system(size: 13, design: .monospaced))
                .foregroundColor(Color.white.opacity(0.2))
                .padding(.top, 12)
                .padding(.bottom, isSmall ? 24 : 40)
        }
        .alert("Cancel Challenge?", isPresented: $showCancel) {
            Button("Keep Going", role: .cancel) {}
            Button("Cancel", role: .destructive) {
                detector.stop()
                store.cancelChallenge()
            }
        } message: {
            Text("You'll need to start over next time.")
        }
    }

    // MARK: - Complete

    private func completeChallenge() {
        detector.stop()
        withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
            showSuccess = true
        }
        // Haptic
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)

        store.completeChallenge(reps: detector.repCount, duration: detector.elapsedDuration)
    }

    private func formattedTime(_ seconds: Double) -> String {
        let m = Int(seconds) / 60
        let s = Int(seconds) % 60
        return String(format: "%d:%02d", m, s)
    }
}

// MARK: - Countdown View
struct CountdownView: View {
    @Binding var value: Int
    let onFinish: () -> Void
    @State private var scale: CGFloat = 1.5
    @State private var opacity: Double = 0

    var body: some View {
        ZStack {
            Color(hex: "#0A0000").ignoresSafeArea()
            VStack(spacing: 16) {
                Text(value > 0 ? "\(value)" : "GO!")
                    .font(.system(size: 96, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                    .scaleEffect(scale)
                    .opacity(opacity)
                Text("Get ready...")
                    .font(.system(size: 18))
                    .foregroundColor(Color.white.opacity(0.4))
            }
        }
        .onAppear { tick() }
    }

    private func tick() {
        scale = 1.5; opacity = 0
        withAnimation(.easeOut(duration: 0.3)) { scale = 1.0; opacity = 1.0 }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
            withAnimation(.easeIn(duration: 0.2)) { opacity = 0 }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                if value > 1 {
                    value -= 1
                    tick()
                } else if value == 1 {
                    value = 0
                    tick()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                        onFinish()
                    }
                }
            }
        }
    }
}

// MARK: - Success Overlay
struct SuccessOverlay: View {
    @EnvironmentObject var store: AppStore
    let app: LockedApp
    let repCount: Int
    @State private var ringsExpand = false
    @State private var checkScale: CGFloat = 0
    @State private var textOpacity: Double = 0

    var body: some View {
        ZStack {
            Color(hex: "#0A0000").ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                // Animated check
                ZStack {
                    ForEach(0..<3) { i in
                        Circle()
                            .strokeBorder(
                                app.challengeType.color.opacity(ringsExpand ? 0 : 0.3 - Double(i) * 0.08),
                                lineWidth: 1.5
                            )
                            .frame(width: CGFloat(80 + i * 50), height: CGFloat(80 + i * 50))
                            .scaleEffect(ringsExpand ? CGFloat(2.5 + Double(i) * 0.3) : 1.0)
                            .animation(.easeOut(duration: 1.2).delay(Double(i) * 0.1), value: ringsExpand)
                    }
                    ZStack {
                        Circle()
                            .fill(app.challengeType.color.opacity(0.15))
                            .frame(width: 100, height: 100)
                        Circle()
                            .strokeBorder(app.challengeType.color, lineWidth: 2)
                            .frame(width: 100, height: 100)
                        Image(systemName: "checkmark")
                            .font(.system(size: 44, weight: .bold))
                            .foregroundColor(app.challengeType.color)
                            .scaleEffect(checkScale)
                            .shadow(color: app.challengeType.color.opacity(0.7), radius: 10)
                    }
                }
                .onAppear {
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.6).delay(0.1)) { checkScale = 1.0 }
                    withAnimation { ringsExpand = true }
                    withAnimation(.easeIn(duration: 0.4).delay(0.4)) { textOpacity = 1.0 }
                }

                Spacer().frame(height: 40)

                VStack(spacing: 8) {
                    Text("Unlocked!")
                        .font(.system(size: 36, weight: .black, design: .rounded))
                        .foregroundStyle(LinearGradient(
                            colors: [app.challengeType.color, app.challengeType.color.opacity(0.6)],
                            startPoint: .leading, endPoint: .trailing
                        ))
                    Text("\(repCount) \(app.challengeType.rawValue) completed")
                        .font(.system(size: 16))
                        .foregroundColor(Color.white.opacity(0.5))
                    Text("\(app.appName) is now unlocked")
                        .font(.system(size: 14))
                        .foregroundColor(Color.white.opacity(0.3))
                }
                .opacity(textOpacity)

                Spacer().frame(height: 50)

                // Open app hint
                VStack(spacing: 12) {
                    HStack(spacing: 10) {
                        Image(systemName: app.appIcon)
                            .font(.system(size: 20))
                            .foregroundColor(app.challengeType.color)
                        Text("Now open \(app.appName)")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.white)
                    }
                    .opacity(textOpacity)

                    Button(action: { store.cancelChallenge() }) {
                        Text("Done")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(Color.white.opacity(0.4))
                            .padding(.vertical, 14)
                    }
                }
                .padding(.bottom, 50)
            }
        }
    }
}
