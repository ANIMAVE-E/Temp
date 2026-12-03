# Log Visualization

*Monitoring & Logging › ELK / OpenSearch Stack*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-log-visualization

Anika was a platform engineer at a logistics company in Chennai with about 300 parcel hubs. Every hub scanned barcodes through one service, and every scan wrote a log line to Elasticsearch. Each morning the operations head asked the same question in Slack: how did the hubs do yesterday? Anika ran five searches in Discover, copied the counts into a message and posted screenshots. It took about 45 minutes, every single day.

Then a hub on the city edge, CHN-07, started logging `barcode scan timeout`. Twenty a day became 300, then 900, then 2,100 over six days. The errors were all in Elasticsearch, but the morning searches only looked at totals across all hubs, and 2,100 timeouts in 3 million scans did not stand out. By the time a manager called, 1,800 parcels had missed their delivery slot. The data had been there all week. Nobody could see it.

![Map of this topic. A black header node says Log Visualization and points to six parts. Logs into pictures, trends and top lists. Grafana and OpenSearch, the same idea in other tools. How a chart is built, aggregations inside. Dashboards as code, export, review and import. Picking the chart, question first. And interview questions, what they really ask.](../images/monitoring-logging-log-visualization/1796026271686-353480656.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Log Visualization Actually Is

> 💡 **In one line**
> 
> Log visualization turns millions of log lines into charts, tables and dashboards built from aggregations, such as errors per hour or the top failing hubs, so that trends and outliers are visible at a glance instead of hidden inside search results.

A search answers one question at one moment. A chart answers it continuously and shows change over time, which is where most problems first appear. In the ELK and OpenSearch world you build charts in **Kibana** (mostly with the Lens editor), in **OpenSearch Dashboards**, or in **Grafana** using Elasticsearch or OpenSearch as a data source.

Log charts do not replace metrics from Prometheus. They shine where logs carry detail metrics do not: the error message, the hub id, the customer tier, the API path. Counting those fields over time is exactly what Anika needed.

---

## 2. How a Chart Is Built From Logs

Kibana never ships raw log lines to your browser to draw a chart. Each panel sends an aggregation query, the cluster counts on every shard in parallel, and only the buckets come back.

![How one chart is built, in two rows. First row: a data view for app-logs-star, then a Lens panel asking for a count per hour, then the aggregation, a date histogram plus terms, highlighted in yellow. Second row: Elasticsearch counts per shard, then buckets, a few numbers, highlighted in yellow, and finally in black the chart, stacked bars.](../images/monitoring-logging-log-visualization/1796026277193-697280886.png)

*Millions of lines go in, a few hundred numbers come out, and only those reach the browser.*

This is roughly the query behind a stacked bar chart of log levels per hour. You can see the real one for any panel under *Inspect* then *Requests* in Kibana.

```json
{
  "size": 0,
  "query": {
    "bool": {
      "filter": [
        { "range": { "@timestamp": { "gte": "now-24h" } } },
        { "term": { "service.name": "scan-service" } }
      ]
    }
  },
  "aggs": {
    "per_hour": {
      "date_histogram": { "field": "@timestamp", "fixed_interval": "1h", "time_zone": "Asia/Kolkata" },
      "aggs": {
        "by_level": { "terms": { "field": "log.level", "size": 3 } }
      }
    }
  }
}
```

*hist.json. date_histogram makes one bucket per hour in IST, and terms splits each hour by log level.*

```bash
curl -s -X POST 'http://localhost:9200/app-logs-prod/_search?filter_path=aggregations' \
  -H 'Content-Type: application/json' -d @hist.json
```

The first two hourly buckets from Anika's cluster, trimmed; your counts will differ:

```plaintext
{"aggregations":{"per_hour":{"buckets":[
{"key_as_string":"2026-11-18T09:00:00.000+05:30","key":1794972600000,"doc_count":48211,
 "by_level":{"buckets":[{"key":"INFO","doc_count":46102},{"key":"WARN","doc_count":1740},{"key":"ERROR","doc_count":369}]}},
{"key_as_string":"2026-11-18T10:00:00.000+05:30","key":1794976200000,"doc_count":131954,
 "by_level":{"buckets":[{"key":"INFO","doc_count":127330},{"key":"WARN","doc_count":3812},{"key":"ERROR","doc_count":812}]}}]}}}
```

> **Note**
> 
> Every bar on a chart is a bucket count. If the field is not mapped as keyword, date or a number, it cannot be bucketed, which is why good indexing comes before good charts.

---

## 3. Picking the Right Chart

Start from the question, not from the chart gallery. These cover most log dashboards:

| Question | Chart | Aggregation underneath |
|---|---|---|
| Are errors rising right now? | Line or bar over time | date_histogram with count |
| Which levels or services are noisy? | Stacked bar over time | date_histogram split by terms |
| Which hubs or endpoints fail most? | Horizontal bar or table, top 10 | terms on a keyword field |
| What are the most common errors? | Table with counts | terms on error.type or a message keyword |
| How slow are requests? | Line of 95th percentile | percentiles on duration_ms |
| Where are users failing? | Map | geo_point field with a grid or region layer |

Avoid pie charts with more than four or five slices; small slices are impossible to compare. Prefer rates or percentages next to raw counts, because 2,100 errors means little without the 3 million scans around it.

---

## 4. Building the Panels in Kibana

In Kibana 8 and 9 you create a dashboard, add a panel and Lens opens. You drag a field onto the canvas and Lens suggests a chart. The important choices are:

- **Data view:** points at `app-logs-*` and names `@timestamp` as the time field, so the dashboard time picker works.
- **Breakdown:** split by a keyword field such as `hub.id` and keep the top 10, so one bad hub gets its own colour.
- **Formula:** Lens formulas like `count(kql='log.level : "ERROR"') / count()` turn counts into an error rate.
- **Reference line:** a fixed line at a known limit, such as a 1% error rate, makes a breach obvious.
- **Dashboard filters:** the time picker and filter bar apply to every panel at once, so one click narrows the whole page to CHN-07.

---

## 5. Grafana and OpenSearch Dashboards

OpenSearch Dashboards has a *Visualize* app with line, area, bar, data table, TSVB and Vega charts, and dashboards that work the same way. Many teams also chart logs in Grafana next to their Prometheus panels. A provisioned Elasticsearch data source looks like this:

```yaml
apiVersion: 1
datasources:
  - name: App logs
    type: elasticsearch
    access: proxy
    url: http://elasticsearch:9200
    jsonData:
      index: app-logs-prod
      timeField: "@timestamp"
      logMessageField: message
      logLevelField: log.level
```

*Saved under /etc/grafana/provisioning/datasources/. Grafana has a separate OpenSearch data source plugin for OpenSearch clusters.*

- **access: proxy:** the Grafana server makes the queries, so browsers never talk to the cluster directly.
- **timeField:** the field every time range filter uses.
- **logMessageField and logLevelField:** let the Logs panel and Explore show lines with level colours.

| Tool | Best at | Watch out for |
|---|---|---|
| Kibana Lens | Fast charts on Elasticsearch, formulas, drilldowns | Only reads Elasticsearch |
| OpenSearch Dashboards | Charts and PPL on OpenSearch, open source | Different plugin set from Kibana |
| Grafana | Logs and metrics side by side on one dashboard | Log query editing is less rich than Kibana |

---

## 6. Dashboards as Code

A dashboard someone built by hand in production is one accidental click away from being lost. Kibana stores dashboards, Lens panels and data views as **saved objects**, which you can export to an NDJSON file, keep in Git and import anywhere.

```bash
#!/usr/bin/env bash
set -euo pipefail
KIBANA="${KIBANA_URL:-http://localhost:5601}"
AUTH="Authorization: ApiKey ${KIBANA_API_KEY:?set KIBANA_API_KEY}"
curl -s -X POST "$KIBANA/api/saved_objects/_export" \
  -H 'kbn-xsrf: true' -H "$AUTH" -H 'Content-Type: application/json' \
  -d '{"objects":[{"type":"dashboard","id":"hub-scan-health"}],"includeReferencesDeep":true}' \
  > dashboards/hub-scan-health.ndjson
```

*export.sh. includeReferencesDeep also exports the panels and data view the dashboard depends on.*

```bash
#!/usr/bin/env bash
set -euo pipefail
KIBANA="${KIBANA_URL:?set KIBANA_URL}"
AUTH="Authorization: ApiKey ${KIBANA_API_KEY:?set KIBANA_API_KEY}"
curl -s -X POST "$KIBANA/api/saved_objects/_import?overwrite=true" \
  -H 'kbn-xsrf: true' -H "$AUTH" \
  --form file=@dashboards/hub-scan-health.ndjson
```

*import.sh, run by CI after the pull request is merged. OpenSearch Dashboards uses the same paths with an osd-xsrf header.*

A successful import prints a short JSON summary:

```plaintext
{"successCount":7,"success":true,"warnings":[],"successResults":[...]}
```

![Dashboards as code in two rows. First row: build in staging with Lens and a dashboard, then export an NDJSON file, highlighted in yellow, then Git with a pull request review. Second row: a CI job calls the import API, highlighted in yellow, and in black, production Kibana with the same dashboard.](../images/monitoring-logging-log-visualization/1796026277934-684616003.png)

*The NDJSON file in Git becomes the source of truth, not whatever someone last clicked in production.*

---

## 7. Anika's Dashboard, Rebuilt

After the CHN-07 incident Anika spent one afternoon replacing the morning screenshots.

1. **Write the questions:** are scan errors rising, which hubs are worst, which errors are most common, are scans getting slower.
2. **Check the fields:** confirmed `hub.id` and `error.type` were keyword fields and `duration_ms` was an integer.
3. **Top row:** an error rate line using a Lens formula with a reference line at 1%, and a stacked bar of log levels per hour.
4. **Middle row:** a top 10 hubs bar chart by error count and a table of the top error types with counts.
5. **Bottom row:** the 95th percentile of `duration_ms` per hour, split by the five busiest hubs.
6. **Ship it as code:** exported the saved objects, opened a pull request and let CI import it into production.
7. **Share it:** pinned the dashboard link in the operations channel with the time picker set to the last 24 hours.

> 💡 **What changed**
> 
> Same logs, same cluster. The 45 minute morning ritual disappeared, and three weeks later a hub in Hosur appeared at the top of the worst hubs chart on its first bad day. A loose scanner cable was fixed before lunch, with about 60 parcels affected instead of 1,800.

---

## 8. Common Myths

**✅ Pros**

- Reality: a dashboard should answer a few written questions; extra panels hide the signal.
- Reality: charts run aggregations on the cluster, so the browser only receives small bucket lists.
- Reality: rates and top N breakdowns reveal outliers that totals hide.
- Reality: dashboards exported to Git can be reviewed, restored and copied between clusters.

**❌ Cons**

- Myth: the more panels a dashboard has, the more useful it is.
- Myth: charting a month of logs downloads every line to your laptop.
- Myth: a total error count across all hubs is enough to spot trouble.
- Myth: dashboards are throwaway UI work that does not need version control.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Charting only totals | One bad hub disappears in the average | Break down by a keyword field, top 10 |
| Pie charts with many slices | Small slices cannot be compared | Use a horizontal bar or a table |
| Raw counts with no context | A traffic spike looks like an error spike | Show an error rate next to the count |
| Splitting by a text field | The chart fails or shows single words | Use the keyword field |
| Very long time range with tiny intervals | Slow panels and too many buckets | Let the interval scale with the time range |
| Editing dashboards only in production | Changes are lost or broken without review | Export to NDJSON, keep it in Git |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does Kibana draw a chart from logs? | Aggregation query, shards count in parallel, buckets back to the browser |
| Which chart for top failing endpoints? | Horizontal bar or table on a terms aggregation of a keyword field |
| Why show rates, not only counts? | Counts move with traffic; rates show real degradation |
| How do you version dashboards? | Saved objects export to NDJSON in Git, import API from CI |
| When would you use Grafana instead of Kibana? | Logs and Prometheus metrics side by side for one team |

#### A weak answer and a strong one

> I make dashboards in Kibana with lots of charts so that everything is visible.

> I start with the questions the team asks, then pick charts: error rate over time with a reference line, top 10 hubs by errors, top error types, and p95 latency. Under the hood each panel is an aggregation, so the fields must be keyword or numeric. Dashboards live in Git as exported saved objects and CI imports them. That setup caught a failing hub on its first bad day instead of after a week.

---

## 11. Try This Today

Use the free sample web logs in a local Kibana, the same lab as the previous lesson. Allow about 30 minutes.

- **Start:** run Elasticsearch and Kibana in Docker, open `http://localhost:5601` and add the Sample web logs data set.
- **Build three panels:** requests over time split by the response code field, a top 10 table of `host`, and a line of the 95th percentile of `bytes`.
- **Add a rate:** write a Lens formula for the share of requests with response 503 and add a reference line.
- **Inspect:** open *Inspect* then *Requests* on one panel and read the aggregation it sent.
- **Export:** use *Stack Management* then *Saved objects* to export your dashboard and open the NDJSON file.

---

## 12. Key Takeaways

- Log visualization turns log fields into counts, trends and top lists, so outliers stand out without searching.
- Every panel is an aggregation such as date_histogram, terms or percentiles, so fields must be mapped well.
- Pick the chart from the question: lines for trends, bars or tables for top N, percentiles for latency.
- Break totals down by keyword fields and show rates, because one bad hub hides inside an average.
- Keep dashboards as exported saved objects in Git and import them with CI.
- Next up is **What is Distributed Tracing?**, which follows a single request across many services when logs alone cannot show where the time went.
