# Alert Rules

*Monitoring & Logging › Alerting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-alert-rules

Avni was the newest platform engineer at an edtech company in Pune that ran live classes for about 2 lakh students. The on call rotation had a reputation. In one week Avni's phone buzzed 140 times, mostly for one rule: CPU above 80% on any node. Most pages cleared on their own within three minutes. By Thursday the whole team had muted the alert channel at night.

On Friday evening, during a live class with 12,000 students, the video API started returning 502 errors. Nobody was paged, because there was no rule for errors at all. Support learned about it from angry messages on social media, and the outage ran for 38 minutes. The company refunded a full day of class passes. Avni was asked one question in the review: how do we make sure the next real problem pages someone, and the noise does not?

![Map of this topic. A black header node reads Alert Rules and points to a dashed box with six parts in two rows. Anatomy of a rule, with expr, for and labels. Testing rules with promtool and Kubernetes. Rule states, inactive, pending and firing. Avni's cleanup, 140 pages down to 9. Symptoms first, errors, latency and saturation. And interview questions, what they really ask.](../images/monitoring-logging-alert-rules/1796024003056-241144839.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Alert Rule Actually Is

> 💡 **In one line**
> 
> An alert rule is a query that your monitoring system runs on a schedule; when the query returns results for long enough, it becomes an alert that is sent on to people.

Every rule has three questions built in. **What** are we checking (the query)? **For how long** must it be true before anyone cares? **Who** should hear about it and how urgently (labels such as severity and team)? A good rule answers all three clearly. A bad rule answers only the first.

This lesson uses Prometheus, the most common open source choice, but the same ideas apply everywhere:

| Tool | What a rule is called | Where the condition lives |
|---|---|---|
| Prometheus | Alerting rule | A PromQL expression in a rule file |
| Grafana | Grafana managed alert rule | Query, expression and threshold in the UI or provisioning files |
| Amazon CloudWatch | Alarm | A metric, statistic, period and threshold |
| Azure Monitor | Alert rule | A signal, condition and action group |
| Google Cloud Monitoring | Alerting policy | A condition on a metric with a duration |

---

## 2. Anatomy of a Prometheus Alerting Rule

Prometheus reads rules from YAML files. Rules sit inside named **groups**, and every rule in a group is evaluated in order on the same interval. Here is the rule file Avni wrote for the video API:

```yaml
groups:
  - name: video-api.rules
    interval: 30s
    rules:
      - alert: HighErrorRate
        expr: |
          sum by (job) (rate(http_requests_total{job="video-api",status=~"5.."}[5m]))
            /
          sum by (job) (rate(http_requests_total{job="video-api"}[5m]))
            > 0.05
        for: 5m
        labels:
          severity: critical
          team: platform
        annotations:
          summary: "{{ $labels.job }} is failing more than 5% of requests"
          runbook_url: "https://wiki.example.in/runbooks/high-error-rate"
      - alert: HighLatencyP99
        expr: |
          histogram_quantile(0.99,
            sum by (le, job) (rate(http_request_duration_seconds_bucket{job="video-api"}[5m]))
          ) > 1.5
        for: 10m
        labels:
          severity: warning
          team: platform
        annotations:
          summary: "p99 latency on {{ $labels.job }} is {{ $value | humanizeDuration }}"
      - alert: TargetDown
        expr: up{job="video-api"} == 0
        for: 2m
        labels:
          severity: critical
          team: platform
        annotations:
          summary: "{{ $labels.instance }} has not answered scrapes for 2 minutes"
```

*alert-rules.yml: three rules for the video API, all symptom based.*

- **alert:** the alert name. It becomes the `alertname` label, so keep it short and in CamelCase.
- **expr:** a PromQL expression. Every series it returns is a separate alert. If it returns nothing, all is well.
- **for:** how long the expression must keep returning a series before the alert fires. It filters out short spikes.
- **labels:** extra labels added to the alert, used by Alertmanager to route it. `severity` and `team` are the usual ones.
- **annotations:** human text such as a summary and a runbook link. Templates like `{{ $labels.job }}` and `{{ $value }}` fill in details.
- **interval:** on the group, how often its rules run. Without it, the global `evaluation_interval` is used, which defaults to 1 minute.

There is also an optional `keep_firing_for` field that keeps an alert firing for a while after the condition clears, which stops an alert from flapping between firing and resolved.

---

## 3. How a Rule Is Evaluated: Inactive, Pending, Firing

Each time the group runs, Prometheus executes the expression and moves every alert through three states.

![State diagram from top to bottom. Inactive, in white, means the expression returns nothing. When the expression matches, the alert moves to Pending, in yellow, waiting out the for duration. If it is still true after the for duration, it moves to Firing, in black, and is sent to Alertmanager. Dotted arrows show Pending going back to Inactive when the expression becomes false again, and Firing going back to Inactive when it is resolved.](../images/monitoring-logging-alert-rules/1796024004568-442289751.png)

*The for clause is the gap between pending and firing. Short spikes never leave pending.*

| State | Meaning | What happens |
|---|---|---|
| Inactive | The expression returned no series | Nothing |
| Pending | Returned a series, but not yet for the full for duration | Visible in the Prometheus UI, nobody is notified |
| Firing | Returned a series for at least the for duration | Sent to Alertmanager, and resent while it stays firing |

Prometheus also writes a synthetic series called `ALERTS`, so you can query current alerts like any metric. The HTTP API shows the same thing. On a Prometheus 3 server during the 502 incident, the output would look like this:

```bash
curl -s http://localhost:9090/api/v1/alerts \
  | jq -r '.data.alerts[] | "\(.labels.alertname) \(.state) \(.labels.severity)"'
```

```plaintext
HighErrorRate firing critical
HighLatencyP99 pending warning
```

---

## 4. From a Firing Rule to Someone's Phone

Prometheus only decides *whether* something is wrong. It does not send emails or pages. It hands firing alerts to **Alertmanager**, which groups, removes duplicates, applies silences and routes alerts to the right channel.

![Alert pipeline in two rows. Top row from left to right: targets such as apps and exporters, then Prometheus scrapes them every 15 seconds, then the rule is evaluated every 30 seconds, highlighted in yellow. The rule hands firing alerts to the bottom row: Alertmanager groups and dedupes them, then routes them by labels such as severity and team, and finally someone is told through Slack or a page, shown in black.](../images/monitoring-logging-alert-rules/1796024005765-288223865.png)

*Prometheus evaluates, Alertmanager delivers. The labels you set in the rule decide where the alert goes.*

```yaml
global:
  scrape_interval: 15s
  evaluation_interval: 30s
rule_files:
  - /etc/prometheus/rules/*.yml
alerting:
  alertmanagers:
    - static_configs:
        - targets: ["alertmanager:9093"]
```

*prometheus.yml: load every rule file in the rules folder and send alerts to Alertmanager on port 9093.*

After changing rule files, reload Prometheus with `kill -HUP` on its process, or call `POST /-/reload` if it runs with `--web.enable-lifecycle`. A broken rule file makes the reload fail and Prometheus keeps the old rules, which is why testing matters.

---

## 5. Write Rules for Symptoms, Not Causes

Avni's old CPU rule alerted on a *cause* that might or might not hurt anyone. Users never feel CPU; they feel errors and slowness. Good paging rules watch **symptoms** that users notice, and leave causes for dashboards.

| Rule | Type | Pages someone? |
|---|---|---|
| 5xx ratio above 5% for 5 minutes | Symptom: errors | Yes, critical |
| p99 latency above 1.5 seconds for 10 minutes | Symptom: latency | Usually a warning to Slack |
| Target down for 2 minutes | Symptom: availability | Yes, if users depend on it |
| Disk predicted full within 4 hours | Cause, but urgent and certain | Yes, before it becomes an outage |
| CPU above 80% for 1 minute | Cause, often harmless | No, keep it on a dashboard |

Every paging rule should pass one test: when it fires at 3 AM, is there something a human must do right now? If the honest answer is no, it should be a warning, a ticket or a dashboard panel, not a page.

> **Note**
> 
> Heavy expressions can be precomputed with recording rules, which use `record:` instead of `alert:` and save the result as a new series, such as `job:http_requests:error_ratio_rate5m`. Alert rules can then query that cheap series.

---

## 6. Testing Rules and Running Them on Kubernetes

#### Check syntax with promtool

```bash
promtool check rules alert-rules.yml
```

*promtool ships with Prometheus. It catches YAML mistakes and invalid PromQL before a reload.*

```plaintext
Checking alert-rules.yml
  SUCCESS: 3 rules found
```

#### Unit test the logic

A syntax check does not prove the rule fires when it should. promtool can replay fake series and check which alerts fire. Here, 60 errors and 600 successes per minute give an error ratio of about 9%, so HighErrorRate must be firing at the 10 minute mark.

```yaml
rule_files:
  - alert-rules.yml
evaluation_interval: 1m
tests:
  - interval: 1m
    input_series:
      - series: 'http_requests_total{job="video-api",status="502"}'
        values: '0+60x15'
      - series: 'http_requests_total{job="video-api",status="200"}'
        values: '0+600x15'
    alert_rule_test:
      - eval_time: 10m
        alertname: HighErrorRate
        exp_alerts:
          - exp_labels:
              severity: critical
              team: platform
              job: video-api
            exp_annotations:
              summary: "video-api is failing more than 5% of requests"
              runbook_url: "https://wiki.example.in/runbooks/high-error-rate"
```

*alert-rules.test.yml: values '0+60x15' means start at 0 and add 60 every minute for 15 steps.*

```bash
promtool test rules alert-rules.test.yml
```

```plaintext
Unit Testing:  alert-rules.test.yml
  SUCCESS
```

#### PrometheusRule on Kubernetes

With the Prometheus Operator, for example through the kube-prometheus-stack Helm chart, rules are Kubernetes objects of kind `PrometheusRule`. The operator loads them into Prometheus for you. The labels must match the Prometheus `ruleSelector`; with that chart it is usually the release label.

```yaml
apiVersion: monitoring.coreos.com/v1
kind: PrometheusRule
metadata:
  name: video-api-alerts
  namespace: monitoring
  labels:
    release: kube-prometheus-stack
spec:
  groups:
    - name: video-api.rules
      rules:
        - alert: TargetDown
          expr: up{job="video-api"} == 0
          for: 2m
          labels:
            severity: critical
            team: platform
          annotations:
            summary: "{{ $labels.instance }} has not answered scrapes for 2 minutes"
```

*video-api-alerts.yaml: the same TargetDown rule as a PrometheusRule object.*

```bash
kubectl apply -f video-api-alerts.yaml
kubectl get prometheusrules -n monitoring
```

```plaintext
prometheusrule.monitoring.coreos.com/video-api-alerts created
NAME               AGE
video-api-alerts   4s
```

---

## 7. Avni's Alert Cleanup

Avni spent the next sprint rebuilding the rules from scratch, one service at a time.

1. **List every rule** and count how often each one fired in the last 30 days. The CPU rule alone caused 112 of the 140 weekly pages.
2. **Delete or demote** rules that never led to action. CPU moved to a dashboard panel.
3. **Add symptom rules** for each user facing service: error ratio, p99 latency and target down.
4. **Set severity and team labels** so only critical alerts page, and warnings go to Slack.
5. **Add a runbook link** to every critical rule so the person paged knows the first three checks.
6. **Test in CI**: run `promtool check rules` and `promtool test rules` on every pull request that touches rules.

> 💡 **What changed**
> 
> The number of rules went down, but the coverage went up. Each page now meant students were actually affected, so the team stopped muting the channel and started trusting it again.

Three weeks later the video API began returning 502s during an evening class after a bad config push. HighErrorRate paged Avni within six minutes, the runbook pointed straight to the last deploy, and a rollback ended the incident in 12 minutes. Weekly pages had dropped from 140 to 9, and every one of them was real.

---

## 8. Common Myths

**✅ Pros**

- Reality: fewer, symptom based rules catch more real problems than many cause based ones.
- Reality: a for duration of a few minutes removes most noise without hiding real outages.
- Reality: rules are code; review them, test them with promtool and keep them in Git.
- Reality: a rule without a runbook link wastes the first minutes of every incident.

**❌ Cons**

- Myth: more alert rules always mean better coverage.
- Myth: alerts should fire the very second a metric crosses a line.
- Myth: alert rules are just config, so testing them is not needed.
- Myth: the alert name alone tells the on call person what to do.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No for clause on noisy metrics | One scrape spike pages someone | Add for: 2m to 10m based on urgency |
| Paging on CPU or memory alone | Night pages with no user impact | Page on errors and latency, chart the causes |
| Missing severity and team labels | Alertmanager cannot route, everything goes to one channel | Set both labels on every rule |
| Rate windows shorter than two scrapes | rate() returns nothing and the rule never fires | Use a window of at least 4 times the scrape interval |
| Never testing rules | A typo silently drops a rule on reload | Run promtool check and test in CI |
| No rule for target down | A dead service looks quiet, not broken | Alert on up == 0 for user facing jobs |

---

## 10. Interview Questions on This Topic

Alerting questions are common in SRE and DevOps rounds because every team has been burned by noisy pages.

| Question | What a strong answer includes |
|---|---|
| What is the for clause for? | Condition must hold for a duration, pending then firing, filters short spikes |
| Prometheus vs Alertmanager roles? | Prometheus evaluates rules, Alertmanager groups, dedupes, silences and routes |
| What should page a human? | User facing symptoms with an action to take, not raw causes |
| How do you test alert rules? | promtool check rules, promtool test rules with input series, both in CI |
| How do you reduce alert fatigue? | Count firings, delete unused rules, severity labels, runbooks |

#### A weak answer and a strong one

> I would set alerts on CPU, memory and disk for every server so we know when anything goes wrong.

> I write Prometheus rules on user facing symptoms such as 5xx ratio and p99 latency, with a for clause so short spikes stay pending, and severity and team labels so Alertmanager routes only critical ones to the pager. Every critical rule links a runbook, and promtool tests run in CI. On my last team that cut weekly pages from about 140 to under 10 without missing an outage.

The second answer explains the mechanics, separates symptoms from causes, and proves the approach with a measurable result.

---

## 11. Try This Today

This takes about 30 minutes on a laptop with Docker, and costs nothing.

- **Get promtool:** download the Prometheus release for your OS from prometheus.io; promtool is inside the archive.
- **Write a rule:** copy the HighErrorRate rule above into `alert-rules.yml` and run `promtool check rules alert-rules.yml`.
- **Test it:** save the test file and run `promtool test rules alert-rules.test.yml`. Then change the 502 values to `0+10x15` and watch the test fail, because the error ratio drops below 5%.
- **See states live:** run Prometheus in Docker with the rule loaded, add a rule `vector(1) > 0` with `for: 2m`, and watch it move from pending to firing on the Alerts page.

---

## 12. Key Takeaways

- An alert rule is a scheduled query plus a duration plus labels that say who cares.
- Alerts move from inactive to pending to firing; the for clause controls the gap.
- Prometheus evaluates rules; Alertmanager groups, silences and routes them.
- Page on user facing symptoms such as errors and latency, and keep causes on dashboards.
- Treat rules as code: promtool check, promtool test and review in Git.
- Next up is **Alert Thresholds**, which shows how to choose the numbers in your rules so alerts fire early enough to matter but rarely enough to be trusted.
