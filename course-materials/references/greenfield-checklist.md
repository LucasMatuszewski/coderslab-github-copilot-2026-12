# Greenfield Checklist - a new project with agents from day one

The order of steps when starting a new project where agents work in it from
the beginning (Claude Code, OpenCode - with cloud or self-hosted models).
The condensed version explaining "what goes where": [harness-checklist.md](harness-checklist.md).

The rule: **documents and boundaries first, code afterwards**. Every hour put
into PRD, ADR and AGENTS.md pays off in every subsequent agent session.

---

## Step 0 - repo and skeleton

- [ ] `git init` + first commit (the agent needs a return point from the start)
- [ ] README: one sentence on "what we build and for whom" (the agent reads it too)
- [ ] `.gitignore` + `.env.example` (secrets NEVER in the repo - the agent can
      paste file contents into answers and logs)

## Step 1 - PRD before any code exists

- [ ] The problem: whose problem we solve and how we know it exists
- [ ] Persona / target user
- [ ] MVP scope + an explicit "OUT of scope" list (this stops scope creep,
      including the kind an agent proposes)
- [ ] Acceptance criteria - measurable, testable
- [ ] Save to `docs/PRD-....md`; generate it with the agent in interview mode
      (example prompts: `course-materials/Prompt examples/`)

## Step 2 - the first ADRs

- [ ] ADR-001: stack choice (context -> decision -> consequences ->
      rejected alternatives)
- [ ] One ADR = one decision, 1 page max, in `docs/ADR/`
- [ ] Every major decision during the build = a new ADR (otherwise the next
      agent session will "fix" your deliberate choice)

## Step 3 - AGENTS.md (the repo constitution, 30-60 lines)

- [ ] Commands: build, test, lint, typecheck - exact, with the package manager
- [ ] Conventions: language, style, directory structure, naming
- [ ] Definition of "done": what must pass before the agent calls the work finished
- [ ] Boundaries: what not to read (secrets), what not to run (deploy)
- [ ] Pointers to the PRD/ADR ("requirements: docs/PRD-....md")
- [ ] Claude Code: `CLAUDE.md` with one line, `@AGENTS.md`
- [ ] OpenCode: reads `AGENTS.md` natively (nothing more needed);
      extra files can be listed in `opencode.json` -> `"instructions"`
- [ ] Keep it short; module details later go into nested `AGENTS.md`
      files in subdirectories

## Step 4 - permissions from the start

- [ ] An allowlist of the project's safe commands (test, lint, build) - fewer
      consent questions, faster work
- [ ] A denylist: destructive commands, production CLIs, directories with secrets
- [ ] Claude Code: `permissions` in `.claude/settings.json` (committed
      for the team)
- [ ] OpenCode: `"permission"` in `opencode.json`, values `"allow"` /
      `"ask"` / `"deny"` for `edit`, `bash`, `webfetch` (also per agent)
- [ ] The rule: a costly rule = permissions, not a sentence in markdown
      (markdown is a request, settings are the law)

## Step 5 - MCP only where needed

- [ ] A documentation server (e.g. Context7) - current docs of the chosen stack
- [ ] Playwright MCP if you build UI (the agent will verify the result in
      the browser itself)
- [ ] Heavy/rare servers with `"enabled": false` - enabled on demand
- [ ] Claude Code: `.mcp.json` in the repo; OpenCode: `"mcp"` in `opencode.json`
      (the schemas differ in syntax - the table in harness-checklist, section 9;
      example: `course-materials/agent-configs/opencode/opencode.jsonc`)

## Step 6 - the first feature via plan mode

- [ ] The agent researches and proposes a plan first; edits only after approval
- [ ] The plan: steps with files and tests, verification checkpoints, an end
      criterion
- [ ] After completion: decisions -> ADR, new rules -> AGENTS.md, the plan
      itself can be deleted (a plan that became "documentation" is debt)

## Step 7 - tests as the foundation

- [ ] Test infrastructure in the first week, not "someday"
- [ ] TDD with an agent: the test before the implementation; the agent must
      confirm the new test first fails for the expected reason
- [ ] The definition of "done" in AGENTS.md refers to tests ("package tests
      green, lint without errors")

## Step 8 - automating quality gates

- [ ] Lint/format automatically after every file edit
- [ ] Fast tests before a commit
- [ ] Claude Code: `hooks` in `settings.json`; OpenCode: plugins
- [ ] A hook must be fast - a full build in a post-edit hook is a pain

## Step 9 - skills and sub-agents only on repeat

- [ ] The third time you explain the same thing to the agent in a prompt -> time for a skill
- [ ] A good session you want to be able to repeat -> "turn this session into a skill"
- [ ] Skills: `.claude/skills/` or `.agents/skills/` - OpenCode reads both
      directories plus its own `.opencode/skills/` (one skill works in both
      tools)
- [ ] OpenCode additionally: simple prompt templates as custom commands
      (`.opencode/commands/*.md`, variables `$ARGUMENTS`, `$1..$n`)
- [ ] Sub-agents once roles crystallize: reviewer (no edit rights),
      researcher, QA - Claude Code: `.claude/agents/*.md`;
      OpenCode: `.opencode/agents/*.md` (`mode: subagent`, invoked as `@name`)

## Step 10 - the rhythm of work

- [ ] Small tasks, small PRs; one logical topic = one commit
- [ ] Commit only after verification (tests + lint + the application starts;
      tests passing != the application works)
- [ ] New task = a fresh context/session; do not drag one conversation
      through three different topics
- [ ] Once a week, review AGENTS.md: has it grown past ~150 lines?
      Split out skills / nested files / docs

---

## Minimal first day (the "I have no time" version)

1. Step 0 + Step 3 (AGENTS.md, even 20 lines: commands + the definition of done)
2. Step 4 (permissions: a denylist of destructive commands)
3. Step 1 (PRD - one page is fine)
4. The first feature via plan mode (Step 6)

The rest arrives naturally - just do not skip ADRs on important decisions.
