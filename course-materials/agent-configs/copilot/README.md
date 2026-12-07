# GitHub Copilot CLI permissions - example

Run from the repo directory:

```powershell
& .\course-materials\agent-configs\copilot\start-copilot.ps1
```

On Linux/macOS:

```bash
bash course-materials/agent-configs/copilot/start-copilot.sh
```

The example auto-approves four commands for reviewing changes and Git history (`status`, `diff`, `log`, `show`). It denies without asking the listed prefixes for pushes to `main`, `master` and `prod` and for force-pushes, as well as `git reset`, `git clean` and writing `.env` files, among others. Participants can push their own branches and open PRs; every other action gets no extra approval from this example, so Copilot applies its normal rules and previously saved decisions. The rules apply only to the session this script starts. You can pass your own arguments to `copilot` after the script name.

Both scripts have the same 69 push deny prefixes: 30 protected-branch variants on `origin`/`upstream`, with `-u`/`--set-upstream` before or after the remote name, and 39 variants with `--force`, `-f` or `--force-with-lease`. A sample rule is `--deny-tool='shell(git push origin main:*)'`. The docs confirm a trailing `:*`, not arbitrary wildcards inside the command. Prefixes alone can let through `git push` on an active protected branch, `HEAD:main`, other remote names, other option orders and later force flags. Branch protection in GitHub/Bitbucket is the right safeguard; see the [tool comparison](../README.md#protected-branch-push-policy). The unattended review agent is still banned from all pushes.

These are **CLI approval rules**, not process isolation. Do not treat them as protection of secrets from an arbitrary shell command. For unattended work, also use the [Copilot CLI sandbox](https://docs.github.com/en/copilot/how-tos/copilot-cli/use-copilot-cli/overview#use-sandboxing) or an isolated environment.

Copilot's syntax is `shell(git status:*)`, not Claude Code's `Bash(git status:*)`. Copilot CLI currently does not support shared `allow`/`deny` lists in `.github/copilot/settings.json`: unknown repo keys are ignored. The local `~/.copilot/permissions-config.json` stores only approvals tied to the repo's absolute path; it supports no deny rules and no portable team configuration. That is why the example uses the `--allow-tool` and `--deny-tool` flags at startup.

Checked with Copilot CLI 1.0.88 before the policy change: `git status --short` ran without asking, and the earlier ban on all pushes denied `git push --help`. The current policy does not block that prefix. The scripts have matching arguments; actual enforcement of the new rules has to be checked on the participant's version, because config parsing alone does not confirm it.

Sources: [tool rules](https://docs.github.com/en/copilot/how-tos/copilot-cli/use-copilot-cli/allowing-tools), [scope of settings and saved approvals](https://docs.github.com/en/copilot/reference/copilot-cli-reference/cli-config-dir-reference), [command syntax](https://docs.github.com/en/copilot/reference/copilot-cli-reference/cli-command-reference).


## Instructions, tests and a cloud task

The [Copilot exercise: configuration, tests and cloud agent](../../exercises/copilot-testing-and-cloud.md) combines repo instructions, test rules, a prompt, a skill, an agent profile and the existing hook example. You work on a real app and one acceptance criterion from its PRD.

The [test-engineer profile](agents/test-engineer.agent.md) is an inactive example. After you read it and decide deliberately, you can copy it to the project's `.github/agents/`. The tool list is not a file sandbox: set command and directory permissions separately. The profile does not force a model; pick a currently available model with a suitable cost before the task.

The [test-evidence skill](skills/test-evidence/SKILL.md) shows how to read and assess evidence for one feature. It stays an example in the materials; it is not automatically an active project skill. Only after review, turn it on following your client's convention, for example as `.github/skills/test-evidence/SKILL.md`, and check that it is detected.

Check model prices and availability in the current [Models and pricing](https://docs.github.com/en/copilot/reference/copilot-billing/models-and-pricing) table: token usage converts to AI credits (1 credit = $0.01). `/model` picks a model or Auto mode, and `/usage` shows session stats: token totals per model, and on token-billed accounts also each model's AI credit usage. Older request-billed plans use premium requests and model multipliers marked as legacy; do not equate credits with requests, and do not assume a model listed as 0x in the old table is still the cheapest or still available. [Billing](https://docs.github.com/en/copilot/concepts/billing), [models](https://docs.github.com/en/copilot/reference/ai-models/supported-models).

The profile contains `include-custom-instructions: true`, so that when Copilot CLI delegates to it as a subagent, it also gets the repo instructions. When you select the profile as the session's main agent, those instructions apply anyway. Check support in the version you use; the coordinator still passes the exact task contract. [Instructions and a custom subagent](https://docs.github.com/en/copilot/how-tos/copilot-cli/customize-copilot/create-custom-agents-for-cli#applying-your-repositorys-custom-instructions-to-a-custom-agent).

Automatic profile selection is turned off separately for the CLI (`infer: false`) and the cloud agent (`disable-model-invocation: true`). Field names depend on the client; the cloud field alone does not replace the CLI setting. [CLI profile fields](https://docs.github.com/en/copilot/reference/copilot-cli-reference/cli-command-reference#custom-agent-frontmatter-fields).

The [reviewer profile](agents/reviewer.agent.md) is a separate, inactive read-and-search-only example. The coordinator passes the diff file and the test evidence; the profile cannot run git or tests itself. Pick a model suited to review, and do not treat a recommendation as permission to merge. The full prompts for tests, flaky tests, the notebook and building the skill are linked in the exercise.

The existing CodeReview example uses specific tool names whose availability you have to confirm in the target client. Do not assume it is a ready CLI profile. The reviewer example uses the documented read/search aliases and requires supplied evidence.
