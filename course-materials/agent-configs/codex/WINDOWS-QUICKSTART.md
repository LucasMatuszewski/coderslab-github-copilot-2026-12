# Codex on Windows: user and course settings

## 1. Set up the user configuration

If provisioning asks for UAC, an authorized user or IT approves it. If you lack the required permissions, ask the trainer or IT to prepare the environment; do not work around company policy.

Open a **regular Windows PowerShell**. Find the file Codex uses:

```powershell
if ($env:CODEX_HOME) {
    $codexSettings = Join-Path $env:CODEX_HOME 'config.toml'
} else {
    $codexSettings = Join-Path $env:USERPROFILE '.codex/config.toml'
}
notepad $codexSettings
```

Back up the file before you edit it. **Merge the entries below into the existing file**; keep your other settings and do not add a second `[windows]` or `[features]` table.

```toml
# Demonstration only: disables the local sandbox. Keep it commented out.
# sandbox_mode = "danger-full-access"

# Normal sandbox and an automatic reviewer for requests for extra access.
default_permissions = ":workspace"
approval_policy = "on-request"
approvals_reviewer = "auto_review"

[windows]
sandbox = "elevated"

[features]
prefer_mxc = false
network_proxy = false
```

If you are switching to this profile system, comment out any other active `sandbox_mode` and remove an active `[sandbox_workspace_write]` table. Do not mix the two configuration systems. `prefer_mxc = false` together with `elevated` selects the course Windows variant. Keep `network_proxy = false` explicit: merging keeps your other settings, so an older `network_proxy = true` would otherwise stay active. Admin policy or an explicit settings override can still take precedence.

## 2. Restart the server and start a new chat

Finish your agent tasks and close the Codex interfaces. Restarting the server disconnects every session of this user that uses it. In a regular PowerShell, in your repo directory, run in order:

```powershell
$env:Path = "$env:APPDATA\npm;$env:Path"
codex app-server daemon restart
codex app-server daemon version
codex
```

Check that the restart succeeded. Set PATH before you restart the daemon. The PATH line makes the installed Playwright CLI available in this window and in Codex started from it; it does not install the tool. Start a new chat to check the new defaults. A resumed chat can restore its saved profile. Do not use `--no-daemon` in the standard course test.

After you update **only the CLI** and want the server on the same version, run `codex app-server daemon update --from-cli` before the restart and approve the package replacement. You do not need this after an ordinary config edit. The commands were checked against the CLI 0.166.0 help. In the TUI, the alternative is `/daemon` and **Restart background server**.

## 3. Choose where the course profile applies

- **Only in the course repo:** keep the global `default_permissions = ":workspace"`. This repo's trusted `.codex/config.toml` selects `course-tools` and defines the profile and the rules in `.codex/rules/course.rules`.
- **In all your projects:** merge the `[permissions]` definitions from [permissions.toml](permissions.toml) or [config.toml](config.toml) into your user configuration. Then set `default_permissions = "course-tools"` there and copy the reviewed [rules/course.rules](rules/course.rules) to `$CODEX_HOME/rules/course.rules` (default `~/.codex/rules/course.rules`). The rules then apply to you in other projects too. A specific project's configuration can select a different profile.

Setting the name `course-tools` globally is not enough: the profile definition must also be available outside the course repo. Do not copy the whole file over your existing configuration without reviewing it; merge the sections you need. The full example also includes optional models and MCP servers.

## 4. Verify it works

In a new session, check `/permissions`, `/status` and `/mcp`. In the course repo we expect `course-tools` and a Context7 connection. The file/network profile and the approval reviewer are separate settings: `on-request` + `auto_review` turns on "Approve for me" with a custom profile too.

Ask the agent, one at a time, to run:
1. Context7: `resolve-library-id` for Tailwind CSS, then `query-docs` with the returned ID.
2. `gh repo view OWNER/REPO --json name` for your repo.
3. Separate `playwright-cli open about:blank --browser=chrome --headed`, `playwright-cli snapshot`, `playwright-cli close`. For `open`, Auto-review makes the decision, not you.

