# Alertmanager

*OpenShift › Monitoring*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-alertmanager

Arnav was the platform engineer for a general insurance company in Pune. The claims team ran 140 pods on an OpenShift 4.16 cluster with 12 worker nodes, and Arnav looked after the cluster. One Tuesday afternoon the claims database stopped accepting writes. Its persistent volume was 100% full. About 2,300 claims got stuck in a queue, and agents in branch offices called the helpdesk for 52 minutes before anyone found the cause.

The painful part came during the review. OpenShift had known for six hours. The alert `KubePersistentVolumeFillingUp` was sitting in the web console under Observe, Alerting. A second alert, `AlertmanagerReceiversNotConfigured`, had been firing since the day the cluster was installed. Alerts were being generated perfectly, and then going nowhere. Arnav quickly pointed every alert at one Slack channel. The next day that channel got 900 messages, and within a week the team had muted it. Two failures, one root cause: nobody had set up Alertmanager properly.

![Map of this topic. A black header node says Alertmanager and points to six parts. What it does, dedupe, group and route. Silences and inhibition, quiet on purpose. Routing tree, severity to receiver. Editing the config, the alertmanager-main secret. Grouping and timers, group_wait and repeat_interval. Interview questions, what they really ask.](../images/openshift-alertmanager/1796023175054-907897805.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Alertmanager Actually Does

> 💡 **In one line**
> 
> Alertmanager is the part of the OpenShift monitoring stack that receives firing alerts from Prometheus, removes duplicates, groups related alerts, applies silences and inhibition, and sends one clean notification to the right receiver such as PagerDuty, Slack, email or a webhook.

Prometheus decides *whether* something is wrong by evaluating alerting rules. Alertmanager decides *who hears about it, how often and in what shape*. That split matters. A rule can fire on 40 pods at once, from two Prometheus replicas, every 30 seconds. Without Alertmanager that would be hundreds of messages. With it, the on call engineer gets one message that says 40 pods in namespace claims are crash looping.

In OpenShift, Alertmanager comes preinstalled. The Cluster Monitoring Operator runs it as a StatefulSet called `alertmanager-main` in the `openshift-monitoring` namespace. You do not install it. You configure it.

> Prometheus finds the problem. Alertmanager decides who gets woken up.

---

## 2. How Alertmanager Fits Into OpenShift Monitoring

Here is the path of a single alert, from a rule firing to a phone buzzing.

![Alert flow from top to bottom. Prometheus pods evaluate rules and send alerts. They reach alertmanager-main, highlighted in yellow, which removes duplicates across replicas. Next, silences and inhibit rules drop what should stay quiet. Then the routing tree, also yellow, matches labels and picks a receiver. Three receivers sit at the bottom: PagerDuty for severity critical in black, a Slack channel for grouped warnings in white, and a null receiver in grey that drops info alerts.](../images/openshift-alertmanager/1796023175939-833957784.png)

*Every alert passes the same checks in the same order before anyone is notified.*

Check the pods yourself. On an OpenShift 4.16 cluster the output looks like this; ages will differ.

```bash
oc -n openshift-monitoring get pods -l app.kubernetes.io/name=alertmanager
oc -n openshift-monitoring get route alertmanager-main
```

*Two replicas run for high availability. The route exposes the Alertmanager API behind OpenShift login.*

```plaintext
NAME                  READY   STATUS    RESTARTS   AGE
alertmanager-main-0   6/6     Running   0          41d
alertmanager-main-1   6/6     Running   0          41d
NAME                HOST/PORT                                                    PATH   SERVICES            PORT   TERMINATION          WILDCARD
alertmanager-main   alertmanager-main-openshift-monitoring.apps.ocp.example.in   /api   alertmanager-main   web    reencrypt/Redirect   None
```

Each pod runs the Alertmanager container plus helpers such as a config reloader and several `kube-rbac-proxy` containers that check your OpenShift token. The two replicas talk to each other in a cluster, so a silence created on one is shared with the other and the same alert is not sent twice.

There can also be a second Alertmanager. If you enable user workload monitoring and turn on its own Alertmanager, OpenShift runs `alertmanager-user-workload` in `openshift-user-workload-monitoring` for application alerts. By default, application alerts go to the main platform instance.

---

## 3. The Building Blocks

| Concept | What it does | Where you set it |
|---|---|---|
| Route | Matches alert labels and picks a receiver | route and routes in alertmanager.yaml |
| Receiver | A destination: PagerDuty, Slack, email, webhook | receivers list |
| Grouping | Bundles related alerts into one message | group_by on a route |
| Inhibition | Mutes lower alerts while a bigger one fires | inhibit_rules |
| Silence | Mutes matching alerts for a fixed time | Web console, API or amtool |
| Deduplication | Drops the same alert sent by both Prometheus replicas | Automatic, nothing to set |

Everything in Alertmanager works on **labels**. An alert arrives with labels like `alertname`, `namespace`, `severity` and `pod`. Routes, inhibit rules and silences all match on those labels. If your alerting rules do not set a sensible `severity` label, no amount of Alertmanager config will route them well.

---

## 4. Reading and Changing the Configuration

The platform Alertmanager reads its config from a Secret named `alertmanager-main` in `openshift-monitoring`, under the key `alertmanager.yaml`. You can edit it from the web console under Administration, Cluster Settings, Configuration, Alertmanager, or from the CLI. The CLI is better for review and Git.

```bash
oc -n openshift-monitoring get secret alertmanager-main --template='{{ index .data "alertmanager.yaml" }}' | base64 --decode > alertmanager.yaml
```

*Pull the current config out of the Secret into a local file.*

This is the config Arnav ended up with. It routes by severity, keeps the Watchdog alert separate and stops warnings from repeating every few minutes.

```yaml
global:
  resolve_timeout: 5m
route:
  receiver: claims-slack
  group_by: [namespace, alertname]
  group_wait: 30s
  group_interval: 5m
  repeat_interval: 12h
  routes:
    - matchers:
        - alertname = Watchdog
      receiver: deadmans-switch
      repeat_interval: 5m
    - matchers:
        - severity = critical
      receiver: pagerduty-oncall
    - matchers:
        - severity = info
      receiver: "null"
receivers:
  - name: "null"
  - name: claims-slack
    slack_configs:
      - api_url: https://hooks.slack.com/services/REPLACE/WITH/WEBHOOK
        channel: "#ocp-alerts"
        send_resolved: true
        title: '{{ .CommonLabels.alertname }} in {{ .CommonLabels.namespace }}'
  - name: pagerduty-oncall
    pagerduty_configs:
      - routing_key: REPLACE_WITH_PAGERDUTY_KEY
  - name: deadmans-switch
    webhook_configs:
      - url: https://hc-ping.com/REPLACE-WITH-CHECK-UUID
inhibit_rules:
  - source_matchers:
      - severity = critical
    target_matchers:
      - severity =~ warning|info
    equal: [namespace, alertname]
```

*alertmanager.yaml: a root route with a default receiver and three child routes.*

- **route.receiver:** the default. Any alert that matches no child route lands in `claims-slack`.
- **routes:** checked top to bottom. The first match wins unless a route sets `continue: true`.
- **null receiver:** a receiver with no integrations. Alerts routed here are simply dropped, which is how you ignore info noise on purpose.
- **inhibit_rules:** while a critical alert fires, the warning and info alerts with the same namespace and alertname stay quiet.

Push the file back into the Secret. The config reloader in each pod notices the change and reloads Alertmanager within about a minute, with no restart.

```bash
oc -n openshift-monitoring create secret generic alertmanager-main --from-file=alertmanager.yaml --dry-run=client -o=yaml | oc -n openshift-monitoring replace secret --filename=-
```

*The dry run builds a fresh Secret manifest and replace swaps it in.*

> **Note**
> 
> A typo in alertmanager.yaml does not crash Alertmanager. The reloader rejects the bad config and the old one keeps running, but the AlertmanagerFailedReload alert fires. Always check for it after a change.

---

## 5. Grouping and the Three Timers

Arnav's 900 messages a day came from bad grouping. Grouping decides which alerts travel together in one notification, and three timers decide when messages go out.

![Grouping timeline in two rows. Top row: the first alert fires and a new group is created. Alertmanager waits group_wait, 30 seconds, to collect sibling alerts, highlighted yellow. Then it sends the first notification, one message for many alerts, in black. Second row: a new alert joins the group and Alertmanager waits group_interval, 5 minutes, before sending an update. If nothing changed, it resends only after repeat_interval, highlighted yellow.](../images/openshift-alertmanager/1796023176691-803712480.png)

*group_wait, group_interval and repeat_interval control the rhythm of notifications.*

| Setting | What it controls | OpenShift default | Tune it when |
|---|---|---|---|
| group_by | Which labels make alerts the same group | namespace | One namespace has many unrelated apps |
| group_wait | Wait before the first message for a new group | 30s | You want faster pages for critical alerts |
| group_interval | Wait before telling you about new alerts in a group | 5m | Updates arrive too often |
| repeat_interval | Resend while an alert is still firing | 12h | People forget long running warnings |

Group by too few labels and unrelated problems arrive in one confusing message. Group by too many, such as `pod`, and every pod becomes its own message, which is exactly how a channel floods.

---

## 6. Silences, Inhibition and the Watchdog

#### Silences for planned work

Before a planned migration, create a silence so expected alerts do not page anyone. You can do it in the web console under Observe, Alerting, Silences, or with `amtool`, which ships inside the Alertmanager container.

```bash
oc -n openshift-monitoring exec alertmanager-main-0 -c alertmanager -- amtool silence add alertname=KubePodCrashLooping namespace=claims-batch --duration=2h --author=arnav --comment="Batch migration OPS-4821" --alertmanager.url=http://localhost:9093
oc -n openshift-monitoring exec alertmanager-main-0 -c alertmanager -- amtool silence query --alertmanager.url=http://localhost:9093
```

*Add a two hour silence for one alert in one namespace, then list active silences.*

```plaintext
8f2c61d4-3b7a-4e0f-9c1d-5a6e2b7f0c93
ID                                    Matchers                                                Ends At                  Created By  Comment
8f2c61d4-3b7a-4e0f-9c1d-5a6e2b7f0c93  alertname="KubePodCrashLooping" namespace="claims-batch"  2026-11-30 13:05:41 UTC  arnav       Batch migration OPS-4821
```

The output above is an example; your ID and times will differ. Always give silences a short duration and a comment with a ticket number. A silence with no end in sight is just a hidden outage.

#### Inhibition for cascades

When a node goes down, every pod on it starts failing too. Inhibition lets the big alert mute the small ones, so the on call engineer sees the cause first instead of 30 symptoms.

#### The Watchdog alert

OpenShift ships an alert called `Watchdog` that is always firing. That sounds odd until you see the point. Route it to an external dead man's switch service. If that service stops receiving the Watchdog every few minutes, your whole alerting pipeline is broken, and the outside service tells you.

> 💡 **The quiet question**
> 
> No alerts can mean everything is healthy, or it can mean Alertmanager is down. The Watchdog route is how you tell those two apart from outside the cluster.

---

## 7. Letting App Teams Route Their Own Alerts

Arnav did not want to edit the platform Secret every time the claims team wanted a new Slack channel. OpenShift lets project owners route their own alerts with the `AlertmanagerConfig` resource, once a cluster admin enables it.

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: cluster-monitoring-config
  namespace: openshift-monitoring
data:
  config.yaml: |
    enableUserWorkload: true
    alertmanagerMain:
      enableUserAlertmanagerConfig: true
```

*cluster-monitoring-config: turn on user workload monitoring and let projects add routes to the main Alertmanager.*

```yaml
apiVersion: monitoring.coreos.com/v1beta1
kind: AlertmanagerConfig
metadata:
  name: claims-team-routing
  namespace: claims
spec:
  route:
    receiver: claims-slack
    groupBy: [alertname]
    matchers:
      - name: severity
        value: warning|critical
        matchType: "=~"
  receivers:
    - name: claims-slack
      slackConfigs:
        - apiURL:
            name: claims-slack-webhook
            key: url
          channel: "#claims-alerts"
          sendResolved: true
```

*AlertmanagerConfig in the claims namespace. The webhook URL comes from a Secret in the same namespace.*

The operator automatically adds a `namespace="claims"` matcher to this route. A team can only route alerts from its own namespace, so one team cannot hijack another team's pages. The user also needs the `alert-routing-edit` role in that project.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving the default receiver empty | Alerts fire and reach nobody | Configure a receiver on day one |
| Grouping by pod | One message per pod floods the channel | Group by namespace and alertname |
| Sending every alert to one channel | People mute it and miss real pages | Route by severity to different receivers |
| Silences with no end or comment | Real problems stay hidden for weeks | Short duration plus a ticket number |
| Editing the pods instead of the Secret | Changes vanish when the operator reconciles | Edit the alertmanager-main Secret |
| Ignoring Watchdog | A dead pipeline looks like a quiet night | Route Watchdog to a dead man's switch |

---

## 9. Common Myths

**✅ Pros**

- Reality: Prometheus fires alerts; Alertmanager only routes, groups and silences them.
- Reality: OpenShift already runs Alertmanager; you configure receivers and routes.
- Reality: fewer, grouped messages get read; a flood gets muted.
- Reality: a bad config is rejected and the old config keeps running.

**❌ Cons**

- Myth: Alertmanager decides when something is broken.
- Myth: you have to install Alertmanager on OpenShift yourself.
- Myth: more alert messages means better monitoring.
- Myth: one typo in alertmanager.yaml takes alerting down.

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Prometheus vs Alertmanager? | Rules fire in Prometheus; Alertmanager dedupes, groups, routes and silences |
| Where is the OpenShift config? | Secret alertmanager-main in openshift-monitoring, key alertmanager.yaml |
| Explain the three timers | group_wait for first send, group_interval for updates, repeat_interval for reminders |
| Silence vs inhibition? | Silence is manual and timed; inhibition is a rule tied to another firing alert |
| Why is Watchdog always firing? | It proves the pipeline works when sent to an outside dead man's switch |

#### A weak answer and a strong one

> Alertmanager sends alerts to Slack when something goes wrong in the cluster.

> Prometheus evaluates rules and fires alerts. Alertmanager dedupes them across replicas, groups them by labels like namespace and alertname, applies inhibition and silences, and routes by severity: critical to PagerDuty, warnings to Slack, info to a null receiver. In OpenShift I edit the alertmanager-main Secret, and I route Watchdog to a dead man's switch so we know the pipeline itself is alive.

The strong answer separates firing from routing, names the real OpenShift object and shows the candidate has thought about noise and about the pipeline failing.

---

## 11. Try This Today

You need no paid cluster for this. Install OpenShift Local (it was called CodeReady Containers) on a laptop with plenty of RAM (with monitoring on, it asks for about 14 GB of memory), or use the free Developer Sandbox for viewing alerts.

1. Run `crc config set enable-cluster-monitoring true` before `crc start`, because monitoring is off by default in OpenShift Local.
2. Log in as kubeadmin and open Observe, Alerting. Find `Watchdog` and `AlertmanagerReceiversNotConfigured`.
3. Extract the `alertmanager-main` Secret into a file as shown in section 4.
4. Create a free webhook endpoint on webhook.site and add it as the default receiver.
5. Replace the Secret, wait a minute and watch Watchdog notifications arrive on webhook.site.
6. Create a 10 minute silence for Watchdog and confirm the notifications stop, then expire it.

---

## 12. Key Takeaways

Arnav's cluster now sends about 25 messages on a normal day. Critical alerts page the on call engineer within a minute, warnings arrive grouped in Slack, and the dead man's switch has already caught one broken network policy that blocked outbound webhooks.

- Prometheus fires alerts; Alertmanager dedupes, groups, inhibits, silences and routes them.
- In OpenShift the platform config lives in the alertmanager-main Secret in openshift-monitoring.
- Route by the severity label, and use a null receiver to drop noise on purpose.
- group_by, group_wait, group_interval and repeat_interval decide how many messages people get.
- Silences need short durations and comments; Watchdog proves the pipeline is alive.
- Next up is **Grafana concepts**, which explains data sources, dashboards, panels and variables, and how to point Grafana at OpenShift metrics.
