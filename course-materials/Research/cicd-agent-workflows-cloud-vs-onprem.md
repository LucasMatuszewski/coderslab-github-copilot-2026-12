# CI/CD Agent Workflows: Cloud vs On-Prem

Status: draft for trainer use (Phase G1)  
Last updated: 2026-03-15

## Purpose of This Note
This document gives the trainer realistic, bank-credible examples of integrating AI agents into CI/CD:
- a **cloud-first** setup (GitHub Actions),
- an **on-prem / enterprise** setup (Jenkins + GitHub Enterprise + local models),
- patterns with security gates and human approvals.

> Trainer note: the goal is not to teach DevOps from scratch, but to show integration patterns and trade-offs (speed vs control).

---

## 1) Architecture Comparison (Summary)

## A. Cloud-first (GitHub.com + GitHub Actions + CLI agent)
**Best fit:** teams allowed to use cloud services and send data outside on-prem.  
**Pros:** fast setup, easy autoscaling runner model, smooth onboarding.  
**Risks:** data policies, secrets handling, dependency on external services.

Flow:
1. A PR or push triggers the workflow.
2. A job runs a CLI agent (e.g., Codex CLI / Claude Code CLI) to analyze the diff, generate a test plan, or propose an auto-fix.
3. Output goes to:
   - a PR comment,
   - a build artifact (JSON/MD report),
   - optionally a commit to a working branch.
4. The deployment gate requires approval (required reviewer / environment protection).

## B. On-prem (GitHub Enterprise Server + Jenkins + local model endpoint)
**Best fit:** banking and regulated environments with strict data residency and audit requirements.  
**Pros:** full control over network, secrets, model, and log retention.  
**Risks:** higher maintenance cost, slower tooling evolution, requires strong pipeline standards.

Flow:
1. A PR or push in GHES triggers a Jenkins webhook/build.
2. Jenkins runs a CLI agent or local script calling a local model endpoint (for example, an internal gateway).
3. Output is saved as an artifact and posted as a PR comment (via GHES API or plugin).
4. Before merge/deploy, the pipeline pauses on `input` (manual approval) or a dedicated quality/security gate.

---

## 2) Example 1 - GitHub Actions + Codex/Claude CLI (Cloud)

Below is a minimal, realistic sketch. It uses a safe recommendation mode rather than full auto-merge.

```yaml
name: ai-pr-review

on:
  pull_request:
    types: [opened, synchronize, reopened]

jobs:
  ai-review:
    runs-on: ubuntu-latest
    permissions:
      contents: read
      pull-requests: write
      id-token: write   # if using OIDC for cloud auth
    steps:
      - uses: actions/checkout@v4

      - name: Setup Node
        uses: actions/setup-node@v4
        with:
          node-version: '20'

      - name: Install CLI tools
        run: |
          npm i -g @openai/codex
          # or install another CLI agent per company policy

      - name: Generate AI review report
        env:
          OPENAI_API_KEY: ${{ secrets.OPENAI_API_KEY }}
        run: |
          codex exec "Review current PR diff for: security, tests missing, rollback risk. Return JSON." \
            > ai-review.json

      - name: Upload report
        uses: actions/upload-artifact@v4
        with:
          name: ai-review
          path: ai-review.json
```

### What Makes This Enterprise-Safe
- The agent produces a **report/recommendation**, not an unconditional deploy.
- Secrets stay in `secrets`, and cloud access can use **OIDC** (short-lived tokens instead of static keys).
- You can enforce deployment approvals via **GitHub Environments required reviewers**.

---

## 3) Example 2 - Jenkins + GHES + Local Model (On-Prem)

Simplified, realistic version for a banking environment.

```groovy
pipeline {
  agent { label 'linux-onprem' }

  options {
    timestamps()
    disableConcurrentBuilds()
  }

  stages {
    stage('Checkout') {
      steps {
        checkout scm
      }
    }

    stage('AI Analysis (local endpoint)') {
      steps {
        withCredentials([string(credentialsId: 'llm_api_token', variable: 'LLM_TOKEN')]) {
          sh '''
            set +x
            ./scripts/ai-review.sh \
              --model-endpoint https://llm-gateway.internal \
              --token "$LLM_TOKEN" \
              --diff "$(git diff origin/main...HEAD)" \
              --out ai-review.json
          '''
        }
        archiveArtifacts artifacts: 'ai-review.json', fingerprint: true
      }
    }

    stage('Quality & Security Gates') {
      steps {
        sh './mvnw -q -DskipTests=false test'
        sh './mvnw -q spotbugs:check'
      }
    }

    stage('Manual Approval') {
      steps {
        input message: 'Approve deploy after the AI report and gates?', ok: 'Yes, deploy'
      }
    }

    stage('Deploy') {
      steps {
        sh './scripts/deploy.sh'
      }
    }
  }
}
```

### What Makes This Enterprise-Safe
- The model endpoint stays **inside the internal network** (on-prem / private).
- Secrets pass through `withCredentials` (masked in logs).
- There is a hard **manual gate** (`input`) before deploy.
- AI acts as a quality/risk advisor, not an autonomous deployer.

