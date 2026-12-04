# Alerting

*AI Engineer › AI Safety & Evaluation › Production Monitoring* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/alerting

Metrics Collection in the previous lesson put every monitoring signal into one reliable store. This lesson covers Alerting. Alerting watches those stored metrics with rules and notifies the right person when something needs human attention. A good alert is rare and urgent and actionable. A bad alert wakes someone up for nothing and teaches the team to ignore pages.

![Collected metrics crossing a concerning threshold somewhere in live production alerting automatically notifying the right people the moment that happens the right team knowing about a real problem within minutes not days](../images/alerting/1785975187634-177986847.png)

*This is exactly what alerting provides: automatic immediate notification the moment collected data reveals something worth real attention.*

---

## 1. Introduction

### 1.1 What is it?

Alerting is a set of rules evaluated on metrics plus a routing layer that delivers notifications. A rule says which condition counts as a problem and how long it must last. The routing layer decides who hears about it and how. A page goes to the on call phone for urgent issues. A ticket or chat message handles issues that can wait until working hours.

### 1.2 Why does it exist?

Nobody can stare at dashboards all day. Metrics without alerts only help after someone already suspects a problem. Alerting exists so the system tells people when user experience or safety is at risk.

It also exists to protect people from noise. Grouping and silencing and severity routing make sure one real problem creates one clear notification instead of fifty.

### 1.3 Why should you learn it?

Alert design decides whether on call is calm or miserable. Teams that alert on every metric wobble suffer alert fatigue and then miss the alert that matters. Learning to alert on user impact and error budgets is one of the most practical skills in running AI systems.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A smoke detector that beeps every time you make tadka in the kitchen soon gets its battery removed. Then it cannot warn you about a real fire. A good detector is tuned to stay quiet for cooking smoke and loud for a real fire.
> 
> Alerts work the same way. Every false alarm makes the next real one less likely to be taken seriously.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Imagine an AI coding assistant startup in Gurugram with 140 alert rules. The on call engineer gets about 60 pages a week and most clear on their own within minutes. One night a model provider starts returning errors for one region. The page arrives along with nine unrelated pages and is snoozed like the others.
> 
> Users in that region get failures for three hours. After the review the team deletes most rules. It keeps a small set of alerts on user impact such as failed requests and judged answer quality and safety triggers. Pages drop to a few a week and the next outage is handled in minutes.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Collected metrics are only useful if someone looks at them at the right time. Alerting is what makes the right time happen. Without it monitoring is a history book. With bad alerting it is a car alarm that nobody listens to.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Alert rule | A condition on a metric plus a duration such as failure rate above 5 percent for 5 minutes |
| Page versus ticket | A page needs action now. A ticket can wait for working hours |
| SLO | Service level objective such as 99 percent of requests succeed over 30 days |
| Error budget | The failures the SLO allows. For 99 percent it is 1 percent of requests |
| Burn rate | How fast the error budget is being used compared with the normal allowed pace |
| Alert fatigue | When too many alerts make people ignore or mute them |
| Grouping and silencing | Merging related alerts and muting known alerts during maintenance |
| Runbook link | A link in the alert to the steps for handling it |

### 3.2 Fundamental principles

Five principles separate good alerts from noise.

- Alert on symptoms users feel such as failed requests and slow answers and bad or unsafe answers. Do not page on causes such as high CPU unless they directly hurt users.
- Every page must need a human action now. If nobody needs to act it should be a ticket or a dashboard.
- Use a duration or a burn rate so short blips do not page.
- Route by severity and ownership. Safety alerts go to the safety on call and quality alerts to the AI team.
- Every alert has a runbook link and a clear title that says what is wrong and where.

![Metrics Collection covered in the previous lesson reliably gathering data from every source compared with Alerting acting on that collected data the moment something actually needs attention](../images/alerting/1785975189775-120937087.png)

*This comparison shows exactly how alerting turns the reliable data foundation from metrics collection into real actionable notification.*

### 3.3 Important components

- Alert rules evaluated on metrics such as Prometheus rules or Grafana alert rules.
- An alert manager that groups and deduplicates and silences and routes.
- Notification channels such as PagerDuty for pages and Slack or email for lower severity.
- Runbooks for every paging alert.
- A regular review of which alerts fired and whether they were useful.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The rule engine evaluates every rule on a schedule such as every 30 seconds.
> - A rule whose condition holds becomes pending and then firing once its duration passes.
> - The alert manager groups firing alerts by labels such as service and release.
> - Routing sends each group to the right channel based on severity and owner.
> - The on call engineer acknowledges and follows the runbook.
> - When the condition clears the alert resolves and a resolve message is sent.

