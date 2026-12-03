# Loki

*OpenShift › Observability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-loki-2

Ahana was a DevOps engineer at an online test preparation company in Kolkata. The platform ran on an OpenShift cluster with 10 worker nodes, and the busiest day of every month was mock test results day, when about 3.2 lakh students logged in within two hours. Logs went to the old OpenShift Logging stack: Fluentd, a three node Elasticsearch cluster with 64 GB of memory per node, and Kibana.

That stack cost about ₹2.1 lakh a month and could keep only 3 days of logs before the disks filled. On the October results day, about 9% of logins failed for 25 minutes. Ahana's searches in Kibana timed out after 60 seconds again and again, because the cluster was busy indexing 400 GB of new logs that day. The cause was found only after the rush ended.

There was a second push too. Red Hat removed Elasticsearch, Kibana and Fluentd from OpenShift Logging in version 6. Ahana had to move anyway, so the target was a log store that was cheaper, kept logs longer and answered questions during an incident. That store is Loki.

![Map of this topic. A black header node, Loki, points to a dashed box with six parts in two columns. What Loki is: labels indexed, text in S3. Forwarding logs: Vector and ClusterLogForwarder. Pieces on OpenShift: two operators, one stack. LogQL: filter, parse, count. Creating a LokiStack: size, storage, retention. Interview questions: what they really ask, in grey.](../images/openshift-loki-2/1796023513378-390668548.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Loki Is

> 💡 **In one line**
> 
> Loki is an open source log store from Grafana Labs that indexes only a small set of labels for each log stream, keeps the log lines themselves as compressed chunks in object storage, and is queried with LogQL.

Elasticsearch builds a full text index of every word in every log line. That makes some searches fast, but the index is often as large as the logs themselves and needs fast disks and lots of memory. Loki takes the opposite approach. It indexes only labels such as namespace, pod and container. A query first uses the labels to pick a small set of streams, then scans the text of those streams in parallel.

The result is much cheaper storage, because chunks sit in S3 or another object store, and simpler operations. The trade off is that a query with very broad labels scans more data. Good label choices are what make Loki fast.

---

## 2. The Pieces on OpenShift

Logging on OpenShift 4.x today is two Red Hat operators working together, plus an optional console plugin.

| Piece | What it does | Where it lives |
|---|---|---|
| Loki Operator | Runs and upgrades LokiStack instances | Installed in openshift-operators-redhat, package loki-operator |
| LokiStack | Custom resource describing one Loki deployment | Usually openshift-logging, named logging-loki |
| Red Hat OpenShift Logging Operator | Runs the Vector collectors | openshift-logging, package cluster-logging |
| ClusterLogForwarder | Says which logs go where, with which filters | openshift-logging, API observability.openshift.io/v1 |
| Vector | Collector DaemonSet that reads node log files | One pod per node |
| UIPlugin of type Logging | Adds Observe, Logs to the console | Cluster Observability Operator |

Logs are split into three **tenants**. `application` holds logs from your namespaces, `infrastructure` holds logs from openshift namespaces and nodes, and `audit` holds API server and node audit logs. The LokiStack gateway checks the caller's OpenShift token and only returns logs that person is allowed to see.

![Log flow on OpenShift from top to bottom. App pods write to stdout and stderr. The kubelet stores these as node log files under /var/log/pods on each node. The Vector collector, highlighted in yellow, reads them and adds Kubernetes labels. Vector sends them to the LokiStack gateway, a black node, which checks the token and picks the tenant. The console, through Observe, Logs and the UI plugin, also sends LogQL queries to the gateway. On the write side the gateway passes logs to the distributor and ingester, which group lines into chunks. On the read side it passes queries to the query frontend and querier, which read ingesters and S3. Both write to and read from Object storage, in yellow, which holds chunks and index in S3.](../images/openshift-loki-2/1796023514173-586818075.png)

*Everything goes through the gateway, so every read and write is checked against OpenShift permissions.*

---

## 3. Labels, Streams and Chunks

A **stream** is every log line that shares exactly the same set of labels. Vector on OpenShift attaches labels such as these to every line by default.

- **log_type:** application, infrastructure or audit.
- **kubernetes_namespace_name:** the project, for example `exam`.
- **kubernetes_pod_name:** the pod, for example `auth-api-7d9c6b5f4-x2kqp`.
- **kubernetes_container_name:** the container inside the pod.
- **kubernetes_host:** the node the pod ran on.

Inside the LokiStack, the **distributor** receives lines and passes them to **ingesters**, which build compressed chunks per stream and flush them to object storage. The **index gateway** serves the small label index, the **querier** and **query frontend** answer LogQL, and the **compactor** applies retention by deleting old data.

> **Note**
> 
> Never turn a value with thousands of possibilities, like a user ID or request ID, into a label. Each new value creates a new stream, and Loki slows down badly. Keep such values in the log line and filter on them with LogQL.

---

## 4. Creating a LokiStack

Ahana created an S3 bucket in the Mumbai region and a Secret for it in `openshift-logging`. The key names are fixed by the operator.

```yaml
apiVersion: v1
kind: Secret
metadata:
  name: logging-loki-s3
  namespace: openshift-logging
type: Opaque
stringData:
  bucketnames: exam-platform-logs
  endpoint: https://s3.ap-south-1.amazonaws.com
  region: ap-south-1
  access_key_id: REPLACE_ME
  access_key_secret: REPLACE_ME
```

Then the LokiStack itself. The `size` field picks a tested set of replicas and resources, so you do not size each component by hand.

```yaml
apiVersion: loki.grafana.com/v1
kind: LokiStack
metadata:
  name: logging-loki
  namespace: openshift-logging
spec:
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
  limits:
    global:
      retention:
        days: 7
    tenants:
      infrastructure:
        retention:
          days: 3
```

*tenants.mode openshift-logging wires the gateway to OpenShift logins and the three tenants. Global retention is 7 days, and noisy infrastructure logs keep only 3.*

| Size | Rough daily ingestion it is built for | Use it for |
|---|---|---|
| 1x.demo | Very small, no high availability | Labs only, never production |
| 1x.pico | About 50 GB a day | Small production clusters |
| 1x.extra-small | About 100 GB a day | Small to medium clusters |
| 1x.small | About 500 GB a day | Busy clusters like Ahana's |
| 1x.medium | About 2 TB a day | Large shared clusters |

```bash
oc apply -f logging-loki-s3.yaml -f lokistack.yaml
oc -n openshift-logging get pods -l app.kubernetes.io/instance=logging-loki
```

A few minutes later, on an OpenShift 4.19 cluster with Logging 6, the output looks roughly like this. Replica counts depend on the size you picked, and suffixes will differ.

```plaintext
secret/logging-loki-s3 created
lokistack.loki.grafana.com/logging-loki created
NAME                                          READY   STATUS    RESTARTS   AGE
logging-loki-compactor-0                      1/1     Running   0          4m
logging-loki-distributor-6d9f8c7b5-2lqkx      1/1     Running   0          4m
logging-loki-distributor-6d9f8c7b5-q8mzt      1/1     Running   0          4m
logging-loki-gateway-7f8d9c6b4-k5wnp          2/2     Running   0          4m
logging-loki-gateway-7f8d9c6b4-xr2tv          2/2     Running   0          4m
logging-loki-index-gateway-0                  1/1     Running   0          4m
logging-loki-index-gateway-1                  1/1     Running   0          4m
logging-loki-ingester-0                       1/1     Running   0          4m
logging-loki-ingester-1                       1/1     Running   0          3m
logging-loki-querier-5c8b7d9f6-m4ztn          1/1     Running   0          4m
logging-loki-querier-5c8b7d9f6-w9plr          1/1     Running   0          4m
logging-loki-query-frontend-84f6c9d7b-h2vxs   1/1     Running   0          4m
logging-loki-query-frontend-84f6c9d7b-t7qnc   1/1     Running   0          4m
```

---

## 5. Forwarding Logs With ClusterLogForwarder

The LokiStack stores logs, but nothing sends logs to it yet. In Logging 6 the collector runs under a service account that you create and authorise yourself.

```bash
oc -n openshift-logging create serviceaccount collector
oc adm policy add-cluster-role-to-user logging-collector-logs-writer -z collector -n openshift-logging
oc adm policy add-cluster-role-to-user collect-application-logs -z collector -n openshift-logging
oc adm policy add-cluster-role-to-user collect-infrastructure-logs -z collector -n openshift-logging
```

*The first role lets the collector write to the LokiStack. The other two let it read application and infrastructure logs.*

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
  filters:
    - name: java-stacktraces
      type: detectMultilineException
  pipelines:
    - name: default-logstore
      inputRefs:
        - application
        - infrastructure
      filterRefs:
        - java-stacktraces
      outputRefs:
        - default-lokistack
```

*inputRefs picks the log types, outputRefs the destination. The detectMultilineException filter joins a Java stack trace into one log entry instead of 40 separate lines.*

The operator then starts one collector pod per node, named after the ClusterLogForwarder. Ahana also enabled the console view by creating a `UIPlugin` named `logging` of type `Logging` that points at `logging-loki`. After a browser refresh, **Observe, Logs** appeared in the console.

---

## 6. LogQL You Will Actually Use

Every LogQL query starts with a **stream selector** in curly braces. After that come line filters, parsers and, for numbers, metric functions.

| Question | LogQL |
|---|---|
| All logs of one container | `{kubernetes_namespace_name="exam", kubernetes_container_name="auth-api"}` |
| Lines containing a phrase | `{kubernetes_namespace_name="exam"} \|= "token expired"` |
| Regex match, skip health checks | `{kubernetes_namespace_name="exam"} != "/healthz" \|~ "timeout\|refused"` |
| Parse JSON and filter a field | `{kubernetes_namespace_name="exam"} \| json \| level="error"` |
| Error lines per pod over 5 minutes | `sum by (kubernetes_pod_name) (count_over_time({kubernetes_namespace_name="exam"} \|= "ERROR" [5m]))` |

`|=` keeps lines that contain a string, `!=` drops them, `|~` matches a regular expression and `| json` turns JSON fields into labels you can filter on. Put the most selective line filter first; it is the cheapest step.

For scripts, the gateway route exposes the standard Loki HTTP API under a tenant path. Your OpenShift token decides what you can see.

```bash
TOKEN=$(oc whoami -t)
HOST=$(oc -n openshift-logging get route logging-loki -o jsonpath='{.spec.host}')
curl -sG "https://$HOST/api/logs/v1/application/loki/api/v1/query_range" \
  -H "Authorization: Bearer $TOKEN" \
  --data-urlencode 'query={kubernetes_namespace_name="exam"} |= "token expired"' \
  --data-urlencode 'since=1h' \
  --data-urlencode 'limit=2'
```

A trimmed response looks like this. Each stream lists its labels, then pairs of a nanosecond timestamp and the log line, which OpenShift Logging stores as JSON.

```plaintext
{"status":"success","data":{"resultType":"streams","result":[
 {"stream":{"kubernetes_namespace_name":"exam","kubernetes_pod_name":"auth-api-7d9c6b5f4-x2kqp","kubernetes_host":"ip-10-0-41-17.ap-south-1.compute.internal","log_type":"application"},
  "values":[["1764500412318000000","{\"message\":\"login rejected: token expired\",\"level\":\"warn\"}"],
            ["1764500411904000000","{\"message\":\"login rejected: token expired\",\"level\":\"warn\"}"]]}
]}}
```

---

## 7. Ahana's Results Day, Replayed

In November the same login errors returned on results day, on the new stack. This time Ahana found the cause while students were still logging in.

![Investigation flow in two rows. First row, left to right: Login errors, 9 percent of logins fail. Then Select by labels, the exam namespace and auth-api container. Then Filter the line, highlighted in yellow, for token expired. Second row: Count per pod shows only 3 of 18 pods. Then Root cause, in yellow, one node's clock is 4 minutes fast. Then the black final node, Fix and verify, clock synced and no errors.](../images/openshift-loki-2/1796023514820-46516534.png)

*Labels narrowed a results day of logs to one container in seconds; the count per pod pointed at one node.*

1. **Select:** `{kubernetes_namespace_name="exam", kubernetes_container_name="auth-api"}` limited the search to one container across 18 pods.
2. **Filter:** adding `|= "token expired"` showed thousands of rejected logins in the last 10 minutes.
3. **Count:** `sum by (kubernetes_pod_name) (count_over_time(...[5m]))` showed errors on only 3 pods.
4. **Group by node:** switching to `sum by (kubernetes_host)` showed all 3 pods sat on one worker node.
5. **Confirm:** `oc debug node/ip-10-0-41-17.ap-south-1.compute.internal` then `chroot /host chronyc tracking` showed the clock about 4 minutes ahead, so fresh tokens looked expired.
6. **Fix:** Ahana cordoned the node, drained it, fixed the time sync, and the errors dropped to zero within 2 minutes.

> 💡 **What changed**
> 
> The bug was new but the speed was the point. Each query came back in a few seconds because labels picked the streams first. Total time from alert to fix was 11 minutes, logs were kept 7 days instead of 3, and the monthly bill dropped from about ₹2.1 lakh to about ₹60,000.

---

## 8. Common Myths

**✅ Pros**

- Reality: Loki searches full log text too, it just does it by scanning chunks after labels pick the streams.
- Reality: on OpenShift Logging 6, Loki is the supported in cluster log store; Elasticsearch and Kibana were removed.
- Reality: a few well chosen labels make Loki fast; too many unique labels make it slow.
- Reality: the gateway enforces OpenShift permissions, so a developer sees only logs from their own projects.

**❌ Cons**

- Myth: Loki cannot search inside log lines because it does not index them.
- Myth: Elasticsearch is still the default log store on OpenShift.
- Myth: the more labels you add, the faster Loki gets.
- Myth: anyone who can open Observe, Logs can read every log in the cluster.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Request ID or user ID as a label | Millions of streams, slow queries | Keep them in the line and filter with \|= |
| Forgetting the collector service account roles | Collector pods run but nothing reaches Loki | Grant logs writer and collect roles |
| Wrong key names in the S3 Secret | LokiStack stays degraded | Use bucketnames, endpoint, region and the two keys |
| Using 1x.demo in production | No high availability, data loss on restart | Start at 1x.pico or larger |
| Selecting only log_type="application" | Query scans every namespace | Always add a namespace or container label |

---

## 10. Interview Questions on This Topic

Logging questions are common in OpenShift admin and SRE interviews, especially now that teams are moving off Elasticsearch.

| Question | What a strong answer includes |
|---|---|
| How is Loki different from Elasticsearch? | Indexes labels only, chunks in object storage, cheaper, scans text after label selection |
| How do logs reach Loki on OpenShift? | Vector DaemonSet, ClusterLogForwarder with lokiStack output, service account with roles |
| What are the log tenants? | application, infrastructure and audit, enforced by the gateway |
| What is high cardinality and why does it hurt? | Too many unique label values create too many streams and slow queries |
| How do you set retention? | limits.global.retention.days in LokiStack, per tenant overrides, compactor deletes |

#### A weak answer and a strong one

> Loki is like Elasticsearch but from Grafana, and we use it to see logs.

> Loki indexes only labels like namespace and pod and keeps the lines as compressed chunks in S3, so it is far cheaper than Elasticsearch. On OpenShift we run a LokiStack through the Loki Operator, and Vector forwards application and infrastructure logs through a ClusterLogForwarder. On results day I narrowed login errors by namespace and container, counted them by node with count_over_time, and found a clock drift on one worker in about 11 minutes.

The strong answer explains the storage model, names the OpenShift objects and shows a real LogQL investigation the interviewer can explore.

---

## 11. Try This Today

You can try Loki for free on a laptop in about an hour.

- **Get a cluster:** install Red Hat OpenShift Local with a free Red Hat developer account and give it at least 6 CPUs and 20 GB of memory before `crc start`.
- **Object storage:** deploy a small MinIO in a `minio` project and create a bucket, then point the Secret's endpoint at the MinIO Service.
- **Install:** from OperatorHub install the Loki Operator, Red Hat OpenShift Logging and the Cluster Observability Operator.
- **Create:** a LokiStack with `size: 1x.demo`, the collector service account and roles, a ClusterLogForwarder and the Logging UIPlugin.
- **Query:** deploy any app that logs, then in Observe, Logs try a stream selector, add `|= "error"`, and finally a `count_over_time` query grouped by pod.

---

## 12. Key Takeaways

- Loki indexes only labels and keeps log lines as compressed chunks in object storage.
- On OpenShift, the Loki Operator runs a LokiStack and the Logging Operator runs Vector collectors.
- ClusterLogForwarder in observability.openshift.io/v1 decides which logs go where, using a service account you authorise.
- LogQL starts with a label selector, then line filters, parsers and metric functions like count_over_time.
- Low cardinality labels and sensible retention keep Loki fast and cheap.
- Next up is **Alertmanager**, which shows how OpenShift groups, silences and routes alerts to the right people.
