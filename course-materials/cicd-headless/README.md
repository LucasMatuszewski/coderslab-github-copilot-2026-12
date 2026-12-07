# CI/CD, Headless Mode, Jenkins, Jira, Confluence

## Updated review examples (2 October 2026)

- [PR-Agent (Qodo) exercise: AI code review in your CI/CD](PR-Agent-Qodo/README.md): a hands-on exercise for the platform you use at work. Qodo's commercial product and community PR-Agent are separate; version 0.47.0 examples for GitHub Actions, GitLab CI, Bitbucket Cloud, Azure DevOps, Bitbucket Server/DC through Jenkins or Bamboo, Gitea, and a local run. Every example reads the same variables for any OpenAI-compatible model endpoint (default: OpenRouter with `gpt-6-luna`).
- [GitHub + Azure OpenAI setup](github-actions/README.md): participant/fork instructions, configurable endpoint/deployment/model, missing-key failure, and a live-tested community workflow.
- [Updated historical Qodo workflow](github-actions/qodo-pr-agent-review.yml): digest-pinned community runtime, automatic PR/comment handling and an explicit CLI path for manual PR-number dispatch.
- [Codex + Bitbucket Cloud + Jira Cloud](codex-bitbucket/README.md): three pipeline stages and a custom Python REST adapter for ticket context, schema-validated review and persistent bot comments.
- [Complete research handbook](../Research/ai-assisted-pull-requests-course-handbook.md): cross-platform PR automation, alternative reviewers, security, compatibility and rollout.

## GitLab (optional material)

- [PR-Agent and Codex CLI on your own GitLab](gitlab-review-jobs.md): both review jobs in [one file for `include`](gitlab-review-jobs.yml), MR pipeline rules, variables, pitfalls from the live run and a separate job that posts the comment.
- [GitLab Self-Managed in ChatGPT and Codex](gitlab-self-managed-codex.md): connecting ChatGPT/Codex to your own GitLab instance and the result of the 2026-11-10 trial.
- [Temporary glab session](glab-course-session.ps1): PowerShell with a separate `glab` configuration and a token only for the session, without changing your company login.

> **Azure Pipelines, GitLab CI, Bitbucket Pipelines and four agents (Copilot, Claude Code, Codex, OpenCode):** a ready kit for code review and security review with a comment on the PR and in Jira is in [agent-review/](agent-review/README.md).

This folder is an add-on to day 4 and day 5. It contains:
- a guide to using Claude Code in CI/CD in practice,
- GitHub Actions workflow examples,
- Jenkinsfile examples,
- scripts for Bitbucket, Jira and Confluence,
- an Atlassian MCP configuration example for working with Jira and Confluence.

## Key takeaways from the sources

### 1. "Headless mode" today means `claude -p`

The official Claude docs now call it programmatic usage rather than "headless mode", but the command is the same:

```bash
claude -p "your prompt"
```

Sources:
- Claude docs: `https://code.claude.com/docs/en/headless`
- SFEIR reference: `https://institute.sfeir.com/en/claude-code/claude-code-headless-mode-and-ci-cd/command-reference/`

### 2. The safest pattern for CI is:

1. check out the code,
2. prepare diffs, logs or test results,
3. run `claude -p`,
4. get the output as `json`,
5. take further actions with a regular script: PR comment, Jira task, Confluence update, PR with fixes.

### 3. `--bare` is very good for CI, but not always

`--bare` turns off auto-loading of:
- CLAUDE.md,
- hooks,
- skills,
- plugins,
- MCP,
- auto memory.

That is great for:
- reviewing diffs,
- generating reports,
- regular configuration audits.

It is not a good fit if the pipeline needs:
- the repo's `.mcp.json`,
- plugins,
- MCP for Jira and Confluence,
- custom skills.

In that case run without `--bare`, but only on a controlled runner.

Source:
- Claude docs: `https://code.claude.com/docs/en/headless`

### 4. Atlassian MCP: great for interactive/local work, needs care in CI

