# GitLab Self-Managed in ChatGPT and Codex

Optional material for teams with their own GitLab instance. Status checked on 2026-11-10 on a training GitLab Self-Managed 19.5 instance and a ChatGPT Business workspace. The ChatGPT interface changes often: check the button names and the results of steps 6-7 again before you rely on them.

If your admin has already made the GitLab Self-Managed plugin available, go straight to [signing in to your GitLab account](#5-sign-in-to-your-gitlab-account). Steps 1-4 are for people who set up the app for their GitLab instance. You need admin or owner rights in the ChatGPT workspace and permission to register OAuth applications in GitLab.

In our trial we confirmed reading projects in a regular ChatGPT chat. Repos from the Self-Managed instance also showed up in [Code Review settings](#6-gitlab-self-managed-in-code-review-settings). Posting a review in a merge request and selecting a repo in Codex Cloud environments did not work (steps 6 and 7).

- [OpenAI guide to setting up the GitLab Self-Managed template](https://help.openai.com/en/articles/20001487-setting-up-the-gitlab-self-managed-app-template-for-chatgpt-and-codex)
- [Setting up GitLab and project environments in Codex Cloud](https://learn.chatgpt.com/docs/third-party/gitlab)

## 1. Open the GitLab Self-Managed template

In the [ChatGPT admin console](https://admin.openai.com/), select the right workspace, go to **Plugins** and search for `GitLab` on the **Public** tab. Open **GitLab (Beta)**.

On the plugin card, in the **Apps** section, click **GitLab Self-Managed**, marked as **Template**. If your console sends you to the app directory, go to **Plugins → Manage legacy apps → Directory** and pick the same template.

## 2. Copy the redirect URL from ChatGPT

In the **New GitLab Self-Managed app** window, enter a name, for example `Company GitLab`, and a short description, for example `Read repositories, merge requests and pipelines on the company GitLab`. In the **GitLab instance** section, enter only the host name, for example `gitlab.example.com`, without `https://`, a port or a path.

Click the copy icon next to the **OAuth redirect URL** field. Use the exact URL from your own form. Keep the tab open. You fill in the client ID and client secret after you create the application in GitLab.

## 3. Create an OAuth application in GitLab

In a separate tab, open your GitLab. Select **Admin → Applications** for an application managed by the instance admin, or **Settings → Applications** in a group if you manage the application as the group owner.

Click **New application** and enter a name, for example `ChatGPT and Codex`. In the **Redirect URI** field, paste the URL you copied from ChatGPT. Leave **Confidential** on. In the verified setup, **Trusted** was off, so GitLab shows the user a consent screen. **Device authorization grant** stays off, because the connection uses a browser redirect. [GitLab OAuth docs](https://docs.gitlab.com/integration/oauth_provider/)

Select only the three scopes the template requires: `api`, `write_repository` and `openid`. `openid` is further down the scope list. Click **Save application**.

GitLab shows the **Application ID** and **Secret**. Copy each value with the icon next to its field. Keep the tab open until you paste both values into ChatGPT; do not save the secret in notes or in a repo.

## 4. Publish the app in the workspace

Go back to the ChatGPT form. Paste the **Application ID** into the **OAuth client ID** field and the **Secret** into the **OAuth client secret** field. Click **Create draft**.

If ChatGPT reports an error creating the app, open the **GitLab (Beta)** plugin card in a separate browser tab. In the **Apps** section, check whether a draft with the name you chose appeared. In our trial, the draft was created despite the error message. If it exists, open it and continue. Before retrying, check that the host, redirect URL and OAuth client details match. [Template troubleshooting](https://help.openai.com/articles/20001487#troubleshooting-gitlab-self-managed-app-setup)

Open the draft marked **Private**. Review the **Read tools** and **Write tools** lists, then click **Publish**. In the publish window, use **Configure tools** to choose the available tools and **Configure approvals** to set when ChatGPT should ask for approval. A sensible start: reads without asking, approval before every write.

After publishing, check that the app has the **Enabled** status and that the **URL** field points to your GitLab host's API. In the **Availability** section, **Available** lets members install the plugin themselves, and **Installed** installs it by default in the workspace. [Managing access to plugins](https://help.openai.com/en/articles/11509118-admin-controls-security-and-compliance-for-plugins-and-apps)

## 5. Sign in to your GitLab account

Once the admin makes the plugin available, you connect your own GitLab account without admin rights. Select the right workspace in ChatGPT and have your GitLab login details ready.

In your account settings, open **Settings → Plugins** and select the plugin under the name the admin gave it. With **Installed**, you find it in the list of installed plugins; with **Available**, you first install it through **Browse directory**. On the plugin card, choose **Connect**, and in the connection window continue to your GitLab. Each user connects their own account.

After the redirect, check the instance address and sign in. On the consent screen, check the application name, the active account and the access scope. If GitLab warns about admin permissions, choose **Cancel** and switch to a regular account before you try again. On the right account, click **Authorize**.

Back in ChatGPT, check that your account shows up in the **Connected accounts** section. To test reading data, open a new chat, type `@git` and select the plugin. Ask which projects it sees on this instance, or give it the URL of a test merge request and ask for its title.

## 6. GitLab Self-Managed in Code Review settings

Open **Settings → Code Review**. In the **Repositories** section, select the **GitLab** provider, then pick the Self-Managed connection from the **GitLab connection** list. In our trial, the repos from the instance showed up in the list. Click a repo to open its review settings. [Code Review settings for GitLab](https://chatgpt.com/settings/code-review?provider=gitlab)

In the repo settings, turn on **Automatic review**. Set **Review** to choose whose merge requests Codex should check, and **Trigger** to choose the event that starts a review. Set **Team PRs** or **All PRs** explicitly: in our trials, **Follow personal preferences** did not always give the expected result.

Posting a review on a merge request needs a service account with access to the project and a signed project or group webhook. OpenAI describes the service account setup in **Codex Cloud → Settings → Connectors**; the integration needs GitLab 19.0 or newer. After setup, the test is an `@codex review` comment in a test merge request. [Connector settings](https://chatgpt.com/codex/cloud/settings/connectors)

Trial result from 2026-11-10: the **Connectors** panel showed GitHub and GitLab.com connections, but no Self-Managed connection, so the service account could not be set up the documented way. The project had no webhook, and the `@codex review` comment got no response. Codex Cloud review posting on GitLab Self-Managed remains unconfirmed. All these features need OpenAI services to reach your instance over the internet. If your GitLab runs only on the company network, run the review in CI, as in [PR-Agent and Codex CLI on your own GitLab](gitlab-review-jobs.md).

## 7. GitLab repos in Codex Cloud

In the Codex Cloud environment wizard we checked, the **GitLab** option showed only repos from **GitLab.com**; repos from the Self-Managed instance could not be selected. We checked **Settings → Codex Cloud → Environments** (**Create environment** and **Manage connections** when editing an environment) and the older **Legacy Codex Cloud** view at its direct URL. [Environments docs](https://learn.chatgpt.com/docs/environments/cloud-environments) · [Legacy Codex Cloud](https://chatgpt.com/settings/cloud-environments)

To work with GitLab Self-Managed in the cloud, use the plugin in a regular ChatGPT chat as described in [step 5](#5-sign-in-to-your-gitlab-account).
