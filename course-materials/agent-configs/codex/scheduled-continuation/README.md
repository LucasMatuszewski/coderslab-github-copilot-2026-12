# One-time Codex continuation after a limit reset

**In Codex CLI 0.166.0, use `queue` with a specific UUID; start a one-time timer at the reset time + 10 minutes.** This is an attempt to send a continuation, not a guarantee that the limit is gone or that the work gets finished.

**Where this approach stops:** the timer does not automatically move a persistent `usage_limited` goal back to `active`. A fully unattended goal resume needs the native app-server API or another verified integration. Here, the safe path for a goal is `/goal resume` in the right session after the reset. The helper supports the verified default local daemon and rejects known executor/state selectors; all other process variables are inherited.

## 1. Before the break

In the right session, check `/status`: account, model, limits and reset time. Write down the exact session UUID, for example from the `codex resume UUID` command shown when you exit the TUI. Keep the absolute project directory and the `CODEX_HOME` directory this session uses. Do not use `--last`.

If you work with a goal, check `/goal`. After a limit error it can be `usage_limited`; in the TUI, use `/goal resume` after the reset. Reopening the thread does not by itself guarantee that the goal becomes active. The text `"/goal resume"` sent through `queue --message` does not replace the command typed in the TUI.

## 2. Check the daemon before you set the timer

`queue` does not start a missing daemon. A managed daemon runs independently of the terminal; the embedded server used, for example, with `--no-daemon` has a different lifecycle. Do not assume that leaving some window open keeps a daemon running.

For the same executable and `CODEX_HOME`, run a status read that starts neither the daemon nor a model:

```bash
CODEX_HOME='/home/YOUR_LOGIN/.codex' codex app-server daemon version
```

```powershell
$env:CODEX_HOME = 'C:\Users\YOUR_LOGIN\.codex'
codex app-server daemon version
```

Require exit code 0 and JSON with `status: "running"` and `appServerVersion`. If the read fails, do not arm the timer; check how the session was started. This preflight was verified against the code and help of version 0.166.0, without a run against a real daemon. Even a passing preflight does not guarantee that the daemon will still be running in a few hours.

## 3. Native command

Linux/WSL, with your own values filled in:

```bash
CODEX_HOME='/home/YOUR_LOGIN/.codex' codex queue \
  -C '/absolute/project/dir' \
  --thread '11111111-1111-4111-8111-111111111111' \
  --message 'Continue the agreed task from the last checkpoint. Keep the scope, model and permissions. If the limit still blocks work, end this attempt and give the reason.' \
  --resume
```

Windows PowerShell, for a **native Windows session**:

```powershell
$env:CODEX_HOME = 'C:\Users\YOUR_LOGIN\.codex'
codex queue -C 'C:\projects\my-project' `
  --thread '11111111-1111-4111-8111-111111111111' `
  --message 'Continue the agreed task from the last checkpoint. Keep the scope, model and permissions. If the limit still blocks work, end this attempt and give the reason.' `
  --resume
```

Replace the sample UUID with the real one. If the session needs a profile, verify the connection to its server separately - adding `-p` alone can turn off sharing of the local daemon. Queue uses the thread's model and needs a local daemon or an explicitly selected server. Do not add `--model` or flags that bypass approvals or the sandbox.

**Warning:** the CLI can print `Warning: message was queued, but could not resume thread ...` and still return exit code 0. Check the message and the target thread. Do not send a duplicate right away: the first message may already be queued.

## 4. One-time timer with the included helper

The `resume_once.py` script needs Python 3 and runs in the foreground. Run a dry run first. Example: reset on November 6, 2026 at 05:50 UTC, run at 06:00 UTC. If the reset is at 06:00, pass 06:00 and you get an attempt at 06:10. Use your own date, offset and paths.

Linux/WSL:

```bash
python3 '/absolute/path/resume_once.py' \
  --session '11111111-1111-4111-8111-111111111111' \
  --project '/absolute/project/dir' \
  --codex-home '/home/YOUR_LOGIN/.codex' \
  --codex '/absolute/path/to/codex' \
  --reset-at '2026-11-06T05:50:00+00:00' \
  --buffer-minutes 10 \
  --message 'Continue the agreed task from the last checkpoint; keep the scope and permissions. If the limit still blocks work, end this attempt and give the reason.' \
  --log '/absolute/path/new-resume-log.jsonl'