### 4.2 Internal processing

A burn rate alert compares how fast you are using the error budget with the normal pace. With a 99 percent SLO the budget is 1 percent failures. A 10 percent failure rate burns it ten times too fast. The Google SRE workbook suggests paging when the burn rate is above 14.4 over both a one hour window and a five minute window. At that pace about 2 percent of a 30 day budget is gone in one hour. The long window proves the problem is real and the short window makes the alert stop quickly once the problem is fixed.

![Metrics Collection covered in the previous lesson continuously feeds real live data alerting rules checking that data against defined concerning thresholds checking if a metric crosses a threshold serious enough to warrant immediate attention monitoring continuing quietly in the background as normal if no an alert firing immediately notifying the right person or team if yes](../images/alerting/1785975191407-311782657.png)

*This flow is exactly the practical process behind automatically notifying the right people the moment a real problem emerges.*

### 4.3 Data flow

Metrics flow from the store into the rule engine. Firing alerts flow to the alert manager with their labels. The alert manager sends grouped notifications to PagerDuty or Slack. Acknowledgements and resolutions flow back and are recorded. Serious alerts become inputs to Incident Detection.

![Why alerting matters as the action layer above collected metrics including collected data sitting unread in a dashboard providing no real protection alone turning Metrics Collection covered in the previous lesson into a genuinely actionable system and feeding directly into Incident Detection covered earlier in this module as the notification trigger](../images/alerting/1785975193126-327382089.png)

*Recognizing these benefits together is exactly why alerting is the essential actionable layer on top of reliably collected data.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Collected metrics feed alert rules. Firing alerts pass through an alert manager that groups and routes them. Urgent ones page the on call engineer and others become tickets or chat messages. Every page links to a runbook and serious ones lead to an incident.

![Live metrics flowing continuously from the shared collection pipeline covered in the previous lesson alerting rules evaluating every incoming metric against defined thresholds a breached threshold triggering an immediate targeted notification the right person or team receiving the alert and beginning investigation](../images/alerting/1785975194798-906102894.png)

*This end-to-end view is exactly how alerting turns continuously collected metrics into immediate targeted notifications.*

### 5.2 Component interaction

- Metrics Collection in the previous lesson provides the series every rule reads.
- Incident Detection earlier in this module groups firing alerts into declared incidents.
- Incident Response earlier in this module defines what happens after a page.
- Safety Monitoring and Performance Monitoring earlier in this module decide which signals deserve alerts.
- The next lesson covers Adversarial Testing which can also check that safety alerts fire during a simulated attack.

### 5.3 Scalability considerations

As systems grow the number of rules tends to explode. Use templates and labels so one rule covers every service. Base paging rules on SLOs instead of on each internal metric. A few dozen good rules can cover a large AI platform.

### 5.4 Where it fits in production

Alert rules live in version control next to the service. They are deployed with the service. The alert manager and paging tool are shared platform services. Each team owns its own rules and runbooks.

---

## 6. Examples

### 6.1 Beginner example

A developer sets a Grafana alert on a chatbot. If more than 5 percent of LLM calls fail for 5 minutes in a row a message is sent to a Telegram group. A two minute blip does not trigger it. A real provider outage does.

### 6.2 Intermediate example

A team defines an SLO of 99 percent successful answers over 30 days. They page on a fast burn rate over one hour and five minutes. They open a ticket on a slow burn rate over six hours. Separately any rise in the PII guardrail trigger rate pages the safety on call because it is a safety signal and not a reliability one.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> The Google SRE workbook chapter on alerting on SLOs walks through simple thresholds and then multi window and multi burn rate alerts. It shows why the last approach gives a good balance of fast detection and few false pages. Many teams now use this pattern through tools such as Sloth and Pyrra and the SLO features in Grafana and Datadog. AI teams apply it to request success and to judged answer quality.

---

## 7. Code Implementation

### 7.1 Complete implementation

