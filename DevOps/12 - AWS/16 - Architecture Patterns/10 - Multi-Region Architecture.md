# Multi-Region Architecture

*AWS › Architecture Patterns*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-multi-region-architecture

Charvi was the only platform engineer at a payroll software startup in Pune. The product ran payroll for about 1,200 Indian companies, and every part of it lived in one AWS region, ap-south-1 in Mumbai: the load balancer, 8 ECS tasks, an Aurora PostgreSQL cluster and an S3 bucket full of payslips. It was spread across three Availability Zones, so a single data centre problem had never hurt them.

Then sales brought in a German manufacturer with 4,000 employees and a contract worth ₹1.8 crore a year. The customer's checklist had two lines Charvi could not tick. Employee data of EU staff must stay inside the European Union. And the service must come back within 1 hour even if a whole AWS region has trouble. On top of that, the German HR team trying the demo saw pages take 2.4 seconds, because every request travelled from Frankfurt to Mumbai and back several times.

The CTO's first idea was simple: copy everything to Frankfurt and replicate the whole database both ways. Charvi had a feeling that plan would double the bill and still break the residency rule. This lesson follows how Charvi worked out a design that actually passed the checklist.

![Map of this topic. At the top is Multi-Region Architecture. Below it are six parts: what it means, one app in several regions. Routing users, with Route 53 policies. Why go multi-region, for uptime, speed and law. Keeping data in sync, the replication choices. Three patterns, passive, active and home region. And interview questions, what they really ask.](../images/aws-multi-region-architecture/1796033333053-694151042.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Multi-Region Architecture Means

> 💡 **In one line**
> 
> Multi-region architecture means running one application across two or more AWS Regions, with a plan for where each user is served, where each piece of data lives, and how traffic moves when a region has a problem.

An AWS Region, such as `ap-south-1` (Mumbai) or `eu-central-1` (Frankfurt), is a separate geographic area with its own set of Availability Zones. Regions are deliberately isolated from each other. That isolation is the whole point: a fault in one region should not spread to another. It also means nothing is shared for free. Your VPC, load balancer, ECS cluster, database and secrets in Mumbai do not exist in Frankfurt until you create them there.

So multi-region is not a setting you switch on. It is a set of decisions about routing, data and operations. Multi-AZ protects you from a data centre failure. Multi-region protects you from a regional failure, brings the app closer to far away users, and lets you keep data inside a country or bloc.

---

## 2. Why Teams Go Multi-Region, and Why Many Should Not

There are three honest reasons to add a region. Each one leads to a slightly different design, so name yours first.

| Driver | What it solves | What it changes in the design |
|---|---|---|
| Resilience | Surviving a full region problem within an agreed RTO and RPO | A standby or second active region, data replication, tested failover |
| Latency | Users far from your region get slow pages | Serve users from the nearest region; cache static content at the edge |
| Data residency | Law or contract says data must stay in a geography | Data is partitioned by user location and must NOT be copied everywhere |

The cost is real. You pay for infrastructure in each region, for cross region data transfer, and for engineering time to keep two regions in step. If all your users are in India and a few hours of downtime once in a few years is acceptable, Multi-AZ in one region plus backups copied to another region is often the right answer.

> **Note**
> 
> Latency alone rarely needs a full second region. Amazon CloudFront can cache static files and terminate TLS close to users, and AWS Global Accelerator can carry traffic over the AWS network. Try those first, then add a region if dynamic requests are still too slow.

---

## 3. The Three Main Patterns

| Pattern | How it works | Good for | Watch out for |
|---|---|---|---|
| Active passive | One region serves traffic; another holds a standby (pilot light or warm standby) and takes over on failure | Resilience with simpler data handling | Standby rots if you never test failover |
| Active active | Two or more regions serve live traffic and write data at the same time | Lowest latency, near zero RTO | Write conflicts, double the running cost |
| Home region (cell based) | Each customer or tenant belongs to one region; their data and requests stay there | Data residency and limiting blast radius | Routing must know each tenant's home |

Charvi realised the German contract needed the third pattern, combined with the first. EU tenants would live in Frankfurt and only in the EU. Indian tenants would stay in Mumbai. Each home region would have a warm standby in a second region of the same geography: Hyderabad (`ap-south-2`) for India and Ireland (`eu-west-1`) for the EU.

![Architecture of the design. Users in India and Europe reach Route 53, shown as a black header box, which uses geolocation records plus health checks. Route 53 sends India tenants to ap-south-1 Mumbai, with an ALB, ECS and the Aurora writer, and EU tenants to eu-central-1 Frankfurt, with an ALB, ECS and EU tenant data. Both home regions are yellow. Mumbai replicates through Aurora Global Database to ap-south-2 Hyderabad, a warm standby. Frankfurt replicates to eu-west-1 Ireland, another warm standby, and that replica stays in the EU.](../images/aws-multi-region-architecture/1796033335373-753153895.png)

*Each tenant has a home region, and each home region has a standby inside the same geography.*

---

## 4. Routing Users to the Right Region

Amazon Route 53 decides which region a user reaches. The routing policies that matter here are:

- **Latency based:** sends each user to the region with the lowest measured latency from their network.
- **Geolocation:** sends users by country or continent. This is the one to use when the law cares about location.
- **Failover:** sends traffic to a primary record while its health check passes, and to a secondary record when it fails.
- **Weighted:** splits traffic by percentage, useful to move 10% of users to a new region before moving everyone.

For a tenant based design, Charvi gave each geography its own hostname, `in.api.example.com` and `eu.api.example.com`, and the login service redirected each tenant to its home hostname. Each hostname then got a failover pair. This change batch sets up the India pair.

```json
{
  "Comment": "India tenants: Mumbai primary, Hyderabad secondary",
  "Changes": [
    {
      "Action": "UPSERT",
      "ResourceRecordSet": {
        "Name": "in.api.example.com",
        "Type": "A",
        "SetIdentifier": "mumbai-primary",
        "Failover": "PRIMARY",
        "HealthCheckId": "4f1c2a7e-9d3b-4c55-8e21-0a6b7c9d1e22",
        "AliasTarget": {
          "HostedZoneId": "ZP97RAFLXTNZK",
          "DNSName": "dualstack.payroll-alb-1234567890.ap-south-1.elb.amazonaws.com",
          "EvaluateTargetHealth": true
        }
      }
    },
    {
      "Action": "UPSERT",
      "ResourceRecordSet": {
        "Name": "in.api.example.com",
        "Type": "A",
        "SetIdentifier": "hyderabad-secondary",
        "Failover": "SECONDARY",
        "AliasTarget": {
          "HostedZoneId": "Z0173938T07WNTVAEPZN",
          "DNSName": "dualstack.payroll-alb-0987654321.ap-south-2.elb.amazonaws.com",
          "EvaluateTargetHealth": true
        }
      }
    }
  ]
}
```

*`failover-in.json`: a PRIMARY alias to the Mumbai ALB with a health check, and a SECONDARY alias to the Hyderabad ALB. The HostedZoneId inside AliasTarget is the fixed zone ID AWS uses for load balancers in that region.*

```bash
aws route53 change-resource-record-sets \
  --hosted-zone-id Z0412345ABCDEFGHIJKL \
  --change-batch file://failover-in.json
```

*Apply the change batch to the example.com hosted zone.*

```plaintext
{
    "ChangeInfo": {
        "Id": "/change/C08812341H2VJQX3M8RZT",
        "Status": "PENDING",
        "SubmittedAt": "2026-11-30T05:42:17.311000+00:00",
        "Comment": "India tenants: Mumbai primary, Hyderabad secondary"
    }
}
```

*Typical AWS CLI output. Status moves from PENDING to INSYNC within a minute or so.*

---

## 5. Keeping Data in Sync Across Regions

Routing is the easy half. Data is where multi-region designs succeed or fail, because data cannot be in two places at exactly the same instant. AWS gives you a few building blocks.

| Service | How it replicates | Writes | Typical lag |
|---|---|---|---|
| Aurora Global Database | Storage level replication from one primary region to secondary regions | Only in the primary region | Usually under a second |
| DynamoDB global tables | Every replica table accepts reads and writes | Any region; default conflict rule is last writer wins | Usually about a second |
| S3 Cross-Region Replication | Copies new objects to a bucket in another region | Into the source bucket | Most objects in seconds; Replication Time Control targets 15 minutes |
| ElastiCache Global Datastore | Primary cluster replicates to secondary clusters | Only in the primary | Usually under a second |

For the Indian tenants, Charvi added an Aurora Global Database with Mumbai as primary and Hyderabad as a secondary cluster. For a planned move, such as a region switch drill, Aurora offers a managed switchover with no data loss.

```bash
aws rds switchover-global-cluster \
  --global-cluster-identifier payroll-in-global \
  --target-db-cluster-identifier arn:aws:rds:ap-south-2:111122223333:cluster:payroll-in-hyd \
  --region ap-south-1
```

*Planned switchover. In a real outage you use `failover-global-cluster` instead, which can lose the last few seconds of writes that had not replicated yet.*

Small shared data, like feature flags and plan limits, went into a DynamoDB global table, because any region can write to it and the data is not personal. Notice what did *not* go into a global table: employee records. A global table copies every item to every replica, so putting EU employee data in one with a Mumbai replica would break the very rule the customer cared about.

```bash
aws dynamodb describe-table \
  --table-name payroll-feature-flags \
  --region ap-south-1 \
  --query 'Table.Replicas'
```

```plaintext
[
    {
        "RegionName": "ap-south-2",
        "ReplicaStatus": "ACTIVE"
    }
]
```

*Example output for a global table with one extra replica. The table in the region you query is not listed as its own replica.*

---

## 6. Building the Second Region With Terraform

Doing all of this by clicking in two consoles is how regions drift apart. Charvi kept every region in Terraform. A provider alias lets one configuration create resources in more than one region.

```hcl
provider "aws" {
  region = "ap-south-1"
}

provider "aws" {
  alias  = "hyderabad"
  region = "ap-south-2"
}

resource "aws_dynamodb_table" "feature_flags" {
  name             = "payroll-feature-flags"
  billing_mode     = "PAY_PER_REQUEST"
  hash_key         = "flag"
  stream_enabled   = true
  stream_view_type = "NEW_AND_OLD_IMAGES"

  attribute {
    name = "flag"
    type = "S"
  }

  replica {
    region_name = "ap-south-2"
  }
}

resource "aws_s3_bucket" "payslips_dr" {
  provider = aws.hyderabad
  bucket   = "payroll-payslips-dr-ap-south-2"
}
```

*One default provider for Mumbai and an aliased provider for Hyderabad. The `replica` block turns the DynamoDB table into a global table. Streams with NEW_AND_OLD_IMAGES are the classic setting for global table replicas.*

In a real repository the whole region stack is usually one Terraform module, called once per region. Hyderabad is then the same code as Mumbai with different inputs, never a hand made copy.

---

## 7. A Failover, Step by Step

Here is what happens if the Mumbai home region becomes unhealthy for India tenants.

![Failover flow in two rows. First row: health check fails because the Mumbai ALB is down. Route 53 failover sends traffic to Hyderabad. The database is promoted so Hyderabad now accepts writes. Second row: the warm standby scales up, ECS tasks from 2 to 12. The service is back inside the 1 hour RTO, shown as the black outcome box.](../images/aws-multi-region-architecture/1796033338471-369456790.png)

*Routing moves in about a minute. Promoting data and scaling compute take the rest of the time.*

1. **Detect:** a Route 53 health check on the Mumbai ALB fails three checks in a row and the CloudWatch alarm pages the on call engineer.
2. **Route:** the failover record starts answering with the Hyderabad ALB. New connections go there.
3. **Promote data:** the on call engineer runs the Aurora global failover so the Hyderabad cluster accepts writes.
4. **Scale:** the ECS service in Hyderabad grows from 2 warm tasks to 12, either by a scaling policy or a runbook command.
5. **Verify:** synthetic logins and a test payroll run pass; status page updated.
6. **Fail back later:** once Mumbai is healthy, rebuild it as the secondary and switch back during a quiet window.

Charvi ran this exact drill in a staging copy before the German contract was signed. The first run took 52 minutes because the app had a hard coded Mumbai SQS queue URL. After moving every region specific value into SSM Parameter Store per region, the second drill took 14 minutes. The EU stack in Frankfurt, with its Ireland standby, passed the same drill. EU staff now saw pages in about 400 milliseconds instead of 2.4 seconds, and no EU employee record ever left the EU.

> 💡 **The real lesson**
> 
> Charvi did not copy everything everywhere. The design started from three questions: who is served where, which data is allowed where, and how long can we be down. The answers decided which data went into global replication and which stayed pinned to a home region.

---

## 8. Common Myths

**✅ Pros**

- Reality: Multi-AZ in one region covers most failures; multi-region is for regional events, latency or residency.
- Reality: replicating all data to all regions can break data residency rules.
- Reality: a standby that has never been failed over is a guess, not a plan.
- Reality: active active needs a clear conflict strategy, not just two copies of the app.

**❌ Cons**

- Myth: every serious app must run in many regions.
- Myth: more replication is always safer.
- Myth: once the standby region exists, you are protected.
- Myth: active active is simply running the same app twice.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Hard coding region names, ARNs or queue URLs | The app in the standby region calls Mumbai and fails with it | Read region specific values from per region config like SSM Parameter Store |
| Forgetting non data dependencies | Secrets, KMS keys, ECR images or quotas are missing in the second region | Replicate secrets and images, and raise service quotas in advance |
| Writing in two regions with no conflict plan | Last writer wins silently overwrites a payroll change | Pin writes for an item to one home region or design idempotent updates |
| Never testing failover | The first real failover takes hours | Run a game day every quarter and time it against the RTO |
| Using a global table for personal data with residency rules | Data lands in a region the law does not allow | Partition personal data by home region |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| When would you choose multi-region over Multi-AZ? | Regional RTO needs, global latency, residency; cost and complexity trade off |
| Active active vs active passive? | Where writes happen, conflict handling, cost, RTO and RPO |
| How does Route 53 help? | Latency, geolocation and failover policies with health checks and low TTL |
| How do you replicate an Aurora database across regions? | Aurora Global Database, one writer region, switchover vs failover |
| How do you handle data residency? | Home region per tenant, no global replication of personal data |

#### A weak answer and a strong one

> I would deploy the app in two regions and use Route 53 so if one goes down the other one works.

> First I ask why we need it: resilience, latency or residency, and what RTO and RPO the business wants. For a payroll product with EU customers I used a home region per tenant, Route 53 failover records with health checks, Aurora Global Database to a standby region in the same geography, and a DynamoDB global table only for non personal config. We drilled failover every quarter and brought it from 52 minutes down to 14.

The strong answer starts from requirements, names real services and ends with a measured result.

---

## 11. Try This Today

This exercise stays inside the AWS Free Tier if you delete everything afterwards.

- **Create a global table:** in the DynamoDB console in ap-south-1, create an on demand table, then add a replica in ap-south-2 from the Global tables tab.
- **Watch replication:** put an item in Mumbai and read it in Hyderabad with `aws dynamodb get-item --region ap-south-2`. Notice how quickly it appears.
- **Create a conflict:** update the same item in both regions within a second and see which value survives.
- **Clean up:** delete the replica first, then the table, so nothing keeps billing.

---

## 12. Key Takeaways

- Multi-region means one application in several AWS Regions, with clear rules for routing, data and failover.
- Pick the driver first: resilience, latency or data residency. Each leads to a different design.
- Active passive is simpler; active active is faster but needs a conflict strategy; home region designs suit residency.
- Route 53 failover, latency and geolocation records with health checks steer users between regions.
- Aurora Global Database, DynamoDB global tables and S3 replication move data, but only replicate what is allowed to travel.
- A failover plan only counts once you have timed it in a drill.
- Next up is **Migration Strategies (6Rs)**, which shows how teams decide what to do with each application when they move to AWS.
