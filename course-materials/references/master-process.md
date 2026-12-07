# Process map - from idea to a verified change

> Every topic connects to the next step of project work.
> You will find the scope and the presentations on the course materials page.

## Top-level rules

- The trainer demonstrates the process **live** (TypeScript + Vercel AI SDK);
  participants follow along **in their own stack** (Java/Spring, Python, C#, Go...).
- Repo: `main` = course materials ONLY. The application grows on a **separate
  branch** per participant/group.
- **E2E and the agent's manual tests: we mock NOTHING** - the LLM part is tested
  live through OpenRouter (unit/integration tests mock per the table in AGENTS.md)
  (`OPENROUTER_API_KEY` on the VM). E2E and manual tests run on the real stack.
- **Granular** commits after every green TDD phase.

---

## Step 1 — Ideation + PRD

- **What we do:** a group discussion of ideas -> a product specification:
  features, flows, personas, acceptance criteria, out-of-scope items.
  In our demo application: a multimodal chat (an equipment return/warranty claim
  with a photo), two different prompts depending on the path.
- **With what:** the skill `.agents/skills/write-prd/SKILL.md` (requires min. 5
  clarifying questions); the prompt `course-materials/Prompt examples/PRD-generation-prompt-promtcowboy.md`
  as a PRD style reference. Result: `docs/PRD.md` (EN).
- **Stage:** After the application idea and scope are agreed.
- **Done when:** the PRD has measurable acceptance criteria (AC-XX), an
  "Out of Scope" section, a Mermaid flow diagram; at least 5 questions asked and
  resolved.

## Step 2 — Wireframes (OPTIONAL)

- **What we do:** generate simple screen mockups with an image model.
  With today's models this step is **NOT required** - the PRD + Design
  Guidelines are enough for the agent to build a good UI.
- **With what:** any image-gen model available on the VM. (tool choice: the trainer's decision before the course)
- **Stage:** Optionally after the PRD; skip it without loss for further work.
- **Done when:** 1-3 mockup images; optional - skip without loss for the rest of
  the process.

## Step 3 — Design Guidelines

- **What we do:** reverse-engineer the design from a reference page (the
  participant's brand or any page). We collect tokens, colors, typography,
  logo, favicon, a screenshot -> a ready design system for the FE agent.
- **With what:** the skill `.agents/skills/create-design-system/SKILL.md` (Playwright
  MCP, the ready `evaluate` script); the prompt `course-materials/Prompt examples/Design System reverse-engineering with Playwright.md`.
  Trend: **CLI > MCP**. Result: `assets/design-tokens.json`, `assets/logo.svg`,
  `assets/homepage.png`, `docs/design-guidelines.md`.
- **Stage:** Before implementing the interface: MCP + Playwright, practice with Design Guidelines generated from any page.
- **Done when:** the files `design-tokens.json` + `design-guidelines.md` exist;
  the tokens have concrete hex/px values; the SVG logo saved.

## Step 4 — ADR (Architecture Decision Record)

- **What we do:** technical decisions - stack, data structures, API contracts,
  diagrams, test strategy. Everything the implementing agent needs so it does
  not guess architecturally.
- **With what:** the skill `.agents/skills/write-adr/SKILL.md` (min. 5 questions,
  resolving the Context7 handle for every library). Result: `docs/ADR/`
  (e.g. `000-main-architecture.md`, `001-backend.md`, `002-frontend.md`).
- **Stage:** Before planning the implementation; the document can be deepened independently.
- **Done when:** the ADR has a table of Context7 handles, Mermaid diagrams
  (architecture + sequences per flow), a "Testing Strategy" section with TAC-XX.

## Step 5 — Plan (dependency matrix + parallel agents)

- **What we do:** the main agent is only the orchestrator - it creates phases, small
  steps, and a dependency matrix between tasks and agents, so they can work
  partly in parallel without breaking each other. Commits after every phase.
  Optionally: a workflow script orchestrating subagents.
- **With what:** the prompt `course-materials/Prompt examples/Plan-SubAgents-matrix-dependency-map.md` (the reference point for the plan) and ad hoc subagents with a role in the brief (backend, frontend, QA) from Module 2.3. By default, split files or folders in one checkout and record the dependencies. A worktree is the exception for necessary parallel changes to the same files in separate checkouts: agree the contracts, merge results sequentially, resolve conflicts and run the tests. Only the coordinator performs the Git writes (branch, index, staging and commit). Record a no-default-worktree rule in AGENTS.md: dependency installs consume disk and CPU, and cleanup is often skipped. Before the show, verify on the VM that the orchestrating script works.
- **Stage:** After the PRD and ADR: the Task Plan Matrix, file split, dependencies and an optional worktree.
- **Done when:** a plan document with phases, a dependency matrix and briefs per
  agent (only the required context, no ballast); every agent knows what it does,
  without questions.

## Step 6 — The TDD loop (with the agent's mandatory manual tests)

- **What we do:** Red-Green-Refactor. Unit/integration tests written
  **before** the code. **MANDATORY**: the agent's manual tests - Playwright
  (MCP or CLI) / Chrome DevTools; verifying screenshots against mockups and the Design
  Guidelines. **The LLM is tested live** - no mocks of the AI part. Table:
  Unit = all dependencies mocked (be/fe-dev); Integration = only the external
  LLM API mocked; E2E = **NOTHING** mocked (QA task).
- **With what:** a QA subagent, ad hoc or with the `qa-engineer` definition (Module 2.3); the Playwright MCP from step 3; the
  `java-junit`/`java-springboot` skills for Java devs; Context7 for current APIs.
- **Stage:** After the plan is approved: TDD with subagents, testing and quality, Playwright MCP in tests, code review.
- **Done when:** `npm test` / the equivalent is green; the E2E test on the real
  stack passes; the application screenshot compared with the design guidelines; the LLM
  actually answers a real photo.

## Step 7 — Debugging

- **What we do:** diagnosing defects found in the tests and in the agent's
  manual tests. Log analysis, iterative fixes, code review with the agent (security,
  quality). Human review as the final instance.
- **With what:** the QA subagent (code review); the Chrome DevTools MCP for inspection;
  Context7 for current APIs; `AGENTS.md` verification rules before a commit.
- **Stage:** After a defect is found: AI limits and human review.
- **Done when:** all defects from the TDD loop closed; lint + build + tests
  green; the application starts correctly.

## Step 8 — Demo + new features

- **What we do:** a live presentation of the working application (a real photo ->
  a real LLM decision -> a support chat). Extensions: chat history, Markdown
  rendering. Retrospective, further learning.
- **With what:** the application on the participant's branch.
- **Stage:** After the application is verified to work.
- **Done when:** the end-to-end demo passes without an error; a ready scenario with
  test data (an equipment photo + a description).
