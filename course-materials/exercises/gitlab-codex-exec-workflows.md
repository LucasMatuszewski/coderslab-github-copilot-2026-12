# Your own GitLab workflow with `codex exec`

Goal: everyone builds one custom CI job in which a Codex agent performs a repeatable team task: an MR summary, an AGENTS.md compliance check, test gap analysis, failed-build diagnosis, release notes or a nightly report. The job runs on the course GitLab runner, so your VM only executes light commands: file edits, `glab ci lint` and `git push`.

Prerequisite: your own project on GitLab with a green pipeline following the [Codex review example](../cicd-headless/gitlab-codex-review/.gitlab-ci.yml), i.e. the `ci/agent-review/` directory and the `GITLAB_TOKEN` variable in the project.

## Building blocks

- The `agent-ci:1` image with Codex CLI, `git`, `curl`, `jq` and `ripgrep`.
- [`ci/agent-review/codex_run.sh`](../cicd-headless/agent-review/codex_run.sh) runs `codex exec` with a prompt file and saves the final answer to a file. Model: Luna via OpenRouter; the trainer sets the `OPENROUTER_API_KEY` key for the whole instance.
- [`ci/agent-review/post_review_comment.sh`](../cicd-headless/agent-review/post_review_comment.sh) publishes a Markdown file as an MR comment. The comment header comes from the `AGENT` variable.
- Keep the prompt in a `ci/prompts/<name>.md` file, not in the YAML: it is easier to fix and review.

If your `ci/agent-review/` directory does not have `codex_run.sh` yet, copy it from the course repository (cloned next to yours as `..\kurs`), from your project's directory:

```powershell
Copy-Item ..\kurs\course-materials\cicd-headless\agent-review\codex_run.sh ci\agent-review\
```

The reference job (W1, MR summary):

```yaml
mr-summary:
  stage: review
  image: agent-ci:1
  needs: []
  rules:
    - if: $CI_PIPELINE_SOURCE == "merge_request_event"
  variables:
    GIT_DEPTH: "0"
    AGENT: "codex: MR summary"
    CODEX_SANDBOX: danger-full-access
  script:
    - git fetch origin "$CI_MERGE_REQUEST_TARGET_BRANCH_NAME"
    - bash ci/agent-review/codex_run.sh ci/prompts/mr-summary.md .agent/mr-summary.md
    - bash ci/agent-review/post_review_comment.sh .agent/mr-summary.md
  artifacts:
    when: always
    paths: [.agent/]
    expire_in: 3 days
```

`CODEX_SANDBOX: danger-full-access` is needed here because Codex's Linux sandbox cannot create namespaces inside a plain Docker container; the job container is the boundary. The prompt still forbids file changes, and the job pushes nothing.

## Pick one workflow

| No. | Workflow | When the job runs | Output |
|---|---|---|---|
| W1 | MR summary for the reviewer | every MR | comment: scope, files, risks, how to check |
| W2 | AGENTS.md compliance | every MR | comment: rule violations with the rule quoted and file:line |
| W3 | Test gaps | every MR | comment: changed classes without tests and proposed cases |
| W4 | Failed-build diagnosis | MR, only when the build fails | comment: the cause with a log quote and a minimal fix |
| W5 | Release notes | MR into `master` | comment or artifact: changes for users and for the team |
| W6 | Nightly report | schedule (`glab schedule`) | a GitLab issue with a list of TODOs, warnings and risks |

Example prompts for the `ci/prompts/` files:

- **W1:** `Read the changes: git diff origin/$CI_MERGE_REQUEST_TARGET_BRANCH_NAME...HEAD. Write a summary for the reviewer: the goal of the change, a file list with one sentence each, risks, how to check manually. Do not change any files. Maximum 25 lines.`
- **W2:** `Read AGENTS.md and the changes against the target branch. List only rule violations: quote the rule, file:line, and why. If there are no violations, write "No violations" and which rules you checked. Do not change files.`
- **W3:** `Find the production classes changed in this MR. For each, check whether a test exists in src/test/java and whether it covers the changed methods. List the gaps and 2-3 concrete test cases per gap. Do not write code and do not change files.`
- **W4:** `The build failed. Read build.log. Point to the first real cause with a quote from the log, the file and test, and a minimal fix. Do not propose disabling or weakening tests. Do not change files.`
- **W5:** `From the commits and the diff against the target branch, write release notes: user-visible changes, technical changes, migration risks. No marketing, only facts from the code.`
- **W6:** `Review the repository: TODOs and FIXMEs, Maven dependencies with versions, warnings in the configuration. Write a report of up to 30 lines with priorities. Do not change files.`

