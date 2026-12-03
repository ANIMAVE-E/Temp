# Kibana / OpenSearch Dashboards

*Monitoring & Logging › ELK / OpenSearch Stack*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-kibana-opensearch-dashboards

Amaira was the only SRE at an edtech company in Hyderabad that ran online mock exams. On result day about 3 lakh students logged in within two hours to check their scores. Some saw an error page, and every one of those students wrote to support. The 40 person support team had no way to look anything up, so each ticket became a message in the engineering Slack channel: "Student 48213 says the result page failed, can someone check?"

The logs were already in Elasticsearch, parsed into clean fields by Logstash. But the only way in was `curl` against port 9200 with JSON queries, and only three engineers knew how to write them. Each lookup took about 10 minutes. By 2 PM the backlog was 300 tickets, and the engineers who should have been fixing the actual bug were answering lookups instead.

What was missing was not data. It was a screen that let non engineers ask the data questions safely. That screen is Kibana, or its open source cousin OpenSearch Dashboards.

![Map of this topic. At the top is Kibana / OpenSearch Dashboards. Below it are six parts: what they are, one UI and two families. How they work, a UI over the cluster. Searching logs with data views and KQL. Charts and dashboards with Lens, panels and alerts. Access and code with spaces, tenants and exports. And interview questions, what they really ask.](../images/monitoring-logging-kibana-opensearch-dashboards/1796023966129-123338596.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Kibana and OpenSearch Dashboards Are

> 💡 **In one line**
> 
> Kibana and OpenSearch Dashboards are web applications that sit on top of an Elasticsearch or OpenSearch cluster and let people search logs, build charts and dashboards, and set alerts from a browser, without writing raw queries.

**Kibana** is made by Elastic and is the K in the ELK stack. In 2021 Elastic changed the licence of Elasticsearch and Kibana, and AWS led a fork of the last Apache 2.0 versions (7.10.2). That fork became **OpenSearch** and **OpenSearch Dashboards**, now run by the OpenSearch Software Foundation under the Linux Foundation.

Both started from the same code, so the screens feel familiar: Discover for raw logs, visualisations, dashboards, a time picker in the top corner. They have drifted apart since, and you must use the matching pair. Kibana talks only to Elasticsearch, and OpenSearch Dashboards talks only to OpenSearch. Amazon OpenSearch Service ships OpenSearch Dashboards for you; Elastic Cloud ships Kibana.

---

## 2. How They Work Under the Hood

The most important thing to understand is what these tools do *not* do. They do not collect logs and they do not store them.

![Flow from top to bottom: a browser used by the support team and engineers talks to the Kibana or Dashboards server on port 5601, which builds the queries, highlighted in yellow. The server sends them to Elasticsearch or OpenSearch on port 9200, which runs the search. The cluster holds two things side by side: log indices such as results-api-2026.11.28, and saved objects, the dashboards and data views.](../images/monitoring-logging-kibana-opensearch-dashboards/1796023968648-572303509.png)

*The UI only builds queries. The data, and even the dashboards themselves, live in the cluster.*

- **Server:** a Node.js process that serves the web app on port 5601 and turns every click into Elasticsearch or OpenSearch queries and aggregations.
- **Cluster:** does the real work: searching, counting and grouping. A slow dashboard is almost always a slow query on the cluster.
- **Saved objects:** dashboards, visualisations, data views and saved searches are stored as documents in system indices, `.kibana` for Kibana and `.opensearch_dashboards` for OpenSearch Dashboards.

This is why the Kibana server can be restarted or replaced without losing a single dashboard, and why "Kibana shows no data" is almost never a Kibana problem.

---

## 3. Connecting to the Cluster

Both tools are configured with one YAML file. Here is Amaira's Kibana config for an Elasticsearch cluster with security turned on.

```yaml
server.host: "0.0.0.0"
server.port: 5601
server.publicBaseUrl: "https://logs.examprep.in"
elasticsearch.hosts:
  - "https://es01.internal:9200"
  - "https://es02.internal:9200"
elasticsearch.ssl.certificateAuthorities:
  - "/etc/kibana/certs/ca.crt"
logging.root.level: info
```

*/etc/kibana/kibana.yml. server.host 0.0.0.0 listens on all interfaces; put it behind a load balancer or reverse proxy with HTTPS.*

```bash
sudo /usr/share/kibana/bin/kibana-keystore add elasticsearch.serviceAccountToken
sudo /usr/share/kibana/bin/kibana-keystore add xpack.encryptedSavedObjects.encryptionKey
sudo systemctl restart kibana
```

*Secrets go into the Kibana keystore, not the YAML file. The service account token comes from the elastic/kibana service account in Elasticsearch.*

The OpenSearch Dashboards version looks almost the same, with `opensearch` in place of `elasticsearch`.

```yaml
server.host: "0.0.0.0"
server.port: 5601
opensearch.hosts:
  - "https://os01.internal:9200"
opensearch.ssl.verificationMode: full
opensearch.ssl.certificateAuthorities:
  - "/etc/opensearch-dashboards/certs/root-ca.pem"
opensearch.username: "kibanaserver"
opensearch_security.multitenancy.enabled: true
```

*/etc/opensearch-dashboards/opensearch_dashboards.yml. The password for the kibanaserver user goes into opensearch-dashboards-keystore.*

To check that the server is healthy, ask its status API. On Amaira's Kibana 9 server the summary looks like this.

```bash
curl -s -H "Authorization: ApiKey $KIBANA_API_KEY" https://logs.examprep.in/api/status | jq '.status.overall'
```

```plaintext
{
  "level": "available",
  "summary": "All services and plugins are available"
}
```

---

## 4. Searching Logs: Data Views, Discover and KQL

Before you can search, you tell the UI which indices to read. Kibana calls this a **data view** (it was called an index pattern before Kibana 8). OpenSearch Dashboards still calls it an **index pattern**. It is a name like `results-api-*` plus the time field, almost always `@timestamp`.

You can click through Stack Management in Kibana or Dashboards Management in OpenSearch Dashboards, or create it with the API so every environment gets the same setup.

```bash
curl -s -X POST "https://logs.examprep.in/api/data_views/data_view" \
  -H "kbn-xsrf: true" \
  -H "Content-Type: application/json" \
  -H "Authorization: ApiKey $KIBANA_API_KEY" \
  -d '{"data_view":{"title":"results-api-*","name":"Results API logs","timeFieldName":"@timestamp"}}'
```

*Kibana write APIs require the kbn-xsrf header. OpenSearch Dashboards uses osd-xsrf instead.*

Then comes **Discover**, the screen people live in. Pick the data view, set the time range, and type a query in the search bar. The default language is **KQL** (Kibana Query Language); OpenSearch Dashboards calls its version **DQL**, with nearly identical syntax.

| Question from support | KQL or DQL query |
|---|---|
| What happened to student 48213? | user.id : 48213 |
| Which requests failed? | http.response.status_code >= 500 |
| Errors only on the results API | service.name : "results-api" and log.level : "error" |
| Ignore health checks | not url.path : "/healthz" |
| Any result page URL | url.path : /api/results/* |

Both tools also offer a piped language for heavier questions: **ES|QL** in Kibana and **PPL** in OpenSearch Dashboards.

```plaintext
FROM results-api-*
| WHERE http.response.status_code >= 500
| STATS errors = COUNT(*) BY host.name
| SORT errors DESC
```

*ES|QL in Kibana Discover: count errors per host, worst first.*

```plaintext
source = results-api-*
| where http.response.status_code >= 500
| stats count() as errors by host.name
| sort - errors
```

*PPL in OpenSearch Dashboards: the same question.*

---

## 5. Charts, Dashboards and Alerts

A search answers one question once. A dashboard answers the same questions every day. In Kibana you build charts with **Lens**, a drag and drop editor. OpenSearch Dashboards offers the Visualize app and the newer VisBuilder.

![From question to alert, in two rows. First row from left to right: a data view, which picks the indices and time field. Then Discover, where you search with KQL, highlighted in yellow. Then a Lens chart of errors per minute, also highlighted. Second row: a dashboard puts charts and filters together, and then an alert rule notifies people when errors spike.](../images/monitoring-logging-kibana-opensearch-dashboards/1796023974898-387244454.png)

*Most teams follow this path: explore in Discover, save what is useful, then automate the watching.*

Here is how Amaira built the result day dashboard in about an hour.

1. **Errors over time:** a Lens bar chart of count by `@timestamp`, split by `http.response.status_code`.
2. **Worst endpoints:** a table of the top 10 `url.path` values filtered to status 500 and above.
3. **Slow requests:** a line chart of the 95th percentile of `event.duration`.
4. **Student lookup:** a saved Discover search showing time, user ID, path, status and message columns.
5. **Controls:** a dropdown filter for `service.name` so one dashboard covers every service.
6. **Alert:** a rule that fires when 5xx responses exceed 200 in 5 minutes.

Kibana alerting rules and OpenSearch Dashboards alerting monitors both run queries on a schedule and send notifications. Which channels you get, such as Slack, email or webhooks, depends on the product and, for Kibana, on your Elastic subscription.

> **Note**
> 
> Every panel on a dashboard is a separate query. A dashboard with 30 panels over 30 days of data sends 30 heavy aggregations each time someone opens it. Keep default time ranges short, such as the last 15 minutes or 24 hours.

---

## 6. Access Control and Dashboards as Code

Opening logs to 40 support agents means deciding what they may see. Logs can hold phone numbers and email IDs, so read only, scoped access matters.

- **Kibana spaces:** separate areas with their own dashboards and data views, for example a Support space and an Engineering space.
- **Kibana roles:** combine index privileges in Elasticsearch, such as read on `results-api-*`, with feature privileges per space, such as read on Dashboards and Discover only.
- **OpenSearch tenants:** with the security plugin, saved objects can be private, global or shared within a custom tenant, and roles control index access.

Dashboards clicked together by hand get lost or edited by mistake. Teams export them as NDJSON files and keep them in Git, then import them into staging and production.

```bash
curl -s -X POST "https://logs.examprep.in/api/saved_objects/_export" \
  -H "kbn-xsrf: true" \
  -H "Content-Type: application/json" \
  -H "Authorization: ApiKey $KIBANA_API_KEY" \
  -d '{"type":["dashboard"],"includeReferencesDeep":true}' > dashboards.ndjson
wc -l dashboards.ndjson
```

*includeReferencesDeep also exports the visualisations and data views each dashboard uses.*

```plaintext
15 dashboards.ndjson
```

*Sample output: one line per saved object, plus one summary line at the end.*

Importing uses `POST /api/saved_objects/_import` with the file as a form upload. OpenSearch Dashboards has the same export and import endpoints with the `osd-xsrf` header.

---

## 7. Kibana and OpenSearch Dashboards Side by Side

|  | Kibana | OpenSearch Dashboards |
|---|---|---|
| Works with | Elasticsearch only | OpenSearch only |
| Licence | Elastic licences, with an AGPL option added in 2024 | Apache 2.0 |
| Search languages | KQL, Lucene, ES\|QL | DQL, Lucene, PPL, SQL |
| Chart builder | Lens | Visualize, VisBuilder |
| Separating teams | Spaces | Tenants via the security plugin |
| Default port | 5601 | 5601 |
| Managed option | Elastic Cloud | Amazon OpenSearch Service |

---

## 8. Common Myths

**✅ Pros**

- Reality: the data lives in the cluster; the UI only sends queries to it.
- Reality: dashboards are saved objects you can export to Git and import anywhere.
- Reality: with spaces or tenants and read only roles, non engineers can safely search logs.
- Reality: they share history but are separate products that only talk to their own cluster.

**❌ Cons**

- Myth: Kibana stores the logs, so a Kibana restart loses data.
- Myth: dashboards can only be built by clicking and cannot be versioned.
- Myth: giving support teams log access is always a security risk.
- Myth: Kibana and OpenSearch Dashboards are the same tool and work with either cluster.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Wrong time range | Discover shows no results and people blame the pipeline | Check the time picker first, then the data view's time field |
| Data view on * for everything | Slow searches and confusing mixed fields | One data view per log family, like results-api-* |
| Kibana open to the internet with no login | Anyone can read logs full of personal data | Turn on security, put it behind HTTPS and SSO |
| Dashboards defaulting to 90 days | Every open hits the cluster with huge aggregations | Default to 15 minutes or 24 hours |
| Building dashboards only by hand | One wrong click breaks them and nobody knows what changed | Export saved objects to Git |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does Kibana actually do? | UI on port 5601, builds queries, stores nothing but saved objects in .kibana indices |
| Kibana or OpenSearch Dashboards? | 2021 fork, each works only with its own cluster, licence and managed options |
| Discover shows no data. How do you debug? | Time range, data view pattern and time field, then query the index directly |
| How do you give support teams safe access? | Spaces or tenants, read only roles on specific indices, SSO |
| How do you version dashboards? | Saved objects export as NDJSON in Git, import through the API in CI |

#### A weak answer and a strong one

> Kibana is a tool to see logs from Elasticsearch in graphs.

> Kibana is the web UI on port 5601 that turns clicks into Elasticsearch queries. It stores no log data, only saved objects like dashboards and data views in .kibana system indices. We used data views per service, KQL in Discover and a Lens dashboard for 5xx rates, gave support a read only space, and kept dashboards in Git through the saved objects export API. With OpenSearch the same ideas apply through OpenSearch Dashboards and tenants.

The strong answer shows the architecture, the daily workflow, the access model and the operational habit. It also shows the candidate knows both families.

---

## 11. Try This Today

Everything here is free and runs on a laptop with Docker and about 4 GB of free RAM.

1. Run Elastic's local setup script with `curl -fsSL https://elastic.co/start-local | sh`. It starts Elasticsearch and Kibana in Docker on localhost with a trial licence that falls back to the free Basic tier.
2. Open `http://localhost:5601`, log in with the credentials the script printed, and add the Sample web logs data set from the home page.
3. In Discover, pick the sample logs data view and try `response : 503`, then `geo.src : "IN" and extension : "zip"`.
4. Build a Lens bar chart of count over time split by `response`, and save it to a new dashboard.
5. Export that dashboard with the saved objects API and open the NDJSON file to see how it is stored.

On the next result day, Amaira's support team opened the Support space, typed the student ID into the saved lookup search and answered most tickets in under a minute. The engineering channel went quiet. The dashboard showed 5xx errors on only one path, `/api/results/pdf`, and the alert fired 4 minutes after the spike began, so the engineers fixed the PDF service in 25 minutes instead of losing the afternoon to lookups.

> 💡 **Why it worked**
> 
> The data had been in Elasticsearch all along. Amaira changed who could ask it questions and how quickly, with saved searches, one dashboard and a read only space.

---

## 12. Key Takeaways

- Kibana and OpenSearch Dashboards are web UIs on port 5601 over Elasticsearch and OpenSearch.
- They store no log data; dashboards and data views are saved objects inside the cluster.
- Data views or index patterns choose the indices; Discover with KQL or DQL finds the events.
- Lens or Visualize turn searches into dashboards, and alert rules watch them for you.
- Spaces or tenants, read only roles and saved object exports in Git keep it safe and repeatable.
- Next up is **Beats (Filebeat, Metricbeat)**, which covers the lightweight agents that collect logs and metrics on every server and feed this whole stack.
