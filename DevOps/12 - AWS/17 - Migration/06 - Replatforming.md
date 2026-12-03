# Replatforming

*AWS › Migration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-replatforming

Advik was one of two DevOps engineers at a logistics startup in Pune that runs a delivery booking platform for about 1,800 small businesses. Three months earlier the team had lifted and shifted everything from a colocation rack into AWS Mumbai. The order service, a Spring Boot app, ran on EC2. So did its MySQL database, a Redis node for sessions and an NFS server holding 140 GB of uploaded delivery proofs. The move worked, and everyone celebrated.

Then the quiet costs started showing up. Advik spent about 6 hours every month patching MySQL and the operating systems under it. A nightly `mysqldump` cron job had been failing for 11 days because the backup disk was full, and nobody noticed until a support engineer asked for a restore. One Tuesday the Redis instance rebooted for host maintenance and 4,200 logged in users were thrown out at once. The CTO asked a direct question: "We are on AWS now. Why are we still babysitting databases?"

Advik did not want to rewrite the app. The team had two big feature launches coming. What Advik wanted was to keep the same code and hand the boring, risky plumbing to AWS. That approach has a name: **replatforming**.

![Map of this topic. A black header node, Replatforming, points to six parts in a dashed box. What changes and what stays: swap the plumbing only. The cutover: DMS sync, then switch. Common swaps: RDS, ElastiCache and EFS. Advik's three swaps: done in three weeks. Building the targets: CLI, config and mounts. And interview questions: what they really ask.](../images/aws-replatforming/1796034051703-257452052.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Replatforming Actually Is

> 💡 **In one line**
> 
> Replatforming is moving an application to the cloud, or improving one already there, by swapping a few self managed pieces for managed AWS services, such as MySQL on EC2 for Amazon RDS, while the application's code and architecture stay mostly the same.

People often call it **lift, tinker and shift**. You lift the app, tinker with the parts around it, and shift it. In the 6 Rs from earlier in this module, it sits between rehost (no changes) and refactor (a real redesign).

The test is simple. If the app still talks to a MySQL database through the same JDBC driver, and the only thing that changed is the hostname in a config file, you replatformed. If you split the app into services or rewrote how it stores data, you refactored. Replatforming changes *where the plumbing runs*, not *how the app is built*.

Teams do it at two moments. Some replatform during the migration itself, moving the database straight into RDS on day one. Others, like Advik's team, rehost first to meet a deadline and replatform a few weeks later, one component at a time.

Here is how the three middle Rs compare.

|  | Rehost | Replatform | Refactor |
|---|---|---|---|
| What changes | Nothing, same servers on EC2 | A few components become managed services | The architecture itself |
| Typical time per app | Days | Weeks | Months |
| Code changes | None | Config and small fixes | Large |
| Typical AWS tools | Application Migration Service | RDS, ElastiCache, EFS, DMS, Elastic Beanstalk | Lambda, ECS, EKS, SQS, DynamoDB |
| Ops work after | Same as before | Much lower | Lowest, if done well |
| Best for | Hard deadlines | Apps that work but cost ops time | Apps that must scale or ship faster |

---

## 2. Common Swaps and What Each One Buys You

Almost every replatform project draws from the same short list. Each swap trades a small amount of change for a large drop in operational work.

| Self managed today | Managed target on AWS | Code change needed | What AWS now handles |
|---|---|---|---|
| MySQL, PostgreSQL, SQL Server on EC2 | Amazon RDS or Aurora | New endpoint in config | Patching, backups, Multi AZ failover |
| Redis on EC2 | Amazon ElastiCache (Valkey or Redis OSS) | New endpoint, enable TLS | Replicas, failover, engine upgrades |
| NFS server for shared files | Amazon EFS | None, just a new mount | Capacity, durability across AZs |
| RabbitMQ or ActiveMQ on EC2 | Amazon MQ | New broker URL | Broker patching, standby broker |
| Tomcat or a Java JAR on EC2 | AWS Elastic Beanstalk or ECS on Fargate | Packaging, not logic | Servers, scaling, platform updates |
| Cron jobs on one server | EventBridge Scheduler with ECS tasks | Wrap the job as a container | No single server to keep alive |

---

## 3. How the Swap Looks Before and After

Advik drew the plan on one page. The app box does not change. Only the three boxes it depends on move to managed services.

![Before and after of Advik's replatform. At the top, in black, is the order app on EC2, with the same JAR and new endpoints. Below it is a grey row of what the app used before: MySQL on EC2, patched by hand. Redis on EC2, one node with no failover. NFS on EC2, one disk to lose. An arrow labelled replatform each one leads down to the yellow row of managed replacements, in the same order: Amazon RDS with Multi AZ and automatic backups, ElastiCache with a primary plus a replica, and Amazon EFS, spread across AZs and growing by itself.](../images/aws-replatforming/1796034053028-817503733.png)

*The app keeps its code. Three grey boxes that needed babysitting become yellow managed services.*

> **Note**
> 
> Replatforming is a good moment to fix sizing. On EC2 the MySQL box was an r6i.2xlarge picked by guesswork. RDS Performance Insights showed the real peak was under 30% CPU, so the RDS instance was one size smaller.

---

## 4. Building the RDS Target

First, Advik checked the source database. AWS DMS needs the binary log turned on with row based logging to stream ongoing changes. This output is from the old MySQL 8.4 server on EC2.

```bash
mysql -u root -p -e "SELECT VERSION(); SHOW VARIABLES WHERE Variable_name IN ('log_bin','binlog_format','binlog_row_image');"
```

*Confirm the version and the binlog settings that change data capture depends on.*

```plaintext
+-----------+
| VERSION() |
+-----------+
| 8.4.6     |
+-----------+
+------------------+-------+
| Variable_name    | Value |
+------------------+-------+
| binlog_format    | ROW   |
| binlog_row_image | FULL  |
| log_bin          | ON    |
+------------------+-------+
```

Then the RDS instance itself. The flags matter more than the command.

```bash
aws rds create-db-instance \
  --db-instance-identifier orders-prod \
  --engine mysql \
  --engine-version 8.4 \
  --db-instance-class db.r7g.xlarge \
  --allocated-storage 300 \
  --storage-type gp3 \
  --multi-az \
  --master-username admin \
  --manage-master-user-password \
  --db-subnet-group-name orders-private \
  --vpc-security-group-ids sg-0c4d5e6f7a8b9c0d1 \
  --backup-retention-period 14 \
  --storage-encrypted \
  --no-publicly-accessible \
  --deletion-protection
```

*Create a Multi AZ MySQL instance in private subnets with automated backups.*

- **--multi-az:** keeps a synchronous standby in a second Availability Zone. If the primary fails, RDS flips the DNS name to the standby, usually within a minute or two.
- **--manage-master-user-password:** RDS generates the admin password and stores it in AWS Secrets Manager. Nobody types a password into a terminal.
- **--backup-retention-period 14:** daily snapshots plus transaction logs, so you can restore to any second in the last 14 days. This replaced the broken cron job.
- **--no-publicly-accessible and --deletion-protection:** no public IP, and nobody can delete the database without first turning protection off.

```bash
aws rds describe-db-instances --db-instance-identifier orders-prod \
  --query "DBInstances[0].[DBInstanceStatus,Endpoint.Address,MultiAZ]" --output text
```

```plaintext
available	orders-prod.c9akciq32xyz.ap-south-1.rds.amazonaws.com	True
```

*After about 15 minutes the instance is available. Your endpoint will differ.*

---

## 5. Moving the Data With AWS DMS

A plain `mysqldump` and restore of Advik's 220 GB database would have meant hours of downtime. AWS Database Migration Service (DMS) avoids that. It copies everything once, then keeps the target in sync by reading the binlog until you are ready to switch.

![Cutover flow in two rows. Top row: the source MySQL with binlog on and row format, then the DMS full load which copies all tables, then DMS CDC, highlighted in yellow, which streams every new change. Bottom row: freeze writes and wait for lag to reach zero, highlighted in yellow, then point the app at RDS with new config and a restart, then the final black box, live on RDS, with the old MySQL kept read only.](../images/aws-replatforming/1796034054451-544330252.png)

*Downtime is only the bottom row. The long copy happens while users keep working.*

DMS copies tables and primary keys, but it does not create secondary indexes, foreign keys, stored procedures or users in the way you would want. So Advik created the schema on RDS first, then let DMS fill it.

```bash
mysqldump -u root -p --no-data --routines --databases orders > orders-schema.sql
mysql -h orders-prod.c9akciq32xyz.ap-south-1.rds.amazonaws.com -u admin -p < orders-schema.sql
```

*Copy the schema only, with no rows, into RDS.*

The table mapping tells DMS what to copy. This one takes every table in the `orders` schema.

```json
{
  "rules": [
    {
      "rule-type": "selection",
      "rule-id": "1",
      "rule-name": "include-orders-schema",
      "object-locator": {
        "schema-name": "orders",
        "table-name": "%"
      },
      "rule-action": "include"
    }
  ]
}
```

*`mappings.json`*

```bash
aws dms create-replication-task \
  --replication-task-identifier orders-to-rds \
  --source-endpoint-arn arn:aws:dms:ap-south-1:111122223333:endpoint:SRCORDERSMYSQL \
  --target-endpoint-arn arn:aws:dms:ap-south-1:111122223333:endpoint:TGTORDERSRDS \
  --replication-instance-arn arn:aws:dms:ap-south-1:111122223333:rep:ORDERSREPL01 \
  --migration-type full-load-and-cdc \
  --table-mappings file://mappings.json

aws dms describe-replication-tasks \
  --filters Name=replication-task-id,Values=orders-to-rds \
  --query "ReplicationTasks[0].{Status:Status,Progress:ReplicationTaskStats.FullLoadProgressPercent,Tables:ReplicationTaskStats.TablesLoaded}" \
  --output table
```

*`full-load-and-cdc` is the key flag: copy everything, then keep streaming changes.*

```plaintext
-----------------------------------
|    DescribeReplicationTasks     |
+-----------+-----------+---------+
| Progress  |  Status   | Tables  |
+-----------+-----------+---------+
|  100      |  running  |  38     |
+-----------+-----------+---------+
```

*Full load finished for all 38 tables. The task stays running because CDC keeps the target in sync.*

---

## 6. The Only Code Change: Configuration

Here is the part that makes replatforming cheap. The Java code did not change at all. Advik changed the Spring Boot config, which the team already kept outside the JAR.

```yaml
spring:
  datasource:
    url: jdbc:mysql://orders-prod.c9akciq32xyz.ap-south-1.rds.amazonaws.com:3306/orders?sslMode=REQUIRED
    username: ${DB_USER}
    password: ${DB_PASSWORD}
  data:
    redis:
      host: master.orders-cache.x1y2z3.aps1.cache.amazonaws.com
      port: 6379
      ssl:
        enabled: true
```

*`application.yml` after the swap. The credentials come from Secrets Manager through environment variables.*

The ElastiCache replication group was created with in transit encryption, so the app has to speak TLS. That one line, `ssl.enabled: true`, is the most common thing teams forget. Without it the app hangs on connect and the error looks like a network problem.

For the shared files, the app kept reading and writing the same folder. Only what sits behind that folder changed, from an NFS export to Amazon EFS, mounted with the EFS mount helper on Amazon Linux 2023.

```bash
sudo dnf install -y amazon-efs-utils
sudo mount -t efs -o tls fs-0a1b2c3d4e5f67890:/ /var/app/uploads
echo 'fs-0a1b2c3d4e5f67890:/ /var/app/uploads efs _netdev,tls 0 0' | sudo tee -a /etc/fstab
df -h /var/app/uploads
```

*Mount EFS at the old path with TLS, and make it survive reboots.*

```plaintext
Filesystem      Size  Used Avail Use% Mounted on
127.0.0.1:/     8.0E  141G  8.0E   1% /var/app/uploads
```

*EFS shows an 8.0 exabyte size because it grows on demand. The 127.0.0.1 source is the TLS tunnel the mount helper runs locally.*

---

## 7. Advik's Three Swaps, Done Properly

Advik ran the database cutover on a Sunday at 6 AM, when booking traffic was lowest. The team had rehearsed it twice against a copy.

1. **Two days before:** DMS full load complete, CDC running, row counts checked table by table on both sides.
2. **6:00 AM:** put the booking page into maintenance mode and stop the app's writers.
3. **6:03 AM:** watch the DMS CDC latency metric in CloudWatch drop to zero, then stop the task.
4. **6:05 AM:** deploy the new `application.yml` and restart the app on both instances.
5. **6:09 AM:** run smoke tests: create a booking, upload a proof, log in, log out.
6. **6:12 AM:** lift maintenance mode. Keep the old MySQL running, read only, for 7 days as a fallback.

> 💡 **What changed**
> 
> The app is the same JAR it was on Friday. What changed is who looks after the database, the cache and the files. Patching, backups and failover moved from Advik's calendar to AWS, and the 12 minute window was the only downtime users saw.

A month later the numbers were clear. Patching time dropped from about 6 hours a month to under 30 minutes of reviewing RDS maintenance notices. Point in time restore was tested and worked in 22 minutes. The AWS bill went up by about ₹14,000 a month for Multi AZ and replicas, which the CTO approved in one message once it was set against an engineer's time and the risk of another 11 days without backups.

---

## 8. Common Myths

**✅ Pros**

- Reality: most replatform swaps need only config changes, such as a hostname or a TLS flag.
- Reality: managed services cost more per hour but usually less in total once you count people's time.
- Reality: you can replatform one component at a time, weeks after a rehost.
- Reality: tools like DMS keep downtime to minutes for large databases.

**❌ Cons**

- Myth: replatforming means rewriting the application.
- Myth: managed services are always more expensive than EC2.
- Myth: you must replatform everything during the migration or never.
- Myth: moving a big database always needs hours of downtime.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Letting DMS create the target schema | Secondary indexes and foreign keys are missing, queries crawl | Create the schema first with mysqldump --no-data |
| Forgetting TLS for ElastiCache | App hangs on connect after the switch | Enable SSL in the client when in transit encryption is on |
| Single AZ RDS in production | One AZ issue takes the database down | Use --multi-az for production |
| Deleting the old database on cutover day | No quick way back if something breaks | Keep it read only for a week, then retire it |
| Calling a big redesign a replatform | Timeline and risk explode | Plan large code changes as a refactor |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is replatforming? | Swap self managed parts for managed services, code mostly unchanged |
| Replatform vs refactor? | Config level change vs architecture change, weeks vs months |
| How do you move a large database with little downtime? | Schema first, DMS full load plus CDC, freeze writes, switch at lag zero |
| What does Multi AZ RDS give you? | Synchronous standby, automatic failover, same endpoint name |
| How do you roll back a replatform? | Keep the old component read only, switch the config back |

#### A weak answer and a strong one

> Replatforming is when you move your app to a new platform, like moving to the cloud.

> Replatforming keeps the app's code and architecture but swaps self managed parts for managed AWS services. In one project we moved MySQL on EC2 to Multi AZ RDS with DMS full load and CDC, Redis to ElastiCache and an NFS share to EFS. The code did not change, only application.yml. Downtime was 12 minutes, and patching work dropped from about 6 hours a month to almost nothing.

---

## 11. Try This Today

This exercise fits in the AWS Free Tier if you delete everything afterwards, and takes about an hour.

- **Make a source:** launch a t3.micro or t4g.micro Amazon Linux 2023 instance, install MariaDB with `sudo dnf install -y mariadb105-server` and create a small database with two tables.
- **Make a target:** create a Single AZ db.t4g.micro RDS for MySQL instance in the same VPC with 20 GB of gp3 storage.
- **Move it:** copy the schema and data with `mysqldump` into RDS, then change a tiny script's hostname to the RDS endpoint.
- **Feel the difference:** take a manual RDS snapshot and do a point in time restore to a new instance. Compare that with what a restore took on the EC2 box.
- **Clean up:** delete the restored instance, the RDS instance and the EC2 instance so nothing keeps billing.

---

## 12. Key Takeaways

- Replatforming swaps self managed parts for managed AWS services while the code mostly stays the same.
- The usual swaps are databases to RDS or Aurora, Redis to ElastiCache, NFS to EFS and brokers to Amazon MQ.
- Create the schema first, then use DMS full load plus CDC to keep downtime to minutes.
- The real code change is usually config: endpoints and TLS settings.
- Keep the old component read only for a while so rollback is a config change.
- Next up is **Refactoring**, which covers changing the architecture itself when an app needs to scale or ship faster than a replatform allows.
