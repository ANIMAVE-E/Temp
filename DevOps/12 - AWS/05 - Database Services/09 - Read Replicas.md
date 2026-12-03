# Read Replicas

*AWS › Database Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-read-replicas

Kartik ran DevOps at a test prep company in Noida. Every Sunday about 85,000 students took a national mock test, and at 6 PM the results went live. Everything sat on one Amazon RDS for MySQL instance called `results-db`. The same database also fed the analytics team's Metabase dashboards, which recalculated all India ranks every 5 minutes.

One Sunday at 6:02 PM, CPU on `results-db` hit 97%. Result pages took 14 seconds to load, and the late test submissions that were still being written began timing out. Support got 2,300 messages in an hour, and the company gave a free month to 600 students whose answers were lost. Kartik's first fix, a bigger instance class, cost ₹1.1 lakh more a month and only bought a little time. The real issue was simple: 95% of the queries were reads, and one machine was doing all of them.

![Map of this topic. A black header node, Read Replicas, points to six parts in a dashed box. Async copies: reads move off the primary. Replica lag: measure, alarm and design for it. Create a replica: CLI and Terraform. Replicas versus Multi AZ: scale or survive. Route the reads: read after write rules. And interview questions, with Kartik's results day.](../images/aws-read-replicas/1796033770954-757434152.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Read Replica Is

> 💡 **In one line**
> 
> A read replica is a separate, read only database instance that receives a continuous asynchronous copy of every change made on the primary, so you can send read queries to it and keep the primary free for writes.

Amazon RDS supports read replicas for MySQL, MariaDB, PostgreSQL, Oracle and SQL Server. For MySQL, MariaDB and PostgreSQL you can create up to 15 replicas from one source. Each replica is a full instance with its own endpoint, its own instance class and its own bill.

The important word is **asynchronous**. The primary commits a write and tells the app it is done before the replica has applied it. So a replica is always a little behind, usually under a second, sometimes much more. That delay is called **replica lag**, and handling it is most of the real work.

> A read replica adds read capacity. It does not add write capacity, and it is not your failover plan.

---

## 2. How Replication Works Under the Hood

RDS creates a replica from a snapshot of the source, then keeps it in sync using the engine's own replication. MySQL and MariaDB ship the **binary log**. PostgreSQL streams its **write ahead log** (WAL). Either way, the replica replays the same changes in the same order.

![How replication flows, in two rows. Top row: the app writes, for example an INSERT of a test submission, to the primary in ap-south-1a, highlighted in yellow, which records every committed change in its binary log. An arrow labelled asynchronous goes to the bottom row: the replica in ap-south-1b applies the change a few seconds later, and then serves reads such as results pages and reports, shown in black.](../images/aws-read-replicas/1796033775024-589988820.png)

*Writes go only to the primary. The replica replays them a little later and serves reads.*

- **Source requirement:** automated backups must be on for the source, with a retention period above 0.
- **Read only:** a MySQL replica runs with `read_only` on by default, and a PostgreSQL replica cannot accept writes at all.
- **Placement:** same AZ, another AZ, or another region. A replica can even be Multi AZ itself.
- **Cost:** you pay for the replica instance and storage. Replication traffic inside one region is free; across regions it is charged as data transfer.

---

## 3. Creating a Replica

Kartik created the first replica in a different AZ from the CLI. No downtime is needed on the source.

```bash
aws rds create-db-instance-read-replica \
  --db-instance-identifier results-db-replica-1 \
  --source-db-instance-identifier results-db \
  --db-instance-class db.r7g.xlarge \
  --availability-zone ap-south-1b \
  --no-publicly-accessible
aws rds wait db-instance-available --db-instance-identifier results-db-replica-1
```

*For a large database the first sync can take a while, because RDS builds the replica from a snapshot.*

```bash
aws rds describe-db-instances \
  --db-instance-identifier results-db-replica-1 \
  --query 'DBInstances[0].{Status:DBInstanceStatus,Source:ReadReplicaSourceDBInstanceIdentifier,Endpoint:Endpoint.Address,AZ:AvailabilityZone}'
```

In the Mumbai region the output looks like this; your endpoint will differ.

```plaintext
{
    "Status": "available",
    "Source": "results-db",
    "Endpoint": "results-db-replica-1.c9a1b2c3d4e5.ap-south-1.rds.amazonaws.com",
    "AZ": "ap-south-1b"
}
```

In Terraform, a replica is an `aws_db_instance` with `replicate_source_db`. It takes no engine, username or password, because those come from the source.

```hcl
resource "aws_db_instance" "results_replica_1" {
  identifier             = "results-db-replica-1"
  replicate_source_db    = aws_db_instance.results.identifier
  instance_class         = "db.r7g.xlarge"
  availability_zone      = "ap-south-1b"
  publicly_accessible    = false
  vpc_security_group_ids = ["sg-0c3a9d1e7f2b45601"]
  skip_final_snapshot    = true
}
```

*For a replica in another region, set replicate_source_db to the source ARN and use a provider for that region.*

A cross region replica works the same way from the destination region. An encrypted source needs a KMS key that exists in the destination region.

```bash
aws rds create-db-instance-read-replica \
  --region ap-south-2 \
  --source-region ap-south-1 \
  --db-instance-identifier results-db-hyd \
  --source-db-instance-identifier arn:aws:rds:ap-south-1:111122223333:db:results-db \
  --db-instance-class db.r7g.large \
  --kms-key-id alias/rds-hyd
```

---

## 4. Sending Reads to the Right Place

RDS does not split reads and writes for you. Each replica is just another hostname, so the application decides where each query goes. Kartik used three simple rules.

![Query routing in two rows. Top row: an incoming query from the app, shown in black, reaches a yellow check: is it a write, or a fresh read because the same user wrote in the last 10 seconds? If yes, it goes to the primary, results-db. If no, it moves to the bottom row and a second yellow check: is it an analytics query such as a long rank report? If yes, it goes to replica 2 for Metabase reports. If no, it goes to replica 1 for results pages.](../images/aws-read-replicas/1796033777203-384961510.png)

*Writes and fresh reads go to the primary. Heavy reports get their own replica.*

```python
import os
import time

import pymysql

PRIMARY = "results-db.c9a1b2c3d4e5.ap-south-1.rds.amazonaws.com"
REPLICA = "results-db-replica-1.c9a1b2c3d4e5.ap-south-1.rds.amazonaws.com"
STICKY_SECONDS = 10
last_write = {}


def host_for(user_id, is_write):
    now = time.monotonic()
    if is_write:
        last_write[user_id] = now
        return PRIMARY
    if now - last_write.get(user_id, float("-inf")) < STICKY_SECONDS:
        return PRIMARY
    return REPLICA


def connect(user_id, is_write):
    return pymysql.connect(
        host=host_for(user_id, is_write),
        user="app",
        password=os.environ["DB_PASSWORD"],
        database="results",
    )
```

*Read after write: a user who just saved something reads from the primary for 10 seconds, so they never see their own change missing.*

This in memory dictionary only works on one app server. With many servers, keep the last write time in the user's session or in Redis. Many frameworks have this built in: Django database routers and Rails multiple database support both route reads and writes.

> **Note**
> 
> Spreading reads across several replicas needs a balancer. Options are a pool in the app, Route 53 weighted records that all point at replica endpoints, or Aurora, whose reader endpoint balances across replicas for you.

---

## 5. Replica Lag: Measure It and Alarm on It

Lag grows when the replica cannot keep up: a long running report holds it back, a huge batch update lands on the primary, or the replica is a smaller instance class. On MySQL, ask the replica directly.

```bash
mysql -h results-db-replica-1.c9a1b2c3d4e5.ap-south-1.rds.amazonaws.com -u admin -p \
  -e 'SHOW REPLICA STATUS\G' | grep -E 'Replica_(IO|SQL)_Running:|Seconds_Behind_Source'
```

*SHOW REPLICA STATUS works on MySQL 8.0.22 and later, including 8.4 on RDS.*

```plaintext
             Replica_IO_Running: Yes
            Replica_SQL_Running: Yes
          Seconds_Behind_Source: 3
```

RDS publishes the same idea to CloudWatch as the `ReplicaLag` metric, in seconds, for every replica. Kartik put an alarm on it.

```bash
aws cloudwatch put-metric-alarm \
  --alarm-name results-db-replica-1-lag \
  --namespace AWS/RDS \
  --metric-name ReplicaLag \
  --dimensions Name=DBInstanceIdentifier,Value=results-db-replica-1 \
  --statistic Average \
  --period 60 \
  --evaluation-periods 5 \
  --threshold 30 \
  --comparison-operator GreaterThanThreshold \
  --alarm-actions arn:aws:sns:ap-south-1:111122223333:db-oncall
```

*Pages on call when the replica is more than 30 seconds behind for 5 minutes in a row.*

If `Replica_SQL_Running` shows *No*, replication has stopped, usually because of an error applying a change. Lag then grows forever, so treat that as an incident, not a slow day.

---

## 6. Read Replicas Compared With Multi AZ and Aurora

|  | RDS read replica | RDS Multi AZ standby | Aurora Replica |
|---|---|---|---|
| Main job | Scale reads | Survive an AZ or host failure | Scale reads and fail over |
| Replication | Asynchronous | Synchronous | Shared cluster storage |
| Can you read from it? | Yes | No, in the instance deployment | Yes |
| Typical lag | Seconds, can grow | None for committed data | Usually under 100 ms |
| Failover | Manual promote | Automatic, same endpoint | Automatic, a replica is promoted |
| Endpoint | One per replica | Same as primary | Reader endpoint balances them |
| Other regions | Yes | No | Through Aurora Global Database |

You can turn a replica into a standalone database with `aws rds promote-read-replica`. Replication stops for good and the instance reboots, then accepts writes. Teams use this for planned migrations or as a manual disaster recovery step with a cross region replica. It is not automatic failover.

```bash
aws rds promote-read-replica \
  --db-instance-identifier results-db-hyd \
  --backup-retention-period 7
```

---

## 7. Kartik's Results Day, Replayed Properly

The next Sunday, results traffic went to `results-db-replica-1`, and Metabase got its own `results-db-replica-2`, so a slow rank report could never delay a student's result page. Writes and read after write stayed on the primary.

At 6:02 PM primary CPU sat at 41%, p99 page load was 620 ms, and every late submission was saved. During one heavy rank query, replica 2 fell 4 minutes behind. The alarm fired, nobody panicked, and the students never noticed because they were reading from replica 1. Kartik also moved the primary back to its old instance class, which paid for both replicas with money left over.

> 💡 **What made the difference**
> 
> Adding replicas was the easy part. The real fix was deciding which reads can be a little stale, which must be fresh, and keeping slow analytics away from user facing reads.

---

## 8. Common Myths

**✅ Pros**

- Reality: replicas only add read capacity; every write still goes to one primary.
- Reality: replicas are asynchronous, so a read right after a write can return old data.
- Reality: promoting a replica is manual and permanent; Multi AZ is the automatic failover tool.
- Reality: a bad DELETE replicates to every replica within seconds, so they are not backups.

**❌ Cons**

- Myth: adding replicas makes a write heavy database faster.
- Myth: a replica always has exactly the same data as the primary.
- Myth: if the primary dies, RDS switches to a read replica automatically.
- Myth: a replica doubles as a backup of the data.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Sending every read to the replica | Users do not see what they just saved | Read after write from the primary for a few seconds |
| Reports and app reads on one replica | A long report lags the replica for everyone | Give analytics its own replica |
| Replica much smaller than the primary | It cannot replay writes fast enough and lag grows | Match the class or watch ReplicaLag closely |
| No lag alarm | Stale data for hours before anyone notices | Alarm on ReplicaLag and on stopped replication |
| Hardcoding replica hostnames everywhere | Adding or removing a replica means a redeploy | Use one config value or a DNS name you control |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Read replica vs Multi AZ? | Async and readable for scale versus sync standby for automatic failover |
| What is replica lag and how do you handle it? | Async delay, ReplicaLag metric, read after write routing, alarms |
| Can a replica help a write heavy workload? | No; look at batching, caching, a bigger instance or sharding |
| How do you spread reads across 3 replicas? | App pool or Route 53 weighted records, or Aurora's reader endpoint |
| What happens when you promote a replica? | Replication stops for good, it reboots and becomes a standalone writer |

#### A weak answer and a strong one

> Read replicas are copies of the database for high availability. If the main one fails, traffic goes to the replica.

> A read replica is an asynchronous, read only copy used to scale reads. Because it lags, I route writes and a user's own recent reads to the primary and everything else to replicas, and I keep analytics on a separate replica. I alarm on ReplicaLag. For high availability I use Multi AZ, which fails over automatically; promoting a replica is a manual step I would only use for migrations or regional DR.

The strong answer separates scaling from availability, shows how lag affects users and names the metric to watch. That is what interviewers are listening for.

---

## 11. Try This Today

About 45 minutes. Use `db.t4g.micro` instances, which are free tier eligible, and delete them at the end because the replica is billed as a second instance.

1. Create an RDS for MySQL instance with backup retention set to 1 day.
2. Create a read replica with `create-db-instance-read-replica` and wait for it to be available.
3. Create a table and insert a row on the primary, then select it on the replica.
4. Try an INSERT on the replica and read the error about the read only option.
5. Run `SHOW REPLICA STATUS\G` on the replica and find `Seconds_Behind_Source`.
6. Open CloudWatch, find the `ReplicaLag` metric for your replica, then delete both instances.

---

## 12. Key Takeaways

- A read replica is an asynchronous, read only copy that takes read load off the primary.
- MySQL, MariaDB and PostgreSQL on RDS allow up to 15 replicas per source, each with its own endpoint.
- Replica lag is normal. Route writes and a user's fresh reads to the primary, and alarm on ReplicaLag.
- Keep slow analytics on its own replica so it cannot delay user facing reads.
- Replicas scale reads; they are not backups and not automatic failover.
- Next up is **Multi-AZ**, which shows how a synchronous standby in another Availability Zone keeps the database running when hardware or a whole AZ fails.