---

## 4) Security and Approvals - Enterprise Baseline

Minimum set of principles to cover in the course:

1. **Separation of duties**
   - The agent analyzes and proposes.
   - A human approves production changes.

2. **Least privilege**
   - Give the workflow minimal `permissions`.
   - Use short-lived tokens (OIDC) instead of static keys wherever possible.

3. **Policy-as-code + gates**
   - Run tests, SAST/SCA, and quality gates before approval.
   - Deploy only after all checks pass.

4. **Audit trail**
   - Store the agent report as an artifact (JSON/MD).
   - Record metadata: commit SHA, who approved, when, and why.

5. **Fail-safe mode**
   - If the agent is uncertain, lacks data, or times out -> the pipeline falls back to manual handling with no automatic action.

---

## 5) Cloud vs On-Prem - Short Trainer Talking Point

"In the cloud we show maximum capability and iteration speed.  
On-prem we show how to keep the same decision process under tighter control: local model, local secrets, stricter gates, and full auditability.  
These are not two different worlds - it is the same workflow with a different trust boundary."

---

## 6) What **Not** to Promise Participants

- "AI will maintain quality on its own" - no, quality still requires gates and team ownership.
- "On-prem is always cheaper" - not always; it depends on platform maintenance cost and team skills.
- "Cloud is always non-compliant" - not always; it depends on data classification and company policy.

---

## 7) Sources (Further Reading)

### GitHub Actions / GitHub Enterprise
- GitHub Actions - self-hosted runners:  
  https://docs.github.com/actions/hosting-your-own-runners
- GitHub Actions - self-hosted runners reference:  
  https://docs.github.com/en/actions/reference/runners/self-hosted-runners
- GitHub Actions - environments and required reviewers:  
  https://docs.github.com/actions/deployment/targeting-different-environments/using-environments-for-deployment
- GitHub Actions - OIDC in deployments:  
  https://docs.github.com/actions/deployment/security-hardening-your-deployments/configuring-openid-connect-in-cloud-providers
- GitHub Actions - artifact attestations:  
  https://docs.github.com/actions/security-for-github-actions/using-artifact-attestations/using-artifact-attestations-to-establish-provenance-for-builds
- GitHub Enterprise Server - self-hosted runners (enterprise):  
  https://docs.github.com/en/enterprise-server@3.14/admin/managing-github-actions-for-your-enterprise/getting-started-with-github-actions-for-your-enterprise/getting-started-with-self-hosted-runners-for-your-enterprise

### Jenkins
- Jenkins Pipeline: Input Step (`input`):  
  https://www.jenkins.io/doc/pipeline/steps/pipeline-input-step/
- Jenkins Credentials Binding (`withCredentials`):  
  https://www.jenkins.io/doc/pipeline/steps/credentials-binding/
- Jenkins Shared Libraries:  
  https://www.jenkins.io/doc/book/pipeline/shared-libraries/

### Agent Integrations (Supporting Material)
- OpenAI Codex - GitHub integration docs:  
  https://developers.openai.com/codex/integrations/github/
- Claude Code - product/docs hub:  
  https://claude.com/product/claude-code

---

## 8) How to Use This in the Course (Day 4 / Day 5)

- Day 4: show 1 architecture slide, 1 short YAML snippet, and 1 short Jenkinsfile snippet.
- Day 5: during wrap-up, build a "what to roll out on Monday" checklist:
  1. one read-only AI-review pipeline,
  2. one manual approval gate,
  3. one audit artifact per build,
  4. only then experiment with auto-fix on a working branch.

## 9) Short Trainer Script (G2) - "Cloud Max" vs "On-Prem Adaptation"

### 9.1 What I Say (90-120 seconds)
"First I will show the cloud-max setup, because it shows the full potential fastest: quick setup, smooth integrations, and short feedback loops.
Then we map that exact same workflow to on-prem: instead of cloud services we use a local model endpoint, and instead of default integrations we put deliberate gates and auditing in place.
It is not a change in philosophy, just a change in trust boundary."

### 9.2 What I Paste in Chat (Ultra-Short Version)
```text
Cloud demo (max capability):
- PR -> AI review -> tests -> approval -> merge/deploy

On-prem adaptation:
- same flow,
- model and secrets inside the internal network,
- stricter approvals and audit trail.
```

### 9.3 What I Show on the Slide (No Infra Deep Dive)
- **Cloud-max (demo):** GitHub Actions + CLI agent + report artifact + required reviewer.
- **On-prem (adaptation):** Jenkins/GHES + local model endpoint + `withCredentials` + manual gate.
- **Shared core:** prompt -> diff -> test -> review -> approval.

### 9.4 What I Keep Out of Scope in Class (Scope Guard)
- No deep dive into runner hardening, network segmentation, or full IAM architecture.
- No "which model is faster" benchmarks.
- No promises of full autonomy without a human in the loop.
