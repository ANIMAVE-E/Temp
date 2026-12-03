# Database migration

*OpenShift › Application Modernization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-database-migration

Riya worked on the platform team of a logistics SaaS company in Chennai. The order service had already moved to OpenShift, but its PostgreSQL 13 database still ran on a single VM that was eight years old. It held 180 GB across 42 tables, and at peak about 1,200 orders were written every minute. PostgreSQL 13 had reached end of life, the VM had no standby, and a disk failure would mean restoring from a nightly backup and losing up to a day of orders.

The business allowed 15 minutes of downtime on a Sunday night. Riya first tried the simple route in a rehearsal: `pg_dump`, then `pg_restore` into a new cluster. It took 3 hours and 38 minutes. A second rehearsal with logical replication was much faster, but right after switching, every new order failed with *duplicate key value violates unique constraint*. The data had arrived. The sequences had not.

![Map of this topic. At the top is Database migration. Below it are six parts: where the database should live, a VM, an operator or a managed service. Choosing a method: dump, replicate or DMS. Postgres on OpenShift as an operator cluster. Logical replication, copying while the database is live. The cutover: lag, sequences and switch. And interview questions, what they ask.](../images/openshift-database-migration/1796022802025-485926936.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Database Migration Means

> 💡 **In one line**
> 
> Database migration is moving a database's schema and data to a new home, such as an operator managed cluster on OpenShift or a managed cloud service, and switching the application over with no data loss and as little downtime as the business can accept.

Moving files is forgiving. Moving a database is not, because it changes every second, it enforces constraints, and the application breaks if even one row or one counter is out of step. That is why a database migration is always planned around the **cutover**: the short moment when writes stop on the old database and start on the new one.

---

## 2. Where Should the Database Live?

Before choosing a copy method, decide the destination. Each option is reasonable for some teams.

| Option | Good when | Watch out for |
|---|---|---|
| Keep it on the VM | The app moves first and the database later | The old risks remain; reach it through a Service with fixed endpoints |
| Operator on OpenShift | You run your own storage and want everything in one platform | Your team now owns backups, upgrades and failover tuning |
| Managed service (Amazon RDS, Azure Database for PostgreSQL) | The cluster runs in that cloud and you want less to operate | Cost, network latency from the cluster and vendor limits |

Riya's cluster ran on premises with OpenShift Data Foundation, so the team chose a PostgreSQL operator on OpenShift. The same cutover ideas apply if the target is RDS.

---

## 3. Choosing a Copy Method

| Method | Downtime | Works across major versions? | Notes |
|---|---|---|---|
| pg_dump and pg_restore | Whole copy time | Yes | Simple and safe; fine for small databases |
| Physical replication (pg_basebackup) | Minutes | No, same major version only | Copies the whole data directory byte for byte |
| Logical replication | Minutes | Yes | Copies row changes; schema and sequences are your job |
| AWS DMS or Azure DMS | Minutes | Yes | Managed tools for moving into their cloud databases |

Riya timed the dump first. The output below is from the rehearsal; your numbers will differ.

```bash
time pg_dump -h 10.20.4.15 -U postgres -d orders -Fd -j 8 -f /backup/orders
```

*Directory format with 8 parallel jobs is the fastest pg_dump can go.*

```plaintext
real    218m41.552s
user    41m12.004s
sys     6m55.310s
```

Over three and a half hours of downtime was out of the question. Riya also wanted to upgrade from 13 to 17 in the same move, which rules out physical replication. Logical replication was the answer.

---

## 4. PostgreSQL on OpenShift with an Operator

Running a database as a bare StatefulSet means writing your own failover, backups and upgrades. An operator does that work. Riya used CloudNativePG, an open source PostgreSQL operator that is also available in the OpenShift operator catalog. One custom resource describes the whole cluster.

```yaml
apiVersion: postgresql.cnpg.io/v1
kind: Cluster
metadata:
  name: orders-db
  namespace: orders
spec:
  instances: 3
  imageName: ghcr.io/cloudnative-pg/postgresql:17.5
  storage:
    size: 300Gi
    storageClass: ocs-storagecluster-ceph-rbd
  bootstrap:
    initdb:
      database: orders
      owner: orders_app
```

*Three instances: one primary and two streaming replicas, each with its own RWO volume.*

```bash
oc get cluster -n orders
oc get svc -n orders
```

```plaintext
NAME        AGE   INSTANCES   READY   STATUS                     PRIMARY
orders-db   14m   3           3       Cluster in healthy state   orders-db-1

NAME           TYPE        CLUSTER-IP      EXTERNAL-IP   PORT(S)    AGE
orders-db-r    ClusterIP   172.30.41.12    <none>        5432/TCP   14m
orders-db-ro   ClusterIP   172.30.188.90   <none>        5432/TCP   14m
orders-db-rw   ClusterIP   172.30.97.203   <none>        5432/TCP   14m
```

- **orders-db-rw:** always points at the current primary. The app writes here.
- **orders-db-ro:** points only at replicas, for reports and read heavy queries.
- **orders-db-app Secret:** holds the generated username and password for the owner, so no password lives in Git.

---

## 5. Copying While Live: Logical Replication

Logical replication reads changes from the source's write ahead log (WAL) and replays them as row inserts, updates and deletes on the target. The old database stays fully live the whole time.

![Logical replication layout from top to bottom. App pods still write to the old VM. The old PostgreSQL 13 server has a publication called orders_pub. A replication slot, highlighted in yellow, keeps row changes from the WAL. Those changes reach orders-db-1, the primary on OpenShift with the subscription orders_sub, also in yellow. orders-db-1 then streams to two replicas, orders-db-2 and orders-db-3.](../images/openshift-database-migration/1796022802815-204784718.png)

*The new cluster catches up in the background while the old database keeps taking orders.*

#### Step 1: prepare the source

Set `wal_level = logical` in `postgresql.conf` and restart PostgreSQL once. Allow the cluster's egress IPs in `pg_hba.conf`. Then create a replication user and a publication.

```bash
psql -h 10.20.4.15 -U postgres -d orders <<'SQL'
CREATE ROLE replicator WITH LOGIN REPLICATION PASSWORD 'use-a-vault-secret';
GRANT SELECT ON ALL TABLES IN SCHEMA public TO replicator;
CREATE PUBLICATION orders_pub FOR ALL TABLES;
SQL
```

#### Step 2: copy the schema, then subscribe

Logical replication copies rows, not table definitions, so the schema goes first. Then the subscription copies existing rows and keeps streaming new ones.

```bash
pg_dump -h 10.20.4.15 -U postgres -d orders --schema-only --no-owner --no-publications --no-subscriptions -f schema.sql
oc exec -i -n orders orders-db-1 -- psql -d orders < schema.sql
oc exec -i -n orders orders-db-1 -- psql -d orders <<'SQL'
CREATE SUBSCRIPTION orders_sub
  CONNECTION 'host=10.20.4.15 port=5432 dbname=orders user=replicator password=use-a-vault-secret'
  PUBLICATION orders_pub;
SQL
```

*The subscription is created on the new primary, orders-db-1.*

#### Step 3: watch it catch up

```bash
oc exec -n orders orders-db-1 -- psql -d orders -c 'SELECT srsubstate, count(*) FROM pg_subscription_rel GROUP BY 1;'
psql -h 10.20.4.15 -U postgres -d orders -c "SELECT application_name, state, pg_size_pretty(pg_wal_lsn_diff(pg_current_wal_lsn(), replay_lsn)) AS lag FROM pg_stat_replication;"
```

*The first query runs on the target, the second on the source.*

```plaintext
 srsubstate | count
------------+-------
 r          |    42
(1 row)

 application_name |   state   |   lag
------------------+-----------+---------
 orders_sub       | streaming | 0 bytes
(1 row)
```

State `r` means ready: all 42 tables finished their first copy and now follow live changes. The first copy took about four hours, but nobody noticed, because orders kept flowing to the old VM.

> **Note**
> 
> Logical replication needs a primary key or a replica identity on every table to replicate updates and deletes. Check for tables without one before you start, not on cutover night.

---

## 6. The Cutover, Step by Step

![Cutover in two rows. First row: stop writes by scaling the app to 0, highlighted in yellow. Then confirm lag is zero in pg_stat_replication. Then sync sequences with setval on the target, also in yellow. Second row: drop the subscription to stop replicating, repoint the app to the orders-db-rw Service, and finally live on OpenShift with the old VM kept.](../images/openshift-database-migration/1796022803662-185850430.png)

*Every step is quick. Skipping any one of them is how migrations fail.*

The sequence step is the one Riya missed in the rehearsal. Logical replication in PostgreSQL 13 copies table rows but not sequence values, so on the target every `orders_id_seq` was still at 1. The fix is to read each sequence's last value on the source and set it on the target.

```bash
psql -h 10.20.4.15 -U postgres -d orders -At -c "SELECT format('SELECT setval(%L, %s, true);', schemaname || '.' || sequencename, last_value) FROM pg_sequences WHERE last_value IS NOT NULL;" > sequences.sql
oc exec -i -n orders orders-db-1 -- psql -d orders < sequences.sql
oc exec -n orders orders-db-1 -- psql -d orders -c 'DROP SUBSCRIPTION orders_sub;'
```

*Generate setval statements on the source, apply them on the target, then drop the subscription. Dropping it also removes the replication slot on the source.*

Then the app gets its new connection details from the operator's Secret and Service.

```yaml
env:
  - name: DB_HOST
    value: orders-db-rw.orders.svc
  - name: DB_USER
    valueFrom:
      secretKeyRef:
        name: orders-db-app
        key: username
  - name: DB_PASSWORD
    valueFrom:
      secretKeyRef:
        name: orders-db-app
        key: password
```

*Part of the order service Deployment. No address or password is hard coded.*

---

## 7. Riya's Migration, Done Properly

1. **Friday:** create the operator cluster, copy the schema and start the subscription.
2. **Saturday:** confirm all tables are in state `r`, compare row counts on the five biggest tables, and run the app's test suite against a copy.
3. **Sunday 11:00 PM:** scale the order service to 0 and show the maintenance page.
4. **11:02 PM:** lag shows 0 bytes; sync sequences and drop the subscription.
5. **11:05 PM:** roll out the Deployment pointing at `orders-db-rw` and scale it back up.
6. **11:09 PM:** place a test order, check that the new ID continues from the old one, and open traffic.
7. **Next two weeks:** keep the old VM stopped but intact as a fallback, then retire it.

> 💡 **What changed**
> 
> The copy method was the same one that failed in rehearsal. Riya added the missing piece, syncing sequences, and turned the cutover into a written checklist with a check after each step. Downtime was 9 minutes, inside the 15 minute window.

---

## 8. Common Myths

**✅ Pros**

- Reality: logical replication keeps the old database live, so downtime is only the cutover.
- Reality: an operator handles failover and backups, but the team still owns monitoring and testing restores.
- Reality: logical replication does not copy schema changes or, in older versions, sequence values.

**❌ Cons**

- Myth: moving a big database always means hours of downtime.
- Myth: once an operator runs the database, there is nothing left to manage.
- Myth: once replication shows zero lag, the target is an exact copy.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Forgetting sequences | Inserts fail with duplicate key errors after cutover | Run setval for every sequence before opening traffic |
| Changing the schema during replication | Replication stops when a column is missing on the target | Freeze schema changes until cutover is done |
| Tables without a primary key | Updates and deletes cannot be replicated | Add a key or set a replica identity first |
| Leaving the slot after a failed try | WAL piles up on the source until its disk fills | Drop unused subscriptions and replication slots |
| Hard coding the database IP in the app | Every failover or move needs a code change | Use the operator's rw Service and its Secret |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you migrate a large database with little downtime? | Logical replication or DMS, short cutover, verification, fallback |
| Why not physical replication for a 13 to 17 upgrade? | Physical replication needs the same major version |
| What does logical replication not copy? | Schema changes and, in older versions, sequence values |
| Why run Postgres with an operator? | Automated failover, backups, rw and ro Services, generated Secrets |
| How do you prove the migration is correct? | Row counts, checksums on key tables, app tests, test writes after cutover |

#### A weak answer and a strong one

> I would take a pg_dump of the database, restore it on the new server and change the connection string in the app.

> For 180 GB I would not use dump and restore, because the copy time becomes downtime. I would create the target with an operator, copy the schema, then use logical replication so the old database stays live. At cutover I stop writes, wait for zero lag, sync sequences with setval, drop the subscription and point the app at the rw Service. In my last move that took 9 minutes.

The strong answer matches the method to the size, knows the sequence trap and describes a cutover with checks.

---

## 11. Try This Today

Practise logical replication for free on your laptop with Docker or Podman in about 30 minutes.

- **Start two databases:** run a `postgres:13` container with `-c wal_level=logical` and a `postgres:17` container on another port.
- **Create data:** make an `orders` table with a `serial` primary key on the old one and insert 1,000 rows.
- **Replicate:** create a publication on the old one, copy the schema, and create a subscription on the new one.
- **Test the trap:** insert a row on the new one and watch it fail with a duplicate key, then fix it with `setval` and try again.

---

## 12. Key Takeaways

- Pick the destination first: keep the VM for now, run an operator on OpenShift, or use a managed service.
- Dump and restore is simple, but its copy time becomes your downtime.
- Logical replication copies data while the old database stays live and works across major versions.
- Copy the schema yourself, freeze schema changes, and sync sequences before opening traffic.
- Connect apps through the operator's rw Service and generated Secret, and keep the old server as a fallback.
- Next up is **Twelve-factor applications**, which explains the twelve rules that make an app easy to run on platforms like OpenShift.
