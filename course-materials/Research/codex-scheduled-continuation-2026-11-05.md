# Resuming a Specific Codex Session After a Rate-Limit Reset

Researched: 2026-11-05, local `codex-cli 0.166.0`. No real session was resumed, no credit/reset was consumed, and no schedule or service was created.

## Decision

**For an existing session managed by a local daemon, the best available command is `codex queue --thread UUID --message TEXT --resume`, run once at the stated reset time + 10 minutes.** It uses the thread's existing model, avoids launching a second copy via `exec resume`, and does not itself confirm that work started or finished.

**The CLI itself has no documented "wait until natural reset and resume this UUID" command.** An external one-shot timer can invoke native `queue`. The included `resume_once.py` is such a timer: by default it only prints the plan; execution requires `--run`.

**Unresolved automation gap:** a `queue` timer can send a single continuation message, but it does not transition a persistent goal from `usage_limited` back to `active`. A native app-server API for that exists and is documented below, though no client for it has been built or tested. Do not pitch the current helper as a complete automatic `/goal` recovery tool.

**Caution before running the helper:** the code inherits the full process environment. Testing showed a risk of picking up a different executor or state location. The helper is not approved for unattended runs in arbitrary environments without the validation described below. It was left untouched at the coordinator's request; fixing it belongs to the owner of the final artifact.

## Verified native capabilities

| Mechanism | What it does | Key limitation |
|---|---|---|
| `codex queue --thread UUID --message "..." --resume` | Queues a message to an existing thread; attempts to load it on the local daemon if needed | Requires a running daemon or explicit remote server. Exit code 0 alone does not prove resume succeeded: the CLI can warn about a failed resume and still exit 0 |
| `codex resume UUID` | Opens a previous thread in the interactive TUI | Requires a terminal; not a scheduler |
| `codex exec -C /abs/project -m MODEL -s SANDBOX resume UUID "..."` | Runs a non-TUI continuation preserving the UUID and history | Reloads config and passes model/provider/cwd/permissions from that config into resume. Do not assume identical settings to the earlier session |
| `/goal` | Persistent goal attached to a thread | Not a reset timer. After `UsageLimitExceeded`, the implementation sets the goal status to `usage_limited` |
| Scheduled tasks in app/web | Can schedule a continuation in an existing chat or a separate run | The CLI has no Scheduled interface. Not verified whether an arbitrary local CLI UUID can be targeted from web/app |

