---
title: Remote Pasting (⌥⌘V)
description: Fix erratic clipboard pasting over RDP latency, strip formatting and stray newlines, and paste reliably from macOS into Windows App.
lastMajorUpdate: "2026-12-08"
updateBadge: "UPDATED"
updateSummary: "Added recommended Native Swift CoreGraphics typer (type_avd_text) to eliminate post-sleep System Events hangs and dropped Shift keys"
---

One of my biggest daily annoyances in Azure Virtual Desktop is pasting text from my Mac into a remote app.

### Why Regular ⌘V Fails Over RDP
* **Clipboard sync lag:** When you press <kbd>⌘V</kbd> inside a remote terminal, PowerShell prompt, or web app, the keystroke can arrive before the RDP clipboard channel finishes syncing—so you paste whatever was on your clipboard five minutes ago (or nothing at all).
* **Rich text and stray newlines:** Copying from a Mac browser often drags along hidden fonts, background colors, or Unix line breaks (`\n`) that accidentally hit Enter in a remote chat or command prompt.

To get around that, I use a dedicated **Keyboard Maestro "Paste from macOS to AVD"** macro triggered with <kbd>⌥⌘V</kbd>.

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
      <h4 class="layer-title">Step 3: Pause Until ⌥ + ⌘ Are Released</h4>
      <span class="layer-tag tag-sky">Race Condition Guard</span>
    </div>
    <ul class="layer-bullets">
      <li>Waits until physical <kbd>⌥ Option</kbd> and <kbd>⌘ Command</kbd> are up so trigger modifiers don't collide with injected keystrokes</li>
    </ul>
  </div>

  <div class="diagram-connector">
    <span class="connector-label">Execute native CoreGraphics keystroke injection</span>
    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
      <line x1="12" y1="5" x2="12" y2="19"></line>
      <polyline points="19 12 12 19 5 12"></polyline>
    </svg>
  </div>

  <div class="diagram-layer theme-emerald">
    <div class="layer-top">
      <h4 class="layer-title">Step 4: Pipe Clipboard to <code>type_avd_text</code></h4>
      <span class="layer-tag tag-emerald">Native Swift CoreGraphics</span>
    </div>
    <ul class="layer-bullets">
      <li>Runs <code>pbpaste | "$HOME/.config/karabiner/bin/type_avd_text" --keep-newline --delay-ms 10</code></li>
      <li>Never touches <code>System Events</code> (immune to post-sleep IPC hangs or stuck legacy AppleScripts)</li>
      <li>Uses explicit Left Shift (<code>0x00020002</code>) for uppercase and Left Alt + Numpad Alt-codes for shifted symbols, with guaranteed modifier cleanup on exit</li>
    </ul>
  </div>
</div>

---

## Option A (Recommended): Native Swift CoreGraphics Typer (`type_avd_text`)

:::tip[Why I Switched Off System Events AppleScript]
Two real-world headaches finally made me drop `System Events` completely for <kbd>⌥⌘V</kbd>:
1. **Post-sleep stuck `Option` keys:** After waking from overnight sleep, `System Events` could stall between `key down option` and `key up option`, latching `Option` down across all of macOS.
2. **Unrelated `System Events` deadlocks:** Even a completely unrelated legacy AppleScript (for example, an old Alfred workflow polling macOS's retired *System Preferences* in a `repeat until` loop) can starve `System Events` system-wide and silently queue up every <kbd>⌥⌘V</kbd> paste until killed.

The **[Native Swift Text Typer (`type_avd_text`)](/avd-mac-tricks/keyboard-maestro/native-swift-typer/)** skips `System Events` altogether, preserves uppercase letters via explicit Left Shift (`0x00020002`) and shifted symbols via Left Alt (`0x00080020`) + Numpad Alt-codes, and always releases modifiers in a Swift `defer` block.
:::

Once installed with the [one-line Swift installer](/avd-mac-tricks/keyboard-maestro/native-swift-typer/#one-line-compile--install), Step 4 is a single **Execute a Shell Script** action (this is also what ships in the updated [Windows-AVD-Universal.kmmacros](/avd-mac-tricks/macros/Windows-AVD-Universal.kmmacros) download):

```bash title="Keyboard Maestro → Execute a Shell Script (Recommended)"
pbpaste | "$HOME/.config/karabiner/bin/type_avd_text" --keep-newline --delay-ms 10
```

* `--keep-newline` preserves intentional trailing line breaks in copied clipboard snippets.
* `--delay-ms 10` speeds up longer clipboard pastes while remaining steady over RDP. *(Bump back to `15` or `20` on higher-latency VPN connections.)*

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
