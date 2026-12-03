# Monitoring dashboards

*OpenShift › Monitoring*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-monitoring-dashboards

Laksh was the platform engineer for a logistics company in Pune that runs its dispatch system on OpenShift. Twelve microservices, 38 pods, around 9,000 bookings an hour. Prometheus collected everything and alerts fired correctly, yet every incident started the same way: six engineers on a call, each typing PromQL into Observe, Metrics, each getting a different number.

On one Monday morning the booking API slowed down at 9:15 AM. The alert fired in two minutes. Finding the cause took 27 more minutes, because nobody could see request rate, error rate, latency and pod CPU side by side. By the time someone noticed one pod being throttled at its CPU limit, around 1,400 bookings had timed out. The data was there all along. What was missing was a dashboard.

![Map of this topic. A black header node, Monitoring dashboards, points to six parts in a dashed box. Built in dashboards under Observe, Dashboards. Custom console dashboards from a labelled ConfigMap. Where panels get their data, from the console to Thanos Querier. The Grafana Operator for dashboards as code. Panels that matter, RED queries in PromQL. And interview questions, what they really ask.](../images/openshift-monitoring-dashboards/1796023164557-171621133.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Monitoring Dashboard Is in OpenShift

> 💡 **In one line**
> 
> A monitoring dashboard is a saved set of PromQL queries drawn as graphs, numbers and tables, so anyone can see the health of a cluster or an application in seconds instead of writing queries during an incident.

OpenShift already collects metrics through its built in monitoring stack: Prometheus for the platform, an optional second Prometheus for user workloads, and **Thanos Querier** in front of both. A dashboard does not collect anything new. It only asks Thanos Querier a fixed list of questions on a timer and draws the answers.

You will meet three kinds of dashboards on a real OpenShift cluster:

- **Built in console dashboards:** shipped with the Cluster Monitoring Operator and shown under **Observe, Dashboards**.
- **Custom console dashboards:** your own dashboard JSON placed in a labelled ConfigMap so it appears next to the built in ones.
- **Grafana dashboards:** a separate Grafana instance, usually installed with the community Grafana Operator, reading from Thanos Querier. OpenShift stopped shipping its own Grafana in version 4.11, so this is now something you add yourself.

---

## 2. The Built In Dashboards Under Observe

Open the web console and go to **Observe, Dashboards**. Pick a dashboard from the dropdown, then filter by namespace, node or pod. A developer who only has access to a project sees the same menu, limited to the namespaces they can view.

| Dashboard | Question it answers | When to open it |
|---|---|---|
| Kubernetes / Compute Resources / Namespace (Pods) | Which pods in this project use the most CPU and memory? | An app is slow or getting OOMKilled |
| Kubernetes / Compute Resources / Pod | Is this one pod being throttled or near its memory limit? | One replica behaves differently |
| Kubernetes / Compute Resources / Cluster | How much of the cluster capacity is requested and used? | Capacity planning, before adding nodes |
| Node Exporter / USE Method / Node | Is a node short on CPU, memory, disk or network? | Pods on one node all slow down |
| etcd | Is etcd healthy, with low disk sync times and a leader? | The API server feels slow |
| API Performance | How fast and how busy is the Kubernetes API server? | oc commands hang or time out |

These dashboards live as ConfigMaps in the `openshift-config-managed` namespace, and the console finds them by a label. You can list them yourself:

```bash
oc get configmaps -n openshift-config-managed \
  -l console.openshift.io/dashboard=true
```

*Every ConfigMap with this label becomes a dashboard in the console dropdown.*

```plaintext
NAME                                                  DATA   AGE
grafana-dashboard-api-performance                     1      212d
grafana-dashboard-cluster-total                       1      212d
grafana-dashboard-etcd                                1      212d
grafana-dashboard-k8s-resources-cluster               1      212d
grafana-dashboard-k8s-resources-namespace             1      212d
grafana-dashboard-k8s-resources-node                  1      212d
grafana-dashboard-k8s-resources-pod                   1      212d
grafana-dashboard-k8s-resources-workload              1      212d
grafana-dashboard-node-rsrc-use                       1      212d
grafana-dashboard-prometheus                          1      212d
```

That output is trimmed from a 4.18 cluster; the exact names change a little between versions. Do not edit these ConfigMaps. The Cluster Monitoring Operator owns them and will put them back.

---

## 3. Where a Panel Gets Its Data

Every panel follows the same path. Knowing it explains most of the "why is my panel empty" questions you will get.

![Request flow for a dashboard panel, top to bottom. Your browser on the Observe, Dashboards page sends the query to the console backend, which sends your own token along. The console backend asks Thanos Querier, highlighted in yellow as the single PromQL endpoint. Thanos Querier reads from two sources: the platform Prometheus with node, pod, etcd and API metrics, and the user workload Prometheus with your app metrics. Both results come back and the panel is drawn as a graph, stat or table, shown in black.](../images/openshift-monitoring-dashboards/1796023165390-137411922.png)

*One query endpoint, two Prometheus sources, and your own permissions decide what you see.*

- **Your token travels with the query:** a panel shows only what your user is allowed to read. A developer with view access on one project gets that project's numbers and nothing else.
- **Thanos Querier has two ports:** port 9091 answers cluster wide queries and needs the `cluster-monitoring-view` role. Port 9092 is the tenancy port, which answers for one namespace at a time based on your project access.
- **App metrics need user workload monitoring:** if it is not enabled, or your ServiceMonitor is wrong, app panels stay empty while CPU and memory panels still work.

---

## 4. Panels That Matter: RED Queries in PromQL

For a request driven service, start with **RED**: Rate, Errors, Duration. Add CPU and memory per pod next to them and you can answer most incident questions in one screen. Laksh's dispatch API is a Spring Boot app, so its metrics come from Micrometer.

| Panel | PromQL | Why it is there |
|---|---|---|
| Requests per second | `sum by (pod) (rate(http_server_requests_seconds_count{namespace="dispatch"}[5m]))` | Shows traffic and uneven load between pods |
| 5xx error ratio | `sum(rate(http_server_requests_seconds_count{namespace="dispatch",status=~"5.."}[5m])) / sum(rate(http_server_requests_seconds_count{namespace="dispatch"}[5m]))` | A ratio stays meaningful when traffic doubles |
| p95 latency | `histogram_quantile(0.95, sum by (le) (rate(http_server_requests_seconds_bucket{namespace="dispatch"}[5m])))` | Averages hide slow requests; p95 does not |
| CPU per pod | `sum by (pod) (rate(container_cpu_usage_seconds_total{namespace="dispatch",container!=""}[5m]))` | Spots a pod pinned at its CPU limit |
| Memory per pod | `sum by (pod) (container_memory_working_set_bytes{namespace="dispatch",container!=""})` | Working set is what the OOM killer compares to the limit |

Test a query before it goes on a dashboard. This asks Thanos Querier directly through its Route, using your own login token. Your user needs `cluster-monitoring-view` for this cluster wide endpoint.

```bash
TOKEN=$(oc whoami -t)
HOST=$(oc get route thanos-querier -n openshift-monitoring -o jsonpath='{.spec.host}')
curl -sk -G -H "Authorization: Bearer ${TOKEN}" \
  "https://${HOST}/api/v1/query" \
  --data-urlencode 'query=sum by (pod) (rate(http_server_requests_seconds_count{namespace="dispatch"}[5m]))' \
  | jq '.data.result[] | {pod: .metric.pod, rps: .value[1]}'
```

*The same HTTP API the console uses. jq keeps only the pod name and the value.*

On Laksh's cluster during normal traffic the result looks like this; your pods and numbers will differ:

```plaintext
{
  "pod": "dispatch-api-7c9d8f6b5-4kq2x",
  "rps": "41.23333333333333"
}
{
  "pod": "dispatch-api-7c9d8f6b5-m8wzt",
  "rps": "39.86666666666667"
}
{
  "pod": "dispatch-api-7c9d8f6b5-tq5lb",
  "rps": "40.5"
}
```

---

## 5. Option A: A Custom Dashboard Inside the Console

The quickest way to add your own dashboard is to copy the pattern the built in ones use: a ConfigMap in `openshift-config-managed` with the `console.openshift.io/dashboard` label and Grafana style JSON inside.

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: dashboard-dispatch-api
  namespace: openshift-config-managed
  labels:
    console.openshift.io/dashboard: "true"
data:
  dispatch-api.json: |-
    {
      "title": "Dispatch API / RED",
      "time": { "from": "now-1h", "to": "now" },
      "refresh": "30s",
      "rows": [
        {
          "title": "Traffic and errors",
          "panels": [
            {
              "type": "graph",
              "title": "Requests per second by pod",
              "span": 6,
              "targets": [
                {
                  "expr": "sum by (pod) (rate(http_server_requests_seconds_count{namespace=\"dispatch\"}[5m]))",
                  "legendFormat": "{{pod}}"
                }
              ]
            },
            {
              "type": "singlestat",
              "title": "5xx error ratio",
              "span": 6,
              "format": "percentunit",
              "targets": [
                {
                  "expr": "sum(rate(http_server_requests_seconds_count{namespace=\"dispatch\",status=~\"5..\"}[5m])) / sum(rate(http_server_requests_seconds_count{namespace=\"dispatch\"}[5m]))"
                }
              ]
            }
          ]
        }
      ]
    }
```

*A two panel RED dashboard. Apply it with oc apply -f, which needs cluster admin rights on that namespace.*

- **The label is the switch:** without `console.openshift.io/dashboard: "true"` the console ignores the ConfigMap.
- **Limited panel types:** the console draws simple types such as graphs, single stats and tables. Heatmaps and plugins need real Grafana.
- **Know the support line:** Red Hat does not promise support for hand made dashboards in this namespace. It works well for a few simple dashboards.

---

## 6. Option B: Grafana Managed by the Grafana Operator

When a team wants many dashboards, folders, variables and richer panels, the usual choice is the **Grafana Operator** from the community catalog in OperatorHub. It is maintained by the Grafana community, not by Red Hat, so check your support needs first. Every piece is a custom resource, which means dashboards live in Git like the rest of your YAML.

![Grafana Operator flow in two rows. First row, left to right: dashboard JSON stored in Git, then a GrafanaDashboard custom resource plus its ConfigMap, then the Grafana Operator, highlighted in yellow, which reconciles the custom resources. Second row: the Grafana instance behind an edge Route, then the datasource that uses a service account token, highlighted in yellow, then Thanos Querier on port 9091, shown in black as the final source of data.](../images/openshift-monitoring-dashboards/1796023166194-419176505.png)

*Dashboards as code: Git holds the JSON, the operator keeps Grafana in sync.*

#### Step 1: a service account Grafana can use

```yaml
apiVersion: v1
kind: ServiceAccount
metadata:
  name: grafana-sa
  namespace: dispatch-grafana
---
apiVersion: v1
kind: Secret
metadata:
  name: grafana-sa-token
  namespace: dispatch-grafana
  annotations:
    kubernetes.io/service-account.name: grafana-sa
type: kubernetes.io/service-account-token
---
apiVersion: grafana.integreatly.org/v1beta1
kind: Grafana
metadata:
  name: grafana
  namespace: dispatch-grafana
  labels:
    dashboards: dispatch
spec:
  config:
    log:
      mode: console
    auth:
      disable_login_form: "false"
```

*A service account, a long lived token Secret for it, and the Grafana instance. The dashboards label is how datasources and dashboards find this instance.*

#### Step 2: a datasource pointing at Thanos Querier

```yaml
apiVersion: grafana.integreatly.org/v1beta1
kind: GrafanaDatasource
metadata:
  name: thanos-querier
  namespace: dispatch-grafana
spec:
  instanceSelector:
    matchLabels:
      dashboards: dispatch
  valuesFrom:
    - targetPath: secureJsonData.httpHeaderValue1
      valueFrom:
        secretKeyRef:
          name: grafana-sa-token
          key: token
  datasource:
    name: OpenShift Thanos
    type: prometheus
    access: proxy
    url: https://thanos-querier.openshift-monitoring.svc.cluster.local:9091
    isDefault: true
    jsonData:
      httpHeaderName1: Authorization
      timeInterval: 30s
      tlsSkipVerify: true
    secureJsonData:
      httpHeaderValue1: "Bearer ${token}"
---
apiVersion: grafana.integreatly.org/v1beta1
kind: GrafanaDashboard
metadata:
  name: dispatch-red
  namespace: dispatch-grafana
spec:
  instanceSelector:
    matchLabels:
      dashboards: dispatch
  folder: Dispatch
  configMapRef:
    name: dispatch-red-json
    key: dispatch-red.json
```

*valuesFrom copies the token from the Secret into the Authorization header. tlsSkipVerify keeps the first setup simple; a stricter team mounts the service CA instead.*

#### Step 3: wire it together

```bash
oc new-project dispatch-grafana
oc apply -f grafana.yaml
oc adm policy add-cluster-role-to-user cluster-monitoring-view -z grafana-sa -n dispatch-grafana
oc create configmap dispatch-red-json --from-file=dispatch-red.json -n dispatch-grafana
oc apply -f datasource.yaml
oc create route edge grafana --service=grafana-service -n dispatch-grafana
oc get pods -n dispatch-grafana
```

*The role binding is the step people forget. Without it every panel shows a 403 error from Thanos Querier.*

```plaintext
NAME                                  READY   STATUS    RESTARTS   AGE
grafana-deployment-6d9b7c8f5d-x2lkp   1/1     Running   0          94s
```

---

## 7. Which Option to Pick

|  | Built in console | Custom console ConfigMap | Grafana Operator |
|---|---|---|---|
| Setup effort | None | One ConfigMap | Operator, CRs, RBAC, Route |
| Who can add dashboards | Nobody, they are fixed | Cluster admins | Anyone with access to the Grafana namespace or Git repo |
| Panel types | Fixed set | Graphs, stats, tables | Full Grafana, including heatmaps and variables |
| Respects project permissions | Yes, uses your token | Yes, uses your token | No, it uses the service account's access |
| Best for | Cluster and pod health | A few simple team views | Many teams, many dashboards, dashboards in Git |

The **Cluster Observability Operator** also offers a monitoring UI plugin with dashboards; check its feature status for your version before relying on it.

---

## 8. Laksh's Dashboards, Built Properly

After that Monday, Laksh set a rule: no service goes live without a dashboard. The work took two afternoons.

1. **Check the source:** confirm user workload monitoring is on and every service has a working ServiceMonitor, using Observe, Targets.
2. **Write five queries:** rate, error ratio, p95 latency, CPU and memory per pod, each tested with curl against Thanos Querier.
3. **Install Grafana:** Grafana Operator in a `platform-grafana` namespace, one datasource, one folder per team.
4. **Put dashboards in Git:** each service repo keeps its dashboard JSON next to its Helm chart, and Argo CD applies the GrafanaDashboard CR.
5. **Link from alerts:** every alert rule gets a dashboard URL in its annotations, so the on call engineer lands on the right screen.

> 💡 **What changed**
> 
> The metrics did not change at all. What changed was that the questions were asked in advance. Three weeks later a payments dependency slowed down at 7:40 PM, the alert link opened the dispatch dashboard, and the p95 panel next to the error ratio pointed at the cause in four minutes instead of twenty seven.

---

## 9. Myths and Mistakes

#### Common myths

**✅ Pros**

- Reality: OpenShift ships useful dashboards for cluster, node and pod health out of the box.
- Reality: dashboards only read Prometheus; collection and alerting work without them.
- Reality: five well chosen panels beat forty panels nobody understands.
- Reality: Grafana is optional and installed by you, since OpenShift 4.11 no longer bundles it.

**❌ Cons**

- Myth: OpenShift has no dashboards until you install Grafana.
- Myth: deleting a dashboard stops metrics from being collected.
- Myth: a good dashboard shows every metric the app exposes.
- Myth: the Grafana that came with OpenShift 4.10 is still there to customise.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Editing the built in ConfigMaps | The operator reverts the change within minutes | Create a new ConfigMap with its own name |
| Averaging latency | Slow requests hide inside a healthy looking mean | Use histogram_quantile for p95 or p99 |
| Showing raw error counts | Errors look worse just because traffic grew | Plot errors divided by total requests |
| Skipping the cluster-monitoring-view binding | Grafana panels show 403 Forbidden | Bind the role to the Grafana service account |
| Building dashboards by clicking only | One deleted Grafana pod loses a week of work | Keep the JSON in Git and apply it as a CR |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Where do OpenShift console dashboards get data? | Console backend, Thanos Querier, platform and user workload Prometheus, user token |
| How do you add a custom dashboard to the console? | Labelled ConfigMap in openshift-config-managed, its limits and support status |
| Is Grafana included in OpenShift? | Removed in 4.11; install the Grafana Operator and point it at Thanos Querier |
| What panels would you build first for an API? | RED: rate, error ratio, p95 latency, plus CPU and memory per pod |
| Grafana panels show 403. Why? | The service account lacks cluster-monitoring-view, or the token is missing |

#### A weak answer and a strong one

> I would install Grafana and add some dashboards for CPU and memory.

> First I use the built in dashboards under Observe for cluster and pod health. For each service I build a RED dashboard: request rate, 5xx ratio and p95 latency from histogram buckets, next to CPU and memory per pod. If the team needs more than simple panels, I install the Grafana Operator, point a datasource at Thanos Querier on 9091 with a service account that has cluster-monitoring-view, and keep the dashboard JSON in Git so Argo CD applies it. Every alert links to its dashboard.

The strong answer names the data path, the panels, the access model and how dashboards survive a rebuild.

---

## 11. Try This Today

You can do this for free in about 30 minutes.

- **Get a cluster:** use the free Developer Sandbox for Red Hat OpenShift, or run OpenShift Local on a laptop with 16 GB or more of RAM and turn on monitoring with `crc config set enable-cluster-monitoring true` before `crc start`.
- **Explore:** open Observe, Dashboards and pick Kubernetes / Compute Resources / Namespace (Pods) for your project. Deploy any sample app and watch its CPU line move.
- **Query:** open Observe, Metrics and run the CPU per pod query from section 4 for your namespace.
- **Build:** on OpenShift Local, where you are cluster admin, apply the ConfigMap from section 5 with your namespace and CPU query, then refresh the Dashboards dropdown.

---

## 12. Key Takeaways

- Dashboards only read metrics; Prometheus and Thanos Querier do the collecting and querying.
- Built in dashboards under Observe, Dashboards cover cluster, node and pod health and respect your project access.
- A ConfigMap labelled console.openshift.io/dashboard in openshift-config-managed adds a simple dashboard to the console.
- For rich dashboards, install the Grafana Operator, use a service account with cluster-monitoring-view, and keep JSON in Git.
- Start every service dashboard with RED panels plus CPU and memory per pod.
- Next up is **OpenShift Logging**, which shows how OpenShift collects, stores and searches the logs that sit next to these metrics during an incident.
