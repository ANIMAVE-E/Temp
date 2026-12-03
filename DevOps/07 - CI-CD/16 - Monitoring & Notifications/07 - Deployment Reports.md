# Deployment Reports

*CI/CD › Monitoring & Notifications*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-deployment-reports

Kabir was an SRE at a bill payments app in Hyderabad. The platform had 38 services and shipped around 30 production deploys a week, through a mix of GitHub Actions, an old Jenkins server and a few manual Helm upgrades. Every deploy worked. Nobody wrote down what had been deployed.

On a Friday, support flagged a pattern: electricity bill payments were showing a convenience fee of ₹15 instead of ₹10, and about 4,100 users had been overcharged over three days. The first question from the product head was simple: *which deploy did this, and what else went out with it?* Kabir needed two full days to answer. Jenkins had pruned builds older than 30 runs, Slack threads said "deploying now" without a version, and the Git tags did not say which ones had actually reached production.

The same month, the company's payment partner asked for a list of every production change in the quarter for its audit. That request took another week. Kabir decided every deploy would write its own report from then on, and this lesson follows that work.

![Map of this topic. A black header node, Deployment Reports, points to six parts. What a report is: what, when, who and result. Fields that matter: version, SHA and changes. Reports from CI: job summary and JSON record. History in your tools: helm, Argo CD and kubectl. Weekly roll up: DORA style numbers. And interview questions, what they really ask.](../images/ci-cd-deployment-reports/1796023337281-442634094.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Deployment Report Is

> 💡 **In one line**
> 
> A deployment report is a record, written automatically by the pipeline, of what was deployed, to which environment, when, by whom, with which changes and with what result, kept somewhere the team can search long after the run logs are gone.

The last topic, failure alerts, is about the moment something breaks. A deployment report is about memory. It answers questions days or months later: what is running in production right now, when did it get there, and what changed since the version before it.

There are two kinds, and most teams need both. A **per deploy report** is written at the end of each deployment. A **periodic report**, usually weekly, rolls those records up into numbers such as how often the team deploys and how often deploys fail.

---

## 2. Who Actually Reads Deployment Reports

| Reader | Question they ask | What the report must give them |
|---|---|---|
| On call engineer | What changed just before errors started? | Time, version, and the list of commits |
| Developer | Is my fix live yet? | Version per environment with timestamps |
| Auditor or payment partner | Who changed production, and was it approved? | Actor, approver, run link, result |
| Engineering manager | Are we shipping faster or breaking more? | Weekly counts and failure rate |
| Product or support | Which release did this customer see? | Version history with dates |

Notice that none of these people want to open CI logs. A good report answers their question in one screen.

---

## 3. The Fields That Matter

Kabir started by listing what the Friday investigation had needed and could not find.

| Field | Example | Why it matters |
|---|---|---|
| Service and environment | bills-api, production | Reports are useless if you cannot filter them |
| Version and commit SHA | v2.8.0, 69bac22 | Ties the deploy to exact source code |
| Previous version | v2.7.1 | Defines the change window and the rollback target |
| Changes included | 3 commits with authors | Turns "something changed" into a short suspect list |
| Triggered by and approved by | kabir-rao, approved by neha-gupta | Audits and accountability |
| Start, finish and result | 09:38 to 09:42 UTC, success | Correlates with graphs and measures duration |
| Link to the run | Actions run URL | One click to full logs while they still exist |

![How a deployment report is produced, top to bottom. The deploy step ends with success or failure. A report step runs with if always, highlighted in yellow. It writes two things: a run summary page with a table plus the change list, and a JSON record kept in durable storage. The JSON records feed a weekly roll up of counts and failure rate, shown as the black final outcome.](../images/ci-cd-deployment-reports/1796023339121-677006952.png)

*The report step runs whatever the deploy result was, because failed deploys need records too.*

---

## 4. Writing the Report From GitHub Actions

Kabir added two steps after the deploy step. The key detail is `if: always()`: without it, the report would be skipped exactly when a deploy fails, which is when the record matters most.

```yaml
name: deploy-production

on:
  workflow_dispatch:
    inputs:
      version:
        description: Release tag to deploy, for example v2.8.0
        required: true

jobs:
  deploy:
    runs-on: ubuntu-24.04
    environment: production
    steps:
      - uses: actions/checkout@v5
        with:
          ref: ${{ inputs.version }}
          fetch-depth: 0

      - name: Deploy
        id: deploy
        env:
          VERSION: ${{ inputs.version }}
        run: ./scripts/deploy.sh "$VERSION"

      - name: Write deployment report
        if: always()
        env:
          VERSION: ${{ inputs.version }}
          RESULT: ${{ steps.deploy.outcome }}
          RUN_URL: ${{ github.server_url }}/${{ github.repository }}/actions/runs/${{ github.run_id }}
        run: |
          export SERVICE="${GITHUB_REPOSITORY#*/}"
          ./scripts/report.sh

      - name: Keep the JSON record
        if: always()
        uses: actions/upload-artifact@v4
        with:
          name: deploy-record-${{ github.run_id }}
          path: deploy-record.json
          retention-days: 90
```

*`steps.deploy.outcome` is success or failure. `fetch-depth: 0` fetches full history and tags, so the script can find the previous release.*

The script writes Markdown to `$GITHUB_STEP_SUMMARY`, which GitHub renders on the run's summary page, and writes a JSON record for long term storage.

```bash
#!/usr/bin/env bash
set -euo pipefail
prev=$(git describe --tags --abbrev=0 "${VERSION}^")
sha=$(git rev-parse --short HEAD)
finished=$(date -u +%Y-%m-%dT%H:%M:%SZ)
{
  echo "## ${SERVICE} ${VERSION} to production: ${RESULT}"
  echo ""
  echo "| Field | Value |"
  echo "|---|---|"
  echo "| Commit | ${sha} |"
  echo "| Triggered by | ${GITHUB_ACTOR} |"
  echo "| Previous release | ${prev} |"
  echo "| Finished (UTC) | ${finished} |"
  echo ""
  echo "### Changes since ${prev}"
  git log --no-merges --pretty='- %h %s (%an)' "${prev}..${VERSION}"
} >> "$GITHUB_STEP_SUMMARY"
jq -n --arg service "$SERVICE" --arg version "$VERSION" --arg prev "$prev" \
  --arg sha "$sha" --arg actor "$GITHUB_ACTOR" --arg result "$RESULT" \
  --arg run "$RUN_URL" --arg at "$finished" \
  '{service: $service, environment: "production", version: $version,
    previous: $prev, sha: $sha, actor: $actor, result: $result,
    run: $run, finished_at: $at}' > deploy-record.json
```

*`git describe --tags --abbrev=0 "${VERSION}^"` finds the nearest tag before this release. That defines the change window.*

For the v2.8.0 release, the run summary page showed this. The table renders as a real table on GitHub; here it is as raw Markdown:

```plaintext
## bills-api v2.8.0 to production: success

| Field | Value |
|---|---|
| Commit | 69bac22 |
| Triggered by | kabir-rao |
| Previous release | v2.7.1 |
| Finished (UTC) | 2026-11-11T09:42:17Z |

### Changes since v2.7.1
- 69bac22 Bump spring-boot to 3.5.8 (Kabir Rao)
- 391f6d7 Update convenience fee slabs (Arjun Mehta)
- 0a7cbc8 Add BBPS biller for Telangana water board (Neha Gupta)
```

*Your SHAs, names and times will differ.*

> **Note**
> 
> Workflow artifacts expire. The default retention is 90 days and it can be changed per repository or organisation, so the artifact is only a short term copy. For audits, also copy each JSON record to durable storage such as an S3 bucket with versioning, or a deployments table in your database, grouped by ISO week such as `records/production/2026-W46/`.

---

## 5. History Your Tools Already Keep

Before building anything, check what your deploy tool records on its own. It is rarely enough for an audit, but it is excellent for quick answers.

| Tool | Command or place | What you get |
|---|---|---|
| Helm | `helm history bills-api -n prod` | Revisions with time, status, chart and app version |
| Argo CD | `argocd app history bills-api` | Synced Git revisions with IDs for rollback |
| Kubernetes | `kubectl rollout history deployment/bills-api` | Revisions, plus change cause if you annotate it |
| GitHub Actions | Environment page, Deployments API | Deploys per environment with run links |
| GitLab CI/CD | Operate, then Environments | Deployments per environment with commit and user |

```bash
helm history bills-api -n prod --max 3
```

```plaintext
REVISION  UPDATED                   STATUS      CHART             APP VERSION  DESCRIPTION
41        Tue Nov 10 11:48:02 2026  superseded  bills-api-1.9.0   v2.7.1       Upgrade complete
42        Wed Nov 11 15:12:17 2026  superseded  bills-api-1.10.0  v2.8.0       Upgrade complete
43        Thu Nov 12 16:35:40 2026  deployed    bills-api-1.10.1  v2.8.1       Upgrade complete
```

*Times are in the server's local time zone, here IST. Your revisions will differ.*

Helm tells you when and which version, but not who ran it or which commits were inside. Kubernetes only keeps 10 old ReplicaSets by default, controlled by `revisionHistoryLimit`. That is why the pipeline writes its own report.

---

## 6. Weekly Reports and DORA Style Numbers

Once every deploy writes a JSON record, a weekly report is one command. Kabir ran this every Monday over the previous week's records:

```bash
jq -s '{deploys: length,
        failed: (map(select(.result == "failure")) | length),
        services: (map(.service) | unique | length)}
       | .change_failure_rate = "\(.failed * 100 / .deploys | floor)%"' records/production/2026-W46/*.json
```

*`-s` slurps all files into one array, so `length` counts deploys.*

```plaintext
{
  "deploys": 31,
  "failed": 2,
  "services": 9,
  "change_failure_rate": "6%"
}
```

*Output for one week of records; your numbers will differ.*

These numbers line up with the DORA metrics many teams track: **deployment frequency**, **lead time for changes**, **change failure rate** and **time to restore** a failed deployment. You do not need a paid tool to start. Records plus a short script give you the first two numbers and a rough failure rate.

> 💡 **Use reports to learn, not to blame**
> 
> A weekly report that ranks people by failed deploys teaches people to deploy less, which makes each deploy bigger and riskier. Track trends for the team and ask what slowed things down.

---

## 7. Kabir's Investigation, Replayed

Here is the original fee investigation, replayed as it goes once every deploy writes a record.

![Investigation flow in two rows. First row, left to right: a complaint that the fee is ₹15 not ₹10, then query the records for bills-api between 9 and 13 November, then a suspect deploy, v2.8.0 on 11 November, highlighted in yellow. Second row: the change list shows the fee slab commit, highlighted in yellow, then fix forward, found in 4 minutes, as the black final outcome.](../images/ci-cd-deployment-reports/1796023339913-634462177.png)

*With records, the question which deploy did this becomes a filter, not an archaeology project.*

1. **Narrow the window:** support said the problem started on Wednesday afternoon.
2. **Query the records:** filter `bills-api` production deploys between Monday and Friday.
3. **Pick the suspect:** v2.8.0 finished at 15:12 IST on Wednesday, minutes before the first complaint.
4. **Read the change list:** one commit touched the fee, *Update convenience fee slabs*.
5. **Fix forward:** the corrected fee slabs shipped as v2.8.2, and its own report recorded the fix.

```bash
jq -r 'select(.service == "bills-api" and .finished_at >= "2026-11-09" and .finished_at < "2026-11-14")
  | [.finished_at, .version, .actor, .result] | @tsv' records/production/2026-W46/*.json
```

```plaintext
2026-11-10T06:18:02Z	v2.7.1	neha-gupta	success
2026-11-11T09:42:17Z	v2.8.0	kabir-rao	success
2026-11-12T11:05:40Z	v2.8.1	arjun-mehta	success
```

*Records are stored per ISO week and named by timestamp, so they come back in order.*

The whole investigation takes 4 minutes instead of two days. Two months later, when a wallet cashback bug appeared, that is exactly how long it took Kabir, and the partner's quarterly audit list became a single export.

---

## 8. Common Myths

**✅ Pros**

- Reality: CI logs and artifacts expire; a report must live in durable storage.
- Reality: a failed deploy is the record you will need most during an incident.
- Reality: a JSON record per deploy and a small script are enough to start.
- Reality: the change list between versions is what makes a report useful.

**❌ Cons**

- Myth: the CI tool already keeps history, so reports are extra work.
- Myth: only successful deploys are worth recording.
- Myth: you need an expensive platform before you can report on deploys.
- Myth: version number and time are enough for a report.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Report step without `if: always()` | Failed deploys leave no record | Run the report step on every outcome |
| Shallow checkout | `git describe` and the change list fail | Use `fetch-depth: 0` |
| Records only as CI artifacts | They expire after the retention period | Copy records to versioned durable storage |
| Free text in Slack as the record | Nothing is searchable or complete | Write structured JSON with fixed fields |
| Manual deploys outside the pipeline | Gaps in history exactly where risk is highest | Route every production change through CI |
| Local times without a zone | Timelines do not line up across tools | Store UTC, show IST in the UI if needed |

---

## 10. Interview Questions on This Topic

This comes up in SRE and platform interviews, often attached to an incident question.

| Question | What a strong answer includes |
|---|---|
| How do you know what is running in production? | Per deploy records with version, SHA and time, plus tool history like helm history |
| What goes into a deployment report? | Service, environment, version, previous version, changes, actor, approver, result, run link |
| How would you find which deploy caused a bug? | Filter records by service and time window, read the change list, confirm with metrics |
| How do you keep reports for audits? | Durable versioned storage, UTC timestamps, no manual deploys outside CI |
| Which metrics come from deploy records? | Deployment frequency, lead time, change failure rate, time to restore |

#### A weak answer and a strong one

> We can check the CI history to see which deployments happened.

> Every production deploy writes a JSON record from the pipeline, even when it fails: service, version, previous version, SHA, actor, result, run link and the commit list since the previous release. Records go to versioned storage because CI artifacts expire. When a bug appears, I filter by service and time window and usually have a suspect commit in minutes. The same records give us weekly deployment frequency and change failure rate.

The second answer shows the record, where it lives, how it is used in an incident and how it feeds metrics.

---

## 11. Try This Today

Build a working deployment report in a free GitHub repository in about 30 minutes.

- **Create a repository:** with two tags, `v0.1.0` and `v0.2.0`, and a few commits between them.
- **Add a fake deploy script:** `scripts/deploy.sh` that only prints the version, and add `scripts/report.sh` from section 4.
- **Add the workflow:** from section 4 without the environment line, and run it from the Actions tab with version `v0.2.0`.
- **Check the outputs:** open the run summary page, then download the `deploy-record` artifact and read the JSON.
- **Break it on purpose:** make the deploy script `exit 1` and confirm a report with result failure still appears.

---

## 12. Key Takeaways

- A deployment report records what was deployed, where, when, by whom, with which changes and with what result.
- Run the report step with `if: always()` so failed deploys are recorded too.
- Use `$GITHUB_STEP_SUMMARY` for humans and a JSON record in durable storage for search and audits.
- Tool history such as `helm history` helps, but it rarely shows who deployed or which commits went out.
- Weekly roll ups of the records give deployment frequency and change failure rate without a paid tool.
- Next up is **Small Commits**, which opens the best practices module and shows why small changes make every deploy, report and rollback easier.
