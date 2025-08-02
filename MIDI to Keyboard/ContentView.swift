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
        VStack(spacing: 10) {
            Text("🎹 MIDI to Keyboard ")
                .font(.title)
                .padding(.top)
            Text("Created by Łukasz Kamiński, lukas@scaryteam.de")
                .font(.headline)
            Text("Development version ")
                .font(.headline)
            
            Picker("Choose MIDI interface:", selection: $settings.selectedMidiIndex) {
                ForEach(Array(midi.devices.enumerated()), id: \.offset) { index, name in
                    Text(name).tag(index)
                }
            }
            HStack {
                Button("➕ Add note") {
                    let next = (settings.midiNoteToKey.keys.max() ?? 35) + 1
                    settings.midiNoteToKey[next] = ""
                }
                Button("➖ Remove last note") {
                    if let lastKey = settings.midiNoteToKey.keys.max() {
                        settings.midiNoteToKey.removeValue(forKey: lastKey)
                    }
                }
                Button("Map notes to Roblox game") {
                    let convertedNotes = RobloxNotes.reduce(into: [UInt8: String]()) { result, item in
                        result[UInt8(item.key)] = item.value
                    }
                    
                    settings.midiNoteToKey.merge(convertedNotes) { current, _ in current }
                }
                Button("➖ Remove all notes") {
                    settings.midiNoteToKey.removeAll()
                }
            
                //.onChange(of: settings.selectedMidiIndex) { _ in
                //    midi.connect(to: settings.selectedMidiIndex)
                //}
                .onChange(of: settings.selectedMidiIndex) {
                    midi.connect(to: settings.selectedMidiIndex)
                }
            }
                Divider()
                
                KeyboardMappingView()
                
                Divider()
                
                List(midi.logs.reversed(), id: \.self) {
                    Text($0).font(.system(.body, design: .monospaced))
                }
            }
            .padding()
            .frame(minWidth: 100, minHeight: 200)
            .onAppear {
                midi.refreshDevices()
                midi.connect(to: settings.selectedMidiIndex)
            }
        }
    }

