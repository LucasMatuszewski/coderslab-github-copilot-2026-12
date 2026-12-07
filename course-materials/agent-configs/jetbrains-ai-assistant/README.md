# JetBrains AI Assistant: project rule example

An example for people who work in IntelliJ IDEA or another JetBrains IDE with AI Assistant. It is a starting point, not a ready configuration.

The `.aiassistant/` folder has the shape of an AI Assistant project configuration. For the rule to work, copy it to the root of your repo:

```bash
cp -r course-materials/agent-configs/jetbrains-ai-assistant/.aiassistant .
```

[`pom-security.md`](.aiassistant/rules/pom-security.md) applies to `pom.xml` files (`apply: by file patterns`). It tells the assistant to check a dependency before adding it and to consider your own code instead of a small library, because every dependency is a potential risk.

You can also create and edit the rule in the AI Assistant settings in the IDE. Adapt its content and file patterns to your project.

## Codex through ACP: update of 2026-11-05

In a compatible JetBrains IDE/plugin, open AI Chat -> agent picker -> Install From ACP Registry -> Codex -> provider authentication. Do not configure a `codex acp` command; it does not exist. The registry installs the right adapter/runtime. ACP access and the provider account/usage are separate things; do not assume full parity with the CLI or WSL support. This is a different surface from the regular IDE terminal and the GitHub Copilot plugin.

[JetBrains ACP guide](https://www.jetbrains.com/help/ai-assistant/acp.html), [supported agents and versions](https://youtrack.jetbrains.com/projects/PY/articles/SUPPORT-A-3700/Using-Claude-Codex-and-Cursor-agents-in-JetBrains-IDEs).
