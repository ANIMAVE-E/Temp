# Grafana (Concept)

*Kubernetes › Observability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-grafana-concept

Yuvan worked as an SRE at a payments company in Gurugram that ran 18 microservices on EKS. On the first of the month, salary day, UPI payment success dropped from 99.2 percent to 91 percent at 10:15 AM. Six engineers joined a war room call. Every one of them had a Prometheus tab open, each typing a slightly different PromQL query, each reading a different number aloud.

There had been a shared Grafana dashboard for payments once. A week earlier the Grafana Pod was rescheduled to a new node, and because it kept its database on an emptyDir volume, every hand built dashboard vanished. So the team spent 25 minutes just agreeing on whether errors were rising and in which service. By the time they found a slow database connection pool in the ledger service, about 38,000 payments had failed or timed out.

Prometheus had all the data the whole time. What the team lacked was one shared, trusted view of it. That is Grafana's job, and this lesson covers how it works, what it stores and what it does not, and how Yuvan rebuilt it so a Pod restart could never wipe a dashboard again.

![Map of this topic. A black header node reads Grafana (Concept) and points to six parts. Stores no metrics, query and display only. Data sources, Prometheus, Loki and more. Dashboards and panels, the right chart per question. Template variables, one dashboard for all. Dashboards as code, JSON kept in Git. And interview questions, what they really ask.](../images/kubernetes-grafana-concept/1796029576307-655377413.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Grafana Is

> 💡 **In one line**
> 
> Grafana is an open source visualisation and alerting tool that connects to data sources such as Prometheus, runs queries against them when you open a dashboard, and draws the results as graphs, stats and tables a whole team can share.

Grafana is made by Grafana Labs and is open source under the AGPLv3 licence. Its server listens on port **3000** by default. You use it through a browser: dashboards for daily viewing, the **Explore** view for ad hoc queries during an incident, and alert rules that notify people.

The most important idea is this: **Grafana stores no metric data**. When a panel shows request rate for the last 6 hours, Grafana asked Prometheus for that data a moment ago and will ask again on the next refresh. Grafana does keep its own small database, SQLite by default at `/var/lib/grafana/grafana.db`, but that holds dashboards, users, folders, data source settings and alert rules. Lose it and you lose your dashboards, not your metrics. That is exactly what happened to Yuvan's team.

---

## 2. Grafana and Prometheus: Who Does What

People often say "Prometheus and Grafana" as if they were one product. They split the work cleanly.

| Job | Prometheus | Grafana |
|---|---|---|
| Collect metrics | Yes, scrapes /metrics | No |
| Store history | Yes, in its TSDB | No, only dashboard definitions |
| Query language | PromQL | Uses each source's own language |
| Dashboards | Basic graph page | Full dashboards, variables, sharing |
| Other data sources | No | Loki, Tempo, CloudWatch, Azure Monitor, PostgreSQL and more |
| Alerting | Rules plus Alertmanager | Grafana Alerting across any source |

Both can alert. Teams deep in Prometheus often keep rules in PrometheusRule resources and Alertmanager, because the rules live with the cluster config. Grafana Alerting is handy when a rule needs data from a source other than Prometheus, such as CloudWatch or a SQL database. Pick one main system per team so nobody wonders where an alert came from.

---

## 3. Data Sources: Where the Numbers Come From

A **data source** is a saved connection: a type, a URL and credentials. Grafana ships with built in support for Prometheus, Loki, Tempo, Elasticsearch, CloudWatch, Azure Monitor, Google Cloud Monitoring, MySQL and PostgreSQL, and plugins add many more.

![Grafana architecture. Three white data source nodes at the top: Prometheus for metrics, Loki for logs and CloudWatch for AWS service metrics. All three feed the yellow Grafana server node, which queries the sources and fills in variables. Grafana connects down to three nodes: the Grafana database holding dashboards, users and rules; your browser, a black node, where panels are drawn live; and contact points such as Slack, email and PagerDuty.](../images/kubernetes-grafana-concept/1796029577666-350153845.png)

*Data stays in the sources. Grafana keeps only its own settings and draws what it fetches.*

You can add data sources by clicking in the UI, but production setups provision them from a file so a fresh Grafana comes up already connected. Grafana reads YAML files from `/etc/grafana/provisioning/datasources/` at startup.

```yaml
apiVersion: 1
datasources:
  - name: Prometheus
    type: prometheus
    uid: prometheus
    access: proxy
    url: http://prometheus-operated.monitoring.svc:9090
    isDefault: true
    jsonData:
      timeInterval: 30s
```

*A provisioned Prometheus data source. access: proxy means the Grafana server makes the query, not your browser, and timeInterval matches the scrape interval.*

---

## 4. Dashboards and Panels

A **dashboard** is a grid of **panels**. Each panel has one or more queries and a visualisation type. Choosing the right type is half the work, because the wrong chart hides the answer.

| Panel type | Best for | Example PromQL |
|---|---|---|
| Time series | Trends over time | sum by (service) (rate(http_requests_total[5m])) |
| Stat | One big current number | Success rate for the last 5 minutes |
| Gauge or Bar gauge | A value against a limit | Memory used as a share of the limit |
| Table | Lists to sort and scan | Restarts per Pod in the last hour |
| Heatmap | Distribution of latency | rate(http_request_duration_seconds_bucket[5m]) |
| Logs | Log lines next to metrics | A Loki query for the same service |

A good starting layout for any service is the **RED method**: Rate (requests per second), Errors (failed requests) and Duration (latency percentiles). Three rows of panels answer most "is my service healthy" questions in a glance. For nodes and infrastructure, many teams start by importing the community *Node Exporter Full* dashboard (ID 1860 on grafana.com) and trimming it.

> **Note**
> 
> Every panel runs its query on every refresh, for every viewer. A dashboard with 40 heavy panels set to refresh every 5 seconds can put real load on Prometheus. Keep refresh at 30 seconds or more for shared screens.

---

## 5. Template Variables: One Dashboard for Every Service

Copying a dashboard 18 times, once per service, is how dashboards drift and rot. **Template variables** fix this. A variable becomes a dropdown at the top of the dashboard, and every query uses it with a `$` prefix.

| Variable | Type and query | Used in panels as |
|---|---|---|
| namespace | Query: label_values(kube_pod_info, namespace) | namespace="$namespace" |
| service | Query: label_values(http_requests_total{namespace="$namespace"}, service) | service=~"$service" |
| interval | Interval: 1m, 5m, 15m | rate(...[$interval]) |

The service variable depends on the namespace one, so picking *payments* shows only payment services. With multi select turned on, use `=~` in queries, because Grafana joins the chosen values into a regex. These are the three RED panel queries Yuvan put on the new dashboard:

```plaintext
sum by (service) (rate(http_requests_total{namespace="$namespace", service=~"$service"}[5m]))

sum by (service) (rate(http_requests_total{namespace="$namespace", service=~"$service", status=~"5.."}[5m]))
/
sum by (service) (rate(http_requests_total{namespace="$namespace", service=~"$service"}[5m]))

histogram_quantile(0.99, sum by (service, le) (rate(http_request_duration_seconds_bucket{namespace="$namespace", service=~"$service"}[5m])))
```

*Rate, error ratio and p99 duration per service, all driven by the two dropdowns.*

---

## 6. Dashboards as Code

Every Grafana dashboard is a JSON document. You can see it under *Edit*, then *Settings*, then *JSON Model*. Keeping that JSON in Git means reviews, history and a dashboard that comes back by itself after any restart.

In the kube-prometheus-stack Helm chart, Grafana runs with a **sidecar** container that watches for ConfigMaps labelled `grafana_dashboard: "1"` and writes them into Grafana's dashboard folder. So a dashboard becomes one more manifest in your repo.

![Dashboards as code in two rows. First row: dashboard JSON is reviewed in Git, then applied as a ConfigMap with the grafana_dashboard label, and a yellow sidecar container watches ConfigMaps. Second row: the sidecar writes a file into the Grafana Pod's provisioning folder, and a black final node shows the dashboard loaded, surviving every restart.](../images/kubernetes-grafana-concept/1796029578911-199713325.png)

*The dashboard lives in Git and in the cluster, not only inside Grafana's database.*

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: payments-service-health
  namespace: monitoring
  labels:
    grafana_dashboard: "1"
data:
  payments-service-health.json: |
    {
      "uid": "payments-health",
      "title": "Payments Service Health",
      "schemaVersion": 39,
      "refresh": "30s",
      "time": { "from": "now-6h", "to": "now" },
      "templating": {
        "list": [
          {
            "name": "namespace",
            "type": "query",
            "datasource": { "type": "prometheus", "uid": "prometheus" },
            "query": "label_values(kube_pod_info, namespace)",
            "refresh": 1
          }
        ]
      },
      "panels": [
        {
          "type": "timeseries",
          "title": "Requests per second",
          "gridPos": { "x": 0, "y": 0, "w": 12, "h": 8 },
          "datasource": { "type": "prometheus", "uid": "prometheus" },
          "targets": [
            {
              "expr": "sum by (service) (rate(http_requests_total{namespace=\"$namespace\"}[5m]))",
              "legendFormat": "{{service}}"
            }
          ]
        }
      ]
    }
```

*A trimmed dashboard with one variable and one panel. The real one had nine panels.*

Also give Grafana a PersistentVolumeClaim or an external PostgreSQL or MySQL database, so users, folders and alert rules survive a reschedule. With dashboards in Git and the database on real storage, the emptyDir disaster cannot repeat. Managed options such as Amazon Managed Grafana, Azure Managed Grafana and Grafana Cloud take that storage work off your hands.

---

## 7. Yuvan's Salary Day, Replayed Properly

The next month the ledger service slowed again. This time the steps were short.

1. **The alert:** a Grafana alert rule on the payments success rate fires to the team's Slack contact point at 10:12 AM.
2. **One link:** the alert message links straight to the Payments Service Health dashboard.
3. **Pick the scope:** namespace *payments*, service *All* in the dropdowns.
4. **Read RED:** the error ratio panel shows only *ledger* rising, and its p99 latency has jumped from 180 ms to 2.4 s.
5. **Confirm:** a Loki logs panel on the same dashboard shows connection pool timeout errors from ledger Pods.
6. **Fix:** the team raises the pool size and rolls out ledger; the success rate panel climbs back above 99 percent within 4 minutes.

> 💡 **What changed**
> 
> Prometheus had the same data both months. What changed was one shared dashboard, kept as code, with variables that let anyone narrow it down in two clicks. Six people looking at the same picture found the slow service in 3 minutes instead of 25.

---

## 8. Common Myths

**✅ Pros**

- Reality: Grafana queries sources live; metrics stay in Prometheus.
- Reality: one dashboard with variables serves every namespace and service.
- Reality: dashboards are JSON and belong in Git like any other config.
- Reality: Grafana can read logs, traces, cloud metrics and SQL too.

**❌ Cons**

- Myth: deleting Grafana deletes your metrics.
- Myth: every service needs its own copy of a dashboard.
- Myth: dashboards can only be built by clicking in the UI.
- Myth: Grafana only works with Prometheus.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running Grafana on emptyDir | Dashboards and users vanish on reschedule | Use a PVC or external database, and keep JSON in Git |
| Copying dashboards per service | Copies drift and nobody trusts them | Use template variables |
| Using = with a multi select variable | Panels break when two values are picked | Use =~ with multi select variables |
| 40 panels refreshing every 5 seconds | Heavy load on Prometheus | Fewer panels and a 30 second or longer refresh |
| Leaving the default admin password | Anyone on the network can edit everything | Set a strong password or SSO and use viewer roles |

---

## 10. Interview Questions on This Topic

Grafana questions usually follow Prometheus questions, and they test whether you understand where data actually lives.

| Question | What a strong answer includes |
|---|---|
| What does Grafana store? | No metrics; dashboards, users, data sources and alert rules in SQLite or an external DB |
| Grafana vs Prometheus? | Prometheus collects and stores; Grafana queries and visualises many sources |
| How do you reuse one dashboard? | Template variables like $namespace and $service with label_values queries |
| How do you manage dashboards safely? | JSON in Git, provisioning files or sidecar ConfigMaps, persistent storage |
| Grafana Alerting or Alertmanager? | Alertmanager for Prometheus rules as code; Grafana Alerting for multi source rules |

#### A weak answer and a strong one

> Grafana is where we store our metrics and see graphs for our servers.

> Grafana is the visualisation layer. It stores no metrics; it queries data sources like Prometheus and Loki when a dashboard loads, and keeps only dashboards, users and alert rules in its own database. We build one dashboard per pattern with template variables, keep the JSON in Git and load it through sidecar ConfigMaps. After losing dashboards to an emptyDir once, we moved Grafana to persistent storage too.

The strong answer corrects the common confusion about storage, shows real practice and admits a lesson learned. Interviewers remember that kind of detail.

---

## 11. Try This Today

If you finished the Prometheus exercise, Grafana is already running on your kind cluster.

- **Log in:** `kubectl get secret -n monitoring kps-grafana -o jsonpath='{.data.admin-password}' | base64 -d`, then `kubectl port-forward -n monitoring svc/kps-grafana 3000:80` and open `http://localhost:3000` as admin.
- **Explore:** open Explore, pick Prometheus and run `sum by (namespace) (kube_pod_info)`.
- **Build:** create a dashboard with a namespace variable from `label_values(kube_pod_info, namespace)` and a time series panel of container restarts filtered by `$namespace`.
- **Make it code:** copy the JSON Model into a ConfigMap labelled `grafana_dashboard: "1"`, apply it, delete the Grafana Pod and check that the dashboard comes back.

---

## 12. Key Takeaways

- Grafana stores no metrics; it queries data sources live and draws the results.
- Its own database holds dashboards, users and alert rules, so give it real storage.
- Pick the panel type for the question, and start service dashboards with RED.
- Template variables turn one dashboard into a view of every namespace and service.
- Keep dashboard JSON in Git and load it with provisioning or sidecar ConfigMaps.
- Next up is **get**, which opens the kubectl module with the command you will type more than any other when you look at a cluster.
