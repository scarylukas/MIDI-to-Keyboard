//
//  MIDIManager.swift
//  MIDI to Keyboard
//
//  Created by Łukasz Kamiński on 02/08/2025.
//
/*
import Foundation
import CoreMIDI
import AppKit
import ApplicationServices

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
*/

import Foundation
import CoreMIDI
import AppKit
import ApplicationServices

// Definicje kodów klawiszy
//let kVK_ANSI_A: CGKeyCode = 0x00
//let kVK_ANSI_B: CGKeyCode = 0x0B
// Dodaj inne kody klawiszy, które są Ci potrzebne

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
/*
    private func processActiveNotes() {
        let settings = AppSettings.shared
        let keyMap: [String: CGKeyCode] = [
            "A": kVK_ANSI_A,
            "B": kVK_ANSI_B,
            // Dodaj inne mapowania klawiszy tutaj
        ]

        for note in activeNotes {
            if let keyName = settings.midiNoteToKey[note], let keyCode = keyMap[keyName] {
                log("🎵 Note \(note) → KeyCode \(keyCode)")
                simulateKeyPress(keyCode: keyCode)
            } else {
                log("⚠️ Note \(note) not assigned")
            }
        }
    }
*/
    private func processActiveNotes() {
        let settings = AppSettings.shared

        for note in activeNotes {
            if let keyName = settings.midiNoteToKey[note] {
                if let keyCode = keyMapLowercaseAndNumbers[keyName] {
                    log("🎵 Note \(note) → Lowercase/Number \(keyName)")
                    simulateKeyPress(keyCode: keyCode)
                } else if let (keyCode, withShift) = keyMapUppercaseAndSpecial[keyName] {
                    log("🎵 Note \(note) → Uppercase/Special \(keyName)")
                    simulateKeyPress(keyCode: keyCode, withShift: withShift)
                } else {
                    log("⚠️ Note \(note) not assigned")
                }
            }
        }
    }
/*
    private func simulateKeyPress(keyCode: CGKeyCode) {
        guard let source = CGEventSource(stateID: .combinedSessionState) else { return }

        let keyDownEvent = CGEvent(keyboardEventSource: source, virtualKey: keyCode, keyDown: true)
        let keyUpEvent = CGEvent(keyboardEventSource: source, virtualKey: keyCode, keyDown: false)

        keyDownEvent?.post(tap: .cghidEventTap)
        keyUpEvent?.post(tap: .cghidEventTap)
    }
*/
    func simulateKeyPress(keyCode: CGKeyCode, withShift: Bool = false) {
        guard let source = CGEventSource(stateID: .combinedSessionState) else { return }

        if withShift {
            let shiftDown = CGEvent(keyboardEventSource: source, virtualKey: CGKeyCode(kVK_Shift), keyDown: true)
            shiftDown?.post(tap: .cghidEventTap)
        }

        let keyDownEvent = CGEvent(keyboardEventSource: source, virtualKey: keyCode, keyDown: true)
        let keyUpEvent = CGEvent(keyboardEventSource: source, virtualKey: keyCode, keyDown: false)
        
        keyDownEvent?.post(tap: .cghidEventTap)
        keyUpEvent?.post(tap: .cghidEventTap)

        if withShift {
            let shiftUp = CGEvent(keyboardEventSource: source, virtualKey: CGKeyCode(kVK_Shift), keyDown: false)
            shiftUp?.post(tap: .cghidEventTap)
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
