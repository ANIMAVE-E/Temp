# Amazon MQ

*AWS › Messaging & Event-Driven Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-amazon-mq

Nitya was the platform engineer at a logistics company in Pune that moved about 60,000 parcels a day for online sellers. Every scan at every hub, from pickup to out for delivery, became a message on an Apache ActiveMQ broker running on two old virtual machines in a rented data centre. Around 40 Java services talked to that broker through JMS, the standard Java messaging API, and some of that code was eleven years old.

The company had decided to move everything to AWS within a quarter. The first estimate for the messaging layer was scary: rewrite all 40 services to use Amazon SQS, about six months of work. Then, two weeks into planning, the old broker ran out of disk on a Saturday evening. It stopped accepting messages for 2 hours and 10 minutes, about 18,000 tracking updates were delayed, and customer care took over 900 calls asking where parcels were. Nitya needed a broker that would not fall over, and the business could not wait six months for it.

![Map of this topic. At the top is a black header node, Amazon MQ, pointing to six parts. What it is, a managed broker. Two engines, ActiveMQ and RabbitMQ. High availability, active and standby. Creating a broker, with the CLI and Terraform. Watching it, CloudWatch alarms. Interview questions, MQ versus SQS.](../images/aws-amazon-mq/1796023170870-619752385.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Amazon MQ Actually Is

> 💡 **In one line**
> 
> Amazon MQ is a managed message broker service on AWS that runs Apache ActiveMQ or RabbitMQ for you, so applications that already use standard messaging protocols like JMS, AMQP, MQTT, STOMP or OpenWire can move to the cloud without rewriting their messaging code.

A **message broker** is a server that sits between applications. A producer sends a message to a named **queue** or **topic**, the broker stores it, and consumers pick it up when they are ready. This lets services talk without waiting on each other.

Amazon MQ does not invent a new API. It runs the same open source broker software your apps already know. AWS takes care of provisioning the instances, installing the broker, patching it during a weekly maintenance window, storing messages durably and failing over to a standby. You still choose the instance size and manage queues, users and configuration.

> SQS asks you to change your code to fit AWS. Amazon MQ lets AWS fit around the code you already have.

---

## 2. The Two Engines: ActiveMQ and RabbitMQ

When you create a broker you pick one engine. Pick the one your applications already use.

|  | ActiveMQ (Classic) on Amazon MQ | RabbitMQ on Amazon MQ |
|---|---|---|
| Typical users | Java apps using JMS, older enterprise systems | Apps using AMQP 0-9-1 clients in Python, Node.js, Go, .NET |
| Protocols | OpenWire, AMQP 1.0, STOMP, MQTT, WebSocket | Mainly AMQP 0-9-1 over TLS |
| High availability mode | Active and standby pair across two AZs | Three node cluster across three AZs |
| Storage | Amazon EFS (durable, needed for active and standby) or EBS (single instance, faster) | EBS volumes on each node |
| Web console | ActiveMQ web console on port 8162 | RabbitMQ management UI over HTTPS |
| Configuration | XML configuration with revisions | Policies and parameters, plus a small config file |

Both engines give you queues for point to point work and topics or exchanges for publish and subscribe. Nitya's services used JMS, so ActiveMQ was the obvious choice.

---

## 3. How High Availability Works

A **single instance** broker runs in one Availability Zone. It is fine for development, but if that instance or AZ has a problem, messaging stops. For production, ActiveMQ brokers use the **active and standby** mode, and RabbitMQ brokers use a three node **cluster**.

![Active and standby architecture from top to bottom. 40 JMS Java services in private subnets connect using a failover URL, highlighted in yellow, that lists both broker endpoints. Below, side by side, are the active broker in AZ ap-south-1a, highlighted in yellow and taking all traffic, and the standby broker in AZ ap-south-1b, which waits. Both connect down to a black node, shared Amazon EFS storage, so messages survive a failover.](../images/aws-amazon-mq/1796023171572-469721757.png)

*Only one broker serves traffic at a time. Both use the same storage, so a failover does not lose stored messages.*

The active broker writes every persistent message to Amazon EFS. The standby keeps trying to take the lock on the same storage and stays idle until it can. If the active broker fails, or AWS reboots it during maintenance, the standby takes the lock and starts serving within about a minute or two. Clients that use the **failover transport** simply reconnect to whichever broker answers.

```plaintext
spring.activemq.broker-url=failover:(ssl://b-3f2a91c4-1.mq.ap-south-1.amazonaws.com:61617,ssl://b-3f2a91c4-2.mq.ap-south-1.amazonaws.com:61617)?randomize=false
spring.activemq.user=app
spring.activemq.password=${MQ_PASSWORD}
```

*A Spring Boot application.properties. For Nitya's services, this one setting was almost the entire code change.*

> **Note**
> 
> If a client is given only one endpoint instead of the failover URL, it works perfectly until the first maintenance window, and then it stays disconnected. Always use both endpoints with the failover transport.

---

## 4. Creating a Broker From the CLI

Most teams build brokers with Terraform, but the CLI shows every important setting clearly. This creates a private ActiveMQ broker in two subnets of a Mumbai region VPC.

```bash
aws mq create-broker \
  --broker-name parcel-events \
  --engine-type ACTIVEMQ \
  --engine-version 5.18 \
  --host-instance-type mq.m5.large \
  --deployment-mode ACTIVE_STANDBY_MULTI_AZ \
  --storage-type EFS \
  --no-publicly-accessible \
  --auto-minor-version-upgrade \
  --subnet-ids subnet-0a1b2c3d4e5f60718 subnet-0b2c3d4e5f6071829 \
  --security-groups sg-0c3d4e5f607182930 \
  --logs General=true,Audit=true \
  --users Username=app,Password="$MQ_PASSWORD",ConsoleAccess=true \
  --region ap-south-1
```

*Two subnets in different AZs are required for active and standby. The password must be at least 12 characters.*

- **--deployment-mode:** `SINGLE_INSTANCE` or `ACTIVE_STANDBY_MULTI_AZ` for ActiveMQ, and `SINGLE_INSTANCE` or `CLUSTER_MULTI_AZ` for RabbitMQ.
- **--no-publicly-accessible:** keeps the broker inside the VPC. Only resources that pass the security group can reach it.
- **--logs:** sends general and audit logs to CloudWatch Logs, which you will want during any incident.
- **--auto-minor-version-upgrade:** lets AWS apply minor engine versions during the maintenance window.

The call returns at once, but the broker takes several minutes to build. The output below is from the AWS CLI v2; your IDs will differ.

```plaintext
{
    "BrokerArn": "arn:aws:mq:ap-south-1:123456789012:broker:parcel-events:b-3f2a91c4-7d2e-4b8a-9c1f-5e6d7a8b9c0d",
    "BrokerId": "b-3f2a91c4-7d2e-4b8a-9c1f-5e6d7a8b9c0d"
}
```

#### Getting the endpoints

```bash
aws mq describe-broker \
  --broker-id b-3f2a91c4-7d2e-4b8a-9c1f-5e6d7a8b9c0d \
  --query 'BrokerInstances[0].Endpoints' \
  --region ap-south-1
```

*Each broker instance has its own list of endpoints, one per protocol.*

```plaintext
[
    "ssl://b-3f2a91c4-7d2e-4b8a-9c1f-5e6d7a8b9c0d-1.mq.ap-south-1.amazonaws.com:61617",
    "amqp+ssl://b-3f2a91c4-7d2e-4b8a-9c1f-5e6d7a8b9c0d-1.mq.ap-south-1.amazonaws.com:5671",
    "stomp+ssl://b-3f2a91c4-7d2e-4b8a-9c1f-5e6d7a8b9c0d-1.mq.ap-south-1.amazonaws.com:61614",
    "mqtt+ssl://b-3f2a91c4-7d2e-4b8a-9c1f-5e6d7a8b9c0d-1.mq.ap-south-1.amazonaws.com:8883",
    "wss://b-3f2a91c4-7d2e-4b8a-9c1f-5e6d7a8b9c0d-1.mq.ap-south-1.amazonaws.com:61619"
]
```

Those ports matter for your security group: 61617 for OpenWire (what JMS clients use), 5671 for AMQP, 61614 for STOMP, 8883 for MQTT, 61619 for secure WebSocket and 8162 for the web console. Open only the ones your apps actually use, and only from your application security group.

---

## 5. The Same Broker in Terraform

In Nitya's team every resource lives in Terraform, so the broker is reviewed in a pull request like any other change.

```hcl
resource "aws_mq_broker" "parcel_events" {
  broker_name                = "parcel-events"
  engine_type                = "ActiveMQ"
  engine_version             = "5.18"
  host_instance_type         = "mq.m5.large"
  deployment_mode            = "ACTIVE_STANDBY_MULTI_AZ"
  storage_type               = "efs"
  publicly_accessible        = false
  auto_minor_version_upgrade = true
  subnet_ids                 = var.private_subnet_ids
  security_groups            = [var.mq_security_group_id]

  user {
    username       = "app"
    password       = var.mq_app_password
    console_access = true
  }

  logs {
    general = true
    audit   = true
  }

  maintenance_window_start_time {
    day_of_week = "SUNDAY"
    time_of_day = "21:30"
    time_zone   = "UTC"
  }
}
```

*21:30 UTC on Sunday is 3 AM on Monday in India, the quietest hour for parcel scans.*

Keep the password in a sensitive variable fed from AWS Secrets Manager or your CI secret store, never in the file. Changing `host_instance_type` later is allowed, but it reboots the broker, so plan it like any maintenance.

---

## 6. Sending a Test Message

Before switching 40 services, Nitya tested the broker from a small EC2 instance in the same VPC using Python and the `stomp.py` library over STOMP with TLS.

```python
import json
import os

import stomp

HOST = "b-3f2a91c4-7d2e-4b8a-9c1f-5e6d7a8b9c0d-1.mq.ap-south-1.amazonaws.com"
PORT = 61614

conn = stomp.Connection([(HOST, PORT)])
conn.set_ssl(for_hosts=[(HOST, PORT)])
conn.connect("app", os.environ["MQ_PASSWORD"], wait=True)

event = {"awb": "PNQ7781203", "status": "OUT_FOR_DELIVERY", "hub": "Hadapsar"}
conn.send(destination="/queue/parcel.scans", body=json.dumps(event), headers={"persistent": "true"})
print("sent", event["awb"])
conn.disconnect()
```

*The persistent header tells ActiveMQ to store the message on disk, so it survives a restart or failover.*

```plaintext
sent PNQ7781203
```

Then the ActiveMQ web console on port 8162 showed the `parcel.scans` queue with 1 message pending and 0 consumers. Seeing the message arrive through a different protocol from the one the Java apps use is a nice proof that the broker translates between protocols for you.

---

## 7. Watching the Broker in CloudWatch

Amazon MQ publishes metrics in the `AWS/AmazonMQ` namespace. These are the ones worth alarms.

| Metric | What it tells you | Typical alarm |
|---|---|---|
| StorePercentUsage | How full the persistent message store is | Above 70% for 5 minutes |
| HeapUsage | JVM heap used by the ActiveMQ broker | Above 80% for 10 minutes |
| CpuUtilization | CPU on the broker instance | Above 75% for 15 minutes |
| QueueSize (per queue) | Messages waiting with no consumer yet | Growing steadily for 10 minutes |
| ConsumerCount (per queue) | Connected consumers on a queue | Drops to 0 on a critical queue |

```bash
aws cloudwatch put-metric-alarm \
  --alarm-name parcel-events-store-70 \
  --namespace AWS/AmazonMQ \
  --metric-name StorePercentUsage \
  --dimensions Name=Broker,Value=parcel-events-1 \
  --statistic Maximum \
  --period 300 \
  --evaluation-periods 1 \
  --threshold 70 \
  --comparison-operator GreaterThanThreshold \
  --alarm-actions arn:aws:sns:ap-south-1:123456789012:platform-oncall \
  --region ap-south-1
```

*For an active and standby pair the two instances appear as parcel-events-1 and parcel-events-2. Alarm on both.*

That one alarm is the exact warning Nitya never had on the old VMs. A store that fills up is usually a consumer that stopped, and now someone hears about it at 70%, not at 100%.

---

## 8. Amazon MQ Compared With SQS and SNS

|  | Amazon MQ | Amazon SQS | Amazon SNS |
|---|---|---|---|
| API | Standard protocols: JMS, AMQP, MQTT, STOMP | AWS API and SDKs | AWS API and SDKs |
| Servers | You choose broker instance size | Fully serverless | Fully serverless |
| Scaling | Scale up the instance or add brokers | Automatic and practically unlimited | Automatic |
| Pricing | Per broker hour plus storage | Per request | Per publish and delivery |
| Best for | Moving existing broker based apps to AWS | New apps that need a work queue | New apps that need fan out |

![Decision flow. A yellow diamond asks, does the app already speak JMS, AMQP, MQTT or STOMP? If yes, a black node: Amazon MQ, keep the code and move the broker. If no, for a new app, a white diamond asks, do many readers need to replay a stream? If yes, Kinesis or MSK for retained, ordered streams. If no, SQS and SNS for serverless queues and fan out.](../images/aws-amazon-mq/1796023172309-405389845.png)

*A simple way to choose. For a brand new service, SQS and SNS are usually cheaper and simpler.*

> 💡 **Why not just use SQS?**
> 
> For a new service you probably should. Amazon MQ exists for the case Nitya faced: dozens of working services built on a broker protocol. Rewriting them costs months and adds risk, while moving the broker costs a configuration change. Many teams migrate with Amazon MQ first and move individual services to SQS later, one at a time.

---

## 9. Myths and Beginner Mistakes

**✅ Pros**

- Reality: Amazon MQ is a managed broker, but you still pick and size instances and watch metrics.
- Reality: an active and standby pair fails over automatically when clients use the failover URL.
- Reality: it is a migration friendly service; for new designs SQS, SNS or EventBridge are often simpler.
- Reality: RabbitMQ and ActiveMQ both run on Amazon MQ, each with its own HA model.

**❌ Cons**

- Myth: Amazon MQ is serverless and scales on its own like SQS.
- Myth: a broker in one AZ is good enough for production.
- Myth: every new event driven app on AWS should start with Amazon MQ.
- Myth: Amazon MQ only supports ActiveMQ.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Giving clients a single endpoint | Apps stay disconnected after a failover or patch reboot | Use the failover transport with both endpoints |
| Making the broker publicly accessible | Broker ports are exposed to the internet | Keep it private and allow only app security groups |
| Sending non persistent messages for important data | Messages vanish on restart | Set persistent delivery for business events |
| No alarm on StorePercentUsage | Store fills and producers block | Alarm at 70% and check consumers |
| Using a t3.micro in production | Low CPU and memory cause slow delivery | Use an mq.m5 class instance and load test |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| When would you choose Amazon MQ over SQS? | Existing apps on JMS, AMQP, MQTT or STOMP; avoid a rewrite |
| How does ActiveMQ high availability work on Amazon MQ? | Active and standby in two AZs, shared EFS, failover transport in clients |
| What happens during the maintenance window? | Brokers reboot for patches; the pair fails over, so clients must reconnect |
| How would you secure a broker? | Private subnets, security groups on exact ports, TLS, secrets for passwords, audit logs |
| Which metrics would you alarm on? | StorePercentUsage, HeapUsage, CpuUtilization, QueueSize, ConsumerCount |

#### A weak answer and a strong one

> Amazon MQ is the AWS message queue service, it is like SQS but for ActiveMQ.

> Amazon MQ is a managed broker running ActiveMQ or RabbitMQ. I would pick it when existing services already speak JMS or AMQP, because the migration becomes a configuration change instead of a rewrite. In production I run ActiveMQ as an active and standby pair across two AZs on EFS, give clients a failover URL, keep the broker private, and alarm on StorePercentUsage. For brand new services I would still lean towards SQS and SNS.

The strong answer explains when to use it, how it stays available, how it is operated and when not to use it. That last part shows judgement.

---

## 11. Try This Today

You can practise most of this for free on your laptop, then try the managed version for less than an hour.

1. Run ActiveMQ locally with Docker: `docker run -d --name amq -p 61613:61613 -p 8161:8161 apache/activemq-classic:5.18.6`.
2. Open the web console at `http://localhost:8161` (default login admin and admin in this image) and create a queue called `parcel.scans`.
3. Adapt the Python example above to use port 61613 without `set_ssl`, send five messages and watch the queue count rise.
4. If you have free tier credits, create a single instance `mq.t3.micro` ActiveMQ broker in the console, note its endpoints and ports, then delete it the same day.
5. Write down which CloudWatch metrics you would alarm on and why.

---

## 12. Key Takeaways

Nitya's team moved all 40 services in three weeks, not six months. The code change was the broker URL and a password from Secrets Manager. The first Sunday maintenance window passed with a 40 second failover that nobody outside the team noticed, and the StorePercentUsage alarm has since caught two stuck consumers long before any parcel update was late.

- Amazon MQ is a managed broker that runs ActiveMQ or RabbitMQ with standard protocols.
- Its main job is moving existing broker based applications to AWS without a rewrite.
- Use active and standby (ActiveMQ) or a three node cluster (RabbitMQ) for production.
- Clients must use the failover URL so they survive failovers and maintenance reboots.
- Keep brokers private, open only the ports you use, and alarm on store, heap, CPU and queue size.
- Next up is **Kinesis**, which handles a different shape of problem: high volume event streams that many consumers read and replay.
