// Services/MotionDetector.swift
// Counts exercise reps using CoreMotion accelerometer
// Works without camera — pure accelerometer detection

import Foundation
import CoreMotion
import Combine

class MotionDetector: ObservableObject {

    // MARK: - Published
    @Published var repCount: Int = 0
    @Published var isDetecting: Bool = false
    @Published var currentPhase: String = "Ready"
    @Published var confidence: Double = 0.0
    @Published var elapsedSeconds: Double = 0.0

    // MARK: - Private
    private let motionManager = CMMotionManager()
    private let pedometer = CMPedometer()
    private var timer: Timer?
    private var startTime: Date?
    private var challengeType: ChallengeType = .pushups

    // Rep detection state machine
    private var lastPeakTime: Date?
    private var isInUpPhase: Bool = false
    private var smoothedAccel: Double = 0.0
    private let smoothingFactor: Double = 0.3
    private var baselineAccel: Double = 0.0
    private var calibrationSamples: [Double] = []
    private var isCalibrated: Bool = false
    private let minRepInterval: TimeInterval = 0.4  // prevent double-counting
    private var peakBuffer: [Double] = []

    // Thresholds per exercise
    private var upThreshold: Double { thresholds.up }
    private var downThreshold: Double { thresholds.down }

    private var thresholds: (up: Double, down: Double) {
        switch challengeType {
        case .pushups:       return (up: 0.35, down: -0.25)
        case .squats:        return (up: 0.30, down: -0.20)
        case .jumpingJacks:  return (up: 0.50, down: -0.30)
        case .situps:        return (up: 0.40, down: -0.25)
        case .plank:         return (up: 0.0, down: 0.0)
        case .steps:         return (up: 0.0, down: 0.0)
        }
    }

    // MARK: - Public Interface

    func start(for challengeType: ChallengeType) {
        self.challengeType = challengeType
        repCount = 0
        elapsedSeconds = 0
        isInUpPhase = false
        smoothedAccel = 0
        calibrationSamples = []
        isCalibrated = false
        startTime = Date()
        isDetecting = true

        switch challengeType {
        case .steps:
            startPedometer()
        case .plank:
            startPlankTimer()
        default:
            startAccelerometer()
        }

        // Elapsed time timer
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            guard let self = self, let start = self.startTime else { return }
            self.elapsedSeconds = Date().timeIntervalSince(start)
        }
    }

    func stop() {
        isDetecting = false
        motionManager.stopAccelerometerUpdates()
        motionManager.stopDeviceMotionUpdates()
        pedometer.stopUpdates()
        timer?.invalidate()
        timer = nil
    }

    var elapsedDuration: Double {
        guard let start = startTime else { return 0 }
        return Date().timeIntervalSince(start)
    }

    // MARK: - Accelerometer (pushups, squats, etc.)

    private func startAccelerometer() {
        guard motionManager.isAccelerometerAvailable else {
            currentPhase = "Accelerometer not available"
            return
        }

        motionManager.accelerometerUpdateInterval = 1.0 / 60.0  // 60Hz
        currentPhase = "Calibrating..."

        motionManager.startAccelerometerUpdates(to: .main) { [weak self] data, _ in
            guard let self = self, let data = data else { return }
            self.processAccelerometerData(data)
        }
    }

    private func processAccelerometerData(_ data: CMAccelerometerData) {
        // Use the axis most relevant to the exercise
        let rawValue = axisValue(from: data)

        // Calibration phase (first 30 samples ~0.5s)
        if !isCalibrated {
            calibrationSamples.append(rawValue)
            if calibrationSamples.count >= 30 {
                baselineAccel = calibrationSamples.reduce(0, +) / Double(calibrationSamples.count)
                isCalibrated = true
                currentPhase = "Go!"
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    self.currentPhase = self.phaseLabel
                }
            }
            return
        }

        // Smooth the signal (low-pass filter)
        let normalized = rawValue - baselineAccel
        smoothedAccel = smoothedAccel * (1 - smoothingFactor) + normalized * smoothingFactor

        // Keep rolling buffer for peak detection
        peakBuffer.append(smoothedAccel)
        if peakBuffer.count > 10 { peakBuffer.removeFirst() }

        // State machine: detect rep cycles
        detectRep()

        // Update confidence visualization
        confidence = min(1.0, abs(smoothedAccel) / upThreshold)
    }

    private func axisValue(from data: CMAccelerometerData) -> Double {
        switch challengeType {
        case .pushups:      return data.acceleration.z   // vertical when phone is on floor
        case .squats:       return data.acceleration.y   // vertical axis
        case .jumpingJacks: return data.acceleration.x   // lateral movement
        case .situps:       return data.acceleration.y   // torso movement
        default:            return data.acceleration.z
        }
    }

    private func detectRep() {
        let now = Date()

        // Prevent counting too fast
        if let last = lastPeakTime, now.timeIntervalSince(last) < minRepInterval { return }

        if !isInUpPhase && smoothedAccel > upThreshold {
            // Going UP (or forward)
            isInUpPhase = true
            currentPhase = phaseUp

        } else if isInUpPhase && smoothedAccel < downThreshold {
            // Coming DOWN — completed one rep
            isInUpPhase = false
            lastPeakTime = now

            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                self.repCount += 1
                self.currentPhase = "✓ \(self.repCount)"

                // Brief feedback
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    self.currentPhase = self.phaseLabel
                }
            }
        }
    }

    // MARK: - Plank Timer

    private func startPlankTimer() {
        currentPhase = "Hold the plank!"
        // For plank, repCount = elapsed seconds
        // The timer already tracks elapsedSeconds — just mirror it
        motionManager.accelerometerUpdateInterval = 0.5
        motionManager.startAccelerometerUpdates(to: .main) { [weak self] data, _ in
            guard let self = self, let data = data else { return }
            // Update repCount to match elapsed seconds
            self.repCount = Int(self.elapsedSeconds)
            self.currentPhase = "Hold! \(Int(self.elapsedSeconds))s"
        }
    }

    // MARK: - Pedometer (steps)

    private func startPedometer() {
        guard CMPedometer.isStepCountingAvailable() else {
            currentPhase = "Pedometer not available"
            return
        }
        currentPhase = "Start walking!"
        pedometer.startUpdates(from: Date()) { [weak self] data, _ in
            guard let self = self, let data = data else { return }
            DispatchQueue.main.async {
                self.repCount = data.numberOfSteps.intValue
                self.currentPhase = "\(self.repCount) steps"
            }
        }
    }

    // MARK: - Labels

    private var phaseLabel: String {
        switch challengeType {
        case .pushups:      return "Go down ↓"
        case .squats:       return "Squat down ↓"
        case .jumpingJacks: return "Jump!"
        case .situps:       return "Go up ↑"
        case .plank:        return "Hold..."
        case .steps:        return "Walk!"
        }
    }

    private var phaseUp: String {
        switch challengeType {
        case .pushups:  return "Push up ↑"
        case .squats:   return "Stand up ↑"
        case .situps:   return "Down ↓"
        default:        return "Keep going!"
        }
    }
}
