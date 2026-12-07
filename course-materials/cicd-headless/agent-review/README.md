# Agent code review and security review in CI/CD

A kit for running an agent headless in Azure Pipelines, GitLab CI and Bitbucket Pipelines. The agent reviews the changes in a pull request, comments on the PR, adds the result to the Jira ticket and optionally changes its status. You can choose from four CLIs: **Copilot, Claude Code, Codex, OpenCode**.

## How it works

1. The pipeline starts from a custom image with the four CLIs ([Dockerfile](Dockerfile)).
2. [agent_review.sh](agent_review.sh) saves the diff against the target branch and runs the chosen agent with the [code review prompt](prompts/code-review.md) or the [security review prompt](prompts/security-review.md). The agent can read files and run `git diff/log/show`; it cannot edit files or push.
3. If the branch name contains a Jira key (for example `feature/SHOP-123-returns`), the script fetches the ticket, and the agent checks whether the change does what the ticket asks for.
4. [post_review_comment.sh](post_review_comment.sh) adds the result as a PR comment, and [jira_update.sh](jira_update.sh) as a Jira comment, optionally moving the ticket to a status such as "In Review".

## Pipelines

| Platform | File | Sample agent |
|---|---|---|
| Azure Pipelines | [pipelines/azure-pipelines.yml](pipelines/azure-pipelines.yml) | Copilot |
| GitLab CI | [pipelines/.gitlab-ci.yml](pipelines/.gitlab-ci.yml) | Claude Code |
| Bitbucket Pipelines | [pipelines/bitbucket-pipelines.yml](pipelines/bitbucket-pipelines.yml) | Codex (review), OpenCode (security) |
| GitHub Actions | [../github-actions/](../github-actions/) | Claude Code |
| GitLab CI (tested) | [../gitlab-codex-review/.gitlab-ci.yml](../gitlab-codex-review/.gitlab-ci.yml) | Codex through OpenRouter |

You switch the agent with one variable: `AGENT=copilot|claude|codex|opencode`. Every file starts with a list of setup steps.

## Tested example: GitLab CI and Codex

Checked on 2026-10-30 on self-managed GitLab 19.5.3 with a Docker runner: the [pipeline](../gitlab-codex-review/.gitlab-ci.yml) builds a Maven project with tests, and the `codex-review` job runs `codex exec` in every merge request (Codex CLI 0.165.0 from the [Dockerfile](Dockerfile), model `openai/gpt-6-luna` through OpenRouter) and posts the review as a comment. `CODEX_SANDBOX=danger-full-access` is needed because the Codex sandbox does not start in a regular Docker container; the job container is the boundary. You build your own jobs (MR description, AGENTS.md compliance, test gaps, build diagnosis) with [codex_run.sh](codex_run.sh); see the [exercise](../../exercises/gitlab-codex-exec-workflows.md).

![The "Agent review (codex)" comment in a GitLab merge request: blocking issues, non-blocking issues, missing tests and a summary](examples/codex-review-gitlab-mr-2026-10-30.png)

[Full text of this review](examples/codex-review-gitlab-mr-2026-10-30.md). Codex itself flagged the risk of this setup: an agent with full shell access sees the API key and the GitLab token, so in company projects use keys with a cost limit and tokens with minimal permissions.

## Model access

The simplest option: **one OpenRouter key** (`OPENROUTER_API_KEY`) for all four agents, set as a secret CI variable. The script switches every CLI to OpenRouter (`LLM_PROVIDER=openrouter`, the default). You pick the model with the `REVIEW_MODEL` variable, for example `openai/gpt-6-luna`.

Each tool's own account (`LLM_PROVIDER=native`):

| Agent | Variable | Notes |
|---|---|---|
| Copilot CLI | `COPILOT_GITHUB_TOKEN` | fine-grained PAT with the **Copilot Requests** permission, created on a user account (not an organization); uses that user's credits. Classic `ghp_` tokens do not work |
| Claude Code | `ANTHROPIC_API_KEY` | key from the Claude Console |
| Codex | `CODEX_API_KEY` | OpenAI API key; this variable works only in `codex exec` |
| OpenCode | e.g. `OPENROUTER_API_KEY` | any provider OpenCode supports |

Set the key only in the step that runs the agent, not for the whole job: build and dependency scripts in the same job could read it.

## Docker image

The image is based on `node:24-bookworm-slim`, not Alpine. The agent CLIs and their add-ons (ripgrep, native modules, optionally Playwright) assume glibc and bash; on Alpine (musl) some of them do not work without extra packages. The CLI versions are pinned in `ARG` so the review does not change between runs. Build the image once and push it to the registry your CI uses:

```bash
docker build -t registry.example.com/agent-ci:1 ci/agent-review
docker push registry.example.com/agent-ci:1
```

Without your own registry, you can install the CLIs in the job itself (`npm install -g ...`), at the cost of about a minute per run.

## Before first use

Only the GitLab + Codex path was tested live ([example above](#tested-example-gitlab-ci-and-codex), 2026-10-30). The other variants (Azure, Bitbucket, other agents on GitLab) have not been run live yet. Before you roll this out to a team:

1. `docker build` and `docker run --rm agent-ci:1 sh -c 'copilot --version; claude --version; codex --version; opencode --version'`
2. Locally, on a branch with a small change: `AGENT=opencode bash ci/agent-review/agent_review.sh main` and check `.agent-review/review.md`; repeat for the other agents.
3. First PR on each platform: check the comment and the job log.

## Documentation

- [Copilot CLI: running programmatically](https://docs.github.com/en/copilot/how-tos/copilot-cli/automate-copilot-cli/run-cli-programmatically), [authentication](https://docs.github.com/en/copilot/how-tos/copilot-cli/set-up-copilot-cli/authenticate-copilot-cli)
- [Claude Code: headless mode](https://code.claude.com/docs/en/headless), [OpenRouter for Claude Code](https://openrouter.ai/docs/guides/guides/claude-code-integration)
- [Codex: non-interactive mode](https://developers.openai.com/codex/noninteractive)
- [OpenCode: permissions configuration](https://opencode.ai/docs/permissions/)
- [Azure DevOps: PR comment threads](https://learn.microsoft.com/en-us/rest/api/azure/devops/git/pull-request-threads/create), [GitLab: MR notes](https://docs.gitlab.com/api/notes/), [Bitbucket: PR comments](https://developer.atlassian.com/cloud/bitbucket/rest/api-group-pullrequests/), [Bitbucket: end of app passwords](https://www.atlassian.com/blog/bitbucket/bitbucket-cloud-transitions-to-api-tokens-enhancing-security-with-app-password-deprecation)
- [Jira: comments and status transitions](https://developer.atlassian.com/cloud/jira/platform/rest/v2/api-group-issue-comments/)
