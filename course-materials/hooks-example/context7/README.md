# Context7: auto-approve selected commands, ask about the rest

This is an optional advanced hook example, not a configuration that turns on just because you cloned the materials. We do not block `npx`. We auto-approve only selected documentation queries; every other call needs approval.

Read the [permissions vs hooks comparison](permissions-vs-hooks.md) first. To simply cut down the number of prompts, a narrow `allow` is usually enough. This example shows one shared, testable `allow`/`ask` rule across several tools.

## Expected behavior

| Planned command | Hook decision |
|---|---|
| `npx ctx7@latest library "Next.js" "Find App Router documentation"` | `allow`: no prompt |
| `npx ctx7@latest docs /vercel/next.js "Explain route handlers"` | `allow`: no prompt |
| The same with `--yes`, `-y`, `npx.cmd` or a versioned ID | `allow`: no prompt |
| `npx playwright test` | `ask`: ask the user, do not deny |
| `npx create-next-app@latest demo` | `ask`: ask the user |
| A Context7 subcommand other than `library`/`docs`, extra options or an appended command | `ask`: no auto-approval |
| `git status --short` or a file read tool | `{}`: leave the normal permissions alone |

The rule covers two standalone commands:

```text
npx [--yes|-y] ctx7@latest library "Official Library Name" "question"
npx [--yes|-y] ctx7@latest docs /owner/library[/version] "question"
```

Brackets mark an optional part, not literal shell syntax. The library name and the question must be non-empty and wrapped in double or single quotes. The documentation ID must have at least two segments; a further version segment is also allowed. You can use `npx.cmd`. There is no allowlist of libraries and no requirement to add `--yes`. Run `library` first, then `docs` with the returned ID. The hook has no session memory and does not enforce this order itself.

The shared pattern allows only simple quoted arguments. It excludes `&`, `|`, `<`, `>`, `^`, `%`, `!` and embedded double quotes (also inside single quotes) from their content. It also excludes all four typographic quotes `‘ ’ “ ”` and the ASCII control characters `U+0000-U+001F`, `U+007F`. PowerShell treats typographic quotes as delimiters, which can end a quoted argument earlier than the ASCII pattern expects: [Microsoft quoting rules](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_quoting_rules?view=powershell-7.5). Ordinary non-ASCII letters, such as Polish diacritics, stay allowed. Double-quoted arguments also exclude `$`, backtick and backslash; within the other limits, you can write these three characters in single quotes.

This narrowing is deliberate, for portability: on Windows, `npx` or `npx.cmd` can pass the arguments to a batch file handled by `cmd.exe`, even when called from PowerShell. Quoting for the first shell alone is not enough. A complex question, extra options, chained commands and newlines lead to `ask`, not `deny`. Rephrase it as a simple question without metacharacters, or approve the call deliberately.

## Files and formats

- [context7-permissions.cjs](context7-permissions.cjs): the single decision logic.
- [context7-permissions.test.cjs](context7-permissions.test.cjs): process tests that do not run the commands contained in the JSON.
- [copilot.json](copilot.json): Copilot CLI and VS Code configuration.
- [vscode-settings.json](vscode-settings.json): the setting for VS Code Local.
- [claude-settings.json](claude-settings.json): Claude Code configuration for the `Bash` tool, which runs through Git Bash on Windows.

Copilot CLI passes `toolName`/`toolArgs`, among other fields; the format compatible with VS Code and Claude Code uses `tool_name`/`tool_input`. The script recognizes both. The output contains a top-level decision for Copilot CLI and `hookSpecificOutput` with `hookEventName: "PreToolUse"` for VS Code Local and Claude Code. `PreToolUse` in `copilot.json` is a supported compatible event name; Copilot also supports the compatible `Bash` tool alias. Shared logic does not mean an identical configuration format or identical error handling.

## Installing the variant you choose

Work in a trusted exercise repo with synthetic data. You need Node.js on `PATH`; the tests use the built-in `node:test` (use Node.js 22 or newer). There are no dependencies to install. The target paths below are relative to the exercise repo root.

### Copilot CLI and VS Code

1. Copy the script to `.github/hooks/context7-permissions.cjs`.
2. Copy `copilot.json` to `.github/hooks/context7-permissions.json`. If that file already exists, merge the event array; do not replace the whole file.
3. For VS Code Local, merge `vscode-settings.json` into `.vscode/settings.json`. Do not replace the other settings. The shared Copilot runtime discovers the project hook directly; the `chat.useHooks` setting applies to Local.
4. Open a new trusted session and check the active hooks. Do not install a second copy of the same hook through the Claude configuration at the same time.

The configuration has separate commands for Bash and PowerShell. It adds no global approvals, no `--allow-all-tools`, no `--yolo` and no broad approval of `npx`.

### Claude Code

1. Copy the script to `.claude/hooks/context7-permissions.cjs`.
2. Merge the `hooks` section from `claude-settings.json` into `.claude/settings.json`. Keep the existing entries, including any secrets-file block.
3. Open a new trusted session and check the entry in `/hooks`.

The command uses `$CLAUDE_PROJECT_DIR`, so the path does not depend on the current subdirectory. The variant covers the `Bash` tool, not every possible command execution tool. Another shell or harness needs separate verification.

## Test without installing or downloading packages

From the materials repo root:

```powershell
node --test course-materials\hooks-example\context7\context7-permissions.test.cjs
```

Expected: 342 tests, 342 passed, 0 failed, 0 skipped. The tests cover sample Copilot CLI and VS Code Local formats and the Claude Code-compatible `Bash` format, name resolution through `library`, `docs`, optional `--yes`/`-y`, quoting, extra options, chained commands, interpolation, newlines, metacharacters and quoting when passed to a batch file, typographic quotes, control characters, Polish diacritics, and ordinary `npx` uses that need approval. These are process contract tests, not proof that it works in a live client. End-to-end execution on Windows remains unverified.

You can also run the hook process on its own:

```powershell
'{"tool_name":"Bash","tool_input":{"command":"npx playwright test"}}' | node course-materials\hooks-example\context7\context7-permissions.cjs
```

Expected: `permissionDecision: "ask"` at both levels of the output. The `npx playwright test` command here is only input text and will not run. For `git status --short`, the expected output is `{}`.

The contract test does not yet confirm that a specific client loaded the hook. After installing, check in an interactive session that Context7 runs without a prompt and that `npx playwright test` does prompt. For the second check you can decline: seeing the prompt is enough to verify the policy.

## Limits of this example

- `ask` needs a way to ask the question. Copilot CLI in autopilot mode rejects such a request, and so does the cloud agent. The example is meant mainly for interactive work.
- This is conservative text matching, not a shell parser, a sandbox or a security boundary. The text `npx` in a harmless command can trigger a prompt. Indirect calls, aliases and obfuscation may go undetected.
- Do not add a general `deny` for `npx`. This example does not need it, and it turns an "ask" requirement into a "deny" requirement.
- Other hooks, organization policies and client settings still matter. Do not assume the same decision precedence in every tool.
- A process error is reported explicitly. Copilot CLI and Claude Code can treat errors, invalid JSON and timeouts differently; details are in the [discussion and sources](permissions-vs-hooks.md#limitations-and-error-handling).
- `npx` still downloads and runs the package code. `ctx7@latest` does not pin a version. For an environment that needs reproducibility, pick a specific version and deliberately update the rule and its tests.
