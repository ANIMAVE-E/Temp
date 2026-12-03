# Incident Lifecycle

*SRE › Incident Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-incident-lifecycle

Aanya was an SRE at a food delivery startup in Pune. On the night of the IPL final, orders peaked at about 4,000 a minute, and at 8:41 PM a new checkout release started failing one payment in every five. Nobody noticed for eleven minutes. When the first support tickets arrived, seven engineers jumped into private Slack messages, each one reading logs on a different server and guessing at a different cause.

For 70 minutes the group chased a database connection theory. Nobody owned the incident, nobody told the support team what was happening, and nobody thought to roll back the release that had gone out at 8:38 PM. When someone finally ran the rollback, checkout recovered in four minutes. Total damage: 94 minutes of broken payments and about ₹38 lakh in lost orders. In the review the next morning, the CTO asked one question nobody could answer: "At what point did we know this was an incident, and what were we doing at each step?"

![Map of this topic. A black header node reads Incident Lifecycle and points to six parts. What the lifecycle is, five phases and one clock. Detect and triage, alert, declare and assign. Resolve and review, fix, postmortem and actions. Mitigate first, rollback before root cause. Measuring it, TTD, TTA, TTM and TTR. And interview questions, what they really ask.](../images/sre-incident-lifecycle/1796024986569-701103654.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Incident Lifecycle Is

> 💡 **In one line**
> 
> The incident lifecycle is the fixed set of phases every incident moves through, detect, triage, mitigate, resolve and review, so that a team always knows where an incident stands, who owns the next step and what "done" means.

An **incident** is any unplanned event that hurts users or puts an SLO at risk and needs a coordinated response. A single failed health check is not an incident. Checkout failing 20% of payments during the IPL final definitely is.

The lifecycle gives everyone a shared vocabulary. Saying "we are in mitigate, rollback running, two minutes to recovery" tells a support lead, a manager and another engineer exactly what is happening in one sentence. Without that vocabulary, Aanya's team spent the night in seven parallel conversations, and no one could say whether they were still diagnosing or already fixing.

> Every incident has a lifecycle whether you name it or not. Naming it is what lets you run it on purpose.

---

## 2. The Phases One by One

Different companies use slightly different names. Google's SRE books, PagerDuty's open source response guide and most incident tools describe the same flow. This course uses five phases plus a follow up step.

![Two rows showing the incident lifecycle. Top row from left to right: Detect, an alert or user report. Triage, declare the incident and set severity. Mitigate, stop the user pain, highlighted in yellow. An arrow drops to the second row: Resolve, fix the real cause. Review, a blameless postmortem. Follow up, a black node, action items closed.](../images/sre-incident-lifecycle/1796024987756-491006683.png)

*Mitigation sits in the middle on purpose. The clock that matters most to users stops there.*

| Phase | Question it answers | Typical output | Who drives it |
|---|---|---|---|
| Detect | Is something wrong? | A page from an SLO alert or a user report | Monitoring and the on call engineer |
| Triage | How bad is it and who owns it? | Declared incident, severity, incident channel | On call engineer, then incident commander |
| Mitigate | How do we stop the pain now? | Rollback, failover, feature flag off, scale up | Responders under the incident commander |
| Resolve | Is the cause fixed and is it safe to close? | Permanent fix deployed, incident closed | Owning team |
| Review | What did we learn? | Blameless postmortem with a timeline | Incident commander or a chosen author |
| Follow up | Will this exact thing happen again? | Tracked action items with owners and dates | Team leads and the SRE team |

---

## 3. Detect and Triage: Starting the Clock

Good detection comes from symptoms users feel, not from every CPU spike. The best trigger is an SLO burn rate alert: page someone when the service is eating its error budget far faster than planned. Here is the rule Aanya's team added after the IPL night, for a checkout SLO of 99.9% successful requests.

```yaml
groups:
  - name: checkout-slo
    rules:
      - alert: CheckoutErrorBudgetBurn
        expr: |
          (
            sum(rate(http_requests_total{service="checkout",code=~"5.."}[5m]))
            /
            sum(rate(http_requests_total{service="checkout"}[5m]))
          ) > (14.4 * 0.001)
          and
          (
            sum(rate(http_requests_total{service="checkout",code=~"5.."}[1h]))
            /
            sum(rate(http_requests_total{service="checkout"}[1h]))
          ) > (14.4 * 0.001)
        for: 2m
        labels:
          severity: page
          team: checkout
        annotations:
          summary: "Checkout is burning its error budget 14x too fast"
          runbook_url: "https://runbooks.example.in/checkout/high-errors"
```

*A Prometheus alerting rule. Both the 5 minute and the 1 hour error ratio must be above 14.4 times the 0.1% budget, which catches real outages fast without paging on a brief blip.*

The multiplier 14.4 is not magic. Burning budget at 14.4 times the allowed rate for one hour uses about 2% of a 30 day error budget, which is a common threshold for an immediate page. The `runbook_url` annotation matters as much as the query: the person woken up should land on the first steps straight away.

Once the alert fires, the on call engineer can confirm it from the command line with `amtool`, the Alertmanager CLI.

```bash
amtool alert query alertname=CheckoutErrorBudgetBurn --alertmanager.url=http://alertmanager:9093
```

```plaintext
Alertname                Starts At                Summary                                            State
CheckoutErrorBudgetBurn  2026-11-08 13:35:12 UTC  Checkout is burning its error budget 14x too fast  active
```

*Example output from an Alertmanager in the cluster. Times are in UTC, so 13:35 is 7:05 PM IST.*

#### Triage means declaring, not debugging

Triage takes a few minutes and ends with three decisions: *yes, this is an incident*, *this is its severity*, and *this person is the incident commander*. Then one shared place is opened for the response, usually a Slack or Teams channel named after the incident, and the first status update goes out.

```plaintext
INC-2611 | SEV1 | checkout | DECLARED 19:09 IST
Impact: about 20% of payments failing since 19:03
Phase: triage done, moving to mitigate
Incident commander: Aanya
Next update: 19:25 IST or sooner
```

*A first status update posted in #inc-2611-checkout. Short, factual, with a time for the next update.*

---

## 4. Mitigate Before You Fix

This is the single most important rule of the lifecycle. **Mitigation** stops user pain. **Resolution** fixes the cause. They are different jobs, and mitigation comes first. Aanya's team lost 70 minutes because they tried to resolve while users were still failing to pay.

![Decision flow from top to bottom. A yellow node asks: are users still hurting? Check the SLO dashboard. If yes, mitigate now with a rollback, a failover or a feature flag turned off. Then verify recovery, the error rate back to normal. Then find the root cause using logs, diffs and traces. If users are not hurting, go straight to finding the root cause. Both paths end in a black node: resolve and review, a permanent fix and a postmortem.](../images/sre-incident-lifecycle/1796024988778-588204424.png)

*Ask one question before every debugging step: are users still hurting right now?*

The fastest mitigation is usually to undo the last change. On Kubernetes that is a rollout undo. These commands work on any cluster where the checkout service is a Deployment.

```bash
kubectl rollout history deployment/checkout -n food
kubectl rollout undo deployment/checkout -n food --to-revision=41
kubectl rollout status deployment/checkout -n food
```

*See the revisions, go back to the last good one, then wait until every new pod is ready.*

```plaintext
deployment.apps/checkout
REVISION  CHANGE-CAUSE
40        release 2026.11.06.2
41        release 2026.11.07.1
42        release 2026.11.08.3

deployment.apps/checkout rolled back
Waiting for deployment "checkout" rollout to finish: 2 of 6 updated replicas are available...
Waiting for deployment "checkout" rollout to finish: 4 of 6 updated replicas are available...
deployment "checkout" successfully rolled out
```

*Example output on a cluster where the team sets the kubernetes.io/change-cause annotation on each release. Without it, that column only shows a placeholder.*

- **Rollback:** undo the most recent deploy or config change. Works for most incidents caused by a change.
- **Feature flag off:** disable only the new code path, useful when a rollback would also remove an important fix.
- **Failover:** move traffic to a healthy region, zone or database replica.
- **Scale or shed load:** add capacity or turn off non critical features to protect the core flow.

> 💡 **Why mitigation wins**
> 
> Users do not care why checkout broke. They care that it works again. A rollback that restores payments in 4 minutes beats a perfect diagnosis that takes 70, and the evidence for the diagnosis is still in the logs afterwards.

---

## 5. Resolve, Review and Follow Up

After mitigation the pressure drops, but the incident is not over. The bad release is still in Git, and it will ship again on Monday unless someone fixes it. **Resolve** means the real cause is understood and fixed, monitoring is back to normal and the incident commander formally closes the incident.

Before closing, confirm recovery with data, not feelings. This PromQL query shows the checkout error ratio over the last 5 minutes; after Aanya's rollback it dropped from 0.2 to below 0.001.

```plaintext
sum(rate(http_requests_total{service="checkout",code=~"5.."}[5m]))
/
sum(rate(http_requests_total{service="checkout"}[5m]))
```

*PromQL, run in Grafana Explore or the Prometheus UI.*

It also helps to mark key moments on the dashboards so the postmortem timeline writes itself. Grafana has an HTTP API for annotations.

```bash
curl -s -X POST "https://grafana.example.in/api/annotations" \
  -H "Authorization: Bearer $GRAFANA_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"tags":["incident","INC-2611"],"text":"INC-2611 mitigated: rolled back checkout to revision 41"}'
```

*Without a time field, Grafana stamps the annotation with the current time. The token is a service account token with annotation write access.*

```plaintext
{"id":1187,"message":"Annotation added"}
```

**Review** happens within a few working days while memories are fresh. The postmortem is blameless: it asks how the system allowed the failure, not who pushed the button. **Follow up** is where most teams quietly fail. Every action item needs one owner, a ticket and a due date, or the same incident returns three months later.

---

## 6. Measuring the Lifecycle

Once phases have timestamps, you can measure how good your response is. Four durations are widely used, although teams define the edges a little differently, so write your own definitions down.

| Metric | From | To | What it tells you |
|---|---|---|---|
| TTD, time to detect | User impact starts | Alert fires or report arrives | How good your monitoring is |
| TTA, time to acknowledge | Alert fires | A human acknowledges the page | How healthy your on call setup is |
| TTM, time to mitigate | User impact starts | Users stop being hurt | How fast you can stop the bleeding |
| TTR, time to resolve | User impact starts | Cause fixed and incident closed | How fast you fix things for good |

Averaged across incidents these become MTTD, MTTA, MTTM and MTTR. A small script over an incident record keeps the numbers honest.

```json
{
  "id": "INC-2611",
  "severity": "SEV1",
  "impact_start": "2026-11-08T19:03:00+05:30",
  "detected": "2026-11-08T19:05:00+05:30",
  "acknowledged": "2026-11-08T19:07:00+05:30",
  "mitigated": "2026-11-08T19:14:00+05:30",
  "resolved": "2026-11-09T11:40:00+05:30"
}
```

*inc-2611.json, the timeline record of Aanya's second incident.*

```python
import json
import sys
from datetime import datetime

STEPS = [
    ("time to detect", "impact_start", "detected"),
    ("time to acknowledge", "detected", "acknowledged"),
    ("time to mitigate", "impact_start", "mitigated"),
    ("time to resolve", "impact_start", "resolved"),
]


def minutes(start, end):
    delta = datetime.fromisoformat(end) - datetime.fromisoformat(start)
    return delta.total_seconds() / 60


def main(path):
    with open(path) as f:
        t = json.load(f)
    print(f"incident {t['id']} ({t['severity']})")
    for label, start, end in STEPS:
        if start in t and end in t:
            print(f"{label:<20}: {minutes(t[start], t[end]):5.0f} min")
        else:
            print(f"{label:<20}:  open")


if __name__ == "__main__":
    main(sys.argv[1])
```

*lifecycle.py: prints each phase duration, or open if a phase has no timestamp yet.*

```bash
python3 lifecycle.py inc-2611.json
```

```plaintext
incident INC-2611 (SEV1)
time to detect      :     2 min
time to acknowledge :     2 min
time to mitigate    :    11 min
time to resolve     :   997 min
```

*Real output of the script on the file above.*

Notice how different TTM and TTR are. Users were hurt for 11 minutes; the permanent fix took until the next morning. Both numbers are fine. Mixing them up into one "MTTR" hides that difference, which is why naming the phases matters.

---

## 7. Aanya's Next Incident, Done Properly

Two months later, during the Diwali sale, a new checkout release broke card payments again. This time the team ran the lifecycle on purpose.

1. **Detect, 19:05:** the burn rate alert paged Aanya two minutes after errors started, before any support ticket.
2. **Acknowledge, 19:07:** Aanya acknowledged the page and opened the dashboard linked in the runbook.
3. **Triage, 19:09:** declared INC-2611 as SEV1, opened #inc-2611-checkout, took the incident commander role and posted the first update.
4. **Mitigate, 19:14:** saw a release at 19:01, ran `kubectl rollout undo` to revision 41 and watched the error ratio fall below 0.1%.
5. **Resolve, next day 11:40:** the owning team found a missing null check for a new card network, fixed it with a test and shipped it.
6. **Review and follow up:** a blameless postmortem two days later produced three action items, each with an owner and a date.

Users were affected for 11 minutes instead of 94. Lost orders came to roughly ₹2 lakh instead of ₹38 lakh. The engineers were the same people. What changed was that everyone knew which phase they were in and what that phase was for.

---

## 8. Common Myths

**✅ Pros**

- Reality: an incident is over for users at mitigation, but over for the team only after resolve and review.
- Reality: the fastest fix is usually undoing the last change, and you investigate after users are safe.
- Reality: small teams need the lifecycle most, because nobody has time for confused chats at 2 AM.
- Reality: a postmortem is about the system and the process, never about blaming a person.

**❌ Cons**

- Myth: once the graphs look green, the incident is finished.
- Myth: you must find the root cause before you change anything.
- Myth: incident processes are only for big companies like Google.
- Myth: the review exists to find out who made the mistake.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Debugging before declaring | No owner, no channel, people work in parallel and repeat each other | Declare first, then debug inside one shared channel |
| Chasing root cause during impact | Users keep failing while the team reads logs | Ask if users are hurting; if yes, mitigate first |
| Closing the incident at mitigation | The bad code ships again with the next release | Resolve the cause, then close formally |
| Skipping timestamps | The postmortem timeline is guesswork | Log each phase time in the channel or tool as it happens |
| Action items with no owner | The same incident returns a few months later | Give every action one owner, a ticket and a due date |

---

## 10. Interview Questions on This Topic

SRE and DevOps interviews often include a scenario round where you talk through an outage. These questions test whether you think in phases.

| Question | What a strong answer includes |
|---|---|
| Walk me through the incident lifecycle. | Detect, triage, mitigate, resolve, review and follow up, with what each phase produces |
| What is the difference between mitigation and resolution? | Mitigation stops user impact; resolution fixes the cause; mitigation comes first |
| A deploy just broke checkout. What do you do first? | Declare, assign an incident commander, roll back, verify, then investigate |
| How would you measure incident response quality? | TTD, TTA, TTM, TTR with clear definitions, tracked over time |
| Why do incidents repeat? | Action items without owners or dates, reviews skipped, fixes never prioritised |

#### A weak answer and a strong one

> When there is an incident, we check the logs, find the bug, fix it and then deploy the fix.

> I split it into phases. An SLO burn alert detects it, I triage by declaring the incident, setting severity and naming an incident commander, then I mitigate first, usually a rollback, and confirm recovery on the error ratio. Only then do we resolve the real cause, write a blameless postmortem and track action items. On one Diwali incident that cut user impact from 94 minutes to 11.

The weak answer jumps straight to debugging while users suffer. The strong one separates mitigation from resolution, shows who owns what and ends with a real number.

---

## 11. Try This Today

Practise the whole lifecycle in about 45 minutes on your laptop with free tools.

- **Set up:** install Docker Desktop and kind, then run `kind create cluster` to get a local Kubernetes cluster.
- **Deploy twice:** create an nginx Deployment with `kubectl create deployment web --image=nginx:1.27`, then change the image to a tag that does not exist with `kubectl set image deployment/web nginx=nginx:9.99`.
- **Run the lifecycle:** notice the broken pods with `kubectl get pods` (detect), write a one line declaration (triage), run `kubectl rollout undo deployment/web` (mitigate) and confirm with `kubectl rollout status`.
- **Write it up:** record each phase time in a JSON file like the one above, run the script, and write a five line postmortem with one action item.

---

## 12. Key Takeaways

- Every incident moves through detect, triage, mitigate, resolve and review, plus follow up on action items.
- Triage means declaring the incident, setting severity and naming an incident commander, not debugging.
- Mitigate first: a rollback, failover or flag that stops user pain beats a slow perfect diagnosis.
- Resolve only when the real cause is fixed and monitoring confirms recovery.
- Timestamp each phase so you can track TTD, TTA, TTM and TTR honestly.
- Next up is **Incident Response**, which covers the roles, communication and coordination that make each of these phases run smoothly.
