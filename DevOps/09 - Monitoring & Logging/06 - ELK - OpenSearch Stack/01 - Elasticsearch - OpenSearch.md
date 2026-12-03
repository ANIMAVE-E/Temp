# Elasticsearch / OpenSearch

*Monitoring & Logging › ELK / OpenSearch Stack*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-elasticsearch-opensearch

Sia was the only DevOps engineer at an edtech company in Noida. Fourteen services sent about 40 GB of logs a day into a three node OpenSearch cluster. During exam season, a student complaint came in every few minutes, and the support team searched the logs for each one. Every search took around 40 seconds. Half of the dashboards timed out, and the cluster status sat on yellow for days.

Sia added a node, which helped for a week. Then it was slow again. When Sia finally counted, the cluster held about 12,600 shards: one index per service per day, five primary shards each, one replica, kept for 90 days. The average shard was under 300 MB. Each node spent its memory and CPU tracking thousands of tiny shards instead of answering searches. On top of that, fields like `request_id` had been guessed as full text, so exact lookups were slow and sometimes wrong.

The cluster was not too small. It was set up without understanding how the engine works. That is what this lesson fixes.

![Map of this topic. A black header node, Elasticsearch / OpenSearch, points to six parts in two columns. What the engine is: search over JSON documents. Mappings and templates: keyword versus text. Two projects, one idea: the 2021 fork. Health and sizing: green, yellow and red. Clusters and shards: how data is spread. Interview questions: what they really ask.](../images/monitoring-logging-elasticsearch-opensearch/1796026557604-134851503.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Elasticsearch and OpenSearch Are

> 💡 **In one line**
> 
> Elasticsearch and OpenSearch are distributed search engines that store JSON documents, build an inverted index over them, and answer full text and filtered queries across billions of log lines in well under a second when sized correctly.

Both are built on **Apache Lucene**, a Java search library. They add the parts Lucene does not have: a REST API on port 9200, clustering across many machines, replication, and features for logs like lifecycle policies. In a logging stack they are the **storage and search layer**. Shippers such as Filebeat, Fluent Bit or Logstash send logs in, and Kibana or OpenSearch Dashboards reads them out.

You talk to both with plain HTTP and JSON. Everything in this lesson, from health checks to searches, is a `curl` command you can run against either engine.

---

## 2. Two Projects, One Idea

Elasticsearch was Apache 2.0 licensed for years. In 2021 Elastic moved it to the SSPL and Elastic License, which cloud providers could not use freely. AWS forked the last Apache licensed version, 7.10, and called it **OpenSearch**. Since then they have grown apart, though the core REST APIs still look very similar.

|  | Elasticsearch | OpenSearch |
|---|---|---|
| Owner | Elastic | OpenSearch Software Foundation, under the Linux Foundation |
| Licence | AGPLv3 option added in 2024, plus SSPL and Elastic License 2.0 | Apache 2.0 |
| Dashboards | Kibana | OpenSearch Dashboards, a fork of Kibana |
| Log lifecycle | Index Lifecycle Management (ILM) | Index State Management (ISM) |
| Managed cloud | Elastic Cloud, also on AWS, Azure and GCP | Amazon OpenSearch Service, plus other hosts |
| Client libraries | Official Elasticsearch clients | Separate OpenSearch clients; do not mix them |

For a DevOps engineer the daily work is almost the same: indices, shards, mappings and queries. The examples below use OpenSearch because that is what Sia ran, and each one has a direct Elasticsearch twin.

---

## 3. Clusters, Nodes, Indices and Shards

Learn these five words and most of the engine makes sense.

- **Document:** one JSON object, such as one log line. It is the unit you store and get back.
- **Index:** a named collection of documents, like `app-logs-2026.11.30`. Log setups usually create one index per day.
- **Shard:** an index is split into primary shards, each a full Lucene index. Shards let one index spread across machines.
- **Replica:** a copy of a primary shard on a different node. It protects against node loss and can also serve searches.
- **Node and cluster:** a node is one running process; nodes that share a cluster name form a cluster. One node is elected cluster manager and keeps the cluster state.

![How a search runs, top to bottom. A search request from Dashboards or curl goes to a coordinating node, highlighted in yellow; any node can take this role. Below it, side by side, Node 1 holds primary shard 0 and replica of shard 1, Node 2 holds primary shard 1 and replica of shard 0. The coordinating node sends the query to both. Both return their part to a black node: merged, sorted results sent back to the caller.](../images/monitoring-logging-elasticsearch-opensearch/1796026558597-631487240.png)

*Every shard does part of the search. The coordinating node merges the answers.*

This is why shard count matters so much. A search over 30 days of indices with 5 shards each touches 150 shards. Each shard costs memory, file handles and a thread to search, whether it holds 300 MB or 30 GB.

---

## 4. How a Log Becomes Searchable: Inverted Index and Mappings

The speed comes from the **inverted index**. Instead of scanning every log line for a word, the engine keeps a list of every word and the documents that contain it, like the index at the back of a textbook.

![Path of one document in two rows. First row: a JSON log document with msg upstream timeout goes to the analyzer, highlighted in yellow, which splits text into tokens. Then the inverted index, also yellow, maps each token to document IDs. Second row: a refresh makes it searchable within seconds. A query for timeout looks up the token. Matching documents come back in milliseconds, shown in black.](../images/monitoring-logging-elasticsearch-opensearch/1796026559486-102824521.png)

*Text is broken into tokens once at write time, so every search is a quick lookup.*

Two details matter in production. First, new documents become searchable only after a **refresh**, every 1 second by default. Logging clusters often raise this to 5 or 30 seconds to save CPU. Second, how a field is analyzed depends on its **mapping**, which is the root of half of Sia's trouble.

#### Mappings and index templates

A mapping says what type each field is. The two types that confuse everyone:

- **text:** analyzed into words. Good for `msg`, where you search for "timeout" inside a sentence.
- **keyword:** stored as one exact value. Good for `service`, `level` and `request_id`, where you filter, sort or count exact values.

If you do not define a mapping, the engine guesses with dynamic mapping. Every string becomes a `text` field with a `.keyword` sub field, so storage grows and people query the wrong one. An **index template** fixes the mapping and settings for every new daily index before it is created.

```json
{
  "index_patterns": ["app-logs-*"],
  "priority": 100,
  "template": {
    "settings": {
      "number_of_shards": 2,
      "number_of_replicas": 1,
      "refresh_interval": "5s"
    },
    "mappings": {
      "dynamic": false,
      "properties": {
        "@timestamp": { "type": "date" },
        "service": { "type": "keyword" },
        "level": { "type": "keyword" },
        "request_id": { "type": "keyword" },
        "status": { "type": "short" },
        "msg": { "type": "text" }
      }
    }
  }
}
```

*template.json: 2 primary shards and 1 replica per daily index, a 5 second refresh, and explicit types. dynamic false keeps unknown fields in the stored document but does not index them.*

```bash
OS=http://localhost:9200
curl -s -X PUT "$OS/_index_template/app-logs" -H 'Content-Type: application/json' -d @template.json
```

*The same _index_template API exists in Elasticsearch.*

---

## 5. Writing and Searching Logs

Shippers do this for you in bulk, but one manual write shows what happens.

```bash
curl -s -X POST "$OS/app-logs-2026.11.30/_doc?pretty" -H 'Content-Type: application/json' -d '{
  "@timestamp": "2026-11-30T10:15:02Z",
  "service": "quiz-api",
  "level": "ERROR",
  "request_id": "9b1e4c7a2f6d4e0b8c3a5d7f1e2b4c6a",
  "status": 504,
  "msg": "upstream timeout while saving quiz answers"
}'
```

```plaintext
{
  "_index" : "app-logs-2026.11.30",
  "_id" : "kQ3vJpMBx1sWm8T2aZ4c",
  "_version" : 1,
  "result" : "created",
  "_shards" : {
    "total" : 2,
    "successful" : 1,
    "failed" : 0
  },
  "_seq_no" : 0,
  "_primary_term" : 1
}
```

*From a single node lab cluster. total 2 means a primary plus one replica was wanted; successful 1 means only the primary exists, because a replica cannot sit on the same node.*

Searches use the Query DSL. Exact conditions go in `filter`, which is cached and skips scoring. Full text goes in `must`.

```json
{
  "size": 20,
  "sort": [{ "@timestamp": "desc" }],
  "query": {
    "bool": {
      "filter": [
        { "term": { "service": "quiz-api" } },
        { "range": { "@timestamp": { "gte": "now-15m" } } }
      ],
      "must": [{ "match": { "msg": "timeout" } }]
    }
  }
}
```

*query.json: quiz-api errors mentioning timeout in the last 15 minutes, newest first.*

```bash
curl -s "$OS/app-logs-*/_search?pretty&filter_path=took,hits.total,hits.hits._source" -H 'Content-Type: application/json' -d @query.json
```

```plaintext
{
  "took" : 41,
  "hits" : {
    "total" : {
      "value" : 3,
      "relation" : "eq"
    },
    "hits" : [
      {
        "_source" : {
          "@timestamp" : "2026-11-30T10:15:02Z",
          "service" : "quiz-api",
          "level" : "ERROR",
          "request_id" : "9b1e4c7a2f6d4e0b8c3a5d7f1e2b4c6a",
          "status" : 504,
          "msg" : "upstream timeout while saving quiz answers"
        }
      }
    ]
  }
}
```

*Trimmed to one hit. took is in milliseconds; your number will differ.*

---

## 6. Cluster Health and Shard Sizing

The first command in any incident:

```bash
curl -s "$OS/_cluster/health?pretty"
```

```plaintext
{
  "cluster_name" : "logs-prod",
  "status" : "yellow",
  "timed_out" : false,
  "number_of_nodes" : 3,
  "number_of_data_nodes" : 3,
  "discovered_cluster_manager" : true,
  "active_primary_shards" : 6300,
  "active_shards" : 12544,
  "relocating_shards" : 0,
  "initializing_shards" : 0,
  "unassigned_shards" : 56,
  "active_shards_percent_as_number" : 99.55555555555556
}
```

*Sia's cluster on the first day, trimmed. Over 12,000 shards on three nodes was the real problem.*

| Status | Meaning | First thing to check |
|---|---|---|
| green | All primary and replica shards are assigned | Nothing; keep watching disk and heap |
| yellow | All primaries assigned, some replicas are not | _cat/shards for UNASSIGNED and the allocation explain API |
| red | At least one primary is missing; some data cannot be searched or written | Lost nodes, full disks, then the allocation explain API |

For sizing, Elastic and AWS guidance for log data points to shards of roughly 10 to 50 GB. Other habits that keep clusters calm:

- **Fewer, bigger shards:** daily indices with 1 or 2 primaries are enough for most teams under 100 GB a day.
- **Heap:** give the JVM about half of RAM and keep it below about 31 GB so compressed pointers stay on.
- **Linux setting:** set `vm.max_map_count` to at least 262144 on every host, or the node refuses to start in production mode.
- **Disk:** watch the 85% low and 90% high watermarks; at 95% flood stage the engine blocks writes.

---

## 7. Sia's Cluster, Fixed Properly

1. **Measure:** `_cat/indices` and `_cluster/health` showed 12,600 shards averaging under 300 MB.
2. **Merge indices:** all 14 services now write to one `app-logs-YYYY.MM.DD` index with a `service` keyword field.
3. **Fix the template:** 2 primaries, 1 replica, explicit keyword and text mappings, a 5 second refresh.
4. **Shrink the past:** old indices were reindexed into the new layout during a quiet weekend, then dropped.
5. **Add retention:** an ISM policy deletes indices after 90 days instead of letting them pile up.

> 💡 **What changed**
> 
> Same three nodes, same 40 GB a day. The cluster went from about 12,600 shards to about 360, each around 20 GB. Status turned green, and the support team's typical search dropped from 40 seconds to under 2. The extra node Sia had added was no longer needed.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Five shards for every small index | Thousands of tiny shards eat heap and slow every search | Aim for 10 to 50 GB shards; use 1 or 2 primaries per daily index |
| Relying on dynamic mapping | IDs become text, storage grows, exact filters misbehave | Use an index template with explicit keyword and text fields |
| Expecting green on a single node | Replicas cannot be placed, status stays yellow | Set replicas to 0 in single node labs |
| Opening port 9200 to the internet | Anyone can read or wipe the data | Keep it private, with security and TLS turned on |
| Deleting old logs with delete by query | Slow and heavy; space returns only after segment merges | Delete whole old indices, ideally through ISM or ILM |
| Giving the JVM all the RAM | No memory left for the file system cache Lucene needs | Half of RAM for heap, below about 31 GB |

---

## 9. Common Myths

**✅ Pros**

- Reality: more shards often make a cluster slower; size shards, do not multiply them.
- Reality: yellow means replicas are missing, which matters, but all data is still searchable.
- Reality: daily work is the same on both, so skills move between them easily.
- Reality: it is a search engine first; keep it out of the role of a primary database.

**❌ Cons**

- Myth: more shards always means more speed.
- Myth: yellow status means you are already losing logs.
- Myth: learning OpenSearch is wasted if a company uses Elasticsearch.
- Myth: it can replace PostgreSQL as the main store for orders.

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a shard and a replica? | Primary shards split an index across nodes; replicas are copies on other nodes for safety and read capacity |
| Why is my cluster yellow? | Unassigned replicas; single node, lost node or disk watermark; check allocation explain |
| keyword versus text? | text is analyzed for full text search; keyword is exact for filters, sorts and aggregations |
| How many shards should an index have? | Size based: roughly 10 to 50 GB per shard for logs, not a fixed number |
| Elasticsearch versus OpenSearch? | 2021 fork of 7.10, licences, Kibana versus Dashboards, ILM versus ISM |

#### A weak answer and a strong one

> Elasticsearch stores logs and lets you search them. We use it with Kibana.

> It is a Lucene based search engine. Documents go into indices, which are split into primary shards with replicas on other nodes, and an inverted index makes text search fast. I once found a cluster with 12,600 tiny shards; merging to daily indices with 2 primaries and fixing mappings to keyword took searches from 40 seconds to under 2.

The strong answer explains the mechanism and backs it with a sizing fix and a measured result.

---

## 11. Try This Today

Run a single node OpenSearch on your laptop with Docker in about 20 minutes. It is a lab setup only: security is off, so never expose it.

```bash
docker run -d --name opensearch-lab -p 9200:9200 \
  -e "discovery.type=single-node" \
  -e "DISABLE_SECURITY_PLUGIN=true" \
  -e "OPENSEARCH_JAVA_OPTS=-Xms1g -Xmx1g" \
  opensearchproject/opensearch:latest
```

- **Check health:** run the `_cluster/health` command and note the status.
- **Add the template:** apply `template.json` with `number_of_replicas` set to 0 and see the next index come up green.
- **Write and search:** index five log lines with different services and levels, then run the bool query from section 5.
- **Break the mapping:** index a document into an index without a template and compare its mapping with `GET index/_mapping`.
- **Clean up:** `docker rm -f opensearch-lab` when you are done.

---

## 12. Key Takeaways

- Elasticsearch and OpenSearch are Lucene based search engines with a JSON REST API on port 9200.
- Indices split into primary shards with replicas on other nodes; shard count drives cluster cost.
- The inverted index and correct keyword or text mappings make searches fast and exact.
- Green, yellow and red tell you whether replicas or primaries are missing.
- Index templates, sensible shard sizes and lifecycle policies keep a logging cluster healthy.
- Next up is **Logstash**, which shows how to collect, parse and enrich logs before they land in these indices.
