# Database Scaling

*AWS › Scalability & Performance*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-database-scaling

Tejas was the only platform engineer at a direct to consumer fashion brand in Pune. The whole store ran on one Amazon RDS for MySQL instance, a `db.r6g.2xlarge` with 8 vCPUs and 64 GiB of memory. On a normal day it sat at 25% CPU. Then came the Diwali sale. At 8 PM the marketing team sent a push notification to 9 lakh users, and within four minutes 40,000 shoppers were on the site.

By 8:06 PM the database CPU was at 97%, there were 1,800 open connections, and checkout that usually took 180 ms was taking 6 seconds. Tejas looked at Performance Insights and found something surprising: about 85% of the queries were reads. Product pages, order history, stock checks and the finance team's live sales dashboard were all fighting with the actual orders for the same CPU. The sale lost an estimated ₹18 lakh in the first hour, and Tejas spent the night learning how databases really scale on AWS.

![Map of this topic. A black header node named Database Scaling points to six parts. Scale up first, a bigger instance class, in yellow. Proxy and cache, so less load reaches the database. Read replicas, move reads off the primary, in yellow. Sharding, when writes outgrow one primary. Aurora readers, reader endpoint and auto scaling. Interview questions, what they really ask, in grey.](../images/aws-database-scaling/1796023604638-397613403.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Database Scaling Means

> 💡 **In one line**
> 
> Database scaling is giving a database enough capacity for growing reads, writes, connections and data, first by making one server bigger, then by spreading reads to replicas and caches, and only when writes outgrow one server, by splitting the data itself.

Stateless web servers are easy to scale out behind a load balancer. A relational database holds the data, and every write must land in one consistent place, so database scaling follows a ladder you climb one step at a time.

- **Scale up:** move to a bigger instance class and let storage grow automatically.
- **Scale reads out:** add read replicas and send read only queries to them.
- **Reduce the load:** pool connections with RDS Proxy and cache hot data in ElastiCache.
- **Scale writes out:** shard the data across several databases, or pick an engine like DynamoDB or Aurora PostgreSQL Limitless Database that does it for you.

---

## 2. Scale Up First: Bigger Class and Storage

Vertical scaling is the simplest lever. A bigger instance class gives more CPU and more memory, and more memory means more hot data is served from RAM instead of disk.

```bash
aws rds modify-db-instance \
  --db-instance-identifier orders-db \
  --db-instance-class db.r6g.4xlarge \
  --max-allocated-storage 1000 \
  --apply-immediately
```

*Doubles the instance to 16 vCPUs and 128 GiB, and turns on storage autoscaling up to 1,000 GiB.*

- **--db-instance-class:** the new size. The memory optimised `r` family suits most databases.
- **--max-allocated-storage:** enables storage autoscaling, so RDS grows the disk on its own when free space runs low instead of the database stopping at 100% full.
- **--apply-immediately:** applies the change now. Without it, RDS waits for the next maintenance window.

> **Note**
> 
> Changing the class restarts the database. On Multi-AZ, RDS changes the standby first and fails over, so the interruption is short but never zero. Do it before the sale.

Scaling up has limits: there is a largest class, and the price roughly doubles with every step. The next step is to move reads away.

---

## 3. Read Replicas: Move Reads Off the Primary

A **read replica** is a copy of your database that stays in sync with the primary and accepts only read queries. RDS for MySQL, MariaDB and PostgreSQL support up to 15 read replicas per source. The primary keeps handling all writes, and the replicas absorb product pages, search, reports and dashboards.

![Read and write split. The checkout app on EC2 behind a load balancer sends writes to the primary, orders-db, shown in yellow, and sends reads to the read replicas, replica 1 and replica 2. The primary copies changes to the replicas asynchronously. Because the replicas take the reads, the primary stays free for checkout writes, the outcome shown in black.](../images/aws-database-scaling/1796023605475-800584524.png)

*Writes go to one primary. Reads spread across replicas, which copy changes asynchronously.*

```bash
aws rds create-db-instance-read-replica \
  --db-instance-identifier orders-db-replica-1 \
  --source-db-instance-identifier orders-db \
  --db-instance-class db.r6g.2xlarge \
  --availability-zone ap-south-1b

aws rds describe-db-instances \
  --db-instance-identifier orders-db-replica-1 \
  --query "DBInstances[0].[DBInstanceStatus,ReadReplicaSourceDBInstanceIdentifier,Endpoint.Address]" \
  --output text
```

*Creates a replica in another Availability Zone, then checks its status, its source and its own endpoint.*

```plaintext
available	orders-db	orders-db-replica-1.c9akciq32xyz.ap-south-1.rds.amazonaws.com
```

This is the AWS CLI output once the replica finishes building. The replica has **its own endpoint**, so nothing changes until your app sends queries there.

#### Replication lag is the catch

RDS replicas for MySQL and PostgreSQL copy changes *asynchronously*. Under heavy writes a replica can fall a few seconds behind. CloudWatch tracks this as the `ReplicaLag` metric, in seconds.

```bash
aws cloudwatch get-metric-statistics \
  --namespace AWS/RDS \
  --metric-name ReplicaLag \
  --dimensions Name=DBInstanceIdentifier,Value=orders-db-replica-1 \
  --start-time 2026-11-28T13:30:00Z \
  --end-time 2026-11-28T14:00:00Z \
  --period 300 \
  --statistics Maximum \
  --query "sort_by(Datapoints,&Timestamp)[].[Timestamp,Maximum]" \
  --output text
```

```plaintext
2026-11-28T13:30:00+00:00	0.0
2026-11-28T13:35:00+00:00	1.0
2026-11-28T13:40:00+00:00	14.0
2026-11-28T13:45:00+00:00	3.0
2026-11-28T13:50:00+00:00	0.0
2026-11-28T13:55:00+00:00	0.0
```

This is the kind of output you would see during a sale peak; your values will differ. A 14 second lag means a customer who just placed an order and opens "My orders" might not see it yet if that page reads from the replica. The fix is in the application: send reads that must see the latest data to the primary.

```python
import os
import random

import pymysql

PRIMARY = "orders-db.c9akciq32xyz.ap-south-1.rds.amazonaws.com"
REPLICAS = [
    "orders-db-replica-1.c9akciq32xyz.ap-south-1.rds.amazonaws.com",
    "orders-db-replica-2.c9akciq32xyz.ap-south-1.rds.amazonaws.com",
]


def connect(host):
    return pymysql.connect(
        host=host,
        user="shop_app",
        password=os.environ["DB_PASSWORD"],
        database="shop",
    )


def get_connection(write=False, just_wrote=False):
    if write or just_wrote:
        return connect(PRIMARY)
    return connect(random.choice(REPLICAS))
```

*Writes, and reads right after a write, go to the primary. Everything else picks a replica.*

---

## 4. Aurora: Shared Storage, Reader Endpoint and Auto Scaling

Amazon Aurora (MySQL and PostgreSQL compatible) changes the replica story. All instances in an Aurora cluster read from **one shared cluster volume** that is stored across three Availability Zones. A replica does not copy the data, so adding one is faster and replica lag is usually well under 100 ms. A cluster can have up to 15 Aurora Replicas, and any of them can become the new writer during a failover.

Aurora gives you two DNS names. The **cluster endpoint** always points at the writer. The **reader endpoint** spreads new connections across the replicas.

```bash
aws rds describe-db-clusters \
  --db-cluster-identifier orders-aurora \
  --query "DBClusters[0].[Endpoint,ReaderEndpoint]" \
  --output text
```

```plaintext
orders-aurora.cluster-c9akciq32xyz.ap-south-1.rds.amazonaws.com	orders-aurora.cluster-ro-c9akciq32xyz.ap-south-1.rds.amazonaws.com
```

The `cluster-ro` name is the reader endpoint. It balances *connections*, not queries, so a few long lived connections can pile up on one replica.

#### Add replicas automatically

Aurora replica count can be scaled by Application Auto Scaling with a target tracking policy, the same idea as an EC2 Auto Scaling group.

```bash
aws application-autoscaling register-scalable-target \
  --service-namespace rds \
  --resource-id cluster:orders-aurora \
  --scalable-dimension rds:cluster:ReadReplicaCount \
  --min-capacity 1 \
  --max-capacity 8

aws application-autoscaling put-scaling-policy \
  --policy-name reader-cpu-60 \
  --service-namespace rds \
  --resource-id cluster:orders-aurora \
  --scalable-dimension rds:cluster:ReadReplicaCount \
  --policy-type TargetTrackingScaling \
  --target-tracking-scaling-policy-configuration file://policy.json
```

*Keeps between 1 and 8 Aurora Replicas, adding or removing them to hold average reader CPU near the target.*

```json
{
  "TargetValue": 60.0,
  "PredefinedMetricSpecification": {
    "PredefinedMetricType": "RDSReaderAverageCPUUtilization"
  },
  "ScaleOutCooldown": 300,
  "ScaleInCooldown": 600
}
```

*policy.json: the other predefined metric is RDSReaderAverageDatabaseConnections.*

![Aurora replica auto scaling loop. First row: CloudWatch sees reader CPU at 78 percent, Application Auto Scaling compares it with the 60 percent target, shown in yellow, and a new Aurora Replica is added to the cluster. Second row: the reader endpoint now includes the new replica, shown in yellow, and reader CPU settles back near 60 percent, the final outcome in black.](../images/aws-database-scaling/1796023606141-720450290.png)

*Target tracking adds readers when average reader CPU stays above the target, and removes them when it drops.*

> **Note**
> 
> A new replica takes several minutes to become available, so raise the minimum capacity before a known spike. Aurora Serverless v2 is another option, where each instance scales its own capacity in half ACU steps.

---

## 5. Fewer Connections and Fewer Queries: RDS Proxy and ElastiCache

Tejas's 1,800 connections were a problem on their own, because every connection uses server memory and new ones cost CPU. **Amazon RDS Proxy** sits between the app and the database, keeps a warm pool of connections and shares them across many clients. It also keeps client connections open during a failover, which shortens the outage your app sees. It suits Lambda functions, which open connections in bursts.

The cheapest query is the one that never reaches the database. **Amazon ElastiCache** (Valkey, Redis OSS or Memcached) can hold product details, category pages and stock counts that thousands of users read every second. The common pattern is *cache aside*: the app checks the cache first, and only on a miss reads the database and stores the result with a short expiry such as 60 seconds.

---

## 6. When Writes Outgrow One Primary: Sharding and Other Engines

Replicas and caches only help reads. If writes alone keep the largest writer busy, you must split the data. **Sharding** means running several independent databases, each holding part of the data, for example customers with IDs ending in 0 to 4 on one and 5 to 9 on another. The app, or a routing layer, decides which shard to use.

| Approach | Scales reads | Scales writes | Effort and trade off |
|---|---|---|---|
| Bigger instance class | Yes, to a limit | Yes, to a limit | Low effort, short restart, cost doubles per step |
| RDS read replicas | Yes, up to 15 | No | App must split reads and handle lag |
| Aurora Replicas with auto scaling | Yes, up to 15 | No | Shared storage, low lag, engine change |
| Manual sharding on RDS | Yes | Yes | Cross shard joins and rebalancing are hard |
| Aurora PostgreSQL Limitless Database | Yes | Yes | AWS manages shards, PostgreSQL only |
| DynamoDB | Yes | Yes | Partitions automatically, but you design around access patterns |

Sharding is the last step on the ladder. Cross shard joins become slow or impossible and rebalancing is risky. Many teams never need it, because replicas and a cache take them a very long way.

---

## 7. Tejas's Next Sale, Done Properly

Before the New Year sale, Tejas planned from the numbers: 85% reads and 1,800 connections.

1. **Measure first:** Performance Insights showed three of the top 10 queries were the finance dashboard, scanning full tables every 30 seconds.
2. **Move the dashboard:** a dedicated read replica, `orders-db-replica-2`, now serves finance and reporting only.
3. **Split app reads:** product and history pages read from `orders-db-replica-1`; checkout and "order placed" pages stay on the primary.
4. **Pool connections:** RDS Proxy in front of the primary cut 1,800 database connections to about 300.
5. **Cache the catalogue:** product pages are served from ElastiCache with a 60 second expiry.
6. **Alarm on lag:** a CloudWatch alarm fires when `ReplicaLag` stays above 10 seconds for 5 minutes.

At 8 PM on sale day, 52,000 shoppers arrived. The primary peaked at 41% CPU, replica lag stayed under 2 seconds, and checkout held at around 200 ms. The total extra cost for the month was about ₹38,000, far less than one bad hour.

> 💡 **What changed**
> 
> Tejas did not buy the biggest database AWS sells. The fix was to separate the kinds of load: writes on the primary, reads on replicas, repeated reads in a cache and connections in a pool. Each piece now scales on its own.

---

## 8. Common Myths

**✅ Pros**

- Reality: most databases are read heavy, so replicas and caching solve most scaling problems.
- Reality: replicas are asynchronous, so a read right after a write may not see it.
- Reality: the Multi-AZ standby in a single instance deployment is for failover and serves no reads.
- Reality: sharding adds lasting complexity and is the last step, not the first.

**❌ Cons**

- Myth: a slow database always needs sharding.
- Myth: a read replica always has exactly the same data as the primary.
- Myth: Multi-AZ already doubles your read capacity.
- Myth: sharding early is good future proofing.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Resizing the instance during peak traffic | The restart causes an outage at the worst time | Resize before the event, on Multi-AZ |
| Sending every read to replicas | Users do not see the order they just placed | Keep read after write traffic on the primary |
| Not watching ReplicaLag | Stale data goes unnoticed for hours | Alarm on ReplicaLag or AuroraReplicaLag |
| Reports on the primary | Heavy scans slow down checkout | Give analytics its own replica |
| Opening a new connection per request | Thousands of connections eat memory and CPU | Use a connection pool or RDS Proxy |
| Waiting for auto scaling at a known spike | New replicas take minutes to arrive | Raise minimum capacity before the event |

---

## 10. Interview Questions on This Topic

This often comes up as "your database is at 95% CPU, what do you do?"

| Question | What a strong answer includes |
|---|---|
| How do you scale an RDS database? | Find read, write or connection bottleneck; scale up, replicas, proxy, cache, then sharding |
| What is replication lag and how do you handle it? | Async copy, ReplicaLag metric, read after write on the primary |
| RDS read replica vs Aurora Replica? | Own storage and async copy vs shared cluster volume, lower lag, failover target |
| Is a Multi-AZ standby a read replica? | No, single instance Multi-AZ standby is for availability only |
| When would you shard? | Only when writes outgrow the largest writer; mention cross shard queries and Limitless or DynamoDB |

#### A weak answer and a strong one

> I would just upgrade the RDS instance to a bigger size, and if that is not enough I would shard the database.

> First I check Performance Insights to see if the load is reads, writes or connections. In my last project 85% was reads, so we moved reporting to a dedicated read replica, sent product pages to another replica, kept read after write traffic on the primary, put RDS Proxy in front and cached the catalogue in ElastiCache. Primary CPU went from 97% to about 40%. I would only shard if writes alone outgrew the largest instance.

The strong answer starts with measurement, matches a tool to each kind of load and ends with a real result.

---

## 11. Try This Today

Practise the replica flow in about 40 minutes. RDS free tier eligibility depends on your account, so check Billing and delete everything after.

- **Create a primary:** launch a small RDS for MySQL instance such as `db.t4g.micro` in the console, with public access off.
- **Add a replica:** run `aws rds create-db-instance-read-replica` as shown above and wait for `available`.
- **Test the split:** from an EC2 instance in the same VPC, insert a row on the primary, read it on the replica, then try an `INSERT` on the replica and watch it fail.
- **Read the lag:** open CloudWatch, find `ReplicaLag` for the replica and note its value.
- **Clean up:** delete the replica first, then the primary, skipping the final snapshot for this lab.

---

## 12. Key Takeaways

- Find out whether the pressure is reads, writes or connections before scaling anything.
- Scale up first, with storage autoscaling turned on, and resize before traffic spikes, not during them.
- Read replicas move read load off the primary, but they lag, so read after write traffic stays on the primary.
- Aurora Replicas share one storage volume, have low lag, sit behind a reader endpoint and can auto scale on reader CPU or connections.
- RDS Proxy and ElastiCache reduce load before it ever reaches the database; sharding is the last step for write heavy growth.
- Next up is **S3 Performance**, which shows how S3 handles thousands of requests per second and how prefixes, multipart uploads and Transfer Acceleration make it faster.
