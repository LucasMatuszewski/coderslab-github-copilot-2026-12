# Agents, Permissions, and Token Budget

Documentation checked: October 24, 2026. Verify your tool version and available commands in your session. Use the existing app scaffold or the designated legacy repo; do not ask the agent to build a brand-new app in place of the prepared project.

## Quick Claude Code Configuration

In `/config`, set `Verbose output: false` and `Output style: Concise`. The Concise style is built in starting from 2.1.237; on older releases, pick an available style or create your own short style. In JSON, the setting is `"outputStyle": "Concise"` (capitalized). Shorter responses reduce output text, but do not remove the cost of long inputs or tool calls. [Output styles](https://code.claude.com/docs/en/output-styles).

Statusline exercise: check `jq --version`. If `jq` is missing, on Ubuntu/Debian install the `jq` package according to your environment's permissions:

```bash
sudo apt-get install jq
```

In Claude Code, run:

```text
/statusline Configure the status bar based on course-materials/agent-configs/claude/statusline.sh. Show me the settings change and test the script on synthetic JSON before enabling it. Keep existing settings.
```

The script reads JSON from stdin and displays context usage, estimated cost, and cache info. Test it without making a paid model call:

```bash
printf '%s' '{"model":{"id":"example","display_name":"Demo"},"workspace":{"current_dir":"/tmp/demo"},"context_window":{"used_percentage":25},"prompt_cache":{"hit_ratio":0.88}}' | bash course-materials/agent-configs/claude/statusline.sh
```

Expected fragment: `Cache: 88%`. A missing cache field does not mean 0%. The share of tokens read from cache applies to the main conversation, not to request count or an automatic discount on the entire bill. [Statusline](https://code.claude.com/docs/en/statusline).

## Usage: Check the Right View

| Tool | What to check | Source |
|---|---|---|
| Claude Code | `/usage`: session cost, plan usage, and activity; `/cost` is an alias | [Claude Code commands](https://code.claude.com/docs/en/commands) |
| Codex CLI | `/usage`: account usage; `/status`: session and context info | [Codex: /usage](https://learn.chatgpt.com/docs/developer-commands?surface=cli#cli-view-account-usage-with-usage) |
| Copilot CLI | `/usage`: stats; check how charges apply for your current plan and model | [Copilot CLI commands](https://docs.github.com/en/copilot/reference/copilot-cli-reference/cli-command-reference#slash-commands-in-the-interactive-interface) |

Record a before-and-after comparison for one task: model, context size, time, usage, and whether the change passed tests and review. What matters is the cost of an accepted change including fixes, not just per-token price.

Optional reading: [caveman](https://github.com/juliusbrussee/caveman) and [ponytail](https://github.com/DietrichGebert/ponytail/blob/main/skills/ponytail/SKILL.md). Read the instructions before installing and compare results on the same task; the authors' savings claims do not guarantee results on your project. Keep acceptance criteria, errors, and critical risks intact in full.

Tool for analyzing local sessions: the [agent-usage-analytics](https://github.com/EdukeyTeam/agent-toolbox/blob/main/skills/agent-usage-analytics/SKILL.md) skill in the public `agent-toolbox` repo (merged October 26, 2026 in [PR #25](https://github.com/EdukeyTeam/agent-toolbox/pull/25)). Installation is optional. Session logs can contain project code and personal data, so analyze them locally in line with your data policy.

## Which Agent Pattern to Choose

| Mechanism | When it helps | What to define |
|---|---|---|
| Single agent | Small, cohesive change | Scope, proof of result, and acceptance checkpoint |
| Ad-hoc subagent | One-off isolated task | Brief, model, files, inputs, and expected output |
| Custom subagent definition | Recurring role or fixed tool restrictions | Short definition, permissions, model |
| Agent team | Independent tasks needing coordination | File ownership, dependencies, integrator, concurrency limit |
| Headless CLI | Repeatable task via script or pipeline | Input, termination, exit code, report, and least-privilege permissions |
| Workflow | Multi-stage sequence with gates | Dependencies, retries, stop condition, and acceptance |
| Goal | Longer objective pursued by a harness | Budget, done criteria, monitoring, and stop control |

Names and availability vary across tools. Goal does not grant extra permissions or publishing rights. Pick a single agent for small tasks; for a one-off delegation, an ad-hoc subagent is usually enough. Create custom definitions only when a role recurs. Default low-cost executors for code and tests are Haiku in Claude or Luna in Codex; in Copilot, pick the cheapest capable model available on your current plan. The orchestrator makes decisions and verifies outputs. [Example delegation skill](../skills-examples/headless-task/SKILL.md).

Create a worktree only when agents must edit the same files in parallel, such as different tasks touching the same codebase. Otherwise, partition tasks by file or folder, tell agents about parallel work, and write down the dependency plan; merge shared changes sequentially.

Add a rule in `AGENTS.md`: agents do not create worktrees by default. Separate dependency installs burn disk and CPU, and agents often forget to clean them up.

Only one coordinator mutates Git state (branch, index, commits); other agents edit their assigned files. A worktree does not eliminate merge conflicts on the same files - resolve them at merge time.

## Permissions, Hooks, and Rules

An instruction states a rule; a permission restricts a tool; a hook deterministically checks an event and blocks a disallowed operation. To enforce "do not drop the database", start with an account that lacks drop privileges and a tool block, then add a short rule in `AGENTS.md`. Test the disallowed operation against synthetic data. No simple command pattern catches every alias and workaround.

Compare the [Codex permissions map](../agent-configs/codex/PERMISSIONS.md), [hook examples](../hooks-example/README.md), and [Claude Code permissions](https://code.claude.com/docs/en/permissions). For the exercise, pick one block rule and verify both an allowed case and a blocked case. Do not enable every example at once.

## Signing In Without Automatic Localhost Callback

In the verified Claude Code 2.1.310 release, `claude auth login --help` shows no flag to force device-code login. `--sso` forces SSO, not device-code mode. The official docs describe pasting the code manually when the browser cannot redirect back to the local port automatically. Do not present an invented flag as a solution. [CLI](https://code.claude.com/docs/en/cli-reference), [local sign-in troubleshooting](https://code.claude.com/docs/en/errors#couldnt-start-the-local-listener-that-receives-the-browser-sign-in).

Checking docs and `--help` does not replace testing login on a participant's account. Do not log out of an active session just to demo login.

## Further Reading

[Research on the AI job market and changing developer roles](ai-job-market-and-roles-2026.md). Separate study findings, author commentary, and forecasts; do not promise universal productivity gains.
