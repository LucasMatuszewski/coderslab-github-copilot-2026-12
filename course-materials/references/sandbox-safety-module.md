> **Windows Codex course update (5.11.2026):** participants use the tested project profile `course-tools` with sandbox and on-request approvals. It does not OS-deny reads of .env/secrets; do not keep secrets in the exercise workspace. `course-workspace` is the strict profile that denies reads of named .env/secrets files, and `course-review` the read-only one. Read the [step-by-step Windows procedure](../agent-configs/codex/WINDOWS-QUICKSTART.md) and the [evidence report](../Research/codex-windows-sandbox-compatibility-2026-11-05.md) before teaching the Windows executor behavior.

# Sandbox Safety Mini-Module

## Module goal (10-25 min)
Give participants a simple, practical model of security when working with agents:
1. sandbox vs no sandbox,
2. why **WSL ≠ isolation**,
3. how agent behavior differs in bash vs PowerShell,
4. safe defaults for daily work.

---

## 1) Sandbox vs no-sandbox — a quick comparison

### Sandbox (the recommended start)
- The agent runs in a restricted environment (access control for system/files/network).
- Easier to contain the "blast radius" of a wrong command.
- The better mode for learning, experiments and working on uncertain code.

### No-sandbox (only deliberately)
- The agent can touch more of the host's resources.
- It "works" faster, but the risk of irreversible changes grows.
- Requires mature guardrails (approvals, branch policy, backup, review discipline).

### What to tell the group
> "A sandbox is not about slowing down. It is about keeping mistakes small and reversible."

---

## 2) WSL != isolation

WSL is a Linux **runtime environment** on Windows, not a full security boundary.

- WSL improves CLI tool compatibility and developer UX.
- The mere fact "I work in WSL" does not automatically mean isolation from the host.
- Isolation comes only from a concrete sandbox/policy/permission model.

### What to tell the group
> "WSL helps tools run, but it is not an automatic vault. The restrictions and approvals are the vault."

---

## 3) bash vs PowerShell — what practically changes for agents

## Bash
- Often better documented paths for open-source tools and dev scripts.
- More consistent behavior of many examples from AI/CLI tool documentation.
- Requires care with quoting and shell operators.

## PowerShell
- Very good in the Windows/.NET ecosystem and administrative automation.
- Different syntax, quoting and pipelines than bash (a common stumbling block when copying commands 1:1).
- The agent needs explicit context that commands are to be generated for PowerShell.

### Trainer conclusion
- There is no "one true shell".
- In the course we keep one dominant demo track (bash/Claude Code-first), but we clearly show how to port it to PowerShell without blind copy-paste.

---

## 4) Safe defaults — a team's starting checklist

1. **A dedicated repo/branch for the exercise** (no work on a production main).
2. **Sandbox ON** as the default starting mode.
3. **Approvals ON** for potentially risky actions.
4. **Small tasks** (one goal, a small diff, a short feedback loop).
5. **Review of every diff** before the next step.
6. **Targeted test/lint** after a change (not everything at once).
7. **Commit after a small step** with a clear description of the decision.
8. **Zero secrets in prompts** and outputs.

### Minimal chat-paste
```text
A safe start with an agent:
- we work on a dedicated branch,
- sandbox + approvals are on by default,
- we split tasks into small steps,
- we read every diff before testing/committing,
- AI drafts, the human decides.
```

---

## 5) Typical antipatterns (for a quick warning)
- "I have WSL, so I am safe."
- "The agent did it quickly, so merge without reading the diff."
- "I throw in a big prompt and hope it somehow works out."
- "Convenience first, security later."

---

## 6) How it connects to the rest of the course
- Start of work: setting up safe habits.
- Implementation and debugging: keeping the guardrails.
- Verification: quality/security review closes the process.
