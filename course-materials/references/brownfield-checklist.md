# Brownfield Checklist - introducing agents into an existing (legacy) project

The order of steps for bringing agents (Claude Code, OpenCode - with cloud or
self-hosted models) into existing code. The condensed version explaining
"what goes where": [harness-checklist.md](harness-checklist.md).

The difference vs greenfield: here the agent does NOT know the decisions that
shaped the code, and the code is full of surprises. That is why the order is
reversed: **boundaries and exploration first, changes only afterwards**.

---

## Step 0 - security boundaries BEFORE the first session

- [ ] Denylist from day 1: production CLIs, destructive commands, database
      migrations, directories with secrets (old code = more surprises than new)
- [ ] Claude Code: `permissions` in `.claude/settings.json`;
      OpenCode: `"permission"` in `opencode.json` (`"allow"`/`"ask"`/`"deny"`
      for `edit`, `bash`, `webfetch`)
- [ ] Check the repo for secrets lying around (`.env` in git? tokens in config?);
      if yes - remove/rotate them BEFORE the agent starts reading files
- [ ] `.env.example` instead of real values; secrets go into environment
      variables
- [ ] Make sure there is a backup/starting branch - the agent needs a point
      to return to (`git switch -c agents-onboarding`)

## Step 1 - exploration session: the agent writes an AGENTS.md draft

- [ ] Ask the agent to explore the repo and WRITE an AGENTS.md draft:
      build/test/lint commands (have it RUN them and confirm they work),
      directory structure, conventions it sees in the code
- [ ] YOU verify every line - the agent guesses from the code, and the code
      can be unrepresentative (old patterns, dead directories)
- [ ] Also write down what the agent will NOT infer from the code: a strange
      environment, "we do not touch that directory, because...", dependencies
      on other systems
- [ ] Claude Code: `CLAUDE.md` = one line, `@AGENTS.md`;
      OpenCode: reads `AGENTS.md` natively
- [ ] Target: 30-60 lines; do not transcribe all tribal knowledge at once -
      add pieces as the agent stumbles

## Step 2 - retro ADRs for 3-5 key decisions

- [ ] From `git log`, comments and a team interview, reconstruct the decisions
      that shaped the architecture ("why a monolith", "why this database",
      "why a custom framework for X")
- [ ] Format: context -> decision -> consequences -> rejected alternatives;
      one ADR = one decision, in `docs/ADR/`
- [ ] Without this, an agent in good faith will "fix" deliberate decisions -
      and will do it convincingly
- [ ] Add further ADRs as you discover more unwritten decisions during work

## Step 3 - the state of tests: establish where you stand

- [ ] Run the existing tests; write down in AGENTS.md how to run them
      and what to expect (which are flaky, which are slow)
- [ ] No tests in the area you are about to change? Characterization tests
      first (describing the CURRENT behavior, even if odd) - only then
      changes
- [ ] Definition of "done" in AGENTS.md: what must be green before a commit
- [ ] Tests passing != the application works: also write down how to start
      the application and how to tell it is alive

## Step 4 - a researcher sub-agent for mapping

- [ ] Before changing a module, send a researcher sub-agent (read-only role)
      to map the dependencies and return a report - its "dirty" context
      (dozens of files read) does not pollute your session
- [ ] Claude Code: `.claude/agents/researcher.md` (no edit rights);
      OpenCode: `.opencode/agents/researcher.md` (`mode: subagent`,
      invoked as `@researcher`)
- [ ] Conclusions from reports: durable -> AGENTS.md or docs, one-off -> the plan

## Step 5 - MCP where the company already has data

- [ ] Company integrations: Jira/Confluence (Atlassian MCP), GitLab/Bitbucket -
      the agent reads tickets and history instead of guessing
- [ ] A documentation server (e.g. Context7) for the libraries the project
      stands on
- [ ] Heavy/rare servers `"enabled": false`, enabled on demand
- [ ] Claude Code: `.mcp.json`; OpenCode: `"mcp"` in `opencode.json`
      (syntax differences: harness-checklist section 9)

## Step 6 - first changes: plan mode only + small PRs

- [ ] Every change starts with a plan: steps, files, tests, checkpoints;
      edits only after you accept the plan
- [ ] Small PRs (one topic), frequent commits, easy rollback
- [ ] The legacy rule: refactoring and a behavior change NEVER in one commit
- [ ] After the task: decisions -> ADR, new rules -> AGENTS.md, a repeatable
      procedure -> a skill, delete the plan

## Step 7 - nested AGENTS.md for areas with different rules

- [ ] Modules with their own conventions (old frontend vs new, another
      language, other standards) get their own `AGENTS.md` in the subdirectory -
      the agent reads it only when working there (natural lazy loading)
- [ ] The main AGENTS.md stays short and universal (~150 lines max)

## Step 8 - automating quality gates

- [ ] Lint/format after every edit; fast tests before a commit
- [ ] Blocks on sensitive files and generated directories
- [ ] Claude Code: `hooks` in `settings.json`; OpenCode: plugins
- [ ] In legacy, hooks matter more than in greenfield: an automatic gate
      catches a regression that a markdown instruction "forgets"

## Step 9 - skills from the team's repeatable procedures

- [ ] Procedures the team has repeated for years ("how we add an endpoint",
      "how we release", "how we debug X") - write them up as skills;
      this doubles as onboarding for people and for agents
- [ ] Skills: `.claude/skills/` or `.agents/skills/` - OpenCode reads both
      plus its own `.opencode/skills/` (one skill works in both tools)
- [ ] OpenCode additionally: simple prompt templates as custom commands
      (`.opencode/commands/*.md`, variables `$ARGUMENTS`, `$1..$n`)
- [ ] The signal: the third time you explain the same thing to the agent -> a skill

## Step 10 - rhythm and hygiene

- [ ] New task = a fresh session; do not drag one context across many topics
- [ ] Once a week: review AGENTS.md (growing? split it out), delete dead
      plans, add the missing ADRs
- [ ] Measure the effect: has the agent stopped asking the same questions?
      Do PRs pass review without comments about conventions? That is the
      test of harness quality

---

## Minimal first day (the "I have no time" version)

1. Step 0 (denylist + check secrets + starting branch)
2. Step 1 (exploration session -> AGENTS.md draft, you verify)
3. Step 6 (first change via plan mode, a small PR)

Do the retro ADRs (Step 2) in the first week - it is the cheapest insurance
against "the agent fixed our architecture".
