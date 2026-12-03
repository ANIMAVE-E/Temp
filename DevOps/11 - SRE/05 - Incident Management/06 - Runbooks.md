# Runbooks

*SRE › Incident Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-runbooks

Tvisha was an SRE at a bus ticketing platform in Chennai. On the evening before Pongal, bookings were running at four times the normal rate. At 8:05 PM the alert for the SMS queue fired: ticket confirmation messages were piling up and not going out. Passengers were reaching boarding points without the SMS that conductors ask to see.

Tvisha found the runbook on the wiki in two minutes. It said: *SSH to notif-01 and restart the worker with sudo service smsworker restart.* There was no notif-01. The workers had moved to Kubernetes eight months earlier, and nobody had updated the page. Tvisha spent the next hour finding the right namespace, the queue, and the person who knew the SMS provider's rate limit. The backlog cleared at 9:13 PM. In those 68 minutes about 31,000 passengers got no ticket SMS, and support took 4,200 calls. The postmortem said the problem was not the queue. It was a runbook that nobody had tested.

![Map of this topic. A black header node reads Runbooks and points to a dashed box with six parts. What a runbook is, tested steps for one alert. Anatomy, checks, fix, verify and escalate. A real runbook, a queue backlog. Linked to alerts, a runbook_url on every page. Document to automation, a script and then self healing. And interview questions, what they really ask.](../images/sre-runbooks/1796027109304-193446689.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Runbook Is

> 💡 **In one line**
> 
> A runbook is a short, tested set of steps for handling one specific alert or operational task, written so that any on call engineer, even one who has never seen the system, can check, fix, verify and escalate without guessing.

Runbooks exist because incidents happen at bad times to people who did not build the system. The engineer who wrote the SMS worker might be asleep, on leave or at another company. The runbook carries their knowledge into the incident.

People use the words **runbook** and **playbook** loosely. A common split is that a runbook covers one alert or task with exact commands, while a playbook covers a whole type of situation, such as "how we run a SEV1" or "what to do in a data breach", with roles and decisions rather than commands. Both are useful; this topic is about runbooks.

---

## 2. Anatomy of a Good Runbook

Good runbooks look alike. They follow the order in which an on call engineer actually thinks during an incident.

| Section | What it holds | Why it matters |
|---|---|---|
| Alert and summary | Which alert links here and what it means in one line | Confirms you are on the right page |
| Impact | Who is hurt and how, for example passengers get no ticket SMS | Helps set severity quickly |
| Owner | Owning team, their on call schedule, last reviewer | Tells you who to escalate to |
| Quick checks | Exact commands to confirm the problem and narrow it down | Turns panic into a sequence |
| Mitigation | Safe steps to reduce impact, with limits | Stops the bleeding before a deep fix |
| Verification | How you know it worked, with expected numbers | Avoids closing an incident too early |
| Escalation | When to stop and who to call | Links straight to the escalation rules |
| Last tested | Date and who ran it in a drill | Shows whether you can trust it |

![How an on call engineer uses a runbook, from top to bottom. A white node: the page fires for SmsQueueBacklog. A yellow node: open the runbook from the link in the page. Quick checks of queue depth and consumers. A yellow node: mitigate by scaling workers to 12. A decision: is the queue draining? If yes, a black node: resolved, with a note in the timeline. If no after 15 minutes, escalate to the owner listed in the runbook.](../images/sre-runbooks/1796027110074-628432876.png)

*The runbook turns one alert into a fixed path, with a clear exit to escalation.*

---

## 3. A Real Runbook: SMS Queue Backlog

After the incident Tvisha rewrote the runbook in Markdown and kept it in a Git repository next to the alert rules, so every change was reviewed in a pull request. This is the text of the file.

```plaintext
# SmsQueueBacklog

Summary: sms-outbound in RabbitMQ has more than 5000 messages waiting for 10 minutes.
Impact: passengers do not get ticket SMS. Usually SEV2, SEV1 on festival days.
Owner: notifications team, PagerDuty schedule "Notifications Primary"
Last tested: 2026-11-12 game day, by Tvisha

## Quick checks
1. Queue depth and consumers (command below). Normal: under 500 messages, 4 consumers.
2. Worker pods: kubectl -n notifications get pods -l app=sms-worker
3. SMS provider status page and our provider error dashboard.

## Mitigation
- If consumers are healthy but outnumbered: run scale-sms-workers.sh 12
- Never go above 20 replicas: the provider allows about 200 SMS per second.
- If the provider is down: switch to the backup provider with the feature flag sms_provider=backup.

## Verify
Depth should fall by at least 2000 per minute within 5 minutes of scaling.

## Escalate
No drop after 15 minutes, or provider errors above 5%: page Notifications Primary.
```

*runbooks/notifications/sms-queue-backlog.md, kept in Git.*

#### The quick check, with real output

```bash
kubectl -n notifications exec rabbitmq-0 -- rabbitmqctl list_queues name messages consumers
```

*Asks RabbitMQ for each queue's message count and number of consumers.*

```plaintext
Timeout: 60.0 seconds ...
Listing queues for vhost / ...
name	messages	consumers
sms-outbound	48213	4
email-outbound	1204	4
```

*Example output during the Pongal rush. Your queue names and numbers will differ.*

This tells Tvisha two things at once. The SMS queue has 48,213 messages waiting, and only 4 consumers are working on it. The workers are alive, there are simply not enough of them. Email is fine. That points straight at the mitigation: scale up, within the provider's limit.

---

## 4. Linking Every Alert to Its Runbook

A runbook nobody can find at 3 AM is useless. The fix is to put the link inside the alert itself, so it shows up in the page, the Slack message and the incident.

```yaml
groups:
  - name: notifications
    rules:
      - alert: SmsQueueBacklog
        expr: rabbitmq_queue_messages_ready{queue="sms-outbound"} > 5000
        for: 10m
        labels:
          severity: page
          service: notifications
        annotations:
          summary: "sms-outbound has {{ $value }} messages waiting"
          runbook_url: "https://github.com/example-in/runbooks/blob/main/notifications/sms-queue-backlog.md"
```

*Prometheus rule with a runbook_url annotation.*

- **expr:** uses the RabbitMQ Prometheus plugin metric for messages ready in a queue. Per queue labels need per object metrics enabled on the plugin.
- **for: 10m:** ignores short spikes; a queue that drains on its own in a few minutes should not page anyone.
- **runbook_url:** an annotation that Alertmanager passes to receivers. PagerDuty and Slack templates can show it as a link in the page.

> **Note**
> 
> Make it a rule in code review: no new paging alert without a runbook_url. Some teams enforce this with a small CI check that fails when a rule with severity page has no runbook link.

---

## 5. From Document to Automation

A runbook that says "run these five commands in order" is already a script waiting to be written. Each step up removes typing, and with it the chance of a 3 AM typo.

![Four levels of runbook maturity in two rows. Top row from left to right: level 1, a document, where a human reads and types. Level 2, a script, one command with guard rails. An arrow drops to the second row: level 3, highlighted in yellow, one click, a job in a runbook tool. Then a black node: level 4, automatic, an autoscaler with no page at all.](../images/sre-runbooks/1796027110734-487895360.png)

*Every repeated runbook step is a candidate to move one level to the right.*

| Level | What it looks like | Example tools |
|---|---|---|
| 1. Document | Markdown page with commands to copy | Git repo, Confluence, Notion |
| 2. Script | One script with input checks and limits | Bash, Python, Ansible playbook |
| 3. One click | A job anyone on call can run with an audit log | Rundeck, AWS Systems Manager Automation runbooks, Azure Automation runbooks |
| 4. Automatic | The system fixes itself; humans only review | Kubernetes HPA, KEDA, auto scaling groups |

#### Level 2: the mitigation as a script

```bash
#!/usr/bin/env bash
set -euo pipefail

ns="notifications"
deploy="sms-worker"
target="${1:-12}"
max=20

if ! [[ "$target" =~ ^[0-9]+$ ]] || [ "$target" -gt "$max" ]; then
  echo "replicas must be a number from 0 to ${max}, the SMS provider rate limit" >&2
  exit 1
fi

depth="$(kubectl -n "$ns" exec rabbitmq-0 -- rabbitmqctl list_queues name messages --quiet --no-table-headers | awk '$1 == "sms-outbound" {print $2}')"
echo "sms-outbound depth before: ${depth}"

kubectl -n "$ns" scale deployment "$deploy" --replicas="$target"
kubectl -n "$ns" rollout status deployment "$deploy" --timeout=180s
echo "scaled ${deploy} to ${target}; recheck depth in 5 minutes"
```

*scale-sms-workers.sh: the runbook's mitigation with the 20 replica limit built in.*

```bash
./scale-sms-workers.sh 12
```

```plaintext
sms-outbound depth before: 48213
deployment.apps/sms-worker scaled
deployment "sms-worker" successfully rolled out
scaled sms-worker to 12; recheck depth in 5 minutes
```

*Example output against the cluster. The depth will be whatever your queue holds.*

The guard rail matters as much as the command. The provider allows about 200 SMS per second, so scaling to 50 workers would only get messages rejected. The script refuses anything above 20, so nobody has to remember that at night.

#### Level 4: let the cluster do it

```yaml
apiVersion: keda.sh/v1alpha1
kind: ScaledObject
metadata:
  name: sms-worker
  namespace: notifications
spec:
  scaleTargetRef:
    name: sms-worker
  minReplicaCount: 3
  maxReplicaCount: 20
  triggers:
    - type: rabbitmq
      metadata:
        protocol: amqp
        queueName: sms-outbound
        mode: QueueLength
        value: "500"
      authenticationRef:
        name: rabbitmq-auth
```

*KEDA ScaledObject: scales sms-worker on queue length, between 3 and 20 replicas.*

KEDA watches the queue and adds workers when there are more than about 500 messages per replica, up to the same limit of 20. The `rabbitmq-auth` TriggerAuthentication holds the connection string from a Kubernetes Secret. Once this runs well, the backlog alert fires far less often, and the runbook gains a new first check: is KEDA healthy and at its maximum?

---

## 6. Keeping Runbooks Alive

Tvisha's old runbook was not wrong when it was written. It went stale. Runbooks rot whenever the system changes and the page does not.

1. **Keep them in Git** next to the alert rules and the service code, so changes go through review.
2. **Update after every incident:** the postmortem action list always includes "fix the runbook" if it was wrong or missing a step.
3. **Test them in game days:** once a quarter, a new team member follows each critical runbook on staging with no help.
4. **Show the last tested date** at the top, so readers know how much to trust it.
5. **Change the runbook in the same pull request** as any migration that moves servers, namespaces or tools.
6. **Delete dead runbooks** when their alert is removed, so search results stay clean.

---

## 7. The Next Festival Rush

Before Diwali, Tvisha's team ran a game day. A new hire, who had joined three weeks earlier, was given only the alert and the runbook link. They confirmed the backlog, ran the script and verified the queue in 7 minutes, and spotted one outdated dashboard link, which was fixed that afternoon.

On Diwali evening, bookings hit five times the normal rate. KEDA scaled the SMS workers from 3 to 18 on its own, and the queue never crossed the 5,000 message alert line. Nobody was paged. The only sign of the rush was a graph the next morning showing workers climbing and falling with the bookings.

> 💡 **The best runbook step is the one you automate away**
> 
> A runbook is a list of things a human has to do under stress. Every time a step is safe and repeatable, turn it into a script or an autoscaler. What remains in the document should be the judgement calls only a human can make.

---

## 8. Common Myths

**✅ Pros**

- Reality: a runbook is only as good as its last test; untested pages mislead people.
- Reality: short, exact steps beat long explanations when someone is paged at night.
- Reality: runbooks are written for the person who has never seen the system.
- Reality: automation grows out of runbooks; the runbook stays to cover the automation itself.

**❌ Cons**

- Myth: once written, a runbook is done.
- Myth: a good runbook explains the whole architecture in detail.
- Myth: experienced engineers do not need runbooks.
- Myth: if you automate, you no longer need runbooks.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Runbook on a wiki nobody owns | It rots after the next migration | Keep it in Git with the service and an owner |
| Commands with placeholders like YOUR_NAMESPACE | People guess wrong under pressure | Write exact, copy ready commands |
| No expected output or numbers | Nobody knows if the fix worked | Add normal values and a verify step |
| No limits on mitigation | Scaling or restarts make things worse | State limits and build them into scripts |
| Alert has no link to the runbook | Time is lost searching | Add runbook_url to every paging alert |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a runbook and what goes in one? | One alert or task; summary, impact, owner, checks, mitigation, verify, escalate, last tested |
| Runbook versus playbook? | Exact steps for one alert versus roles and decisions for a type of incident |
| How do you keep runbooks from going stale? | Git, review with code changes, postmortem actions, game day tests |
| How does an on call engineer find the right runbook? | runbook_url annotation on the alert, shown in the page |
| When do you automate a runbook? | When steps are repeated and safe; script with guard rails, then autoscaling or self healing |

#### A weak answer and a strong one

> A runbook is documentation that explains how to fix problems in production. We keep ours on Confluence.

> A runbook is a tested set of steps for one alert: what it means, the impact, the owner, quick checks with exact commands, a safe mitigation with limits, how to verify, and when to escalate. Every paging alert carries a runbook_url, the files live in Git next to the rules, and we test critical ones in quarterly game days. When a step is repeated, we automate it; our SMS backlog runbook became a guarded script and then a KEDA autoscaler, and that alert now rarely pages.

The strong answer lists the structure, explains how runbooks stay current and are found, and shows the path to automation with a real result.

---

## 11. Try This Today

- **Pick one alert:** choose the alert that paged most in your team last month, or any alert from a personal project.
- **Write the runbook:** use the eight sections from section 2. Every command must be exact and copy ready.
- **Test it on a free cluster:** start a local cluster with `kind create cluster` or minikube, deploy a small app, break it on purpose and follow only your runbook.
- **Link it:** add a `runbook_url` annotation to the matching Prometheus rule and check it with `promtool check rules`.

---

## 12. Key Takeaways

- A runbook is short, tested steps for one alert or task, written for someone who has never seen the system.
- Every good runbook has a summary, impact, owner, quick checks, mitigation with limits, verification, escalation and a last tested date.
- Put a runbook_url on every paging alert so the right page opens with one tap.
- Keep runbooks in Git, update them after incidents and test them in game days, or they will rot.
- Move repeated steps from document to script to one click to fully automatic.
- Next up is **Postmortem**, which shows how to learn from an incident without blame, including fixing the runbooks that let you down.
