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
    private var activeNotes: Set<UInt8> = []
    private var pressedKeys: Set<CGKeyCode> = []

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
                // Note on
                if !activeNotes.contains(note) {
                    activeNotes.insert(note)
                    processNoteOn(note: note)
                }
            } else if status == 0x80 || (status == 0x90 && velocity == 0) {
                // Note off
                if activeNotes.contains(note) {
                    activeNotes.remove(note)
                    processNoteOff(note: note)
                }
            }

            packet = MIDIPacketNext(&packet).pointee
        }
    }

    private func processNoteOn(note: UInt8) {
        let settings = AppSettings.shared

        if let keyName = settings.midiNoteToKey[note] {
            if let keyCode = keyMapLowercaseAndNumbers[keyName], !pressedKeys.contains(keyCode) {
                log("🎵 Note \(note) → Lowercase/Number \(keyName)")
                simulateKeyPress(keyCode: keyCode, keyDown: true)
                pressedKeys.insert(keyCode)
            } else if let (keyCode, withShift) = keyMapUppercaseAndSpecial[keyName], !pressedKeys.contains(keyCode) {
                log("🎵 Note \(note) → Uppercase/Special \(keyName)")
                simulateKeyPress(keyCode: keyCode, keyDown: true, withShift: withShift)
                pressedKeys.insert(keyCode)
            } else {
                log("⚠️ Note \(note) not assigned")
            }
        }
    }

    private func processNoteOff(note: UInt8) {
        let settings = AppSettings.shared

        if let keyName = settings.midiNoteToKey[note] {
            if let keyCode = keyMapLowercaseAndNumbers[keyName], pressedKeys.contains(keyCode) {
                simulateKeyPress(keyCode: keyCode, keyDown: false)
                pressedKeys.remove(keyCode)
            } else if let (keyCode, withShift) = keyMapUppercaseAndSpecial[keyName], pressedKeys.contains(keyCode) {
                simulateKeyPress(keyCode: keyCode, keyDown: false, withShift: withShift)
                pressedKeys.remove(keyCode)
            }
        }
    }

    func simulateKeyPress(keyCode: CGKeyCode, keyDown: Bool, withShift: Bool = false) {
        guard let source = CGEventSource(stateID: .combinedSessionState) else { return }

        // Handle the shift key if necessary
        if withShift {
            let shiftEvent = CGEvent(keyboardEventSource: source, virtualKey: CGKeyCode(kVK_Shift), keyDown: keyDown)
            shiftEvent?.post(tap: .cghidEventTap)
        }

        // Create and post the key event
        let keyEvent = CGEvent(keyboardEventSource: source, virtualKey: keyCode, keyDown: keyDown)
        keyEvent?.post(tap: .cghidEventTap)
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


private let midiReadProc: MIDIReadProc = { packetList, _, _ in
    MIDIManager.shared.handle(packetList: packetList)
}
*/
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
    private var activeNotes: Set<UInt8> = [] // Store active MIDI notes
    private var pressedKeys: Set<CGKeyCode> = [] // Track pressed keys
    private var shiftActive: Bool = false // Track shift key state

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
                // Note on
                if !activeNotes.contains(note) {
                    activeNotes.insert(note)
                    processNoteOn(note: note)
                }
            } else if status == 0x80 || (status == 0x90 && velocity == 0) {
                // Note off
                if activeNotes.contains(note) {
                    activeNotes.remove(note)
                    processNoteOff(note: note)
                }
            }

            packet = MIDIPacketNext(&packet).pointee
        }
    }

    private func processNoteOn(note: UInt8) {
        let settings = AppSettings.shared

        if let keyName = settings.midiNoteToKey[note] {
            if let keyCode = keyMapLowercaseAndNumbers[keyName], !pressedKeys.contains(keyCode) {
                log("🎵 Note \(note) → Lowercase/Number \(keyName)")
                if shiftActive {
                    // Release shift if previously active
                    simulateShiftKey(keyDown: false)
                }
                simulateKeyPress(keyCode: keyCode, keyDown: true)
                pressedKeys.insert(keyCode)
            } else if let (keyCode, withShift) = keyMapUppercaseAndSpecial[keyName], !pressedKeys.contains(keyCode) {
                log("🎵 Note \(note) → Uppercase/Special \(keyName)")
                if withShift && !shiftActive {
                    // Activate shift if needed
                    simulateShiftKey(keyDown: true)
                }
                simulateKeyPress(keyCode: keyCode, keyDown: true)
                pressedKeys.insert(keyCode)
            } else {
                log("⚠️ Note \(note) not assigned")
            }
        }
    }

    private func processNoteOff(note: UInt8) {
        let settings = AppSettings.shared

        if let keyName = settings.midiNoteToKey[note] {
            if let keyCode = keyMapLowercaseAndNumbers[keyName], pressedKeys.contains(keyCode) {
                simulateKeyPress(keyCode: keyCode, keyDown: false)
                pressedKeys.remove(keyCode)
            } else if let (keyCode, withShift) = keyMapUppercaseAndSpecial[keyName], pressedKeys.contains(keyCode) {
                simulateKeyPress(keyCode: keyCode, keyDown: false)
                pressedKeys.remove(keyCode)
                if withShift && shiftActive {
                    // Deactivate shift if it was used
                    simulateShiftKey(keyDown: false)
                }
            }
        }
    }

    func simulateKeyPress(keyCode: CGKeyCode, keyDown: Bool) {
        guard let source = CGEventSource(stateID: .combinedSessionState) else { return }

        let keyEvent = CGEvent(keyboardEventSource: source, virtualKey: keyCode, keyDown: keyDown)
        keyEvent?.post(tap: .cghidEventTap)
    }

    func simulateShiftKey(keyDown: Bool) {
        guard let source = CGEventSource(stateID: .combinedSessionState) else { return }
        
        let shiftEvent = CGEvent(keyboardEventSource: source, virtualKey: CGKeyCode(kVK_Shift), keyDown: keyDown)
        shiftEvent?.post(tap: .cghidEventTap)

        shiftActive = keyDown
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

// MIDI callback global
private let midiReadProc: MIDIReadProc = { packetList, _, _ in
    MIDIManager.shared.handle(packetList: packetList)
}

