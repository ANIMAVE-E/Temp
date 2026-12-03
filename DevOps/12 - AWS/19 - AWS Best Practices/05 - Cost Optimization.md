# Cost Optimization

*AWS › AWS Best Practices*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-cost-optimization

Aarav was the only platform engineer at an edtech startup in Pune that sold live coding classes to college students. In January the AWS bill was about $5,200 a month, roughly ₹4.5 lakh. By October it had climbed to $13,400, a little over ₹11.5 lakh, while active students had grown by only 30%. The founders called a meeting, put the invoice on the screen and asked one question: why?

Aarav had no clean answer. Nobody had tagged anything, so the bill was one giant number. Staging ran all night and all weekend. Developers spun up servers for demos and forgot them. The CFO gave a target: bring the monthly bill down by 30% in one quarter, without slowing the product or hurting the students who paid ₹2,999 a month for live classes.

Aarav did not start by deleting things at random. The work followed a simple order that any team can copy: see where the money goes, remove the obvious waste, rightsize what is left, then pay a lower rate for what you keep. This lesson walks through that order with the real commands.

![Map of this topic. A black header node, Cost Optimization, points to a dashed box with six parts in two columns. See the spend, with Cost Explorer and tags. Guardrails, with Budgets and anomaly alerts. Waste and rightsizing, covering idle disks and oversized servers. Pay a lower rate, with Savings Plans and Spot. Storage and transfer, covering lifecycle rules, gp3 and endpoints. Interview questions, what they really ask.](../images/aws-cost-optimization/1796033511671-98541969.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Cost Optimization Really Means

> 💡 **In one line**
> 
> Cost optimization on AWS is the ongoing practice of paying only for what your workload actually needs, by reducing waste, matching resources to real usage and buying that usage at the lowest sensible rate, without hurting reliability or speed.

It is one of the six pillars of the AWS Well-Architected Framework, next to security, reliability, performance efficiency, operational excellence and sustainability. The key word is *optimization*, not *cutting*. A cheaper system that falls over during exam season is not optimized.

Every line on an AWS bill is roughly **usage multiplied by rate**. You can lower usage by deleting, stopping, shrinking or tiering resources. You can lower the rate by committing to Savings Plans or by using Spot capacity. Good teams work on both, in that order, because committing to a discount on waste just locks the waste in.

![The cost optimization loop from top to bottom. First row: See, spend by service and team, highlighted in yellow, then Remove waste, idle disks, IPs and night servers. Second row: Rightsize, match size to real usage, then Lower the rate, commit to the new baseline, highlighted in yellow. Below them is Govern and repeat, with budgets, alerts and a monthly review that starts the loop again, shown in black.](../images/aws-cost-optimization/1796033513000-50150063.png)

*Commit to a discount only after waste is gone and sizes are right. Then repeat every month.*

---

## 2. See Where the Money Goes

Cost Explorer is free in the console and shows at least the last 13 months of history at monthly or daily granularity. The same data is available from the CLI, which is handy for scripts and weekly reports. Each API request costs $0.01, so do not call it in a tight loop.

```bash
aws ce get-cost-and-usage \
  --time-period Start=2026-10-01,End=2026-11-01 \
  --granularity MONTHLY \
  --metrics UnblendedCost \
  --group-by Type=DIMENSION,Key=SERVICE \
  --query 'ResultsByTime[0].Groups[].[Keys[0],Metrics.UnblendedCost.Amount]' \
  --output text | sort -t$'\t' -k2 -rn | head -6
```

*Last month's spend grouped by service, highest first. `UnblendedCost` is what you were actually charged for each line.*

This is what Aarav saw for October in AWS CloudShell; your services and numbers will differ.

```plaintext
Amazon Elastic Compute Cloud - Compute	5862.4108723961
EC2 - Other	3118.0712044108
Amazon Relational Database Service	2141.5530119874
Amazon Simple Storage Service	1287.9022371455
AmazonCloudWatch	412.3601945512
Amazon Virtual Private Cloud	298.1200000000
```

Two lines stood out. **EC2 - Other** at over $3,100 is not servers at all: it holds EBS volumes, snapshots, NAT gateway charges and data transfer. And **Amazon Virtual Private Cloud** includes the charge for public IPv4 addresses, which AWS bills at $0.005 per hour for every public IPv4 address, attached or idle, since February 2024.

#### Tags turn one big number into owners

A bill nobody owns never goes down. Aarav asked every team to tag resources with `team` and `env`, then activated those keys as cost allocation tags. Activated tags only apply to costs from that point onwards and can take up to 24 hours to show in Cost Explorer.

```bash
aws ce update-cost-allocation-tags-status \
  --cost-allocation-tags-status TagKey=team,Status=Active TagKey=env,Status=Active

aws ce get-cost-and-usage \
  --time-period Start=2026-11-01,End=2026-11-29 \
  --granularity MONTHLY \
  --metrics UnblendedCost \
  --group-by Type=TAG,Key=team \
  --query 'ResultsByTime[0].Groups[].[Keys[0],Metrics.UnblendedCost.Amount]' \
  --output text
```

*Activate two tag keys, then group this month's spend by the team tag.*

```plaintext
team$	2904.1187730021
team$data	3377.6509914470
team$payments	2210.8034461198
team$video	3065.2296103374
```

The `team$` line with an empty value is untagged spend, nearly $2,900. That became the first cleanup list. Tag policies in AWS Organizations can then enforce the allowed keys and values across accounts.

---

## 3. Guardrails: Budgets and Anomaly Alerts

Visibility after the month ends is too late. AWS Budgets warns you while the month is running, and Cost Anomaly Detection uses machine learning to flag unusual jumps per service. Aarav wrote both in Terraform so they live next to the rest of the infrastructure.

```hcl
resource "aws_budgets_budget" "monthly" {
  name         = "monthly-total"
  budget_type  = "COST"
  limit_amount = "11000"
  limit_unit   = "USD"
  time_unit    = "MONTHLY"

  notification {
    comparison_operator        = "GREATER_THAN"
    threshold                  = 80
    threshold_type             = "PERCENTAGE"
    notification_type          = "FORECASTED"
    subscriber_email_addresses = ["platform-team@example.com"]
  }

  notification {
    comparison_operator        = "GREATER_THAN"
    threshold                  = 100
    threshold_type             = "PERCENTAGE"
    notification_type          = "ACTUAL"
    subscriber_email_addresses = ["platform-team@example.com", "finance@example.com"]
  }
}

resource "aws_ce_anomaly_monitor" "services" {
  name              = "per-service-monitor"
  monitor_type      = "DIMENSIONAL"
  monitor_dimension = "SERVICE"
}

resource "aws_ce_anomaly_subscription" "daily" {
  name             = "daily-anomaly-email"
  frequency        = "DAILY"
  monitor_arn_list = [aws_ce_anomaly_monitor.services.arn]

  subscriber {
    type    = "EMAIL"
    address = "platform-team@example.com"
  }

  threshold_expression {
    dimension {
      key           = "ANOMALY_TOTAL_IMPACT_ABSOLUTE"
      match_options = ["GREATER_THAN_OR_EQUAL"]
      values        = ["100"]
    }
  }
}
```

*A monthly budget with a forecast alert at 80% and an actual alert at 100%, plus a daily anomaly email when a spike costs $100 or more.*

- **FORECASTED at 80%:** fires early in the month if the current pace will cross 80% of the limit, which gives you time to act.
- **ACTUAL at 100%:** fires when real spend crosses the limit, and goes to finance too.
- **DIMENSIONAL monitor on SERVICE:** watches each AWS service separately, so a sudden jump in NAT gateway data does not hide inside total spend.
- **ANOMALY_TOTAL_IMPACT_ABSOLUTE:** only emails when the estimated extra cost of an anomaly is at least $100, which keeps noise low.

> **Note**
> 
> Budgets and anomaly alerts only notify by default. They do not stop resources. Budget actions can apply an IAM or SCP policy or stop specific EC2 and RDS instances, but most teams start with alerts and a human decision.

---

## 4. Kill the Waste First

Waste is anything you pay for that nobody uses. It is the fastest and safest saving because removing it changes nothing for users.

```bash
aws ec2 describe-volumes \
  --filters Name=status,Values=available \
  --query 'sum(Volumes[].Size)'

aws ec2 describe-addresses \
  --query 'Addresses[?AssociationId==null].[PublicIp,AllocationId]' \
  --output text
```

*Total size in GiB of EBS volumes attached to nothing, then Elastic IPs that are not associated with anything.*

```plaintext
6144
13.233.41.17	eipalloc-0f3a9c27d1b84e5a2
65.0.118.204	eipalloc-08c1e5b7a4d93f601
3.110.92.58	eipalloc-0b7d24e9c6a15f3e8
```

Aarav found 6 TB of unattached volumes left behind by terminated demo servers and three idle Elastic IPs. Never delete a volume blindly. This small script snapshots each old unattached volume first, then deletes it, and does nothing unless you set `DRY_RUN=false`. Run it in CloudShell, which has GNU `date`.

```bash
#!/usr/bin/env bash
set -euo pipefail

DRY_RUN="${DRY_RUN:-true}"
CUTOFF=$(date -u -d '30 days ago' +%Y-%m-%dT%H:%M:%S)

aws ec2 describe-volumes \
  --filters Name=status,Values=available \
  --query "Volumes[?CreateTime<'${CUTOFF}'].VolumeId" \
  --output text | tr '\t' '\n' | while read -r vol; do
  [ -z "$vol" ] && continue
  echo "Snapshot and delete $vol"
  if [ "$DRY_RUN" = "false" ]; then
    snap=$(aws ec2 create-snapshot --volume-id "$vol" \
      --description "final copy of $vol" --query SnapshotId --output text)
    aws ec2 wait snapshot-completed --snapshot-ids "$snap"
    aws ec2 delete-volume --volume-id "$vol"
  fi
done
```

*Snapshot then delete unattached volumes older than 30 days. A snapshot keeps only used blocks and is far cheaper than the full volume.*

#### Turn off what nobody uses at night

Staging and QA ran 168 hours a week but were used about 60. Scheduled actions on the Auto Scaling group bring them to zero at 9 PM and back at 9 AM on weekdays, in Indian time.

```bash
aws autoscaling put-scheduled-update-group-action \
  --auto-scaling-group-name staging-api \
  --scheduled-action-name night-off \
  --recurrence "0 21 * * 1-5" --time-zone "Asia/Kolkata" \
  --min-size 0 --max-size 0 --desired-capacity 0

aws autoscaling put-scheduled-update-group-action \
  --auto-scaling-group-name staging-api \
  --scheduled-action-name morning-on \
  --recurrence "0 9 * * 1-5" --time-zone "Asia/Kolkata" \
  --min-size 2 --max-size 4 --desired-capacity 2
```

*Weekday schedule for the staging Auto Scaling group. Weekends stay off because nothing starts them on Saturday or Sunday.*

Going from 168 to 60 running hours cuts that environment's compute bill by about 64%. For single instances and RDS, the AWS Instance Scheduler solution does the same job with tags.

---

## 5. Rightsize Compute

Rightsizing means picking the instance size that fits the real load. AWS Compute Optimizer reads CloudWatch metrics and suggests better types. You opt in once, and it needs some days of metrics before its findings are useful.

```bash
aws compute-optimizer get-ec2-instance-recommendations \
  --query 'instanceRecommendations[].[instanceName,currentInstanceType,finding,recommendationOptions[0].instanceType]' \
  --output text
```

*Each instance's name, current type, finding and the top recommended type.*

```plaintext
api-prod-1	m5.2xlarge	Overprovisioned	m7i.xlarge
api-prod-2	m5.2xlarge	Overprovisioned	m7i.xlarge
worker-video-1	c5.4xlarge	Optimized	c5.4xlarge
reports-cron	r5.xlarge	Overprovisioned	r7i.large
```

The two API servers were m5.2xlarge machines averaging 9% CPU. Moving them to m7i.xlarge halves the vCPUs and memory and still leaves plenty of headroom. Aarav changed the launch template, rolled the Auto Scaling group with an instance refresh and watched p95 latency for a week before touching anything else.

The next step is **Graviton**. Arm based families such as m7g and c7g usually cost less than the matching Intel types and often perform better per vCPU. Most Java, Node.js, Python and Go services move with a rebuild of the container image for `linux/arm64`. Test first, because native libraries can surprise you.

---

## 6. Pay a Lower Rate for What You Keep

Once usage is clean and right sized, look at the rate. The decision is mostly about how steady and how interruptible each workload is.

![Decision flow for choosing a pricing model. First question in yellow: runs steadily all month, a baseline you will keep? If yes, go to Savings Plan, 1 or 3 year commitment, in black. If no, the second question in yellow: can it be interrupted, such as batch, CI or stateless workers? If yes, go to Spot Instances, up to 90% off On-Demand, in black. If no, go to On-Demand plus scheduling and scaling, in white.](../images/aws-cost-optimization/1796033515020-222900292.png)

*Steady baseline gets a commitment, interruptible work gets Spot, everything else stays On-Demand.*

| Option | Discount vs On-Demand | Commitment | Flexibility | Good fit |
|---|---|---|---|---|
| On-Demand | None | None | Full | Spiky or short lived work |
| Compute Savings Plans | Up to 66% | $ per hour for 1 or 3 years | Any instance family, size, Region, plus Fargate and Lambda | Steady compute baseline |
| EC2 Instance Savings Plans | Up to 72% | $ per hour for 1 or 3 years | One instance family in one Region | A stable fleet you will not change |
| Reserved Instances | Up to 72% | 1 or 3 years | Specific type and Region | RDS, ElastiCache, OpenSearch, Redshift |
| Spot Instances | Up to 90% | None | Can be reclaimed with a 2 minute notice | CI runners, batch, video encoding |

Cost Explorer can suggest the commitment from your own usage.

```bash
aws ce get-savings-plans-purchase-recommendation \
  --savings-plans-type COMPUTE_SP \
  --term-in-years ONE_YEAR \
  --payment-option NO_UPFRONT \
  --lookback-period-in-days THIRTY_DAYS \
  --query 'SavingsPlansPurchaseRecommendation.SavingsPlansPurchaseRecommendationSummary.[HourlyCommitmentToPurchase,EstimatedMonthlySavingsAmount,EstimatedSavingsPercentage]' \
  --output text
```

*Recommended hourly commitment, estimated monthly savings in USD and savings percentage for a one year, no upfront Compute Savings Plan.*

```plaintext
3.42	918.37	26.84
```

Aarav committed to $3.42 an hour, but only after rightsizing, because the recommendation looks back at the last 30 days. Committing first would have locked in the old m5.2xlarge waste. The video encoding workers moved to Spot through a mixed instances Auto Scaling group with several instance types, so one type running short did not stop the queue.

---

## 7. Storage and Data Transfer

Storage grows quietly because nothing ever forces you to delete it. Three changes saved Aarav the most here.

```json
{
  "Rules": [
    {
      "ID": "logs-age-out",
      "Filter": { "Prefix": "app-logs/" },
      "Status": "Enabled",
      "Transitions": [
        { "Days": 30, "StorageClass": "STANDARD_IA" },
        { "Days": 90, "StorageClass": "GLACIER_IR" }
      ],
      "Expiration": { "Days": 365 },
      "AbortIncompleteMultipartUpload": { "DaysAfterInitiation": 7 }
    }
  ]
}
```

*lifecycle.json: move application logs to Standard-IA after 30 days, Glacier Instant Retrieval after 90 days, delete after a year and clean up failed multipart uploads.*

```bash
aws s3api put-bucket-lifecycle-configuration \
  --bucket learnly-prod-logs \
  --lifecycle-configuration file://lifecycle.json

aws ec2 modify-volume --volume-id vol-0a1b2c3d4e5f60718 --volume-type gp3

aws ec2 create-vpc-endpoint \
  --vpc-id vpc-0c4d8e2f61a7b9350 \
  --vpc-endpoint-type Gateway \
  --service-name com.amazonaws.ap-south-1.s3 \
  --route-table-ids rtb-0e5a1c7d93b246f80 rtb-07b3f9e2c81d4a6e5
```

*Apply the lifecycle rule, convert a gp2 volume to gp3 while it stays online, and add a free S3 gateway endpoint to the private route tables.*

- **Lifecycle rules:** 41 TB of old logs were sitting in S3 Standard. Infrequent access tiers cost much less per GB. For data with unknown access patterns, S3 Intelligent-Tiering moves objects for you.
- **gp2 to gp3:** gp3 is about 20% cheaper per GB than gp2 and gives a baseline of 3,000 IOPS and 125 MB/s regardless of size. The change happens live.
- **S3 gateway endpoint:** private servers were pulling from S3 through the NAT gateway, which charges per GB processed. A gateway endpoint for S3 has no charge, so that traffic stopped paying NAT fees.

---

## 8. Aarav's Ten Weeks, Done Properly

1. **Week 1:** group October spend by service in Cost Explorer and share it with the founders.
2. **Week 2:** enforce `team` and `env` tags, activate them and send each team its own number.
3. **Week 3:** add the budget and anomaly alerts with Terraform.
4. **Weeks 4 and 5:** snapshot and delete 6 TB of unattached volumes, release idle Elastic IPs, schedule staging off at night.
5. **Weeks 6 and 7:** rightsize the API fleet with Compute Optimizer, convert gp2 to gp3, add lifecycle rules and the S3 endpoint.
6. **Week 8:** move video encoding to Spot.
7. **Week 9:** buy a one year Compute Savings Plan sized to the new, smaller baseline.
8. **Week 10:** start a monthly 30 minute cost review with each team lead.

By December the bill was $8,100 a month, about 40% lower than October, and the CFO's 30% target was beaten. p95 latency did not move, and no student noticed anything except that exam week ran smoothly.

> 💡 **What changed**
> 
> Aarav did not find one magic setting. The saving came from an order of work: see, remove waste, rightsize, then commit. And it stayed low because every team now sees its own number every month.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: cost is a design property, and engineers who build the system have the biggest levers.
- Reality: Savings Plans save the most when bought after cleanup and rightsizing.
- Reality: Spot suits any interruptible, stateless work, including production workers.
- Reality: costs drift back up within months without a recurring review.

**❌ Cons**

- Myth: cost is a finance problem, not an engineering one.
- Myth: buy a Savings Plan on day one and the job is done.
- Myth: Spot is only for experiments and side projects.
- Myth: one cleanup sprint fixes the bill for good.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Committing before rightsizing | You lock in a discount on waste for 1 to 3 years | Clean up and rightsize first, then commit to the new baseline |
| Deleting volumes without a snapshot | Someone's only copy of data is gone | Snapshot first, delete after a waiting period |
| Ignoring EC2 - Other | NAT, EBS and transfer costs grow unseen | Break it down by usage type in Cost Explorer |
| No tags, or tags not activated | Nobody owns any part of the bill | Enforce tags and activate them as cost allocation tags |
| Downsizing production in one jump | Latency spikes during peak traffic | Change one fleet at a time and watch p95 for a week |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Our AWS bill doubled. Where do you start? | Cost Explorer by service and usage type, tags for ownership, then waste before discounts |
| Savings Plans or Reserved Instances? | Compute SP for flexible compute, RIs still for RDS and other databases, size to baseline |
| When would you use Spot? | Interruptible, stateless work, 2 minute notice, diversify instance types |
| How do you stop surprise bills? | Budgets with forecast alerts, Cost Anomaly Detection, a monthly review |
| Why is EC2 - Other so high? | EBS, snapshots, NAT gateway processing, data transfer and idle IPs live there |

#### A weak answer and a strong one

> I would buy Reserved Instances and use smaller servers to bring the bill down.

> First I group spend by service and usage type in Cost Explorer and make sure tags are active, so every team owns a number. Then I remove waste like unattached volumes and idle IPs, schedule non production off at night and rightsize with Compute Optimizer. Only then I buy a Compute Savings Plan for the new baseline and move interruptible work to Spot. At my last company that order cut the bill by about 40% in ten weeks, and Budgets plus anomaly alerts kept it there.

The strong answer gives an order, explains why commitments come last and closes with a measured result.

---

## 11. Try This Today

Everything here is free on any AWS account, including a free tier one.

- **Look:** open Cost Explorer, group the last three months by service, then by usage type, and note your top three lines.
- **Guard:** create a monthly cost budget of $5 with a forecasted alert at 80% to your email.
- **Hunt:** in CloudShell run the `describe-volumes` and `describe-addresses` commands above and see if anything is idle.
- **Opt in:** turn on Compute Optimizer for your account and check its findings after a few days of running an instance.

---

## 12. Key Takeaways

- Every bill line is usage times rate, so lower usage first and then the rate.
- Cost Explorer plus activated cost allocation tags give every team its own number.
- Budgets with forecast alerts and Cost Anomaly Detection catch surprises during the month.
- Remove waste and rightsize before buying Savings Plans, or you lock waste in.
- gp3, S3 lifecycle rules, gateway endpoints and night schedules are quick, safe wins.
- Next up is **High Availability**, which shows how to keep an AWS application running when an instance or a whole Availability Zone fails.
