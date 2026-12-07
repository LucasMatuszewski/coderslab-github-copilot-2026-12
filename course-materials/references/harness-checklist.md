# Harness Checklist - what goes where in an agent's configuration

A practical guide: AGENTS.md vs Skills vs Sub-Agents vs Rules vs Memory
vs MCP vs PRD/ADR vs Plan. For teams working with Claude Code, OpenCode,
Codex, Gemini CLI and other agents following the AGENTS.md / SKILL.md
conventions. OpenCode equivalents (including self-hosted models): sections 9 and 10.

---

## The mental model: two axes

Every piece of information for an agent has its place, determined by two axes:

1. **Durability** - how long does the information stay true?
   (one session -> one PR -> one feature -> the whole repo -> the whole organization)
2. **Scope** - who and what does it concern?
   (one file -> one module -> one repo -> many repos -> a person's preferences)

The governing rule: **an agent's context is expensive and volatile**. Everything
you put into the context "permanently" (AGENTS.md, rules) the agent reads in
EVERY session - you pay for it with the model's attention. Everything that loads
on demand (skills, PRD, ADR, a plan) costs something only when it is needed.

A quick test: *"Will this information still be true in a month, and is it needed
in most sessions?"*
- YES -> AGENTS.md / rules.
- True in a month, but rarely needed -> a skill, PRD/ADR or docs.
- Not true in a month (concerns one task) -> a plan, a PR description, a task.

---

## 1) AGENTS.md / CLAUDE.md - the repo's permanent constitution

**What it is:** a file in the repo root (and optionally in subdirectories),
loaded automatically into the context at the start of every session. AGENTS.md
is a cross-agent convention (Claude Code, Codex, Gemini, Cursor and others);
CLAUDE.md can simply point to AGENTS.md with one `@AGENTS.md` import.

**What to put here (checklist):**
- [ ] Commands: build, test, lint, typecheck (exact, with the package manager)
- [ ] Code conventions: language, style, directory structure, naming
- [ ] Environment constraints: OS, versions, what not to run (e.g. the dev server)
- [ ] Security boundaries: what not to read (secrets), what not to touch (prod)
- [ ] The definition of "done": what must pass before the agent calls the work finished
- [ ] Pointers to deeper documentation ("architecture: docs/ARCHITECTURE.md")

**What NOT to put here:**
- Secrets and tokens (never; the agent can paste them into answers or logs)
- One-off task plans (those go into the plan / PR description)
- Long architecture descriptions (link to docs/, not the content)
- Tool-specific instructions in a shared file (cross-model delegation,
  personal preferences -> to ~/.claude/CLAUDE.md)

**Nesting:** keep the main AGENTS.md SHORT and universal; put module details
in nested AGENTS.md files in subdirectories (e.g. `frontend/AGENTS.md` with
component conventions). The agent reads a nested file only when it works in
that directory - that is natural "lazy loading".

**Antipattern:** an AGENTS.md of 500+ lines. The model loses track of the middle
of a long file, and you pay context in every session. Over ~150 lines is the signal
that some content should become a skill, a nested file or docs.

---

## 2) Rules / Settings / Permissions - hard boundaries

**What it is:** the tool's deterministic configuration (in Claude Code:
`settings.json` + permissions; in Cursor: `.cursor/rules`). The difference vs
AGENTS.md: the model can ignore or misread markdown instructions;
permissions are enforced by the harness itself - always.

**What to put here (checklist):**
- [ ] An allowlist of safe commands (fewer consent questions = faster work)
- [ ] A denylist: production CLIs, destructive commands, directories with secrets
- [ ] Hooks (see point 5) and session environment variables
- [ ] The team's default model / mode choice (`settings.json` in the repo)

**The rule:** if breaking a rule is costly (data deletion, a secret leak, a prod
deploy), do NOT trust a markdown instruction - enforce it with
permissions/hooks. Markdown is a request, settings are the law.

---

## 3) Skills (SKILL.md) - repeatable procedures on demand

**What it is:** a directory with a SKILL.md file (+ optional scripts and assets),
describing a procedure. Loaded into the context ONLY when it matches the task or
when the user invokes it explicitly (`/name`). The convention works across many
tools (Claude Code, OpenCode, Codex, Gemini). The old "commands" in Claude
Code were merged into skills; in OpenCode custom commands are still a separate,
simpler thing (prompt templates) - see section 10.

