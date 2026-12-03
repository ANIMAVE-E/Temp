# Grafana concepts

*OpenShift › Monitoring*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-grafana-concepts

Ira was an SRE at a UPI payments startup in Bengaluru. The company ran 22 payment microservices on OpenShift, each in its own namespace. The CTO wanted one screen for the 9 AM standup: requests per second, error rate and CPU for every service. Ira installed Grafana from a plain container image, connected it to the cluster metrics and spent three evenings building dashboards. Because each service lived in a different namespace, Ira made 22 copies of the same dashboard and changed the namespace by hand in every query.

Two weeks later a routine node drain moved the Grafana pod to another worker. Grafana stores dashboards in a small SQLite database under `/var/lib/grafana`, and nobody had given it a persistent volume. All 22 dashboards were gone. The standup that morning ran on screenshots from Slack. Ira lost three evenings of work, but the real lesson was bigger: the dashboards were never designed properly in the first place.

![Map of this topic. A black header node says Grafana concepts and points to six parts. Core building blocks, data source, panel and dashboard. Connecting to OpenShift, Thanos Querier and a token. Panels that fit, time series, stat and table. Dashboards as code, the operator and Git. Variables, one dashboard for many namespaces. Interview questions, what they really ask.](../images/openshift-grafana-concepts/1796023350505-362225514.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Grafana Is

> 💡 **In one line**
> 
> Grafana is an open source visualisation tool that runs queries against data sources such as Prometheus, Thanos, Loki or a SQL database and draws the results as panels on dashboards, so people can see the health of a system at a glance.

Grafana does not collect or store metrics. It is a window. Prometheus scrapes and stores the numbers, and Grafana asks Prometheus questions in PromQL and draws the answers. If Prometheus is down, Grafana shows empty panels. If Grafana is down, metrics keep being collected and nothing is lost.

Grafana Labs builds it, and it is licensed under AGPLv3. It listens on port `3000` by default and keeps its own settings, users and dashboards in a database, SQLite unless you configure MySQL or PostgreSQL.

> Prometheus remembers the numbers. Grafana makes people look at them.

---

## 2. Grafana and OpenShift Today

Older OpenShift 4 releases shipped a read only Grafana inside `openshift-monitoring`. Red Hat deprecated it in 4.10 and removed it in 4.11. Today the built in dashboards live in the web console under Observe, Dashboards, and they read from the same Thanos Querier that Grafana would use.

|  | OpenShift console dashboards | Your own Grafana |
|---|---|---|
| Setup | Nothing to install | Install, secure and upgrade it yourself |
| Who supports it | Red Hat, as part of the platform | You, or Grafana Labs if you buy support |
| Access control | Uses OpenShift RBAC directly | Grafana users, teams and folder permissions |
| Data sources | Cluster metrics through Thanos Querier | Prometheus, Loki, SQL, cloud APIs and many more |
| Panel types and variables | A fixed set, good for platform health | Many panel types, rich variables, links |
| Best for | Cluster admins checking platform health | Business and app dashboards shared widely |

Many teams use both. Admins use the console for nodes and operators, and app teams use Grafana for service dashboards that mix metrics with other sources. On OpenShift the usual install path is the community Grafana Operator from OperatorHub. It is a community operator, so Red Hat does not support it. Red Hat is also adding its own dashboard options through the Cluster Observability Operator, so check what your OpenShift version offers before you pick.

---

## 3. The Core Building Blocks

Every Grafana screen is made of the same few pieces. Learn these words and the UI stops feeling crowded.

| Concept | What it is | Example from Ira's cluster |
|---|---|---|
| Data source | A connection to a backend that answers queries | Thanos Querier in openshift-monitoring |
| Query | The question sent to the data source | sum(rate(http_requests_total[5m])) |
| Panel | One visual: graph, number, table, heatmap | Requests per second for payments-upi |
| Dashboard | A page of panels with a shared time range | Payments overview |
| Variable | A dropdown whose value goes into queries | $namespace |
| Folder | Groups dashboards and holds permissions | Payments, Platform |
| Annotation | A marker on graphs for an event | Deploy of version 4.2 at 14:05 |

The time range picker at the top right applies to every panel on the dashboard. Panels can also refresh on a timer, such as every 30 seconds. A refresh of 5 seconds on a dashboard with 20 panels means 240 queries a minute from every open browser tab, so pick refresh intervals with care.

---

## 4. Panels That Fit the Question

Choosing the wrong panel type is the most common reason a dashboard looks busy but says nothing. Match the panel to the question people actually ask.

| Question | Panel type | Why |
|---|---|---|
| How did traffic change over the day? | Time series | Shows trends and spikes over time |
| How many pods are running right now? | Stat | One big number with optional colour thresholds |
| Are we near the memory limit? | Gauge or bar gauge | Shows a value against a maximum |
| Which 10 pods use the most CPU? | Table or bar chart | Sorted lists are easier to scan |
| How are latencies spread out? | Heatmap | Shows histogram buckets over time |
| Is each service up or down? | State timeline | Shows status changes as coloured bands |

> **Note**
> 
> Put the three or four numbers people check first in a top row of stat panels, and the detailed graphs below. People read a dashboard from top left, just like a page.

---

## 5. How a Panel Gets Its Data

Grafana runs on the server side as a proxy. The browser never talks to Prometheus directly. Here is the path for Ira's setup on OpenShift.

![Architecture from top to bottom. A viewer in a browser opens the Payments overview dashboard. The request reaches the Grafana pod in the grafana namespace on port 3000, highlighted in yellow. Grafana queries the Thanos Querier in openshift-monitoring on port 9091, also yellow. Thanos Querier fans out to two backends: the platform Prometheus with cluster and node metrics, and the user workload Prometheus with application metrics. A black node, the service account token with the cluster-monitoring-view role, is attached to Grafana with a dotted line.](../images/openshift-grafana-concepts/1796023351761-860195751.png)

*Grafana talks to one endpoint, Thanos Querier, which combines platform and application metrics.*

Thanos Querier is the single query endpoint in OpenShift monitoring. It merges data from the platform Prometheus and, if user workload monitoring is on, from the user workload Prometheus. Grafana authenticates with a bearer token from a service account that has the `cluster-monitoring-view` cluster role.

---

## 6. Variables: One Dashboard Instead of 22

This was Ira's real design mistake. A variable turns one dashboard into many. You define `$namespace` once, its values come from a query, and every panel uses it.

![Variable flow in two rows. Top row: the viewer picks a value for the namespace variable, payments-upi. Grafana fills in the dollar namespace placeholder in each query, highlighted yellow. The PromQL query is sent to Thanos. Second row: series return as timestamps and values, and the panel draws a graph, stat or table, shown in black.](../images/openshift-grafana-concepts/1796023352786-617905631.png)

*Changing the dropdown reruns every panel query with the new value.*

Here is a trimmed dashboard JSON with one variable and two panels. Grafana saves every dashboard in this format, which is why dashboards can live in Git.

```json
{
  "uid": "payments-overview",
  "title": "Payments overview",
  "time": { "from": "now-6h", "to": "now" },
  "refresh": "30s",
  "templating": {
    "list": [
      {
        "name": "namespace",
        "type": "query",
        "datasource": { "type": "prometheus" },
        "query": "label_values(kube_pod_info{namespace=~\"payments-.*\"}, namespace)",
        "refresh": 2
      }
    ]
  },
  "panels": [
    {
      "id": 1,
      "type": "timeseries",
      "title": "Requests per second",
      "gridPos": { "x": 0, "y": 0, "w": 12, "h": 8 },
      "targets": [
        { "refId": "A", "expr": "sum(rate(http_requests_total{namespace=\"$namespace\"}[5m]))" }
      ]
    },
    {
      "id": 2,
      "type": "timeseries",
      "title": "CPU cores used",
      "gridPos": { "x": 12, "y": 0, "w": 12, "h": 8 },
      "targets": [
        { "refId": "A", "expr": "sum(rate(container_cpu_usage_seconds_total{namespace=\"$namespace\", container!=\"\"}[5m]))" }
      ]
    }
  ]
}
```

*payments-overview.json: label_values fills the dropdown with every payments namespace.*

- **uid:** a stable ID. Keep it fixed so links and bookmarks survive updates.
- **label_values:** a Grafana helper for Prometheus data sources that lists the values of one label.
- **refresh: 2:** reload the variable values whenever the time range changes, so new namespaces appear.
- **gridPos:** where the panel sits. The dashboard grid is 24 units wide.

---

## 7. Running Grafana on OpenShift as Code

Ira rebuilt everything with the Grafana Operator so that a lost pod could never again mean lost dashboards. First, a service account that can read cluster metrics.

```bash
oc new-project grafana
oc -n grafana create serviceaccount grafana-reader
oc adm policy add-cluster-role-to-user cluster-monitoring-view -z grafana-reader -n grafana
```

*Create a project, a service account and give it read access to monitoring data.*

Since OpenShift 4.11 a service account no longer gets a long lived token Secret automatically, so create one. Then define the Grafana instance and its data source. These use the operator's `grafana.integreatly.org/v1beta1` API.

```yaml
apiVersion: v1
kind: Secret
metadata:
  name: grafana-reader-token
  namespace: grafana
  annotations:
    kubernetes.io/service-account.name: grafana-reader
type: kubernetes.io/service-account-token
---
apiVersion: grafana.integreatly.org/v1beta1
kind: Grafana
metadata:
  name: grafana
  namespace: grafana
  labels:
    dashboards: payments
spec:
  config:
    log:
      mode: console
  route:
    spec:
      tls:
        termination: edge
---
apiVersion: grafana.integreatly.org/v1beta1
kind: GrafanaDatasource
metadata:
  name: thanos-querier
  namespace: grafana
spec:
  instanceSelector:
    matchLabels:
      dashboards: payments
  valuesFrom:
    - targetPath: secureJsonData.httpHeaderValue1
      valueFrom:
        secretKeyRef:
          name: grafana-reader-token
          key: token
  datasource:
    name: Thanos
    type: prometheus
    access: proxy
    url: https://thanos-querier.openshift-monitoring.svc.cluster.local:9091
    isDefault: true
    jsonData:
      httpHeaderName1: Authorization
      tlsSkipVerify: true
      timeInterval: 30s
    secureJsonData:
      httpHeaderValue1: "Bearer ${token}"
```

*grafana.yaml: token Secret, Grafana instance with an edge route, and the Thanos data source.*

The operator copies the token into the data source header, and `instanceSelector` attaches the data source to every Grafana instance with the label `dashboards: payments`. `tlsSkipVerify` keeps a lab simple; in production, trust the cluster service CA instead. Finally, the dashboard itself comes from a ConfigMap that holds the JSON from section 6.

```yaml
apiVersion: grafana.integreatly.org/v1beta1
kind: GrafanaDashboard
metadata:
  name: payments-overview
  namespace: grafana
spec:
  instanceSelector:
    matchLabels:
      dashboards: payments
  folder: Payments
  configMapRef:
    name: payments-overview-json
    key: payments-overview.json
```

*dashboard.yaml: the operator loads the JSON into Grafana and keeps it in sync.*

```bash
oc -n grafana create configmap payments-overview-json --from-file=payments-overview.json
oc apply -f grafana.yaml -f dashboard.yaml
oc -n grafana get pods
```

*Load the JSON, apply everything and check the Grafana pod.*

```plaintext
configmap/payments-overview-json created
secret/grafana-reader-token created
grafana.grafana.integreatly.org/grafana created
grafanadatasource.grafana.integreatly.org/thanos-querier created
grafanadashboard.grafana.integreatly.org/payments-overview created
NAME                                  READY   STATUS    RESTARTS   AGE
grafana-deployment-6d8f9c7b54-xk2lp   1/1     Running   0          48s
```

Output from a lab cluster; pod names will differ. Now the JSON lives in Git, and any Grafana pod the operator starts gets the same dashboards back within seconds.

> 💡 **The real fix**
> 
> Persistence was not the main fix. Treating dashboards as code was. A dashboard in Git can be reviewed, rolled back and recreated anywhere, while a dashboard clicked together in the UI exists only in one database.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Copying a dashboard per namespace | 22 copies drift apart and break | Use one dashboard with a $namespace variable |
| No storage and no code | A pod restart wipes every dashboard | Keep dashboard JSON in Git and load it with the operator |
| Giving Grafana cluster-admin | A leaked token controls the whole cluster | Use cluster-monitoring-view only |
| 5 second refresh everywhere | Heavy query load on Thanos and Prometheus | Use 30s or 1m for most dashboards |
| Raw counters on graphs | Lines only ever climb and say nothing | Wrap counters in rate() or increase() |
| 40 panels on one page | Nobody finds the important number | A top row of stats, detail below, links to drill down |

---

## 9. Common Myths

**✅ Pros**

- Reality: Grafana only queries; Prometheus collects and stores the metrics.
- Reality: OpenShift 4.11 and later have no built in Grafana; dashboards are in the console.
- Reality: dashboards are JSON and belong in Git like any other config.
- Reality: Grafana can alert, but in OpenShift most teams keep alerting in Prometheus and Alertmanager.

**❌ Cons**

- Myth: Grafana stores your metrics.
- Myth: every OpenShift cluster comes with Grafana ready to edit.
- Myth: dashboards are only built by clicking in the UI.
- Myth: you need Grafana before you can get any alerts.

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Grafana vs Prometheus? | Prometheus scrapes and stores; Grafana queries data sources and visualises |
| How do you connect Grafana to OpenShift metrics? | Thanos Querier on 9091, bearer token, cluster-monitoring-view role |
| What is a dashboard variable? | A dropdown whose value is substituted into queries, like $namespace |
| How do you keep dashboards safe? | JSON in Git, provisioned by the operator or files, stable uid |
| Where are dashboards in OpenShift now? | Console Observe, Dashboards; built in Grafana removed in 4.11 |

#### A weak answer and a strong one

> Grafana is a monitoring tool that shows graphs of the cluster.

> Grafana is a visualisation layer. It stores no metrics; it queries data sources. On OpenShift I point it at Thanos Querier on port 9091 with a service account token that has only cluster-monitoring-view. I build one dashboard per service type with a namespace variable, keep the JSON in Git and let the Grafana Operator load it, so a pod restart loses nothing.

The strong answer shows the candidate understands where data lives, how access is limited and how dashboards survive failures.

---

## 11. Try This Today

Both options below are free and need no cluster.

1. Open `play.grafana.org`, the public Grafana sandbox, and explore a few dashboards. Open a panel in edit mode and read its query.
2. On your laptop, run `docker run -d -p 3000:3000 --name grafana grafana/grafana` and open `http://localhost:3000`. Log in with admin and admin, then set a new password.
3. Add the built in TestData data source and build a dashboard with a time series panel, a stat panel and a table.
4. Add a custom variable with three values and use it in a panel title, such as `Traffic for $service`.
5. Open dashboard settings, copy the JSON model, save it to a file and import it again as a new dashboard. That file is what you would put in Git.

---

## 12. Key Takeaways

Ira's standup screen is now one Payments overview dashboard with a namespace dropdown, loaded from Git by the operator. When the team added a 23rd service last month, it appeared in the dropdown on its own and nobody edited a single panel.

- Grafana visualises data from data sources; it does not collect or store metrics.
- Data source, query, panel, dashboard, variable and folder are the core building blocks.
- OpenShift 4.11 and later have no built in Grafana; use the console or run your own.
- Connect Grafana to Thanos Querier with a token that has only cluster-monitoring-view.
- Variables replace copied dashboards, and dashboard JSON belongs in Git.
- Next up is **Metrics**, which explains what a metric really is, the four metric types and how labels turn one metric into many time series.
