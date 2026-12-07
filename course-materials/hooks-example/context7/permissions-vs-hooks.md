# Permissions or hooks? Choosing the mechanism, with Context7 as the example

Docs status: 2026-10-26 (the Copilot hook contract and the distinction between VS Code harnesses were checked again). The example covers Copilot CLI, VS Code Copilot and Claude Code. Always check the client version and the active harness.

## The key distinction

**No auto-approval does not mean a ban.**

| Decision | Meaning |
|---|---|
| `allow` | Auto-approve the matching call |
| `ask` | Ask the user for approval; they can approve or decline |
| `deny` | Reject the call |
| No hook decision, e.g. `{}` | Leave the standard permission mechanism in charge |

`{}` is not a synonym for `ask`: normal settings may already allow the command. And `ask` is not a synonym for `deny`, although without an interactive user an approval request can end in a denial.

In the [Context7 example](README.md) the requirement is:

> Auto-approve standalone `ctx7 library` and `ctx7 docs` queries
> for any library, with optional `--yes` or `-y`. For other detected
> `npx` calls, ask for approval.
> Do not ban the use of `npx`.

That is a different policy from "Context7 may run, every other package is banned". Before you configure anything, settle which one you mean.

## Start with plain permissions

If all you need is to stop approving a repetitive command, start with a narrow `allow`. It is shorter, easier to read and needs no custom program. Commands outside the rule still go through the standard permission mechanism.

The tools have different mechanisms:

- **Claude Code:** `permissions.allow`, `permissions.ask` and `permissions.deny` in settings; the shared project configuration is `.claude/settings.json`.
- **Copilot CLI:** among others, `--allow-tool` and `--deny-tool` with `shell(...)` patterns. Check the supported repo settings with `copilot help config`, and the pattern semantics with `copilot help permissions`. Do not assume that Claude Code's `permissions.allow` key works the same way in Copilot CLI.
- **VS Code Local:** among others, `chat.tools.terminal.autoApprove` rules in `.vscode/settings.json`. The value `false` requires approval; it does not mean a ban. Do not carry them over unchecked to a session that uses a different harness.

A narrow approval beats approving all of `npx`: that program can download and run any package, not just the documentation tool. Do not save a global approval if the need is limited to one project.

## Pitfall: a broad ban plus a narrow exception

Do not assume the more specific rule always wins.

In Claude Code, the category order is `deny`, then `ask`, then `allow`. A broad ban `Bash(npx *)` also covers Context7; a narrower `allow` does not carve out an exception. A broad `ask` also takes precedence over a matching `allow`. Copilot CLI documents that `deny` takes precedence over `allow`. VS Code Local gives matching `false` rules precedence over `true`.

These are different rule engines, not one shared format. Before you hand out a ready rule, check argument matching, quoting, compound commands and precedence in the target client. Valid JSON alone does not prove a correct policy.

## When is a hook justified?

Consider a hook when the built-in rules cannot express the condition you need without contortions, or you need extra, measurable logic:

- checking the whole call and its arguments instead of just a prefix;
- different decisions depending on content, file, branch or repo state;
- a decision reason visible to the user or the agent;
- input-output tests for one piece of logic used by several clients;
- extra validation or a controlled modification of arguments.

In this example the hook distinguishes three cases:

```text
Matching standalone Context7 query -> allow
Other detected npx call text       -> ask
All other calls                    -> no decision
```

Asking about another library does not require adding it to a list. `library` takes a non-empty quoted name and a question; `docs` takes an `/owner/library` ID (optionally with a version) and a non-empty quoted question. The rule covers `npx` and `npx.cmd`, with no extra options apart from an optional single `--yes` or `-y`. Resolve the name with `library` first, then use the returned ID in `docs`; the stateless hook does not verify that the previous step happened. Auto-approval applies to simple quoted arguments: no `&`, `|`, `<`, `>`, `^`, `%`, `!` and no embedded double quotes, also inside single quotes. It also excludes `‘ ’ “ ”` (PowerShell treats them as delimiters) and the ASCII control characters `U+0000-U+001F`, `U+007F`; ordinary Polish letters stay allowed. Double quotes also exclude `$`, backtick and backslash. This narrowing is deliberate, for portability: Windows can pass `npx`/`npx.cmd` on to a batch file and `cmd.exe`, even when called from PowerShell. Quoting in the first shell does not guarantee safe handoff further down. Complex questions, extra options, interpolation or an appended second command lead to `ask`, not `deny`. You can still approve them deliberately.

