# Example agent instructions

These are **materials to copy and adapt during the sessions**, not instructions active in this repository. Copilot will not treat `claude-course-2026-07-AGENTS.md` as the main `AGENTS.md` just because it sits in this folder.

| File | Use |
| --- | --- |
| `claude-course-2026-07-AGENTS.md` | Preserved example from an earlier, three-day course. Shows the project structure, the process from PRD and ADR to tests, commit rules and completion criteria. |
| `claude-course-2026-07-CLAUDE.md` | Companion Claude Code configuration example that points to the main `AGENTS.md`. Not needed when working with Copilot only. |
| `nextjs-example-AGENTS.md` | A more detailed example for a Next.js and PayloadCMS project. |
| `microsoft-mcp-AGENTS.md` | Example for an existing educational repository about MCP. |

## Exercise with your own project

1. Open the example from the earlier course and **compare it** with your PRD, ADR (if you have one), the code and the actual test commands.
2. Copy it into the root of **your own project** as `AGENTS.md`. Remove or change the information about the old course, machines, tools, tech stack and paths that do not match your application.
3. Keep only rules the group accepts and can verify: where the requirements live, how to start the application, how to test, how to review changes, and when committing or pushing is allowed.
4. Ask the agent to point out **which instructions it actually read**. When the architecture or commands change, update `AGENTS.md` together with the code.

The July example is kept as historical material; on 16.10.2026 it was extended with the real-response-based mock rule and the Manual QA section. Its description of the Windows Server environment, Claude tools, the Context7 library and the slide publishing script does **not** automatically apply to the current course.
