//
//  KeyANSImap.swift
//  MIDI to Keyboard
//
//  Created by Łukasz Kamiński on 08/08/2025.
//

import Foundation
import CoreMIDI
import AppKit
import ApplicationServices

// ANSI klawisze
let kVK_ANSI_A: CGKeyCode = 0x00
let kVK_ANSI_S: CGKeyCode = 0x01
let kVK_ANSI_D: CGKeyCode = 0x02
let kVK_ANSI_F: CGKeyCode = 0x03
let kVK_ANSI_H: CGKeyCode = 0x04
let kVK_ANSI_G: CGKeyCode = 0x05
let kVK_ANSI_Z: CGKeyCode = 0x06
let kVK_ANSI_X: CGKeyCode = 0x07
let kVK_ANSI_C: CGKeyCode = 0x08
let kVK_ANSI_V: CGKeyCode = 0x09
let kVK_ANSI_B: CGKeyCode = 0x0B
let kVK_ANSI_Q: CGKeyCode = 0x0C
let kVK_ANSI_W: CGKeyCode = 0x0D
let kVK_ANSI_E: CGKeyCode = 0x0E
let kVK_ANSI_R: CGKeyCode = 0x0F
let kVK_ANSI_Y: CGKeyCode = 0x10
let kVK_ANSI_T: CGKeyCode = 0x11
let kVK_ANSI_1: CGKeyCode = 0x12
let kVK_ANSI_2: CGKeyCode = 0x13
let kVK_ANSI_3: CGKeyCode = 0x14
let kVK_ANSI_4: CGKeyCode = 0x15
let kVK_ANSI_6: CGKeyCode = 0x16
let kVK_ANSI_5: CGKeyCode = 0x17
let kVK_ANSI_Equal: CGKeyCode = 0x18
let kVK_ANSI_9: CGKeyCode = 0x19
let kVK_ANSI_7: CGKeyCode = 0x1A
let kVK_ANSI_Minus: CGKeyCode = 0x1B
let kVK_ANSI_8: CGKeyCode = 0x1C
let kVK_ANSI_0: CGKeyCode = 0x1D
let kVK_ANSI_RightBracket: CGKeyCode = 0x1E
let kVK_ANSI_O: CGKeyCode = 0x1F
let kVK_ANSI_U: CGKeyCode = 0x20
let kVK_ANSI_LeftBracket: CGKeyCode = 0x21
let kVK_ANSI_I: CGKeyCode = 0x22
let kVK_ANSI_P: CGKeyCode = 0x23
let kVK_ANSI_L: CGKeyCode = 0x25
let kVK_ANSI_J: CGKeyCode = 0x26
let kVK_ANSI_Quote: CGKeyCode = 0x27
let kVK_ANSI_K: CGKeyCode = 0x28
let kVK_ANSI_Semicolon: CGKeyCode = 0x29
let kVK_ANSI_Backslash: CGKeyCode = 0x2A
let kVK_ANSI_Comma: CGKeyCode = 0x2B
let kVK_ANSI_Slash: CGKeyCode = 0x2C
let kVK_ANSI_N: CGKeyCode = 0x2D
let kVK_ANSI_M: CGKeyCode = 0x2E
let kVK_ANSI_Period: CGKeyCode = 0x2F

// Klawisze specjalne
let kVK_Return: CGKeyCode = 0x24
let kVK_Tab: CGKeyCode = 0x30
let kVK_Space: CGKeyCode = 0x31
let kVK_Delete: CGKeyCode = 0x33
let kVK_Escape: CGKeyCode = 0x35
let kVK_Command: CGKeyCode = 0x37
let kVK_Shift: CGKeyCode = 0x38
let kVK_CapsLock: CGKeyCode = 0x39
let kVK_Option: CGKeyCode = 0x3A
let kVK_Control: CGKeyCode = 0x3B
let kVK_RightShift: CGKeyCode = 0x3C
let kVK_RightOption: CGKeyCode = 0x3D
let kVK_RightControl: CGKeyCode = 0x3E
let kVK_Function: CGKeyCode = 0x3F
let kVK_F17: CGKeyCode = 0x40
let kVK_VolumeUp: CGKeyCode = 0x48
let kVK_VolumeDown: CGKeyCode = 0x49
let kVK_Mute: CGKeyCode = 0x4A
let kVK_F18: CGKeyCode = 0x4F
let kVK_F19: CGKeyCode = 0x50
let kVK_F20: CGKeyCode = 0x5A
let kVK_F5: CGKeyCode = 0x60
let kVK_F6: CGKeyCode = 0x61
let kVK_F7: CGKeyCode = 0x62
let kVK_F3: CGKeyCode = 0x63
let kVK_F8: CGKeyCode = 0x64
let kVK_F9: CGKeyCode = 0x65
let kVK_F11: CGKeyCode = 0x67
let kVK_F13: CGKeyCode = 0x69
let kVK_F16: CGKeyCode = 0x6A
let kVK_F14: CGKeyCode = 0x6B
let kVK_F10: CGKeyCode = 0x6D
let kVK_F12: CGKeyCode = 0x6F
let kVK_F15: CGKeyCode = 0x71
let kVK_Help: CGKeyCode = 0x72
let kVK_Home: CGKeyCode = 0x73
let kVK_PageUp: CGKeyCode = 0x74
let kVK_ForwardDelete: CGKeyCode = 0x75
let kVK_F4: CGKeyCode = 0x76
let kVK_End: CGKeyCode = 0x77
let kVK_F2: CGKeyCode = 0x78
let kVK_PageDown: CGKeyCode = 0x79
let kVK_F1: CGKeyCode = 0x7A
let kVK_LeftArrow: CGKeyCode = 0x7B
let kVK_RightArrow: CGKeyCode = 0x7C
let kVK_DownArrow: CGKeyCode = 0x7D
let kVK_UpArrow: CGKeyCode = 0x7E
