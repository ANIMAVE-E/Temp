# Centralized Logging

*Monitoring & Logging › Logging Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-centralized-logging

Nakul was an SRE at a UPI payments startup in Gurugram. About 60 microservices ran on Amazon EKS in the Mumbai region, and the team had already done the first half of the logging job: Fluent Bit on every node shipped every line to an S3 bucket as gzip files, one batch every five minutes. The logs were aggregated. Nobody had made them searchable.

One Friday at 7:15 PM, about 12% of UPI payments started failing. Nakul had to work out which 5 minute files mattered, download 18 GB to a laptop and run `zcat | grep` over it. It took 47 minutes to spot TLS handshake errors in one service that talked to a partner bank, which had rotated a certificate. Around 41,000 payments failed in that window. In the review, Nakul's manager asked a simple question: why does finding one error take longer than fixing it?

![Map of this topic. A black header node labelled Centralized Logging points to a dashed box with six parts. Yellow: what it is, one place to search all logs. Yellow: full text or labels, Elasticsearch versus Loki. White: platform jobs, store, index, search and alert. White: searching and alerts with LogQL, KQL and Logs Insights. White: architecture, from ingest to query. Grey: interview questions, what they really ask.](../images/monitoring-logging-centralized-logging/1796024229236-289779436.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Centralized Logging Actually Is

> 💡 **In one line**
> 
> Centralized logging is a single platform that receives the logs from every system, stores and indexes them, and lets the right people search, graph and alert on all of them from one place.

The last topic built the pipe: agents collect logs and push them out. Centralized logging is the destination at the end of that pipe, plus everything that makes it useful. Nakul's S3 bucket shows the difference clearly. It held every log line, so aggregation was done. But without indexing and a query tool, it was just a very large folder.

Common platforms include the Elastic Stack (Elasticsearch and Kibana), OpenSearch with OpenSearch Dashboards, Grafana Loki with Grafana, and managed services such as Amazon CloudWatch Logs, Azure Monitor Logs and Google Cloud Logging. Splunk, Datadog and New Relic offer the same as paid products.

> Aggregation answers where the logs go. Centralized logging answers how fast you can find the one line that matters.

---

## 2. What a Logging Platform Must Do

- **Ingest:** accept thousands of lines per second from every agent and stay up during traffic spikes.
- **Store:** keep logs compressed and safe, often on object storage like S3 for low cost.
- **Index:** organise data so that a query does not read everything. What gets indexed decides speed and cost.
- **Search:** filter by service, level, time and any field, then follow one request across services.
- **Alert:** page someone when an error pattern appears, not only when a metric moves.
- **Control access:** teams see their own logs; sensitive logs like payments or auth need tighter rules and an audit trail.
- **Retain and delete:** keep logs as long as you need and no longer. Log Retention gets its own topic shortly.

> **Note**
> 
> A central log store is also a central copy of every secret that ever slipped into a log. Mask card numbers, OTPs and tokens in the agent, and restrict who can query sensitive namespaces.

---

## 3. The Architecture

Whatever product you pick, a centralized logging platform has the same shape.

![Centralized logging architecture in two rows. Top row: agents, Fluent Bit on each node, send to an optional buffer such as Kafka for spikes, shown in grey, which feeds the ingest tier that indexes and compresses, highlighted in yellow. Bottom row: storage, an index plus chunks in S3, highlighted in yellow, is read by the query tier, Grafana or Kibana, which serves people and alerts for search and pages, shown in black.](../images/monitoring-logging-centralized-logging/1796024229996-571610582.png)

*Writes flow down the left side of the platform, reads come from the right. Each tier scales on its own.*

- **Agents:** the Fluent Bit or OpenTelemetry Collector setup from the last topic.
- **Buffer:** large companies often put Kafka in front of the platform, so a slow backend never pushes back on applications.
- **Ingest tier:** Loki distributors and ingesters, or Elasticsearch ingest nodes, which check, index and batch the data.
- **Storage:** recent data on fast disks, older data in object storage, depending on the product.
- **Query tier:** the UI and API people use, plus a rule engine that runs log based alerts.

---

## 4. Full Text or Labels: Two Ways to Index

The biggest design choice is what gets indexed. It decides how fast searches are and how big the bill is.

![Two side by side approaches. Left: Grafana Loki, highlighted in yellow, indexes labels only, stores compressed chunks in cheap object storage, and scans those chunks at query time, which is cheap as long as you narrow by labels first, shown in black. Right: Elasticsearch and OpenSearch index every word and field, building a large inverted index on fast disks, so any search is fast but storage and RAM cost more, shown in grey.](../images/monitoring-logging-centralized-logging/1796024230721-751698385.png)

*Elasticsearch pays at write time to make every search fast. Loki pays at query time to keep storage cheap.*

| Platform | Indexing | Query language | Best fit |
|---|---|---|---|
| Elasticsearch or OpenSearch | Full text, every field | KQL, Lucene, Query DSL, PPL on OpenSearch | Free text search, security analytics |
| Grafana Loki | Labels only, chunks in object storage | LogQL | Kubernetes teams on Grafana, cost first |
| Amazon CloudWatch Logs | Managed by AWS | Logs Insights query syntax | AWS heavy setups, Lambda and ECS |
| Azure Monitor Logs | Log Analytics workspace | KQL (Kusto) | Azure and AKS |
| Google Cloud Logging | Managed by Google | Logging query language, Log Analytics SQL | GKE and Cloud Run |
| Splunk, Datadog | Managed SaaS | SPL, Datadog search | Teams paying to avoid running it |

Nakul's team chose Loki. They already used Grafana for metrics, most queries started from a namespace and app anyway, and storing about 300 GB a day of logs in S3 cost far less than keeping it on Elasticsearch data nodes.

---

## 5. Setting Up Loki With S3

Production clusters usually install Loki with the `grafana/loki` Helm chart. Underneath, the chart renders a Loki config like this one. Here is the core of a single binary setup that stores chunks and the index in S3.

```yaml
auth_enabled: false

server:
  http_listen_port: 3100

common:
  path_prefix: /var/lib/loki
  replication_factor: 1
  ring:
    kvstore:
      store: inmemory
  storage:
    s3:
      region: ap-south-1
      bucketnames: payapp-loki-chunks

schema_config:
  configs:
    - from: 2026-01-01
      store: tsdb
      object_store: s3
      schema: v13
      index:
        prefix: index_
        period: 24h

compactor:
  working_directory: /var/lib/loki/compactor
  retention_enabled: true
  delete_request_store: s3

limits_config:
  retention_period: 720h
```

*A minimal Loki config: S3 for storage, the TSDB index with schema v13, and 30 day retention run by the compactor.*

- **http_listen_port: 3100:** Loki's default HTTP port, where agents push and Grafana queries.
- **common.storage.s3:** where chunks and index files live. Credentials come from an IAM role, never from this file.
- **schema_config:** `tsdb` with `v13` is the current recommended index format. The `from` date lets you change schema later without breaking old data.
- **compactor and retention_period:** the compactor deletes data older than 720 hours, which is 30 days.
- **auth_enabled: false:** single tenant mode. Turn it on when several teams need separate tenants.

```bash
kubectl -n logging get pods -l app.kubernetes.io/name=loki
kubectl -n logging port-forward svc/loki 3100:3100 &
curl -s http://localhost:3100/ready
```

*Check that Loki is up and ready to accept writes.*

```plaintext
NAME     READY   STATUS    RESTARTS   AGE
loki-0   2/2     Running   0          6m
ready
```

This is the output on an EKS cluster with the chart in single binary mode; pod names change with the deployment mode. At higher volumes the chart's simple scalable or microservices modes split Loki into separate read, write and backend parts.

---

## 6. Searching and Alerting on Logs

Each platform has its own query language, but the questions are the same: which service, which level, what time, what pattern.

#### LogQL in Grafana Loki

```plaintext
{namespace="payments", app="upi-gateway"} |= "handshake" | json | level="error"

sum by (app) (count_over_time({namespace="payments"} | json | level="error" [5m]))
```

*The first query finds error lines mentioning handshake. The second turns logs into a count of errors per app over 5 minutes.*

Labels in the braces pick the streams, so Loki reads only those chunks. Then `|=` filters text, `json` extracts fields and `level="error"` filters on a field. Always start with labels; a query on `{namespace=~".+"}` scans everything.

#### The same idea elsewhere

```plaintext
service.name : "upi-gateway" and log.level : "error" and message : "handshake"
```

*KQL in Kibana or OpenSearch Dashboards.*

```plaintext
fields @timestamp, service, msg
| filter level = "error" and service = "upi-gateway"
| stats count(*) as errors by bin(5m)
```

*CloudWatch Logs Insights.*

#### Alerting on a log pattern

Loki's ruler runs LogQL on a schedule, with rule files in the same format as Prometheus alerting rules.

```yaml
groups:
  - name: payments-logs
    rules:
      - alert: UpiGatewayErrorSpike
        expr: |
          sum(count_over_time({namespace="payments", app="upi-gateway"} | json | level="error" [5m])) > 200
        for: 5m
        labels:
          severity: page
        annotations:
          summary: UPI gateway logged over 200 errors in 5 minutes
```

*Page when the UPI gateway logs more than 200 errors in 5 minutes, for 5 minutes in a row.*

> 💡 **Metrics first, logs for the why**
> 
> Log based alerts are useful for patterns that have no metric yet, like a specific bank error code. But counting log lines is more expensive than a counter. Once a log alert proves useful, add a real metric for it and keep the logs for explaining why it fired.

---

## 7. Nakul's Friday, Replayed Properly

Over the next month Nakul moved the team from a bucket of gzip files to a real platform.

1. **Pick the platform:** Loki with S3, because Grafana was already the team's home screen.
2. **Point the agents:** Fluent Bit kept its DaemonSet; only the output changed from S3 files to Loki.
3. **Design labels:** `namespace`, `app` and `env` only. Request IDs and user IDs stayed in the log body.
4. **Lock down access:** payments namespaces visible only to the payments team and on call SREs through Grafana folder and data source permissions.
5. **Add log alerts:** the UPI gateway error spike rule, plus one for TLS handshake errors toward partner banks.
6. **Practise:** a game day where someone breaks a staging service and the on call engineer must find the cause only from Grafana.

Two months later a different partner bank rotated a certificate. The TLS alert fired 4 minutes after the first failure. Nakul opened the linked Grafana panel, ran one LogQL query that came back in about 3 seconds, saw the bank name in the error and called the partner. Failed payments stopped at a few hundred instead of 41,000.

---

## 8. Common Myths

**✅ Pros**

- Reality: logs in a bucket are aggregated, not centralized, until you can search them quickly.
- Reality: Loki and Elasticsearch trade cost and speed differently; pick by your query habits.
- Reality: log alerts are good for patterns, but metrics are cheaper for counts and rates.
- Reality: a central store needs access control, because it holds the most sensitive data you have.

**❌ Cons**

- Myth: once logs are in S3, centralized logging is done.
- Myth: one logging tool is best for every team.
- Myth: log based alerts can replace metrics.
- Myth: logs are just debugging text, so everyone can read all of them.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| High cardinality labels in Loki | Millions of streams, slow queries, rejected writes | Labels for service, namespace and env only |
| Queries with no label or time filter | Huge scans, timeouts and high cost | Start with labels and a short time range |
| Letting Elasticsearch map every random field | Mapping explosion and unstable clusters | Use agreed field names and explicit mappings |
| No retention setting | Storage and bills grow forever | Set retention per tenant or index from day one |
| Everyone can query everything | Payment and auth data exposed internally | Restrict by team, mask secrets at the agent |

---

## 10. Interview Questions on This Topic

These come up in SRE and platform rounds, often as a design question.

| Question | What a strong answer includes |
|---|---|
| What is centralized logging? | One platform to ingest, store, index, search, alert and control access on all logs |
| How is Loki different from Elasticsearch? | Labels only index with chunks in object storage versus full text inverted index |
| How would you design logging for 50 microservices on Kubernetes? | DaemonSet agents, buffer, backend choice, labels, retention, access control |
| How do you keep logging costs down? | Drop noise at the edge, low cardinality labels, retention tiers, metrics for counts |
| Can you alert on logs? | Yes, with Loki ruler, OpenSearch alerting or CloudWatch metric filters, but prefer metrics where possible |

#### A weak answer and a strong one

> Centralized logging means we use ELK so all logs are in Kibana and we can search them.

> Centralized logging is the platform behind the agents: it ingests, stores, indexes and lets us search and alert on every log. We run Fluent Bit as a DaemonSet into Loki with S3 storage, labels only for namespace, app and env, and 30 day retention through the compactor. I picked Loki over Elasticsearch because our queries start from an app and cost mattered more than free text search. A TLS error alert now catches partner bank issues in minutes.

The strong answer explains the trade off, shows real settings and ends with a measurable result.

---

## 11. Try This Today

Run a tiny Loki and Grafana on your laptop with Docker, free. Use a Linux shell or WSL so `date +%s%N` works.

- **Start both:** `docker network create logs`, then `docker run -d --name loki --network logs -p 3100:3100 grafana/loki:3.5.0` and `docker run -d --name grafana --network logs -p 3000:3000 grafana/grafana:12.0.0`.
- **Push a log line:** `curl -s -X POST http://localhost:3100/loki/api/v1/push -H "Content-Type: application/json" --data-raw '{"streams":[{"stream":{"app":"demo"},"values":[["'"$(date +%s%N)"'","level=error msg=payment_timeout"]]}]}'`
- **Query it:** `curl -G -s http://localhost:3100/loki/api/v1/query_range --data-urlencode 'query={app="demo"}'` and find your line in the JSON.
- **Use Grafana:** open `http://localhost:3000`, log in as admin with password admin, add a Loki data source at `http://loki:3100` and run `{app="demo"} | logfmt | level="error"` in Explore.

---

## 12. Key Takeaways

- Centralized logging is the platform at the end of the pipe: ingest, store, index, search, alert and control access.
- Logs sitting in a bucket are aggregated, not centralized, until people can search them in seconds.
- Elasticsearch and OpenSearch index everything for fast free text search; Loki indexes only labels for cheaper storage.
- Keep labels low cardinality, start queries with labels and time, and set retention from day one.
- Use log alerts for patterns, metrics for counts, and protect the central store like production data.
- Next up is **Correlation IDs**, which shows how one ID passed between services lets you follow a single request through all these centralized logs.
