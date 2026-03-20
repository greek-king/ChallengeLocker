// Views/AddEditSheets.swift
import SwiftUI

// MARK: - Add App Sheet
struct AddAppSheet: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) var dismiss

    @State private var selectedApp: PopularApp? = nil
    @State private var customName = ""
    @State private var selectedChallenge: ChallengeType = .pushups
    @State private var requiredCount: Int = 10
    @State private var showCustom = false

    var body: some View {
        NavigationView {
            ZStack {
                Color.black.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {

                        // Popular apps
                        VStack(alignment: .leading, spacing: 10) {
                            Text("POPULAR APPS")
                                .font(.system(size: 10, weight: .black))
                                .foregroundColor(Color(hex: "#FF3B30").opacity(0.5))
                                .tracking(1.5)

                            LazyVGrid(
                                columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 2),
                                spacing: 10
                            ) {
                                ForEach(PopularApp.all) { app in
                                    PopularAppButton(
                                        app: app,
                                        isSelected: selectedApp?.id == app.id
                                    ) {
                                        selectedApp = app
                                        customName = app.name
                                        showCustom = false
                                    }
                                }

                                // Custom option
                                Button(action: { showCustom = true; selectedApp = nil }) {
                                    HStack(spacing: 10) {
                                        Image(systemName: "plus.app.fill")
                                            .font(.system(size: 18))
                                            .foregroundColor(Color.white.opacity(0.4))
                                        Text("Custom")
                                            .font(.system(size: 13, weight: .semibold))
                                            .foregroundColor(Color.white.opacity(0.5))
                                        Spacer()
                                    }
                                    .padding(12)
                                    .background(
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(showCustom ? Color.white.opacity(0.08) : Color.white.opacity(0.03))
                                            .overlay(RoundedRectangle(cornerRadius: 12)
                                                .strokeBorder(
                                                    showCustom ? Color.white.opacity(0.3) : Color.white.opacity(0.06),
                                                    lineWidth: showCustom ? 1 : 0.5
                                                ))
                                    )
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }

                        // Custom name field
                        if showCustom {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("APP NAME")
                                    .font(.system(size: 10, weight: .black))
                                    .foregroundColor(Color(hex: "#FF3B30").opacity(0.5))
                                    .tracking(1.5)
                                TextField("e.g. My Game App", text: $customName)
                                    .font(.system(size: 15))
                                    .foregroundColor(.white)
                                    .tint(Color(hex: "#FF3B30"))
                                    .padding(14)
                                    .background(RoundedRectangle(cornerRadius: 12)
                                        .fill(Color.white.opacity(0.04))
                                        .overlay(RoundedRectangle(cornerRadius: 12)
                                            .strokeBorder(Color(hex: "#FF3B30").opacity(0.2), lineWidth: 0.5)))
                            }
                        }

                        // Challenge type
                        VStack(alignment: .leading, spacing: 10) {
                            Text("CHALLENGE TYPE")
                                .font(.system(size: 10, weight: .black))
                                .foregroundColor(Color(hex: "#FF3B30").opacity(0.5))
                                .tracking(1.5)

                            LazyVGrid(
                                columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3),
                                spacing: 8
                            ) {
                                ForEach(ChallengeType.allCases, id: \.self) { type in
                                    ChallengeTypeButton(
                                        type: type,
                                        isSelected: selectedChallenge == type
                                    ) {
                                        selectedChallenge = type
                                        requiredCount = type.defaultCount
                                    }
                                }
                            }
                        }

                        // Rep count
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Text("REQUIRED \(selectedChallenge.isTimeBased ? "SECONDS" : "REPS")")
                                    .font(.system(size: 10, weight: .black))
                                    .foregroundColor(Color(hex: "#FF3B30").opacity(0.5))
                                    .tracking(1.5)
                                Spacer()
                                Text("\(requiredCount)")
                                    .font(.system(size: 22, weight: .black, design: .rounded))
                                    .foregroundColor(Color(hex: "#FF3B30"))
                            }

                            Slider(value: Binding(
                                get: { Double(requiredCount) },
                                set: { requiredCount = Int($0) }
                            ), in: 1...100, step: 1)
                            .tint(Color(hex: "#FF3B30"))

                            HStack {
                                Text("Easy: \(selectedChallenge.defaultCount / 2)")
                                Spacer()
                                Text("Hard: \(selectedChallenge.defaultCount * 3)")
                            }
                            .font(.system(size: 11))
                            .foregroundColor(Color.white.opacity(0.2))
                        }

                        // Detection note
                        HStack(spacing: 8) {
                            Image(systemName: "info.circle.fill")
                                .font(.system(size: 13))
                                .foregroundColor(Color(hex: "#FF3B30").opacity(0.4))
                            Text(selectedChallenge.detectionNote)
                                .font(.system(size: 12))
                                .foregroundColor(Color.white.opacity(0.3))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(12)
                        .background(RoundedRectangle(cornerRadius: 10)
                            .fill(Color(hex: "#FF3B30").opacity(0.04))
                            .overlay(RoundedRectangle(cornerRadius: 10)
                                .strokeBorder(Color(hex: "#FF3B30").opacity(0.08), lineWidth: 0.5)))

                        // Add button
                        Button(action: addApp) {
                            Text("Add App")
                                .font(.system(size: 16, weight: .black))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(LinearGradient(
                                            colors: [Color(hex: "#8B0000"), Color(hex: "#FF3B30")],
                                            startPoint: .leading, endPoint: .trailing
                                        ))
                                        .shadow(color: Color(hex: "#FF3B30").opacity(0.4), radius: 12)
                                )
                        }
                        .disabled(customName.isEmpty && selectedApp == nil)
                        .opacity((customName.isEmpty && selectedApp == nil) ? 0.4 : 1.0)

                        Spacer().frame(height: 20)
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Add App to Lock")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(Color(hex: "#FF3B30").opacity(0.7))
                }
            }
        }
    }

    private func addApp() {
        let name = selectedApp?.name ?? customName
        let bundleID = selectedApp?.bundleID ?? "com.custom.\(name.lowercased().replacingOccurrences(of: " ", with: ""))"
        let icon = selectedApp?.icon ?? "app.fill"

        let newApp = LockedApp(
            appName: name,
            appBundleID: bundleID,
            appIcon: icon,
            challengeType: selectedChallenge,
            requiredCount: requiredCount
        )
        store.addApp(newApp)
        dismiss()
    }
}