YAML differences from the reference:

- **W4:** in the `build` job, save the log and add it to the artifacts; the diagnosis job downloads the artifact and runs only on failure:

  ```yaml
  build:
    script:
      - chmod +x mvnw
      - ./mvnw -B -ntp clean package 2>&1 | tee build.log
    artifacts:
      when: always
      paths: [build.log]
      reports:
        junit: target/surefire-reports/TEST-*.xml
  ```

  ```yaml
  build-triage:
    stage: review
    image: agent-ci:1
    needs: [{job: build, artifacts: true}]
    rules:
      - if: $CI_PIPELINE_SOURCE == "merge_request_event"
        when: on_failure
  ```

  Test it with a deliberately failing test on a separate branch, then remove that test.
- **W5:** rule `- if: $CI_PIPELINE_SOURCE == "merge_request_event" && $CI_MERGE_REQUEST_TARGET_BRANCH_NAME == "master"`.
- **W6:** rule `- if: $CI_PIPELINE_SOURCE == "schedule"`. There is no merge request in a scheduled pipeline, so remove `git fetch origin "$CI_MERGE_REQUEST_TARGET_BRANCH_NAME"` and the MR comment step, and have the prompt analyze the current branch. Save the result as an issue (the `|` block, because GitLab rejects plain YAML text containing `: `):

  ```yaml
  script:
    - bash ci/agent-review/codex_run.sh ci/prompts/nightly.md .agent/nightly.md
    - |
      jq -n --arg t "Nightly report $(date +%F)" --rawfile d .agent/nightly.md '{title:$t, description:$d}' \
        | curl -fsS -X POST -H "PRIVATE-TOKEN: $GITLAB_TOKEN" -H "Content-Type: application/json" \
          --data @- "$CI_API_V4_URL/projects/$CI_PROJECT_ID/issues" > /dev/null
  ```

  Create and run the schedule right away, without waiting for the night:

  ```powershell
  glab schedule create --cron "0 6 * * 1-5" --cronTimeZone "Europe/Warsaw" --ref master --description "Nightly report"
  ```

  ```powershell
  glab schedule list
  ```

  ```powershell
  glab schedule run <ID>
  ```

## Let Codex build the job

On a branch off `master` (e.g. `git switch -c ci/w2-agents-check`), ask your local Codex:

```text
Use glab to work with GitLab; check syntax with `glab <command> --help`. Add a new job <name> to .gitlab-ci.yml following the pattern from course-materials/exercises/gitlab-codex-exec-workflows.md in the course repository (..\kurs). Save the prompt in ci/prompts/<name>.md. The job must use the agent-ci:1 image, run bash ci/agent-review/codex_run.sh and publish the result through post_review_comment.sh. Do not change the existing jobs beyond what the chosen workflow requires. Finally run glab ci lint, show the diff and do not push without my approval.
```

After you accept the diff:

```powershell
git add .gitlab-ci.yml ci
git commit -m "CI: custom agent job"
git push -u origin HEAD
```

```powershell
glab mr create --fill --target-branch master --yes
```

```powershell
glab ci status --live
```

```powershell
glab mr view --comments
```

## When the job is done

- The job actually ran in the MR pipeline. `glab ci lint` helps catch syntax errors, but is not a pass condition: it does not prove execution, and in a 20.11.2026 attempt it checked the default branch context and falsely reported an error for `include: local` that was not there yet.
- The agent's result is in the MR, in an issue or in the `.agent/` artifact, not only in the log.
- You checked at least one of the agent's claims against the code or the log, and you know whether it was right.
- The job does not print secrets to the log, does not change files and does not push.
- You know what the run cost: model, job time, output size. A report in the MR is not consent to merge.

Extensions: a second workflow from the table; the result as JSON via `codex exec --output-schema`; the same prompt on a different model (`MODEL` in the job variables) and a quality comparison.
