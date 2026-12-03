# Escalation

*SRE › Incident Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-escalation

Kian was the on call SRE at a stock broking app in Mumbai with about 9 lakh active traders. On a Monday at 9:17 AM, two minutes after the market opened, order placement started failing for roughly 14% of requests. Kian checked the order service, restarted two pods, rolled back Friday's release and read logs. Nothing helped. The database dashboards looked odd, but Kian did not know the database well and did not want to wake the DBA team, who had been up late for a migration.

At 10:09 AM, 52 minutes in, Kian finally paged the database on call. The DBA found the problem in 6 minutes: after a replica failover overnight, the connection pooler still pointed half the traffic at a read only node. About 40,000 traders saw failed orders during the busiest hour of the day, and support received over 6,000 complaints. The postmortem had one line in bold: *the fix took 6 minutes; finding the person who could fix it took 52.* Kian was asked to write the team's escalation rules.

![Map of this topic. A black header node reads Escalation and points to a dashed box with six parts. What escalation is, getting the right help. Two directions, functional and hierarchical. Escalation policies, automatic paging levels. When to escalate, time boxes and triggers. How to escalate, a clear four line ask. And interview questions, what they really ask.](../images/sre-escalation/1796026967464-83330209.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Escalation Is

> 💡 **In one line**
> 
> Escalation is the act of bringing more expertise, authority or attention into an incident than the current responder has, either automatically when nobody acknowledges a page or deliberately when the responder decides help is needed.

Escalation is not an admission of failure. The on call engineer is a first responder, not the person who knows every system. A good responder recognises quickly when the problem is outside their area and pulls in the right person. A slow escalation, like Kian's 52 minutes, usually costs far more than a slightly early one.

There are two kinds to keep apart. **Automatic escalation** happens inside the paging tool when a page is not acknowledged in time. **Human escalation** happens when someone who already owns the incident decides they need a specialist or a decision maker. Teams need both.

---

## 2. Two Directions: Functional and Hierarchical

|  | Functional escalation | Hierarchical escalation |
|---|---|---|
| What you need | Expertise you do not have | Authority or a business decision |
| Who you pull in | DB team, network team, security, a vendor such as your cloud provider | Engineering manager, director, head of support, leadership |
| Typical trigger | "I do not understand what this component is doing" | "We may need to halt trading, issue credits or tell regulators" |
| Example in Kian's case | Paging the DBA on call about the connection pooler | Telling the head of engineering that orders were failing at market open |
| Speed needed | Minutes, the clock is running | Minutes for SEV1, an update for smaller incidents |

In a big incident both happen at once. The specialists fix the system while managers decide about customer messages, compensation and whether any regulator must be informed. In financial services in India, some outages must be reported to the regulator within a set time, which is exactly why leadership needs to hear about a major incident early.

---

## 3. Escalation Policies: Automatic Paging Levels

An escalation policy tells the paging tool who to page and in what order when nobody responds. PagerDuty, incident.io, Splunk On-Call and Grafana Cloud IRM all have the same idea under slightly different names.

![Escalation policy flow from top to bottom. A white node: the incident is triggered when the alert reaches PagerDuty. A yellow node: level 1, the primary, has 5 minutes to acknowledge. With no ack it moves to level 2, the secondary, with 10 minutes to acknowledge. With no ack it moves to level 3, the engineering manager, with 15 minutes to acknowledge. With no ack it loops back to level 1, up to 2 more times, shown in grey. An ack at any of the three levels leads to a black node: someone owns it and escalation stops.](../images/sre-escalation/1796026968215-441027611.png)

*Each level only gets paged if the level before it stays silent.*

Kian's team keeps the policy in Terraform so changes are reviewed like code. This uses the official PagerDuty provider.

```hcl
terraform {
  required_providers {
    pagerduty = {
      source  = "PagerDuty/pagerduty"
      version = "~> 3.0"
    }
  }
}

data "pagerduty_schedule" "orders_primary" {
  name = "Orders Primary"
}

data "pagerduty_schedule" "orders_secondary" {
  name = "Orders Secondary"
}

data "pagerduty_user" "eng_manager" {
  email = "eng-manager@example.in"
}

resource "pagerduty_escalation_policy" "orders" {
  name      = "Orders Escalation"
  num_loops = 2

  rule {
    escalation_delay_in_minutes = 5
    target {
      type = "schedule_reference"
      id   = data.pagerduty_schedule.orders_primary.id
    }
  }

  rule {
    escalation_delay_in_minutes = 10
    target {
      type = "schedule_reference"
      id   = data.pagerduty_schedule.orders_secondary.id
    }
  }

  rule {
    escalation_delay_in_minutes = 15
    target {
      type = "user_reference"
      id   = data.pagerduty_user.eng_manager.id
    }
  }
}
```

*escalation.tf: three levels, then loop.*

- **rule:** one escalation level. Rules run in the order they are written.
- **escalation_delay_in_minutes:** how long this level has to acknowledge before the next level is paged.
- **schedule_reference:** pages whoever is on call in that schedule right now, so the policy never needs editing when people swap shifts.
- **user_reference:** pages a named person, useful for a manager level.
- **num_loops:** how many extra times to run through all levels if nobody acknowledges at all.

```bash
terraform plan
```

*Run with a PagerDuty API token in the PAGERDUTY_TOKEN environment variable.*

```plaintext
Terraform will perform the following actions:

  # pagerduty_escalation_policy.orders will be created
  + resource "pagerduty_escalation_policy" "orders" {
      + id        = (known after apply)
      + name      = "Orders Escalation"
      + num_loops = 2
      ...
    }

Plan: 1 to add, 0 to change, 0 to destroy.
```

*Shortened output of terraform plan for this file. Your output will list each rule in full.*

---

## 4. When to Escalate

The biggest problem in escalation is not the tooling. It is hesitation. People wait because they do not want to bother a senior, or because they feel one more idea will crack it. Kian's fix was to replace judgement with simple written triggers.

| Trigger | Escalate to | Why |
|---|---|---|
| No progress after 15 minutes on a SEV1 or SEV2 | The owning team's on call | Time boxing stops silent struggling |
| The problem is in a system you do not own | That system's on call, right away | Functional expertise saves the most time |
| SEV1 declared | An incident commander and the engineering manager | Coordination and decisions need their own people |
| Data loss, security exposure or money at risk | Security on call and leadership, immediately | Legal, regulatory and customer decisions follow |
| Cloud or vendor service misbehaving | A support case at the highest severity your plan allows | Only the vendor can see inside their service |

> **Note**
> 
> Escalating is cheap and reversible. If the specialist joins and the problem turns out to be simple, they leave after five minutes. Not escalating is expensive and cannot be undone, because the minutes of outage are already gone.

---

## 5. How to Escalate Well

A page that says "orders broken, please help" makes the specialist start from zero. A good escalation answers four questions in four lines: who you need, what is the impact, what you have already tried, and what you want from them.

```bash
#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -ne 5 ]; then
  echo "usage: $0 <team> <severity> <impact> <tried> <ask>" >&2
  exit 1
fi

team="$1"
sev="$2"
impact="$3"
tried="$4"
ask="$5"
now="$(TZ=Asia/Kolkata date '+%H:%M %Z')"

message="Escalating to ${team} (${sev}) at ${now}
Impact: ${impact}
Tried: ${tried}
Ask: ${ask}"

printf '%s\n' "$message"

payload="$(jq -n --arg text "$message" '{text: $text}')"
curl -fsS -X POST -H 'Content-Type: application/json' \
  --data "$payload" "${SLACK_WEBHOOK_URL:?set SLACK_WEBHOOK_URL first}"
echo
```

*escalate.sh: builds a four line escalation and posts it to the incident channel through a Slack incoming webhook.*

```bash
./escalate.sh "DBA on call" SEV1 \
  "14% of order placements failing since 09:17" \
  "rolled back Friday release, restarted order pods, no change" \
  "check pgbouncer targets after last night's failover"
```

```plaintext
Escalating to DBA on call (SEV1) at 09:32 IST
Impact: 14% of order placements failing since 09:17
Tried: rolled back Friday release, restarted order pods, no change
Ask: check pgbouncer targets after last night's failover
ok
```

*The script prints the message, and the final ok is the reply from Slack's webhook.*

Then page the person through the paging tool as well. A Slack message alone can sit unread at night. The message gives context, and the page makes sure a phone rings.

1. **Decide fast:** check the triggers table; if any line matches, escalate now.
2. **Page, do not only message:** use the paging tool so the right on call is woken up.
3. **Send the four lines:** team, impact, what you tried, what you need.
4. **Hand over clearly:** say who owns what, for example "DBA owns the pooler, I keep watching order errors".
5. **Log it:** add the escalation time to the incident timeline for the postmortem.

---

## 6. Escalation Paths in a Real Incident

In a SEV1, escalation fans out. The incident commander becomes the hub so the on call engineer can keep working instead of answering everyone.

![Escalation paths in a big incident from top to bottom. A yellow node: the on call engineer is stuck after 15 minutes and escalates to a black node, the incident commander, who owns coordination. The commander branches three ways: functional escalation to the DB team, network or a vendor; hierarchical escalation to a manager or director; and a comms lead for the status page and support. Functional escalation leads to a yellow node, the fix applied by the right expert. Hierarchical escalation leads to a yellow node, a decision made about rollback, credits or notices.](../images/sre-escalation/1796026968958-144915849.png)

*Specialists bring the fix, leaders bring the decisions, and the incident commander keeps them in step.*

#### Escalating to a cloud provider

When the problem is inside a managed service, such as RDS, Azure SQL Database or Cloud SQL, open a support case at the highest severity your support plan offers for a production outage, and mention the case ID in the incident channel. Response time targets depend on the plan you pay for, so look them up before you need them. Also check the provider's health dashboard, such as the AWS Health Dashboard or Azure Service Health, because the provider may already know.

---

## 7. Kian's Rules in Action

Kian's team adopted three changes: the 15 minute rule for SEV1 and SEV2, the four line escalation format, and an escalation policy in Terraform where every service had a primary, a secondary and a manager level. The DBA team also added their on call schedule to the order service's runbook, so nobody had to search for a name.

Seven weeks later, at 9:21 AM on a Thursday, order latency jumped after a cache cluster lost a node. The on call engineer saw the cache errors, recognised it was not their system and escalated to the platform on call at 9:24 with four clear lines. The platform engineer had traffic moved to a healthy node by 9:31. Total impact: 10 minutes and a few hundred slow orders, not 52 minutes and 40,000 failed ones.

> 💡 **Escalate on a timer, not on a feeling**
> 
> Feelings say "one more try". A timer says "15 minutes are up, page the owner". Teams that write the timer down escalate earlier, and their incidents end sooner.

---

## 8. Common Myths

**✅ Pros**

- Reality: early escalation is good judgement, and strong teams praise it in postmortems.
- Reality: specialists would rather join for five minutes than learn about an outage the next morning.
- Reality: escalation policies page automatically, so silent pages still reach a human.
- Reality: telling leadership early lets them make decisions while there is still time.

**❌ Cons**

- Myth: escalating means you could not handle the problem.
- Myth: waking a senior engineer at night will annoy them.
- Myth: if the primary misses a page, the incident just waits.
- Myth: managers should only hear about incidents once they are fixed.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Struggling alone for an hour | Outage lasts far longer than the fix needs | Use a 15 minute time box for SEV1 and SEV2 |
| Vague escalation messages | The specialist starts from zero | Send team, impact, tried and ask |
| Only messaging on Slack | Nobody sees it at night | Page through the paging tool as well |
| Escalation policy points at named people | Pages go to someone who left the rotation | Target schedules, not individuals |
| Not telling leadership about a SEV1 | Customer and regulatory decisions come too late | Make hierarchical escalation automatic for SEV1 |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is the difference between functional and hierarchical escalation? | Expertise versus authority, with an example of each |
| How is an escalation policy built? | Levels, timeouts, schedule targets, loops, kept as code |
| When would you escalate during an incident? | Time box, ownership, severity, data or money at risk |
| What do you include in an escalation message? | Impact, what was tried, a specific ask, and a page not only a chat message |
| How do you build a culture where people escalate early? | Written triggers, blameless postmortems that praise early escalation |

#### A weak answer and a strong one

> Escalation is when you cannot fix an issue so you call your manager or a senior engineer to help.

> Escalation brings in expertise or authority. Functional escalation pulls in a specialist like the DBA on call; hierarchical escalation brings in managers for decisions like customer credits. Our policy pages the primary, then the secondary after 5 minutes, then the manager, and it is managed in Terraform. We also have a 15 minute rule for SEV1: no progress, page the owning team with impact, what we tried and a clear ask. That rule cut one class of incidents from about 50 minutes to about 10.

The strong answer separates the two directions, explains the automatic policy and shows a written rule with a measured result.

---

## 11. Try This Today

- **Draw your path:** write down who you would page for the database, network, security and your cloud provider. If you do not know, that is your first gap.
- **Practise the format:** save `escalate.sh`, create a free Slack workspace with an incoming webhook, and send a test escalation with the four lines.
- **Read a policy as code:** run `terraform init` and `terraform validate` on the escalation file from section 3. Validation works without a PagerDuty account.
- **Write the trigger:** propose a 15 minute escalation rule for SEV1 and SEV2 to your team and add it to the incident runbook.

---

## 12. Key Takeaways

- Escalation brings in more expertise or authority than the current responder has.
- Functional escalation finds the specialist; hierarchical escalation finds the decision maker.
- Escalation policies page level after level automatically, and should target schedules, not named people.
- Use written triggers like a 15 minute time box instead of waiting for a feeling.
- A good escalation is a page plus four lines: team, impact, what you tried and what you need.
- Next up is **Runbooks**, which shows how written, tested steps let the on call engineer act fast and know exactly when to escalate.
