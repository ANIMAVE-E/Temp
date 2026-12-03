# Disaster Recovery Strategies

*AWS › High Availability & Disaster Recovery*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-disaster-recovery-strategies

Kartik was the only DevOps engineer at MedKart, an online pharmacy in Pune that shipped about 9,000 orders a day. Everything ran in the AWS Mumbai Region: six web servers behind a load balancer, one RDS PostgreSQL database and an S3 bucket full of prescription images. Nightly snapshots existed, and everyone assumed that meant they were safe.

Then a contractor ran `terraform destroy` in the wrong workspace on a Tuesday evening. The production VPC, the load balancer and the database disappeared in eleven minutes. Rebuilding the network by hand, restoring the previous night's snapshot and fixing DNS took 9 hours. MedKart lost the evening rush, roughly ₹14 lakh in orders, and 19 hours of new prescriptions had to be uploaded again by customers. The next morning the CTO asked Kartik one question: "If this happens again, how fast can we be back, and how much data will we lose?" Kartik had no answer. This lesson is how Kartik built one.

![Map of this topic. At the top is Disaster Recovery Strategies, in black. Below it, in a dashed box, are six parts. Four AWS strategies, from backup to active. Pilot light in Terraform, a replica plus an empty Auto Scaling group. Cost versus speed, covering RPO, RTO and the bill. Failover runbook, Kartik's game day. AWS services per layer, for data, compute and traffic. And interview questions, what they really ask.](../images/aws-disaster-recovery-strategies/1796023513189-934436623.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Disaster Recovery Strategy Is

> 💡 **In one line**
> 
> A disaster recovery (DR) strategy is a planned way to bring a workload back in another place, usually another AWS Region or account, after an event that takes out the primary site, chosen to meet a target for data loss (RPO) and downtime (RTO) at a cost the business accepts.

High availability and disaster recovery are different jobs. **High availability** keeps you running through small failures, like one server or one Availability Zone going down, by spreading resources across zones. **Disaster recovery** handles the big events high availability cannot absorb: a Region level problem, a deleted VPC, ransomware that encrypts your data, or a bad script that wipes a database in every zone at once.

Kartik's outage was exactly that kind of event. Multi AZ RDS would not have helped, because the database itself was deleted. Only a copy somewhere the mistake could not reach would have.

> High availability protects you from a broken server. Disaster recovery protects you from a broken world.

---

## 2. Two Numbers That Drive Every Choice

Every DR conversation starts with two targets, and the next two lessons go deep on each one.

- **RPO, recovery point objective:** how much data you can afford to lose, measured in time. An RPO of 15 minutes means losing at most the last 15 minutes of writes.
- **RTO, recovery time objective:** how long the service can be down, from the start of the disaster until users are served again.

MedKart had an accidental RPO of about 19 hours (the age of the last snapshot) and an RTO of 9 hours. After talking to the business, the CTO set new targets for the ordering system: RPO of 5 minutes and RTO of 1 hour. The internal sales reports could tolerate RPO 24 hours and RTO 1 day. Different parts of one company rarely need the same targets, and that is where money is saved.

---

## 3. The Four AWS Disaster Recovery Strategies

AWS describes four strategies in its disaster recovery guidance. They sit on a line from cheap and slow to expensive and fast.

![Four disaster recovery strategies from cheapest to fastest, laid out in two rows. Top row: backup and restore, where only copies live in the DR Region and RTO is hours, then pilot light, where data is live but compute is off and RTO is tens of minutes. Bottom row: warm standby in yellow, a small full copy running with RTO in minutes, then multi-site active/active in black, where both Regions serve users and RTO is near zero.](../images/aws-disaster-recovery-strategies/1796023513914-727693296.png)

*Moving right buys a faster recovery and costs more every month.*

- **Backup and restore:** you copy backups to another Region, and nothing else runs there. In a disaster you rebuild infrastructure from code and restore data. RPO and RTO are measured in hours.
- **Pilot light:** the data layer is live in the DR Region (a read replica, a global table, replicated buckets), but compute is switched off. Recovery means turning servers on and promoting the database. RTO is usually tens of minutes.
- **Warm standby:** a smaller but complete copy of production runs all the time in the DR Region and can take some traffic right away. Recovery means scaling it up. RTO drops to minutes.
- **Multi-site active/active:** two or more Regions serve real users at the same time. If one fails, the others carry the load. RPO and RTO approach zero, and the design work is hardest.

---

## 4. Comparing the Strategies

| Strategy | Typical RPO | Typical RTO | Running cost in DR Region | Good fit |
|---|---|---|---|---|
| Backup and restore | Hours | Hours to a day | Storage only | Internal tools, reports, dev environments |
| Pilot light | Seconds to minutes | Tens of minutes | Database replica plus storage | Most business apps with a 1 hour RTO |
| Warm standby | Seconds | Minutes | Scaled down full stack | Payments, ordering, customer facing APIs |
| Multi-site active/active | Near zero | Near zero | A full second production | Systems where minutes of downtime cost crores |

These ranges are typical, not promises. Your real numbers depend on how fast your team detects the problem, how automated the runbook is and how often you practise. A pilot light that nobody has tested can easily take longer than a well drilled backup and restore.

---

## 5. AWS Services for Each Layer

A strategy is really a set of choices per layer: how data gets to the DR Region, how compute appears there and how users are sent there.

| Layer | AWS services | What they give you |
|---|---|---|
| Backups | AWS Backup with cross Region and cross account copy, vault lock | Protected copies that a mistake or attacker in prod cannot delete |
| Relational data | RDS cross Region read replicas, Aurora Global Database | Asynchronous replication, Aurora usually with lag under a second |
| NoSQL and objects | DynamoDB global tables, S3 Cross-Region Replication | Data already present in the second Region |
| Servers | AWS Elastic Disaster Recovery, AMIs copied across Regions | Block level replication of whole servers, or ready images |
| Infrastructure | Terraform, CloudFormation, CloudFormation StackSets | The same VPC, ALB and IAM setup rebuilt in minutes |
| Traffic | Route 53 failover routing and health checks, Application Recovery Controller | Users moved to the healthy Region |

> **Note**
> 
> Put DR copies in a separate AWS account as well as a separate Region. Kartik's outage came from someone with full access to production. A backup vault in a locked down account, with AWS Backup Vault Lock turned on, survives that kind of mistake and most ransomware.

---

## 6. Building a Pilot Light With Terraform

Kartik chose pilot light for the ordering system. MedKart moved its DR site to the Hyderabad Region (`ap-south-2`), which also kept patient data inside India. The database is replicated continuously, the web tier exists but runs zero servers, and everything is in code so nothing has to be clicked together at 3 AM.

```hcl
provider "aws" {
  region = "ap-south-1"
}

provider "aws" {
  alias  = "dr"
  region = "ap-south-2"
}

variable "dr_private_subnets" {
  type = list(string)
}

variable "web_ami_id" {
  type = string
}

resource "aws_kms_key" "dr" {
  provider            = aws.dr
  description         = "Encrypts the DR copy of the orders database"
  enable_key_rotation = true
}

resource "aws_db_instance" "orders_replica" {
  provider            = aws.dr
  identifier          = "orders-dr-replica"
  replicate_source_db = "arn:aws:rds:ap-south-1:111122223333:db:orders-prod"
  instance_class      = "db.r6g.large"
  storage_encrypted   = true
  kms_key_id          = aws_kms_key.dr.arn
  skip_final_snapshot = true
}

resource "aws_launch_template" "web_dr" {
  provider      = aws.dr
  name_prefix   = "web-dr-"
  image_id      = var.web_ami_id
  instance_type = "m6g.large"
}

resource "aws_autoscaling_group" "web_dr" {
  provider            = aws.dr
  name                = "web-dr"
  min_size            = 0
  max_size            = 12
  desired_capacity    = 0
  vpc_zone_identifier = var.dr_private_subnets

  launch_template {
    id      = aws_launch_template.web_dr.id
    version = "$Latest"
  }
}
```

*A second provider with an alias points at Hyderabad. The read replica copies the Mumbai database, and the Auto Scaling group is defined but kept at zero.*

- **provider alias dr:** lets one Terraform configuration create resources in two Regions. Every DR resource sets `provider = aws.dr`.
- **replicate_source_db:** takes the ARN of the Mumbai database. For a cross Region replica you must pass the full ARN, not just the identifier.
- **kms_key_id:** an encrypted source needs a KMS key in the destination Region, because KMS keys are Regional.
- **desired_capacity = 0:** the pilot light trick. The launch template, subnets and scaling limits are ready, but no instances run and nothing is billed for compute.

After `terraform apply`, the replica takes a while to copy the initial data. Check the replication lag from the DR side:

```bash
aws rds describe-db-instances \
  --db-instance-identifier orders-dr-replica \
  --region ap-south-2 \
  --query "DBInstances[0].[DBInstanceStatus,ReadReplicaSourceDBInstanceIdentifier]" \
  --output text
```

```plaintext
available	arn:aws:rds:ap-south-1:111122223333:db:orders-prod
```

Lag itself is the `ReplicaLag` metric in CloudWatch, in seconds. Kartik put an alarm on it at 300 seconds, because the RPO target was 5 minutes.

---

## 7. How Failover Works

![Pilot light failover flow from top to bottom. Users of app.medkart.in reach a Route 53 failover record, in yellow, that health checks Mumbai. The primary path goes to ap-south-1 Mumbai with an ALB, 6 web servers and the RDS primary. The secondary path goes to ap-south-2 Hyderabad with an ALB, an Auto Scaling group at 0 and an RDS read replica. Mumbai sends async replication to Hyderabad. The final step, in black, is after failover: the replica is promoted and the Auto Scaling group runs 6 servers.](../images/aws-disaster-recovery-strategies/1796023514670-610898349.png)

*Data flows to Hyderabad all the time. Compute and traffic only move there during a failover.*

Failover is a short sequence, and every step is scripted. Kartik kept this in the repo next to the Terraform code:

```bash
#!/usr/bin/env bash
set -euo pipefail

DR_REGION="ap-south-2"
DB_ID="orders-dr-replica"
ASG_NAME="web-dr"

echo "$(date +%T) promoting $DB_ID"
aws rds promote-read-replica \
  --db-instance-identifier "$DB_ID" \
  --region "$DR_REGION" > /dev/null

echo "$(date +%T) scaling $ASG_NAME to 6"
aws autoscaling update-auto-scaling-group \
  --auto-scaling-group-name "$ASG_NAME" \
  --min-size 6 --desired-capacity 6 \
  --region "$DR_REGION"

aws rds wait db-instance-available \
  --db-instance-identifier "$DB_ID" \
  --region "$DR_REGION"
echo "$(date +%T) database is writable"

aws autoscaling describe-auto-scaling-groups \
  --auto-scaling-group-names "$ASG_NAME" \
  --region "$DR_REGION" \
  --query "AutoScalingGroups[0].Instances[].LifecycleState" \
  --output text
```

*failover.sh promotes the replica to a standalone writable database and scales the web tier, printing the time at each step.*

In MedKart's first game day, run against a copy of the stack, the script printed this. Your timings will differ with database size and instance type.

```plaintext
11:02:14 promoting orders-dr-replica
11:02:16 scaling web-dr to 6
11:09:41 database is writable
InService	InService	InService	InService	InService	InService
```

Route 53 then sends traffic to Hyderabad once the Mumbai health check fails. Promotion is one way: the promoted database no longer follows Mumbai, so after the disaster you build a new replica in the other direction before moving back.

> 💡 **Pilot light versus warm standby**
> 
> The only real difference is what is already running. In a pilot light the web tier is at zero and must launch. In a warm standby it is already serving with, say, 2 small servers and just scales up. That few minutes of boot and health check time is what you pay extra for.

---

## 8. Common Myths

**✅ Pros**

- Reality: Multi AZ protects against zone failures, not deleted resources or Region wide problems.
- Reality: most workloads are fine with pilot light or backup and restore at a fraction of the cost.
- Reality: an untested runbook usually fails on access, DNS or a missing config value.
- Reality: AWS keeps its infrastructure running, but your data, configuration and recovery are your job under the shared responsibility model.

**❌ Cons**

- Myth: Multi AZ means we already have disaster recovery.
- Myth: serious companies must run active/active in two Regions.
- Myth: once the DR stack is built, the work is done.
- Myth: AWS will recover our application for us if a Region has trouble.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Backups in the same account and Region | One mistake or attacker deletes prod and backups together | Copy to another Region and a locked down account |
| One strategy for every system | Reports get an expensive warm standby, payments get backups only | Set RPO and RTO per workload and pick per workload |
| DR built by hand in the console | The DR Region drifts from prod and fails on the day | Define both Regions in Terraform or CloudFormation |
| Forgetting Regional resources | KMS keys, secrets, AMIs and quotas are missing in DR | List every Regional dependency and replicate it |
| Never running a drill | Real RTO turns out to be many times the target | Run a game day every quarter and time each step |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Name the AWS DR strategies. | Backup and restore, pilot light, warm standby, multi-site active/active, with rough RPO and RTO for each |
| Pilot light or warm standby? | What is running in DR, the boot time difference and the cost difference |
| High availability versus DR? | Zones versus Regions or accounts, small failures versus large events |
| How do you pick a strategy? | Business sets RPO and RTO per workload, then choose the cheapest option that meets them |
| How do you know DR works? | Scheduled game days, timed runbooks, alarms on replication lag |

#### A weak answer and a strong one

> We use Multi AZ and take daily snapshots, so we are covered for disaster recovery.

> I start from RPO and RTO per workload. For an ordering system with RPO 5 minutes and RTO 1 hour, I used pilot light: an RDS cross Region replica in Hyderabad, an Auto Scaling group at zero defined in Terraform and a Route 53 failover record. Backups also go to a separate account with Vault Lock. Our quarterly game day brought failover down to about 20 minutes.

The strong answer ties the strategy to targets, names real services and proves it with a drill result.

---

## 11. Kartik's Plan, Six Months Later

Kartik's final plan was not one strategy but three, one per workload:

1. **Ordering and payments:** pilot light in Hyderabad with an RDS replica, S3 Cross-Region Replication for prescriptions and a Route 53 failover record.
2. **Customer login:** DynamoDB global tables, because sessions must survive with almost no loss.
3. **Reports and admin tools:** backup and restore with AWS Backup copying nightly to a separate account.
4. **Every backup vault:** Vault Lock enabled so nobody, including admins, can delete recovery points early.
5. **Every quarter:** a timed game day, with results shared with the CTO.

The extra DR cost came to about ₹42,000 a month, around 7% of the AWS bill. In the third game day, failover of the ordering system took 21 minutes with under a minute of data lost. When the CTO asked the same question again, Kartik answered with numbers and a recording of the drill.

---

## 12. Try This Today and Key Takeaways

#### Try This Today

- **Free tier lab:** in a personal AWS account, create a small S3 bucket in `ap-south-1` and another in `ap-south-2`, enable versioning on both, and add a replication rule. Upload a file and watch it appear in Hyderabad.
- **Plan on paper:** pick three apps you know and write an RPO, an RTO and the cheapest strategy that meets both.
- **Read your bill:** estimate what a pilot light would add for one of those apps: one database replica plus storage. Delete the buckets afterwards.

#### Key Takeaways

- Disaster recovery handles events high availability cannot: Region problems, deleted resources and ransomware.
- The four AWS strategies are backup and restore, pilot light, warm standby and multi-site active/active.
- Pick per workload, starting from the RPO and RTO the business agrees to.
- Keep DR copies in another Region and another account, and define the DR stack in code.
- A DR plan is only real once a timed drill has proved it.
- Next up is **RPO**, which shows how to measure the data you would lose and how to shrink it with AWS Backup, point in time recovery and replication.
