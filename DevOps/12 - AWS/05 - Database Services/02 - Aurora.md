# Aurora

*AWS › Database Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-aurora

Advik was the DevOps engineer at an edtech company in Hyderabad that ran online mock tests for engineering entrance exams. Everything sat on Amazon RDS for PostgreSQL: one `db.r6g.2xlarge` primary with Multi-AZ, plus two read replicas that served the results pages. On a normal evening about 20,000 students used the site, and the setup felt solid.

Then came the national mock test result day. At 6 PM, 3 lakh students opened the results page in the same ten minutes. The read replicas fell behind the primary by 40 seconds, so students who refreshed saw a blank score and called support. At 6:22 PM the primary hit a storage problem and Multi-AZ failed over, which took a little over two minutes. For those two minutes nobody could even log in. The support team logged 4,100 tickets that night, and the CTO asked Advik one question: "Is there a version of Postgres on AWS that does not do this?"

The answer Advik found was Amazon Aurora, and this lesson follows how the next result day went.

![Map of this topic. A black header node named Aurora points to six parts. Shared storage, six copies across three AZs, in yellow. Writer and readers, endpoints and failover, in yellow. Building a cluster with the CLI and Terraform. Serverless v2, capacity that follows load. Clones and global, copies in minutes. Interview questions, what they really ask, in grey.](../images/aws-aurora/1796033459267-266993313.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Aurora Actually Is

> 💡 **In one line**
> 
> Amazon Aurora is a relational database engine inside Amazon RDS that speaks MySQL or PostgreSQL to your application but replaces the storage layer with a shared, self healing volume that keeps six copies of your data across three Availability Zones.

From the outside Aurora looks like normal MySQL or PostgreSQL. You use the same drivers, the same `psql` or `mysql` client, the same SQL and mostly the same extensions. You create it from the RDS console or with `aws rds` commands. What changes is underneath: Aurora separates compute from storage.

In standard RDS, each instance has its own EBS disk, and replicas copy data over the network into their own disks. In Aurora, a **DB cluster** has one **cluster volume**. One **writer instance** and up to 15 **reader instances** (called Aurora Replicas) all attach to that same volume. Readers do not need their own copy of the data, which is why they stay so close to the writer.

- **Aurora MySQL:** compatible with MySQL 8.0 in current versions.
- **Aurora PostgreSQL:** compatible with recent PostgreSQL major versions, such as 15, 16 and 17.
- **Storage:** grows automatically as your data grows, up to 128 TiB on most versions, and you pay only for what is used.

---

## 2. How the Storage Layer Works

This is the part interviewers love, so it is worth understanding properly. Aurora splits the cluster volume into small segments. Each segment is copied six times, two copies in each of three Availability Zones. The writer does not write full data pages to disk like normal PostgreSQL. It sends only the **redo log records** to the storage nodes, and the storage nodes build the pages themselves.

![Aurora storage from top to bottom. The writer instance, in yellow, sends only redo log records. They go to the cluster volume, one shared storage layer, in black. Up to 15 readers read the same volume. The volume keeps six copies of each segment, two in each of three Availability Zones, in yellow. A write is durable when 4 of the 6 copies confirm it.](../images/aws-aurora/1796033460053-894859805.png)

*One writer, many readers, one shared volume with six copies.*

- **Write quorum:** a write is confirmed when 4 of the 6 copies acknowledge it. Aurora can lose a whole AZ and still accept writes.
- **Read quorum:** 3 of 6 copies are enough to read, so Aurora can lose an AZ plus one more copy and still read your data.
- **Self healing:** storage nodes check each other and repair bad copies in the background, without your involvement.
- **Backups:** continuous backups to Amazon S3 with point in time restore, kept for 1 to 35 days.

Because readers share the volume, replica lag on Aurora is usually under 100 milliseconds. On Advik's old RDS setup, replicas had to replay every change into their own disks, and under heavy load they fell 40 seconds behind.

---

## 3. Endpoints and Failover

An Aurora cluster gives you DNS names instead of instance addresses. Your app should use these and never hardcode an instance.

| Endpoint | Example host name | What it points to |
|---|---|---|
| Cluster endpoint | results-db.cluster-c8x2abc.ap-south-1.rds.amazonaws.com | The current writer, always |
| Reader endpoint | results-db.cluster-ro-c8x2abc.ap-south-1.rds.amazonaws.com | Load balanced across readers |
| Instance endpoint | results-db-reader-1.c8x2abc.ap-south-1.rds.amazonaws.com | One specific instance, for debugging |
| Custom endpoint | reports.cluster-custom-c8x2abc.ap-south-1.rds.amazonaws.com | A group of instances you choose |

When the writer fails, Aurora promotes a reader. Each reader has a **promotion tier** from 0 to 15, and Aurora picks the lowest tier first. The cluster endpoint is updated to point at the new writer, so the app reconnects to the same name.

![Failover flow in two rows. Top row: the writer fails and health checks stop. Aurora promotes a reader, lowest tier number first, in yellow. DNS is updated so the cluster endpoint moves. Bottom row: the app reconnects using the same endpoint name, in yellow. Writes resume, usually in under 30 seconds, in black.](../images/aws-aurora/1796033460809-802720954.png)

*With a reader ready, Aurora failover usually finishes in under 30 seconds.*

> **Note**
> 
> If the cluster has no reader, Aurora has to create a new writer instance, and failover takes much longer. Always keep at least one reader in another AZ for production.

#### How this compares with standard RDS

|  | RDS for PostgreSQL or MySQL | Aurora |
|---|---|---|
| Storage | EBS volume per instance | One shared cluster volume, six copies in three AZs |
| Read replicas | Up to 15, each with its own copy | Up to 15, sharing the same volume |
| Typical replica lag | Seconds, more under heavy writes | Usually under 100 ms |
| Failover | Usually one to two minutes with Multi-AZ instance | Usually under 30 seconds with a reader |
| Storage sizing | You pick a size and grow it | Grows on its own |
| Cost | Lower for small, steady databases | Higher per hour, often worth it at scale |

Aurora is not always the right answer. A small internal tool with 5 GB of data and ten users is cheaper and simpler on RDS for PostgreSQL. Aurora earns its price when you need fast failover, many readers or very spiky load.

---

## 4. Building a Cluster With the AWS CLI

An Aurora cluster is two kinds of resource: the cluster itself (storage, engine, credentials, backups) and the instances attached to it. These commands create an Aurora PostgreSQL cluster in Mumbai with one writer and one reader. They assume a DB subnet group and security group already exist.

```bash
aws rds create-db-cluster \
  --db-cluster-identifier results-db \
  --engine aurora-postgresql \
  --engine-version 16.6 \
  --master-username app_admin \
  --manage-master-user-password \
  --db-subnet-group-name results-private \
  --vpc-security-group-ids sg-0a1b2c3d4e5f60789 \
  --storage-encrypted \
  --backup-retention-period 7 \
  --region ap-south-1
```

*`--manage-master-user-password` stores the password in AWS Secrets Manager, so it never appears in your shell history.*

```bash
aws rds create-db-instance \
  --db-instance-identifier results-db-writer \
  --db-cluster-identifier results-db \
  --engine aurora-postgresql \
  --db-instance-class db.r7g.large

aws rds create-db-instance \
  --db-instance-identifier results-db-reader-1 \
  --db-cluster-identifier results-db \
  --engine aurora-postgresql \
  --db-instance-class db.r7g.large \
  --availability-zone ap-south-1b \
  --promotion-tier 1
```

*The first instance becomes the writer. The second joins as a reader in another AZ.*

Once both show *available*, fetch the endpoints your app will use.

```bash
aws rds describe-db-clusters \
  --db-cluster-identifier results-db \
  --query 'DBClusters[0].[Status,Endpoint,ReaderEndpoint]' \
  --output text
```

```plaintext
available	results-db.cluster-c8x2abc.ap-south-1.rds.amazonaws.com	results-db.cluster-ro-c8x2abc.ap-south-1.rds.amazonaws.com
```

To check replica lag from inside Aurora PostgreSQL, connect with `psql` to the cluster endpoint and query the built in function. On Advik's cluster the output looked like this; your values will differ.

```bash
psql "host=results-db.cluster-c8x2abc.ap-south-1.rds.amazonaws.com dbname=results user=app_admin" \
  -c "SELECT server_id, session_id, replica_lag_in_msec FROM aurora_replica_status();"
```

```plaintext
      server_id       |              session_id              | replica_lag_in_msec
----------------------+--------------------------------------+---------------------
 results-db-writer    | MASTER_SESSION_ID                    |
 results-db-reader-1  | 7c41d2a0-3e5b-4f12-9a8d-0b6e2c91f4d7 |                  18
(2 rows)
```

#### Test failover before you need it

```bash
aws rds failover-db-cluster \
  --db-cluster-identifier results-db \
  --target-db-instance-identifier results-db-reader-1
```

*Run this in staging during working hours and time how long your app takes to recover.*

---

## 5. The Same Cluster in Terraform

In real teams the cluster lives in code. Terraform uses two resources: `aws_rds_cluster` and `aws_rds_cluster_instance`. Using `count` gives you a writer and a reader from one block.

```hcl
resource "aws_rds_cluster" "results" {
  cluster_identifier          = "results-db"
  engine                      = "aurora-postgresql"
  engine_version              = "16.6"
  master_username             = "app_admin"
  manage_master_user_password = true
  db_subnet_group_name        = "results-private"
  vpc_security_group_ids      = ["sg-0a1b2c3d4e5f60789"]
  storage_encrypted           = true
  storage_type                = "aurora-iopt1"
  backup_retention_period     = 7
  deletion_protection         = true
  skip_final_snapshot         = false
  final_snapshot_identifier   = "results-db-final"
}

resource "aws_rds_cluster_instance" "results" {
  count              = 2
  identifier         = "results-db-${count.index}"
  cluster_identifier = aws_rds_cluster.results.id
  engine             = aws_rds_cluster.results.engine
  engine_version     = aws_rds_cluster.results.engine_version
  instance_class     = "db.r7g.large"
  promotion_tier     = count.index
}

output "writer_endpoint" {
  value = aws_rds_cluster.results.endpoint
}

output "reader_endpoint" {
  value = aws_rds_cluster.results.reader_endpoint
}
```

*`storage_type = "aurora-iopt1"` picks Aurora I/O Optimized. Leave it out for Aurora Standard.*

- **deletion_protection:** stops anyone, including Terraform, from deleting the cluster until you turn it off.
- **final_snapshot_identifier:** takes one last snapshot if the cluster is ever destroyed.
- **promotion_tier = count.index:** makes the first instance tier 0 and the second tier 1.

---

## 6. Serverless v2 and Storage Pricing

Advik's traffic was 20,000 students most days and 3 lakh on result day. Paying for result day capacity all month made no sense. **Aurora Serverless v2** solves this. You set the instance class to `db.serverless` and give the cluster a minimum and maximum capacity in **Aurora Capacity Units** (ACUs). Each ACU is roughly 2 GiB of memory with matching CPU, and capacity moves in steps of 0.5 ACU within seconds.

```bash
aws rds modify-db-cluster \
  --db-cluster-identifier results-db \
  --serverless-v2-scaling-configuration MinCapacity=2,MaxCapacity=64 \
  --apply-immediately

aws rds create-db-instance \
  --db-instance-identifier results-db-reader-2 \
  --db-cluster-identifier results-db \
  --engine aurora-postgresql \
  --db-instance-class db.serverless
```

*Provisioned and serverless instances can live in the same cluster.*

Watch the `ServerlessDatabaseCapacity` and `ACUUtilization` metrics in CloudWatch to see how much capacity you actually use.

| Choice | Aurora Standard | Aurora I/O Optimized |
|---|---|---|
| You pay for | Instances, storage, and every I/O request | Instances and storage at a higher rate, no I/O charge |
| Best when | I/O is a small part of the bill | I/O is more than about a quarter of database spend |
| Bill surprises | Possible on heavy read or write days | Predictable |
| Switching | Can move to I/O Optimized | Can move back, with limits on how often |

---

## 7. Clones, Backtrack and Global Database

- **Fast cloning:** creates a new cluster that shares the same storage pages using copy on write. A 2 TB database clones in minutes, and you pay only for pages that change.
- **Backtrack:** available on Aurora MySQL only. It rewinds the cluster to a point in the last few hours without restoring a snapshot.
- **Global Database:** replicates the cluster volume to secondary Regions with lag usually under one second, for disaster recovery and local reads.

```bash
aws rds restore-db-cluster-to-point-in-time \
  --source-db-cluster-identifier results-db \
  --db-cluster-identifier results-db-clone \
  --restore-type copy-on-write \
  --use-latest-restorable-time
```

*This creates the clone cluster. Add an instance to it with create-db-instance before connecting.*

> 💡 **Why clones matter for DevOps**
> 
> Advik's team used to test migrations on a three week old dump. With a clone, the migration runs against yesterday's real data in a throwaway cluster, and nobody touches production.

---

## 8. Mistakes and Myths

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running production with only a writer | Failover has to build a new instance and takes minutes | Keep at least one reader in another AZ |
| Hardcoding an instance endpoint | After failover the app writes to a reader and gets errors | Use the cluster endpoint for writes, reader endpoint for reads |
| Sending all reads to the writer | Readers sit idle while the writer melts | Point read only queries at the reader endpoint |
| Setting Serverless v2 max too low | Load hits the ceiling and queries queue | Set max from load tests, then watch ACUUtilization |
| Ignoring the I/O line on the bill | Heavy I/O makes Standard more expensive than expected | Compare with I/O Optimized in Cost Explorer |
| Never testing failover | App connection pools hold stale connections | Run failover-db-cluster in staging regularly |

#### Common myths

**✅ Pros**

- Reality: Aurora is MySQL or PostgreSQL compatible, so most apps move with only a connection string change.
- Reality: readers share one volume, so adding one does not copy your data again.
- Reality: you still need readers in other AZs for fast failover; the storage alone is not enough.
- Reality: for small steady workloads, standard RDS is often cheaper.

**❌ Cons**

- Myth: moving to Aurora means rewriting your queries and drivers.
- Myth: each Aurora Replica stores a full copy of the database.
- Myth: six storage copies mean you never need another instance.
- Myth: Aurora is always the better choice than RDS.

---

## 9. Advik's Result Day, Replayed

Advik moved the database using an Aurora read replica of the RDS instance, then promoted it during a 15 minute maintenance window. The app changed one environment variable for writes and one for reads. Before the next result day, the team did this:

1. **Writer:** one `db.r7g.2xlarge` provisioned instance at promotion tier 0.
2. **Readers:** two `db.serverless` readers in other AZs, 2 to 64 ACUs each, tiers 1 and 2.
3. **Routing:** the results page used the reader endpoint, logins and submissions used the cluster endpoint.
4. **Rehearsal:** a clone of production took the load test of 3 lakh simulated users.
5. **Failover drill:** `aws rds failover-db-cluster` in staging finished in 22 seconds.

On result day, readers scaled from 2 to 48 ACUs in the first five minutes. Replica lag stayed under 30 ms, so every student saw their score on the first refresh. Support logged 37 tickets, none about missing results. The month's database bill was 18% lower than the old fixed RDS setup, because the readers sat at 2 ACUs most of the time.

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How is Aurora different from RDS? | Shared cluster volume, six copies in three AZs, readers share storage |
| How does Aurora stay durable? | 4 of 6 write quorum, 3 of 6 read quorum, self healing segments |
| What happens on failover? | Reader promoted by tier, cluster endpoint DNS moves, usually under 30 seconds |
| When would you choose Serverless v2? | Spiky or unpredictable load, min and max ACUs, mix with provisioned |
| Standard or I/O Optimized? | I/O share of the bill, around a quarter is the switch point |

#### A weak answer and a strong one

> Aurora is a faster version of MySQL made by Amazon that has better performance.

> Aurora keeps the MySQL or PostgreSQL interface but separates compute from storage. One writer and up to 15 readers share a cluster volume with six copies across three AZs, so replicas lag by milliseconds and failover usually takes under 30 seconds. On a results platform we used Serverless v2 readers that scaled from 2 to 48 ACUs during peak, and we rehearsed failover in staging every month.

---

## 11. Try This Today

Aurora is not part of the AWS Free Tier, so keep the lab short. A Serverless v2 cluster at 0.5 ACU for one hour costs only a few rupees, plus a little for storage. Delete everything at the end.

- **Create:** an Aurora PostgreSQL cluster with `create-db-cluster` and `--serverless-v2-scaling-configuration MinCapacity=0.5,MaxCapacity=2`, then add two `db.serverless` instances.
- **Explore:** run `describe-db-clusters` and note the cluster and reader endpoints.
- **Measure:** connect with psql and run `SELECT * FROM aurora_replica_status();`.
- **Break it:** run `failover-db-cluster` and time how long the cluster endpoint takes to point at the new writer.
- **Clean up:** delete both instances, then the cluster with `--skip-final-snapshot`.

---

## 12. Key Takeaways

- Aurora speaks MySQL or PostgreSQL but uses one shared cluster volume with six copies across three AZs.
- One writer and up to 15 readers share that volume, so replica lag is usually milliseconds.
- Use the cluster endpoint for writes and the reader endpoint for reads; never hardcode instances.
- Keep a reader in another AZ so failover usually finishes in under 30 seconds.
- Serverless v2 and I/O Optimized help you match cost to real load.
- Next up is **DynamoDB**, which leaves SQL behind for a key value database that scales to millions of requests per second.
