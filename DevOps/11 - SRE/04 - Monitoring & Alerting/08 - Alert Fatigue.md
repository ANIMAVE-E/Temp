# Alert Fatigue

*SRE › Monitoring & Alerting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-alert-fatigue

Dev was one of five SREs on the on call rota at a video streaming company in Gurugram. The rota looked fine on paper: one week on call every five weeks. In practice the phone buzzed about 37 times a day. In the last 30 days there had been 1,104 alerts, and when the team later checked, only 87 of them had needed anyone to do anything.

One alert was especially familiar. `DiskUsageHigh` fired on the Kafka brokers about once a day at 80% and cleared on its own after log retention cleaned up. Everyone had learnt to acknowledge it without opening a dashboard. On an IPL match afternoon it fired at 2:40 PM, and Dev acknowledged it the same way. This time a stuck consumer had stopped retention, the disk filled, and a broker went down at 3:27 PM. For 47 minutes about 3 lakh viewers saw buffering on a live match.

Nobody was careless. The alerting system had trained the team to ignore that exact alert. That is alert fatigue, and this lesson shows how to measure and fix it.

![Map of this topic. A black header node says Alert Fatigue and points to six parts. What it is, noise that hides signal. How it builds, the vicious loop. Measuring it, actionable rate and the top 5 noisy alerts. Tuning alerts, severity, for durations and runbooks. The review habit, Dev's IPL afternoon. And interview questions, what they really ask.](../images/sre-alert-fatigue/1796027055852-87340873.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Alert Fatigue Actually Is

> 💡 **In one line**
> 
> Alert fatigue is what happens when people receive so many alerts that do not need action that they stop reacting to alerts at all, including the ones that matter.

The idea comes from hospitals, where constant monitor beeps lose their meaning. On call works the same way. Every alert that wakes someone up and turns out to be nothing teaches the brain that alerts are probably nothing.

The goal is not fewer alerts for its own sake. The goal is that **every page is real, urgent and actionable**. Google's SRE book suggests a team can handle about two real incidents in a 12 hour on call shift; well beyond that, people stop investigating properly and start just clearing the queue.

> If an alert fires and nobody needs to do anything, it is not an alert. It is noise with a phone number.

---

## 2. How Alert Fatigue Builds

No team sets out to build a noisy system. Fatigue grows one reasonable looking alert at a time, and it feeds itself.

![The alert fatigue loop in two rows. First row: noisy alerts such as CPU, restarts and 80% disk. People stop looking and just acknowledge, mute or sleep, highlighted in yellow. A real alert is ignored because it looks like the noise, also yellow. Second row: an outage happens and users notice first, shown in black. After the postmortem more alerts are added. Then, in grey, the loop starts again with even more noise.](../images/sre-alert-fatigue/1796027056718-730972216.png)

*Adding alerts after every outage, without removing any, makes the next outage more likely to be missed.*

- **Cause based alerts:** high CPU, a pod restart or one failed health check often has no user impact at all.
- **Thresholds copied from a blog:** 80% disk means nothing on a 4 TB volume that grows 1 GB a day.
- **No for duration:** a two second spike fires and resolves before anyone can look, then fires again.
- **Everything is a page:** warnings and informational alerts go to the same phone as outages.
- **Nobody owns removal:** alerts are added in postmortems but never deleted in any review.

---

## 3. Measuring Alert Fatigue

You cannot fix what you have not counted. Track these numbers every week for each on call rota.

| Metric | How to get it | Healthy target |
|---|---|---|
| Alerts per on call shift | PagerDuty or Opsgenie export | A handful, not dozens |
| Actionable rate | Share of pages where someone had to act | Above 50%, ideally much higher |
| Pages outside working hours | Pages between 10 PM and 8 AM | Only real customer impact |
| Time to acknowledge | Median minutes from page to ack | Low and steady, not creeping up |
| Top 5 noisiest alerts | Count by alert name | Reviewed and fixed every week |

Prometheus keeps a built in series called `ALERTS` for every active alert. This query ranks page alerts by how long they spent firing in the last week. With the default one minute rule evaluation interval, the number is roughly minutes spent firing.

```plaintext
sort_desc(
  sum by (alertname) (
    count_over_time(ALERTS{alertstate="firing", severity="page"}[7d])
  )
)
```

*Run it in Prometheus or a Grafana table panel. It is a heavy query, so run it once for a review, not on a live dashboard.*

Firing time does not show whether anyone acted. So Dev's team added an `action_taken` column to the PagerDuty export and ran a short script over it.

```python
import csv
import sys
from collections import Counter

total = Counter()
acted = Counter()
with open(sys.argv[1], newline="") as f:
    for row in csv.DictReader(f):
        name = row["alertname"]
        total[name] += 1
        if row["action_taken"].strip().lower() == "yes":
            acted[name] += 1

pages = sum(total.values())
useful = sum(acted.values())
print(f"alerts: {pages}, actionable: {useful} ({useful * 100 // pages}%)")
for name, count in total.most_common(5):
    print(f"{count:5d}  {acted[name]:3d} acted  {name}")
```

*Save as noisy.py and run python3 noisy.py alerts.csv. It prints the overall actionable rate and the five loudest alerts.*

This was the output for Dev's team over 30 days.

```plaintext
alerts: 1104, actionable: 87 (7%)
  312    0 acted  KafkaConsumerLagHigh
  241    2 acted  HighCPU
  188    0 acted  PodRestarted
   64    0 acted  CertExpiresIn30Days
   31    1 acted  DiskUsageHigh
```

Five alert names made up 836 of the 1,104 alerts, and only 3 of those 836 needed action. Fixing five rules would remove three quarters of the noise.

---

## 4. Alert on Symptoms, Not Causes

The biggest single fix is to page on what users feel, not on what a machine is doing. Here is a typical cause based rule that pages for nothing.

```yaml
groups:
  - name: noisy
    rules:
      - alert: HighCPU
        expr: avg by (instance) (rate(node_cpu_seconds_total{mode!="idle"}[1m])) > 0.8
        labels:
          severity: page
```

*No for duration, a cause rather than a symptom, and a page for something that may be perfectly normal during a batch job.*

Compare it with symptom based rules. The first pages only when checkout is burning its error budget fast, using the multi window burn rate method from Google's SRE workbook. The second pages on a disk that *will* be full soon, not one that crossed a fixed line.

```yaml
groups:
  - name: checkout-slo
    rules:
      - alert: CheckoutErrorBudgetBurnFast
        expr: |
          (
            sum(rate(http_requests_total{job="checkout", status=~"5.."}[1h]))
              / sum(rate(http_requests_total{job="checkout"}[1h]))
          ) > (14.4 * 0.001)
          and
          (
            sum(rate(http_requests_total{job="checkout", status=~"5.."}[5m]))
              / sum(rate(http_requests_total{job="checkout"}[5m]))
          ) > (14.4 * 0.001)
        for: 2m
        labels:
          severity: page
          service: checkout
        annotations:
          summary: "Checkout is burning its 30 day error budget 14 times too fast"
          runbook_url: "https://wiki.example.com/runbooks/checkout-error-budget"
          dashboard: "https://grafana.example.com/d/checkout-red"
      - alert: KafkaDiskFullIn4Hours
        expr: predict_linear(node_filesystem_avail_bytes{job="kafka", mountpoint="/data"}[6h], 4 * 3600) < 0
        for: 30m
        keep_firing_for: 15m
        labels:
          severity: page
          service: kafka
        annotations:
          summary: "Kafka disk on {{ $labels.instance }} will be full within 4 hours"
          runbook_url: "https://wiki.example.com/runbooks/kafka-disk"
```

*For a 99.9% SLO, 0.001 is the error budget. A burn rate of 14.4 in both the 1 hour and the 5 minute windows means real, ongoing user pain.*

- **Two windows:** the 1 hour window proves the problem is big; the 5 minute window proves it is still happening, so the alert resolves quickly after a fix.
- **predict_linear:** fits a line to the last 6 hours of free space and asks whether it reaches zero within 4 hours. A busy disk at 85% that is stable never pages.
- **keep_firing_for:** keeps an alert firing for a while after the condition clears, which stops the fire, resolve, fire flapping on a borderline value.

---

## 5. Tuning the Alerts You Keep

Not every alert should wake someone. Give each one a clear severity and send each severity to a different place.

| Severity | Meaning | Where it goes | Example |
|---|---|---|---|
| page | Users are hurt now or will be within hours | PagerDuty, phone call any time | Error budget burning fast |
| ticket | Needs a human, but not tonight | Jira or a Slack channel, working hours | Certificate expires in 14 days |
| info | Context for debugging, no action | Dashboards only, no notification | Pod restarted once |

- **Use for durations:** most page rules need `for: 5m` or similar, so short spikes never reach a person.
- **Group and inhibit:** group by alertname, cluster and service in Alertmanager, and let a root cause alert inhibit its symptoms.
- **Every page has a runbook:** a `runbook_url` and a dashboard link in the annotations, so the person paged knows the first three steps.
- **Every alert has an owner:** a team label and a named owner who answers for its noise.

> **Note**
> 
> A useful rule from many SRE teams: if you cannot write the runbook for an alert, you do not yet know why it should page. Make it a ticket or a dashboard panel until you can.

---

## 6. The Weekly Alert Review

Systems change every week, so tuning once is not enough. The fix that lasts is a 30 minute review at every on call handover, walking the top noisy alerts through the same questions.

![Decision tree for each alert in the weekly review. The black starting node asks did someone need to act. If no, delete or retune it, changing threshold, for duration or severity. If yes, the yellow node asks did it need action now. If no, make it a ticket in Slack or Jira for working hours. If yes, the next yellow node asks could a script fix it. If yes, automate it with self healing, then remove the alert. If no, keep it as a page with a runbook, shown in black.](../images/sre-alert-fatigue/1796027057651-644461159.png)

*Only alerts that need a human, now, and that a script cannot handle should stay as pages.*

> 💡 **The owner rule**
> 
> Ask the person who wrote an alert to carry the pager for it for one week. Alerts that wake their own author at 3 AM for nothing get fixed very quickly. The review works because someone leaves the meeting with a named change to make, not because people talked about noise.

---

## 7. Dev's Afternoon, Replayed Properly

After the IPL outage the team gave themselves six weeks. This is what they did.

1. **Count first:** exported 30 days of alerts, marked each as acted or not and ran the script. Actionable rate: 7%.
2. **Kill the top five:** `HighCPU` and `PodRestarted` became dashboard panels, consumer lag moved to a burn rate rule on delivery delay, and the certificate alert became a ticket at 14 days.
3. **Replace fixed disk thresholds:** `DiskUsageHigh` at 80% became `KafkaDiskFullIn4Hours` with `predict_linear`.
4. **Split severities:** only `severity="page"` reaches the phone; tickets go to a Slack channel read in working hours.
5. **Runbooks everywhere:** every page rule got a `runbook_url` before it was merged, checked in code review.
6. **Weekly review:** 30 minutes at every handover, top 5 alerts, each with an owner and a decision.

Six weeks later the rota received 140 alerts in a month, and 61% of them needed action. During the next big match a consumer got stuck again. This time the page said the Kafka disk on one broker would be full in under 4 hours, at 1:10 PM. Dev opened the runbook, restarted the stuck consumer, watched retention catch up, and viewers never noticed.

---

## 8. Common Myths

**✅ Pros**

- Reality: a page nobody acts on makes the next real page less likely to be read.
- Reality: symptom alerts on user impact catch more real problems with fewer pages.
- Reality: noise is a design problem in the alert rules, not a discipline problem in people.
- Reality: deleting an alert that never led to action is a safe, normal improvement.

**❌ Cons**

- Myth: more alerts means safer production.
- Myth: you need an alert for every possible cause, CPU, memory and restarts included.
- Myth: engineers who ignore alerts are just careless.
- Myth: deleting an alert is risky, so it is better to keep everything.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Paging on CPU or memory alone | Normal busy periods wake people | Page on user facing symptoms and SLO burn |
| Rules without a for duration | Two second spikes fire and resolve again and again | Add for: 5m or use keep_firing_for |
| Fixed 80% disk thresholds | Big stable disks page daily; fast growing ones page too late | Use predict_linear on free space |
| Every severity to the phone | Warnings hide real outages | Page, ticket and info go to different places |
| Adding alerts after every outage | The noise grows until the loop repeats | Add one, remove or retune one, in the same review |
| Muting with long silences | Real problems stay hidden for weeks | Fix or delete the rule instead |

---

## 10. Interview Questions on This Topic

Alert fatigue questions are common in SRE interviews because they test judgement, not tool knowledge.

| Question | What a strong answer includes |
|---|---|
| What is alert fatigue and why is it dangerous? | Noise trains people to ignore alerts, so real incidents are missed or acknowledged late |
| How would you measure it? | Alerts per shift, actionable rate, out of hours pages, time to acknowledge, top noisy alerts |
| Symptom vs cause based alerts? | Page on user impact such as error rate and latency; keep causes on dashboards |
| What is a burn rate alert? | Pages when the error budget is used up much faster than planned, checked over two windows |
| Your team gets 50 pages a night. What do you do first? | Count and rank them, fix the top five, split severities, start a weekly review |

#### A weak answer and a strong one

> Alert fatigue is when there are too many alerts. I would increase the thresholds so fewer alerts fire.

> Alert fatigue is when non actionable alerts train the on call team to ignore pages, so real incidents get missed. I would first measure: alerts per shift and the share that needed action. Then I would fix the top five noisy rules, move cause alerts like CPU to dashboards, page on SLO burn rate and predicted disk full instead, split page and ticket severities, and run a weekly review with owners. On one team that took the actionable rate from 7% to 61%.

The strong answer starts with measurement, names real techniques and gives a before and after number.

---

## 11. Try This Today

Run a mini alert review on your own setup or a lab in about 30 minutes, for free.

- **Export:** pull the last 30 days of alerts from PagerDuty, Opsgenie or your Slack alerts channel into a CSV with `alertname` and `action_taken` columns.
- **Count:** run the `noisy.py` script above and write down your actionable rate.
- **Rank:** run the `ALERTS` query in Prometheus to see which rules spent the most time firing.
- **Decide:** walk your top three alerts through the decision tree and write one change for each.
- **No real data yet?:** run Prometheus locally with the free node exporter, add the HighCPU rule above, run a CPU heavy command like `yes > /dev/null` for two minutes and watch how easily it fires.

---

## 12. Key Takeaways

- Alert fatigue is noise teaching people to ignore alerts, and it causes missed incidents.
- Measure it with alerts per shift, actionable rate and the top five noisiest alerts.
- Page on symptoms users feel, such as SLO burn rate, and keep causes like CPU on dashboards.
- Use for durations, predict_linear, keep_firing_for and separate page, ticket and info severities.
- A weekly review with owners keeps alerts honest as the system changes.
- Next up is **Incident Lifecycle**, which walks through what happens after a real page, from detection to response, resolution and the postmortem.
