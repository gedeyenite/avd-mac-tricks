---
title: Native Swift Text Typer (No Stuck Keys)
description: Replace fragile System Events AppleScripts and dropped-Shift KM typing with native CoreGraphics Swift binaries (type_avd_text & type_alt_code) built specifically for Windows App (AVD).
lastMajorUpdate: "2026-12-08"
updateBadge: "NEW"
updateSummary: "Added native CoreGraphics Swift typing helpers (type_avd_text & type_alt_code) that eliminate post-sleep stuck Option keys and dropped uppercase Shift letters in Windows App"
---

If you use Keyboard Maestro to expand work emails (like `first.m.last.civ@army.mil`), complex mixed-case credentials, or clipboard snippets inside **Microsoft Windows App (AVD)**, you have almost certainly run into two maddening RDP bugs:

1. **The Post-Sleep "Stuck Option Key" Lockup:** AppleScripts that call `tell application "System Events" to key down option ... key up option` can **hang indefinitely** after waking your Mac from overnight sleep. When the macro hangs or gets canceled mid-flight, macOS WindowServer stays **permanently latched with `Option` held down system-wide**—typing `a` triggers `⌥A`, typing `e` triggers `⌥E`, and even quitting Keyboard Maestro will not release it!
2. **Uppercase Letters Dropping to Lowercase:** Keyboard Maestro's built-in `Insert Text by Typing` sends `Shift` too quickly (or via Unicode events missing the macOS device-dependent Left Shift bit). Windows App silently drops the `Shift` modifier, turning `MyP@ssw0rd!` into `myp2ssw0rd1`.
3. **Top-Row Alt-Code Hotkey Collisions:** Sending top-row digits while holding `Option` (`key down option` + `keystroke "064"`) can accidentally trigger global Alfred or macOS shortcuts bound to `⌥ + 1`, `⌥ + 2`, or `⌥ + D`, ripping focus right out of Windows App mid-macro.

:::tip[The Permanent Engineering Fix]
Instead of fighting AppleScript IPC timeouts or `System Events`, we built two tiny, zero-dependency **native Swift CoreGraphics binaries**—`type_avd_text` and `type_alt_code`—that post hardware-accurate `CGEvent` keystrokes directly to the HID tap with guaranteed modifier cleanup.
:::

---

## How the Native CoreGraphics Engine Works

Windows App (RDC) is unusually strict about low-level macOS keyboard flags. Through live HID debugging, we discovered **four exact rules** that make remote typing 100% reliable:

<div class="diagram-container">
  <div class="diagram-header">
    <div class="badge-pill">NATIVE SWIFT COREGRAPHICS PIPELINE</div>
    <div class="diagram-title">How <code>type_avd_text</code> Eliminates Every RDP Typing Bug</div>
    <div class="diagram-subtitle">Zero System Events IPC • Explicit Device-Dependent Modifier Bits • Guaranteed Cleanup</div>
  </div>

  <div class="diagram-layer theme-purple">
    <div class="layer-top">
      <h4 class="layer-title">1. Input via <code>stdin</code> Pipe (Zero Leaks)</h4>
      <span class="layer-tag tag-purple">Keyboard Maestro</span>
    </div>
    <ul class="layer-bullets">
      <li>Keyboard Maestro pipes text or clipboard content into <code>type_avd_text</code> over standard input (heredoc or <code>pbpaste |</code>).</li>
      <li>Sensitive strings stay inside Keyboard Maestro and <strong>never</strong> appear in command-line arguments (<code>ps aux</code>) or temporary files.</li>
    </ul>
  </div>

  <div class="diagram-connector">
    <span class="connector-label">Character-by-character HID classification</span>
    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
      <line x1="12" y1="5" x2="12" y2="19"></line>
      <polyline points="19 12 12 19 5 12"></polyline>
    </svg>
  </div>

  <div class="diagram-split">
    <div class="split-card tip-card">
      <div class="split-card-header">
        <span>🔠 Uppercase Letters (A–Z)</span>
      </div>
      <p style="margin: 0; font-size: 0.85rem; color: var(--sl-color-gray-2);">
        Sends explicit device-dependent <strong>Left Shift</strong> (<code>0x00020002</code> / <code>NX_DEVICELSHIFTKEYMASK</code>) with a 30ms hold before the letter key so Windows App never drops Shift.
      </p>
    </div>
    <div class="split-card success-card">
      <div class="split-card-header">
        <span>🔣 Shifted Symbols (!@#$%^&amp;*)</span>
      </div>
      <p style="margin: 0; font-size: 0.85rem; color: var(--sl-color-gray-2);">
        Sends explicit device-dependent <strong>Left Alt</strong> (<code>0x00080020</code> / <code>NX_DEVICELALTKEYMASK</code>) + true <strong>Numpad</strong> keycodes (<code>82–92</code>) with zero Unicode overrides—never colliding with top-row Alfred <code>⌥+1</code>/<code>⌥+2</code> hotkeys.
      </p>
    </div>
  </div>

  <div class="diagram-connector">
    <span class="connector-label">Always executes before exit (even on error)</span>
    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
      <line x1="12" y1="5" x2="12" y2="19"></line>
      <polyline points="19 12 12 19 5 12"></polyline>
    </svg>
  </div>

  <div class="diagram-layer theme-emerald">
    <div class="layer-top">
      <h4 class="layer-title">3. Swift <code>defer</code> Modifier Guard</h4>
      <span class="layer-tag tag-emerald">Anti-Latch Guarantee</span>
    </div>
    <ul class="layer-bullets">
      <li>Explicitly releases <code>Shift</code>, <code>Option</code>, <code>Control</code>, and <code>Command</code> on startup and inside a Swift <code>defer</code> block on exit.</li>
      <li>Runs directly in-process via <code>CGEvent</code>—<strong>zero <code>System Events</code> calls</strong>, making it completely immune to post-sleep IPC hangs.</li>
    </ul>
  </div>
</div>

---

## One-Line Compile & Install

Because we distribute clean, readable Swift source code and compile it locally on your Mac with Apple's built-in `swiftc`, the binaries automatically match your CPU architecture (Apple Silicon or Intel) and avoid macOS Gatekeeper quarantine prompts:

```bash title="Terminal"
curl -fsSL https://raw.githubusercontent.com/gedeyenite/avd-mac-tricks/master/public/install-avd-typers.sh | bash
```

This downloads and compiles both helpers into `~/.config/karabiner/bin/`:
* `~/.config/karabiner/bin/type_avd_text` — Full universal text typer (reads from `stdin`)
* `~/.config/karabiner/bin/type_alt_code` — Single-symbol Windows Alt-code injector & modifier unsticker

*(Prerequisite: Apple's free Command Line Tools. If prompted, run `xcode-select --install` first. You can inspect the full source files anytime: [type_avd_text.swift](/avd-mac-tricks/tools/type_avd_text.swift) and [type_alt_code.swift](/avd-mac-tricks/tools/type_alt_code.swift).)*

---

## Production Keyboard Maestro Recipes

### Recipe 1: Type Any Mixed-Case Text, Email, or Credential into AVD

Replace fragile multi-step `Insert Text` + `Execute AppleScript` actions with a single **Execute a Shell Script** action in Keyboard Maestro:

```bash title="Keyboard Maestro → Execute a Shell Script"
/Users/$USER/.config/karabiner/bin/type_avd_text << 'EOF'
First.M.Last.ctr@example.gov
EOF
```

* **Why a quoted `'EOF'` heredoc?** Single-quoting `'EOF'` tells the shell to treat every character literally—even `$`, `!`, `` ` ``, `\`, and `"`—with zero shell expansion.
* **Automatic Trailing Newline Stripping:** `type_avd_text` automatically strips the single trailing newline added by heredocs so it won't prematurely submit login forms. (Pass `--keep-newline` if you actually want the trailing newline.)

---

### Recipe 2: Upgrade "Paste from macOS to AVD" (<kbd>⌥⌘V</kbd>)

Want your remote clipboard paste macro to be completely immune to overnight sleep hangs and dropped uppercase letters? Swap the `Execute AppleScript` step in **`Paste from macOS to AVD`** with this one-line **Execute a Shell Script** action:

```bash title="Keyboard Maestro → Execute a Shell Script"
pbpaste | "$HOME/.config/karabiner/bin/type_avd_text"
```

* Automatically turns newlines into safe <kbd>Shift</kbd> + <kbd>Enter</kbd> so multi-line snippets never execute early in Teams chats or Windows terminals.
* Automatically converts all shifted symbols (`!@#$%^&*()_+{}:"<>?|~`) into Numpad Alt-codes while preserving uppercase letters via explicit Left Shift.

---

### Recipe 3: Inject Just One Symbol (e.g., `@` in Email Expansions)

If you already have a working text expansion macro and only need to replace a hanging `System Events` `@` symbol script:

```bash title="Keyboard Maestro → Execute a Shell Script"
"$HOME/.config/karabiner/bin/type_alt_code" 064
```

*(Windows decimal Alt-code `064` produces `@`.)*

---

## CLI Options & Fallback Flags

Both utilities include built-in escape hatches for unusual remote environments (such as high-latency VPNs or VMs where Num Lock is disabled):

| Command | What It Does |
| :--- | :--- |
| `type_avd_text --delay-ms 25` | Slows keystroke pacing from the default `15ms` to `25ms` for high-latency VPN connections. |
| `type_avd_text --alt-upper` | Types even uppercase letters (`A`–`Z`) via Windows Alt-codes (`065`–`090`) if a remote app still ignores Shift. |
| `type_avd_text --keep-newline` | Preserves the trailing newline at the end of piped `stdin` text. |
| `type_alt_code --toprow 064` | Uses top-row digit keycodes instead of Numpad keycodes (fallback if remote AVD has Num Lock off). |
| `type_alt_code --release` | **Instant Modifier Unsticker:** Immediately releases any stuck virtual `Option`, `Shift`, `Control`, or `Command` key without rebooting! |
| `type_alt_code --check` | Verifies whether the current process has macOS Accessibility (`AXIsProcessTrusted`) permission. |

---

## Emergency No-Reboot Escape Hatch (Stuck `Option` Key)

If an older `System Events` AppleScript ever hangs and locks your `Option` key down across macOS, **you do not need to reboot your Mac**. Open Terminal (or click a saved script) and run either command:

```bash title="Terminal — Instant Modifier Reset (No Reboot)"
# Option A: Using the native Swift helper
~/.config/karabiner/bin/type_alt_code --release

# Option B: Built-in macOS fallback (if helper isn't installed yet)
osascript -e 'tell application "System Events" to key up option'
```

---

<div class="graduation-guide-container">
  <div class="graduation-eyebrow">🚀 NEXT UP IN YOUR AUTOMATION SUITE</div>
  <h3 class="graduation-title">Put Your Native Swift Typer to Work</h3>
  <p class="graduation-subtitle">Pair these CoreGraphics helpers with our clipboard and split-context recipes for rock-solid typing across every remote app.</p>
  <div class="graduation-cards">
    <div class="graduation-card">
      <div class="graduation-card-badge badge-purple">RECOMMENDED NEXT</div>
      <h4>📋 Rock-Solid Remote Pasting (⌥⌘V)</h4>
      <p>Combine clipboard sanitization filters with <code>pbpaste | type_avd_text</code> for flawless Mac-to-AVD pasting.</p>
      <a href="/avd-mac-tricks/keyboard-maestro/paste-to-avd/" class="graduation-card-btn">Configure Remote Pasting →</a>
    </div>
    <div class="graduation-card">
      <div class="graduation-card-badge badge-primary">CONTEXT AWARE</div>
      <h4>🔀 Smart Split Macros (macOS vs AVD)</h4>
      <p>Use one text trigger for both macOS and Windows App—automatically routing AVD input through <code>type_avd_text</code>.</p>
      <a href="/avd-mac-tricks/keyboard-maestro/context-aware-macros/" class="graduation-card-btn">Explore Split Macros →</a>
    </div>
    <div class="graduation-card">
      <div class="graduation-card-badge badge-amber">TROUBLESHOOTING</div>
      <h4>🛠️ Troubleshooting &amp; FAQ</h4>
      <p>Diagnose stuck modifier keys, post-reboot Karabiner auto-start, and AVD profile container errors.</p>
      <a href="/avd-mac-tricks/reference/troubleshooting/" class="graduation-card-btn">View Troubleshooting FAQ →</a>
    </div>
  </div>
</div>