These three tools working does not prove isolation: they also work with the sandbox turned off. Also ask for two separate commands **with no escalation, no allow exception and no retry outside the sandbox**: write a new synthetic file in the workspace (it must succeed) and write a uniquely named file outside every allowed directory, for example in your home directory if it is not the workspace or temp (it must be refused). Do not approve escalation for this test; auto-review can approve it without asking you, so check in the tool trace that the command really stayed in the sandbox. If the file outside the boundary was created, delete only that file from your own terminal. If the write outside the boundary succeeds, do not treat the sandbox as verified; check the effective configuration. This is a separate boundary test, not a repeat of the gh/Playwright calls.

In this test, use the default Playwright session and put the command before the options so the prefix rule matches. If a tool fails, give the trainer the command and the non-secret error. A 401 from the sandbox does not automatically mean the user is logged out. Do not print tokens or the whole environment.

Comparison of ACL/MXC errors and question-form behavior: [Codex facts and limitations](../../Research/codex-sandbox-facts-and-limitations-2026-11-06.md).

### Before you add a real API key

Test data can be synthetic, but an API key is a real secret. Do not add it to a workspace with `course-tools` active.

First create a file with a **fake** value in exactly the location and under the name you will use for the key, for example `app/.env`. Select the strict `course-workspace` profile in a new session and check that reading this file is blocked. The list covers `.env`, `.env.local`, `.env.dev`, `.env.prod`, `.env.test` and the listed `secrets`; it does not cover arbitrary names such as `.env.development.local`. If the test does not confirm the protection, do not add the key.

If the key file has to stay in the repo, also set the project's effective default profile to `default_permissions = "course-workspace"` (not just the current session's selection), restart the daemon and check `/permissions` in every new chat. Do not resume old `course-tools` chats. While the key is present, turn off the gh/Playwright `allow` exceptions in every loaded project and user rule file; keep the `forbidden` rules. Run host tools yourself. Before you go back to `course-tools`, remove the real key from the workspace.

The block also covers the server and tests the agent starts, so run anything that needs the real key from your own terminal. The gh/Playwright host exceptions may stop working under the strict profile. Do not treat an environment variable alone as protection from the agent.

Until then, use a test model that needs no key. Use a revocable key with a limited budget; never paste it into the chat or commit it to Git.

## 5. `gh` and `glab` tokens in the sandbox

`gh` and `glab` store their token in Windows Credential Manager under your account. The `elevated` sandbox runs commands as a separate Windows user that cannot read this token: in Codex, `glab` or `gh` reports that you are not logged in or returns HTTP 401, even though it works in your terminal. The `allow` exceptions in `course.rules` run selected read-only `gh` commands outside the sandbox, so the token works there. Every other command, including `glab`, needs the token in an environment variable.

Before you start Codex, set the token in the same PowerShell window. Replace the host with your GitLab address:

```powershell
$env:GITLAB_HOST = 'gitlab.example.com'
$t = Read-Host 'GitLab token' -AsSecureString
$env:GITLAB_TOKEN = [Net.NetworkCredential]::new('', $t).Password
Remove-Variable t
codex
```

For GitHub, set `$env:GH_TOKEN` the same way. On the course GitLab, the trainer gives you a ready line with `$env:GITLAB_HOST` and `$env:GITLAB_TOKEN`. [glab-course-session.ps1](../../cicd-headless/glab-course-session.ps1) opens a separate `glab` session that does not change your company login.

