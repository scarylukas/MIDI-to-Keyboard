//
//  ContentView.swift
//  MIDI to Keyboard
//
//  Created by Łukasz Kamiński on 02/08/2025.
//

import SwiftUI


struct ContentView: View {
    @ObservedObject var midi = MIDIManager.shared
    @ObservedObject var settings = AppSettings.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text("MIDI to Keyboard")
                    .font(.largeTitle)
                    .fontWeight(.semibold)
                Text("Play keyboard-driven games with a MIDI controller.")
                    .foregroundStyle(.secondary)
            }

            GroupBox("Permissions") {
                VStack(alignment: .leading, spacing: 10) {
                    Label(
                        midi.accessibilityGranted ? "Accessibility access is enabled." : "Accessibility access is required to send keystrokes.",
                        systemImage: midi.accessibilityGranted ? "checkmark.shield.fill" : "exclamationmark.triangle.fill"
                    )
                    .foregroundStyle(midi.accessibilityGranted ? .green : .orange)

                    HStack {
                        Button("Request Access") {
                            midi.requestAccessibilityPermission()
                        }
                        Button("Open Accessibility Settings") {
                            midi.openAccessibilitySettings()
                        }
                    }
                }
            }

            GroupBox("Target Application") {
                VStack(alignment: .leading, spacing: 10) {
                    Picker("Running Applications", selection: $settings.targetBundleIdentifier) {
                        Text("Select an application").tag("")
                        ForEach(midi.runningApps) { app in
                            Text("\(app.name) (\(app.bundleIdentifier))").tag(app.bundleIdentifier)
                        }
                    }

                    TextField("Bundle identifier", text: $settings.targetBundleIdentifier)
                        .textFieldStyle(.roundedBorder)

                    HStack {
                        Button("Use Frontmost App") {
                            midi.assignFrontmostAppAsTarget()
                        }
                        Button("Refresh Running Apps") {
                            midi.refreshRunningApps()
                        }
                    }

                    Toggle("Send keystrokes only to the selected application", isOn: $settings.sendOnlyToTargetApp)
                    Toggle("Require the selected application to be frontmost", isOn: $settings.requireTargetAppToBeFrontmost)

                    if let frontmostApp = midi.frontmostApp {
                        Text("Frontmost app: \(frontmostApp.name) (\(frontmostApp.bundleIdentifier))")
                            .foregroundStyle(.secondary)
                    } else {
                        Text("Frontmost app: unavailable")
                            .foregroundStyle(.secondary)
                    }
                }
            }

            GroupBox("MIDI Input") {
                VStack(alignment: .leading, spacing: 10) {
                    Picker("Input Device", selection: $settings.selectedMidiIndex) {
                        ForEach(Array(midi.devices.enumerated()), id: \.offset) { index, name in
                            Text(name).tag(index)
                        }
                    }
                    .onChange(of: settings.selectedMidiIndex) {
                        midi.connect(to: settings.selectedMidiIndex)
                    }

                    HStack {
                        Button("Refresh MIDI Devices") {
                            midi.refreshDevices()
                        }
                        Button("Reconnect") {
                            midi.connect(to: settings.selectedMidiIndex)
                        }
                    }
                }
            }

            GroupBox("Keyboard Mapping") {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Button("Add Note") {
                            let next = (settings.midiNoteToKey.keys.max() ?? 35) + 1
                            settings.midiNoteToKey[next] = ""
                        }
                        Button("Remove Last Note") {
                            if let lastKey = settings.midiNoteToKey.keys.max() {
                                settings.midiNoteToKey.removeValue(forKey: lastKey)
                            }
                        }
                        Button("Apply Roblox Preset") {
                            let convertedNotes = RobloxNotes.reduce(into: [UInt8: String]()) { result, item in
                                result[UInt8(item.key)] = item.value
                            }

                            settings.midiNoteToKey.merge(convertedNotes) { _, new in new }
                        }
                        Button("Clear Mapping") {
                            settings.midiNoteToKey.removeAll()
                        }
                    }

                    KeyboardMappingView()
                }
            }

            GroupBox("Activity Log") {
                List(midi.logs.reversed(), id: \.self) {
                    Text($0).font(.system(.body, design: .monospaced))
                }
            }

        }
        .padding(20)
        .frame(minWidth: 760, minHeight: 720)
        .onAppear {
            midi.refreshDevices()
            midi.refreshRunningApps()
            midi.refreshAccessibilityStatus()
            midi.connect(to: settings.selectedMidiIndex)
        }
    }
}
