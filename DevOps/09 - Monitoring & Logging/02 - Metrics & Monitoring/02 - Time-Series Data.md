# Time-Series Data

*Monitoring & Logging › Metrics & Monitoring*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-time-series-data

Meher joined a logistics company in Gurugram as a platform engineer. The company ran about 400 servers across warehouses and offices, and an old in house agent sent 60 numbers from each server every 15 seconds: CPU, memory, disk, queue sizes, scanner counts. All of it went into one PostgreSQL table on Amazon RDS called `metrics`, with columns for time, host, name and value. It had worked fine in the first month.

By the time Meher arrived, the table was adding about 138 million rows a day and had grown to 1.1 TB. A Grafana panel showing seven days of CPU for one warehouse took 90 seconds to load, and the weekly capacity review timed out completely. Autovacuum ran all day, and the RDS bill for that single database had crossed ₹1.2 lakh a month. During the Diwali peak, a sorting line in Bilaspur slowed down and nobody could pull up its history in time. Meher's manager put it plainly: "We are storing a lot of numbers and we cannot read any of them."

![Map of this topic. A black header node labelled Time-Series Data points to a dashed box with six parts. Yellow: series and samples, labels plus a time and a value. Yellow: querying over time, instant, range and step. White: why SQL struggles, rows, indexes and bloat. White: retention and rollups, raw, 5 minute and 1 hour. White: inside the TSDB, head, WAL and blocks. Grey: interview questions, what they really ask.](../images/monitoring-logging-time-series-data/1796025653367-326185830.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Time-Series Data Actually Is

> 💡 **In one line**
> 
> Time-series data is a sequence of values for the same thing, each stamped with the time it was measured, stored in time order so you can see how that thing changed.

In the last topic you saw that a metric sample has a name, labels, a value and a timestamp. A **time series** is every sample that shares exactly the same name and labels, lined up by time. Change any label value and you have a different series.

```plaintext
node_load1{instance="wh-bilaspur-07:9100", job="node"}
  10:00:00  0.52
  10:00:15  0.61
  10:00:30  0.58
  10:00:45  1.94
  10:01:00  2.31
```

*One series. The name and labels are its identity. Each line below is one sample: a timestamp and a value.*

Three things make this kind of data special. It almost always arrives in time order. Old points are almost never edited. And you usually read it as a range, such as "the last six hours", not as one row at a time. Databases built around those facts are called **time series databases**, or TSDBs. Prometheus has one built in, and others include VictoriaMetrics, InfluxDB and TimescaleDB, which is an extension on top of PostgreSQL.

---

## 2. Series, Samples and Scale

Before sizing any system, do the arithmetic. It tells you almost everything.

| Quantity | Meher's setup | How it is worked out |
|---|---|---|
| Active series | 24,000 | 400 servers x 60 metrics |
| Samples per second | 1,600 | 24,000 series / 15 second interval |
| Samples per day | About 138 million | 1,600 x 86,400 seconds |
| PostgreSQL size per day | About 18 GB | Roughly 130 bytes per row with indexes |
| Prometheus size per day | About 200 to 280 MB | 1 to 2 bytes per sample after compression |

The sample count is the same in both databases. The difference is how each one stores a sample. That gap, close to a hundred times, is why metrics rarely live in a plain relational table at this scale.

---

## 3. Why a Normal SQL Table Struggles

Relational databases are excellent at what they were built for. Metrics are just a poor fit for the row model.

|  | Plain SQL table | Time series database |
|---|---|---|
| Storage unit | One row per sample, name and host repeated each time | Labels stored once per series, then only time and value |
| Compression | Little, rows are stored as they are | Delta encoding for time, XOR for values |
| Writes | Every insert updates several B tree indexes | Appends to an in memory chunk |
| Deleting old data | Huge DELETE, then vacuum | Drop a whole block directory |
| Range reads | Index scans over millions of rows | Read a few compressed chunks per series |
| Built in functions | You write window queries yourself | rate, avg_over_time, histogram_quantile |

#### How compression gets to 1 or 2 bytes

Prometheus uses ideas from Facebook's Gorilla paper. Timestamps come every 15 seconds, so instead of storing each one, it stores the *difference between differences*. For 10:00:00, 10:00:15 and 10:00:30 the gaps are 15 and 15, so the difference between them is 0, which fits in a single bit. Values are stored as the XOR of the previous value. If the number did not change, the XOR is zero and again costs one bit. On average a sample ends up around 1 to 2 bytes instead of the 16 bytes a raw timestamp and float need.

> **Note**
> 
> TimescaleDB is the exception that proves the rule. It keeps PostgreSQL but adds time partitioned chunks and columnar compression, which is exactly the set of changes a plain table was missing.

---

## 4. Inside the Prometheus TSDB

The on disk layout matters when a disk fills up or a restart is slow.

![How Prometheus stores a sample, in two rows. Top row from left to right: a scraped sample with a time and value is first written to the WAL on disk, which is replayed after a crash, then held in the head block, the last 2 to 3 hours in RAM, highlighted in yellow. Bottom row from left to right: the head is cut into a 2 hour block with chunks, an index and meta file, compaction merges blocks into bigger ones, highlighted in yellow, and retention deletes old blocks, shown in black.](../images/monitoring-logging-time-series-data/1796025654054-243144358.png)

*New samples live in memory and the WAL. Every 2 hours they become an immutable block on disk.*

- **Head block:** the most recent samples, kept in memory so writes and fresh queries are fast.
- **WAL:** the write ahead log in `wal/`. If Prometheus crashes, it replays the WAL to rebuild the head. A large WAL is why restarts can take minutes.
- **Blocks:** every 2 hours the oldest part of the head is written out as a block: a directory holding compressed `chunks`, an `index` from labels to series, and `meta.json`.
- **Compaction:** small blocks are merged into larger ones in the background, up to 10% of the retention time or 31 days, whichever is smaller.
- **Retention:** blocks older than `--storage.tsdb.retention.time`, 15 days by default, are deleted as whole directories.

On a Prometheus container with its data volume at `/prometheus` the layout looks like this; your block names will differ.

```bash
ls /prometheus
ls /prometheus/01M8N6A8V8B2Q7K4R9T3W5X6YZ
cat /prometheus/01M8N6A8V8B2Q7K4R9T3W5X6YZ/meta.json
```

```plaintext
01M8N6A8V8B2Q7K4R9T3W5X6YZ  01M8ND612GC3P8J5S1V7Y9Z0AB  chunks_head  lock  queries.active  wal
chunks  index  meta.json  tombstones
{
  "ulid": "01M8N6A8V8B2Q7K4R9T3W5X6YZ",
  "minTime": 1795996800000,
  "maxTime": 1796004000000,
  "stats": { "numSamples": 11520000, "numSeries": 24000, "numChunks": 96000 },
  "compaction": { "level": 1, "sources": ["01M8N6A8V8B2Q7K4R9T3W5X6YZ"] },
  "version": 1
}
```

*A 2 hour block: 24,000 series x 480 samples each = 11.52 million samples, in chunks of about 120 samples.*

Retention is set with command line flags, not in `prometheus.yml`. A Docker Compose file for a single Prometheus server looks like this.

```yaml
services:
  prometheus:
    image: prom/prometheus:v3.5.0
    command:
      - --config.file=/etc/prometheus/prometheus.yml
      - --storage.tsdb.path=/prometheus
      - --storage.tsdb.retention.time=15d
      - --storage.tsdb.retention.size=40GB
    ports:
      - "9090:9090"
    volumes:
      - ./prometheus.yml:/etc/prometheus/prometheus.yml:ro
      - prom-data:/prometheus
volumes:
  prom-data: {}
```

*compose.yaml: keep 15 days, but never more than 40 GB. Whichever limit is hit first wins.*

---

## 5. Querying Over Time

Every time series query needs two choices: which series, and which slice of time. PromQL has two shapes for this.

| Query | Returns | Used for |
|---|---|---|
| node_load1 | Instant vector: the latest value of each series | Current state, single stat panels |
| node_load1[1m] | Range vector: every raw sample in the last minute | Input to rate(), avg_over_time() and friends |
| avg_over_time(node_load1[5m]) | Instant vector: one smoothed value per series | Hiding short spikes |

A graph is many instant queries run at regular points. The HTTP API calls this a **range query**, and the gap between points is the **step**. Grafana picks the step from the panel width, which is why zooming out changes how spiky a line looks.

```bash
curl -sG localhost:9090/api/v1/query_range \
  --data-urlencode 'query=node_load1{instance="wh-bilaspur-07:9100"}' \
  --data-urlencode 'start=2026-11-30T10:00:00Z' \
  --data-urlencode 'end=2026-11-30T10:03:00Z' \
  --data-urlencode 'step=60s' | jq -c '.data.result[0].values'
```

*Four points, one per minute, for one series.*

```plaintext
[[1796032800,"0.52"],[1796032860,"2.31"],[1796032920,"2.47"],[1796032980,"1.88"]]
```

*Each pair is a Unix timestamp in seconds and the value as a string, which is how the Prometheus API returns floats.*

---

## 6. Retention and Downsampling

Fresh data needs full detail. Data from last March only needs to show the trend. Keeping every 15 second sample forever wastes money, so teams keep raw data for a short time and store **rollups** for longer. Prometheus alone does not downsample. That is the job of a long term store such as Thanos, Grafana Mimir or VictoriaMetrics, or a managed service like Amazon Managed Service for Prometheus.

![Downsampling pipeline in two rows. Top row from left to right: raw 15 second samples in Prometheus for 15 days, highlighted in yellow, then blocks are uploaded by the Thanos sidecar to S3, then the Thanos compactor builds rollups. Bottom row from left to right: a 5 minute rollup kept for 180 days, a 1 hour rollup kept for 2 years, and a year on year graph that loads in seconds, shown in black.](../images/monitoring-logging-time-series-data/1796025654757-899896925.png)

*Raw data stays short and detailed. Rollups keep the long story cheaply.*

```bash
thanos compact \
  --data-dir=/var/thanos/compact \
  --objstore.config-file=/etc/thanos/bucket.yml \
  --retention.resolution-raw=30d \
  --retention.resolution-5m=180d \
  --retention.resolution-1h=2y \
  --wait
```

*The Thanos compactor keeps raw data in S3 for 30 days, 5 minute rollups for 180 days and 1 hour rollups for 2 years.*

| Tier | Resolution | Kept for | Good for |
|---|---|---|---|
| Prometheus local | 15 seconds | 15 days | Incidents and alerts |
| Object storage raw | 15 seconds | 30 days | Post incident reviews |
| 5 minute rollup | 5 minutes | 180 days | Weekly and monthly trends |
| 1 hour rollup | 1 hour | 2 years | Capacity planning, Diwali year on year |

---

## 7. Meher's Migration, Step by Step

1. **Count first:** 24,000 series and 1,600 samples a second, so one Prometheus server per region is plenty.
2. **Swap the agent:** install `node_exporter` on every server and expose custom warehouse numbers from the apps.
3. **Run Prometheus with limits:** 15 days and 40 GB using the retention flags from section 4.
4. **Add the Thanos sidecar:** upload each 2 hour block to an S3 bucket in ap-south-1.
5. **Run the compactor:** with the raw, 5m and 1h retention flags from section 6.
6. **Point Grafana at Thanos Query:** one data source for both recent and old data.
7. **Retire the table:** after a month of running both, drop the old PostgreSQL `metrics` table and shrink the RDS instance.

The seven day warehouse panel now loads in about two seconds. Local Prometheus storage sits near 4 GB, the S3 bucket costs a small fraction of the old RDS bill, and the capacity review compares this Diwali with last Diwali on one graph. When the Bilaspur sorting line slowed again in January, Meher pulled up its full history while the call was still going on.

> 💡 **What changed**
> 
> The numbers were the same 24,000 series. What changed was storing them the way time series want to be stored: labels once, values compressed, old data rolled up and dropped as whole blocks.

---

## 8. Common Myths

**✅ Pros**

- Reality: a TSDB stores the same samples in a fraction of the space and reads ranges much faster.
- Reality: Prometheus is built for weeks of data; long term storage is a separate layer.
- Reality: hourly rollups are enough for trends over months and cost very little.
- Reality: label combinations, not metric names, decide how many series you pay for.

**❌ Cons**

- Myth: any database can store metrics if you add enough indexes.
- Myth: Prometheus should keep years of raw data on one server.
- Myth: you must keep every raw sample forever just in case.
- Myth: storage cost depends on how many metric names you have.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Metrics in a plain SQL table | Huge tables, slow ranges, constant vacuum | Use a TSDB such as Prometheus or VictoriaMetrics |
| No retention size limit | Disk fills and Prometheus stops writing | Set both retention.time and retention.size |
| Raw data kept for years | Storage grows forever for little value | Keep raw short, roll up to 5m and 1h |
| Scrape interval of 1 second everywhere | 15 times the samples of a 15s interval | Use 15s to 60s unless you truly need more |
| Deleting files inside a block by hand | Corrupt blocks and failed startup | Let retention or the admin API remove data |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a time series? | All samples with the same name and labels, ordered by time |
| Why not store metrics in MySQL or PostgreSQL? | Row overhead, index cost, weak compression, expensive deletes |
| How does Prometheus store data? | WAL, in memory head, 2 hour blocks, compaction, retention |
| What is downsampling? | Rolling raw points into 5m or 1h aggregates for long, cheap retention |
| How would you size Prometheus? | Series count times samples per second times bytes per sample |

#### A weak answer and a strong one

> Time series data is data with a timestamp, and you store it in a time series database because it is faster.

> A time series is every sample for one name and label set, in time order. TSDBs exploit that it is append only and read in ranges: Prometheus keeps recent data in a head block backed by a WAL, writes 2 hour compressed blocks at about 1 to 2 bytes a sample, and drops old blocks whole. For long retention I add Thanos or Mimir with 5 minute and 1 hour rollups.

The strong answer explains why a TSDB is faster and knows where Prometheus stops and long term storage begins.

---

## 11. Try This Today

See the TSDB on your own laptop in about 20 minutes, using Docker.

- **Step 1:** save the Compose file from section 4 with a `prometheus.yml` that scrapes Prometheus itself at `localhost:9090`, then run `docker compose up -d`.
- **Step 2:** open `http://localhost:9090`, run `prometheus_tsdb_head_series` to see how many series are active, and `up[1m]` to see raw samples with timestamps.
- **Step 3:** after a few hours, run `docker compose exec prometheus ls /prometheus` and find your first 2 hour block, then read its `meta.json`.
- **Step 4:** work out samples per day for your own company: servers x metrics x 86,400 / scrape interval.

---

## 12. Key Takeaways

- A time series is all samples sharing one name and label set, ordered by time.
- Metrics are append only and read in ranges, which is why dedicated TSDBs exist.
- Prometheus writes to a WAL and in memory head, then cuts 2 hour compressed blocks.
- Compression brings a sample down to about 1 to 2 bytes, far below a SQL row.
- Keep raw data short, roll it up for long term trends, and cap retention by time and size.
- Next up is **Counters**, which covers the metric type that only goes up and why you almost always read it through rate().
