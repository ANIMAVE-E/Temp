# Database Scaling

*Google Cloud › Scalability & Performance*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-database-scaling

Sia was the only SRE at a cricket ticket booking startup in Pune. The whole product sat on one Cloud SQL for PostgreSQL instance with 4 vCPUs and 16 GB of RAM, behind 40 API pods on GKE. On a normal day it cruised at 25% CPU. Then the team announced tickets for an India vs Australia match at 7 PM on a Saturday, and 1.2 lakh people opened the app within ten minutes.

By 7:03 PM CPU was at 97%, p95 latency had gone from 120 milliseconds to 4.8 seconds, and the logs were full of `FATAL: sorry, too many clients already`. Each of the 40 pods held a pool of 10 connections, so the database was juggling 400 connections it could not serve. In panic, someone changed the machine to 16 vCPUs from the console. The change restarted the instance, the app was fully down for a few minutes, and the founders later estimated about ₹9 lakh of lost bookings. The bigger machine helped, but nobody could explain which part of the problem it had actually fixed.

![Map of this topic. A black header node, Database Scaling, points to a dashed group of six parts. Measure first, using Query Insights and metrics. Scale up and out, with a bigger tier, Spanner and AlloyDB. Pool connections, with the Cloud SQL Auth Proxy and PgBouncer. Sia's sale night, fixed properly. Cache and replicas, with Memorystore and read replicas. Interview questions, what they really ask.](../images/gcp-database-scaling/1796027145110-463084504.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Database Scaling Really Means

> 💡 **In one line**
> 
> Database scaling is growing the amount of work a database can handle, either by making one server bigger (vertical), by spreading reads or data across more servers (horizontal), or by sending less work to the database in the first place (pooling, caching and query tuning).

Web servers are easy to scale because they are stateless: add pods and put them behind a load balancer. A database is different. It holds state, every write has to land in one consistent place, and a relational database like PostgreSQL or MySQL has a single primary that accepts writes. That is why database scaling is a ladder of steps, not one switch.

On Google Cloud you have several databases to choose from, and each one scales differently. Picking the right lever for the right bottleneck is the actual skill.

| Service | How it scales | Typical lever you pull |
|---|---|---|
| Cloud SQL (PostgreSQL, MySQL, SQL Server) | Vertical for writes, read replicas for reads | Machine tier, replicas, storage auto increase |
| AlloyDB for PostgreSQL | Vertical primary plus horizontal read pool | Primary CPU count, read pool node count |
| Spanner | Horizontal for reads and writes | Processing units, managed autoscaler |
| Bigtable | Horizontal, nodes per cluster | Node count or autoscaling CPU target |
| Firestore | Automatic, serverless | Good document and key design |
| Memorystore (Redis, Valkey) | Takes reads away from the database | Cache hit ratio, instance size |

---

## 2. Measure Before You Scale

Sia's team scaled blind. The first step is always to find which resource is the bottleneck: CPU, memory, disk IOPS, or connections. On Cloud SQL, turn on Query Insights and look at the instance metrics before touching the tier.

```bash
gcloud sql instances patch bookings-db \
  --insights-config-query-insights-enabled \
  --insights-config-record-application-tags

gcloud sql instances describe bookings-db \
  --format="value(databaseVersion,settings.tier,settings.dataDiskSizeGb,settings.edition)"
```

*Query Insights shows the top queries by load. The describe command confirms what you are actually running.*

```plaintext
POSTGRES_16	db-custom-4-16384	100	ENTERPRISE
```

Then check live connections and the slowest queries from inside the database. This needs the `pg_stat_statements` extension, which you enable with `CREATE EXTENSION` on Cloud SQL.

```bash
psql "host=127.0.0.1 port=5432 dbname=bookings user=sre" -c \
  "SELECT state, count(*) FROM pg_stat_activity GROUP BY state ORDER BY 2 DESC;"

psql "host=127.0.0.1 port=5432 dbname=bookings user=sre" -c \
  "SELECT calls, round(mean_exec_time) AS avg_ms, left(query, 60) AS query
   FROM pg_stat_statements ORDER BY total_exec_time DESC LIMIT 3;"
```

This is the kind of output Sia saw during the sale; your numbers will differ.

```plaintext
 state  | count
--------+-------
 idle   |   268
 active |   121
        |     9
(3 rows)

 calls  | avg_ms |                            query
--------+--------+--------------------------------------------------------------
 912044 |     41 | SELECT * FROM seats WHERE match_id = $1 AND status = $2
  48211 |    388 | SELECT count(*) FROM bookings WHERE user_id = $1 AND crea
  21877 |     19 | UPDATE seats SET status = $1, held_by = $2 WHERE seat_id
(3 rows)
```

Two facts jump out. Most connections are *idle*, so they waste memory without doing work. And the seat map query runs 9 lakh times with the same few inputs, which is a perfect cache candidate. Neither problem is fixed by a bigger machine.

---

## 3. The Scaling Ladder

Climb from the cheapest step to the most expensive one. Each step buys headroom and makes the next step smaller.

![The scaling ladder in seven steps. Top row from left to right: 1 Measure, find the bottleneck, highlighted in yellow. 2 Tune, add indexes. 3 Pool, fewer connections. Second row: 4 Cache, hot reads. 5 Replicas, offload reads. 6 Scale up, a bigger tier. At the bottom in black: 7 Scale out, Spanner or AlloyDB.](../images/gcp-database-scaling/1796027146262-122088963.png)

*Cheap fixes first. Re-architecture last.*

1. **Measure:** find the bottleneck with Query Insights, `pg_stat_statements` and Cloud Monitoring.
2. **Tune:** add the missing index, remove N+1 queries, stop using `SELECT *` on wide tables.
3. **Pool:** put PgBouncer or managed pooling between the app and the database.
4. **Cache:** serve repeated reads from Memorystore with a short TTL.
5. **Replicas:** send reads that tolerate a little lag to read replicas.
6. **Scale up:** move to a bigger tier, ideally before the peak and not during it.
7. **Scale out:** when writes outgrow the biggest single primary, move to Spanner, or use AlloyDB for heavier read and analytics load.

---

## 4. Connections: The Silent Killer

Every PostgreSQL connection is a separate server process that uses memory. Thousands of mostly idle connections hurt even when CPU looks fine. The fix is to let many app connections share a small number of real database connections.

Sia ran PgBouncer in transaction mode as a small Deployment in the cluster, with the Cloud SQL Auth Proxy as a native sidecar so the connection stays encrypted and uses IAM. Native sidecars need Kubernetes 1.29 or later, which current GKE versions have.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: pgbouncer
  namespace: booking
spec:
  replicas: 2
  selector:
    matchLabels:
      app: pgbouncer
  template:
    metadata:
      labels:
        app: pgbouncer
    spec:
      serviceAccountName: pgbouncer
      initContainers:
        - name: cloud-sql-proxy
          image: gcr.io/cloud-sql-connectors/cloud-sql-proxy:2.14.1
          restartPolicy: Always
          args:
            - "--private-ip"
            - "--port=5432"
            - "ticketing-prod:asia-south1:bookings-db"
          resources:
            requests:
              cpu: 250m
              memory: 128Mi
      containers:
        - name: pgbouncer
          image: bitnami/pgbouncer:1.23.1
          ports:
            - containerPort: 6432
          env:
            - name: POSTGRESQL_HOST
              value: "127.0.0.1"
            - name: PGBOUNCER_POOL_MODE
              value: transaction
            - name: PGBOUNCER_MAX_CLIENT_CONN
              value: "2000"
            - name: PGBOUNCER_DEFAULT_POOL_SIZE
              value: "75"
          resources:
            requests:
              cpu: 500m
              memory: 256Mi
```

*Two PgBouncer replicas accept up to 2,000 client connections each but open only 75 real connections each to Cloud SQL.*

The app pods now point at the `pgbouncer` Service on port 6432 instead of the database. 4,000 possible client connections become 150 real ones. In transaction mode, avoid session features such as session level advisory locks and `SET` without `LOCAL`, because consecutive transactions can land on different server connections.

> **Note**
> 
> Cloud SQL Enterprise Plus for PostgreSQL also offers managed connection pooling. Check whether your edition and version support it before you run PgBouncer yourself.

---

## 5. Cache and Read Replicas

The seat map query returned the same answer for thousands of users each second. Sia cached it in Memorystore for Redis with a 5 second TTL. Seat *holds* still go to the primary, because a stale read there would sell one seat twice.

Reports and match listings moved to two read replicas in `asia-south1`. The previous topic covered replicas in depth, so here is the short version of the routing logic.

```python
import os

import psycopg_pool

writer = psycopg_pool.ConnectionPool(os.environ["WRITER_DSN"], min_size=2, max_size=10)
reader = psycopg_pool.ConnectionPool(os.environ["READER_DSN"], min_size=2, max_size=10)


def run(sql, params=(), needs_fresh=False):
    pool = writer if needs_fresh or not sql.lstrip().upper().startswith("SELECT") else reader
    with pool.connection() as conn:
        cur = conn.execute(sql, params)
        return cur.fetchall() if cur.description else cur.rowcount
```

*Writes and reads that must be fresh go to the primary. Everything else goes to the replica endpoint.*

> 💡 **Why reads come first**
> 
> Most apps read far more than they write, often ten to one or more. Moving reads to a cache and replicas frees the single primary to do the one thing only it can do: accept writes.

---

## 6. Scaling Up Cloud SQL Without Surprises

Vertical scaling is still the right move when the primary is truly CPU or memory bound after tuning. Do it on purpose, in a quiet window, not during the sale.

```bash
gcloud sql instances patch bookings-db \
  --tier=db-custom-8-32768

gcloud sql instances patch bookings-db \
  --storage-auto-increase
```

*Changing the tier restarts the instance. Storage auto increase grows the disk before it fills.*

```plaintext
The following message will be used for the patch API method.
{"name": "bookings-db", "project": "ticketing-prod", "settings": {"tier": "db-custom-8-32768"}}
Patching Cloud SQL instance...done.
Updated [https://sqladmin.googleapis.com/sql/v1beta4/projects/ticketing-prod/instances/bookings-db].
```

- **Downtime:** on Cloud SQL Enterprise edition a tier change restarts the instance. Enterprise Plus is designed for near zero downtime on planned operations like this, but still test it first.
- **Storage:** can grow automatically but can never shrink. Bigger disks on Cloud SQL also get more IOPS.
- **Flags:** `--database-flags` replaces the whole flag list, so always pass every flag you want to keep, including `max_connections`.
- **Ceiling:** there is a largest machine type. If even that is not enough for your writes, you need a different database, not a bigger tier.

---

## 7. Scaling Out: Spanner, AlloyDB and Bigtable

When one primary cannot take the write load, Google Cloud has databases built to spread it. Spanner splits data across many servers and scales both reads and writes. One node equals 1,000 processing units, and you can start as small as 100.

```bash
gcloud spanner instances update tickets-inst \
  --autoscaling-min-processing-units=1000 \
  --autoscaling-max-processing-units=6000 \
  --autoscaling-high-priority-cpu-target=65 \
  --autoscaling-storage-target=90
```

*The managed autoscaler adds or removes capacity to keep high priority CPU near 65%. It needs Enterprise edition or higher.*

AlloyDB keeps one PostgreSQL compatible primary for writes but adds a read pool instance with several nodes behind one IP address, so you scale reads by changing a single number.

```bash
gcloud alloydb instances create bookings-read \
  --cluster=bookings --region=asia-south1 \
  --instance-type=READ_POOL --cpu-count=4 \
  --read-pool-node-count=3
```

Bigtable, built for huge key value workloads like events and time series, scales by nodes per cluster and supports autoscaling on CPU.

```bash
gcloud bigtable clusters update events-c1 --instance=events \
  --autoscaling-min-nodes=3 --autoscaling-max-nodes=12 \
  --autoscaling-cpu-target=60
```

---

## 8. Sia's Sale Night, Replayed Properly

Three weeks later the team sold tickets for the final. This time Sia had a plan and a load test behind it.

![Architecture after the fix. At the top in black, 40 GKE pods running the booking API. They send hot reads such as seat maps and the match list to Memorystore, in yellow. They send database traffic to PgBouncer, in yellow, which turns 4,000 client connections into 150 real ones. PgBouncer sends writes and fresh reads to the Cloud SQL primary and listings and reports to two read replicas. A dotted line shows asynchronous replication from the primary to the replicas.](../images/gcp-database-scaling/1796027147584-665349574.png)

*Fewer connections, fewer repeated reads, and a primary that only does what it must.*

- An index on `bookings(user_id, created_at)` took the 388 ms count query down to 3 ms.
- PgBouncer cut real connections from 400 to 150, and memory pressure disappeared.
- The seat map cache hit 94% of reads, so the primary saw a fraction of the traffic.
- The tier went to 8 vCPUs a day before, in a planned window, not mid sale.

1.8 lakh users arrived in ten minutes. Primary CPU peaked at 55%, p95 stayed at 180 ms, and not one `too many clients` error appeared. The extra cost of the replicas, cache and bigger tier came to about ₹38,000 a month, far less than one bad sale night.

---

## 9. Myths and Mistakes Beginners Make

**✅ Pros**

- Reality: most database pain is queries, connections and repeated reads, and those fixes cost little.
- Reality: read replicas help reads only. Every write still goes to the primary.
- Reality: a planned scale up in a quiet window is routine; an emergency one during peak causes the outage.
- Reality: Spanner is worth it when writes outgrow one machine or you need multi region consistency.

**❌ Cons**

- Myth: a slow database always needs a bigger machine.
- Myth: adding replicas will fix a write heavy workload.
- Myth: scaling up is always safe to do whenever CPU goes high.
- Myth: every growing startup should move to Spanner straight away.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Scaling the tier during the incident | The restart adds downtime on top of slowness | Scale before peaks; pool and cache during the incident |
| Big app side pools on every pod | Pods times pool size exceeds max_connections | Small app pools plus PgBouncer or managed pooling |
| Reading a just written row from a replica | Users see old data and retry or double book | Read your own writes from the primary |
| Patching only one database flag | Other flags silently reset to defaults | Pass the full flag list every time |
| Caching data that must be exact | Two users buy the same seat | Cache listings, never holds or balances |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How would you scale a slow Cloud SQL database? | Measure first, tune queries, pool, cache, replicas, then tier, then Spanner |
| Vertical vs horizontal scaling for databases? | One bigger box with a ceiling versus many boxes with consistency trade offs |
| Why do too many connections hurt PostgreSQL? | Process per connection, memory per process, contention; fix with pooling |
| When would you choose Spanner over Cloud SQL? | Writes beyond one primary, global consistency, high availability needs |
| How do you handle replica lag in the app? | Route fresh reads to the primary, monitor lag, tolerate lag only where safe |

#### A weak answer and a strong one

> If the database is slow I would increase the machine size or add more replicas until it is fast again.

> I would first find the bottleneck with Query Insights and pg_stat_statements. In one sale incident most connections were idle and one seat query ran nine lakh times, so we added PgBouncer, a short Memorystore cache and an index before touching the tier. Replicas took the reports, the primary kept writes, and we scaled the tier in a planned window. If writes ever outgrow the largest primary, Spanner with the managed autoscaler is the next step.

The strong answer shows an order of operations, uses real tools, and explains why each step matters.

---

## 11. Try This Today

Use the Google Cloud free trial credit, and delete everything afterwards.

- **Create:** the smallest Cloud SQL for PostgreSQL instance in `asia-south1` and enable Query Insights.
- **Load:** run `pgbench -i -s 10` and then `pgbench -c 50 -j 4 -T 60` from a small VM, and note the transactions per second.
- **Pool:** run PgBouncer on the same VM in transaction mode, point pgbench at port 6432 with 200 clients, and compare.
- **Observe:** open Query Insights and the CPU and connections charts for both runs.
- **Clean up:** `gcloud sql instances delete` your instance so the credit is not used up.

---

## 12. Key Takeaways

- Database scaling is a ladder: measure, tune, pool, cache, replicas, scale up, then scale out.
- Connections are a resource; PgBouncer or managed pooling turns thousands of clients into a few real connections.
- Read replicas and Memorystore take reads away; only the primary can take writes.
- Scale Cloud SQL tiers in a planned window because a tier change can restart the instance.
- Spanner, AlloyDB read pools and Bigtable autoscaling are the horizontal options when one primary is not enough.
- Next up is **Cloud Storage Performance**, which shows how to get high throughput from buckets with parallel uploads, good object naming and the right location.
