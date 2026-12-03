# Escalation Policies

*Monitoring & Logging › Alerting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-escalation-policies

Pari was a site reliability engineer at a UPI payments company in Bengaluru that processes about 40 lakh transactions a day. The team used PagerDuty, and every critical alert went to whoever was on call that week. That was the whole setup: one schedule, one person, no second level.

On a Saturday at 11:20 PM the payment success rate on the UPI API dropped from 99.4 percent to 71 percent after a bank side certificate change. The alert fired within two minutes. The engineer on call that week was at a family wedding with the phone on silent in a bag. PagerDuty kept notifying the same phone, again and again, because there was nobody else in the policy. At 12:08 AM a customer support lead finally reached Pari on WhatsApp. In those 48 minutes about 18,000 transactions failed. The alerting worked, the paging tool worked, and still nobody came. What was missing was an **escalation policy**.

![Map of this topic. A black header node reads Escalation Policies and points to six parts. Levels and timeouts: who is next and after how long. Policy as code: Terraform for PagerDuty. Notification rules: push, SMS and call. Functional or hierarchical escalation: another team or a manager. Schedules: rotations and overrides. And Pari's silent phone together with interviews.](../images/monitoring-logging-escalation-policies/1796026226297-548047528.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Escalation Policy Is

> 💡 **In one line**
> 
> An escalation policy is an ordered list of people or on call schedules to notify for an incident, with a timeout at each level, so that if the first person does not acknowledge in time the page automatically moves to the next one until somebody takes ownership.

People are not machines. Phones die, networks drop in lifts and basements, and people fall asleep through a ring. An escalation policy accepts that and plans for it. Instead of hoping the on call engineer always answers, it says: if nobody acknowledges within 5 minutes, page the secondary; if still nobody, page the manager.

Escalation policies live in the paging tool, not in Prometheus or Alertmanager. PagerDuty, incident.io On call, Splunk On Call, Jira Service Management and Grafana Cloud IRM all have them. Alertmanager only hands the alert over; the paging tool decides who is called and when.

> An alert is only finished when a named human has said: I have got this.

---

## 2. The Parts of a Policy

| Part | What it means | Typical value |
|---|---|---|
| Level (rule) | One step in the order of who gets paged | Primary, then secondary, then manager |
| Target | A schedule or a specific user at that level | UPI Primary schedule |
| Escalation timeout | Minutes to wait for an acknowledgement before moving on | 5 to 15 minutes for critical services |
| Loops | How many times to run the whole policy again if nobody acknowledges | 1 or 2 extra loops |
| Acknowledgement timeout | If an acknowledged incident is not resolved in time, it pages again | 30 minutes |
| Urgency | High urgency notifies right away; low urgency can wait | Critical alerts high, warnings low |

The acknowledgement timeout is easy to miss and very useful. It catches the person who acknowledged from bed, meant to get up, and fell asleep again.

---

## 3. How a Page Escalates

![Escalation flow from top to bottom. Alertmanager sends an event through the Events API v2. Level 1 is the primary on call from the UPI Primary schedule, in yellow. If there is no acknowledgement in 5 minutes, it goes to level 2, the secondary on call from the UPI Secondary schedule, also yellow. If there is no acknowledgement in 10 minutes, it goes to level 3, the engineering manager, who joins and finds people. If there is still no acknowledgement in 15 minutes, the whole policy repeats, with num_loops set to 2, shown in black.](../images/monitoring-logging-escalation-policies/1796026227193-662704304.png)

*Each level only gets paged if the level before it stays silent. An acknowledgement at any point stops the escalation.*

When anyone at any level acknowledges, the escalation stops and that person owns the incident. If they later reassign it, the new owner gets notified directly.

#### Personal notification rules sit inside each level

An escalation policy decides *who*. Each user's notification rules decide *how* that person is reached. A sensible set for high urgency pages looks like this.

| Minutes after being paged | Method | Why |
|---|---|---|
| 0 | Mobile app push | Fastest, works on data |
| 1 | SMS | Works when mobile data is weak |
| 3 | Phone call | Hard to sleep through, breaks through most silent modes if allowed |

> **Note**
> 
> Make sure your escalation timeout is longer than your own notification rules. If level 1 escalates after 2 minutes but your phone call only comes at minute 3, you will never get the call, and level 2 gets woken for nothing.

---

## 4. Schedules and Rotations

Levels usually point at schedules, not at individual people, so the policy never has to change when the rota changes.

| Pattern | How it works | Good for |
|---|---|---|
| Weekly primary and secondary | Each engineer is primary one week and secondary the next | Small teams of 4 to 8 |
| Follow the sun | Bengaluru covers the day in IST, another region covers the night | Teams spread across time zones |
| Business hours plus night layer | Different people for working hours and nights | Teams that want shorter night duty |
| Overrides | A one off swap for leave, a wedding or exams | Every team, every month |

The fix for Pari's Saturday was not heroics. It was an override: the engineer going to the wedding should have handed the shift to someone else for that evening, and a secondary level should have been there in case they forgot.

---

## 5. Escalation Policy as Code

Clicking policies together in a web UI works until someone edits a level by mistake and nobody notices. Pari's team moved everything into Terraform with the official PagerDuty provider.

```hcl
terraform {
  required_providers {
    pagerduty = {
      source  = "PagerDuty/pagerduty"
      version = "~> 3.0"
    }
  }
}

locals {
  rotation = ["pari@example.in", "ishaan@example.in", "meera@example.in", "tanvi@example.in"]
}

data "pagerduty_user" "upi" {
  for_each = toset(concat(local.rotation, ["kavya.em@example.in"]))
  email    = each.value
}

resource "pagerduty_schedule" "upi_primary" {
  name      = "UPI Primary"
  time_zone = "Asia/Kolkata"

  layer {
    name                         = "Weekly"
    start                        = "2026-12-07T10:00:00+05:30"
    rotation_virtual_start       = "2026-12-07T10:00:00+05:30"
    rotation_turn_length_seconds = 604800
    users                        = [for e in local.rotation : data.pagerduty_user.upi[e].id]
  }
}

resource "pagerduty_schedule" "upi_secondary" {
  name      = "UPI Secondary"
  time_zone = "Asia/Kolkata"

  layer {
    name                         = "Weekly"
    start                        = "2026-12-07T10:00:00+05:30"
    rotation_virtual_start       = "2026-11-30T10:00:00+05:30"
    rotation_turn_length_seconds = 604800
    users                        = [for e in local.rotation : data.pagerduty_user.upi[e].id]
  }
}

resource "pagerduty_escalation_policy" "upi" {
  name      = "UPI Payments"
  num_loops = 2

  rule {
    escalation_delay_in_minutes = 5
    target {
      type = "schedule_reference"
      id   = pagerduty_schedule.upi_primary.id
    }
  }

  rule {
    escalation_delay_in_minutes = 10
    target {
      type = "schedule_reference"
      id   = pagerduty_schedule.upi_secondary.id
    }
  }

  rule {
    escalation_delay_in_minutes = 15
    target {
      type = "user_reference"
      id   = data.pagerduty_user.upi["kavya.em@example.in"].id
    }
  }
}

resource "pagerduty_service" "upi" {
  name                    = "UPI Payments API"
  escalation_policy       = pagerduty_escalation_policy.upi.id
  acknowledgement_timeout = 1800
}

resource "pagerduty_service_integration" "alertmanager" {
  name    = "Alertmanager"
  service = pagerduty_service.upi.id
  type    = "events_api_v2_inbound_integration"
}
```

*Two weekly schedules where the secondary is offset by one week, a three level policy that loops twice, a service with a 30 minute acknowledgement timeout and an Events API v2 integration for Alertmanager.*

- **pagerduty_schedule:** a weekly layer with `rotation_turn_length_seconds = 604800` (7 days). The secondary uses a `rotation_virtual_start` one week earlier, so this week's secondary is last week's primary.
- **rule:** each block is one level. `escalation_delay_in_minutes` is the wait before moving to the next level.
- **num_loops = 2:** after level 3, the whole policy runs again up to two more times.
- **acknowledgement_timeout = 1800:** an acknowledged but unresolved incident pages again after 30 minutes.
- **events_api_v2_inbound_integration:** creates the integration key Alertmanager uses as its routing key.

```bash
terraform fmt -check
terraform init
terraform validate
terraform plan -out=oncall.plan
```

*The provider reads the API token from the PAGERDUTY_TOKEN environment variable, so it never sits in the code.*

With a valid token, the last lines of the plan look like this; your output will list every resource first.

```plaintext
Plan: 5 to add, 0 to change, 0 to destroy.

Saved the plan to: oncall.plan
```

On recent 3.x versions of the provider, `terraform validate` also prints a deprecation warning for `pagerduty_schedule`. PagerDuty has added `pagerduty_schedulev2` on its newer Schedules API, which describes shifts with recurrence rules instead of layers. The layer based resource above still works and is what most existing setups use; check the provider docs before starting a new one.

---

## 6. Connecting Alertmanager to the Policy

Alertmanager sends critical UPI alerts to the PagerDuty service. From there, the service's escalation policy takes over.

```yaml
route:
  receiver: platform-slack
  group_by: ['alertname', 'service']
  routes:
    - matchers:
        - team="upi"
        - severity="critical"
      receiver: upi-pagerduty

receivers:
  - name: upi-pagerduty
    pagerduty_configs:
      - routing_key_file: /etc/alertmanager/secrets/pd-upi-key
        severity: critical
        description: '{{ .CommonAnnotations.summary }}'
        details:
          runbook: '{{ .CommonAnnotations.runbook_url }}'
  - name: platform-slack
    slack_configs:
      - api_url_file: /etc/alertmanager/secrets/slack-webhook
        channel: '#platform-alerts'
```

*Critical UPI alerts go to the PagerDuty service with the runbook link in the details. Everything else goes to Slack.*

> 💡 **repeat_interval is not escalation**
> 
> Alertmanager's repeat_interval only resends the same notification to the same receiver. It never moves to a different person. Real escalation needs a paging tool with levels, timeouts and acknowledgement, which is why critical alerts are routed there.

---

## 7. Functional and Hierarchical Escalation

The word escalation is also used for something the on call engineer does by choice, after acknowledging.

![Decision after a page. A black node reads on call acknowledges and takes a first look at the problem. A yellow question asks what is needed to fix it. If the runbook covers it, fix it yourself by following the runbook, in white. If the problem is in another team's system, use functional escalation and page the DB team, in yellow. If the impact grows, use hierarchical escalation to an incident commander or manager, in white.](../images/monitoring-logging-escalation-policies/1796026228009-371724424.png)

*Automatic escalation finds the first responder. Manual escalation brings in the right help.*

- **Functional escalation:** bring in another team with the right skills, for example by paging the database team's own policy from the incident.
- **Hierarchical escalation:** bring in someone with more authority, such as an incident commander or manager, when customers, money or public communication are at stake.

Write down when to do each. A common rule is: if you are not making progress after 15 to 20 minutes on a critical incident, escalate. Asking for help early is a skill, not a weakness.

---

## 8. Pari's Night, Replayed Properly

The week after the outage, Pari rebuilt on call for the UPI service with the team.

1. **Two schedules:** a weekly primary and a secondary offset by one week, four engineers in the rotation.
2. **Three levels:** primary for 5 minutes, secondary for 10 minutes, then the engineering manager, with two loops.
3. **Notification rules checked:** every engineer set push at 0, SMS at 1 and a call at 3 minutes, and allowed PagerDuty calls through silent mode.
4. **Acknowledgement timeout:** 30 minutes, so an acknowledged but forgotten incident pages again.
5. **Overrides as a habit:** anyone with a wedding, exam or flight swaps the shift in advance.
6. **Everything in Terraform:** changes go through pull requests, so nobody silently removes a level.

Two months later the same kind of bank side failure hit at 1:15 AM. The primary on call was on a flight and had forgotten to set an override. After 5 minutes without an acknowledgement, PagerDuty paged the secondary, who acknowledged at 1:21 AM and rolled back the certificate change by 1:34 AM. About 1,900 transactions failed instead of 18,000, and nobody had to be reached on WhatsApp.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: escalation is a safety net for normal human gaps, not a punishment.
- Reality: a second level costs one rarely used page and saves long outages.
- Reality: Alertmanager repeats notifications; only a paging tool escalates.
- Reality: asking for help early shortens incidents.

**❌ Cons**

- Myth: if escalation fires, the primary on call did something wrong.
- Myth: a single on call person is enough for a small team.
- Myth: repeat_interval in Alertmanager is the same as escalation.
- Myth: escalating to a manager means you could not handle it.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Only one level in the policy | One silent phone means nobody responds | Add a secondary and a final level |
| Timeouts of 30 minutes or more | Half an hour passes before backup is paged | Use 5 to 15 minutes for critical services |
| Levels pointing at named people | The policy breaks when someone leaves or is on leave | Point levels at schedules |
| Escalation timeout shorter than personal rules | The phone call never happens, level 2 is woken early | Keep escalation delay above your call delay |
| Same person as primary and secondary | Both levels go to one phone | Offset the secondary rotation by one turn |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is an escalation policy? | Ordered levels, targets, timeouts, loops, stops on acknowledgement |
| How would you design on call for a team of five? | Weekly primary and secondary schedules, overrides, a manager level, sensible timeouts |
| Does Alertmanager escalate? | No, it routes and repeats; escalation happens in the paging tool |
| Functional vs hierarchical escalation? | Another team's skills versus more authority, and when to use each |
| How do you keep policies from drifting? | Manage them as code with Terraform and review changes |

#### A weak answer and a strong one

> Escalation means if the on call person does not answer, we call the manager.

> An escalation policy is an ordered set of levels in the paging tool. For a critical service I would page the primary schedule, wait 5 minutes for an acknowledgement, then page a secondary schedule offset by one week, then a manager after 10 more minutes, and loop twice. Each person's notification rules go push, SMS, then a call within the timeout. An acknowledgement timeout re-pages forgotten incidents, and the whole thing is in Terraform so changes are reviewed.

The strong answer gives real numbers, shows how the pieces fit together, and mentions how the setup stays correct over time.

---

## 11. Try This Today

Build and test a small escalation policy in about 45 minutes.

- **Create an account:** on PagerDuty's free plan or a free trial, and add yourself and one friend as users.
- **Make two schedules:** a primary with you and a secondary with your friend, both weekly in the Asia/Kolkata time zone.
- **Create a policy:** primary at level 1 with a 5 minute timeout, secondary at level 2.
- **Trigger a test incident:** from the service page, do not acknowledge it, and watch it move to your friend after 5 minutes.
- **Check your notification rules:** and set push, SMS and a call within the escalation timeout.

---

## 12. Key Takeaways

- An escalation policy pages the next level automatically when nobody acknowledges in time.
- Point levels at schedules, keep timeouts at 5 to 15 minutes for critical services and add loops.
- Personal notification rules must fit inside the escalation timeout.
- Use overrides for leave and an acknowledgement timeout for forgotten incidents.
- Alertmanager routes and repeats; the paging tool escalates.
- Functional escalation brings in skills, hierarchical escalation brings in authority.
- Next up is **Incident Response Basics**, which covers what the on call engineer and the team do once someone has acknowledged the page.
