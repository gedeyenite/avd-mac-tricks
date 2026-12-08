import Cocoa
import CoreGraphics
import Foundation

// Usage:
//   type_alt_code [--toprow] [--delay-ms <int>] <digits>
//   type_alt_code --unicode <text>
//   type_alt_code --release
//   type_alt_code --check

let numpadMap: [Character: CGKeyCode] = [
    "0": 82, "1": 83, "2": 84, "3": 85, "4": 86,
    "5": 87, "6": 88, "7": 89, "8": 91, "9": 92
]

let topRowMap: [Character: CGKeyCode] = [
    "0": 29, "1": 18, "2": 19, "3": 20, "4": 21,
    "5": 23, "6": 22, "7": 26, "8": 28, "9": 25
]

let kOptionKey: CGKeyCode = 58
let kShiftKey: CGKeyCode = 56
let kControlKey: CGKeyCode = 59
let kCommandKey: CGKeyCode = 55

// macOS device-dependent Left Option bit (NX_DEVICELALTKEYMASK = 0x20)
// Required by apps like Windows App (RDC) that distinguish Left Alt vs Right Alt (AltGr)
let leftAltFlag = CGEventFlags(rawValue: CGEventFlags.maskAlternate.rawValue | 0x00000020)

func postModifier(source: CGEventSource?, keyCode: CGKeyCode, down: Bool, flags: CGEventFlags) {
    guard let ev = CGEvent(keyboardEventSource: source, virtualKey: keyCode, keyDown: down) else { return }
    ev.type = .flagsChanged
    ev.flags = flags
    ev.post(tap: .cghidEventTap)
}

func postKey(source: CGEventSource?, keyCode: CGKeyCode, down: Bool, flags: CGEventFlags) {
    guard let ev = CGEvent(keyboardEventSource: source, virtualKey: keyCode, keyDown: down) else { return }
    ev.flags = flags
    ev.post(tap: .cghidEventTap)
}

func releaseAllModifiers(source: CGEventSource?) {
    for key in [kOptionKey, kShiftKey, kControlKey, kCommandKey] {
        postModifier(source: source, keyCode: key, down: false, flags: [])
    }
}

let args = Array(CommandLine.arguments.dropFirst())

if args.contains("--check") {
    let trusted = AXIsProcessTrusted()
    print("AXIsProcessTrusted=\(trusted)")
    exit(trusted ? 0 : 1)
}

let source = CGEventSource(stateID: .hidSystemState)

if args.contains("--release") {
    releaseAllModifiers(source: source)
    exit(0)
}

var useTopRow = false
var unicodeText: String? = nil
var delayMs: UInt32 = 20
var digits = ""

var i = 0
while i < args.count {
    let arg = args[i]
    if arg == "--toprow" {
        useTopRow = true
    } else if arg == "--unicode", i + 1 < args.count {
        unicodeText = args[i + 1]
        i += 1
    } else if arg == "--delay-ms", i + 1 < args.count {
        if let val = UInt32(args[i + 1]) {
            delayMs = val
        }
        i += 1
    } else if !arg.hasPrefix("-") {
        digits = arg
    }
    i += 1
}

if let text = unicodeText {
    usleep(50_000)
    for scalar in text.utf16 {
        var ch = scalar
        if let down = CGEvent(keyboardEventSource: source, virtualKey: 0, keyDown: true) {
            down.flags = []
            down.keyboardSetUnicodeString(stringLength: 1, unicodeString: &ch)
            down.post(tap: .cghidEventTap)
        }
        usleep(15_000)
        if let up = CGEvent(keyboardEventSource: source, virtualKey: 0, keyDown: false) {
            up.flags = []
            up.keyboardSetUnicodeString(stringLength: 1, unicodeString: &ch)
            up.post(tap: .cghidEventTap)
        }
        usleep(15_000)
    }
    exit(0)
}

guard !digits.isEmpty else {
    fputs("Usage: type_alt_code [--toprow] [--delay-ms N] <digits>\n", stderr)
    exit(2)
}

let keyMap = useTopRow ? topRowMap : numpadMap
let delayUs = delayMs * 1000

// Brief settle delay after preceding KBM typing
usleep(60_000)

// Ensure Option is ALWAYS released before exiting
var optionHeld = false
defer {
    if optionHeld {
        postModifier(source: source, keyCode: kOptionKey, down: false, flags: [])
        usleep(15_000)
    }
}

// Press Left Option down with explicit device-dependent Left Alt bit
postModifier(source: source, keyCode: kOptionKey, down: true, flags: leftAltFlag)
optionHeld = true
usleep(delayUs * 2)

let digitFlags: CGEventFlags = useTopRow
    ? leftAltFlag
    : CGEventFlags(rawValue: leftAltFlag.rawValue | CGEventFlags.maskNumericPad.rawValue)

for ch in digits {
    guard let code = keyMap[ch] else { continue }
    postKey(source: source, keyCode: code, down: true, flags: digitFlags)
    usleep(delayUs)
    postKey(source: source, keyCode: code, down: false, flags: digitFlags)
    usleep(delayUs)
}

usleep(delayUs)
// Explicitly release Left Option
postModifier(source: source, keyCode: kOptionKey, down: false, flags: [])
optionHeld = false
usleep(delayUs)
