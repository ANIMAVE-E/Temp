# Database Migration Service (DMS)

*AWS › Database Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-database-migration-service-dms

Advik was a database engineer who had moved into the DevOps team at a two wheeler loan company in Mumbai. The loan management system ran on Oracle Database 19c on two servers in a colocation data centre: 1.1 TB of data, 260 tables and about 1,400 PL/SQL procedures. In January the CFO forwarded an email with the yearly Oracle licence and support renewal quote, close to ₹2.6 crore, with one line on top: "Can we be on Aurora PostgreSQL before March?"

The hard part was time. EMI collections came in all day and night through UPI autopay, and the business would allow at most 30 minutes of downtime, on a Sunday at 2 AM. Advik's first test, an export with Oracle Data Pump and a conversion script, took 19 hours just to load the test copy. A different plan was needed: one that copied the data while Oracle stayed live, and then kept copying every new change until the switch.

![Map of this topic. A black header node, Database Migration Service, points to six parts in a dashed box. What DMS is: instance, endpoints and task. Full load plus CDC: copy, then stay in sync. Schema conversion: Oracle to PostgreSQL. Advik's Oracle exit: 1.1 TB with a 30 minute window. Mappings and validation: JSON rules and row checks. And interview questions: what they really ask.](../images/aws-database-migration-service-dms/1796033478663-739943843.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What AWS DMS Actually Is

> 💡 **In one line**
> 
> AWS Database Migration Service is a managed service that copies data from a source database to a target database, first in bulk and then by replaying ongoing changes, so the source can stay live until you switch over.

Every DMS migration has three parts.

- **Replication instance:** the server that does the work, running inside your VPC. You pick a class such as `dms.r5.xlarge`. **DMS Serverless** is the alternative, where you set minimum and maximum DMS capacity units and AWS scales the compute.
- **Endpoints:** the connection details for the source and the target: engine, database name, and credentials, ideally from AWS Secrets Manager.
- **Replication task:** what to copy and how: table mappings, settings and the migration type.

| Migration type | What it does | When to use it |
|---|---|---|
| full-load | Copies existing rows once, then stops | Test copies, or when downtime is fine |
| cdc | Only replays changes from a start point | After a native backup restore, or for ongoing sync |
| full-load-and-cdc | Copies existing rows, then replays changes | Live production migrations with a short cutover |

Sources and targets include Oracle, SQL Server, MySQL, MariaDB, PostgreSQL, Db2 and MongoDB, on premises, on EC2 or on RDS. Targets also include Aurora, DynamoDB, S3, Redshift and DocumentDB.

---

## 2. Homogeneous vs Heterogeneous, and Where Schema Conversion Fits

MySQL to RDS for MySQL is a **homogeneous** migration: same engine, same data types. Oracle to Aurora PostgreSQL is **heterogeneous**, and that changes the job. Oracle's `NUMBER`, `VARCHAR2`, packages and PL/SQL have no exact twins in PostgreSQL.

DMS itself moves *data*. It creates basic tables when needed, but not secondary indexes, foreign keys, views or stored procedures. Those come from a schema conversion step first:

- **DMS Schema Conversion:** inside the DMS console. You create an instance profile, data providers for the source and target, and a migration project. It produces an assessment report, converts the schema, and applies it to the target.
- **AWS Schema Conversion Tool:** the older desktop app that does the same job and is still available.

For Advik's database, the assessment report said 91% of the objects would convert automatically. The other 126 procedures used Oracle features like autonomous transactions, and the developers rewrote them by hand over five weeks. That was the real long pole, not the data copy.

---

## 3. How DMS Moves Data While Oracle Stays Live

![DMS architecture for this migration. Top row from left: Oracle 19c on premises with archive logs on, then the DMS replication instance in a private subnet of the VPC, highlighted in yellow, then Aurora PostgreSQL with the schema from DMS Schema Conversion, shown in black. A dotted arrow from the DMS instance points to three supporting pieces: a Site to Site VPN or Direct Connect link, Secrets Manager holding the endpoint passwords, and CloudWatch with CDC latency metrics.](../images/aws-database-migration-service-dms/1796033479753-70507886.png)

*The replication instance pulls from Oracle over a private link and writes into Aurora.*

With `full-load-and-cdc`, DMS first records the current position in Oracle's redo stream. It then copies every table in parallel. While that runs, it reads changes from the redo and archived logs through Oracle LogMiner, holds them, and applies them once each table's full load is done. After that, the target trails the source by seconds. This reading of the change stream is **change data capture**, or CDC.

---

## 4. Preparing the Oracle Source

CDC from Oracle needs ARCHIVELOG mode and supplemental logging, so the logs contain enough detail to rebuild each row change. Advik also kept archived logs for at least 24 hours, so a paused task could catch up. The DMS user was created first with a password stored in Secrets Manager; the grants below are the core ones, and the DMS documentation lists the full set.

```bash
#!/usr/bin/env bash
set -euo pipefail

sqlplus -s / as sysdba <<'SQL'
SELECT log_mode, supplemental_log_data_min FROM v$database;
ALTER DATABASE ADD SUPPLEMENTAL LOG DATA;
ALTER DATABASE ADD SUPPLEMENTAL LOG DATA (PRIMARY KEY) COLUMNS;
GRANT CREATE SESSION, SELECT ANY TABLE, SELECT ANY TRANSACTION TO dms_user;
GRANT LOGMINING TO dms_user;
GRANT EXECUTE ON DBMS_LOGMNR TO dms_user;
GRANT SELECT ON V_$LOGMNR_LOGS TO dms_user;
GRANT SELECT ON V_$ARCHIVED_LOG TO dms_user;
EXIT
SQL
```

*Run on the Oracle server as the oracle OS user.*

On Advik's Oracle 19c server the output looked like this. The first line shows archiving was already on but supplemental logging was not.

```plaintext
LOG_MODE     SUPPLEME
------------ --------
ARCHIVELOG   NO


Database altered.


Database altered.


Grant succeeded.


Grant succeeded.


Grant succeeded.


Grant succeeded.


Grant succeeded.
```

---

## 5. Creating the Replication Instance and Endpoints

Advik created everything with the AWS CLI so it could be repeated for the test run and the real run.

```bash
#!/usr/bin/env bash
set -euo pipefail

aws dms create-replication-instance \
  --replication-instance-identifier lms-migration \
  --replication-instance-class dms.r5.xlarge \
  --allocated-storage 200 \
  --replication-subnet-group-identifier dms-private \
  --vpc-security-group-ids sg-0a1b2c3d4e5f60718 \
  --no-publicly-accessible \
  --multi-az

aws dms create-endpoint \
  --endpoint-identifier lms-oracle-source \
  --endpoint-type source \
  --engine-name oracle \
  --database-name LMSPROD \
  --oracle-settings "SecretsManagerAccessRoleArn=arn:aws:iam::123456789012:role/dms-secrets-access,SecretsManagerSecretId=lms/oracle/dms"

aws dms create-endpoint \
  --endpoint-identifier lms-aurora-target \
  --endpoint-type target \
  --engine-name aurora-postgresql \
  --database-name lms \
  --postgre-sql-settings file://aurora-target-settings.json
```

*The instance has 200 GB of storage for cached changes and logs, no public IP, and a standby in a second Availability Zone.*

```json
{
  "SecretsManagerAccessRoleArn": "arn:aws:iam::123456789012:role/dms-secrets-access",
  "SecretsManagerSecretId": "lms/aurora/dms",
  "AfterConnectScript": "SET session_replication_role = 'replica'"
}
```

*aurora-target-settings.json: the after connect script stops foreign keys and triggers firing while DMS writes rows.*

Before creating a task, run `aws dms test-connection` for each endpoint. Most first failures are a security group or an on premises firewall blocking Oracle's listener port, 1521 by default.

---

## 6. Table Mappings, Task Settings and Monitoring

Table mappings are JSON rules that choose tables and reshape names. Oracle stores names in upper case and PostgreSQL expects lower case, so Advik added lowercase rules and skipped old audit archives.

```json
{
  "rules": [
    {
      "rule-type": "selection",
      "rule-id": "1",
      "rule-name": "include-lms",
      "object-locator": { "schema-name": "LMS", "table-name": "%" },
      "rule-action": "include"
    },
    {
      "rule-type": "selection",
      "rule-id": "2",
      "rule-name": "skip-audit-archive",
      "object-locator": { "schema-name": "LMS", "table-name": "AUDIT_ARCHIVE_%" },
      "rule-action": "exclude"
    },
    {
      "rule-type": "transformation",
      "rule-id": "3",
      "rule-name": "lowercase-schema",
      "rule-target": "schema",
      "object-locator": { "schema-name": "%" },
      "rule-action": "convert-lowercase"
    },
    {
      "rule-type": "transformation",
      "rule-id": "4",
      "rule-name": "lowercase-tables",
      "rule-target": "table",
      "object-locator": { "schema-name": "%", "table-name": "%" },
      "rule-action": "convert-lowercase"
    },
    {
      "rule-type": "transformation",
      "rule-id": "5",
      "rule-name": "lowercase-columns",
      "rule-target": "column",
      "object-locator": { "schema-name": "%", "table-name": "%", "column-name": "%" },
      "rule-action": "convert-lowercase"
    }
  ]
}
```

*table-mappings.json*

```json
{
  "TargetMetadata": {
    "SupportLobs": true,
    "FullLobMode": false,
    "LimitedSizeLobMode": true,
    "LobMaxSize": 64
  },
  "FullLoadSettings": {
    "TargetTablePrepMode": "DO_NOTHING",
    "MaxFullLoadSubTasks": 16
  },
  "ValidationSettings": {
    "EnableValidation": true,
    "ThreadCount": 8
  },
  "Logging": {
    "EnableLogging": true
  }
}
```

*task-settings.json: DO_NOTHING keeps the converted schema, 16 tables load in parallel, and validation compares rows.*

- **LobMaxSize 64:** limited LOB mode copies CLOB and BLOB values up to 64 KB fast. Anything longer is *truncated*, so Advik first checked the largest LOB with `MAX(DBMS_LOB.GETLENGTH(...))`.
- **EnableValidation:** DMS compares source and target rows and reports mismatches per table.

```bash
#!/usr/bin/env bash
set -euo pipefail

aws dms create-replication-task \
  --replication-task-identifier lms-full-load-cdc \
  --source-endpoint-arn "$SRC_ARN" \
  --target-endpoint-arn "$TGT_ARN" \
  --replication-instance-arn "$RI_ARN" \
  --migration-type full-load-and-cdc \
  --table-mappings file://table-mappings.json \
  --replication-task-settings file://task-settings.json

aws dms start-replication-task \
  --replication-task-arn "$TASK_ARN" \
  --start-replication-task-type start-replication
```

#### Watching the task

While the task runs, table statistics show progress and validation for every table.

```bash
aws dms describe-table-statistics --replication-task-arn "$TASK_ARN" --query 'TableStatistics[].[TableName,FullLoadRows,Inserts,Updates,ValidationState]' --output table
```

On the Saturday before cutover, a trimmed output looked like this. Your tables and numbers will differ.

```plaintext
----------------------------------------------------------------------
|                       DescribeTableStatistics                      |
+-----------------+------------+---------+----------+----------------+
|  LOAN_ACCOUNTS  |  18422109  |  6412   |  52310   |  Validated     |
|  EMI_SCHEDULE   |  412880301 |  38114  |  210992  |  Validated     |
|  PAYMENTS       |  96550214  |  44107  |  1206    |  Validated     |
|  CUSTOMERS      |  9120455   |  3018   |  11873   |  Validated     |
+-----------------+------------+---------+----------+----------------+
```

In CloudWatch, the `CDCLatencySource` and `CDCLatencyTarget` metrics show how many seconds the target trails the source. Advik put an alarm on `CDCLatencyTarget` above 60 seconds, so a stuck task would page someone instead of silently drifting.

> **Note**
> 
> If a table shows Mismatched records, check the validation failures table DMS writes on the target, `awsdms_validation_failures_v1`. Advik found three tables where an Oracle DATE was mapped to the wrong type during conversion.

---

## 7. Advik's Sunday Cutover, Done Properly

![The cutover sequence. Top row from left: full load done with all tables copied. CDC latency low, under 5 seconds, highlighted in yellow. Validation clean with no mismatched rows. Second row: stop app writes and let the last changes drain, highlighted in yellow. Then switch the app to Aurora, with sequences reset first, shown in black.](../images/aws-database-migration-service-dms/1796033480723-589935567.png)

*Cutover only starts when the target is caught up and validated.*

1. **Friday 8 PM:** start the task. The 1.1 TB full load finished in 14 hours, with CDC applying changes after each table.
2. **Saturday:** all tables Validated, CDC latency under 5 seconds, a full test pass of the app against a copy of Aurora.
3. **Sunday 2:00 AM:** pause UPI collection jobs and put the app in maintenance mode.
4. **2:04 AM:** the last changes drain and CDC latency hits zero. Stop the task.
5. **2:08 AM:** reset every PostgreSQL sequence to above the highest migrated ID, because DMS copies rows but not Oracle sequence positions.
6. **2:22 AM:** switch the app's connection string to the Aurora writer endpoint, run smoke tests, and reopen. Oracle stays read only for two weeks as the rollback plan.

Total downtime was 22 minutes, inside the 30 minute window. On Monday the EMI collections ran without a single failed autopay, and the Oracle renewal was never signed.

> 💡 **What changed**
> 
> Advik stopped thinking of the migration as one big copy. DMS made it a live sync, so the only work left for the downtime window was draining the last few seconds and switching a connection string.

---

## 8. Common Myths

**✅ Pros**

- Reality: DMS moves data; schema, indexes and procedures need DMS Schema Conversion or SCT and people.
- Reality: with CDC the source stays live, and downtime is only the final cutover.
- Reality: validation must be turned on and its results checked before you switch.
- Reality: small test runs first catch most problems, like LOB truncation and type mapping.

**❌ Cons**

- Myth: DMS converts your whole Oracle database, procedures and all.
- Myth: migrating a large database always means a long outage.
- Myth: if the task says complete, the data must match.
- Myth: you can go straight to production with the first task you create.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No supplemental logging on Oracle | CDC fails or updates arrive incomplete | Add database level and primary key supplemental logging |
| Limited LOB mode with a small LobMaxSize | Long CLOBs are silently truncated | Measure the largest LOB first and size LobMaxSize to fit |
| Foreign keys and triggers active during load | Load errors and duplicate trigger side effects | Use session_replication_role replica, enable them after |
| Forgetting sequences at cutover | Duplicate key errors on the first new insert | Reset sequences above the max ID before going live |
| Tables without primary keys | Slow CDC and no validation for those tables | Add primary keys or unique indexes before migrating |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does DMS keep downtime low? | Full load plus CDC from the source logs, then a short cutover |
| What does DMS not migrate? | Secondary indexes, foreign keys, procedures, sequences' positions |
| Homogeneous vs heterogeneous? | Same engine vs different engines needing schema conversion |
| How do you know the data is right? | DMS validation, table statistics, row counts and app tests |
| What do you monitor during CDC? | CDCLatencySource and CDCLatencyTarget with alarms |

#### A weak answer and a strong one

> DMS is an AWS service that migrates databases to the cloud. You create a task and it copies the data.

> DMS runs a replication instance with source and target endpoints and a task. For a live Oracle to Aurora PostgreSQL move I would convert the schema with DMS Schema Conversion, enable supplemental logging, run full load and CDC with validation on, and watch CDC latency. At cutover I stop writes, let CDC drain, reset sequences and switch the connection string, keeping the source as rollback. In my last migration that took 22 minutes of downtime for 1.1 TB.

---

## 11. Try This Today

A small lab in about two hours. Small DMS and RDS instances are covered by the AWS Free Tier or credits on many accounts; check yours, and delete everything when done.

- **Create a source:** a db.t4g.micro RDS for MySQL instance with `binlog_format` set to ROW in a parameter group, and load a sample table.
- **Create a target:** a db.t4g.micro RDS for PostgreSQL instance in the same VPC.
- **Run DMS:** a dms.t3.micro replication instance, two endpoints, and a `full-load-and-cdc` task with validation on.
- **Watch CDC:** insert and update rows on MySQL, then query PostgreSQL and run `describe-table-statistics` to see them arrive.

---

## 12. Key Takeaways

- DMS uses a replication instance, source and target endpoints, and a task; DMS Serverless can size compute for you.
- full-load-and-cdc copies existing rows and then replays changes, so downtime is only the cutover.
- Heterogeneous moves need DMS Schema Conversion or SCT first; DMS itself moves data.
- Turn on validation, watch CDC latency, check LOB sizes and reset sequences before going live.
- Next up is **VPC**, which explains the private network your databases, DMS instances and servers live in.
