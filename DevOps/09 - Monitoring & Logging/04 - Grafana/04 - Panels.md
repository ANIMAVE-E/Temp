# Panels

*Monitoring & Logging › Grafana*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-panels

Kartik was an SRE at a food delivery startup in Pune that handled about 40,000 orders on a busy evening. The team was proud of its Grafana dashboard called *Checkout Overview*. It had a big graph with 48 coloured lines, one per pod, a latency graph that showed the average in plain numbers like 0.452 with no unit, and an error graph with no colours at all.

One Friday at 9:15 PM, one of the three payment gateways started timing out. Requests through that gateway took 6 seconds instead of 400 milliseconds. But only about 12% of checkouts used that gateway, so the average latency moved from 0.42 to 0.48 and the graph barely twitched. The on call engineer stared at the dashboard for 22 minutes and saw nothing alarming. About 2,700 customers gave up at the payment step, and the business later estimated ₹9 lakh of lost orders. The data was all in Prometheus. The panels hid it.

![Map of this topic. A black header node labelled Panels points to a dashed box with six parts. Yellow: what a panel is, query, transform and display. Yellow: units and thresholds, with overrides and value mappings. White: choosing the type, time series, stat and table. White: panels as code, panel JSON and provisioning. White: queries and transforms, PromQL, legends and reduce. Grey: interview questions, what they really ask.](../images/monitoring-logging-panels/1796023679457-151632058.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Panel Actually Is

> 💡 **In one line**
> 
> A panel is the basic building block of a Grafana dashboard: it runs one or more queries against a data source, optionally transforms the result, and draws it with one visualization type such as a time series graph, a stat, a gauge or a table.

A dashboard is really a list of panels on a grid, plus a time range and some settings. Every graph, number and table you see is a panel.

Every panel has four parts that you set in the panel editor. The **queries** decide which data comes in. The **transformations** reshape it. The **field config** sets units, decimals, colours and thresholds. The **visualization** decides how it is drawn. Get any one wrong and correct data can still mislead the reader.

> A panel should answer one question in under five seconds. If it needs explaining, it needs fixing.

---

## 2. How a Panel Turns a Query into a Picture

Grafana handles panel data in a fixed order.

![Panel data flow in two rows. Top row from left to right: a white Query node, PromQL to Prometheus. A white Data frames node, time and value columns. A yellow Transformations node, reduce, join and rename. An arrow goes down to the bottom row. Bottom row from left to right: a yellow Field config node, units and thresholds. A white Visualization node, time series, stat or table. A black Panel on grid node, 24 columns wide.](../images/monitoring-logging-panels/1796023680336-41898238.png)

*Data flows through the same steps in every panel. Check them one at a time when a panel looks wrong.*

- **Query:** the panel sends each query (A, B, C and so on, called refIds) to its data source for the dashboard time range.
- **Data frames:** the result comes back as data frames, which are simple tables with a time column and one or more value columns plus labels.
- **Transformations:** optional steps run inside Grafana, such as Reduce, Join by field, Organize fields or Filter data by values.
- **Field config:** units, decimals, min and max, thresholds, value mappings and overrides are applied to each field.
- **Visualization:** the chosen panel type draws the result.
- **Grid position:** the dashboard grid is 24 columns wide, and each height unit is 30 pixels. A panel with `w: 12` takes half the width.

While editing, press `e` over a panel to open the editor, `v` to view it full screen, and `i` to open Panel inspect. The inspect drawer has Data, Stats, JSON and Query tabs, so you can see the raw rows, the query time and the exact request sent to Prometheus.

---

## 3. Choosing the Right Visualization

Grafana ships many panel types. A small set covers almost all DevOps dashboards.

| Panel type | Best for | Example |
|---|---|---|
| Time series | Values that change over time | Requests per second, p99 latency, CPU usage |
| Stat | One big current number with colour | Error rate right now, active orders |
| Gauge | One value against a known maximum | Disk used out of 100% |
| Bar gauge | Comparing the same metric across items | Memory used per node |
| Table | Many items with several columns | Gateways with p99, error rate and traffic |
| State timeline | States that change over time | Service up or down, deploy in progress |
| Heatmap | Distribution of values over time | Latency histogram buckets |
| Logs | Raw log lines from Loki or Elasticsearch | Errors from the checkout service |
| Text | Notes and links | Runbook link at the top of the dashboard |

Pick the type by asking what question the panel answers.

![Decision flow for picking a panel type. A yellow question asks: is the question about change over time? Yes leads to a black Time series node, for rates, latency and saturation. No leads to a white question: is it one number right now? Yes leads to Stat or gauge with thresholds. No leads to another white question: comparing many items? Yes leads to Table or bar gauge, sorted worst first. No, a spread, leads to Heatmap for latency buckets.](../images/monitoring-logging-panels/1796023681088-30684014.png)

*Start from the question, not from what looks nice.*

Kartik's 48 line graph broke this rule. The question was "is any part of checkout unhealthy?", which is a comparison across a few items. A table sorted by p99 latency, worst first, would have put the bad gateway on the top row.

---

## 4. Writing the Query Behind a Panel

Most of a panel's value comes from the query. These are the three queries Kartik wrote for the new checkout panels. The metric names come from a standard Prometheus HTTP histogram and counter.

```plaintext
sum by (gateway) (rate(checkout_requests_total{status=~"5.."}[$__rate_interval]))
  / sum by (gateway) (rate(checkout_requests_total[$__rate_interval]))

histogram_quantile(0.99,
  sum by (le, gateway) (rate(checkout_request_duration_seconds_bucket[$__rate_interval])))

sum(rate(checkout_requests_total[$__rate_interval]))
```

*Error ratio per gateway, p99 latency per gateway, and total requests per second.*

- **$__rate_interval:** a built in Grafana variable that picks a safe range for `rate()` based on the scrape interval and the panel's step. It avoids empty graphs when you zoom out.
- **sum by (gateway):** keeps one series per gateway instead of one per pod, so 48 lines become 3.
- **Legend:** set the legend to `{{gateway}}` so each line is named after its label instead of the full series name.
- **Query options:** *Max data points* and *Min interval* control how many points come back. Set Min interval to your scrape interval, for example 15s.

#### Transformations

For the table, Kartik used the p99 and error ratio queries in **Table** format, added the **Join by field** transformation on `gateway`, then **Organize fields** to rename columns and hide the time column. Panel inspect, Data tab, showed this during the incident replay; your numbers will differ.

```plaintext
gateway      p99 latency   error ratio
gateway-b    6.12 s        8.4%
gateway-a    412 ms        0.2%
gateway-c    388 ms        0.1%
```

---

## 5. Units, Thresholds, Value Mappings and Overrides

This is where most dashboards go wrong. The field config lives in the right hand pane of the editor and in the panel JSON under `fieldConfig`.

- **Unit:** tells Grafana what the number means. `s` shows 0.412 as 412 ms. `percentunit` shows 0.084 as 8.4%. `percent` expects 0 to 100. `reqps` adds req/s, and `bytes` scales to KiB, MiB and GiB.
- **Thresholds:** a base colour plus steps. In absolute mode a step at 1.5 turns the value red at 1.5 and above. Percentage mode uses the min and max instead.
- **Value mappings:** turn raw values into words, such as 1 into UP and 0 into DOWN.
- **Overrides:** change settings for only some fields, matched by name, regex or query. Use them to colour one series or give one column a different unit.

```json
{
  "defaults": {
    "unit": "percentunit",
    "decimals": 1,
    "thresholds": {
      "mode": "absolute",
      "steps": [
        { "color": "green", "value": null },
        { "color": "orange", "value": 0.01 },
        { "color": "red", "value": 0.05 }
      ]
    },
    "mappings": [
      { "type": "value", "options": { "0": { "text": "No errors", "color": "green" } } }
    ]
  },
  "overrides": [
    {
      "matcher": { "id": "byName", "options": "p99 latency" },
      "properties": [{ "id": "unit", "value": "s" }]
    }
  ]
}
```

*Field config for the gateway table: error ratio in percent with colour steps at 1% and 5%, and an override that shows the latency column in seconds.*

> **Note**
> 
> Grafana does not guess units. A raw 0.084 means nothing to a tired engineer at 9 PM. Setting the unit takes ten seconds and is the single cheapest improvement you can make to any panel.

---

## 6. Panels as Code: Panel JSON and Provisioning

Every panel is stored as JSON inside the dashboard JSON. You can see it from the panel menu, More, then Inspect and Panel JSON. Here is Kartik's p99 stat panel, trimmed to the important fields.

```json
{
  "type": "stat",
  "title": "Checkout p99 latency",
  "gridPos": { "h": 6, "w": 6, "x": 0, "y": 0 },
  "datasource": { "type": "prometheus", "uid": "prom-main" },
  "targets": [
    {
      "refId": "A",
      "expr": "histogram_quantile(0.99, sum by (le) (rate(checkout_request_duration_seconds_bucket[$__rate_interval])))"
    }
  ],
  "fieldConfig": {
    "defaults": {
      "unit": "s",
      "thresholds": {
        "mode": "absolute",
        "steps": [
          { "color": "green", "value": null },
          { "color": "orange", "value": 0.8 },
          { "color": "red", "value": 1.5 }
        ]
      }
    },
    "overrides": []
  },
  "options": {
    "reduceOptions": { "calcs": ["lastNotNull"], "fields": "", "values": false },
    "colorMode": "background",
    "graphMode": "area"
  }
}
```

*`gridPos` places the panel, `targets` holds the queries, and `reduceOptions` picks which single value a stat shows.*

Teams keep dashboard JSON in Git and load it with file provisioning, so nobody edits production panels by hand. Put this file in `/etc/grafana/provisioning/dashboards/`.

```yaml
apiVersion: 1
providers:
  - name: checkout-dashboards
    orgId: 1
    folder: Checkout
    type: file
    disableDeletion: true
    allowUiUpdates: false
    updateIntervalSeconds: 30
    options:
      path: /var/lib/grafana/dashboards/checkout
```

*Grafana reads every dashboard JSON file in that path and reloads changes every 30 seconds.*

You can also audit panels through the HTTP API with a service account token. This finds panels that have no unit set.

```bash
curl -s -H "Authorization: Bearer $GRAFANA_TOKEN" \
  http://localhost:3000/api/dashboards/uid/checkout-overview \
  | jq -r '.dashboard.panels[] | select(.type != "row") | select(.fieldConfig.defaults.unit == null) | .title'
```

```plaintext
Orders per minute
Pod restarts
```

For a panel that many dashboards need, such as a standard error rate panel, use a **library panel**. It is stored once, and a change to it shows up in every dashboard that uses it.

---

## 7. Kartik's Dashboard, Rebuilt

After the review, Kartik spent one afternoon rebuilding the checkout dashboard with a clear order of steps.

1. **Write the questions first:** is checkout healthy right now, which gateway is worst, and how did it change in the last hour.
2. **Top row of stats:** four stat panels, 6 columns each, for p99 latency, error ratio, requests per second and active orders, all with units and thresholds.
3. **One gateway table:** p99 and error ratio joined by gateway, sorted worst first, with cell colours from thresholds.
4. **Time series below:** p99 per gateway with `{{gateway}}` legends, instead of 48 pod lines.
5. **A text panel at the top:** a link to the payment runbook and the on call channel.
6. **Commit the JSON:** export the dashboard, add it to Git and load it with provisioning.

> 💡 **What changed**
> 
> The data in Prometheus did not change at all. Three weeks later the same gateway slowed down again, and the p99 stat turned red within one minute while the table showed gateway-b on the top row. The on call engineer switched traffic to the other gateways in four minutes, and fewer than 100 orders were affected.

---

## 8. Common Myths

**✅ Pros**

- Reality: a few well chosen panels beat a wall of graphs, because people read the top row first.
- Reality: averages hide the slow minority, so latency panels should show p95 or p99.
- Reality: units, thresholds and legends are part of correctness, not decoration.
- Reality: panel JSON belongs in Git like any other config, so changes are reviewed.

**❌ Cons**

- Myth: more panels means better monitoring.
- Myth: average latency is good enough for a dashboard.
- Myth: colours and units are cosmetic and can wait.
- Myth: dashboards are clicked together in the UI and never versioned.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No unit on the panel | 0.084 could be seconds, percent or anything | Set s, percentunit, bytes or reqps every time |
| One line per pod | 48 lines hide the one that matters | Aggregate with sum by or avg by a useful label |
| Average latency only | A slow gateway disappears in the mean | Show p99 from histogram_quantile |
| Fixed range like [1m] in rate | Gaps or noise when zooming out | Use $__rate_interval |
| percent unit on a 0 to 1 value | 8.4% shows as 0.084% | Use percentunit for ratios |
| Editing provisioned dashboards in the UI | Changes are lost on the next reload | Change the JSON in Git |

---

## 10. Interview Questions on This Topic

Panel questions often come up when an interviewer asks you to design a dashboard for a service.

| Question | What a strong answer includes |
|---|---|
| What is a Grafana panel? | Queries, transformations, field config and a visualization, placed on a 24 column grid |
| Stat versus time series? | Stat shows one reduced value now, time series shows change over time |
| How do you show latency well? | histogram_quantile for p95 or p99, unit s, thresholds tied to the SLO |
| What are overrides? | Field settings applied only to matched fields, by name, regex or query |
| How do you version dashboards? | Dashboard JSON in Git, file provisioning, library panels for shared panels |

#### A weak answer and a strong one

> A panel is a graph on the dashboard. I would add a graph for CPU and one for latency.

> A panel runs queries against a data source, can transform the result, and draws it with a visualization like time series, stat or table. For a checkout service I would put stat panels for p99 latency and error ratio on top with units and SLO thresholds, then a table per gateway sorted worst first. I keep the JSON in Git and load it with provisioning. In one incident an average latency graph hid a slow gateway, so I always use percentiles.

The strong answer names the parts of a panel, picks types for a reason and ends with a real lesson learned.

---

## 11. Try This Today

You can practise panels for free in about 30 minutes, without any real metrics.

- **Start Grafana:** run `docker run -d -p 3000:3000 --name grafana grafana/grafana` and open `http://localhost:3000`, or sign up for the Grafana Cloud free tier.
- **Add test data:** add the built in **TestData** data source. Its Random Walk scenario gives you moving series to play with.
- **Build three panels:** a time series with a legend, a stat with green, orange and red thresholds, and a table using the Reduce transformation.
- **Break and fix:** set the unit to percent and then percentunit on the same value and see the difference.
- **Read the JSON:** press `i` over a panel, open the JSON tab and find `gridPos`, `targets` and `fieldConfig`.

---

## 12. Key Takeaways

- A panel is queries plus transformations plus field config plus one visualization.
- Choose the panel type from the question: trend, single number, comparison or distribution.
- Always set units and thresholds, and use percentiles instead of averages for latency.
- Aggregate with sum by a useful label so a panel shows a few meaningful lines, not dozens.
- Keep panel JSON in Git, load it with provisioning and share common panels as library panels.
- Next up is **Variables**, which lets one dashboard switch between services, environments and gateways from a drop down instead of copying panels.
