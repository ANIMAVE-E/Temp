# Alerts

*Monitoring & Logging › Grafana*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-alerts

Pranav was an SRE at a bus ticket booking company in Chennai that sold about 1.2 lakh tickets a day. The team had 214 Grafana alert rules, and every single one sent a message to one Slack channel called `#alerts`. CPU above 70% on a build agent, a disk at 80% on a test box, a pod restarting once in staging. On a normal day the channel got about 900 messages, so people muted it in the first week of joining.

On the first evening of the Pongal sale, a payment gateway change cut the payment success rate from 97% to 61%. A rule for that existed and fired at 11:40 PM, as message number 412 of the day, between two CPU warnings. Nobody saw it. The team learnt about the problem 47 minutes later from angry posts on social media, after about 3,100 failed bookings and an estimated ₹6 lakh of lost sales. The alert worked. The alerting did not.

![Map of this topic. A black header node labelled Alerts points to a dashed box with six parts. Yellow: what an alert rule is, query, condition and pending period. Yellow: routing, notification policies and contact points. White: how rules evaluate, reduce, threshold and states. White: less noise, grouping, silences and mute timings. White: rules as code, provisioning YAML. Grey: interview questions, what they really ask.](../images/monitoring-logging-alerts/1796024042573-89476871.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Grafana Alert Actually Is

> 💡 **In one line**
> 
> A Grafana alert rule is a query plus a condition that Grafana evaluates on a schedule; when the condition stays true for the pending period the alert fires, and notification policies route it by its labels to a contact point such as PagerDuty, Slack or email.

Panels show you a problem when you are looking. Alerts tell you when you are not. In the last two topics you built panels and variables. Grafana Alerting reuses the same data sources and the same query editors, so a query you trust on a panel can become a rule in a few clicks.

Grafana Alerting has its own built in Alertmanager, so you do not need a separate one to start. Many teams also run Prometheus alerting rules with the Prometheus Alertmanager. Both work, and the ideas are the same.

|  | Grafana Alerting | Prometheus rules with Alertmanager |
|---|---|---|
| Where rules live | Grafana database or provisioning files | Rule files loaded by Prometheus |
| Data sources | Prometheus, Loki, CloudWatch, SQL and more | Prometheus metrics only |
| Routing | Notification policies in Grafana | route tree in alertmanager.yml |
| Editing | UI, provisioning files, Terraform or API | YAML files in Git |
| Good fit | Teams already living in Grafana | Teams standardised on Prometheus |

---

## 2. The Parts of Grafana Alerting

Open **Alerting** in the Grafana menu and you will find these pieces. Learn their names, because each one answers a different question.

- **Alert rules:** what to check and when it counts as a problem. Rules live in a folder and an evaluation group, and the group sets how often they run, for example every 1 minute.
- **Labels:** key value pairs on a rule, such as `severity=critical` and `team=payments`. Routing is based on labels.
- **Annotations:** human text sent with the alert: a summary, a description and a `runbook_url`.
- **Contact points:** where a notification goes: email, Slack, PagerDuty, Opsgenie, Microsoft Teams, Telegram, a webhook and many more.
- **Notification policies:** a tree of label matchers that picks the contact point and controls grouping and repeat timing.
- **Silences and mute timings:** a silence stops notifications for matching alerts for a set time, such as during maintenance. A mute timing is a recurring window, such as weekends for non critical alerts.

---

## 3. How a Rule Is Evaluated

A Grafana managed rule is built from queries and expressions, each with a letter called a refId. The last one is the **condition**.

![How one alert rule works, in two rows. Top row from left to right: a white Query A node, success ratio from Prometheus. A white Reduce B node, last value per series. A yellow Threshold C node, is B below 0.9. An arrow goes down to the bottom row. Bottom row from left to right: a yellow Pending period node, true for 5 minutes. A white Notification policy node, match labels and group. A black Contact point node, PagerDuty or Slack.](../images/monitoring-logging-alerts/1796024043238-905065611.png)

*The rule decides whether something is wrong. The policy decides who hears about it.*

```plaintext
sum(rate(payments_total{status="success"}[5m]))
  / sum(rate(payments_total[5m]))
```

*Query A: share of payments that succeeded over the last 5 minutes. Use a fixed window in alert rules, so the window never depends on query interval settings.*

- **Reduce:** turns each time series into one number, using last, mean, max and so on.
- **Threshold:** compares that number, for example is below 0.9. Math expressions such as `$B * 100` are also allowed.
- **Evaluation interval:** how often the group runs. Every 1 minute is common.
- **Pending period:** how long the condition must stay true before the alert fires. It filters out short spikes.
- **No data and error handling:** what happens if the query returns nothing or fails. You can set the state to No Data, Error, Alerting, Normal or keep the last state.

> **Note**
> 
> Each series becomes its own alert instance. A query grouped by gateway gives one alert per gateway, each with a `gateway` label you can route on and show in the message.

---

## 4. Alert States

Every alert instance moves through a small set of states.

![Alert state flow. Top row from left to right: a white Normal node, condition false. An arrow labelled true leads to a yellow Pending node, waiting it out. A dotted arrow labelled false goes from Pending back to Normal. An arrow labelled true 5m, meaning true for 5 minutes, takes Pending moves to a black Alerting node, where a notification is sent. Below, when the condition becomes false, Alerting moves to a white Resolved message node, and the state returns to Normal.](../images/monitoring-logging-alerts/1796024044024-409424376.png)

*The pending period is the gap between noticing and paging.*

Grafana also offers a Prometheus compatible rules API, which is handy in scripts and during incidents. This lists each rule with its state; the output is from a Grafana 12 server and your rules will differ.

```bash
curl -s -H "Authorization: Bearer $GRAFANA_TOKEN" \
  http://localhost:3000/api/prometheus/grafana/api/v1/rules \
  | jq -r '.data.groups[].rules[] | "\(.state)\t\(.name)"'
```

```plaintext
firing	Payment success rate low
pending	Checkout p99 latency high
inactive	Booking API error ratio high
inactive	Seat lock queue backlog
```

Here `inactive` means Normal, `pending` means the condition is true but the pending period has not passed, and `firing` means notifications have gone out. When a firing alert clears, Grafana sends a resolved notification unless you turn that off on the contact point.

---

## 5. Rules as Code with Provisioning

Clicking rules together works for ten rules, not for two hundred. Grafana loads alerting resources from YAML files in `/etc/grafana/provisioning/alerting/`. You can also export any rule from the UI in this format with the Export button.

```yaml
apiVersion: 1
groups:
  - orgId: 1
    name: payments-critical
    folder: Payments
    interval: 1m
    rules:
      - uid: payment-success-low
        title: Payment success rate low
        condition: C
        data:
          - refId: A
            relativeTimeRange:
              from: 600
              to: 0
            datasourceUid: prom-main
            model:
              refId: A
              expr: sum(rate(payments_total{status="success"}[5m])) / sum(rate(payments_total[5m]))
          - refId: B
            datasourceUid: __expr__
            model:
              refId: B
              type: reduce
              expression: A
              reducer: last
          - refId: C
            datasourceUid: __expr__
            model:
              refId: C
              type: threshold
              expression: B
              conditions:
                - evaluator:
                    type: lt
                    params: [0.9]
        noDataState: Alerting
        execErrState: Error
        for: 5m
        labels:
          severity: critical
          team: payments
        annotations:
          summary: Payment success rate is below 90 percent
          runbook_url: https://wiki.example.com/runbooks/payments-success
```

*`__expr__` marks server side expressions. `for: 5m` is the pending period. `noDataState: Alerting` pages if payments stop reporting completely.*

For a payment metric, no data is itself a problem, so Pranav chose Alerting for no data. For a noisy batch job metric, Normal or keep last state is usually better.

---

## 6. Contact Points and Notification Policies

The rule only adds labels. The notification policy tree reads those labels and decides where the alert goes. Contact points and policies can live in the same provisioning folder.

```yaml
apiVersion: 1
contactPoints:
  - orgId: 1
    name: payments-pagerduty
    receivers:
      - uid: payments-pd
        type: pagerduty
        settings:
          integrationKey: ${PAGERDUTY_PAYMENTS_KEY}
  - orgId: 1
    name: team-slack
    receivers:
      - uid: team-slack
        type: slack
        settings:
          url: ${SLACK_WEBHOOK_URL}
policies:
  - orgId: 1
    receiver: team-slack
    group_by: [grafana_folder, alertname]
    group_wait: 30s
    group_interval: 5m
    repeat_interval: 4h
    routes:
      - receiver: payments-pagerduty
        object_matchers:
          - [team, =, payments]
          - [severity, =, critical]
        group_by: [alertname, gateway]
        repeat_interval: 1h
```

*Grafana expands environment variables in provisioning files, so secrets stay out of Git. Critical payments alerts page; everything else goes to Slack.*

| Timer | What it controls | Default |
|---|---|---|
| group_wait | How long to wait for more alerts before the first message of a new group | 30s |
| group_interval | How long to wait before telling you about new alerts added to an existing group | 5m |
| repeat_interval | How often to resend while a group is still firing | 4h |

Grouping matters. If 20 pods fail the same check, `group_by: [alertname]` sends one message listing 20 instances instead of 20 messages.

---

## 7. Pranav's Alerting, Rebuilt

1. **Count the noise:** export all 214 rules and check which ones fired in the last 30 days without anyone taking action.
2. **Delete or downgrade:** rules nobody acted on were deleted or moved to `severity=info`, leaving 38 rules.
3. **Alert on symptoms:** payment success rate, booking API error ratio and p99 latency, not CPU on a build agent.
4. **Add pending periods:** 5 minutes for most rules, so a 30 second spike never pages anyone.
5. **Route by labels:** critical goes to PagerDuty for the owning team, warning goes to that team's Slack channel.
6. **Add runbooks:** every critical rule got a `runbook_url` annotation with the first three checks.

> 💡 **What changed**
> 
> The Slack messages dropped from about 900 a day to about 40. On the first day of the next sale, the same gateway problem returned for a few minutes. The payment rule paged the on call engineer at minute 6, the runbook pointed to the gateway switch, and traffic moved to the backup gateway 4 minutes later. Fewer than 200 bookings failed.

---

## 8. Common Myths

**✅ Pros**

- Reality: an alert nobody acts on trains people to ignore the ones that matter.
- Reality: users feel symptoms like errors and latency, so alert on those first.
- Reality: a pending period removes most flapping without hiding real incidents.
- Reality: routing by labels means each team only hears its own alerts.

**❌ Cons**

- Myth: more alert rules means safer production.
- Myth: every CPU and memory spike deserves a page.
- Myth: alerts should fire the instant a threshold is crossed.
- Myth: one shared alerts channel keeps everyone informed.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No pending period | Short spikes page people at 3 AM | Set for to a few minutes for most rules |
| Every alert to one channel | Real alerts drown in noise | Route by team and severity labels |
| No runbook in annotations | On call wastes time guessing | Add runbook_url and a clear summary |
| Ignoring no data | A dead exporter looks like all is well | Decide no data handling per rule |
| Copying $__rate_interval from a panel | The rule window is hard to reason about | Use a fixed window like [5m] |
| Rules edited only in the UI | No review and no history | Provision YAML from Git or use Terraform |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does a Grafana alert rule work? | Queries, reduce, threshold condition, evaluation interval, pending period |
| Contact point versus notification policy? | Contact point is where; policy matches labels and decides which contact point |
| How do you reduce alert fatigue? | Symptom based rules, pending periods, grouping, severity routing, deleting unused rules |
| What is a silence? | A time bound mute for matching alerts, for example during planned maintenance |
| How do you handle no data? | Choose per rule; for critical business metrics, no data should alert |

#### A weak answer and a strong one

> I create an alert in Grafana when CPU goes above 80% and send it to Slack.

> I alert on symptoms like error ratio and p99 latency with a pending period of about 5 minutes. Rules carry severity and team labels, and notification policies route critical alerts to PagerDuty and warnings to the team's Slack, grouped by alertname. Every critical rule has a runbook link. At my last job we cut 214 noisy rules to 38 and the channel went from 900 messages a day to about 40.

---

## 11. Try This Today

This takes about 40 minutes on a laptop, with no paid tools.

- **Run Grafana:** start Grafana in Docker or use the Grafana Cloud free tier, and add the built in TestData data source.
- **Create a rule:** use a Random Walk query, a Reduce of last and a Threshold above 50, with a pending period of 1m.
- **Add a contact point:** use a free webhook testing site, or an email contact point if SMTP is set up.
- **Route it:** add a label `team=lab` and a notification policy that matches it.
- **Watch the states:** open the alert rule list and watch Normal, Pending and Firing change, then add a silence for 15 minutes.
- **Export it:** use Export on the rule and compare the YAML with the example in this lesson.

---

## 12. Key Takeaways

- An alert rule is queries, a reduce, a threshold condition and a pending period, evaluated on a schedule.
- Labels on the rule drive notification policies, which pick the contact point and group messages.
- Alert on user facing symptoms, add pending periods and attach a runbook to every critical rule.
- Use silences for planned work and mute timings for recurring quiet windows.
- Keep rules, contact points and policies as provisioned YAML in Git, with secrets in environment variables.
- Next up is **Dashboard Best Practices**, which brings panels, variables and alerts together into dashboards people can read in seconds during an incident.
