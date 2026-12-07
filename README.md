# Zaawansowana praca z GitHub Copilot (Coders Lab)

**Course materials: [devpowers.com/szkolenia/coderslab/github-copilot-2026-12](https://devpowers.com/szkolenia/coderslab/github-copilot-2026-12/)**

- [Scope and all materials](https://devpowers.com/szkolenia/coderslab/github-copilot-2026-12/index.html#prezentacje)
- [Slides](https://devpowers.com/szkolenia/coderslab/github-copilot-2026-12/index.html#prezentacje)
- [Prompt library](https://devpowers.com/szkolenia/coderslab/github-copilot-2026-12/prompty.html) · [Exercises](https://devpowers.com/szkolenia/coderslab/github-copilot-2026-12/cwiczenia.html) · [Checklists](https://devpowers.com/szkolenia/coderslab/github-copilot-2026-12/checklisty.html) · [AI glossary](https://devpowers.com/szkolenia/coderslab/github-copilot-2026-12/slownik-ai.html)
- [Pre-course survey results](https://devpowers.com/szkolenia/coderslab/github-copilot-2026-12/raport-przed.html) · [Answers to questions from the course](https://devpowers.com/szkolenia/coderslab/github-copilot-2026-12/pytania.html) (updated after every day)


This is the participant repository for the Coders Lab training (7 grudnia 2026, online, 13:00-17:00). Breaks at 15:00-15:15. Over the course of the training (4 godziny) we walk through a complete software development cycle with AI agents: from the idea and requirements (PRD), through architectural decisions (ADR), planning, implementation and tests, to code review, security and CI/CD.

The workshop's primary agent is **OpenAI Codex CLI**, and we show the same concepts in **Claude Code** and **GitHub Copilot** as well. You can work in your own stack (e.g. C# / .NET, Java, Python); the trainer's example is built in TypeScript.

The group's main project is an application for handling electronics returns and warranty claims, developed against a PRD agreed during the sessions. You can also build your own idea using the same process. After the PRD, discuss the architecture and libraries, record the decisions in ADRs, lay out a plan with task dependencies, then implement, test and review changes before opening a PR. The example PRD prompt in `course-materials/` does not replace the document corrected together with the group.

## Getting started on Windows

Create [your own fork on GitHub](https://github.com/LucasMatuszewski/coderslab-github-copilot-2026-12/fork). In your fork, click **Code**, choose **HTTPS** and copy the URL. If the course does not use forks, use the course repository URL instead. Open PowerShell in the directory where you want to keep the project, and run one command at a time:

```powershell
$forkUrl = Read-Host "Paste your fork's HTTPS URL"
```

```powershell
git clone $forkUrl coderslab-github-copilot-2026-12
```

```powershell
Set-Location coderslab-github-copilot-2026-12
```

```powershell
git switch -c feat/my-app
```

```powershell
codex
```

Each command sits in its own block because Windows PowerShell 5.1 does not support `&&`, and long pasted commands are easy to break. Run Codex from the repository root. Review the project trust message and accept the prepared repository. Shared settings live in `.codex/config.toml`; the default `course-tools` profile lets the agent edit the project and use the network, including installing dependencies. A managed machine policy can restrict this further. Before you add a real API key, read the [Boundaries](#boundaries) section.

## The extras library

`course-materials/` holds a broad library of full prompts, synthetic data, checklists, example configurations and materials about other agents. It is a resource for reading later, not a list of tools required in the workshop. The [full historical prompts](course-materials/Prompt%20examples/) are preserved uncut; older claims about products, licenses and commands need re-checking. While working on your chosen application, the agent should not browse `course-materials/` on its own: the PRDs, ADRs and instructions there are examples, not requirements of this project. Open a specific file only when you ask for it.

The library also contains **archived materials from an earlier Claude Code course**: [notes](course-materials/Course%20INDEX%20-%20AI%20in%20Programming.md), [quiz](course-materials/quizzes/day-1-anonymous-ai-basics-quiz.md), [configuration examples](course-materials/agent-configs/claude/) and a [PDF glossary](course-materials/AI%20dla%20Programist%C3%B3w%20-%20S%C5%82ownik%20przed%20szkoleniem.pdf). Keep them as sources to reuse, **not as the current setup of this workshop**. Adapt and verify the example settings and scripts before using them.

The map of the whole library is in the [materials guide](course-materials/COURSE-GUIDE.md). The `course-coach` skill (after `npx --yes skills@latest experimental_install`) explains concepts, points to materials, builds a personal post-course plan and creates flashcards and quizzes: ask the agent "Use course-coach: ...".

Pick a material for the task:

- **Prompts and planning:** [PRD](course-materials/Prompt%20examples/PRD-electronics-returns-complains-app.md), [ADR](course-materials/Prompt%20examples/ADR-generation-typescript-vercel-ai-sdk.md), [implementation plan](course-materials/Prompt%20examples/Plan-SubAgents-matrix-dependency-map.md), [planning skill proposal](https://github.com/EdukeyTeam/agent-toolbox/pull/28) (open PR).
- **Agent configurations:** [settings, permissions, profiles and Bash/PowerShell shortcuts](course-materials/agent-configs/).
- **Codex on Windows:** [configuration and smoke test](course-materials/agent-configs/codex/WINDOWS-QUICKSTART.md), [sandbox and question-form regressions](course-materials/Research/codex-sandbox-facts-and-limitations-2026-11-06.md). After changing the configuration, restart the daemon and start a new session instead of resuming the previous one.
- **Hooks and approvals:** [file protection and hook examples](course-materials/hooks-example/), [Context7](course-materials/hooks-example/context7/), [permissions vs hooks](course-materials/hooks-example/context7/permissions-vs-hooks.md).
- **CI/CD and code review:** [overview of examples](course-materials/cicd-headless/), [agent review for various CI systems](course-materials/cicd-headless/agent-review/), [PR-Agent and Qodo](course-materials/cicd-headless/PR-Agent-Qodo/), [Codex and Bitbucket](course-materials/cicd-headless/codex-bitbucket/).
- **Exercises and further reading:** [synthetic data](course-materials/exercise-data/), [agent workflows and token saving](course-materials/Research/agent-workflows-and-token-budget-2026-10-24.md).

The examples are optional: cloning the repository installs no hooks or profiles. Before running anything, check the material's own instructions, the tool version and your organization's policy.

## Boundaries

Use synthetic data only. `course-tools` does not block reads of .env/secrets. Before adding a real API key, switch to the strict profile and verify the block with a fake value in exactly the target file, following the [Windows instructions](course-materials/agent-configs/codex/WINDOWS-QUICKSTART.md#before-you-add-a-real-api-key). Run the server with the real key from your own terminal. Until then, use the test model without a key. Before handing context to an agent, check your organization's policy and the access scope. Review every diff, test result and the permissions of proposed tools. Never change tests to hide unfinished behavior.

Whether you can use a cloud agent, MCP, a CLI and AI Credits pools depends on your plan and organization settings. An agent in the IDE and a cloud agent are separate environments. Editor features can differ from the CLI and from other IDEs. Tool commands and settings change fast, so verify them against the vendor's current documentation.

Trainer: Łukasz Matuszewski · [LinkedIn](https://www.linkedin.com/in/lukaszmatuszewski/) · [X](https://x.com/mrLumatic)