OpenAI documentation confirms `queue` semantics, its warning behavior, and the CLI/exec/TUI distinction: [Developer commands](https://learn.chatgpt.com/docs/developer-commands?surface=cli).

The app documentation covers scheduled tasks in an existing chat. Local tasks require the machine to be on and the app running; web does not maintain a local folder. This is a separate product surface - verify availability in the app you actually use: [Scheduled tasks](https://learn.chatgpt.com/docs/automations?surface=app).

## Key findings from exact 0.166.0 source code

1. `queue` sends `thread/queue/add`; with `--resume`, it checks status without fetching conversation history. If the thread is unloaded, it sends `thread/resume` with only the UUID and `exclude_turns: true`, preserving the thread's model, cwd, and permissions. `--model` and `-c model=...` are rejected. Sources: [queue_cmd.rs](https://github.com/openai/codex/blob/rust-v0.166.0/codex-rs/cli/src/queue_cmd.rs), [session_queue_commands.rs](https://github.com/openai/codex/blob/rust-v0.166.0/codex-rs/tui/src/session_queue_commands.rs).
2. `exec resume` forwards the invocation's config into `ThreadResumeParams`. Headless mode does not prompt a human for escalation by default (`approval_policy=never`), while the sandbox stays active. Do not equate this with interactive approval behavior or with a sandbox bypass. Source: [exec/src/lib.rs](https://github.com/openai/codex/blob/rust-v0.166.0/codex-rs/exec/src/lib.rs), functions `thread_resume_params_from_config`, `build_exec_config`, and `ConfigOverrides`.
3. A terminal `UsageLimitExceeded` stops an active goal as `usage_limited`. On reload, the runtime automatically continues only goals in state `active`. The TUI offers goal resume for `paused`, `blocked`, and `usage_limited` as well. Reopening a thread or queuing the text `/goal resume` does not execute the TUI slash command. Sources: [goal runtime](https://github.com/openai/codex/blob/rust-v0.166.0/codex-rs/ext/goal/src/runtime.rs), [goal extension](https://github.com/openai/codex/blob/rust-v0.166.0/codex-rs/ext/goal/src/extension.rs), [TUI goal actions](https://github.com/openai/codex/blob/rust-v0.166.0/codex-rs/tui/src/app/thread_goal_actions.rs).

General overview of goal persistence and safe continuation boundaries: [Using Goals in Codex](https://developers.openai.com/cookbook/examples/codex/using_goals_in_codex). For goal status after hitting a usage limit, the 0.166.0 source above is authoritative, not the broad "Goals persist" summary.

## Identity and settings

- Take the UUID directly from the target session, such as the resume command printed when exiting the TUI. Do not use `--last`, non-unique names, or full transcript searches.
- `CODEX_HOME` is a path to an existing config/state/auth directory, not an account address. The same path does not guarantee nobody switched logins in the meantime. Before pausing work, check the account and model in the target session with `/status`; do not read token files.
- `queue -C /abs/project` sets the local client's launch context. The existing thread's actual working directory stays on the thread. Pointing at a project path does not move context across machines or between Windows and WSL.
- A session requiring `-p NAME` needs separate connection validation. A profile or custom loader can disable local daemon sharing; simply passing `-p` does not guarantee delivery to the existing owner. The helper deliberately rejects profiles, remote endpoints, and arbitrary overrides: use it only for a verified default local daemon under the given `CODEX_HOME`.
- If you must use headless `exec resume`, explicitly match the prior model/provider/profile and the same or narrower sandbox. Never add `--approve-for-me`, `danger-full-access`, `--ignore-rules`, or bypasses to "fix" unattended execution.
- Never run two independent `exec resume` processes against the same active thread. `queue` talks to the existing owner.

## Five-hour window and timing

Do not blindly calculate `now + 5 h`: use the actual reset time shown for your account and specific limit, then add 10 minutes. A short-window reset does not clear a weekly limit or other blocks. Current pricing docs vary limits by plan and point to `/status` or the dashboard; do not promise every account a five-hour reset: [Pricing / usage limits](https://learn.chatgpt.com/docs/pricing).

Example: reset at `2026-11-06T05:50:00+00:00` -> single attempt at `2026-11-06T06:00:00+00:00`. Reset at 06:00 -> attempt at 06:10. Both date and UTC offset are required so "06:00" never depends on an accidental system timezone. In November, Poland is `+01:00` and Lisbon is `+00:00`. On DST transition dates, use the offset valid for the actual run timestamp.

## Existing tools and skills

- Built-in `queue` is currently a better fit than driving the TUI externally or spawning a second headless process.
- Installed `codexbar 0.30.0`: checked via `--help` only. It exposes `usage` reads plus account/provider/source selection, with no scheduling or session-resume command in `--help`. No real account, cookie, or token was queried.
- Installed skills directories had no dedicated Codex post-limit resume skill. `agent-usage-analytics` reads quota via an authenticated CLI without a model turn; `respond-to-code-review` has a narrow watcher for a different workflow. Neither resumes a specific session at reset time. Checked `SKILL.md` names/text and filenames only; no transcripts were opened.
- Context7: ran `library "OpenAI Codex"` first, then two `docs` calls on `/openai/codex`. Results clarified resume semantics, but scheduling coverage was too high-level; filled in with official docs and release source code.

## Helper and validation

Instructions and scripts: [scheduled-continuation](../agent-configs/codex/scheduled-continuation/README.md).

The helper takes an exact UUID, existing absolute paths for Codex/project/`CODEX_HOME`, reset timestamp with UTC offset, buffer, and a new log path. Default dry-run does not sleep, write a log, or invoke the CLI. `--run` waits in the foreground and executes one `queue --resume`; it does not install a service. On POSIX, the log is created with mode `0600` and never overwrites an existing file. On Windows, place the log inside an already-private directory with proper ACLs; mode `0600` does not replace Windows ACLs.

Defaults: 12 h max wait, 5 min max wakeup drift, 120 s timeout for the `queue` call itself. The wait cap still holds if the system clock pauses or jumps backward. Errors and timeouts never retry. A timeout means delivery state is uncertain: do not re-run automatically. Detecting the warning `could not resume thread` returns exit code 3 even though the CLI exited 0. Exit code 5 means no recognized receipt matched the given UUID. Helper exit code 0 means only a recognized queue receipt with no detected warning - never "the agent finished the task." Subsequent work inside the daemon has its own lifetime and approval flow; the helper's timeout does not cap it.

Verification: `python3 -m unittest -v test_resume_once.py` - **14 tests OK**, including a real subprocess against a synthetic CLI and an injected clock. Covered: dry-run, exact UUID/cwd/`CODEX_HOME`, buffer, invalid dates/missing offset, missing paths, too-far/past timestamps, missing session reported by stub, resume warning with exit 0, timeout without retry, late wakeup, stalled clock, private non-overwriting log, and slash-command rejection. The helper intentionally does not scan sessions: a non-existent real session is rejected by the server during the single attempt.

The real CLI parser was checked only with `--help`-terminated commands and a synthetic UUID. **Not tested live:** resuming after quota exhaustion, unblocking a `usage_limited` goal, running on Windows, or hardware wake-from-sleep. No live attempt was scheduled.

## Platform limitations

Linux/WSL: the timer and daemon must run in the same distro/environment as the session; the terminal/timer process must stay alive, and the machine must stay powered on. Locking the screen is different from sleep. Never promise wake-from-sleep.

Windows: a native PowerShell session requires native Codex and its Windows `CODEX_HOME`. A WSL session requires running the timer inside the right WSL distro, not with the Windows `.codex` folder. The Python helper handles Windows paths, though it was not run on Windows. For installs exposing only a `codex.cmd` wrapper, verify safe invocation from PowerShell - do not assume it is a native `codex.exe`.

If someone believes `queue` automatically re-activates a `usage_limited` goal or that scheduled tasks can directly target any local CLI UUID, verify it on this exact version or against a concrete API contract. Current evidence does not support either claim.

## Addendum: native goal resume without TUI

**The API exists: `thread/goal/set`.** In 0.166.0 this method is not marked experimental; the repo includes the test `thread_goal_methods_are_not_marked_experimental`. The `codex app-server` CLI subcommand itself still carries an experimental label. This is an app-server client contract, not a ready-made `codex goal resume` CLI command.

Minimal JSON-RPC request over an already initialized connection to the session owner, **after explicit user authorization to resume this goal**:

```json
{"id":2,"method":"thread/goal/set","params":{"threadId":"11111111-1111-4111-8111-111111111111","origin":"user","status":"active"}}
```

Omitting `objective` preserves the goal text, and omitting `tokenBudget` preserves the budget. Do not send `tokenBudget: null` - that modifies the budget rather than preserving it. If no goal exists, a status-only update is rejected. An exceeded goal token budget still caps work; setting status does not bypass either the budget or account quota.

TUI `/goal resume` calls `thread_goal_set` with `origin: User`. The processor records user intent, updates state, and triggers runtime effects. For a loaded thread, transitioning to `active` calls `continue_if_idle()`; for an unloaded thread, you also need a proper `thread/resume` on the same server. A client should call `thread/goal/get` first, verify the expected existing goal is in `usage_limited` (or another explicitly targeted state), then update status alone and inspect the response. Piping raw JSON lines without proper handshake and response handling is not verified automation.

Contracts and implementation:

- [ThreadGoalSetParams and ThreadGoalMutationOrigin](https://github.com/openai/codex/blob/rust-v0.166.0/codex-rs/app-server-protocol/src/protocol/v2/thread.rs), lines 870-900: `threadId`, optional `origin`, `objective`, `status`, `tokenBudget`.
- [Method and non-experimental test](https://github.com/openai/codex/blob/rust-v0.166.0/codex-rs/app-server-protocol/src/protocol/common.rs), `ThreadGoalSet` and `thread_goal_methods_are_not_marked_experimental`.
- [TUI calls the same contract](https://github.com/openai/codex/blob/rust-v0.166.0/codex-rs/tui/src/app_server_session.rs), `thread_goal_set`.
- [Processor preserves omitted fields and applies runtime effects](https://github.com/openai/codex/blob/rust-v0.166.0/codex-rs/app-server/src/request_processors/thread_goal_processor.rs), `thread_goal_set_inner`.
- [GoalService preserves objective/budget](https://github.com/openai/codex/blob/rust-v0.166.0/codex-rs/ext/goal/src/api.rs), `set_thread_goal`; [runtime continues an active goal](https://github.com/openai/codex/blob/rust-v0.166.0/codex-rs/ext/goal/src/runtime.rs), `apply_external_goal_set`.

An agent receiving a regular `queue` message **has no tool to resume a goal**: only `get_goal`, `create_goal`, and `update_goal` are exposed. `update_goal` accepts only `complete`, `blocked`, and `paused`, and explicitly forbids resuming. `create_goal` rejects a new goal while an existing one is unfinished. Bottom line: sending "resume the goal" in a queued message does not replace the native API call or the user running `/goal resume` in the TUI. Sources: [goal spec](https://github.com/openai/codex/blob/rust-v0.166.0/codex-rs/ext/goal/src/spec.rs), [goal tool](https://github.com/openai/codex/blob/rust-v0.166.0/codex-rs/ext/goal/src/tool.rs).

`codex app-server proxy --help` confirms a native stdio transport to an already running local socket, including via `--sock`. Neither the proxy nor a client was run or built. The best verified user path remains `/goal resume` inside the target session; an unattended one-shot `thread/goal/set` client would be a separate build-and-test task.

## Addendum: environment inheritance

A synthetic test showed that the initial helper inherited executor and state-location selectors. The final version rejects known overrides when present (even if empty): `CODEX_SQLITE_HOME`, `CODEX_EXEC_SERVER_URL`, the four `CODEX_EXEC_SERVER_NOISE_` selectors listed below, and workload-identity variables. A regression test failed before the fix and passed after; the error prints only variable names, never values. No real values or secrets were read.

In the inspected CLI code, **there is no automatic interpretation of a generic `CODEX_REMOTE_*` prefix** as `--remote`: the endpoint comes from an explicit `remote` argument, and the auth token variable name comes from `--remote-auth-token-env`. `CODEX_REMOTE_TOKEN` examples in tests are names passed via that flag, not magic selectors. Do not claim that any `CODEX_REMOTE_*` variable automatically redirects the daemon. Still, the helper does pass such variables through.

Actual selectors in the source:

| Variable / config | Effect |
|---|---|
| `CODEX_EXEC_SERVER_URL` | Legacy execution environment selector; can point to a remote executor. Value `none` disables environment access rather than forcing local execution |
| `CODEX_EXEC_SERVER_NOISE_REGISTRY_URL`, `CODEX_EXEC_SERVER_NOISE_ENVIRONMENT_ID`, `CODEX_EXEC_SERVER_NOISE_AUTH_TOKEN`, optional `CODEX_EXEC_SERVER_NOISE_CHATGPT_ACCOUNT_ID` | Noise remote environment configuration |
| `CODEX_SQLITE_HOME` | Relocates the state database independently of `CODEX_HOME` |
| `OPENAI_FEDERATION_RULE_ID`, `OPENAI_IDENTITY_TOKEN_FILE`, `OPENAI_WORKLOAD_IDENTITY_CONTEXT` | Select/configure workload identity; this path can bypass normal local daemon sharing |
| `$CODEX_HOME/environments.toml` | Can define remote environments even without any of the variables above |

Sources: [executor environment](https://github.com/openai/codex/blob/rust-v0.166.0/codex-rs/exec-server/src/environment.rs), [environment provider](https://github.com/openai/codex/blob/rust-v0.166.0/codex-rs/exec-server/src/environment_provider.rs), [state constant](https://github.com/openai/codex/blob/rust-v0.166.0/codex-rs/state/src/lib.rs), [workload identity](https://github.com/openai/codex/blob/rust-v0.166.0/codex-rs/login/src/auth/workload_identity.rs), [CLI remote parser](https://github.com/openai/codex/blob/rust-v0.166.0/codex-rs/cli/src/main.rs), [session-command connection selection](https://github.com/openai/codex/blob/rust-v0.166.0/codex-rs/tui/src/session_archive_commands.rs).

The helper aborts on known environment selectors instead of silently stripping them. It does not parse `environments.toml` or inspect the live daemon config. Verify the existing thread's context before arming the timer, and use a verified native client when a remote environment is configured. Errors report variable names only, never values. The helper's environment guard does not change an already running daemon and does not prove where the existing thread executes tools - check that before arming the timer.

## Additional verification for review

**Exact daemon status check:** `CODEX_HOME='/abs/dir/.codex' /abs/path/codex app-server daemon version`. Built-in 0.166.0 `--help` documents JSON output for the CLI version and the running app-server. There is no `codex app-server daemon status` command (checked via `--help`; the parser rejects it). For `version`, check exit code 0 plus JSON `status: "running"` and `appServerVersion`; printing only the local Codex version is not enough. A missing daemon or failed probe returns an error rather than auto-starting. Use the exact same binary and `CODEX_HOME` as `queue`.

Preflight safety verified from source: [app-server-daemon/lib.rs](https://github.com/openai/codex/blob/rust-v0.166.0/codex-rs/app-server-daemon/src/lib.rs), lines 416-419 dispatch `Version` directly to `version()` before any lock or mutation path; `version()` at lines 691-702 reads config, probes the existing socket, and returns `LifecycleStatus::Running` with the server version. [client.rs](https://github.com/openai/codex/blob/rust-v0.166.0/codex-rs/app-server-daemon/src/client.rs), `probe` at lines 34-60 uses a 2 s timeout, connects to the socket, runs `initialize`/`initialized`, and closes. It does not start a daemon, resume a session, or run a model turn. Checked via `--help` and source only - no live account or daemon probe was executed.

**`queue` does not start a missing managed daemon.** `start_app_server_for_session_command` checks for an existing default socket. When none exists, `app_server_target_for_launch` selects `Embedded`; a failed connection to an existing socket can also fall back to embedded. `queue` can then persist the message, after which `resume_if_unloaded` rejects embedded mode with `start a local daemon or specify a server with --remote` and prints a warning while exiting 0. Sources: [session_archive_commands.rs](https://github.com/openai/codex/blob/rust-v0.166.0/codex-rs/tui/src/session_archive_commands.rs), lines 271-294; [tui/lib.rs](https://github.com/openai/codex/blob/rust-v0.166.0/codex-rs/tui/src/lib.rs), `app_server_target_for_launch` lines 1063-1100 and `start_app_server` lines 580-624; [session_queue_commands.rs](https://github.com/openai/codex/blob/rust-v0.166.0/codex-rs/tui/src/session_queue_commands.rs), `resume_if_unloaded`.

**A managed daemon survives closing the TUI/terminal; an embedded app-server has no such contract.** The backend binds null stdin, calls `setsid()` on Unix, and sets `DETACHED_PROCESS | CREATE_BREAKAWAY_FROM_JOB | CREATE_NO_WINDOW` on Windows, with a comment about surviving terminal/SSH close. Remote client shutdown closes the WebSocket via `stream.close()` instead of shutting down the service. Sources: [backend/pid_start.rs](https://github.com/openai/codex/blob/rust-v0.166.0/codex-rs/app-server-daemon/src/backend/pid_start.rs), lines 112 and 160-183; [remote.rs](https://github.com/openai/codex/blob/rust-v0.166.0/codex-rs/app-server-client/src/remote.rs), lines 351-363. Verified from source; no live TUI was closed. This does not guarantee survival across sleep/reboot and does not keep a separate foreground timer alive.

**Exact 0.166.0 output literals** from [session_queue_commands.rs](https://github.com/openai/codex/blob/rust-v0.166.0/codex-rs/tui/src/session_queue_commands.rs), lines 84-96:

```text
stdout: Queued message {queued_submission.id} for thread {thread_id}.
stderr on failed resume: Warning: message was queued, but could not resume thread {thread_id}: {err:#}
```

These are literals from this release, not a promise of an unchanging text contract across future versions. A receipt confirms queuing, not that a turn started.

**Implementation conclusion: `usage_limited` goal status alone does not block normal user input from `queue`.** `ThreadQueueRequestProcessor::add` checks ownership and direct-input eligibility, and `QueuedItemService::enqueue` wakes a loaded thread. `dispatch_if_idle` submits `TurnInput::UserInput` via `start_turn_if_idle` with trigger `queue`. Neither that path nor turn acceptance checks goal status. Account quota can still reject the turn, of course. Preconditions: thread loaded and idle, direct input permitted, server and quota available. `wake_if_loaded` does not wake `AgentStatus::Interrupted`, and the idle hook skips `ThreadIdleCause::Interrupted`. No live post-limit test was run. Sources: [thread_queue_processor.rs](https://github.com/openai/codex/blob/rust-v0.166.0/codex-rs/app-server/src/request_processors/thread_queue_processor.rs), `add` lines 76-96; [queue/service.rs](https://github.com/openai/codex/blob/rust-v0.166.0/codex-rs/ext/queue/src/service.rs), `enqueue` lines 265-279, `dispatch_if_idle` lines 405-465, `wake_if_loaded` lines 472-482, `on_thread_idle` lines 549-566; [core/session/turn_input.rs](https://github.com/openai/codex/blob/rust-v0.166.0/codex-rs/core/src/session/turn_input.rs); [core/codex_thread.rs](https://github.com/openai/codex/blob/rust-v0.166.0/codex-rs/core/src/codex_thread.rs), `start_turn_if_idle`, `submit_turn_input_with_mode`.

**`-C` after `queue` works locally.** `configure_help` in [queue_cmd.rs](https://github.com/openai/codex/blob/rust-v0.166.0/codex-rs/cli/src/queue_cmd.rs) lists `cd` under `Local server options (without --remote)`, and `validate_options` allows `cd` without `--remote` while rejecting `cd` + `--remote`. Checked the local parser with a `--help`-terminated call: `codex queue -C /tmp --thread 11111111-1111-4111-8111-111111111111 --message 'synthetic grammar check' --resume --help` exited 0. No message was sent.

Time tracking uses a monotonic clock and re-checks the wait budget after wakeup before sending, rather than summing requested sleep intervals.
