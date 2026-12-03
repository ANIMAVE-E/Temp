# Log storage

*OpenShift › Logging*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-log-storage

Aryan ran the OpenShift platform for a health insurance company in Hyderabad. Claims, policy and payment apps ran on 22 worker nodes and produced about 140 GB of raw logs a day. Logging had been set up in a hurry a year earlier: a LokiStack of size `1x.demo`, backed by a single MinIO pod on a 200 GB volume. It worked fine in testing.

Then on a Monday the security team walked in with a question. A namespace called `claims-uat` had been deleted 40 days earlier, and they wanted to know who did it. Aryan opened the log search and found that the oldest log in the system was from Friday. The MinIO volume had filled up three days earlier, ingesters had been failing to flush, and old data had been cleared by hand to keep things running. Audit logs had never been stored at all. Nobody could answer the question, and the security head wrote it up as a finding.

![Map of this topic. A black header node, Log storage, points to six parts. Where logs can live: LokiStack or external stores. Retention: per tenant and per stream. How LokiStack stores: labels, chunks and buckets. Sizing the bucket: from GB per day to rupees. Size and setup: the secret and the LokiStack YAML. Interview questions: what they really ask.](../images/openshift-log-storage/1796023325042-415692396.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Log Storage Means on OpenShift

> 💡 **In one line**
> 
> Log storage is the system that keeps collected logs safely for a set number of days, indexes them so you can search them quickly, and deletes them when their retention runs out, all without depending on the nodes or pods that produced them.

In OpenShift Logging 6 the only log store that runs inside the cluster is **LokiStack**, managed by the Loki Operator. The Elasticsearch and Kibana store from Logging 5 is gone. You can also skip in cluster storage completely and forward logs to a store outside the cluster.

| Store | Where it runs | Good for | Watch out for |
|---|---|---|---|
| LokiStack | In the cluster, data in object storage | Day to day search from the OpenShift console | Needs a bucket and the right size |
| Splunk | Outside, usually run by a security team | Long retention, SIEM and compliance | Licence cost grows with GB per day |
| Elasticsearch or OpenSearch | Outside | Full text search over everything | Large disks and cluster care |
| Amazon CloudWatch Logs | AWS managed | Clusters on AWS, such as ROSA | Cost per GB ingested and stored |
| Kafka | Outside | A buffer that feeds other systems | Not a search store by itself |

Many teams use both: LokiStack for a few weeks of fast search by engineers, and an external system for long retention that auditors care about.

---

## 2. How LokiStack Stores Logs

Loki works differently from a classic search engine. It indexes only a small set of **labels** on each log stream, such as `log_type`, `kubernetes_namespace_name`, `kubernetes_pod_name` and `kubernetes_container_name`. The log text itself is compressed into **chunks** and stored in object storage. A search first uses labels to find the right chunks, then scans the text inside them. This keeps the index small and storage cheap.

![LokiStack write and read path from top to bottom. The collector sends log lines to the gateway, which checks the tenant and RBAC. The gateway passes them to the distributor, which validates and spreads streams. The distributor sends them to the ingester, highlighted yellow, which builds chunks and keeps a write ahead log on a PVC. The ingester writes to object storage, shown in black, which holds compressed chunks and the TSDB index. Separately, the query frontend and querier read from object storage for old data and from the ingester for recent data.](../images/openshift-log-storage/1796023325847-152747399.png)

*Writes flow down to the bucket; queries read recent data from ingesters and older data from the bucket.*

- **Gateway:** the front door. In `openshift-logging` tenant mode it splits data into three tenants, `application`, `infrastructure` and `audit`, and checks OpenShift RBAC on every query.
- **Ingester:** holds recent data in memory, protects it with a write ahead log (WAL) on a persistent volume, and flushes finished chunks to the bucket.
- **Object storage:** the real home of your logs. Amazon S3, Azure Blob Storage, Google Cloud Storage, OpenShift Data Foundation and other S3 compatible stores are supported.
- **Compactor:** merges index files and applies retention by deleting old chunks.

> **Note**
> 
> Because the bucket holds the data, pods can be restarted or moved without losing logs. The PVCs only hold the WAL and caches, so they stay small. That is why a LokiStack on a single local volume, like Aryan's, is a demo, not a store.

---

## 3. Picking a Size

You do not size each Loki component by hand. You pick a `size` and the operator sets replicas and resources. The rough daily ingestion each size is designed for comes from the Red Hat documentation; check it for your exact version.

| Size | Designed for | Use it for |
|---|---|---|
| 1x.demo | Tiny loads, no replication | Labs only, never production |
| 1x.pico | About 50 GB a day | Small production clusters |
| 1x.extra-small | About 100 GB a day | Small to medium clusters |
| 1x.small | About 500 GB a day | Most medium clusters |
| 1x.medium | About 2 TB a day | Large, busy clusters |

Aryan's cluster made 140 GB of raw logs a day, with peaks during month end claim runs. That rules out `1x.extra-small` and points to `1x.small`, which leaves room to grow.

---

## 4. Setting Up Object Storage and the LokiStack

#### Step 1: a secret for the bucket

Create the bucket first, for example `acme-ocp-logs` in the Mumbai region, with default encryption on and public access blocked. Then give Loki its details in a secret. On AWS clusters that use short lived credentials (STS), the secret can carry a role ARN instead of static keys.

```bash
oc -n openshift-logging create secret generic logging-loki-s3 \
  --from-literal=bucketnames="acme-ocp-logs" \
  --from-literal=endpoint="https://s3.ap-south-1.amazonaws.com" \
  --from-literal=region="ap-south-1" \
  --from-literal=access_key_id="${AWS_ACCESS_KEY_ID}" \
  --from-literal=access_key_secret="${AWS_SECRET_ACCESS_KEY}"
```

*The key names (bucketnames, endpoint, region, access_key_id, access_key_secret) are what the Loki Operator expects for type s3.*

#### Step 2: the LokiStack resource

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
        effectiveDate: "2026-11-01"
    secret:
      name: logging-loki-s3
      type: s3
  storageClassName: gp3-csi
  tenants:
    mode: openshift-logging
  managementState: Managed
```

*lokistack.yaml*

- **schemas:** `v13` uses the TSDB index. The `effectiveDate` says from which day this schema applies; on a new install a past date is fine.
- **secret.type:** `s3`, `azure`, `gcs` or `swift`, matching the keys in the secret.
- **storageClassName:** a block storage class for the WAL and cache volumes, such as `gp3-csi` on AWS.
- **tenants.mode:** `openshift-logging` creates the three tenants and wires access to OpenShift RBAC.

```bash
oc apply -f lokistack.yaml
oc get pods -n openshift-logging | grep -E 'NAME|logging-loki'
```

*After a few minutes every component should be running. Output from a 1x.small stack; your pod name suffixes will differ.*

```plaintext
lokistack.loki.grafana.com/logging-loki created
NAME                                          READY   STATUS    RESTARTS   AGE
logging-loki-compactor-0                      1/1     Running   0          6m
logging-loki-distributor-6b9f8c7d5-4kq2x      1/1     Running   0          6m
logging-loki-distributor-6b9f8c7d5-p7m9z      1/1     Running   0          6m
logging-loki-gateway-7c8d9f6b4-hx2lm          2/2     Running   0          6m
logging-loki-gateway-7c8d9f6b4-r5tqw          2/2     Running   0          6m
logging-loki-index-gateway-0                  1/1     Running   0          6m
logging-loki-index-gateway-1                  1/1     Running   0          5m
logging-loki-ingester-0                       1/1     Running   0          6m
logging-loki-ingester-1                       1/1     Running   0          4m
logging-loki-querier-5f7c6d8b9-8wq4n          1/1     Running   0          6m
logging-loki-querier-5f7c6d8b9-z2r6k          1/1     Running   0          6m
logging-loki-query-frontend-7d6b5c4f8-m3n8p   1/1     Running   0          6m
logging-loki-query-frontend-7d6b5c4f8-t9v2s   1/1     Running   0          6m
```

The ClusterLogForwarder from the previous topic then points its `lokiStack` output at `logging-loki`. To store audit logs, its pipeline must also list the `audit` input.

---

## 5. Retention: How Long Logs Stay

Retention is set inside the LokiStack under `spec.limits`. You can set a global default, a value per tenant, and rules for specific streams picked by a LogQL label selector.

```yaml
spec:
  limits:
    global:
      retention:
        days: 7
    tenants:
      application:
        retention:
          days: 14
          streams:
            - days: 30
              priority: 1
              selector: '{kubernetes_namespace_name=~"claims.*"}'
      audit:
        retention:
          days: 30
```

*Infrastructure keeps the global 7 days, application keeps 14, claims namespaces keep 30, and audit keeps 30.*

![How retention works, in two rows. First row: logs arrive tagged with a tenant, the ingester flushes chunks to the bucket, and the compactor, highlighted yellow, scans the index regularly. Second row: the compactor marks old chunks that are past their retention days, highlighted yellow, then deletes them so the bucket stays bounded, shown in black.](../images/openshift-log-storage/1796023326630-657017218.png)

*Retention is done by the compactor, not by the bucket.*

When rules overlap, the stream rule with the higher priority wins, then the tenant value, then the global value. Keep the number of stream rules small; each one is another thing to explain during an audit.

> **Note**
> 
> Let Loki delete data. Do not add an S3 lifecycle rule that expires objects sooner than your longest retention, because the bucket would remove chunks that the index still points to, and queries for those days would fail.

---

## 6. How Much Storage You Need

Loki compresses chunks, and plain text logs often shrink several times over. The real ratio depends on your logs, so measure it after a week. Aryan assumed about 5 times and planned like this.

| Tenant | Raw per day | Stored per day at 5x | Retention | Bucket size |
|---|---|---|---|---|
| application | 100 GB | 20 GB | 14 days (30 for claims) | About 350 GB |
| infrastructure | 35 GB | 7 GB | 7 days | About 50 GB |
| audit | 5 GB | 1 GB | 30 days | About 30 GB |
| Total | 140 GB | 28 GB |  | About 430 GB |

At a little over ₹2 per GB per month for S3 Standard in Mumbai, 430 GB costs roughly ₹1,000 a month before request charges. The old MinIO volume was cheaper on paper and cost the company an audit finding.

```bash
aws s3 ls s3://acme-ocp-logs --recursive --summarize --human-readable | tail -2
```

*Check the real bucket size after a week and compare it with the plan.*

```plaintext
Total Objects: 48213
   Total Size: 162.4 GiB
```

---

## 7. Aryan's Storage, Rebuilt

1. **Bucket:** created `acme-ocp-logs` in ap-south-1 with encryption on and public access blocked.
2. **Secret:** created `logging-loki-s3` in `openshift-logging`.
3. **LokiStack:** replaced `1x.demo` with `1x.small` on S3, then checked that every pod was running and the `Ready` condition was True.
4. **Retention:** 7 days for infrastructure, 14 for applications, 30 for claims and for audit.
5. **Audit in the pipeline:** added the `audit` input and the `collect-audit-logs` role, so audit events now reach LokiStack.
6. **Long term copy:** a second pipeline forwards audit logs to the company Splunk, which the security team keeps for one year.

```bash
oc get lokistack logging-loki -n openshift-logging -o jsonpath='{.status.conditions[?(@.type=="Ready")].status}{"\n"}'
```

```plaintext
True
```

> 💡 **What changed**
> 
> Two months later the security team asked a similar question about a deleted secret. Aryan filtered the audit tenant by verb delete and resource secrets and had the user name and time in four minutes. The data was in a bucket built to hold it, kept for as long as the company actually needed.

---

## 8. Common Myths

**✅ Pros**

- Reality: LokiStack keeps logs in object storage; PVCs only hold the WAL and caches.
- Reality: audit logs are stored only if a pipeline sends them.
- Reality: Loki indexes labels, not full text, which keeps storage cheap.
- Reality: 1x.demo has no replication and is for labs only.

**❌ Cons**

- Myth: LokiStack stores logs on its persistent volumes.
- Myth: once LokiStack is installed, audit logs are kept automatically.
- Myth: Loki indexes every word like Elasticsearch.
- Myth: 1x.demo is fine for a small production cluster.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running 1x.demo in production | One failure loses recent data | Pick a size from real GB per day |
| Bucket lifecycle shorter than retention | Chunks vanish while the index still points to them | Let the compactor delete data |
| No retention settings | The bucket grows every month | Set global, tenant and stream retention |
| Putting high cardinality values in labels | Millions of tiny streams slow everything | Keep request IDs in the log text |
| Treating LokiStack as the only archive | Long compliance windows become expensive | Forward audit to a long term store too |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is the log store in OpenShift Logging 6? | LokiStack via the Loki Operator; Elasticsearch is no longer the in cluster store |
| Where does Loki keep data? | Chunks and TSDB index in object storage; WAL on PVCs |
| How do you set retention? | spec.limits global, per tenant and per stream with priority |
| What are the tenants? | application, infrastructure, audit, with RBAC through the gateway |
| How do you size it? | Measure GB per day, pick a size, plan bucket size from compression and retention |

#### A weak answer and a strong one

> Logs are stored in Loki and you can see them in the console.

> Logging 6 stores logs in a LokiStack. Loki indexes a few labels like namespace and pod and puts compressed chunks in object storage such as S3, while ingesters keep a WAL on PVCs. I size it from daily ingestion, set retention per tenant, for example 7 days for infrastructure and 30 for audit, and forward audit to Splunk for long retention. I once moved a 1x.demo stack to 1x.small on S3 after it ran out of disk.

The strong answer shows how the data is laid out, how long it stays and why, and a real migration the candidate did.

---

## 11. Try This Today

You can practise Loki storage concepts for free on your laptop in about 30 minutes.

- **Run Loki locally:** start Grafana Loki and Grafana with the official Docker Compose example from the Loki documentation.
- **Send logs:** push a few hundred lines with different labels, for example a namespace label for two fake apps.
- **Query by label:** in Grafana Explore run `{namespace="claims"} |= "timeout"` and notice that labels pick the stream and the text filter scans inside it.
- **Plan a bucket:** take your team's real daily log volume, assume 5 times compression and work out the bucket size for 7, 14 and 30 days.

---

## 12. Key Takeaways

- LokiStack is the in cluster log store in Logging 6, and it keeps data in object storage.
- Loki indexes labels and stores compressed text chunks, which keeps storage cheap.
- Pick a size from real GB per day; 1x.demo is for labs only.
- Set retention globally, per tenant and per stream, and let the compactor delete data.
- Store audit logs on purpose and keep a long term copy where compliance needs it.
- Next up is **Log filtering**, which shows how to drop noisy logs and unneeded fields before they cost you storage.
