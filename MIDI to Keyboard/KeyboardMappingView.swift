//
//  KeyboardMappingView.swift
//  MIDI to Keyboard
//
//  Created by Łukasz Kamiński on 02/08/2025.
//

import SwiftUI

struct KeyboardMappingView: View {
    @ObservedObject var settings = AppSettings.shared

    var body: some View {
        VStack(alignment: .leading) {
            Text("Map MIDI notes to keyboard keys")
                .font(.headline)
            ScrollView {
                ForEach(settings.midiNoteToKey.sorted(by: { $0.key < $1.key }), id: \.key) { element in
                    let note = element.key
                    let key = element.value
                    HStack {
                        Text("Note \(note)")
                        Spacer()
                        TextField("Key", text: Binding(
                            get: { key },
                            set: { newVal in settings.midiNoteToKey[note] = newVal }
                        ))
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .frame(width: 60)
                    }
                }
            }
            .frame(maxHeight: 260)
        }
    }
}
