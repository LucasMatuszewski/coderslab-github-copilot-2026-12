# Separate Claude Code account for the course (training account next to your company one)

Goal: work in Claude Code with a training account while your company login, settings and history stay untouched. A separate `CLAUDE_CONFIG_DIR` directory keeps Claude Code login, settings and history apart on the same computer and the same Windows account.

You do not need access to Windows environment variables or PATH. The `claude-course` command sets `CLAUDE_CONFIG_DIR` only for the process it starts. Plain `claude` keeps using `%USERPROFILE%\.claude`, which holds your company account.

Status: docs checked on 2026-12-04. Both Windows variants tested on Claude Code 2.1.332, the Bash variant on 2.1.336 (no login, account status only). [Environment variables](https://code.claude.com/docs/en/env-vars) · [Authentication](https://code.claude.com/docs/en/authentication).

## What `CLAUDE_CONFIG_DIR` separates

In `%USERPROFILE%\.claude-course`, Claude Code keeps its own:

- login (`.credentials.json`; on macOS a separate keychain entry for this directory),
- settings (`settings.json`), global state (`.claude.json`) and session history (`projects\`),
- user-scope agents, skills, commands, plugins and MCP servers.

The new directory starts empty: no company settings, skills or MCP servers. Copy the course settings (for example [settings.json](../settings.json)) to `%USERPROFILE%\.claude-course\`, not to `.claude`.

## Windows: the `claude-course.cmd` file (recommended)

Copy [claude-course.cmd](claude-course.cmd) to `%USERPROFILE%\.local\bin\`, where the Claude Code installer put `claude.exe`. That directory is already on PATH, so `claude-course` works right away in PowerShell and `cmd`, with no profile or variable changes. In PowerShell, from the course repo directory:

```powershell
Copy-Item "course-materials\agent-configs\claude\separate-course-account\claude-course.cmd" "$HOME\.local\bin\"
```

If you installed `claude` another way (npm, WinGet), run `where.exe claude` and copy the file to that directory. A `.cmd` file is not subject to the PowerShell script execution policy (`ExecutionPolicy`).

## Windows: PowerShell function (when `.cmd` files are blocked)

Paste the function into a PowerShell window. A command pasted by hand works even when your company blocks scripts and `$PROFILE`, but only in that window: paste it again in each new one. If policy allows, add the function to `$PROFILE`.

```powershell
function claude-course {
    $names = 'CLAUDE_CONFIG_DIR', 'ANTHROPIC_API_KEY', 'ANTHROPIC_AUTH_TOKEN', 'CLAUDE_CODE_OAUTH_TOKEN',
             'ANTHROPIC_PROFILE', 'ANTHROPIC_BASE_URL', 'CLAUDE_CODE_USE_BEDROCK', 'CLAUDE_CODE_USE_VERTEX',
             'CLAUDE_CODE_USE_FOUNDRY'
    $previous = @{}
    foreach ($name in $names) { $previous[$name] = [Environment]::GetEnvironmentVariable($name, 'Process') }
    try {
        foreach ($name in $names) { Remove-Item -LiteralPath "Env:$name" -ErrorAction SilentlyContinue }
        $env:CLAUDE_CONFIG_DIR = "$HOME\.claude-course"
        New-Item -ItemType Directory -Force -Path $env:CLAUDE_CONFIG_DIR | Out-Null
        claude @args
    }
    finally {
        foreach ($name in $names) { [Environment]::SetEnvironmentVariable($name, $previous[$name], 'Process') }
    }
}
```

## Linux, macOS, WSL, Git Bash

Add the function to `~/.bashrc` (or `~/.zshrc`), or paste it into the terminal:

```bash
claude-course() (
  course_dir="$HOME/.claude-course"
  mkdir -p -- "$course_dir"
  exec env -u ANTHROPIC_API_KEY -u ANTHROPIC_AUTH_TOKEN -u CLAUDE_CODE_OAUTH_TOKEN \
    -u ANTHROPIC_PROFILE -u ANTHROPIC_BASE_URL -u CLAUDE_CODE_USE_BEDROCK \
    -u CLAUDE_CODE_USE_VERTEX -u CLAUDE_CODE_USE_FOUNDRY \
    CLAUDE_CONFIG_DIR="$course_dir" claude "$@"
)
```

## Log in with the training account

1. Check that the course directory is empty: `claude-course auth status --text` must show `Not logged in`. If it shows a login, stop and find out where it comes from.
2. Log in: `claude-course auth login --email <training-address>` (or run `claude-course` and type `/login`). The browser must show the training account. If it is signed in to your company account, sign out or use a separate browser profile.
3. Run `claude-course` and type `/status`: the account and organization must be the training ones.
4. Check your company account: plain `claude auth status --text` still shows the company login.

After the course: run `claude-course auth logout`, then delete the `%USERPROFILE%\.claude-course` directory and the `claude-course.cmd` file. Do not copy or print `.credentials.json`.

## What the `claude-course` command does

- Sets `CLAUDE_CONFIG_DIR` only for the Claude Code process it starts. The `.cmd` file runs in a separate process, the PowerShell function restores the previous values, and the Bash version runs in a subshell, so your current terminal does not change.
- Drops inherited keys and tokens (`ANTHROPIC_API_KEY`, `ANTHROPIC_AUTH_TOKEN`, `CLAUDE_CODE_OAUTH_TOKEN`), redirection to a company gateway (`ANTHROPIC_BASE_URL`) and the Bedrock, Vertex and Foundry switches. These [take precedence over login](https://code.claude.com/docs/en/authentication#authentication-precedence), so on a company laptop they would silently replace the training account.
- Does not write `CLAUDE_CONFIG_DIR` to `settings.json`. The docs allow it, but in user settings it would also switch plain `claude`.

## What stays shared

The isolation covers Claude Code login, settings and local state, not files or other tools:

- Company-managed settings (managed settings) still apply. If they force a company account, organization or gateway, `claude-course` cannot get around that: use a training machine.
- Project settings (`.claude/settings.json`, `.mcp.json`, `CLAUDE.md` in the repo) apply under every account. Use training repos for the exercises.
- Claude Code reads every file your Windows account can access. Git Credential Manager, `gh`, SSH keys, network drives and the browser stay shared.
- The VS Code and JetBrains extensions start their own Claude Code process with the company account. Do not switch accounts in them on a company laptop; during the course use `claude-course` in the terminal.
- Claude Desktop logs in separately and does not use `CLAUDE_CONFIG_DIR`.

For a broader look at the risks and the pre-course test (using Codex as the example; the same rules apply): [training account on a company laptop](../../../Research/course-account-on-company-laptop-2026-10-28.md). Codex equivalent: [codex/separate-course-account](../../codex/separate-course-account/README.md).
