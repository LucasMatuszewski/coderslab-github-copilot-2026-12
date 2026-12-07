> **State as of 5.11.2026:** WezTerm was not installed/detected in the measurement environment (wezterm was not on PATH). No stability comparison or Lua configuration test was performed. A terminal emulator does not choose Codex's sandbox and will not fix gh login, Chrome IPC or executor permissions. Treat the ergonomics differences below as hypotheses to verify separately; Windows Terminal/PowerShell is enough for the course.

# WezTerm mini-module

## Module goal
Give participants a simple, practical argument for **why and when** WezTerm can be more convenient than Windows Terminal in a workflow with agents (Claude Code/Codex/Gemini CLI), without turning it into a separate tooling track.

## When to show it
- **Terminal ergonomics**: the daily rhythm of work.
- **Tool comparison**: a quick reminder while working with TUIs/debugging.

## 5-minute comparison: WezTerm vs Windows Terminal

### WezTerm — what usually helps in agent work
1. **Possible ergonomic benefit:** splits, scrolling and rendering during long CLI sessions (not compared in this environment).
2. **Better configurability of shortcuts and layouts** for fast switching: code / tests / logs / agent.
3. **Notifications and sound signals** (e.g. a long command finishing, attention needed).
4. **Cross-platform consistency** (Windows/macOS/Linux) - easier to reproduce the workflow across machines.

### Windows Terminal — when it is OK
- For a simple, local workflow without many splits and without long TUI sessions.
- When the team wants a minimal setup and no extra installations.

## Trainer note (important)
- We do not promote "the one true terminal".
- We show the principle: **a tool should reduce friction, not inflate ego or the number of configurations**.
- If someone does not want to switch terminals - they keep their current setup and still complete the course with no loss of substance.

## Zoom/chat paste (short)
`WezTerm is an optional terminal. In this course we have not confirmed its advantage or any effect on the sandbox. Use the terminal available on the VM; check WezTerm separately if you care about its ergonomics.`

## Micro-checklist for the participant
- Does my current terminal lose me during longer agent sessions?
- Do I miss convenient splits and quick shortcuts?
- Do I need notifications when long commands finish?
- If 2+ answers are "yes" -> worth testing WezTerm after class.