**What to put here (checklist):**
- [ ] Procedures repeated across many sessions/repos ("how we do a security review")
- [ ] A multi-step workflow with tools ("release: version, changelog, tag")
- [ ] Domain knowledge needed rarely, but then in full (e.g. the format of
      company documents, compliance checklists)
- [ ] Helper scripts next to SKILL.md, so the agent does not write them from scratch

**What NOT to put here:** knowledge needed in every session (that is AGENTS.md),
the details of one feature (that is a plan/PRD).

**The signal it is time for a skill:** the third time you explain the same thing
to the agent in a prompt, or you finish a session you would like to be able to
repeat. "Turn this session into a skill" is a legitimate way to close a good
session.

---

## 4) Sub-Agents - roles with their own context

**What it is:** definitions of helper agents (e.g. `.claude/agents/*.md`)
with their own system prompt, tools and limited permissions. The main agent
delegates tasks to them; they come back with a report, and their "dirty"
context (files read, logs) does NOT pollute the main context.

**What to put here (checklist):**
- [ ] Roles with a clear input/output contract: reviewer, QA, researcher
- [ ] Tasks that read many files but where you only need the conclusions
- [ ] Parallel, independent work (each agent a different area!)
- [ ] Role restrictions: reviewer without edit rights, researcher without Bash

**What NOT to do:**
- Create a worktree only when agents must change the same files in parallel, e.g. for different tasks in the same code. Otherwise split tasks by files or folders, tell the agents about the parallel work and record a dependency plan; merge shared changes sequentially.
- Record a rule in AGENTS.md: the agent does not create worktrees by default. Separate dependency installs consume disk and CPU, and agents often forget to clean them up.
- Only one coordinator changes Git state (branch, index and commits); the other agents edit their assigned files. A worktree does not remove conflicts when the same files change - resolve them at merge time.
- Do not delegate tasks that need the full conversation context (a sub-agent
  does not have it - it only gets what you write in the assignment)

**The rule:** a sub-agent = "hire a consultant, read the report".
If you need dialogue and shared memory - stay in one session.

---

## 5) Hooks - deterministic quality gates

**What it is:** commands run automatically by the harness on lifecycle events
(before/after an edit, before a commit, on stop). Unlike a "remember to lint"
instruction - a hook ALWAYS runs.

**What to put here (checklist):**
- [ ] Format + lint after every file edit
- [ ] Fast package tests before a commit
- [ ] Blocks: editing sensitive files, generated directories
- [ ] An automatic "is it really finished?" on the stop event

**What NOT to put here:** heavy analyses slowing down every action
(a full build in a post-edit hook = pain). A hook must be fast or asynchronous.

---

## 6) Memory - facts about the person and the way of working

**What it is:** the agent's persistent memory between sessions (in Claude Code:
a memory directory + MEMORY.md), written by the agent itself or with the `#`
shortcut.

**What to put here (checklist):**
- [ ] Person's preferences: package manager, answer style, working hours
- [ ] Stable facts about the environment not visible in the repo
- [ ] "Do this / don't do this" feedback with a justification

**What NOT to put here:** project decisions (those belong in the repo - ADRs!),
things visible in the code or git history, secrets. Test: *"should a new team
member also know this?"* If yes - it is not memory, it is AGENTS.md
or docs in the repo.

---

## 7) PRD + ADR + Design Guidelines - the memory of product and architecture

**What it is:** documents in the repo (`docs/`), read by the agent on demand.
Written **for people AND for agents** - the same document serves the team as
the source of truth and the agent as context.
PRD: what we build and why (problem, user, scope, acceptance criteria).
ADR: a short record of an architectural decision with the alternatives
that were rejected.
Design Guidelines: the design system - tokens (colors, typography, spacing),
components, tone of voice - so the agent generates a consistent UI instead of
a "variation on a theme" in every session.

**What to put here (checklist):**
- [ ] PRD: problem, persona, MVP scope, acceptance criteria, what is OUT of scope
- [ ] ADR: context -> decision -> consequences -> rejected alternatives
- [ ] One ADR = one decision (short; 1 page max)
- [ ] Design Guidelines: tokens + rules for using components (e.g.
      `docs/design-guidelines.md`); point the agent to it on every UI task

