# Failure Alerts

*CI/CD › Monitoring & Notifications*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-failure-alerts

Pari was a DevOps engineer at an edtech company in Pune that ran mock tests for about 80,000 engineering aspirants. The CI system posted every single build result into one Slack channel called #builds: green ticks, red crosses, skipped jobs, all of it. On a normal day that was around 350 messages. Nobody had muted the channel officially, but nobody really read it either.

On a Thursday at 6:40 PM the release pipeline for the new results dashboard failed. A database migration timed out in the deploy job, so the old version stayed live. The red message landed in #builds between two green ones and scrolled out of sight in minutes. At 9 AM on Friday students opened the app to check their mock test ranks and saw nothing. Support received 1,200 tickets before lunch. The actual fix took 12 minutes. Noticing the failure took more than 14 hours.

In the postmortem, the team agreed the pipeline had done its job: it failed loudly. The problem was that a failure and a success looked almost the same and went to the same place. Pari was asked to design proper failure alerts, and this lesson follows that work.

![Map of this topic. A black header node, Failure Alerts, points to six parts. What it is, urgent and with context. Anatomy of an alert, what, where, who and a link. Alert jobs in CI, if failure and on_failure. Routing by severity, author, team and on call. Alert fatigue, Pari's buried message. And interview questions, what they really ask.](../images/ci-cd-failure-alerts/1796023105114-51442782.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Failure Alert Actually Is

> 💡 **In one line**
> 
> A failure alert is a notification that fires only when a pipeline fails, carries enough context to start fixing it straight away, and goes to the person or channel that must act, with urgency that matches how much the failure hurts.

A normal CI notification says what happened. A failure alert says **something is broken, here is where, and here is who should look**. The difference is not the tool. Slack, email, Microsoft Teams and PagerDuty can all carry either kind of message. The difference is in three decisions: when the message fires, what it contains, and who receives it.

---

## 2. Why Failures Need Their Own Alerts

A success needs no action. A failure on `main` blocks every developer who merges after it, and a failed production deploy can leave users on a broken or old version. Treating both events the same way trains people to ignore both.

| Event | Who needs to know | How fast | Good channel |
|---|---|---|---|
| Pull request check fails | Only the author | Within the hour | GitHub or GitLab notification |
| Build on main fails | The owning team | Within minutes | Team Slack or Teams channel |
| Nightly scheduled job fails | The owning team | Next working morning | Channel plus a ticket |
| Production deploy fails | The on call engineer | Right now, any hour | PagerDuty or Opsgenie page |
| Pipeline succeeds | Usually nobody | Not urgent | Run history or a quiet log channel |

This is the core idea of alerting: **the louder the channel, the rarer the message must be**. A page at 3 AM is acceptable only if it really needs a human at 3 AM.

---

## 3. Anatomy of a Good Failure Alert

Pari pulled up the old #builds message from Thursday. It said *release #482 failed* and nothing else. A good alert answers the first five questions before anyone asks them.

- **What failed:** the workflow and the exact job or stage, for example `release / deploy`.
- **Where:** the repository, the branch, and the environment such as production.
- **Which change:** the short commit SHA and the person or bot who pushed it.
- **How to dig in:** a direct link to the failed run, not to the repository home page.
- **How bad:** a clear severity marker, so a reader knows if this is a page or an FYI.

![Flow of a failure alert from top to bottom. A pipeline run does build then deploy. A job fails, the deploy step exits with code 1. The alert job starts, it needs both jobs and runs only if failure, highlighted in yellow. It collects context: branch, short SHA, actor and run link. From there it sends to two black outcome nodes: a Slack channel where the team sees it, and PagerDuty where the on call engineer is paged.](../images/ci-cd-failure-alerts/1796023106054-107656230.png)

*The alert is its own job. It waits for the real work, then runs only when something failed.*

---

## 4. A Failure Alert Job in GitHub Actions

In GitHub Actions the cleanest pattern is a separate job at the end of the workflow. It lists the real jobs under `needs` and uses `if: failure()`, so it runs only when one of them failed.

```yaml
name: release

on:
  push:
    branches: [main]

jobs:
  build:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v5
      - run: ./scripts/build.sh

  deploy:
    needs: build
    runs-on: ubuntu-24.04
    environment: production
    steps:
      - uses: actions/checkout@v5
      - run: ./scripts/deploy.sh

  notify-failure:
    needs: [build, deploy]
    if: failure()
    runs-on: ubuntu-24.04
    steps:
      - name: Post failure alert to Slack
        env:
          SLACK_WEBHOOK_URL: ${{ secrets.SLACK_WEBHOOK_URL }}
          RUN_URL: ${{ github.server_url }}/${{ github.repository }}/actions/runs/${{ github.run_id }}
          BUILD_RESULT: ${{ needs.build.result }}
          DEPLOY_RESULT: ${{ needs.deploy.result }}
        run: |
          text=$(printf ':red_circle: *%s* failed on %s\nbuild: %s, deploy: %s\ncommit %s by %s\n<%s|Open the failed run>' \
            "$GITHUB_WORKFLOW" "$GITHUB_REF_NAME" "$BUILD_RESULT" "$DEPLOY_RESULT" \
            "${GITHUB_SHA::7}" "$GITHUB_ACTOR" "$RUN_URL")
          jq -n --arg text "$text" '{text: $text}' \
            | curl -sS -f -X POST -H 'Content-Type: application/json' --data @- "$SLACK_WEBHOOK_URL"
```

*`if: failure()` on a job is true when any job it needs has failed. The webhook URL lives in a repository secret, never in the file.*

A few details matter here. Without `if: failure()`, a job with `needs` is skipped whenever a needed job fails, so the alert would never run. `needs.deploy.result` tells the reader whether deploy failed or was `skipped` because build failed first. Building the JSON with `jq` keeps quotes and newlines in commit data from breaking the payload. When the deploy job fails, the message in Slack reads like this:

```plaintext
:red_circle: release failed on main
build: success, deploy: failure
commit 4f9c2ab by pari-k
Open the failed run
```

*The last line is a clickable link to the exact run. Your workflow name, SHA and user will differ.*

#### The same idea in other CI tools

| Tool | How a failure alert is triggered | Where it usually lives |
|---|---|---|
| GitHub Actions | Job or step with `if: failure()` | Last job, with `needs` on the real jobs |
| GitLab CI/CD | Job with `when: on_failure` | A job in the built in `.post` stage |
| Jenkins | `post { failure { ... } }` block | End of the declarative pipeline |
| Azure Pipelines | `condition: failed()` | A final stage, job or step |

```yaml
stages: [build, deploy]

build:
  stage: build
  script: ./scripts/build.sh

deploy:
  stage: deploy
  script: ./scripts/deploy.sh
  environment: production

notify_failure:
  stage: .post
  when: on_failure
  image:
    name: curlimages/curl:8.11.1
    entrypoint: [""]
  script:
    - >
      curl -sS -f -X POST -H 'Content-Type: application/json'
      --data "{\"text\":\"$CI_PROJECT_NAME failed on $CI_COMMIT_REF_NAME ($CI_COMMIT_SHORT_SHA) $CI_PIPELINE_URL\"}"
      "$SLACK_WEBHOOK_URL"
```

*GitLab version. Jobs in the `.post` stage run after all other stages, and `when: on_failure` runs this one only if an earlier job failed.*

---

## 5. Routing Alerts by Severity

The second half of Pari's design was routing. Not every red cross deserves the same audience. Pull request failures stay with the author. A broken `main` goes to the team channel. A failed production deploy pages the on call engineer.

![Routing decision for a failed pipeline. A black node, pipeline failed, asks what failed and where. A yellow decision node asks which branch and which stage. For a PR branch, the author only, through a GitHub notification. For a main build, the team channel, results-ci on Slack. For a production deploy, page the on call engineer through PagerDuty with critical severity, highlighted in yellow. That page leads to a grey node: no acknowledgement in 15 minutes escalates to the secondary.](../images/ci-cd-failure-alerts/1796023106959-251070539.png)

*The branch and the stage decide who hears about a failure, and how loudly.*

For the page, Pari used the PagerDuty Events API v2. One extra step in the alert job, guarded with `if: failure() && needs.deploy.result == 'failure'`, sends a trigger event:

```bash
curl -sS -f -X POST https://events.pagerduty.com/v2/enqueue \
  -H 'Content-Type: application/json' \
  -d "$(jq -n \
    --arg key "$PD_ROUTING_KEY" \
    --arg sha "${GITHUB_SHA::7}" \
    --arg url "$RUN_URL" \
    '{routing_key: $key,
      event_action: "trigger",
      dedup_key: ("deploy-prod-" + $sha),
      payload: {summary: ("Production deploy failed for " + $sha),
                source: "github-actions",
                severity: "critical"},
      links: [{href: $url, text: "Failed run"}]}')"
```

*`PD_ROUTING_KEY` is the integration key of the PagerDuty service, stored as a secret. `dedup_key` groups repeats of the same failure into one incident.*

```plaintext
{"status":"success","message":"Event processed","dedup_key":"deploy-prod-4f9c2ab"}
```

*The Events API answers with HTTP 202 and this body when the event is accepted.*

Escalation is configured in PagerDuty, not in the pipeline. Pari's escalation policy pages the primary on call first, then the secondary if nobody acknowledges within 15 minutes.

---

## 6. Fighting Alert Fatigue

Alert fatigue is what killed the Thursday message. When people see hundreds of alerts and most need no action, they stop reading all of them, including the one that matters. Pari's rules for keeping failure alerts trustworthy:

- **Stop posting successes:** to the alert channel. Success history belongs in the CI run list.
- **One alert per run:** from a single alert job, not one per failed job or step.
- **Fix or quarantine flaky tests:** a test that fails one run in ten creates noise that hides real failures.
- **Retry only where it makes sense:** a network blip on a package download is fine to retry once; a failing unit test is not.
- **Send a recovery message:** Jenkins has `post { fixed { } }` for exactly this, so the team knows the fire is out.
- **Review alerts monthly:** if an alert fired and nobody acted, change it or delete it.

> 💡 **A useful test**
> 
> Before adding any alert, ask: if this fires at 3 AM, what will the person receiving it do? If the honest answer is nothing until morning, it is not a page. It is a channel message or a ticket.

---

## 7. Pari's Alerts, Rebuilt Properly

Here is the order in which Pari rolled out the new setup over one sprint.

1. **Split the channels:** created `#results-ci` for failures only and moved success messages out of Slack.
2. **Added one alert job:** a `notify-failure` job with `needs` and `if: failure()` in every workflow that touches `main`.
3. **Enriched the message:** workflow, branch, job results, short SHA, actor and a direct run link.
4. **Wired up the page:** production deploy failures trigger a PagerDuty incident with severity critical.
5. **Set escalation:** primary on call, then secondary after 15 minutes without acknowledgement.
6. **Tested it:** pushed a branch with a deliberate `exit 1` in a staging deploy step to confirm the alert, the link and the routing.

Two months later the same kind of migration timeout happened at 6:52 PM. Pari's teammate Sahil was on call, got paged at 6:54 PM, opened the run from the link in the alert, and had the fixed release live by 7:05 PM. No student ever saw the old dashboard, and support received zero tickets.

---

## 8. Common Myths

**✅ Pros**

- Reality: the best alert setups send fewer messages, and each one leads to an action.
- Reality: a good alert carries the job, commit and run link, so nobody has to dig.
- Reality: only failures that hurt users right now deserve a page at night.
- Reality: noisy flaky tests are an alerting problem, because they teach people to ignore red.

**❌ Cons**

- Myth: more notifications mean the team is better informed.
- Myth: "build failed" is enough, people can find the rest themselves.
- Myth: every failure should page someone so nothing is missed.
- Myth: flaky tests are only a testing problem, not an alerting one.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Alert job without `if: failure()` | The job is skipped when a needed job fails, so the alert never fires | Add `if: failure()` to the alert job |
| Webhook URL pasted into the YAML | Anyone with read access can spam the channel | Store it as a secret and pass it through `env` |
| Successes and failures in one channel | Real failures get buried, exactly like Pari's Thursday | Failures only in the alert channel |
| Paging for pull request failures | On call gets woken for work in progress | Route PR failures to the author only |
| Link to the repository home page | Readers waste minutes finding the run | Link to the exact run with `run_id` |
| Never testing the alert | It breaks silently when a secret rotates | Trigger a deliberate failure after every change |

---

## 10. Interview Questions on This Topic

Interviewers use this topic to see whether you have actually run production pipelines or only built demos.

| Question | What a strong answer includes |
|---|---|
| How do you alert on a failed pipeline? | A dedicated job with `if: failure()` or `when: on_failure`, secrets for webhooks |
| What should a failure alert contain? | Workflow, job, branch, commit, actor, environment, direct run link, severity |
| Who should get which alert? | Author for PRs, team for main, on call page for production deploys |
| What is alert fatigue and how do you fight it? | Too many low value alerts; failures only, dedupe, fix flaky tests, review regularly |
| How do you avoid duplicate pages? | One alert per run and a stable dedup key in PagerDuty or Opsgenie |

#### A weak answer and a strong one

> I would add a Slack notification at the end of the pipeline so the team knows when something fails.

> I add one alert job that needs all the real jobs and runs only on failure. It posts the workflow, failed job, branch, short SHA, actor and a direct run link to a failures only channel. If the failure is a production deploy, it also triggers a PagerDuty incident with a dedup key, and escalation moves to the secondary after 15 minutes. Successes stay out of Slack, and we review alerts monthly so people keep trusting them.

The second answer covers trigger, content, routing and noise control, which shows the candidate thinks about the human reading the alert.

---

## 11. Try This Today

You can build and test a real failure alert for free in about 30 minutes.

- **Create a Slack workspace:** on the free plan, add a channel called `#ci-failures`, and create an incoming webhook for it.
- **Create a public GitHub repository:** and save the webhook URL as a repository secret named `SLACK_WEBHOOK_URL`.
- **Add the workflow:** from section 4, with `build.sh` printing a line and `deploy.sh` ending in `exit 1`.
- **Push and watch:** check that the alert arrives, that deploy shows as failure, and that the link opens the exact run.
- **Then flip it:** make build fail instead and confirm the message now shows deploy as skipped.

---

## 12. Key Takeaways

- A failure alert fires only on failure, carries full context, and reaches the person who must act.
- In GitHub Actions, use a final job with `needs` and `if: failure()`; GitLab uses `when: on_failure`, Jenkins uses `post { failure }`.
- Every alert needs what failed, where, which commit, who pushed it and a direct run link.
- Route by impact: author for PRs, team channel for main, a page with escalation for production deploys.
- Alert fatigue makes good alerts invisible, so keep successes out and fix flaky tests.
- Next up is **Deployment Reports**, which covers keeping a clear record of what was deployed, when, by whom, and how it went.
