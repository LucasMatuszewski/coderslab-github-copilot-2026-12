# Separate Codex account for the course (training account next to your company one)

Goal: work with a training account (for example ChatGPT Business from the trainer) while your company Codex account, history and configuration stay untouched. A separate `CODEX_HOME` directory keeps Codex login, history and configuration apart on the same computer and the same Windows account.

Status: docs checked on 2026-11-23; the Windows variant from the [Windows quickstart](../WINDOWS-QUICKSTART.md) tested on Codex CLI 0.166.0. [Configuration](https://developers.openai.com/codex/config-reference/) · [Authentication](https://developers.openai.com/codex/auth/) · [Windows](https://developers.openai.com/codex/windows).

## A second Codex account through `CODEX_HOME`

The `CODEX_HOME` directory separates configuration, history and local auth data. `CODEX_SQLITE_HOME` moves the SQLite state database into the same directory; without this variable it goes to `CODEX_HOME` unless the configuration sets `sqlite_home`. A profile selects settings; it does not switch the account by itself. Create the account directories:

```powershell
New-Item -ItemType Directory -Force -Path "$HOME\.codex-business", "$HOME\.codex-enterprise" | Out-Null
```

Paste the training account function into PowerShell (or into `$PROFILE`, if company policy allows it):

```powershell
function codex-business {
    $courseHome = "$HOME\.codex-business"
    # Company OpenAI/Codex credentials from the environment must not override the training login.
    $authNames = @('CODEX_ACCESS_TOKEN', 'CODEX_API_KEY', 'OPENAI_API_KEY', 'OPENAI_FEDERATION_RULE_ID')
    $previous = @{}
    foreach ($name in @('CODEX_HOME', 'CODEX_SQLITE_HOME') + $authNames) {
        $previous[$name] = [Environment]::GetEnvironmentVariable($name, 'Process')
    }
    try {
        foreach ($name in $authNames) {
            Remove-Item -LiteralPath "Env:$name" -ErrorAction SilentlyContinue
        }
        $env:CODEX_HOME = $courseHome
        $env:CODEX_SQLITE_HOME = $courseHome
        codex --no-daemon -c windows.sandbox=elevated -c features.prefer_mxc=false @args
    }
    finally {
        foreach ($name in $previous.Keys) {
            [Environment]::SetEnvironmentVariable($name, $previous[$name], 'Process')
        }
    }
}
```

The company account keeps the normal company settings:

```powershell
function codex-enterprise { $previousCodexHome = $env:CODEX_HOME; try { $env:CODEX_HOME = "$HOME\.codex-enterprise"; codex @args } finally { $env:CODEX_HOME = $previousCodexHome } }
```

In Bash (Linux, macOS, WSL), add the function to `~/.bashrc` or paste it into the terminal:

```bash
codex-business() (
  umask 077
  course_home="$HOME/.codex-business"
  mkdir -p -- "$course_home"
  exec env -u CODEX_ACCESS_TOKEN -u CODEX_API_KEY -u OPENAI_API_KEY -u OPENAI_FEDERATION_RULE_ID \
    CODEX_HOME="$course_home" CODEX_SQLITE_HOME="$course_home" \
    codex --no-daemon "$@"
)
```

During the course you log in only with the training account: `codex-business login`, then `codex-business login status`. If the redirect to the local terminal is blocked, use `codex-business login --device-auth`, if the workspace allows device code login. The browser must show the training account and the training workspace. Do not copy `auth.json` or print its contents. After the course, log out with `codex-business logout`. Configure the company account according to company policy. The functions work in the current terminal; define them again in a new one. On Windows, the native Codex sandbox is enough, no WSL needed.

What the training account function does:

- Sets `CODEX_HOME` and `CODEX_SQLITE_HOME` only for the run. PowerShell then restores the previous values; the Bash version runs in a subshell, so it does not change your current terminal.
- Drops inherited `CODEX_ACCESS_TOKEN`, `CODEX_API_KEY`, `OPENAI_API_KEY` and `OPENAI_FEDERATION_RULE_ID`. On a company laptop, these variables could silently replace the training login.
- Runs Codex with `--no-daemon`, so it does not use a shared background server that may have been started for the company account and its `CODEX_HOME`. The standard test from the [Windows quickstart](../WINDOWS-QUICKSTART.md) on a course machine still uses the background server.
- On Windows, forces the tested course variant: `elevated` with `prefer_mxc = false`. A new `CODEX_HOME` has an empty `config.toml`, so without these options the quickstart settings in `~\.codex` would not apply. MXC is a non-default option, described in the [backend comparison](../../../Research/codex-windows-sandbox-troubleshooting-2026-10-15.md#3-windows-sandbox-backends-in-0162).

The isolation covers Codex CLI login, configuration and local state, not files or other tools. File access depends on system permissions and the Codex sandbox; Git Credential Manager, `gh`, `glab`, SSH keys and the browser stay shared. Use training repos for the exercises. IDE extensions start their own processes. If company policy blocks the function or the login, use a training machine. Broader discussion: [training account on a company laptop](../../../Research/course-account-on-company-laptop-2026-10-28.md).

### Profiles: analysis and implementation

Copy [course-analysis.config.toml](course-analysis.config.toml) (read-only) and [course-implementation.config.toml](course-implementation.config.toml) (writes in the project) to `$HOME\.codex-business\`. Run `codex-business --profile course-analysis` or `codex-business --profile course-implementation`.

- A profile with `sandbox_mode` is the classic configuration. A project can select a named permission profile with higher priority; in that case use `codex-business -c 'default_permissions="course-review"'` for analysis and `course-workspace` for implementation. Do not mix the two mechanisms without checking the result: `/permissions`, `/status`, `codex doctor --all`.
- Do not add `[profiles.name]`: current profiles are separate files, `$env:CODEX_HOME\name.config.toml`. Do not set the model in the project if the user profile should choose it.
- Keep the network proxy (`network_proxy`) off, as in the course configuration. Without the proxy, domain rules do not restrict command traffic, which is why the course profiles do not contain them.

## Read-only subagent

The sample role [luna-reader.toml](../agents/luna-reader.toml) (the Luna model for limited analysis with source citations) is in the `agents/` directory with the other roles. Copy it to `.codex/agents/` of the project you analyze and explicitly ask for delegation; read-only control comes from the parent's sandbox, not from the instruction in the role.
