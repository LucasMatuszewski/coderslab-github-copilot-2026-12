# From review comments to a regression test

An optional exercise. You will use a local agent to verify comments from an automated review (e.g. PR-Agent, Codex in CI, Copilot or Codex Cloud) on a GitHub pull request or a GitLab merge request. The agent checks one comment against the code, settles it with a test and drafts a reply for you to approve. Review configuration in CI is described in [PR-Agent](../cicd-headless/PR-Agent-Qodo/README.md) and, for GitLab, in [PR-Agent and Codex CLI on your own GitLab](../cicd-headless/gitlab-review-jobs.md).

## What you need

- A PR or MR with at least one automated review comment. A small MR with a deliberate boundary bug works best, e.g. a function that should accept ports 1-65535 but rejects port 1 (`port <= 1` instead of `port <= 0`). If the model-powered jobs do not run, work on a shared PR/MR with bot comments saved earlier.
- A local clone of the application on the PR/MR branch, with the project's tests passing.
- The platform CLI: `gh` for GitHub or `glab` for GitLab, logged in with an account that has access to the project. Check syntax with `gh <command> --help` or `glab <command> --help`.
- The `respond-to-code-review` skill from the public [agent-toolbox](https://github.com/EdukeyTeam/agent-toolbox/tree/main/skills/respond-to-code-review), installed e.g. with `npx --yes skills@latest add EdukeyTeam/agent-toolbox --skill respond-to-code-review`.

Permissions: reading the discussion needs an API-read token (GitLab: `read_api`, GitHub: pull request read). Publishing a reply requires write access (GitLab: `api` and at least the Reporter role, GitHub: pull request write). Cloning over HTTPS needs repository read on the token. [GitLab permissions](https://docs.gitlab.com/user/permissions/#project-merge-requests) · [GitLab token scopes](https://docs.gitlab.com/user/profile/personal_access_tokens/#personal-access-token-scopes) · [GitHub token permissions](https://docs.github.com/en/rest/authentication/permissions-required-for-fine-grained-personal-access-tokens)

On Windows with the `elevated` sandbox, the agent will not read the `gh` or `glab` token from Credential Manager. Set the token in an environment variable before starting the agent, as in the [Windows instructions](../agent-configs/codex/WINDOWS-QUICKSTART.md#5-gh-and-glab-tokens-in-the-sandbox). On the course GitLab you can also open a [temporary glab session](../cicd-headless/glab-course-session.ps1) that does not change your company login.

## Steps

1. Open the PR/MR in the browser and read the bot comments. Establish the change's contract from the PR/MR description, e.g. which values must be accepted and which replaced with a default.
2. Fetch the branch into your local clone and run the agent in that clone. When the agent works in a different directory than the clone, add the clone as a working directory (in Codex: `--add-dir <path>`).
3. Ask the agent with the `respond-to-code-review` skill to fetch the discussions, diff and CI status via the platform CLI, verify one comment against the code, and show the evidence in a test. When two bots flag the same thing, check whether their agreement follows from the code.
4. After checking the proposal, let the agent add the test, run it on the PR/MR version (it should fail for the expected reason), then after a local fix (it should pass).
5. Ask for a short reply with the result. Read it and only then allow publishing it. On a shared MR you only comment; make your own commit and re-review in your own PR/MR.

### Prompt for verifying feedback

```text
Use $respond-to-code-review for this PR/MR:
<full pull request or merge request URL>

Fetch the discussions, diff and CI status with gh or glab. Point out where the
automated reviewers agree in their assessment of the changed function.
Check the contract from the PR/MR description and the code in my local clone.
Give the input, the expected result, the actual result and the minimal test
that settles the comment. Distinguish a test that ran from one that was only
proposed. Draft the reply. Wait for my acceptance before editing code or
publishing the reply.
```

## Useful commands

GitHub:

```bash
gh pr view <number> --comments
gh pr diff <number>
gh pr checks <number>
gh api repos/<owner>/<repo>/pulls/<number>/comments --paginate
```

GitLab:

```bash
glab mr view <number> --comments
glab mr diff <number>
glab api "projects/<group>%2F<project>/merge_requests/<number>/discussions" --paginate
```

To reply in a specific thread, give the agent the discussion ID from the `glab api` result. After you approve the text, the agent can use `glab mr note create` with the `--reply` option. [GitLab discussions API](https://docs.gitlab.com/api/discussions/#add-a-note-to-an-existing-merge-request-thread)

A one-off clone from GitLab where Git takes the token from `glab` for that command only, without changing the global Git configuration:

```bash
git -c credential.helper= -c "credential.helper=!glab auth git-credential" clone --branch <branch> https://<host>/<group>/<project>.git
```

## Variant: a colleague's review

Add a person from the next desk as a reviewer of your PR/MR (GitLab: at least the Reporter role in the project). Each of you reads the diff of the other person's change (`glab mr diff <number> -R <group>/<project>` or `gh pr diff <number> -R <owner>/<repo>`), leaves one comment, and the author answers it with the same prompt.

## When the exercise counts as done

- One reviewer comment is settled by a test: the result before the fix and after it.
- The reply distinguishes a test that ran from one that was only proposed, and does not claim anything passed that was never run.
- Nothing was published without your acceptance.