## Costs and benefits

| Criterion | Plain permissions | Custom hook |
|---|---|---|
| Simple, repetitive approval | Usually the best choice | Often unnecessary complexity |
| Conditions and extra validation | Limited by the rule language | Possible in code |
| Maintenance | Small configuration | Script, runtime, tests, diagnostics |
| Multiple clients | Separate settings formats | Shared logic, still separate adapters |
| Error handling | Provided by the client | You have to design and verify it |
| OS protection | Does not replace a sandbox | Does not replace a sandbox either |

Do not pick a hook just because it is more flexible. Flexibility also increases the number of things that can go wrong. For convenient Context7 approval alone, a plain narrow `allow` may be enough.

## Limitations and error handling

The example uses conservative text matching for Bash and PowerShell, with limits that account for handoff to a Windows batch file. It does not understand full shell semantics. It can prompt for harmless text containing `npx` and miss a call hidden in another script. It is not a security boundary and does not protect against every workaround. The process tests check the decision for the input text; they do not run those commands. End-to-end execution on Windows remains unverified.

Hooks do not handle errors the same way in every client:

- Copilot: a non-zero exit code from the `preToolUse` process (other than a timeout) blocks the call; a timeout leaves the normal permission path. The `PreToolUse` event name and the `Bash` tool alias are supported in the compatibility format.
- Claude Code: exit code `2` blocks a supported event; other failures generally do not block unless a matching block-on-error mechanism is configured. Do not treat an arbitrary Node.js exception as a ban.
- For VS Code, check the docs for the harness you use. The shared Copilot runtime and the older Local are not the same execution mechanism.

The script returns a structured `allow` or `ask` for valid input. It reports invalid input with an exception, without pretending to succeed. It adds no block-on-failure configuration of its own. We deliberately do not present it as an administrative security policy.

Running without a user also changes the result: Copilot CLI autopilot and the cloud agent reject `ask` because they cannot show the prompt. Do not solve this with blanket `allow` rules. Plan an approved scope for automated work, or use an interactive session.

## How to verify the decision

1. Write down the expected behavior: auto-approval, prompt or ban.
2. Check whether native rules are enough. Do not copy another product's syntax.
3. If you need a hook, test matching and non-matching commands.
4. Check extra options, quoting, interpolation and chained commands.
5. Check that other tools are unaffected and that invalid input is handled.
6. Start a new session of the target client and check the actual approval prompt. A test of the hook process alone does not prove the client loaded it.

**Rule to remember: permissions first; a hook only when its extra logic solves a specific need. `ask` and `deny` are different decisions.**

## Sources

The Copilot hook contract and the distinction between VS Code harnesses were checked again on 2026-10-26; the PowerShell quoting rules were verified the same day. Other sources and the local Copilot CLI 1.0.103 help: 2026-10-25.

- [Copilot CLI: tool options and permissions](https://docs.github.com/en/copilot/reference/copilot-cli-reference/cli-command-reference) and the `copilot help permissions` and `copilot help config` commands.
- [Copilot: hook configuration, input, decisions and errors](https://docs.github.com/en/copilot/reference/hooks-reference).
- [VS Code: approvals and terminal auto-approval](https://code.visualstudio.com/docs/agents/run/approvals).
- [VS Code: hooks and the distinction between harnesses](https://code.visualstudio.com/docs/agent-customization/hooks).
- [VS Code Local: hook contract](https://code.visualstudio.com/docs/agents/reference/hooks-reference).
- [Claude Code: permissions and rule precedence](https://code.claude.com/docs/en/permissions).
- [Claude Code: hooks, JSON format and error handling](https://code.claude.com/docs/en/hooks).

- [Microsoft PowerShell: quoting rules and typographic quotes](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_quoting_rules?view=powershell-7.5).
