---
title: "AI-Assisted Config Tweaking (Antigravity & Gemini)"
description: How I use Antigravity and Gemini to write, test, and reload Karabiner JSON rules without hand-editing syntax.
lastMajorUpdate: "2026-10-09"
updateBadge: "NEW"
updateSummary: "Using Antigravity & Gemini to edit and reload Karabiner rules"
---

:::note[Optional Advanced Workflow]
This gives an AI coding tool permission to inspect and edit config files inside `~/.config/karabiner/` on your Mac. I am not a developer, and this is honestly how I maintain almost all of the Karabiner rules on this site without spending hours chasing missing commas.
:::

## Why I Started Doing It This Way

Writing Karabiner-Elements JSON by hand gets tedious fast:
1. You write a rule with nested conditions (`frontmost_application_if`, `variable_if`, `lazy`, `to_after_key_up`).
2. You save it to `~/.config/karabiner/assets/complex_modifications/`.
3. You open Karabiner Settings, remove the old rule, add the updated one, jump over to Windows App, and test whether it worked.
4. If one comma or keycode name is off, nothing happens—and you start over.

Instead of doing that dance manually, **I use Antigravity with Gemini Pro to inspect my live config, write the JSON, and reload it in place**.

---

## The Workflow

<div class="diagram-container">
  <div class="diagram-header">
    <div class="badge-pill">AUTOMATION PIPELINE</div>
    <div class="diagram-title">From Plain English to DriverKit JSON</div>
    <div class="diagram-subtitle">How Antigravity and Gemini Pro inspect, write, validate, and hot-reload rules in real time.</div>
  </div>

  <!-- Stage 1: Natural Language -->
  <div class="diagram-layer theme-purple">
    <div class="layer-top">
      <h4 class="layer-title">1. You (Natural Language Prompt)</h4>
      <span class="layer-tag tag-purple">User Input</span>
    </div>
    <ul class="layer-bullets">
      <li><em>"Make Cmd+Tab switch apps inside Windows App without breaking Ctrl+Tab tabs"</em></li>
      <li>No need to research Karabiner's internal scancodes or JSON schema manually</li>
    </ul>
  </div>

  <div class="diagram-connector">
    <span class="connector-label">Transmitted to local agent session</span>
    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
      <line x1="12" y1="5" x2="12" y2="19"></line>
      <polyline points="19 12 12 19 5 12"></polyline>
    </svg>
  </div>

  <!-- Stage 2: AI Agent -->
  <div class="diagram-layer theme-blue">
    <div class="layer-top">
      <h4 class="layer-title">2. Antigravity Agent + Gemini Pro</h4>
      <span class="layer-tag tag-blue">Analysis & Reasoning</span>
    </div>
    <ul class="layer-bullets">
      <li>Reads active <code>~/.config/karabiner/karabiner.json</code> structure</li>
      <li>Identifies bundle identifier filters and modifier mask race conditions</li>
      <li>Synthesizes exact manipulator definitions with conditions and variables</li>
    </ul>
  </div>

  <div class="diagram-connector">
    <span class="connector-label">Direct local file writing & CLI execution</span>
    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
      <line x1="12" y1="5" x2="12" y2="19"></line>
      <polyline points="19 12 12 19 5 12"></polyline>
    </svg>
  </div>

  <!-- Stage 3: Instant Deployment -->
  <div class="diagram-layer theme-emerald">
    <div class="layer-top">
      <h4 class="layer-title">3. Live DriverKit Hot-Reload</h4>
      <span class="layer-tag tag-emerald">Instant Validation</span>
    </div>
    <ul class="layer-bullets">
      <li>Writes directly to <code>~/.config/karabiner/assets/complex_modifications/</code></li>
      <li>Validates schema syntax; automatically repairs errors if logs complain</li>
      <li>Karabiner daemon detects filesystem change and hot-reloads in under 1 second</li>
    </ul>
  </div>
</div>

1. **Prompt the Agent:** You describe what shortcut behavior you want in plain English.
2. **AI Inspects System State:** The Antigravity agent inspects your active `karabiner.json` and existing complex modifications.
3. **Automated File Writing:** The AI directly writes and formats the valid JSON payload into `~/.config/karabiner/assets/complex_modifications/windows_app_mods.json`.
4. **Instant Validation:** If Karabiner complains about syntax, the AI reads the error log, fixes the code block, and redeploys instantly.

---

## Subscription & Pricing Breakdown

:::note[Potential Costs Incurred]
This automated setup utilizes high-context, frontier reasoning models. Depending on how you configure your AI environment, there may be subscription costs.
:::

| Setup Tier | AI Engine / Tool | Typical Cost | Notes |
| :--- | :--- | :--- | :--- |
| **The Setup Used Here** | **Antigravity App + Google Gemini Pro** | ~$20 / month (Google One AI Premium) | Seamless agentic IDE, high token limit, handles large JSON trees without truncation. |
| **Alternative: Pay-as-You-Go** | **Google AI Studio API (Gemini Flash / Pro)** | Pay-per-token (Often free within tier limits) | Generous free rate limits for personal testing; only pay if you exceed daily quotas. |
| **Alternative: Open Source / Free** | **Local LLMs via Ollama (Llama 3, DeepSeek, Qwen)** | **100% Free** | Runs entirely on your Mac's Apple Silicon GPU/RAM; no subscription or API key required. |
| **Alternative: Claude / OpenAI** | **Claude 3.5 Sonnet / GPT-4o via API or Cursor** | $20 / month or API usage | Excellent code reasoning for complex DriverKit conditions. |

---

## How to Set Up Antigravity for Karabiner Tweaks

### 1. Install Antigravity
Download and install the **Antigravity** agentic development app on your macOS system.

### 2. Connect Your Model Provider
Open Antigravity settings and sign in with your Google account (with Gemini Advanced / Google One AI Premium enabled) or supply your AI Studio API key.

### 3. Grant Terminal & File System Permissions
Ensure Antigravity has read/write access to your working directory and terminal execution capabilities. When prompted, permit it to access:
```bash
~/.config/karabiner/
```

### 4. Direct Prompting Template
Once running, you can issue prompts like:

> *"Inspect my current `windows_app_mods.json` file in Karabiner's complex modifications directory. Add a new rule that remaps Left Command + Shift + 4 so it triggers CleanShot X area capture on macOS instead of being swallowed by Windows App."*

The agent will view your file, craft the exact condition rules, append the manipulator cleanly, and verify the file structure without you ever opening a text editor.
