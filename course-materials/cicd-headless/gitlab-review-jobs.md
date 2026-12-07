# PR-Agent and Codex CLI on your own GitLab

Optional material for teams on GitLab. You run two review jobs for the same merge request. Both use OpenRouter and post their result in the MR discussion. The [shared YAML file with both jobs](gitlab-review-jobs.yml) passed a trial on GitLab Self-Managed 19.5.3 with a Docker runner (2026-11-10). The template starts with manually triggered jobs in a private test project.

[gitlab-codex-review/.gitlab-ci.yml](gitlab-codex-review/.gitlab-ci.yml) shows a full pipeline with a build and automatic Codex review on every MR. PR-Agent alone for other platforms: [PR-Agent-Qodo](PR-Agent-Qodo/README.md).

## 1. Add the files to your project

- Copy [gitlab-review-jobs.yml](gitlab-review-jobs.yml) as `ci/gitlab-review-jobs.yml`.
- Copy the [agent-review](agent-review/) directory as `ci/agent-review/`. It contains the Dockerfile, the review prompt and the scripts that run Codex and post the comment.
- In your main `.gitlab-ci.yml`, add the entry below to the `include` list and add a `review` stage to the existing `stages` list. If you use the default stage list, write `stages: [build, test, deploy, review]`. If you already have jobs with the same names, replace them or rename the jobs in your copy of the template.

```yaml
include:
  - local: /ci/gitlab-review-jobs.yml
```

In the main file, make sure `workflow: rules` allows merge request pipelines. If you already have your own rules, keep them and add the MR rule before any rule that would reject it. You can use the variant below in a test project that has no `workflow` yet.

```yaml
workflow:
  rules:
    - if: '$CI_PIPELINE_SOURCE == "merge_request_event"'
    - if: '$CI_COMMIT_BRANCH && $CI_OPEN_MERGE_REQUESTS && $CI_PIPELINE_SOURCE == "push"'
      when: never
    - if: '$CI_COMMIT_BRANCH || $CI_COMMIT_TAG'
```

[Merge request pipelines in GitLab](https://docs.gitlab.com/ci/pipelines/merge_request_pipelines/)

Both jobs have `needs: []`, so they start right away without waiting for the build and tests. Without it, a job in the `review` stage does not run when the build is red, and that is exactly when a review is often most useful (lesson from 2026-11-20).

## 2. Build the Codex CLI image

From the project root, run the commands below after you log in to your registry. Replace the sample image address.

```bash
docker build -t registry.example.com/team/project/agent-ci:1 ci/agent-review
docker push registry.example.com/team/project/agent-ci:1
```

The Docker runner must be able to pull this image and the PR-Agent image named in the YAML. The jobs also need HTTPS access to GitLab and OpenRouter. If your runner uses tags, add the right `tags` to both jobs.

## 3. Set the project variables

In **Settings → CI/CD → Variables**, add the entries below. For the four credentials, choose `Masked and hidden` and turn off variable expansion. Make sure the variables are available in the MR pipeline you pilot on.

| Name | Value |
|---|---|
| `REVIEW_API_KEY` | OpenRouter API key used by PR-Agent |
| `OPENROUTER_API_KEY` | OpenRouter API key used by Codex CLI |
| `GITLAB__PERSONAL_ACCESS_TOKEN` | GitLab bot token that PR-Agent uses to read the MR and post the comment |
| `GITLAB_TOKEN` | GitLab bot token for posting the Codex CLI comment |
| `CODEX_REVIEW_IMAGE` | Full image address from the previous step, for example `registry.example.com/team/project/agent-ci:1`. This is a regular CI variable. |

If both jobs should use the same OpenRouter key, enter it under both names. Use a key with a spending limit. Create the bot token in **Settings → Access tokens** as a project access token with the `api` scope, the Developer role and an expiry date. In a test project you can use the same project token for both jobs. If your instance requires a service account, use its token with the right permissions in the project. [CI/CD variables](https://docs.gitlab.com/ci/variables/) · [Project access tokens](https://docs.gitlab.com/user/project/settings/project_access_tokens/)

## 4. Run both reviews

1. Commit the configuration to the project's target branch. Open a small MR from another branch in the same project.
2. In the merge request pipeline, manually run `pr-agent-review` and `codex-review` for the same commit.
3. Check each job's log and its comment in the MR discussion.

The setup works when both jobs succeeded, the MR has two comments and the logs are readable. The jobs have `allow_failure`, so a green pipeline alone does not confirm that the comment was posted.

Pilot scenario: in the test MR, add a function that should accept values from a closed range, for example port 1-65535, and deliberately reject a boundary value (`port <= 1` instead of `port <= 0`). After the first review, add a boundary value test and fix the condition. Rerun both reviews on the new commit and check whether the comments reflect the fix. The exercise [from review comments to a regression test](../exercises/review-comments-to-regression-test.md) walks through verifying the comments step by step.

## 5. Pitfalls from the live run

- **`glab ci lint` does not test this configuration.** In our run (2026-11-20), lint checked the file in the context of the default branch and reported an error for `include: local`, which did not exist there yet, although the file existed on the MR branch. The proof that it works is an MR pipeline that shows both jobs.
- **Push-to-create makes a private project.** If `glab repo create` fails and you push a branch to a path that does not exist, GitLab can create the project in your personal namespace, private by default. Other participants will not see it until you change the visibility or add them as members. [Creating a project with git push](https://docs.gitlab.com/topics/git/project/)
- **Shallow clone.** Before you push a clone made with `--depth` to a new server, run `git fetch --unshallow`; the server may reject a shallow history.
- **Model provider balance.** OpenRouter returns HTTP 402 when the balance is negative, BYOK included. Check the balance before a demo.

## 6. Before rolling out to a company project: a separate posting job

The template contains `CODEX_SANDBOX: danger-full-access` from the training runner. Use it only in an isolated pilot on trusted code. On a runner that supports the Codex sandbox, set `read-only`.

In the variant shown, the agent runs in a job that has both the model key and `GITLAB_TOKEN`. A prompt injection in the diff or in MR files can push the agent to use or leak the token. Recommended layout: the agent job only saves the report as an artifact, and a separate job, the only one that gets `GITLAB_TOKEN`, posts the comment. In GitLab, project variables are available to all jobs by default; limit `GITLAB_TOKEN` to one job with the variable's environment scope. Check whether your GitLab version and plan let you set a variable's environment scope. [Limiting variable scope](https://docs.gitlab.com/ci/environments/#limit-the-environment-scope-of-a-cicd-variable)

A sketch to try in a test project (not tested live). Set the environment scope of the `GITLAB_TOKEN` variable to `review-comment`, remove the `post_review_comment.sh` step from `codex-review` and add this job:

```yaml
codex-review-comment:
  stage: review
  image: "$CODEX_REVIEW_IMAGE"
  needs: [codex-review]
  environment:
    name: review-comment
    action: prepare
  before_script: []
  cache: []
  allow_failure: true
  rules:
    - if: '$CI_PIPELINE_SOURCE == "merge_request_event" && $CI_MERGE_REQUEST_SOURCE_PROJECT_ID == $CI_PROJECT_ID'
    - when: never
  script:
    - bash ci/agent-review/post_review_comment.sh .agent-review/review.md
```

The posting job does not run a model; it only sends the finished report. The report content still comes from the agent, so treat the comment as untrusted text. Also restrict the agent job's outbound traffic to GitLab and the model provider, if the runner allows it.
