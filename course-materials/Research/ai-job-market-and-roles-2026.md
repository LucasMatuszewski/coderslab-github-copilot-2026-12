# AI Job Market, Emerging Roles, and Case Studies (2026)

Data on the job market, skills, and emerging roles when working with AI agents, two large-scale case studies, and November 2026 research on the pace of AI progress. Separate study findings, author commentary, and forecasts; do not promise universal productivity gains.

Full report with data and links: [AI, the Future of Work, and the New Specialist Profile](ai_future_of_work_t_m_comb_shaped_report_2026.md).

## 2026 Job Market by the Numbers

- PwC AI Jobs Barometer (over 1 billion job postings): postings requiring AI skills grew **69%**, while the overall market grew only 9%; the wage premium for AI skills reaches **62%**.
- Roles "professionalised by AI" grow about **2x faster** than roles "democratised by AI": AI either elevates people (judgment, creativity, outcome ownership) or lowers the barrier to entry into a specialization.

Source: report "AI, the Future of Work, and the New Specialist Profile" (2026).

## Juniors and Skills Through 2030

- Junior roles most exposed to AI are **7x more likely** to list senior-level skills; their count grew 35% since 2019, while other entry-level roles fell 10%.
- WEF: nearly **40% of skills** will change by 2030. Harvard and P&G: one person with AI performs like a two-person team and breaks down specialization silos.

Source: report "AI, the Future of Work, and the New Specialist Profile" (2026).

## From T-Shaped Specialist to Integrative Generalist

- **43.5%** of occupation-specific work messages involved work from another occupation - specialization boundaries are blurring (OpenAI Economic Research, over 800,000 messages).
- PwC: "AI can enable specialists to do so much they become generalists" - driving the "rise of the generalist".
- Highest-value skills: judgment, prioritization, decision-making, integration, and outcome ownership.
- **Integrative generalist**: broad context + several real competencies + AI leverage + judgment + outcome ownership.

A T-shaped specialist has one deep domain and a thin bar of broad skills; working with agents pushes profiles toward M-shaped and comb-shaped: multiple deep pillars tied together with AI.

## New Roles: Orchestrator, Infrastructure Builder, Domain Expert

- **Agent Orchestrator (Agent Boss)** - defines the goal, breaks the problem into tasks, delegates to agents, reviews their work, and owns the outcome; writes less code and more context (`AGENTS.md`, PRD, rules). The new tech lead.
- **AI Infrastructure Builder** - CI/CD, MCP servers, sandboxes, observability, and cost controls: the environment where agents can work safely.
- **Domain Expert as Builder** - describes the needed functionality in natural language and gets working software without writing a line of code.

**Agent Boss loop (Microsoft):** define goal -> break down problem -> delegate to agents -> review -> integrate -> decide -> own the outcome.

## AI at Scale: Solo Developer

[Peter Steinberger: 221 public repositories](https://github.com/steipete)

- Creator of [OpenClaw](https://github.com/openclaw/openclaw); [joined OpenAI](https://steipete.me/posts/2026/openclaw) to build autonomous agents.
- [**50+ Codex agents in parallel**](https://x.com/steipete/status/2025591780595429385): each analyzes a PR and returns JSON; one session merges the reports, detects duplicates, and triages issues.
- Record: about **6,700 GitHub activities in a single day, May 9, 2026**. GitHub activities include commits, PRs, and other actions; exact count and GraphQL query: [steipete-github-activity-2026-05-09.json](steipete-github-activity-2026-05-09.json).

## AI at Scale: Enterprise

[Microsoft: Galen Hunt, CoreAI](https://www.linkedin.com/posts/galenh_principal-software-engineer-coreai-microsoft-activity-7407863239289729024-WTzf)

- Hunt's original goal: **eliminate all C/C++ at Microsoft by 2030**, rewriting the largest codebases into Rust.
- North Star: **1 engineer, 1 month, 1M lines of code**.
- **AI + algorithms**: a scalable code graph guides agents performing massive migrations (open-source equivalents: [codebase-memory-mcp](https://github.com/DeusData/codebase-memory-mcp), [Graphify](https://github.com/Graphify-Labs/graphify)).

Hunt later clarified: he is researching language migration and is not announcing an AI rewrite of Windows. More: [code graphs and algorithmic migrations](code-mode-and-algorithmic-code-migration-2026-10-13.md#microsoft-research-ambition).

## 2026 Research: AI Accelerates AI R&D

[![METR chart: Anthropic model capabilities from 2024 to 2026, trend accelerates 1.9x after October 2025](images/metr-2026-11-anthropic-aeci-acceleration.png)](https://metr.org/blog/2026-11-05-anthropic-ai-rd-acceleration-assessment/#executive-summary)

METR, November 5, 2026: Anthropic model capabilities are growing 1.9x faster than before October 2025.

[![OpenAI chart: base model log-perplexity from GPT-3.5 to GPT-6.2 Astra and an internal model, with capability thresholds](images/openai-2026-11-base-model-log-perplexity.jpg)](https://openai.com/index/perplexity-and-intelligence/)

OpenAI, November 22, 2026: base model log-perplexity and capability thresholds.

- **METR:** about 80% of this acceleration comes from AI-assisted research. Anthropic kept part of the data confidential.
- **OpenAI:** the lower the log-perplexity, the better the model predicts the next token. Successive thresholds include "useful coder", "cybersecurity expert", and a solved Millennium Prize Problem.
- **Riemann Hypothesis:** [Levent Alpöge's proof with Claude](https://alpo.ge/remark.pdf), [verified in Lean](https://leanprover-community.github.io/blog/posts/riemann-hypothesis/) on November 21, 2026. Superhuman performance in a narrow domain is still not AGI.
