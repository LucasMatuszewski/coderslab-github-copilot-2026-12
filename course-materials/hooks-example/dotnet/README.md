# .NET hook example: NuGet guard

`nuget-guard.mjs` is a `PreToolUse` hook that stops an agent from adding a NuGet package on its own: a `<PackageReference>` or `<PackageVersion>` written into a `.csproj` or a `Directory.Packages*.props` file, or a `dotnet add ... package` or `dotnet package add` command. The agent gets a "deny" with the reason and has to ask you first. It is the .NET twin of a Maven `pom.xml` dependency review. It needs only Node.js.

- **This repository:** `.claude/settings.json` runs it for Claude Code, and VS Code Copilot reads hooks from that file too.
- **Your own repository with Copilot only:** copy `nuget-guard.mjs` and `copilot-nuget-guard.json` to `.github/hooks/`. Copilot CLI, the cloud agent and VS Code load hooks from there.

Test it without an agent (exit code 2 means blocked, 0 means allowed):

```bash
echo '{"tool_input":{"file_path":"src/Web/Web.csproj","new_string":"<PackageReference Include=\"Foo\" Version=\"1.0\" />"}}' | node nuget-guard.mjs; echo $?
```

A hook is a guard rail, not a security boundary: an agent can still find another way to change a file. Keep the human review of dependencies in the pull request. See [../README.md](../README.md) for the hook formats of each tool.

**Where it runs:** hooks load from the workspace you open. With only `app/` open in VS Code, the root `.claude/settings.json` is not loaded; for a demo, open the repository root, or copy the two files into `app/.github/hooks/`.
