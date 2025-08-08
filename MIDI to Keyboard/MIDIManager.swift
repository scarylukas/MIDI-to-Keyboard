//
//  MIDIManager.swift
//  MIDI to Keyboard
//
//  Created by Łukasz Kamiński on 02/08/2025.
//

import Foundation
import CoreMIDI
import AppKit

class MIDIManager: ObservableObject {
    static let shared = MIDIManager()

    @Published var logs: [String] = []
    @Published var devices: [String] = []

    private var client = MIDIClientRef()
    private var inPort = MIDIPortRef()
    private var connectedSrc: MIDIEndpointRef?
    private var activeNotes: [UInt8] = [] // Przechowywanie naciśniętych klawiszy MIDI

    private init() {
        MIDIClientCreate("MIDIClient" as CFString, nil, nil, &client)
        MIDIInputPortCreate(client, "InputPort" as CFString, midiReadProc, nil, &inPort)
        refreshDevices()
    }

    func refreshDevices() {
        let count = MIDIGetNumberOfSources()
        devices = (0..<count).compactMap { i in
            let src = MIDIGetSource(i)
            var name: Unmanaged<CFString>?
            MIDIObjectGetStringProperty(src, kMIDIPropertyName, &name)
            return name?.takeUnretainedValue() as String?
        }
    }

    func connect(to index: Int) {
        if let src = connectedSrc {
            MIDIPortDisconnectSource(inPort, src)
        }

        let sourceCount = MIDIGetNumberOfSources()
        guard index >= 0 && index < sourceCount else { return }

        let src = MIDIGetSource(index)
        MIDIPortConnectSource(inPort, src, nil)
        connectedSrc = src
        log("✅ Connected to: \(devices[index])")
    }

    func handle(packetList: UnsafePointer<MIDIPacketList>) {
        var packet = packetList.pointee.packet
        for _ in 0..<packetList.pointee.numPackets {
            let status = packet.data.0 & 0xF0
            let note = packet.data.1
            let velocity = packet.data.2

            if status == 0x90 && velocity > 0 {
                activeNotes.append(note) // Dodaj do aktywnych klawiszy
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                    self.processActiveNotes()
                }
            } else if status == 0x80 || (status == 0x90 && velocity == 0) {
                // Zwalnianie klawisza
                if let index = activeNotes.firstIndex(of: note) {
                    activeNotes.remove(at: index)
                }
            }

            packet = MIDIPacketNext(&packet).pointee
        }
    }

    private func processActiveNotes() {
        let settings = AppSettings.shared
        for note in activeNotes {
            if let key = settings.midiNoteToKey[note] {
                log("🎵 Note \(note) → \(key)")
                typeKey(key)
            } else {
                log("⚠️ Note \(note) not assigned")
            }
        }
    }

    private func typeKey(_ key: String) {
        guard let source = CGEventSource(stateID: .hidSystemState) else { return }

        for char in key.utf16 {
            let down = CGEvent(keyboardEventSource: source, virtualKey: 0, keyDown: true)
            let up = CGEvent(keyboardEventSource: source, virtualKey: 0, keyDown: false)
            down?.keyboardSetUnicodeString(stringLength: 1, unicodeString: [char])
            up?.keyboardSetUnicodeString(stringLength: 1, unicodeString: [char])
            down?.post(tap: .cghidEventTap)
            up?.post(tap: .cghidEventTap)
        }
    }

    func log(_ msg: String) {
        DispatchQueue.main.async {
            self.logs.append(msg)
            if self.logs.count > 25 {
                self.logs.removeFirst()
            }
        }
    }
}

// MIDI callback globalny
private let midiReadProc: MIDIReadProc = { packetList, _, _ in
    MIDIManager.shared.handle(packetList: packetList)
}
