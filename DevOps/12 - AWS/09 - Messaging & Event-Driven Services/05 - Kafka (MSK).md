# Kafka (MSK)

*AWS › Messaging & Event-Driven Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-kafka-msk

Prisha was one of four platform engineers at a payments startup in Gurugram that handled UPI and card payments for about 1.2 lakh small merchants. Every payment, refund and settlement passed through Apache Kafka. The cluster was self managed: five brokers and three ZooKeeper nodes on EC2, an upgrade that had been postponed for 14 months, and a runbook that only one person fully understood.

On the last Friday of a festive sale month, one broker's disk reached 100% because a new topic had been created with a 30 day retention by mistake. The broker crashed. Several partitions had only two copies, and the second broker was close to full too. Settlement notifications stopped for 3 hours and 20 minutes, and the finance team spent two days reconciling about ₹38 lakh of payouts by hand. In the review, the numbers that hurt most were not about the outage: two of the four engineers were spending a third of their week just keeping Kafka alive. Prisha was asked to move it to Amazon MSK.

![Map of this topic. At the top is a black header node, Kafka (MSK), pointing to six parts. Kafka basics, topics, partitions and groups. Cluster types, provisioned or serverless. Building it, with Terraform, IAM and topics. Safe writes, acks, replicas and ISR. Consumer lag, metrics and alarms. Interview questions, MSK versus Kinesis.](../images/aws-kafka-msk/1796023608284-596120335.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What MSK Actually Is

> 💡 **In one line**
> 
> Amazon MSK (Managed Streaming for Apache Kafka) runs real open source Apache Kafka clusters on AWS, handling broker provisioning, patching, replacement of failed brokers and the cluster metadata layer, so your existing Kafka clients, tools and connectors work without changes.

MSK is not a Kafka look alike. It is Apache Kafka, so the same producer code, the same `kafka-topics.sh` commands and the same Kafka Connect connectors work. What changes is who runs the machines. AWS replaces failed brokers, applies patches with rolling restarts, runs the metadata layer (ZooKeeper or, in newer versions, KRaft) for you and gives you metrics. You still own topic design, partition counts, retention, client settings and capacity planning.

> MSK takes away the servers. It does not take away the Kafka knowledge.

---

## 2. Kafka Basics You Need First

- **Broker:** a Kafka server that stores data and serves clients. A cluster has several.
- **Topic:** a named stream of records, such as `payment-events`.
- **Partition:** a topic is split into partitions, each an ordered, append only log. Partitions are the unit of parallelism and ordering.
- **Replication factor:** how many brokers keep a copy of each partition. One copy is the **leader**, the others are **followers**.
- **ISR:** in-sync replicas, the copies that are fully caught up with the leader.
- **Offset:** a record's position inside a partition. Consumers track the offset they have processed.
- **Consumer group:** a set of consumers sharing the work. Each partition is read by one member of a group, and different groups read the same topic independently.

Records with the same key always go to the same partition, so all events for one merchant stay in order. Kafka keeps records for the retention time whether or not anyone has read them, which is what lets a new consumer group replay history.

---

## 3. Cluster Types, and How MSK Compares

|  | MSK Provisioned | MSK Serverless | Kinesis Data Streams | Self managed Kafka on EC2 |
|---|---|---|---|---|
| You choose | Broker type, count, storage | Almost nothing; capacity is automatic | Shards or on-demand mode | Everything |
| Client protocol | Kafka | Kafka | AWS API and SDKs | Kafka |
| Authentication | IAM, SASL/SCRAM, mutual TLS | IAM only | IAM | Whatever you set up |
| Best for | Steady, large Kafka workloads | Spiky or small Kafka workloads | New AWS native streams | Full control, at a high operations cost |
| Who patches brokers | AWS | AWS | No brokers to patch | You |

Provisioned clusters offer **Standard brokers**, where you size the EBS storage, and **Express brokers**, which manage storage for you and scale faster. Prisha's team already had Kafka code, Kafka Connect jobs and Kafka skills, so MSK Provisioned with Standard brokers was the natural fit. A team starting fresh on AWS with simple streaming needs might pick Kinesis instead.

---

## 4. How an MSK Cluster Is Laid Out

![MSK cluster layout. Payment services, producers in private subnets, write to the topic payment-events, highlighted in yellow, which has 12 partitions with 3 copies each. The partitions are spread over three brokers side by side: Broker 1 in ap-south-1a, Broker 2 in ap-south-1b and Broker 3 in ap-south-1c. The brokers serve a black node, the consumer group settlement, where each partition is read by one member.](../images/aws-kafka-msk/1796023609070-880696847.png)

*One broker per Availability Zone, and every partition has a copy in each zone. Losing a whole AZ still leaves two copies.*

The number of brokers must be a multiple of the number of client subnets, so three subnets in three AZs means 3, 6 or 9 brokers. Clients connect on a port that depends on the authentication method.

| Port | Use |
|---|---|
| 9092 | Plaintext inside the VPC (avoid for real data) |
| 9094 | TLS |
| 9096 | SASL/SCRAM over TLS, password in Secrets Manager |
| 9098 | IAM access control over TLS |

---

## 5. Building the Cluster in Terraform

Use the newest Kafka version that `aws kafka list-kafka-versions` shows as ACTIVE in your region. This example uses 3.7.x.

```hcl
resource "aws_msk_configuration" "payments" {
  name           = "payments-events-config"
  kafka_versions = ["3.7.x"]

  server_properties = <<-PROPERTIES
    auto.create.topics.enable=false
    default.replication.factor=3
    min.insync.replicas=2
    unclean.leader.election.enable=false
    log.retention.hours=168
  PROPERTIES
}

resource "aws_msk_cluster" "payments" {
  cluster_name           = "payments-events"
  kafka_version          = "3.7.x"
  number_of_broker_nodes = 3
  enhanced_monitoring    = "PER_BROKER"

  broker_node_group_info {
    instance_type   = "kafka.m7g.large"
    client_subnets  = var.private_subnet_ids
    security_groups = [var.msk_security_group_id]

    storage_info {
      ebs_storage_info {
        volume_size = 1000
      }
    }
  }

  client_authentication {
    sasl {
      iam = true
    }
  }

  encryption_info {
    encryption_in_transit {
      client_broker = "TLS"
      in_cluster    = true
    }
  }

  configuration_info {
    arn      = aws_msk_configuration.payments.arn
    revision = aws_msk_configuration.payments.latest_revision
  }
}
```

*Creating a cluster takes a while, often 20 minutes or more. Plan it outside a deploy window.*

- **auto.create.topics.enable=false:** stops a typo in a topic name from silently creating a new topic, the exact way Prisha's old cluster got a 30 day topic.
- **default.replication.factor=3 and min.insync.replicas=2:** three copies, and a write is only accepted when at least two are in sync.
- **unclean.leader.election.enable=false:** never promote an out of date replica to leader, because that can lose acknowledged records.
- **enhanced_monitoring = PER_BROKER:** adds per broker metrics such as UnderReplicatedPartitions.

Add storage auto scaling with Application Auto Scaling on the `kafka:broker-storage:VolumeSize` dimension, so disks grow before they fill. Storage can grow but never shrink.

---

## 6. Connecting and Creating Topics

```bash
aws kafka get-bootstrap-brokers \
  --cluster-arn arn:aws:kafka:ap-south-1:123456789012:cluster/payments-events/7c1e9a2b-4d3f-4a8e-b6c5-2f1d0e9a8b7c-2 \
  --region ap-south-1
```

```plaintext
{
    "BootstrapBrokerStringSaslIam": "b-1.paymentsevents.x7k2qa.c2.kafka.ap-south-1.amazonaws.com:9098,b-2.paymentsevents.x7k2qa.c2.kafka.ap-south-1.amazonaws.com:9098,b-3.paymentsevents.x7k2qa.c2.kafka.ap-south-1.amazonaws.com:9098"
}
```

Kafka command line tools need a small properties file for IAM authentication, plus the `aws-msk-iam-auth` library on their classpath.

```plaintext
security.protocol=SASL_SSL
sasl.mechanism=AWS_MSK_IAM
sasl.jaas.config=software.amazon.msk.auth.iam.IAMLoginModule required;
sasl.client.callback.handler.class=software.amazon.msk.auth.iam.IAMClientCallbackHandler
```

*client.properties*

```bash
BS="b-1.paymentsevents.x7k2qa.c2.kafka.ap-south-1.amazonaws.com:9098"

kafka-topics.sh --bootstrap-server "$BS" --command-config client.properties \
  --create --topic payment-events --partitions 12 --replication-factor 3

kafka-topics.sh --bootstrap-server "$BS" --command-config client.properties \
  --describe --topic payment-events
```

The describe output below is trimmed to the first three partitions. Leaders are spread over brokers 1, 2 and 3, and every ISR has all three copies, which is what a healthy topic looks like.

```plaintext
Created topic payment-events.
Topic: payment-events	TopicId: 3bKx9cTqRZqvYk1nH2a8Fw	PartitionCount: 12	ReplicationFactor: 3	Configs: min.insync.replicas=2
	Topic: payment-events	Partition: 0	Leader: 2	Replicas: 2,3,1	Isr: 2,3,1
	Topic: payment-events	Partition: 1	Leader: 3	Replicas: 3,1,2	Isr: 3,1,2
	Topic: payment-events	Partition: 2	Leader: 1	Replicas: 1,2,3	Isr: 1,2,3
```

With IAM access control, permissions are normal IAM policies on cluster, topic and group ARNs. This one lets the settlement service read the topic as its consumer group.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": ["kafka-cluster:Connect"],
      "Resource": "arn:aws:kafka:ap-south-1:123456789012:cluster/payments-events/*"
    },
    {
      "Effect": "Allow",
      "Action": ["kafka-cluster:DescribeTopic", "kafka-cluster:ReadData"],
      "Resource": "arn:aws:kafka:ap-south-1:123456789012:topic/payments-events/*/payment-events"
    },
    {
      "Effect": "Allow",
      "Action": ["kafka-cluster:DescribeGroup", "kafka-cluster:AlterGroup"],
      "Resource": "arn:aws:kafka:ap-south-1:123456789012:group/payments-events/*/settlement"
    }
  ]
}
```

---

## 7. Writing Safely: acks, Replicas and ISR

For money, a record must survive a broker failure the moment the producer is told it was written.

![Write path for one record. The producer, with acks set to all and idempotence on, sends to the leader of partition 4 on Broker 1, highlighted in yellow, which writes the record. Two followers side by side, on Broker 2 and Broker 3, copy the record. Only then is a black node reached: the ack is sent to the producer once at least 2 in-sync copies exist.](../images/aws-kafka-msk/1796023609835-737571212.png)

*With acks=all and min.insync.replicas=2, an acknowledged record already exists on at least two brokers.*

If only one replica is in sync, the leader rejects the write with `NotEnoughReplicas` instead of accepting it unsafely. The producer retries, and with idempotence on, retries never create duplicates. Here is a Python producer using IAM through the `aws-msk-iam-sasl-signer-python` package.

```python
import json

