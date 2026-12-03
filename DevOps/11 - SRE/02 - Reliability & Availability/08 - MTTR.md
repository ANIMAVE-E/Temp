# MTTR

*SRE › Reliability & Availability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-mttr

Laksh was an SRE at a bus and train ticket booking company in Gurugram. On a September sale evening, the booking API started throwing errors at 6:30 PM, right when lakhs of people were planning festive trips home. Nobody noticed for 35 minutes, until the customer support lead posted angry screenshots in Slack. Another 21 minutes went in finding who was on call and getting them online. Then the team spent over an hour reading code before someone tried the obvious fix, a rollback of the afternoon's release, which took one command. The outage lasted 2 hours and 10 minutes and cost about ₹38 lakh in lost bookings.

In the review, the head of engineering asked, "What is our MTTR?" Three people gave three different numbers, because each one measured something different. Laksh took the action item: define MTTR properly, measure it, and bring it down. The target was simple and scary at the same time: the median incident should be over in under 20 minutes by the end of the year.

![Map of this topic. A black header node reads MTTR and points to six parts. What MTTR means, the four Rs. Phases inside MTTR, detect, acknowledge and fix. Measuring it, mean, median and worst case. Faster detection, symptom alerts and runbooks. Faster repair, mitigate first and roll back. And interview questions, what they really ask.](../images/sre-mttr/1796024954971-639711826.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What MTTR Actually Means

> 💡 **In one line**
> 
> MTTR is the average time it takes to bring a failed system back to working order, measured from the moment the failure starts to the moment users are served normally again.

The formula looks easy: **MTTR = total time to restore ÷ number of incidents**. The trouble is that the R in MTTR stands for different words in different teams, and each one moves the start or end of the clock.

| MTTR as | Clock starts | Clock stops | Who uses it |
|---|---|---|---|
| Mean time to repair | Failure starts | Component repaired | Hardware and maintenance teams |
| Mean time to recover or restore | Failure starts | Users served normally | Most SRE teams |
| Mean time to respond | Alert fires | Engineer starts work | Some on call reports |
| Mean time to resolve | Failure starts | Root cause fixed and ticket closed | ITSM and incident tools |

For SRE work, *recover* is the version that matters, because it matches what users feel. The fix for the root cause can wait until tomorrow. The users cannot. Whatever version you pick, write it down and stick to it, otherwise you get Laksh's three numbers.

---

## 2. The Phases Inside MTTR

One MTTR number hides several smaller clocks. Splitting it shows exactly where time is lost.

![Two rows showing the phases of an incident. Top row from left to right: failure starts, users begin to hurt. Detected, the alert fires, measured as MTTD, in yellow. Acknowledged, the on call engineer owns it, measured as MTTA. An arrow drops to the second row: diagnosed, the cause is narrowed down. Mitigated, users are fine again, in yellow. Then a black node, the MTTR clock stops and service is restored.](../images/sre-mttr/1796024955947-215855824.png)

*MTTR is the sum of these phases, so you improve it one phase at a time.*

- **Detect (MTTD):** from the first failed request to the first alert or report.
- **Acknowledge (MTTA):** from the alert to a human saying "I have it".
- **Diagnose:** from acknowledging to knowing what to do. Dashboards, logs, recent changes.
- **Mitigate:** from deciding to users being served again. A rollback, failover or feature flag.

> **Note**
> 
> Mitigation is not the same as the fix. Rolling back a bad release restores users in minutes. Finding the bug in the release can take a day. MTTR stops at mitigation; the root cause goes to the postmortem.

---

## 3. Measuring MTTR From Incident Data

Laksh exported Q3 incidents for the booking API with four timestamps each. Most incident tools, such as PagerDuty, Opsgenie, incident.io or Jira Service Management, can export this data, though the field names differ.

```plaintext
id,started,detected,acknowledged,mitigated
INC-402,2026-07-11T20:05:00,2026-07-11T20:41:00,2026-07-11T21:02:00,2026-07-11T21:23:00
INC-409,2026-07-28T13:20:00,2026-07-28T13:44:00,2026-07-28T13:58:00,2026-07-28T14:31:00
INC-415,2026-08-09T23:10:00,2026-08-09T23:52:00,2026-08-10T00:14:00,2026-08-10T00:31:00
INC-421,2026-08-30T10:00:00,2026-08-30T10:19:00,2026-08-30T10:33:00,2026-08-30T10:58:00
INC-427,2026-09-17T18:30:00,2026-09-17T19:05:00,2026-09-17T19:26:00,2026-09-17T20:40:00
INC-433,2026-09-29T07:45:00,2026-09-29T08:12:00,2026-09-29T08:27:00,2026-09-29T08:51:00
```

*phases.csv. The started time often comes from metrics after the incident, because nobody knew at the time.*

```python
import csv
import statistics
import sys
from datetime import datetime

FMT = "%Y-%m-%dT%H:%M:%S"
PHASES = [
    ("detect", "started", "detected"),
    ("acknowledge", "detected", "acknowledged"),
    ("diagnose and fix", "acknowledged", "mitigated"),
    ("total MTTR", "started", "mitigated"),
]


def minutes(row, start, end):
    delta = datetime.strptime(row[end], FMT) - datetime.strptime(row[start], FMT)
    return delta.total_seconds() / 60


def main(path):
    with open(path, newline="") as f:
        rows = list(csv.DictReader(f))
    print(f"incidents: {len(rows)}")
    print(f"{'phase':<18}{'mean':>8}{'median':>8}{'max':>8}")
    for name, start, end in PHASES:
        values = [minutes(r, start, end) for r in rows]
        print(f"{name:<18}{statistics.mean(values):>8.0f}"
              f"{statistics.median(values):>8.0f}{max(values):>8.0f}")


if __name__ == "__main__":
    main(sys.argv[1])
```

*mttr.py: mean, median and worst case for every phase, using only the standard library.*

```bash
python3 mttr.py phases.csv
```

```plaintext
incidents: 6
phase                 mean  median     max
detect                  30      31      42
acknowledge             18      18      22
diagnose and fix        32      24      74
total MTTR              81      74     130
```

*Real output of the script on the sample file. All values are in minutes.*

Three things jump out. First, half of the 81 minute mean happens before anyone even starts working: 30 minutes to detect and 18 to acknowledge. Second, the mean (81) is higher than the median (74) because one bad incident, the 130 minute sale night outage, drags it up. Third, the fix itself is usually quick. The time is lost around it.

> 💡 **Mean or median?**
> 
> Report both. The mean shows total pain and matches the availability maths. The median shows a typical incident and does not jump around because of one disaster. With only a handful of incidents, also look at the worst case, because that is the one customers remember.

---

## 4. Cutting Detection Time

Laksh's team found out about failures from customers because their alerts watched CPU and memory, not what users felt. CPU stayed at 40% while every booking failed. The fix was an alert on the error rate users actually see.

```yaml
groups:
  - name: booking-api
    rules:
      - alert: BookingApiHighErrorRate
        expr: |
          sum(rate(http_requests_total{job="booking-api", code=~"5.."}[5m]))
            / sum(rate(http_requests_total{job="booking-api"}[5m])) > 0.02
        for: 2m
        labels:
          severity: page
        annotations:
          summary: "booking-api 5xx above 2% for 2 minutes"
          runbook_url: "https://runbooks.example.internal/booking-api/high-5xx"
```

*A Prometheus alerting rule on the share of 5xx responses. Metric names depend on your instrumentation library.*

- **expr:** divides the rate of 5xx responses by the rate of all responses over 5 minutes, and fires above 2%.
- **for: 2m:** the condition must hold for 2 minutes, which filters out a single bad scrape without hiding a real outage.
- **severity: page:** Alertmanager routes this label to the paging tool, so a human is woken up.
- **runbook_url:** lands in the page itself, so the on call engineer opens the right steps in one click. This cuts diagnosis time too.

For acknowledgement, the usual fixes are a clear on call schedule, an escalation policy that pages the secondary after 5 minutes of silence, and phone or push notifications instead of email.

---

## 5. Cutting Repair Time: Mitigate First

Most production incidents follow a change: a deploy, a config edit or a feature flag. So the fastest path to recovery is usually to undo the change first and investigate later.

![Decision flow from top to bottom. Alert fires with a runbook link. Then a yellow decision: recent deploy or config change? If yes, roll back with kubectl rollout undo. If no, mitigate another way: failover, turn a feature flag off or scale up. Both paths lead to verify, the SLO dashboard recovers, in yellow. Then a black node: restored, root cause fixed later.](../images/sre-mttr/1796024956864-844616329.png)

*Ask about recent changes first. It is the cheapest question with the biggest payoff.*

On Kubernetes, a rollback is built into Deployments. These are the commands Laksh's runbook now starts with.

```bash
kubectl rollout history deployment/booking-api -n booking
kubectl rollout undo deployment/booking-api -n booking
kubectl rollout status deployment/booking-api -n booking --timeout=180s
```

*history lists revisions, undo returns to the previous one, and status waits until the new pods are ready.*

```plaintext
deployment.apps/booking-api
REVISION  CHANGE-CAUSE
41        <none>
42        <none>
43        <none>

deployment.apps/booking-api rolled back
Waiting for deployment "booking-api" rollout to finish: 4 of 6 updated replicas are available...
Waiting for deployment "booking-api" rollout to finish: 5 of 6 updated replicas are available...
deployment "booking-api" successfully rolled out
```

*Typical output against a 6 replica Deployment. CHANGE-CAUSE stays empty unless you set the kubernetes.io/change-cause annotation.*

To make this safe at 3 AM, the team wrapped it in a small script so nobody types namespaces by hand under pressure:

```bash
#!/usr/bin/env bash
set -euo pipefail

deploy="${1:?usage: rollback.sh <deployment> <namespace>}"
ns="${2:?usage: rollback.sh <deployment> <namespace>}"

echo "Current revisions for ${deploy}:"
kubectl rollout history "deployment/${deploy}" -n "${ns}" | tail -3

kubectl rollout undo "deployment/${deploy}" -n "${ns}"
kubectl rollout status "deployment/${deploy}" -n "${ns}" --timeout=180s

echo "Rolled back at $(date '+%H:%M:%S'). Now check the SLO dashboard."
```

*rollback.sh. set -euo pipefail stops on the first error, and the :? checks refuse to run without both arguments.*

If you deploy with Argo CD or Flux, roll back by reverting the commit in Git instead, otherwise the GitOps controller will put the bad version straight back.

---

## 6. MTTR Next to Other Reliability Metrics

| Metric | Measures | Who improves it |
|---|---|---|
| MTTD | Failure start to alert | Better symptom based alerts |
| MTTA | Alert to human response | On call rota and escalation policy |
| MTTR | Failure start to users restored | Runbooks, rollbacks, practice |
| MTBF | Uptime between failures | Better testing, design, capacity |
| Failed deployment recovery time | Recovery after a bad deploy | DORA metric, close cousin of MTTR |

Remember the availability formula from the previous topic: availability = MTBF ÷ (MTBF + MTTR). Halving MTTR helps availability almost as much as doubling MTBF, and it is often far cheaper to achieve.

---

## 7. Laksh's Plan, Step by Step

1. **Define it:** MTTR runs from failure start to users restored, written into the incident policy.
2. **Measure phases:** the script showed median detection at 31 minutes and acknowledgement at 18.
3. **Fix detection:** the error rate alert above replaced CPU alerts for paging.
4. **Fix acknowledgement:** primary and secondary on call with a 5 minute escalation.
5. **Fix repair:** every service runbook starts with "any change in the last 2 hours? roll it back".
6. **Practise:** a monthly game day where someone breaks staging and the on call engineer restores it against the clock.

By the end of November, across 7 incidents, median detection was 4 minutes, acknowledgement 3 minutes and diagnose plus mitigate 12 minutes. The median MTTR fell from 74 minutes to 19. The next sale night had a bad release too. The alert fired in 3 minutes and the rollback was done 14 minutes later, before support saw a single complaint.

---

## 8. Myths and Mistakes

**✅ Pros**

- Reality: MTTR stops when users are fine, and the root cause can be fixed after.
- Reality: most of MTTR is often detection and response, not the fix.
- Reality: with few incidents, the median and worst case tell more than the mean.
- Reality: practice and runbooks make tired engineers fast at 3 AM.

**❌ Cons**

- Myth: you must find the root cause before the incident is over.
- Myth: MTTR is mostly about how fast engineers can code a fix.
- Myth: a single average tells the whole story.
- Myth: only senior engineers can restore service quickly.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Starting the clock at the alert | Detection time disappears from the number | Start at failure start from metrics |
| Stopping the clock at ticket close | MTTR includes days of follow up work | Stop when users are served normally |
| Debugging live before rolling back | Users suffer while you read code | Mitigate first, investigate after |
| Paging on CPU and memory | Real outages go unnoticed | Page on error rate and latency users feel |
| Rolling back by hand in GitOps | The controller restores the bad version | Revert the commit in Git |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does MTTR measure? | Average time to restore users; name which R you mean |
| How would you reduce MTTR? | Split into phases, then alerts, on call, runbooks, rollbacks |
| Mitigation vs root cause fix? | Restore users first, fix the cause after, MTTR stops at mitigation |
| Mean or median MTTR? | Both, plus worst case, because outliers skew the mean |
| How do MTTR and MTBF affect availability? | Availability is MTBF over MTBF plus MTTR |

#### A weak answer and a strong one

> MTTR is mean time to repair. To reduce it we should fix bugs faster and have more engineers on call.

> For us MTTR meant time from failure start to users being served normally. When I split it into phases, half of it was detection and acknowledgement, so we moved paging to an error rate alert, added a 5 minute escalation and put a rollback step at the top of every runbook. Our median went from 74 minutes to 19.

The strong answer defines the term, shows a measurement method and ties each improvement to a phase. That structure works for almost any reliability question.

---

## 10. Try This Today

About 30 minutes, free, on your laptop.

- **Run the numbers:** save `phases.csv` and `mttr.py` from section 3 and run them. Then change one incident's mitigated time and see how the mean and median react differently.
- **Practise a rollback:** create a free local cluster with kind or minikube, deploy nginx, run `kubectl set image deployment/nginx nginx=nginx:doesnotexist`, then restore it with `kubectl rollout undo`. Time yourself.
- **Write a runbook:** for one service you know, write the first three steps an on call engineer should take in the first 5 minutes.

---

## 11. Key Takeaways

- MTTR is the average time from failure start to users being served normally, and lower is better.
- Agree which R your team means, because repair, recover, respond and resolve give different numbers.
- Split MTTR into detect, acknowledge, diagnose and mitigate to see where time really goes.
- Mitigate first with rollbacks, failovers and flags, then fix the root cause later.
- Report the median and worst case next to the mean, and always next to MTBF.
- Next up is **RTO**, which turns recovery time into a promise the business sets before a disaster happens.