// MARK: - Edit App Sheet
struct EditAppSheet: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) var dismiss
    var app: LockedApp

    @State private var selectedChallenge: ChallengeType
    @State private var requiredCount: Int

    init(app: LockedApp) {
        self.app = app
        _selectedChallenge = State(initialValue: app.challengeType)
        _requiredCount = State(initialValue: app.requiredCount)
    }

    var body: some View {
        NavigationView {
            ZStack {
                Color.black.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 20) {

                        // App info header
                        HStack(spacing: 14) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(app.challengeType.color.opacity(0.15))
                                    .frame(width: 56, height: 56)
                                Image(systemName: app.appIcon)
                                    .font(.system(size: 24))
                                    .foregroundColor(app.challengeType.color)
                            }
                            VStack(alignment: .leading, spacing: 4) {
                                Text(app.appName)
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(.white)
                                Text("\(app.totalUnlocks) unlocks so far")
                                    .font(.system(size: 13))
                                    .foregroundColor(Color.white.opacity(0.35))
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)

                        // Challenge type
                        VStack(alignment: .leading, spacing: 10) {
                            Text("CHALLENGE TYPE")
                                .font(.system(size: 10, weight: .black))
                                .foregroundColor(Color(hex: "#FF3B30").opacity(0.5))
                                .tracking(1.5)
                            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 8) {
                                ForEach(ChallengeType.allCases, id: \.self) { type in
                                    ChallengeTypeButton(type: type, isSelected: selectedChallenge == type) {
                                        selectedChallenge = type
                                        requiredCount = type.defaultCount
                                    }
                                }
                            }
                        }

                        // Rep count
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Text("REQUIRED \(selectedChallenge.isTimeBased ? "SECONDS" : "REPS")")
                                    .font(.system(size: 10, weight: .black))
                                    .foregroundColor(Color(hex: "#FF3B30").opacity(0.5))
                                    .tracking(1.5)
                                Spacer()
                                Text("\(requiredCount)")
                                    .font(.system(size: 22, weight: .black, design: .rounded))
                                    .foregroundColor(Color(hex: "#FF3B30"))
                            }
                            Slider(value: Binding(
                                get: { Double(requiredCount) },
                                set: { requiredCount = Int($0) }
                            ), in: 1...100, step: 1)
                            .tint(Color(hex: "#FF3B30"))
                        }

                        // Save
                        Button(action: saveChanges) {
                            Text("Save Changes")
                                .font(.system(size: 16, weight: .black))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(RoundedRectangle(cornerRadius: 16)
                                    .fill(LinearGradient(
                                        colors: [Color(hex: "#8B0000"), Color(hex: "#FF3B30")],
                                        startPoint: .leading, endPoint: .trailing
                                    )))
                        }
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Edit \(app.appName)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }.foregroundColor(Color(hex: "#FF3B30").opacity(0.7))
                }
            }
        }
    }

    private func saveChanges() {
        var updated = app
        updated = LockedApp(
            id: app.id,
            appName: app.appName,
            appBundleID: app.appBundleID,
            appIcon: app.appIcon,
            challengeType: selectedChallenge,
            requiredCount: requiredCount
        )
        store.updateApp(updated)
        dismiss()
    }
}

// MARK: - Popular App Button
struct PopularAppButton: View {
    let app: PopularApp
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: app.icon)
                    .font(.system(size: 18))
                    .foregroundColor(isSelected ? Color(hex: "#FF3B30") : Color.white.opacity(0.5))
                    .frame(width: 24)
                Text(app.name)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(isSelected ? .white : Color.white.opacity(0.5))
                Spacer()
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 14))
                        .foregroundColor(Color(hex: "#FF3B30"))
                }
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Color(hex: "#FF3B30").opacity(0.1) : Color.white.opacity(0.03))
                    .overlay(RoundedRectangle(cornerRadius: 12)
                        .strokeBorder(
                            isSelected ? Color(hex: "#FF3B30").opacity(0.4) : Color.white.opacity(0.06),
                            lineWidth: isSelected ? 1 : 0.5
                        ))
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Challenge Type Button
struct ChallengeTypeButton: View {
    let type: ChallengeType
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: type.icon)
                    .font(.system(size: isSelected ? 22 : 18))
                    .foregroundColor(isSelected ? type.color : Color.white.opacity(0.3))
                    .shadow(color: isSelected ? type.color.opacity(0.5) : .clear, radius: 4)
                Text(type.rawValue.components(separatedBy: " ").first ?? type.rawValue)
                    .font(.system(size: 9, weight: .bold))
                    .foregroundColor(isSelected ? type.color : Color.white.opacity(0.25))
                    .tracking(0.5)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? type.color.opacity(0.1) : Color.white.opacity(0.03))
                    .overlay(RoundedRectangle(cornerRadius: 12)
                        .strokeBorder(
                            isSelected ? type.color.opacity(0.4) : Color.white.opacity(0.06),
                            lineWidth: isSelected ? 1 : 0.5
                        ))
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}
