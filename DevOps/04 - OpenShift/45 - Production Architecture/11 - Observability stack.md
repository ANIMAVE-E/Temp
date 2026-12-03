# Observability stack

*OpenShift › Production Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-observability-stack

Siya was the only SRE on the claims platform team at a general insurance company in Pune. The claims portal ran on an OpenShift cluster on AWS with 9 worker nodes and about 140 pods. On the last working day of every month, agents across Maharashtra uploaded thousands of claim documents, and every month the portal slowed to a crawl around 4 PM. Pages that normally loaded in 300 milliseconds took 9 seconds.

Finding the cause was painful. Metrics lived in one tool, logs went to an old Elasticsearch cluster that cost the company about ₹1.8 lakh a month, and there were no traces at all. Siya had to open five tabs, guess which pod was slow, then search 40 GB of logs by hand. In October it took 47 minutes to find that the claims API was waiting on database connections, and by then the business had already escalated twice.

After that month Siya proposed one rule for the cluster: every signal should live inside OpenShift, behind one login, and be reachable from one console menu. This lesson builds that stack the way Siya did.

![Map of this topic. A black header node, Observability stack, points to a dashed box with six parts. Four signals: metrics, logs and traces. Logging with Loki: Vector and LokiStack. Platform monitoring: built in Prometheus. Traces with Tempo: OpenTelemetry. App metrics: ServiceMonitor and rules. Interview questions: what they really ask.](../images/openshift-observability-stack/1796022527961-828979350.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Observability Stack Means on OpenShift

> 💡 **In one line**
> 
> An OpenShift observability stack is the set of Red Hat supported operators that collect metrics, logs, traces and network flows from the cluster and your apps, store them inside or next to the cluster, and show them in the web console under the Observe menu.

Monitoring tells you *that* something is wrong. Observability lets you ask *why* without shipping new code. On plain Kubernetes you would install Prometheus, Grafana, a log shipper and a tracing backend yourself and wire them together. OpenShift gives you most of these pieces as operators that Red Hat tests, upgrades and supports with the cluster.

The important shift for a production architecture is ownership. The platform team owns the stack and its storage. App teams only describe what they want collected, using small custom resources in their own namespaces. Nobody runs a private Prometheus in a corner of the cluster.

---

## 2. The Four Signals and Who Owns Each

Each signal has its own operator and its own storage. Knowing which operator does what saves a lot of confusion when you read Red Hat documentation.

| Signal | Operator on OpenShift | Collector | Store | Installed by default? |
|---|---|---|---|---|
| Platform metrics | Cluster Monitoring Operator | Prometheus in openshift-monitoring | Prometheus local storage, queried through Thanos Querier | Yes |
| App metrics | Cluster Monitoring Operator, user workload part | Prometheus in openshift-user-workload-monitoring | Same, one query endpoint | No, one config flag |
| Logs | Red Hat OpenShift Logging plus Loki Operator | Vector, configured by ClusterLogForwarder | LokiStack on object storage | No, install from OperatorHub |
| Traces | Tempo Operator plus Red Hat build of OpenTelemetry | OpenTelemetry collector | TempoStack on object storage | No |
| Network flows | Network Observability Operator | eBPF agent on every node | Loki, optionally Prometheus metrics | No |

Two more names come up often. The **Cluster Observability Operator** adds console plugins, for example the log view and the trace view inside Observe. And since Logging 6.0, the old Elasticsearch and Kibana stack is gone; Loki is the supported log store.

---

## 3. Platform Monitoring You Already Have

Every OpenShift 4 cluster ships with a monitoring stack in the `openshift-monitoring` namespace. It scrapes the API server, etcd, kubelets, nodes and every cluster operator. Start by checking that it is healthy.

```bash
oc get clusteroperator monitoring
oc -n openshift-monitoring get pods
```

*The first command shows the operator status. The second lists what it runs.*

On an OpenShift 4.19 cluster with three control plane nodes the output looks roughly like this; pod suffixes and ages will differ, and the node exporter list is shortened.

```plaintext
NAME         VERSION   AVAILABLE   PROGRESSING   DEGRADED   SINCE   MESSAGE
monitoring   4.19.14   True        False         False      12d

NAME                                          READY   STATUS    RESTARTS   AGE
alertmanager-main-0                           6/6     Running   0          12d
alertmanager-main-1                           6/6     Running   0          12d
cluster-monitoring-operator-6d8f9c7b5-x2k4q   1/1     Running   0          12d
kube-state-metrics-7b9f6c8d4-lq7wn            3/3     Running   0          12d
metrics-server-5c6d7f8b9-8jz2m                1/1     Running   0          12d
monitoring-plugin-6f7c8d9b5-vt4rx             1/1     Running   0          12d
node-exporter-4kq9s                           2/2     Running   0          12d
prometheus-k8s-0                              6/6     Running   0          12d
prometheus-k8s-1                              6/6     Running   0          12d
prometheus-operator-7c9d8f6b4-m5p2t           2/2     Running   0          12d
thanos-querier-5b8c7d6f9-hw3nz                6/6     Running   0          12d
```

Notice the pairs. Prometheus and Alertmanager run two replicas each, so losing one node does not blind you. **Thanos Querier** sits in front of both Prometheus replicas and removes duplicate samples, so the console and your scripts always query one endpoint.

#### Query metrics from the command line

```bash
TOKEN=$(oc whoami -t)
HOST=$(oc -n openshift-monitoring get route thanos-querier -o jsonpath='{.spec.host}')
curl -sk -G -H "Authorization: Bearer $TOKEN" "https://$HOST/api/v1/query" --data-urlencode 'query=sum by (node) (rate(node_cpu_seconds_total{mode!="idle"}[5m]))'
```

*Your login token works against the Thanos route. The query shows CPU cores in use per node.*

```plaintext
{"status":"success","data":{"resultType":"vector","result":[{"metric":{"node":"ip-10-0-41-17.ap-south-1.compute.internal"},"value":[1764489600.123,"3.41"]},{"metric":{"node":"ip-10-0-52-88.ap-south-1.compute.internal"},"value":[1764489600.123,"2.87"]}]}}
```

Platform Prometheus keeps 15 days of data by default. Change retention and give it a persistent volume through the `cluster-monitoring-config` ConfigMap, never by editing the Prometheus objects, because the operator will undo your edits.

---

## 4. Monitoring Your Own Applications

The platform Prometheus does not scrape your app namespaces. Turn on user workload monitoring with one flag in the same ConfigMap.

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: cluster-monitoring-config
  namespace: openshift-monitoring
data:
  config.yaml: |
    enableUserWorkload: true
    prometheusK8s:
      retention: 15d
      volumeClaimTemplate:
        spec:
          storageClassName: gp3-csi
          resources:
            requests:
              storage: 100Gi
```

*enableUserWorkload starts a second Prometheus for app namespaces. The volume claim keeps platform metrics across pod restarts.*

Within a minute or two, new pods appear in `openshift-user-workload-monitoring`: a Prometheus operator, two `prometheus-user-workload` pods and two `thanos-ruler-user-workload` pods. Now an app team tells Prometheus what to scrape with a **ServiceMonitor** in its own namespace.

```yaml
apiVersion: monitoring.coreos.com/v1
kind: ServiceMonitor
metadata:
  name: claims-api
  namespace: claims
spec:
  selector:
    matchLabels:
      app: claims-api
  endpoints:
    - port: metrics
      path: /metrics
      interval: 30s
```

*The selector matches the Service labels, and port is the name of the Service port, not a number.*

Alerts live next to the app as a **PrometheusRule**. This one fires when the 95th percentile latency of the claims API stays above 2 seconds for 10 minutes.

```yaml
apiVersion: monitoring.coreos.com/v1
kind: PrometheusRule
metadata:
  name: claims-api-alerts
  namespace: claims
spec:
  groups:
    - name: claims-api
      rules:
        - alert: ClaimsApiHighLatency
          expr: histogram_quantile(0.95, sum by (le) (rate(http_server_request_duration_seconds_bucket{namespace="claims"}[5m]))) > 2
          for: 10m
          labels:
            severity: warning
          annotations:
            summary: Claims API p95 latency is above 2 seconds
```

*The for field stops one slow request from paging anyone.*

> **Note**
> 
> To let developers create these objects, grant the `monitoring-edit` role in their namespace. The `monitoring-rules-view` and `monitoring-rules-edit` roles exist for teams that only manage alert rules.

---

## 5. Logging With Vector and Loki

Install two operators from OperatorHub: **Loki Operator** and **Red Hat OpenShift Logging**. Loki stores logs in an object store such as Amazon S3, so you first create a secret with the bucket name, endpoint and keys. Then describe the store.

```yaml
apiVersion: loki.grafana.com/v1
kind: LokiStack
metadata:
  name: logging-loki
  namespace: openshift-logging
spec:
  managementState: Managed
  size: 1x.small
  storage:
    schemas:
      - version: v13
        effectiveDate: "2024-10-01"
    secret:
      name: logging-loki-s3
      type: s3
  storageClassName: gp3-csi
  tenants:
    mode: openshift-logging
```

*size picks a tested sizing profile. Tenant mode openshift-logging keeps application, infrastructure and audit logs apart and applies OpenShift permissions.*

Then tell the Vector collector what to send and where, with a **ClusterLogForwarder**. It needs a service account with permission to collect each log type, for example the `collect-application-logs` and `collect-infrastructure-logs` cluster roles.

```yaml
apiVersion: observability.openshift.io/v1
kind: ClusterLogForwarder
metadata:
  name: collector
  namespace: openshift-logging
spec:
  serviceAccount:
    name: collector
  outputs:
    - name: default-lokistack
      type: lokiStack
      lokiStack:
        target:
          name: logging-loki
          namespace: openshift-logging
        authentication:
          token:
            from: serviceAccount
      tls:
        ca:
          key: service-ca.crt
          configMapName: openshift-service-ca.crt
  pipelines:
    - name: default-logstore
      inputRefs:
        - application
        - infrastructure
      outputRefs:
        - default-lokistack
```

*Audit logs are left out on purpose. Add them only if you have the storage and a reason to keep them in the cluster.*

Finally create a `UIPlugin` of type Logging through the Cluster Observability Operator, and a Logs page appears under Observe. Developers see only the namespaces they already have access to, because Loki checks the same OpenShift permissions.

---

## 6. Traces With Tempo and OpenTelemetry

Metrics say the API is slow. Logs say requests timed out. Only a trace says which downstream call took the time. Install the **Tempo Operator** and the **Red Hat build of OpenTelemetry**, create a TempoStack on object storage, and run an OpenTelemetry collector that receives spans from apps on the standard OTLP ports, 4317 for gRPC and 4318 for HTTP.

Apps send spans using OpenTelemetry SDKs or auto instrumentation. The older Jaeger based tracing platform has been deprecated by Red Hat in favour of Tempo, so new clusters should start with Tempo. The result is one pipeline for all three signals.

![Architecture of the stack from top to bottom. A black node, application pods in the claims namespace, sends to three collectors in one row: Prometheus in user workload monitoring scrapes the metrics path, the Vector collector reads container logs, and the OpenTelemetry collector receives spans on OTLP. Each collector feeds a yellow store: Prometheus feeds Thanos Querier, one query endpoint. Vector feeds LokiStack, logs in object storage. OpenTelemetry feeds TempoStack, traces in object storage. All three stores feed a black node, the web console Observe menu.](../images/openshift-observability-stack/1796022529003-335282083.png)

*Three collectors, three stores, one console. App teams only add small resources in their own namespace.*

---

## 7. Siya's Month End, Replayed Properly

In November the slowdown came back at 4:05 PM. This time the stack was in place, and the investigation followed a fixed path.

![Incident flow in two rows. First row: the alert fires because p95 latency is above 2 seconds, then the dashboard shows which pod and since when, then logs in Loki are filtered by pod and level. Second row: a trace in Tempo shows which call is slow, then the root cause is found, a pool limit on the database, then the black final node, fix and verify, latency back under 400 milliseconds.](../images/openshift-observability-stack/1796022529879-434491745.png)

*Each signal answers one question and hands you to the next.*

1. **Alert:** ClaimsApiHighLatency fired at 4:15 PM and reached the team channel through Alertmanager.
2. **Dashboard:** Observe, Dashboards showed all six claims API pods slow, not one bad pod, so it was not a node problem.
3. **Logs:** a LogQL filter on the claims namespace showed hundreds of `timeout acquiring connection` errors.
4. **Trace:** one slow trace in Tempo showed 8.6 seconds spent waiting before the database span even started.
5. **Root cause:** the connection pool was capped at 10 per pod while uploads tripled the query count.
6. **Fix:** raise the pool to 30, add a ServiceMonitor panel for pool usage, and an alert at 80% of the pool.

```plaintext
{ kubernetes_namespace_name="claims", kubernetes_container_name="claims-api" } |= "timeout acquiring connection"
```

*The LogQL query Siya used on the Logs page. The labels come from the Vector collector.*

The cause was found in 6 minutes instead of 47, and after the rollout p95 latency dropped back under 400 milliseconds even at peak upload time. The company also retired the Elasticsearch cluster, and the S3 bucket behind Loki and Tempo cost about ₹22,000 a month for the same retention.

> 💡 **What changed**
> 
> Not the people and not the app. The difference was that every signal shared the same labels, namespace and pod, so Siya could jump from an alert to a dashboard to logs to a trace without guessing.

---

## 8. Common Myths

**✅ Pros**

- Reality: platform monitoring is ready on day one, but logging and tracing are separate operators you install and size.
- Reality: app teams own ServiceMonitors and rules in their namespace; the platform team owns the Prometheus and storage.
- Reality: Loki indexes only labels and keeps log text in cheap object storage, so it usually costs far less than Elasticsearch.
- Reality: traces need instrumentation in the app, through an SDK or auto instrumentation.

**❌ Cons**

- Myth: OpenShift has full observability out of the box, logs and traces included.
- Myth: every team should run its own Prometheus in its own namespace.
- Myth: Loki is just a smaller Elasticsearch with the same costs.
- Myth: installing Tempo gives you traces for every app automatically.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Editing the Prometheus object directly | The operator reverts it within minutes | Change cluster-monitoring-config |
| No persistent volume for Prometheus | Metrics vanish on every pod restart | Add a volumeClaimTemplate |
| Installing community Prometheus beside the built in one | Two stacks, double scraping, no support | Enable user workload monitoring |
| Using a high cardinality label like user ID | Prometheus memory explodes | Keep labels to bounded values |
| Forwarding audit logs without planning | Storage fills far faster than expected | Add audit logs only with a size plan |

---

## 10. Interview Questions on This Topic

Platform and SRE interviews for OpenShift roles almost always include a round on this.

| Question | What a strong answer includes |
|---|---|
| What monitoring does OpenShift give you by default? | Cluster Monitoring Operator, Prometheus pairs, Alertmanager, Thanos Querier, 15 day retention |
| How do you monitor your own app? | enableUserWorkload, ServiceMonitor, PrometheusRule, monitoring-edit role |
| What replaced Elasticsearch in OpenShift Logging? | Logging 6 with Vector, ClusterLogForwarder and LokiStack on object storage |
| How would you add tracing? | Tempo Operator, TempoStack, OpenTelemetry collector on OTLP, app instrumentation |
| Why is Thanos Querier there? | One endpoint across Prometheus replicas and user workload Prometheus, with deduplication |

#### A weak answer and a strong one

> We use Prometheus and Grafana for monitoring and check logs with oc logs when something breaks.

> Platform metrics come from the Cluster Monitoring Operator, and we enabled user workload monitoring so teams add ServiceMonitors and PrometheusRules in their own namespaces. Logs go through Vector to a LokiStack on S3, and traces go through an OpenTelemetry collector to Tempo. Last quarter a latency alert led us from a dashboard to a LogQL query to a trace, and we found a database pool limit in six minutes.

The strong answer names the real operators, shows who owns what, and ends with a real incident that the interviewer can dig into.

---

## 11. Try This Today

You can try the metrics part free on a laptop in about an hour.

- **Get a cluster:** install Red Hat OpenShift Local with a free Red Hat developer account and run `crc setup` then `crc start`. Give it at least 14 GB of memory if you want monitoring on, using `crc config set enable-cluster-monitoring true` before starting.
- **Enable user workloads:** apply the cluster-monitoring-config ConfigMap from section 4 without the volume part.
- **Deploy an app:** run any small app that exposes `/metrics`, create a Service with a port named metrics, and apply the ServiceMonitor.
- **Check it:** open Observe, Metrics in the developer view and query `up{namespace="your-namespace"}`. A value of 1 means scraping works.
- **Then add an alert:** apply a PrometheusRule with a simple expression such as `up == 0` and scale the app to zero to watch it fire.

---

## 12. Key Takeaways

- OpenShift ships platform monitoring by default; logs, traces and network flows are separate supported operators.
- User workload monitoring is one flag, and teams then add ServiceMonitors and PrometheusRules in their own namespaces.
- Thanos Querier gives one query endpoint across all Prometheus instances.
- Logging 6 uses Vector, ClusterLogForwarder and LokiStack on object storage; Elasticsearch is gone.
- Tempo with an OpenTelemetry collector adds traces, but apps must be instrumented.
- Shared labels across signals are what make the jump from alert to root cause fast.
- Next up is **CI/CD pipeline**, which shows how code moves from a Git push to a tested, signed image running on the cluster.
