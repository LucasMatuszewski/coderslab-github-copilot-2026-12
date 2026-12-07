# Separate Human and Agent Credentials: GitHub CLI and GitLab CLI

Documentation status: **October 29, 2026**; `glab` token precedence and storage location (keyring, including Windows Credential Manager) were re-checked against GitLab CLI docs on November 23, 2026. Context: Windows 11, PowerShell 7, Codex with its native sandbox, `gh`, and planned `glab`. Locally verified `gh 2.103.2`; `glab` was not in `PATH` during verification. GitLab examples need verification once `glab` is installed and the instance version is confirmed.

GitLab examples use `gitlab.example.com`; replace it with your instance host. The comparison covers both GitLab.com and GitLab Self-Managed.

This is a design guide and rollout plan. No tokens were created, read, or moved while writing it. Examples use placeholder repository names.

## 1. Goal and recommendation

We need **two credential profiles per provider**:

| Provider | Human profile | Agent profile |
|---|---|---|
| GitHub / `gh` | Personal login, available only in the human environment | Dedicated scoped token or GitHub App installation token |
| GitLab / `glab` | Personal login, available only in the human environment | Dedicated fine-grained token, project access token, or automation account |

Start from four independent credentials. A GitHub token does not authenticate to GitLab. A single agent profile may later need multiple tokens, for example across different organizations or instances.

**Recommendation for this workstation:** restrict the agent to specific projects and tasks, and run its commands through a dedicated OS automation account or a narrow broker. Keep your personal token on your human account. Start the agent profile as read-only; add write access only after defining exact operations.

There are two separate decisions here:

1. **Credential selection:** how to make a specific `gh` or `glab` call use the agent token.
2. **Human token protection:** how to prevent the agent from bypassing that choice and using your personal login.

Environment variables and config directories solve the first problem. Protecting the second requires a properly isolated executor. That is an architectural fact: any process allowed to run arbitrary code as the human user inherits that account's access, regardless of instructions in `AGENTS.md`.

## 2. What we actually separate

We do not "split" an existing PAT into two strings. We issue a separate credential with a narrower scope. A scoped PAT created by a human still acts under that human's identity; naming it `agent-read` does not create a bot account. If you need a separate audit identity, consider a GitHub App or a GitLab-supported bot/automation account.

