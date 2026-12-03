# Fault Tolerance

*AWS › AWS Best Practices*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-fault-tolerance

Aryan was a platform engineer at a movie and live event ticketing startup in Pune. The checkout service ran on nine EC2 instances behind an Application Load Balancer, spread across two Availability Zones. The team was proud of that setup and called it highly available. Then, ten minutes into the on sale of a sold out stand up comedy tour, the single MySQL database on Amazon RDS lost its underlying host.

RDS did recover the instance on its own, but it was a Single AZ deployment, so recovery took 26 minutes. During that time every checkout instance retried every failed query immediately, in a tight loop, with no timeout. Connection pools filled up, the load balancer marked healthy instances as unhealthy, and the whole site went down, not just checkout. About 4,300 people abandoned their carts, roughly ₹14 lakh of ticket sales were lost, and a few hundred customers were charged by the payment gateway without getting a ticket. The servers were redundant. The system was not fault tolerant. This lesson is about that difference.

![Map of this topic. A black header node labelled Fault Tolerance points to six parts. What it really means: keep serving through failure. Failure domains: instance, AZ and Region. Redundant layers: ALB, ASG and Multi AZ RDS. Retries and queues: timeouts, backoff and SQS. Testing failure: AWS FIS experiments. Interview questions: what they really ask.](../images/aws-fault-tolerance/1796023838990-383913941.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Fault Tolerance Actually Means

> 💡 **In one line**
> 
> Fault tolerance is the ability of a system to keep working correctly, with no visible outage and no lost data, when one or more of its components fail.

High availability, from the previous topic, keeps downtime short; a failover may still cause a one minute blip. Fault tolerance aims for users not noticing at all. Most AWS designs are fault tolerant at some layers, such as storage and load balancing, and highly available at others, such as a database failover that pauses writes briefly.

| Property | Question it answers | Typical AWS example |
|---|---|---|
| High availability | How quickly do we come back? | RDS Multi AZ failover in one to two minutes |
| Fault tolerance | Do users notice the failure at all? | ALB keeps routing to the healthy AZs when one AZ fails |
| Durability | Is the data still there? | S3 stores objects across at least three AZs |
| Disaster recovery | Can we rebuild after a big event? | Restore into another Region from backups |

---

## 2. Failure Domains on AWS

A **failure domain** is a group of things that can fail together. Designing for fault tolerance starts with naming your failure domains and making sure no single one can take you down.

- **A single instance or container:** fails often enough to plan for daily: hardware faults, out of memory kills, scheduled retirement.
- **An Availability Zone:** is one or more data centres with independent power, cooling and networking. ap-south-1 (Mumbai) has three. Production should span at least two, ideally three.
- **A Region:** failing as a whole is very rare. Protecting against it is disaster recovery, covered in Backup and Recovery.
- **A dependency:** such as a payment gateway or another team's API, is the failure domain engineers forget most often.

AWS describes a useful idea called **static stability**: a system should keep working through a failure without needing to make changes, such as launching new instances, at the moment of failure. If you need six instances to handle peak traffic, run nine across three AZs, three in each. Losing a whole AZ leaves six, which is still enough, even if the control plane is slow to launch replacements.

> **Note**
> 
> An EC2 instance, an EBS volume and a NAT gateway live in one AZ. S3, DynamoDB, SQS and Lambda spread across AZs for you. Zonal services are where you must add redundancy yourself.

---

## 3. Redundancy at Every Layer

This is the architecture Aryan rebuilt after the incident. Each layer can lose one AZ and keep serving.

![Fault tolerant checkout architecture from top to bottom. Users, a black node, send ticket booking requests to an Application Load Balancer with nodes in three AZs, highlighted in yellow. The load balancer sends traffic to three groups of three checkout instances each, in ap-south-1a, ap-south-1b and ap-south-1c. All three groups connect to the RDS primary in ap-south-1a, highlighted in yellow, which keeps a synchronous copy on an RDS standby in ap-south-1b that takes over on failure.](../images/aws-fault-tolerance/1796023841244-434340677.png)

*Every layer has a spare in another AZ, and the load balancer only routes to healthy targets.*

| Layer | Fault tolerant choice | What happens when one part fails |
|---|---|---|
| Load balancing | ALB or NLB enabled in three AZs | Traffic shifts to healthy targets in the other AZs |
| Compute | Auto Scaling group across three subnets, ELB health checks | Unhealthy instances are replaced automatically |
| Relational database | RDS Multi AZ or Aurora with a replica in another AZ | Standby is promoted and the DNS endpoint moves to it |
| Key value data | DynamoDB | Data is replicated across three AZs with no setup |
| Objects and files | S3 Standard, EFS Regional | Stored redundantly across multiple AZs |
| Block storage | EBS plus snapshots | EBS is replicated only inside one AZ, so snapshot it |
| Async work | SQS with a dead letter queue | Messages wait safely until a worker can process them |

#### The Terraform Aryan wrote

```hcl
resource "aws_autoscaling_group" "checkout" {
  name                      = "checkout-asg"
  min_size                  = 9
  max_size                  = 18
  desired_capacity          = 9
  vpc_zone_identifier       = [aws_subnet.app_a.id, aws_subnet.app_b.id, aws_subnet.app_c.id]
  target_group_arns         = [aws_lb_target_group.checkout.arn]
  health_check_type         = "ELB"
  health_check_grace_period = 120

  launch_template {
    id      = aws_launch_template.checkout.id
    version = "$Latest"
  }
}

resource "aws_db_instance" "checkout" {
  identifier                  = "checkout-db"
  engine                      = "mysql"
  engine_version              = "8.0"
  instance_class              = "db.r6g.large"
  allocated_storage           = 100
  multi_az                    = true
  username                    = "app"
  manage_master_user_password = true
  backup_retention_period     = 7
  deletion_protection         = true
}
```

*`health_check_type = "ELB"` makes the Auto Scaling group replace instances that fail the load balancer health check, not just ones whose hardware fails. `multi_az = true` keeps a synchronous standby in a second AZ.*

The default Auto Scaling health check only looks at EC2 status checks, which a hung Java process still passes. With ELB health checks, an instance that fails the target group's health check is replaced. Nine instances across three subnets gives three per AZ, following static stability.

---

## 4. Turning On and Testing RDS Multi AZ

Converting to Multi AZ builds the standby from a snapshot in the background, so do it in a quiet hour.

```bash
aws rds modify-db-instance \
  --db-instance-identifier checkout-db \
  --multi-az \
  --apply-immediately

aws rds describe-db-instances \
  --db-instance-identifier checkout-db \
  --query "DBInstances[0].[MultiAZ,AvailabilityZone,SecondaryAvailabilityZone]" \
  --output text
```

*Turn on Multi AZ, then confirm where the primary and standby live.*

```plaintext
True	ap-south-1a	ap-south-1b
```

Then the team forced a failover in staging to see how the app behaves.

```bash
aws rds reboot-db-instance \
  --db-instance-identifier checkout-db-staging \
  --force-failover

aws rds describe-events \
  --source-identifier checkout-db-staging \
  --source-type db-instance \
  --duration 30 \
  --query "Events[].[Date,Message]" \
  --output text
```

*Force a failover, then read the RDS event log for the last 30 minutes.*

```plaintext
2026-11-18T10:02:11.512Z	Multi-AZ instance failover started.
2026-11-18T10:02:49.236Z	DB instance restarted
2026-11-18T10:03:09.874Z	Multi-AZ instance failover completed.
```

This is Aryan's staging event log; your timings will differ. A Multi AZ DB instance usually fails over in one to two minutes. The endpoint name stays the same while RDS points its DNS at the new primary, so apps must not cache DNS for long.

---

## 5. Fault Tolerance in Your Code

Redundancy is useless if the application turns one failure into a storm. Aryan's outage spread because of no timeouts, immediate retries and no idempotency.

- **Timeouts:** every network call needs connect and read timeouts, or threads wait forever and the pool runs dry.
- **Backoff and jitter:** wait longer after each failure and add randomness, so clients do not retry at the same instant.
- **Idempotency:** a retried request must not repeat the side effect, so send an idempotency key with payments.
- **Circuit breakers:** after repeated failures, fail fast for a short while to give the dependency room to recover.

```python
import random
import time
import uuid

import requests

GATEWAY_URL = "https://payments.example.com/v1/charges"


def charge(order_id, amount_paise, attempts=3):
    key = str(uuid.uuid5(uuid.NAMESPACE_URL, order_id))
    for attempt in range(attempts):
        try:
            resp = requests.post(
                GATEWAY_URL,
                json={"order_id": order_id, "amount": amount_paise},
                headers={"Idempotency-Key": key},
                timeout=(2, 5),
            )
            if resp.status_code < 500:
                return resp
        except requests.exceptions.RequestException:
            pass
        backoff = 0.2 * (2 ** attempt)
        time.sleep(random.uniform(0, backoff))
    return None
```

*A payment call with a timeout, at most three attempts, exponential backoff with full jitter and a stable idempotency key per order.*

The key comes from the order ID, so every retry sends the same key and the gateway charges at most once. AWS SDKs already retry their own calls; boto3 offers `standard` and `adaptive` retry modes through `botocore.config.Config`.

![Retry and queue flow in two rows. First row, left to right: checkout calls the payment gateway with a 2 second timeout and an idempotency key. The call fails with a timeout or a 5xx error. The app retries with backoff, waiting 0.2, 0.4 and 0.8 seconds plus jitter, highlighted in yellow. Second row: if it is still failing, the order is parked in SQS. A worker retries later with a visibility timeout of 60 seconds. After 5 receives the message moves to a dead letter queue, shown as the black final node.](../images/aws-fault-tolerance/1796023843905-809532971.png)

*Retry a few times quickly, then hand the work to a queue instead of holding the user's request open.*

---

## 6. Decoupling with SQS and a Dead Letter Queue

When a dependency is down for minutes, retrying inside the user's request is the wrong tool. Aryan moved ticket confirmation to SQS. Checkout accepts the order and shows "confirming your tickets", and workers process the queue. If the gateway is down, messages simply wait.

```bash
aws sqs create-queue --queue-name ticket-confirm-dlq

aws sqs create-queue \
  --queue-name ticket-confirm \
  --attributes file://queue-attributes.json
```

*Create the dead letter queue first, then the main queue that points to it.*

```json
{
  "VisibilityTimeout": "60",
  "MessageRetentionPeriod": "345600",
  "RedrivePolicy": "{\"deadLetterTargetArn\":\"arn:aws:sqs:ap-south-1:111122223333:ticket-confirm-dlq\",\"maxReceiveCount\":\"5\"}"
}
```

*queue-attributes.json. The redrive policy is a JSON string inside JSON, which is why the quotes are escaped.*

A message that fails five times moves to the DLQ, and an alarm on its `ApproximateNumberOfMessagesVisible` metric calls a human. Four days of retention (345,600 seconds) means even a long gateway outage loses nothing.

---

## 7. Proving It with AWS Fault Injection Service

You do not know a system is fault tolerant until you break it on purpose. **AWS Fault Injection Service** (AWS FIS) runs controlled experiments, such as stopping instances or disrupting network traffic in one AZ, with stop conditions that end the experiment if things go badly.

```json
{
  "description": "Stop all checkout instances in ap-south-1a for 10 minutes",
  "targets": {
    "checkoutInA": {
      "resourceType": "aws:ec2:instance",
      "resourceTags": { "app": "checkout" },
      "filters": [
        { "path": "Placement.AvailabilityZone", "values": ["ap-south-1a"] }
      ],
      "selectionMode": "ALL"
    }
  },
  "actions": {
    "stopCheckoutInA": {
      "actionId": "aws:ec2:stop-instances",
      "parameters": { "startInstancesAfterDuration": "PT10M" },
      "targets": { "Instances": "checkoutInA" }
    }
  },
  "stopConditions": [
    {
      "source": "aws:cloudwatch:alarm",
      "value": "arn:aws:cloudwatch:ap-south-1:111122223333:alarm:checkout-5xx-high"
    }
  ],
  "roleArn": "arn:aws:iam::111122223333:role/fis-experiment-role"
}
```

*fis-stop-az-a.json. Stop every checkout instance in ap-south-1a for ten minutes, and halt the experiment if the 5xx alarm fires.*

```bash
aws fis create-experiment-template \
  --cli-input-json file://fis-stop-az-a.json \
  --query "experimentTemplate.id" --output text

aws fis start-experiment \
  --experiment-template-id EXT6xYp2Qd9WmTz \
  --query "experiment.[id,state.status]" --output text
```

*Create the template once, then start it during a planned game day.*

```plaintext
EXT6xYp2Qd9WmTz
EXPk3Rq8Vn1JcLs	initiating
```

The IDs above show the format; yours will differ. FIS needs an IAM role allowed to stop and start those instances. Start in staging, then production at low traffic with the team watching.

> 💡 **The real goal**
> 
> An experiment tests your assumptions, not AWS: that health checks catch a hung process, that the app reconnects after failover, that six instances carry peak load. Every surprise found on a game day is an outage avoided.

---

## 8. Aryan's Next Big Sale

Three months later, before a cricket league ticket sale, the team ran a game day. Here is how it went.

1. **Baseline:** a load test pushed 3,000 requests per second through the ALB across nine instances.
2. **AZ failure:** the FIS experiment stopped all three instances in ap-south-1a. The ALB stopped routing to them within about 30 seconds and the 5xx rate stayed under 0.1%.
3. **Database failover:** a forced RDS failover paused writes for about a minute. Checkout kept accepting orders into SQS, and workers confirmed them once the new primary was ready.
4. **Dependency failure:** with the gateway blocked in staging, requests retried, then queued, and nobody was charged twice.
5. **Fix found:** a JVM setting cached DNS too long and delayed reconnection after failover. They lowered it before the sale.

On the day of the sale, one instance did fail with a hardware problem. Nobody noticed until the morning report showed the Auto Scaling group had replaced it. That is what fault tolerance looks like from the outside: nothing.

---

## 9. Common Myths

**✅ Pros**

- Reality: running in two or three AZs is the baseline; the code must also handle failure well.
- Reality: AWS keeps its services resilient, but your architecture choices are your responsibility.
- Reality: retries without backoff, limits and idempotency can turn a small fault into an outage.
- Reality: regular, controlled experiments are the only proof that failover works.

**❌ Cons**

- Myth: more servers automatically make a system fault tolerant.
- Myth: the cloud provider handles all failures for you.
- Myth: retrying failed calls always makes things more reliable.
- Myth: if failover is configured, it will work when it is needed.

---

## 10. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Single AZ database in production | One host failure takes the whole app down | Use RDS Multi AZ or Aurora with a replica in another AZ |
| EC2 health checks only in the ASG | Hung app processes keep getting traffic | Set the health check type to ELB |
| Running exactly the capacity you need | Losing one AZ overloads the rest | Over provision so one AZ can fail (static stability) |
| Retries with no backoff or limit | Retry storms overload the failing dependency | Exponential backoff, jitter and a maximum attempt count |
| No idempotency on payments | Customers are charged twice on retry | Send an idempotency key with every charge |
| Never testing failover | The first real failure finds the bugs | Run AWS FIS game days in staging, then production |

---

## 11. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| High availability vs fault tolerance? | Short downtime vs no user visible outage, with a layer by layer example |
| How do you make a web tier fault tolerant on AWS? | ALB in three AZs, ASG across subnets, ELB health checks, spare capacity |
| What is static stability? | Surviving a failure without needing to launch or change anything at that moment |
| Why add jitter to retries? | Spreads retries out so clients do not hit a recovering service together |
| How do you test fault tolerance? | AWS FIS experiments with stop conditions, game days, forced RDS failover |

#### A weak answer and a strong one

> To make it fault tolerant I would add more EC2 instances and put them behind a load balancer.

> I go failure domain by failure domain. ALB and an Auto Scaling group across three AZs with ELB health checks and spare capacity to lose one AZ. RDS Multi AZ, SQS with a DLQ for slow work. In code, timeouts, capped retries with jitter and idempotency keys. Then I prove it with AWS FIS: stopping an AZ in staging found a DNS caching bug before a big sale.

---

## 12. Try This Today and Key Takeaways

#### Try This Today

- **Build:** a launch template and an Auto Scaling group with two free tier eligible t3.micro instances across two subnets in different AZs, behind an ALB with a simple nginx page.
- **Break:** terminate one instance from the console and refresh the page in a loop. The page keeps loading while the group launches a replacement.
- **Observe:** run `aws autoscaling describe-scaling-activities --auto-scaling-group-name YOUR_ASG --max-items 3` to read why the replacement happened.
- **Clean up:** delete the group, the load balancer and the target group the same day so nothing keeps billing.

#### Key Takeaways

- Fault tolerance means users do not notice a component failure; high availability means downtime is short.
- Name your failure domains: instances, AZs, Regions and external dependencies.
- Span at least two, ideally three, AZs with spare capacity so one AZ can fail without new launches.
- Use ELB health checks, RDS Multi AZ, and services like S3, DynamoDB and SQS that are already multi AZ.
- In code, add timeouts, capped retries with backoff and jitter, idempotency keys and queues.
- Prove it with AWS Fault Injection Service game days before a real failure does.
- Next up is **Monitoring**, which shows how to see failures like these the moment they start, with CloudWatch metrics, alarms and dashboards.
