# High Availability

*AWS › AWS Best Practices*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-high-availability

Saanvi was a site reliability engineer at an online pharmacy in Hyderabad that delivered medicines across 40 cities. On a busy Saturday evening, one Availability Zone in the Mumbai Region started having network trouble. Within two minutes the app showed a blank screen to every customer. The pharmacy was down for 52 minutes, about 6,400 orders were lost and roughly ₹38 lakh of sales went to competitors.

The post mortem was painful. The team had always said the platform was "on AWS, so it is highly available". In reality all four app servers sat in one subnet in ap-south-1a, the MySQL database on RDS was single AZ, and user sessions lived on one Redis node in the same zone. One zone failed, and the whole company failed with it.

The CTO gave Saanvi one goal: the next time a zone fails, customers should barely notice. This lesson follows how Saanvi rebuilt each layer to reach that, and how the team proved it worked before the next real failure.

![Map of this topic. A black header node, High Availability, points to a dashed box with six parts in two columns. What the nines mean, downtime you can afford. Every layer in 3 AZs, no single point of failure. Fleet and health checks, with ALB, Auto Scaling and /healthz. Database failover, with RDS Multi-AZ and Aurora. Testing it, with forced failover and AWS FIS. Interview questions, what they really ask.](../images/aws-high-availability/1796033698532-280503716.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What High Availability Means

> 💡 **In one line**
> 
> High availability is designing a system so that it keeps serving users when individual parts fail, by running redundant copies of every component in separate failure domains and switching between them automatically, so downtime stays within an agreed target.

Availability is usually written as a percentage of time the service works, the famous **nines**. Each extra nine cuts the allowed downtime by ten times, and usually raises cost and effort too.

| Availability | Downtime per month (about) | Downtime per year (about) | Typical fit |
|---|---|---|---|
| 99% | 7.3 hours | 3.65 days | Internal tools |
| 99.9% | 43.8 minutes | 8.77 hours | Most business apps |
| 99.95% | 21.9 minutes | 4.38 hours | Customer facing apps |
| 99.99% | 4.4 minutes | 52.6 minutes | Payments, core checkout |
| 99.999% | 26 seconds | 5.3 minutes | Telecom, very critical systems |

Saanvi's 52 minute outage alone broke a 99.9% target for the month. The overall availability of a chain is roughly the product of each part, so one weak layer drags down everything above it.

---

## 2. Failure Domains and Where HA Fits

AWS gives you clear failure domains. An **instance** can die. An **Availability Zone**, one or more data centres with separate power and networking, can have problems. Rarely, a whole **Region** can be affected. The Mumbai Region, ap-south-1, has three AZs: ap-south-1a, 1b and 1c.

| Concept | Survives | Typical AWS tools | Users notice |
|---|---|---|---|
| High availability | Instance and AZ failures | Multi-AZ ALB, Auto Scaling, RDS Multi-AZ | A short blip, seconds to a minute or two |
| Fault tolerance | Failures with zero visible impact | Active redundancy, retries, queues | Ideally nothing |
| Disaster recovery | Region loss, data corruption | Backups, cross Region replicas, Route 53 failover | Minutes to hours, based on RTO |

High availability lives inside one Region and is the everyday baseline. Disaster recovery is a separate plan for bigger events. Mixing them up is a common interview trap.

---

## 3. The Highly Available Stack, Layer by Layer

The rule is simple: every layer must exist in at least two AZs, preferably three, and fail over without a human. Here is what Saanvi's new design looks like.

![Highly available architecture. Users, in black, reach the site through a Route 53 alias record. It points to an Application Load Balancer, in yellow, with nodes in all three AZs. The load balancer sends traffic to ap-south-1a, ap-south-1b and ap-south-1c, each with 2 app instances. All three app groups connect to the RDS primary in ap-south-1a, in yellow. A dashed arrow labelled synchronous copy goes from the primary to the RDS standby in ap-south-1b.](../images/aws-high-availability/1796033701474-670168978.png)

*Every layer spans AZs. If ap-south-1a fails, the other two zones keep serving and the standby database takes over.*

| Layer | Single point of failure before | Highly available version |
|---|---|---|
| DNS | Record pointing at one server IP | Route 53 alias to the ALB |
| Load balancer | nginx on one EC2 instance | Application Load Balancer in subnets in 3 AZs |
| App servers | 4 instances in one subnet | Auto Scaling group across 3 private subnets |
| Sessions | One Redis node in one AZ | ElastiCache with a replica in another AZ and automatic failover |
| Database | Single AZ RDS MySQL | RDS Multi-AZ, or Aurora with a replica in another AZ |
| Outbound internet | One NAT gateway | One NAT gateway per AZ, each AZ routing to its own |

> **Note**
> 
> A NAT gateway is a zonal resource. If every private subnet routes through one NAT gateway in ap-south-1a, losing that zone cuts outbound traffic for the healthy zones too.

---

## 4. A Stateless Fleet Across Three AZs

An app fleet can only fail over if any instance can serve any request. That means no sessions, uploads or caches stored only on local disk. Saanvi moved sessions to ElastiCache and uploads to S3, then put the fleet in an Auto Scaling group spread over three private subnets.

```hcl
resource "aws_lb_target_group" "orders" {
  name                 = "orders-web"
  port                 = 8080
  protocol             = "HTTP"
  vpc_id               = var.vpc_id
  deregistration_delay = 30

  health_check {
    path                = "/healthz"
    matcher             = "200"
    interval            = 10
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }
}

resource "aws_autoscaling_group" "orders" {
  name                      = "orders-asg"
  min_size                  = 6
  max_size                  = 18
  desired_capacity          = 6
  vpc_zone_identifier       = var.app_subnet_ids
  target_group_arns         = [aws_lb_target_group.orders.arn]
  health_check_type         = "ELB"
  health_check_grace_period = 120

  launch_template {
    id      = aws_launch_template.orders.id
    version = "$Latest"
  }
}

resource "aws_autoscaling_policy" "cpu" {
  name                   = "orders-cpu-50"
  autoscaling_group_name = aws_autoscaling_group.orders.name
  policy_type            = "TargetTrackingScaling"

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }
    target_value = 50
  }
}
```

*Target group with a fast health check, an Auto Scaling group across three subnets that replaces instances the load balancer marks unhealthy, and CPU target tracking.*

- **vpc_zone_identifier:** three private subnets, one per AZ. Auto Scaling balances instances across them and rebalances after a zone recovers.
- **health_check_type = "ELB":** the group replaces instances that fail the load balancer check, not only ones whose EC2 status check fails.
- **min_size = 6:** peak load needs about 4 instances. With 2 per AZ, losing one zone still leaves 4. This is called static stability: you survive the loss without waiting for new capacity to launch.
- **deregistration_delay = 30:** lets in flight requests finish before an instance leaves the target group.

The ALB itself needs subnets in at least two AZs and spreads traffic across all registered targets, because cross zone load balancing is always on for Application Load Balancers.

---

## 5. Health Checks That Actually Detect Failure

Redundancy is useless if nothing notices a broken copy. The ALB calls `/healthz` every 10 seconds and removes a target after 2 failures, so a dead instance stops getting traffic in about 20 seconds.

```bash
aws elbv2 describe-target-health \
  --target-group-arn arn:aws:elasticloadbalancing:ap-south-1:111122223333:targetgroup/orders-web/6d0ecf831eec9f09 \
  --query 'TargetHealthDescriptions[].[Target.Id,TargetHealth.State,TargetHealth.Reason]' \
  --output text
```

*Show each target's health and the reason when it is not healthy.*

On Saanvi's target group the output looked like this during a bad deploy on one instance; your IDs will differ.

```plaintext
i-0a7c41e9b2d35f816	healthy	None
i-03e9d5b7a1c8f2460	healthy	None
i-0f1b6a2c9d47e3b85	unhealthy	Target.ResponseCodeMismatch
i-08d2e4c6b9a1f7035	healthy	None
i-0c5a9e1f3b7d26c48	healthy	None
i-06b8f2d4a9c1e7f53	healthy	None
```

`Target.ResponseCodeMismatch` means the instance answered, but not with the expected 200. Other common reasons are `Target.Timeout` and `Target.FailedHealthChecks`.

#### Shallow or deep checks

Keep `/healthz` focused on the instance itself: is the process up, can it serve a request? If the check also queries the database, one short database blip marks every instance unhealthy at once. An ALB fails open in that case and sends traffic to all targets anyway, but Auto Scaling may already be replacing healthy servers. Put dependency checks in monitoring and alarms instead.

---

## 6. Databases: Multi-AZ and Failover

The database was Saanvi's biggest single point of failure. Turning on Multi-AZ for an existing RDS instance is one command. RDS creates a standby in another AZ and copies every write to it synchronously.

```bash
aws rds modify-db-instance \
  --db-instance-identifier orders-db \
  --multi-az \
  --apply-immediately

aws rds describe-db-instances \
  --db-instance-identifier orders-db \
  --query 'DBInstances[0].[MultiAZ,AvailabilityZone,SecondaryAvailabilityZone]' \
  --output text
```

*Convert the instance to Multi-AZ now, then confirm where the primary and standby live.*

```plaintext
True	ap-south-1a	ap-south-1b
```

The conversion runs online, but expect some extra write latency while the standby first syncs, so do it in a quiet hour. When the primary fails, RDS promotes the standby and points the same endpoint name at it.

![RDS Multi-AZ failover in two rows. First row: Primary AZ fails, RDS detects it. Standby promoted, data already in sync, in yellow. DNS endpoint flips, same name with a new IP, in yellow. Second row: App reconnects, with pool retries and a short DNS cache. New standby built in another AZ, in black.](../images/aws-high-availability/1796033704408-837581780.png)

*The endpoint name never changes. Your app only needs to reconnect and resolve DNS again.*

| Option | Standby readable? | Typical failover | Notes |
|---|---|---|---|
| RDS Multi-AZ DB instance | No | 60 to 120 seconds | One standby, simplest upgrade from single AZ |
| RDS Multi-AZ DB cluster | Yes, two readable standbys | Usually under 35 seconds | MySQL and PostgreSQL, three AZs |
| Amazon Aurora | Yes, Aurora Replicas | Usually about 30 seconds | Storage keeps 6 copies across 3 AZs |

The app side matters as much. Use the endpoint name, never an IP. Let the connection pool retry and validate connections. Java caches DNS answers, so set `networkaddress.cache.ttl` to a low value such as 5 seconds, or the app keeps calling the old primary.

---

## 7. Test It Before a Real Failure Does

An HA design that has never failed over is a guess. Saanvi tested the database first with a forced failover in a quiet hour.

```bash
aws rds reboot-db-instance \
  --db-instance-identifier orders-db \
  --force-failover

aws rds describe-events \
  --source-identifier orders-db \
  --source-type db-instance \
  --duration 60 \
  --query 'Events[].[Date,Message]' \
  --output text
```

*Force the primary to fail over to the standby, then list RDS events from the last hour.*

```plaintext
2026-11-18T05:32:11.402000+00:00	Multi-AZ instance failover started.
2026-11-18T05:32:49.913000+00:00	DB instance restarted
2026-11-18T05:33:27.166000+00:00	Multi-AZ instance failover completed
```

About 76 seconds from start to finish. The orders service logged 41 seconds of connection errors and then recovered on its own, which was within the target. For the whole stack, **AWS Fault Injection Service** (FIS) can stop instances, disrupt network traffic in a subnet or run its AZ power interruption scenario, with stop conditions tied to CloudWatch alarms so an experiment halts if it hurts too much.

---

## 8. Saanvi's Fix, Step by Step

1. **Map every layer:** list each component and the AZs it runs in. Anything in one AZ is a single point of failure.
2. **Spread the network:** public and private subnets in all three AZs, one NAT gateway per AZ.
3. **Move state out:** sessions to ElastiCache with a replica in another AZ, uploads to S3.
4. **Rebuild the fleet:** Auto Scaling group of 6 across three subnets behind the ALB, ELB health checks on.
5. **Protect the data:** convert RDS to Multi-AZ and lower the JVM DNS cache.
6. **Test:** forced RDS failover, then a FIS experiment that stops all instances in ap-south-1a.
7. **Watch:** CloudWatch alarms on ALB 5xx rate, healthy host count per AZ and replica lag.

Three months later a FIS game day took out every instance in ap-south-1a during a Sunday morning drill. The healthy host count dropped from 6 to 4, the error rate rose for under a minute, Auto Scaling launched replacements in the other zones and no customer complaint came in.

> 💡 **What changed**
> 
> AWS did not become more reliable. Saanvi removed every place where one zone could take the company down, and then proved it with a drill instead of trusting a slide.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: AWS gives you the building blocks; you must spread each layer across AZs yourself.
- Reality: HA covers instance and AZ failures; Region loss needs a disaster recovery plan.
- Reality: a Multi-AZ standby protects availability, not data; you still need backups.
- Reality: untested failover often breaks on DNS caching or session state.

**❌ Cons**

- Myth: running on AWS automatically makes an app highly available.
- Myth: high availability and disaster recovery are the same thing.
- Myth: a Multi-AZ database means you can skip backups.
- Myth: if it is configured, failover will work when needed.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| All instances in one subnet | One AZ issue takes everything down | Spread the Auto Scaling group over subnets in 3 AZs |
| Sessions on local disk | Users are logged out on failover | Store sessions in ElastiCache or DynamoDB |
| Health check calls the database | A DB blip marks the whole fleet unhealthy | Keep /healthz shallow, alarm on dependencies |
| Hardcoding the database IP | App keeps calling the old primary | Use the endpoint name and a short DNS cache |
| Just enough capacity for normal days | Losing one AZ overloads the rest | Size for N plus one AZ |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you make a web app highly available on AWS? | ALB and Auto Scaling across 3 AZs, stateless app, Multi-AZ database, per AZ NAT |
| HA vs fault tolerance vs DR? | AZ level failover with a blip, zero impact, and Region or data loss recovery |
| What happens during an RDS Multi-AZ failover? | Standby promoted, endpoint DNS flips, 60 to 120 seconds, app must reconnect |
| What is 99.99% in downtime? | About 4.4 minutes a month, and each nine costs more |
| How do you prove your HA works? | Forced failover, AWS FIS experiments, game days, alarms on healthy hosts |

#### A weak answer and a strong one

> I would use AWS because it is highly available, and add a load balancer and auto scaling.

> I make every layer span at least two, ideally three AZs: an ALB, an Auto Scaling group across three subnets with ELB health checks, a stateless app with sessions in ElastiCache, RDS Multi-AZ and a NAT gateway per AZ. I size the fleet so losing one AZ still covers peak load. Then I test it with a forced RDS failover and a FIS experiment. In my last team that turned a 52 minute AZ outage into a blip of under a minute.

The strong answer goes layer by layer, mentions capacity after a zone loss and ends with proof, not promises.

---

## 11. Try This Today

You can do this on the free tier in about an hour. Delete everything afterwards.

- **Build:** launch two t3.micro instances with nginx in two different AZs of the default VPC and put an Application Load Balancer in front.
- **Watch:** run `aws elbv2 describe-target-health` and see both targets healthy.
- **Break:** stop nginx on one instance with `sudo systemctl stop nginx`. Refresh the ALB DNS name and watch the target turn unhealthy while the site keeps working.
- **Recover:** start nginx again and time how long the target takes to return to healthy.

> **Note**
> 
> Load balancers are charged by the hour beyond free tier limits, so delete the ALB and instances when you finish.

---

## 12. Key Takeaways

- High availability means redundant copies in separate failure domains with automatic switching.
- Every layer must span AZs: DNS, load balancer, app fleet, sessions, database and NAT.
- ELB health checks plus Auto Scaling replace broken instances without a human.
- RDS Multi-AZ fails over in about one to two minutes; the app must reconnect by name.
- Size for the loss of one AZ, and prove the design with forced failovers and FIS drills.
- Next up is **Fault Tolerance**, which goes one step further and designs systems that hide failures from users completely with retries, queues and idempotency.
