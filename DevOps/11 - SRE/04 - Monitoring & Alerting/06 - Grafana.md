# Grafana

*SRE › Monitoring & Alerting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-grafana

Agastya was the only SRE on a nine person platform team at a quick commerce startup in Pune. The company already had Prometheus and Grafana, and over two years people had clicked together 63 dashboards. Half of them had names like *Checkout v2 FINAL (copy)*. Nobody knew which ones were correct, and nobody had touched most of them in months.

On the evening of the Republic Day sale, at 8:05 PM, checkout errors started climbing. Agastya opened five dashboards one after another. Two showed empty panels because they were hard coded to server IPs that autoscaling had replaced a week earlier. One showed average latency, which looked fine while the slowest 5% of users waited 9 seconds. It took 22 minutes to see that a single payment route was failing. The finance team later put the lost orders at about ₹14 lakh.

The data had been in Prometheus the whole time. The problem was the window into it. That week Agastya decided to learn Grafana properly, and this lesson follows the same path.

![Map of this topic. A black header node says Grafana and points to six parts. What Grafana is, a window and not a database. Setup and data sources, port 3000 and provisioning. Panels and PromQL, rate, errors and p95. Variables, one dashboard for many services. Dashboards as code, Agastya's sale day. And interview questions, what they really ask.](../images/sre-grafana/1796026696165-845762197.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Grafana Actually Is

> 💡 **In one line**
> 
> Grafana is an open source tool that queries data sources such as Prometheus, Loki and CloudWatch and shows the results as dashboards, so a team can see the health of its systems in one place.

Grafana does not collect or store your metrics. Prometheus scrapes and stores them. Loki stores logs. CloudWatch stores AWS metrics. Grafana sends a query to each of these at the moment you look at a panel and draws the answer. If Prometheus is down, the Grafana panels go blank, even though Grafana itself is healthy.

Grafana Labs builds it and releases the core under the AGPLv3 licence. You can run it yourself for free, or use Grafana Cloud, the hosted version, which has a free tier. Grafana also has its own alerting, but many teams keep alert rules in Prometheus and send them through Alertmanager, which is the next topic.

> Prometheus answers the question. Grafana makes the answer easy to see at 2 AM.

---

## 2. Where Grafana Sits in the Stack

Grafana is a web server, by default on port **3000**. It keeps its own small database for dashboards, users, folders and permissions, and it runs every data source query from the server side, so browsers never need direct access to Prometheus.

![Grafana architecture from top to bottom. Engineers in a browser open dashboards and Explore. They talk to the Grafana server on port 3000, which handles auth and rendering, highlighted in yellow. The Grafana server stores dashboards and users in the Grafana database, SQLite or PostgreSQL, shown in grey. The server also runs data source queries, which go to Prometheus for metrics, shown in black, Loki for logs and CloudWatch for AWS metrics.](../images/sre-grafana/1796026697016-954195760.png)

*Grafana stores dashboards, not data. Every panel is a live query to a data source.*

| Data source | What it holds | Query language in the panel |
|---|---|---|
| Prometheus | Metrics scraped from apps and exporters | PromQL |
| Loki | Logs, indexed by labels | LogQL |
| Tempo or Jaeger | Distributed traces | TraceQL or trace ID search |
| Amazon CloudWatch | AWS service metrics and logs | CloudWatch metric queries |
| PostgreSQL or MySQL | Business data in tables | SQL |

The default database is SQLite, stored at `/var/lib/grafana/grafana.db`. That is fine for one server. If you run two or more Grafana instances behind a load balancer for high availability, they must share a MySQL or PostgreSQL database.

---

## 3. Installing Grafana and Connecting Prometheus

On an Ubuntu server, Grafana installs from its official APT repository and runs as the `grafana-server` systemd service.

```bash
sudo apt-get install -y apt-transport-https wget gpg
sudo mkdir -p /etc/apt/keyrings
wget -q -O - https://apt.grafana.com/gpg.key | gpg --dearmor | sudo tee /etc/apt/keyrings/grafana.gpg > /dev/null
echo "deb [signed-by=/etc/apt/keyrings/grafana.gpg] https://apt.grafana.com stable main" | sudo tee /etc/apt/sources.list.d/grafana.list
sudo apt-get update
sudo apt-get install -y grafana
sudo systemctl enable --now grafana-server
curl -s http://localhost:3000/api/health
```

*Add the signed Grafana repository, install the package, start the service and check its health endpoint.*

The health endpoint answers like this; your version and commit will differ.

```plaintext
{
  "commit": "5b85c4c2fc",
  "database": "ok",
  "version": "12.2.0"
}
```

The main config file is `/etc/grafana/grafana.ini`. Any setting can also come from an environment variable named `GF_SECTION_KEY`, which is how containers are usually configured. The first login is `admin` with password `admin`, and Grafana asks you to change it straight away.

#### Add Prometheus as a data source, from a file

You can add a data source by clicking in the UI, but a file in `/etc/grafana/provisioning/datasources/` is better. Grafana reads it at startup, and the setup is the same on every server.

```yaml
apiVersion: 1
datasources:
  - name: Prometheus
    uid: prom-main
    type: prometheus
    access: proxy
    url: http://prometheus:9090
    isDefault: true
    jsonData:
      timeInterval: 15s
```

*`access: proxy` means the Grafana server runs the query. `timeInterval` tells Grafana the Prometheus scrape interval, which matters for rate queries.*

---

## 4. Panels and the PromQL Behind Them

A dashboard is a grid of panels. Each panel has one or more queries and a visualisation type. Pick the type by the question the panel answers.

| Panel type | Best for | Example |
|---|---|---|
| Time series | A value changing over time | Requests per second for the last hour |
| Stat | One big current number | Error rate right now: 0.4% |
| Gauge | A value against a known limit | Disk used: 78% of 100% |
| Table | Many rows to compare | Top 10 slowest routes |
| Heatmap | Distribution over time | Latency buckets from a histogram |
| Logs | Raw lines from Loki | Last 100 error lines for checkout |

For a service dashboard, start with the RED method: Rate, Errors and Duration. These three PromQL queries cover most of it.

```plaintext
sum by (route) (rate(http_requests_total{job="checkout", env="$env"}[$__rate_interval]))

sum(rate(http_requests_total{job="checkout", env="$env", status=~"5.."}[$__rate_interval]))
  /
sum(rate(http_requests_total{job="checkout", env="$env"}[$__rate_interval]))

histogram_quantile(0.95,
  sum by (le) (rate(http_request_duration_seconds_bucket{job="checkout", env="$env"}[$__rate_interval])))
```

*Requests per second by route, the share of requests that return a 5xx status, and the p95 latency from a histogram.*

- **`$__rate_interval`:** a Grafana built in variable. It picks a rate window of at least four scrape intervals, so the graph never goes blank when you zoom in or out. Hard coding `[1m]` with a 30 second scrape is a common cause of gaps.
- **`histogram_quantile(0.95, ...)`:** gives the latency 95% of requests stay under. Averages hide slow users; percentiles show them.
- **Units and thresholds:** set the unit (seconds, percent, requests per second) and a red threshold on every panel, so nobody has to do maths during an incident.

---

## 5. Variables and How a Panel Loads

Variables are the drop downs at the top of a dashboard. Instead of 20 copies of the same dashboard, one per service or environment, you build one and let the viewer choose. A **query variable** fills its list from the data source, so new servers appear on their own when autoscaling adds them.

```plaintext
label_values(http_requests_total{job="checkout", env="$env"}, instance)
```

*Query variable for `$instance`: every instance label value that Prometheus has seen for checkout in the chosen environment.*

With *Multi value* and *Include All* turned on, use the regex matcher `instance=~"$instance"` in panel queries, because Grafana expands several choices into a pattern like `10.0.3.21:8080|10.0.3.22:8080`.

![How one panel loads, in two rows. First row: the dashboard opens with env set to prod and instance set to All. Grafana replaces the variables, including env and the built in rate interval, highlighted in yellow. The panel query is sent to the Grafana server with POST /api/ds/query. Second row: Prometheus answers a query_range request with one series per route, highlighted in yellow. The panel is drawn as a graph in your browser, shown in black.](../images/sre-grafana/1796026697787-623223507.png)

*Every refresh repeats this loop for every panel, so 40 panels means 40 or more queries.*

> **Note**
> 
> A dashboard refreshing every 5 seconds with 40 panels, open on 30 laptops during an incident, sends hundreds of queries per second to Prometheus. Keep important dashboards short and set refresh to 30 seconds or more.

---

## 6. Dashboards as Code

Every Grafana dashboard is a JSON document. You can see it under *Edit*, then *Settings*, then *JSON Model*. Teams that keep this JSON in Git can review changes, roll back mistakes and rebuild Grafana from scratch in minutes.

```json
{
  "uid": "checkout-red",
  "title": "Checkout service",
  "tags": ["checkout", "red"],
  "refresh": "30s",
  "time": { "from": "now-1h", "to": "now" },
  "templating": {
    "list": [
      { "name": "env", "type": "custom", "query": "prod,staging" },
      { "name": "instance", "type": "query", "datasource": { "type": "prometheus", "uid": "prom-main" }, "query": "label_values(http_requests_total{job=\"checkout\", env=\"$env\"}, instance)", "multi": true, "includeAll": true, "refresh": 2 }
    ]
  },
  "panels": [
    {
      "id": 1,
      "type": "timeseries",
      "title": "Requests per second by route",
      "gridPos": { "x": 0, "y": 0, "w": 12, "h": 8 },
      "datasource": { "type": "prometheus", "uid": "prom-main" },
      "targets": [{ "refId": "A", "expr": "sum by (route) (rate(http_requests_total{job=\"checkout\", env=\"$env\", instance=~\"$instance\"}[$__rate_interval]))" }]
    }
  ]
}
```

*A trimmed dashboard JSON. A fixed `uid` keeps the URL stable, and `refresh: 2` reloads the instance list whenever the time range changes.*

A dashboard provider file in `/etc/grafana/provisioning/dashboards/` tells Grafana to load every JSON file from a folder.

```yaml
apiVersion: 1
providers:
  - name: services
    orgId: 1
    folder: Services
    type: file
    disableDeletion: true
    allowUiUpdates: false
    updateIntervalSeconds: 30
    options:
      path: /var/lib/grafana/dashboards
```

*Grafana checks the folder every 30 seconds. With `allowUiUpdates: false`, people cannot save changes in the UI, so Git stays the source of truth.*

For a local lab, a small Docker Compose file runs both tools with these folders mounted.

```yaml
services:
  prometheus:
    image: prom/prometheus:v3.5.0
    ports:
      - "9090:9090"
  grafana:
    image: grafana/grafana:12.2.0
    ports:
      - "3000:3000"
    environment:
      GF_SECURITY_ADMIN_PASSWORD: change-me-now
      GF_USERS_ALLOW_SIGN_UP: "false"
    volumes:
      - ./provisioning:/etc/grafana/provisioning
      - ./dashboards:/var/lib/grafana/dashboards
      - grafana-data:/var/lib/grafana
volumes:
  grafana-data:
```

*Pinned image versions, the admin password set through a GF_ variable, and provisioning folders mounted from the repo.*

> 💡 **Why this matters**
> 
> A dashboard built by clicking lives only in one database and in one person's memory. A dashboard in Git has an owner, a review and a history. When Grafana is rebuilt or moved, the dashboards come back exactly as they were. Teams that manage many dashboards also use the Grafana Terraform provider or Grafonnet to generate them.

---

## 7. Agastya's Sale Day, Replayed Properly

Over the next month, Agastya replaced the 63 dashboards with a small set kept in Git. Here is what changed, step by step.

1. **Delete the noise:** dashboards nobody had opened in 90 days were exported to an archive folder in Git and removed from Grafana. 63 became 14.
2. **One template per service type:** a RED dashboard with `$env` and `$instance` query variables, so new servers from autoscaling appear on their own.
3. **Percentiles, not averages:** p50, p95 and p99 latency panels from the histogram, each with a red threshold at the SLO.
4. **Provision from Git:** data sources and dashboards load from files, and every change goes through a pull request.
5. **One entry point:** a short overview dashboard with one Stat panel per service, each linking to that service's detailed dashboard.
6. **Practise:** before the next sale the team ran a game day, broke a staging route on purpose and timed how fast they found it.

At the Holi sale two months later, payment errors rose again at 7:40 PM. The overview panel for checkout turned red, one click opened the RED dashboard, and the error panel split by route showed `/pay/upi` straight away. Agastya found the cause in 3 minutes instead of 22, and the team rolled back the bad config before most users noticed.

---

## 8. Common Myths

**✅ Pros**

- Reality: Grafana stores dashboards and users; the data stays in Prometheus, Loki or CloudWatch.
- Reality: a few focused dashboards that answer clear questions beat dozens of busy ones.
- Reality: dashboards are JSON and belong in Git like any other config.
- Reality: Grafana works with many data sources, not only Prometheus.

**❌ Cons**

- Myth: Grafana is a monitoring database that collects metrics.
- Myth: more panels on a dashboard mean better monitoring.
- Myth: dashboards are a UI thing, so clicking them together is fine.
- Myth: Grafana is only a front end for Prometheus.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Hard coding server IPs in queries | Panels go empty when autoscaling replaces servers | Use query variables built with label_values |
| Plotting average latency | Slow users are hidden behind a healthy looking mean | Use histogram_quantile for p95 and p99 |
| Fixed [1m] rate windows | Gaps or noisy lines when you zoom | Use $__rate_interval |
| Leaving admin/admin and open sign up | Anyone who finds port 3000 can log in | Set a strong password, SSO and disable sign up |
| Two Grafana replicas on SQLite | Each replica sees different dashboards | Share a PostgreSQL or MySQL database |
| Editing dashboards only in the UI | Changes are lost or nobody knows who changed what | Keep JSON in Git and provision it |

---

## 10. Interview Questions on This Topic

Grafana questions usually come right after Prometheus questions in SRE and DevOps interviews.

| Question | What a strong answer includes |
|---|---|
| What is the difference between Prometheus and Grafana? | Prometheus scrapes and stores metrics; Grafana queries data sources and visualises |
| How do you make dashboards reproducible? | JSON in Git, provisioning files or Terraform, fixed UIDs, no UI edits |
| What is $__rate_interval? | A rate window of at least four scrape intervals, so rate never returns empty |
| How would you design a service dashboard? | RED or USE method, percentiles, variables, units and SLO thresholds |
| How do you run Grafana in high availability? | Several instances behind a load balancer sharing PostgreSQL or MySQL |

#### A weak answer and a strong one

> Grafana is a tool to make graphs from Prometheus. I create dashboards in the UI and share the link.

> Grafana is the visualisation layer. It stores no metrics; it queries Prometheus, Loki or CloudWatch on demand. I build service dashboards on the RED method with p95 latency from histograms and query variables for environment and instance, and I keep the JSON in Git with provisioning, so a rebuilt Grafana comes back identical. At my last company that cut the time to find a failing route from about 20 minutes to 3.

The strong answer explains what Grafana is not, names a design method and shows that dashboards are managed like code. The last line gives the interviewer something real to dig into.

---

## 11. Try This Today

Build a working dashboard on your laptop in about 30 minutes, for free.

- **Start the stack:** save the Compose file above, create the `provisioning/datasources`, `provisioning/dashboards` and `dashboards` folders, add the two provisioning YAML files and run `docker compose up -d`.
- **Log in:** open `http://localhost:3000` and confirm the Prometheus data source is already there.
- **Build a panel:** Prometheus scrapes itself by default, so plot `sum by (handler) (rate(prometheus_http_requests_total[$__rate_interval]))`.
- **Add a variable:** create a query variable from `label_values(prometheus_http_requests_total, handler)` and use it in the panel.
- **Make it code:** copy the JSON Model into the `dashboards` folder, restart Grafana and see it load as a provisioned dashboard.

---

## 12. Key Takeaways

- Grafana queries data sources and draws dashboards; it does not collect or store metrics.
- It runs on port 3000 and keeps dashboards and users in SQLite by default, or PostgreSQL and MySQL for high availability.
- Build service dashboards on the RED method, with percentiles instead of averages and $__rate_interval in rate queries.
- Query variables turn many copied dashboards into one that keeps up with autoscaling.
- Keep dashboards and data sources in Git and load them with provisioning.
- Next up is **Alertmanager**, which takes firing alerts from Prometheus and groups, silences and routes them to the right people.
