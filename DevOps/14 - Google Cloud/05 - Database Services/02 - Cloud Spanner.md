# Cloud Spanner

*Google Cloud › Database Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-cloud-spanner

Trisha led the platform team at a wallet and UPI payments startup in Bengaluru. The ledger lived on one large Cloud SQL for PostgreSQL primary with two read replicas. For a year it was fine. Then the company signed a deal with a food delivery app, and on the night of a cricket final the ledger had to take about 14,000 writes per second at peak. The primary sat at 95% CPU, replica lag climbed past 40 seconds, and around 2,300 payments timed out in 20 minutes.

The quick fix was to split the ledger by hand into four Cloud SQL instances by wallet ID. It held the load, but it brought a new kind of bug. A transfer between two wallets on different shards needed two separate transactions, and twice in one month money left one wallet without arriving in the other until a night job repaired it. Reconciling those cost the finance team two full days each time. Trisha wanted one database that could grow like the shards but behave like a single PostgreSQL. That is the problem Cloud Spanner was built for.

![Map of this topic. At the top is Cloud Spanner. Below it are six parts: what Spanner is, SQL that scales out. How it works, with splits, Paxos and TrueTime. Hands on, with an instance, DDL and transactions. Schema and keys, to avoid hotspots. Scaling and editions, with processing units and the autoscaler. And interview questions, what they really ask.](../images/gcp-cloud-spanner/1796026729325-938840571.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Cloud Spanner Actually Is

> 💡 **In one line**
> 
> Cloud Spanner is Google Cloud's fully managed relational database that scales horizontally across many servers, zones and even regions while keeping SQL, schemas and strongly consistent ACID transactions.

Most relational databases scale up: when one primary is not enough, you buy a bigger machine, and then you hit the ceiling. Spanner scales out. You add compute capacity and Spanner spreads your data and traffic across more servers on its own. Your application still sees one database with tables, indexes, joins and transactions.

Spanner offers two SQL dialects: **GoogleSQL** and a **PostgreSQL interface** that accepts much of PostgreSQL syntax and works with tools like `psql` through PGAdapter. It is not a drop in copy of PostgreSQL, though. Some features, extensions and behaviours differ, so a migration still needs testing.

| Need | Good fit on Google Cloud | Why |
|---|---|---|
| Standard app database, one region, moderate writes | Cloud SQL | Simple, familiar, cheapest for small loads |
| Heavy PostgreSQL with fast analytics | AlloyDB for PostgreSQL | PostgreSQL compatible with a columnar engine |
| Relational data, huge write scale, strong consistency | Spanner | Scales out without manual sharding |
| Same data written from several regions | Spanner multi region | Synchronous replication across regions |
| Massive key value or time series, no joins | Bigtable | Very high throughput wide column store |
| Mobile or web documents with live sync | Firestore | Document model, real time listeners |

---

## 2. How Spanner Works Under the Hood

Three ideas make Spanner possible. You do not manage any of them, but knowing them explains every design rule later in this lesson.

- **Splits:** every table is sorted by primary key and cut into key ranges called splits. Spanner moves and divides splits across servers as data and load grow, which is how it scales out automatically.
- **Paxos replication:** each split has replicas in several zones. One replica is the leader for writes, and a write commits only when a majority of replicas agree. In a regional configuration there are three read write replicas, one per zone.
- **TrueTime:** Google's clock system, backed by GPS and atomic clocks, gives every server the current time with a small, known uncertainty. Spanner uses it to give each commit a timestamp that respects real world order.

![Architecture from top to bottom. The wallet service uses the Spanner client library. It talks to the Spanner API frontend, which routes by primary key, highlighted in yellow. Inside a dashed box are three splits side by side: split 1 holds keys 0 to 5, split 2 holds keys 6 to a, split 3 holds keys b to f. Below them, in black: each split has 3 replicas in zones a, b and c, kept in sync with Paxos.](../images/gcp-cloud-spanner/1796026730017-753988272.png)

*The app sees one database. Spanner sees many key ranges, each replicated across zones.*

Together these give **external consistency**: if transaction A commits before transaction B starts, B is guaranteed to see A, and A's timestamp is earlier, anywhere in the world. A read never returns a balance older than a payment that already succeeded.

![Write path in two rows. First row: the client commits a debit and a credit. The split leaders lock the rows and prepare. A Paxos majority, 2 of 3 replicas, agrees, highlighted in yellow. Second row: a TrueTime timestamp is assigned with a short commit wait, in yellow. Then the commit is acknowledged and every reader sees it, shown in black.](../images/gcp-cloud-spanner/1796026730848-52867321.png)

*A transfer touching two splits still commits as one atomic transaction.*

---

## 3. Instances, Configurations and Editions

A Spanner **instance** holds compute capacity and a location. Inside it you create one or more **databases**. The location is the **instance configuration**.

| Configuration | Example | What you get |
|---|---|---|
| Regional | regional-asia-south1 (Mumbai) | 3 replicas across 3 zones, 99.99% SLA |
| Dual region | Two regions in one country, in selected countries | Survives a full region loss and keeps data in country |
| Multi region | nam3, eur3, nam-eur-asia1 | Replicas across regions, 99.999% SLA |

Spanner also has three editions. **Standard** covers regional instances with the core database. **Enterprise** adds features such as the managed autoscaler, Spanner Graph, full text search and vector search. **Enterprise Plus** is needed for dual region and multi region configurations and carries the highest availability SLA. Feature lists change, so check the editions page before you commit.

Compute is measured in **processing units** (PU). One node equals 1,000 PU, and the smallest instance is 100 PU. Below 1,000 you scale in steps of 100; above it, in steps of 1,000.

```bash
gcloud spanner instance-configs list --filter="name:asia-south" --format="value(name)"
gcloud spanner instances create ledger-inst \
  --config=regional-asia-south1 \
  --description="Wallet ledger" \
  --edition=ENTERPRISE \
  --processing-units=1000
```

```plaintext
regional-asia-south1
regional-asia-south2
Creating instance...done.
```

This is what it looks like in a project with the Spanner API enabled; asia-south2 is Delhi.

---

## 4. Schema Design and the Hotspot Trap

Because Spanner splits tables by primary key, the key decides where writes land. If every new row gets a key bigger than the last one, such as a timestamp or a counter, every insert goes to the same last split. One server does all the work while the others sit idle. This is called a **hotspot**, and it is the most common Spanner performance problem.

Trisha's first test fell straight into it. Transaction IDs were built as `yyyyMMddHHmmss` plus a counter, and write throughput flattened at a fraction of what the instance should handle. The fix was a random UUID as the key, plus **interleaving**, which stores each wallet's transactions physically next to the wallet row.

```bash
cat > schema.sql <<'EOF'
CREATE TABLE Wallets (
  WalletId STRING(36) NOT NULL DEFAULT (GENERATE_UUID()),
  OwnerName STRING(200),
  BalancePaise INT64 NOT NULL,
  UpdatedAt TIMESTAMP NOT NULL OPTIONS (allow_commit_timestamp = true),
) PRIMARY KEY (WalletId);

CREATE TABLE Transactions (
  WalletId STRING(36) NOT NULL,
  TxnId STRING(36) NOT NULL DEFAULT (GENERATE_UUID()),
  AmountPaise INT64 NOT NULL,
  CreatedAt TIMESTAMP NOT NULL OPTIONS (allow_commit_timestamp = true),
) PRIMARY KEY (WalletId, TxnId),
  INTERLEAVE IN PARENT Wallets ON DELETE CASCADE;
EOF
gcloud spanner databases create ledger --instance=ledger-inst \
  --database-dialect=GOOGLE_STANDARD_SQL --ddl-file=schema.sql
```

*GoogleSQL DDL. `GENERATE_UUID()` spreads keys evenly; `INTERLEAVE IN PARENT` keeps a wallet and its transactions together.*

- **Random keys:** UUID version 4, or a `bit_reversed_positive` sequence if you need numbers.
- **Never lead with time:** a timestamp as the first key column or as the first column of an index creates the same hotspot.
- **Money as integers:** store paise in `INT64` or use `NUMERIC`; never floating point.
- **Commit timestamps:** `allow_commit_timestamp` lets Spanner fill in the exact TrueTime commit time.

---

## 5. Transactions From Application Code

This is the transfer that used to break across shards. With Spanner it is one read write transaction. The Python client retries the whole function automatically if Spanner aborts it because of a conflict, so the function must not have side effects such as sending an SMS.

```python
from google.cloud import spanner

client = spanner.Client()
database = client.instance("ledger-inst").database("ledger")


def transfer(transaction, from_id, to_id, amount):
    rows = transaction.execute_sql(
        "SELECT WalletId, BalancePaise FROM Wallets WHERE WalletId IN UNNEST(@ids)",
        params={"ids": [from_id, to_id]},
        param_types={"ids": spanner.param_types.Array(spanner.param_types.STRING)},
    )
    balances = dict(list(rows))
    if balances[from_id] < amount:
        raise ValueError("insufficient balance")
    transaction.update(
        "Wallets",
        columns=("WalletId", "BalancePaise", "UpdatedAt"),
        values=[
            (from_id, balances[from_id] - amount, spanner.COMMIT_TIMESTAMP),
            (to_id, balances[to_id] + amount, spanner.COMMIT_TIMESTAMP),
        ],
    )


database.run_in_transaction(transfer, "w-101", "w-202", 50000)
```

*Both balance updates commit together or not at all, even if the two wallets live on different splits.*

For quick checks from a terminal, `execute-sql` runs a query directly.

```bash
gcloud spanner databases execute-sql ledger --instance=ledger-inst \
  --sql="SELECT WalletId, BalancePaise FROM Wallets WHERE WalletId IN ('w-101','w-202')"
```

```plaintext
WalletId  BalancePaise
w-101     1150000
w-202     450000
```

> **Note**
> 
> Read only transactions and stale reads take no locks. A report that can accept data 15 seconds old can use a stale read with an exact staleness bound, which is cheaper and never blocks payments.

---

## 6. Scaling, Backups and Recovery

Scaling is a single command, and it happens online with no restart.

```bash
gcloud spanner instances update ledger-inst --processing-units=3000
```

On Enterprise and Enterprise Plus, the **managed autoscaler** does this for you within limits you set. Trisha manages the instance with Terraform.

```hcl
resource "google_spanner_instance" "ledger" {
  name         = "ledger-inst"
  config       = "regional-asia-south1"
  display_name = "Wallet ledger"
  edition      = "ENTERPRISE"

  autoscaling_config {
    autoscaling_limits {
      min_processing_units = 1000
      max_processing_units = 8000
    }
    autoscaling_targets {
      high_priority_cpu_utilization_percent = 65
      storage_utilization_percent           = 90
    }
  }
}
```

*The autoscaler keeps high priority CPU near 65% and never goes below 1,000 or above 8,000 PU.*

For recovery, Spanner keeps old versions of data for a **version retention period**, one hour by default and up to 7 days. Within that window you can read the database as it was at an earlier time and copy rows back. For longer protection, take backups.

```bash
gcloud spanner databases ddl update ledger --instance=ledger-inst \
  --ddl="ALTER DATABASE ledger SET OPTIONS (version_retention_period = '7d')"
gcloud spanner backups create ledger-nightly --instance=ledger-inst \
  --database=ledger --retention-period=30d --async
```

> 💡 **Why scaling feels different**
> 
> On Cloud SQL, more capacity meant a bigger machine and a restart. On Spanner it means more processing units, added online, while splits quietly move to the new capacity. That is the shift from scaling up to scaling out.

---

## 7. Trisha's Next Cricket Final

1. **Two weeks before:** the ledger moves to one regional Spanner instance in Mumbai with UUID keys and interleaved transactions. The four shard instances are retired.
2. **One week before:** a load test replays 20,000 writes per second. Key Visualizer in the console shows evenly spread traffic, with no bright hotspot line.
3. **Match night:** the autoscaler climbs from 2,000 to 6,000 PU as traffic rises. CPU stays near target.
4. **Peak:** about 15,000 writes per second, p99 commit latency under 20 ms, zero timeouts.
5. **After midnight:** the autoscaler steps back down, so the bill follows the traffic.
6. **Next morning:** finance runs reconciliation and finds nothing to fix, because every transfer was one transaction.

---

## 8. Common Myths

**✅ Pros**

- Reality: Spanner is relational, with schemas, SQL, joins and ACID transactions.
- Reality: the smallest instance is 100 processing units, so small workloads can start cheap.
- Reality: it scales only as well as your primary keys allow; bad keys cause hotspots.
- Reality: a regional instance in one region is a normal and common choice.

**❌ Cons**

- Myth: Spanner is a NoSQL database with no joins or transactions.
- Myth: Spanner always needs many full nodes and a huge budget.
- Myth: Spanner scales any schema automatically, whatever the keys.
- Myth: you only use Spanner if you are global across continents.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Auto increment or timestamp primary keys | All writes hit one split, throughput flattens | Use UUIDv4 or a bit reversed sequence |
| Treating the PostgreSQL interface as full PostgreSQL | Extensions and some features fail in migration | Test the schema and queries before moving |
| Side effects inside a read write transaction | Retries send the SMS or webhook twice | Do side effects after the commit succeeds |
| Using read write transactions for reports | Locks slow down payments | Use read only transactions or stale reads |
| Choosing multi region by default | Higher cost and write latency than needed | Start regional; go multi region for a real need |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is Cloud Spanner? | Managed relational database that scales out with strong consistency and SQL |
| How does it stay consistent across zones? | Paxos majority per split plus TrueTime commit timestamps |
| What is a hotspot? | Monotonic keys send all writes to one split; fix with UUIDs or bit reversed sequences |
| What is interleaving? | Child rows stored with the parent row for fast parent child access |
| Spanner or Cloud SQL? | Cloud SQL for single primary loads; Spanner when writes outgrow one machine or span regions |

#### A weak answer and a strong one

> Spanner is Google's global database. It is very fast and you can use it for everything.

> Spanner is a relational database that scales out by splitting tables by primary key, replicating each split with Paxos and ordering commits with TrueTime. I would choose it when one Cloud SQL primary cannot take the writes or when data must be written in several regions. We moved a payments ledger from four manual shards to one regional instance, used UUID keys to avoid hotspots, and cross wallet transfers became single transactions.

The strong answer names the mechanism, says when not to use it, and shows the hotspot lesson in practice.

---

## 11. Try This Today

Spanner offers a free trial instance, created from the console, with a small amount of storage for 90 days at no cost.

- **Create:** a free trial instance from the Spanner page in the console, in a location the trial offers.
- **Build:** the Wallets and Transactions schema from this lesson with `gcloud spanner databases create`.
- **Run:** the Python transfer function from Cloud Shell after `pip install google-cloud-spanner`.
- **Observe:** insert a few thousand rows with UUID keys, then open Key Visualizer once it has data.
- **Clean up:** delete the instance when you finish.

---

## 12. Key Takeaways

- Spanner is relational and strongly consistent, yet scales out across servers, zones and regions.
- Splits, Paxos and TrueTime are the three ideas behind it.
- Primary key design decides performance; avoid monotonic keys and use interleaving for parent child data.
- Capacity is in processing units and can grow online, by hand or with the autoscaler.
- Start regional, and choose multi region only for a real availability or locality need.
- Next up is **Firestore**, which covers Google's serverless document database for web and mobile apps.
