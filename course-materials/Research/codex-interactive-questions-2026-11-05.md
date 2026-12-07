# Codex Questions: Forms, Plan Mode, and In-Chat Answers

**Use Plan Mode to collect required decisions. If the form disappears, reply with a regular message and state your decision explicitly.**

This guide covers Codex CLI/TUI 0.166.0. The desktop app has its own UI; tool availability also depends on the model and session settings.

## 1. Collect decisions before writing

Check your version:

```bash
codex --version
```

While Codex is idle, run `/plan`. Then paste:

```text
Read the task description and relevant files. Collect the decisions needed for the PRD.
In Plan Mode, use request_user_input when available.
Group 2-3 independent questions if the tool supports it.
If an answer changes the next question, ask one at a time.
Wait for my answers before dependent decisions. Do not write any files yet.
```

In Plan Mode, the `request_user_input` form blocks execution until you answer. Its instructions allow up to three questions per call. The `Other` button lets you enter a custom answer.

The course skills `write-prd` and `write-adr` require at least five questions and answers before writing the document. You can collect them in two rounds, such as 3+2. That requirement comes from those skills, not from Codex itself.

## 2. Distinguish required questions from optional ones

**Required:** the next dependent step cannot proceed without your answer, such as choosing the MVP scope. Collect the answer in Plan Mode or in regular chat.

**Optional:** the answer helps, but the agent can do independent work in the meantime, such as inspecting the repo. That is how `request_user_input_async` works when available. Its schema and limits differ from the synchronous form; do not assume the three-question limit applies to it.

`accepted:true` only means the tool accepted the question. **It is not your answer or approval to proceed.** A pre-selected default recommendation, silence, or a timeout is not your decision either.

## 3. Using the async panel in the terminal

| Action | Default shortcut |
|---|---|
| Open the panel at `? N questions`; move to the next question | `Shift+Left`; alternative `Alt+Up` |
| Go back; collapse the panel on the first question | `Shift+Right`; alternative `Alt+Down` |
| Select an option | `Up`/`Down` arrow keys |
| Submit current answer | `Enter` |
| Custom answer | `Other` or start typing, then `Enter` |
| Skip question | `Ctrl+]` - skipping is not an answer |

Pressing the number of a labeled option can **submit immediately**. Read the option first. The async panel submits answers one at a time; the regular multi-question form steps through all questions and submits the full set at the end. Watch the key hints shown in your client.

Do not treat `Esc` as a universal "back": its behavior depends on focus and client. On desktop, users have reported losing an unsent answer after pressing `Esc`.

## 4. When the form disappears

Async controls can close when the agent's turn ends. That is a documented lifecycle limitation of the form. Similar behavior during Goal runs is tracked in an issue covering 0.166.0. OpenAI comments and traces from this version also point to turn boundaries; no separate bug triggered by an event inside a single turn has been confirmed.

If the question is still accessible, try `Shift+Left`. If you cannot answer in the panel, send a regular message:

```text
Answer to the MVP scope question: single-team app only.
That is my decision. Hold off on the PRD until I answer the remaining required questions.
If you need another required decision, ask one question in plain text
and end your turn so I can reply.
```

Re-triggering the form and immediately ending the turn can hide the controls again. Telling the agent "wait 60 seconds" does not fix a UI bug. The timer on the async panel is not proof that a choice will be auto-accepted.

## 5. Write the document after answering

Ask for a short summary of confirmed decisions. Then switch from Plan Mode to Default - in the TUI press `Shift+Tab` and check the mode indicator - and ask the agent to write the PRD or ADR.

Plan Mode is for analysis and planning; its instructions forbid writing files. Saying "now write the file" does not switch modes.

## Optional `AGENTS.md` snippet for the exercise

```markdown
## Questions during this exercise
- Check the task description and relevant files first; do not repeat questions already answered.
- Collect required PRD/ADR decisions before writing the document.
- In Plan Mode, use request_user_input when available. Group 2-3 independent questions when supported; ask one at a time when an answer changes the next question. Follow the current tool schema.
- In Default Mode, optional questions may run alongside independent work. If a decision is required or the form fails, ask one short plain-text question and end the turn. Wait for my answer before dependent work.
- accepted:true, a default option, no reply, and timeouts are never my decision or approval.
- Meet the question count required by the active skill; summarize agreed decisions before writing.
```

After adding the snippet, start a new session to make sure the instructions load. Remove any rules you do not want to keep once the exercise is done.

This snippet steers how the conversation runs. It does not add missing tools or fix UI bugs.

## What was checked in skill instructions

The currently used `write-prd` (Step 3) and `write-adr` (Step 2) skills require at least five questions and waiting for answers. Neither explicitly names `request_user_input`, `request_user_input_async`, timers, or grouping. Selecting the skill alone does not force a specific form. The audit covered identical installed and source copies.

Skill sources: [write-prd](https://github.com/EdukeyTeam/agent-toolbox/blob/main/skills/write-prd/SKILL.md), [write-adr](https://github.com/EdukeyTeam/agent-toolbox/blob/main/skills/write-adr/SKILL.md).

## Timers: two different behaviors in 0.166.0

- `request_user_input` in Default Mode, when exposed by the client (for example via the `default_mode_request_user_input` flag), is non-blocking. The overlay waits 60 seconds silently and then shows a 60-second countdown; when it expires, it returns an empty answer set, not the recommended option. User interaction pauses auto-close. In Plan Mode, this timer is disabled.
- The `request_user_input_async` panel has a separate display counter. In the inspected code, letting its 30 seconds expire neither submits an answer nor removes the questions. Do not confuse it with the overlay timer above.
- Prompting "no timers" does not change client code. For a required decision, use blocking Plan Mode or plain chat where the agent ends its turn and waits for your reply.

Release sources: [question overlay](https://github.com/openai/codex/blob/rust-v0.166.0/codex-rs/tui/src/bottom_pane/request_user_input/mod.rs#L264), [async panel state](https://github.com/openai/codex/blob/rust-v0.166.0/codex-rs/tui/src/bottom_pane/async_questions/state.rs#L14). Desktop behavior requires separate verification for its version.

## Sources

Official command docs, including `/plan`
https://learn.chatgpt.com/docs/developer-commands?surface=cli

Async question lifecycle - explanation from an OpenAI contributor in #49146, October 1, 2026
https://github.com/openai/codex/issues/49146

Disappearing controls during active TUI work - issue #54136
https://github.com/openai/codex/issues/54136

Report of lost answer after `Esc` in the desktop app, without a confirmed app version
https://github.com/openai/codex/issues/58997

Synchronous form source in release 0.166.0
https://github.com/openai/codex/blob/rust-v0.166.0/codex-rs/core/src/tools/handlers/request_user_input_spec.rs

Async form source in release 0.166.0
https://github.com/openai/codex/blob/rust-v0.166.0/codex-rs/core/src/tools/handlers/request_user_input_async.rs

Async panel shortcuts in release 0.166.0
https://github.com/openai/codex/blob/rust-v0.166.0/codex-rs/tui/src/keymap.rs#L1724

Verified November 5, 2026 against docs and release source code. User issues confirm the reported symptoms; no independent live reproduction on the form was run.