from aws_msk_iam_sasl_signer import MSKAuthTokenProvider
from confluent_kafka import Producer

BOOTSTRAP = "b-1.paymentsevents.x7k2qa.c2.kafka.ap-south-1.amazonaws.com:9098"


def oauth_cb(config):
    token, expiry_ms = MSKAuthTokenProvider.generate_auth_token("ap-south-1")
    return token, expiry_ms / 1000


producer = Producer({
    "bootstrap.servers": BOOTSTRAP,
    "security.protocol": "SASL_SSL",
    "sasl.mechanism": "OAUTHBEARER",
    "oauth_cb": oauth_cb,
    "acks": "all",
    "enable.idempotence": True,
})

event = {"merchant_id": "M-48213", "payment_id": "pay_9QX2L7", "amount_paise": 129900, "status": "CAPTURED"}
producer.produce("payment-events", key=event["merchant_id"], value=json.dumps(event))
producer.flush(10)
```

*Keying by merchant ID keeps every event for one merchant in order on one partition.*

---

## 8. Consumer Lag and Monitoring

Lag is the gap between the newest offset in a partition and the offset a group has processed. It is the single most useful number in Kafka operations.

```bash
kafka-consumer-groups.sh --bootstrap-server "$BS" --command-config client.properties \
  --describe --group settlement