**Why this is part of the harness:** an agent in a new session does not remember
WHY the code looks the way it does. Without an ADR it will "fix" your deliberate
decision. The PRD stops scope creep: the agent itself checks whether a feature
is in scope.

**What NOT to put here:** tasks and TODOs (that is a plan/issues), implementation
details that change over time (that is code and tests).

---

## 8) Plan - the map of one task

**What it is:** a plan for a concrete task: the order of steps, files to change,
tests, checkpoints. In Claude Code: plan mode (the agent researches and proposes
a plan first, and only edits after approval). It can also be a `plan.md` / todo
file. Unlike PRD/ADR (for people and agents, durable) a plan is **for agents
only and one-shot** - an exact breakdown of tasks for a single execution.

**What to put here (checklist):**
- [ ] Steps in order, with files and tests per step
- [ ] Verification checkpoints ("after step 2: package X tests green")
- [ ] Risks and decisions to confirm with a human
- [ ] The end criterion ("done = tests + lint + the demo works")

**Lifecycle:** a plan LIVES SHORTLY. After execution: valuable decisions -> ADR,
repo rule changes -> AGENTS.md, a repeatable procedure -> a skill,
and the plan itself can be deleted. A plan that became "documentation" is debt.

**The rule:** the bigger the task, the more a plan is worth. A 1-file change
does not need a plan; refactoring 40 files without a plan is a gamble.

---

## 9) MCP - external tools and data for the agent

**What it is:** Model Context Protocol - the standard for connecting external
tools (Jira, a database, a browser, library documentation) as the agent's
tools. An MCP server runs locally (stdio) or remotely (HTTP)
and extends the agent's capabilities without writing your own integrations.

**Where to configure it:**
- Claude Code: `.mcp.json` in the repo root (team-wide, committed)
  or personal configuration (`claude mcp add`)
- OpenCode: the `"mcp"` key in `opencode.json` (project or global)

**What to put here (checklist):**
- [ ] A documentation server (e.g. Context7) - current library docs on demand
- [ ] Company integrations: Jira/Confluence (Atlassian MCP), GitLab/Bitbucket
- [ ] Browser tools (Playwright MCP) - UI verification, E2E tests
- [ ] `"enabled": false` for heavy/rarely used servers - enabled on demand
      (example: the JetBrains MCP in `agent-configs/opencode/`)

**What NOT to do:**
- Do not keep all servers enabled permanently: every MCP server injects
  its tool descriptions into the context of EVERY session (you pay like for
  a long AGENTS.md, and the model picks tools worse)
- Do not put secrets directly in the configuration - use environment variables
- Do not connect MCP servers from untrusted sources (tool descriptions are
  a prompt injection vector; the server also sees the data the agent passes it)

**Schema differences** (the same idea, different syntax):

| | Claude Code `.mcp.json` | OpenCode `opencode.json` |
|---|---|---|
| stdio server | `"type": "stdio"`, `command` (string) + `args` | `"type": "local"`, `command` (array) |
| environment variables | `"env"` | `"environment"` |
| HTTP server | `"type": "http"` | `"type": "remote"` + `"url"` |
| disabling | `"enabled": false` | `"enabled": false` |

Examples with comments in this repo: `course-materials/agent-configs/opencode/opencode.jsonc`
and `.mcp.json` in the root directory.

---

## 10) OpenCode - the map of equivalents

This whole document applies to OpenCode too (also with self-hosted
models). Mainly the syntax and file locations differ:

| Harness element | Claude Code | OpenCode |
|---|---|---|
| Repo instructions | `AGENTS.md` / `CLAUDE.md` (the `@AGENTS.md` import) | `AGENTS.md` natively (it also reads `CLAUDE.md`); extra files via `"instructions"` in `opencode.json` |
| Global personal instructions | `~/.claude/CLAUDE.md` | `~/.config/opencode/AGENTS.md` |
| Settings | `.claude/settings.json` | `opencode.json` in the repo / `~/.config/opencode/opencode.json` (JSONC, order: global -> project) |
| Permissions | `permissions` (allow/deny lists) | `"permission"`: `edit` / `bash` / `webfetch` = `"allow"` / `"ask"` / `"deny"` (also per agent) |
| Skills | `.claude/skills/` or `.agents/skills/` | `.opencode/skills/`; it ALSO reads `.claude/skills/` and `.agents/skills/` - the same skills work in both tools |
| Custom commands | merged into skills (`/name`) | a separate thing: `.opencode/commands/*.md` with frontmatter (`description`, `agent`, `model`) and a template (`$ARGUMENTS`, `$1..$n`, `@file`) |
| Sub-agents | `.claude/agents/*.md` | `.opencode/agents/*.md`, frontmatter `mode: primary/subagent`; invoked as `@name` or automatically via the Task tool |
| Hooks | `hooks` in `settings.json` | plugins (custom tools, hooks, integrations) |
| Memory | a memory directory + MEMORY.md, the `#` shortcut | no automatic memory - record durable facts deliberately in `AGENTS.md` |
| MCP | `.mcp.json` | `"mcp"` in `opencode.json` (section 9) |
| Default model | `settings.json` / `/model` | `"model": "<provider>/<model-id>"` + optionally `"small_model"` |

