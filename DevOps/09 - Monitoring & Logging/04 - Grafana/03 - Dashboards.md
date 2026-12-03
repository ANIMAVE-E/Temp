# Dashboards

*Monitoring & Logging › Grafana*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-dashboards

Trisha was an SRE at a payments company in Mumbai that collected UPI payments for about 3,000 merchants. Their Grafana had grown to 140 dashboards in two years, all in the General folder. Searching for "payments" returned nine of them: *Payments API*, *Payments API copy*, *Payments API new*, *Payments API FINAL* and five more. Anyone could edit any of them.

One Saturday at 11 AM the payment success rate dropped from 99.6% to 91%. The on call engineer opened *Payments API copy*, the first search result. Weeks earlier someone had changed its namespace filter to staging while testing and saved it. Every graph looked healthy. For 25 minutes the team chased the wrong idea while about 18,000 payments failed and merchants started calling. The right numbers were in Prometheus the whole time, sitting on a dashboard nobody opened. Trisha decided the problem was not Grafana. It was how the team built and kept dashboards.

![Map of this topic. A black header node labelled Dashboards points to a dashed box with six parts. Yellow: what a dashboard is, panels, time and variables. Yellow: designing for on call, from overview to detail. White: the JSON model, with uid, grid and version. White: dashboards as code, provisioning and the API. White: folders and access, with permissions and history. Grey: interview questions, what they really ask.](../images/monitoring-logging-dashboards/1796025919508-308723726.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Dashboard Is

> 💡 **In one line**
> 
> A Grafana dashboard is a saved JSON document that arranges panels on a grid and gives them a shared time range, refresh rate, variables, annotations and links, so a set of related questions about a system can be answered on one screen.

Panels do the drawing, and the next topic covers them in depth. The dashboard is the frame around them. It decides which panels sit together, in what order, over which time window, filtered by which variables. A good dashboard answers one clear question, such as *is the payments API healthy right now*, in a few seconds.

Every dashboard has a **uid** that appears in its URL, like `/d/payments-api/payments-api`. The title can change; the uid should not, because links, alerts and bookmarks depend on it.

---

## 2. Anatomy of a Dashboard

![Parts of a dashboard from top to bottom. A black Dashboard node with uid payments-api points to three nodes in a row: a white Time and refresh node, last 6 hours refreshed every 30 seconds; a yellow Variables node for env, service and pod; and a white Annotations and links node for deploy markers and drill down links. All three point down to a yellow Panels in rows node, laid out on a 24 column grid.](../images/monitoring-logging-dashboards/1796025920208-577140528.png)

*Settings at the dashboard level are shared by every panel on it.*

- **Time range and refresh:** set in the top right. Every panel uses the same window unless it overrides it. Refresh every 30 seconds or 1 minute is enough for most dashboards; 5 seconds just loads the data source.
- **Variables:** drop downs such as `env` or `service` that change every query at once. They get their own topic later in this module.
- **Rows:** collapsible groups of panels. Put the summary at the top and detail in rows below, collapsed if they are heavy.
- **Grid:** 24 columns wide. Each panel has a `gridPos` with x, y, width and height.
- **Annotations:** markers on the time axis, such as deploys or incidents, pulled from a data source query or added by hand.
- **Links:** buttons that open related dashboards and can carry the current time range and variables along.

---

## 3. The Dashboard JSON Model

Open any dashboard, go to *Edit*, then *Settings*, then *JSON Model*, and you see the whole thing as JSON. This trimmed example is the payments dashboard Trisha later kept in Git.

```json
{
  "uid": "payments-api",
  "title": "Payments API",
  "tags": ["payments", "tier-1"],
  "refresh": "30s",
  "time": { "from": "now-6h", "to": "now" },
  "templating": {
    "list": [
      {
        "name": "env",
        "type": "custom",
        "query": "prod,staging",
        "current": { "text": "prod", "value": "prod" }
      }
    ]
  },
  "annotations": {
    "list": [
      {
        "name": "Deploys",
        "enable": true,
        "iconColor": "blue",
        "datasource": { "type": "prometheus", "uid": "prom-main" },
        "expr": "changes(kube_deployment_status_observed_generation{deployment=\"payments-api\"}[2m]) > 0"
      }
    ]
  },
  "links": [
    { "title": "Overview", "type": "dashboards", "tags": ["overview"], "keepTime": true, "includeVars": true }
  ],
  "panels": [
    {
      "id": 1,
      "type": "stat",
      "title": "Payment success rate",
      "gridPos": { "x": 0, "y": 0, "w": 6, "h": 4 },
      "datasource": { "type": "prometheus", "uid": "prom-main" },
      "targets": [
        {
          "refId": "A",
          "expr": "sum(rate(payments_total{env=\"$env\",status=\"success\"}[5m])) / sum(rate(payments_total{env=\"$env\"}[5m]))"
        }
      ]
    }
  ],
  "schemaVersion": 41,
  "version": 7
}
```

*A trimmed dashboard JSON. Real ones also carry field config, options and more panels.*

- **uid and title:** the uid is the stable id in the URL. Set it yourself for dashboards you keep in Git.
- **datasource:** each panel and annotation points at a data source by uid, which is why fixed data source uids matter.
- **$env:** the variable is substituted into the query before it is sent. Change the drop down and every panel follows.
- **version:** goes up by one on every save. Grafana uses it to stop two people overwriting each other.
- **schemaVersion:** set by Grafana to describe the JSON format. Do not edit it by hand; Grafana migrates older dashboards when it loads them.

---

## 4. Designing a Dashboard for On Call

A dashboard is read under pressure, usually at the worst possible time. Design for that reader.

| Layer | Question it answers | What goes on it |
|---|---|---|
| Service overview | Which service is unhealthy? | One row per service: rate, errors, duration |
| Service detail | What part of this service is broken? | Golden signals by route, dependency latency, deploy annotations |
| Infrastructure detail | Is it the pods or the nodes? | CPU, memory, restarts, saturation per pod and node |
| Logs and traces | What exactly happened? | Links into Explore with Loki and Tempo for the same time range |

![Drill down path in two rows. Top row from left to right: a black Service overview node showing all services with RED metrics. A white Service detail node, one service broken down by route. A white Pod detail node with CPU, memory and restarts. An arrow goes down to the bottom row. Bottom row from left to right: a yellow Logs in Explore node, Loki for the same time range. A white One trace node, Tempo for one slow request. A black Root cause node, found in minutes.](../images/monitoring-logging-dashboards/1796025920956-351585927.png)

*Each layer links to the next and carries the time range and variables, so nobody has to rebuild context mid incident.*

- **Top left matters most:** put the one or two numbers that say healthy or not, such as success rate and p99 latency, at the top left as stat panels with thresholds.
- **Rates, not counters:** show requests per second and error ratio, never a raw counter that only goes up.
- **Mark deploys:** a deploy annotation makes "it started right after the 10:52 release" obvious.
- **Fewer panels:** about 10 to 15 panels per dashboard keeps it fast and readable. Move the rest to a detail dashboard.

---

## 5. Folders, Permissions and Version History

Folders are how a Grafana instance stays usable past 50 dashboards. Permissions are set on folders, and dashboards inherit them.

| Role or permission | Can do | Give it to |
|---|---|---|
| Viewer | Open dashboards, change time and variables without saving | Most people, by default |
| Editor | Create and save dashboards in folders they can edit | The team that owns that folder |
| Admin on a folder | Change folder permissions, delete dashboards | One or two owners per team |
| Grafana Admin | Manage the organization, data sources and users | The platform team only |

Every save creates a version. In *Settings*, then *Versions*, you can compare any two versions side by side and restore an old one. Grafana keeps the last 20 versions by default, set by `versions_to_keep` in the `[dashboards]` section of `grafana.ini`. That diff would have shown Trisha's team exactly when the namespace filter changed and who changed it.

> **Note**
> 
> Viewers can still change the time range and variables while looking at a dashboard. They just cannot save. That is usually what on call people need.

---

## 6. Dashboards as Code: Provisioning and the API

#### File provisioning

Grafana can load dashboards from JSON files on disk. A provider file in `/etc/grafana/provisioning/dashboards/` tells it where to look.

```yaml
apiVersion: 1

providers:
  - name: team-dashboards
    orgId: 1
    type: file
    disableDeletion: true
    allowUiUpdates: false
    updateIntervalSeconds: 30
    options:
      path: /var/lib/grafana/dashboards
      foldersFromFilesStructure: true
```

*dashboards.yaml: load every JSON file under the path, and turn each subfolder into a Grafana folder.*

- **foldersFromFilesStructure:** `dashboards/payments/payments-api.json` lands in a folder called payments.
- **allowUiUpdates: false:** people can still experiment in the UI but cannot save over the file. Changes go through a pull request.
- **updateIntervalSeconds:** how often Grafana checks the folder for changed files.
- **disableDeletion:** stops a provisioned dashboard from being deleted in the UI.

#### The HTTP API

For pipelines, the dashboard API is often easier. Export with `GET /api/dashboards/uid/<uid>` and save with `POST /api/dashboards/db`, using a service account token.

```bash
jq '{dashboard: ., folderUid: "payments", message: "Add success rate stat", overwrite: false}' payments-api.json \
  | curl -s -X POST https://grafana.example.in/api/dashboards/db \
      -H "Authorization: Bearer $GRAFANA_TOKEN" \
      -H "Content-Type: application/json" \
      --data-binary @- | jq .
```

*Wrap the dashboard JSON in the save request and post it. The message shows up in version history.*

On success Grafana returns the saved uid, URL and new version. Your id will differ.

```plaintext
{
  "folderUid": "payments",
  "id": 42,
  "slug": "payments-api",
  "status": "success",
  "uid": "payments-api",
  "url": "/d/payments-api/payments-api",
  "version": 8
}
```

With `overwrite: false`, Grafana refuses the save with HTTP 412 if someone changed the dashboard since your copy was taken. That is a useful safety net in CI. Grafana 12 also introduced a new dashboard schema and an experimental Git Sync feature; check their status in your version before relying on them. The JSON model, file provisioning and API shown here work across current versions.

#### Importing community dashboards

Under *Dashboards*, *New*, *Import*, you can paste an id from grafana.com, such as **1860** for the popular Node Exporter Full dashboard. It is a good starting point. Trim it to what your team actually reads before calling it yours.

---

## 7. Trisha's Dashboards, Cleaned Up

The cleanup took two weeks of part time work.

1. **Find what is used:** list every dashboard with the search API, ask each team which ones they really open, and move the rest to an archive folder.
2. **Pick one of each:** keep a single *Payments API* dashboard with a fixed uid and delete the eight copies.
3. **Create team folders:** payments, platform, data and sandbox. Each team gets Edit on its own folder only.
4. **Build the layers:** one service overview, one detail dashboard per service, linked with `keepTime` and `includeVars`.
5. **Move tier 1 dashboards to Git:** JSON files under `dashboards/payments/`, loaded by file provisioning with `allowUiUpdates: false`.
6. **Link from alerts:** every alert rule carries a dashboard URL, so on call lands on the right dashboard first.

> 💡 **What changed**
> 
> Two months later the success rate dipped again. The alert linked straight to the one Payments API dashboard, the deploy annotation lined up with the drop, and a click into the pod detail showed one pod failing to reach the bank gateway. The team rolled back in 6 minutes. Nobody had to guess which dashboard to trust.

---

## 8. Common Myths

**✅ Pros**

- Reality: the best dashboards answer one question with a few well chosen panels.
- Reality: dashboards are JSON and belong in Git like any other config.
- Reality: a dashboard shows what you already chose to look at; alerts find problems while you sleep.
- Reality: imported community dashboards are a starting point that needs trimming.

**❌ Cons**

- Myth: more panels means better monitoring.
- Myth: dashboards are UI clicks and cannot be versioned properly.
- Myth: a good dashboard replaces the need for alerts.
- Myth: a dashboard from grafana.com is ready for production on day one.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Saving copies like "API copy" and "API new" | On call opens the wrong one in an incident | One dashboard per purpose, with a fixed uid |
| Everything in the General folder with Editor for all | Anyone can change a critical dashboard silently | Team folders with Edit only for owners |
| 40 panels and 5 second refresh | Slow loads and heavy load on the data source | 10 to 15 panels, refresh 30s or more, detail elsewhere |
| Raw counters on graphs | Lines that only go up and hide spikes | Use rate() and ratios |
| Hardcoding namespace or env in queries | Copies drift between environments | Use variables like $env |

---

## 10. Interview Questions on This Topic

Dashboard questions test both Grafana knowledge and how you think during an incident.

| Question | What a strong answer includes |
|---|---|
| How do you design a service dashboard? | Golden signals at the top, rows for detail, deploy annotations, drill down links |
| How do you version dashboards? | JSON in Git, file provisioning or the API in CI, fixed uids, version history |
| How do you stop accidental edits? | Folder permissions, allowUiUpdates false for provisioned dashboards |
| Why is my dashboard slow? | Too many panels, short refresh, heavy queries, long ranges; use recording rules |
| What is the dashboard uid for? | Stable id in URLs and links; set it yourself so it survives moves |

#### A weak answer and a strong one

> I make dashboards in Grafana by adding panels for CPU, memory and requests. If someone needs a change they edit it.

> I start from the question on call needs answered. The top row has success rate and p99 latency as stat panels with thresholds, then rows for traffic, errors and saturation by route, with deploy annotations. Overview and detail dashboards link to each other keeping time and variables. Tier 1 dashboards live in Git with fixed uids and are provisioned with UI saves disabled, so every change is reviewed.

The strong answer starts from the user of the dashboard, then shows layout, linking and a change process, all of which an interviewer can probe.

---

## 11. Try This Today

About 30 minutes with Docker, free.

- **Run the stack:** start Prometheus and Grafana on one Docker network as in the previous topic, and add Prometheus as a data source.
- **Import one:** import dashboard id **1860** after running node exporter, or build one with three panels: request rate, error ratio and p99 latency of Prometheus itself.
- **Add the extras:** add a variable, a row, a link back to itself with `keepTime`, and save twice. Compare the two versions in *Versions*.
- **Make it code:** export the JSON Model, set your own uid, mount it with a provider file at `/etc/grafana/provisioning/dashboards/` and restart Grafana. Try saving a change in the UI and read the message.

---

## 12. Key Takeaways

- A dashboard is a JSON document: panels on a 24 column grid plus shared time range, variables, annotations and links.
- Give every important dashboard a fixed uid and one owner folder with tight edit permissions.
- Design in layers from service overview to detail to logs and traces, linked with time and variables carried along.
- Keep tier 1 dashboards in Git and load them with file provisioning or the API.
- Version history and deploy annotations turn "what changed?" into a quick answer.
- Next up is **Panels**, which goes inside each box on the grid: choosing the right visualization, writing its query, and setting units, thresholds and overrides.
