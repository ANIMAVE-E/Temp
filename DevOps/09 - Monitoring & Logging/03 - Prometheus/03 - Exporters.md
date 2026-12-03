# Exporters

*Monitoring & Logging › Prometheus*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-exporters

Ruhi was the only SRE at a quick commerce startup in Hyderabad that promised groceries in 15 minutes. Prometheus already scraped the orders API, so every dashboard showed request rates, errors and latency for the app. On a Friday at 8:40 PM, right in the dinner rush, the error rate jumped from 0.2% to 31%. The logs said one thing again and again: `Too many connections`.

The dashboards could not say why. Prometheus knew everything about the app and nothing about the MySQL primary underneath it. Ruhi had to SSH into the database host, run `SHOW GLOBAL STATUS` by hand and dig through the process list. It took 47 minutes to find that a new reporting job opened connections without a pool and never closed them. Connections had crept from 180 to the limit of 500 over two hours. About 3,100 orders failed, roughly ₹14 lakh of order value.

Nothing in that incident was hard to see. MySQL exposed every number Ruhi needed. It just did not speak the Prometheus language. That gap is exactly what exporters fill.

![Map of this topic. A black header node reads Exporters and points to six parts in two rows. First row: what an exporter is, a translator for metrics, in yellow. node_exporter on every Linux server. Database exporters for mysqld, postgres and redis. Second row: blackbox probes that check from outside, in yellow. Writing your own with the textfile collector and Python. Interview questions in grey, including up versus mysql_up.](../images/monitoring-logging-exporters/1796025609738-399782377.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Exporter Is

> 💡 **In one line**
> 
> An exporter is a small program that reads metrics from a system you cannot change, such as Linux, MySQL or Redis, translates them into the Prometheus text format and serves them on an HTTP `/metrics` endpoint for Prometheus to scrape.

Prometheus only understands one thing: an HTTP response full of lines like `metric_name{label="value"} 42`. Your own services can produce that directly by using a Prometheus client library. But you cannot add a client library to the Linux kernel, to MySQL or to a network switch. An exporter sits next to such a system, asks it for numbers in its own native way, and hands them to Prometheus in the format it expects.

The official guidelines draw a clear line. If you own the code, **instrument it directly**. If you do not own the code, **use an exporter**. Most real setups have both: client libraries inside your services and a set of exporters for everything around them.

---

## 2. The Exporters You Will Meet First

The Prometheus community keeps a list of default ports on the Prometheus GitHub wiki so exporters do not clash. These are the ones almost every team runs.

| Exporter | Default port | What it watches | A metric worth knowing |
|---|---|---|---|
| node_exporter | 9100 | Linux host: CPU, memory, disk, network | node_filesystem_avail_bytes |
| windows_exporter | 9182 | Windows servers | windows_cpu_time_total |
| mysqld_exporter | 9104 | MySQL and MariaDB | mysql_global_status_threads_connected |
| postgres_exporter | 9187 | PostgreSQL | pg_stat_database_numbackends |
| redis_exporter | 9121 | Redis and Valkey | redis_connected_clients |
| blackbox_exporter | 9115 | HTTP, TCP, DNS and ICMP probes | probe_success |
| nginx-prometheus-exporter | 9113 | NGINX stub_status page | nginx_connections_active |
| kube-state-metrics | 8080 | Kubernetes object state | kube_pod_status_phase |

Before writing anything yourself, check the exporters list in the Prometheus documentation. For most popular databases, queues and proxies, a maintained exporter already exists.

---

## 3. How an Exporter Works Inside

An exporter does almost nothing until Prometheus calls it. Most exporters collect *on demand*: every scrape triggers a fresh read of the underlying system, so the data is never older than the scrape itself.

![How a scrape flows through an exporter, in two rows. First row: Prometheus, in black, sends GET /metrics on port 9104. mysqld_exporter gets the scrape. It asks MySQL with SHOW GLOBAL STATUS, in yellow. Second row: it translates the rows into metric names, labels and types, in yellow. A plain text reply goes back and is stored as samples, in black.](../images/monitoring-logging-exporters/1796025610562-80181610.png)

*Each scrape makes the exporter ask the real system again, then translate the answer.*

The reply is plain text, so you can read it with `curl`. On a server running mysqld_exporter, a trimmed response looks like this; your numbers will differ.

```bash
curl -s http://localhost:9104/metrics | grep -A2 '^# HELP mysql_global_status_threads_connected'
```

```plaintext
# HELP mysql_global_status_threads_connected Generic metric from SHOW GLOBAL STATUS.
# TYPE mysql_global_status_threads_connected untyped
mysql_global_status_threads_connected 412
```

Notice the naming. The MySQL status variable `Threads_connected` became `mysql_global_status_threads_connected`: a prefix for the system, a lowercase name and a value. That translation is the whole job.

---

## 4. node_exporter on Every Linux Server

node_exporter is the first exporter anyone installs. It reads `/proc` and `/sys` and exposes CPU, memory, disk, file system, network and load metrics. It runs as an ordinary unprivileged user and needs no root access for its default collectors.

```bash
VERSION=1.9.1
sudo useradd --system --no-create-home --shell /usr/sbin/nologin node_exporter
curl -sSLO "https://github.com/prometheus/node_exporter/releases/download/v${VERSION}/node_exporter-${VERSION}.linux-amd64.tar.gz"
tar xzf "node_exporter-${VERSION}.linux-amd64.tar.gz"
sudo install -m 0755 "node_exporter-${VERSION}.linux-amd64/node_exporter" /usr/local/bin/
sudo mkdir -p /var/lib/node_exporter/textfile
```

*Create a system user and install the binary. Check the releases page and pin the latest version you have tested.*

```bash
sudo tee /etc/systemd/system/node_exporter.service > /dev/null <<'EOF'
[Unit]
Description=Prometheus node_exporter
Wants=network-online.target
After=network-online.target

[Service]
User=node_exporter
ExecStart=/usr/local/bin/node_exporter \
  --web.listen-address=:9100 \
  --collector.systemd \
  --collector.textfile.directory=/var/lib/node_exporter/textfile
Restart=on-failure

[Install]
WantedBy=multi-user.target
EOF
sudo systemctl daemon-reload
sudo systemctl enable --now node_exporter
```

*A systemd unit keeps the exporter running and restarts it if it crashes.*

- **--web.listen-address:** the port to serve on. Keep the default 9100 unless something else already uses it.
- **--collector.systemd:** turns on the systemd collector, which is off by default. It exposes the state of every unit, so you can alert when a service is failed.
- **--collector.textfile.directory:** a folder of `.prom` files whose metrics get added to every scrape. Section 6 uses it.
- **--no-collector.<name>:** switches off a collector you do not need, which keeps the scrape small.

```bash
curl -s http://localhost:9100/metrics | grep -E '^node_load1 |^node_memory_MemAvailable_bytes |^node_filesystem_avail_bytes.*mountpoint="/"'
```

On an Ubuntu 24.04 EC2 instance the output looks like this; your numbers will differ.

```plaintext
node_filesystem_avail_bytes{device="/dev/root",device_error="",fstype="ext4",mountpoint="/"} 6.442450944e+09
node_load1 2.41
node_memory_MemAvailable_bytes 3.221225472e+09
```

Values are always raw base units: bytes and seconds. 6.44e+09 bytes is 6 GiB free on the root disk. Grafana converts units for display; the exporter never does.

---

## 5. Database Exporters: The Piece Ruhi Was Missing

A database exporter logs in to the database like any client and runs read only queries. Give it a dedicated user with the smallest set of permissions. For mysqld_exporter, the project README suggests exactly these grants.

```bash
sudo mysql -e "CREATE USER 'exporter'@'localhost' IDENTIFIED BY 'ChangeThis#2026' WITH MAX_USER_CONNECTIONS 3;
GRANT PROCESS, REPLICATION CLIENT, SELECT ON *.* TO 'exporter'@'localhost';"
sudo mkdir -p /etc/mysqld_exporter
sudo tee /etc/mysqld_exporter/.my.cnf > /dev/null <<'EOF'
[client]
user=exporter
password=ChangeThis#2026
EOF
sudo chmod 600 /etc/mysqld_exporter/.my.cnf
mysqld_exporter --config.my-cnf=/etc/mysqld_exporter/.my.cnf --web.listen-address=:9104
```

*MAX_USER_CONNECTIONS 3 stops the exporter itself from eating connections. Newer releases read credentials from a my.cnf file, not an environment variable.*

Then tell Prometheus about the new targets.

```yaml
scrape_configs:
  - job_name: node
    static_configs:
      - targets:
          - 10.20.1.11:9100
          - 10.20.1.12:9100
          - 10.20.2.21:9100
  - job_name: mysql
    static_configs:
      - targets:
          - 10.20.2.21:9104
        labels:
          role: primary
```

*A static list is fine for a few hosts. The next topic replaces it with service discovery.*

#### Two kinds of up

This trips up many engineers. Prometheus creates `up` for every target: 1 if the scrape of the exporter worked. The exporter creates `mysql_up`: 1 if the exporter could reach MySQL. If `up` is 1 and `mysql_up` is 0, the exporter is alive but the database is not answering it. postgres_exporter has `pg_up` and redis_exporter has `redis_up` for the same reason.

---

## 6. Blackbox Exporter: Checking From the Outside

Every exporter so far looks *inside* a system. blackbox_exporter looks from the outside, the way a customer does. It probes a URL, port or DNS name and reports whether it worked, how long it took and when the TLS certificate expires.

```yaml
modules:
  http_2xx:
    prober: http
    timeout: 5s
    http:
      method: GET
      valid_status_codes: []
      preferred_ip_protocol: ip4
```

*blackbox.yml: an empty valid_status_codes list means any 2xx status counts as success.*

One blackbox_exporter can probe hundreds of URLs. This is called the **multi target pattern**: Prometheus passes the real target as a URL parameter and always scrapes the exporter's address.

```yaml
  - job_name: blackbox-http
    metrics_path: /probe
    params:
      module: [http_2xx]
    static_configs:
      - targets:
          - https://shop.example.in/health
          - https://api.example.in/v1/ping
    relabel_configs:
      - source_labels: [__address__]
        target_label: __param_target
      - source_labels: [__param_target]
        target_label: instance
      - target_label: __address__
        replacement: 10.20.1.5:9115
```

*The three relabel rules move the URL into ?target=, keep it as the instance label and point the scrape at the exporter.*

![Blackbox multi target flow in two rows. First row: the target list holds the shop and API URLs. Relabel, in yellow, moves the URL to the target parameter and scrapes port 9115. blackbox_exporter runs the http_2xx module. Second row: your website answers the probe. Probe metrics, in black, report success, status and TLS.](../images/monitoring-logging-exporters/1796025611216-463755609.png)

*Prometheus scrapes the exporter; the exporter probes the real URL on its behalf.*

```bash
curl -s 'http://localhost:9115/probe?target=https://shop.example.in/health&module=http_2xx' | grep -E '^probe_(success|http_status_code|duration_seconds|ssl_earliest_cert_expiry) '
```

```plaintext
probe_duration_seconds 0.184212
probe_http_status_code 200
probe_ssl_earliest_cert_expiry 1.8011808e+09
probe_success 1
```

Alerting on `probe_ssl_earliest_cert_expiry - time() < 14 * 86400` warns you two weeks before a certificate expires, which saves many embarrassing Monday mornings.

---

## 7. When No Exporter Exists: Textfile and Python

Some numbers have no exporter, like whether last night's backup worked. For a cron job on a machine that already runs node_exporter, the **textfile collector** is the simplest answer. The job writes a `.prom` file and node_exporter includes it in every scrape.

```bash
#!/usr/bin/env bash
set -euo pipefail
dir=/var/lib/node_exporter/textfile
tmp="$(mktemp "$dir/backup.prom.XXXXXX")"
start=$(date +%s)
if /usr/local/bin/run-backup.sh; then status=1; else status=0; fi
end=$(date +%s)
cat > "$tmp" <<EOF
# HELP backup_last_success 1 if the last nightly backup worked
# TYPE backup_last_success gauge
backup_last_success $status
# HELP backup_last_run_timestamp_seconds When the last backup finished
# TYPE backup_last_run_timestamp_seconds gauge
backup_last_run_timestamp_seconds $end
# HELP backup_duration_seconds How long the last backup took
# TYPE backup_duration_seconds gauge
backup_duration_seconds $((end - start))
EOF
chmod 644 "$tmp"
mv "$tmp" "$dir/backup.prom"
```

*Write to a temporary file and mv it into place, so node_exporter never reads a half written file.*

For a system with an API, a small custom exporter in Python with the official `prometheus_client` library is about 40 lines. Ruhi's team later wrote one for the rider dispatch service, which kept its queue in an internal admin endpoint.

```python
import json
import time
import urllib.request

from prometheus_client import start_http_server
from prometheus_client.core import REGISTRY, GaugeMetricFamily


class DispatchCollector:
    def __init__(self, url):
        self.url = url

    def collect(self):
        up = GaugeMetricFamily("dispatch_up", "1 if the dispatch admin API answered")
        pending = GaugeMetricFamily(
            "dispatch_pending_orders",
            "Orders waiting for a rider",
            labels=["zone"],
        )
        try:
            with urllib.request.urlopen(self.url, timeout=3) as resp:
                data = json.load(resp)
        except (OSError, ValueError):
            up.add_metric([], 0)
            yield up
            return
        up.add_metric([], 1)
        for zone, count in data["pending"].items():
            pending.add_metric([zone], count)
        yield up
        yield pending


if __name__ == "__main__":
    REGISTRY.register(DispatchCollector("http://127.0.0.1:8081/admin/queue"))
    start_http_server(9800)
    while True:
        time.sleep(60)
```

*A custom collector reads fresh data on every scrape and exposes its own up metric when the API fails.*

> 💡 **The one exporter per instance rule**
> 
> Run one exporter next to each thing it watches: one node_exporter per server, one mysqld_exporter per database. A single exporter that fans out to 50 databases makes every scrape slow and turns one exporter crash into 50 blind spots. Blackbox and SNMP exporters are the deliberate exception, because probing from the outside is their whole job.

---

## 8. Ruhi's Friday Night, Replayed Properly

Ruhi spent the next week closing the gap. The steps took about a day of work in total.

1. **Host metrics:** node_exporter on all 14 servers through the existing Ansible role, scraped every 15 seconds.
2. **Database metrics:** mysqld_exporter beside the primary and both replicas, with the least privilege user above.
3. **Outside view:** one blackbox_exporter probing the shop, the orders API and the payment callback URL.
4. **Backup check:** the textfile script added to the nightly backup cron.
5. **Alert rules:** connections above 80% of the limit, and the exporter unable to reach MySQL.

```yaml
groups:
  - name: mysql
    rules:
      - alert: MySQLConnectionsHigh
        expr: mysql_global_status_threads_connected / mysql_global_variables_max_connections > 0.8
        for: 5m
        labels:
          severity: page
        annotations:
          summary: "MySQL connections above 80% on {{ $labels.instance }}"
      - alert: MySQLExporterCannotConnect
        expr: mysql_up == 0
        for: 2m
        labels:
          severity: page
        annotations:
          summary: "mysqld_exporter on {{ $labels.instance }} cannot reach MySQL"
```

Three weeks later another batch job leaked connections. This time the `MySQLConnectionsHigh` alert paged Ruhi at 7:55 PM when connections crossed 400, a full 25 minutes before the limit. Ruhi killed the job, the dinner rush went through with zero failed orders, and the post incident review took ten minutes instead of a whole afternoon.

---

## 9. Myths and Mistakes Beginners Make

**✅ Pros**

- Reality: if you own the code, a client library inside the app is better than any exporter.
- Reality: most exporters read on demand, so data is as fresh as the scrape.
- Reality: an exporter is a process that can crash, so its own up metric needs an alert too.
- Reality: an exporter needs only read access, and should get only that.

**❌ Cons**

- Myth: every service needs an exporter to be monitored.
- Myth: exporters push data to Prometheus on their own schedule.
- Myth: once installed, an exporter never needs watching.
- Myth: a database exporter needs an admin or root account.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Writing a custom exporter first | Weeks spent on something that already exists | Check the official exporters list first |
| Running exporters as root | A bug in the exporter becomes a root compromise | Use a system user and least privilege grants |
| Exposing 9100 or 9104 to the internet | Anyone can read your internal details | Allow the port only from the Prometheus server |
| One exporter for many databases | Slow scrapes and one crash blinds everything | One exporter per instance, except blackbox |
| Alerting only on up | Exporter alive, database down, no page | Also alert on mysql_up, pg_up or redis_up |
| Writing .prom files in place | node_exporter reads half written files | Write a temp file, then mv it into place |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is an exporter and when do you need one? | Translates a third party system into the Prometheus format; use it when you cannot instrument the code |
| Exporter or client library? | Own the code, instrument directly; do not own it, use an exporter |
| up is 1 but mysql_up is 0. What does it mean? | Exporter reachable, database not; check credentials, network and MySQL itself |
| How does blackbox_exporter probe many URLs? | Multi target pattern: relabel the URL into __param_target, scrape the exporter address |
| How do you get a cron job's result into Prometheus? | Textfile collector with atomic writes, or Pushgateway for short batch jobs without node_exporter |

#### A weak answer and a strong one

> An exporter is a plugin that sends metrics to Prometheus. We use node_exporter for servers.

> An exporter translates a system I cannot instrument, like Linux or MySQL, into the Prometheus text format on a /metrics endpoint, and Prometheus pulls from it. For our own services we use client libraries instead. We run one exporter per instance with least privilege users, and we alert on both up and the exporter's own mysql_up, because once an exporter stayed healthy while the database behind it was refusing connections.

The strong answer gets the direction right (Prometheus pulls), separates exporters from client libraries, and shows production judgement with a real reason.

---

## 11. Try This Today

Everything here is free and runs on a laptop with Docker in about 20 minutes.

- **Start node_exporter:** `docker run -d --name node -p 9100:9100 prom/node-exporter`, then `curl -s localhost:9100/metrics | grep ^node_load`. Inside Docker Desktop it reports the Docker VM, which is fine for practice.
- **Start blackbox_exporter:** `docker run -d --name bb -p 9115:9115 prom/blackbox-exporter`, then probe a site you own with the `/probe?target=...&module=http_2xx` URL above.
- **Read the certificate date:** convert `probe_ssl_earliest_cert_expiry` with `date -d @VALUE` on Linux or `date -r VALUE` on a Mac.
- **Write a textfile metric:** create `lab.prom` with one gauge and mount its folder into node_exporter using `--collector.textfile.directory`.

---

## 12. Key Takeaways

- An exporter translates a system you cannot change into the Prometheus text format on /metrics.
- Instrument your own code with client libraries; use exporters for everything else.
- node_exporter on every server, a database exporter per database and blackbox_exporter for the outside view cover most needs.
- Alert on both up and the exporter's own up metric such as mysql_up.
- Run one exporter per instance with least privilege, and keep its port private.
- Next up is **Service Discovery**, which shows how Prometheus finds all these exporters on its own instead of a hand written target list.