The program below compares two rules on three hours of simulated failure rates. There is a three minute blip at minute 30 and a full provider outage from minute 100 to 139. The naive rule pages whenever failures exceed 5 percent. The burn rate rule pages only when both the one hour and five minute burn rates exceed 14.4.

```python
SLO = 0.99
BUDGET = 1 - SLO
PAGE_BURN = 14.4

minutes = 180
failure_rate = [0.004] * minutes
for m in range(30, 33):
    failure_rate[m] = 0.20
for m in range(100, 140):
    failure_rate[m] = 1.0


def window_rate(rates, end, size):
    window = rates[max(0, end - size + 1):end + 1]
    return sum(window) / len(window)


def pages(rule):
    started, firing = [], False
    for m in range(minutes):
        now = rule(m)
        if now and not firing:
            started.append(m)
        firing = now
    return started


def naive(m):
    return failure_rate[m] > 0.05


def burn_rate(m):
    long_burn = window_rate(failure_rate, m, 60) / BUDGET
    short_burn = window_rate(failure_rate, m, 5) / BUDGET
    return long_burn > PAGE_BURN and short_burn > PAGE_BURN


print("naive rule pages at minutes:", pages(naive))
fired = pages(burn_rate)
print("burn rate rule pages at minutes:", fired)
stop = next(m for m in range(fired[0], minutes) if not burn_rate(m))
print("burn rate alert resolves at minute:", stop)

```

Output:

```text
naive rule pages at minutes: [30, 100]
burn rate rule pages at minutes: [108]
burn rate alert resolves at minute: 144
```

### 7.2 Code explanation

- BUDGET is 1 percent because the SLO is 99 percent. A burn rate is the window failure rate divided by that budget.
- window_rate averages failure rates over the last N minutes.
- pages records only the minutes where a rule starts firing so each episode counts as one page.
- The naive rule pages for the harmless blip at minute 30 as well as for the outage.
- The burn rate rule ignores the blip and pages once at minute 108. That is eight minutes into a total outage which matches the roughly 8.6 minutes the one hour window needs at a 100 percent failure rate.
- It resolves at minute 144 shortly after the outage ends because the five minute window clears quickly.

### 7.3 Best coding practices

- Keep alert rules in version control and review changes like code.
- Put severity and team and runbook URL in rule labels and annotations.
- Write titles that say what is wrong and where such as Answer failures above budget on support-bot v13.
- Test rules against past data before turning them on.
- Alert when a key metric stops reporting.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Prometheus alerting rules with the for clause and Prometheus Alertmanager for grouping and inhibition and silences and routing.
- Grafana Alerting for rules across many data sources.
- Sloth and Pyrra generate multi window burn rate rules from an SLO definition.

### 8.2 Frameworks

The SLO and error budget approach from the Google SRE books is the main framework for paging decisions. OpenSLO is an open specification for writing SLOs in a vendor neutral format.

### 8.3 Tools

PagerDuty and Grafana OnCall and incident.io deliver pages with escalation policies. Slack and Microsoft Teams receive lower severity alerts. Cloud services such as Amazon CloudWatch alarms and Azure Monitor alerts and Google Cloud Monitoring alerting work for managed stacks.

### 8.4 When to use each

Use a simple threshold with a duration for a new or small service. Move to SLO burn rate alerts once you have a defined SLO and enough traffic. Use direct threshold alerts for safety signals where even a small rise matters regardless of any budget.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Problems reach people within minutes without anyone watching dashboards.
- Burn rate alerts page only for problems that threaten the SLO.
- Grouping and routing send one clear message to the right owner.

### 9.2 Drawbacks

- Bad rules create alert fatigue and burnout.
- Every rule needs upkeep as the system changes.
- Slow quality drift may not cross any rule and needs regular review.

### 9.3 Trade-offs

Sensitive rules detect faster but page more for noise. Strict rules page less but detect later. Burn rate alerts with two windows and two speeds get most of both. Fast burn pages now and slow burn opens a ticket.

### 9.4 Common mistakes

- Paging on causes such as CPU or memory instead of user symptoms.
- No duration so every blip pages.
- Alerts with no runbook or no owner.
- Only alerting on spikes and never on a metric that stops reporting.
- Never deleting alerts that nobody acts on.

---

## 10. Best Practices

### 10.1 Industry standards

The Google SRE books recommend alerting on symptoms and on SLO burn rate and keeping pages rare and actionable. The PagerDuty incident response guide and most on call handbooks follow the same idea. A common target is no more than a couple of pages per on call shift.

