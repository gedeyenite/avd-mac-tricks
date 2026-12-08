---
title: Rock-Solid Remote Pasting (⌥⌘V)
description: Fix erratic clipboard pasting over RDP latency, strip formatting and hidden newlines, and paste reliably every time.
lastMajorUpdate: "2026-12-08"
updateBadge: "UPDATED"
updateSummary: "Added recommended Native Swift CoreGraphics typer (type_avd_text) to eliminate post-sleep System Events hangs and dropped Shift keys"
---

One of the most persistent annoyances of Azure Virtual Desktop is pasting text from your Mac into a remote application.

### Why Standard Remote Pasting Fails
* **Network Latency & Buffer Drops:** When you press <kbd>⌘V</kbd> inside a remote terminal, PowerShell prompt, or web app, the remote session might receive the keystroke before the RDP clipboard synchronization channel has finished transferring the data. The result is pasting stale clipboard content or nothing at all.
* **Rich Text & Stray Newlines:** Copying formatted text or code snippets from macOS often carries hidden RTF formatting or Unix line breaks (`\n`) that execute prematurely in Windows Command Prompts.

Here is the exact **Keyboard Maestro "Paste from macOS to AVD" macro** that solves this completely.

:::caution[Workaround Disclaimer & Backup Notice]
**Your Mileage May Vary (YMMV):** Keyboard Maestro macros rely on macOS Accessibility permissions and timing thresholds that may require slight calibration depending on your network latency and environment. **Always back up your macros first** via **File > Export > Export All Macros as Archive…** in Keyboard Maestro before importing.
:::

---

## Macro Trigger & Recipe

* **Trigger:** <kbd>⌥ Option</kbd> + <kbd>⌘ Command</kbd> + <kbd>V</kbd>
* **Group:** `Windows/AVD: UNIVERSAL` (Active only when Windows App is frontmost)

