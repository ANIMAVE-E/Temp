# Dashboard Best Practices

*Monitoring & Logging › Grafana*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-dashboard-best-practices

Shanaya was the only SRE on the payments team of a food delivery startup in Hyderabad. On the first evening of a Diwali sale, checkout success dropped from 99% to 91% for about 14,000 users an hour. The team opened the dashboard everyone called "Payments Overview". It had 142 panels, took 18 seconds to load, and half of the graphs had no units. One panel showed CPU in cores, the next showed memory in bytes, and a third showed something nobody could explain.

Four engineers scrolled through it on a video call for 22 minutes. The real answer, a payment gateway timing out on one region, sat in panel number 97, below a fold nobody reached. Worse, there were nine copies of the same dashboard in Grafana, each edited by a different person, and two of them were pointing at a Prometheus server that had been shut down in August. After the incident Shanaya was given one week to fix the dashboards properly. This lesson follows what Shanaya did.

![Map of this topic. In the centre is Dashboard Best Practices. Around it are six parts: start from questions, using RED and USE. Layout, is it broken then why. Honest panels, with units and thresholds. Variables, one dashboard for many services. Dashboards as code, with Git and provisioning. And interview questions, what they really ask.](../images/monitoring-logging-dashboard-best-practices/1796025648262-752737269.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Good Dashboard Actually Is

> 💡 **In one line**
> 
> A good dashboard answers one specific question for one specific audience within a few seconds, and every panel on it earns its place by helping answer that question.

A dashboard is not a place to store every metric you collect. Prometheus already stores them, and **Explore** in Grafana lets you query anything on demand. A dashboard is a curated view. During an incident it should tell you in under ten seconds whether users are hurting, and where to look next.

> If a panel would not change what you do during an incident, it probably belongs in Explore, not on the dashboard.

---

## 2. Start From Questions: RED, USE and the Golden Signals

Before adding a single panel, decide what the dashboard must answer. Three well known methods give you a ready made list of questions.

| Method | Signals | Best for | Example question |
|---|---|---|---|
| RED (Tom Wilkie) | Rate, Errors, Duration | Request driven services such as APIs | Is the payment API slower or failing more than usual? |
| USE (Brendan Gregg) | Utilisation, Saturation, Errors | Resources such as CPU, disks, queues, nodes | Is any node out of CPU or memory? |
| Four Golden Signals (Google SRE book) | Latency, Traffic, Errors, Saturation | User facing systems overall | Are users seeing slow or failed checkouts? |

Shanaya used RED for every service dashboard and USE for every infrastructure dashboard. That one decision removed about 60 panels from the old dashboard, because they answered no question on either list.

---

## 3. Layout: The Top Row Answers "Is It Broken?"

People read a dashboard the way they read a page: top left first. Put the most important answer there and let detail flow downwards.

- **Top row:** three or four **stat** panels: request rate, error rate, p99 latency, and an SLO or availability number. Coloured thresholds make it red or green at a glance.
- **Middle:** time series panels for the same signals over time, so you can see when the problem started.
- **Bottom:** collapsed rows for details such as per endpoint latency, dependency calls and resource usage. Collapsed rows do not run their queries until you open them.

Dashboards also need a hierarchy. One dashboard cannot serve everyone, so link them together and let people drill down.

![Dashboard hierarchy from top to bottom: an overview dashboard showing all services as red or green, in black. It links to a service dashboard with the RED signals for one service, highlighted in yellow. The service dashboard links to two places: a resource dashboard with USE signals for pods and nodes, and logs and traces showing the exact failing requests. Both lead to the root cause found, where you fix the issue and annotate the graph, in yellow.](../images/monitoring-logging-dashboard-best-practices/1796025648899-975941315.png)

*Each level answers a narrower question. Dashboard links and data links connect them.*

In Grafana, use **dashboard links** in the settings and **data links** on panels so that clicking a red service jumps to its service dashboard with the same time range and variables. Add **annotations** for deployments, so a spike lines up with the release that caused it.

---

## 4. Panels That Tell the Truth

A panel that looks correct but misleads is worse than no panel. These are the queries Shanaya put in the top row. They assume a standard Prometheus histogram called `http_request_duration_seconds` and a counter called `http_requests_total`.

```plaintext
Request rate (unit: requests/sec, reqps)
sum(rate(http_requests_total{service="$service"}[$__rate_interval]))

Error ratio (unit: Percent (0.0-1.0), percentunit)
sum(rate(http_requests_total{service="$service", status=~"5.."}[$__rate_interval]))
/
sum(rate(http_requests_total{service="$service"}[$__rate_interval]))

p99 latency (unit: seconds, s)
histogram_quantile(0.99, sum by (le) (rate(http_request_duration_seconds_bucket{service="$service"}[$__rate_interval])))
```

*PromQL for the RED top row. Grafana fills in $service and $__rate_interval.*

- **Always set a unit:** in Standard options. Grafana then shows 250 ms instead of 0.25 and 1.2 GiB instead of 1288490188.
- **Use $__rate_interval:** instead of a fixed window like [1m]. Grafana picks a window that is at least four scrape intervals, so graphs do not go blank when you zoom in.
- **Never average percentiles:** Averaging the p99 of five pods gives a number that is not the p99 of anything. Aggregate the histogram buckets with `sum by (le)` first, then take the quantile.
- **Thresholds from your SLO:** If the SLO says 99.5% success, make the error panel turn red above 0.5%, not at some round number someone liked.
- **Show the right panel type:** stat for a current value, time series for trends, bar gauge for comparing a few things, table for a list. Pie charts rarely help during an incident.

---

## 5. Variables and Repeating Rows

The nine copies of Payments Overview existed because each team copied the dashboard and changed the service name by hand. **Template variables** fix that: one dashboard, with a dropdown at the top.

```json
{
  "templating": {
    "list": [
      {
        "name": "datasource",
        "type": "datasource",
        "query": "prometheus"
      },
      {
        "name": "service",
        "type": "query",
        "datasource": { "type": "prometheus", "uid": "${datasource}" },
        "query": "label_values(http_requests_total, service)",
        "refresh": 2,
        "multi": false,
        "includeAll": false
      }
    ]
  }
}
```

*Part of the dashboard JSON. The datasource variable lets the same dashboard work in staging and production.*

- **datasource variable:** stops panels from being tied to one Prometheus. When the old server was shut down, this is what would have saved the two broken copies.
- **label_values():** fills the dropdown from real label values, so new services appear without anyone editing the dashboard.
- **refresh: 2:** reloads the list when the time range changes. A value of 1 reloads only when the dashboard loads.
- **Repeat options:** On a row or panel, set *Repeat by variable* to `service` with Multi value on, and Grafana draws one row per selected service.

> **Note**
> 
> Keep variables few and ordered from broad to narrow, for example datasource, then cluster, then namespace, then service. Each one should filter the next by using the previous variable inside its query.

---

## 6. Dashboards as Code

Dashboards edited by hand in the UI drift. Nobody knows who changed what, and a bad edit at midnight has no undo button. The fix is to keep dashboard JSON in Git and let Grafana load it.

![Dashboards as code flow. Top row from left to right: dashboard JSON committed to Git, then a pull request with review plus a lint script, highlighted in yellow, then a CI pipeline that copies files or runs Terraform. Second row: Grafana provisioning, which reads the folder every minute, in yellow, then a read only dashboard that is the same everywhere with no drift, in black.](../images/monitoring-logging-dashboard-best-practices/1796025649544-395175976.png)

*Changes go through review like application code, and Grafana only shows what is in Git.*

#### Option 1: file provisioning

```yaml
apiVersion: 1

providers:
  - name: payments-dashboards
    orgId: 1
    folder: Payments
    type: file
    disableDeletion: true
    allowUiUpdates: false
    updateIntervalSeconds: 60
    options:
      path: /var/lib/grafana/dashboards/payments
```

*Saved as /etc/grafana/provisioning/dashboards/payments.yaml. Grafana loads every JSON file in the path into the Payments folder.*

`allowUiUpdates: false` means people can still explore and duplicate, but cannot save changes over the provisioned version. `disableDeletion: true` stops a dashboard disappearing from the UI if someone deletes it by mistake.

#### Option 2: Terraform

```hcl
resource "grafana_folder" "payments" {
  title = "Payments"
}

resource "grafana_dashboard" "payments_overview" {
  folder      = grafana_folder.payments.uid
  config_json = file("${path.module}/dashboards/payments-overview.json")
  overwrite   = true
}
```

*Uses the official grafana/grafana Terraform provider. Good when folders, data sources and alerts are already in Terraform.*

#### A small lint check in CI

```bash
#!/usr/bin/env bash
set -euo pipefail

status=0
for f in dashboards/*.json; do
  panels=$(jq '[.. | objects | select(has("gridPos")) | select(.type != "row")] | length' "$f")
  if [ "$panels" -gt 20 ]; then
    echo "FAIL $f has $panels panels, keep it at 20 or fewer"
    status=1
  fi
  no_unit=$(jq -r '.. | objects | select(has("gridPos")) | select(.type == "timeseries" or .type == "stat") | select((.fieldConfig.defaults.unit // "") == "") | .title' "$f")
  if [ -n "$no_unit" ]; then
    while IFS= read -r title; do
      echo "FAIL $f panel \"$title\" has no unit"
    done <<< "$no_unit"
    status=1
  fi
  if ! jq -e '.uid and (.tags | length > 0)' "$f" > /dev/null; then
    echo "FAIL $f needs a fixed uid and at least one tag"
    status=1
  fi
done
[ "$status" -eq 0 ] && echo "All dashboards passed"
exit "$status"
```

*lint-dashboards.sh: counts panels, including those inside collapsed rows, and flags panels without a unit.*

Run against a draft with two missing units, the script prints this and exits with code 1, which fails the pull request:

```plaintext
FAIL dashboards/payments-overview.json panel "Error rate" has no unit
FAIL dashboards/payments-overview.json panel "p99 latency" has no unit
```

---

## 7. Dashboards That Load Fast

Every panel runs at least one query, every time the dashboard refreshes, for every person who has it open. The old 142 panel dashboard with a 10 second refresh, open on six TV screens, was sending more than 5,000 queries a minute to Prometheus.

| Cause of a slow dashboard | Fix |
|---|---|
| Too many panels | Aim for 20 or fewer per dashboard; move detail into collapsed rows or linked dashboards |
| Heavy queries recalculated every refresh | Precompute them with Prometheus recording rules |
| Refresh every 5 or 10 seconds | Use 30s or 1m; metrics are scraped every 15 to 60 seconds anyway |
| Default time range of 7 days | Default to the last 1 to 6 hours for operational dashboards |
| High cardinality legends with hundreds of series | Aggregate with sum by or use topk |

```yaml
groups:
  - name: payments-red
    interval: 30s
    rules:
      - record: service:http_requests:rate5m
        expr: sum by (service) (rate(http_requests_total[5m]))
      - record: service:http_errors:ratio_rate5m
        expr: |
          sum by (service) (rate(http_requests_total{status=~"5.."}[5m]))
          /
          sum by (service) (rate(http_requests_total[5m]))
```

*A Prometheus recording rule file. The overview dashboard then queries the cheap precomputed series instead of raw counters.*

---

## 8. Shanaya's Dashboards, Rebuilt

Here is the week of work, step by step.

1. **List the questions:** wrote down five questions the on call engineer asks in the first two minutes of a payments incident.
2. **Delete the copies:** kept one Payments Overview, replaced the service name with a `$service` variable and removed eight duplicates.
3. **Rebuild the top row:** four stat panels for rate, error ratio, p99 latency and SLO burn, each with a unit and SLO based thresholds.
4. **Collapse the detail:** per gateway and per region panels moved into collapsed rows, bringing visible panels from 142 to 16.
5. **Add drill down:** data links from each service to its resource dashboard and to its logs in Loki.
6. **Move it to Git:** JSON in the repo, file provisioning with UI saves turned off, and the lint script in CI.

> 💡 **What changed**
> 
> The data in Prometheus was exactly the same. What changed was that every panel now answered a question, the most important answer sat in the top left, and nobody could silently break the dashboard. The next sale had a similar gateway problem, and the team found it in 4 minutes instead of 22, because the error panel for the Mumbai gateway turned red in the top row.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: fewer panels that each answer a question make incidents faster.
- Reality: dashboards are code and deserve review, history and rollback.
- Reality: one dashboard with variables beats ten copies per service.
- Reality: dashboards are for looking; alerts are what should wake you up.

**❌ Cons**

- Myth: more panels means better monitoring.
- Myth: dashboards are just UI, so editing them by hand is fine.
- Myth: every team needs its own copy of the dashboard.
- Myth: if the dashboard is good, someone will notice the problem.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No units on panels | 0.25 could be seconds, minutes or a ratio | Set a unit on every time series and stat panel |
| Averaging p99 across pods | The number is mathematically meaningless | sum by (le) on buckets, then histogram_quantile |
| Hard coding the data source | Dashboards break when Prometheus moves | Use a datasource variable |
| Copying dashboards per service | Copies drift and nobody knows which is right | Template variables and repeat rows |
| Editing production dashboards in the UI | No history, no review, silent breakage | Provision from Git and turn off UI saves |
| 5 second auto refresh everywhere | Prometheus gets overloaded during incidents | Refresh every 30s or 1m |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you design a service dashboard? | Start from questions, RED signals in the top row, detail below, links to drill down |
| RED vs USE? | RED for request driven services, USE for resources like CPU, disks and queues |
| Why not average percentiles? | Percentiles do not add up; aggregate histogram buckets first |
| How do you manage dashboards across teams? | JSON in Git, provisioning or Terraform, review, variables instead of copies |
| A dashboard is slow. What do you check? | Panel count, refresh rate, time range, heavy queries, recording rules |

#### A weak answer and a strong one

> I add all the important metrics like CPU, memory and requests so we can see everything in one place.

> I start from the questions on call needs answered. A service dashboard gets RED signals in a top row of stat panels with SLO based thresholds, time series under that, and collapsed rows for detail. A datasource and service variable replace copies, and the JSON lives in Git with provisioning, so changes are reviewed. On my last team that cut one dashboard from 142 panels to 16 and our time to find a failing gateway from 22 minutes to 4.

---

## 11. Try This Today

This takes about 30 minutes and costs nothing.

- **Get Grafana:** open the public demo at `play.grafana.org`, or run `docker run -d -p 3000:3000 --name grafana grafana/grafana` and log in at `localhost:3000` with admin and admin.
- **Audit one dashboard:** pick any dashboard and count panels, panels without units and panels that answer no clear question.
- **Build a RED row:** create four stat panels for rate, errors, p99 latency and availability, each with a unit and thresholds.
- **Add a variable:** add a datasource variable and one query variable, then use both in every panel.
- **Export and lint:** use Share, then Export, to save the JSON, and run the lint script above against it.

---

## 12. Key Takeaways

- A dashboard answers a specific question for a specific audience; everything else belongs in Explore.
- Use RED for services and USE for resources, and put the answer to "is it broken?" in the top row.
- Set units and SLO based thresholds, use $__rate_interval, and never average percentiles.
- Variables and repeat rows replace copied dashboards; a datasource variable protects you from server moves.
- Keep dashboards in Git with provisioning or Terraform, lint them in CI, and keep refresh rates sensible.
- Next up is **Structured vs Unstructured Logs**, which starts the logging module and shows why JSON logs make the logs behind your dashboards searchable.
