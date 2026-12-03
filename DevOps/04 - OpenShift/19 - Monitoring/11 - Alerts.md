# Alerts

*OpenShift › Monitoring*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-alerts

Veer was the only DevOps engineer at a logistics company in Gurugram. The shipment tracking app ran on a 9 node OpenShift cluster, and the cluster sent every alert to a shared email address. By the time Veer joined, that inbox had 6,200 unread messages. Nobody opened it anymore, and honestly, nobody could.

One Wednesday at 4:40 PM, the PostgreSQL volume behind the tracking app hit 100% full. The database stopped accepting writes, and for 70 minutes about 14,000 parcels showed no updates to customers. In the review Veer searched the inbox and found the warning: `KubePersistentVolumeFillingUp` had fired two full days earlier, buried between hundreds of copies of the same 12 noisy alerts. The cluster had done its job. The alerting setup had not. This lesson is about fixing that.

![Map of this topic. A black header node, Alerts, points to six parts in a dashed box. What an alert is, a query that stays true. Routing notifications, Slack, pager and webhook. Alert lifecycle, pending, firing and resolved. Silences and Watchdog, and Veer's full disk. Built in alerts, what OpenShift ships. Interview questions, what they really ask.](../images/openshift-alerts/1796023536786-919953716.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Alert Is

> 💡 **In one line**
> 
> An alert is a PromQL condition that Prometheus checks on a schedule; when it stays true for a set time the alert fires, and Alertmanager groups it, routes it by its labels and notifies the right people through channels like Slack, a pager service or a webhook.

Two parts work together. **Prometheus** (and Thanos Ruler for some user workload rules) evaluates alerting rules and decides *whether* something is wrong. **Alertmanager** decides *who hears about it, how and how often*. In OpenShift, the platform Alertmanager runs as `alertmanager-main-0` and `alertmanager-main-1` in the `openshift-monitoring` namespace.

A good alert is something a human must act on. A graph is for looking at. An alert is for waking someone up, or at least interrupting their day, so every alert has a cost.

---

## 2. The Alert Lifecycle

Every alert moves through a small set of states. Knowing them explains most of the confusion beginners have, like "why did it not fire immediately?"

![Alert states in two rows. Top row: inactive, the expression returns nothing. Pending, in yellow, the expression is true but waiting for the for duration. Firing, in black, the alert is sent to Alertmanager. Bottom row: resolved, the expression is false again, followed by a resolved notice if send_resolved is on.](../images/openshift-alerts/1796023537851-522386927.png)

*The for duration filters out short blips before anyone is notified.*

| State | What it means | Where you see it |
|---|---|---|
| Inactive | The expression returns no results | Alerting rules tab, no active alerts |
| Pending | True, but not yet for the full for duration | Observe, then Alerting, filtered by Pending |
| Firing | True for longer than for; sent to Alertmanager | Alerts list, Slack, pager |
| Silenced | Firing, but a silence stops notifications | Alerts list with the Silenced state |
| Resolved | The expression stopped returning results | A resolved message, if enabled |

If an alert has `for: 10m` and the problem lasts 6 minutes, nobody is notified. That is deliberate. It trades a few minutes of delay for far fewer false alarms.

---

## 3. Alerts OpenShift Ships With

A fresh OpenShift cluster already has a large set of alerting rules for the platform, written and maintained by Red Hat. You get them without writing a single line.

| Alert | Severity | What it tells you |
|---|---|---|
| Watchdog | none | Always firing on purpose, to prove the alert pipeline works |
| KubePodCrashLooping | warning | A container keeps restarting |
| KubePersistentVolumeFillingUp | warning or critical | A volume is filling and will soon be full, or is almost full |
| KubeNodeNotReady | warning | A node has stopped reporting Ready |
| ClusterOperatorDegraded | warning | A core cluster operator cannot work correctly |
| AlertmanagerReceiversNotConfigured | warning | Alerts have nowhere to go yet |

Platform alerts use the severities `critical`, `warning` and `info`. Your own applications add alerts with **PrometheusRule** objects in their namespaces once user workload monitoring is enabled. The next topic covers writing those rules in depth; here is a short one so you can see what an alert carries:

```yaml
apiVersion: monitoring.coreos.com/v1
kind: PrometheusRule
metadata:
  name: tracking-api-alerts
  namespace: tracking
spec:
  groups:
    - name: tracking-api
      rules:
        - alert: TrackingApiHighErrorRate
          expr: |
            sum(rate(http_requests_total{namespace="tracking", status=~"5.."}[5m]))
            /
            sum(rate(http_requests_total{namespace="tracking"}[5m])) > 0.05
          for: 10m
          labels:
            severity: critical
          annotations:
            summary: More than 5% of tracking API requests are failing
            description: 'Error ratio is {{ $value | humanizePercentage }} for the last 10 minutes.'
            runbook_url: https://wiki.example.com/runbooks/tracking-api-errors
```

*Labels like severity drive routing. Annotations carry the human message and the runbook link.*

---

## 4. Seeing What Is Firing

In the console, open **Observe**, then **Alerting**. It has three tabs: **Alerts**, **Silences** and **Alerting rules**. You can filter by state, severity and source (platform or user). Developers see alerts for their own project in the same place.

From the command line, the Alertmanager pod includes `amtool`:

```bash
oc -n openshift-monitoring exec alertmanager-main-0 -c alertmanager -- \
  amtool alert query --alertmanager.url=http://localhost:9093
```

On Veer's cluster, after cleanup, the output looked like this (your alerts will differ):

```plaintext
Alertname                      Starts At                Summary                                                                                  State
Watchdog                       2026-11-02 03:12:40 UTC  An alert that should always be firing to certify that Alertmanager is working properly.  active
KubePersistentVolumeFillingUp  2026-11-26 09:41:10 UTC  PersistentVolume is filling up.                                                          active
KubePodCrashLooping            2026-11-26 10:05:55 UTC  Pod is crash looping.                                                                    suppressed
```

`suppressed` means a silence or an inhibition rule is holding that alert back. It is still evaluated, it just does not notify anyone.

---

## 5. Routing Notifications

Out of the box, the platform Alertmanager has routes but no real destinations, which is why `AlertmanagerReceiversNotConfigured` fires on new clusters. You configure it through the `alertmanager-main` secret, either in the console under **Administration**, then **Cluster Settings**, then **Configuration**, then **Alertmanager**, or with the CLI:

```bash
oc -n openshift-monitoring get secret alertmanager-main \
  --template='{{ index .data "alertmanager.yaml" }}' | base64 --decode > alertmanager.yaml

oc -n openshift-monitoring set data secret/alertmanager-main \
  --from-file=alertmanager.yaml
```

*Download the current config, edit it, then upload it. The operator reloads Alertmanager for you.*

This is the config Veer ended up with. Each alert walks down the routes and goes to the first match:

```yaml
global:
  resolve_timeout: 5m
route:
  receiver: default
  group_by: [namespace, alertname]
  group_wait: 30s
  group_interval: 5m
  repeat_interval: 12h
  routes:
    - matchers:
        - alertname = "Watchdog"
      receiver: deadmans-switch
      repeat_interval: 5m
    - matchers:
        - severity = "critical"
      receiver: oncall-pager
    - matchers:
        - severity = "warning"
      receiver: slack-platform
    - matchers:
        - severity = "info"
      receiver: "null"
inhibit_rules:
  - source_matchers:
      - severity = "critical"
    target_matchers:
      - severity = "warning"
    equal: [namespace, alertname]
receivers:
  - name: default
    slack_configs:
      - api_url: https://hooks.slack.com/services/T000/B000/XXXX
        channel: "#platform-alerts"
        send_resolved: true
  - name: slack-platform
    slack_configs:
      - api_url: https://hooks.slack.com/services/T000/B000/XXXX
        channel: "#platform-alerts"
        send_resolved: true
        title: '[{{ .Status | toUpper }}] {{ .CommonLabels.alertname }}'
        text: '{{ .CommonAnnotations.summary }}'
  - name: oncall-pager
    pagerduty_configs:
      - routing_key: REPLACE_WITH_INTEGRATION_KEY
        send_resolved: true
  - name: deadmans-switch
    webhook_configs:
      - url: https://heartbeat.example.com/ping/openshift-prod
  - name: "null"
```

*Replace the Slack URL, pager key and heartbeat URL with your own. Keep real secrets out of Git.*

| Setting | What it controls | Veer's value |
|---|---|---|
| group_by | Which alerts are bundled into one message | namespace and alertname |
| group_wait | How long to wait to collect a new group before sending | 30s |
| group_interval | How long before sending new alerts added to a group | 5m |
| repeat_interval | How often to remind about an alert still firing | 12h |
| inhibit_rules | Mute a warning while a matching critical fires | critical hides warning |

![Alert routing, top to bottom. Firing alerts from Prometheus and Thanos Ruler, in black, reach Alertmanager, in yellow, which groups, inhibits and silences them. It routes severity critical to page the on call engineer, severity warning to the Slack channel platform-alerts, and Watchdog, in yellow, to a dead man's switch ping. The critical and warning paths end at a black node: a person acts with the runbook link.](../images/openshift-alerts/1796023538878-797969893.png)

*Labels decide the path. Severity is the label almost every route uses.*

To let app teams route their own alerts, an admin can set `enableUserAlertmanagerConfig: true` under `alertmanagerMain` in the `cluster-monitoring-config` ConfigMap. Teams then create **AlertmanagerConfig** objects in their namespaces.

---

## 6. Silences, Inhibition and the Watchdog

A **silence** mutes matching alerts for a fixed time, perfect for planned maintenance. Create one in Observe, then Alerting, then Silences, or with amtool:

```bash
oc -n openshift-monitoring exec alertmanager-main-0 -c alertmanager -- \
  amtool silence add alertname=KubePodCrashLooping namespace=tracking \
  --duration=2h --author=veer --comment="Planned PostgreSQL upgrade" \
  --alertmanager.url=http://localhost:9093
```

*amtool prints the new silence ID. Always add a comment so others know why.*

```plaintext
4f1c2a9e-8b3d-4c7a-9e21-6d5b0f3a7c18
```

**Inhibition** is automatic muting. In Veer's config, when the critical version of `KubePersistentVolumeFillingUp` fires for a namespace, the warning version of the same alert in that namespace stays quiet, so the on call person gets one message, not two.

> 💡 **Why Watchdog matters**
> 
> Watchdog fires all the time on purpose. Send it every 5 minutes to an external heartbeat service. If the pings stop, the service alerts you by another path, because silence can mean your whole alerting pipeline is broken, not that everything is fine.

> **Note**
> 
> Fix noisy alerts instead of silencing them forever. A silence that keeps getting renewed is a rule that needs tuning or deleting.

---

## 7. Veer's Alerting, Rebuilt

1. **Count the noise:** listed the top firing alerts in Observe, then Alerting; 12 alerts made up 91% of the emails.
2. **Fix causes:** repaired two crash looping cron jobs and a misconfigured node label, which removed 7 of the 12.
3. **Route by severity:** critical to the pager, warning to Slack, info to the null receiver.
4. **Group and inhibit:** grouped by namespace and alertname, and let critical hide matching warnings.
5. **Add a heartbeat:** sent Watchdog to an external dead man's switch every 5 minutes.
6. **Link runbooks:** added a runbook_url to every custom alert so whoever gets it knows the first steps.

Five weeks later `KubePersistentVolumeFillingUp` fired as a warning in #platform-alerts at 11:20 AM, with the database volume at 86%. Veer expanded the PVC from 100 GiB to 200 GiB before lunch. Customers never noticed, and the email inbox was finally deleted.

---

## 8. Common Myths

**✅ Pros**

- Reality: alert only on things a person must act on; fewer alerts get read.
- Reality: OpenShift ships hundreds of platform rules; you mainly add app alerts and routing.
- Reality: a short for duration plus grouping cuts noise without hiding real problems.
- Reality: silence from the alert system can mean the pipeline itself is down.

**❌ Cons**

- Myth: more alerts means better monitoring.
- Myth: you must write every cluster alert yourself.
- Myth: alerts should fire the instant a metric crosses a line.
- Myth: no alerts means everything is healthy.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Sending every alert to one email inbox | Real alerts get buried and ignored | Route by severity to the right channel |
| Paging on warnings | On call burns out and starts ignoring pages | Page only on critical, user facing alerts |
| No for duration | Short blips page people for nothing | Use for: 5m to 15m for most alerts |
| Permanent silences | Real problems hide behind old mutes | Short silences with a comment, then fix the rule |
| Ignoring Watchdog | A broken pipeline looks like a quiet night | Wire Watchdog to an external heartbeat |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Pending vs firing? | Pending is true but under the for duration; firing has passed it and goes to Alertmanager |
| Prometheus vs Alertmanager roles? | Prometheus evaluates rules; Alertmanager groups, inhibits, silences and routes |
| How do you configure receivers on OpenShift? | alertmanager-main secret in openshift-monitoring, console or oc set data |
| What is the Watchdog alert for? | Always firing to prove the pipeline works; send to a dead man's switch |
| How do you reduce alert fatigue? | Fix noisy causes, route by severity, group, inhibit, page only on action |

#### A weak answer and a strong one

> We get all the OpenShift alerts on email and check them when we can.

> Prometheus evaluates the rules and Alertmanager routes them. On OpenShift I configure the alertmanager-main secret to send critical alerts to the pager, warnings to Slack, and Watchdog to an external heartbeat. I group by namespace and alertname, inhibit warnings when the critical version fires, and every custom alert has a runbook link. On my last cluster that took us from about 300 alert emails a week to under 20 messages, and we caught a filling volume two days early.

The strong answer splits the two components, describes real routing and shows the outcome in numbers.

---

## 11. Try This Today

Play with Alertmanager locally in about 20 minutes, free, with Docker or Podman:

- **Start it:** run `docker run -d --name am -p 9093:9093 prom/alertmanager` and open `localhost:9093`.
- **Send a test alert:** run `docker exec am amtool alert add alertname=DiskFilling severity=warning namespace=demo --alertmanager.url=http://localhost:9093` and watch it appear in the UI.
- **Silence it:** add a 30 minute silence with `amtool silence add alertname=DiskFilling --duration=30m --comment=test` plus the same URL flag, and see the alert marked as silenced.
- **On OpenShift:** with OpenShift Local and monitoring enabled, open Observe, then Alerting, find Watchdog and AlertmanagerReceiversNotConfigured, and read their rules.

---

## 12. Key Takeaways

- An alert is a PromQL condition that must stay true for its for duration before it fires.
- Prometheus decides whether something is wrong; Alertmanager decides who hears about it.
- On OpenShift, configure routing in the alertmanager-main secret and route by severity.
- Use grouping, inhibition and short commented silences to keep alerts few and useful.
- Wire Watchdog to an external heartbeat so a broken pipeline never looks like a quiet night.
- Next up is **Alert rules**, which shows how to write good PrometheusRule alerts for your own apps, with the right thresholds, for durations, labels and runbooks.
