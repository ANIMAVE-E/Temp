# On-Call

*SRE › Incident Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-on-call

Ahana was one of five backend engineers at a grocery delivery startup in Hyderabad that ran 9 dark stores across the city. On call there meant one person carried the pager for seven straight days, with no backup. In Ahana's first full week the pager went off 61 times. Thirty eight of those pages came between 10 PM and 7 AM, and 52 of them were warnings like "CPU above 85%" or "disk at 80%" that cleared on their own within ten minutes.

On Thursday night, after the fifth page since midnight, Ahana put the phone on silent for what was meant to be twenty minutes of sleep. At 3:20 AM the payment gateway started rejecting callbacks. The page fired, nobody acknowledged it, and there was no secondary to catch it. For 47 minutes orders were charged but never confirmed. About 1,900 customers were affected, and the company refunded close to ₹6.8 lakh. The postmortem did not blame Ahana. It blamed the way on call was set up, and Ahana was asked to redesign it.

![Map of this topic. A black header node reads On-Call and points to a dashed box with six parts. What on call means, owning a shift. Rotation models, weekly or split. How a page arrives, rules, routes and the pager. What should page, urgent and actionable. A healthy shift, from handover to handoff. And interview questions, what they really ask.](../images/sre-on-call/1796026733179-538646594.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What On-Call Actually Is

> 💡 **In one line**
> 
> On call is a scheduled duty where a named engineer is reachable at all times during a shift, responds to production alerts within an agreed time, and owns the first response until the problem is handed over or fixed.

Being on call does not mean fixing every bug in the system alone. It means you are the first responder. You acknowledge the page, find out how bad it is, stop the bleeding with a rollback, failover or restart, and pull in more people when needed. Deep fixes usually happen later, in working hours.

Every on call setup has three parts: a **schedule** that says who is on call when, an **alerting pipeline** that decides what deserves a page, and **agreed response times**, such as acknowledging a page within 5 minutes and starting work within 15. If any one of these is missing, you get Ahana's Thursday night.

---

## 2. Rotation Models

A rotation is the repeating pattern of who carries the pager. The right model depends on team size and where the team sits.

| Model | How it works | Good for | Watch out for |
|---|---|---|---|
| Weekly primary and secondary | One primary and one backup for 7 days, then the next pair | Teams of 6 or more in one city | Long weeks if the alert volume is high |
| Split day and night | Day shift 9 AM to 9 PM, night shift for the rest, different people | Busy services with many night pages | Night shifts need lighter daytime work |
| Follow the sun | Teams in different time zones cover their own daytime | Companies with teams in India, Europe and the US | Clean handoffs between regions |
| Business hours only | Pager active only in office hours, nights go to a ticket queue | Internal tools and batch systems | Only works if nothing urgent breaks at night |

The Google SRE book suggests at least eight engineers for a single site rotation, so each person is on call roughly one week in eight, and it caps on call at about 25% of an SRE's time. Small teams rarely hit eight, but the idea holds: if the same three people are on call every other week, burnout is a matter of time.

---

## 3. How a Page Reaches You

A page is not a magic phone call. It is the end of a pipeline, and every step can be tuned.

![Flow of a page from top to bottom. A white node: the Prometheus rule fires with the label severity page. Alertmanager groups and routes it. A yellow node: the paging tool looks up who is on call. A yellow node: the primary is paged by push, SMS and phone call. If the primary acknowledges within 5 minutes, the flow goes to a black node: the responder works the incident with the runbook and sends updates. If there is no acknowledgement, the secondary is paged and the backup takes over, which also leads to working the incident.](../images/sre-on-call/1796026733877-717132774.png)

*The secondary only matters when the primary cannot answer. That one arrow would have saved Ahana's Thursday.*

Here is the Alertmanager routing Ahana set up. Anything labelled `severity="page"` goes to PagerDuty, which knows the schedule. Anything labelled `ticket` goes to Slack, and only during office hours in India.

```yaml
route:
  receiver: slack-alerts
  group_by: ["alertname", "service"]
  group_wait: 30s
  group_interval: 5m
  repeat_interval: 4h
  routes:
    - matchers:
        - severity="page"
      receiver: pagerduty-orders
      repeat_interval: 1h
    - matchers:
        - severity="ticket"
      receiver: slack-alerts
      active_time_intervals:
        - office-hours

time_intervals:
  - name: office-hours
    time_intervals:
      - weekdays: ["monday:friday"]
        times:
          - start_time: "09:30"
            end_time: "18:30"
        location: "Asia/Kolkata"

receivers:
  - name: pagerduty-orders
    pagerduty_configs:
      - routing_key_file: /etc/alertmanager/secrets/pd-orders-key
        send_resolved: true
  - name: slack-alerts
    slack_configs:
      - api_url_file: /etc/alertmanager/secrets/slack-webhook
        channel: "#orders-alerts"
        send_resolved: true
```

*alertmanager.yml: pages go to the paging tool, tickets go to Slack during office hours.*

- **group_by:** bundles alerts with the same name and service into one notification, so 20 failing pods make one page, not 20.
- **group_wait:** waits 30 seconds before the first notification so related alerts can join the group.
- **repeat_interval:** re-sends a still firing page every hour instead of every 4 hours.
- **active_time_intervals:** only delivers ticket alerts inside the office-hours window, Monday to Friday, in Asia/Kolkata time. Outside it they are held until the window opens.
- **routing_key_file:** reads the PagerDuty integration key from a file, so the secret never sits in the config itself.

You can check where an alert would go before trusting it at 3 AM. The `amtool` binary ships with Alertmanager.

```bash
amtool config routes test --config.file=alertmanager.yml severity=page service=orders
amtool config routes test --config.file=alertmanager.yml severity=ticket service=platform
```

*Test the routing tree with sample labels.*

```plaintext
pagerduty-orders
slack-alerts
```

*Each command prints the receiver that would get the alert.*

---

## 4. What Should Page a Human

Ahana's old setup paged on causes: high CPU, a disk at 80%, one pod restarting. The new rule was simple. A page must be **urgent**, **actionable** and tied to **user impact**. If the honest response is "I will look tomorrow", it is a ticket, not a page.

```yaml
groups:
  - name: orders-oncall
    rules:
      - alert: OrdersHighErrorRate
        expr: |
          sum(rate(http_requests_total{service="orders",code=~"5.."}[5m]))
            / sum(rate(http_requests_total{service="orders"}[5m])) > 0.02
        for: 5m
        labels:
          severity: page
          service: orders
        annotations:
          summary: "Orders API 5xx above 2% for 5 minutes"
          runbook_url: "https://wiki.example.in/runbooks/orders-5xx"
      - alert: NodeDiskFillingSlowly
        expr: predict_linear(node_filesystem_avail_bytes{mountpoint="/"}[6h], 3 * 24 * 3600) < 0
        for: 30m
        labels:
          severity: ticket
          service: platform
        annotations:
          summary: "Root disk on {{ $labels.instance }} will fill within 3 days"
```

*Prometheus rules: one symptom based page, one slow problem sent as a ticket.*

The first rule pages only when customers are actually getting errors, and only after 5 minutes so a short blip does not wake anyone. It carries a `runbook_url`, so the person paged knows where to start. The second rule uses `predict_linear` to spot a disk that will fill in three days. That is real, but nobody needs to be woken for it.

| Signal | Page or ticket | Why |
|---|---|---|
| Checkout error rate above 2% for 5 minutes | Page | Customers are failing right now |
| Payment callbacks failing | Page | Money taken without orders, grows every minute |
| One pod restarted twice | Ticket | Kubernetes recovered it, no user impact |
| CPU at 85% for 10 minutes | Ticket or nothing | A cause, not a symptom; latency alerts cover the impact |
| TLS certificate expires in 14 days | Ticket | Real, but there is plenty of time |

---

## 5. A Healthy Shift, Start to Finish

A good on call shift has a shape. It starts with context and ends with a written handoff, so nothing falls between two people.

![Two rows showing one on call shift. Top row from left to right: handover, read the notes. Test the pager, ring the phone. Respond, highlighted in yellow: acknowledge and mitigate. An arrow drops to the second row: daytime work, highlighted in yellow, fixing noisy alerts. Then the handoff note, what is still open. Then a black node: the weekly review, pages discussed as a team.](../images/sre-on-call/1796026734774-319394878.png)

*The shift does not end when the pager goes quiet. It ends with a handoff note and a review.*

1. **Handover:** read the previous handoff note and check open incidents and silenced alerts.
2. **Test the pager:** send a test notification from the paging tool and confirm the phone actually rings through Do Not Disturb.
3. **Respond:** acknowledge within the agreed 5 minutes, check impact, mitigate first, then tell people in the incident channel.
4. **Log as you go:** a timestamped line in the channel for each action, because memory at 3 AM is not reliable.
5. **Use quiet hours:** when nothing is firing, fix the noisiest alert from the shift instead of feature work.
6. **Hand off:** write a short note with pages received, what is still open and anything the next person should watch.

```plaintext
On call handoff: orders team, Mon 9:30 AM
Pages this week: 6 (2 at night)
Open: payment callback retries still slow for one bank, ticket ORD-482
Silenced: NodeDiskFillingSlowly on store-db-3 until Wed, disk resize scheduled
Changed: OrdersHighErrorRate threshold 1% to 2% after review
Watch: Diwali sale traffic test on Thursday 4 PM
```

*A handoff note Ahana's team now posts in Slack. Short, factual and searchable.*

---

## 6. Measuring On-Call Health

You cannot fix what you do not count. Most paging tools can export incidents as CSV. Ahana wrote a tiny script that reads an export with `created_at` and `acknowledged_at` columns. Column names differ between tools, so adjust them to match your export.

```python
import csv
import sys
from collections import Counter
from datetime import datetime

per_day = Counter()
night = 0
ack_minutes = []

with open(sys.argv[1], newline="") as f:
    for row in csv.DictReader(f):
        created = datetime.fromisoformat(row["created_at"])
        acked = datetime.fromisoformat(row["acknowledged_at"])
        per_day[created.date()] += 1
        if created.hour >= 22 or created.hour < 7:
            night += 1
        ack_minutes.append((acked - created).total_seconds() / 60)

ack_minutes.sort()
busiest = max(per_day, key=per_day.get)
print(f"pages this shift: {sum(per_day.values())}")
print(f"night pages (22:00 to 07:00): {night}")
print(f"busiest day: {busiest} with {per_day[busiest]} pages")
print(f"median time to acknowledge: {ack_minutes[len(ack_minutes) // 2]:.1f} min")
```

*pager_stats.py: four numbers that tell you if a rotation is healthy.*

```bash
python3 pager_stats.py pages-week-11.csv
```

```plaintext
pages this shift: 61
night pages (22:00 to 07:00): 38
busiest day: 2026-03-12 with 14 pages
median time to acknowledge: 6.4 min
```

*Output for Ahana's bad week. Run it on your own export and your numbers will differ.*

| Metric | Healthy target | What a bad number tells you |
|---|---|---|
| Pages per shift | About 2 incidents per 12 hour shift at most | Alerts are noisy or the service is unstable |
| Night pages | Close to zero for most weeks | Things that could wait are paging at night |
| Time to acknowledge | Within the agreed time, often 5 minutes | Pager not loud enough, or people are exhausted |
| Actionable share | Nearly every page needed a human | Delete or downgrade the rest |

The two incidents per 12 hours figure also comes from the Google SRE book. The reasoning is that a real incident, with follow up work, takes hours. More than two and the engineer has no time to do anything properly.

---

## 7. Ahana's Rotation, Rebuilt

Three months after that Thursday, the team looked very different. Another team lent two engineers to the rotation, making seven. Each week had a primary and a secondary, and the secondary was paged automatically if the primary did not acknowledge in 5 minutes. Thirty one cause based alerts were deleted or turned into tickets. Every remaining page had a runbook link.

Pages dropped from 61 a week to an average of 6, with about 1 at night. Median acknowledge time fell to 2 minutes. When the payment gateway misbehaved again in June, the primary was paged at 1:40 AM, acknowledged in a minute, switched traffic to the backup gateway using the runbook and had orders flowing in 11 minutes. Nobody refunded anything.

> 💡 **Fix the system, not the person**
> 
> Ahana did not become a superhuman responder. The page that was missed in March would have been caught in June by the same tired human, because the system now had a backup, fewer false alarms and a runbook. Good on call design assumes people are tired and builds around it.

The team also agreed some human rules: a night with more than two pages earns a late start the next day, on call weeks carry no feature deadlines, and anyone can swap a shift by posting in the channel at least two days ahead.

---

## 8. Common Myths

**✅ Pros**

- Reality: a good on call week is mostly quiet; constant paging is a bug to fix.
- Reality: the first job is to mitigate and escalate, not to solve everything alone.
- Reality: every page should be actionable; noise trains people to ignore the pager.
- Reality: on call is shared engineering work, so developers who build a service often join its rotation.

**❌ Cons**

- Myth: being on call means being woken up every night.
- Myth: the on call engineer must fix every problem personally.
- Myth: more alerts mean better monitoring.
- Myth: on call is only for the ops team.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| One person on call with no secondary | A missed page means nobody responds at all | Always have a primary and a secondary |
| Paging on causes like CPU and disk | Dozens of pages that need no action | Page on user facing symptoms, ticket the rest |
| Never testing the pager | Phone on Do Not Disturb swallows the call | Send a test page at the start of every shift |
| No handoff note | The next person rediscovers the same problem | Write a five line note at the end of the shift |
| Silencing alerts with no expiry | A real problem stays hidden for weeks | Every silence gets an end time and a reason |

---

## 10. Interview Questions on This Topic

SRE and DevOps interviews ask about on call to see whether you have carried a pager and whether you think about people as well as systems.

| Question | What a strong answer includes |
|---|---|
| How would you set up an on call rotation? | Primary and secondary, rotation length, team size, auto escalation on no ack |
| What should page someone at night? | Urgent, actionable, user facing symptoms; everything else becomes a ticket |
| How do you reduce alert fatigue? | Count pages, delete or downgrade non actionable alerts, use for durations and grouping |
| You get paged at 3 AM for an unknown service. What do you do? | Ack, check impact, open the runbook, mitigate, escalate if stuck, log actions |
| How do you know a rotation is healthy? | Pages per shift, night pages, time to acknowledge, actionable share, reviewed weekly |

#### A weak answer and a strong one

> On call means someone is always available to fix production issues. We use PagerDuty and whoever is on call fixes the problem.

> On call is a scheduled duty with a primary and a secondary, where the secondary is paged automatically if the primary does not ack in 5 minutes. We page only on user facing symptoms with a runbook link, and we track pages per shift every week. At my last team we cut pages from about 60 a week to 6 by turning cause based alerts into tickets, and our time to acknowledge dropped to 2 minutes.

The strong answer covers structure, what deserves a page and measurement, then backs it with numbers from real work.

---

## 11. Try This Today

Build and test a small on call routing setup on your laptop in about 30 minutes, for free.

- **Get Alertmanager:** download the Alertmanager release for your OS from prometheus.io/download or run it with Docker. The archive includes `amtool`.
- **Write the config:** copy the `alertmanager.yml` from section 3 and run `amtool check-config alertmanager.yml`.
- **Test the routes:** use `amtool config routes test` with `severity=page` and `severity=ticket` and confirm each goes to the receiver you expect.
- **Audit your pages:** if your team has a paging tool, export last month's incidents and run `pager_stats.py`. Mark each page as actionable or not.

---

## 12. Key Takeaways

- On call means being the named first responder for production during a shift, with agreed response times.
- Every rotation needs a primary and a secondary, with automatic paging of the secondary when the primary does not acknowledge.
- Page only on urgent, actionable, user facing symptoms, and give every page a runbook link.
- Measure pages per shift, night pages and time to acknowledge, and review them every week.
- Healthy on call is designed around tired humans: fewer alerts, backups, handoff notes and recovery time.
- Next up is **Escalation**, which covers when and how to pull in more people, from the secondary to specialists and leadership.
