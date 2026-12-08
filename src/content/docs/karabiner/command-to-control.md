---
title: Left vs. Right Command Split
description: How remapping Left Command to Control while leaving Right Command untouched solves the Start Menu bug while preserving Windows shortcuts.
---

The trick that makes this whole setup click is splitting your left and right Command keys into two different jobs.

:::tip[Prefer Not to Edit JSON by Hand?]
I don't hand-edit Karabiner JSON anymore either. See [AI-Assisted Config Tweaking](/avd-mac-tricks/karabiner/ai-automated-setup/) for how I use Antigravity and Gemini to write and reload rules for me.
:::

---

## The Design Principle

| Key | Physical Keystroke | Rewritten As | Purpose |
| :--- | :--- | :--- | :--- |
| **Left Command** | <kbd>Left ⌘</kbd> | `left_control` (`lazy: true`) | Mac muscle memory for <kbd>⌘C</kbd>, <kbd>⌘V</kbd>, <kbd>⌘Z</kbd>, <kbd>⌘A</kbd>, <kbd>⌘S</kbd> without Start menu focus theft |
| **Right Command** | <kbd>Right ⌘</kbd> | `right_command` (Untouched) | Genuine Windows key: opens Start menu, triggers Windows shortcuts (<kbd>Win+E</kbd> for Explorer, <kbd>Win+R</kbd> for Run) |

---

## Why `lazy: true` is Essential

In Karabiner-Elements, the `lazy: true` flag on modifier keys is critical:

```json
"to": [
  {
    "key_code": "left_control",
    "lazy": true
  }
]
```

### What `lazy` Does
Normally, when you press a modifier key, the OS immediately fires a modifier-down event. If you tap the key quickly, it sends modifier-down followed immediately by modifier-up.

With `"lazy": true`, Karabiner **suppresses sending `Control Down` until you actually press an accompanying companion key** (such as `C`, `V`, or `Z`). 

If you accidentally brush <kbd>Left ⌘</kbd> or press it without a companion character, no stray modifier down/up event is streamed into the remote Windows session.

---

## Rule Precedence: Why Order in JSON Matters

> [!IMPORTANT] **Karabiner Evaluates Rules Top-To-Bottom**  
> In Karabiner's engine, the first matching rule wins.  
> The catch-all `Left Command to Control` manipulator **MUST sit at the very bottom** of the rule list.

If the general `Left Command -> Control` rule sat at the top of the file:
* Pressing <kbd>⌘ + Up Arrow</kbd> would first convert <kbd>⌘</kbd> into <kbd>Ctrl</kbd>.
* Windows would receive `Ctrl + Up Arrow` (paragraph jump in Word) instead of `Win + Up Arrow` (Maximize Window).

By putting specific combo rules (arrows, tab, space) **above** the catch-all, combos are intercepted first, and any remaining single <kbd>⌘</kbd> strokes safely fall through to `Control`.

<aside class="graduation-guide-container" aria-label="Related guides">
  <div class="graduation-header">
    <div class="graduation-eyebrow">Keep Reading</div>
    <h3 class="graduation-title">Next rules in the Karabiner stack</h3>
    <p class="graduation-subtitle">Once the Left/Right Command split makes sense, here are the combo rules that sit above it:</p>
  </div>

  <div class="graduation-grid">
    <div class="graduation-card">
      <span class="graduation-card-badge">Next Rule</span>
      <h4 class="graduation-card-title">Window Snapping &amp; Display Hopping</h4>
      <p class="graduation-card-desc">Snap Windows 11 apps with ⌘ + Arrows and throw windows across monitors with ⇧ + ⌘ + Arrows.</p>
      <a href="/avd-mac-tricks/karabiner/window-snapping/" class="graduation-card-btn">Window Snapping Guide →</a>
    </div>

    <div class="graduation-card">
      <span class="graduation-card-badge">App Switching</span>
      <h4 class="graduation-card-title">Cmd + Tab App Switcher</h4>
      <p class="graduation-card-desc">Keep Cmd + Tab cycling apps inside Windows instead of jumping back out to macOS.</p>
      <a href="/avd-mac-tricks/karabiner/cmd-tab-switcher/" class="graduation-card-btn">App Switcher Guide →</a>
    </div>

    <div class="graduation-card">
      <span class="graduation-card-badge">Full Config</span>
      <h4 class="graduation-card-title">Complete Karabiner JSON</h4>
      <p class="graduation-card-desc">Grab all the rules already ordered properly so you don't have to assemble them by hand.</p>
      <a href="/avd-mac-tricks/karabiner/complete-config/" class="graduation-card-btn">View Complete Config →</a>
    </div>
  </div>
</aside>
