//
//  MIDIManager.swift
//  MIDI to Keyboard
//
//  Created by Łukasz Kamiński on 02/08/2025.
//
import Foundation
import CoreMIDI
import AppKit
import ApplicationServices

struct RunningAppInfo: Identifiable, Hashable {
    let bundleIdentifier: String
    let name: String
    let processIdentifier: pid_t

    var id: String { bundleIdentifier }
}

private enum DispatchTarget {
    case global
    case targeted(pid_t)
}

class MIDIManager: ObservableObject {
    static let shared = MIDIManager()

    @Published var logs: [String] = []
    @Published var devices: [String] = []
    @Published var runningApps: [RunningAppInfo] = []
    @Published var frontmostApp: RunningAppInfo?
    @Published var accessibilityGranted = false

    private var client = MIDIClientRef()
    private var inPort = MIDIPortRef()
    private var connectedSrc: MIDIEndpointRef?
    private var activeNotes: Set<UInt8> = []
    private var pressedKeys: Set<CGKeyCode> = []
    private var pressedKeyTargets: [CGKeyCode: pid_t] = [:]
    private var shiftActive = false
    private var shiftTargetPid: pid_t?
    private var workspaceObservers: [NSObjectProtocol] = []

    private init() {
        MIDIClientCreate("MIDIClient" as CFString, nil, nil, &client)
        MIDIInputPortCreate(client, "InputPort" as CFString, midiReadProc, nil, &inPort)
        refreshDevices()
        refreshAccessibilityStatus()
        refreshRunningApps()
        startObservingWorkspace()
    }

    deinit {
        workspaceObservers.forEach(NSWorkspace.shared.notificationCenter.removeObserver)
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

    func refreshAccessibilityStatus() {
        DispatchQueue.main.async {
            self.accessibilityGranted = AXIsProcessTrusted()
        }
    }

    func requestAccessibilityPermission() {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
        let granted = AXIsProcessTrustedWithOptions(options)
        DispatchQueue.main.async {
            self.accessibilityGranted = granted
        }
    }

    func openAccessibilitySettings() {
        guard let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") else {
            return
        }

        NSWorkspace.shared.open(url)
    }

    func assignFrontmostAppAsTarget() {
        guard let bundleIdentifier = frontmostApp?.bundleIdentifier else { return }
        AppSettings.shared.targetBundleIdentifier = bundleIdentifier
    }

    func refreshRunningApps() {
        let apps = NSWorkspace.shared.runningApplications
            .filter { app in
                app.activationPolicy == .regular &&
                app.bundleIdentifier?.isEmpty == false &&
                app.localizedName?.isEmpty == false &&
                !app.isTerminated
            }
            .compactMap { app -> RunningAppInfo? in
                guard let bundleIdentifier = app.bundleIdentifier,
                      let localizedName = app.localizedName else {
                    return nil
                }

                return RunningAppInfo(
                    bundleIdentifier: bundleIdentifier,
                    name: localizedName,
                    processIdentifier: app.processIdentifier
                )
            }
            .sorted { lhs, rhs in
                lhs.name.localizedCaseInsensitiveCompare(rhs.name) == .orderedAscending
            }

        DispatchQueue.main.async {
            self.runningApps = apps
            self.frontmostApp = apps.first(where: { $0.processIdentifier == NSWorkspace.shared.frontmostApplication?.processIdentifier })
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
            guard accessibilityGranted else {
                log("Accessibility access is required before keystrokes can be sent.")
                return
            }

            if let keyCode = keyMapLowercaseAndNumbers[keyName], !pressedKeys.contains(keyCode) {
                guard let dispatchTarget = dispatchTargetForKeyDown() else { return }
                log("Note \(note) -> Key \(keyName)")
                if shiftActive {
                    simulateShiftKey(keyDown: false, targetPid: shiftTargetPid)
                }
                let targetPid = pid(from: dispatchTarget)
                simulateKeyPress(keyCode: keyCode, keyDown: true, targetPid: targetPid)
                pressedKeys.insert(keyCode)
                if let targetPid {
                    pressedKeyTargets[keyCode] = targetPid
                } else {
                    pressedKeyTargets.removeValue(forKey: keyCode)
                }
            } else if let (keyCode, withShift) = keyMapUppercaseAndSpecial[keyName], !pressedKeys.contains(keyCode) {
                guard let dispatchTarget = dispatchTargetForKeyDown() else { return }
                log("Note \(note) -> Key \(keyName)")
                let targetPid = pid(from: dispatchTarget)
                if withShift && !shiftActive {
                    simulateShiftKey(keyDown: true, targetPid: targetPid)
                }
                simulateKeyPress(keyCode: keyCode, keyDown: true, targetPid: targetPid)
                pressedKeys.insert(keyCode)
                if let targetPid {
                    pressedKeyTargets[keyCode] = targetPid
                } else {
                    pressedKeyTargets.removeValue(forKey: keyCode)
                }
            } else {
                log("Note \(note) is not assigned.")
            }
        }
    }