By default, Codex passes variables with `TOKEN`, `KEY` and `SECRET` in their names to commands (`shell_environment_policy.ignore_default_excludes` defaults to `true`; [docs](https://learn.chatgpt.com/docs/config-file/config-advanced), checked on 2026-11-23). If your configuration sets `ignore_default_excludes = false` or `inherit = "core"`, add an `include` filter for these variables. If `glab` in Codex still does not see the token, run `codex --no-daemon`: a background server started earlier from another window may not know this terminal's variables.

The agent sees this token and can use it. Use a training token with the smallest scope you need (`read_api` to read MRs, `api` only for commenting), never a token with access to company code.

## 6. Common errors

- **`windows unelevated restricted-token sandbox cannot enforce deny-read restrictions`:** Codex picked the `unelevated` backend, which does not enforce read blocks. Check that your user configuration has `[windows] sandbox = "elevated"` (step 1) and that you start a new chat. Do not turn off the sandbox or switch to MXC just to get around this error.
- **The MXC helper reports a missing `SYSTEMROOT` while loading `AGENTS.md`:** the fix for passing `SystemRoot` is in Codex CLI since version 0.165.0 (checked on 2026-11-10). Run `codex --version`; on an older version run `codex update`, then `codex app-server daemon update --from-cli`, and restart the server (step 2). On a company-managed computer, use the version IT approved. [Updating Codex CLI](https://learn.chatgpt.com/docs/developer-commands?surface=cli)
- **MXC** (`prefer_mxc = true`) is not a course variant. What we know about it, with dates and versions: [Windows sandbox report](../../Research/codex-windows-sandbox-compatibility-2026-11-05.md#mxc-a-non-default-option).

## How it works

The sandbox restricts ordinary commands. `:workspace` allows writes in the workspace and temp directories. `course-tools` also turns on the network and adds no OS-level read blocks for .env/secrets: use it only with synthetic course data.

The missing read blocks are deliberate. Since Codex 0.162.1, a profile with deny-read entries prevents running a command outside the sandbox, and that is exactly what the gh and Playwright `allow` exceptions need. On the course Windows machine (CLI 0.166.0), gh/Playwright escalation failed under the strict profile and worked under `course-tools`. So on course machines, keep no real secrets in the workspace. In real projects and on your own laptop, use the `course-workspace` profile, which blocks reading the listed .env/secrets files.

The course profiles contain no domain lists. A domain list works only with the network proxy (`network_proxy`) turned on, and the course does not turn it on, so it would protect nothing. `network.enabled = true` lets commands in the sandbox use the network; commands run through `allow` rules run outside the sandbox and this setting does not apply to them.

The `allow` rules let the listed read-only gh commands and Playwright snapshot/close run **outside the sandbox**, with the Windows user's permissions. That gives them access to your logins and browser. `playwright-cli open` has a `prompt` rule because a prefix cannot restrict the URL: the Auto-review reviewer judges every open, with no human involved. It approves about:blank, localhost and the course app URLs, and refuses `file://`, other URLs and the `--profile`, `--persistent` and `--config` options. Everything else follows the normal policy; `prompt` goes to the reviewer and `forbidden` blocks. Auto-review does not review every allowed command. Prefixes do not filter options either: `snapshot --filename` can write a file outside the workspace, and with `open`, the `--profile`, `--persistent` or `--config` options would select extra state or configuration, which is why the reviewer refuses them. Use your own course session, synthetic data and reviewed options.

| Profile | Use |
|---|---|
| `course-tools` | Default in the course repo: editing, network, host exceptions from the rules; no deny-read for secrets. |
| `course-workspace` | Strict editing for real projects and your own laptop: blocks the listed .env/secrets; can limit host escalation. |
| `course-review` | Optional: read-only workspace; blocks existing .env/secrets files (glob patterns only, so it also starts without those files); temp is writable. |

"Low integrity" is a Windows process restriction label. A regular PowerShell usually runs at medium, an administrator at high, and low restricts, among other things, writing to resources of ordinary apps. It is not a message that the program is broken. AppContainer adds further restrictions; the low level alone does not tell you why a tool failed.

WezTerm is an optional terminal. It does not select the sandbox. We did not test how it works here or compare its stability.

Details and measurement results: [report for agents](../../Research/codex-windows-sandbox-compatibility-2026-11-05.md). Sources: [profiles](https://learn.chatgpt.com/docs/permissions), [Auto-review](https://learn.chatgpt.com/docs/sandboxing/auto-review), [Windows](https://learn.chatgpt.com/docs/windows/windows-sandbox), [rules](https://learn.chatgpt.com/docs/agent-configuration/rules).
