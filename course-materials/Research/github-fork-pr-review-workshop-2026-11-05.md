# Fork, Pull Request, and Responding to Code Review

Verified November 5, 2026 on a course using participant forks. Optional material for GitHub-based courses; `LucasMatuszewski/coderslab-github-copilot-2026-12` is the course repository (upstream). Exercise: push your app to your own fork, open a PR against the trainer's repo, read the review, verify the findings, fix the code, and post one consolidated response. We do not merge different participant apps into a shared `main`.

## Two repositories and two permission scopes

- **Head:** Your branch in your fork. You commit fixes and push here.
- **Base:** `LucasMatuszewski/coderslab-github-copilot-2026-12:main`. The PR number, comments, reviews, and threads live here.

A fine-grained PAT scoped only to your fork does not grant permission to open PRs or post comments on the trainer's repo. Public read access does not grant write access through that token. A fine-grained token has a single resource owner and an explicit repo selection; you cannot simply add a second personal owner to the same scope.

**Exercise recommendation:** keep your existing token scoped to your fork. Open the PR and post your consolidated response through your logged-in browser. Your agent can still read public review feedback, prepare fixes and tests, and push to the same fork branch. Do not invite the entire group as collaborators just to work around token scope.

The `course-tools` profile and sandbox control local tool access. They do not expand remote GitHub PAT permissions. Distinguish missing credential-store access inside the sandbox from an actual upstream write denial.

Exact settings paths for company admins and fork owners: [ChatGPT Business, GitHub App, and Copilot Business](github-code-review-company-settings-2026-11-05.md).

## 1. Push and PR

Before syncing, save your local work and verify your remotes and current branch. Update your fork's `main` from `upstream/main` and implement on a separate branch; do not reset or overwrite other people's work. Do not re-fork if a fork already exists.

After pushing your branch, choose **Contribute / Open pull request** or **Compare & pull request** on GitHub. Check the fields: base repository is the trainer's repo, base is `main`, head is your fork, compare is your branch. State the goal of the change and the actual verification you ran. [PR description template](../agent-configs/github-review/pr-body.md).

Creating a PR via API/CLI requires separate authentication with permissions on the base repo. The command below is for that intentionally configured setup; **it is not a workaround for a fork-scoped token**:

```bash
gh pr create --repo LucasMatuszewski/coderslab-github-copilot-2026-12 --base main --head STUDENT_LOGIN:exercise-branch --title 'Exercise: concrete change' --body-file pr-body.md
```

Replace the placeholders. `gh pr create --dry-run` is not a safe test for read-only permissions: `--help` warns that it can still push.

## 2. Reviewer: repo and dashboard are two separate layers

Repository instructions define review criteria. GitHub connection, repo access, and triggers are enabled separately in the service. Copying `AGENTS.md` or creating a fork does not install a bot or copy the trainer's account settings.

### Copilot

On the course repo on November 5, 2026, native Copilot review worked on the trainer's PR. The trigger source was not confirmed: an event attributed to the author does not distinguish a manual request from personal auto-review. Before the course, check how review is enabled on your upstream repo.

1. In the PR, select **Reviewers -> Copilot** if you have eligible access. If the option is missing, check your plan and policies - do not blindly widen your PAT.
2. On your own repo, check permissions and personal settings under **Copilot -> Code review**. For repo-level automation, an admin can configure a ruleset with **Automatically request Copilot code review**.
3. Start with a single review on the current SHA, without auto-rerunning on every push. Look at the actual review output, not just the request event.

Copilot Code Review requires qualifying Copilot access. ChatGPT Business is not GitHub Copilot Business. Current billing covers AI credits and any Actions minutes; do not assume the older flat cost of one premium request. Do not turn on new paid usage without checking the account and cost first.

### Codex

1. In the right Codex workspace, connect GitHub and select only the repo you need.
2. Under **Code review / Review code**, enable access for that repo. Request a manual review with `@codex review`; automatic review is a separate setting.
3. Check the target workspace, author scope, and quota. Codex access in ChatGPT Business alone does not grant GitHub permissions or enable the integration.
4. `AGENTS.md` in the repo defines review criteria; adding the file does not replace the steps above.

The trainer does not configure apps on personal forks without the owner. First pilot: one owner, one fork/PR, one reviewer, 15 minutes max. If access or quota is unavailable, show a prepared review output and run a local review instead. Never share the trainer's token with participants.

### Claude, PR-Agent, and CI/CD

