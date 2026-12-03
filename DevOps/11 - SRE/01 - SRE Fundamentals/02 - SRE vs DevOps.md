# SRE vs DevOps

*SRE › SRE Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-sre-vs-devops

Kabir was a DevOps engineer at a payroll software company in Bengaluru with about 900 client companies. In one year Kabir's team had done something everyone praised: deployments went from once every two weeks to about 20 a day, through a clean GitHub Actions pipeline. Developers loved it.

Then came the 1st of the month, salary day. A rushed release broke the payslip service at 10 AM, and it stayed down for 47 minutes while HR teams across India waited to run payroll. Support got over 1,100 tickets. In the review, the CTO looked at the numbers: almost one in five releases was now causing a problem. The CTO asked a direct question: "Do we need to hire SREs, or are we already doing DevOps? Are they even different?" Kabir opened two job postings, one for a DevOps engineer and one for an SRE. They listed almost the same tools. Kabir could not give a clear answer.

![Map of this topic. A black header node, SRE vs DevOps, points to six parts. Two answers to one old problem. DevOps, with culture, CI/CD and DORA metrics. SRE implements it, five ideas made real. Side by side, comparing focus, metrics and roles. Working together, a budget gate. And interview questions, what they really ask.](../images/sre-sre-vs-devops/1796026858003-831026419.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. One Problem, Two Answers

> 💡 **In one line**
> 
> DevOps is a broad culture and set of practices that brings development and operations together to deliver software quickly and safely, while SRE is one specific, opinionated way to put those ideas into practice, using engineering, measurable reliability targets and error budgets.

Both started from the same pain. Developers were rewarded for shipping change. Operations teams were rewarded for stability, so they resisted change. Each side threw work over the wall to the other, and outages turned into blame.

DevOps grew as a community movement from around 2009, with conferences like DevOpsDays and books like *The Phoenix Project*. SRE grew inside Google from 2003 as a concrete engineering role. They developed in parallel and arrived at very similar values. Google later summed up the link with a programmer's joke: `class SRE implements interface DevOps`. DevOps describes what should happen. SRE is one detailed way of making it happen.

---

## 2. What DevOps Is About

DevOps is a culture first and a toolset second. Its core practices are shared ownership between dev and ops, automation of builds, tests and infrastructure, continuous integration and delivery, and fast feedback from production.

DevOps success is usually measured with the four key DORA metrics, from the DevOps Research and Assessment program:

- **Deployment frequency:** how often you release to production.
- **Lead time for changes:** time from commit to running in production.
- **Change failure rate:** share of deployments that cause a failure needing a fix.
- **Failed deployment recovery time:** how long it takes to recover from a bad deployment, earlier called time to restore service.

Kabir could measure the first one in seconds with the GitHub CLI, by counting successful runs of the deploy workflow on main:

```bash
gh run list --workflow deploy.yml --branch main --status success \
  --limit 1000 --json createdAt \
  --jq '[.[] | select(.createdAt > "2026-10-01")] | length'
```

*Counts successful deploy runs on main since 1 October. `--jq` filters the JSON that `--json` returns.*

```plaintext
612
```

That is about 20 deployments a day for October, an excellent number. But DORA metrics also showed the problem: 112 of those deployments needed a hotfix or rollback, a change failure rate of about 18%. DevOps had made the team fast. Nothing yet told the team when to slow down.

---

## 3. What SRE Adds

SRE takes the same goals and adds hard numbers and rules, which is exactly what Kabir's team was missing.

- **SLIs and SLOs:** reliability is defined from the user's point of view, such as 99.9% of payslip requests succeeding over 30 days.
- **Error budgets:** the allowed failure becomes a shared resource. When it is spent, releases slow down. This settles the speed versus stability fight with data.
- **Toil limits:** SREs keep operational work to about half their time and spend the rest automating it away.
- **Structured on call and incidents:** clear severity levels, runbooks, incident roles and blameless postmortems.

> **Note**
> 
> SRE is not a replacement for DevOps. A team with SLOs but a manual, once a month release process is not doing DevOps well. A team with 20 deploys a day but no reliability target is not doing SRE. Kabir's company had the first half and needed the second.

---

## 4. How SRE Implements DevOps

Google's own framing maps five DevOps ideas to specific SRE practices. This is the clearest way to see the relationship.

![Mapping from DevOps ideas to SRE practices, in rows. Header row: DevOps says, then SRE does, both in black. Reduce silos maps to shared ownership, where developers join on call. Accept failure as normal maps to error budgets and blameless postmortems. Make gradual changes maps to small releases, canaries and fast rollback. Use tools and automation maps to automating toil and capping ops work at half. Measure everything maps to measuring reliability with SLIs, SLOs and toil. The SRE practices are highlighted in yellow.](../images/sre-sre-vs-devops/1796026858659-677397619.png)

*Each broad DevOps idea becomes a concrete, checkable SRE practice.*

Read each row as a question you can ask your own team. "We accept failure" is a nice sentence. "We have a 43 minute monthly budget and a written policy for when it runs out" is something you can check on a dashboard.

---

## 5. Side by Side

|  | DevOps | SRE |
|---|---|---|
| What it is | A culture and set of practices | A discipline and a job role with specific practices |
| Origin | Community movement, around 2009 | Google, 2003 |
| Main question | How do we deliver change faster and safer? | How reliable must this be, and are we meeting it? |
| Typical metrics | DORA: deploy frequency, lead time, change failure rate, recovery time | SLIs, SLOs, error budget burn, toil percentage |
| Daily work | CI/CD pipelines, infrastructure as code, developer tooling | SLOs, alerting, on call, incident response, capacity, automation |
| Attitude to failure | Recover fast and learn | Budget for it in advance with numbers |
| Common tools | GitHub Actions, Jenkins, Terraform, Docker, Kubernetes | Prometheus, Grafana, Alertmanager, PagerDuty, plus the same IaC tools |

In job postings the overlap is large, because both roles use Linux, Kubernetes, Terraform and cloud platforms. The difference shows up in the interview: a DevOps loop goes deep on pipelines and infrastructure, while an SRE loop goes deep on SLOs, incident handling, debugging production and system design for reliability. Many SRE interviews also include a coding round.

---

## 6. Working Together: An Error Budget Gate

The best setups join the two. The DevOps pipeline keeps delivery fast, and an SRE rule decides when fast is too risky. Kabir added a small script that asks Prometheus how much of the payslip service's 30 day error budget is left.

```bash
#!/usr/bin/env bash
set -euo pipefail

PROM_URL="${PROM_URL:-http://prometheus.monitoring:9090}"
QUERY='sum(rate(http_requests_total{job="payslip",code=~"5.."}[30d])) / sum(rate(http_requests_total{job="payslip"}[30d]))'

error_ratio=$(curl -fsS --get "${PROM_URL}/api/v1/query" \
  --data-urlencode "query=${QUERY}" | jq -r '.data.result[0].value[1]')

budget_left=$(awk -v e="$error_ratio" 'BEGIN { printf "%.1f", (1 - e / 0.001) * 100 }')
echo "Error budget left: ${budget_left}%"

if awk -v b="$budget_left" 'BEGIN { exit !(b <= 0) }'; then
  echo "Budget spent. Only reliability fixes may deploy."
  exit 1
fi
```

*Saved as `scripts/check-error-budget.sh`. 0.001 is the error ratio a 99.9% SLO allows. The Prometheus API returns the value as a string inside `.data.result[0].value[1]`.*

With an error ratio of 0.000625 over 30 days, the script prints:

```plaintext
Error budget left: 37.5%
```

Then the gate runs in the deploy workflow, before anything reaches users. Commits marked as reliability fixes skip it, so the team can always ship the fix that refills the budget.

```yaml
name: deploy
on:
  push:
    branches: [main]
permissions:
  contents: read
jobs:
  deploy:
    runs-on: [self-hosted, linux]
    steps:
      - uses: actions/checkout@v4
      - name: Check error budget
        if: ${{ !contains(github.event.head_commit.message, '[reliability-fix]') }}
        run: ./scripts/check-error-budget.sh
      - name: Canary release
        run: ./scripts/deploy.sh --canary 5
      - name: Full rollout
        run: ./scripts/deploy.sh --full
```

*A self hosted runner inside the network can reach Prometheus. The canary step sends 5% of traffic to the new version first.*

![Release flow from top to bottom. Merge to main after the pull request is approved. The CI pipeline runs tests, build and image scan. A yellow decision asks whether error budget is left. If yes, a canary release sends 5% of traffic first, then a full rollout happens while the SLO is still healthy, shown in black. If no, a grey node holds the release and allows reliability fixes only.](../images/sre-sre-vs-devops/1796026859584-873272854.png)

*DevOps keeps the pipeline fast. The SRE gate decides when to slow down.*

---

## 7. Kabir's Answer to the CTO

Kabir went back with a plan, not a hiring request. The answer was "we are doing DevOps well, and now we need SRE practices on top".

1. **Pick the critical journeys:** payslip generation, salary file upload and login.
2. **Agree SLOs with product:** 99.9% success over 30 days, with a stricter watch on the 1st to 3rd of each month.
3. **Add the budget gate and canaries:** the script and workflow above, so a bad release reaches 5% of users, not all of them.
4. **Share on call:** developers of each service join the rotation, with SREs as the second line.
5. **Track both sets of metrics:** DORA numbers for speed and SLO burn for reliability on one dashboard.
6. **Form a small SRE group:** two engineers inside the platform team, not a new wall between dev and ops.

Three months later the team still shipped about 18 times a day. Change failure rate fell from 18% to 6%. On the next salary day a bad release did slip through, but the canary caught rising errors at 5% traffic and rolled back in four minutes. Most clients never noticed.

> 💡 **The real difference**
> 
> DevOps gave Kabir's team speed. SRE gave them a number that said how much risk they could afford. The two were never competitors. One answers how to deliver, the other answers how reliable is reliable enough.

---

## 8. Common Myths

**✅ Pros**

- Reality: SRE is one concrete way to practise DevOps values; they work together.
- Reality: DevOps is a culture and practice, and the job title came later.
- Reality: SREs write code to automate operations and improve reliability.
- Reality: small teams can adopt SLOs and error budgets without a separate SRE team.

**❌ Cons**

- Myth: SRE and DevOps are competitors and a company must choose one.
- Myth: DevOps is just a job title for the person who manages Jenkins.
- Myth: SRE is the operations team with a new name.
- Myth: you need a dedicated SRE team before you can use SRE practices.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Measuring only deploy speed | Releases get faster while outages grow | Track DORA metrics and SLOs together |
| Creating an SRE team as a new ops silo | The old wall between dev and ops returns | Share on call and keep SREs close to dev teams |
| Treating DevOps as a tool purchase | New tools, same handoffs and blame | Change ownership and feedback loops first |
| Copying Google's full SRE model on day one | Heavy process with little benefit | Start with one SLO and one budget policy |
| Gating every deploy on the budget with no override | Teams cannot ship the fix that helps | Let marked reliability fixes skip the gate |

---

## 10. Interview Questions on This Topic

This question appears in almost every SRE interview and many DevOps ones. Interviewers want the relationship, not a list of differences.

| Question | What a strong answer includes |
|---|---|
| What is the difference between SRE and DevOps? | DevOps is culture and practices; SRE implements them with SLOs, error budgets and toil limits |
| What does class SRE implements DevOps mean? | DevOps is the interface of values; SRE is one concrete implementation |
| How do you measure DevOps success? | The four DORA metrics, with real examples |
| How do SRE practices change release decisions? | Error budget policy, canaries and burn rate alerts |
| Would you create a separate SRE team? | Depends on size; avoid a new silo; share on call and start with practices |

#### A weak answer and a strong one

> DevOps engineers build CI/CD pipelines and SREs do monitoring and handle incidents.

> DevOps is a culture that removes the wall between dev and ops, measured with DORA metrics. SRE is Google's concrete way of doing it: SLOs define reliability, error budgets decide when to slow down, and toil is capped and automated. In my last team we deployed 20 times a day but had an 18% change failure rate. Adding SLOs, a budget gate and canaries brought it to 6% without slowing delivery.

The strong answer explains the relationship, names how each is measured and shows a real before and after.

---

## 11. Try This Today

Measure both sides for one of your own projects, for free, in under an hour.

- **DORA:** if you deploy with GitHub Actions, run the `gh run list` command from section 2 on your repository to get deployment frequency.
- **SLO:** write one SLI and one SLO for the same project, such as 99.5% of health checks passing over 30 days.
- **Gate:** copy the budget script into a test repository and run `shellcheck` on it, then point it at a local Prometheus started with Docker.
- **Read:** the free "Introduction" chapter of The Site Reliability Workbook at sre.google, which explains how SRE relates to DevOps.

---

## 12. Key Takeaways

- DevOps and SRE come from the same pain: dev wanting change and ops wanting stability.
- DevOps is a culture and set of practices; SRE is one concrete, engineering led way to implement it.
- DevOps success is measured with DORA metrics; SRE adds SLIs, SLOs, error budgets and toil limits.
- The best teams combine them: a fast pipeline plus an error budget gate and canary releases.
- Avoid turning SRE into a new silo; share on call and keep reliability everyone's job.
- Next up is **SRE Principles**, which walks through the core principles behind SRE, from embracing risk to eliminating toil and keeping things simple.
