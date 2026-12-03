# Loki

*OpenShift › Logging*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-loki

Kriti was an SRE at a health insurance platform in Hyderabad that processed about 60,000 claims a day. Its OpenShift cluster still ran the old Logging 5.x stack: Fluentd on every node and a three pod Elasticsearch cluster inside OpenShift, each pod with 16 GiB of memory and a 600 GB disk. The cluster wrote about 140 GB of logs a day, and the Elasticsearch nodes and disks alone cost close to ₹1.9 lakh a month.

One Monday morning the claims API started timing out. Kriti opened Kibana to find out why and saw nothing after 9:02 AM. The Elasticsearch disks had crossed the 95% flood stage watermark over the weekend, so Elasticsearch had made the indices read only and every new log line was being rejected. For 3 hours and 20 minutes, in the middle of a live incident, the team had no logs at all. On top of that, Logging 5.x was reaching end of life, and Logging 6 no longer ships Elasticsearch.

The replacement Red Hat points you to is **Loki**, run on OpenShift as a **LokiStack**. Kriti had two weeks to understand it and move the cluster over.

![Map of this topic. A black header node reads Loki and points to six parts. What Loki is: labels are indexed, the text is not. Inside a LokiStack: the write path and the read path. Deploying on OpenShift: the S3 secret, the LokiStack and the forwarder. Labels and LogQL: how you search. Retention and sizing: days, tenants and size. Interview questions: what they really ask.](../images/openshift-loki/1796023318043-675982630.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Loki Is

> 💡 **In one line**
> 
> Loki is an open source log store from Grafana Labs that indexes only a small set of labels for each log stream and keeps the log text itself as compressed chunks in object storage, which makes it far cheaper to run than a full text search engine.

A **stream** in Loki is every log line that shares the same set of labels, for example all lines from the `claims-api` container in the `claims` namespace. Loki keeps a small index that maps labels to streams and time ranges. When you search, it first narrows down to the right streams using labels, then scans the compressed text in those chunks, a bit like running `grep` on the right files instead of on the whole disk.

On OpenShift, the **Loki Operator** runs Loki for you as a `LokiStack` custom resource, and the Red Hat OpenShift Logging Operator configures the Vector collectors to send logs into it. Together they are the default log store of OpenShift Logging 6.

---

## 2. How Loki Differs From Elasticsearch

|  | Elasticsearch (old store) | Loki (LokiStack) |
|---|---|---|
| What gets indexed | Every word of every field | Only stream labels such as namespace and pod |
| Where data lives | Block storage disks on each data node | Object storage: S3, Azure Blob, GCS, Swift or ODF |
| Disk full behaviour | Indices become read only at the flood stage watermark | Chunks go to a bucket that has no practical size limit |
| Search style | Fast full text search with Lucene queries | Pick streams by label, then filter text with LogQL |
| Status in OpenShift Logging 6 | No longer shipped as the managed store | The default managed store |

The trade off is honest: a free text search across all namespaces for 30 days is slower in Loki than in Elasticsearch. But most real searches start with "this namespace, this app, this hour", and for those Loki is quick and much cheaper.

---

## 3. Inside a LokiStack

A LokiStack is several small services, each scaled on its own. The write path looks like this.

![LokiStack write path from top to bottom. Vector collectors, one per node, send logs to the gateway, which checks the token and the tenant. The distributor validates the logs and spreads streams across ingesters. The ingester, highlighted in yellow, builds compressed chunks. Object storage, shown in black, is an S3 bucket that holds the chunks.](../images/openshift-loki/1796023318783-846940628.png)

*Logs pass through the gateway and distributor, and ingesters write compressed chunks to the bucket.*

- **Gateway:** the front door. It checks the bearer token and sorts every request into one of three tenants: `application`, `infrastructure` or `audit`.
- **Distributor:** validates incoming lines and hashes each stream to the right ingesters.
- **Ingester:** keeps recent lines in memory, compresses them into chunks and flushes them to object storage. It also has a write ahead log on a persistent volume so a restart does not lose data.
- **Querier and query frontend:** the frontend splits a big query into smaller time ranges, and queriers run them in parallel.
- **Index gateway and compactor:** the index gateway serves the label index, and the compactor merges index files and deletes data past its retention.

On Kriti's new cluster, with the stack sized `1x.small`, the pods looked like this. Your names and counts will differ by size.

```bash
oc get pods -n openshift-logging | grep logging-loki
```

*List the LokiStack pods. The gateway shows 2/2 because it runs with a policy sidecar.*

```plaintext
logging-loki-compactor-0                      1/1     Running   0          2d
logging-loki-distributor-6f9c7d8b5c-2xkqp     1/1     Running   0          2d
logging-loki-distributor-6f9c7d8b5c-h7v4n     1/1     Running   0          2d
logging-loki-gateway-7c5d9f6b8-4mzrt          2/2     Running   0          2d
logging-loki-gateway-7c5d9f6b8-tq9lw          2/2     Running   0          2d
logging-loki-index-gateway-0                  1/1     Running   0          2d
logging-loki-index-gateway-1                  1/1     Running   0          2d
logging-loki-ingester-0                       1/1     Running   0          2d
logging-loki-ingester-1                       1/1     Running   0          2d
logging-loki-querier-5b8f7c6d9-8kd2s          1/1     Running   0          2d
logging-loki-querier-5b8f7c6d9-x5wq7          1/1     Running   0          2d
logging-loki-query-frontend-84d6b7f9c-9pmzl   1/1     Running   0          2d
logging-loki-query-frontend-84d6b7f9c-rk3jv   1/1     Running   0          2d
```

---

## 4. Deploying LokiStack on OpenShift

Kriti installed the Loki Operator into `openshift-operators-redhat` and the Red Hat OpenShift Logging Operator into `openshift-logging` from OperatorHub. Then came three pieces: a bucket secret, the LokiStack itself, and a forwarder that sends logs to it. The commands below assume an empty S3 bucket in ap-south-1 and keys exported in the shell.

```bash
#!/usr/bin/env bash
set -euo pipefail
ns=openshift-logging
oc create secret generic logging-loki-s3 -n "$ns" \
  --from-literal=bucketnames=claims-ocp-logs \
  --from-literal=endpoint=https://s3.ap-south-1.amazonaws.com \
  --from-literal=region=ap-south-1 \
  --from-literal=access_key_id="$LOKI_S3_KEY_ID" \
  --from-literal=access_key_secret="$LOKI_S3_KEY_SECRET"
oc create serviceaccount logging-collector -n "$ns"
for role in logging-collector-logs-writer collect-application-logs collect-infrastructure-logs collect-audit-logs; do
  oc adm policy add-cluster-role-to-user "$role" -z logging-collector -n "$ns"
done
```

*setup.sh: the object storage secret, then a collector service account allowed to read all three log types and write to LokiStack.*

> **Note**
> 
> On AWS clusters that use short lived credentials (STS), the Loki Operator can use an IAM role instead of static keys. Prefer that when your cluster supports it, so no long lived key sits in a Secret.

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
        effectiveDate: "2026-11-01"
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
      audit:
        retention:
          days: 90
```

*lokistack.yaml: size, schema, bucket secret, a storage class for the ingester and index volumes, the openshift-logging tenant mode and retention.*

- **size:** a preset for replicas and resources. It is the single most important choice, covered in section 6.
- **storage.schemas:** the storage format and the date it starts. Use `v13` for new stacks and never edit an old entry; you only add new ones with a future date.
- **storageClassName:** block storage for ingester write ahead logs and index caches. `gp3-csi` is the usual default on AWS.
- **tenants.mode: openshift-logging:** turns on the three tenants and OpenShift RBAC at the gateway.

```yaml
apiVersion: observability.openshift.io/v1
kind: ClusterLogForwarder
metadata:
  name: collector
  namespace: openshift-logging
spec:
  serviceAccount:
    name: logging-collector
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
        - audit
      outputRefs:
        - default-lokistack
```

*The forwarder sends all three log types to the LokiStack, using the service account token and the cluster's service CA.*

```bash
oc get lokistack logging-loki -n openshift-logging -o jsonpath='{.status.conditions[?(@.type=="Ready")].status}{"\n"}'
```

*Check that the operator reports the stack as ready.*

```plaintext
True
```

---

## 5. Labels, Streams and LogQL

OpenShift Logging sets the stream labels for you. The ones you will use every day are `log_type`, `kubernetes_namespace_name`, `kubernetes_pod_name`, `kubernetes_container_name` and `kubernetes_host`. Everything else, such as the message, level and trace id, stays inside the JSON log line.

![LokiStack read path in two rows. Top row: you run a LogQL query from the console or logcli. The gateway, highlighted in yellow, applies RBAC per namespace. The query frontend splits the query by time. Bottom row: queriers, highlighted in yellow, pick streams by label. They read ingesters for recent data and S3 for older chunks. Matching lines, shown in black, come back in seconds.](../images/openshift-loki/1796023319715-941763462.png)

*Labels decide which chunks are read at all. The text filter runs only on those.*

A LogQL query always starts with a label selector in braces, then adds filters. These run in the console under Observe, Logs (provided by the logging UI plugin of the Cluster Observability Operator) or with `logcli`.

```plaintext
{kubernetes_namespace_name="claims"} |= "timeout"

{kubernetes_namespace_name="claims", kubernetes_container_name="claims-api"} | json | level="error"

sum by (kubernetes_pod_name) (count_over_time({kubernetes_namespace_name="claims"} |= "timeout" [5m]))
```

*Three LogQL queries: a text filter, a JSON parse with a field filter, and a metric query that counts timeouts per pod over 5 minutes.*

From a laptop, `logcli` talks to the gateway route with your own OpenShift token, so it only returns what your RBAC allows.

```bash
#!/usr/bin/env bash
set -euo pipefail
token=$(oc whoami -t)
route=$(oc get route logging-loki -n openshift-logging -o jsonpath='{.spec.host}')
logcli --bearer-token="$token" --addr="https://$route/api/logs/v1/application" \
  query --since=1h --limit=3 '{kubernetes_namespace_name="claims"} |= "timeout"'
```

*Query the application tenant through the LokiStack gateway route.*

```plaintext
Common labels: {kubernetes_namespace_name="claims", log_type="application"}
2026-11-27T10:15:32+05:30 {kubernetes_pod_name="claims-api-6d8f9c7b4-k2x7p"} {"level":"error","message":"upstream timeout after 30000ms calling policy-service"}
2026-11-27T10:15:29+05:30 {kubernetes_pod_name="claims-api-6d8f9c7b4-q8w2n"} {"level":"error","message":"upstream timeout after 30000ms calling policy-service"}
2026-11-27T10:15:11+05:30 {kubernetes_pod_name="claims-api-6d8f9c7b4-k2x7p"} {"level":"warn","message":"retrying policy-service, attempt 2 of 3"}
```

> 💡 **Cardinality is the cost**
> 
> Each unique combination of labels is a separate stream. Labels like namespace and container are fine. Putting a user id, order id or request id into a label creates millions of tiny streams and slows the whole stack down. Keep those values in the log line and filter them with LogQL instead.

---

## 6. Retention and Sizing

Retention in the LokiStack is set in days, globally and per tenant, and the compactor deletes older chunks from the bucket. Kriti kept application and infrastructure logs for 7 days and audit logs for 90 days, as the compliance team required. For long term archives, set an S3 lifecycle rule or forward a copy elsewhere; do not keep a year of chatty application logs in Loki.

| Size | Rough daily volume it is built for | When to use it |
|---|---|---|
| 1x.demo | Tiny, no high availability | Labs and demos only, never production |
| 1x.pico | Up to about 50 GB a day | Small production clusters |
| 1x.extra-small | Up to about 100 GB a day | Modest production clusters |
| 1x.small | Up to about 500 GB a day | Busy clusters like Kriti's at 140 GB and growing |
| 1x.medium | Up to about 2 TB a day | Very large or shared clusters |

Each size also comes with a fixed CPU and memory request across the components, and larger sizes need noticeably more. Check the sizing table in the Red Hat documentation for your Loki Operator version before you pick, and leave room for growth.

---

## 7. Kriti's Migration, Replayed Properly

1. **Measure:** pulled the daily ingest from the old stack, about 140 GB, and picked `1x.small` with room to grow.
2. **Prepare storage:** created a private S3 bucket in ap-south-1 with encryption on and the `logging-loki-s3` secret.
3. **Run side by side:** created the LokiStack and a forwarder pipeline to it while the old store still ran, and compared a day of results.
4. **Set retention:** 7 days globally and 90 days for the audit tenant.
5. **Grant access:** developers kept seeing only their own namespaces through the gateway, and the SRE group got the `cluster-logging-infrastructure-view` and `cluster-logging-audit-view` cluster roles.
6. **Switch off the old stack:** removed Elasticsearch, Kibana and Fluentd once the team was happy with the Observe, Logs page.

A month later the claims API had another slow morning. Kriti ran the timeout query above, saw `policy-service` in every error within 40 seconds, and the fix went out in 25 minutes. There was no disk watermark to worry about, because the chunks lived in a bucket. The monthly bill for the log store came down by about ₹70,000, mostly from dropping the large Elasticsearch disks.

---

## 8. Common Myths

**✅ Pros**

- Reality: Loki indexes labels, so a good label selector makes searches fast and cheap.
- Reality: Loki still needs persistent volumes for write ahead logs and caches, just not for all the data.
- Reality: tenants and the gateway enforce OpenShift RBAC, so developers see only their namespaces.
- Reality: the size preset matters; 1x.demo has no high availability and is not for production.

**❌ Cons**

- Myth: Loki cannot search log text at all.
- Myth: with object storage, a LokiStack needs no block storage.
- Myth: everyone who can open the console can read every log.
- Myth: start with 1x.demo in production and scale later.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Adding request ids or user ids as labels | Millions of streams, slow queries, ingester memory blows up | Keep high cardinality values in the log line |
| Queries with only log_type as the selector | Loki scans every stream of that tenant | Always add a namespace or container label |
| Editing an existing schema entry | Old data can become unreadable | Add a new schema with a future effectiveDate |
| Using 1x.demo in production | No replication, one pod failure loses access | Pick 1x.pico or larger from real volume |
| Keeping a year of app logs in Loki | Slow long range queries and a big bucket | Short retention plus an archive elsewhere |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How is Loki different from Elasticsearch? | Label index only, chunks in object storage, cheaper, slower free text search |
| What is a stream and why does cardinality matter? | Unique label set, too many labels mean too many tiny streams |
| Name the main LokiStack components. | Gateway, distributor, ingester, querier, query frontend, index gateway, compactor |
| How is access controlled on OpenShift? | Three tenants, gateway checks tokens and RBAC per namespace |
| How do you size and retain logs? | Size preset from daily volume, retention days global and per tenant |

#### A weak answer and a strong one

> Loki is like Elasticsearch but from Grafana. It stores logs and you search them in Grafana.

> Loki indexes only labels like namespace and pod, and stores the log text as compressed chunks in object storage. On OpenShift it runs as a LokiStack with a gateway that maps logs into application, infrastructure and audit tenants and enforces RBAC. We moved off Elasticsearch after its disks hit the flood stage watermark; LokiStack 1x.small on S3 with 7 day and 90 day retention fixed that and cut cost.

The strong answer explains the design choice, shows OpenShift specific knowledge such as tenants, and ends with a real migration the candidate can be questioned on.

---

## 11. Try This Today

You can learn LogQL for free on a laptop in about 30 minutes.

- **Run Loki locally:** follow the Grafana Loki getting started guide, which uses Docker Compose to run Loki, Grafana and a sample log generator.
- **Explore labels:** in Grafana, open Explore, pick the Loki data source and list the available labels and values.
- **Write queries:** a label selector, then `|=` for text, then `| json` with a field filter, then a `count_over_time` metric query.
- **On OpenShift:** with OpenShift Local and enough memory, install the Loki Operator, create a `1x.demo` LokiStack backed by a local MinIO bucket, and read the pods it creates. Demo size is fine for a lab.

---

## 12. Key Takeaways

- Loki indexes only labels and keeps compressed log text in object storage, so it is much cheaper than a full text index.
- On OpenShift, the Loki Operator runs it as a LokiStack, and the gateway enforces tenants and RBAC.
- Good label selectors make queries fast; high cardinality labels make the whole stack slow.
- Pick the size preset from real daily volume and set retention per tenant.
- Logging 6 no longer ships Elasticsearch, so LokiStack is the default in cluster store.
- Next up is **Log forwarding**, which shows how to send the same logs to Splunk, CloudWatch, Kafka or syslog outside the cluster.