Key findings:
- the old SSE/OAuth flow was hard to automate,
- the Builder article has an important update: for machine-to-machine, API token auth works better,
- the new endpoint is `/v1/mcp`,
- if you need stable automation in CI, the REST API or MCP with an API token beats the old OAuth.

Sources:
- Builder.io: `https://www.builder.io/blog/claude-code-with-jira`

### 5. Jenkins + Jira: send build/deployment metadata with the official Atlassian plugin

That is what these are for:
- `jiraSendBuildInfo()`
- `jiraSendDeploymentInfo(...)`

This is not a ticket comment or a workflow transition. It sends build and deployment telemetry to Jira.

If you want to:
- add a comment to an issue,
- move a ticket to `In Review`,
- publish release notes in Confluence,

the simplest way is a separate script using the REST API.

Sources:
- Atlassian article: `https://www.atlassian.com/blog/it-teams/how-we-built-the-jenkins-to-jira-cloud-integration-and-what-you-can-do-with-it`
- Jenkins plugin docs: `https://plugins.jenkins.io/atlassian-jira-software-cloud/`

### 6. "Claude by comment" like GitHub Copilot?

Where things stand in practice:
- GitHub Copilot has an official `@copilot` flow in PR comments,
- for Claude I found no publicly documented, official equivalent of `@claude` in a PR comment -> start a cloud coding session -> push a fix,
- you can emulate it with GitHub Actions, Jenkins, a webhook and `claude -p`,
- you can also push events into an open session through Channels, but that is not the same as a new CI/CD cloud session.

Conclusion:
- on GitHub, native review-by-comment is more polished in Copilot today,
- for Claude, build your own automation workflow.

Sources:
- GitHub Copilot docs
- Claude channels docs: `https://code.claude.com/docs/en/channels`

### 7. `/schedule` and weekly maintenance of CLAUDE.md, rules and skills

Yes, do it.

Official facts:
- `/loop` is session-scoped and disappears when the session closes,
- the docs say explicitly that for persistent scheduling you need:
  - Cloud scheduled tasks,
  - Desktop scheduled tasks,
  - or GitHub Actions.
- Cloud scheduled tasks run in the cloud, with no open local session, on a fresh clone of the repo.

But:
- the public docs I verified do not describe in detail a central, admin-managed, org-wide flow such as "an admin sets one weekly task for all repos and all users".
- so as a team pattern I recommend GitHub Actions `schedule`.
- treat Cloud scheduled tasks as a great option for a specific repo and task, but I have no publicly verified instructions for an org-wide admin rollout.

Source:
- Claude docs: `https://code.claude.com/docs/en/scheduled-tasks`

## When to use what

### Option A - no MCP, plain CI/CD

Best for:
- reviewing PR diffs,
- quality audits,
- generating changelogs,
- a weekly review of agent configuration.

Examples:
- [github-actions/claude-pr-review.yml](github-actions/claude-pr-review.yml)
- [github-actions/claude-weekly-config-curation.yml](github-actions/claude-weekly-config-curation.yml)
- [scripts/claude_pr_review.sh](scripts/claude_pr_review.sh)
- [scripts/weekly_claude_config_audit.sh](scripts/weekly_claude_config_audit.sh)

### Option B - CI/CD + Jira/Confluence through the REST API

Best for:
- adding comments in Jira,
- ticket transitions,
- publishing release notes to Confluence,
- reliable machine-to-machine automation.

Examples:
- [scripts/jira_comment_and_transition.py](scripts/jira_comment_and_transition.py)
- [scripts/confluence_upsert_page.py](scripts/confluence_upsert_page.py)
- [jenkins/Jenkinsfile.build-deploy-jira](jenkins/Jenkinsfile.build-deploy-jira)

### Option C - Jira/Confluence through Atlassian MCP

Best for:
- interactive development,
- planning and implementing tickets in the terminal,
- pulling context from Jira and Confluence before coding.

Also good for automation, but only if:
- you use the new `/v1/mcp`,
- you use API token auth,
- you control the runner configuration,
- you do not use `--bare`.

Example:
- [mcp/atlassian-rovo-mcp.json.example](mcp/atlassian-rovo-mcp.json.example)

