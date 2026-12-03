# AlloyDB

*Google Cloud › Database Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-alloydb

Siddhant was the platform engineer at a B2B billing startup in Pune. About 4,000 small businesses used the product to raise GST invoices, and everything sat in one Cloud SQL for PostgreSQL instance with 16 vCPUs and 1.8 TB of data. For 27 days a month it was boring in the best way. Then month end arrived. Every customer opened the same reports page at once, each report scanned a slice of an invoices table with about 900 million rows, and CPU sat at 95% for hours.

The painful part was that reports and invoices fought over the same machine. On the last day of October the p95 latency of the create invoice API climbed from 120 ms to 2.8 seconds, and 340 invoices failed outright. The team had tried a Cloud SQL read replica for reports, but during the heaviest hour the replica fell six minutes behind and customers saw totals that did not match their own records. Support logged 210 tickets in two days. The CTO asked Siddhant one direct question: would AlloyDB fix this, or was it just a faster sounding name?

![Map of this topic. At the top is AlloyDB. Below it are six parts: what AlloyDB is, PostgreSQL rebuilt by Google. Compute and storage, split for speed. Clusters and read pools, built with gcloud and Terraform. Columnar engine, fast reports on live data. Siddhant's migration, month end fixed. And interview questions, what they really ask.](../images/gcp-alloydb/1796026565506-473288111.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What AlloyDB Actually Is

> 💡 **In one line**
> 
> AlloyDB for PostgreSQL is Google Cloud's fully managed, PostgreSQL compatible database that separates compute from a shared regional storage layer and adds an in memory columnar engine, so heavy transactions and analytical reports can run on the same data without choking each other.

To your application, AlloyDB looks like PostgreSQL. It speaks the same wire protocol, works with the same drivers (JDBC, psycopg, node-postgres), runs the same SQL and supports most popular extensions such as `pgvector`, `pg_trgm` and `PostGIS`. Underneath, Google replaced the storage and much of the engine plumbing.

It sits between two other Google Cloud databases. **Cloud SQL** is managed open source PostgreSQL, MySQL or SQL Server on a VM style instance. **Spanner** is a globally distributed database with its own scaling model. AlloyDB is the choice when you want to stay on PostgreSQL but have outgrown what one Cloud SQL machine can handle, especially with mixed transactional and analytical load.

> AlloyDB is not a new database to learn. It is PostgreSQL with a different engine room.

---

## 2. How AlloyDB Is Built

A normal PostgreSQL server owns its disk. Every replica keeps its own full copy and replays the write ahead log (WAL) to stay current. AlloyDB breaks that link. Compute nodes do not own the data; a regional storage service does.

![AlloyDB architecture. At the top, in black, the billing app and reports connect over private IP. The app sends traffic to the primary instance, highlighted in yellow, which takes all writes and some reads, and to a read pool instance with 2 nodes that serves reads only. A dotted line from the primary leads to a grey standby node in a second zone that takes over on failure. Both the primary and the read pool point down to the regional storage layer, in yellow, which applies the WAL and keeps copies across zones.](../images/gcp-alloydb/1796026577263-774717732.png)

*Compute is separate from storage. The read pool reads the same storage the primary writes to.*

- **Primary instance:** accepts reads and writes. It sends WAL records to the storage layer instead of flushing full data pages to its own disk.
- **Regional storage layer:** keeps your data replicated across zones in the region and applies WAL in the background, so the primary does less disk work.
- **Read pool instances:** read from that same storage, so adding a node does not mean copying 1.8 TB first, and replication lag is usually very small.
- **Standby node:** a highly available primary has an active node and a standby node in different zones. If the active one fails, the standby takes over automatically.

This design is why Siddhant's old problem changes shape. With Cloud SQL, a replica that falls behind is a separate server replaying a log. With AlloyDB, read pool nodes share the storage, so heavy report traffic on them does not create a six minute gap the way it did before.

---

## 3. Clusters, Instances and Read Pools

AlloyDB has a small vocabulary. Learn these four words and the console and CLI make sense.

| Piece | What it is | How many |
|---|---|---|
| Cluster | The container for your data, users, network and backup settings, in one region | One per database estate, per region |
| Primary instance | The read write endpoint, highly available by default | Exactly one per cluster |
| Read pool instance | A read only endpoint backed by one or more nodes behind a single IP | Zero or more per cluster |
| Secondary cluster | A copy of the cluster in another region for disaster recovery | Optional |

You size the primary and each read pool by vCPU count, for example 2, 4, 8 or 16 vCPUs, and memory comes with it. Storage is not sized up front. It grows with your data and you pay for what you use.

> **Note**
> 
> A read pool has one IP address. Your app connects to that one IP and AlloyDB spreads connections across the nodes inside the pool. You do not manage a list of replica hosts.

---

## 4. Creating and Connecting with gcloud

AlloyDB uses private networking. The usual setup is private services access: you reserve an IP range in your VPC and peer it with Google's service network. This is a one time step per VPC.

#### Enable APIs and set up private services access

```bash
gcloud services enable alloydb.googleapis.com servicenetworking.googleapis.com compute.googleapis.com

gcloud compute addresses create google-services-range \
  --global --purpose=VPC_PEERING --prefix-length=16 --network=default

gcloud services vpc-peerings connect \
  --service=servicenetworking.googleapis.com \
  --ranges=google-services-range --network=default
```

*The reserved /16 range is where Google places AlloyDB and other managed services in your VPC.*

#### Create the cluster, primary and read pool

```bash
gcloud alloydb clusters create billing-cluster \
  --region=asia-south1 --network=default --password="$DB_PASSWORD"

gcloud alloydb instances create billing-primary \
  --cluster=billing-cluster --region=asia-south1 \
  --instance-type=PRIMARY --cpu-count=8 --availability-type=REGIONAL

gcloud alloydb instances create billing-reports \
  --cluster=billing-cluster --region=asia-south1 \
  --instance-type=READ_POOL --cpu-count=8 --read-pool-node-count=2
```

*`--password` sets the password of the default `postgres` user. Read it from a variable, never type it into shell history. `REGIONAL` gives the primary a standby in another zone.*

```bash
gcloud alloydb instances list --cluster=billing-cluster --region=asia-south1 \
  --format="table(name.basename(), instanceType, state, ipAddress)"
```

*A format string keeps the output short and easy to scan.*

In Siddhant's project the output looked like this; your IP addresses will differ.

```plaintext
NAME             INSTANCE_TYPE  STATE  IP_ADDRESS
billing-primary  PRIMARY        READY  10.71.0.2
billing-reports  READ_POOL      READY  10.71.0.7
```

#### Connect through the AlloyDB Auth Proxy

Apps inside the VPC can connect to the private IP directly. From a laptop or a bastion, the AlloyDB Auth Proxy is the safer route: it uses your IAM credentials, encrypts the connection with TLS and exposes a local port.

```bash
./alloydb-auth-proxy \
  "projects/billing-prod/locations/asia-south1/clusters/billing-cluster/instances/billing-primary" \
  --port 5432

psql -h 127.0.0.1 -p 5432 -U postgres -d billing
```

*Run the proxy in one terminal and psql in another. The instance URI is the full resource path.*

```plaintext
Listening on 127.0.0.1:5432
The proxy has started successfully and is ready for new connections!
```

---

## 5. The Columnar Engine for Reports

PostgreSQL stores data row by row. That is perfect for "fetch invoice 81234" and slow for "sum the amount column across 60 million invoices", because the database drags every column of every row through memory. AlloyDB's columnar engine keeps chosen columns in memory in column format, and the planner uses them automatically when a query benefits.

![Path of a report query. Top row, left to right: a report query for October GST totals goes to the read pool endpoint, which spreads connections across nodes, then the planner checks whether the needed columns are in the column store, highlighted in yellow. Bottom row: a columnar scan, also yellow, reads only the 3 columns needed, then the result comes back in seconds, shown in black, with the primary untouched.](../images/gcp-alloydb/1796026578747-379029258.png)

*Reports go to the read pool, and the columnar engine answers them by reading only the columns they need.*

```bash
gcloud alloydb instances update billing-reports \
  --cluster=billing-cluster --region=asia-south1 \
  --database-flags=google_columnar_engine.enabled=on
```

*Turn the engine on with a database flag. Changing it restarts the instance, so pick a quiet window.*

```bash
psql -h 127.0.0.1 -U postgres -d billing \
  -c "SELECT google_columnar_engine_add('invoices');"
```

*Auto columnarization can also pick columns from your workload. Adding a hot table yourself makes the behaviour predictable.*

Run `EXPLAIN (ANALYZE)` on a report query and look for a columnar scan in the plan. This is a trimmed plan from Siddhant's read pool; your timings will differ.

```plaintext
 HashAggregate (actual time=8702.3..8789.6 rows=4012 loops=1)
   Group Key: gstin
   ->  Append (actual time=2.8..6011.4 rows=61250000 loops=1)
         ->  Custom Scan (columnar scan) on invoices (actual time=2.8..5471.9 rows=61250000 loops=1)
               Filter: (invoice_date >= '2026-10-01'::date)
 Planning Time: 1.9 ms
 Execution Time: 8801.2 ms
```

If the plan shows a plain `Seq Scan` instead, the columns are not in the column store yet, or the column store memory is too small for the table.

---

## 6. The Same Setup in Terraform

Clicking through the console is fine once. For production, Siddhant kept the cluster in Terraform with the Google provider, so the read pool size went through code review like everything else.

```hcl
variable "db_password" {
  type      = string
  sensitive = true
}

resource "google_alloydb_cluster" "billing" {
  cluster_id = "billing-cluster"
  location   = "asia-south1"

  network_config {
    network = "projects/billing-prod/global/networks/default"
  }

  initial_user {
    user     = "postgres"
    password = var.db_password
  }

  continuous_backup_config {
    enabled              = true
    recovery_window_days = 14
  }
}

resource "google_alloydb_instance" "primary" {
  cluster           = google_alloydb_cluster.billing.name
  instance_id       = "billing-primary"
  instance_type     = "PRIMARY"
  availability_type = "REGIONAL"

  machine_config {
    cpu_count = 8
  }
}

resource "google_alloydb_instance" "reports" {
  cluster       = google_alloydb_cluster.billing.name
  instance_id   = "billing-reports"
  instance_type = "READ_POOL"

  read_pool_config {
    node_count = 2
  }

  machine_config {
    cpu_count = 8
  }

  database_flags = {
    "google_columnar_engine.enabled" = "on"
  }

  depends_on = [google_alloydb_instance.primary]
}
```

*A read pool can only be created after the primary exists, hence `depends_on`. Continuous backup with a 14 day recovery window lets you restore to any point inside that window.*

---

## 7. AlloyDB Compared With Cloud SQL and Spanner

|  | Cloud SQL for PostgreSQL | AlloyDB | Spanner |
|---|---|---|---|
| Engine | Standard open source PostgreSQL | PostgreSQL compatible, Google built storage | Google's own engine, PostgreSQL interface available |
| Scaling writes | One primary machine | One primary, scale up by vCPU | Scales out across nodes |
| Scaling reads | Read replicas with their own storage | Read pools sharing the same storage | Read capacity grows with nodes |
| Analytics on live data | Limited, row storage only | Columnar engine built in | Possible, not its main strength |
| Typical fit | Small and medium apps | Busy PostgreSQL apps with heavy reporting | Global scale, very high write volume |
| Cost | Lowest of the three | Higher than Cloud SQL | Highest starting point |

For a hobby project or a small internal tool, Cloud SQL is still the sensible default. AlloyDB earns its cost when you can point to a concrete pain like Siddhant's: CPU pinned by reports, replicas lagging, or a single instance near its limit.

---

## 8. Siddhant's Migration, Step by Step

Siddhant did not flip a switch on the last day of the month. The move took three weeks and happened in the quiet middle of November.

1. **Check compatibility:** listed every extension with `SELECT extname FROM pg_extension;` and confirmed each one was supported by AlloyDB.
2. **Build the target:** created the cluster, an 8 vCPU primary and a 2 node read pool with Terraform.
3. **Copy the data continuously:** used Database Migration Service to replicate from Cloud SQL to AlloyDB while the old database kept serving traffic.
4. **Test the hard reports:** ran the 20 slowest month end queries against the read pool with the columnar engine on and compared results row for row.
5. **Split traffic in the app:** invoice writes and single record reads go to the primary IP; the reports service reads from the read pool IP.
6. **Cut over:** stopped writes for four minutes on a Sunday at 6 AM, let replication catch up, promoted the AlloyDB destination and switched the connection strings.

Month end in November was the payoff. The biggest GST report dropped from about 3.5 minutes to under 10 seconds on the read pool. The create invoice API stayed near 130 ms at p95 all day, because reports never touched the primary. Read pool lag on the monitoring chart stayed in milliseconds. Support logged four tickets about reports that week, none about wrong totals.

> 💡 **What changed**
> 
> Not the SQL. Siddhant's queries were the same ones that failed in October. What changed was separating the read path from the write path on shared storage, and giving analytical queries a column store instead of forcing them through row storage.

---

## 9. Myths and Mistakes Beginners Make

**✅ Pros**

- Reality: most apps connect with their existing PostgreSQL driver and only the host name changes.
- Reality: read pools share storage, so lag is usually small, but your app must still send reads there on purpose.
- Reality: the columnar engine helps scans and aggregates, not single row lookups by primary key.
- Reality: for small, steady workloads Cloud SQL is cheaper and simpler.

**❌ Cons**

- Myth: moving to AlloyDB means rewriting the application.
- Myth: AlloyDB automatically sends every SELECT to the read pool.
- Myth: the columnar engine makes every query faster.
- Myth: AlloyDB is always the better choice over Cloud SQL.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Skipping private services access | Cluster creation fails with a networking error | Reserve a range and peer the VPC first |
| Pointing reports at the primary | Writes slow down at month end, as before | Use the read pool IP for reporting traffic |
| Enabling columnar engine at peak | The flag change restarts the instance | Change flags in a planned window |
| Assuming every extension exists | Migration fails halfway | Check pg_extension against the supported list early |
| Typing the password in the command | It lands in shell history and CI logs | Use a variable or Secret Manager |

---

## 10. Interview Questions on This Topic

AlloyDB comes up in GCP data and platform interviews, usually as a comparison question.

| Question | What a strong answer includes |
|---|---|
| What is AlloyDB? | Managed PostgreSQL compatible database, compute separate from regional storage, columnar engine |
| How is a read pool different from a Cloud SQL replica? | Shares storage instead of keeping its own copy, one IP for many nodes, low lag |
| When would you pick AlloyDB over Cloud SQL? | Mixed OLTP and analytics, read scaling, a primary near its limits |
| How does AlloyDB give high availability? | Primary with active and standby nodes in different zones, automatic failover |
| How do you connect securely from outside the VPC? | AlloyDB Auth Proxy with IAM and TLS, or a bastion inside the VPC |

#### A weak answer and a strong one

> AlloyDB is Google's faster version of PostgreSQL. You use it when you need more performance.

> AlloyDB is a PostgreSQL compatible managed database where compute is separated from a regional storage layer. The primary takes writes, read pools share the same storage so lag stays low, and a columnar engine speeds up aggregates on live data. I moved a billing database from Cloud SQL when month end reports pinned the CPU and replicas lagged six minutes; reports moved to a read pool with the columnar engine and invoice latency stayed flat.

The strong answer explains the mechanism, names the trade off against Cloud SQL and ends with a real problem it solved. That gives the interviewer good follow up material.

---

## 11. Try This Today

Get hands on in about an hour without a big bill.

- **Start a trial:** new AlloyDB users can create a free trial cluster from the console; check the current eligibility and limits on the AlloyDB pricing page before you start.
- **Create:** a cluster in a nearby region such as asia-south1 with a 2 vCPU basic primary, following the gcloud steps in section 4.
- **Load data:** connect with the Auth Proxy, create a table with a few million generated rows using `generate_series`.
- **Compare:** run an aggregate query with `EXPLAIN (ANALYZE)`, add the table with `google_columnar_engine_add`, run it again and note the plan change.
- **Clean up:** delete the cluster with `gcloud alloydb clusters delete CLUSTER --region=REGION --force` so nothing keeps billing.

---

## 12. Key Takeaways

- AlloyDB is managed, PostgreSQL compatible, and keeps your existing drivers and SQL.
- Compute is separate from a regional storage layer, so read pools share data instead of copying it.
- A cluster has one primary, optional read pools and optional secondary clusters in other regions.
- The columnar engine speeds up scans and aggregates, and you confirm it with EXPLAIN.
- Pick AlloyDB for a real pain such as mixed workloads or lagging replicas, not by default.
- Next up is **Database Backups**, which shows how automated backups, point in time recovery and exports protect Cloud SQL and AlloyDB data.
