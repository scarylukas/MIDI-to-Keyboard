//
//  SettingModel.swift
//  MIDI to Keyboard
//
//  Created by Łukasz Kamiński on 02/08/2025.
//

import Foundation
import Combine

class AppSettings: ObservableObject {
    static let shared = AppSettings()

    @Published var selectedMidiIndex: Int {
        didSet {
            UserDefaults.standard.set(selectedMidiIndex, forKey: "selectedMidiIndex")
        }
    }

    @Published var selectedProfile: String {
        didSet {
            saveProfiles()
        }
    }

    @Published var profiles: [String: [UInt8: String]] {
        didSet {
            saveProfiles()
        }
    }

    var midiNoteToKey: [UInt8: String] {
        get { profiles[selectedProfile] ?? [:] }
        set {
            profiles[selectedProfile] = newValue
            saveProfiles()
        }
    }

    private init() {
        selectedMidiIndex = UserDefaults.standard.integer(forKey: "selectedMidiIndex")

        if let data = UserDefaults.standard.data(forKey: "midiProfiles"),
           let decoded = try? JSONDecoder().decode([String: [UInt8: String]].self, from: data) {
            profiles = decoded
        } else {
            profiles = ["Domyślny": [60: "a"]]
        }

        selectedProfile = UserDefaults.standard.string(forKey: "selectedProfile") ?? "Domyślny"
        if profiles[selectedProfile] == nil {
            selectedProfile = profiles.keys.first ?? "Domyślny"
        }
    }

    func addProfile(named name: String) {
        guard !profiles.keys.contains(name) else { return }
        profiles[name] = [:]
        selectedProfile = name
        saveProfiles()
    }

    private func saveProfiles() {
        if let data = try? JSONEncoder().encode(profiles) {
            UserDefaults.standard.set(data, forKey: "midiProfiles")
        }
        UserDefaults.standard.set(selectedProfile, forKey: "selectedProfile")
    }
}


