# Alert Fatigue

*Monitoring & Logging › Alerting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-alert-fatigue

Advik was on the platform team at a payroll software company in Pune that runs salary processing for about 300 client companies. On call worked in week long shifts across four engineers. In the last week of October, the busiest week of the month for payroll, Advik's phone received 412 pages. 63 of them came between midnight and 6 AM. Most were CPU spikes, pods restarting once and recovering, and disk warnings on build servers.

On the 28th at 4:10 AM came page number 37 of the night: `PayrollQueueBacklog`. Advik acknowledged it half asleep, the same way the previous 36 had been acknowledged, and went back to sleep. This one was real. A worker had stuck, and by 9 AM salary files for about 2,100 employees at 14 client companies had missed the bank's morning cut off. Nobody had been careless in a normal sense. The alerts had trained the on call engineer to ignore them. That is **alert fatigue**.

![Map of this topic. A black header node reads Alert Fatigue and points to six parts. What it is: too many pages and no trust. The page test: urgent and actionable. Measuring noise: pages and the actionable ratio. Fixing rules: symptoms, the for field and owners. Alertmanager tools: group, inhibit and silence. And Advik's rotation together with interviews.](../images/monitoring-logging-alert-fatigue/1796026013075-689218006.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Alert Fatigue Is

> 💡 **In one line**
> 
> Alert fatigue is what happens when engineers receive so many alerts, most of them not needing any action, that they stop trusting and reading them, so the rare alert that really matters gets ignored or handled too late.

Alert fatigue is a human problem caused by a technical one. Each noisy rule looks harmless on its own. Put 200 of them together and the on call engineer learns a simple lesson: when the phone buzzes, it is probably nothing. People start acknowledging pages from the lock screen, muting Slack channels and setting email filters. The monitoring is still running, but nobody is really listening.

The cost is not only missed incidents. Constant night pages hurt sleep and health, slow down day work, and are one of the most common reasons good engineers leave on call heavy teams.

> A page that does not need action is not harmless. It spends trust you will need later.

---

## 2. How the Fatigue Cycle Builds

![A loop drawn top to bottom. Too many alerts, about 400 pages a week. Most need no action, so people acknowledge and go back to sleep. Trust drops, shown in yellow, and pages get acknowledged unread. A real alert is ignored and the outage grows, shown in black. After the outage, more rules are added just in case. An arrow goes back to the top, too many alerts.](../images/monitoring-logging-alert-fatigue/1796026013827-156840699.png)

*Every missed incident tempts the team to add more alerts, which makes the next miss more likely.*

The cruel part is the last step. After an outage, the natural reaction is to add another alert so it never happens again. If that alert is also noisy, the pile grows and trust drops further. Breaking the cycle means removing and fixing alerts, not only adding them.

#### The usual sources of noise

| Noisy pattern | Why it is noise | Better approach |
|---|---|---|
| Alerting on causes like CPU or memory | High CPU often hurts nobody | Alert on symptoms users feel: errors, latency, failed jobs |
| Very short or no for duration | A 30 second spike pages someone | Use for: 5m to 15m and keep_firing_for against flapping |
| One alert per pod or instance | One problem sends 40 pages | Group by service in Alertmanager |
| Warnings sent to the pager | Things that can wait wake people up | Send warnings to chat or tickets |
| No owner on the rule | Nobody feels allowed to fix or delete it | Add a team label and review alerts regularly |
| Alerts during planned work | Deploys and patching trigger pages | Create silences before maintenance |

---

## 3. Measuring the Noise First

You cannot fix what you have not counted. Start with a week of data and these numbers.

| Number | How to get it | Healthy range for most teams |
|---|---|---|
| Pages per on call shift | Paging tool analytics or Alertmanager metrics | A handful per week, not hundreds |
| Actionable ratio | Mark each page: did anyone need to do something? | Most pages should be actionable |
| Night pages | Pages between midnight and 7 AM | Rare, and each one reviewed |
| Top noisy alerts | Count by alertname | Usually 5 to 10 rules cause most pages |
| Time to acknowledge | Paging tool reports | Rising times often mean fatigue |

Alertmanager and Prometheus already have the raw numbers. Run these in the Prometheus UI.

```plaintext
sum(increase(alertmanager_notifications_total{integration="pagerduty"}[7d]))

topk(5, sum by (alertname) (count_over_time(ALERTS{alertstate="firing"}[7d])))
```

*The first counts notifications sent to PagerDuty in 7 days. The second ranks alerts by how long they spent firing, counted in rule evaluation samples.*

On Advik's Prometheus the output looked like this; your numbers will differ.

```plaintext
{}  412

{alertname="HighCPU"}             11520
{alertname="KubePodRestarted"}     8204
{alertname="BuildDiskWarning"}     6911
{alertname="HighMemory"}           4380
{alertname="CertExpiry30Days"}     2016
```

Five rules made up most of the noise, and none of them was the queue backlog alert that actually mattered.

---

## 4. The Test Every Page Must Pass

![Decision tree for any alert. A black node reads alert fires. A yellow question asks whether users are hurt or about to be. If no, it becomes a ticket or a dashboard, or the rule is deleted, shown in grey. If yes, a second yellow question asks whether it needs a human in the next hour. If no, it becomes a ticket or an automatic fix handled in work hours, shown in white. If yes, it is a page with a runbook to the owner team's on call, shown in black.](../images/monitoring-logging-alert-fatigue/1796026014463-401155590.png)

*Only alerts that pass both questions are allowed to page.*

The Google SRE book makes the same point in its own words: a page should mean something urgent that needs human judgment. A simple checklist helps when you review each alert.

- **Urgent:** if this waits until 10 AM, will users or money be hurt?
- **Actionable:** is there something a human can do right now, written in a runbook?
- **Real impact:** does it describe a symptom users feel, not just an internal number?
- **Owned:** does a team label say exactly who gets it and who maintains it?

---

## 5. Fixing Noisy Rules

Here is Advik's loudest rule before the cleanup. It paged on any node above 80 percent CPU for one minute.

```yaml
groups:
  - name: node
    rules:
      - alert: HighCPU
        expr: 100 * (1 - avg by (instance) (rate(node_cpu_seconds_total{mode="idle"}[1m]))) > 80
        for: 1m
        labels:
          severity: critical
```

*Before: a cause based alert, a one minute window and critical severity.*

And after. The page now fires on a symptom users feel, slow payroll APIs, and the CPU rule became a low urgency info alert that opens a ticket.

```yaml
groups:
  - name: payroll
    rules:
      - alert: PayrollAPISlow
        expr: |
          histogram_quantile(0.95,
            sum by (le) (rate(http_request_duration_seconds_bucket{job="payroll-api"}[5m]))
          ) > 1.5
        for: 10m
        keep_firing_for: 10m
        labels:
          severity: critical
          team: payroll
        annotations:
          summary: "p95 latency on payroll-api is above 1.5s for 10 minutes"
          runbook_url: "https://wiki.example.in/runbooks/payroll-api-slow"
      - alert: NodeCPUSaturated
        expr: 100 * (1 - avg by (instance) (rate(node_cpu_seconds_total{mode="idle"}[5m]))) > 90
        for: 30m
        labels:
          severity: info
          team: platform
        annotations:
          summary: "{{ $labels.instance }} CPU above 90 percent for 30 minutes"
```

*After: a symptom based page with a runbook and an owner, plus a CPU rule that only creates a ticket.*

- **for: 10m:** the condition must hold for 10 minutes before firing, so short spikes are ignored.
- **keep_firing_for: 10m:** stops a value that hovers around the line from firing and resolving over and over.
- **severity: info:** routes to tickets, so the CPU trend is still tracked without waking anyone.
- **runbook_url:** makes the page actionable by linking the first steps.

For the most important user facing services, the strongest fix is an SLO burn rate alert, covered in the Alert Thresholds topic. It pages only when you are spending your error budget fast enough to break your promise to users.

---

## 6. Using Alertmanager to Cut Noise

Some noise is not the rule's fault. One database failure can make 30 other alerts fire. Alertmanager has three tools for this.

```yaml
route:
  receiver: platform-tickets
  group_by: ['alertname', 'service']
  group_wait: 30s
  group_interval: 5m
  repeat_interval: 4h
  routes:
    - matchers:
        - severity="critical"
      receiver: payroll-pager
    - matchers:
        - severity="warning"
      receiver: payroll-slack

inhibit_rules:
  - source_matchers:
      - alertname="PayrollDBDown"
    target_matchers:
      - service="payroll"
    equal: ['cluster']

receivers:
  - name: payroll-pager
    pagerduty_configs:
      - routing_key_file: /etc/alertmanager/secrets/pd-payroll-key
  - name: payroll-slack
    slack_configs:
      - api_url_file: /etc/alertmanager/secrets/slack-webhook
        channel: '#payroll-alerts'
  - name: platform-tickets
    webhook_configs:
      - url: 'http://ticket-bot.monitoring.svc:8080/alerts'
```

*Group per service, route by severity and inhibit payroll alerts while the database itself is down.*

- **Grouping:** `group_by` turns 40 pod alerts into one notification per alert name and service.
- **Routing by severity:** only critical alerts reach the pager; warnings go to Slack and the rest become tickets.
- **Inhibition:** while `PayrollDBDown` fires, other payroll alerts in the same cluster stay quiet, because they are side effects.

The third tool is a **silence** for planned work. Create it before you start, with a reason anyone can read.

```bash
amtool silence add \
  --alertmanager.url=http://localhost:9093 \
  --author=advik \
  --duration=1h \
  --comment="Payroll DB patching, change CHG-2291" \
  service=payroll-db
```

*A one hour silence for alerts on one service. It expires on its own, so nobody forgets to turn alerts back on.*

```plaintext
6c1f0a9e-3b52-4d7e-9a18-2e4b7c90d531
```

> **Note**
> 
> Never silence an alert forever to make it go away. If it is noise, fix or delete the rule. A permanent silence hides the rule from the next person who needs to understand it.

---

## 7. The Weekly Alert Review

Tools help, but alert fatigue comes back unless someone owns it. The habit that works best is a short weekly review, about 30 minutes, run by the person coming off on call.

| Decision | When to use it | Example |
|---|---|---|
| Delete | Nobody acted on it in a month and it guards nothing important | BuildDiskWarning on a CI server that cleans itself |
| Tune | Real problem, wrong threshold or window | Latency page moved from 1 minute to 10 minutes |
| Downgrade | Real but not urgent | Certificate expiry in 30 days becomes a ticket |
| Automate | The fix is always the same command | Restart a stuck worker with a Kubernetes liveness probe |
| Keep | Urgent, actionable and it caught something real | Payroll queue backlog during salary week |

> 💡 **Make noise visible**
> 
> Put two numbers on the team dashboard: pages per week and the percentage that needed action. When everyone can see the trend, deleting a useless alert stops feeling risky and starts feeling like progress.

---

## 8. Advik's Rotation, Replayed Properly

After the missed salary files, Advik took two weeks to clean up alerting with the team.

1. **Counted the noise:** 412 pages in one week, with only 19 needing any action.
2. **Ranked the top offenders:** five rules caused about 70 percent of all pages.
3. **Applied the page test:** 41 rules were deleted, 38 were downgraded to tickets and 12 were tuned.
4. **Moved pages to symptoms:** payroll API latency, failed salary jobs and queue backlog age now page; raw CPU does not.
5. **Used Alertmanager properly:** grouping by service, an inhibit rule for database outages and silences for patching.
6. **Started the weekly review:** every page from the last shift is marked actionable or not.

The next month's salary week had 23 pages in total, and 20 of them needed action. At 3:50 AM on the 27th, `PayrollQueueBacklog` fired again. This time it was the only page of the night, so the on call engineer read it, followed the runbook, restarted the stuck worker and had the backlog cleared by 4:15 AM. Every salary file reached the bank before the cut off.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: fewer, better alerts catch more real problems because people trust them.
- Reality: deleting a rule nobody acts on is a safety improvement, not a risk.
- Reality: CPU and memory belong on dashboards and tickets; users feel errors and latency.
- Reality: fatigue is a system problem; fix the alerts, not the person on call.

**❌ Cons**

- Myth: more alerts means better coverage.
- Myth: deleting an alert is dangerous, so keep everything just in case.
- Myth: every resource metric needs a page.
- Myth: a tired engineer who misses a page simply needs to be more careful.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Adding a new page after every incident | The noise pile grows and the next miss is more likely | Ask whether a better existing alert or a dashboard covers it |
| Copying community alert packs as is | Hundreds of generic rules page for things you do not care about | Start with a few symptom alerts and route the rest to tickets |
| Permanent silences | Rules are hidden instead of fixed | Fix or delete the rule; silences should expire |
| No review after a noisy shift | The same alerts wake the next person | Review every page weekly and decide delete, tune, downgrade or keep |
| Same severity for everything | The pager cannot tell urgent from routine | Use critical, warning and info with routes for each |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is alert fatigue and why is it dangerous? | Too many non actionable alerts, lost trust, real pages ignored, burnout |
| How do you measure alerting noise? | Pages per shift, actionable ratio, night pages, top alerts by count |
| What makes an alert worth paging for? | Urgent, actionable, symptom based, owned, has a runbook |
| How does Alertmanager reduce noise? | Grouping, inhibition, silences, routing warnings away from the pager |
| Your team gets 300 pages a week. What do you do first? | Count and rank them, apply the page test, delete and downgrade, then review weekly |

#### A weak answer and a strong one

> Alert fatigue is when there are too many alerts. We would just increase the thresholds so fewer alerts fire.

> Alert fatigue is when most pages need no action, so people stop trusting them and miss the real ones. I would first measure pages per shift and the actionable ratio, then rank alerts by count. Usually a few rules cause most of the noise. Each one goes through a simple test: are users hurt, and does a human need to act within the hour? If not, it becomes a ticket or gets deleted. Then I would use grouping and inhibition in Alertmanager and start a weekly review so it does not creep back.

The strong answer starts with data, gives a clear rule for what may page, and ends with a habit that keeps the fix in place.

---

## 11. Try This Today

Audit the alerts you already have, or practise on a local setup, in under an hour.

- **Run a local stack:** start Prometheus, node exporter and Alertmanager with Docker, all free.
- **Write two rules:** one noisy rule (CPU above 20 percent for 30 seconds) and one symptom rule with `for: 10m`.
- **Watch the difference:** run a short CPU load with `yes > /dev/null` for a minute, stop it, and see which rule fires.
- **Count firing time:** run the `count_over_time(ALERTS{alertstate="firing"}[1h])` query and compare the two rules.
- **Practise the review:** for each alert in your own team's list, write delete, tune, downgrade, automate or keep.

---

## 12. Key Takeaways

- Alert fatigue means people stop trusting alerts because most of them need no action.
- Measure first: pages per shift, actionable ratio, night pages and the noisiest rules.
- Only page when users are hurt or about to be and a human must act within the hour.
- Alert on symptoms, use for and keep_firing_for, and add owners and runbooks.
- Grouping, inhibition and expiring silences in Alertmanager remove duplicate noise.
- A short weekly review keeps alerting clean after the big cleanup.
- Next up is **Escalation Policies**, which covers what happens when a page is not acknowledged and how it moves to the next person in time.
