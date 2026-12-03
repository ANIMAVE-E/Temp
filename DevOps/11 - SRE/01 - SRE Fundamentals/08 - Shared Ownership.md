# Shared Ownership

*SRE › SRE Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-shared-ownership

Ishaan was an SRE at an insurance tech company in Gurugram. Five development teams built 14 services, and a separate six person operations team watched all of them from a small NOC room. When something broke, the operations team got paged. The developers usually found out on Monday, if at all.

In July, a new release of `claims-api` brought a slow memory leak. Every night around 1 AM the service ran out of memory, and the operations engineer on shift restarted it. This went on for five weeks, about 35 restarts, and nobody told the claims developers because "restarting it works". Then heavy monsoon rain in Mumbai brought a surge of motor claims. The leak now hit every few hours. `claims-api` crashed four times in one day and about 18,000 claim submissions were delayed.

In the review, a claims developer said, honestly, "We had no idea it was restarting every night." The operations team was handling 140 pages a month, most of them for code they had never seen. Ishaan realised the problem was not a bad engineer. It was a wall between the people who build and the people who run.

![Map of this topic. A black header node, Shared Ownership, points to a dashed box of six parts. What it means, build it and help run it. The wall problem, pain lands on others. Three models, ops, devs or both. Who owns what, dev, SRE and shared. Ownership in config, the service catalog and alert routing. And interview questions, what they really ask.](../images/sre-shared-ownership/1796026918078-682770541.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Shared Ownership Means

> 💡 **In one line**
> 
> Shared ownership means the developers who build a service and the SREs who support it are jointly responsible for how it behaves in production, sharing its on call, its SLO and the work of fixing what breaks.

The idea is often summed up as "you build it, you run it", a phrase popularised by Amazon's CTO Werner Vogels in a 2006 interview. SRE adds a balance to it: developers do not run their services alone, and SREs do not run them alone either. Both sides carry the pager, look at the same SLO and own the follow up work after incidents.

The point is a feedback loop. When the person who wrote the code feels its failures, the next version gets better. When that person never hears about failures, the same bugs keep shipping.

---

## 2. The Problem With a Wall Between Dev and Ops

In the old model, developers write code and "throw it over the wall" to an operations team. Each side does its job, but the incentives point in different directions.

|  | Developers behind the wall | Operations in front of the wall |
|---|---|---|
| Measured on | Features shipped | Uptime and tickets closed |
| Feels outages | Rarely, second hand | Every night, first hand |
| Typical reaction to a bug | "It works on my machine" | "Just restart it again" |
| Knowledge of the code | Deep | Almost none |
| Result for claims-api | Kept shipping the leak | 35 restarts in five weeks |

Nobody is lazy here. The developers cannot fix what they never see, and the operations team cannot fix code they do not know. The wall turns a two day bug fix into five weeks of toil.

---

## 3. Three Ownership Models

Companies land somewhere on this range. There is no single right answer for every company, but the middle model is what most SRE teams aim for.

| Model | Who carries the pager | Strengths | Weak spots |
|---|---|---|---|
| Separate ops team | Ops only | Developers stay focused on features | Slow feedback, ops burnout, repeat incidents |
| Developers run it alone | Each dev team | Fastest feedback, strong ownership | Every team reinvents monitoring and on call practice |
| Shared ownership with SRE | Developers and SREs in one rotation or with clear escalation | Fast feedback plus shared tooling and reliability skills | Needs clear agreements on who does what |

Google's SRE book describes one strong form of the middle model. SREs cap operational work at 50% of their time. When a service creates more operational load than that, the extra pages and tickets go back to the development team. If a service stays unhealthy, SREs can hand the pager back entirely until it improves. That rule keeps the incentives honest on both sides.

---

## 4. Who Owns What

Shared ownership does not mean everyone owns everything. That turns into nobody owning anything. Ishaan wrote down a clear split for each service.

![A black node, claims-api in production, branches into two owners side by side. The dev team owns the code, the alerts and the runbooks. The SRE team owns the platform, the tooling and reviews. Both point down to a yellow node, shared by both: the SLO, the error budget and on call. That leads to a black node, shared follow up through blameless postmortems.](../images/sre-shared-ownership/1796026919746-100692178.png)

*Clear lines, with the most important things in the shared middle.*

| Area | Owner | What it looks like |
|---|---|---|
| Application code and its bugs | Dev team | Fixes land in the team's own backlog |
| Service alerts and runbooks | Dev team, reviewed by SRE | Alert rules live in the service repository |
| SLO and error budget | Shared | Agreed together, reviewed every month |
| On call rotation | Shared | Developers and an SRE in the same schedule |
| Postmortems | Shared | Blameless, with action items owned by name |
| Platform, monitoring stack, CI/CD | SRE team | Kubernetes, Prometheus, deploy pipelines |
| Production readiness review | SRE team leads, dev team prepares | A checklist before a service gets SRE support |

> **Note**
> 
> A production readiness review is a short checklist an SRE team works through with a dev team before taking a service on: SLOs defined, dashboards and alerts in place, runbooks written, load tested, rollback tested.

---

## 5. Making Ownership Visible

Ownership written only in a wiki goes stale. Ishaan put it where the tools can read it. First, a `CODEOWNERS` file in the service repository makes GitHub ask the right people to review changes.

```plaintext
/services/claims-api/        @example-org/claims-dev
/deploy/claims-api/          @example-org/claims-dev @example-org/sre
/alerts/claims-api.yml       @example-org/claims-dev @example-org/sre
```

*.github/CODEOWNERS. Code changes request a review from claims developers. Deployment and alert changes request reviews from both claims developers and SREs, and branch protection can make a code owner approval mandatory.*

Second, every service got an entry in the company's Backstage service catalog. Anyone looking at an alert can now find the owning team, the runbook and the on call schedule in one place.

```yaml
apiVersion: backstage.io/v1alpha1
kind: Component
metadata:
  name: claims-api
  description: Accepts and tracks motor insurance claims
  annotations:
    pagerduty.com/service-id: P7KQ2ZD
  links:
    - url: https://runbooks.example.internal/claims-api
      title: Runbook
spec:
  type: service
  lifecycle: production
  owner: group:claims-team
  system: claims
```

*catalog-info.yaml in the repository root. `spec.owner` names the owning group, and the PagerDuty annotation links the catalog page to the right on call service.*

---

## 6. Routing Alerts to the Owning Team

The most important change was where pages go. Each alert rule carries a `team` label, and Alertmanager sends it to that team's on call rotation instead of a shared ops queue.

```yaml
groups:
  - name: claims-api
    rules:
      - alert: ClaimsApiHighErrorRate
        expr: |
          sum(rate(http_requests_total{service="claims-api",code=~"5.."}[5m]))
            /
          sum(rate(http_requests_total{service="claims-api"}[5m])) > 0.02
        for: 10m
        labels:
          severity: page
          team: claims
        annotations:
          summary: "claims-api is failing more than 2% of requests"
          runbook_url: "https://runbooks.example.internal/claims-api"
```

*A Prometheus alert rule kept in the claims repository. The team label decides who gets paged.*

```yaml
route:
  receiver: sre-default
  group_by: [alertname, service]
  routes:
    - matchers:
        - team="claims"
      receiver: claims-oncall
    - matchers:
        - team="payments"
      receiver: payments-oncall

receivers:
  - name: sre-default
    pagerduty_configs:
      - routing_key_file: /etc/alertmanager/secrets/sre-default.key
  - name: claims-oncall
    pagerduty_configs:
      - routing_key_file: /etc/alertmanager/secrets/claims.key
  - name: payments-oncall
    pagerduty_configs:
      - routing_key_file: /etc/alertmanager/secrets/payments.key
```

*alertmanager.yml. Alerts with team=claims go to the claims rotation. Anything without a known team falls back to the SRE default receiver.*

Before shipping a routing change, test it with `amtool`, which ships with Alertmanager.

```bash
amtool config routes test --config.file=alertmanager.yml team=claims severity=page
amtool config routes test --config.file=alertmanager.yml team=unknown
```

*Each command prints the receiver an alert with those labels would reach.*

```plaintext
claims-oncall
sre-default
```

![Alert flow in two rows. Top row from left to right: an alert fires with the label team equals claims. The Alertmanager route matches the team label, in yellow. The claims on call, a developer plus an SRE, in yellow. Bottom row: fix and postmortem, where the owners see their own bug. Then action items land in the claims backlog, shown in black.](../images/sre-shared-ownership/1796026918927-504670954.png)

*The page reaches the people who can fix the cause, and the follow up lands in their own backlog.*

---

## 7. Ishaan's Rollout, Done Properly

Ishaan did not flip everything in one day. The change went team by team over one quarter, starting with claims.

1. **Agree the split:** each dev team signed off on the ownership table for its services.
2. **Label every alert:** all alert rules moved into service repositories with a `team` label.
3. **Mixed rotation:** claims developers joined a weekly rotation with one SRE as secondary, and the company paid an on call allowance.
4. **Shared SLO:** claims-api got a 99.9% success SLO, and the error budget was reviewed by both teams every month.
5. **Blameless postmortems:** every page that woke someone up got a short review with named owners for action items.
6. **Measure:** pages per month, repeat incidents and time to fix were tracked on one dashboard.

The memory leak was the first win. Two days after claims developers joined the rotation, the developer on call got the 1 AM page, took a heap dump and found a cache that never evicted old entries. The fix shipped the next afternoon. By the end of the quarter, total pages fell from 140 to 38 a month, and four of the six operations engineers had moved into SRE roles working with dev teams.

> 💡 **What changed**
> 
> The people were the same and the code was the same. What changed was who heard the alarm. Once the people who wrote claims-api felt its failures, a five week problem became a two day fix.

---

## 8. Common Myths

**✅ Pros**

- Reality: SREs still own the platform, tooling and reviews; developers own their code in production.
- Reality: good rotations have runbooks, a secondary SRE and pay for on call time.
- Reality: noisy alerts get fixed fastest once their authors are the ones being woken up.
- Reality: it is a working agreement with clear lines, not "everyone owns everything".

**❌ Cons**

- Myth: shared ownership means SREs are no longer needed.
- Myth: putting developers on call is a punishment.
- Myth: developers on call will drown in pages.
- Myth: shared ownership means nobody is specifically responsible.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Adding developers to a noisy rotation | They burn out and resent on call | Cut noisy alerts and write runbooks first |
| No written ownership split | Every problem becomes a debate about whose it is | Agree an ownership table per service |
| One shared alert channel for all teams | Pages reach people who cannot fix them | Route by team label in Alertmanager |
| Postmortems that blame a person | People hide mistakes next time | Run blameless reviews focused on systems |
| Unpaid, unlimited on call | Good engineers leave | Pay an allowance and keep rotations a fair size |

---

## 10. Interview Questions on This Topic

Interviewers ask about shared ownership to see whether you understand culture, not just tools.

| Question | What a strong answer includes |
|---|---|
| What does "you build it, you run it" mean? | Builders feel production pain, faster feedback, better code |
| How does SRE share ownership with devs? | Shared SLO and error budget, mixed on call, 50% ops cap, handing work back |
| How do you route alerts to the right team? | Team labels on alerts, Alertmanager routes, a default receiver, tested with amtool |
| What is a production readiness review? | A checklist before SRE support: SLOs, alerts, runbooks, load and rollback tests |
| How do you keep on call humane? | Fair rotation size, runbooks, secondary support, pay, alert hygiene |

#### A weak answer and a strong one

> Shared ownership means developers also do on call, so the ops team has less work.

> Shared ownership means developers and SREs are jointly responsible for a service in production. The dev team owns code, alerts and runbooks, SRE owns the platform and tooling, and the SLO, error budget and on call are shared. At my last company we routed alerts by a team label in Alertmanager and put developers in a rotation with an SRE as secondary. A memory leak that operations had been restarting nightly for five weeks was fixed two days later, and pages fell from 140 to 38 a month.

The strong answer draws clear lines, names the mechanism and shows a measured result.

---

## 11. Try This Today

This exercise is free and takes about 40 minutes on your laptop.

- **Write an ownership table:** for one service you work on or a side project: list code, alerts, runbooks, SLO, on call and platform, and name an owner for each.
- **Add a CODEOWNERS file:** to a free GitHub repository and open a pull request to see the review request appear.
- **Get amtool:** download the Alertmanager release for your OS from the Prometheus downloads page; amtool is inside the archive.
- **Test routing:** save the `alertmanager.yml` from section 6 and run `amtool config routes test` with different team labels.
- **Reflect:** for your current team, write down who actually gets paged for code you wrote, and how long it takes you to hear about it.

---

## 12. Key Takeaways

- Shared ownership puts builders and SREs on the same side of production: shared on call, shared SLO, shared follow up.
- A wall between dev and ops turns quick bug fixes into weeks of toil because the people who can fix the cause never feel it.
- Write down a clear ownership split; "everyone owns it" means nobody does.
- Make ownership visible in tools with CODEOWNERS, a service catalog and alerts routed by team label.
- Keep on call humane with runbooks, a secondary SRE, fair rotations and pay.
- Next up is **Reliability**, which starts the next module by defining what reliability really means and how to measure it.
