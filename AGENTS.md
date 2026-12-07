# Repository Guidelines

## Project

This is a **course project** for the "Zaawansowana praca z GitHub Copilot" workshop organized by Coders Lab, 4 hours (7 December 2026, 13:00-17:00 Europe/Warsaw, break 15:00-15:15), remote. The primary taught tool is **GitHub Copilot** (in VS Code, with Copilot CLI optional); bonus materials in `course-materials/` also cover Claude Code, OpenAI Codex CLI and other agents for later use.

`app/` contains the existing exercise solution **`TodoApp`**: a .NET 10 + Angular 22 + SQLite Clean Architecture application (generated from `jasontaylordev/CleanArchitecture`, MIT, template 11.0.0; solution `app/TodoApp.slnx`) with its `app/AGENTS.md` intentionally removed so participants practise preparing an undocumented repository for agents. Do not pre-create `app/AGENTS.md` unless the user asks for it during an exercise.

Building and running `app/` is optional (all workshop exercises also work with only VS Code + Copilot Chat). Optional build and test commands:
- `dotnet build app/TodoApp.slnx`
- `dotnet test app/tests/Application.UnitTests`
- `cd app/src/Web/ClientApp && npm ci && npm run build` (on Windows PowerShell 5.1 run `Set-Location app/src/Web/ClientApp`, `npm ci`, and `npm run build` as separate commands)

Chat in Polish unless the user asks for another language. Repository documentation uses English unless another project language is agreed. The trainer chooses the teaching language separately.

**Course chat publication exception:** when the trainer publishes reviewed meeting chat archives or summaries (for example Zoom chats in `course-materials/zoom-summary-chat-history/`), they are authorized. They are prepared with the trainer's `zoom-notes` privacy workflow: private messages are excluded and only cleared text and images enter Git. Participant abbreviations are pseudonymisation, not anonymity. This exception covers only those archives; it does not authorize publishing other participant data, and application code, tests and exercises stay synthetic-only.

**Key docs** (load only when in doubt):
- `app/README.md` and `app/TodoApp.slnx` - exercise solution overview and project structure
- `docs/PRD.md` - product requirements and acceptance criteria (if created during an exercise or post-course work)
- `docs/ADR/` - Architecture Decision Records (if created; template ADRs also live in `app/docs/decisions/`)
- `docs/design-guidelines.md` - design system and tokens (if created)

---

## Repository Layout

```
app/                 Existing TodoApp exercise solution (.NET 10, Angular 22, SQLite, Clean Architecture; no app/AGENTS.md)
assets/              Design tokens, logo, favicon
  example-images/    Real device photos: upload fixtures for E2E tests and manual QA
  legal-docs/        Returns policy and warranty claim process: context for the app's LLM prompts
docs/                PRD, ADR, design system
course-materials/    Notes, scripts, examples, research
```

**Use the ready assets.** For photo uploads in tests and manual QA, use `assets/example-images/`. For the app's decision prompts, load the company documents from `assets/legal-docs/` instead of researching or writing new legal texts; change them only when the PRD asks for it.

**Do not read `course-materials/` on your own.** It holds teaching examples from this and earlier courses: sample PRDs, ADRs, prompts and agent instructions. They are not requirements or conventions for this app. Do not browse, search or index it during normal work; open a file there only when the user names it or asks for course material. Start from `course-materials/COURSE-GUIDE.md` when the user asks for course material or invokes the `course-coach` skill.

---

**`README.md` is the participant entry page.** Do not add an update-notes section, changelog or "what's new" list to its top before the course has started. During the course the trainer adds update notes there; add them only when the trainer asks.

---

## Agent Workflow

### When implementing new or refactoring functionality
1. Read the relevant PRD and ADR files for the affected area.
2. Define the expected behavior from the specification before writing or changing any code.
3. Confirm the actual application checkout and inspect source, build descriptors, call sites and dependencies before proposing commands or APIs. Identify build, test and startup commands from that project, using its wrapper when available; do not assume a framework, build tool or runtime version.
4. Establish missing or ambiguous requirements with the user and record agreed application scope in its PRD before implementation. Routine course-document changes do not need an application PRD or ADR.
5. Use the project's selected package manager and the actual shell (PowerShell on Windows course machines). Inspect `package.json` or the build descriptor before choosing commands. Do not scaffold a finished application before the PRD and ADR exercise.

### Looking up tool and library facts
1. For CLI syntax (`gh`, `glab`, `copilot`, `dotnet`, build tools), run the tool's built-in help first: `<tool> --help` or `<tool> <command> --help`.
2. For library and framework APIs, use current documentation through Context7 (`resolve-library-id`, then `query-docs`) and match it to the installed package version in the lockfile; major versions differ.
3. Search the web last, and prefer the vendor's official pages.

### TDD Rules
For every feature and bug fix:
1. Start from the specification, not the existing implementation.
2. Write or extend tests **before** production code.
3. Run the new tests and confirm they fail for the expected reason.
4. Implement the minimum code needed to make them pass.
5. Run the full verification suite for the changed scope.
6. Refactor only while tests stay green.
7. **Manually validate the running application** (see Manual QA below). Automated tests — especially E2E — can produce false passes; a task is not done until the real app has been exercised by hand.

