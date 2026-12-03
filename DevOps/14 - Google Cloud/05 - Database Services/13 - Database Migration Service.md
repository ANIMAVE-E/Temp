# Database Migration Service

*Google Cloud › Database Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-database-migration-service

Viraj was the only infrastructure engineer at an edtech company in Pune that sold test preparation courses to about 2 lakh students. The main database was a single MySQL 8.0 server on a rented machine in a colocation data centre. It held 420 GB of course progress, payments and quiz attempts. The company had moved its app servers to Google Cloud in Mumbai months earlier, but the database stayed behind, and every query now crossed a VPN. Pages that once loaded in 300 milliseconds were taking close to a second.

The first plan was a `mysqldump` at midnight, imported into Cloud SQL. A test run showed the dump and import alone would take about 7 hours. The founders refused flatly. A board exam season was starting and students studied late into the night. Viraj was given one rule: *downtime must stay under 10 minutes*. A plain dump could never meet that. Google Cloud's Database Migration Service could.

![Map of this topic. At the top is Database Migration Service. Below it are six parts: what DMS does, copy, sync, then switch. Building blocks, profiles, jobs and connectivity. Preparing the source, binlogs, users and grants. The migration job, with full dump, CDC and promote. Cutover day, Viraj's 4 minute switch. And interview questions, what they really ask.](../images/gcp-database-migration-service/1796026564476-691559243.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Database Migration Service Does

> 💡 **In one line**
> 
> Database Migration Service (DMS) is a managed Google Cloud service that copies a database into Cloud SQL or AlloyDB, keeps the copy in sync with the live source using change data capture, and then lets you promote the copy to be the new primary with only a short pause in writes.

DMS splits a migration into two parts. First it takes a full copy while your source keeps serving traffic. Then it streams every change made after that copy, so the destination stays only seconds behind. Downtime only happens at the very end, when you stop writes, let the last changes arrive and switch the app over.

DMS handles two kinds of migration:

- **Homogeneous:** same engine on both sides, for example MySQL to Cloud SQL for MySQL, PostgreSQL to Cloud SQL for PostgreSQL or AlloyDB, and SQL Server to Cloud SQL for SQL Server. This is the common case and the focus of this lesson.
- **Heterogeneous:** different engines, for example Oracle to Cloud SQL for PostgreSQL or AlloyDB. These use a **conversion workspace** that converts the schema and code objects and shows you what needs manual fixes.

---

## 2. The Building Blocks

Every DMS migration is made from the same few pieces.

![Building blocks of a DMS migration from top to bottom: the source MySQL 8.0 server on a VM in a data centre feeds a source connection profile holding host, port and dms_user. The source profile feeds the migration job, of type CONTINUOUS, highlighted in yellow. Two more inputs point at the migration job: connectivity, which can be an IP allowlist, a reverse SSH tunnel or VPC peering, shown in grey, and the destination connection profile with the Cloud SQL settings. The migration job writes into Cloud SQL for MySQL, which stays a read only replica until promote.](../images/gcp-database-migration-service/1796026565910-447272624.png)

*A migration job ties a source profile, a destination and a connectivity method together.*

- **Source connection profile:** where the source lives and how to log in: host, port, user, password and optional SSL certificates.
- **Destination connection profile:** the Cloud SQL or AlloyDB target. For Cloud SQL, DMS can create the instance for you with the tier, storage and version you choose.
- **Connectivity method:** how DMS reaches the source: an IP allowlist over the internet, a reverse SSH tunnel through a bastion VM, or private connectivity such as VPC peering.
- **Migration job:** the actual work. It is either `ONE_TIME` (copy once, no sync) or `CONTINUOUS` (copy, then keep syncing until you promote).

For homogeneous migrations into Cloud SQL or AlloyDB, Google does not add a separate charge for DMS itself. You pay for the destination instance, storage and network as usual. Heterogeneous migrations are billed by the amount of data processed, so check the current pricing page before you plan a big Oracle move.

---

## 3. Preparing a MySQL Source

Continuous migration reads the MySQL binary log, the same log that MySQL replicas use. So the source must write row based binary logs and keep them long enough for DMS to catch up. Viraj added these settings to `/etc/mysql/mysql.conf.d/mysqld.cnf` on the source server and restarted MySQL during a quiet hour.

```plaintext
[mysqld]
server-id                  = 1
log_bin                    = mysql-bin
binlog_format              = ROW
binlog_row_image           = FULL
gtid_mode                  = ON
enforce_gtid_consistency   = ON
binlog_expire_logs_seconds = 604800
```

*Row format binary logs, GTIDs for safe positioning, and seven days of binlog retention.*

- **binlog_format = ROW:** logs the actual changed rows. Statement based logging is not supported for this.
- **gtid_mode = ON:** gives every transaction a global ID, which makes replication restarts much safer.
- **binlog_expire_logs_seconds:** 604800 seconds is seven days. If logs are purged before DMS reads them, the job fails and must restart from a fresh dump.

Next, a dedicated user for DMS with only the privileges it needs. Never hand it the root account.

```bash
sudo mysql -e "CREATE USER 'dms_user'@'%' IDENTIFIED BY 'Use-A-Strong-Secret-1';"
sudo mysql -e "GRANT REPLICATION SLAVE, REPLICATION CLIENT, SELECT, SHOW VIEW, EXECUTE, TRIGGER, RELOAD ON *.* TO 'dms_user'@'%';"
sudo mysql -e "SHOW VARIABLES WHERE Variable_name IN ('log_bin','binlog_format','gtid_mode');"
```

*Create the migration user, grant replication and read privileges, then confirm the binlog settings.*

On the source server the check looks like this:

```plaintext
+---------------+-------+
| Variable_name | Value |
+---------------+-------+
| binlog_format | ROW   |
| gtid_mode     | ON    |
| log_bin       | ON    |
+---------------+-------+
```

> **Note**
> 
> Tables without a primary key migrate, but large ones can make change data capture slow and harder to verify. Find them before the migration with a query on information_schema and add keys where you can.

---

## 4. Creating the Migration Job with gcloud

The console has a friendly wizard, but the CLI shows exactly what is being created. Viraj used the Mumbai region, `asia-south1`, so the database would sit next to the app servers.

```bash
gcloud database-migration connection-profiles create mysql pune-dc-mysql \
  --region=asia-south1 \
  --display-name="Pune DC MySQL" \
  --host=203.0.113.25 \
  --port=3306 \
  --username=dms_user \
  --prompt-for-password
```

*Source connection profile. --prompt-for-password keeps the secret out of shell history.*

The destination profile for Cloud SQL describes the instance DMS will create, such as the MySQL version, machine tier and disk size. Viraj created it in the console wizard and named it `edtech-cloudsql`. With both profiles ready, the job itself is one command.

```bash
gcloud database-migration migration-jobs create pune-to-cloudsql \
  --region=asia-south1 \
  --type=CONTINUOUS \
  --source=pune-dc-mysql \
  --destination=edtech-cloudsql \
  --peer-vpc=projects/edtech-prod/global/networks/prod-vpc

gcloud database-migration migration-jobs verify pune-to-cloudsql --region=asia-south1
gcloud database-migration migration-jobs start pune-to-cloudsql --region=asia-south1
```

*Create a continuous job over VPC peering, run the built in checks, then start it.*

`verify` is the step people skip and regret. It checks that DMS can connect, that the user has the right privileges, that binary logging is set correctly and that the versions are compatible. Fixing a red check before starting saves a failed 420 GB dump halfway through.

---

## 5. How a Continuous Migration Job Runs

Once started, the job moves through clear phases. You can watch them in the console or with `describe`.

![Phases of a continuous migration in two rows. Top row from left to right: verify, which checks access. Full dump, which copies 420 GB. CDC, highlighted in yellow, which replays changes. This leads to the bottom row from left to right: stop writes, so lag hits zero. Promote, highlighted in yellow, which makes Cloud SQL the new primary. Switch app, with the new database host, shown as the final outcome.](../images/gcp-database-migration-service/1796026567081-742375551.png)

*The long work happens while the source is live. Downtime is only the bottom row.*

```bash
gcloud database-migration migration-jobs describe pune-to-cloudsql \
  --region=asia-south1 \
  --format="yaml(state,phase,type,duration)"
```

During the sync stage the output looks like this; your duration will differ:

```plaintext
duration: 26843.112s
phase: CDC
state: RUNNING
type: CONTINUOUS
```

- **FULL_DUMP:** DMS reads every table from the source and loads it into the destination. Viraj's 420 GB took a little over 7 hours, but the app stayed online the whole time.
- **CDC:** change data capture. DMS reads the binlog from the exact point the dump started and replays every insert, update and delete. The destination is a read only replica during this phase.
- **Replication delay:** the console shows how far behind the destination is. In normal traffic Viraj's stayed under 2 seconds.
- **Promote:** you tell DMS the migration is complete. It stops replication and makes Cloud SQL a standalone, writable primary.

---

## 6. DMS Compared With Other Ways to Move Data

| Approach | Downtime | Best for | Watch out for |
|---|---|---|---|
| mysqldump or pg_dump plus import | Hours for large databases | Small databases, dev copies | Writes must stop for the whole dump and import |
| DMS one time job | Whole copy time | Test copies and rehearsals | No sync after the dump finishes |
| DMS continuous job | Minutes at cutover | Production moves to Cloud SQL or AlloyDB | Source needs binlogs or logical decoding set up |
| Self managed native replication | Minutes at cutover | Teams that want full manual control | You build, monitor and fail over everything yourself |
| Datastream | Not a cutover tool | Streaming changes into BigQuery or Cloud Storage | It feeds analytics; it does not promote a database |

For PostgreSQL sources the idea is the same, but CDC uses logical decoding through the `pglogical` extension. The source needs `wal_level = logical`, enough replication slots and WAL senders, and pglogical installed in every database you migrate.

---

## 7. Viraj's Cutover, Step by Step

Viraj rehearsed the full cutover twice on a staging copy before touching production. On the real night, at 1:30 AM when traffic was lowest, the switch went like this.

1. **Check health:** the job shows phase CDC and replication delay under 2 seconds.
2. **Stop writes:** put the app in maintenance mode and run `SET GLOBAL super_read_only = ON;` on the source so nothing new arrives.
3. **Wait for zero lag:** watch the replication delay drop to zero, which took about 40 seconds.
4. **Spot check data:** compare row counts and the latest payment ID on both sides.
5. **Promote:** run `gcloud database-migration migration-jobs promote pune-to-cloudsql --region=asia-south1` and wait for the job state to show COMPLETED.
6. **Switch the app:** update the database host in the app's secret, restart the pods and turn off maintenance mode.
7. **Keep the old source:** leave the Pune server read only for a week as a fallback, then retire it.

Total write downtime was 4 minutes and 10 seconds, well inside the 10 minute rule. Page loads dropped back to about 280 milliseconds because the database now sat in the same region as the app.

> 💡 **What made it work**
> 
> Viraj did not find a faster way to copy 420 GB. The copy still took 7 hours. The difference was moving that slow part to a time when the business was still running, so the only downtime left was the final few seconds of changes.

---

## 8. Common Myths

**✅ Pros**

- Reality: downtime depends on cutover steps, not database size, when you use a continuous job.
- Reality: homogeneous moves into Cloud SQL or AlloyDB carry no separate DMS fee; you pay for the destination.
- Reality: the source keeps serving reads and writes during the full dump and CDC phases.
- Reality: heterogeneous moves still need people to review converted procedures, triggers and data types.

**❌ Cons**

- Myth: a 400 GB database always means hours of downtime.
- Myth: DMS is an expensive add on for every migration.
- Myth: the source must be frozen while DMS copies it.
- Myth: Oracle to PostgreSQL with DMS is fully automatic.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Short binlog retention on the source | Logs are purged before CDC reads them and the job fails | Keep at least several days of binlogs during the migration |
| Skipping the verify step | The dump fails hours in on a missing privilege | Run verify and fix every check before start |
| Using root as the migration user | Over privileged access and an audit problem | Create a dedicated user with only the documented grants |
| Promoting while writes still flow | The last changes never reach Cloud SQL | Stop writes and wait for zero replication delay first |
| No rehearsal | Surprises on the real night with users waiting | Run the full cutover on a staging copy at least once |

---

## 10. Interview Questions on This Topic

Migration questions are common for cloud and platform roles, because almost every company has a database it wants to move.

| Question | What a strong answer includes |
|---|---|
| How do you migrate a large database with little downtime? | Full dump plus continuous CDC, stop writes, zero lag, promote, switch the app |
| What does DMS need from a MySQL source? | Row based binlogs, GTID, enough retention, a user with replication grants |
| Homogeneous vs heterogeneous migration? | Same engine vs different engines; heterogeneous needs schema and code conversion |
| What happens at promote? | Replication stops and the Cloud SQL replica becomes a writable primary |
| How do you reduce risk at cutover? | Rehearsal, verify step, data spot checks, keeping the old source as fallback |

#### A weak answer and a strong one

> I would take a backup of the database and restore it on Cloud SQL, then change the connection string.

> I would use a continuous DMS job. After setting row based binlogs and a dedicated replication user on the source, DMS does a full dump while the app stays live, then keeps Cloud SQL in sync through CDC. At cutover I stop writes, wait for replication delay to reach zero, promote, and point the app at the new host. On our last move that kept write downtime around four minutes for a 420 GB database.

The strong answer explains why downtime stays short and gives a cutover sequence the interviewer can probe.

---

## 11. Try This Today

Rehearse a small continuous migration using a free trial or free tier project. It takes about an hour.

- **Source:** run MySQL 8.0 on a small e2-micro VM, enable the binlog settings from section 3 and create `dms_user`.
- **Data:** load a sample database such as the MySQL sakila sample, which is only a few MB.
- **Job:** create a continuous DMS job into the smallest Cloud SQL tier, run verify and start it.
- **Cutover:** insert a few rows on the source, watch them appear in Cloud SQL, then stop writes and promote.
- **Clean up:** delete the Cloud SQL instance and the VM afterwards so the trial credit is not used up.

---

## 12. Key Takeaways

- DMS copies a database into Cloud SQL or AlloyDB and keeps it in sync with change data capture until you promote.
- A migration job combines a source profile, a destination profile and a connectivity method.
- MySQL sources need row based binlogs, GTIDs, enough retention and a dedicated user; PostgreSQL sources need pglogical and logical decoding.
- Downtime is the cutover only: stop writes, wait for zero lag, promote and switch the app.
- Always run verify, rehearse the cutover and keep the old source as a short term fallback.
- Next up is **VPC**, which explains the private network your Cloud SQL instances, VMs and clusters actually live in.