GitHub bounds a PAT by both the token's permissions and its owner's access. Similarly, a GitLab fine-grained PAT must pass both token permission checks and user permission checks. Sources: [GitHub PAT](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/managing-your-personal-access-tokens), [GitLab fine-grained PAT](https://docs.gitlab.com/auth/tokens/fine_grained_access_tokens/).

In your credential registry, record the name, purpose, owner/installation, allowed resources and operations, expiration date, secret store location, and rotation owner. Never store token values in the repository or in this note. Example names: `github-agent-course-read`, `gitlab-agent-course-read`, `github-human`, `gitlab-human`.

## 3. Separation methods

| Method | Benefit | Limitation |
|---|---|---|
| Token passed only to the CLI process | Explicit credential selection; no shared session switching | The agent can read the token passed to it; does not protect other tokens available to the same OS account |
| Separate `GH_CONFIG_DIR` and `GLAB_CONFIG_DIR` | Separate config files and lower risk of mixing profiles | Config directories do not isolate credentials and do not guarantee a separate keyring |
| Separate GitHub/GitLab account | Different group/org membership and clearer audit trail | Licensing/availability and admin overhead; both logins stored under one Windows account can still be accessed by its processes |
| Separate OS user, VM, or runner | Can isolate the human credential store | Requires deliberate setup of executor, file permissions, keys, and escalation rules |
| Operation broker | Agent calls operations like `read_repository` or `create_merge_request` instead of arbitrary CLI runs with a secret | Broker must validate host, project, operation, and arguments; its store must stay unreachable to the agent |
| Short-lived app/CI tokens | Smaller exposure window and easier session revocation | Depends on the issuing mechanism and supported endpoints |

This is a design comparison. Environment variables and config paths supported by each CLI are documented in [`gh` environment](https://cli.github.com/manual/gh_help_environment) and [`glab` configuration](https://docs.gitlab.com/cli/configuration/). Those settings do not provide OS-level account isolation.

### Why switching accounts is not enough

`gh auth switch --hostname github.com --user NAME` switches the **GitHub account**, not a named scoped token for the same user. It mutates shared config state, so parallel sessions can interfere with each other. Do not treat it as protection for a personal login. [`gh auth switch` docs](https://cli.github.com/manual/gh_auth_switch).

Likewise, do not assume `glab --hostname` distinguishes two profiles on the same host. For deterministic token selection, use a separate process/executor environment. `GLAB_CONFIG_DIR` selects config files; repository and system settings must also be accounted for. [`glab` configuration](https://docs.gitlab.com/cli/configuration/).

## 4. GitHub: choosing the agent credential

### Option A: dedicated fine-grained PAT

In GitHub settings, go to **Developer settings -> Personal access tokens -> Fine-grained tokens**. Create a token named for the task, with a short agreed lifetime and the right **Resource owner**. Select **Only select repositories** and pick the exact repos. Match permissions to the required endpoints; organizations may require admin approval for the token.

A fine-grained token covers a single resource owner. Repos under your personal account and another organization may need separate tokens. Restricting selected repositories does not remove read access to public repositories, which GitHub still permits for these tokens. [Creating and limiting PATs](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/managing-your-personal-access-tokens).

The table below is a starting point for permission review, not a guarantee that every `gh` subcommand works with it:

| Task | Permissions to consider |
|---|---|
| Read code | `Contents: read`; repository metadata |
| Read PRs and issues | `Pull requests: read`, `Issues: read` if needed |
| Read Actions runs | `Actions: read` if needed |
| Push changes and open a PR | `Contents: write` and `Pull requests: write`; required repos only |

REST requirements for creating vs. merging a PR differ, and PR comments can hit issues endpoints. Check the exact operation in the [Pull requests API](https://docs.github.com/en/rest/pulls/pulls) and [permissions required for fine-grained PATs](https://docs.github.com/en/rest/authentication/permissions-required-for-fine-grained-personal-access-tokens). Branch protection and approval policies must be configured separately - a token cannot express "allow only this CLI subcommand."

`gh auth login --with-token` is documented primarily for classic PATs; the docs recommend `GH_TOKEN` for fine-grained PATs. Do not widen a token to broad `repo` scope just to satisfy an interactive login wizard. Specific REST/GraphQL commands may have different requirements. [`gh auth login` docs](https://cli.github.com/manual/gh_auth_login).

### Option B: GitHub App

For ongoing automation, install a GitHub App on selected repositories and mint installation access tokens. When minting a token, you can narrow repositories and permissions further; the token expires after one hour. Keep the app's private key inside a trusted token-issuing component outside the agent workspace. The agent receives either the short-lived credential or the broker's result. [Generating a GitHub App installation access token](https://docs.github.com/en/apps/creating-github-apps/authenticating-with-a-github-app/generating-an-installation-access-token-for-a-github-app).

Verify that the CLI supports the chosen token type for your specific task. An installation token is not a logged-in human user token: user endpoints and some CLI helpers are poor health checks. Test access against the target repository and required operations rather than expecting every `gh auth` command to pass.

## 5. GitLab: choosing the agent credential

### Option A: fine-grained PAT

Current docs show beta starting in GitLab 18.10 and general availability from **19.2**, including Free tier. On older Self-Managed instances, check the exact version and feature availability. Under **Edit profile -> Access -> Personal access tokens -> Generate token -> Fine-grained token**, select the resources, access boundaries, and exact operations. [GitLab fine-grained PAT](https://docs.gitlab.com/auth/tokens/fine_grained_access_tokens/).

Reading a project, reading MRs, and creating MRs can require distinct API permissions. For Git over HTTPS, the docs specify **Code -> Download** for clone/pull and **Code -> Push** for push. Verify REST, GraphQL, and Git operations separately. [Git permissions](https://docs.gitlab.com/auth/tokens/fine_grained_access_tokens_other/), [REST permissions](https://docs.gitlab.com/auth/tokens/fine_grained_access_tokens_rest/), [GraphQL permissions](https://docs.gitlab.com/auth/tokens/fine_grained_access_tokens_graphql/).

### Option B: project access token or group access token

A project access token lets you pick a role and scope for one project; a Maintainer or Owner creates it under **Settings -> Access tokens**. On GitLab.com it requires Premium/Ultimate; Self-Managed and Dedicated support it on any license tier. The docs note a visibility edge case: a token created by an internal user can view other **Internal** projects. Include that in your isolation tests. [Project access tokens](https://docs.gitlab.com/user/project/settings/project_access_tokens/).

A group access token makes sense for a deliberately chosen group and its projects; its blast radius is wider than a single project. Check tier availability before choosing it. [Group access tokens](https://docs.gitlab.com/user/group/settings/group_access_tokens/).

For tokens using the legacy scope model, combine the scope with the right role:

| Task | Scopes to consider |
|---|---|
| Read project API, MRs, issues | `read_api` |
| Clone/fetch over HTTPS | `read_repository` |
| Push over HTTPS | `write_repository` |
| Create MRs via API | `api`, bounded by role and token reach; or the exact fine-grained permissions |

`write_repository` alone does not grant full API write access. A legacy PAT with `read_api` on a human account is not restricted to one project. `api` on a personal PAT is very broad; never blindly copy `api` + `write_repository` from a generic CLI tutorial into a read-only profile. [GitLab access token scopes](https://docs.gitlab.com/security/tokens/access_token_scopes/).

### Specialized variants

GitLab's `CI_JOB_TOKEN` is a CI job credential with a limited list of supported endpoints. It belongs to a CI runner, not a persistent local session. Do not pass it as `GITLAB_TOKEN`: `glab` treats these auth modes differently. [Job tokens](https://docs.gitlab.com/ci/jobs/ci_job_token/), [`glab` authentication](https://docs.gitlab.com/cli/authentication/).

A deploy token can cover selected repository/registry operations, but it does not replace a general MR/issues API token. Likewise, an SSH key handles Git authentication, not the `gh`/`glab` APIs. [GitLab deploy tokens](https://docs.gitlab.com/user/project/deploy_tokens/), [GitHub deploy keys](https://docs.github.com/en/authentication/connecting-to-github-with-ssh/managing-deploy-keys).

## 6. Selecting the right token when running the CLI

### Credential precedence

- `gh` for GitHub.com: `GH_TOKEN`, then `GITHUB_TOKEN`, ahead of stored login credentials. GitHub Enterprise Server uses separate variables: `GH_ENTERPRISE_TOKEN` / `GITHUB_ENTERPRISE_TOKEN`. `GH_CONFIG_DIR` selects the config directory. [`gh` environment](https://cli.github.com/manual/gh_help_environment).
- `glab`: `GITLAB_TOKEN`, `GITLAB_ACCESS_TOKEN`, `OAUTH_TOKEN` ahead of stored credentials. The token variable applies to hosts the CLI treats as trusted; set `GITLAB_HOST` explicitly. CI autologin only kicks in after that. [`glab` token precedence](https://docs.gitlab.com/cli/authentication/#token-precedence).

A missing agent token must fail closed. Clearing the variable and re-running the CLI can expose a stored human login. An auth error is never a reason to fall back to a personal profile.

### PowerShell 7 example: credential scoped to a child process

The function below shows how to select a credential without global `setx` and without passing the token in process arguments. **It is not a security broker:** it accepts arbitrary arguments and runs with the caller's OS privileges. For real separation, run it under an agent account that has no personal human credentials. Before production use, pin the CLI binary path and restrict hosts, projects, and operations.

```powershell
function Invoke-AgentScm {
    param(
        [Parameter(Mandatory)][ValidateSet('github', 'gitlab')][string]$Provider,
        [Parameter(Mandatory)][Security.SecureString]$AgentToken,
        [Parameter(Mandatory)][string[]]$CliArgs,
        [string]$GitLabHost = 'gitlab.example.com'
    )

    $tokenText = ConvertFrom-SecureString -SecureString $AgentToken -AsPlainText
    if ([string]::IsNullOrWhiteSpace($tokenText)) { throw 'Missing agent token.' }
    $executable = if ($Provider -eq 'github') { 'gh' } else { 'glab' }
    $start = [Diagnostics.ProcessStartInfo]::new()
    $start.FileName = (Get-Command $executable -CommandType Application -ErrorAction Stop).Source
    $start.UseShellExecute = $false
    foreach ($argument in $CliArgs) { $start.ArgumentList.Add($argument) }

    # Remove alternative SCM credentials inherited from the parent process.
    foreach ($variable in @(
        'GH_TOKEN', 'GITHUB_TOKEN', 'GH_ENTERPRISE_TOKEN', 'GITHUB_ENTERPRISE_TOKEN',
        'GITLAB_TOKEN', 'GITLAB_ACCESS_TOKEN', 'OAUTH_TOKEN', 'CI_JOB_TOKEN',
        'GLAB_ENABLE_CI_AUTOLOGIN', 'GH_REPO', 'GITLAB_REPO',
        'GITLAB_API_HOST', 'GITLAB_SSH_HOST', 'GITLAB_URI', 'GL_HOST'
    )) { [void]$start.Environment.Remove($variable) }

    $profileRoot = Join-Path $env:LOCALAPPDATA 'agent-cli'
    if ($Provider -eq 'github') {
        $start.Environment['GH_TOKEN'] = $tokenText
        $start.Environment['GH_HOST'] = 'github.com'
        $start.Environment['GH_CONFIG_DIR'] = Join-Path $profileRoot 'gh'
    } else {
        $start.Environment['GITLAB_TOKEN'] = $tokenText
        $start.Environment['GITLAB_HOST'] = $GitLabHost
        $start.Environment['GLAB_API_PROTOCOL'] = 'https'
        $start.Environment['GLAB_CONFIG_DIR'] = Join-Path $profileRoot 'glab'
    }

    $process = $null
    try {
        $process = [Diagnostics.Process]::Start($start)
        $process.WaitForExit()
        if ($process.ExitCode -ne 0) { throw "CLI exited with code $($process.ExitCode)." }
    } finally {
        $start.Environment.Clear()
        $tokenText = $null
        if ($null -ne $process) { $process.Dispose() }
    }
}

# Run by a human when setting up the agent environment; enter only a scoped token.
$ghAgent = Read-Host 'Agent GitHub token' -AsSecureString
Invoke-AgentScm -Provider github -AgentToken $ghAgent -CliArgs @('api', 'repos/OWNER/REPO')

$glAgent = Read-Host 'Agent GitLab token' -AsSecureString
Invoke-AgentScm -Provider gitlab -AgentToken $glAgent -CliArgs @('api', 'projects/PROJECT_ID')
```

`ProcessStartInfo.Environment` configures the child process environment, and `ArgumentList` passes discrete arguments without shell command assembly. [Environment](https://learn.microsoft.com/en-us/dotnet/api/system.diagnostics.processstartinfo.environment), [ArgumentList](https://learn.microsoft.com/en-us/dotnet/api/system.diagnostics.processstartinfo.argumentlist). Setting `$null` does not guarantee the secret is wiped from memory; the CLI must receive the token in usable form to authenticate. The rest of the environment is inherited - a production runner should start from an allowlisted set of environment variables.

In automation, replace interactive input with a trusted fetch of **only the agent token** from a secret store. Never put secrets in `AGENTS.md`, a repo `.env`, a `--token` flag, terminal history, or HTTP debug logs. For Enterprise/Self-Managed instances, configure the explicit host and matching variables without automatically forwarding tokens across hosts.

## 7. Personal logins and credential stores

Keep the personal profile in the OS credential store on the human account. `gh auth login` uses the OS credential store and may fall back to a file if that fails. Check storage location with `gh auth status`, without `--show-token`. [`gh` credential storage](https://cli.github.com/manual/gh_auth_login).

Current `glab auth login` defaults to the OS keyring when available; a missing backend, `--insecure-storage`, or CI mode can write to a plaintext file. Verify exact behavior after installing your version. Use `--stdin` (among other options) to pass a token cleanly; do not assume changing the config directory isolates Windows Credential Manager. [`glab` login](https://docs.gitlab.com/cli/auth/login/).

Use your personal profile in a separate human terminal/environment with no inherited agent token variables. The agent's broker and runner must have zero access to your personal keyring, private SSH keys, or SSH agents. A separate folder under the same Windows user is neat configuration, not isolation.

## 8. Git over HTTPS/SSH needs a separate check

`gh api` or `glab api` and `git push` do not necessarily pick the same credential. Git can fall back to Git Credential Manager, another credential helper, or a key in your SSH agent - bypassing restrictions you set on the CLI.

In the agent environment, inspect credential helpers, remote URLs/protocols, and SSH agent access without printing secrets. If you intentionally configure the CLI as a Git credential helper, do it inside the isolated executor profile. Never alter the human's global helper for an exercise. [`gh` helper](https://cli.github.com/manual/gh_auth_setup-git), [`glab` helper](https://docs.gitlab.com/cli/auth/login/#options).

Even a write-enabled token must not replace branch protection and required code review. Decide explicitly whether the agent should only stage local edits, push a branch, open a PR/MR, or do more. Every expansion is a separate scope decision.

## 9. Integrating with current Codex on Windows

An earlier local session confirmed that the sandbox ran as `CodexSandboxOffline`, whereas an approved command outside the sandbox ran as the human user and used their GitHub login. Context and limitations of older releases are covered in the [Windows sandbox report](codex-windows-sandbox-troubleshooting-2026-10-15.md); do not carry observations from 0.162.1 forward to newer versions without re-checking.

The course rules (`.codex/rules/course.rules`) allow selected `gh` read commands outside the sandbox. **They do not select an agent token.** As long as the executor is still the human account, those reads can use the personal login. Before rolling out credential separation, review those exceptions and route operations through the agent executor or broker. Blocking the binary name `gh` alone does not protect the personal keyring from arbitrary code running as the human user. [Codex command rules](https://learn.chatgpt.com/docs/agent-configuration/rules).

Include arguments in your audit: a prefix rule allowing `gh auth status` also matches `gh auth status --show-token`, which prints the credential. "Read-only" does not automatically mean "no secret disclosure." Do not test that against a personal token; check rule matching without running the command. [`gh auth status` options](https://cli.github.com/manual/gh_auth_status).

`Approve for me` picks the escalation reviewer; it does not create a second Windows identity or a scoped token. Permission profiles define filesystem and network boundaries for local commands. Your executor architecture must also block escalation to an account holding personal credentials. Do not treat internal sandbox accounts as a permanent, self-managed secret store. [Permissions](https://learn.chatgpt.com/docs/permissions), [auto-review](https://learn.chatgpt.com/docs/sandboxing/auto-review).

A `PreToolUse` hook with matcher `^Bash$` can detect `gh`/`glab` and remind the agent to use the **agent profile**. During rollout, replace the old hint ("exit the sandbox to use the human login") with "use the approved executor with a scoped token." Our hook injects context; it does not choose credentials or enforce isolation. Approve the new hook definition in `/hooks`. [Codex hooks](https://learn.chatgpt.com/docs/hooks).

## 10. Rollout and verification plan

1. List allowed hosts, repositories/projects, and operations. Define a dedicated read-only profile and an optional publishing profile; do not grant remote write access just because the agent edits local files.
2. Confirm the live GitLab version and license tier, then install `glab`. Check `gh --version`, `glab version`, and available auth options without blindly upgrading tools.
3. Choose the isolation boundary: a dedicated agent OS account/runner/VM or a broker with no access to personal human credentials. Define allowed escalations too.
4. Issue scoped credentials following the GitHub/GitLab sections above. Set expiration dates and independent rotation schedules. Keep the personal profile in the human environment.
5. Configure credential selection for agent processes only, with separate CLI config directories and fail-closed missing-secret checks. No automatic fallback to personal logins.
6. Audit host-execution rules and hook text. Check Git Credential Manager, SSH, and alternative executors as well; restrictions must cover every real access path.
7. Run the verification matrix below against dedicated private test repositories. For a GitHub App token, account for its distinct identity.

| Test | Expected result |
|---|---|
| Read an allowed private repo | Required operations succeed |
| Read a known, disallowed private project | Access denied; remember that 404 can mask whether a resource exists |
| Disallowed write | Denied; run mutating tests only against an agreed test project |
| Missing, expired, or revoked agent token | Operation stops; never falls back to the personal profile |
| Git over HTTPS and SSH | No bypass via personal credential helper or SSH key |
| Two parallel sessions (human + agent) | Neither alters the other's active login |
| Executor check | Expected OS identity and zero access to human personal stores |

An API status code alone does not prove the right token was selected. Pair the result with executor configuration and credential metadata, without exposing token values. Log the date, CLI versions, auth method, opaque profile ID, host, project, and outcome. Revoking the agent token must stay completely independent of the human's personal login.

## 11. Scope of verification for this note

We verified the vendor sources cited beside each claim, 30 HTTPS links, the local report link, and the local `gh` version. The PowerShell block passed parser syntax checks. Using `codex execpolicy check`, we confirmed that the current prefix rule matches `gh auth status --show-token`; we checked policy matching only, without running the command or exposing any secret.

We did not run live auth tests with new tokens, isolation tests on a new executor, or live GitLab operations. Those are acceptance criteria for the rollout, not results produced while writing this document.
