# Incident Response Basics

*Monitoring & Logging › Alerting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-incident-response-basics

Kabir was an SRE at a stock trading app in Mumbai with about 9 lakh active traders. On a Monday in October, a release went out at 9:02 AM, thirteen minutes before the market opened. At 9:15 the order service began timing out. By 9:18 about 31% of buy and sell orders were failing, the error rate alert had paged Kabir, and the support team had 600 angry tickets. People were watching prices move while their orders spun.

What followed was chaos. Twenty two engineers joined one Slack channel. One person restarted all the order pods. Another doubled the database instance size. A third started writing a hotfix. Nobody knew who was in charge, so nobody said stop. The restarts wiped the logs that showed the bad release, the database change took 20 minutes and fixed nothing, and the rollback that actually worked only happened at 10:09. Fifty four minutes of failed trades, during the busiest hour of the day.

The first review meeting started with "who pushed at 9:02?" and went downhill. Kabir's manager stopped it and asked a better question: "Why could one release break trading, and why did it take 54 minutes to undo?" That question is what this lesson is about.

![Map of this topic. A black header node reads Incident Response Basics and points to six parts in a dashed box, in two rows. The first row: Declare and grade, SEV1 to SEV4. Roles in the room, who does what. Mitigate first, evidence, then rollback. The second row: Talk to people, status page updates. Blameless postmortem, learn without blame. Interview questions, MTTR, roles and postmortems.](../images/monitoring-logging-incident-response-basics/1796023773349-106277100.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Incident Response Is

> 💡 **In one line**
> 
> Incident response is the agreed way a team detects, declares, mitigates, resolves and learns from a problem that hurts users, with clear roles so that the people fixing it are not also arguing about who does what.

An **incident** is any unplanned event that harms users or puts them at risk: an outage, slow pages, wrong data, a security breach. Alerting, which you studied in the earlier topics of this module, only gets a human to look. Incident response is what that human and the team do next.

The goal during an incident is not to find the root cause. The goal is to **stop the pain for users** as fast as safely possible. Root cause comes later, when nobody is losing money by the minute.

---

## 2. The Incident Lifecycle

Almost every mature process, from Google SRE practice to PagerDuty's public incident response guide, follows the same five stages.

![Incident lifecycle in two rows. First row from left to right: Detect, an alert or user report. Triage, declare the incident and pick a severity, highlighted yellow. Mitigate, stop the user pain, highlighted yellow. Mitigate leads down to the second row: Resolve, fix the real cause. Then Review, postmortem and action items, shown in black as the final step.](../images/monitoring-logging-incident-response-basics/1796023775667-480406618.png)

*Triage and mitigation are where most minutes are won or lost.*

- **Detect:** an alert fires, a customer complains or someone notices a graph. Time from start of impact to this moment is called time to detect.
- **Triage:** someone says out loud "this is an incident", gives it an ID and a severity, and opens one channel for it.
- **Mitigate:** reduce user impact with the safest fast action: roll back, fail over, turn off a feature flag, add capacity.
- **Resolve:** fix the underlying cause properly, often hours or days later, in normal working hours.
- **Review:** a blameless postmortem that turns the pain into tracked action items.

Teams measure the process with a few numbers. **MTTD** is mean time to detect, **MTTA** is mean time to acknowledge the page, and **MTTR** usually means mean time to restore service. Kabir's incident had an MTTD of 3 minutes, which was fine, and a time to restore of 54 minutes, which was not.

---

## 3. Severity Levels

A severity level tells everyone how loud to be. Without one, every incident is either ignored or treated like the end of the world. Here is a common four level scheme; each company tunes the details.

| Severity | Example | Response | Updates |
|---|---|---|---|
| SEV1 | Trading, login or payments down for many users | Page on call now, incident commander required | Status page within 15 minutes, then every 30 |
| SEV2 | Major feature slow or broken for a subset of users | Page on call, commander if it lasts | Internal updates every 30 to 60 minutes |
| SEV3 | Minor bug with a workaround | Ticket, fix in working hours | Ticket comments |
| SEV4 | No user impact yet, risk spotted | Backlog item | None |

Two rules help a lot. First, when in doubt, pick the higher severity; downgrading later is cheap. Second, severity is about *user impact*, not about how scary the error log looks.

---

## 4. Roles in the Room

The biggest single fix for Kabir's team was not a tool. It was roles. For any SEV1 or long SEV2, these are assigned in the first few minutes.

![Incident roles. At the top in black is the incident commander, who decides and delegates. Below it are three roles: the ops lead with hands on the system, highlighted yellow, the comms lead who sends updates every 30 minutes, and the scribe who keeps a timeline with timestamps. Under the ops lead are experts pulled in for database, network and payments. Under the comms lead is the status page and support, one clear message.](../images/monitoring-logging-incident-response-basics/1796023776494-789915403.png)

*One person coordinates. Everyone else has one job.*

- **Incident commander (IC):** runs the incident. Decides what to try next, assigns tasks, asks for status, and calls for escalation. The IC usually does not type commands, because a person debugging cannot also see the whole picture.
- **Ops lead:** the engineer making changes on the system: running the rollback, reading dashboards, pulling in experts.
- **Comms lead:** writes the status page, updates support and leadership, and keeps those people out of the technical channel.
- **Scribe:** records the timeline: what was seen, what was decided and when. This becomes the backbone of the postmortem.

> **Note**
> 
> In a small team, one person may hold two roles, for example IC and comms. What matters is that everyone knows who holds each role. Saying "I am IC" in the channel takes two seconds and prevents three people from restarting pods at once.

---

## 5. Mitigate First: The Hands On Part

Good incidents start before they happen. Kabir's team added a `runbook_url` and a severity label to every paging alert, so the responder lands on the right instructions immediately.

```yaml
groups:
  - name: order.rules
    rules:
      - alert: OrderServiceHighErrorRate
        expr: |
          sum(rate(http_requests_total{service="order",code=~"5.."}[5m]))
            /
          sum(rate(http_requests_total{service="order"}[5m])) > 0.05
        for: 2m
        labels:
          severity: page
          team: trading
        annotations:
          summary: "Order service 5xx above 5% for 2 minutes"
          description: "Error ratio is {{ $value | humanizePercentage }}."
          runbook_url: "https://wiki.example.in/runbooks/order-high-error-rate"
```

*A Prometheus alerting rule. The runbook_url annotation shows up in the page and in Alertmanager, so the first click is the right one.*

#### Step 1: save evidence before you change anything

Restarting pods destroys the logs of the broken pods. A small script that grabs the state first takes under a minute. It assumes the pods carry the label `app=<deployment name>`.

```bash
#!/usr/bin/env bash
set -euo pipefail

INCIDENT="${1:?usage: incident-snapshot.sh INC-ID namespace deployment}"
NS="${2:?namespace required}"
DEPLOY="${3:?deployment required}"
DIR="incident-${INCIDENT}-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$DIR"

kubectl get pods -n "$NS" -o wide > "$DIR/pods.txt"
kubectl get events -n "$NS" --sort-by=.lastTimestamp > "$DIR/events.txt"
kubectl rollout history "deployment/$DEPLOY" -n "$NS" > "$DIR/rollout-history.txt"
kubectl describe "deployment/$DEPLOY" -n "$NS" > "$DIR/deployment.txt"
kubectl logs -n "$NS" -l "app=$DEPLOY" --all-containers --prefix --since=30m --tail=2000 > "$DIR/logs.txt" || true

echo "Saved evidence for $INCIDENT in $DIR"
ls -1 "$DIR"
```

*incident-snapshot.sh: pods, events, rollout history, deployment details and the last 30 minutes of logs, all saved to one folder.*

```bash
./incident-snapshot.sh INC-2147 trading order-service
```

```plaintext
Saved evidence for INC-2147 in incident-INC-2147-20261105-092212
deployment.txt
events.txt
logs.txt
pods.txt
rollout-history.txt
```

#### Step 2: roll back the recent change

If something changed shortly before the impact started, undoing it is usually the fastest safe mitigation. On Kubernetes that is one command.

```bash
kubectl rollout undo deployment/order-service -n trading
kubectl rollout status deployment/order-service -n trading --timeout=5m
```

```plaintext
deployment.apps/order-service rolled back
Waiting for deployment "order-service" rollout to finish: 4 of 8 updated replicas are available...
Waiting for deployment "order-service" rollout to finish: 7 of 8 updated replicas are available...
deployment "order-service" successfully rolled out
```

*Output from kubectl against a cluster with 8 replicas; timings and counts will differ on yours.*

#### Step 3: quiet the noise, not the signal

Once the team is working on a known problem, the same alert paging every few minutes only distracts. A time limited Alertmanager silence with the incident ID in the comment keeps the channel calm.

```bash
amtool silence add alertname=OrderServiceHighErrorRate service=order \
  --duration=1h --author=kabir --comment="INC-2147 rollback in progress" \
  --alertmanager.url=http://alertmanager.monitoring:9093
```

*amtool prints the new silence ID. It expires on its own after one hour, so it cannot hide a future problem.*

```plaintext
4f1d7b2e-9c3a-4e57-8b61-2d0a9e6c13f8
```

---

## 6. Talking to People During an Incident

Users and support staff do not need stack traces. They need to know that you know, what is affected and when they will hear next. The comms lead posts short, honest updates on a fixed rhythm.

```plaintext
09:24 IST  Investigating
Some customers cannot place buy or sell orders. Existing holdings and
balances are safe. Our team is working on it. Next update by 09:45 IST.

09:41 IST  Monitoring
We reverted a change and order placement is recovering. We are watching
closely. Next update by 10:10 IST.

10:05 IST  Resolved
Order placement has worked normally since 09:38 IST. A full review will
be shared with affected customers.
```

*Status page updates in the usual Investigating, Identified, Monitoring, Resolved style used by tools like Atlassian Statuspage.*

Two habits make this work: always give a time for the next update, and never promise a fix time you cannot control. "Next update by 09:45" is a promise you can keep.

---

## 7. The Blameless Postmortem

After a SEV1 or SEV2, the team writes a postmortem, usually within a few working days. **Blameless** means the document asks what in the system allowed a person's action to cause harm, not who to punish. People who fear blame hide details, and hidden details mean the same incident comes back.

```plaintext
INC-2147  Order placement failures at market open   SEV1

Impact      31% of orders failed, 09:15 to 09:38 IST, about 41,000 orders
Detection   Error rate alert paged at 09:18 (MTTD 3 min)
Mitigation  kubectl rollout undo at 09:31, recovered by 09:38

Timeline
09:02  Release 4.18.0 of order-service deployed
09:15  Market opens, p99 latency jumps from 180 ms to 9 s
09:18  Alert pages on call, IC declared at 09:20
09:31  Rollback started
09:38  Error rate back under 0.5%

Root cause
A new query skipped the index on orders.user_id. It was fine in staging
with 2,000 rows and timed out under market open load.

What went well     Fast detection, single IC, evidence saved
What went badly    Deploy allowed 13 minutes before market open

Action items
1. Freeze deploys from 08:45 to 09:45 IST on trading days   owner: platform
2. Add query plan check to CI for new SQL                     owner: trading
3. Load test order-service with production sized data         owner: trading
4. Canary releases at 10% for 15 minutes                      owner: platform
```

*A short postmortem from Kabir's second incident. Every action item has an owner and becomes a real ticket.*

> 💡 **Why blameless works**
> 
> The engineer who pushed at 9:02 followed every rule that existed. The real gaps were that deploys were allowed right before market open and that nothing tested queries with real data volumes. Blaming the engineer would have fixed neither gap, and the next person would have broken trading the same way.

---

## 8. Kabir's Next Incident, Run Properly

Three weeks later, at 9:15 AM on a Thursday, the same alert fired. This time it went very differently.

1. **09:18** page arrives. Kabir acknowledges in 40 seconds and opens the runbook link from the alert.
2. **09:20** Kabir posts "Declaring SEV1, INC-2147. I am IC. Priya is ops lead, Rohit is comms, Sana is scribe." in a new channel.
3. **09:22** Priya runs the snapshot script, then sees release 4.18.0 went out at 09:02 in the rollout history.
4. **09:24** Rohit posts the first status page update. Support pins it for agents.
5. **09:31** Kabir approves the rollback. Priya runs `kubectl rollout undo` and silences the repeat alert for one hour.
6. **09:38** error rate is under 0.5%. Kabir keeps the incident open in Monitoring for 20 more minutes, then closes it.

Impact went from 54 minutes to 23 minutes on the very next incident, and to zero after the deploy freeze action item shipped. Nobody new was hired. The difference was a process that everyone had practised.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: the first job is to stop user pain; root cause can wait until service is restored.
- Reality: the commander coordinates; the strongest debugger is more useful as ops lead.
- Reality: blameless reviews find system gaps, which is what actually prevents repeats.
- Reality: a three line status update beats silence, even when you know very little.

**❌ Cons**

- Myth: you must find the root cause before you change anything.
- Myth: the most senior engineer should always be incident commander and debug too.
- Myth: blameless means nobody is accountable for anything.
- Myth: tell customers only once you have the full story.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Everyone fixes at once | Changes collide and nobody knows what helped | Name an IC; one change at a time, announced first |
| Restarting before saving logs | Evidence of the cause is lost | Run a snapshot script, then mitigate |
| Debugging a bad release in production | Users suffer while you read code | Roll back first, debug the release later |
| Silencing alerts forever | The next real problem is hidden | Silence with a short duration and the incident ID |
| Postmortem without owners | Action items are forgotten, incident repeats | Every action item gets an owner and a ticket |

---

## 10. Interview Questions on This Topic

SRE and DevOps interviews often include an incident story round. Interviewers listen for structure and calm, not heroics.

| Question | What a strong answer includes |
|---|---|
| Walk me through an incident you handled | Impact in numbers, your role, mitigation first, timeline, postmortem actions |
| What does an incident commander do? | Coordinates, delegates, decides, manages time; usually does not debug |
| Mitigation vs resolution? | Mitigation stops user impact fast; resolution fixes the cause properly later |
| What is a blameless postmortem? | Focus on system gaps, timeline, owners for action items, shared widely |
| How do you measure incident response? | MTTD, MTTA, MTTR, number of repeat incidents, action items closed |

#### A weak answer and a strong one

> When there is an incident I check the logs, find the bug and fix it quickly, then tell my manager.

> First I declare it and give it a severity, then make sure there is one incident commander. We look for the fastest safe mitigation, usually a rollback if something changed recently, after saving logs and events. Comms posts updates every 30 minutes. Once users are fine we write a blameless postmortem with owners for each action item. In my last SEV1 that cut a 54 minute outage pattern down to 23 minutes, and a deploy freeze stopped it repeating.

The strong answer shows a process, separates mitigation from root cause and ends with a measured result.

---

## 11. Try This Today

Run a 30 minute game day on your laptop with a friend or teammate, completely free.

- **Set up:** create a local cluster with kind (`kind create cluster`) and deploy nginx with `kubectl create deployment web --image=nginx:1.27 --replicas=3`.
- **Break it:** your friend runs `kubectl set image deployment/web nginx=nginx:does-not-exist` without telling you.
- **Respond:** declare an incident in a chat, name an IC and an ops lead, run the snapshot script with `app=web`, then `kubectl rollout undo deployment/web`.
- **Review:** write a one page postmortem using the template above, with at least two action items and owners.

---

## 12. Key Takeaways

- Incident response is detect, triage, mitigate, resolve and review, in that order.
- Severity is about user impact; when in doubt, go higher and downgrade later.
- One incident commander coordinates while the ops lead, comms lead and scribe each do one job.
- Save evidence, then mitigate with the fastest safe action, usually a rollback.
- Blameless postmortems with owned action items are what stop incidents from repeating.
- Next up is **Monitoring Containers**, which shows how to see CPU, memory and restarts inside Docker containers, where host level graphs often miss the real problem.
