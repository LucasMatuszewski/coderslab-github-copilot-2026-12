// PreToolUse hook (Copilot in VS Code and CLI, Claude Code): stops an agent from adding a NuGet
// dependency on its own. The .NET twin of a Maven pom.xml dependency review.
// The tool call arrives as JSON on stdin; exit code 2 plus a "deny" decision blocks it.
// Cross-platform: needs only Node.js, which the course already requires.
let payload = '';
process.stdin.setEncoding('utf8');
process.stdin.on('data', chunk => { payload += chunk; });
process.stdin.on('end', () => {
  const touchesProject = /\.csproj\b|Directory\.Packages(\.[A-Za-z0-9_.-]+)?\.props/i.test(payload);
  const addsReference = /<PackageReference\b|<PackageVersion\b/i.test(payload);
  const dotnetAdd = /dotnet\s+(add\b[^"]*\bpackage|package\s+add)\b/i.test(payload);
  if ((touchesProject && addsReference) || dotnetAdd) {
    const reason = 'Blocked by nuget-guard hook: this call adds or changes a NuGet package. '
      + 'Ask the human first: name the package, version and why, and check it with '
      + '"dotnet list package --vulnerable" after approval.';
    process.stdout.write(JSON.stringify({ permissionDecision: 'deny', permissionDecisionReason: reason }) + '\n');
    process.stderr.write(reason + '\n');
    process.exit(2);
  }
  process.exit(0);
});
