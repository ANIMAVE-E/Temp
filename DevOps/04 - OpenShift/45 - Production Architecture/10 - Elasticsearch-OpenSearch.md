# Elasticsearch/OpenSearch

*OpenShift › Production Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-elasticsearch-opensearch

Laksh was a platform engineer at a travel booking company in Gurugram with about 140 microservices on OpenShift. The developers loved their Kibana dashboards, so when the team moved to OpenShift, Laksh kept Elasticsearch for logs and ran it as one big pod with a 500 GiB volume. About 45 GB of logs arrived every day, and nothing ever deleted old ones.

On day eleven, at 2:20 AM, the disk crossed 95%. Elasticsearch marked every index read only, the log collector started getting rejections, and after its buffer filled it began dropping logs. The next morning the payments team needed logs for a failed refund batch of 1,800 bookings, and four hours of logs simply did not exist. The cluster health had also been yellow for weeks, because a single node has nowhere to put replica shards. Nobody had noticed.

![Map of this topic. A black header node, Elasticsearch/OpenSearch, points to six parts. Shards and replicas: how data is spread. Disk watermarks: the read only trap. Preparing nodes: max_map_count with Tuned. Forwarding logs: the ClusterLogForwarder output. Deploying with ECK: one Elasticsearch resource. Interview questions: what they really ask.](../images/openshift-elasticsearch-opensearch/1796023011806-437345372.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Running Elasticsearch or OpenSearch on OpenShift Means

> 💡 **In one line**
> 
> Running Elasticsearch or OpenSearch on OpenShift means operating a distributed search engine as stateful pods, where shards, replicas, JVM memory, kernel settings and disk space all need planning, usually through an operator.

Both engines store JSON documents in **indices** and answer full text searches and aggregations in milliseconds. Teams use them for product search, log analytics and security events.

They share a history. Elastic changed the Elasticsearch licence in 2021, and AWS forked version 7.10.2 as **OpenSearch** under Apache 2.0. OpenSearch is now governed by the OpenSearch Software Foundation under the Linux Foundation, and Elasticsearch added AGPL as a licence option in 2024. The APIs started identical and have drifted since, so pick one and test clients against it.

> **Note**
> 
> OpenShift Logging 6 no longer ships an Elasticsearch log store. Its default store is Loki. Elasticsearch or OpenSearch on OpenShift today is something you run yourself, for search features or because your team prefers Kibana or OpenSearch Dashboards, and the cluster's log collector can still forward logs to it.

---

## 2. Shards, Replicas and Nodes

An index is split into **primary shards**. Each primary can have **replica shards**, full copies kept on other nodes. The cluster never puts a primary and its own replica on the same node, which is why Laksh's single node cluster stayed yellow: the replicas had nowhere to go.

![Shard layout across three nodes. A black app-logs index node with 3 primaries and 1 replica each points to three white nodes. The node in zone a holds primary 0 and replica 2. The node in zone b holds primary 1 and replica 0. The node in zone c holds primary 2 and replica 1. All three point to a yellow box: lose any one node and every shard still has a copy.](../images/openshift-elasticsearch-opensearch/1796023012441-544825279.png)

*Spread primaries and replicas across zones and one failure costs nothing but some rebalancing.*

| Health | What it means | Typical cause |
|---|---|---|
| green | All primary and replica shards are assigned | Healthy cluster |
| yellow | All primaries assigned, some replicas not | Too few nodes, or a node just left |
| red | At least one primary is unassigned | Lost node with no replica, or a corrupted shard |

---

## 3. Which Engine, and Where to Run It

| Option | How it runs | Good for |
|---|---|---|
| Elasticsearch with ECK | Elastic Cloud on Kubernetes operator from OperatorHub, Elasticsearch and Kibana resources | Teams on the Elastic stack and Kibana |
| OpenSearch with its operator | OpenSearch Kubernetes Operator, an OpenSearchCluster resource | Apache 2.0 licence, OpenSearch Dashboards |
| Managed service | Elastic Cloud or Amazon OpenSearch Service outside the cluster | Teams that do not want to run JVM clusters |
| Loki through OpenShift Logging | LokiStack resource with object storage | Cluster logs only, lower cost, no full text index |

Laksh kept Elasticsearch with ECK, because the dashboards mattered to the developers and the platform team already knew Kibana. The same lessons apply almost word for word to OpenSearch.

---

## 4. Preparing Nodes: vm.max_map_count

Elasticsearch and OpenSearch memory map their index files and need the kernel setting `vm.max_map_count` to be at least 262144. Pods under `restricted-v2` cannot change kernel settings. On OpenShift you set it on the nodes with the **Node Tuning Operator** instead of a privileged init container.

```yaml
apiVersion: tuned.openshift.io/v1
kind: Tuned
metadata:
  name: search-nodes
  namespace: openshift-cluster-node-tuning-operator
spec:
  profile:
    - name: search-nodes
      data: |
        [main]
        summary=Raise vm.max_map_count for search nodes
        include=openshift-node
        [sysctl]
        vm.max_map_count=262144
  recommend:
    - match:
        - label: workload
          value: search
      priority: 20
      profile: search-nodes
```

*Any node labelled workload=search gets the higher limit. Priority 20 wins over the default profiles.*

```bash
oc label node ip-10-0-41-17.ap-south-1.compute.internal workload=search
oc debug node/ip-10-0-41-17.ap-south-1.compute.internal -- chroot /host sysctl vm.max_map_count
```

```plaintext
vm.max_map_count = 262144
```

If you cannot change nodes at all, both engines accept `node.store.allow_mmap: false`. It works, but search performance usually drops, so treat it as a fallback for small clusters.

---

## 5. Deploying with ECK

After installing the Elasticsearch (ECK) operator from OperatorHub, one resource describes the whole cluster. ECK generates TLS certificates, the `elastic` superuser password and the Services. Its images run under `restricted-v2` with the UID OpenShift assigns.

```yaml
apiVersion: elasticsearch.k8s.elastic.co/v1
kind: Elasticsearch
metadata:
  name: logs
  namespace: search
spec:
  version: 8.18.0
  nodeSets:
    - name: default
      count: 3
      config:
        node.roles: ["master", "data", "ingest"]
      podTemplate:
        spec:
          nodeSelector:
            workload: search
          topologySpreadConstraints:
            - maxSkew: 1
              topologyKey: topology.kubernetes.io/zone
              whenUnsatisfiable: DoNotSchedule
              labelSelector:
                matchLabels:
                  elasticsearch.k8s.elastic.co/cluster-name: logs
          containers:
            - name: elasticsearch
              resources:
                requests:
                  cpu: "2"
                  memory: 8Gi
                limits:
                  memory: 8Gi
      volumeClaimTemplates:
        - metadata:
            name: elasticsearch-data
          spec:
            accessModes: ["ReadWriteOnce"]
            storageClassName: gp3-csi
            resources:
              requests:
                storage: 600Gi
```

*Three nodes, one per zone, on the tuned search nodes. Pin an exact version you have tested.*

- **count: 3:** gives three master eligible nodes, so the cluster keeps a quorum when one is lost.
- **memory: 8Gi:** lets Elasticsearch size its JVM heap automatically to about half the container memory. The other half is used by the operating system's file cache, which search depends on.
- **elasticsearch-data:** is the claim name ECK expects for data. Use any other name and data lands somewhere it does not survive.

```bash
oc get elasticsearch -n search
PASSWORD=$(oc get secret logs-es-elastic-user -n search -o go-template='{{.data.elastic | base64decode}}')
oc port-forward svc/logs-es-http 9200 -n search >/dev/null &
curl -sk -u "elastic:$PASSWORD" 'https://localhost:9200/_cat/allocation?v&h=node,shards,disk.percent,disk.avail'
```

```plaintext
NAME   HEALTH   NODES   VERSION   PHASE   AGE
logs   green    3       8.18.0    Ready   14m

node             shards disk.percent disk.avail
logs-es-default-0    42           31    414.0gb
logs-es-default-1    42           30    420.1gb
logs-es-default-2    41           31    414.6gb
```

Output from Laksh's cluster after the migration; your numbers will differ. Shards and disk are balanced, and health is green because every replica found a home.

---

## 6. Disk Watermarks: The Read Only Trap

This is what bit Laksh at 2:20 AM. Elasticsearch watches disk usage on every node against three default thresholds.

![Disk watermark ladder in two rows. First row: at the 85% low watermark no new shards are placed on the node. At the 90% high watermark shards are moved away. At the 95% flood stage, shown in yellow, indices on that node go read only. Second row: writes are rejected with 429 from the bulk API, shown in yellow, and logs pile up in collectors and then get dropped, shown in black.](../images/openshift-elasticsearch-opensearch/1796023013136-522478148.png)

*Each watermark is a warning. Flood stage is the one that stops writes.*

At flood stage, every bulk request comes back with an error like this one from Laksh's collector logs.

```plaintext
index [app-logs-2026.11.14] blocked by: [TOO_MANY_REQUESTS/12/disk usage exceeded flood-stage watermark, index has read-only-allow-delete block];
```

Since version 7.4 the block lifts automatically once usage drops below the high watermark. The real fix is making sure usage never gets there, using an **Index Lifecycle Management (ILM)** policy. Rollover works on an alias: collectors write to `app-logs`, which points at the current index, such as `app-logs-000001`. OpenSearch has the same idea under the name Index State Management (ISM).

```json
{
  "policy": {
    "phases": {
      "hot": {
        "actions": {
          "rollover": { "max_age": "1d", "max_primary_shard_size": "40gb" }
        }
      },
      "delete": {
        "min_age": "14d",
        "actions": { "delete": {} }
      }
    }
  }
}
```

*Saved as app-logs-ilm.json. Roll over to a new index daily or at 40 GB per shard, and delete indices 14 days after rollover.*

```bash
curl -sk -u "elastic:$PASSWORD" -X PUT 'https://localhost:9200/_ilm/policy/app-logs' \
  -H 'Content-Type: application/json' -d @app-logs-ilm.json
```

```plaintext
{"acknowledged":true}
```

At 45 GB a day with one replica, 14 days plus the index still being written need about 1.35 TB across the cluster. Three 600 GiB volumes give about 1.9 TB, so steady state sits near 70%, well under the 85% line.

---

## 7. Forwarding OpenShift Logs to It

With the Red Hat OpenShift Logging operator installed, a **ClusterLogForwarder** sends container logs from every node to the new cluster. The writer account has only the rights to write to `app-logs` indices, not the `elastic` superuser.

```yaml
apiVersion: observability.openshift.io/v1
kind: ClusterLogForwarder
metadata:
  name: collector
  namespace: openshift-logging
spec:
  serviceAccount:
    name: logcollector
  outputs:
    - name: es-search
      type: elasticsearch
      elasticsearch:
        url: https://logs-es-http.search.svc:9200
        version: 8
        index: app-logs
        authentication:
          username:
            secretName: es-writer
            key: username
          password:
            secretName: es-writer
            key: password
      tls:
        ca:
          secretName: es-writer
          key: ca.crt
  pipelines:
    - name: apps-to-search
      inputRefs:
        - application
      outputRefs:
        - es-search
```

*Application logs only. Infrastructure and audit logs can go elsewhere, such as Loki.*

> 💡 **What really changed**
> 
> Laksh did not buy bigger disks. The cluster got three nodes so replicas had somewhere to live, a lifecycle policy so data had an end date, and alerts at 75% disk so a human hears about trouble days before Elasticsearch does.

---

## 8. Laksh's Fix, Step by Step

1. **Label three nodes, one per zone,** with `workload=search` and apply the Tuned profile.
2. **Install ECK** from OperatorHub with Manual update approval.
3. **Create the three node cluster** and wait for health green.
4. **Add the ILM policy**, an index template that sets the policy and the `app-logs` rollover alias, and a first index `app-logs-000001` with that alias as its write index.
5. **Create a writer role and user,** and point the ClusterLogForwarder at the new cluster.
6. **Alert on disk above 75%** and on cluster health not green for 10 minutes.
7. **Drain one search node** during office hours and confirm health goes yellow, then back to green, with no lost logs.

Six weeks later disk usage sat flat at around 70%, old indices disappeared every night on schedule, and when the payments team asked for logs from a refund batch twelve days earlier, Laksh found them in under a minute.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: more disk only delays the problem; a lifecycle policy solves it.
- Reality: yellow means missing replicas, and the next node failure can turn it red.
- Reality: about half of the memory should stay free for the file cache.

**❌ Cons**

- Myth: buying a bigger volume fixes a full Elasticsearch disk for good.
- Myth: yellow health is fine because searches still work.
- Myth: give the JVM heap all of the pod's memory for speed.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running a single node | Replicas are never assigned and one failure loses data | Run at least three nodes across zones |
| No retention policy | Disk hits flood stage and indices go read only | Use ILM or ISM to roll over and delete |
| Privileged init container for sysctl | Needs a powerful SCC on every search pod | Set vm.max_map_count with a Tuned profile |
| Thousands of tiny shards | Cluster state grows and the masters slow down | Aim for shards of roughly 10 to 50 GB |
| Collectors using the elastic superuser | A leaked secret gives full control of the cluster | Create a writer role limited to its indices |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why is my cluster yellow? | Replicas unassigned, often too few nodes; check _cluster/allocation/explain |
| Indices suddenly went read only. Why? | Flood stage watermark at 95%, free space, add ILM, block lifts below high watermark |
| How do you set vm.max_map_count on OpenShift? | Node Tuning Operator Tuned profile on labelled nodes, not a privileged pod |
| How much heap should a node get? | About half the memory, below roughly 31 GB, rest for the file cache |
| Elasticsearch, OpenSearch or Loki for logs? | Full text search versus cost, licence, existing dashboards, OpenShift Logging default is Loki |

#### A weak answer and a strong one

> If Elasticsearch runs out of disk, I would add a bigger volume and restart the pods.

> At 95% the flood stage watermark puts a read only block on indices, so writes fail with 429. I would free space first by deleting the oldest indices, then add an ILM policy that rolls over daily and deletes after the retention period, size volumes so steady state stays under 85%, and alert at 75%. On OpenShift I would also check the cluster has at least three nodes across zones.

The strong answer explains the mechanism, fixes today's problem and prevents the next one.

---

## 11. Try This Today

You can practise watermarks and lifecycle policies for free on your laptop in about 30 minutes with Docker or Podman.

- **Start a node:** run `docker run -d --name es -p 9200:9200 -m 2g -e discovery.type=single-node -e xpack.security.enabled=false docker.elastic.co/elasticsearch/elasticsearch:8.18.0`.
- **Check health:** run `curl -s 'localhost:9200/_cluster/health?pretty'`, then create an index with one replica and watch it turn yellow.
- **Apply the ILM policy:** from section 6 with `max_age` set to `2m` and the delete phase at `5m`, set `indices.lifecycle.poll_interval` to `1m` in cluster settings, bootstrap `app-logs-000001` with its write alias, and watch indices appear and vanish with `_cat/indices?v`.
- **On OpenShift:** use OpenShift Local on a laptop with enough memory to install ECK from OperatorHub and create a one node cluster.

---

## 12. Key Takeaways

- Indices are split into primary and replica shards; three nodes across zones keep a cluster green through a failure.
- Set vm.max_map_count to 262144 with a Tuned profile instead of privileged pods.
- ECK or the OpenSearch operator turns one resource into certificates, users, Services and StatefulSets.
- At 95% disk, indices go read only; ILM or ISM with a sensible retention is the real fix.
- OpenShift Logging 6 defaults to Loki, but the ClusterLogForwarder can still send logs to Elasticsearch.
- Next up is **Observability stack**, which brings metrics, logs and traces together so a team can see the whole platform in one place.
