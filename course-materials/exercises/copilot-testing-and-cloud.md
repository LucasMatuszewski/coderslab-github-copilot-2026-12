# GitHub Copilot: configuration, tests and a cloud task

Work on the indicated application and its current PRD. The course materials do not determine your project's domain or stack. Do not start from a ready solution: pick one observable slice and synthetic data.

Budget: 60 minutes of work plus up to 30 minutes of reserve for access or environment startup. Breakdown: configuration 10 min, tests 20 min, the hook 5 min, CLI/cloud 15 min, the model and conclusions 10 min. Pick one small case; missing access switches you to the described local variant or an analysis of evidence, without pretending anything was executed.

## 1. Instruction, prompt, skill or agent

| Need | Example file | How you verify the result |
|---|---|---|
| A permanent rule for the whole project | [.github/copilot-instructions.md](../../.github/copilot-instructions.md) | The agent recognizes the actual project and its commands |
| A rule for tests | [.github/instructions/tests.instructions.md](../../.github/instructions/tests.instructions.md) | The instruction applies to matching files in the supported client |
| One repeatable invocation | [.github/prompts/review-ticket.prompt.md](../../.github/prompts/review-ticket.prompt.md) | Manually selecting the prompt checks the current diff and the PRD |
| A multi-step procedure | [course-materials/agent-configs/copilot/skills/test-evidence/SKILL.md](../agent-configs/copilot/skills/test-evidence/SKILL.md) in the materials | After deliberate installation/selection, produces a repeatable report |
| A specialist with restricted tools | [course-materials/agent-configs/copilot/agents/test-engineer.agent.md](../agent-configs/copilot/agents/test-engineer.agent.md) in the materials | After deliberately copying it to `.github/agents/`, reports only the assigned changes |
| Deterministic tool control | [course-materials/hooks-example/copilot/block-secrets.json](../hooks-example/copilot/block-secrets.json) in the materials | A synthetic allowed case and a forbidden case produce different outcomes |

In the legacy or mixed variant, the materials repository and the application are separate checkouts. In the real application repository, first read the existing AGENTS.md and `.github/`. After agreeing the scope with the owner, merge the relevant rules and prompts from the linked examples into the application's configuration; adapt globs, stack and commands to its sources. Do not overwrite existing instructions or copy a whole `.github/` with workflows and hooks. Run Copilot in that checkout and confirm it reads the right files and shows one harmless behavior resulting from the instructions. If you are not allowed to change the application's configuration, keep its rules and pass the agreed scope in the brief; record that the examples were not installed. Files left in the materials repository alone are not automatically active in a separate application clone.

These are different mechanisms. Check the client: VS Code, CLI and the cloud agent do not have an identical interface or feature list. The examples in the materials are inactive until you deliberately move or invoke them. Prompt commands in the IDE are not automatically CLI commands. Read the applicable instructions and verify their actual effect.

## 2. Exercise for test engineers

Pick a real feature described in the application's PRD. If there is no code yet, start from an agreed contract and a test plan, without pretending execution. Do not add another project to the workshop.

Give the agent:

```text
Read the indicated PRD criterion, the implementation and the existing tests of this feature. Propose three observable cases: typical, boundary and error. For each, give synthetic data, the expected result and the test layer. Do not change code until I pick the scope. Do not assume a tool or language from the course example.
```

After picking one case:

```text
Add one behavior test only in the assigned test files. Run the project's proper command and show that the test detects the agreed gap or defect. Do not change production code, assertions or data just to make the result green. If the test already passes, report the coverage instead of inventing a Red phase. For characterizing working code, first keep a green baseline. Give the result, the log and what remains unchecked.
```

The implementation owner works after the test is accepted. Then run the integration tests and the real application flow. For UI, save a screenshot; for CLI/API, keep the output of the actual command or query. Separate the compilation result, detected tests, skips and the application start.

At the end, compare the test with a small controlled behavior change on a safe branch. The test should catch the regression; revert only that change of yours. Do not publish the mutation or reset anyone else's work.

## 3. The hook: proof it works, and its limits

First read the existing hook example and its installation instructions. Test it on JSON containing only fictional paths, without reading `.env`. Run both commands below in a terminal opened in the root of the materials repository. In the legacy or mixed variant, switch this terminal to the materials checkout; Copilot's terminal stays in the application repository.

