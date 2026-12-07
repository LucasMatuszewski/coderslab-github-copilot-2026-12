---
course: Zaawansowana praca z GitHub Copilot
organizer: Coders Lab
organizer_logo: assets/brand/course-organizer.svg
logo_surface: light
trainer: Łukasz Matuszewski
hub: https://devpowers.com/szkolenia/coderslab/github-copilot-2026-12/
language: en
tools: [Claude Code, OpenAI Codex CLI, GitHub Copilot]
---

# Course materials guide

A map of the materials, for you and for the `course-coach` skill. Ask an agent in this repository, for example:

- "Use course-coach: explain the difference between a hook and a rule in AGENTS.md."
- "Use course-coach: where are the PR review examples in CI?"
- "Use course-coach: prepare my post-course plan and help me configure Claude Code."
- "Use course-coach: make me 10 flashcards and a quiz from day 3."

## Where to start

| I want to | Open |
|---|---|
| see what was added after each day | [README, UPDATES section](../README.md) |
| browse the slides, prompts, exercises, checklists and glossary | [course materials](https://devpowers.com/szkolenia/coderslab/github-copilot-2026-12/) |
| find concepts, tools, research and people to follow | [Course INDEX](Course%20INDEX%20-%20AI%20in%20Programming.md) |
| decide where to put a rule, procedure or secret | [harness checklist with a decision table](references/harness-checklist.md) and the [online checklists](https://devpowers.com/szkolenia/coderslab/github-copilot-2026-12/checklisty.html#harness) |
| introduce agents in a new or existing project | [greenfield](references/greenfield-checklist.md), [brownfield](references/brownfield-checklist.md) |
| see the whole process from idea to a verified change | [process map](references/master-process.md) |
| find the answer to a question from the course | [questions and answers](https://devpowers.com/szkolenia/coderslab/github-copilot-2026-12/pytania.html) |

## Course days

After each day, `zoom-summary-chat-history/` gets a day summary (`day-N-summary.md`) and the full chat history with all links (`day-N-chat-history.md`). What was added also lands in the UPDATES section of the [README](../README.md).

## Folders in `course-materials/`

| Folder | What it contains |
|---|---|
| [`Prompt examples/`](Prompt%20examples/) | ready prompts: PRD, ADR, plan with subagents (Claude Code and Codex), consistency review, delegation to other agents, legacy, data and SQL |
| [`Research/`](Research/) | dated research notes with sources: costs and limits, cache, cloud agents, sandboxes, MCP, CI/CD, agent managers |
| [`references/`](references/) | checklists (harness, greenfield, brownfield), process map, sandbox and security modules |
| [`agent-configs/`](agent-configs/) | configurations to copy: Claude Code (`settings.jsonc`, statusline, agents), Codex, Copilot, OpenCode, JetBrains |
| [`hooks-example/`](hooks-example/) | example hooks for Claude Code, Codex and Copilot, including secret blocking |
| [`cicd-headless/`](cicd-headless/) | agents in CI/CD: GitHub Actions, GitLab, Azure DevOps, Bitbucket, Jenkins, PR-Agent, the `claude setup-token` token |
| [`skills-examples/`](skills-examples/) | an example skill for headless tasks |
| [`AGENTS.md/`](AGENTS.md/) | example `AGENTS.md` and `CLAUDE.md` files from other projects |
| [`exercises/`](exercises/), [`exercise-data/`](exercise-data/) | extra exercises and the synthetic data for them |
| [`quizzes/`](quizzes/) | the AI basics quiz |
| [`how-to-ralph-wiggum/`](how-to-ralph-wiggum/) | the Ralph Wiggum loop: an agent in a Bash loop |
| [`WezTerm/`](WezTerm/) | the WezTerm terminal configuration |
| `zoom-summary-chat-history/` | day summaries and chat histories (added during the course) |

The examples in `course-materials/` are learning material, not requirements for your application.

## Skills from Agent Toolbox

`course-coach` is pinned in `skills-lock.json`: install it after pulling changes with `npx --yes skills@latest experimental_install`. Add the rest with `npx --yes skills@latest add EdukeyTeam/agent-toolbox --skill <name>`.

| Skill | What it is for |
|---|---|
| `course-coach` | learning with an agent, finding materials, post-course plan, flashcards and quizzes |
| `write-prd`, `write-adr` | a requirements document (PRD) and architecture decisions (ADR) |
| `write-agents-md` | short and durable `AGENTS.md` files |
| `create-design-system` | a design system and tokens from an existing site |
| `respond-to-code-review` | answering PR review comments |
| `legacy-codebase-workflows` | working in a large, unfamiliar legacy codebase |
| `web-performance-audit` | measuring site performance and a report with fixes |
| `agent-usage-analytics` | agent token usage and costs |
| `atlassian-onprem-safe`, `cloudflare-safe` | safe work with on-prem Jira/Confluence/Bitbucket and with Cloudflare |
