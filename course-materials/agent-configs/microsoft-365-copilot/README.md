# Microsoft 365 Copilot: an agent with two skills

An Agent Builder agent example in Microsoft 365 Copilot. It shows the same building blocks as an agent in GitHub Copilot: instructions (the equivalent of `AGENTS.md`), an agent with its own role, and skills, including one with a script.

**Repository Checker** assesses a GitHub or GitLab repo (a library, an agent skill, an MCP server) before you clone, download or run it, and suggests what it could be useful for in your work.

[Agent package (ZIP)](repository-checker/repository-checker.zip) | [Unpacked contents](repository-checker/agent/)

| File | Purpose |
|---|---|
| [`declarativeAgent_0.json`](repository-checker/agent/declarativeAgent_0.json) | Agent instructions, five starter prompts, web search limited to github.com and gitlab.com, Code Interpreter |
| [`manifest.json`](repository-checker/agent/manifest.json) | Microsoft 365 app manifest (name, description, icons) |
| [`repository-security-audit`](repository-checker/agent/skills/repository-security-audit/SKILL.md) | Skill: security audit without running the repo's code. Prompt injection, command execution, data leaks, telemetry, dependencies, CI, Java-specific risks and project reputation. Ends with one of five recommendations. |
| [`scripts/main.py`](repository-checker/agent/skills/repository-security-audit/scripts/main.py) | Static pattern scanner (Python, no dependencies) run in Code Interpreter. Writes `repository-audit.json` with the file, line and severity of every hit. A hit is a lead to check, not proof. |
| [`repository-use-case-advisor`](repository-checker/agent/skills/repository-use-case-advisor/SKILL.md) | Skill: what the repo does, how it works and where it fits in your work. Takes the audit result into account and does not recommend running anything the audit advised against. |

## How to use it

- **Microsoft 365 Copilot:** create an agent in Agent Builder, paste `instructions` and the starter prompts from `declarativeAgent_0.json`, turn on Code Interpreter and add both skill folders, if your tenant supports skills in agents. Whether you can import the whole ZIP package depends on your organization's settings; ask your Microsoft 365 admin.
- **GitHub Copilot:** the folders in `repository-checker/agent/skills/` are regular agent skills (`SKILL.md` with a description and instructions). Copy them to `.github/skills/` in your project.

A clean scanner result does not prove the repo is safe. You decide whether to bring the code into the company network according to your organization's rules.
