# Design a Highly Available Web Application

*AWS › Real-World Scenarios*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-design-a-highly-available-web-application

Anvi was the only SRE at an edtech startup in Hyderabad that ran online mock tests for engineering entrance exams. The whole platform lived on one m5.xlarge EC2 instance in ap-south-1a, with MySQL installed on the same machine. It had worked for two years, so nobody worried about it.

Then came the biggest Sunday mock test of the year, with 38,000 students logged in at 10 AM. At 10:42 the instance failed its system status check because of a hardware problem on the underlying host. The site was down for 47 minutes while Anvi stopped and started the instance and waited for MySQL to recover. Answers typed in that window were lost, support received 4,200 messages, and the company gave every student a free retest. The founders asked one question on Monday: "How do we make sure one machine can never do this again?"

The answer was not a bigger server. It was a design where no single server, and no single data centre, can take the site down.

![Map of this topic. A black header node, Highly Available Web App, points to six parts. What HA means, nines and downtime. Single points, finding what can break. Three zone design with an ALB, an Auto Scaling group and a Multi-AZ database. Stateless servers, with state moved out. Failure drills, breaking it on purpose. And interview questions, what they ask.](../images/aws-design-a-highly-available-web-application/1796024089095-737341129.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What High Availability Actually Means

> 💡 **In one line**
> 
> A highly available web application keeps serving users when individual parts fail, because every layer has redundant copies spread across separate failure zones and traffic moves away from broken parts automatically.

Availability is usually written as a percentage of time the service works. Each extra nine cuts allowed downtime by ten times.

| Availability | Downtime per year | Downtime per month | What it usually needs |
|---|---|---|---|
| 99% | about 3.65 days | about 7.3 hours | One server, manual recovery |
| 99.9% | about 8.8 hours | about 44 minutes | Redundant servers, automatic health checks |
| 99.95% | about 4.4 hours | about 22 minutes | Multiple Availability Zones, Multi-AZ database |
| 99.99% | about 53 minutes | about 4.4 minutes | Multi-AZ everything, tested failover, careful deploys |

Anvi's single 47 minute outage alone used more than a whole month's budget at 99.9%. High availability is different from **disaster recovery**. HA handles everyday failures like a dead instance or a lost Availability Zone without humans. DR handles rare, bigger events like losing a whole Region, and usually involves some downtime and a runbook.

---

## 2. Find Every Single Point of Failure

A single point of failure is any part whose loss takes the whole site down. Anvi listed them for the old setup, layer by layer.

| Layer | Old setup | Why it is a single point | HA replacement |
|---|---|---|---|
| DNS | Record pointing at one Elastic IP | Only one target exists | Route 53 alias to an ALB |
| Compute | One EC2 instance | Host failure means outage | Auto Scaling group across three AZs |
| Sessions | Stored in server memory | Users log out when the server dies | ElastiCache or DynamoDB |
| Uploads | Local disk of the instance | Files vanish with the instance | Amazon S3 |
| Database | MySQL on the same box | Shares fate with the app server | RDS Multi-AZ or Aurora with a replica |
| Zone | Everything in ap-south-1a | An AZ problem stops everything | At least two, ideally three AZs |

> **Note**
> 
> Mumbai, ap-south-1, has three Availability Zones. Each AZ is one or more separate data centres with independent power and networking, close enough for low latency between them. Designing across AZs is the main tool for HA inside one Region.

---

## 3. The Target Architecture

![Highly available architecture from top to bottom. Students use browsers and the app. Route 53 and CloudFront provide DNS and edge caching for static files. They send traffic to the Application Load Balancer, highlighted in yellow, with nodes in three Availability Zones. The load balancer sends requests to web servers in ap-south-1a, ap-south-1b and ap-south-1c, shown in a dashed box. The web servers use three data services in a row: RDS Multi-AZ with a primary plus standby, highlighted in yellow, ElastiCache for sessions with replicas, and Amazon S3 for uploads and assets.](../images/aws-design-a-highly-available-web-application/1796024089830-78842390.png)

*Every layer has a copy in another Availability Zone, and nothing important lives on a single instance.*

- **Route 53 and CloudFront:** Route 53 alias records point at CloudFront or the ALB. CloudFront serves JavaScript, CSS and images from edge locations, which also takes load off the servers.
- **Application Load Balancer:** runs in every subnet you give it, health checks every target and only sends requests to healthy ones. Cross zone load balancing is on by default for ALBs.
- **Auto Scaling group:** keeps a minimum number of instances spread across the AZs and replaces any that fail health checks.
- **Data layer:** RDS Multi-AZ keeps a synchronous standby in another AZ. ElastiCache with Multi-AZ and automatic failover holds sessions. S3 stores files across multiple AZs by design.

---

## 4. Spread the Web Tier Across Zones

Anvi wrote the web tier in Terraform so it could be reviewed and rebuilt. This excerpt shows the parts that make it highly available; the load balancer, listener, launch template and variables live in the same module.

```hcl
resource "aws_lb_target_group" "web" {
  name                 = "exam-web"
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

resource "aws_autoscaling_group" "web" {
  name                      = "exam-web"
  min_size                  = 3
  desired_capacity          = 3
  max_size                  = 12
  vpc_zone_identifier       = var.private_subnet_ids
  target_group_arns         = [aws_lb_target_group.web.arn]
  health_check_type         = "ELB"
  health_check_grace_period = 120

  launch_template {
    id      = aws_launch_template.web.id
    version = "$Latest"
  }
}

resource "aws_autoscaling_policy" "cpu" {
  name                   = "cpu-50"
  autoscaling_group_name = aws_autoscaling_group.web.name
  policy_type            = "TargetTrackingScaling"

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }
    target_value = 50
  }
}
```

*Target group with a fast health check, an Auto Scaling group across three private subnets, and CPU target tracking.*

- **health_check_type = "ELB":** the most important line. By default Auto Scaling only checks EC2 status, so an instance with a crashed app but a running OS would never be replaced. With ELB checks, a failing `/healthz` gets the instance replaced.
- **health_check_grace_period = 120:** gives a new instance two minutes to boot the app before health checks can mark it bad.
- **interval 10 and unhealthy_threshold 2:** a broken target stops receiving traffic in about 20 seconds.
- **deregistration_delay = 30:** lets in flight requests finish during scale in or deploys. The default is 300 seconds, which makes deploys slow.
- **Three private subnets:** one per AZ. Auto Scaling balances instances across them and rebalances after a zone recovers.

Plan capacity for losing a zone. If peak load needs 6 instances, run 9 across three AZs at peak. Losing one AZ leaves 6, which still carries the load while Auto Scaling adds more. This idea is called **static stability**: the system survives a failure without needing to scale first.

---

## 5. Make the Servers Stateless

Redundant servers only help if any server can handle any request. In the old setup, sessions were in the app server memory and answer sheets were saved as files on local disk. Anvi moved both out.

| State | Where it moved | Why |
|---|---|---|
| Login sessions | ElastiCache for Valkey, Multi-AZ with a replica | Any server can read the session; a failover keeps it |
| Answer autosave | Database rows written every 30 seconds | Survives any server loss |
| Uploaded documents | S3 bucket with presigned upload URLs | Files no longer depend on an instance |
| Config and secrets | Parameter Store and Secrets Manager | New instances fetch them at boot |

A good test: terminate any web instance at any moment. If a user notices anything other than a slightly slow request, there is still state on the server. Avoid ALB sticky sessions as a fix for this; they hide the problem and pin users to an instance that may be about to die.

---

## 6. The Database Layer

The database is the hardest part to make highly available, because it holds state. For MySQL on RDS, Multi-AZ keeps a synchronous standby in another AZ. If the primary fails, RDS promotes the standby and points the same DNS endpoint at it, usually within one to two minutes. Aurora with a replica in another AZ fails over faster, often well under a minute.

```hcl
resource "aws_db_instance" "exam" {
  identifier                  = "exam-db"
  engine                      = "mysql"
  engine_version              = "8.4"
  instance_class              = "db.r6g.large"
  allocated_storage           = 100
  storage_type                = "gp3"
  storage_encrypted           = true
  multi_az                    = true
  db_subnet_group_name        = var.db_subnet_group
  vpc_security_group_ids      = [var.db_sg_id]
  username                    = "examadmin"
  manage_master_user_password = true
  backup_retention_period     = 7
  deletion_protection         = true
  final_snapshot_identifier   = "exam-db-final"
}
```

*RDS MySQL 8.4 with Multi-AZ, encrypted storage, a password managed in Secrets Manager and deletion protection.*

```bash
aws rds describe-db-instances --db-instance-identifier exam-db \
  --query 'DBInstances[0].[MultiAZ,AvailabilityZone,SecondaryAvailabilityZone]' \
  --output text
```

*Confirm the database is Multi-AZ and see where the primary and standby live.*

```plaintext
True	ap-south-1a	ap-south-1b
```

The app must survive the failover too. Use the RDS endpoint name, never an IP address. Keep DNS caching short in the runtime, and make sure the connection pool drops dead connections and retries. A database that fails over in 60 seconds is useless if the app holds broken connections for 15 minutes.

---

## 7. How a Failure Plays Out, and How to Test It

![Failure handling flow. Top row: an instance fails and its /healthz endpoint stops answering. The ALB marks it unhealthy after 2 failed checks, about 20 seconds, highlighted in yellow. Traffic shifts to healthy instances in other zones. Bottom row: Auto Scaling sees the failure through the ELB health check type, highlighted in yellow. A new instance is launched and registered, shown in black as the outcome.](../images/aws-design-a-highly-available-web-application/1796024090548-463754995.png)

*Users see a few slow requests; the system heals without anyone logging in.*

Never trust an HA design you have not broken on purpose. Anvi ran these drills in staging, then in production on a quiet weekday morning.

#### Check target health

```bash
aws elbv2 describe-target-health --target-group-arn "$TG_ARN" \
  --query 'TargetHealthDescriptions[].[Target.Id,TargetHealth.State,TargetHealth.Reason]' \
  --output text
```

```plaintext
i-0a12b34c56d78e901	healthy	None
i-0b23c45d67e89f012	unhealthy	Target.FailedHealthChecks
i-0c34d56e78f90a123	healthy	None
```

*Output during a drill where the app process on one instance was stopped.*

#### Kill an instance and force a database failover

```bash
aws autoscaling terminate-instance-in-auto-scaling-group \
  --instance-id i-0b23c45d67e89f012 --no-should-decrement-desired-capacity
aws rds reboot-db-instance --db-instance-identifier exam-db --force-failover
aws rds describe-events --source-type db-instance --source-identifier exam-db \
  --duration 30 --query 'Events[].[Date,Message]' --output text
```

*Terminate one web instance, then reboot the database with failover and read the event log.*

```plaintext
2026-11-12T04:31:07.412Z	Multi-AZ instance failover started.
2026-11-12T04:31:58.903Z	DB instance restarted
2026-11-12T04:32:15.220Z	Multi-AZ instance failover completed
```

*Sample events; your timings will differ.*

For a zone level drill, AWS Fault Injection Service has a scenario that simulates an Availability Zone power interruption. Start with it in staging, with stop conditions tied to CloudWatch alarms.

---

## 8. Anvi's Mock Test, Replayed Properly

1. **Mapped single points** layer by layer and fixed the riskiest first: the shared app and database box.
2. **Moved MySQL to RDS Multi-AZ** using a dump and a short maintenance window on a Tuesday night.
3. **Moved sessions to ElastiCache** and answer autosave to the database, so servers held no state.
4. **Built the ALB and Auto Scaling group** across ap-south-1a, 1b and 1c with ELB health checks.
5. **Put CloudFront in front** for static files, cutting server load by about 60% on test day.
6. **Ran drills:** killed instances, forced a database failover and fixed the connection pool settings the drill exposed.

> 💡 **What changed**
> 
> Three months later, during the next big mock test with 41,000 students, one instance in ap-south-1b failed its health check at 10:18. The ALB stopped sending it traffic within 20 seconds and Auto Scaling replaced it in under four minutes. Anvi found out from a Slack alert, not from students. Zero answers were lost.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: a bigger instance is still one instance; redundancy across AZs is what removes the single point.
- Reality: Multi-AZ RDS standby is for failover, not for reads; use read replicas or Aurora readers for reads.
- Reality: HA must be tested; untested failover often fails on connection pools or DNS caching.
- Reality: two AZs work, but three AZs leave more headroom when one is lost.

**❌ Cons**

- Myth: a larger, more expensive server is more highly available.
- Myth: the Multi-AZ standby also serves read traffic and doubles capacity.
- Myth: once the architecture diagram looks right, the system is highly available.
- Myth: any multi AZ design is as good as any other, whatever the capacity.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving the ASG health check type as EC2 | Instances with a dead app are never replaced | Set health_check_type to ELB |
| Health check that queries the database deeply | A slow database marks every server unhealthy at once | Keep /healthz light; check dependencies in monitoring |
| Sessions or files on local disk | Users log out or lose uploads when an instance dies | Use ElastiCache, DynamoDB and S3 |
| Sizing for normal load in three AZs | Losing one zone overloads the rest | Run enough to survive one AZ loss at peak |
| Never testing failover | First real failover exposes app bugs | Drill instance loss and database failover regularly |

One detail on deep health checks: if every target in a target group is unhealthy, the ALB fails open and sends traffic to all of them anyway. That stops a total blackout, but it also means a bad health check design hides real problems.

---

## 10. Interview Questions on This Topic

"Design a highly available web app on AWS" is one of the most common system design questions for cloud and DevOps roles.

| Question | What a strong answer includes |
|---|---|
| How do you make a web app highly available on AWS? | ALB, Auto Scaling across AZs, stateless servers, Multi-AZ database, S3, CloudFront |
| What happens when an instance dies? | ALB health checks remove it, ELB health check type makes Auto Scaling replace it |
| Multi-AZ versus read replica? | Multi-AZ is synchronous standby for failover; replicas are asynchronous copies for reads |
| How do you survive an AZ outage? | Capacity planned for N minus one zones, static stability, data replicated across AZs |
| How do you prove it works? | Game days, instance termination, forced RDS failover, FIS AZ scenarios |

#### A weak answer and a strong one

> I would use a load balancer and Auto Scaling so the app is highly available.

> I start by listing single points of failure per layer. Then: Route 53 and CloudFront in front, an ALB across three AZs, an Auto Scaling group with ELB health checks and enough capacity to lose one AZ at peak. Servers are stateless, with sessions in ElastiCache and files in S3. The database is RDS Multi-AZ or Aurora with a cross AZ replica, and the app's connection pool handles failover. Finally I test it by killing instances and forcing a database failover.

The strong answer covers every layer, explains why each part exists and ends with proof. Interviewers usually follow up on capacity during an AZ loss and on database failover, so be ready for both.

---

## 11. Try This Today

Build a small version on the AWS Free Tier or with free credits. Delete everything afterwards, because a load balancer charges by the hour outside free usage.

- **Launch template:** Amazon Linux 2023 on a free tier eligible instance type, with user data that installs nginx and writes the instance ID and AZ into the index page.
- **Auto Scaling group:** minimum 2 across two AZs, ELB health check type, grace period 120 seconds.
- **ALB:** with a target group checking `/` every 10 seconds. Refresh the ALB URL and watch the AZ change.
- **Break it:** terminate one instance and keep refreshing. Time how long until a replacement shows healthy.
- **Clean up:** delete the Auto Scaling group, the ALB and the target group.

---

## 12. Key Takeaways

- High availability means no single server, disk or Availability Zone can take the site down.
- List single points of failure layer by layer before choosing services.
- Use an ALB and an Auto Scaling group across AZs with the ELB health check type.
- Keep servers stateless and size capacity to survive losing one zone at peak.
- Use RDS Multi-AZ or Aurora, and make the app's connections survive failover. Then test it on purpose.
- Next up is **Deploy Spring Boot on AWS**, which takes a real Java service and runs it on this kind of highly available setup.
