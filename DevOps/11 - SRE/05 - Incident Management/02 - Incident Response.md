# Incident Response

*SRE › Incident Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-incident-response

Rishi was an SRE at a bill payments app in Gurugram. One Saturday at 11:05 AM, electricity bill payments started failing for users in three states. Within twenty minutes, 41 people had joined the video bridge: developers, two managers, a product head and someone from finance asking for a revenue number. Everyone was talking, and nobody was in charge.

Two engineers acted at the same time without telling anyone. One scaled the biller API from 6 pods to 20, which opened even more database connections. The other restarted the database proxy, which dropped every connection that was still working. The support team, facing 3,800 tickets, got no update for 55 minutes. Payments stayed broken for 2 hours and 5 minutes and about 1.2 lakh users were affected. The technical fix, once someone looked calmly, took six minutes. The lesson Rishi took away was simple: the outage was long because the response had no structure.

![Map of this topic. A black header node reads Incident Response and points to six parts. What response means, coordination and not heroics. The roles, commander, operations, communications and scribe. Paging the right people, Alertmanager routes. The first ten minutes, declare, assign and stabilise. Communication, updates and handoffs. And interview questions, what they really ask.](../images/sre-incident-response/1796025357463-94260385.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Incident Response Is

> 💡 **In one line**
> 
> Incident response is the organised way a team works together during an incident: clear roles, one place to talk, one person making decisions and regular updates, so that the people fixing the problem can focus while everyone else stays informed.

The previous topic described the *phases* an incident moves through. Incident response is about the *people* moving it through those phases. Most modern practice borrows from the Incident Command System that fire services use: one commander, clear roles, a chain of communication and a small group doing the hands on work.

The main enemy is not the bug. It is chaos: duplicated work, conflicting changes, silent stakeholders and nobody able to say what the current plan is. Good response removes that chaos so the technical fix can happen quickly.

---

## 2. The Roles

For a small incident, one on call engineer may hold every role. For a big one, roles are split so no single person drowns. The names below follow Google's SRE books and PagerDuty's public response guide; your company may use slightly different titles.

![Role structure from top to bottom. A black node at the top: incident commander, owns decisions and priorities. It has three arrows down: operations lead, runs the technical work, highlighted in yellow. Communications lead, updates people outside. Scribe, keeps the timeline. The operations lead has an arrow down to subject matter experts, the database, network and app owners.](../images/sre-incident-response/1796025358197-574867440.png)

*Only the operations lead and the experts touch production. Everyone else keeps them free to do that.*

| Role | Main job | Does not do |
|---|---|---|
| Incident commander (IC) | Owns the incident, sets priorities, approves risky actions, decides when to escalate | Debug or type commands, because that steals attention from the big picture |
| Operations lead | Directs hands on work, makes sure only one change happens at a time | Write customer updates |
| Communications lead | Sends regular updates to support, leaders and the status page | Ask responders for status every two minutes |
| Scribe | Records times, decisions and actions in the incident channel or doc | Make technical decisions |
| Subject matter experts | Investigate and change their own systems when the ops lead asks | Make changes without announcing them |

> **Note**
> 
> The incident commander is a role, not a rank. A two year engineer can be IC while a director is on the call, and the director follows the IC's decisions during the incident.

---

## 3. Paging the Right People

Response starts with the right person being woken up, not a whole team and not nobody. In a Prometheus setup that is the job of Alertmanager routing. This is the config Rishi's team used for the payments team.

```yaml
global:
  resolve_timeout: 5m
route:
  receiver: slack-alerts
  group_by: ["alertname", "service"]
  group_wait: 30s
  group_interval: 5m
  repeat_interval: 4h
  routes:
    - matchers:
        - severity="page"
        - team="payments"
      receiver: payments-pager
      continue: true
    - matchers:
        - severity="page"
        - team="payments"
      receiver: payments-oncall-channel
receivers:
  - name: slack-alerts
    slack_configs:
      - api_url_file: /etc/alertmanager/secrets/slack-webhook
        channel: "#alerts"
  - name: payments-pager
    pagerduty_configs:
      - routing_key_file: /etc/alertmanager/secrets/pd-payments
        severity: critical
  - name: payments-oncall-channel
    slack_configs:
      - api_url_file: /etc/alertmanager/secrets/slack-webhook
        channel: "#payments-oncall"
        send_resolved: true
inhibit_rules:
  - source_matchers:
      - severity="page"
    target_matchers:
      - severity="ticket"
    equal: ["service"]
```

*alertmanager.yml. Secrets are read from files instead of sitting in the config.*

- **group_by and group_wait:** bundle related alerts into one notification so a single failure does not send 40 pages.
- **matchers:** send only `severity="page"` alerts for the payments team to PagerDuty. Everything else goes to a Slack channel.
- **continue: true:** lets the same alert also match the next route, so the on call phone rings and the team channel sees it.
- **inhibit_rules:** while a paging alert is firing for a service, mute the lower `ticket` alerts for that same service. Responders see the cause, not 30 side effects.

```bash
amtool check-config alertmanager.yml
```

*Always check the file before reloading Alertmanager. A broken config means nobody gets paged.*

```plaintext
Checking 'alertmanager.yml'  SUCCESS
Found:
 - global config
 - route
 - 1 inhibit rules
 - 3 receivers
 - 0 templates
```

---

## 4. The First Ten Minutes

The first ten minutes decide how the rest of the incident goes. A good on call engineer follows the same steps every time, even when the cause looks obvious.

1. **Acknowledge the page** so the escalation policy does not wake the next person.
2. **Confirm user impact** on the SLO dashboard: which users, how many, since when.
3. **Declare the incident** and open one channel, for example `#inc-3104-billpay`. All talk moves there.
4. **Take or assign incident commander.** Say it in writing: "I am IC for INC-3104."
5. **Pull in help:** page an operations lead and the expert for the failing system, plus a communications lead for a big incident.
6. **Post the first update** with impact, current action and the time of the next update.
7. **Freeze other changes:** pause deploys and ask that nobody touches production without telling the ops lead.

---

## 5. The Operations Lead's Toolbox

With roles in place, the ops lead directs the investigation. The rule is simple: **announce before you act, and one change at a time**. These are commands the ops lead on a Kubernetes platform reaches for early.

#### What changed recently?

```bash
kubectl get events -n billpay --sort-by=.lastTimestamp | tail -4
kubectl top pods -n billpay -l app=biller-api
```

*Recent cluster events, newest last, then live CPU and memory for the biller pods. kubectl top needs metrics-server installed.*

```plaintext
LAST SEEN   TYPE      REASON              OBJECT                               MESSAGE
14m         Normal    ScalingReplicaSet   deployment/biller-api                Scaled up replica set biller-api-6c9f7d8b5 to 20 from 6
9m          Warning   Unhealthy           pod/biller-api-6c9f7d8b5-k2v8n       Readiness probe failed: HTTP probe failed with statuscode: 503
6m          Warning   Unhealthy           pod/biller-api-6c9f7d8b5-q7x4m       Readiness probe failed: HTTP probe failed with statuscode: 503
2m          Warning   Unhealthy           pod/biller-api-6c9f7d8b5-t9w2c       Readiness probe failed: HTTP probe failed with statuscode: 503
NAME                          CPU(cores)   MEMORY(bytes)
biller-api-6c9f7d8b5-k2v8n    12m          310Mi
biller-api-6c9f7d8b5-q7x4m    9m           298Mi
biller-api-6c9f7d8b5-t9w2c    11m          305Mi
```

*Example output during Rishi's first incident, trimmed. Low CPU plus failing readiness probes points away from load and towards something the pods are waiting on, here the database.*

#### Quiet the noise without hiding the problem

During a big incident, side effect alerts keep paging people who are already on the call. A short, commented silence stops that noise. It must expire on its own so nothing stays hidden after the incident.

```bash
amtool silence add alertname=BillerApiHighLatency service=biller-api \
  --duration=1h \
  --comment="INC-3104 known symptom, IC Rishi" \
  --alertmanager.url=http://alertmanager:9093
```

*amtool prints the new silence ID. Silence only the known symptom, never the SLO alert that tells you whether users are still hurting.*

```plaintext
4f3b8c2e-91d7-4a6b-b5e0-7c2d1f9a8e63
```

---

## 6. Communication and Handoffs

People outside the response need to know three things: what is broken, what is being done and when they will hear next. The communications lead owns this so responders are never interrupted for status.

![Two rows showing how information flows. Top row from left to right: responders, with findings and actions. Then the operations lead, who combines them into one summary. Then the incident commander, who decides the next step, highlighted in yellow. An arrow drops to the second row: the communications lead writes the update. Then support and leaders in the internal channel. Then customers on the status page, a black node.](../images/sre-incident-response/1796025359141-381840099.png)

*Information flows up to the commander and out through one voice. Nobody else talks to customers during the incident.*

| Audience | Where | How often for a major incident | What to include |
|---|---|---|---|
| Responders | Incident channel | Continuously | Findings, proposed actions, decisions |
| Support and leaders | Internal updates channel or email | Every 15 to 30 minutes | Impact, current action, next update time |
| Customers | Status page, app banner | At start, on big changes, at the end | Plain language impact, no internal names or blame |

```plaintext
INC-3104 update 3 | SEV1 | 11:40 IST
Impact: electricity bill payments failing for about 60% of users in UP, Haryana and Punjab. Other bill types work.
Current action: biller-api scaled back to 6 pods, database proxy connection limit being raised.
Next update: 11:55 IST or sooner.
IC: Rishi | Comms: Neha
```

*An internal update. Same structure every time, so readers find what they need in seconds.*

> 💡 **Silence is the worst update**
> 
> When support hears nothing for 55 minutes, they assume nobody is working on it and escalate to leadership, who then join the bridge and add noise. "No change, still investigating, next update at 11:55" is a perfectly good update.

#### Handing off a long incident

Incidents longer than a few hours need handoffs, because tired people make bad decisions. A handoff is explicit: the outgoing IC writes a summary, the new IC confirms in the channel, and only then does the outgoing person leave.

```plaintext
Handoff INC-3104 | 15:00 IST | Rishi to Kavya
Status: mitigated at 13:12, monitoring
What we know: DB proxy max connections too low after Friday config change
Open actions: Arjun preparing permanent config fix, ETA 16:00
Risks: evening peak at 19:00 may push connections again
Kavya is now IC.
```

*Posted in the incident channel. The last line makes the change of ownership unmistakable.*

---

## 7. Rishi's Next Incident, Run Properly

A month later, a certificate expiry on a biller aggregator's endpoint broke mobile recharge payments at 7:20 PM on a weekday. The team now had written roles and a habit of using them.

1. **7:22 PM:** the SLO burn alert paged Rishi through the payments route. Rishi acknowledged and confirmed about 30% of recharges failing.
2. **7:24 PM:** Rishi declared INC-3187 as SEV1, opened the channel and wrote "I am IC". Arjun took operations lead, Neha took communications, and an intern volunteered as scribe.
3. **7:26 PM:** Neha posted the first internal update and a short status page notice. The deploy pipeline was paused.
4. **7:31 PM:** Arjun found TLS handshake errors in the gateway logs and announced the plan: route recharges to the backup aggregator. Rishi approved.
5. **7:39 PM:** traffic moved, error ratio back under 0.1%. Neha updated support and the status page.
6. **Next morning:** the scribe's timeline went straight into the postmortem, with an action item to monitor partner certificate expiry.

Users were affected for 19 minutes. Six people were on the call instead of 41, the support team got updates every 15 minutes and there were no conflicting changes. Same engineers, same tools, different structure.

---

## 8. Common Myths

**✅ Pros**

- Reality: the incident commander coordinates and decides; the best debugger should be debugging.
- Reality: a few focused responders work faster than a crowded bridge.
- Reality: regular updates with no news still stop escalations and rumours.
- Reality: roles scale down, and one person can hold all of them for a small incident.

**❌ Cons**

- Myth: the most senior engineer should always run the incident and fix it too.
- Myth: more people on the call means a faster fix.
- Myth: only send an update once you have something new to say.
- Myth: incident roles are too heavy for a small startup team.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| IC also debugging | Nobody watches the big picture, escalations are missed | IC hands technical work to an ops lead |
| Changes without announcing | Two fixes collide and make things worse | Announce in the channel, wait for the ops lead, one change at a time |
| Talking in DMs and side calls | Findings are lost and work is repeated | Keep everything in the one incident channel |
| Long silences to stakeholders | Leaders join the call and add pressure | Update on a fixed cadence, even with no news |
| Silencing the SLO alert | Nobody can tell when users recover | Silence only side effect alerts, with an expiry and a comment |

---

## 10. Interview Questions on This Topic

Senior SRE and DevOps interviews often include an incident scenario, and interviewers listen for coordination as much as for commands.

| Question | What a strong answer includes |
|---|---|
| What does an incident commander do? | Owns decisions and priorities, assigns roles, approves risky actions, does not debug |
| Who talks to customers during an outage? | A communications lead through the status page, on a fixed cadence |
| How do you avoid conflicting fixes? | Announce before acting, one change at a time, ops lead coordinates, change freeze |
| How do you hand off a long incident? | Written summary, open actions and risks, explicit confirmation of the new IC |
| How do you reduce alert noise during an incident? | Grouping and inhibition in Alertmanager, short silences with comments |

#### A weak answer and a strong one

> When something breaks, everyone who knows the system joins the call and we work together until it is fixed.

> The first responder declares the incident and either takes incident commander or hands it over. The IC assigns an operations lead for hands on work, a communications lead for updates every 15 to 30 minutes and a scribe for the timeline. Changes are announced in one channel and made one at a time. In one incident that structure brought our bridge from 41 people to 6 and impact from two hours to 19 minutes.

The weak answer describes the exact chaos that made Rishi's first outage long. The strong one names roles, a cadence and a rule for changes, and backs it with numbers.

---

## 11. Try This Today

Run a 30 minute tabletop exercise with two or three friends or teammates. It costs nothing.

- **Pick a scenario:** for example "checkout returns 500 errors for 40% of users after a deploy".
- **Assign roles:** one IC, one ops lead, one comms lead. If you are alone, play IC and write every message yourself.
- **Run it in a chat:** create a free Slack or Discord channel named `#inc-001-checkout` and post the declaration, three updates on a 10 minute cadence and a handoff note.
- **Bonus:** run Alertmanager locally with `docker run -p 9093:9093 prom/alertmanager`, then use `amtool` to add and expire a silence.

---

## 12. Key Takeaways

- Incident response is about coordination: roles, one channel, one decision maker and regular updates.
- The incident commander leads and decides but does not debug; the operations lead runs the hands on work.
- Announce every change and make one change at a time to avoid colliding fixes.
- A communications lead updates support, leaders and customers on a fixed cadence, even with no news.
- Long incidents need explicit, written handoffs.
- Next up is **Severity Levels**, which shows how to grade an incident so the right size of response kicks in every time.
