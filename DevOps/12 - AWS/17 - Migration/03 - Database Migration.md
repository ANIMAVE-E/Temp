# Database Migration

*AWS › Migration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-database-migration

Riya ran the platform team at an edtech company in Hyderabad. The main product was an exam practice app with about 1.2 lakh daily users, and all of it sat on one self managed MySQL server in a data centre, with one replica that nobody fully trusted. The database was 640 GB. Backups took 3 hours, and twice that year a disk warning had kept Riya awake all night.

The plan was to move to Amazon RDS for MySQL with Multi AZ. The first idea was the obvious one: take a `mysqldump`, copy it, restore it. A trial run on a test server showed the restore alone took 9 hours. Board exams were six weeks away, students practised until 1 AM, and the product head said no downtime could be longer than 15 minutes. Riya needed a way to copy 640 GB while the database kept taking writes.

![Map of this topic. A black header node, Database Migration, points to six parts in a dashed box. How DMS works: full load plus CDC. Validate and cut over: minutes, not hours. Prepare source and target: binlogs, users, schema. Riya's exam season: 640 GB with live writes. Tasks and mappings: JSON that drives DMS. And interview questions: what they really ask.](../images/aws-database-migration/1796023959312-334453222.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Database Migration Means on AWS

> 💡 **In one line**
> 
> Database migration is moving the data, and usually the schema, from one database to another, and on AWS the main tool is AWS Database Migration Service, which copies existing rows and then keeps replaying new changes so the target stays in sync until you switch.

In the previous topic, AWS Application Migration Service moved whole servers. That works for a database too, but then you still manage MySQL yourself on EC2. Moving into a managed service like **Amazon RDS** or **Amazon Aurora** needs a tool that understands databases.

- **Homogeneous migration:** same engine on both sides, such as MySQL to RDS for MySQL or PostgreSQL to Aurora PostgreSQL. Tables and data types map one to one.
- **Heterogeneous migration:** different engines, such as Oracle to PostgreSQL. The schema, stored procedures and data types must be converted first, using **DMS Schema Conversion** in the console or the desktop **AWS Schema Conversion Tool**.

Riya's case was homogeneous. The hard part was not converting anything. It was the size and the live writes.

---

## 2. How AWS DMS Works

DMS has three building blocks, and every migration uses all three.

![How DMS works. Top row from left: the source MySQL with the binlog turned on, then the DMS replication instance that runs the task, highlighted in yellow, then Amazon RDS for MySQL with the schema made first, shown in black. Below the replication instance, the task runs in two phases: full load, which copies existing rows, and CDC, highlighted in yellow, which replays binlog changes.](../images/aws-database-migration/1796023963264-791481533.png)

*The replication instance reads from the source and writes to the target, first in bulk and then change by change.*

- **Replication instance:** a managed EC2 instance in your VPC that does the actual work. You pick its class, such as `dms.r5.large`. DMS Serverless can size this for you instead.
- **Endpoints:** connection details for the source and the target: engine, host, port and credentials, ideally read from Secrets Manager.
- **Replication task:** what to copy and how. The migration type is `full-load`, `cdc` or `full-load-and-cdc`.

With `full-load-and-cdc`, DMS notes the current binlog position, copies every existing row, then reads the MySQL binary log from that position and applies each insert, update and delete to the target. This is **change data capture**, or CDC. Users keep working on the source the whole time.

---

## 3. Preparing the Source and the Target

#### Check the binary log

CDC from MySQL needs row based binary logging, and the binlogs must be kept long enough for DMS to read them.

```bash
mysql -h 10.40.2.15 -u admin -p -e "SHOW VARIABLES WHERE Variable_name IN ('log_bin','binlog_format','binlog_row_image','binlog_expire_logs_seconds');"
```

On Riya's MySQL 8 server the output looked like this. MySQL 8 has these defaults, but older or hand tuned servers often do not.

```plaintext
+----------------------------+---------+
| Variable_name              | Value   |
+----------------------------+---------+
| binlog_expire_logs_seconds | 2592000 |
| binlog_format              | ROW     |
| binlog_row_image           | FULL    |
| log_bin                    | ON      |
+----------------------------+---------+
```

#### A user for DMS

```bash
mysql -h 10.40.2.15 -u admin -p -e "CREATE USER 'dms_user'@'10.50.%' IDENTIFIED BY 'use-a-secret-here'; GRANT REPLICATION CLIENT, REPLICATION SLAVE ON *.* TO 'dms_user'@'10.50.%'; GRANT SELECT ON edu.* TO 'dms_user'@'10.50.%';"
```

*REPLICATION CLIENT and REPLICATION SLAVE let DMS read the binlog. SELECT on the schema lets it run the full load. 10.50.% is the DMS subnet range.*

#### Create the schema on the target yourself

DMS creates only basic tables with primary keys. It does not bring secondary indexes, foreign keys, stored procedures or triggers. So Riya created the schema on RDS first and told the task to leave existing tables alone.

```bash
mysqldump -h 10.40.2.15 -u admin -p --no-data --routines --events --skip-triggers --set-gtid-purged=OFF edu > edu-schema.sql
mysql -h edu-prod.c9x2abcd1234.ap-south-1.rds.amazonaws.com -u admin -p -e "CREATE DATABASE edu"
mysql -h edu-prod.c9x2abcd1234.ap-south-1.rds.amazonaws.com -u admin -p edu < edu-schema.sql
```

*Triggers are skipped on purpose. If they existed on the target during CDC, they would fire a second time for rows DMS has already copied.*

> **Note**
> 
> Turn off foreign key checks on the target connection during the load, for example by setting the target endpoint's after connect script to SET FOREIGN_KEY_CHECKS=0. DMS loads tables in parallel, so a child table can arrive before its parent.

---

## 4. Endpoints, Table Mappings and Task Settings

A DMS task is driven by two JSON documents. The table mappings say which tables to include or exclude.

```json
{
  "rules": [
    {
      "rule-type": "selection",
      "rule-id": "1",
      "rule-name": "include-edu",
      "object-locator": { "schema-name": "edu", "table-name": "%" },
      "rule-action": "include"
    },
    {
      "rule-type": "selection",
      "rule-id": "2",
      "rule-name": "skip-sessions",
      "object-locator": { "schema-name": "edu", "table-name": "session_tokens" },
      "rule-action": "exclude"
    }
  ]
}
```

*table-mappings.json: copy every table in edu except session_tokens, which the app rebuilds anyway.*

The task settings control how the copy behaves.

```json
{
  "TargetMetadata": {
    "SupportLobs": true,
    "LimitedSizeLobMode": true,
    "LobMaxSize": 64
  },
  "FullLoadSettings": {
    "TargetTablePrepMode": "DO_NOTHING",
    "MaxFullLoadSubTasks": 8
  },
  "ValidationSettings": {
    "EnableValidation": true,
    "ThreadCount": 5
  },
  "Logging": {
    "EnableLogging": true
  }
}
```

*task-settings.json: keep the tables you created, load 8 tables in parallel, copy LOBs up to 64 KB and validate every row.*

- **TargetTablePrepMode DO_NOTHING:** use the schema you created. DROP_AND_CREATE would throw away your indexes.
- **LimitedSizeLobMode:** much faster than full LOB mode, but any TEXT or BLOB value bigger than LobMaxSize (in KB) is cut off. Check your largest values first.
- **EnableValidation:** DMS compares source and target rows and reports mismatches per table.

```bash
aws dms create-replication-task \
  --replication-task-identifier edu-full-cdc \
  --source-endpoint-arn "$SRC_ARN" \
  --target-endpoint-arn "$TGT_ARN" \
  --replication-instance-arn "$RI_ARN" \
  --migration-type full-load-and-cdc \
  --table-mappings file://table-mappings.json \
  --replication-task-settings file://task-settings.json
```

*Before this, run aws dms test-connection for both endpoints so network or password problems show up early.*

---

## 5. Running, Watching and Validating

```bash
aws dms start-replication-task \
  --replication-task-arn "$TASK_ARN" \
  --start-replication-task-type start-replication

aws dms describe-table-statistics \
  --replication-task-arn "$TASK_ARN" \
  --query 'TableStatistics[].[TableName,FullLoadRows,Inserts,Updates,ValidationState]' \
  --output text
```

Two days later, with CDC running, Riya's table statistics looked like this (trimmed).

```plaintext
attempts	41820311	182214	9310	Validated
questions	2210450	1204	388	Validated
students	1203877	2291	15022	Validated
results	9822140	40118	0	Pending records
```

FullLoadRows is what the bulk copy moved. Inserts and Updates are changes replayed by CDC since then. *Pending records* just means validation has not finished checking the newest rows. In CloudWatch, watch the task metrics `CDCLatencySource` and `CDCLatencyTarget`. When both stay at a few seconds, the target is effectively live.

![Cutover flow in two rows. Top row: full load done with all tables copied, then CDC catches up with latency near zero, highlighted in yellow, then stop app writes with the maintenance page on. Bottom row: the last changes drain and validation is clean, highlighted in yellow, then switch the app to the new endpoint and create the triggers, shown in black.](../images/aws-database-migration/1796023965936-951844504.png)

*The cutover only starts once CDC has caught up, so the write freeze lasts minutes.*

> 💡 **Why this beats dump and restore**
> 
> With mysqldump, the data is frozen at the moment the dump starts, so the app must stay stopped until the restore ends. With full load plus CDC, the slow part runs while users keep working, and the freeze only has to cover the last few seconds of changes.

---

## 6. Choosing the Right Tool

| Option | Good for | Watch out for |
|---|---|---|
| DMS full load plus CDC | Large live databases, same or different engines | Schema objects and LOB limits need care |
| DMS homogeneous data migrations | Same engine moves such as MySQL or PostgreSQL, using native tools under the hood | Only same engine moves |
| Native dump and restore | Small databases or a long allowed downtime | Downtime equals dump plus restore time |
| Native replication | MySQL binlog or PostgreSQL logical replication into RDS | You manage the setup and monitoring |
| DMS Schema Conversion or SCT | Converting schema and code between engines | Some procedures need manual rewriting |

---

## 7. Riya's Cutover, Done Properly

1. **Prepare:** checked binlog settings, created dms_user, and loaded the schema on RDS without triggers.
2. **Load:** started the full-load-and-cdc task on a Sunday. The 640 GB full load took about 7 hours while students kept practising.
3. **Watch:** for four days, CDC latency stayed under 3 seconds and validation showed every table as Validated.
4. **Rehearse:** pointed a staging copy of the app at RDS and ran the test suite against it.
5. **Freeze:** at 2 AM turned on the maintenance page, waited for CDC latency to hit zero and validation to finish.
6. **Switch:** created the triggers on RDS, updated the database host in Secrets Manager, restarted the app and stopped the task.

The maintenance page was up for 8 minutes. The next morning a few thousand students logged in and nobody noticed anything, which was the whole point. Riya kept the old server read only for a week as a fallback, then shut it down.

---

## 8. Common Myths

**✅ Pros**

- Reality: with CDC, downtime is the final switch, not the size of the data.
- Reality: DMS copies data; indexes, triggers and procedures are your job.
- Reality: validation and row counts are how you prove the copy is right.
- Reality: different engines need schema conversion before any data moves.

**❌ Cons**

- Myth: a 640 GB database needs a full day of downtime to move.
- Myth: DMS recreates the whole database exactly, including every index.
- Myth: if the task shows no errors, the data must be correct.
- Myth: Oracle to PostgreSQL is just a bigger DMS task.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Binlog in STATEMENT or MIXED format | CDC fails or misses changes | Use binlog_format ROW and binlog_row_image FULL |
| Short binlog retention | Binlogs vanish before DMS reads them and the task fails | Keep binlogs for at least a day, longer for big loads |
| Letting DMS create the tables | No secondary indexes, so the app is slow after cutover | Create the schema first and use DO_NOTHING |
| Triggers active during CDC | Rows are changed twice on the target | Create triggers only at cutover |
| Forgetting PostgreSQL sequences | Inserts fail with duplicate keys after cutover | Reset sequences with setval before going live |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you migrate a large live database with little downtime? | DMS full-load-and-cdc, CDC latency, short freeze, validation |
| Homogeneous vs heterogeneous migration? | Same engine vs different, schema conversion with DMS Schema Conversion or SCT |
| What does DMS not migrate? | Secondary indexes, triggers, procedures, sequences; you create them |
| What does a MySQL source need for CDC? | Binlog on, ROW format, FULL row image, enough retention, replication grants |
| How do you prove the data is correct? | DMS validation, row counts, app tests against the target |

#### A weak answer and a strong one

> I would use AWS DMS to copy the database to RDS and then change the connection string.

> I would create the schema on RDS first, then run a DMS full-load-and-cdc task so users keep writing during the bulk copy. On MySQL that means ROW binlogs with enough retention. I watch CDC latency and DMS validation, and only when latency is near zero do I freeze writes, let the last changes drain, add triggers and switch the app. Our 640 GB move had 8 minutes of downtime.

---

## 11. Try This Today

Practise the full flow with tiny databases in about an hour. Use free tier eligible sizes where your account has them, and delete everything at the end.

- **Source:** launch a small RDS for MySQL instance with automated backups on (that turns on the binlog), set binlog_format to ROW in a parameter group, run `CALL mysql.rds_set_configuration('binlog retention hours', 24);` and load a sample schema.
- **Target:** launch a second small RDS for MySQL instance and create the schema there with mysqldump --no-data.
- **DMS:** create a `dms.t3.micro` replication instance, two endpoints and a full-load-and-cdc task with the JSON files above.
- **Prove CDC:** insert a few rows on the source and watch them appear on the target and in describe-table-statistics.
- **Clean up:** delete the task, endpoints, replication instance and both databases.

---

## 12. Key Takeaways

- AWS DMS copies existing rows with a full load, then keeps the target in sync with change data capture.
- Homogeneous moves keep the engine; heterogeneous moves need schema conversion first.
- Create the schema, indexes and later the triggers yourself; DMS only builds basic tables.
- MySQL CDC needs ROW binlogs, a FULL row image, enough retention and replication grants.
- Cut over only when CDC latency is near zero and validation is clean, so downtime is minutes.
- Next up is **Storage Migration**, which covers moving terabytes of files into S3, EFS and FSx with DataSync and other transfer options.
