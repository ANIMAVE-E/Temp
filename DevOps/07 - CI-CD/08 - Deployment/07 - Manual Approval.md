# Manual Approval

*CI/CD › Deployment*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-manual-approval

Aadhya was a platform engineer at a motor insurance startup in Pune. The policy service issued about 9,000 car and bike policies a day, and the team was proud of one thing: every merge to `main` went straight to production in about 12 minutes. No tickets, no waiting, no release meetings.

Then one Thursday at 11:40 AM a pull request merged with a database migration that renamed a column. The new code was fine. The old code still running on two of the six pods was not, and for 26 minutes the quote API threw errors. About 4,100 customers saw a failed payment page, and premiums worth roughly ₹9 lakh had to be chased by the support team the next day. Two days later the internal audit team asked a simple question: who approved this change for production? The honest answer was a thumbs up emoji on a Slack message. Aadhya was asked to fix that properly, without slowing every release to a crawl.

![Map of this topic. A black header node reads Manual Approval and points to six parts. The core idea, a human says go. What reviewers see, a release summary. How a gate works, pause, notify and decide. Gates in every tool, GitLab, Jenkins and Azure. GitHub environments, required reviewers. Interview questions, what they really ask.](../images/ci-cd-manual-approval/1796033888481-745014341.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Manual Approval Actually Is

> 💡 **In one line**
> 
> Manual approval is a gate in a pipeline where the run stops before a risky step, usually a production deployment, and continues only after a named, authorised person clicks approve, with that decision recorded in the pipeline history.

Everything before the gate stays automatic. The build, the tests, the staging deployment and the security scans run on their own. The gate sits at one point only, where a wrong decision costs real money or real users. The person who approves is not rerunning tests. They are answering a different question: is this the right change, at the right time, with the right people around if it goes wrong?

- **Gate:** the point in the pipeline where the run pauses.
- **Reviewer or approver:** a person or team allowed to let the run continue.
- **Environment:** the target the gate protects, such as production. Most tools attach approval rules to the environment, not to a single pipeline.
- **Audit trail:** the stored record of who approved, when, for which commit and with what comment.

This is different from code review on a pull request. A PR review asks whether the code is good. A deployment approval asks whether this exact build should go live now. Good teams do both, and they are done by different people at different moments.

---

## 2. How a Gate Works Inside a Pipeline

![Flow of a deployment gate. The first row runs from left to right. A white node says the production job is queued and staging already passed. A yellow node says the job waits, with no runner and no secrets given out. A white node says reviewers are notified by email and on the run page. Below it a white node says the reviewer decides after checking the release. If approved, a black node says the deploy runs and the approver name is recorded. If rejected or after a timeout of 30 days, a grey node says the job fails and nothing reaches production.](../images/ci-cd-manual-approval/1796033889266-431855151.png)

*A waiting job holds nothing: no runner, no secrets. Only an approval releases them.*

When the pipeline reaches a job that targets a protected environment, the platform does not start that job. On GitHub Actions the run shows *Waiting* and a yellow banner says review is required. Reviewers get a notification. Until someone approves, no runner is picked up and none of the environment's secrets are handed to the job, which is exactly what you want for production credentials.

On GitHub a waiting job can stay pending for up to 30 days. If nobody approves in that time, the job fails on its own. A reviewer can also reject it with a comment, and the run ends there. Either way, production is untouched.

---

## 3. Setting Up a Production Gate in GitHub Actions

Aadhya kept the pipeline shape simple: build once, deploy to staging automatically, then wait for a human before production.

![Pipeline shape in two rows. First row from left to right: merge to main, where the PR was already reviewed. Build and test, with the image tagged with the commit SHA. Deploy staging, automatic. Second row: the approval gate in yellow, where the release team approves, then deploy production in black, using the same image as staging.](../images/ci-cd-manual-approval/1796033890138-317441046.png)

*Everything is automatic except one deliberate pause before production.*

#### The workflow

```yaml
name: deploy

on:
  push:
    branches: [main]

permissions:
  contents: read

jobs:
  build:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v4
      - run: make test
      - run: make image TAG="${GITHUB_SHA}"

  deploy-staging:
    needs: build
    runs-on: ubuntu-24.04
    environment: staging
    steps:
      - uses: actions/checkout@v4
        with:
          fetch-depth: 0
      - run: ./scripts/deploy.sh staging "${GITHUB_SHA}"
      - name: Write release summary for reviewers
        env:
          BASE_SHA: ${{ github.event.before }}
        run: ./scripts/release-summary.sh

  deploy-production:
    needs: deploy-staging
    runs-on: ubuntu-24.04
    environment:
      name: production
      url: https://policy.example.in
    concurrency:
      group: production
      cancel-in-progress: false
    steps:
      - uses: actions/checkout@v4
      - run: ./scripts/deploy.sh production "${GITHUB_SHA}"
```

*`environment: production` is the line that connects this job to the approval rules. The `concurrency` group stops two production deploys running at once.*

Notice that the workflow file says nothing about who can approve. That is on purpose. If approvers lived in the YAML, anyone who could edit the workflow could also remove the gate. The rules live in the repository settings under **Settings, Environments, production**, which only admins can change.

#### The protection rules

You can click through the settings page, or set the same rules through the REST API so they are reviewable. This is the body Aadhya sent to the `PUT /repos/OWNER/REPO/environments/production` endpoint with `gh api --method PUT ... --input env.json`.

```json
{
  "wait_timer": 0,
  "prevent_self_review": true,
  "can_admins_bypass": false,
  "reviewers": [
    { "type": "Team", "id": 9184403 }
  ],
  "deployment_branch_policy": {
    "protected_branches": true,
    "custom_branch_policies": false
  }
}
```

*One team of reviewers, no approving your own run, admins cannot skip the gate, and only protected branches may deploy.*

- **reviewers:** up to six users or teams. Any one of them can approve.
- **prevent_self_review:** the person who triggered the run cannot approve it, even if they are in the reviewer team.
- **can_admins_bypass:** defaults to true. Set it to false if the audit trail must hold for everyone.
- **wait_timer:** an optional delay in minutes before the job may start, from 0 up to 43,200, which is 30 days.
- **deployment_branch_policy:** only protected branches such as `main` can deploy here, so a feature branch cannot sneak past.

> **Note**
> 
> Environments are free for public repositories. For private repositories, required reviewers and wait timers need GitHub Enterprise; the Pro and Team plans give environments, secrets and branch rules but not these two protection rules.

---

## 4. Giving Reviewers Something Real to Review

A gate is only as good as the information in front of the reviewer. If the approver sees nothing but a green button, approval becomes a reflex. Aadhya added a short script to the staging job that writes a release summary into the run page through the `GITHUB_STEP_SUMMARY` file.

```bash
#!/usr/bin/env bash
set -euo pipefail

short_sha="${GITHUB_SHA:0:7}"
migrations=$(git diff --name-only "$BASE_SHA" "$GITHUB_SHA" -- db/migrations)

{
  echo "## Release ${short_sha}"
  echo "Staging: https://staging.policy.example.in"
  echo "Commits: $(git rev-list --count "$BASE_SHA..$GITHUB_SHA")"
  echo "### Database migrations"
  if [ -n "$migrations" ]; then
    while IFS= read -r file; do echo "- $file"; done <<< "$migrations"
  else
    echo "None"
  fi
} >> "$GITHUB_STEP_SUMMARY"
```

*scripts/release-summary.sh lists the commit count and every migration file in this release.*

Reviewers open the run, read the summary at the top, click the staging link and decide. On a typical release the summary renders like this:

```plaintext
Release 4e1c9a7
Staging: https://staging.policy.example.in
Commits: 6
Database migrations
- db/migrations/20261118_rename_vehicle_class.sql
```

Now the reviewer has a concrete question to ask: does this migration keep the old code working while pods roll over? That one line would have stopped the Thursday incident.

---

## 5. Approving From the Command Line

Most approvals happen on the run page with the **Review deployments** button. On call engineers sometimes prefer the terminal, and the GitHub CLI can call the same API. Here Aadhya checks what is waiting on run 11982734512 in a repository called `acme-insure/policy-service`.

```bash
gh api repos/acme-insure/policy-service/actions/runs/11982734512/pending_deployments \
  --jq '.[] | {env: .environment.name, id: .environment.id, can_approve: .current_user_can_approve}'
```

```plaintext
{"can_approve":true,"env":"production","id":1844129033}
```

`can_approve` is true because Aadhya is in the reviewer team and did not trigger this run. To approve with a comment that goes into the audit trail:

```bash
gh api --method POST repos/acme-insure/policy-service/actions/runs/11982734512/pending_deployments \
  -F 'environment_ids[]=1844129033' \
  -f state=approved \
  -f comment='Migration is additive, checked on staging' \
  --jq '.[].environment'
```

```plaintext
production
```

Sending `state=rejected` instead stops the run. Either way the reviewer's name, time and comment stay attached to the deployment.

---

## 6. Approval Gates Across CI/CD Tools

Every major tool has a way to pause for a human. The names differ, the idea does not.

| Tool | How the gate is set | Who can approve |
|---|---|---|
| GitHub Actions | Environment with required reviewers | Listed users or teams, optional self review block |
| GitLab CI/CD | `when: manual` job, or protected environment with deployment approvals | Anyone allowed to run the job, or named approvers on Premium and Ultimate |
| Jenkins | The `input` step inside a stage | Users or groups in the `submitter` parameter |
| Azure Pipelines | Approvals and checks on an environment | Named users or groups, with a timeout |
| Argo CD | Manual sync policy instead of automated sync | Anyone with sync permission in the Argo CD project |

The simplest GitLab version is a manual job. It shows a play button in the pipeline graph and does nothing until someone clicks it.

```yaml
deploy_production:
  stage: deploy
  script:
    - ./scripts/deploy.sh production "$CI_COMMIT_SHA"
  environment:
    name: production
    url: https://policy.example.in
  rules:
    - if: $CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH
      when: manual
  allow_failure: false
```

*A blocking manual job on the default branch. `allow_failure: false` keeps later stages waiting for it.*

Be clear about the limit here. A plain manual job is a pause, not an approval. Anyone with Developer access who can run the pipeline can press play. For named approvers and an approval count, GitLab uses protected environments with deployment approvals.

---

## 7. Aadhya's Release, Replayed

Three weeks after the new setup, the same kind of change came through again. This is how it went.

1. **Merge:** a PR with a column rename merges into `main` at 3:05 PM.
2. **Build and staging:** tests pass and staging updates automatically by 3:14 PM.
3. **Gate:** the production job waits. The release team gets the notification.
4. **Review:** Rohit from the release team reads the summary, sees a rename migration and asks whether old pods can still read the table.
5. **Reject:** they cannot. Rohit rejects with the comment "Split into add column, backfill, then drop".
6. **Fix:** the developer splits the migration into two releases. The next day both pass the gate within 6 minutes of reaching it.

Total delay to customers: one day for a risky change, zero minutes of errors. When audit asked again, Aadhya exported the deployment history showing the approver, time and comment for every production release.

> 💡 **What changed**
> 
> The pipeline was not slowed everywhere. Build, test and staging stayed fully automatic. One gate, placed where the risk sits, with real information in front of a person who did not write the change.

---

## 8. Common Myths

**✅ Pros**

- Reality: a good gate adds minutes, and only before production.
- Reality: approval is a separate check from tests, about timing, risk and readiness.
- Reality: regulated teams often need a recorded approver for every production change.
- Reality: a gate with no information in front of it is a rubber stamp.

**❌ Cons**

- Myth: manual approval always makes releases slow.
- Myth: if tests pass, a human adds nothing.
- Myth: a Slack message saying go is as good as a pipeline approval.
- Myth: adding an approve button is enough to make releases safe.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Author approves their own deploy | The second pair of eyes disappears | Turn on prevent self review |
| One single approver | Releases stall when that person is on leave | Use a team of at least three people |
| Gates on every environment | People click approve without reading | Gate production only, keep the rest automatic |
| Approvers listed in the workflow YAML | Anyone who edits YAML can remove the gate | Keep rules in environment settings |
| Rebuilding after approval | The approved build is not the one deployed | Build once, promote the same image tag |
| Leaving admin bypass on | Admins skip the gate and the audit trail has gaps | Turn off admin bypass for production |

---

## 10. Interview Questions on This Topic

This comes up in CI/CD rounds and almost always in interviews at banks, insurers and other regulated companies.

| Question | What a strong answer includes |
|---|---|
| What is a manual approval gate? | A pause before a risky step, named approvers, recorded decision |
| Where should it sit? | Before production only; build, test and staging stay automatic |
| How do you set it up in GitHub Actions? | Environment with required reviewers, prevent self review, branch rules |
| What makes an approval meaningful? | Release summary, staging link, independent reviewer |
| What are the downsides? | Waiting time, approval fatigue, dependence on people being available |

#### A weak answer and a strong one

> Manual approval means someone has to click approve before the deployment runs, so it is safer.

> It is a gate attached to the production environment. The job waits without a runner or secrets until someone from a named team approves, and the author cannot approve their own run. I keep everything before it automatic and put a release summary with migrations and a staging link in front of the reviewer. At my last company that summary caught a breaking column rename before it reached customers.

The strong answer explains where the gate lives, what makes it independent, what the reviewer looks at and gives a real outcome.

---

## 11. Try This Today

This takes about 20 minutes and is free on a public GitHub repository.

- **Create:** a public repo with a workflow that has two jobs, `staging` and `production`, each running `echo deploying`.
- **Protect:** add an environment called production under Settings, Environments and add yourself as a required reviewer.
- **Connect:** set `environment: production` on the second job and push to `main`.
- **Watch:** the run pause with a Review deployments button, then approve with a comment.
- **Explore:** run the `gh api ... pending_deployments` command from section 5 on your next run before approving.

---

## 12. Key Takeaways

- Manual approval pauses a pipeline before a risky step until a named person approves.
- Attach the rules to the environment, not the workflow file, so the gate cannot be edited away.
- Use a reviewer team, block self review and turn off admin bypass for production.
- Give reviewers a release summary and a staging link, or the gate becomes a rubber stamp.
- Keep build, test and staging automatic and gate only where the risk really is.
- Next up is **Automated Deployment**, which removes the human gate and shows what checks a team needs before it can safely let the pipeline decide.
