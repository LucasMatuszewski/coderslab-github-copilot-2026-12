# Codex: Windows Sandbox, Regressions, and Interactive Questions

Status: November 6, 2026, checked against source code and CLI 0.166.0. Tool execution failures and disappearing questions have public issue reports and can interrupt work despite valid user intent. Not every failure is a configuration error. Still, keep user reports, code fixes, and specific test results separate.

## Working course procedure

In the course environment, the trainer verified a standard session with the daemon running: Windows `elevated`, `prefer_mxc = false`, profile `course-tools`, `on-request`, and `auto_review`. Context7, `gh repo view` reads, and the Playwright loop all worked. After changing settings, it was necessary to **restart the daemon and start a new session**, rather than resuming the previous one.

In a regular PowerShell window, after active tasks finish, using the same `CODEX_HOME` as the client:

```powershell
$env:Path = "$env:APPDATA\npm;$env:Path"
codex app-server daemon restart
codex app-server daemon version
codex
```

Start a new conversation and check `/permissions`, `/status`, and `/mcp`, then verify a `gh` read and your own Playwright session. Closing the TUI alone does not prove the server restarted. Restarting can interrupt other tasks belonging to that user. This is the verified procedure for this course, not a claim that settings can never change in a resumed conversation. [Source: daemon lifecycle](https://github.com/openai/codex/blob/rust-v0.166.0/codex-rs/app-server-daemon/README.md).

Full configuration and permission boundaries: [Windows quickstart guide](../agent-configs/codex/WINDOWS-QUICKSTART.md). `course-tools` keeps the sandbox active for regular commands, but it does not add `.env`/secrets read blocks, and selected `gh`/Playwright prefixes allow host execution. That is not proof that GitHub or Chrome run inside the sandbox. Do not put secrets in the course workspace. Prefix rules do not constrain every option, path, or browser profile.

## Different failures, different diagnoses

An ACL (Access Control List) is the Windows permission list on a file or directory; ACE entries define user or group rights. The older `elevated` backend sets up restricted accounts and ACLs. Elevation during setup does not mean every agent command runs as Administrator. MXC is a separate mechanism; do not diagnose every MXC error as ACL corruption. [Windows documentation](https://learn.chatgpt.com/docs/windows/windows-sandbox).

| Symptom | What is known and what to check |
|---|---|
| `parse deny-read ACL state` / `expected value at line 1 column 1` | Reports show `deny_read_acl_state.json` filled with NUL bytes after a crash. Confirm this exact error first and back up state; do not delete all of `CODEX_HOME`. Rebuilding the corrupted file does not fix every sandbox failure. [#34841](https://github.com/openai/codex/issues/34841), [#35718](https://github.com/openai/codex/issues/35718). |
| `os error 32` on `node_repl.exe` or a DLL | Documented conflict between an open file and an ACL operation. PR #51822 merged on October 7: regular files are no longer opened with `MAXIMUM_ALLOWED`; `WRITE_DAC` is requested only when ACL changes are needed. Check your version and exact error. Build `26.1007.21434` has reports of improvement, but the first release containing the fix was not established here. [#51601](https://github.com/openai/codex/issues/51601), [fix #51822](https://github.com/openai/codex/pull/51822). |
| MXC: intermittent `apply_patch` or `blocked by policy` errors | #56999 documents an edit failure. A later comment describes a browser launch refusal even in Full Access, without identifying the blocking layer. These are evidence of reported issues, not proof that MXC ignores all rules everywhere. [#56999](https://github.com/openai/codex/issues/56999). |
| `helper_unknown_error: setup refresh had errors` | Wrapper error message. You need the underlying error; the label alone does not tell whether the cause is JSON, a file lock, provisioning, or policy. #52545 does not confirm a shared root cause with `os error 32`. [#52545](https://github.com/openai/codex/issues/52545). |

`unelevated` does not provide the same deny-read blocks; it is not an equivalent substitute for a strict profile. Do not start by turning off the sandbox or approvals. Keep the working, tested backend; WSL2 or a separate VM are alternative environments that need their own verification, not an automatic cure. Do not recursively rewrite ACLs or wipe state based only on a generic error message.

## Why a question can disappear

In CLI 0.166.0, synchronous `request_user_input` is blocking in Plan Mode. Outside Plan Mode, availability depends on the client and feature flags, and a non-blocking question has a timer: in the inspected TUI code, **60 s of hidden wait + 60 s of visible countdown**, not a universal 10-15 s. The tool schema carries the questions; the model has no parameter to set a timeout or `is_blocking`. Prompting "wait" does not change client behavior. [Issue #37472](https://github.com/openai/codex/issues/37472), [handler](https://github.com/openai/codex/blob/rust-v0.166.0/codex-rs/core/src/tools/handlers/request_user_input.rs), [TUI timer](https://github.com/openai/codex/blob/rust-v0.166.0/codex-rs/tui/src/bottom_pane/request_user_input/mod.rs).

For a required decision, use Plan Mode. When the form is unavailable, the agent should ask plain-text questions and wait. An empty `answers` result or a timeout is not an answer or approval. Do not confuse the synchronous tool with separate async questions, whose card can have a different lifecycle. Public issue reports confirm the UX problem; they do not prove that every next token always dismisses the card. Do not add the undocumented `default_mode_is_blocking` flag or patch ASAR files as course instructions.

## How to evaluate critical reports

Client regressions, provisioning issues, unclear error messages, and question handling can genuinely block a sensible workflow. Criticism of that behavior is warranted. Still, an issue report, version number, reproduction, and fix are stronger evidence than speculation about organizational causes.

Partnership changes or app consolidation do not prove they caused a specific failure or model degradation. This material does not confirm any link to executive turnover, quantization, or emergency guardrail tightening, nor the claim that another tool always takes 40% fewer turns. Evaluate model quality and vendor comparisons on the same tasks, settings, costs, and dates - do not infer them from a sandbox error log.
