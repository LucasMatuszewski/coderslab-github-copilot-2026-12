# Handy.computer mini-module (optional)

## Module goal
Show participants an **optional** voice workflow (STT + translation) without changing the course's main path (Claude Code-first, terminal-first). The module adds ergonomics, not tool chaos.

## When to show it
- **Optionally in the tool-comparison block; a short voice demo.**
- Show it only if:
  - the group signals fatigue from typing long prompts,
  - questions about voice/mobile work come up,
  - we have a stable computer and a working microphone.
- Skip it without harming the course outcome if time is tight.

## Installation window (for a live demo)
- **5-8 min max** (not longer):
  1. A quick download/launch of the tool.
  2. Microphone and language test.
  3. One transcription prompt + one translation prompt.
- If installation exceeds 8 min -> switch to plan B (screenshots/example output), so the schedule survives.

## Two voice prompts to demonstrate

### Prompt 1 — transcribe a technical note
`Rewrite this as a short technical note in English: goal of the task, assumptions, risks, next step. Keep the format: 1) Goal 2) Assumptions 3) Risks 4) Next step.`

### Prompt 2 — PL->EN translation for team work
The demo translation pair stays Polish->English (the trainer's real working setup: a Polish company working with English-speaking teams):
`Translate into business-technical English, keep the meaning and the domain shorthand. At the end add 3 short alternative versions that are more: (a) formal, (b) neutral, (c) concise for chat.`

## Fallback when the VM/laptop cannot cope
- We do not fix the environment in front of the whole group.
- We show a prepared input->output example (a screenshot or a ready snippet).
- A participant with a problem does the module after class with this checklist:
  1. microphone permissions,
  2. input/output language,
  3. a 30-second audio test,
  4. exporting the text into a prompt in Claude Code.
- Trainer message: "This is an ergonomic add-on. The course's main workflow runs without this module."

## Risks and security boundaries
- Do not dictate sensitive data or customer data.
- In regulated environments: neutral/sample content only.
- Voice input supports preparing a prompt/note; it does not replace review of technical decisions.

## Zoom/chat paste (short)
`Handy.computer is an optional add-on: it speeds up voice notes and PL->EN translations, but the core of the course stays Claude Code-first. If the installation demo drags on, we show a ready example and return to the main path.`

## Micro-checklist for the participant
- Am I wasting time typing long notes/prompts by hand?
- Do I need quick PL->EN translation for team work?
- Does my laptop/microphone run stably?
- If 2+ answers are "yes" -> worth testing the module after class.