- **Local Claude/Codex CLI:** uses the CLI's active login and its quota or API key. Solid fallback; verify the model and run read-only review without editing or publishing unless instructed.
- **Managed Claude Code Review:** requires Team/Enterprise and separate organization usage credits. Do not treat it as a free add-on to a subscription. Fork PRs follow separate rules; the base repo maintainer can trigger reviews manually per current docs.
- **Claude Code GitHub Action:** uses a workflow and chosen API key or qualifying OAuth subscription; Actions minutes and applicable usage apply. This is not the same service as the managed reviewer.
- **Codex Action / `codex exec` in CI / Community PR-Agent:** separate workflow and provider. ChatGPT Business does not automatically cover API usage in a pipeline. Examples are in [cicd-headless](../cicd-headless/README.md).

For fork PRs, never run untrusted code with access to base-repo secrets. Do not add `pull_request_target` with checkout and execution of PR code as a quick workaround. In the workshop, start with a working native integration or local reviewer before setting up CI.

## 3. Read the full review

`gh pr view --comments` is not enough: collect review summaries, inline comments and replies, conversation comments, thread resolution state, and checks on the current commit.

```bash
gh api --paginate repos/LucasMatuszewski/coderslab-github-copilot-2026-12/pulls/PR_NUMBER/reviews
gh api --paginate repos/LucasMatuszewski/coderslab-github-copilot-2026-12/pulls/PR_NUMBER/comments
gh api --paginate repos/LucasMatuszewski/coderslab-github-copilot-2026-12/issues/PR_NUMBER/comments
```

Replace `PR_NUMBER`. Check resolved/unresolved threads in **Files changed** or via GraphQL `reviewThreads.isResolved`. Read scripts (PR number, optional `OWNER/REPO`): [Bash](../agent-configs/github-review/read-review.sh), [PowerShell](../agent-configs/github-review/read-review.ps1). These are read-only checks, not upstream write tests. If your credential cannot even read the public page, use the browser or unauthenticated public REST - do not widen token scope automatically.

## 4. Fix and reply once

Paste this into your local agent along with the real PR URL:

```text
Use respond-to-code-review for the upstream PR URL I provide. Read all review
summaries, inline comments/replies, unresolved threads and current-head checks.
Verify each finding against the code and reproduce substantive failures.
Apply only justified fixes, run relevant checks, and commit/push only to my
existing fork branch as authorized. Preserve unrelated work.
The fine-grained token selects only my fork. Do not attempt upstream writes.
Prepare review-response.md with one consolidated response covering every finding,
fix/test evidence and reasons for items not changed. I will publish it once in
the GitHub browser. Recheck feedback on the final head. Do not merge.
```

[Response template](../agent-configs/github-review/review-response.md). Your response should cover every finding, including unconfirmed items and issues already fixed. Do not apply a suggestion just to close a thread. Per-thread replies are only needed when required by the project/platform or explicitly requested.

Pushing fixes to the same fork branch updates the upstream PR. Verify the new SHA and check results. Post one consolidated response as the PR author in the browser. A bot emoji, the review request itself, a green workflow, or zero comments are not proof of a completed review. Do not approve your own PR as a substitute for replying.

## Broader authentication: a separate decision

Full agent write access to upstream may require different authentication. OAuth via `gh auth login` uses broader scopes by default, and a classic PAT with `public_repo` covers all public repositories. Neither is equivalent to a token scoped to a single fork. Do not re-authenticate the whole group with broader credentials just to post a comment.

`GH_TOKEN`/`GITHUB_TOKEN` can override the credential stored in the keyring. Check the active source with `gh auth status` - never pass `--show-token` and never print token values. Fixing the sandbox, fixing the auth source, and fixing repo permissions are three separate problems.

## Sources

GitHub: fine-grained PAT limitations and resource owner
https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/managing-your-personal-access-tokens

GitHub: code review configuration and access/billing
https://docs.github.com/en/copilot/how-tos/copilot-on-github/set-up-copilot/configure-code-review
https://docs.github.com/en/copilot/concepts/agent-capabilities/agent-powered-workflows-and-operations/code-review

OpenAI: GitHub Code Review
https://learn.chatgpt.com/docs/third-party/github

Claude: managed review, costs, and Actions
https://code.claude.com/docs/en/code-review
https://code.claude.com/docs/en/code-review-costs
https://code.claude.com/docs/en/github-actions

GitHub CLI: creating PRs and commenting
https://cli.github.com/manual/gh_pr_create
https://cli.github.com/manual/gh_pr_comment

Course repo metadata was read without changing settings. No participant-token writes were tested, no new billing was activated, no apps were installed, and no paid CI was run. The PowerShell helper was checked statically; Bash passed `bash -n`.