```bash
printf '%s' '{"toolName":"view","toolArgs":{"path":".env.example"}}' | bash course-materials/hooks-example/block-secrets.sh
```

Expected exit code: 0. For the fictional `.env` path, expect a denial and exit code 2:

```bash
printf '%s' '{"toolName":"view","toolArgs":{"path":".env"}}' | bash course-materials/hooks-example/block-secrets.sh
```

A single script passing does not prove the client loaded it. After deliberate configuration, repeat the attempt in your Copilot CLI. Check the payload and event documentation; do not paste Claude's configuration as a certainty. A simple name filter has limits and does not replace OS permissions, a sandbox or secret protection. Do not test on a real file with a key.

## 4. Copilot CLI and the cloud agent

In the CLI, check the version, the available model, directory permissions and the usage view. Assign one task with a result criterion and a limit, not the whole application. Compare the worker's report with the diff and the tests; see also the [headless-task example](../skills-examples/headless-task/SKILL.md).

In the cloud, practice preparing one issue: the PRD criterion, the file scope, synthetic data, the setup/test commands and the expected result. Only after the owner's approval and a check of the organization's policy, assign the task to the cloud agent. The agent works in a separate environment; local files, logins and uncommitted changes do not appear there automatically. Check the setup log, the tests actually run and the resulting diff/PR. Do not treat task completion as permission to merge.

Without cloud access, run the local equivalent and mark what was not checked; do not present a simulation as a completed cloud task.

## 5. Premium requests, credits and model choice

Before the exercise, check the current plan, the organization's policy and the usage screen. Some plans use the older premium requests counter and multipliers; others bill units or credits. Do not convert them using a historical table without confirming the plan.

If you have access to two suitable models and approval to use them within the available budget, compare one small test on the cheaper and the stronger model. With a single available model, run just that pass and evaluate its result against the same criteria. If credits or access are missing, analyze the provided, anonymized report from the example and record that the second pass was not run; do not compare it as your own measurement. Do not buy credits or switch providers without approval. Keep the same brief and data. Record the chosen model, the time, usage and whether the test found the defect. The lowest price does not help if the number of fixes grows. Auto mode alone does not guarantee the lowest cost. Your own agent definition can override the session model, so check the effective choice.

Completion criterion: one verified test or fix, the full diff, explicit limitations and the responsible person's decision. The number of generated tests and the agent's message do not suffice.

## Sources

- [Repository instructions](https://docs.github.com/en/copilot/how-tos/copilot-on-github/customize-copilot/add-custom-instructions/add-repository-instructions)
- [Custom agents configuration](https://docs.github.com/en/copilot/reference/custom-agents-configuration)
- [Copilot hooks](https://docs.github.com/en/copilot/reference/hooks-reference)
- [CLI: commands and usage](https://docs.github.com/en/copilot/reference/copilot-cli-reference/cli-command-reference)
- [CLI: programmatic mode](https://docs.github.com/en/copilot/reference/copilot-cli-reference/cli-programmatic-reference)
- [Current models](https://docs.github.com/en/copilot/reference/ai-models/supported-models)
- [Copilot billing](https://docs.github.com/en/copilot/concepts/billing)


## Full prompts for further work

- [Behavior test from an acceptance criterion](../Prompt%20examples/copilot/P28-testy-copilot.md): the real runner, observed Red/Green and a criterion-to-evidence map.
- [Flaky test diagnosis](../Prompt%20examples/copilot/P29-flaky-copilot.md): limited reruns and a cause-discriminating experiment, without hiding the failure behind sleep/retry.
- [SQL or notebook analysis](../Prompt%20examples/copilot/P30-notebook-copilot.md): synthetic data, an explicit denominator and independent JOIN control.
- [Your own planning skill](../Prompt%20examples/copilot/P31-skill-planowania.md): the source directory, installation after review, a trial in a new session and an unnecessary-activation test.

These are separate, optional paths after the main exercise. Budget for each: 20-30 minutes for one small case, with an explicit scope limit. Do not try to do all of them inside the main exercise's 60-minute budget. The [reviewer profile](../agent-configs/copilot/agents/reviewer.agent.md) shows reading and assessing a provided diff without edit or terminal rights; merely selecting the profile does not hand it a patch.
