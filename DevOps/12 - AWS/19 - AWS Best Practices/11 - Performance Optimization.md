# Performance Optimization

*AWS › AWS Best Practices*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-performance-optimization

Aadhya was the only cloud engineer at an edtech company in Pune that published state board exam results for its partner schools. The setup looked solid on paper: six m5.xlarge EC2 instances behind an Application Load Balancer, and an RDS for MySQL database on a db.r6g.xlarge. On a normal day about 3,000 students used the site. On results day, at 10 AM sharp, 1.8 lakh students hit refresh at the same moment.

Within four minutes the p99 latency on the load balancer reached 4.2 seconds, and 22% of requests ended in 504 errors. The team did the obvious thing and added ten more instances. The AWS bill for that one day jumped by about ₹38,000, and the latency barely moved. Aadhya finally opened the database metrics at 10:40 and saw the real story: database CPU at 96%, 2,400 open connections, and one query scanning 48 lakh rows for every single student. More servers had only meant more connections hammering the same slow query.

Aadhya promised that the next results day would be different, and spent two months learning how performance work on AWS is really done.

![Map of this topic. A black header node, Performance Optimization, points to six parts. Measure first, p99 in CloudWatch. Right size compute, Graviton and scaling. Cache every layer, CloudFront and ElastiCache. Fix the database, indexes and RDS Proxy. Storage and network, gp3 and same AZ. Results day, the fix and interview questions.](../images/aws-performance-optimization/1796034150797-943633113.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Performance Optimization Means on AWS

> 💡 **In one line**
> 
> Performance optimization on AWS is the practice of measuring where a request spends its time, removing the biggest bottleneck with the right AWS service or setting, and proving the improvement with numbers, so the system stays fast under real load without wasting money.

AWS treats this as one of the six pillars of the **Well-Architected Framework**, called **Performance Efficiency**. It asks you to pick the right resources, monitor them, and keep reviewing as AWS releases new options.

Two words come up again and again. **Latency** is how long one request takes. **Throughput** is how many requests the system handles per second.

That is why engineers talk about **percentiles**. The p50 is the median request. The p99 is the request slower than 99% of the rest. The average hides pain: if 98 students get a page in 200 ms and 2 wait 10 seconds, the average still looks fine, but those 2 students are the ones calling the school.

---

## 2. Measure Before You Change Anything

Every performance fix starts with a number you can compare against later. For a web app behind an Application Load Balancer, the most useful single metric is `TargetResponseTime`, read at p99. This command pulls it from CloudWatch in five minute buckets.

```bash
aws cloudwatch get-metric-statistics \
  --namespace AWS/ApplicationELB \
  --metric-name TargetResponseTime \
  --dimensions Name=LoadBalancer,Value=app/exam-alb/50dc6c495c0c9188 \
  --start-time 2026-05-14T04:00:00Z \
  --end-time 2026-05-14T05:30:00Z \
  --period 300 \
  --extended-statistics p99 \
  --query 'sort_by(Datapoints,&Timestamp)[*].[Timestamp,ExtendedStatistics.p99]' \
  --output text
```

*`--extended-statistics p99` asks for the percentile instead of the average. CloudWatch stores time in UTC, so 04:30 here is 10 AM in India.*

This is what Aadhya's results day looked like when run later from a laptop with read access. The value is in seconds; your numbers will differ.

```plaintext
2026-05-14T04:00:00+00:00	0.214
2026-05-14T04:15:00+00:00	0.388
2026-05-14T04:30:00+00:00	2.947
2026-05-14T04:35:00+00:00	4.216
2026-05-14T04:40:00+00:00	4.108
2026-05-14T05:15:00+00:00	3.552
2026-05-14T05:25:00+00:00	1.304
```

A slow p99 says something is wrong, not where. To find where, follow one request through the system.

![Path of one request in two rows. First row, left to right: the student opens results, CloudFront serves cached pages at the edge, highlighted in yellow, and the load balancer spreads the load. An arrow goes down to the second row: the app on EC2 with Graviton and scaling, then ElastiCache, highlighted in yellow, which answers repeat reads in milliseconds, then RDS via RDS Proxy, shown in black, reached only on a cache miss.](../images/aws-performance-optimization/1796034151965-653052804.png)

*Every layer either adds time or saves it. The goal is that most requests never reach the database.*

| Layer | What to watch | Where to see it |
|---|---|---|
| CloudFront | Cache hit rate, origin latency | CloudFront console reports and CloudWatch |
| Load balancer | TargetResponseTime p99, HTTPCode_ELB_5XX_Count | CloudWatch, namespace AWS/ApplicationELB |
| EC2 app | CPUUtilization, memory (needs the CloudWatch agent) | CloudWatch, plus traces in AWS X-Ray |
| ElastiCache | CacheHitRate, EngineCPUUtilization, Evictions | CloudWatch, namespace AWS/ElastiCache |
| RDS | CPU, DatabaseConnections, top SQL by load | CloudWatch Database Insights, slow query log |
| EBS volumes | VolumeQueueLength, read and write latency | CloudWatch, namespace AWS/EBS |

---

## 3. Right Size and Scale Compute

Bigger is not automatically faster. Start by asking AWS Compute Optimizer, which studies at least 14 days of CloudWatch data and suggests better instance types. You opt in once per account, and the basic recommendations are free.

```bash
aws compute-optimizer get-ec2-instance-recommendations \
  --recommendation-preferences cpuVendorArchitectures=AWS_ARM64 \
  --query 'instanceRecommendations[*].[instanceName,currentInstanceType,finding,recommendationOptions[0].instanceType]' \
  --output table
```

*`cpuVendorArchitectures=AWS_ARM64` asks for Graviton options in the suggestions.*

On Aadhya's account the output looked like this; your instance names and types will differ.

```plaintext
-----------------------------------------------------------------
|                GetEC2InstanceRecommendations                  |
+-------------+--------------+------------------+---------------+
|  exam-api-1 |  m5.xlarge   |  Overprovisioned |  c7g.large    |
|  exam-api-2 |  m5.xlarge   |  Overprovisioned |  c7g.large    |
|  exam-api-3 |  m5.xlarge   |  Overprovisioned |  c7g.large    |
+-------------+--------------+------------------+---------------+
```

Overprovisioned means mostly idle on normal days. **Graviton** instances (the ones ending in `g`, like c7g or m8g) run on AWS designed Arm processors and usually give better price performance for Java, Node.js, Python and Go apps. Test native libraries on Arm before switching.

#### Scale on the right signal

Auto Scaling should add capacity before users feel it. CPU is a weak signal for web apps that mostly wait on I/O. Requests per target is better, because it grows directly with traffic. This target tracking policy keeps each instance at about 800 requests per minute.

```json
{
  "PredefinedMetricSpecification": {
    "PredefinedMetricType": "ALBRequestCountPerTarget",
    "ResourceLabel": "app/exam-alb/50dc6c495c0c9188/targetgroup/exam-api-tg/943f017f100becff"
  },
  "TargetValue": 800.0
}
```

*tt.json: the metric and the target value the group should hold.*

```bash
aws autoscaling put-scaling-policy \
  --auto-scaling-group-name exam-api-asg \
  --policy-name alb-requests-per-target \
  --policy-type TargetTrackingScaling \
  --target-tracking-configuration file://tt.json

aws autoscaling put-scheduled-update-group-action \
  --auto-scaling-group-name exam-api-asg \
  --scheduled-action-name results-day-warmup \
  --start-time 2026-05-14T03:30:00Z \
  --min-size 8 \
  --desired-capacity 10
```

*The first command attaches the policy. The second warms up ten instances at 9 AM India time, because a known spike should never wait for scaling to react.*

---

## 4. Cache at Every Layer

The fastest request is the one your database never sees.

- **Amazon CloudFront:** a CDN with edge locations across India. A cache policy with a 60 second TTL on the results page can absorb most of a refresh storm.
- **Amazon ElastiCache:** an in memory cache running Valkey, Redis OSS or Memcached. The app checks it first and goes to the database only on a miss.

The most common pattern is **cache aside**. Here is the version Aadhya added to the results API, using the redis Python client, which works with Valkey too.

```python
import json

import pymysql
import redis

cache = redis.Redis(
    host="exam-cache.abc123.ng.0001.aps1.cache.amazonaws.com",
    port=6379,
    decode_responses=True,
)


def get_result(conn, roll_no):
    key = f"result:{roll_no}"
    cached = cache.get(key)
    if cached:
        return json.loads(cached)
    with conn.cursor(pymysql.cursors.DictCursor) as cur:
        cur.execute(
            "SELECT roll_no, name, total, grade FROM results WHERE roll_no = %s",
            (roll_no,),
        )
        row = cur.fetchone()
    if row:
        cache.set(key, json.dumps(row, default=str), ex=3600)
    return row
```

*Check the cache, fall back to MySQL on a miss, then store the answer for one hour.*

Results never change once published, so a long TTL is safe. For data that changes often, use a short TTL or delete the key on update.

---

## 5. Fix the Database

Start with the queries, not the instance size. Turn on the slow query log in the RDS parameter group, then look at the worst query with `EXPLAIN`.

```bash
mysql -h exam-db.c9akciq32xyz.ap-south-1.rds.amazonaws.com -u app -p \
  -e "EXPLAIN SELECT roll_no, name, total, grade FROM exams.results WHERE roll_no = '24MH0912345'\G"
```

*`\G` prints each column on its own line, which is easier to read.*

```plaintext
*************************** 1. row ***************************
           id: 1
  select_type: SIMPLE
        table: results
   partitions: NULL
         type: ALL
possible_keys: NULL
          key: NULL
      key_len: NULL
          ref: NULL
         rows: 4812330
     filtered: 10.00
        Extra: Using where
```

`type: ALL` with no key means a full table scan of 48 lakh rows for every student. One index fixes it.

```bash
mysql -h exam-db.c9akciq32xyz.ap-south-1.rds.amazonaws.com -u app -p \
  -e "ALTER TABLE exams.results ADD INDEX idx_roll_no (roll_no), ALGORITHM=INPLACE, LOCK=NONE"
```

*MySQL 8 builds this index online, so reads and writes keep working while it runs.*

Running `EXPLAIN` again shows `type: ref`, `key: idx_roll_no` and `rows: 1`. After the query, fix the connections and the read load.

- **RDS Proxy:** keeps a pool of database connections and shares them across app instances. Twenty instances no longer means thousands of connections fighting for memory on the database.
- **Read replicas:** copies of the database that serve read only queries. Point reporting and results lookups at a replica and keep the primary for writes.
- **CloudWatch Database Insights:** shows which SQL statements cause the most database load, with waits broken down. It took over the role of the older RDS Performance Insights dashboard.

---

## 6. Storage and Network Settings That Matter

| Setting | Slow choice | Better choice | Why it helps |
|---|---|---|---|
| EBS volume type | gp2, where IOPS grow only with size | gp3 | 3,000 IOPS and 125 MiB/s baseline at any size, and you can raise both |
| App and database placement | App in one AZ, database primary in another | Same AZ for the hot path where possible | Avoids extra cross AZ hops and data transfer charges |
| Access to S3 and DynamoDB | Through a NAT gateway | Gateway VPC endpoints | Shorter path and no NAT processing charge |
| Tightly coupled compute | Instances spread at random | Cluster placement group | Lower latency between instances for HPC style jobs |
| Static files | Served from EC2 | S3 plus CloudFront | Frees app servers to handle API calls |

Changing an existing gp2 volume to gp3 does not need downtime. This command does it in place and raises the limits for a busy database volume.

```bash
aws ec2 modify-volume \
  --volume-id vol-0a1b2c3d4e5f67890 \
  --volume-type gp3 \
  --iops 6000 \
  --throughput 250
```

```plaintext
{
    "VolumeModification": {
        "VolumeId": "vol-0a1b2c3d4e5f67890",
        "ModificationState": "modifying",
        "TargetSize": 200,
        "TargetIops": 6000,
        "TargetVolumeType": "gp3",
        "TargetThroughput": 250,
        "OriginalSize": 200,
        "OriginalIops": 600,
        "OriginalVolumeType": "gp2",
        "Progress": 0,
        "StartTime": "2026-03-02T06:12:44+00:00"
    }
}
```

A 200 GB gp2 volume gets only 600 IOPS, because gp2 gives 3 IOPS per GB.

---

## 7. Aadhya's Results Day, Replayed Properly

Aadhya worked through the problem in a fixed loop, one change at a time, with a load test after each change.

![The performance loop in two rows. First row, left to right: measure a p99 baseline, then find the bottleneck, highlighted in yellow, whether CPU, database, disk or network, then change one thing such as an index, a cache or a size. An arrow goes down to the second row: load test with the same traffic, then compare the new p99 against the baseline, highlighted in yellow, then keep or roll back, shown in black, and measure again.](../images/aws-performance-optimization/1796034153046-822224321.png)

*One change, one test, one comparison. Repeat until the target is met.*

1. **Baseline:** replayed last year's traffic with a k6 load test in a staging copy and recorded p99 of 4.1 seconds.
2. **Index:** added `idx_roll_no`. Database CPU dropped from 96% to 31% and p99 fell to 1.2 seconds.
3. **Connections:** put RDS Proxy in front of MySQL. Open connections fell from 2,400 to about 180.
4. **Cache:** added ElastiCache with cache aside and a 60 second CloudFront cache on the results page. Cache hit rate reached 94%.
5. **Compute:** moved from m5.xlarge to c7g.large after testing on Arm, with a scheduled warm up at 9 AM and target tracking on requests per target.
6. **Alarm:** created a CloudWatch alarm on p99 TargetResponseTime above 800 ms for three periods.

On the next results day 2.1 lakh students checked results in the first hour. The p99 stayed at 380 ms, there were zero 504 errors, and the compute bill for the day was lower than the year before, even though traffic had grown.

> 💡 **What changed**
> 
> Aadhya did not buy a bigger database or add twenty servers. The fix came from measuring first, finding that one query and too many connections were the real problem, and then letting caches stop most requests before they ever reached MySQL.

---

## 8. Common Myths

**✅ Pros**

- Reality: find the bottleneck first, because more servers can make a database problem worse.
- Reality: p99 and p95 show what your slowest users feel; the average hides them.
- Reality: right sizing and Graviton often make apps faster and cheaper at the same time.
- Reality: caching is safe when you choose TTLs and invalidation to match how often data changes.

**❌ Cons**

- Myth: if the site is slow, add more EC2 instances.
- Myth: average latency is a good enough health signal.
- Myth: better performance always costs more money.
- Myth: caching always shows users stale data.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Scaling the app before checking the database | More connections pile onto the same slow query | Read database CPU, connections and top SQL first |
| Watching only average latency | Slow users stay invisible until they complain | Alarm on p99 TargetResponseTime |
| Changing many settings at once | Nobody knows which change helped or hurt | Change one thing, load test, compare |
| Relying on CPU scaling for a spike at a known time | Instances arrive after users have already waited | Add a scheduled action to warm up capacity |
| Leaving volumes on gp2 | Small volumes hit their IOPS limit under load | Move to gp3 and set IOPS to what you need |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Your API is slow on AWS. Where do you start? | Measure p99, follow the request path, check database load and connections before scaling |
| Why p99 instead of average? | The average hides slow outliers, and those users are the ones who leave or complain |
| When do you use RDS Proxy? | Many app instances or Lambda functions opening connections, pooling to protect the database |
| What is cache aside? | App reads cache first, loads from the database on a miss, stores the result with a TTL |

#### A weak answer and a strong one

> If the application is slow, I will increase the instance size and add auto scaling so it can handle more traffic.

> I would first pull p99 TargetResponseTime from CloudWatch and follow one request through CloudFront, the load balancer, the app and RDS. In a past incident the database was at 96% CPU from a full table scan and 2,400 connections. An index, RDS Proxy and an ElastiCache layer took p99 from 4 seconds to 380 ms, and we then moved to smaller Graviton instances because the app servers had been idle.

The strong answer measures first, names real AWS services and backs every claim with a number.

---

## 11. Try This Today

See the gap between average and p99 for yourself using AWS Lambda, which stays within the always free monthly allowance for a test like this.

- **Create a function:** in the Lambda console, create a Python function called `perf-lab` with 128 MB of memory that sorts a list of one lakh random numbers.
- **Invoke it 50 times:** from CloudShell with `for i in $(seq 1 50); do aws lambda invoke --function-name perf-lab /dev/null; done`.
- **Read the numbers:** in CloudWatch, open the `Duration` metric for the function and compare the Average and p99 statistics.
- **Change one thing:** run `aws lambda update-function-configuration --function-name perf-lab --memory-size 512`, invoke it 50 more times and compare again. Lambda gives more CPU with more memory, so the duration should drop.

---

## 12. Key Takeaways

- Performance Efficiency is a pillar of the AWS Well-Architected Framework: measure, pick the right resources, and keep reviewing.
- Always start with a p99 baseline from CloudWatch and follow the request path to find the real bottleneck.
- Fix queries, connections and caching before buying bigger instances; RDS Proxy, read replicas, ElastiCache and CloudFront do most of the heavy lifting.
- Use Compute Optimizer, Graviton, gp3 volumes and request based scaling to get speed without overspending.
- Change one thing at a time and prove every improvement with a load test.
- This completes the **AWS** course. You can now design, secure, deploy, monitor and tune real workloads on AWS, which is exactly what interviewers and on call rotations expect.