## Ready materials

### GitHub Actions

- [github-actions/claude-pr-review.yml](github-actions/claude-pr-review.yml)
- [github-actions/claude-weekly-config-curation.yml](github-actions/claude-weekly-config-curation.yml)

### Jenkins

- [jenkins/Jenkinsfile.claude-bitbucket-pr-review](jenkins/Jenkinsfile.claude-bitbucket-pr-review)
- [jenkins/Jenkinsfile.build-deploy-jira](jenkins/Jenkinsfile.build-deploy-jira)

### Scripts

- [scripts/claude_pr_review.sh](scripts/claude_pr_review.sh)
- [scripts/weekly_claude_config_audit.sh](scripts/weekly_claude_config_audit.sh)
- [scripts/bitbucket_post_pr_comment.py](scripts/bitbucket_post_pr_comment.py)
- [scripts/jira_comment_and_transition.py](scripts/jira_comment_and_transition.py)
- [scripts/confluence_upsert_page.py](scripts/confluence_upsert_page.py)

### MCP

- [mcp/atlassian-rovo-mcp.json.example](mcp/atlassian-rovo-mcp.json.example)

### Cloud schedule prompt

- [cloud-schedule/weekly-claude-config-curation-prompt.md](cloud-schedule/weekly-claude-config-curation-prompt.md)

## Minimum requirements for the examples

### GitHub Actions

- secret `ANTHROPIC_API_KEY`
- permission to write PR comments
- no fork-secrets exposure, or a properly secured workflow

### Jenkins + Bitbucket

- an agent with `git`, `node`, `npm`, `python3`
- credentials:
  - `anthropic-api-key`
  - `bitbucket-api-credentials` as `usernamePassword`
- a webhook or a multibranch PR build with `CHANGE_ID`, `CHANGE_TARGET`

### Jenkins + Jira and Confluence

- Jenkins plugin `Atlassian Jira Software Cloud`
- Jira app `Jenkins for Jira`
- credentials:
  - `jira-cloud-api-user` as `usernamePassword`
  - `confluence-api-user` as `usernamePassword`

## Sources reviewed before preparing these materials

- SFEIR command reference:
  `https://institute.sfeir.com/en/claude-code/claude-code-headless-mode-and-ci-cd/command-reference/`
- SFEIR tutorial:
  `https://institute.sfeir.com/en/claude-code/claude-code-headless-mode-and-ci-cd/tutorial/`
- SFEIR common mistakes:
  `https://institute.sfeir.com/en/claude-code/claude-code-headless-mode-and-ci-cd/errors/`
- SFEIR examples:
  `https://institute.sfeir.com/en/claude-code/claude-code-headless-mode-and-ci-cd/examples/`
- Angelo Lima:
  `https://angelo-lima.fr/en/claude-code-cicd-headless-en/`
- Medium Jenkins + Bitbucket:
  `https://medium.com/@sayan.nandi/building-an-ai-powered-automated-code-reviewer-with-claude-code-jenkins-and-bitbucket-b0e600d27b25`
- Reddit discussion:
  `https://www.reddit.com/r/ClaudeCode/comments/1rpweoy/using_jira_mcp_with_claude_code_completely/`
- Builder Jira + MCP:
  `https://www.builder.io/blog/claude-code-with-jira`
- Atlassian Jenkins ↔ Jira:
  `https://www.atlassian.com/blog/it-teams/how-we-built-the-jenkins-to-jira-cloud-integration-and-what-you-can-do-with-it`
- Official Claude docs:
  `https://code.claude.com/docs/en/headless`
  `https://code.claude.com/docs/en/scheduled-tasks`
  `https://code.claude.com/docs/en/channels`
- Atlassian / Bitbucket / Confluence API docs:
  `https://plugins.jenkins.io/atlassian-jira-software-cloud/`
  `https://developer.atlassian.com/cloud/bitbucket/rest/api-group-pullrequests/`
  `https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issues/`
  `https://developer.atlassian.com/cloud/confluence/rest/v2/api-group-page/`
