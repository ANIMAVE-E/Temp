# DocumentDB

*AWS › Database Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-documentdb

Samar was the only DevOps engineer at an online test prep company in Hyderabad. Every Sunday about 2.4 lakh students took a mock exam, and at 6 PM everyone refreshed the results page together. The results lived in a MongoDB replica set that Samar ran on three EC2 instances: 420 GB of answer sheets, scores and ranks.

One Sunday the primary's EBS volume hit 100% during result publishing. The mongod process on the primary stopped, both secondaries had fallen behind during the same write burst, and recovering without losing scores kept the results page down for 52 minutes. While fixing it, Samar found that the nightly `mongodump` cron job had been failing quietly for 19 days. On top of that, patching and resizing the replica set took around six hours every week. The founders asked for one thing: results day must never depend on one person's weekend again. Samar moved the database to Amazon DocumentDB, and this lesson follows that move.

![Map of this topic. A black header node named DocumentDB points to six parts. Document database, the MongoDB API on AWS. Connecting safely, TLS and retryWrites. Cluster design, primary, replicas and storage. Migrating to it, check, copy and cut over. Creating it, CLI and Terraform. Interviews, what they ask.](../images/aws-documentdb/1796033489147-646543662.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What DocumentDB Actually Is

> 💡 **In one line**
> 
> Amazon DocumentDB (with MongoDB compatibility) is a fully managed document database on AWS that speaks the MongoDB API, so your existing MongoDB drivers, mongosh and most queries work, while AWS runs the storage, replication, backups and patching.

Data is stored as JSON like **documents** in **collections**, exactly as an app using MongoDB expects. A results document can hold a student's name, roll number, section scores and an array of answers, all in one record, without a fixed schema.

DocumentDB does not run MongoDB's own server code. AWS built its own engine that implements the MongoDB API, on top of a cluster storage layer like Aurora's. You pick an engine version that matches a MongoDB API version, such as 5.0, and the default port is `27017`, just like MongoDB.

---

## 2. DocumentDB, Atlas or Self Managed?

Teams with MongoDB workloads on AWS usually choose between three options.

|  | DocumentDB | MongoDB Atlas | Self managed on EC2 |
|---|---|---|---|
| Who runs it | AWS | MongoDB, Inc., on AWS, Azure or GCP | You |
| Engine | AWS engine with the MongoDB API | Real MongoDB server | Real MongoDB server |
| Compatibility | Most common APIs; some operators missing | Full MongoDB features | Full MongoDB features |
| Storage | Shared cluster volume, grows automatically | Disks per node | EBS volumes you size and watch |
| Billing | AWS bill, instances plus storage and I/O | Separate Atlas bill or AWS Marketplace | EC2, EBS and your own time |
| Good fit | AWS heavy teams wanting VPC and IAM integration | Teams needing every MongoDB feature | Rarely worth it today |

Samar's app used plain finds, updates, indexes and a few aggregations, so DocumentDB fitted well, and it kept everything inside the company's existing AWS account and VPC.

---

## 3. How a DocumentDB Cluster Is Built

![DocumentDB cluster architecture from top to bottom. The results API, using a MongoDB driver with replica set rs0, connects to the primary instance, which takes all writes, and to the replica instances, which serve reads with secondaryPreferred. Both the primary and the replicas, shown in yellow, sit on the cluster storage at the bottom, shown in black, which keeps 6 copies across 3 Availability Zones.](../images/aws-documentdb/1796033490096-883548001.png)

*Compute instances are separate from storage. Replicas read the same volume, so they do not copy data over the network.*

- **Primary instance:** the one instance that accepts writes.
- **Replica instances:** up to 15, serving reads. If the primary fails, a replica is promoted automatically.
- **Cluster storage:** six copies across three Availability Zones, growing on its own up to 128 TiB. No more disk full alerts.
- **Endpoints:** the **cluster endpoint** follows the primary, the **reader endpoint** balances reads, and drivers in replica set mode see the whole cluster as replica set `rs0`.
- **Backups:** continuous and automatic, kept for 1 to 35 days, with point in time restore.

> **Note**
> 
> For write heavy workloads beyond one primary, **Elastic Clusters** shard collections across many shards. AWS has also added serverless capacity for instance based clusters. Samar's workload fitted a normal instance based cluster.

---

## 4. Creating a Cluster with the CLI

Samar created a cluster parameter group first, so TLS, audit logs and the slow query profiler were set from day one. TLS is enabled by default in new parameter groups.

```bash
aws docdb create-db-cluster-parameter-group \
  --db-cluster-parameter-group-name results-docdb50 \
  --db-parameter-group-family docdb5.0 \
  --description "TLS on, audit and profiler on"

aws docdb modify-db-cluster-parameter-group \
  --db-cluster-parameter-group-name results-docdb50 \
  --parameters "ParameterName=audit_logs,ParameterValue=enabled,ApplyMethod=pending-reboot" \
               "ParameterName=profiler,ParameterValue=enabled,ApplyMethod=pending-reboot" \
               "ParameterName=profiler_threshold_ms,ParameterValue=200,ApplyMethod=pending-reboot"

aws docdb create-db-cluster \
  --db-cluster-identifier results-docdb \
  --engine docdb \
  --engine-version 5.0.0 \
  --master-username docdbadmin \
  --manage-master-user-password \
  --db-subnet-group-name data-private \
  --vpc-security-group-ids sg-0aa11bb22 \
  --db-cluster-parameter-group-name results-docdb50 \
  --storage-encrypted \
  --backup-retention-period 7 \
  --enable-cloudwatch-logs-exports audit profiler \
  --deletion-protection

for i in 1 2 3; do
  aws docdb create-db-instance \
    --db-instance-identifier "results-docdb-$i" \
    --db-instance-class db.r6g.large \
    --engine docdb \
    --db-cluster-identifier results-docdb
done
```

*The profiler logs any operation slower than 200 ms. `--manage-master-user-password` keeps the admin password in Secrets Manager. Three instances spread across AZs give one primary and two replicas.*

```bash
aws docdb describe-db-clusters \
  --db-cluster-identifier results-docdb \
  --query 'DBClusters[0].[Status,Endpoint,ReaderEndpoint,Port,length(DBClusterMembers)]' \
  --output text
```

About 15 minutes later the output looks like this; the id in the hostname will differ.

```plaintext
available	results-docdb.cluster-c9x8y7z6w5v4.ap-south-1.docdb.amazonaws.com	results-docdb.cluster-ro-c9x8y7z6w5v4.ap-south-1.docdb.amazonaws.com	27017	3
```

#### The same cluster in Terraform

```hcl
resource "aws_docdb_cluster" "results" {
  cluster_identifier              = "results-docdb"
  engine                          = "docdb"
  engine_version                  = "5.0.0"
  master_username                 = "docdbadmin"
  manage_master_user_password     = true
  db_subnet_group_name            = aws_docdb_subnet_group.data.name
  vpc_security_group_ids          = [var.docdb_sg_id]
  db_cluster_parameter_group_name = aws_docdb_cluster_parameter_group.results.name
  storage_encrypted               = true
  backup_retention_period         = 7
  preferred_backup_window         = "20:30-21:30"
  enabled_cloudwatch_logs_exports = ["audit", "profiler"]
  deletion_protection             = true
}

resource "aws_docdb_cluster_instance" "node" {
  count              = 3
  identifier         = "results-docdb-${count.index + 1}"
  cluster_identifier = aws_docdb_cluster.results.id
  instance_class     = "db.r6g.large"
}
```

*Validated with terraform validate on the AWS provider 6.x, together with aws_docdb_subnet_group and aws_docdb_cluster_parameter_group resources. The backup window is in UTC, so 20:30 is 2 AM IST.*

---

## 5. Connecting: TLS and retryWrites

Clusters live inside your VPC, so connect from an EC2 instance, a container or a VPN in that VPC. Two details trip up almost everyone: the TLS certificate bundle and retryable writes.

```bash
wget https://truststore.pki.rds.amazonaws.com/global/global-bundle.pem

mongosh results-docdb.cluster-c9x8y7z6w5v4.ap-south-1.docdb.amazonaws.com:27017 \
  --tls --tlsCAFile global-bundle.pem \
  --retryWrites=false \
  --username docdbadmin --password
```

*Download the AWS certificate bundle, then connect with mongosh. Leaving `--password` empty makes mongosh prompt for it.*

On a bastion in the same VPC the session starts like this; versions depend on your mongosh install.

```plaintext
Enter password: ****************
Current Mongosh Log ID: 674a1f3c9b2e4d0012ab34cd
Connecting to: mongodb://<credentials>@results-docdb.cluster-c9x8y7z6w5v4.ap-south-1.docdb.amazonaws.com:27017/?directConnection=true&tls=true&tlsCAFile=global-bundle.pem&retryWrites=false
Using MongoDB: 5.0.0
rs0 [direct: primary] test>
```

In the application, Samar used the replica set options so reads could go to replicas and writes always reach the primary.

```python
import os

from pymongo import MongoClient

client = MongoClient(
    "mongodb://results-docdb.cluster-c9x8y7z6w5v4.ap-south-1.docdb.amazonaws.com:27017",
    username="results_app",
    password=os.environ["DOCDB_PASSWORD"],
    tls=True,
    tlsCAFile="global-bundle.pem",
    replicaSet="rs0",
    readPreference="secondaryPreferred",
    retryWrites=False,
)

results = client["exams"]["results"]
results.create_index([("examId", 1), ("rollNo", 1)], unique=True)
doc = results.find_one(
    {"examId": "JEE-MOCK-12", "rollNo": "HYD-118203"},
    {"_id": 0, "name": 1, "score": 1, "rank": 1},
)
print(doc)
```

*The same connection settings work in Node.js, Java and Go drivers. The app user has rights only on the exams database.*

```plaintext
{'name': 'Ananya R', 'score': 241, 'rank': 1873}
```

- **tls and tlsCAFile:** TLS is on by default, and the driver needs the AWS bundle to trust the server certificate.
- **replicaSet=rs0:** lets the driver discover all instances and follow the primary after a failover.
- **readPreference=secondaryPreferred:** sends reads to replicas when they are available.
- **retryWrites=false:** DocumentDB does not support retryable writes, and many drivers turn them on by default, so writes fail until you switch it off.

---

## 6. Migrating from MongoDB

![Samar's migration in two rows. First row, left to right: the self managed MongoDB replica set on 3 EC2 instances with 420 GB, then the compatibility tool that scans the app code, then AWS DMS, highlighted in yellow, doing a full load plus change data capture. Second row: the DocumentDB cluster, also yellow, kept in sync, then the cutover in black, where the connection string is swapped.](../images/aws-documentdb/1796033491096-972519606.png)

*Check compatibility first, copy and keep syncing, then switch the app in minutes.*

#### Step 1: check the code

```bash
git clone https://github.com/awslabs/amazon-documentdb-tools.git
python3 amazon-documentdb-tools/compat-tool/compat.py --version 5.0 --directory ./results-service/src
```

*The open source compatibility tool from AWS Labs scans source files for MongoDB operators that the chosen DocumentDB version does not support.*

On Samar's repo the report, trimmed, flagged two operators in one old reporting file.

```plaintext
processed 214 files, skipped 9 files

The following 2 unsupported operators were found:
  $where | found 1 time(s)
  $function | found 1 time(s)

Unsupported operators by filename and line number:
  $where | lines = found 1 time(s)
    ./results-service/src/reports/legacy.js | line 88
  $function | lines = found 1 time(s)
    ./results-service/src/reports/legacy.js | line 131
```

Both were rewritten as normal query filters and an aggregation stage before the move.

#### Step 2: rehearse with mongodump and mongorestore

```bash
mongodump \
  --uri "mongodb://backup:${SRC_PASS}@10.0.4.11:27017/exams?replicaSet=rs-exams&authSource=admin" \
  --gzip --archive=exams.archive.gz

mongorestore \
  --host results-docdb.cluster-c9x8y7z6w5v4.ap-south-1.docdb.amazonaws.com:27017 \
  --ssl --sslCAFile global-bundle.pem \
  --username docdbadmin --password "${DOCDB_PASS}" \
  --gzip --archive=exams.archive.gz \
  --numInsertionWorkersPerCollection 8
```

*A full dump and restore into a test cluster checks indexes, data and app behaviour. It needs downtime, so it is a rehearsal, not the real cutover.*

#### Step 3: migrate live with AWS DMS

For the real move Samar used AWS Database Migration Service with MongoDB as the source and DocumentDB as the target, in **full load and CDC** mode. DMS copied the 420 GB, then kept applying new writes from the MongoDB oplog until both sides matched.

---

## 7. Samar's Results Day, Fixed Properly

1. **Scan:** run the compatibility tool and fix the two unsupported operators.
2. **Build:** create the parameter group, cluster and three db.r6g.large instances with Terraform.
3. **Rehearse:** restore a dump into a test cluster and run the full test suite against it.
4. **Sync:** start DMS full load and CDC on Wednesday and watch the lag drop to seconds.
5. **Cut over:** on Thursday night, pause writes, let DMS catch up, and switch the app's connection string. Writes were paused for 6 minutes.
6. **Prove it:** trigger a failover with `aws docdb failover-db-cluster --db-cluster-identifier results-docdb` and watch the app reconnect.

> 💡 **What changed**
> 
> The app code barely changed: the same driver, the same queries, a new connection string. What changed was who carries the operational load. Storage grows on its own, backups run continuously with point in time restore, and in Samar's failover test the app reconnected in about 30 seconds. The next Sunday 2.4 lakh students saw their results without a single page, and Samar got those six weekly hours back.

---

## 8. Myths and Mistakes

**✅ Pros**

- Reality: DocumentDB implements the MongoDB API on its own engine, so check compatibility before moving.
- Reality: storage grows automatically and keeps six copies across three AZs.
- Reality: it runs only inside your VPC, which is safer; reach it through a bastion, VPN or app in the VPC.

**❌ Cons**

- Myth: DocumentDB is just MongoDB hosted by AWS, so every feature works.
- Myth: you still need to size and watch disks like a self managed replica set.
- Myth: you can connect to it straight from your laptop over the internet.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving retryWrites on | Writes fail with an error about retryable writes | Add retryWrites=false to the connection |
| Connecting without the CA bundle | TLS handshake fails with certificate errors | Download global-bundle.pem and set tlsCAFile |
| Moving without a compatibility scan | Unsupported operators break features after cutover | Run the compatibility tool and fix code first |
| Running a single instance in production | A failure means downtime until a new instance starts | Run at least one replica in another AZ |
| Sending all reads to the primary | The primary is overloaded on peak days | Use replicaSet=rs0 with secondaryPreferred |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is DocumentDB? | Managed document database with the MongoDB API on an AWS engine |
| How is it different from MongoDB Atlas? | AWS engine and partial compatibility versus real MongoDB run by MongoDB, Inc. |
| How does it stay available? | Shared storage with six copies in three AZs, up to 15 replicas, automatic failover |
| Why set retryWrites=false? | DocumentDB does not support retryable writes |
| How would you migrate with little downtime? | Compatibility tool, DMS full load plus CDC, short cutover |

#### A weak answer and a strong one

> DocumentDB is AWS's MongoDB. You can move your MongoDB data into it and it works the same.

> DocumentDB is a managed document database that implements the MongoDB API on an AWS engine with Aurora style storage, six copies across three AZs and up to 15 replicas. It is not full MongoDB, so I ran the AWS compatibility tool first and rewrote two unsupported operators. Then I used DMS full load plus CDC to move 420 GB with only six minutes of paused writes, and connected the app with TLS, replicaSet=rs0, secondaryPreferred reads and retryWrites=false.

The strong answer shows the candidate knows the compatibility gap, the availability design and the exact connection settings, which are the things that break in real migrations.

---

## 10. Try This Today

You can practise the MongoDB API side for free on your laptop, then check your own code the same way Samar did.

- **Run MongoDB locally:** `docker run -d --name mongo -p 27017:27017 mongo:7.0`, then connect with `mongosh`.
- **Practise:** insert a few result documents, create a compound unique index on examId and rollNo, and query one student with a projection.
- **Scan code:** clone `awslabs/amazon-documentdb-tools` and run `compat.py --version 5.0` on any project that uses MongoDB.
- **Read the settings:** write down which connection options your driver needs for DocumentDB: tls, tlsCAFile, replicaSet, readPreference and retryWrites.
- **If you have AWS credit:** create a one instance cluster on the smallest instance class, connect from an EC2 instance in the same VPC, then delete it the same day.

---

## 11. Key Takeaways

- DocumentDB is a managed document database that speaks the MongoDB API on an AWS engine.
- A cluster has one primary, up to 15 replicas and shared storage with six copies across three AZs.
- Connect from inside the VPC with TLS, the AWS CA bundle, replicaSet=rs0 and retryWrites=false.
- Run the compatibility tool before migrating, and use DMS full load plus CDC for a short cutover.
- Backups are continuous with point in time restore, and storage grows on its own.
- Next up is **Database Backups**, which covers snapshots, retention and point in time restore across AWS databases.
