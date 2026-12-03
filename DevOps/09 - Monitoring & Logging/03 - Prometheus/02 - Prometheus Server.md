# Prometheus Server

*Monitoring & Logging › Prometheus*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-prometheus-server

Yash looked after the platform at a digital lending startup in Mumbai. One Prometheus server on a 4 vCPU, 16 GB EC2 instance watched about 120 services, and it had run quietly for a year. Then, on a Wednesday, a developer added a `user_id` label to the `http_requests_total` counter to debug one customer's complaint. With 18 lakh active borrowers, every user became a new time series.

Active series climbed from about 4 lakh to 65 lakh in three days. At 2:30 AM on Saturday the Linux OOM killer stopped Prometheus. systemd restarted it, the server spent 25 minutes replaying its write ahead log, then ran out of memory again. For almost two hours there were no metrics and, worse, no alerts. A loan disbursal job failed during that window and nobody was paged.

The previous lesson showed where the server sits in the architecture. This lesson opens the server itself: how to run it, what its flags do, how it scrapes and stores data, and the few numbers that would have warned Yash days before the crash.

![Map of this topic. A black header node reads Prometheus Server and points to six parts in two rows. First row: running it properly with the binary, flags and systemd. The scrape loop: pull, relabel, limit. Inside the TSDB: WAL, head and blocks. Second row: health and cardinality, the numbers to watch. The 2:30 AM crash, Yash's runaway label. Interview questions on OOM, retention and reload.](../images/monitoring-logging-prometheus-server/1796024016474-695056359.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Server Does

> 💡 **In one line**
> 
> The Prometheus server is a single Go binary that discovers targets, scrapes their metrics, writes them to its own time series database on local disk, evaluates recording and alerting rules, and answers PromQL queries over HTTP on port 9090.

There is no separate database to install and no cluster to form. One process does everything, which makes Prometheus easy to start and easy to reason about. The flip side is that one server has limits: its RAM, its disk and its CPU decide how many series it can handle. Most of running Prometheus well is staying inside those limits.

- **Retrieval:** the scrape manager that keeps a loop running for every target.
- **TSDB:** the storage engine with an in memory head block, a write ahead log and on disk blocks.
- **Rule manager:** runs recording and alerting rules every evaluation interval.
- **Web and API:** serves the UI, the `/api/v1` query API and health endpoints.

---

## 2. Installing and Running It Properly

On a plain Linux server, the official release is a tarball with two binaries. Prometheus 3 no longer ships the old consoles folders.

```bash
VERSION=3.5.0
curl -sSLO "https://github.com/prometheus/prometheus/releases/download/v${VERSION}/prometheus-${VERSION}.linux-amd64.tar.gz"
tar xzf "prometheus-${VERSION}.linux-amd64.tar.gz"
sudo install -m 0755 "prometheus-${VERSION}.linux-amd64/prometheus" "prometheus-${VERSION}.linux-amd64/promtool" /usr/local/bin/
sudo useradd --system --no-create-home --shell /usr/sbin/nologin prometheus
sudo mkdir -p /etc/prometheus /var/lib/prometheus/data
sudo chown -R prometheus:prometheus /var/lib/prometheus
prometheus --version | head -1 | cut -d ' ' -f1-3
```

*Download a pinned version, install both binaries, and create a locked down system user that owns the data folder.*

```plaintext
prometheus, version 3.5.0
```

Then run it as a systemd service so it starts on boot and restarts after a crash. Save this as `/etc/systemd/system/prometheus.service`:

```plaintext
[Unit]
Description=Prometheus server
Wants=network-online.target
After=network-online.target

[Service]
User=prometheus
Group=prometheus
ExecStart=/usr/local/bin/prometheus \
  --config.file=/etc/prometheus/prometheus.yml \
  --storage.tsdb.path=/var/lib/prometheus/data \
  --storage.tsdb.retention.time=30d \
  --storage.tsdb.retention.size=160GB \
  --web.listen-address=0.0.0.0:9090 \
  --web.enable-lifecycle
ExecReload=/bin/kill -HUP $MAINPID
Restart=on-failure
LimitNOFILE=65536

[Install]
WantedBy=multi-user.target
```

```bash
sudo systemctl daemon-reload
sudo systemctl enable --now prometheus
systemctl is-active prometheus
```

```plaintext
active
```

#### The flags that matter most

| Flag | Default | What it controls |
|---|---|---|
| --config.file | prometheus.yml | Path to the main config file |
| --storage.tsdb.path | data/ | Where the TSDB lives; put it on a fast, dedicated disk |
| --storage.tsdb.retention.time | 15d | How long data is kept |
| --storage.tsdb.retention.size | 0 (off) | Maximum disk used by blocks; oldest blocks go first |
| --web.listen-address | 0.0.0.0:9090 | Address and port for the UI and API |
| --web.enable-lifecycle | off | Allows POST /-/reload and /-/quit over HTTP |
| --query.timeout | 2m | Longest a single query may run |

When both retention flags are set, whichever limit is hit first wins. Yash's 200 GB disk now keeps 30 days or 160 GB, leaving room for the WAL and compaction.

---

## 3. The Scrape Loop

For every target, the server runs its own loop on the scrape interval. Each round follows the same steps.

![Scrape loop for one target in two rows. Top row from left to right: the target list comes from service discovery. The server scrapes with GET /metrics every 15 seconds. Metric relabeling, highlighted in yellow, drops or renames series. Second row: the sample limit check, highlighted in yellow, fails the scrape if there are too many samples. Finally the samples are appended to the TSDB, in black, together with up and scrape statistics.](../images/monitoring-logging-prometheus-server/1796024017277-110691649.png)

*Relabeling and the sample limit sit between the target and your disk. They are your guards against bad metrics.*

Every scrape also creates a few metrics about itself, which are the first things to check when a target misbehaves:

- **up:** 1 if the scrape worked, 0 if it failed.
- **scrape_duration_seconds:** how long the scrape took. It must stay under `scrape_timeout`, which defaults to 10 seconds.
- **scrape_samples_scraped:** how many samples the target exposed.
- **scrape_samples_post_metric_relabeling:** how many were kept after relabeling.

Here is the job Yash added for the API services after the incident. The guards are the last two keys:

```yaml
scrape_configs:
  - job_name: api
    scrape_interval: 15s
    scrape_timeout: 10s
    kubernetes_sd_configs:
      - role: pod
    relabel_configs:
      - source_labels: [__meta_kubernetes_pod_label_app]
        regex: (.+)-api
        action: keep
    metric_relabel_configs:
      - source_labels: [user_id]
        regex: .+
        action: drop
    sample_limit: 50000
```

*relabel_configs runs before the scrape and picks targets. metric_relabel_configs runs after it and filters the series. sample_limit fails the whole scrape if a target exposes more than 50,000 samples after relabeling.*

> **Note**
> 
> A failed scrape from sample_limit sets up to 0 and stores nothing from that target. That sounds harsh, but it turns a server wide outage into one loud, visible target problem.

---

## 4. Inside the TSDB

The storage engine is what decides how much memory and disk the server needs. Every new sample is logged to the WAL and kept in memory before it ever reaches a block.

![TSDB data path in two rows. Top row from left to right: scraped samples, shown in black, arrive every 15 seconds. They are logged to the WAL on disk, which is replayed on restart, and kept in the head block, highlighted in yellow, which holds the newest hours in RAM. Second row: from the head block a persistent block is cut every 2 hours. Compaction merges blocks into bigger ones. Retention, shown in black, deletes the oldest blocks.](../images/monitoring-logging-prometheus-server/1796024018008-127158588.png)

*Fresh data lives in memory and the WAL. Older data lives in immutable blocks on disk.*

- **Head block:** the newest data, kept in memory with recent chunks memory mapped from disk. Every active series costs RAM here, which is why series count drives memory use.
- **WAL:** the write ahead log in `wal/`, written in 128 MB segments. After a crash or restart, Prometheus replays it to rebuild the head. Large WALs mean long restarts, and the server is not ready until the replay ends.
- **Blocks:** every 2 hours the head is cut into an immutable block folder named with a ULID, holding chunks, an index and a metadata file.
- **Compaction:** merges small blocks into bigger ones, up to 10% of retention or 31 days, whichever is smaller.

```bash
sudo ls /var/lib/prometheus/data
```

```plaintext
01M7ZM7Q80Z608JJE7MH7T4JNZ
01M84S1580XDWM4J44333AAQCT
01M84ZWWG02BMC3XG3RF2DG2BW
chunks_head
lock
queries.active
wal
```

This listing is from Yash's server; your block names will differ. Never edit or delete files in here while Prometheus runs, and never put the data folder on NFS, which the Prometheus docs say is not supported.

---

## 5. Config Checks and Safe Reloads

A typo in `prometheus.yml` can stop the server from starting. Check the config with `promtool` before every change, then reload without a restart, which also avoids a WAL replay.

```bash
promtool check config /etc/prometheus/prometheus.yml
sudo systemctl reload prometheus
curl -s -X POST http://localhost:9090/-/reload
```

*systemctl reload sends SIGHUP through ExecReload. The HTTP reload works only because the unit enables --web.enable-lifecycle. Use one of the two.*

```plaintext
Checking /etc/prometheus/prometheus.yml
  SUCCESS: 1 rule files found
 SUCCESS: /etc/prometheus/prometheus.yml is valid prometheus config file syntax

Checking /etc/prometheus/rules/node.yml
  SUCCESS: 3 rules found
```

If a reload fails, Prometheus keeps running with the old config and logs the error, and the metric `prometheus_config_last_reload_successful` drops to 0. Alert on it. Also remember that lifecycle endpoints have no login of their own, so keep port 9090 private or protect it with `--web.config.file`, which adds TLS and basic auth.

---

## 6. Health and Cardinality: The Numbers to Watch

Prometheus monitors itself. It scrapes its own /metrics by default, and a few endpoints tell you its state.

```bash
curl -s http://localhost:9090/-/healthy
curl -s http://localhost:9090/-/ready
```

```plaintext
Prometheus Server is Healthy.
Prometheus Server is Ready.
```

While the WAL is replaying, `/-/ready` returns HTTP 503, which is exactly what Yash saw for 25 minutes. The most important number, though, is the count of active series in the head block, because memory grows with it. A common rule of thumb is a few kilobytes of RAM per active series, so 65 lakh series could never fit in 16 GB.

```bash
curl -s http://localhost:9090/api/v1/status/tsdb \
  | jq -c '.data.headStats.numSeries, .data.seriesCountByMetricName[:3][], .data.labelValueCountByLabelName[:2][]'
```

*The TSDB status API lists the metric names and labels with the most series. The same data appears in the web UI under Status, TSDB Status.*

```plaintext
6487213
{"name":"http_requests_total","value":5912340}
{"name":"http_request_duration_seconds_bucket","value":214560}
{"name":"node_cpu_seconds_total","value":3840}
{"name":"user_id","value":1840221}
{"name":"pod","value":1310}
```

This is what Yash captured on the Friday evening, hours before the crash. One label, `user_id`, had over 18 lakh values, and one metric held 91% of all series. Two self metrics make this visible every day:

```plaintext
prometheus_tsdb_head_series

delta(prometheus_tsdb_head_series[1d]) > 500000
```

*The first is the active series count. The second is an alert condition for growth of more than 5 lakh series in a day.*

---

## 7. Yash's Fix, Step by Step

1. **Stop the crash loop:** resize the instance to 32 GB for the night so the WAL replay can finish and alerts come back.
2. **Find the culprit:** query `/api/v1/status/tsdb` and spot `user_id` with 18 lakh values.
3. **Drop it at the door:** add the `metric_relabel_configs` rule that drops any series carrying a `user_id` label, check with promtool and reload.
4. **Fix the source:** the app team removes the label the next morning and moves per user debugging to logs, where it belongs.
5. **Add guards:** `sample_limit` on every job, a series growth alert and an alert on `prometheus_config_last_reload_successful`.
6. **Right size retention:** set 30 days or 160 GB so the disk can never fill.

A week later, head series were back to about 4.1 lakh and memory use settled under 6 GB, so the instance went back to 16 GB.

> 💡 **The lesson Yash wrote in the runbook**
> 
> Prometheus rarely dies from too many targets. It dies from too many series. Watch prometheus_tsdb_head_series like you watch disk space, and never let an unbounded value such as a user ID, email or order ID become a label.

---

## 8. Common Myths

**✅ Pros**

- Reality: memory follows active series, not the number of targets or the scrape interval alone.
- Reality: a reload applies most config changes with no restart and no WAL replay.
- Reality: retention.size protects the disk; retention.time alone can still fill it.
- Reality: labels must have a small, bounded set of values; IDs belong in logs or traces.

**❌ Cons**

- Myth: more RAM is the only fix when Prometheus runs out of memory.
- Myth: every config change needs a full restart of the server.
- Myth: the default 15 days of retention always fits on the disk.
- Myth: adding a label is free, so label everything you might filter on.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Labels with user IDs, emails or URLs with IDs | Series explode and the server runs out of memory | Keep label values bounded; put IDs in logs |
| Restarting to apply config | Long WAL replay with no alerts during it | Run promtool check config, then reload |
| Only time based retention | The disk fills and Prometheus stops writing | Set retention.size as well |
| Opening port 9090 to the internet with lifecycle on | Anyone can reload or stop the server | Keep it private or use --web.config.file |
| Data folder on NFS | Corruption and odd lock errors | Use a local or block storage disk such as EBS |

---

## 10. Interview Questions on This Topic

Server internals come up in SRE interviews, usually through a story about memory or disk.

| Question | What a strong answer includes |
|---|---|
| Prometheus keeps getting OOM killed. What do you check? | Head series count, TSDB status for top labels, recent label changes, sample_limit |
| How does the TSDB store data? | WAL plus in memory head, 2 hour blocks, compaction, retention |
| How do you apply a config change safely? | promtool check config, then SIGHUP or POST /-/reload with lifecycle enabled |
| What is the difference between relabel_configs and metric_relabel_configs? | Before the scrape on targets versus after the scrape on series |
| Why is restart slow on a big server? | WAL replay rebuilds the head; the server is not ready until it ends |

#### A weak answer and a strong one

> If Prometheus runs out of memory, I would give it a bigger machine and restart it.

> Memory follows active series in the head block, so I would check prometheus_tsdb_head_series and the TSDB status page for the label with the most values. In one incident a user_id label pushed us from 4 lakh to 65 lakh series. I dropped it with metric_relabel_configs, reloaded instead of restarting to avoid a WAL replay, added sample_limit per job and an alert on series growth.

The strong answer explains why memory grows, shows how to find the cause, fixes it at the source and adds guards for next time.

---

## 11. Try This Today

About 30 minutes on your laptop, free.

- **Start a server:** `docker run -d --name prom -p 9090:9090 prom/prometheus:v3.5.0 --config.file=/etc/prometheus/prometheus.yml --web.enable-lifecycle`. Passing any flag replaces the image defaults, so the config path is given again.
- **Check health:** curl `/-/healthy` and `/-/ready`.
- **Look at series:** open Status, TSDB Status in the UI and note the top metric names, then query `prometheus_tsdb_head_series`.
- **Watch the scrape:** query `scrape_duration_seconds` and `scrape_samples_scraped` for the prometheus job.
- **Reload:** run `curl -X POST localhost:9090/-/reload` and check `prometheus_config_last_reload_successful`.

---

## 12. Key Takeaways

- The Prometheus server is one binary that scrapes, stores, evaluates rules and serves PromQL on port 9090.
- Run it as a systemd service with pinned versions, a dedicated user and both retention flags.
- metric_relabel_configs and sample_limit guard the server against bad metrics from one target.
- The TSDB keeps fresh data in a memory head plus a WAL, and older data in 2 hour blocks that compact.
- Active series drive memory, so watch prometheus_tsdb_head_series and keep labels bounded.
- Next up is **Exporters**, which explains how node_exporter, blackbox_exporter and others turn any system into metrics Prometheus can scrape.
