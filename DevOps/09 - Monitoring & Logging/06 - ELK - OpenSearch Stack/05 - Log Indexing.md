# Log Indexing

*Monitoring & Logging › ELK / OpenSearch Stack*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-log-indexing

Diya was the only SRE at a food delivery startup in Hyderabad. Forty microservices sent about 120 GB of logs a day to a three node Elasticsearch cluster, and the setup had been copied from an old blog post: one index per service per day, three primary shards and one replica each. Searches worked, so nobody looked closer.

Then on a Saturday night the restaurant team complained that payment failures had no logs at all. Diya opened Kibana and found nothing after midnight. The Filebeat logs were full of one error: `this action would add [6] shards, but this cluster currently has [2994]/[3000] maximum normal shards open`. Forty services times six shards a day, kept for fourteen days, had quietly piled up 2,880 tiny shards, most of them under 300 MB. At midnight the new daily indices could not be created, and six hours of logs were lost.

![Map of this topic. A black header node says Log Indexing and points to six parts. What indexing does, log lines become documents. Templates and data streams, rollover with a policy. Inside an index, shards, segments and refresh. Sizing shards, Diya's 2,880 shard problem. Mappings, text versus keyword. And interview questions, what they really ask.](../images/monitoring-logging-log-indexing/1796025883701-202923248.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Log Indexing Actually Is

> 💡 **In one line**
> 
> Log indexing is the step where each log line is stored as a JSON document in an index, and its fields are processed into data structures like the inverted index, so that a search across billions of lines returns in milliseconds instead of scanning every file.

`grep` reads every byte of a file. That is fine for one server and hopeless for 120 GB a day. Elasticsearch and OpenSearch solve this by doing the hard work once, at write time. Each word goes into an **inverted index**, a lookup from each term to the documents that contain it, like the index at the back of a book.

Indexing costs CPU and disk when logs arrive, and the choices you make here decide whether searching later is fast and cheap or slow and fragile.

---

## 2. Inside an Index: Documents, Shards and Segments

- **Document:** one log event as JSON, for example a checkout error with its timestamp, service name and message.
- **Index:** a named collection of documents that share one mapping, like `app-logs-prod`.
- **Shard:** an index is split into primary shards spread across nodes. Each shard is a full Lucene index with its own memory cost.
- **Replica:** a copy of a primary shard on a different node, for safety and extra read capacity.
- **Segment:** a small immutable file inside a shard. New documents land in a memory buffer and a refresh turns that buffer into a new searchable segment.
- **Translog:** a write ahead log on disk so that acknowledged writes survive a crash before they are flushed into segments.

![Write path of one log line in two rows. First row: Filebeat ships JSON log lines, then the Bulk API on any node receives the request, then routing picks one primary shard, highlighted in yellow. Second row: the primary shard writes to its in memory buffer plus the translog, then the replica shard receives the same write, and finally the document becomes searchable after the next refresh, shown in black.](../images/monitoring-logging-log-indexing/1796025884403-661921010.png)

*A log line is safe once the primary and replica have it, and searchable after the next refresh.*

Refresh is why logs appear in Kibana about a second after they are written and not instantly. By default an index refreshes every second while it is being searched. Heavy log clusters often raise `refresh_interval` to 5 or 30 seconds for less CPU, accepting a small delay.

You can see exactly what the inverted index stores with the `_analyze` API. These examples use a local lab cluster on `http://localhost:9200` with security turned off. On a real cluster you add `https` and credentials.

```json
{ "analyzer": "standard", "text": "Payment FAILED for order ORD-8812" }
```

*Saved as analyze.json. The standard analyzer is what a text field uses unless you choose another.*

```bash
curl -s -X POST 'http://localhost:9200/_analyze?filter_path=tokens.token' \
  -H 'Content-Type: application/json' -d @analyze.json
```

```plaintext
{"tokens":[{"token":"payment"},{"token":"failed"},{"token":"for"},{"token":"order"},{"token":"ord"},{"token":"8812"}]}
```

The order id was lowercased and split into `ord` and `8812`. Good for sentences, terrible for exact ids, which leads to mappings.

---

## 3. Mappings: Telling the Cluster What Each Field Is

A **mapping** is the schema of an index. It says, for each field, which type it is and how it is indexed. If you do not give one, dynamic mapping guesses from the first document it sees: a string becomes a `text` field with a `.keyword` sub field, a whole number becomes `long`, and so on.

| Field type | How it is indexed | Use it for |
|---|---|---|
| text | Analysed into lowercase words | The free form message you search inside |
| keyword | Stored as one exact value | Service name, log level, order id, host, trace id |
| date | Stored as a point in time | @timestamp, the field every log search filters on |
| short, integer, long | Numeric, supports ranges | HTTP status, duration in ms, bytes |
| ip | IPv4 or IPv6 with CIDR queries | Client address, source IP |

Dynamic mapping causes two real problems with logs. The first is a **type conflict**: if the first event has `"user_id": 4412`, the field becomes `long`, and the next event with `"user_id": "guest-91"` is rejected with a document parsing exception. The second is a **mapping explosion**: services that log random keys create thousands of fields, and the default limit of 1,000 fields per index is hit.

The fix is an explicit mapping for the fields you search on, with `"dynamic": false` for everything else. Unknown fields stay in `_source` and visible in Kibana, just not searchable.

---

## 4. Index Templates and Data Streams

An **index template** holds settings and a mapping and is applied to any new index whose name matches its pattern. With a **data stream**, the cluster manages the indices behind one name. Here is Diya's template:

```json
{
  "index_patterns": ["app-logs-*"],
  "data_stream": {},
  "priority": 200,
  "template": {
    "settings": {
      "number_of_shards": 3,
      "number_of_replicas": 1,
      "refresh_interval": "5s",
      "index.lifecycle.name": "app-logs-14d"
    },
    "mappings": {
      "dynamic": false,
      "properties": {
        "@timestamp": { "type": "date" },
        "service.name": { "type": "keyword" },
        "log.level": { "type": "keyword" },
        "order_id": { "type": "keyword" },
        "http.status": { "type": "short" },
        "duration_ms": { "type": "integer" },
        "message": { "type": "text" }
      }
    }
  }
}
```

*template.json. One data stream for all services: service.name is a keyword field, so filtering by service is cheap.*

- **index_patterns:** any new data stream named `app-logs-` something uses this template.
- **priority:** the higher priority wins when patterns overlap. A custom prefix avoids the built in `logs-*-*` templates.
- **index.lifecycle.name:** attaches the lifecycle policy below. OpenSearch does the same job with Index State Management (ISM) policies.

```json
{
  "policy": {
    "phases": {
      "hot": {
        "actions": {
          "rollover": { "max_primary_shard_size": "40gb", "max_age": "1d" }
        }
      },
      "warm": {
        "min_age": "3d",
        "actions": {
          "forcemerge": { "max_num_segments": 1 }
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

*ilm.json, an Elasticsearch ILM policy. Roll over at 40 GB per primary shard or one day, merge after 3 days, delete after 14.*

```bash
curl -s -X PUT 'http://localhost:9200/_ilm/policy/app-logs-14d' \
  -H 'Content-Type: application/json' -d @ilm.json
curl -s -X PUT 'http://localhost:9200/_index_template/app-logs' \
  -H 'Content-Type: application/json' -d @template.json
```

*Create the policy first, then the template that points to it. Both calls return acknowledged true.*

![Lifecycle of log indices in two rows. First row: the index template with mapping, shards and policy, highlighted in yellow, feeds the data stream app-logs-prod, which writes into the write index 000001 in the hot phase. Second row: rollover at 40 GB per shard or one day, highlighted in yellow, creates a new write index; older indices become read only and merged; and in black, they are deleted after 14 days.](../images/monitoring-logging-log-indexing/1796025885090-498494254.png)

*Applications always write to one name. The policy creates, ages and deletes the real indices behind it.*

---

## 5. Indexing Logs and Checking the Result

Shippers like Filebeat normally send this for you. Data streams only accept the `create` action, and every document needs `@timestamp`.

```bash
#!/usr/bin/env bash
set -euo pipefail
ES=http://localhost:9200
cat > bulk.ndjson <<'NDJSON'
{ "create": {} }
{ "@timestamp": "2026-11-30T09:15:02Z", "service.name": "checkout", "log.level": "ERROR", "order_id": "ORD-8812", "http.status": 502, "duration_ms": 3012, "message": "Payment FAILED for order ORD-8812" }
{ "create": {} }
{ "@timestamp": "2026-11-30T09:15:03Z", "service.name": "checkout", "log.level": "INFO", "order_id": "ORD-8813", "http.status": 200, "duration_ms": 184, "message": "Order placed" }
NDJSON
curl -s -X POST "$ES/app-logs-prod/_bulk?filter_path=errors,items.*.status,items.*._index" \
  -H 'Content-Type: application/x-ndjson' --data-binary @bulk.ndjson
```

*The bulk body is newline delimited JSON: an action line, then the document, and it must end with a newline.*

The first write creates the data stream and its first backing index. On an Elasticsearch 8 or 9 lab cluster the response looks like this; the date in the index name will be yours:

```plaintext
{"errors":false,"items":[{"create":{"_index":".ds-app-logs-prod-2026.11.30-000001","status":201},{"create":{"_index":".ds-app-logs-prod-2026.11.30-000001","status":201}}]}
```

Always check `errors`. A bulk request returns HTTP 200 even when some documents were rejected. Next, check shard sizes:

```bash
curl -s 'http://localhost:9200/_cat/indices/.ds-app-logs-*?v&h=index,health,pri,rep,docs.count,store.size&s=index'
curl -s 'http://localhost:9200/_cluster/health?filter_path=status,number_of_nodes,active_shards,unassigned_shards'
```

On Diya's production cluster a week after the change, the output looked like this:

```plaintext
index                               health pri rep docs.count store.size
.ds-app-logs-prod-2026.11.24-000001 green    3   1  412883120    236.4gb
.ds-app-logs-prod-2026.11.25-000002 green    3   1  398120775    229.8gb
.ds-app-logs-prod-2026.11.26-000003 green    3   1  405661032    233.1gb
{"status":"green","number_of_nodes":3,"active_shards":48,"unassigned_shards":0}
```

> **Note**
> 
> store.size counts primaries and replicas together. 236 GB across 6 shard copies means each primary holds about 39 GB, right inside the healthy range.

---

## 6. How Big Should a Shard Be?

Every shard costs heap and cluster state, whether it holds 100 MB or 40 GB. Tiny shards waste a cluster; huge ones make recovery slow. Elastic's sizing guidance for logs is to aim for primary shards between about 10 GB and 50 GB.

| Setting or rule | Diya's old setup | Diya's new setup |
|---|---|---|
| Indices | One per service per day | One data stream for all prod services |
| Primary shards per index | 3, copied from a blog | 3, one per data node |
| When a new index starts | Midnight, by date in the name | Rollover at 40 GB per shard or 1 day |
| Typical shard size | Under 300 MB | About 39 GB |
| Shards in the cluster | About 2,880 and growing | About 84 for 14 days |
| Retention | Cron job deleting by name | Delete phase in the lifecycle policy |

The default limit of 1,000 shards per data node (`cluster.max_shards_per_node`) is a safety net, not a target. Raising it would only have delayed Diya's problem.

---

## 7. Diya's Fix, Step by Step

1. **Measure:** ran `_cat/indices` sorted by size and saw that 90% of indices were under 300 MB.
2. **Stop the bleeding:** deleted the oldest three days of daily indices to drop below the shard limit, so today's logs could flow again.
3. **Design the mapping:** listed the fields engineers actually filter on and wrote an explicit mapping with `dynamic` set to false.
4. **Create the policy and template:** the ILM policy with rollover at 40 GB per primary shard or one day, and the `app-logs` template.
5. **Switch the shippers:** changed Filebeat output to the `app-logs-prod` data stream and put the service name in `service.name`.
6. **Verify:** checked bulk responses for `errors: false`, then watched `_cat/indices` and cluster health for a week.

> 💡 **What changed**
> 
> Same three nodes, same 120 GB a day. Shards fell from about 2,880 to under 100, a 7 day search for one order id went from 40 seconds to under 2, and the midnight failure is gone because indices roll over by size and age, not by the calendar.

A month later the restaurant team asked about another failed payment. Diya typed `order_id:"ORD-8812"` into Kibana and had the full trail on screen before the call ended.

---

## 8. Common Myths

**✅ Pros**

- Reality: more shards add overhead; size them by data volume, usually 10 to 50 GB each.
- Reality: explicit mappings for searched fields prevent conflicts and save disk.
- Reality: a bulk call can return 200 while some documents were rejected.
- Reality: a lifecycle policy with rollover and delete is the standard way to manage retention.

**❌ Cons**

- Myth: more shards always means faster search.
- Myth: dynamic mapping is fine for logs because Elasticsearch is schemaless.
- Myth: an HTTP 200 from the bulk API means every log line was stored.
- Myth: one index per day per service is the right pattern for logs.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using text for ids and levels | Exact matches and aggregations fail or need .keyword | Map ids, levels and hosts as keyword |
| Daily indices per service | Thousands of tiny shards, then the shard limit | One data stream with rollover by size and age |
| Using the index action on a data stream | Bulk items fail because data streams need create | Send create actions with an @timestamp |
| Leaving dynamic mapping on | Type conflicts reject logs and fields explode | Explicit mapping plus dynamic false |
| Raising max_shards_per_node | The real problem grows and heap fills later | Fix shard size and retention instead |
| Changing a mapping on a live index | Existing field types cannot be changed in place | Update the template, roll over, or reindex |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is an inverted index? | Term to document list lookup built at write time, why search is fast |
| text versus keyword? | text is analysed into words, keyword is one exact value for filters and aggregations |
| What is a data stream? | One write name over hidden backing indices, append only, needs @timestamp, works with rollover |
| How do you size shards for logs? | 10 to 50 GB per primary, rollover by size and age, avoid tiny daily shards |
| Why can a new log line take a second to appear? | Refresh interval turns the buffer into a searchable segment |

#### A weak answer and a strong one

> Log indexing means storing logs in Elasticsearch so we can search them. I create one index per day.

> Indexing turns each log line into a JSON document and builds an inverted index so searches do not scan everything. I use an index template with an explicit mapping, keyword for ids and levels, text for the message, and a data stream with an ILM policy that rolls over at about 40 GB per shard and deletes after the retention period. In my last team that cut our shard count from about 2,900 to under 100 and fixed a midnight failure when we hit the shard limit.

The strong answer explains the mechanism, the production choices and a measured result.

---

## 11. Try This Today

Run a free single node cluster with Docker in about 15 minutes.

- **Start Elasticsearch:** `docker run -d --name es -p 9200:9200 -e discovery.type=single-node -e xpack.security.enabled=false -e ES_JAVA_OPTS="-Xms1g -Xmx1g" docker.elastic.co/elasticsearch/elasticsearch:9.1.0`, or use the OpenSearch image if you prefer.
- **Create the policy and template:** save `ilm.json` and `template.json` from this lesson, set replicas to 0 for a single node, and PUT them.
- **Index some logs:** run the bulk script, then check that `errors` is false and note the backing index name.
- **Break it on purpose:** send a document with `"http.status": "bad"` and read the error in the bulk response.

---

## 12. Key Takeaways

- Log indexing stores each line as a JSON document and builds an inverted index at write time, so later searches are fast.
- Map ids, levels and hosts as keyword, the message as text and @timestamp as date; keep dynamic mapping off for everything else.
- Use an index template plus a data stream so applications write to one name and the cluster manages the indices behind it.
- Roll over by size and age with ILM or ISM, and aim for primary shards of about 10 to 50 GB.
- Check the errors flag in every bulk response, because HTTP 200 does not mean every document was stored.
- Next up is **Log Searching**, which shows how to find the exact lines you need with KQL, Lucene syntax and the Query DSL once your logs are indexed properly.