<div class="diagram-container">
  <div class="diagram-header">
    <div class="badge-pill">KEYBOARD MAESTRO RECIPE</div>
    <div class="diagram-title">⌥⌘V Action Execution Pipeline</div>
  </div>

  <div class="diagram-layer theme-purple">
    <div class="layer-top">
      <h4 class="layer-title">Step 1 & 2: Clipboard Filtering</h4>
      <span class="layer-tag tag-purple">Sanitization</span>
    </div>
    <ul class="layer-bullets">
      <li><strong>Filter Clipboard (Unwrap):</strong> Strips hard carriage returns and line breaks from wrapped text</li>
      <li><strong>Filter Clipboard (WindowsLineEndings):</strong> Harmonizes CRLF line termination</li>
    </ul>
  </div>

  <div class="diagram-connector">
    <span class="connector-label">Wait for key release</span>
    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
      <line x1="12" y1="5" x2="12" y2="19"></line>
      <polyline points="19 12 12 19 5 12"></polyline>
    </svg>
  </div>

  <div class="diagram-layer theme-sky">
    <div class="layer-top">
      <h4 class="layer-title">Step 3: Pause Until Modifiers Are UP</h4>
      <span class="layer-tag tag-sky">Race Condition Guard</span>
    </div>
    <ul class="layer-bullets">
      <li>Pauses execution until physical <code>Ctrl</code>, <code>Shift</code>, <code>Command</code>, and <code>Option</code> are fully released</li>
    </ul>
  </div>

  <div class="diagram-connector">
    <span class="connector-label">Execute low-latency keystroke injection</span>
    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
      <line x1="12" y1="5" x2="12" y2="19"></line>
      <polyline points="19 12 12 19 5 12"></polyline>
    </svg>
  </div>

  <div class="diagram-layer theme-emerald">
    <div class="layer-top">
      <h4 class="layer-title">Step 4: Execute AppleScript Automation</h4>
      <span class="layer-tag tag-emerald">Keystroke Injection</span>
    </div>
    <ul class="layer-bullets">
      <li>Releases any stuck modifier states in the remote session</li>
      <li>Normalizes line breaks to LF and types characters with micro-delays</li>
      <li>Injects Windows Alt-codes via <kbd>⌥ Option</kbd> for shifted symbols (<code>!@#$%^&*()_+{}:"&lt;&gt;?|~`</code>)</li>
    </ul>
  </div>
</div>

---

## Option A (Recommended): Native Swift CoreGraphics Typer (`type_avd_text`)

:::tip[Upgrade: Zero Post-Sleep Hangs & Zero Stuck Option Keys]
If you wake your Mac from overnight sleep and use the legacy AppleScript below, macOS `System Events` can occasionally stall between `key down option` and `key up option`—latching `Option` down system-wide until cleared.

Our new **[Native Swift Text Typer (`type_avd_text`)](/avd-mac-tricks/keyboard-maestro/native-swift-typer/)** bypasses `System Events` completely, uses explicit device-dependent Left Shift (`0x00020002`) for uppercase letters and Left Alt (`0x00080020`) + Numpad Alt-codes for shifted symbols, and guarantees modifier release in a Swift `defer` block.
:::

Once installed via our [one-line Swift installer](/avd-mac-tricks/keyboard-maestro/native-swift-typer/#one-line-compile--install), replace Step 4 (`Execute AppleScript`) with a single **Execute a Shell Script** action:

```bash title="Keyboard Maestro → Execute a Shell Script (Recommended)"
pbpaste | "$HOME/.config/karabiner/bin/type_avd_text"
```

---

## Option B (Legacy / Zero-Compile): Production AppleScript (Special Characters & Alt-Code Injection)

When typing into remote AVD sessions without compiling a Swift helper, shifted symbols (like `!`, `@`, `#`, `$`) can drop their Shift modifier across latency, typing `1`, `2`, `3`, `4` instead. 

This AppleScript handles this by calculating the ASCII value and typing Windows Alt-codes via `key down option` for problematic symbols. *(Note: If `System Events` ever hangs after overnight sleep and leaves `Option` stuck, clear it without rebooting using `osascript -e 'tell application "System Events" to key up option'`.)*

```applescript title="Paste from macOS to AVD.applescript"
set clipText to (the clipboard as text)

-- Normalize line breaks to LF
set AppleScript's text item delimiters to return & linefeed
set clipItems to text items of clipText
set AppleScript's text item delimiters to linefeed
set clipText to clipItems as text

set AppleScript's text item delimiters to return
set clipItems to text items of clipText
set AppleScript's text item delimiters to linefeed
set clipText to clipItems as text
set AppleScript's text item delimiters to ""

-- Release any stuck modifier keys
tell application "System Events"
	key up shift
	key up option
	key up control
	key up command
end tell

-- Problematic characters in AVD that require Alt codes
set problemChars to "!@#$%^&*()_+{}:\"<>?|~`"

repeat with i from 1 to count of characters in clipText
	set currentChar to character i of clipText
	set asciiNum to id of currentChar
	
	tell application "System Events"
		if asciiNum is 10 then
			-- Shift + Enter for new lines
			key down shift
			key code 36
			key up shift
			delay 0.02
		else if problemChars contains currentChar then
			-- Fast Alt-code injection for shifted/special characters
			set numStr to asciiNum as text
			if asciiNum < 100 then
				set altCode to "0" & numStr
			else
				set altCode to numStr
			end if
			
			key down option
			keystroke altCode
			key up option
			delay 0.005
		else
			-- Direct keystroke for regular letters, numbers, spaces, and unshifted punctuation
			keystroke currentChar
		end if
	end tell
end repeat
```

---

## Karabiner Pass-Through Requirement

Because Karabiner remaps <kbd>Left Command</kbd> to <kbd>Control</kbd> inside Windows App, you must pass <kbd>⌥ + ⌘ + V</kbd> through to macOS uninhibited so Keyboard Maestro can catch the hotkey:

```json title="Karabiner Rule (Included in windows_app_mods.json)"
{
  "description": "Windows App: Paste from macOS Pass-Through (Opt + Cmd + V / Shift + Opt + Cmd + V)",
  "manipulators": [
    {
      "type": "basic",
      "conditions": [
        {
          "type": "frontmost_application_if",
          "bundle_identifiers": ["^com\\.microsoft\\.rdc\\.macos$"]
        }
      ],
      "from": {
        "key_code": "v",
        "modifiers": {
          "mandatory": ["left_command", "left_option"],
          "optional": ["any"]
        }
      },
      "to": [
        {
          "key_code": "v",
          "modifiers": ["left_command", "left_option"]
        }
      ]
    }
  ]
}
```

---

## Benefits
1. **Never executes prematurely** in remote command-line tools.
2. **Strips unwanted fonts, styling, and background colors** when copying from Mac web pages into Outlook or Teams.
3. Provides a dedicated muscle-memory shortcut (<kbd>⌥⌘V</kbd>) whenever you are copying from Mac to Windows.
