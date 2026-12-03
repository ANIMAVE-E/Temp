# Alertmanager

*OpenShift › Observability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-alertmanager-2

Advik was a backend engineer at a quick commerce startup in Hyderabad. The orders team ran about 40 pods in a project called `orders-prod` on the company's OpenShift cluster. A few months earlier Advik had written a sensible alert rule: page someone if checkout returns more than 5% server errors for five minutes. It showed up nicely in the web console. Everyone assumed it would wake someone up.

Then came the Saturday evening sale. A bad database connection setting pushed the checkout error rate to 18%. The alert fired at 7:12 PM, turned red in the console, and went nowhere. The cluster Alertmanager belonged to the platform team, and it sent alerts from app namespaces to a receiver with no integration. A customer support lead noticed the complaints at 7:47 PM. In those 35 minutes about 4,200 orders failed, roughly ₹21 lakh in carts. The fix the next week made things worse: the platform team pointed every alert from `orders-prod` at one Slack channel, which got 600 messages the following night and was muted by Wednesday.

![Map of this topic. A black header node says Alertmanager and points to six parts. Where alerts go, the full path. AlertmanagerConfig, your own routes. Turning it on, ConfigMaps and roles. Timers and silences, less noise. Rules you own, PrometheusRule. And interview questions, what they really ask.](../images/openshift-alertmanager-2/1796032728797-540298933.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Alertmanager Does for an App Team

> 💡 **In one line**
> 
> Alertmanager is the component that receives firing alerts from Prometheus, removes duplicates, groups related alerts, applies silences and inhibition, and sends one useful notification to the right receiver such as PagerDuty, Slack, email or a webhook.

Prometheus decides *whether* something is wrong. Alertmanager decides *who hears about it, how and how often*. In OpenShift, the monitoring stack ships an Alertmanager called `alertmanager-main` in the `openshift-monitoring` namespace, run as two replicas so a single pod restart does not lose alerts.

For years only cluster admins could change its routing, by editing one big secret. That is what failed Advik's team. Modern OpenShift lets each project describe its own routing with an **AlertmanagerConfig** object, kept in the project and owned by the app team, while the platform team keeps control of the cluster wide settings.

---

## 2. Where an Alert Travels

![Path of an application alert from top to bottom. The checkout pods expose /metrics. The user workload Prometheus scrapes them and evaluates rules. Firing alerts go to alertmanager-main, the platform Alertmanager, highlighted in yellow. Alertmanager applies your AlertmanagerConfig, also yellow, with a namespace matcher added automatically. From there critical alerts go to PagerDuty, shown in black, and warnings go grouped to the Slack channel #orders-alerts.](../images/openshift-alertmanager-2/1796032730497-366771485.png)

*Your rule lives in your project, Prometheus evaluates it, and your AlertmanagerConfig decides where it lands.*

- **User workload Prometheus:** runs in `openshift-user-workload-monitoring` and scrapes app metrics through ServiceMonitors and PodMonitors.
- **PrometheusRule:** the object that holds your alert rules. OpenShift adds `namespace="orders-prod"` to every alert it produces.
- **alertmanager-main:** receives the alert. Optionally the platform team can run a separate Alertmanager just for user workloads.
- **AlertmanagerConfig:** your routing rules. The operator adds a `namespace="orders-prod"` matcher so your config only ever sees your own alerts.

| Option | Where alerts go | When to choose it |
|---|---|---|
| Platform Alertmanager with user routing | alertmanager-main in openshift-monitoring | Most clusters; one place to see every alert |
| Dedicated user workload Alertmanager | alertmanager-user-workload in openshift-user-workload-monitoring | Platform team wants app alerts fully separate |
| No user routing at all | Only the platform receivers | Small clusters run by one team |

---

## 3. Turning It On

This part is a one time job for a cluster admin. On Advik's cluster the platform team enabled user workload monitoring and allowed projects to add their own routes to the platform Alertmanager:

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

*`enableUserWorkload` starts the user workload Prometheus. `enableUserAlertmanagerConfig` lets AlertmanagerConfig objects in projects feed the platform Alertmanager.*

A team that wants a fully separate Alertmanager sets this instead, in the user workload ConfigMap:

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: user-workload-monitoring-config
  namespace: openshift-user-workload-monitoring
data:
  config.yaml: |
    alertmanager:
      enabled: true
      enableAlertmanagerConfig: true
```

Then each team gets two roles in its own project. `monitoring-rules-edit` allows PrometheusRule objects, and `alert-routing-edit` allows AlertmanagerConfig objects. Nobody needs cluster admin.

```bash
oc policy add-role-to-user monitoring-rules-edit advik -n orders-prod
oc policy add-role-to-user alert-routing-edit advik -n orders-prod
```

```plaintext
clusterrole.rbac.authorization.k8s.io/monitoring-rules-edit added: "advik"
clusterrole.rbac.authorization.k8s.io/alert-routing-edit added: "advik"
```

---

## 4. Rules Your Team Owns

Alertmanager can only route on labels, so the rule must carry good ones. Every alert gets a `severity` and a `service` label, plus a summary and a runbook link that the person on call will actually read.

```yaml
apiVersion: monitoring.coreos.com/v1
kind: PrometheusRule
metadata:
  name: checkout-alerts
  namespace: orders-prod
spec:
  groups:
    - name: checkout
      rules:
        - alert: CheckoutErrorRateHigh
          expr: |
            sum(rate(http_requests_total{job="checkout",code=~"5.."}[5m]))
              / sum(rate(http_requests_total{job="checkout"}[5m])) > 0.05
          for: 5m
          labels:
            severity: critical
            service: checkout
          annotations:
            summary: "Checkout 5xx rate above 5% for 5 minutes"
            runbook_url: "https://wiki.example.in/runbooks/checkout-errors"
        - alert: CheckoutLatencyHigh
          expr: |
            histogram_quantile(0.95,
              sum by (le) (rate(http_request_duration_seconds_bucket{job="checkout"}[5m]))) > 1.5
          for: 10m
          labels:
            severity: warning
            service: checkout
          annotations:
            summary: "Checkout p95 latency above 1.5 seconds"
```

*The `for` field keeps the alert pending until the condition has held that long, which filters out short spikes.*

A rule moves through three states. It is *inactive* while the expression is false, *pending* while it is true but the `for` time has not passed, and *firing* after that. Only firing alerts reach Alertmanager.

![Lifecycle of one alert in two rows. First row: the rule is true, errors above 5 percent. The alert is pending for 5 minutes, the for time. Then it is firing, highlighted in yellow, and sent onward to Alertmanager. Second row: Alertmanager checks whether the alert is silenced or inhibited, highlighted in yellow, and matched alerts stop there. Otherwise it routes and groups the alert, waiting 30 seconds. Finally it notifies, one message per group, shown in black.](../images/openshift-alertmanager-2/1796032731541-270236798.png)

*Prometheus decides when an alert fires. Alertmanager decides what happens next.*

---

## 5. Routing With AlertmanagerConfig

First, store the Slack webhook and the PagerDuty routing key in a secret in the same project. AlertmanagerConfig can only read secrets from its own namespace.

```bash
oc create secret generic orders-alert-secrets -n orders-prod \
  --from-literal=slack-url="$SLACK_WEBHOOK_URL" \
  --from-literal=pd-key="$PD_ROUTING_KEY"
```

Then the routing itself. Critical alerts page the on call engineer, everything else goes to Slack, and a critical alert hides the matching warning for the same service:

```yaml
apiVersion: monitoring.coreos.com/v1beta1
kind: AlertmanagerConfig
metadata:
  name: orders-routing
  namespace: orders-prod
spec:
  route:
    receiver: slack-orders
    groupBy: ["alertname", "service"]
    groupWait: 30s
    groupInterval: 5m
    repeatInterval: 4h
    routes:
      - receiver: pagerduty-orders
        matchers:
          - name: severity
            value: critical
            matchType: "="
        repeatInterval: 1h
  receivers:
    - name: slack-orders
      slackConfigs:
        - apiURL:
            name: orders-alert-secrets
            key: slack-url
          channel: "#orders-alerts"
          sendResolved: true
          title: '{{ .CommonLabels.alertname }} is {{ .Status }}'
          text: '{{ .CommonAnnotations.summary }}'
    - name: pagerduty-orders
      pagerdutyConfigs:
        - routingKey:
            name: orders-alert-secrets
            key: pd-key
          sendResolved: true
  inhibitRules:
    - sourceMatch:
        - name: severity
          value: critical
          matchType: "="
      targetMatch:
        - name: severity
          value: warning
          matchType: "="
      equal: ["namespace", "service"]
```

*The operator turns this into a route under the main Alertmanager config, with receiver names prefixed by namespace and object name.*

- **route.receiver:** the default receiver when no child route matches. Here that is Slack.
- **routes:** child routes checked in order. The first match wins unless it sets `continue: true`.
- **groupBy:** alerts with the same alertname and service are bundled into one message instead of one each.
- **sendResolved:** also sends a message when the alert clears, so nobody keeps working on a fixed problem.
- **inhibitRules:** while a critical alert fires for checkout, the warning for checkout is held back.

```bash
oc apply -f orders-routing.yaml
oc get alertmanagerconfig -n orders-prod
```

```plaintext
alertmanagerconfig.monitoring.coreos.com/orders-routing created
NAME             AGE
orders-routing   6s
```

To prove the routing, the platform team can ask Alertmanager which receiver a set of labels would reach. This runs `amtool` inside an Alertmanager pod; the output below is from an OpenShift 4.18 cluster:

```bash
oc -n openshift-monitoring exec alertmanager-main-0 -c alertmanager -- \
  amtool config routes test --alertmanager.url=http://localhost:9093 \
  namespace=orders-prod service=checkout severity=critical
```

```plaintext
orders-prod/orders-routing/pagerduty-orders
```

---

## 6. Grouping and the Three Timers

The 600 Slack messages came from ungrouped alerts and a short repeat time. Three timers control how chatty Alertmanager is.

| Timer | What it controls | OpenShift default | Advik's choice |
|---|---|---|---|
| groupWait | How long to wait after the first alert in a new group before sending | 30s | 30s |
| groupInterval | How long to wait before telling you about new alerts in an existing group | 5m | 5m |
| repeatInterval | How long before re-sending a group that has not changed | 12h | 4h Slack, 1h PagerDuty |

If 12 checkout pods break at once and each produces an alert, `groupBy` on alertname and service turns that into one message listing 12 alerts. Grouping by `pod` would undo that and send 12 messages.

> **Note**
> 
> Alertmanager deduplicates alerts that are exactly the same, which is why two Prometheus replicas sending the same alert do not cause two pages. Grouping is a different thing: it bundles different alerts that share labels.

---

## 7. Silences and Maintenance Windows

A **silence** mutes alerts that match some labels for a fixed time. It is the right tool for a planned database migration, and the wrong tool for an alert that is simply annoying. App teams create silences from the web console: under Observe, open the firing alert and choose *Silence alert*, then set the duration and a comment. Platform engineers can do the same from the command line:

```bash
oc -n openshift-monitoring exec alertmanager-main-0 -c alertmanager -- \
  amtool silence add --alertmanager.url=http://localhost:9093 \
  namespace=orders-prod alertname=CheckoutLatencyHigh \
  --duration=2h --author=advik --comment="DB index rebuild, ticket OPS-4821"
```

```plaintext
6f1d2c3a-8b47-4e2f-9c1d-5a3e7b9f0d12
```

*amtool prints the ID of the new silence. Use it with amtool silence expire to end the silence early.*

> 💡 **Silence versus inhibit versus delete**
> 
> A silence is temporary and made by a person for a known event. An inhibit rule is permanent logic in the config, such as hiding a warning while the matching critical alert fires. If an alert is always noise, neither is right: fix the rule's threshold or `for` time, or delete it.

---

## 8. Myths and Mistakes

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Rules without a severity label | Nothing matches the PagerDuty route | Give every rule severity and service labels |
| Grouping by pod or instance | One message per pod during an outage | Group by alertname and service |
| Secret in another namespace | The operator skips the whole AlertmanagerConfig | Keep the secret in the same project |
| Very short repeatInterval | Channel floods and gets muted | Use hours, not minutes, for repeats |
| Silencing with only alertname | Mutes the same alert in other projects too, if you are admin | Always include the namespace matcher |
| Never testing the route | First real page goes to the wrong place | Use amtool config routes test or a test alert |

#### Common myths

**✅ Pros**

- Reality: an alert in the console only means Prometheus fired it; routing decides if anyone hears.
- Reality: app teams can own routing with AlertmanagerConfig and two project roles.
- Reality: fewer, grouped, actionable alerts get answered faster.
- Reality: silences expire on their own, which is exactly why they are safe to use.

**❌ Cons**

- Myth: if an alert is red in the console, someone has been paged.
- Myth: only cluster admins can change where alerts go.
- Myth: more alerts means better monitoring.
- Myth: silences are dangerous and should never be used in production.

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Prometheus vs Alertmanager? | Prometheus evaluates rules and fires; Alertmanager dedupes, groups, silences, inhibits and notifies |
| How does an app team route its own alerts in OpenShift? | User workload monitoring, AlertmanagerConfig in the project, alert-routing-edit role |
| Explain groupWait, groupInterval, repeatInterval | First send delay, new alerts in a group, resend of an unchanged group |
| Silence vs inhibit? | Silence is temporary and manual; inhibit is config logic based on another firing alert |
| An alert fired but nobody was paged. Where do you look? | Labels on the alert, route matchers, receiver secret, Alertmanager logs |

#### A weak answer and a strong one

> Alertmanager sends alerts from Prometheus to Slack or email.

> Prometheus evaluates rules and fires alerts; Alertmanager dedupes them, groups by labels such as alertname and service, applies silences and inhibit rules, and routes by severity. On OpenShift our team keeps a PrometheusRule and an AlertmanagerConfig in our own project, so critical goes to PagerDuty and warnings go grouped to Slack with a 4 hour repeat. We once missed a checkout outage because alerts had no route, and we now test routes with amtool before every change.

The strong answer explains the split of duties, shows the OpenShift way of owning routes and ends with a real failure and the habit it created.

---

## 10. Try This Today

Use OpenShift Local on a laptop with at least 16 GB of RAM. It is free with a Red Hat developer account and takes about an hour, mostly downloads.

1. Run `crc config set enable-cluster-monitoring true`, then `crc start`, and log in as `kubeadmin`.
2. Apply the `cluster-monitoring-config` ConfigMap from section 3 and wait for pods in `openshift-user-workload-monitoring`.
3. Create a project and a PrometheusRule with `expr: vector(1)`, `for: 1m` and `severity: warning`, so it always fires.
4. Create a free Slack workspace, add an incoming webhook, and store its URL in a secret.
5. Apply an AlertmanagerConfig like the one in section 5 and wait for the message in Slack.
6. Silence the alert from the console for 10 minutes and confirm the messages stop.

---

## 11. Advik's Sale, Replayed Properly

Two weeks later the same database setting slipped into a release during the next sale. This time the rule went pending at 8:03 PM, fired at 8:08 PM, and PagerDuty called Advik's phone at 8:08:30, after the 30 second group wait. The latency warning that fired a minute later was inhibited, so the call was the only noise. Advik rolled back the release by 8:16 PM. About 300 orders failed instead of 4,200, and the Slack channel got 3 grouped messages that night instead of 600. Nobody muted it again.

---

## 12. Key Takeaways

- Prometheus fires alerts; Alertmanager dedupes, groups, silences, inhibits and routes them.
- OpenShift lets each project own its routing with an AlertmanagerConfig and the alert-routing-edit role.
- Good labels such as severity and service on every rule are what make routing possible.
- groupBy, groupWait, groupInterval and repeatInterval decide whether alerts get answered or muted.
- Use silences for planned work, inhibit rules for known cause and effect, and fix rules that are always noise.
- Next up is **Application observability**, which shows how metrics, logs and traces from your own app fit together so that an alert leads straight to the cause.