### 10.2 Optimization techniques

Review every page each week. Ask whether it needed action and whether it came early enough. Delete or demote alerts that never need action. Add alerts for incidents that users found first.

### 10.3 Performance recommendations

Evaluate rules every 15 to 60 seconds. Use recording rules for expensive expressions so alert evaluation stays fast. Make sure the alerting path does not depend on the same infrastructure it is watching.

---

## 11. Real Company Usage

### 11.1 Google

The Google SRE workbook describes multi window and multi burn rate alerting on SLOs including the 14.4 burn rate over one hour for fast burn pages.

### 11.2 PagerDuty

PagerDuty publishes guidance on alert fatigue and supports event rules and grouping and escalation policies for on call teams.

### 11.3 Grafana Labs

Grafana Alerting and Grafana SLO let teams define SLOs and generate burn rate alerts. Grafana OnCall handles paging and escalation.

### 11.4 Prometheus

Prometheus and its Alertmanager are the open source standard for rule based alerting with grouping and inhibition and silences.

### 11.5 Datadog

Datadog supports SLO burn rate alerts and anomaly monitors that flag unusual metric behaviour.

### 11.6 Amazon

Amazon CloudWatch alarms support static thresholds and anomaly detection bands and composite alarms that combine several conditions.

### 11.7 Production architecture

A typical production setup defines SLOs for answer success and latency and judged quality. Burn rate rules page for fast burns and open tickets for slow burns. Safety signals use direct thresholds that page the safety on call. Alertmanager or a paging tool groups and routes alerts with runbook links.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Design and test the alerting for an AI support bot. Define one SLO and write burn rate rules and a safety alert. Then replay a week of simulated metrics to count pages.

### 12.2 Step-by-step implementation

1. Define an SLO such as 99 percent of answers succeed and pass the output guardrail over 30 days.
2. Extend the code above with a slow burn rule of 6 over six hours that opens a ticket.
3. Add a separate rule that pages if the PII guardrail rate is more than three times its baseline for 10 minutes.
4. Simulate a week with two blips and one outage and one slow degradation.
5. Count pages and tickets and check that each real problem was caught once.
6. Write a short runbook for the page.

### 12.3 Production-ready approach

In production keep SLO based paging rules and safety rules in version control. Route through Alertmanager or a paging tool with escalation. Link runbooks. Review pages weekly and keep the alert set small.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a rule that divides by zero when traffic is zero at night and then fires or never fires. Another is a label mismatch so routing sends safety alerts to a channel nobody reads. Test routing by sending a test alert for each severity.

### 13.2 Debugging techniques

When an alert fired late plot the rule's expression over the incident window and see when it crossed. When an alert was noisy look at its history and find the pattern such as a nightly batch job or a deploy.

### 13.3 Monitoring

Track pages per week and the share that needed action and time to acknowledge. Use a dead man's switch alert that always fires and pages if it stops arriving so you know the alerting path itself is alive.

### 13.4 Logging

Keep a history of every alert with fire and resolve and acknowledge times and the person who handled it. This history drives the weekly review and post incident reviews.

### 13.5 Security

Do not put sensitive data such as user prompts into alert messages because they flow into chat tools and phones. Link to a secure dashboard instead. Restrict who can silence alerts so an attacker or a careless change cannot hide a problem.

### 13.6 Cost optimization

Noisy alerts cost engineer time and sleep which is the most expensive resource a team has. Fewer and better alerts save money and catch more real problems.

---

## 14. Summary

### 14.1 Key takeaways

- Alerting turns metrics into timely notifications for the right people.
- Page on user symptoms and SLO burn rate and not on every wobble.
- Use durations and two windows to ignore blips and recover fast.
- Safety signals deserve their own direct alerts.

### 14.2 Important points to remember

- Every page needs an action and a runbook.
- Group and route alerts by owner and severity.
- Review pages weekly and delete useless ones.
- The next lesson covers Adversarial Testing which attacks your own system on purpose to find weaknesses first.

### 14.3 Quick revision

Alerting evaluates rules on collected metrics and routes notifications by severity. Good alerts are rare and urgent and actionable and based on user impact. Burn rate alerts over two windows ignore blips and catch real outages. The next lesson covers Adversarial Testing which attacks your own system on purpose to find weaknesses first.

