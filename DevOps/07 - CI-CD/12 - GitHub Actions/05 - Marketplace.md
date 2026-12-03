# Marketplace

*CI/CD › GitHub Actions*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-marketplace

Manav was the second DevOps hire at a logistics startup in Chennai that ran same day delivery for about 1,200 small businesses. The company had 30 repositories on GitHub, and Manav's rule for a new pipeline was simple: search the GitHub Marketplace, pick the first action that looked right, copy the snippet, ship it. It saved hours every week.

In mid March 2025, the news broke that `tj-actions/changed-files`, a popular action used in more than 23,000 repositories, had been compromised. An attacker had moved its version tags to a malicious commit that printed CI secrets into build logs. Nine of Manav's repositories used it with a tag like `@v45`. The repositories were private, so the logs were not public, but nobody could prove a secret had not leaked. Manav spent six hours rotating 18 secrets, including two long lived AWS access keys with admin rights.

While cleaning up, Manav found something worse: a deploy action with 14 stars, last updated in 2021, holding those same AWS keys. Nobody had ever read its code. The Marketplace was not the problem. Using it without any checks was. This lesson covers how Manav fixed that.

![Map of this topic. A black header node reads Marketplace and points to six parts. What the Marketplace is, a catalogue of public actions. Judging an action before you trust it. When tags betray you, the tj-actions incident. Pinning and updates, full SHA plus Dependabot. Organisation policy, allow lists and least privilege. Publishing your own, and interview questions.](../images/ci-cd-marketplace/1796025448695-520458253.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the GitHub Marketplace Is

> 💡 **In one line**
> 
> The GitHub Marketplace is GitHub's public catalogue of actions and apps, where anyone can list an action from a public repository so that other workflows can find it and call it with uses.

Open `github.com/marketplace` and filter by *Actions*. Each listing links to a normal public repository with an `action.yml` at its root. There is no separate package or upload: the Marketplace is a storefront on top of GitHub repositories, and `uses: owner/repo@ref` pulls the code straight from that repository.

Two things follow from that. First, you can use an action from any public repository even if it is not listed in the Marketplace. Second, a listing is not a security review. GitHub checks basic listing rules, not every line of every action. Some publishers carry a **verified creator** badge, which means GitHub has verified the publishing organisation, not that the code is audited.

---

## 2. Judging an Action Before You Use It

![Flow in two rows. Top row: search the Marketplace listing. Check the publisher: owner, badge and activity. Read the source, action.yml and code, highlighted in yellow. Bottom row: pin a full commit SHA, not a moving tag, highlighted in yellow. Dependabot sends reviewed updates. The final black node is an allow list that organisation policy enforces.](../images/ci-cd-marketplace/1796025449404-211932678.png)

*Five minutes of checking before the first use saves hours of incident work later.*

| Signal | Where to look | Red flag |
|---|---|---|
| Who publishes it | Owner name, verified badge | A personal account wrapping a vendor's tool |
| Is it maintained | Releases and recent commits | No release in two or more years |
| What it runs | action.yml runs section and source | Downloads and executes a remote script |
| What it needs | Inputs and the README | Asks for long lived cloud keys or admin tokens |
| How people use it | Issues, stars, forks | Open security issues with no reply |
| How big it is | Number of dependencies | A huge bundle for a tiny job |

When the vendor publishes its own action, prefer it. For example use `aws-actions/configure-aws-credentials` for AWS, `azure/login` for Azure and `google-github-actions/auth` for Google Cloud, instead of a community wrapper. If a task is just two shell commands, a `run` step is often safer than any action at all.

---

## 3. Actions You Will See Everywhere

| Action | What it does |
|---|---|
| actions/checkout | Clones your repository into the runner |
| actions/setup-node, setup-python, setup-java | Installs a language version, with optional dependency caching |
| actions/cache | Saves and restores folders such as ~/.m2 or ~/.gradle |
| actions/upload-artifact, download-artifact | Passes files between jobs and keeps build outputs |
| docker/login-action, docker/build-push-action | Logs in to a registry and builds and pushes images with Buildx |
| aws-actions/configure-aws-credentials | Gets short lived AWS credentials, ideally through OIDC |
| hashicorp/setup-terraform | Installs a chosen Terraform version |

---

## 4. When Tags Betray You

A Git tag such as `v45` is just a pointer, and anyone with push access to the repository can move it. That is how the tj-actions attack worked: every workflow that said `@v45` silently ran new code on its next run. Workflows pinned to a full commit SHA kept running the old, safe commit, because a commit SHA cannot be changed to point at different content.

![Comparison flow. A black node at the top says a popular action repository is compromised and the attacker can push tags. Two yellow branches follow. Left branch: the workflow uses a tag, owner/action@v45. The tag is moved to a malicious commit. The next run leaks secrets into the build log, shown in grey. Right branch: the workflow uses a full SHA, owner/action@a1b2c3. The commit cannot change, so it is the same code as yesterday. The final black node says the next run is safe and you update only after review.](../images/ci-cd-marketplace/1796025450149-376946189.png)

*A tag can be moved under you. A full commit SHA cannot.*

> **Note**
> 
> Pinning protects you from a moved tag. It does not protect you from a bad version you choose to upgrade to, which is why updates still need a human review.

---

## 5. Pinning to a SHA and Keeping It Updated

To pin, find the commit behind the release you trust. With the GitHub CLI:

```bash
gh api repos/actions/checkout/commits/v4.2.2 --jq .sha
```

*Resolves the v4.2.2 tag of actions/checkout to its full 40 character commit SHA. An older release is used here only as an example.*

```plaintext
11bd71901bbe5b1630ceea73d27597364c9af683
```

```yaml
name: ci
on: [pull_request]
permissions:
  contents: read
jobs:
  test:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@11bd71901bbe5b1630ceea73d27597364c9af683
      - run: make test
```

*The full SHA is the only reference that cannot be moved. Many teams add the release number as a trailing YAML note so humans know which version it is.*

Pinned SHAs go stale, so let Dependabot raise pull requests when a new release appears. It understands both tags and SHA pins in workflow files. Put this in `.github/dependabot.yml`:

```yaml
version: 2
updates:
  - package-ecosystem: "github-actions"
    directory: "/"
    schedule:
      interval: "weekly"
    groups:
      actions:
        patterns:
          - "*"
```

*One weekly pull request that groups every action update, so the team reviews them together.*

---

## 6. Organisation Policy and Least Privilege

An organisation owner can control which actions are allowed at all. Go to the organisation settings, then *Actions*, then *General*, and under *Policies* choose to allow your own organisation's actions plus selected others. You can then allow actions created by GitHub, actions by Marketplace verified creators, and a list of patterns such as `docker/build-push-action@*` or `aws-actions/configure-aws-credentials@*`. Any other action fails before the job starts.

The second half is limiting what an action can reach. Set `permissions` so the `GITHUB_TOKEN` is read only unless a job needs more, and replace long lived cloud keys with OIDC, so even a bad action only sees credentials that expire in about an hour.

```yaml
name: deploy
on:
  push:
    branches: [main]
permissions:
  contents: read
  id-token: write
jobs:
  deploy:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v5
      - uses: aws-actions/configure-aws-credentials@v5
        with:
          role-to-assume: arn:aws:iam::123456789012:role/github-deploy
          aws-region: ap-south-1
      - run: aws s3 sync ./dist s3://shipfast-web --delete
```

*id-token: write lets the job request an OIDC token, which AWS swaps for short lived role credentials. No access key is stored in GitHub. Pin these actions to SHAs in real repositories the same way as above.*

---

## 7. Publishing Your Own Action

If your team builds something useful, listing it is straightforward. The action must be in a **public** repository with a single `action.yml` at the root, and its name must be unique on the Marketplace. You also need two factor authentication on your account and must accept the Marketplace developer agreement the first time.

```yaml
name: Shipfast Slack Notify
description: Post a build result to a Slack channel
author: shipfast
branding:
  icon: bell
  color: blue
inputs:
  webhook-url:
    description: Slack incoming webhook URL
    required: true
  status:
    description: Build status to report
    required: true
runs:
  using: node24
  main: dist/index.js
```

*branding sets the icon (a Feather icon name) and background colour shown on the listing.*

1. Push the action to a public repository with a README that explains inputs, outputs and an example.
2. Open *Releases* and draft a new release.
3. Tick *Publish this Action to the GitHub Marketplace* and pick a primary category.
4. Tag it `v1.0.0`, publish, and point a `v1` major tag at the same commit.

---

## 8. Manav's New Process

After the weekend of rotating secrets, Manav wrote a one page process and got the CTO to approve it.

1. **Inventory:** list every `uses:` line across the 30 repositories. There were 41 distinct actions.
2. **Cut:** replace 9 tiny community actions with plain `run` steps, and the old deploy action with the AWS CLI.
3. **Pin:** move every remaining third party action to a full commit SHA.
4. **Update safely:** add the Dependabot file to every repository with a weekly grouped pull request.
5. **Enforce:** set the organisation policy to allow only GitHub actions, verified creators and an approved list.
6. **Shrink the blast radius:** default `permissions: contents: read`, and OIDC roles instead of the AWS access keys, which were deleted.

Two months later another community action published a bad release. Dependabot opened a pull request for it, a reviewer saw a new network call in the diff and closed it. Nothing ran, nothing leaked, and nobody lost a weekend.

> 💡 **What changed**
> 
> The Marketplace did not get safer. Manav's team started treating every action as third party code running next to their secrets: chosen carefully, pinned, reviewed on update and allowed by policy.

---

## 9. Myths and Beginner Mistakes

**✅ Pros**

- Reality: a listing is a storefront, not a code audit.
- Reality: a verified badge confirms the publisher, not the safety of every release.
- Reality: a version tag can be moved; only a full SHA is fixed.
- Reality: private repository logs still matter, because secrets may reach many readers.

**❌ Cons**

- Myth: if it is on the Marketplace, GitHub has checked it.
- Myth: a verified creator's action can never be compromised.
- Myth: @v4 always means the same code.
- Myth: private repositories cannot leak secrets through logs.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Copying the first search result | Unmaintained or malicious code runs with your secrets | Check publisher, activity and source first |
| Using @main or @master | Every push to that branch changes your pipeline | Pin a full commit SHA |
| Pinning and never updating | You miss security fixes for years | Dependabot with grouped weekly updates |
| Passing admin cloud keys to an action | One bad action owns your account | OIDC roles with minimal permissions |
| No organisation policy | Anyone can add any action to any repo | Allow list of approved actions |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you choose a Marketplace action? | Publisher, maintenance, source review, permissions it needs |
| Tag, branch or SHA: how do you pin? | Full SHA for third party actions, with Dependabot for updates |
| Explain the tj-actions incident. | Tags moved to a malicious commit, secrets printed in logs, SHA pins safe |
| How do you limit what an action can do? | permissions block, OIDC instead of stored keys, org allow list |
| How do you publish an action? | Public repo, action.yml at root, release with the Marketplace option |

#### A weak answer and a strong one

> I search the Marketplace, check the stars and use the latest version tag.

> I treat actions as third party code that runs beside our secrets. I prefer the vendor's own action, read action.yml and the source, then pin a full commit SHA because tags can be moved, as the tj-actions compromise showed. Dependabot raises grouped weekly updates that we review. The org policy allows only approved actions, jobs default to read only permissions, and cloud access uses OIDC roles, so there are no long lived keys to steal.

The strong answer covers choosing, pinning, updating and limiting damage, and links each choice to a real attack.

---

## 11. Try This Today

Free on any public repository, about 30 minutes.

- **Step 1:** search the Marketplace for a setup action you use, open its repository and read `action.yml`. Note the `runs.using` value and every input.
- **Step 2:** run `gh api repos/OWNER/REPO/commits/TAG --jq .sha` for the tag you use, and replace the tag in your workflow with that SHA.
- **Step 3:** add the `.github/dependabot.yml` file from section 5 and open the *Insights*, *Dependency graph*, *Dependabot* tab to see it run.
- **Step 4:** add `permissions: contents: read` at the top of the workflow and check that it still passes.

---

## 12. Key Takeaways

- The Marketplace is a storefront over public repositories; a listing is not a security review.
- Judge an action by its publisher, maintenance, source and the access it asks for.
- Tags can be moved, so pin third party actions to a full commit SHA and update through Dependabot.
- Use organisation allow lists, read only default permissions and OIDC to limit the damage any action can do.
- Publishing your own action needs a public repo, action.yml at the root and a release with the Marketplace option ticked.
- Next up is **Matrix Strategy**, which shows how one job definition can test many operating systems and language versions in parallel.
