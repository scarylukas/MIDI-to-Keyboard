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
            //profiles = ["Domyślny": [36: "1", 37: "!", 38: "2", 39: "@", 40: "3", 41: "4", 42: "$", 43: "5", 44: "%", 45: "6", 46: "^", 47: "7", 48: "8", 49: "*", 50: "9", 51: "(", 52: "0", 53: "q", 54: "Q", 55: "w", 56: "W", 57: "e", 58: "E", 59: "r", 60: "t", 61: "T", 62: "y", 63: "Y", 64: "u", 65: "i", 66: "I", 67: "o", 68: "O", 69: "p", 70: "P", 71: "a", 72: "s", 73: "S", 74: "d", 75: "D", 76: "f", 77: "g", 78: "G", 79: "h", 80: "H", 81: "j", 82: "J", 83: "k", 84: "l", 85: "L", 86: "z", 87: "Z", 88: "x", 89: "c", 90: "C", 91: "v", 92: "V", 93: "b", 94: "B", 95: "n", 96: "m"]]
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