**Local / self-hosted models in OpenCode:** the `"provider"` block with an
OpenAI-compatible endpoint (Ollama, vLLM etc.) - a complete example with
comments: `course-materials/agent-configs/opencode/opencode.jsonc`.

---

## The decision table (a cheat sheet)

| Information | Durability | Place |
| --- | --- | --- |
| "We run tests with `pnpm test`" | permanent, whole repo | AGENTS.md |
| "Frontend: components follow pattern X" | permanent, one module | `frontend/AGENTS.md` |
| "Never touch prod CLI" | permanent, critical | permissions/rules (+ one sentence in AGENTS.md) |
| "How we do a security review" | permanent, many repos | a skill |
| "Review is done by a separate agent with no edit rights" | permanent, a role | a sub-agent |
| "Lint after every edit" | permanent, an automation | a hook |
| "I prefer pnpm, answer in English" | permanent, personal | memory / ~/.claude/CLAUDE.md |
| "The operator exports cases from a chosen month to CSV, without contact data" | changes with product requirements | PRD |
| "Money in decimal cents, not float" | a permanent decision | ADR |
| "Colors, typography, component rules" | permanent, the whole UI | Design Guidelines |
| "T1: the CSV contract and an empty-month test; T2: the endpoint (after T1); T3: the button (after T1); T4: the flow test (after T2 and T3)" | one task | plan / plan mode |
| "I reject suggestion X in this diff" | one PR | a PR comment |
| "Current documentation of library Y" | on demand | MCP (e.g. Context7) |
| "A prompt template with parameters" | permanent, repeatable | a skill or a custom command (Claude Code / OpenCode) |

---

## Top 8 antipatterns

1. **Everything into AGENTS.md** - 500 lines the model does not read attentively.
2. **Secrets in instruction files** - they end up in logs and answers.
3. **A plan as documentation** - a stale plan misleads later sessions.
4. **Memory instead of ADRs** - project decisions disappear from the repo.
5. **A skill for everything** - 40 skills with descriptions too similar; the agent
   picks the wrong one or none. A skill needs a sharp trigger.
6. **A markdown instruction instead of permissions** - "do not delete the
   database" must be a harness rule, not a request.
7. **Sub-agents on shared files** - create a worktree only when agents must change the same files in parallel, e.g. for different tasks in the same code. Otherwise split tasks by files or folders, tell the agents about the parallel work and record a dependency plan; merge shared changes sequentially.
8. **All MCP servers enabled permanently** - tool descriptions eat the
   context of every session; keep heavy servers at `"enabled": false`.

---

## The minimal starter set

**Greenfield (a new project):**
1. AGENTS.md (30-60 lines): commands, conventions, the definition of done
2. PRD (1-2 pages) + the first ADR (stack)
3. Permissions: an allowlist of project commands, a denylist of destructive ones
4. Plan mode for the first feature; afterwards - record the ADRs
5. A hook: lint/format after an edit
6. Add skills and sub-agents only once you see repetition

**Brownfield (existing code):**
1. An exploration session: the agent writes an AGENTS.md draft itself (you verify!)
2. Retro ADRs for 3-5 key decisions (from git log / a team interview)
3. Permissions from day 1 (old code = more surprises)
4. A researcher sub-agent to map modules before the first change
5. First changes exclusively via plan mode + small PRs

Full step-by-step versions (with OpenCode equivalents):
[greenfield-checklist.md](greenfield-checklist.md) and
[brownfield-checklist.md](brownfield-checklist.md) in this directory.
