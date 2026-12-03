# Sharding

*Google Cloud › Database Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-sharding

Yuvan was the platform engineer at a bus ticket booking company in Chennai. Every booking, from a ₹450 overnight seat to Bengaluru to a ₹2,300 sleeper to Madurai, went into one Cloud SQL for PostgreSQL instance with 64 vCPUs and a 2.1 TB bookings table. Last month the team had added read replicas, and search pages became fast again. Everyone relaxed.

Then came the Pongal sale. At 6 PM bookings jumped to 4,200 writes per second. The replicas were calm, because replicas only serve reads. The primary sat at 97% CPU, row locks piled up, and checkout time went from 300 ms to 9 seconds. For 38 minutes about one in five bookings failed, roughly ₹14 lakh of tickets. The only bigger machine on offer gave maybe 30% more headroom, and the next sale was expected to be twice as big. Yuvan wrote one word on the whiteboard in the post mortem: **sharding**.

![Map of this topic. At the top is a black header node, Sharding, pointing to six parts. What sharding is, splitting writes across databases. The shard key, hash, range or directory. Routing requests, the logical to physical map. Shards on Cloud SQL, built with gcloud and Terraform. Spanner and Bigtable, where Google splits data for you. Interview questions, what they really ask.](../images/gcp-sharding/1796034445545-452373338.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Sharding Actually Is

> 💡 **In one line**
> 
> Sharding splits one large dataset across several independent databases, called shards, so that each shard holds only some of the rows and handles only some of the writes.

Every shard has the same schema but different rows. Customer CUST-100245 lives on one shard, CUST-100246 may live on another. Because each shard is a separate database server with its own CPU, memory and disk, total write capacity grows roughly with the number of shards.

This is the key difference from what Yuvan already had. A read replica copies *all* the data and can only answer reads. A shard holds *part* of the data and accepts both reads and writes for that part. Sharding is the standard answer when a single primary cannot keep up with writes or storage, and vertical scaling has run out.

> Replicas multiply reads. Shards multiply writes.

---

## 2. Sharding Compared With Its Neighbours

Three ideas get mixed up all the time. Keep them apart, because each solves a different problem.

|  | Read replicas | Partitioning | Sharding |
|---|---|---|---|
| What is split | Nothing, full copies | One table into pieces | Rows across separate servers |
| Where pieces live | Several servers, same data | Same database server | Different database servers |
| Scales writes? | No | No, same CPU and disk | Yes |
| App changes needed | Route reads to replicas | Usually none | App must find the right shard |
| Typical Google Cloud fit | Cloud SQL replicas | PostgreSQL or BigQuery partitions | Many Cloud SQL instances, or Spanner and Bigtable |

Partitioning, the next topic, keeps everything on one server and mainly helps with big tables and old data. Sharding is the heavier tool, and it brings real costs: cross shard queries, rebalancing, and more instances to patch and back up.

---

## 3. Choosing the Shard Key

The shard key is the column that decides which shard a row belongs to. Get it right and every request touches one shard. Get it wrong and you get hot shards and slow queries that must ask every shard.

- **Hash sharding:** hash the key and take the result modulo the number of logical shards. Spreads load evenly. Range scans across keys become harder.
- **Range sharding:** customers A to F on shard 0, G to M on shard 1, and so on. Range scans are easy, but new or popular ranges create hot shards.
- **Directory sharding:** a lookup table maps each key, or each tenant, to a shard. Very flexible, but the directory itself must be fast and highly available.

A good shard key has three qualities. It has many distinct values, so load spreads. It appears in almost every query, so the app knows where to go. And related rows share it, so one booking and its payments and seats sit together. For Yuvan, `customer_id` ticked all three. `route_id` failed the first test, because the Chennai to Bengaluru route alone carried 12% of all bookings during the sale.

---

## 4. How Requests Find the Right Shard

Yuvan used a pattern that saves a lot of pain later: many **logical shards** mapped onto a few **physical instances**. There are 64 logical shards, each a separate PostgreSQL database named `orders_s00` to `orders_s63`, spread over 4 Cloud SQL instances with 16 databases each.

![Request routing from top to bottom. The booking API receives a request for customer CUST-100245. The shard router, highlighted in yellow, takes the SHA-256 hash of the customer ID. That gives logical shard 59, one of 64 databases. A dashed box holds four Cloud SQL instances: orders-shard-0 with logical shards 0 to 15, orders-shard-1 with 16 to 31, orders-shard-2 with 32 to 47, and orders-shard-3 with 48 to 63, shown in black because it holds shard 59.](../images/gcp-sharding/1796034446327-645475752.png)

*The hash picks a logical shard; a small map picks the instance.*

```python
import hashlib

LOGICAL_SHARDS = 64
INSTANCES = ["orders-shard-0", "orders-shard-1", "orders-shard-2", "orders-shard-3"]
SHARD_MAP = {n: INSTANCES[n // 16] for n in range(LOGICAL_SHARDS)}


def logical_shard(customer_id: str) -> int:
    digest = hashlib.sha256(customer_id.encode()).digest()
    return int.from_bytes(digest[:8], "big") % LOGICAL_SHARDS


def route(customer_id: str) -> tuple[str, str]:
    n = logical_shard(customer_id)
    return SHARD_MAP[n], f"orders_s{n:02d}"


if __name__ == "__main__":
    for cid in ["CUST-100245", "CUST-100246", "CUST-873310"]:
        instance, database = route(cid)
        print(f"{cid} -> {instance} / {database}")
```

*`router.py`: SHA-256 gives a stable hash on every machine. Python's built in `hash()` changes between runs, so never use it for routing.*

Running `python3 router.py` on any machine prints the same result, which is exactly what you want from a router.

```plaintext
CUST-100245 -> orders-shard-3 / orders_s59
CUST-100246 -> orders-shard-0 / orders_s03
CUST-873310 -> orders-shard-1 / orders_s16
```

Why not just hash modulo 4 instances? Because adding a fifth instance would change the result for about 80% of customers, and all their rows would have to move. With 64 logical shards, adding an instance means moving a few whole databases and editing the map. No row changes its logical shard, ever.

---

## 5. Building the Shards on Cloud SQL

Cloud SQL does not shard for you. You create several normal instances and the application does the routing. Here is the gcloud version Yuvan used to try it out in a staging project.

```bash
#!/usr/bin/env bash
set -euo pipefail

for i in 0 1 2 3; do
  gcloud sql instances create "orders-shard-${i}" \
    --database-version=POSTGRES_16 \
    --edition=ENTERPRISE \
    --tier=db-custom-16-65536 \
    --region=asia-south1 \
    --availability-type=REGIONAL \
    --network=prod-vpc \
    --no-assign-ip \
    --async
done

for n in $(seq 0 63); do
  db=$(printf "orders_s%02d" "$n")
  gcloud sql databases create "$db" --instance="orders-shard-$((n / 16))"
done
```

*Four regional instances with private IPs only, then 64 databases spread 16 per instance. `--async` returns at once instead of waiting for each create.*

```bash
gcloud sql instances list --filter="name~^orders-shard"
```

Once creation finishes, the list looks like this. Your zones and IPs will differ.

```plaintext
NAME            DATABASE_VERSION  LOCATION       TIER                PRIMARY_ADDRESS  PRIVATE_ADDRESS  STATUS
orders-shard-0  POSTGRES_16       asia-south1-a  db-custom-16-65536  -                10.40.0.3        RUNNABLE
orders-shard-1  POSTGRES_16       asia-south1-b  db-custom-16-65536  -                10.40.0.5        RUNNABLE
orders-shard-2  POSTGRES_16       asia-south1-a  db-custom-16-65536  -                10.40.0.7        RUNNABLE
orders-shard-3  POSTGRES_16       asia-south1-c  db-custom-16-65536  -                10.40.0.9        RUNNABLE
```

In production the same thing lives in Terraform, so every shard gets identical settings and nobody forgets backups on shard 3.

```hcl
variable "project_id" {
  type = string
}

locals {
  shards = toset(["0", "1", "2", "3"])
}

resource "google_sql_database_instance" "orders" {
  for_each         = local.shards
  name             = "orders-shard-${each.key}"
  project          = var.project_id
  region           = "asia-south1"
  database_version = "POSTGRES_16"

  settings {
    edition           = "ENTERPRISE"
    tier              = "db-custom-16-65536"
    availability_type = "REGIONAL"
    disk_size         = 500
    disk_autoresize   = true

    ip_configuration {
      ipv4_enabled    = false
      private_network = "projects/${var.project_id}/global/networks/prod-vpc"
    }

    backup_configuration {
      enabled                        = true
      point_in_time_recovery_enabled = true
    }
  }

  deletion_protection = true
}
```

*`for_each` creates one instance per key. Adding shard 4 later is one more value in the set.*

> **Note**
> 
> Each shard is a full Cloud SQL instance, so each one needs its own high availability, backups, maintenance window, monitoring and alerts. Four shards means four of everything.

---

## 6. Moving a Logical Shard to a New Instance

Months later, orders-shard-1 fills up faster than the others. Because logical shards are whole databases, Yuvan can move one to a fresh instance, orders-shard-4, without touching any other customer.

1. **Create the target:** add `"4"` to the Terraform set and apply.
2. **Freeze one shard:** mark logical shard 17 as read only in the router config. Only 1/64 of customers see a short pause on new bookings.
3. **Copy it:** dump the database and restore it on the new instance.
4. **Check it:** compare row counts on both sides.
5. **Flip the map:** point logical shard 17 to orders-shard-4 and lift the freeze.
6. **Clean up:** drop `orders_s17` from the old instance a week later, after backups exist on the new one.

```bash
#!/usr/bin/env bash
set -euo pipefail

OLD=10.40.0.5
NEW=10.40.0.11
DB=orders_s17

pg_dump -h "$OLD" -U app -d "$DB" -Fc -f "$DB.dump"
createdb -h "$NEW" -U app "$DB"
pg_restore -h "$NEW" -U app -d "$DB" --no-owner -j 4 "$DB.dump"
psql -h "$NEW" -U app -d "$DB" -c "SELECT count(*) FROM bookings;"
```

*`-Fc` writes the custom format, which lets `pg_restore -j 4` restore with four parallel jobs.*

For bigger shards where even a short freeze hurts, the same move can run with logical replication or Database Migration Service keeping the copy in sync until the flip.

---

## 7. When Google Shards for You: Spanner and Bigtable

Some Google Cloud databases shard internally. **Spanner** splits tables into ranges of primary keys called splits and moves them between servers based on size and load. **Bigtable** does the same with tablets, which are ranges of row keys. You never write a router. But you still choose the key, and a bad key creates a hotspot.

![Two rows compare keys. Top row: a sequential key such as 1001, 1002, 1003 means every insert lands in the last split, so one server is hot while the others sit idle, shown in grey. Bottom row: a spread key, a UUID or bit reversed sequence, highlighted in yellow, means inserts scatter across all splits, so the load is shared and Spanner can add splits, shown in black.](../images/gcp-sharding/1796034447003-966154948.png)

*Automatic sharding still depends on a key that spreads writes.*

```bash
#!/usr/bin/env bash
set -euo pipefail

cat > schema.sql <<'SQL'
CREATE SEQUENCE BookingSeq OPTIONS (sequence_kind = 'bit_reversed_positive');

CREATE TABLE Bookings (
  BookingId INT64 NOT NULL DEFAULT (GET_NEXT_SEQUENCE_VALUE(SEQUENCE BookingSeq)),
  CustomerId STRING(36) NOT NULL,
  RouteId STRING(20) NOT NULL,
  AmountPaise INT64 NOT NULL,
  CreatedAt TIMESTAMP NOT NULL OPTIONS (allow_commit_timestamp = true),
) PRIMARY KEY (BookingId);
SQL

gcloud spanner instances create bookings-sp \
  --config=regional-asia-south1 \
  --description="Bookings" \
  --processing-units=1000

gcloud spanner databases create bookings \
  --instance=bookings-sp \
  --ddl-file=schema.sql
```

*A bit reversed sequence gives unique integers that are spread across the key space, so new bookings do not all land in one split.*

In Bigtable the same rule applies to row keys. A key like `20261130T0915#BUS-4471` sends every new GPS ping to the end of the table. Flipping it to `BUS-4471#20261130T0915` spreads writes across buses and still lets you read one bus's history with a prefix scan. Both Spanner and Bigtable include **Key Visualizer**, a heatmap that shows hot key ranges.

| Option | Who shards | Good for | Watch out for |
|---|---|---|---|
| Many Cloud SQL instances | Your application | Keeping PostgreSQL or MySQL features | Routing, rebalancing, cross shard queries |
| Spanner | Google, by key range | Global SQL with strong consistency | Sequential primary keys, cost at small scale |
| Bigtable | Google, by row key range | Huge write rates, time series | Row key design, no SQL joins |
| AlloyDB | Not sharded, one primary | Faster PostgreSQL on one primary | Writes still limited to one primary |

---

## 8. Yuvan's Sale, Replayed Properly

The team chose four Cloud SQL shards because the app relied on PostgreSQL features, and they wanted the move done in six weeks. They put Spanner on the list for the next year.

- **Week 1 and 2:** added the router library, made every query carry `customer_id`, and moved reports to BigQuery so no screen needed a cross shard join.
- **Week 3:** created four instances with Terraform and 64 databases.
- **Week 4 and 5:** copied customers over one logical shard at a time, with dual reads to compare results.
- **Week 6:** switched writes and kept the old primary read only for a month.

At the Diwali sale bookings peaked at 5,100 writes per second, more than the Pongal disaster. Each shard stayed between 45% and 55% CPU. Checkout p99 held at 310 ms and not a single booking failed. The monthly bill went up by about ₹38,000, far less than one bad sale hour.

> 💡 **What changed**
> 
> Same PostgreSQL, same schema, roughly the same total vCPUs. What changed was that writes no longer queued behind one primary. Each customer's bookings had a home, and every request knew the address.

---

## 9. Myths and Mistakes Beginners Make

**✅ Pros**

- Reality: sharding adds real complexity, so scale up, tune queries and add replicas first.
- Reality: Spanner and Bigtable shard automatically, but key design still decides performance.
- Reality: with logical shards, adding capacity moves whole databases, not individual rows.
- Reality: reports usually move to BigQuery instead of querying every shard live.

**❌ Cons**

- Myth: every growing app should shard from day one.
- Myth: managed databases make shard keys irrelevant.
- Myth: adding a shard always means rehashing every row.
- Myth: cross shard reports are easy if you just loop over shards.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Sharding by a low variety column like city | Chennai becomes one giant hot shard | Pick a high cardinality key such as customer_id |
| Hash modulo the instance count | Adding an instance moves most rows | Hash to many logical shards, map them to instances |
| Using a language's built in hash | Different servers route the same key differently | Use a stable hash like SHA-256 or MurmurHash |
| Auto increment IDs as Spanner keys | All inserts hit one split | Use UUIDs or a bit reversed sequence |
| Different settings per shard | One shard has no backups or alerts | Create every shard from the same Terraform |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Sharding vs replication? | Shards split data and scale writes; replicas copy data and scale reads |
| How do you pick a shard key? | High cardinality, present in most queries, keeps related rows together |
| How do you add a shard later? | Logical shards mapped to instances, move whole logical shards, flip the map |
| Does Spanner need manual sharding? | No, it splits by key range, but sequential keys create hotspots |
| How do you handle cross shard queries? | Avoid them in hot paths; send analytics to BigQuery |

#### A weak answer and a strong one

> Sharding is splitting the database into parts so it becomes faster.

> Sharding spreads rows across independent databases by a shard key so writes scale beyond one primary. I hash customer_id into 64 logical shards and map them to four Cloud SQL instances, so adding capacity means moving whole databases. If I can use Spanner, it splits by key range for me, and I avoid sequential primary keys to prevent hotspots.

The strong answer names the key, explains how growth works and shows awareness of the managed option. Interviewers almost always follow up with resharding, so have that story ready.

---

## 11. Try This Today

This costs nothing and takes about 20 minutes on your laptop.

- **Build the router:** save `router.py` from section 4 and run it.
- **Check the spread:** in the same folder, loop over 1 lakh IDs and count rows per instance with `collections.Counter`. A good hash gives each instance close to 25,000.
- **Break it on purpose:** change the key to the first letter of a city name and count again. Watch one shard swallow most rows.
- **Optional on Google Cloud:** create a Spanner free trial instance and run the DDL from section 7 to see a bit reversed sequence in action.

```plaintext
orders-shard-0 24898
orders-shard-1 25236
orders-shard-2 24829
orders-shard-3 25037
```

That is the output for IDs CUST-100000 to CUST-199999 with the router above. Your counts will match exactly, because SHA-256 is stable everywhere.

---

## 12. Key Takeaways

- Sharding splits rows across independent databases so writes and storage scale beyond one primary.
- Replicas scale reads, partitioning organises one server, sharding spreads load across many.
- The shard key decides everything: high cardinality, present in most queries, keeps related rows together.
- Hash into many logical shards and map them to a few instances, so growth means moving whole databases.
- Spanner and Bigtable shard automatically by key range, so avoid sequential keys and watch Key Visualizer.
- Next up is **Partitioning**, which shows how to split one big table inside a single database by date or key so queries and cleanups stay fast.
