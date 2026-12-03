# Alert rules

*OpenShift › Monitoring*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-alert-rules

Mira looked after the order platform at a food delivery startup in Hyderabad. The orders API ran on an OpenShift cluster with 6 worker nodes and 24 pods, and on a Friday night it handled about 1,800 orders a minute. The team had alerts, plenty of them. In one week the Slack channel received 312 alert messages, and almost all of them cleared on their own within two minutes.

So people muted the channel. On a rainy Saturday the payment callback handler started failing 9% of requests because a certificate on the payment gateway side had changed. The alert did fire, but it sat between a CPU blip and a pod restart notice, and nobody read it for 23 minutes. About 4,100 orders had to be refunded, close to ₹14 lakh of business. In the review, Mira said something simple: the problem was not missing alerts, it was badly written alert rules.

This lesson rebuilds those rules the way Mira did on Monday morning, using the objects OpenShift actually gives you.

![Map of this topic. A black header node, Alert rules, points to a dashed box with six parts. Anatomy of a rule: expr, for and labels. Where rules run: Prometheus or Thanos Ruler. PrometheusRule: rules in your namespace. Platform rules: AlertingRule and relabel. Recording rules: precompute heavy queries. Interview questions: what they really ask.](../images/openshift-alert-rules/1796023225148-236367169.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Alert Rule Is

> 💡 **In one line**
> 
> An alert rule is a PromQL condition that Prometheus or Thanos Ruler evaluates on a schedule; when the condition stays true for a set time, the rule fires an alert with labels and annotations that Alertmanager uses to notify the right people.

In the previous topic you saw alerts as things that show up in the console and in Slack. An alert rule is where each of those alerts comes from. On OpenShift you never edit a `prometheus.yml` file. You write a Kubernetes custom resource, usually a `PrometheusRule`, and the Prometheus Operator loads it into the right engine for you.

A good rule answers three questions. What is broken, measured in a way users would notice? How long must it stay broken before a human is disturbed? Who should be told, and how urgently? Mira's old rules answered only the first question, which is why they were so noisy.

---

## 2. Anatomy of a Rule

Every alerting rule has the same few fields. Learn them once and you can read any rule file in any company.

| Field | What it does | Example |
|---|---|---|
| alert | Name of the alert, in CamelCase by convention | OrdersApiHighErrorRate |
| expr | PromQL expression; every series it returns becomes one alert | error rate above 0.05 |
| for | How long expr must stay true before firing; until then the alert is pending | 10m |
| keep_firing_for | Keeps firing for a while after expr turns false, to stop flapping | 5m |
| labels | Extra labels added to the alert, used for routing and silencing | severity: critical, team: orders |
| annotations | Human text: summary, description, runbook link; can use templates | {{ $labels.pod }}, {{ $value }} |

Rules live inside **groups**. A group has a name, an optional evaluation `interval`, and a list of rules that run one after another. That order matters for recording rules, which you will see shortly.

![Life of an alert rule in two rows. Top row: a PrometheusRule applied with oc apply, then the Operator, which loads the rule group, then evaluation, where expr runs every interval, highlighted in yellow. Bottom row: pending, where the condition is true and waiting for the for time, then firing, true for 10 minutes, highlighted in yellow, then Alertmanager, which routes to Slack or PagerDuty.](../images/openshift-alert-rules/1796023226054-389067025.png)

*An alert moves from inactive to pending to firing. Only firing alerts reach Alertmanager.*

---

## 3. Writing a PrometheusRule for Your Namespace

Here is the rule file Mira wrote for the orders API. It assumes user workload monitoring is enabled and a ServiceMonitor already scrapes the app, so `http_requests_total` exists. You will set that up properly in the next topic.

```yaml
apiVersion: monitoring.coreos.com/v1
kind: PrometheusRule
metadata:
  name: orders-api-alerts
  namespace: orders
  labels:
    openshift.io/prometheus-rule-evaluation-scope: leaf-prometheus
spec:
  groups:
    - name: orders-api.rules
      interval: 30s
      rules:
        - record: job:http_requests:rate5m
          expr: sum by (job) (rate(http_requests_total{job="orders-api"}[5m]))
        - record: job:http_errors:rate5m
          expr: sum by (job) (rate(http_requests_total{job="orders-api",code=~"5.."}[5m]))
        - alert: OrdersApiHighErrorRate
          expr: job:http_errors:rate5m / job:http_requests:rate5m > 0.05
          for: 10m
          labels:
            severity: critical
            team: orders
          annotations:
            summary: "orders-api is failing more than 5% of requests"
            description: "{{ $value | humanizePercentage }} of requests to {{ $labels.job }} failed over the last 5 minutes."
            runbook_url: "https://wiki.example.com/runbooks/orders-api-errors"
        - alert: OrdersApiTargetDown
          expr: up{job="orders-api"} == 0
          for: 5m
          keep_firing_for: 5m
          labels:
            severity: warning
            team: orders
          annotations:
            summary: "Prometheus cannot scrape {{ $labels.pod }}"
            description: "The /metrics endpoint of {{ $labels.pod }} has been unreachable for 5 minutes."
```

*Two recording rules compute request and error rates, then two alerts use them. The leaf-prometheus label is explained in section 5.*

- **Recording rules first:** `job:http_requests:rate5m` stores the request rate as a new series every 30 seconds. The alert then divides two cheap series instead of running two heavy queries.
- **A ratio, not a count:** 5% errors means the same thing at 200 orders a minute and at 2,000. A raw count of errors would page at peak and stay quiet at night.
- **for: 10m:** a two minute spike stays pending and never pages. A real outage pages after ten minutes, which fits a payments SLO.
- **keep_firing_for: 5m:** if a pod flaps between up and down, the alert does not resolve and fire again every minute.
- **severity and team:** these labels drive routing in Alertmanager. OpenShift's own alerts use `critical`, `warning` and `info`, so use the same words.
- **runbook_url:** the person on call gets the fix steps in the alert itself.

#### Apply and check it

```bash
oc apply -f orders-api-alerts.yaml
oc get prometheusrule -n orders
```

*You need the `monitoring-rules-edit` role in the namespace to create rules.*

```plaintext
prometheusrule.monitoring.coreos.com/orders-api-alerts created
NAME                AGE
orders-api-alerts   4s
```

A cluster admin can confirm the rule was loaded by asking the user workload Prometheus directly. On an OpenShift 4 cluster the output looks like this; names come from your file.

```bash
oc -n openshift-user-workload-monitoring exec prometheus-user-workload-0 -c prometheus -- \
  curl -s 'http://localhost:9090/api/v1/rules?type=alert' \
  | jq -r '.data.groups[].rules[] | "\(.name) \(.state) \(.health)"'
```

```plaintext
OrdersApiHighErrorRate inactive ok
OrdersApiTargetDown inactive ok
```

`inactive ok` means the rule parsed, ran and found nothing wrong. If health shows `err`, the expression has a problem, usually a typo in a metric name or a label matcher.

---

## 4. Recording Rules and Naming

A recording rule has `record` instead of `alert`. It saves the result of an expression as a new metric. Dashboards and alerts then read that metric instantly instead of crunching raw data on every refresh.

|  | Recording rule | Alerting rule |
|---|---|---|
| Key field | record | alert |
| Output | A new time series stored in Prometheus | An alert sent to Alertmanager |
| Uses for, labels, annotations | Only labels | All three |
| Typical use | Precompute rates and ratios | Notify a human |
| Naming convention | level:metric:operations, like job:http_errors:rate5m | CamelCase, like OrdersApiHighErrorRate |

> **Note**
> 
> Rules in a group run in order, so a recording rule must come before any alert in the same group that reads it. Across different groups there is no order guarantee, and an alert may read a value one interval old.

---

## 5. Where Your Rule Actually Runs

This is the part most people miss on OpenShift. Rules in a user namespace can be evaluated by two different engines, and the choice changes which metrics the rule can see.

![Decision diagram. A black node asks which metrics the rule uses. If only your project's metrics scraped by a ServiceMonitor, add the scope label leaf-prometheus and the user workload Prometheus evaluates it, highlighted in yellow. If platform metrics too, such as kube-state-metrics and cAdvisor, use no scope label and Thanos Ruler evaluates it, also yellow. Both paths end in the same Alertmanager route, using severity and team labels.](../images/openshift-alert-rules/1796023226760-7091685.png)

*The leaf-prometheus label decides which engine evaluates the rule.*

- **With the label:** `openshift.io/prometheus-rule-evaluation-scope: leaf-prometheus` sends the rule to the Prometheus in `openshift-user-workload-monitoring`. It is fast and puts no load on Thanos Ruler, but it only sees metrics that this Prometheus scraped from your app.
- **Without the label:** Thanos Ruler evaluates the rule through Thanos Querier, so it can also read platform metrics such as `kube_pod_container_status_restarts_total`.

Mira's pod restart alert needs kube-state-metrics, which the platform Prometheus scrapes, so it lives in a separate object without the label.

```yaml
apiVersion: monitoring.coreos.com/v1
kind: PrometheusRule
metadata:
  name: orders-pod-alerts
  namespace: orders
spec:
  groups:
    - name: orders-pods.rules
      rules:
        - alert: OrdersPodRestartingOften
          expr: increase(kube_pod_container_status_restarts_total{namespace="orders"}[15m]) > 3
          for: 5m
          labels:
            severity: warning
            team: orders
          annotations:
            summary: "{{ $labels.pod }} restarted more than 3 times in 15 minutes"
```

*No leaf-prometheus label, so Thanos Ruler evaluates this rule and can read platform metrics.*

In both cases OpenShift adds a `namespace="orders"` matcher to every query, so a rule in one project can never read or alert on another team's metrics.

---

## 6. Platform Rules: AlertingRule and AlertRelabelConfig

Cluster admins sometimes need their own rules on platform metrics, or want to tune Red Hat's built in alerts. You cannot edit the default PrometheusRule objects in `openshift-monitoring`, because the Cluster Monitoring Operator puts them back. Instead OpenShift gives two resources in the `monitoring.openshift.io/v1` API group.

```yaml
apiVersion: monitoring.openshift.io/v1
kind: AlertingRule
metadata:
  name: node-memory-rules
  namespace: openshift-monitoring
spec:
  groups:
    - name: node-memory
      rules:
        - alert: NodeMemoryAbove90Percent
          expr: |
            (1 - node_memory_MemAvailable_bytes
              / node_memory_MemTotal_bytes) > 0.90
          for: 15m
          labels:
            severity: warning
          annotations:
            summary: "Memory on {{ $labels.instance }} is above 90%"
```

*A new platform alert. The operator turns it into a PrometheusRule that the platform Prometheus evaluates.*

```yaml
apiVersion: monitoring.openshift.io/v1
kind: AlertRelabelConfig
metadata:
  name: lower-cpu-overcommit
  namespace: openshift-monitoring
spec:
  configs:
    - sourceLabels: [alertname, severity]
      regex: "KubeCPUOvercommit;warning"
      targetLabel: severity
      replacement: info
      action: Replace
```

*Changes the severity of a built in alert from warning to info without touching Red Hat's rule.*

Use these sparingly. Every platform alert you add is one more thing the platform team must keep meaningful through upgrades.

---

## 7. Mira's Rules, Rebuilt Step by Step

Here is how the noisy setup turned into one the team trusts. The work took one Monday and a short review on Tuesday.

1. **Count the noise:** list last week's alerts by name and how often each fired. Five rules caused 260 of the 312 messages.
2. **Delete or demote:** CPU above 70% and single pod restarts became `info` or were removed. They are dashboard material, not pages.
3. **Alert on symptoms:** add the error ratio and target down rules, which users actually feel.
4. **Add for and keep_firing_for:** no rule pages on a spike shorter than five minutes.
5. **Label for routing:** every rule gets `severity` and `team`, so critical pages go to PagerDuty and warnings go to Slack.
6. **Write the runbook:** every critical rule links to a page with the first three checks.
7. **Check before merge:** rules live in Git, and CI runs `promtool check rules` on the extracted spec.

```bash
yq '.spec' orders-api-alerts.yaml > /tmp/rules.yaml
promtool check rules /tmp/rules.yaml
```

*promtool understands plain Prometheus rule files, so strip the Kubernetes wrapper first.*

```plaintext
Checking /tmp/rules.yaml
  SUCCESS: 4 rules found
```

> 💡 **What changed**
> 
> The cluster, the metrics and the people stayed the same. Mira replaced cause based rules that fired on every blip with a few symptom based rules that wait, carry a severity, and say what to do. The next week the channel received 19 alerts, and every one of them needed a human.

---

## 8. Common Myths

**✅ Pros**

- Reality: a handful of symptom based rules catch more real outages than dozens of cause based ones.
- Reality: the for field is what turns a noisy rule into a useful one.
- Reality: rules belong in Git and are checked in CI like any other code.
- Reality: with the right label, a rule in your namespace runs on a light, local Prometheus.

**❌ Cons**

- Myth: more alert rules means better monitoring.
- Myth: an alert should fire the moment a threshold is crossed.
- Myth: alert rules are clicked together in the console and never reviewed.
- Myth: every user rule has to go through the heavy central ruler.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No for field | Every short spike pages someone, and the team mutes the channel | Use for: 5m to 15m based on how fast users feel it |
| Alerting on raw counts | Fires at peak traffic, silent at night | Alert on ratios like errors divided by requests |
| leaf-prometheus on a rule using platform metrics | The rule finds no data and never fires | Drop the label so Thanos Ruler evaluates it |
| Editing default rules in openshift-monitoring | The operator reverts the change | Use AlertRelabelConfig or a new AlertingRule |
| No severity label | Alerts land in the wrong receiver or nowhere | Always set severity and an owner label |
| No runbook | On call wastes the first ten minutes guessing | Add runbook_url to every critical alert |

---

## 10. Interview Questions on This Topic

Alert rule questions often come straight after a PromQL question, because they test whether you can turn a query into something operable.

| Question | What a strong answer includes |
|---|---|
| What does the for field do? | Alert stays pending until the condition holds for that long; filters spikes |
| Recording rule vs alerting rule? | record saves a new series, alert notifies; naming level:metric:operations |
| How do you add alerts for your app on OpenShift? | PrometheusRule in your namespace, monitoring-rules-edit role, user workload monitoring on |
| What is the leaf-prometheus label for? | Rule runs on user workload Prometheus; only own scraped metrics; otherwise Thanos Ruler |
| How do you change a built in OpenShift alert? | AlertRelabelConfig in openshift-monitoring, never edit the default rule |
| How do you reduce alert fatigue? | Symptom based rules, ratios, for durations, severities, runbooks, review noisy rules |

#### A weak answer and a strong one

> I write a PrometheusRule with an expression, and when it crosses the threshold the alert goes to Slack.

> I alert on symptoms users feel, like a 5xx ratio above 5% for 10 minutes, using recording rules for the rates. On OpenShift the PrometheusRule sits in the app namespace, with leaf-prometheus if it only uses our own metrics, and severity and team labels for routing. After we cut our rules this way, weekly alerts dropped from over 300 to under 20 and every one needed action.

The strong answer shows the rule design, the OpenShift specific detail and a measurable result from real work.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift if your project there shows metrics under Observe, or OpenShift Local with `crc config set enable-cluster-monitoring true` and user workload monitoring switched on as shown in the next topic.

- **Deploy:** any app that exposes `/metrics`, and create a ServiceMonitor for it in your project.
- **Write a rule:** copy the PrometheusRule above, change the job name to yours, and set the threshold low enough to trigger, like `up == 1` with `for: 1m`.
- **Watch it:** open the Observe menu in the console, then Alerting or Alerts depending on your version, and see the alert go from pending to firing.
- **Clean up:** change it back to a real condition and note how long each state lasted.

---

## 12. Key Takeaways

- An alert rule is a PromQL condition plus for, labels and annotations, loaded on OpenShift through a PrometheusRule.
- Alert on symptoms as ratios, wait with for, and stop flapping with keep_firing_for.
- Recording rules precompute heavy expressions and must come before alerts that use them in the same group.
- The leaf-prometheus label sends a rule to the user workload Prometheus; rules that need platform metrics go to Thanos Ruler.
- Use AlertingRule and AlertRelabelConfig for platform rules instead of editing Red Hat's defaults.
- Next up is **User workload monitoring**, which shows how to switch on monitoring for your own projects and scrape your apps with ServiceMonitors.
