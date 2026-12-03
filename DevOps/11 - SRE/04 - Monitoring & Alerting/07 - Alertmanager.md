# Alertmanager

*SRE › Monitoring & Alerting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-alertmanager

Inaya was the on call SRE for a digital lending app in Mumbai with about 2.1 million users. At 1:30 AM on a Tuesday the PostgreSQL primary in the `prod-mum` cluster crashed. Every service that used it started failing at once: the loan API, the KYC worker, the repayment scheduler, the notification service.

Prometheus did its job and fired. In six minutes, 340 alert messages landed in the `#alerts` Slack channel and PagerDuty phoned Inaya 23 times. Error rate alerts, latency alerts, health check alerts, each one from a different pod. The one alert that explained everything, `PostgresDown`, was somewhere in the middle of that flood. It took 19 minutes to spot it, and about 4,200 loan applications failed in that time.

The next morning the team lead asked a simple question: why did one broken database produce 340 messages? The answer was that nobody had configured the tool between Prometheus and the phone. That tool is Alertmanager.

![Map of this topic. A black header node says Alertmanager and points to six parts. What it does, after Prometheus fires. Routes and receivers, who gets which alert. Grouping and timing, one message instead of 300. Inhibition and silences, muting what is expected. Production setup, Inaya's 1:30 AM night. And interview questions, what they really ask.](../images/sre-alertmanager/1796026868355-181255368.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Alertmanager Actually Is

> 💡 **In one line**
> 
> Alertmanager is the Prometheus component that receives firing alerts, removes duplicates, groups related ones, mutes the ones you asked it to mute and sends the rest to the right people through Slack, PagerDuty, email or a webhook.

Prometheus decides *whether* something is wrong. It evaluates alert rules and, when a rule has been true for its `for` time, sends the alert to Alertmanager. Prometheus does not send Slack messages or phone calls. Alertmanager decides *who* hears about it, *how*, and *how often*.

Alertmanager is part of the Prometheus project, written in Go, and listens on port **9093**. It is open source under the Apache 2.0 licence and ships with a command line tool called `amtool`.

| Tool | Its job in alerting | Example |
|---|---|---|
| Prometheus | Evaluates rules and fires alerts | Error rate above 5% for 5 minutes |
| Alertmanager | Groups, routes, inhibits, silences and notifies | Send one grouped message to PagerDuty |
| PagerDuty or Opsgenie | On call schedules, escalation, phone calls | Call Inaya, then the backup after 10 minutes |
| Slack or email | Low urgency notification | Post warnings to #alerts |

---

## 2. How an Alert Travels

Prometheus needs to know where Alertmanager is. That goes in `prometheus.yml`, with the rule files next to it.

```yaml
alerting:
  alertmanagers:
    - static_configs:
        - targets:
            - alertmanager-0:9093
            - alertmanager-1:9093
            - alertmanager-2:9093
rule_files:
  - rules/*.yml
```

*Prometheus sends every firing alert to all three Alertmanager replicas. They talk to each other so only one notification goes out.*

```yaml
groups:
  - name: checkout
    rules:
      - alert: CheckoutHighErrorRate
        expr: |
          sum(rate(http_requests_total{job="checkout", status=~"5.."}[5m]))
            / sum(rate(http_requests_total{job="checkout"}[5m])) > 0.05
        for: 5m
        labels:
          severity: page
          service: checkout
          team: payments
          dependency: postgres
        annotations:
          summary: "Checkout 5xx above 5% for 5 minutes"
          runbook_url: "https://wiki.example.com/runbooks/checkout-errors"
```

*The labels on the rule are what Alertmanager routes on. Good labels make good routing possible.*

Once the alert arrives, Alertmanager passes it through a fixed pipeline.

![Alertmanager pipeline in two rows. First row: Prometheus fires and sends the alert with POST /api/v2/alerts. The route tree matches labels to a receiver, highlighted in yellow. Alerts are grouped by alertname, cluster and service, also yellow. Second row: inhibition and silences drop muted alerts. Notify handles dedupe, waiting and repeats. Finally Slack or PagerDuty tells the on call engineer once, shown in black.](../images/sre-alertmanager/1796026869703-649646365.png)

*Every alert follows the same path: route, group, mute, then notify.*

---

## 3. The Config File: Routes, Receivers and Timing

Everything lives in one file, usually `/etc/alertmanager/alertmanager.yml`. Here is a real shaped config for a small team.

```yaml
global:
  resolve_timeout: 5m

route:
  receiver: slack-default
  group_by: ['alertname', 'cluster', 'service']
  group_wait: 30s
  group_interval: 5m
  repeat_interval: 4h
  routes:
    - matchers:
        - severity="page"
      receiver: pagerduty-oncall
      continue: true
    - matchers:
        - team="data"
      receiver: slack-data

receivers:
  - name: slack-default
    slack_configs:
      - api_url_file: /etc/alertmanager/secrets/slack-url
        channel: '#alerts'
        send_resolved: true
        title: '{{ .Status | toUpper }}: {{ .CommonLabels.alertname }} on {{ .CommonLabels.service }}'
        text: '{{ range .Alerts }}{{ .Annotations.summary }} {{ end }}'
  - name: pagerduty-oncall
    pagerduty_configs:
      - routing_key_file: /etc/alertmanager/secrets/pagerduty-key
        send_resolved: true
  - name: slack-data
    slack_configs:
      - api_url_file: /etc/alertmanager/secrets/slack-url
        channel: '#data-alerts'

inhibit_rules:
  - source_matchers:
      - alertname="PostgresDown"
    target_matchers:
      - dependency="postgres"
    equal: ['cluster']
```

*One root route, two child routes, three receivers and one inhibit rule. Secrets are read from files, not written in the config.*

- **route:** the top of a routing tree. Every alert enters here and walks down the child `routes`.
- **matchers:** label conditions such as `severity="page"` or `service=~"checkout|cart"`. The older `match` and `match_re` keys still work but are deprecated.
- **receivers:** named destinations. One receiver can hold several integrations, for example Slack and email together.
- **group_by:** which labels make alerts belong together. All alerts with the same values become one notification.

Three timers decide how often people hear about a group. These are the defaults if you leave them out.

| Setting | Default | What it controls |
|---|---|---|
| group_wait | 30s | How long to wait after the first alert of a new group, so related alerts arrive in the same message |
| group_interval | 5m | How long to wait before sending an update when new alerts join an existing group |
| repeat_interval | 4h | How long before the same still firing group is sent again |
| resolve_timeout | 5m | When an alert without an end time is treated as resolved |

---

## 4. The Routing Tree

Routes form a tree. An alert enters at the root and goes to the **first** child route whose matchers fit. If no child matches, it stays with the root's receiver. Setting `continue: true` makes Alertmanager keep checking later sibling routes after a match.

![Routing tree from the config above. The black root route has the default receiver slack-default. It has three branches: severity equals page goes to pagerduty-oncall, highlighted in yellow. Team equals data goes to slack-data. Nothing matched stays on slack-default. From the page route, an arrow labelled continue true leads to a grey node, keeps checking later sibling routes.](../images/sre-alertmanager/1796026872522-59987488.png)

*Order matters. The first matching child wins unless continue is true.*

You never have to guess where an alert will go. `amtool` can test the tree with a set of labels.

```bash
amtool check-config /etc/alertmanager/alertmanager.yml
amtool config routes test --config.file=/etc/alertmanager/alertmanager.yml severity=page team=data service=etl
```

*The first command validates the file. The second shows every receiver this label set reaches.*

For this config the output looks like this. Because the page route has `continue: true`, the alert also reaches the data team's channel.

```plaintext
Checking '/etc/alertmanager/alertmanager.yml'  SUCCESS
Found:
 - global config
 - route
 - 1 inhibit rules
 - 3 receivers
 - 0 templates

pagerduty-oncall,slack-data
```

---

## 5. Inhibition and Silences

Grouping cuts the number of messages. Inhibition and silences cut the alerts that should never page anyone in the first place.

#### Inhibition: let the cause hide the symptoms

An inhibit rule says: while a *source* alert is firing, mute *target* alerts that share the same values for the labels in `equal`. In the config above, while `PostgresDown` fires in cluster `prod-mum`, every alert labelled `dependency="postgres"` in that same cluster is muted. The on call engineer sees the cause, not 300 symptoms.

#### Silences: planned quiet

A silence mutes matching alerts for a fixed time. You use it during a planned database upgrade, or while you already know about a problem and are fixing it.

```bash
amtool silence add alertname=CheckoutHighErrorRate cluster=prod-mum --duration=2h --comment="DB upgrade CHG-4821" --alertmanager.url=http://localhost:9093
amtool silence query --alertmanager.url=http://localhost:9093
```

*Add a two hour silence with a reason, then list active silences. The first command prints the new silence ID.*

```plaintext
3f9c2b1e-7d4a-4e8b-9a61-5c0d2e7f8b13
ID                                    Matchers                                            Ends At                  Created By  Comment
3f9c2b1e-7d4a-4e8b-9a61-5c0d2e7f8b13  alertname="CheckoutHighErrorRate" cluster="prod-mum"  2026-11-30 22:41:07 UTC  inaya       DB upgrade CHG-4821
```

> 💡 **Inhibit or silence?**
> 
> Inhibition is automatic and lives in config: it fires every time the source alert fires. A silence is manual, has an end time and should always carry a comment with a ticket or reason. If you find yourself adding the same silence every week, it should probably be an inhibit rule or a fix to the alert itself.

---

## 6. Running Alertmanager in Production

If Alertmanager is down, nobody gets paged. So production setups run more than one. Replicas form a cluster over a gossip protocol on port **9094** and share silences and notification state, so each alert is sent once.

```bash
alertmanager \
  --config.file=/etc/alertmanager/alertmanager.yml \
  --storage.path=/var/lib/alertmanager \
  --cluster.listen-address=0.0.0.0:9094 \
  --cluster.peer=alertmanager-1:9094 \
  --cluster.peer=alertmanager-2:9094
```

*Start one replica and point it at its two peers. Run the same on each of the three machines with the other two as peers.*

- **Send to every replica:** list all replicas in Prometheus, as shown earlier. Do not put a load balancer in front of them, because Prometheus is expected to reach each one.
- **Reload without restart:** send `SIGHUP` or `POST /-/reload` after changing the config. Run `amtool check-config` first in CI.
- **Watch the watcher:** add an always firing `Watchdog` alert routed to an external dead man's switch service. If its heartbeat stops, the whole alert path is broken.
- **On Kubernetes:** the Prometheus Operator runs Alertmanager as a StatefulSet, and teams can add their own routes with the `AlertmanagerConfig` custom resource.

> **Note**
> 
> Keep alertmanager.yml in Git and test routes in CI with amtool. A typo in a matcher does not crash anything; it just sends a page alert to the wrong place, and you find out at 2 AM.

---

## 7. Inaya's Night, Replayed Properly

Over the next sprint Inaya rebuilt the alert path. These were the changes, in order.

1. **Fix the labels:** every rule got `severity`, `service`, `team` and, where it applied, `dependency`.
2. **Group properly:** `group_by: ['alertname', 'cluster', 'service']` turned 40 pod alerts for one service into one message.
3. **Route by severity:** only `severity="page"` goes to PagerDuty; warnings go to Slack for working hours.
4. **Inhibit the symptoms:** the `PostgresDown` rule mutes every `dependency="postgres"` alert in the same cluster.
5. **Make it reliable:** three replicas in a cluster, a Watchdog alert, and the config checked by amtool in CI.
6. **Test it:** a game day in staging stopped the database on purpose and counted the notifications.

Two months later the primary crashed again during a cloud zone issue. This time Inaya's phone rang once, with `PostgresDown` on `prod-mum` in the title. Slack showed three grouped messages instead of 340. Inaya acknowledged in 2 minutes and the failover finished in 9, with fewer than 300 applications affected.

---

## 8. Common Myths

**✅ Pros**

- Reality: Prometheus only fires alerts; Alertmanager decides who is told and how.
- Reality: good grouping and inhibition can turn hundreds of alerts into a handful of messages.
- Reality: replicas gossip with each other and deduplicate, so three replicas still page once.
- Reality: a silence should be short, specific and carry a reason.

**❌ Cons**

- Myth: Prometheus sends the Slack messages itself.
- Myth: more alerts reaching people means better monitoring.
- Myth: running several Alertmanagers means getting several pages.
- Myth: a long silence is a fine way to deal with a noisy alert.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| group_by on instance or pod | One message per pod, so the flood comes back | Group by alertname, cluster and service |
| Everything routed to PagerDuty | Warnings wake people and pages get ignored | Page only on severity=page; send the rest to Slack |
| Load balancer in front of replicas | Some replicas miss alerts and dedupe breaks | List every replica in prometheus.yml |
| Webhook URLs and keys in the config | Secrets end up in Git | Use api_url_file and routing_key_file |
| Silences with no comment or end time in mind | Real problems stay muted for weeks | Short silences with a ticket in the comment |
| Never testing routes | A page alert silently lands in the wrong channel | Run amtool config routes test in CI |

---

## 10. Interview Questions on This Topic

Alertmanager questions usually test whether you understand the gap between detecting a problem and telling a human.

| Question | What a strong answer includes |
|---|---|
| What is the difference between Prometheus alerting and Alertmanager? | Prometheus evaluates rules and fires; Alertmanager groups, routes, inhibits, silences and notifies |
| Explain group_wait, group_interval and repeat_interval | Defaults 30s, 5m, 4h and what each one delays |
| Inhibition vs silence? | Inhibition is rule based and automatic; a silence is manual with an end time |
| How do you run Alertmanager in HA? | Several replicas clustered on port 9094, Prometheus sends to all of them |
| How do you know alerting itself works? | Watchdog alert to a dead man's switch, amtool checks in CI, game days |

#### A weak answer and a strong one

> Alertmanager sends alerts from Prometheus to Slack. You configure the Slack URL and it works.

> Prometheus decides that something is wrong; Alertmanager decides who hears about it. I group by alertname, cluster and service, route only severity page to PagerDuty, and use inhibit rules so a database outage hides the hundreds of downstream symptoms. We run three replicas in a cluster, test routes with amtool in CI and have a Watchdog alert. That took one incident from 340 messages to 3.

The strong answer names the split of responsibility, uses the real settings and ends with a measurable result.

---

## 11. Try This Today

Run Alertmanager locally with Docker in about 20 minutes, for free.

```bash
docker run -d --name am -p 9093:9093 prom/alertmanager:v0.28.1
curl -s -XPOST http://localhost:9093/api/v2/alerts -H 'Content-Type: application/json' -d '[{"labels":{"alertname":"TestAlert","service":"checkout","severity":"page"},"annotations":{"summary":"Practice alert"}}]'
docker exec am amtool alert query --alertmanager.url=http://localhost:9093
docker exec am amtool silence add alertname=TestAlert --duration=1h --comment="lab test" --alertmanager.url=http://localhost:9093
```

*Start Alertmanager, push a fake alert with the API, list it, then silence it.*

- **Look:** open `http://localhost:9093` and find your alert, then the silence you added.
- **Route:** write your own `alertmanager.yml` with two child routes, mount it with `-v`, and test it with `amtool config routes test`.
- **Inhibit:** add an inhibit rule, push a source and a target alert, and watch the target disappear from the UI's default view.

---

## 12. Key Takeaways

- Prometheus fires alerts; Alertmanager groups, routes, inhibits, silences and notifies.
- Good labels on alert rules are what make routing and grouping work.
- group_wait, group_interval and repeat_interval (30s, 5m, 4h by default) control how often people hear about a group.
- Inhibit rules let one cause hide its symptoms; silences are short, manual and need a reason.
- Run three clustered replicas, send to all of them, and test config and routes with amtool.
- Next up is **Alert Fatigue**, which explains why too many alerts make on call engineers miss the ones that matter, and how to fix it.