If the area has no suitable test infrastructure yet, add it as part of the task — do not silently skip tests.

Before creating or refreshing a unit/integration mock of an endpoint or database, make a fresh real request/query in an authorized local/test environment using synthetic data. Save the complete response verbatim (HTTP status, headers and body, or database result rows and type/schema information) and derive the mock from that capture, not from documentation that may be stale. Use a response containing no secrets; record its date, target, request/query and relevant service version without credentials. If a safe capture cannot be obtained, report the missing prerequisite instead of inventing a response shape.

For behavior-preserving legacy refactoring, write characterization tests against the original code and get them green before changing it. Assert observable inputs, outputs, state changes and errors rather than private methods or the current class layout. Demonstrate that critical assertions detect a controlled behavioral mutation, then revert that mutation. Existing tests may protect a pure refactor; a new behavior or bug fix still requires Red -> Green -> Refactor.

Investigate production code and fixtures before changing a failing assertion. Do not weaken, disable or delete tests to conceal a defect. Change expected behavior only when the specification supports it, and explain why.

### Manual QA (required after every task that affects the running app)

Use the application's actual runtime and verified commands. The browser flow below applies to web applications; desktop applications need their real UI, and command-line tools need observable CLI checks.

Use **the Playwright CLI** to drive the real running app like a human tester:

1. Start the app with its verified project command and open it in the browser. Record successful startup separately from compilation and test execution.
2. Take a screenshot of every screen you touched.
3. Exercise the real flow end-to-end by hand: fill the form, upload the image, submit, follow the navigation to the chat, send a message — whatever the changed scope covers.
4. Verify the flow actually works: correct navigation, correct data displayed, no console errors, Polish UI text.
5. **Compare your screenshots against the brand reference** (`assets/homepage.png` + `docs/design-guidelines.md` tokens): colors, typography, spacing, button styles and logo placement must match the application's agreed brand reference.
6. Report what you validated (steps + screenshots) in your task summary. If anything looks or behaves wrong, fix it before committing.

### Verification (required before every commit)

Verify only the scope relevant to your change. If the change affects runtime behavior, confirm the app starts correctly.

**Test Strategy:**
| Type | Mocks | Who |
|---|---|---|
| Unit | All deps | backend/frontend task |
| Integration | Only external LLM API | backend task |
| E2E | NOTHING (real stack) | QA task |

**Verification:** For runtime changes, start the real application and finish with Manual QA. Record compilation/build, test execution and startup as separate checks, including discovery counts and skips. A successful build or E2E run alone does not establish that the app works. Documentation-only changes use diff, link and consistency checks and do not require application startup. Fix errors and warnings introduced by the change; report pre-existing failures without hiding them.

**Env Vars:** See `.env.example` (OPENROUTER_API_KEY required)

### Sub-agents
- Prefer ad hoc subagents for one-off work. Reuse a named role only after checking its model and permissions; add a short custom definition (for example under `.github/agents/`) only for a recurring need. The starting repository has no active custom roles.
- Delegate bounded tasks with explicit dependencies and disjoint file ownership. The coordinating agent reviews diffs and verification evidence before committing.

### Commit Rules
- Commit only after verification passes and the changed scope is in a working state.
- Keep commits focused: one logical change per commit. Inspect `git status` and stage named paths; never use blanket staging (`git add -A`, `git add .`, `git commit -a`).
- Format: `Area: short summary` (e.g. `Backend:`, `Frontend:`, `Docs:`)
- Do **not** push to remote unless the user explicitly asks.

### Git Worktrees
- Use this checkout by default. Create a worktree only when requested or needed for parallel agent work; ask first when not explicitly requested.
- Remove worktrees with `git worktree remove <path>` and run `git worktree prune` when done.

### Completion Criteria
A task is complete only when:
- Implementation matches the relevant PRD, ADR, and design guidance
- Tests were written first and pass honestly
- Verification for the changed scope passed with no errors or warnings
- Runtime changes passed Manual QA on the actual UI, CLI or API, with screenshots or command/request evidence and the application's own visual reference where applicable; documentation-only work passed its scoped checks
- The commit message is focused and the repository is in a consistent, reviewable state

## Code Review Rules

- Report newly introduced correctness or security defects with a concrete failing scenario and the affected lines; distinguish verified findings from missing evidence.
- Review the actual application against its agreed PRD/ADRs and source. Course examples are requirements only when explicitly selected; course-documentation changes need scoped checks, not an unrelated application build.
- Prioritize authorization, secret handling and streaming/error paths when the change affects them. Use synthetic data and never suggest publishing credentials or participant identifiers.
- Do not weaken tests to satisfy a finding. State which checks actually ran and review the current PR head; an old-head review or silence is not approval.
- When a PR changes `course-materials/`, review those changed teaching files within the PR scope; do not browse unrelated course-library files.
- Meeting chat archives covered by the course chat publication exception in `AGENTS.md` are authorized content: review their wording and formatting, not their existence.
