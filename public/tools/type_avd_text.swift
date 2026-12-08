import Cocoa
import CoreGraphics
import Foundation

// Native CoreGraphics typer for Windows App (AVD) on macOS.
// - Never touches System Events (immune to post-sleep IPC hangs).
// - Uses explicit device-dependent Left Shift (0x00020002) for uppercase letters.
// - Uses proven Left Alt (0x00080020) + Numpad decimal Alt-codes for shifted symbols.
// - Always releases modifiers in a defer block so keys can never get stuck.
//
// Usage:
//   printf '%s' "MyText@123" | type_avd_text
//   type_avd_text << 'EOF'
//   MyText@123
//   EOF

let kOptionKey: CGKeyCode = 58
let kShiftKey: CGKeyCode = 56
let kControlKey: CGKeyCode = 59
let kCommandKey: CGKeyCode = 55
let kReturnKey: CGKeyCode = 36
let kTabKey: CGKeyCode = 48

// Device-dependent modifier masks expected by Windows App (RDC)
let leftAltFlag   = CGEventFlags(rawValue: CGEventFlags.maskAlternate.rawValue | 0x00000020) // NX_DEVICELALTKEYMASK
let leftShiftFlag = CGEventFlags(rawValue: CGEventFlags.maskShift.rawValue     | 0x00000002) // NX_DEVICELSHIFTKEYMASK

let numpadMap: [Character: CGKeyCode] = [
    "0": 82, "1": 83, "2": 84, "3": 85, "4": 86,
    "5": 87, "6": 88, "7": 89, "8": 91, "9": 92
]

// US ANSI unshifted virtual keycodes
let unshiftedMap: [Character: CGKeyCode] = [
    "a": 0,  "s": 1,  "d": 2,  "f": 3,  "h": 4,  "g": 5,  "z": 6,  "x": 7,
    "c": 8,  "v": 9,  "b": 11, "q": 12, "w": 13, "e": 14, "r": 15, "y": 16,
    "t": 17, "1": 18, "2": 19, "3": 20, "4": 21, "6": 22, "5": 23, "=": 24,
    "9": 25, "7": 26, "-": 27, "8": 28, "0": 29, "]": 30, "o": 31, "u": 32,
    "[": 33, "i": 34, "p": 35, "l": 37, "j": 38, "'": 39, "k": 40, ";": 41,
    "\\": 42, ",": 43, "/": 44, "n": 45, "m": 46, ".": 47, " ": 49, "`": 50
]

let shiftedSymbols = Set("!@#$%^&*()_+{}:\"<>?|~")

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

let args = Array(CommandLine.arguments.dropFirst())
var delayMs: UInt32 = 15
var useAltForUpper = false
var keepTrailingNewline = false

var i = 0
while i < args.count {
    let arg = args[i]
    if arg == "--delay-ms", i + 1 < args.count, let v = UInt32(args[i + 1]) {
        delayMs = v
        i += 1
    } else if arg == "--alt-upper" {
        useAltForUpper = true
    } else if arg == "--keep-newline" {
        keepTrailingNewline = true
    }
    i += 1
}

let stdinData = FileHandle.standardInput.readDataToEndOfFile()
guard var text = String(data: stdinData, encoding: .utf8) else {
    exit(0)
}

// Strip single trailing newline added by heredocs
if !keepTrailingNewline && text.hasSuffix("\n") {
    text.removeLast()
    if text.hasSuffix("\r") {
        text.removeLast()
    }
}

guard !text.isEmpty else { exit(0) }

let source = CGEventSource(stateID: .hidSystemState)
let delayUs = delayMs * 1000

// Guaranteed cleanup so no modifier can ever remain stuck
defer {
    for key in [kShiftKey, kOptionKey, kControlKey, kCommandKey] {
        postModifier(source: source, keyCode: key, down: false, flags: [])
    }
    usleep(10_000)
}

// Initial settle after KBM deletes trigger string
usleep(60_000)

// Make sure modifiers start clean
for key in [kShiftKey, kOptionKey, kControlKey, kCommandKey] {
    postModifier(source: source, keyCode: key, down: false, flags: [])
}
usleep(15_000)

func typeAltCode(_ asciiVal: UInt32) {
    let digits = asciiVal < 100 ? String(format: "0%d", asciiVal) : String(asciiVal)
    postModifier(source: source, keyCode: kOptionKey, down: true, flags: leftAltFlag)
    usleep(delayUs * 2)
    let digitFlags = CGEventFlags(rawValue: leftAltFlag.rawValue | CGEventFlags.maskNumericPad.rawValue)
    for d in digits {
        guard let code = numpadMap[d] else { continue }
        postKey(source: source, keyCode: code, down: true, flags: digitFlags)
        usleep(delayUs)
        postKey(source: source, keyCode: code, down: false, flags: digitFlags)
        usleep(delayUs)
    }
    usleep(delayUs)
    postModifier(source: source, keyCode: kOptionKey, down: false, flags: [])
    usleep(delayUs)
}

for ch in text {
    if ch == "\n" || ch == "\r" {
        // Shift + Enter for safe newlines
        postModifier(source: source, keyCode: kShiftKey, down: true, flags: leftShiftFlag)
        usleep(delayUs)
        postKey(source: source, keyCode: kReturnKey, down: true, flags: leftShiftFlag)
        usleep(delayUs)
        postKey(source: source, keyCode: kReturnKey, down: false, flags: leftShiftFlag)
        usleep(delayUs)
        postModifier(source: source, keyCode: kShiftKey, down: false, flags: [])
        usleep(delayUs)
    } else if ch == "\t" {
        postKey(source: source, keyCode: kTabKey, down: true, flags: [])
        usleep(delayUs)
        postKey(source: source, keyCode: kTabKey, down: false, flags: [])
        usleep(delayUs)
    } else if let code = unshiftedMap[ch] {
        postKey(source: source, keyCode: code, down: true, flags: [])
        usleep(delayUs)
        postKey(source: source, keyCode: code, down: false, flags: [])
        usleep(delayUs)
    } else if ch >= "A" && ch <= "Z" {
        if useAltForUpper, let scalar = ch.unicodeScalars.first {
            typeAltCode(scalar.value)
        } else if let lower = ch.lowercased().first, let code = unshiftedMap[lower] {
            postModifier(source: source, keyCode: kShiftKey, down: true, flags: leftShiftFlag)
            usleep(delayUs * 2)
            postKey(source: source, keyCode: code, down: true, flags: leftShiftFlag)
            usleep(delayUs)
            postKey(source: source, keyCode: code, down: false, flags: leftShiftFlag)
            usleep(delayUs)
            postModifier(source: source, keyCode: kShiftKey, down: false, flags: [])
            usleep(delayUs)
        }
    } else if shiftedSymbols.contains(ch), let scalar = ch.unicodeScalars.first {
        typeAltCode(scalar.value)
    } else if let scalar = ch.unicodeScalars.first, scalar.value < 256 {
        typeAltCode(scalar.value)
    }
}
