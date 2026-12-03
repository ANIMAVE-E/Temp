# Grafana Architecture

*Monitoring & Logging › Grafana*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-grafana-architecture

Ishita was the only platform engineer at an edtech company in Hyderabad that ran mock tests for about 2 lakh students. The team had one Grafana instance on a small EC2 machine, installed two years earlier by someone who had since left. It held 85 dashboards and 14 alert rules, and 60 engineers opened it every day. Nobody had ever asked where Grafana kept any of that.

Three days before a big results day, the instance failed a health check and the Auto Scaling group replaced it with a fresh one from the base image. Grafana came back up with an empty login page asking for admin and admin. All 85 dashboards and all 14 alert rules were gone, because they lived in a SQLite file on the root disk of the old machine, and nothing had backed it up. Ishita spent the next three nights rebuilding dashboards from screenshots in Slack. Results day went live with half the alerts still missing. That was when Ishita decided to understand how Grafana is actually put together.

![Map of this topic. A black header node labelled Grafana Architecture points to a dashed box with six parts. Yellow: the Grafana server, a Go binary on port 3000. Yellow: the database, where state lives. White: query path, from the browser to the data source. White: high availability, with replicas and a shared database. White: plugins and alerting, to extend and notify. Grey: interview questions, what they really ask.](../images/monitoring-logging-grafana-architecture/1796025618797-175793260.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Grafana Is

> 💡 **In one line**
> 
> Grafana is an open source visualization and alerting server that queries your existing data sources, such as Prometheus, Loki or CloudWatch, at the moment you look at a dashboard, and keeps only its own settings, users, dashboards and alert rules in a small database.

The most important idea in this whole module is simple. **Grafana does not store your metrics, logs or traces.** Prometheus stores metrics. Loki or Elasticsearch store logs. Tempo or Jaeger store traces. Grafana asks them questions and draws the answers.

What Grafana does store is everything you build inside it: dashboards, folders, users, teams, permissions, data source settings, alert rules and notification settings. Lose that and you lose months of work, even though not a single metric is gone. That is exactly what happened to Ishita.

---

## 2. Every Component at a Glance

A running Grafana setup has a handful of parts. Most of them live inside one process.

![Grafana architecture from top to bottom. A white Browser node, the React single page app, points to a black Grafana server node, the Go backend serving HTTP on port 3000. The server points to three nodes in a row: a white Grafana database node holding users, dashboards and rules; a yellow Data source plugins node for Prometheus, Loki and CloudWatch; and a white Alerting engine node with the scheduler and Alertmanager. The plugins node points to a black Your data sources node, where metrics, logs and traces live. The alerting node points to a white Contact points node for Slack, email and PagerDuty.](../images/monitoring-logging-grafana-architecture/1796025619548-14118801.png)

*One Grafana server sits between people and data. It keeps its own state in a database and fetches everything else live.*

- **Frontend:** a React and TypeScript single page app. The server sends it to your browser once, and after that the browser calls the Grafana HTTP API for everything.
- **Grafana server:** one Go binary, started as `grafana server`. It serves the frontend and the API, checks logins and permissions, runs plugins and evaluates alert rules.
- **Database:** SQLite by default, or MySQL or PostgreSQL. It stores Grafana's own state, never your metrics.
- **Plugins:** data source plugins that know how to talk to each backend, panel plugins that draw visualizations, and app plugins that bundle both.
- **Alerting engine:** a scheduler that runs alert rule queries on a timer, plus a built in Alertmanager that groups alerts and sends them to contact points.
- **Image renderer:** an optional separate service, usually on port 8081, that uses a headless browser to turn panels into PNG images for alert messages and reports.

---

## 3. The Server, Its Config and Its Ports

On a Debian or Ubuntu machine installed from the Grafana APT repository, the service is called `grafana-server`. The outputs below are from an Ubuntu 24.04 server; your PIDs, dates and version will differ.

```bash
systemctl status grafana-server --no-pager
curl -s http://localhost:3000/api/health
```

*Check that the service is running, then ask Grafana itself whether it can reach its database.*

```plaintext
● grafana-server.service - Grafana instance
     Loaded: loaded (/usr/lib/systemd/system/grafana-server.service; enabled; preset: enabled)
     Active: active (running) since Fri 2026-11-27 09:12:44 UTC; 3 days ago
       Docs: http://docs.grafana.org
   Main PID: 1187 (grafana)
      Tasks: 21 (limit: 4558)
     Memory: 182.4M (peak: 240.1M)

{
  "database": "ok",
  "version": "12.1.0",
  "commit": "4fd3b8c1a2"
}
```

`/api/health` needs no login, which makes it the right target for a load balancer health check. If `database` is not `ok`, the server is up but cannot read or save anything.

#### Where things live on disk

| Path | What it holds |
|---|---|
| /etc/grafana/grafana.ini | Your config. Overrides /usr/share/grafana/conf/defaults.ini |
| /var/lib/grafana/grafana.db | The SQLite database when no external database is set |
| /var/lib/grafana/plugins | Installed plugins |
| /etc/grafana/provisioning | YAML files that create data sources, dashboards and alerting at startup |
| /var/log/grafana/grafana.log | The server log |

Every setting in `grafana.ini` can also be set with an environment variable named `GF_<SECTION>_<KEY>`. For example, `[database] type` becomes `GF_DATABASE_TYPE`. Containers and Kubernetes use this almost always.

```plaintext
[server]
http_port = 3000
root_url = https://grafana.example.in/

[database]
type = postgres
host = grafana-db.internal:5432
name = grafana
user = grafana
password = $__file{/etc/grafana/secrets/db_password}

[security]
secret_key = $__file{/etc/grafana/secrets/secret_key}
```

*A grafana.ini that moves state out of the machine. `$__file{}` reads a secret from a file instead of writing it in the config.*

The `secret_key` encrypts stored data source passwords. Every replica needs the same key, and it must not change after the first start, or saved secrets stop decrypting.

---

## 4. The Database: What Grafana Remembers

Here is what Ishita lost, and what stayed safe.

| Stored in the Grafana database | Not stored in Grafana |
|---|---|
| Dashboards, folders and their version history | Metric samples, which stay in Prometheus |
| Users, teams, orgs and permissions | Log lines, which stay in Loki or Elasticsearch |
| Data source settings and encrypted secrets | Traces, which stay in Tempo or Jaeger |
| Alert rules, contact points, notification policies | Rows in your MySQL or PostgreSQL business databases |
| Service accounts, tokens and login sessions | Cloud metrics, which stay in CloudWatch or Azure Monitor |

```bash
ls -lh /var/lib/grafana/grafana.db
sudo sqlite3 -readonly /var/lib/grafana/grafana.db "SELECT COUNT(*) FROM dashboard;"
```

*Look at the SQLite file and count dashboards, opened read only so nothing changes.*

```plaintext
-rw-r----- 1 grafana grafana 48M Nov 30 09:12 /var/lib/grafana/grafana.db
85
```

SQLite is fine for a laptop or a small instance with a tested backup. Once a team depends on Grafana it falls short: the file dies with the disk, and replicas cannot share it. Use PostgreSQL or MySQL instead, ideally a managed one such as Amazon RDS.

---

## 5. How a Panel Query Travels

When you open a dashboard, each panel asks for its own data. The browser never talks to Prometheus directly.

![Query flow in two rows. Top row from left to right: a white node, the panel needs data for the last 6 hours. A white node, a POST to /api/ds/query on the Grafana server. A yellow node, auth check of the session and permissions. An arrow goes down to the bottom row. Bottom row from left to right: a yellow node, the plugin calls the Prometheus query_range API. A white node, data frames back as JSON. A black node, the panel draws in the browser.](../images/monitoring-logging-grafana-architecture/1796025620277-86074020.png)

*Every panel query goes through the Grafana server, which checks access and calls the data source on your behalf.*

```json
{
  "from": "now-6h",
  "to": "now",
  "queries": [
    {
      "refId": "A",
      "datasource": { "type": "prometheus", "uid": "prom-main" },
      "expr": "sum(rate(http_requests_total{job=\"api\"}[5m]))",
      "intervalMs": 15000,
      "maxDataPoints": 1200
    }
  ]
}
```

*A trimmed body of the request a panel sends to `/api/ds/query`. You can see it in the browser DevTools Network tab.*

This design has three effects. Prometheus only needs to be reachable from the Grafana server, so it can stay on a private network. Grafana holds the credentials, so viewers never see a database password. And a slow dashboard usually means a slow data source query; the Query inspector on any panel shows the timing.

---

## 6. Plugins, Alerting and Where Grafana Can Run

#### Plugins

Grafana ships with core plugins for Prometheus, Loki, Tempo, Elasticsearch, CloudWatch, Azure Monitor, Google Cloud Monitoring, MySQL, PostgreSQL and more. Others install into the plugins folder. Many data source plugins have a backend part, which Grafana runs as a separate child process and talks to over gRPC, so a crashing plugin does not take the whole server down.

```bash
sudo grafana cli plugins install grafana-clock-panel
sudo systemctl restart grafana-server
```

*Install a panel plugin from the Grafana plugin catalog, then restart so the server loads it.*

#### Alerting

Grafana Alerting runs inside the server. A scheduler runs each rule query on its interval, and firing alerts go to the built in Alertmanager, which routes them through notification policies to contact points. Rules live in the Grafana database, which is why Ishita lost them too.

#### Where Grafana can run

| Option | Who runs the server | Good fit |
|---|---|---|
| Grafana OSS, self hosted | You, on a VM, Docker or Kubernetes | Full control, no licence cost |
| Grafana Enterprise | You, with a licence | Enterprise data source plugins, reporting, extra access controls |
| Grafana Cloud | Grafana Labs | Hosted Grafana plus hosted metrics, logs and traces, with a free tier |
| Amazon Managed Grafana | AWS | Teams on AWS who want IAM Identity Center login and AWS data sources |
| Azure Managed Grafana | Microsoft | Teams on Azure who want Microsoft Entra ID login and Azure Monitor |

---

## 7. Ishita's Grafana, Rebuilt for High Availability

Grafana scales out in a simple way. Run two or more identical servers behind a load balancer and point them all at the same PostgreSQL or MySQL database. Login sessions are stored in the database, so any replica can serve any user. For alerting, the replicas form a small cluster over port 9094 so only one of them sends each notification.

```yaml
services:
  db:
    image: postgres:16
    environment:
      POSTGRES_DB: grafana
      POSTGRES_USER: grafana
      POSTGRES_PASSWORD: change-me
    volumes:
      - pgdata:/var/lib/postgresql/data
  grafana-1:
    image: grafana/grafana:12.1.0
    ports:
      - "3001:3000"
    environment: &gf
      GF_DATABASE_TYPE: postgres
      GF_DATABASE_HOST: db:5432
      GF_DATABASE_NAME: grafana
      GF_DATABASE_USER: grafana
      GF_DATABASE_PASSWORD: change-me
      GF_SECURITY_SECRET_KEY: same-long-random-key-everywhere
      GF_UNIFIED_ALERTING_HA_PEERS: grafana-1:9094,grafana-2:9094
    depends_on:
      - db
  grafana-2:
    image: grafana/grafana:12.1.0
    ports:
      - "3002:3000"
    environment: *gf
    depends_on:
      - db
volumes:
  pgdata:
```

*A local docker compose file with two Grafana replicas sharing one PostgreSQL database. The YAML anchor gives both replicas the same settings.*

Create a dashboard on `localhost:3001` and refresh `localhost:3002`. It appears there too, because both read the same database.

Ishita's new setup on AWS took one afternoon:

1. **Move the state:** create a small Amazon RDS for PostgreSQL instance with automated backups and point Grafana at it with `GF_DATABASE_*` settings.
2. **Fix the secret key:** generate one long random `secret_key`, store it in AWS Secrets Manager and give it to every replica.
3. **Run two replicas:** two instances in different availability zones behind an Application Load Balancer that checks `/api/health`.
4. **Cluster alerting:** set `ha_peers` so the two Alertmanagers share state and send each notification once.
5. **Put the work in Git:** keep data sources and key dashboards as provisioning files, so a fresh server rebuilds itself on start.
6. **Watch Grafana itself:** scrape Grafana's own `/metrics` endpoint with Prometheus and alert if a replica goes down.

> 💡 **What changed**
> 
> The machines became disposable. When an instance is replaced now, it starts, connects to PostgreSQL, loads its provisioning files and serves the same 85 dashboards and 14 alert rules within a minute. The state lives in the database and in Git, not on a disk that can vanish.

---

## 8. Common Myths

**✅ Pros**

- Reality: Grafana stores no metric data; it queries Prometheus and other sources live.
- Reality: losing the Grafana database loses dashboards, users and alert rules, even if every metric is safe.
- Reality: Grafana scales out with replicas and a shared PostgreSQL or MySQL database.
- Reality: the browser calls Grafana, and the Grafana server calls the data source.

**❌ Cons**

- Myth: Grafana is a time series database.
- Myth: Grafana is stateless, so there is nothing to back up.
- Myth: Grafana can only run as a single instance.
- Myth: the browser queries Prometheus directly, so Prometheus must be public.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Keeping SQLite on the root disk of a disposable VM | A replaced instance loses every dashboard and alert rule | Use managed PostgreSQL or MySQL with backups |
| Two replicas, each with its own SQLite file | Users see different dashboards depending on which replica answers | Point every replica at one shared database |
| Different secret_key on each replica | Data source passwords fail to decrypt on some replicas | Use one secret key from a secret store everywhere |
| Leaving admin and admin as the login | Anyone who finds the URL can change everything | Change it on first start and use SSO for people |
| Exposing port 3000 straight to the internet | No TLS and a large attack surface | Put Grafana behind a load balancer or reverse proxy with HTTPS |

---

## 10. Interview Questions on This Topic

These come up in SRE and DevOps rounds, especially once Prometheus is on your resume.

| Question | What a strong answer includes |
|---|---|
| Does Grafana store metrics? | No; it queries data sources live and stores only its own state |
| What does the Grafana database hold? | Dashboards, users, permissions, data source settings, alert rules, sessions |
| How does a panel query reach Prometheus? | Browser to /api/ds/query, auth check, backend plugin, query_range, data frames back |
| How do you make Grafana highly available? | Replicas behind a load balancer, shared PostgreSQL or MySQL, same secret key, alerting HA peers |
| Why is secret_key important? | It encrypts stored secrets; it must match on all replicas and never change |

#### A weak answer and a strong one

> Grafana is a dashboard tool. You connect it to Prometheus and make graphs. For HA you can run it in Kubernetes.

> Grafana is a Go server with a React frontend. It stores dashboards, users, alert rules and encrypted data source secrets in SQLite by default, or MySQL or PostgreSQL in production, but no metrics. Panels call /api/ds/query and the server's data source plugin queries Prometheus. For HA I run two or more replicas behind a load balancer on one PostgreSQL database with the same secret key, and set alerting ha_peers. I once rebuilt a setup like this after a replaced VM wiped a SQLite file.

The strong answer separates what Grafana stores from what it queries, shows the request path, gives concrete HA settings and ends with a real story.

---

## 11. Try This Today

This takes about 20 minutes on any machine with Docker, and costs nothing.

- **Start Grafana:** `docker run -d -p 3000:3000 --name grafana grafana/grafana:12.1.0`, then open `http://localhost:3000` and log in with admin and admin.
- **Check health:** run `curl -s localhost:3000/api/health` and read the version and database status.
- **Find the state:** run `docker exec grafana ls -lh /var/lib/grafana` and spot `grafana.db`.
- **Prove the point:** create a dashboard, run `docker rm -f grafana`, start a new container and see that the dashboard is gone. Then repeat with `-v grafana-data:/var/lib/grafana` and see that it survives.

---

## 12. Key Takeaways

- Grafana queries data sources live; it never stores your metrics, logs or traces.
- Its own state, meaning dashboards, users, data source secrets and alert rules, lives in SQLite, MySQL or PostgreSQL.
- Every panel query goes from the browser to the Grafana server, which checks access and calls the data source through a plugin.
- For high availability, run replicas on one shared database with the same secret key and alerting HA peers.
- Keep provisioning files in Git so a fresh Grafana rebuilds itself.
- Next up is **Data Sources**, which shows how Grafana connects to Prometheus, Loki, Tempo, cloud services and SQL databases, and how to manage those connections as code.