```

Windows PowerShell, **only if you have a verified native `codex.exe` and Python**:

```powershell
$resumeArgs = @(
  'C:\tools\resume_once.py',
  '--session', '11111111-1111-4111-8111-111111111111',
  '--project', 'C:\projects\my-project',
  '--codex-home', 'C:\Users\YOUR_LOGIN\.codex',
  '--codex', 'C:\absolute\path\codex.exe',
  '--reset-at', '2026-11-06T06:50:00+01:00',
  '--buffer-minutes', '10',
  '--message', 'Continue the agreed task; keep the scope and permissions. If the limit still blocks work, end this attempt and give the reason.',
  '--log', 'C:\Users\YOUR_LOGIN\private\new-resume-log.jsonl'
)
py -3 @resumeArgs
```

Both variants point to the same moment: 05:50 UTC = 06:50 in Poland in November (UTC+01:00). To arm the timer after you review the plan, rerun the Linux command with `--run` at the end; in PowerShell use `py -3 @resumeArgs --run`. The log directory must already exist and the log file must be new. On Windows, pick a private directory with a suitable ACL.

The helper does not install a scheduler, does not reset the limit, does not spend credits and does not switch the account or model. It does not support profiles or remote servers - for those, use the explicit native command in the right environment. It rejects known overrides of the executor, identity or state location (for example `CODEX_EXEC_SERVER_URL`, `CODEX_SQLITE_HOME`) and prints only the variable names. It does not inspect remote configuration in files or in the running daemon - confirm the thread's local context before you run it. Exit code 2 means a validation/argument error; 4 means aborted without sending (too late, clock change or wait budget used up). Code 1 means the CLI call failed (the original code is written to the log); 5 means no recognized acknowledgment for the given UUID. Code 3 means "message queued, resume failed"; 124 means a timeout with uncertain delivery. There are no automatic retries.

Before you use it, verify that the daemon and environment are local. The helper rejects the presence of exactly these variables, even with an empty value:

- `CODEX_SQLITE_HOME`, `CODEX_EXEC_SERVER_URL`;
- `CODEX_EXEC_SERVER_NOISE_REGISTRY_URL`, `CODEX_EXEC_SERVER_NOISE_ENVIRONMENT_ID`, `CODEX_EXEC_SERVER_NOISE_AUTH_TOKEN`, `CODEX_EXEC_SERVER_NOISE_CHATGPT_ACCOUNT_ID`;
- `OPENAI_FEDERATION_RULE_ID`, `OPENAI_IDENTITY_TOKEN_FILE`, `OPENAI_WORKLOAD_IDENTITY_CONTEXT`.

It does not inspect `CODEX_HOME/environments.toml` or the running daemon's configuration. Do not print token values or delete settings blindly. [Report and sources](../../../Research/codex-scheduled-continuation-2026-11-05.md).

Leave the timer process and the daemon running. Do not close the terminal, shut down the computer or let it sleep. In WSL, start the timer in the same distribution as the session. The helper can abort the attempt if it wakes up too late; it does not wake the computer. Afterwards, check the target thread and the log. A successful send alone does not mean the task is done.

Output is read explicitly as UTF-8. On Windows, the helper rejects `.cmd`, `.bat` and `.ps1` wrappers; for an npm install, check `(Get-Command codex).Source` and the right way to launch it. Do not guess the path inside the package. The Windows variant is untested; on the course, use it as a reference and check the practical resume with the native command.

## 5. Native alternative in the app

If you work in the app or web chat, check whether Scheduled is available and ask for a **one-time continuation of the same chat** at a specific date and time with a time zone. This is an app feature, not a CLI command for any local UUID. For local files, you need the app running on a computer that is on. This scheduler was not tested on a real account.

OpenAI docs: [queue and resume](https://learn.chatgpt.com/docs/developer-commands?surface=cli), [Scheduled tasks](https://learn.chatgpt.com/docs/automations?surface=app), [Goals](https://developers.openai.com/cookbook/examples/codex/using_goals_in_codex).

Verification: CLI 0.166.0 syntax and 14 synthetic helper tests on Linux. A real resume after a limit and Windows were not tested.

The timing check uses a monotonic clock and rechecks the budget after wakeup, before sending. It does not just add up the requested sleep intervals.