```

Trimmed output from Prisha's cluster during a slow database night; your offsets will differ.

```plaintext
GROUP       TOPIC           PARTITION  CURRENT-OFFSET  LOG-END-OFFSET  LAG    CONSUMER-ID                         HOST         CLIENT-ID
settlement  payment-events  0          8812044         8812051         7      settle-1-5f2c9b1e-0d4a-4c11-9e3b   /10.0.12.41  settle-1
settlement  payment-events  1          8790233         8790240         7      settle-1-5f2c9b1e-0d4a-4c11-9e3b   /10.0.12.41  settle-1
settlement  payment-events  2          8801977         8843520         41543  settle-2-a8e1d7c4-2b6f-4f90-8d1a   /10.0.13.17  settle-2
```

Partition 2 is 41,543 records behind while the others are almost caught up, which points at one slow consumer instance rather than the cluster.

| MSK metric (AWS/Kafka) | What it tells you | Alarm when |
|---|---|---|
| KafkaDataLogsDiskUsed | Percent of broker data disk used | Above 75% |
| MaxOffsetLag and EstimatedMaxTimeLag | Worst lag of a consumer group | Growing for 10 minutes |
| UnderReplicatedPartitions | Partitions missing an in-sync copy | Above 0 for 5 minutes |
| OfflinePartitionsCount | Partitions with no leader | Above 0 at all |
| CpuUser plus CpuSystem | Broker CPU load | Above 60% sustained |

> 💡 **The real fix for Prisha's outage**
> 
> The crash was a full disk, but the root causes were weaker: a topic created by accident, only two copies, nobody alerted before 100%, and no disk growth. On MSK each one has an answer: auto topic creation off, three copies with min.insync.replicas=2, an alarm on KafkaDataLogsDiskUsed at 75%, and storage auto scaling.

---

## 9. Myths and Beginner Mistakes

**✅ Pros**

- Reality: MSK runs real Apache Kafka, so existing clients and tools work unchanged.
- Reality: AWS runs the brokers, but you still design topics, partitions and retention.
- Reality: acks=all only protects data when min.insync.replicas is at least 2.
- Reality: MSK Serverless only supports IAM authentication.

**❌ Cons**

- Myth: MSK is an AWS rewrite that needs special client libraries for everything.
- Myth: a managed cluster means you never think about capacity again.
- Myth: acks=all is safe on its own, whatever the other settings are.
- Myth: every MSK cluster type supports every authentication method.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Replication factor 2 in production | One broker failure leaves a single copy | Use 3 copies and min.insync.replicas=2 |
| Leaving auto topic creation on | Typos create topics with default settings | Create topics through code review |
| Too few partitions | Consumers cannot scale beyond the partition count | Plan partitions for peak consumer count |
| No alarm on disk usage | A broker fills and goes offline | Alarm at 75% and enable storage auto scaling |
| Using port 9092 plaintext | Payment data crosses the network unencrypted | Use TLS with IAM on 9098 |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| MSK or Kinesis? | Existing Kafka code, Connect and skills point to MSK; AWS native simple streams point to Kinesis |
| What does AWS manage in MSK, and what do you? | AWS: brokers, patching, metadata layer. You: topics, partitions, clients, capacity |
| How do you avoid losing acknowledged writes? | RF 3, min.insync.replicas 2, acks=all, idempotence, unclean election off |
| Consumer lag is rising. How do you debug it? | kafka-consumer-groups per partition, one partition or all, consumer errors, rebalances |
| How do clients authenticate? | IAM on 9098, SASL/SCRAM on 9096, mutual TLS on 9094 |

#### A weak answer and a strong one

> MSK is managed Kafka on AWS. It is scalable and reliable so we do not lose data.

> MSK runs real Apache Kafka, so our clients and connectors moved without code changes. AWS handles brokers and patching; we still own topic design and capacity. For payments we use three brokers in three AZs, replication factor 3, min.insync.replicas 2 and acks=all with idempotence. We alarm on disk usage, under replicated partitions and consumer lag, because our last self managed outage started with a broker disk filling up silently.

The strong answer separates what AWS does from what the team still owns, explains durability settings by name, and connects them to a real failure.

---

## 11. Try This Today

You can learn every Kafka command locally for free before spending anything on MSK.

1. Start a single node Kafka in KRaft mode: `docker run -d --name kafka -p 9092:9092 apache/kafka:3.9.0`.
2. Create a topic: `docker exec kafka /opt/kafka/bin/kafka-topics.sh --bootstrap-server localhost:9092 --create --topic payment-events --partitions 3`.
3. Produce a few lines with `kafka-console-producer.sh` and read them with `kafka-console-consumer.sh --group practice --from-beginning`.
4. Stop the consumer, produce ten more lines, and run `kafka-consumer-groups.sh --describe --group practice` to see LAG appear.
5. Optionally, with free tier credits, create an MSK Serverless cluster in the console, note its IAM bootstrap endpoint on port 9098, and delete it within the hour.

---

## 12. Key Takeaways

Prisha moved the payment topics to MSK over six weeks, using MirrorMaker 2 on MSK Connect to copy data while services switched one at a time. Four months later a broker was replaced by AWS during a hardware issue, the ISR shrank to two copies and grew back to three, and not a single settlement was delayed. The two engineers who used to babysit Kafka now spend that time on the payments platform itself.

- MSK runs real Apache Kafka on AWS, so Kafka clients, tools and connectors work unchanged.
- AWS manages brokers, patching and the metadata layer; you own topics, partitions, clients and capacity.
- Spread brokers over three AZs and use replication factor 3 with min.insync.replicas 2 and acks=all.
- Authenticate with IAM on port 9098 and keep auto topic creation off.
- Alarm on disk usage, under replicated partitions and consumer lag, and enable storage auto scaling.
- Next up is **Step Functions**, which coordinates services and Lambda functions into reliable, visible workflows.
