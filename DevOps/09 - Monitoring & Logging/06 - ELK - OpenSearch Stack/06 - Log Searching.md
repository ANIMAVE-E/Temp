# Log Searching

*Monitoring & Logging › ELK / OpenSearch Stack*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-log-searching

Vihaan was on call for an edtech company in Pune on board exam results day. About 2.4 lakh students hit the results page in the first hour, and at 10:07 AM the error rate on the exam API jumped to 4%. Parents were posting screenshots of a blank page. All the logs were in Kibana, so finding the cause should have been quick.

Vihaan typed `error` into the search bar with the default time range of the last 30 days and pressed Enter. The search ran for 41 seconds and returned 9.6 million hits, most of them harmless warnings from weeks ago. Another search for `timeout` found nothing useful. It took 35 minutes to stumble on the real line, and by then the team lead had already restarted every pod, which fixed it by luck and destroyed the evidence.

![Map of this topic. A black header node says Log Searching and points to six parts. What a good search is, time, filters, then text. Aggregations, count errors by pod. KQL in Kibana, the daily search bar. Vihaan's results day, from 35 minutes to 4. Query DSL, filter versus must. And interview questions, what they really ask.](../images/monitoring-logging-log-searching/1796026094703-694018833.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Log Searching Really Means

> 💡 **In one line**
> 
> Log searching is asking the cluster a precise question, a time window plus exact filters plus words from the message, so that out of billions of indexed lines it returns only the few hundred that explain the problem.

Searching is not the same as typing a word and scrolling. On an Elasticsearch or OpenSearch cluster you have a few ways to ask: **KQL** in the Kibana search bar (OpenSearch Dashboards calls its version DQL), the older **Lucene query syntax**, the JSON **Query DSL** over the REST API, and piped languages like **ES|QL** in Elasticsearch and **PPL** in OpenSearch. They all end up as the same kind of search on the same indexed fields.

Because the previous lesson indexed ids, levels and hosts as `keyword` and the message as `text`, you can filter exactly on one and search words inside the other. Good searching depends on good indexing.

---

## 2. The Order of a Good Search

Experienced on call engineers narrow a search in the same order every time. Each step throws away most of the data before the next one runs.

![Order of a good log search in two rows. First row: time range, last 15 minutes, highlighted in yellow, then filters on service, level and status, then a text phrase in the message. Second row: aggregate and count by host, highlighted in yellow, then read sample lines where one pod stands out, and finally in black, the root cause in minutes.](../images/monitoring-logging-log-searching/1796026096458-496878713.png)

*Narrow by time and exact fields first, search text next, then aggregate to spot the pattern.*

- **Time first:** start from when the alert fired, a few minutes either side. A 15 minute window is thousands of times less data than 30 days.
- **Exact filters:** service, environment, log level, status code. These hit keyword fields and are very cheap.
- **Text last:** only now search words or phrases in the message field.
- **Aggregate:** count the results by host, pod, version or endpoint. A pattern usually jumps out.

---

## 3. KQL: The Search Bar You Use Every Day

KQL is what you type in Discover in Kibana. The same queries work in OpenSearch Dashboards DQL. Here are the patterns that cover most real searches:

```plaintext
service.name : "exam-api" and log.level : "ERROR"
http.status >= 500
message : "connection refused"
message : connection refused
log.level : (ERROR or WARN)
not log.level : "INFO"
host.name : exam-api-*
trace.id : *
```

*KQL examples, one per line.*

- **field : value:** exact match on a keyword field. Keyword values are case sensitive, so `error` does not match `ERROR`.
- **Ranges:** `>`, `>=`, `<` and `<=` work on numbers and dates.
- **Quotes on text:** with quotes you get the exact phrase; without quotes any of the words can match, in any order.
- **and, or, not:** combine conditions; brackets group values for one field.
- **Wildcards and exists:** `exam-api-*` matches every pod name, and `trace.id : *` finds lines that have the field at all.

If you switch the bar to Lucene syntax, the same search looks like `service.name:exam-api AND http.status:[500 TO 599]`. You will still see Lucene in older dashboards and in saved alerts.

> **Note**
> 
> A bare word like `error` with no field searches every searchable field. That is slow on big indices and noisy, which is exactly what bit Vihaan. Always name the field.

---

## 4. The Query DSL Behind Every Search

Kibana turns KQL into JSON Query DSL and sends it to the `_search` API. Writing it yourself is how scripts, alerts and runbooks search logs. These examples use a lab cluster on `http://localhost:9200` with security off; on a real cluster add `https` and credentials.

```json
{
  "size": 3,
  "sort": [{ "@timestamp": "desc" }],
  "_source": ["@timestamp", "host.name", "message"],
  "query": {
    "bool": {
      "filter": [
        { "range": { "@timestamp": { "gte": "now-15m" } } },
        { "term": { "service.name": "exam-api" } },
        { "range": { "http.status": { "gte": 500 } } }
      ],
      "must": [
        { "match_phrase": { "message": "connection refused" } }
      ]
    }
  }
}
```

*search.json: the three newest exam-api 5xx lines in the last 15 minutes that contain the phrase connection refused.*

```bash
curl -s -X POST 'http://localhost:9200/app-logs-prod/_search?filter_path=hits.total,hits.hits._source' \
  -H 'Content-Type: application/json' -d @search.json
```

![Anatomy of the bool query. A black header node says bool query, one search request. It points to a grey node, filter clauses, yes or no and cacheable, which leads to a dashed group of three white nodes: range on @timestamp for the last 15 minutes, term on service.name exam-api, and range on http.status 500 and up. The group points to a yellow node, must: match_phrase on connection refused, which is scored. That leads to hits, newest first by @timestamp.](../images/monitoring-logging-log-searching/1796026097659-242410294.png)

*Filters decide yes or no and can be cached. Only the must clause is scored for relevance.*

The split matters. Clauses in `filter` only answer yes or no, so the cluster skips relevance scoring and can cache them. Clauses in `must` are scored. For logs you sort by time, not relevance, so put almost everything in `filter`. A trimmed result from Vihaan's cluster during the second incident in section 7; your values will differ:

```plaintext
{"hits":{"total":{"value":1874,"relation":"eq"},"hits":[
{"_source":{"@timestamp":"2026-06-22T04:41:58.112Z","host.name":"exam-api-6c8d9f7b5d-x2k4q","message":"GET /results 500: connection refused to db-read-2.internal:5432"}},
{"_source":{"@timestamp":"2026-06-22T04:41:57.906Z","host.name":"exam-api-6c8d9f7b5d-x2k4q","message":"GET /results 500: connection refused to db-read-2.internal:5432"}},
{"_source":{"@timestamp":"2026-06-22T04:41:57.411Z","host.name":"exam-api-6c8d9f7b5d-x2k4q","message":"GET /results 500: connection refused to db-read-2.internal:5432"}}]}}
```

Timestamps are stored in UTC, so 04:41 UTC is 10:11 AM IST. Kibana converts to your browser's time zone; raw API output does not.

---

## 5. Aggregations: Let the Cluster Count for You

Reading lines one by one is slow. An aggregation asks a question about all matching lines at once, such as which pod produced the most 5xx errors.

```json
{
  "size": 0,
  "query": {
    "bool": {
      "filter": [
        { "range": { "@timestamp": { "gte": "now-15m" } } },
        { "term": { "service.name": "exam-api" } },
        { "range": { "http.status": { "gte": 500 } } }
      ]
    }
  },
  "aggs": {
    "by_host": { "terms": { "field": "host.name", "size": 3 } }
  }
}
```

*agg.json. size 0 means return no lines, only the counts.*

```bash
curl -s -X POST 'http://localhost:9200/app-logs-prod/_search?filter_path=aggregations' \
  -H 'Content-Type: application/json' -d @agg.json
```

```plaintext
{"aggregations":{"by_host":{"doc_count_error_upper_bound":0,"sum_other_doc_count":61,"buckets":[
{"key":"exam-api-6c8d9f7b5d-x2k4q","doc_count":1711},
{"key":"exam-api-6c8d9f7b5d-p9t2m","doc_count":84},
{"key":"exam-api-6c8d9f7b5d-h4w7n","doc_count":79}]}}}
```

One pod out of six produced over 90% of the errors. That single answer tells you the problem is local to that pod, not the database or the code release. Terms aggregations need a keyword field; on a text field they fail.

---

## 6. Search Languages Compared

| Language | Where you use it | Good for | Example |
|---|---|---|---|
| KQL or DQL | Kibana, OpenSearch Dashboards search bar | Fast interactive filtering | http.status >= 500 |
| Lucene syntax | Older dashboards, query_string queries | Ranges and boolean logic | http.status:[500 TO 599] |
| Query DSL | _search REST API, scripts, alerts | Full control, aggregations | bool with filter and must |
| ES\|QL | Elasticsearch Discover and _query API | Piped filter, stats and sort | STATS COUNT(*) BY host.name |
| PPL | OpenSearch Query Workbench and Discover | Piped queries on OpenSearch | stats count() by host.name |

ES|QL is worth learning because it reads top to bottom like a shell pipeline. The same question as the aggregation above:

```json
{ "query": "FROM app-logs-prod | WHERE @timestamp > NOW() - 15 minutes AND http.status >= 500 | STATS errors = COUNT(*) BY host.name | SORT errors DESC | LIMIT 3" }
```

*esql.json, sent to POST /_query?format=txt*

```plaintext
    errors     |        host.name        
---------------+-------------------------
1711           |exam-api-6c8d9f7b5d-x2k4q
84             |exam-api-6c8d9f7b5d-p9t2m
79             |exam-api-6c8d9f7b5d-h4w7n
```

---

## 7. Vihaan's Results Day, Replayed Properly

A month later the supplementary results went out and the same alert fired. This time Vihaan had a written runbook.

1. **Set the time:** alert fired at 10:07, so the window is 10:02 to now, not 30 days.
2. **Filter exactly:** `service.name : "exam-api" and http.status >= 500` returned 1,935 lines instead of 9.6 million.
3. **Count by pod:** a Kibana bar chart of `host.name` showed one pod with 1,711 of them.
4. **Read samples:** every line from that pod said `connection refused to db-read-2.internal:5432`, a read replica replaced the night before.
5. **Follow one request:** copied a `trace.id` and searched `trace.id : "4bf92f3577b34da6a3ce929d0e0e4736"` to see the same request across the gateway and the API.
6. **Act on evidence:** deleted only that pod, so Kubernetes started a fresh one with a new connection pool, and saved the search for the postmortem.

> 💡 **What changed**
> 
> Same Kibana, same logs. Vihaan went from 35 minutes and a lucky restart to 4 minutes and a fix aimed at one pod, because the search started from time and exact fields and let an aggregation point at the culprit.

---

## 8. Common Myths

**✅ Pros**

- Reality: a short time window and exact filters beat a clever keyword every time.
- Reality: keyword fields are case sensitive, so match the exact stored value.
- Reality: aggregations find patterns across millions of lines in one request.
- Reality: put log conditions in filter; scoring adds cost and no value when you sort by time.

**❌ Cons**

- Myth: searching for the word error is the fastest way to find a problem.
- Myth: every search in Kibana ignores upper and lower case.
- Myth: you have to read the log lines to find which server is failing.
- Myth: must and filter are the same thing with different names.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Searching 30 days by default | Slow searches and old noise drowns the incident | Start from the alert time, a few minutes either side |
| Bare words with no field | Every field is searched, slow and noisy | Always write field : value |
| Exact match on a text field | Ids are split into words and match too much | Filter on the keyword field |
| Paging past 10,000 hits with from and size | The default max_result_window rejects the request | Use search_after with a point in time |
| Reading API times as IST | Timeline is off by 5 hours 30 minutes | Remember raw timestamps are UTC |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you find the cause of a spike in 5xx errors? | Time window, exact filters, aggregate by host or version, read samples |
| filter versus must in a bool query? | filter is yes or no, cached, unscored; must is scored |
| Why does a term query on a text field miss? | Text is analysed into lowercase words; use the keyword field |
| How do you page through 50,000 log lines? | search_after with a point in time, not deep from and size |
| KQL versus Query DSL? | KQL for the search bar, DSL for scripts, alerts and aggregations |

#### A weak answer and a strong one

> I open Kibana and search for error, then go through the logs until I find the problem.

> I set the time window around the alert, filter on keyword fields like service and status, then search the message for a phrase. Then I aggregate by pod or version, because a pattern usually shows up there. In scripts I use a bool query with everything in filter and sort by @timestamp. On a results day incident that took us from 35 minutes to 4 and pointed at one bad pod.

---

## 11. Try This Today

Kibana ships free sample web logs, which is perfect practice. Allow about 20 minutes and 4 GB of free RAM.

```bash
docker network create elk
docker run -d --name es --net elk -p 9200:9200 -e discovery.type=single-node \
  -e xpack.security.enabled=false -e ES_JAVA_OPTS="-Xms1g -Xmx1g" \
  docker.elastic.co/elasticsearch/elasticsearch:9.1.0
docker run -d --name kibana --net elk -p 5601:5601 \
  -e ELASTICSEARCH_HOSTS=http://es:9200 docker.elastic.co/kibana/kibana:9.1.0
```

*A throwaway lab with security turned off. Never run it like this on a server.*

- **Load data:** open `http://localhost:5601`, add the Sample web logs data set and open Discover.
- **Search:** try `response : 503`, then add `and geo.src : "IN"`, then narrow the time picker.
- **Count:** click the `host` field in the sidebar to see its top values, then build the same terms aggregation with curl.
- **Compare:** run the same question in ES|QL and check that the counts match.

---

## 12. Key Takeaways

- Search in order: time window, exact filters on keyword fields, text in the message, then aggregate.
- KQL is for the search bar; the Query DSL powers scripts and alerts; ES|QL and PPL give piped queries.
- Put log conditions in filter; it skips scoring and can be cached.
- Use keyword fields for exact matches and aggregations, and remember they are case sensitive.
- Aggregations find the guilty pod, version or endpoint far faster than reading lines.
- Next up is **Log Visualization**, which turns these searches into charts and dashboards so spikes and bad pods are visible at a glance.
