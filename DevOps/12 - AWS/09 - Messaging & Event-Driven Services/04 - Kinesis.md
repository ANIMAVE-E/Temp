# Kinesis

*AWS › Messaging & Event-Driven Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-kinesis

Aryan had joined the DevOps team of a quick commerce startup in Hyderabad two months earlier. The company promised groceries in 15 minutes from 140 dark stores, and its pride was the live map that showed every customer where their rider was. Each of the 9,000 riders on shift sent a GPS ping every 3 seconds, around 3,000 records a second at dinner time, and three different systems needed those pings: the live map, an ETA model, and the analytics team.

A month earlier a developer had moved the pings from SQS to Amazon Kinesis Data Streams so all three systems could read the same data. On the night of a cricket final, orders doubled. At 9:40 PM the live map fell 11 minutes behind reality. Customers saw riders standing still while the doorbell rang, and support received over 2,300 tickets in an hour. Aryan opened the CloudWatch dashboard and saw one shard taking almost every write and throwing throttling errors, while the other three shards sat nearly idle. The partition key was the city name, and every record said `HYD`.

![Map of this topic. At the top is a black header node, Kinesis, pointing to six parts. Shards and keys, how a stream scales. Capacity modes, on-demand or provisioned. Writing records, with the CLI, Python and Terraform. Reading the stream, with Lambda, KCL and fan out. Watching lag, iterator age and throttles. Interview questions, Kinesis versus SQS.](../images/aws-kinesis/1796023408528-689395333.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Kinesis Actually Is

> 💡 **In one line**
> 
> Amazon Kinesis Data Streams is a managed service that stores a continuous, ordered stream of records for a set time, so many independent consumers can read the same data in real time and replay it later.

A queue like SQS hands each message to one consumer and deletes it after processing. A **stream** works more like a log. Records are appended in order and kept for the retention period, 24 hours by default and up to 365 days. Each consumer keeps its own position in the log, so the live map, the ETA model and analytics can all read the same pings at their own speed.

"Kinesis" is a family name, and people mix the members up. Today they are:

- **Kinesis Data Streams:** the stream itself, the subject of this lesson.
- **Amazon Data Firehose:** formerly Kinesis Data Firehose. It loads streaming data into S3, Redshift, OpenSearch, Splunk and HTTP endpoints without consumer code.
- **Amazon Managed Service for Apache Flink:** formerly Kinesis Data Analytics. It runs Flink jobs that filter, join and aggregate streams.
- **Kinesis Video Streams:** a separate service for video from cameras and devices.

---

## 2. Shards, Records and Partition Keys

A stream is made of **shards**. Each shard is a unit of capacity with fixed limits, and you scale a stream by adding shards.

![How records reach shards. Producers, the rider apps, send GPS pings. Each record's partition key, highlighted in yellow, is hashed, so the same key always lands on the same shard. Three shards sit side by side: Shard 0 accepts up to 1,000 records per second in, Shard 1 keeps its records in order, and Shard 2 gives 2 MB per second out to its readers. Records are retained for 24 hours up to 365 days, shown in a black node.](../images/aws-kinesis/1796023409354-721248406.png)

*The partition key decides the shard. A bad key sends everything to one shard, which is exactly what hit Aryan.*

- **Record:** a data blob plus a partition key. Kinesis adds a sequence number and an arrival timestamp.
- **Partition key:** a string you choose. Kinesis hashes it with MD5 and the hash decides the shard. Same key, same shard, so order is kept per key.
- **Write limit per shard:** 1 MB per second or 1,000 records per second, whichever comes first. Beyond that you get `ProvisionedThroughputExceededException`.
- **Read limit per shard:** 2 MB per second shared by all standard consumers, and 5 GetRecords calls per second.
- **Enhanced fan out:** a registered consumer gets its own 2 MB per second per shard, pushed over HTTP/2, so it does not compete with others.

With the key `HYD`, all 3,000 records a second hashed to one shard that can take 1,000. Two thirds of the writes were throttled and retried, and the backlog grew every minute.

---

## 3. On-demand or Provisioned Capacity

|  | On-demand mode | Provisioned mode |
|---|---|---|
| Who manages shards | AWS adds and removes capacity for you | You set the shard count |
| Scaling | Absorbs up to double its recent peak; a sudden bigger jump can still throttle briefly | You run update-shard-count before or during load |
| Billing | Per stream hour plus data in and out | Per shard hour plus PUT payload units |
| Best for | New or unpredictable traffic | Steady traffic you can forecast |
| Switching | Can switch to provisioned | Can switch to on-demand |

Retention is a separate setting. Longer retention lets you replay more history but costs more, so pick what your replay needs actually are. Aryan chose 48 hours, enough to rebuild the ETA model's state after a bad deploy.

```bash
aws kinesis increase-stream-retention-period \
  --stream-name rider-pings \
  --retention-period-hours 48 \
  --region ap-south-1
```

---

## 4. Creating a Stream and Writing Records

#### From the CLI

```bash
aws kinesis create-stream \
  --stream-name rider-pings \
  --shard-count 6 \
  --stream-mode-details StreamMode=PROVISIONED \
  --region ap-south-1

aws kinesis describe-stream-summary \
  --stream-name rider-pings \
  --query 'StreamDescriptionSummary.[StreamStatus,OpenShardCount,RetentionPeriodHours]' \
  --region ap-south-1
```

*create-stream prints nothing on success. The stream is CREATING for a short while, then ACTIVE.*

```plaintext
[
    "ACTIVE",
    6,
    24
]
```

```bash
aws kinesis put-record \
  --stream-name rider-pings \
  --partition-key rider-20931 \
  --data '{"rider":"rider-20931","lat":17.4401,"lng":78.3489}' \
  --cli-binary-format raw-in-base64-out \
  --region ap-south-1
```

*Without --cli-binary-format raw-in-base64-out, AWS CLI v2 expects the data to be base64 already.*

The output shows which shard the key landed on and the record's sequence number. This is from AWS CLI v2; your values will differ.

```plaintext
{
    "ShardId": "shardId-000000000004",
    "SequenceNumber": "49658842190375516293748124570183021446195530263826022466"
}
```

#### As code in Terraform

```hcl
resource "aws_kinesis_stream" "rider_pings" {
  name             = "rider-pings"
  shard_count      = 6
  retention_period = 48
  encryption_type  = "KMS"
  kms_key_id       = "alias/aws/kinesis"

  shard_level_metrics = [
    "IncomingRecords",
    "WriteProvisionedThroughputExceeded",
    "IteratorAgeMilliseconds",
  ]

  stream_mode_details {
    stream_mode = "PROVISIONED"
  }
}

resource "aws_kinesis_stream_consumer" "live_map" {
  name       = "live-map"
  stream_arn = aws_kinesis_stream.rider_pings.arn
}
```

*Shard level metrics show a hot shard directly. The consumer resource registers the live map for enhanced fan out.*

---

## 5. Writing From Application Code

Real producers batch records. `PutRecords` accepts up to 500 records per call, but it can partly fail: the call succeeds while some records inside it are throttled. Many beginners never check for that.

```python
import json
import time

import boto3

kinesis = boto3.client("kinesis", region_name="ap-south-1")


def send_pings(pings):
    records = [
        {"Data": json.dumps(ping).encode(), "PartitionKey": ping["rider"]}
        for ping in pings
    ]
    for attempt in range(5):
        response = kinesis.put_records(StreamName="rider-pings", Records=records)
        if response["FailedRecordCount"] == 0:
            return
        records = [
            record
            for record, result in zip(records, response["Records"])
            if "ErrorCode" in result
        ]
        time.sleep(0.1 * 2**attempt)
    raise RuntimeError(f"{len(records)} records still failing after retries")
```

*The partition key is the rider ID, so pings from one rider stay in order on one shard while thousands of riders spread across all shards.*

The results list in the response is in the same order as the request, which is why zipping them together finds exactly the failed records to retry with backoff.

---

## 6. Reading the Stream

There are three common ways to consume, and Aryan's stream used all three.

![Consumers of one stream. A black node, stream rider-pings with 6 shards and 48 hour retention, feeds three consumers side by side. The live map, highlighted in yellow, uses enhanced fan out. The ETA model runs on Lambda through an event source mapping. Data Firehose buffers records. Below, failed Lambda batches go to an SQS queue in grey, and Firehose writes Parquet files to an S3 data lake for analytics.](../images/aws-kinesis/1796023410035-466600358.png)

*Each consumer reads the same records independently, at its own position in the stream.*

- **Lambda event source mapping:** Lambda polls the shards and invokes your function with batches. The easiest choice for small processing jobs.
- **Kinesis Client Library (KCL):** a library for long running consumers on EC2, ECS or EKS. It balances shards across workers and stores checkpoints in a DynamoDB lease table.
- **Amazon Data Firehose:** no code at all. It buffers records by size or time and writes files to destinations like S3.

```bash
aws lambda create-event-source-mapping \
  --function-name eta-model \
  --event-source-arn arn:aws:kinesis:ap-south-1:123456789012:stream/rider-pings \
  --starting-position LATEST \
  --batch-size 500 \
  --parallelization-factor 2 \
  --bisect-batch-on-function-error \
  --maximum-retry-attempts 3 \
  --destination-config '{"OnFailure":{"Destination":"arn:aws:sqs:ap-south-1:123456789012:eta-failed-batches"}}' \
  --region ap-south-1
```

*Without a retry limit, one bad record can block its shard until the record expires. Bisect and an on failure destination keep the stream moving.*

To peek at raw records while debugging, get a shard iterator and read from it. `TRIM_HORIZON` starts at the oldest retained record, `LATEST` at new ones only.

```bash
ITERATOR=$(aws kinesis get-shard-iterator \
  --stream-name rider-pings \
  --shard-id shardId-000000000004 \
  --shard-iterator-type TRIM_HORIZON \
  --query ShardIterator --output text --region ap-south-1)

aws kinesis get-records --shard-iterator "$ITERATOR" --limit 2 --region ap-south-1
```

```plaintext
{
    "Records": [
        {
            "SequenceNumber": "49658842190375516293748124570183021446195530263826022466",
            "ApproximateArrivalTimestamp": "2026-11-28T21:42:07.512000+05:30",
            "Data": "eyJyaWRlciI6InJpZGVyLTIwOTMxIiwibGF0IjoxNy40NDAxLCJsbmciOjc4LjM0ODl9",
            "PartitionKey": "rider-20931"
        },
        {
            "SequenceNumber": "49658842190375516293748124570184230371996153447519158338",
            "ApproximateArrivalTimestamp": "2026-11-28T21:42:10.518000+05:30",
            "Data": "eyJyaWRlciI6InJpZGVyLTIwOTMxIiwibGF0IjoxNy40NDEyLCJsbmciOjc4LjM0OTV9",
            "PartitionKey": "rider-20931"
        }
    ],
    "NextShardIterator": "AAAAAAAAAAH0kZ8sQx3...",
    "MillisBehindLatest": 0
}
```

The `Data` field is base64. Decode it with `base64 --decode` to see the JSON ping. `MillisBehindLatest` of 0 means this reader has caught up with the shard.

---

## 7. Kinesis Compared With SQS and MSK

|  | Kinesis Data Streams | Amazon SQS | Amazon MSK |
|---|---|---|---|
| Model | Ordered, retained stream | Queue, message deleted after processing | Apache Kafka topics |
| Many readers of same data | Yes, each keeps its own position | No, use SNS fan out to many queues | Yes, consumer groups |
| Replay | Yes, within retention | No | Yes, within retention |
| Ordering | Per partition key within a shard | Only in FIFO queues, per group | Per partition |
| Operations | Fully managed, AWS API | Fully serverless | Managed Kafka brokers or Serverless |

---

## 8. Watching a Stream and Fixing Aryan's Night

| Metric (AWS/Kinesis) | What it means | Alarm when |
|---|---|---|
| GetRecords.IteratorAgeMilliseconds | How far the slowest reader is behind | Above 60,000 ms for 5 minutes |
| WriteProvisionedThroughputExceeded | Writes throttled by shard limits | Above 0 for several minutes |
| ReadProvisionedThroughputExceeded | Reads throttled, too many readers | Above 0 often |
| IncomingRecords | Records arriving per period | Near shard count times 1,000 per second |

For Lambda consumers, also watch the function's own `IteratorAge` metric. That was the number showing 11 minutes on the night of the final.

Aryan's fix took two changes. First, the producer used `rider_id` as the partition key, which spread 9,000 riders evenly across shards. Second, the stream went to 6 shards, giving room for about 6,000 records a second, and the live map moved to enhanced fan out so it no longer shared read capacity with the ETA model. Before big matches the team now scales up ahead of time.

```bash
aws kinesis update-shard-count \
  --stream-name rider-pings \
  --target-shard-count 12 \
  --scaling-type UNIFORM_SCALING \
  --region ap-south-1
```

> 💡 **Why the key matters more than the shard count**
> 
> Adding shards only helps if records actually spread across them. With one partition key value, a stream of 100 shards still sends everything to one shard. Pick a key with many values and even traffic, such as a user, device or order ID, and keep a key per entity whose order you need.

---

## 9. Myths and Beginner Mistakes

**✅ Pros**

- Reality: Kinesis keeps records for the retention period, so consumers can replay them.
- Reality: order is guaranteed only per partition key within a shard, not across the whole stream.
- Reality: on-demand mode removes shard planning, but a sudden huge spike can still throttle.
- Reality: Firehose and Flink are separate services that work with streams.

**❌ Cons**

- Myth: a record is gone once one consumer reads it, like SQS.
- Myth: Kinesis keeps every record in global order.
- Myth: on-demand streams can never throttle.
- Myth: Kinesis is one service that does streaming, loading and analytics.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Low cardinality partition key like city | One hot shard throttles while others idle | Use a high cardinality key like rider or order ID |
| Ignoring FailedRecordCount | Throttled records are silently lost | Retry only failed records with backoff |
| Lambda mapping with endless retries | One bad record blocks its shard for hours | Set retry limit, bisect and an on failure destination |
| Too many standard consumers | They fight over 2 MB/s per shard | Use enhanced fan out for heavy readers |
| No alarm on iterator age | Consumers fall behind unnoticed | Alarm on IteratorAgeMilliseconds |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Kinesis or SQS for clickstream data? | Many readers and replay point to Kinesis; single worker tasks point to SQS |
| What is a shard and its limits? | 1 MB/s or 1,000 records/s in, 2 MB/s out shared, scale by adding shards |
| How do you guarantee ordering? | Same partition key goes to the same shard, ordered by sequence number |
| What causes a hot shard? | A key with few values or skewed traffic; fix with a better key |
| Consumers are minutes behind. What do you check? | Iterator age, read throttles, consumer errors, enhanced fan out |

#### A weak answer and a strong one

> Kinesis is for real time streaming data. If it is slow we add more shards.

> Kinesis Data Streams is a retained, ordered log split into shards, each taking 1 MB or 1,000 records a second. The partition key picks the shard, so I choose a high cardinality key like a rider ID. When consumers lag I look at iterator age and write throttles per shard. In one incident the key was the city name, so one shard was hot; changing the key and moving the heavy reader to enhanced fan out fixed it, and adding shards alone would not have.

The strong answer shows the mechanism, the limits, a debugging path, and why the obvious fix would have failed.

---

## 11. Try This Today

1. In the AWS console or CLI, create an on-demand stream called `practice-pings` in ap-south-1. Use your free tier credits, and delete it the same day.
2. Send ten records with `put-record`, using three different partition keys, and note which shard each key lands on.
3. Read them back with `get-shard-iterator` and `get-records`, then decode one `Data` value with `base64 --decode`.
4. Send records with one key only and see that they all land on the same shard.
5. Delete the stream with `aws kinesis delete-stream --stream-name practice-pings`.

---

## 12. Key Takeaways

Two weeks after the final, the next big match brought even more orders. The stream had been scaled to 12 shards that afternoon, writes spread evenly, iterator age stayed under 2 seconds all night, and support tickets about frozen riders dropped to almost none.

- Kinesis Data Streams is a retained, ordered stream that many consumers read independently.
- Shards set the capacity: 1 MB/s or 1,000 records/s in, 2 MB/s out per shard.
- The partition key decides the shard; a high cardinality key prevents hot shards.
- Check FailedRecordCount on PutRecords and give Lambda mappings retry limits and failure destinations.
- Alarm on iterator age and throttling metrics, and use enhanced fan out for heavy readers.
- Next up is **Kafka (MSK)**, which runs real Apache Kafka on AWS for teams already built on the Kafka ecosystem.
