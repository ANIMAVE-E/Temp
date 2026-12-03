# Read Replicas

*Google Cloud › Database Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-read-replicas

Aditya was the SRE at a hotel booking startup in Gurugram. The whole product ran on one Cloud SQL for PostgreSQL 16 instance called `bookings-db`: 8 vCPUs, 300 GB, in Mumbai. About 85% of its queries were hotel searches, people browsing rooms in Goa and Jaipur without buying anything. The other 15% were bookings and payments, the queries that actually made money.

During the Diwali sale traffic went up six times. Search queries pushed CPU to 94%, and checkout writes started waiting behind them. Checkout p95 latency went from 160 ms to 3.4 seconds, and about 1,900 payments were abandoned in one evening. The quick fix was two read replicas for search. That helped CPU, but it created a new problem: for ten minutes replica lag hit eight seconds, and 230 customers who had just paid saw "Booking not found" on the confirmation page because it read from a replica. The support team spent the night on calls. Aditya realised replicas were the right tool, used the wrong way.

![Map of this topic. At the top is Read Replicas. Below it are six parts: what a replica is, a read only copy. How replication flows, asynchronous, from the WAL. Replication lag, measure and alert. Routing reads, read your own writes. Cross region and promotion, for disaster recovery. And interview questions, what they really ask.](../images/gcp-read-replicas/1796026944805-889525027.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Read Replica Is

> 💡 **In one line**
> 
> A read replica is a read only copy of a database instance that receives changes from the primary asynchronously, so you can move read traffic off the primary, at the cost of the replica sometimes being a little behind.

In Cloud SQL a read replica is a full instance of its own with its own IP, CPU and memory. It accepts `SELECT` queries and rejects writes. Every insert, update and delete still goes to the primary, which streams those changes to each replica.

Replicas solve one problem well: **too many reads on one machine**. They do not make writes faster, they do not replace backups, and on their own they are not your high availability plan. Keeping those three limits in mind avoids most replica mistakes.

> A replica is a copy of the past, usually the very recent past. Design as if it is always a little behind.

---

## 2. How Replication Flows in Cloud SQL

For PostgreSQL, Cloud SQL uses native streaming replication: the primary sends write ahead log (WAL) records and each replica replays them. For MySQL it uses binary log replication. In both cases replication is **asynchronous**. The primary confirms a commit to your app without waiting for replicas.

![Read replica layout. At the top, in black, the booking app sends writes and fresh reads to the primary, bookings-db in Mumbai, highlighted in yellow. The primary feeds a WAL stream, also yellow, which is asynchronous so commits do not wait for it. The stream goes to three copies: replica 1 and replica 2, both in asia-south1 and serving search reads, and a grey DR replica in asia-south2, Delhi.](../images/gcp-read-replicas/1796026945573-821400733.png)

*Writes go to one place. Reads can spread across replicas, including one in another region.*

- **Up to 10 read replicas:** per primary in Cloud SQL, in the same region or other regions.
- **Cascading replicas:** a replica can have its own replicas, which takes load off the primary when you need many copies far away.
- **Own size:** a replica can use a different machine size from the primary, though giving it less CPU makes lag more likely under load.
- **No backups on replicas:** backups and point in time recovery are configured on the primary.
- **Billed as instances:** each replica costs about as much as a primary of the same size.

---

## 3. Creating Replicas with gcloud and Terraform

Cloud SQL checks the primary's prerequisites, such as automated backups and, for MySQL, binary logging, before it creates a replica, and tells you if something is missing.

```bash
gcloud sql instances create bookings-replica-1 \
  --master-instance-name=bookings-db \
  --region=asia-south1 --tier=db-custom-8-32768

gcloud sql instances create bookings-replica-2 \
  --master-instance-name=bookings-db \
  --region=asia-south1 --tier=db-custom-8-32768

gcloud sql instances create bookings-dr \
  --master-instance-name=bookings-db \
  --region=asia-south2 --tier=db-custom-8-32768
```

*The first two take search traffic in Mumbai. The third is a cross region replica in Delhi for disaster recovery. Creating a replica copies all data first, so a 300 GB database takes a while.*

```bash
gcloud sql instances list \
  --format="table(name, region, instanceType, masterInstanceName, state)"
```

In Aditya's project the output looked like this:

```plaintext
NAME                REGION       INSTANCE_TYPE          MASTER_INSTANCE_NAME      STATE
bookings-db         asia-south1  CLOUD_SQL_INSTANCE                                RUNNABLE
bookings-dr         asia-south2  READ_REPLICA_INSTANCE  travel-prod:bookings-db   RUNNABLE
bookings-replica-1  asia-south1  READ_REPLICA_INSTANCE  travel-prod:bookings-db   RUNNABLE
bookings-replica-2  asia-south1  READ_REPLICA_INSTANCE  travel-prod:bookings-db   RUNNABLE
```

#### The same replicas in Terraform

```hcl
resource "google_sql_database_instance" "search_replica" {
  count                = 2
  name                 = "bookings-replica-${count.index + 1}"
  master_instance_name = google_sql_database_instance.primary.name
  region               = "asia-south1"
  database_version     = "POSTGRES_16"
  deletion_protection  = false

  settings {
    tier    = "db-custom-8-32768"
    edition = "ENTERPRISE"
  }
}

resource "google_sql_database_instance" "dr_replica" {
  name                 = "bookings-dr"
  master_instance_name = google_sql_database_instance.primary.name
  region               = "asia-south2"
  database_version     = "POSTGRES_16"

  settings {
    tier    = "db-custom-8-32768"
    edition = "ENTERPRISE"
  }
}
```

*`count` makes the number of search replicas a one line change in a pull request. The DR replica keeps Terraform's default deletion protection.*

---

## 4. Replication Lag: Measure It, Then Alert on It

Lag is the time between a commit on the primary and the moment it is visible on a replica. Usually it is well under a second. It grows when the primary writes faster than a replica can replay, when a replica is too small, or when a long query on the replica holds up replay.

```bash
psql -h 10.20.0.5 -U app -d bookings \
  -c "SELECT pg_is_in_recovery(), now() - pg_last_xact_replay_timestamp() AS lag;"
```

*Run this on a PostgreSQL replica. `pg_is_in_recovery()` returns true on a replica.*

```plaintext
 pg_is_in_recovery |       lag
-------------------+-----------------
 t                 | 00:00:00.412883
(1 row)
```

> **Note**
> 
> If the primary has no writes for a while, this number keeps growing even though the replica is fully caught up, because there is nothing new to replay. Read it together with write traffic, or use the Cloud Monitoring metric below.

Cloud SQL publishes lag as the metric `cloudsql.googleapis.com/database/replication/replica_lag`, in seconds. Aditya added an alert policy so lag never surprised the team again.

```yaml
displayName: Cloud SQL replica lag above 30 seconds
combiner: OR
conditions:
  - displayName: replica_lag above 30s for 5 minutes
    conditionThreshold:
      filter: >-
        resource.type = "cloudsql_database" AND
        metric.type = "cloudsql.googleapis.com/database/replication/replica_lag"
      comparison: COMPARISON_GT
      thresholdValue: 30
      duration: 300s
      aggregations:
        - alignmentPeriod: 60s
          perSeriesAligner: ALIGN_MAX
notificationChannels:
  - projects/travel-prod/notificationChannels/4815162342
```

*Create it with `gcloud alpha monitoring policies create --policy-from-file=replica-lag.yaml`, or the same policy in the console.*

---

## 5. Routing Reads Without Surprising Users

The "Booking not found" bug had a name: **read your own writes**. A user writes to the primary, then immediately reads from a replica that has not received that write yet. The fix is a routing rule, not a bigger replica.

![Read routing decision. Top row, left to right: a request arrives, either a search or a booking page. The key question, in yellow: did this user just write, such as a booking, payment or profile change? If yes, the request goes to the primary, in black, for always fresh data. Bottom row: if no, the request goes to the replica pool, also yellow, for search, listings and reports. From there, if lag is above 30 seconds, the on call engineer is alerted.](../images/gcp-read-replicas/1796026946278-984384275.png)

*Send anything that must reflect a write the user just made to the primary. Everything else can use replicas.*

```python
import os

from psycopg_pool import ConnectionPool

primary = ConnectionPool(os.environ["PRIMARY_DSN"], min_size=2, max_size=20, open=True)
replicas = ConnectionPool(os.environ["REPLICA_DSN"], min_size=2, max_size=40, open=True)


def search_hotels(city):
    with replicas.connection() as conn:
        return conn.execute(
            "SELECT id, name, price FROM hotels WHERE city = %s ORDER BY price LIMIT 50",
            (city,),
        ).fetchall()


def get_booking(booking_id):
    with primary.connection() as conn:
        return conn.execute(
            "SELECT id, status, amount FROM bookings WHERE id = %s",
            (booking_id,),
        ).fetchone()
```

*Two connection pools, one per role. Search reads from replicas; the confirmation page reads the booking from the primary.*

```plaintext
REPLICA_DSN="host=10.20.0.5,10.20.0.6 dbname=bookings user=app target_session_attrs=read-only load_balance_hosts=random"
```

With libpq 16 or newer, listing both replica IPs with `load_balance_hosts=random` spreads new connections across them, and `target_session_attrs=read-only` refuses to connect to anything that is not a replica.

---

## 6. Cross Region Replicas and Promotion

The Delhi replica has a second job. If Mumbai has a serious regional problem, Aditya can **promote** it into a standalone primary.

```bash
gcloud sql instances promote-replica bookings-dr
```

*Promotion is one way. The new primary stops replicating, and the old primary does not know it exists.*

1. **Confirm the outage** is regional and not something a zone failover will fix.
2. **Check lag** on the DR replica so you know roughly how much recent data might be missing.
3. **Promote** the replica, then point the app's connection settings at its IP.
4. **Rebuild** replicas from the new primary, and turn on backups and point in time recovery on it.

Cloud SQL Enterprise Plus adds managed disaster recovery features such as switchover to a designated DR replica, which handles more of these steps for you. On Enterprise edition, plan to run them yourself and rehearse them.

|  | Read replica | HA standby | Cross region replica | AlloyDB read pool |
|---|---|---|---|---|
| Can serve reads | Yes | No, it waits silently | Yes | Yes |
| Replication | Asynchronous | Synchronous to another zone | Asynchronous | Shared storage |
| Main purpose | Scale reads | Survive a zone failure | Regional disaster recovery | Scale reads with low lag |
| Failover | Manual promotion | Automatic | Manual promotion or managed switchover | Not a failover target |
| Typical lag | Under a second, can spike | None for committed data | Higher, crosses regions | Usually milliseconds |

---

## 7. Aditya's Next Sale, Done Properly

Before the New Year sale Aditya treated replicas as part of the design instead of a patch.

1. Split code paths: search and listings use the replica pool; booking, payment and confirmation pages use the primary.
2. Sized both search replicas the same as the primary so replay never fell behind under load.
3. Added the 30 second lag alert and a dashboard showing lag next to primary write rate.
4. Moved the nightly revenue report to the Delhi replica so it never touched Mumbai.
5. Ran a load test at eight times normal traffic and watched lag stay under one second.

The sale brought even more traffic than Diwali. Primary CPU peaked at 41%, checkout p95 stayed near 180 ms, and replica lag never crossed 1.2 seconds. Support received zero "Booking not found" complaints.

> 💡 **What changed**
> 
> The replicas were the same machines as in October. What changed was deciding which reads can be slightly stale and which cannot, routing them on purpose, and watching lag before customers did.

---

## 8. Myths and Mistakes Beginners Make

**✅ Pros**

- Reality: replicas scale reads only; every write still lands on the primary.
- Reality: lag is usually small but can jump to seconds or minutes under heavy writes.
- Reality: a replica copies a bad DELETE too; backups are still needed.
- Reality: an HA standby gives automatic zone failover; a read replica needs manual promotion.

**❌ Cons**

- Myth: adding replicas makes the whole database faster, writes included.
- Myth: replicas are always exactly in sync with the primary.
- Myth: with three replicas we do not need backups.
- Myth: a read replica in another zone is the same as high availability.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Reading just written data from a replica | Users see missing or old records | Read your own writes from the primary |
| Undersized replicas | Replay falls behind at peak | Match the primary size for busy replicas |
| No lag alert | Stale data is found by customers | Alert on replica_lag in Cloud Monitoring |
| Long reports on search replicas | Replay waits and lag grows | Give reports their own replica |
| Promoting without a plan | App still points at the old primary | Write and rehearse a promotion runbook |

---

## 9. Interview Questions on This Topic

Replicas appear in database, SRE and system design rounds, usually with a lag scenario.

| Question | What a strong answer includes |
|---|---|
| What is a read replica? | Read only copy, asynchronous replication, scales reads not writes |
| Read replica versus HA standby? | Async and readable versus synchronous and automatic failover |
| Users see stale data after saving. Why? | Replication lag plus reads routed to replicas; route read after write to primary |
| How do you monitor lag on Cloud SQL? | replica_lag metric, alert threshold, pg_last_xact_replay_timestamp on the replica |
| How do you use a replica for disaster recovery? | Cross region replica, promote-replica, repoint app, rebuild replicas |

#### A weak answer and a strong one

> Read replicas are copies of the database. We add them when the database is slow so queries go faster.

> A read replica receives changes asynchronously, so it scales reads but can lag. I send search and reports to replicas and anything that must show a user's own write, like a booking confirmation, to the primary. I alert on Cloud SQL's replica_lag metric at 30 seconds and keep a cross region replica that we can promote for disaster recovery. That routing rule fixed a "Booking not found" bug we had during a sale.

The strong answer explains the trade off, shows how it is handled in code and in monitoring, and points to a real incident.

---

## 10. Try This Today

See replication lag with your own eyes in about 45 minutes. New Google Cloud accounts get free trial credit that covers this; delete everything afterwards.

- **Create:** a small Cloud SQL for PostgreSQL instance with backups on, then a replica with `--master-instance-name`.
- **Write:** on the primary, insert rows in a loop with `generate_series`.
- **Watch:** on the replica, run the lag query from section 4 a few times while the inserts run.
- **Test writes:** try an `INSERT` on the replica and read the error message.
- **Clean up:** delete the replica first, then the primary.

---

## 11. Key Takeaways

- Read replicas are read only, asynchronous copies that take read load off the primary.
- Cloud SQL supports up to 10 replicas per primary, cascading replicas and cross region replicas.
- Lag is normal; measure it with replica_lag and alert before users notice.
- Route reads of a user's own fresh writes to the primary; everything else can use replicas.
- Promotion is one way, so plan and rehearse it for disaster recovery.
- Next up is **High Availability Configuration**, which shows how Cloud SQL keeps a synchronous standby in another zone and fails over automatically.
