# Alertmanager

*Monitoring & Logging › Prometheus*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-alertmanager

Kashvi joined a health insurance platform in Pune as its second DevOps engineer. Prometheus was already running, with 210 alert rules written by different teams over three years. Every one of them went straight to a single Slack channel called #alerts. On a normal week the channel received about 600 messages. People had muted it months ago.

One Sunday at 6:15 AM the disk on the primary Postgres server crossed 90 percent. The alert fired, landed in #alerts between 40 copies of a flapping CPU warning, and nobody saw it. At 7:02 AM the disk filled, the database stopped accepting writes, and the policy portal was down for 47 minutes. About 12,000 customers could not download their policy documents during a renewal week. Prometheus had done its job. The problem was everything after Prometheus, and that part is called Alertmanager.

![Map of this topic. A black header node reads Alertmanager and points to six parts. Alert flow, from Prometheus to receivers. Routing tree, where matchers pick receivers. Grouping and timing with group_wait and repeat_interval. Inhibition and silences to quiet the noise safely. amtool and HA, covering check, test and cluster. And Kashvi's alert storm together with interview questions.](../images/monitoring-logging-alertmanager/1796023834107-601039612.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Alertmanager Does

> 💡 **In one line**
> 
> Alertmanager is the Prometheus component that receives firing alerts, removes duplicates, groups related alerts into one notification, routes each group to the right team and channel, and lets you mute alerts with inhibition rules and silences.

Prometheus *decides* that something is wrong by evaluating alert rules. It does not send emails, Slack messages or pages. It pushes firing alerts to Alertmanager over HTTP, and Alertmanager decides *who* hears about it, *how* and *how often*.

Alertmanager is a separate binary from the Prometheus project. It listens on port **9093** for the web UI and API, and on port **9094** for cluster gossip when you run several copies. One Alertmanager cluster can serve many Prometheus servers.

---

## 2. How an Alert Travels

![Flow of one alert from top to bottom. An alert rule whose expression has been true for 10 minutes. Prometheus marks it pending, then firing. Alertmanager, in yellow, dedupes, groups and routes it. The inhibit and silence step, also yellow, drops whatever is muted. Finally the receivers, in black: PagerDuty, Slack and email.](../images/monitoring-logging-alertmanager/1796023835719-150359019.png)

*Prometheus decides that something is wrong. Alertmanager decides who hears about it.*

Here is the rule that should have saved Kashvi's Sunday. It lives in a rules file that Prometheus loads.

```yaml
groups:
  - name: postgres
    rules:
      - alert: PostgresDiskAlmostFull
        expr: |
          node_filesystem_avail_bytes{mountpoint="/var/lib/postgresql"}
            / node_filesystem_size_bytes{mountpoint="/var/lib/postgresql"} < 0.10
        for: 10m
        labels:
          severity: critical
          team: platform
        annotations:
          summary: "Postgres disk on {{ $labels.instance }} has under 10 percent free"
          runbook_url: "https://wiki.example.in/runbooks/postgres-disk"
```

*The for field keeps the alert pending until the condition has held for 10 minutes, which filters out short blips.*

Prometheus also needs to know where Alertmanager lives. List every Alertmanager instance; Prometheus sends each alert to all of them.

```yaml
alerting:
  alertmanagers:
    - static_configs:
        - targets:
            - alertmanager-0:9093
            - alertmanager-1:9093
            - alertmanager-2:9093

rule_files:
  - /etc/prometheus/rules/*.yml
```

*Part of prometheus.yml. On Kubernetes the Prometheus Operator fills this in for you.*

| Alert state | Where you see it | Meaning |
|---|---|---|
| inactive | Prometheus Alerts page | The expression returns nothing |
| pending | Prometheus Alerts page | True, but not yet for the full for duration |
| firing | Prometheus and Alertmanager | Sent to Alertmanager, resent while still true |
| resolved | Alertmanager notification | Stopped firing; sent if send_resolved is true |

---

## 3. The alertmanager.yml File

All the behaviour lives in one file with four main parts: `global`, `route`, `inhibit_rules` and `receivers`. This is the version Kashvi ended up with.

```yaml
global:
  resolve_timeout: 5m
  slack_api_url_file: /etc/alertmanager/secrets/slack-webhook

route:
  receiver: slack-alerts
  group_by: ['alertname', 'cluster', 'service']
  group_wait: 30s
  group_interval: 5m
  repeat_interval: 4h
  routes:
    - matchers:
        - severity="critical"
      receiver: pagerduty-oncall
      continue: true
    - matchers:
        - team="payments"
      receiver: slack-payments

inhibit_rules:
  - source_matchers:
      - alertname="NodeDown"
    target_matchers:
      - severity=~"warning|critical"
    equal: ['instance']

receivers:
  - name: slack-alerts
    slack_configs:
      - channel: '#alerts'
        send_resolved: true
  - name: slack-payments
    slack_configs:
      - channel: '#payments-alerts'
        send_resolved: true
        title: '{{ .CommonLabels.alertname }} on {{ .CommonLabels.service }}'
  - name: pagerduty-oncall
    pagerduty_configs:
      - routing_key_file: /etc/alertmanager/secrets/pd-routing-key
```

*Secrets are read from files, so the config itself can live in Git.*

- **global:** defaults shared by all receivers, such as the Slack webhook and how long to wait before treating an alert without updates as resolved.
- **route:** the routing tree. The top level route is the catch all and must name a receiver.
- **inhibit_rules:** mute some alerts while another, more important alert is firing.
- **receivers:** where notifications go: Slack, PagerDuty, email, Microsoft Teams, Opsgenie, generic webhooks and more.

---

## 4. Grouping and Timing

When a whole cluster has a bad minute, 40 alerts can fire at once. Grouping turns them into one message. Alerts with the same values for the `group_by` labels go into one group, and three timers control when that group notifies.

| Setting | Default | What it controls | Typical value |
|---|---|---|---|
| `group_wait` | 30s | How long to wait after the first alert of a new group, so related alerts arrive together | 30s |
| `group_interval` | 5m | How long to wait before notifying about new alerts added to a group that already notified | 5m |
| `repeat_interval` | 4h | How long before resending a notification for alerts that are still firing | 4h for Slack, 1h to 4h for pages |
| `resolve_timeout` | 5m | Fallback for alerts that arrive without an end time; Prometheus always sends one | 5m |

Group by too little, such as only `alertname`, and unrelated services share one message. Group by too much, such as `instance` and `pod`, and grouping does nothing. Kashvi settled on `alertname`, `cluster` and `service`.

---

## 5. The Routing Tree

Every alert enters at the root route and walks down the child routes in order. The first child whose `matchers` all match wins, and the alert stops there unless that child sets `continue: true`. If no child matches, the root receiver gets it.

![A routing tree. A black root route groups by alertname and cluster and has three children in one row. A yellow child for severity critical goes to pagerduty-oncall. A white child for team payments goes to slack-payments. A grey fallback, used when no child matched, goes to the default slack-alerts receiver.](../images/monitoring-logging-alertmanager/1796023837595-336297144.png)

*Children are checked top to bottom. continue: true lets one alert reach more than one receiver.*

Matchers use the same operators as PromQL: `=`, `!=`, `=~` and `!~`. The older `match` and `match_re` fields still work but are deprecated, so write `matchers` in new configs.

You can test the tree without sending anything. `amtool`, the command line tool shipped with Alertmanager, tells you which receivers a set of labels would reach.

```bash
amtool config routes test --config.file=alertmanager.yml severity=critical team=payments
amtool config routes test --config.file=alertmanager.yml severity=warning team=search
```

*A critical payments alert, then a warning from a team with no route of its own.*

```plaintext
pagerduty-oncall,slack-payments
slack-alerts
```

The first alert matched the critical route, and `continue: true` let it also reach the payments route. The second fell through to the root receiver.

---

## 6. Inhibition and Silences

Both mute alerts, but for different reasons.

- **Inhibition:** automatic and permanent, written in config. In the file above, when `NodeDown` fires for an instance, every warning and critical alert with the same `instance` label is muted. You get one page saying the node is down, not 15 pages about every service on it.
- **Silences:** manual and temporary, created in the UI or with amtool during planned work. They expire on their own.

```bash
amtool silence add \
  --alertmanager.url=http://localhost:9093 \
  --author=kashvi \
  --duration=2h \
  --comment="Resizing Postgres volume, ticket OPS-412" \
  alertname=PostgresDiskAlmostFull instance=db-1:9100
```

*Silence one alert on one host for two hours, with a reason others can read.*

```plaintext
3f8b2c1e-7d4a-4e9b-a6c2-91d0e5f47b18
```

The output is the silence ID. Run `amtool silence query` to list active silences and `amtool silence expire <id>` to end one early.

> **Note**
> 
> Always silence with specific matchers and a short duration. A silence on `severity="critical"` for a week hides every critical alert in the company, including the one you will need.

---

## 7. Checking, Running and High Availability

```bash
amtool check-config alertmanager.yml
docker run -d --name alertmanager -p 9093:9093 \
  -v "$PWD/alertmanager.yml:/etc/alertmanager/alertmanager.yml" \
  prom/alertmanager
```

*Validate the file, then run it locally with the official image.*

```plaintext
Checking 'alertmanager.yml'  SUCCESS
Found:
 - global config
 - route
 - 1 inhibit rules
 - 3 receivers
 - 0 templates
```

In production run at least two, usually three, Alertmanager instances. Start each with `--cluster.peer` pointing at the others so they gossip notification state and silences over port 9094. Do **not** put a load balancer in front of them for Prometheus; list all of them in `alerting.alertmanagers`, and the cluster makes sure only one notification goes out.

On Kubernetes most teams install the kube prometheus stack Helm chart, which runs Alertmanager through the Prometheus Operator. Teams can then add their own routes with the `AlertmanagerConfig` custom resource instead of editing one shared file.

---

## 8. Kashvi's Alert Storm, Replayed Properly

1. **Measure the noise:** export a week of #alerts and count messages per alert name. Five noisy rules caused 70 percent of messages.
2. **Fix or delete noisy rules:** add `for: 10m` to flapping CPU rules and remove three alerts nobody acted on.
3. **Label every rule** with `severity` and `team`, so routing has something to match.
4. **Build the tree:** critical goes to PagerDuty, team alerts go to team channels, the rest go to #alerts.
5. **Add inhibition** so NodeDown mutes the service alerts on the same instance.
6. **Test before shipping:** `amtool check-config` and `amtool config routes test` run in the CI pipeline on every change.

A month later, the Postgres disk crossed 90 percent again on a Saturday night. This time one PagerDuty page reached the on call engineer within a minute, with the runbook link in it. The volume was resized in 20 minutes, long before it filled. Weekly notifications had dropped from about 600 to 35.

> 💡 **What changed**
> 
> The alert rule was almost the same. What changed was everything after it: grouping, routing by severity and team, inhibition and a tested config. An alert only helps if the right person sees it once, quickly.

---

## 9. Myths and Mistakes Beginners Make

**✅ Pros**

- Reality: Prometheus fires alerts; Alertmanager handles delivery, grouping and muting.
- Reality: fewer, well routed alerts get faster responses than many unrouted ones.
- Reality: an Alertmanager cluster deduplicates, so each Prometheus should talk to every instance.
- Reality: silences are for planned work and should expire within hours.

**❌ Cons**

- Myth: Prometheus sends Slack messages itself.
- Myth: more alerts means better coverage.
- Myth: put Alertmanager behind a load balancer like any web app.
- Myth: a long silence is a fine fix for a noisy alert.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Every alert in one channel | People mute it and miss real incidents | Route by severity and team |
| No for duration on rules | Short blips page people at night | Add for: 5m or 10m |
| group_by on instance or pod | No real grouping, dozens of messages | Group by alertname, cluster, service |
| Child route order ignored | A broad route catches alerts first | Put specific routes above general ones |
| Secrets inside alertmanager.yml | Webhook URLs leak through Git | Use the _file fields and mounted secrets |
| Untested config changes | One typo stops all notifications | Run amtool check-config in CI |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Prometheus vs Alertmanager roles? | Prometheus evaluates rules and fires; Alertmanager dedupes, groups, routes, inhibits, silences |
| Explain group_wait, group_interval, repeat_interval | First notify delay, update delay for an existing group, resend delay |
| How does routing work? | Tree from the root, first matching child wins, continue to keep going, root as fallback |
| Inhibition vs silence? | Config based and automatic vs manual and time bound |
| How do you run it highly available? | Three instances with cluster peers, Prometheus sends to all, gossip dedupes |
| How do you reduce alert fatigue? | Fewer symptom based alerts, for durations, grouping, routing, runbooks |

#### A weak answer and a strong one

> Alertmanager sends alerts from Prometheus to Slack or email.

> Prometheus evaluates rules and pushes firing alerts to every Alertmanager in the cluster. Alertmanager dedupes them, groups them by labels like alertname and service, and walks a routing tree so critical alerts page through PagerDuty and the rest go to team Slack channels. Inhibition mutes service alerts when the node is down, and silences cover planned work. In my last team we cut weekly notifications from 600 to 35 this way and tested every config change with amtool in CI.

The strong answer explains the split of responsibility, names the real features and shows a measurable result.

---

## 11. Try This Today

This runs free on a laptop with Docker in about 30 minutes.

- **Get a webhook:** open `https://webhook.site` and copy your unique URL. It shows every request it receives.
- **Write a config:** a root route with one receiver using `webhook_configs` and that URL, with `group_wait: 10s`.
- **Run it:** start the `prom/alertmanager` image on port 9093 with your file mounted.
- **Fire a test alert:** run `amtool alert add alertname=TestAlert severity=warning --alertmanager.url=http://localhost:9093` and watch the JSON arrive on webhook.site after about 10 seconds.
- **Silence it:** add a silence for `alertname=TestAlert` and fire again to see that nothing is sent.

---

## 12. Key Takeaways

- Prometheus fires alerts; Alertmanager dedupes, groups, routes and mutes them.
- group_wait, group_interval and repeat_interval decide when and how often a group notifies.
- The routing tree matches labels top to bottom; continue: true sends one alert to several receivers.
- Inhibition is automatic muting in config; silences are manual and should be short and specific.
- Run three instances as a cluster, list all of them in Prometheus, and test configs with amtool.
- Next up is **Recording Rules**, which precompute expensive PromQL so dashboards load fast and alert rules stay simple.
