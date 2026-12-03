# Multi-Region

*AWS › High Availability & Disaster Recovery*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-multi-region

Harsh was the only SRE at an edtech company in Pune that ran online mock tests for engineering entrance exams. Everything lived in one AWS region, Mumbai: an Application Load Balancer, 14 ECS tasks, an Aurora MySQL cluster across three Availability Zones and an S3 bucket full of answer sheets and result PDFs. Multi-AZ had saved them twice already, so the setup felt safe.

Then the founder asked a simple question in a board meeting: "What happens if the whole Mumbai region has a bad day on result day, when 4 lakh students log in within an hour?" Harsh ran a paper drill that weekend. The plan was to restore the latest Aurora snapshot and rebuild the stack in Hyderabad. On paper it took 9 hours. The AMIs, container images, secrets, KMS keys and TLS certificates all lived only in Mumbai, and the Hyderabad region was not even enabled on the account. That was the day Harsh learned that multi-region is not a switch. It is a list of things you copy, one by one, before you need them.

![Map of this topic. A black header node reads Multi-Region and points to six parts. What it means, one app in two or more regions, in yellow. Copying the rest, AMIs, images, secrets and keys, in yellow. Global or regional, what lives where. Two regions in code, Terraform provider aliases. Replicating data, S3, DynamoDB and Aurora. And interview questions, what they really ask, in grey.](../images/aws-multi-region/1796033842551-950532849.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Multi-Region Really Means

> 💡 **In one line**
> 
> Multi-region means running or being ready to run your workload in two or more AWS Regions, with the data, artifacts, secrets and infrastructure already copied, so the failure of one whole region does not take your product down.

An AWS **Region** such as `ap-south-1` (Mumbai) or `ap-south-2` (Hyderabad) is a separate geographic area with its own set of Availability Zones. Regions are built to be isolated from each other. A problem in one region usually stays in that region, which is exactly why a second region protects you from things Multi-AZ cannot.

Multi-AZ protects you from losing a data centre. Multi-region protects you from losing a whole region, from a bad regional deployment of your own stack, and sometimes from a legal rule that data must also exist somewhere else. It also costs more and adds real complexity, so it should be a deliberate choice for important workloads, not a default.

---

## 2. Global or Regional: What Lives Where

The first surprise for most engineers is how much of AWS is regional. If a resource is regional, your second region does not have it until you put it there.

| Service or resource | Scope | What it means for a second region |
|---|---|---|
| IAM users, roles, policies | Global | Available everywhere, nothing to copy |
| Route 53 hosted zones | Global | One zone can point to both regions |
| CloudFront distributions | Global | Can use origins in either region |
| S3 buckets | Regional (names are global) | Create a second bucket and set up replication |
| EC2 AMIs and EBS snapshots | Regional | Copy them with copy-image or copy-snapshot |
| ECR repositories | Regional | Turn on cross region replication |
| KMS keys | Regional | Use multi-Region keys or create new keys |
| Secrets Manager secrets | Regional | Replicate the secret to the other region |
| ACM certificates for an ALB | Regional | Request a certificate in the second region too |
| Service quotas | Per region | Request increases before the day you need them |

Two extra details catch people. Regions launched after March 2019, Hyderabad included, are **opt-in**, so someone has to enable them for the account. And a certificate that CloudFront uses must live in `us-east-1`, even when everything else is in India.

```bash
aws account get-region-opt-status --region-name ap-south-2
```

*Checks whether the Hyderabad region is enabled for this account.*

```plaintext
{
    "RegionName": "ap-south-2",
    "RegionOptStatus": "ENABLED"
}
```

---

## 3. Active Passive or Active Active

There are two broad ways to use a second region.

- **Active passive:** one region serves all traffic and the other waits. The standby can be tiny (a pilot light) or a smaller running copy (a warm standby). Route 53 failover routing sends users to it only when health checks fail.
- **Active active:** both regions serve real users at the same time, usually with Route 53 latency based routing or AWS Global Accelerator. It gives the fastest recovery but forces you to solve writes happening in two places.

Harsh picked active passive with a warm standby. The Hyderabad side keeps a load balancer, 2 ECS tasks and an Aurora reader running all the time, so a failover means scaling up and promoting, not building from scratch.

![Architecture of Harsh's setup. Students, 4 lakh on result day, go to Route 53 in black, which uses failover with a health check. The primary path goes to ap-south-1 Mumbai in yellow with an ALB, ECS and the Aurora writer. A dashed path, only if Mumbai fails, goes to ap-south-2 Hyderabad with an ALB, 2 ECS tasks and an Aurora reader. Mumbai sends data to Hyderabad through Aurora Global Database, and through S3 replication and ECR replication.](../images/aws-multi-region/1796033843691-129152533.png)

*Mumbai serves everyone. Hyderabad stays warm and current, ready to take over.*

---

## 4. Replicating the Data Layer

Data is the hardest part, because it changes every second. AWS gives each data service its own replication feature, and all of them are asynchronous by default, so the second region is always slightly behind.

| Data store | Cross region feature | Typical lag | Writes in the second region |
|---|---|---|---|
| S3 | Cross Region Replication (CRR) | Seconds to minutes; RTC targets 15 minutes | Separate bucket, can replicate both ways |
| DynamoDB | Global tables | Usually around a second | Yes, every replica accepts writes |
| Aurora MySQL or PostgreSQL | Aurora Global Database | Usually under a second | Only after switchover or failover |
| RDS MySQL, PostgreSQL, MariaDB | Cross region read replica | Seconds, depends on load | Only after promotion |
| ElastiCache for Redis OSS or Valkey | Global Datastore | Usually under a second | Only after promotion |

#### S3 Cross Region Replication

Both buckets need versioning turned on. Then you attach a replication configuration that names an IAM role S3 can assume and the destination bucket.

```json
{
  "Role": "arn:aws:iam::111122223333:role/s3-crr-results",
  "Rules": [
    {
      "ID": "results-to-hyderabad",
      "Priority": 1,
      "Status": "Enabled",
      "Filter": {},
      "DeleteMarkerReplication": { "Status": "Disabled" },
      "Destination": {
        "Bucket": "arn:aws:s3:::examly-results-hyd",
        "StorageClass": "STANDARD"
      }
    }
  ]
}
```

*replication.json: copy every new object from the Mumbai results bucket to the Hyderabad bucket.*

```bash
aws s3api put-bucket-replication \
  --bucket examly-results-mum \
  --replication-configuration file://replication.json

aws s3api head-object --bucket examly-results-mum \
  --key results/2026/mock-41/rank-list.pdf \
  --query ReplicationStatus
```

*The second command checks one object. The source shows COMPLETED once the copy has landed in Hyderabad.*

```plaintext
"COMPLETED"
```

> **Note**
> 
> Replication only copies objects written after the rule is in place. Older objects need S3 Batch Replication. Harsh had 1.8 TB of old result PDFs and ran a one time batch job for them.

#### DynamoDB global tables

```bash
aws dynamodb update-table --table-name exam-sessions \
  --stream-specification StreamEnabled=true,StreamViewType=NEW_AND_OLD_IMAGES \
  --region ap-south-1

aws dynamodb update-table --table-name exam-sessions \
  --replica-updates '[{"Create":{"RegionName":"ap-south-2"}}]' \
  --region ap-south-1
```

*Turn on streams with new and old images, then add a Hyderabad replica. The table becomes a global table.*

Global tables use last writer wins when the same item is changed in two regions at once. That is fine for session data, and risky for things like wallet balances.

#### Aurora Global Database

```bash
aws rds describe-global-clusters --global-cluster-identifier examly-global \
  --query 'GlobalClusters[0].GlobalClusterMembers[].[DBClusterArn,IsWriter]' \
  --output text
```

*Lists the clusters in the global database and which one is the writer.*

```plaintext
arn:aws:rds:ap-south-1:111122223333:cluster:examly-mumbai	True
arn:aws:rds:ap-south-2:111122223333:cluster:examly-hyderabad	False
```

---

## 5. Copying Everything Else

A replicated database is useless if the application cannot start next to it. This is the part Harsh's paper drill exposed.

![The four layers a second region needs, in two rows. First row: data, S3, DynamoDB and Aurora, in yellow, then artifacts, AMIs and ECR images, then secrets and keys, Secrets Manager and KMS. Second row: infra and quotas, Terraform, ACM and limits, leading to a black outcome node, region 2 ready, which serves on its own.](../images/aws-multi-region/1796033844519-40108542.png)

*If any layer is missing, the failover stops at that layer.*

```bash
aws ec2 copy-image --source-region ap-south-1 \
  --source-image-id ami-0c4f2b7e91d3a8b65 \
  --name worker-2026-11-30 --region ap-south-2

aws secretsmanager replicate-secret-to-regions \
  --secret-id prod/examly/db \
  --add-replica-regions Region=ap-south-2

aws kms replicate-key --key-id mrk-4d2c9a1b7e8f40a6b3c5d6e7f8091a2b \
  --replica-region ap-south-2
```

*Copy the worker AMI, replicate the database secret, and replicate a multi-Region KMS key (key IDs that start with mrk-).*

On Harsh's account the secret replication returned this; your ARN will differ.

```plaintext
{
    "ARN": "arn:aws:secretsmanager:ap-south-1:111122223333:secret:prod/examly/db-Xy12Ab",
    "ReplicationStatus": [
        {
            "Region": "ap-south-2",
            "KmsKeyId": "alias/aws/secretsmanager",
            "Status": "InProgress"
        }
    ]
}
```

For container images, one ECR replication rule copies every pushed image to Hyderabad, so the standby ECS service can always pull the same tag.

```bash
aws ecr put-replication-configuration \
  --replication-configuration '{"rules":[{"destinations":[{"region":"ap-south-2","registryId":"111122223333"}]}]}'
```

---

## 6. Two Regions in Terraform

Clicking the same stack into a second region by hand guarantees drift. In Terraform, you declare a second `aws` provider with an `alias` and pass it to resources or modules.

```hcl
provider "aws" {
  region = "ap-south-1"
}

provider "aws" {
  alias  = "hyd"
  region = "ap-south-2"
}

resource "aws_s3_bucket" "results" {
  bucket = "examly-results-mum"
}

resource "aws_s3_bucket" "results_hyd" {
  provider = aws.hyd
  bucket   = "examly-results-hyd"
}

resource "aws_s3_bucket_versioning" "results" {
  bucket = aws_s3_bucket.results.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_versioning" "results_hyd" {
  provider = aws.hyd
  bucket   = aws_s3_bucket.results_hyd.id
  versioning_configuration {
    status = "Enabled"
  }
}

module "app_hyd" {
  source = "./modules/app"
  providers = {
    aws = aws.hyd
  }
  desired_tasks = 2
}
```

*One configuration, two regions. The app module is the same code Mumbai uses, called with the Hyderabad provider and a smaller task count.*

The same idea exists in CloudFormation as **StackSets**, which deploy one template to several regions and accounts. Whichever tool you use, the rule is that region two is built from the same code as region one, with only sizes and names changed.

---

## 7. Harsh's Drill, Replayed Properly

Three months later Harsh ran a real game day on a Saturday morning, with the founder watching. This was the sequence.

1. **Check readiness:** confirm Aurora replication lag is under a second and the latest ECR image tag exists in Hyderabad.
2. **Simulate the failure:** block the Mumbai ALB health check path so Route 53 marks the primary unhealthy.
3. **Watch DNS move:** with a 60 second TTL, test clients reached Hyderabad in about 3 minutes.
4. **Promote the database:** run a switchover of the Aurora global database so Hyderabad becomes the writer.
5. **Scale up:** raise the Hyderabad ECS service from 2 tasks to 14.
6. **Verify:** log in as a test student, submit a mock test and download a result PDF.
7. **Fail back later:** reverse the steps in a quiet window, because going home is also a change.

```bash
aws rds switchover-global-cluster \
  --global-cluster-identifier examly-global \
  --target-db-cluster-identifier arn:aws:rds:ap-south-2:111122223333:cluster:examly-hyderabad

aws ecs update-service --cluster examly-hyd --service api \
  --desired-count 14 --region ap-south-2
```

*Switchover is the planned, no data loss move. In a real regional outage you would use failover-global-cluster with --allow-data-loss instead.*

The whole drill took 18 minutes, against the 9 hours on paper. The cost of the warm standby was about 22% of the Mumbai bill, which the founder approved after seeing the clock.

> 💡 **What changed**
> 
> Hyderabad did not become magical. Harsh simply made sure every layer, from data to secrets to quotas, already existed there and was tested, so failover became a few commands instead of a rebuild.

---

## 8. Common Myths

**✅ Pros**

- Reality: Multi-AZ covers most failures; multi-region is for the rare regional event and is a business decision.
- Reality: cross region replication is asynchronous, so a few seconds of data can be lost in a hard failover.
- Reality: IAM is global, but AMIs, secrets, keys, certificates and quotas are regional and must be prepared.
- Reality: a standby that is never tested usually fails on the day it is needed.

**❌ Cons**

- Myth: every production app on AWS must run in two regions.
- Myth: a second region always means zero data loss.
- Myth: once the database is replicated, the second region is ready.
- Myth: you can set up multi-region once and forget about it.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Replicating only the database | App cannot start: no AMI, image, secret or certificate | Use a checklist for every regional resource |
| Forgetting the opt-in region | Hyderabad calls fail during the incident | Enable the region and test a deploy there |
| Default quotas in region two | Scaling to 14 tasks hits a vCPU or task limit | Request matching quotas in advance |
| Long DNS TTLs | Users keep hitting the dead region for an hour | Keep TTLs around 60 seconds on failover records |
| Writing in both regions by accident | Conflicting updates and lost writes | Pick one writer unless the data is designed for it |
| Never running a drill | Hidden gaps appear at 2 AM | Run a game day at least twice a year |

---

## 10. Interview Questions on This Topic

Multi-region questions show up in senior DevOps and SRE interviews, often as a design discussion.

| Question | What a strong answer includes |
|---|---|
| Multi-AZ versus multi-region? | Data centre failure versus region failure, cost and complexity difference |
| Active passive versus active active? | Recovery time, write conflicts, cost, routing policy used |
| How do you replicate data across regions? | S3 CRR, DynamoDB global tables, Aurora Global Database, async lag |
| What else must exist in region two? | AMIs, ECR images, secrets, KMS keys, ACM certificates, quotas |
| How do you prove it works? | Game days, switchover drills, measured recovery time |

#### A weak answer and a strong one

> Multi-region means deploying the app in two regions so it is highly available.

> Multi-region means the workload can run from a second region if one region fails. I would start active passive with a warm standby: Aurora Global Database and S3 replication for data, ECR replication and copied AMIs for artifacts, replicated secrets and multi-Region KMS keys, and the same Terraform with a provider alias. Route 53 failover with a 60 second TTL moves users. In our last drill the switch took 18 minutes.

The strong answer lists the layers beyond the database, names real services and ends with a measured number from a drill.

---

## 11. Try This Today

This costs a few rupees at most and stays inside the free tier for small files.

- **Make two buckets:** one in `ap-south-1` and one in another region you have enabled, both with versioning on.
- **Add a replication rule:** use the console wizard, which can create the IAM role for you, or the JSON above.
- **Upload a file:** then run `aws s3api head-object` on both buckets and watch the status change from PENDING to COMPLETED and REPLICA.
- **Write your checklist:** list every regional resource your current project uses and mark which ones already exist in a second region.
- **Clean up:** delete the objects, all versions and both buckets when you finish.

---

## 12. Key Takeaways

- Multi-region protects against a whole region failing; Multi-AZ protects against a data centre failing.
- Most AWS resources are regional, so AMIs, images, secrets, keys, certificates and quotas must be prepared in region two.
- S3 CRR, DynamoDB global tables and Aurora Global Database replicate data asynchronously.
- Active passive with a warm standby is the usual first step; active active needs a plan for writes.
- Build both regions from the same Terraform code and prove the setup with regular drills.
- Next up is **Backup Strategies**, which covers how to keep copies you can restore even when replication faithfully copies a mistake.
