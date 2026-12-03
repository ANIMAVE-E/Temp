# Partitioning

*AWS › Database Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-partitioning

Saanvi was a DevOps engineer at a logistics startup in Chennai that delivered parcels for about 400 online sellers. Every scan at every hub wrote a row into one table, `shipment_events`, on Amazon RDS for PostgreSQL. The company policy said tracking data older than six months was not needed in the live database. The table held three years of it anyway: 2.8 billion rows and 640 GB.

The reason was a nightly job that ran `DELETE FROM shipment_events WHERE created_at < now() - interval '180 days'`. On a table that size it ran for four hours, made the read replica lag by 40 minutes, and was killed by the DBA most nights before it finished. Meanwhile the customer facing "Where is my parcel" page had a p95 of 2.4 seconds, and during the Diwali rush the support team took 1,100 calls in one day from customers who thought the page was broken. Saanvi did not need more servers. The table needed a better shape.

![Map of this topic. A black header node, Partitioning, points to six parts in a dashed box. What partitioning is: one table, many pieces. Partition pruning: skip what you don't need. Range, list and hash: pick by your queries. Saanvi's tracking table: 2.8 billion rows. Partitions on AWS: pg_partman and S3. And interview questions: what they really ask.](../images/aws-partitioning/1796033262396-167771909.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Partitioning Actually Is

> 💡 **In one line**
> 
> Partitioning splits one large table into smaller physical pieces, called partitions, inside the same database, while the application keeps reading and writing one logical table.

To the app nothing changes. It still runs `INSERT INTO shipment_events` and `SELECT ... FROM shipment_events`. Underneath, PostgreSQL stores each month in its own table, with its own indexes and its own files on disk. The column that decides which piece a row goes into is the **partition key**, here `created_at`.

This is the key difference from the previous topic. **Sharding** spreads data over separate database servers to get more write capacity. **Partitioning** stays on one server and makes big tables faster to query and much cheaper to clean up.

---

## 2. Range, List and Hash Partitioning

PostgreSQL, and MySQL on RDS and Aurora, support three main ways to split a table. Pick the one that matches how your queries filter the data.

| Type | How rows are split | Typical example | Best when |
|---|---|---|---|
| Range | By ranges of a value | One partition per month of created_at | Time series data with retention rules |
| List | By an explicit list of values | region IN ('south', 'west') | A column with a few known values |
| Hash | By hash of a key, mod N | 4 partitions by customer_id | Even spread when no natural range exists |

Tracking events are a classic time series. Almost every query asks for recent rows, and old rows are deleted by age. Range partitioning by month fit perfectly.

---

## 3. Creating a Partitioned Table on RDS for PostgreSQL

Declarative partitioning is built into PostgreSQL, so it works on RDS for PostgreSQL and Aurora PostgreSQL with no extension. Here is the manual version, so you can see every piece.

```bash
#!/usr/bin/env bash
set -euo pipefail

psql "host=${DB_HOST} dbname=tracking user=admin" -v ON_ERROR_STOP=1 <<'SQL'
CREATE TABLE shipment_events (
  event_id bigserial,
  shipment_id bigint NOT NULL,
  status text NOT NULL,
  hub_code text NOT NULL,
  created_at timestamptz NOT NULL,
  PRIMARY KEY (event_id, created_at)
) PARTITION BY RANGE (created_at);

CREATE TABLE shipment_events_2026_11 PARTITION OF shipment_events
  FOR VALUES FROM ('2026-11-01') TO ('2026-12-01');
CREATE TABLE shipment_events_2026_12 PARTITION OF shipment_events
  FOR VALUES FROM ('2026-12-01') TO ('2027-01-01');
CREATE TABLE shipment_events_default PARTITION OF shipment_events DEFAULT;

CREATE INDEX ON shipment_events (shipment_id, created_at);
SQL
```

*The parent holds no rows itself. Each FROM value is inclusive and each TO value is exclusive, so months never overlap.*

- **PARTITION BY RANGE (created_at):** makes the parent a partitioned table keyed on time.
- **PRIMARY KEY (event_id, created_at):** a primary key or unique constraint on a partitioned table must include the partition key. Forgetting this is the first error everyone hits.
- **DEFAULT partition:** catches rows that fit no range, such as a device with a wrong clock. Without it, those inserts fail.
- **CREATE INDEX on the parent:** creates a matching index on every partition, including ones added later.

---

## 4. Partition Pruning: Why Queries Get Fast

When a query filters on the partition key, the planner skips every partition that cannot contain matching rows. This is **partition pruning**, and it is where most of the speed comes from.

![How partition pruning works. Top row from left: the track parcel query asks for the last 7 days only. The query planner, highlighted in yellow, reads the created_at range. The November partition, shown in black, is the only one scanned. A dotted arrow from the planner points to the second row, where the October partition, the December partition and the default partition are all skipped.](../images/aws-partitioning/1796033264531-1105715.png)

*The planner reads the date range in the WHERE clause and never opens the other partitions.*

```bash
psql "host=${DB_HOST} dbname=tracking user=app" -c "EXPLAIN SELECT status, hub_code, created_at FROM shipment_events WHERE shipment_id = 88172 AND created_at >= '2026-11-23' AND created_at < '2026-11-30';"
```

On PostgreSQL 17 with the session time zone set to Asia/Kolkata, the plan looks like this. Your costs will differ.

```plaintext
                                       QUERY PLAN
-----------------------------------------------------------------------------------------
 Index Scan using shipment_events_2026_11_shipment_id_created_at_idx on shipment_events_2026_11 shipment_events  (cost=0.42..8.44 rows=1 width=25)
   Index Cond: ((shipment_id = 88172) AND (created_at >= '2026-11-23 00:00:00+05:30'::timestamp with time zone) AND (created_at < '2026-11-30 00:00:00+05:30'::timestamp with time zone))
(2 rows)
```

Only `shipment_events_2026_11` appears. Drop the date filter and the same query shows an `Append` node over every partition, because the planner can no longer rule any of them out. So the rule is simple: **the partition key must be in the WHERE clause** of the queries you care about.

> **Note**
> 
> Partitioning is not a replacement for indexes. Pruning picks the right partition; the index inside that partition still finds the right rows.

---

## 5. Dropping Data in Milliseconds

The second big win is cleanup. Removing a month becomes a metadata change instead of millions of row deletes.

| Approach | What PostgreSQL does | Side effects |
|---|---|---|
| DELETE ... WHERE created_at < x | Marks each old row dead, one by one | Hours of I/O, WAL, replica lag, bloat for VACUUM |
| DROP TABLE on a partition | Removes the partition's files | Milliseconds, space returned at once |
| DETACH PARTITION | Turns the partition into a normal table | Keeps data for export; CONCURRENTLY not allowed with a default partition |

That last point surprises people. `ALTER TABLE ... DETACH PARTITION ... CONCURRENTLY` fails with *cannot detach partitions concurrently when a default partition exists*. Plain `DETACH` or `DROP` take a brief lock on the parent, which is fine in a quiet window.

---

## 6. Automating Partitions and Archiving to S3

Creating next month's partition by hand works until the one month somebody forgets, and every insert lands in the default partition. On RDS for PostgreSQL and Aurora PostgreSQL, the supported extensions **pg_partman** and **pg_cron** handle this. pg_cron must first be added to `shared_preload_libraries` in the DB parameter group, followed by a reboot. In production Saanvi created only the parent table and let pg_partman make every child.

```bash
#!/usr/bin/env bash
set -euo pipefail

psql "host=${DB_HOST} dbname=tracking user=admin" -v ON_ERROR_STOP=1 <<'SQL'
CREATE SCHEMA partman;
CREATE EXTENSION pg_partman WITH SCHEMA partman;

SELECT partman.create_parent(
  p_parent_table => 'public.shipment_events',
  p_control => 'created_at',
  p_interval => '1 month',
  p_premake => 3
);

UPDATE partman.part_config
SET retention = '6 months', retention_keep_table = false
WHERE parent_table = 'public.shipment_events';
SQL

psql "host=${DB_HOST} dbname=postgres user=admin" -v ON_ERROR_STOP=1 <<'SQL'
CREATE EXTENSION pg_cron;
SELECT cron.schedule_in_database(
  'partman-maintenance', '30 20 * * *',
  'CALL partman.run_maintenance_proc()', 'tracking'
);
SQL
```

*pg_partman keeps 3 future months ready and drops partitions older than 6 months. pg_cron lives in the postgres database and runs maintenance in tracking at 20:30 UTC, which is 2 AM IST.*

A few weeks later, Saanvi listed the partitions and their sizes. pg_partman 5 names children with a `_pYYYYMMDD` suffix.

```bash
psql "host=${DB_HOST} dbname=tracking user=app" -c "SELECT c.relname AS partition, pg_size_pretty(pg_total_relation_size(c.oid)) AS size FROM pg_inherits i JOIN pg_class c ON c.oid = i.inhrelid WHERE i.inhparent = 'shipment_events'::regclass ORDER BY 1;"
```

```plaintext
         partition         |  size
---------------------------+--------
 shipment_events_default   | 24 kB
 shipment_events_p20260601 | 17 GB
 shipment_events_p20260701 | 17 GB
 shipment_events_p20260801 | 18 GB
 shipment_events_p20260901 | 18 GB
 shipment_events_p20261001 | 22 GB
 shipment_events_p20261101 | 21 GB
 shipment_events_p20261201 | 24 kB
 shipment_events_p20270101 | 24 kB
 shipment_events_p20270201 | 24 kB
(10 rows)
```

Six full months, three empty future months ready in advance, and an empty default partition, which is exactly what you want to see. October and November are bigger because of the festival season.

#### Archiving old months to Amazon S3

Finance still wanted old tracking data for disputes, just not in the live database. RDS for PostgreSQL can write query results straight to S3 with the `aws_s3` extension, once an IAM role with `s3:PutObject` is attached to the instance for the `s3Export` feature.

```bash
#!/usr/bin/env bash
set -euo pipefail

psql "host=${DB_HOST} dbname=tracking user=admin" -v ON_ERROR_STOP=1 <<'SQL'
SELECT * FROM aws_s3.query_export_to_s3(
  'SELECT * FROM shipment_events_p20261001',
  aws_commons.create_s3_uri(
    'chennai-tracking-archive',
    'shipment_events/year=2026/month=10/events',
    'ap-south-1'
  ),
  options := 'format csv'
);
SQL
```

*Runs on the 2nd of each month for the month that just closed.*

```plaintext
 rows_uploaded | files_uploaded | bytes_uploaded
---------------+----------------+----------------
     104211873 |              3 |    12873400512
(1 row)
```

The `year=2026/month=10/` prefix is partitioning again, this time in S3. Amazon Athena reads only the folders that match a query's year and month, so a dispute lookup scans one month instead of three years.

![The monthly partition lifecycle. Top row from left: pg_cron at 2 AM runs maintenance. pg_partman, highlighted in yellow, premakes the next 3 months. The month closes and rows stop changing. Second row: export to S3 using the aws_s3 extension, highlighted in yellow. Then drop the old partition, shown in black, in milliseconds with no bloat.](../images/aws-partitioning/1796033265974-440896553.png)

*Once this loop runs on its own, retention is never a manual job again.*

---

## 7. Saanvi's Table, Fixed Properly

1. **Check the queries:** `pg_stat_statements` showed the top 10 queries all filtered on `created_at`.
2. **Create the new parent:** `shipment_events_new`, partitioned by month through pg_partman.
3. **Backfill only six months:** copy one day at a time each night, about 470 million rows over five nights.
4. **Cut over at 3 AM:** copy the last few minutes of rows, then rename both tables in one transaction. Writes paused for 40 seconds.
5. **Archive and drop:** export the old three years to S3, then drop the legacy table a week later.
6. **Automate:** pg_cron runs maintenance nightly and the export job runs on the 2nd.

The tracking page p95 fell from 2.4 seconds to 45 ms. The nightly delete job was deleted itself. Replica lag stayed under a second, and dropping a month now takes 12 ms. When the next big sale came, support calls about tracking dropped to under 60 a day.

> 💡 **What changed**
> 
> Same RDS instance, same queries, same app code. The table now matched how the data was used: read by recent date and thrown away by age.

---

## 8. Common Myths

**✅ Pros**

- Reality: queries without the partition key can get slower, because every partition is checked.
- Reality: partitioning stays on one server; it does not add write capacity like sharding does.
- Reality: a few dozen to a few hundred partitions is healthy; thousands slow planning down.
- Reality: DynamoDB partitions are managed for you; on RDS you design them yourself.

**❌ Cons**

- Myth: partitioning makes every query faster.
- Myth: partitioning and sharding are the same thing.
- Myth: more, smaller partitions are always better.
- Myth: partitions work the same way in every AWS database.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Partitioning by a column queries don't filter on | No pruning, every partition scanned | Partition by the column in your WHERE clauses |
| Primary key without the partition key | CREATE TABLE fails with a unique constraint error | Include the partition key in the primary key |
| Creating future partitions by hand | One missed month fills the default partition | Use pg_partman with premake and pg_cron |
| Daily partitions for small tables | Thousands of partitions, slow planning | Pick monthly or weekly for most data |
| Dropping a month without exporting | Data needed for audits is gone | Export to S3 first, then drop |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Partitioning vs sharding? | Pieces of one table on one server vs data spread across servers |
| What is partition pruning? | Planner skips partitions that cannot match the WHERE clause |
| Why is DROP better than DELETE for retention? | No dead rows, no bloat, no WAL flood, instant space back |
| How do you create partitions automatically on RDS? | pg_partman with premake, run by pg_cron |
| When does partitioning not help? | Queries that do not filter on the partition key |

#### A weak answer and a strong one

> Partitioning means dividing a table into parts so that queries become fast.

> Partitioning splits one table into physical pieces inside the same database, keyed on a column like created_at. Queries that filter on that key get pruned to one partition, and retention becomes DROP TABLE instead of a huge DELETE. On RDS PostgreSQL I would use monthly range partitions managed by pg_partman and pg_cron, export closed months to S3 for Athena, and check EXPLAIN to confirm pruning. It does not add write capacity; that is what sharding is for.

The strong answer covers pruning, cleanup, a real AWS setup and the limit of the technique.

---

## 11. Try This Today

- **Run PostgreSQL locally:** `docker run -d --name pg -e POSTGRES_PASSWORD=dev -p 5432:5432 postgres:17`, or use a free tier RDS for PostgreSQL db.t4g.micro.
- **Create the table:** run the CREATE TABLE statements from section 3, with partitions for October, November and December.
- **Load test data:** `INSERT INTO shipment_events (shipment_id, status, hub_code, created_at) SELECT (random()*1e6)::bigint, 'IN_TRANSIT', 'MAA01', timestamptz '2026-10-01' + random() * interval '85 days' FROM generate_series(1, 300000);`
- **Compare plans:** run EXPLAIN with and without the created_at filter and count the partitions in each plan.
- **Feel the cleanup:** turn on `\timing` and compare a DELETE of October with `DROP TABLE shipment_events_2026_10`.

---

## 12. Key Takeaways

- Partitioning splits one table into physical pieces inside one database while the app sees one table.
- Range by time suits event and log data; list and hash suit known values and even spread.
- Pruning only works when the partition key is in the WHERE clause.
- Retention becomes DROP TABLE on a partition: milliseconds instead of hours of DELETE.
- On RDS and Aurora PostgreSQL, pg_partman plus pg_cron automate partitions, and aws_s3 archives old months to S3.
- Next up is **Database Migration Service (DMS)**, which moves live databases into AWS with only a few minutes of downtime.