    private func processNoteOff(note: UInt8) {
        let settings = AppSettings.shared

        if let keyName = settings.midiNoteToKey[note] {
            if let keyCode = keyMapLowercaseAndNumbers[keyName], pressedKeys.contains(keyCode) {
                let targetPid = targetPidForKeyUp(keyCode: keyCode)
                simulateKeyPress(keyCode: keyCode, keyDown: false, targetPid: targetPid)
                pressedKeys.remove(keyCode)
                pressedKeyTargets.removeValue(forKey: keyCode)
            } else if let (keyCode, withShift) = keyMapUppercaseAndSpecial[keyName], pressedKeys.contains(keyCode) {
                let targetPid = targetPidForKeyUp(keyCode: keyCode)
                simulateKeyPress(keyCode: keyCode, keyDown: false, targetPid: targetPid)
                pressedKeys.remove(keyCode)
                pressedKeyTargets.removeValue(forKey: keyCode)
                if withShift && shiftActive {
                    simulateShiftKey(keyDown: false, targetPid: shiftTargetPid)
                }
            }
        }
    }

    func simulateKeyPress(keyCode: CGKeyCode, keyDown: Bool, targetPid: pid_t?) {
        guard let source = CGEventSource(stateID: .combinedSessionState) else { return }

        let keyEvent = CGEvent(keyboardEventSource: source, virtualKey: keyCode, keyDown: keyDown)
        post(event: keyEvent, targetPid: targetPid)
    }

    func simulateShiftKey(keyDown: Bool, targetPid: pid_t?) {
        guard let source = CGEventSource(stateID: .combinedSessionState) else { return }

        let shiftEvent = CGEvent(keyboardEventSource: source, virtualKey: CGKeyCode(kVK_Shift), keyDown: keyDown)
        post(event: shiftEvent, targetPid: targetPid)

        shiftActive = keyDown
        shiftTargetPid = keyDown ? targetPid : nil
    }

    func log(_ msg: String) {
        DispatchQueue.main.async {
            if self.logs.last == msg { return }

            self.logs.append(msg)
            if self.logs.count > 25 {
                self.logs.removeFirst()
            }
        }
    }

    private func startObservingWorkspace() {
        let center = NSWorkspace.shared.notificationCenter

        workspaceObservers.append(
            center.addObserver(
                forName: NSWorkspace.didActivateApplicationNotification,
                object: nil,
                queue: .main
            ) { [weak self] _ in
                self?.refreshRunningApps()
                self?.refreshAccessibilityStatus()
            }
        )

        workspaceObservers.append(
            center.addObserver(
                forName: NSWorkspace.didLaunchApplicationNotification,
                object: nil,
                queue: .main
            ) { [weak self] _ in
                self?.refreshRunningApps()
            }
        )

        workspaceObservers.append(
            center.addObserver(
                forName: NSWorkspace.didTerminateApplicationNotification,
                object: nil,
                queue: .main
            ) { [weak self] _ in
                self?.refreshRunningApps()
            }
        )
    }

    private func dispatchTargetForKeyDown() -> DispatchTarget? {
        let settings = AppSettings.shared

        guard settings.sendOnlyToTargetApp else {
            return .global
        }

        let bundleIdentifier = settings.targetBundleIdentifier.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !bundleIdentifier.isEmpty else {
            log("Select a target application before sending keystrokes.")
            return nil
        }

        if settings.requireTargetAppToBeFrontmost && frontmostApp?.bundleIdentifier != bundleIdentifier {
            log("Target application is not frontmost. Keystrokes are blocked.")
            return nil
        }

        guard let targetApp = runningApps.first(where: { $0.bundleIdentifier == bundleIdentifier }) else {
            log("Target application is not running.")
            return nil
        }

        return .targeted(targetApp.processIdentifier)
    }

    private func targetPidForKeyUp(keyCode: CGKeyCode) -> pid_t? {
        if AppSettings.shared.sendOnlyToTargetApp {
            return pressedKeyTargets[keyCode] ?? currentTargetPidIgnoringFrontmostGuard()
        }

        return nil
    }

    private func currentTargetPidIgnoringFrontmostGuard() -> pid_t? {
        let bundleIdentifier = AppSettings.shared.targetBundleIdentifier.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !bundleIdentifier.isEmpty else { return nil }
        return runningApps.first(where: { $0.bundleIdentifier == bundleIdentifier })?.processIdentifier
    }

    private func post(event: CGEvent?, targetPid: pid_t?) {
        guard let event else { return }

        if let targetPid {
            event.postToPid(targetPid)
        } else {
            event.post(tap: .cghidEventTap)
        }
    }

    private func pid(from dispatchTarget: DispatchTarget) -> pid_t? {
        switch dispatchTarget {
        case .global:
            return nil
        case let .targeted(pid):
            return pid
        }
    }
}

// MIDI callback global
private let midiReadProc: MIDIReadProc = { packetList, _, _ in
    MIDIManager.shared.handle(packetList: packetList)
}
