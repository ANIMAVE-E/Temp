# Compute Cost Optimization

*AWS › Cost Optimization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-compute-cost-optimization

Reyansh was the only DevOps engineer at a logistics SaaS company in Pune that tracked about 40,000 trucks for transporters across India. In October the AWS bill came in at ₹11.8 lakh, and EC2 alone was ₹7.2 lakh of it. The CFO sent a short message on Slack: "Cloud is now our second biggest cost after salaries. Can we cut 30% without breaking anything?"

Reyansh opened the console and counted 46 running instances. Most were m5.2xlarge machines picked two years earlier because "bigger is safer". Average CPU across the fleet was 9%. The 18 dev and staging servers ran all night and all weekend while nobody used them. Every single instance was paid at the full On-Demand rate. Reyansh had six weeks and a rule from the CTO: no outages.

![Map of this topic. A black header node reads Compute Cost Optimization and points to six parts in a dashed box. Rightsizing, using Compute Optimizer findings, in yellow. Spot without fear, using mixed instance groups, in yellow. Pricing models, On-Demand, Savings Plans and Spot, in white. Graviton and schedules, cheaper chips and turning servers off at night, in white. Reyansh's bill, from 7.2 to 3.9 lakh, in white. Interview questions, what they really ask, in grey.](../images/aws-compute-cost-optimization/1796023648874-561982177.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Compute Cost Optimization Really Means

> 💡 **In one line**
> 
> Compute cost optimization is paying only for the compute your workloads truly need, by running the right size and type of machine, for only the hours it is needed, at the cheapest pricing model the workload can safely use.

Compute means EC2 instances, plus the containers and functions that run on them through ECS, EKS, Fargate and Lambda. On most AWS bills it is the biggest single line, which is why it is the first place to look.

There are four levers, and the order matters:

- **Size:** is each instance the right family and size for its real CPU and memory use?
- **Hours:** does it need to run 24x7, or only during office hours or while a job runs?
- **Pricing model:** On-Demand, Savings Plans, Reserved Instances or Spot.
- **Chip:** can it move to AWS Graviton (Arm) instances, which cost less per hour for the same size?

Commit money only after you have fixed size and hours. Otherwise you lock in waste for one or three years.

---

## 2. Rightsizing With Real Data

Guessing sizes is how Reyansh's company ended up with m5.2xlarge everywhere. AWS Compute Optimizer reads CloudWatch metrics and tells you which instances are over or under provisioned. It is free at the default level, which looks back 14 days, and it needs at least 30 hours of metrics before it says anything. First, opt in once per account:

```bash
aws compute-optimizer update-enrollment-status --status Active
```

*Turns on Compute Optimizer for this account. Results start appearing after it has enough metrics.*

Then ask for EC2 recommendations and keep only the columns you care about:

```bash
aws compute-optimizer get-ec2-instance-recommendations \
  --region ap-south-1 \
  --query 'instanceRecommendations[].[instanceName,currentInstanceType,finding,recommendationOptions[0].instanceType]' \
  --output text
```

*`finding` is Overprovisioned, Underprovisioned or Optimized. `recommendationOptions[0]` is the top suggestion.*

On Reyansh's account the output looked like this; yours will differ:

```plaintext
api-prod-1        m5.2xlarge   Overprovisioned   m6i.large
api-prod-2        m5.2xlarge   Overprovisioned   m6i.large
reports-worker    c5.4xlarge   Overprovisioned   c6i.xlarge
tracking-ingest   m5.xlarge    Optimized         m5.xlarge
redis-cache       r5.large     Underprovisioned  r6i.xlarge
```

Notice the last line. The Redis cache was short of memory, so rightsizing there means growing it.

> **Note**
> 
> By default EC2 does not send memory metrics to CloudWatch, so Compute Optimizer judges memory blindly. Install the CloudWatch agent on your instances before trusting a downsize for memory heavy apps like Java services or Redis.

---

## 3. The Pricing Models Compared

The same m7g.large instance can cost very different amounts per hour depending on how you pay. The maximum discounts below are the figures AWS publishes; real discounts depend on the instance type, region and term.

| Model | Max discount vs On-Demand | Commitment | Best fit |
|---|---|---|---|
| On-Demand | None | None, pay per second for Linux | Spiky, short lived or unknown workloads |
| Compute Savings Plans | Up to 66% | $ per hour for 1 or 3 years | Steady baseline that may change family, region, or move to Fargate and Lambda |
| EC2 Instance Savings Plans | Up to 72% | $ per hour, one family in one region | Steady baseline you are sure stays on, say, m7g in Mumbai |
| Reserved Instances | Up to 72% | Specific instance attributes for 1 or 3 years | Older setups, and services like RDS that use RIs |
| Spot Instances | Up to 90% | None, but AWS can take it back with 2 minutes notice | Stateless web tiers, CI runners, batch and queue workers |

![Decision flow for choosing how to pay for compute. First, a yellow box: rightsize first so the size matches real usage. Then a white box asks what kind of load it is. Three branches follow: steady 24x7 load is covered with Savings Plans, stateless load that can restart runs on Spot in yellow, and spiky or short lived load stays on On-Demand. All three branches join a black box, blended fleet, lowest cost per hour.](../images/aws-compute-cost-optimization/1796023649641-307514301.png)

*Most healthy fleets use all three models at once, each for the part of the load it fits.*

---

## 4. Savings Plans in Practice

A Savings Plan is a promise to spend a fixed amount per hour, for example $2.10 per hour, for one or three years. Usage up to that amount is billed at the discounted rate. Anything above it is billed On-Demand. You never get a refund for unused commitment, so you size it to your lowest steady usage, not your average.

Cost Explorer can suggest the commitment from your last 30 days of usage:

```bash
aws ce get-savings-plans-purchase-recommendation \
  --savings-plans-type COMPUTE_SP \
  --term-in-years ONE_YEAR \
  --payment-option NO_UPFRONT \
  --lookback-period-in-days THIRTY_DAYS \
  --query 'SavingsPlansPurchaseRecommendation.SavingsPlansPurchaseRecommendationSummary.[HourlyCommitmentToPurchase,EstimatedSavingsPercentage,EstimatedMonthlySavingsAmount]' \
  --output text
```

*Asks for a one year, no upfront Compute Savings Plan. Each Cost Explorer API call costs $0.01.*

After rightsizing, Reyansh got this back: commit $2.10 per hour, save about 27% on covered usage, about $1,140 per month. Your numbers will differ.

```plaintext
2.10    27.36    1140.52
```

Reyansh bought a little less than suggested, $1.80 per hour, because the dev servers were about to be scheduled off at night and the baseline would drop further. Under committing slightly is cheap. Over committing is money burnt every hour for a year.

---

## 5. Spot Without Fear

Spot Instances are spare EC2 capacity sold at a deep discount. The catch is that EC2 can reclaim them with a two minute warning. That sounds scary, but stateless services behind a load balancer handle it well when you follow three rules: spread across several instance types, spread across all Availability Zones, and keep a small On-Demand base.

Here is the API tier as a Terraform Auto Scaling group with a mixed instances policy:

```hcl
resource "aws_autoscaling_group" "api" {
  name                = "api-prod"
  min_size            = 4
  max_size            = 12
  desired_capacity    = 6
  vpc_zone_identifier = var.private_subnet_ids
  target_group_arns   = [aws_lb_target_group.api.arn]
  health_check_type   = "ELB"
  capacity_rebalance  = true

  mixed_instances_policy {
    instances_distribution {
      on_demand_base_capacity                  = 2
      on_demand_percentage_above_base_capacity = 0
      spot_allocation_strategy                 = "price-capacity-optimized"
    }

    launch_template {
      launch_template_specification {
        launch_template_id = aws_launch_template.api.id
        version            = "$Latest"
      }

      override {
        instance_type = "m8g.large"
      }
      override {
        instance_type = "m7g.large"
      }
      override {
        instance_type = "m6g.large"
      }
    }
  }
}
```

*Two On-Demand instances always run. Everything above that is Spot, spread over three Graviton types.*

- **on_demand_base_capacity = 2:** the first two instances are always On-Demand, so the service never drops to zero.
- **on_demand_percentage_above_base_capacity = 0:** every instance above the base is Spot.
- **price-capacity-optimized:** the allocation strategy AWS recommends; it picks pools with spare capacity and low price, so interruptions are rarer.
- **capacity_rebalance = true:** when EC2 sends a rebalance recommendation, the group launches a replacement before the old instance is taken away.

![Spot interruption flow in two rows. Top row, left to right: a mixed Auto Scaling group with 2 On-Demand instances and the rest Spot. EC2 warns with a rebalance recommendation or a 2 minute notice, in yellow. Capacity Rebalancing starts a new node. Bottom row: the old node drains and is removed from the target group, then a black box says users notice nothing and the service keeps serving.](../images/aws-compute-cost-optimization/1796023650476-724953946.png)

*With a mixed group and Capacity Rebalancing, a Spot interruption becomes a routine replacement.*

An instance can also check for its own notice through the instance metadata service. This is how a worker finishes or hands back its current job:

```bash
TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 300")
curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/spot/instance-action
```

*Uses IMDSv2. The path returns 404 until an interruption is scheduled.*

```plaintext
{"action": "terminate", "time": "2026-11-18T08:22:00Z"}
```

---

## 6. Graviton and Turning Things Off

#### Move to Graviton

Graviton instances use AWS designed Arm chips and carry a `g` in the family name: t4g, m7g, c7g, r8g and so on. For the same size they usually cost around 20% less per hour than the matching Intel instance. Java, Node.js, Python and Go services generally run unchanged once you build an arm64 container image or use an arm64 AMI. Check native libraries and agents before you switch.

#### Stop what nobody uses

Reyansh's 18 dev and staging servers were needed about 12 hours a day on weekdays, that is 60 of the 168 hours in a week. Stopping them outside those hours cuts their compute hours by about 64%. A small script driven by a tag does the job:

```bash
#!/usr/bin/env bash
set -euo pipefail

REGION="ap-south-1"
ACTION="${1:-stop}"

case "$ACTION" in
  stop) STATE="running" ;;
  start) STATE="stopped" ;;
  *) echo "usage: $0 stop|start" >&2; exit 1 ;;
esac

ids=$(aws ec2 describe-instances --region "$REGION" \
  --filters "Name=tag:Schedule,Values=office-hours" "Name=instance-state-name,Values=$STATE" \
  --query 'Reservations[].Instances[].InstanceId' --output text)

if [ -z "$ids" ]; then
  echo "Nothing to $ACTION"
  exit 0
fi

read -r -a list <<< "$ids"
aws ec2 "$ACTION-instances" --region "$REGION" --instance-ids "${list[@]}" --output text > /dev/null
echo "$ACTION requested for ${#list[@]} instances: ${list[*]}"
```

*office-hours.sh: stops or starts every instance tagged Schedule=office-hours. Run it at 9 PM and 9 AM on weekdays from a scheduled CI job or cron.*

```plaintext
stop requested for 3 instances: i-0a41c2e9b7d3f5a10 i-03f8e1d2c4b6a7980 i-0d92b7a6c5e4f3120
```

For bigger setups, AWS publishes a ready made solution called Instance Scheduler on AWS that does the same from a tag and a schedule table. Remember that a stopped instance still pays for its EBS volumes and any public IPv4 address it holds.

---

## 7. Reyansh's Plan, Step by Step

Here is what Reyansh actually did over six weeks, in this order.

1. **Measure:** installed the CloudWatch agent for memory metrics and opted in to Compute Optimizer. Waited two weeks for clean data.
2. **Schedule:** tagged the 18 dev and staging servers `Schedule=office-hours` and ran the start and stop script on weekdays.
3. **Rightsize:** moved the API tier from m5.2xlarge to large sized instances and grew the under sized Redis node, one service per day with a rollback plan.
4. **Graviton:** built arm64 images for the Java API and moved it to m7g, after a load test showed the same p99 latency.
5. **Spot:** put the API tier and the report workers in mixed instance groups with two On-Demand base instances.
6. **Commit:** only then bought a one year Compute Savings Plan at $1.80 per hour for the remaining steady baseline.

The November EC2 bill came in at ₹3.9 lakh, down from ₹7.2 lakh. In the third week a Spot interruption hit two API nodes during peak dispatch hours. Capacity Rebalancing replaced them, the load balancer drained the old ones, and the only sign of it was a line in the Auto Scaling activity history.

> 💡 **What changed**
> 
> The application code did not change at all. Reyansh changed size, hours, chip and pricing model, in that order, and let data rather than fear decide each step.

---

## 8. Common Myths

**✅ Pros**

- Reality: stateless services behind a load balancer run happily on Spot with a small On-Demand base.
- Reality: Compute Savings Plans follow you across instance families, sizes, regions, Fargate and Lambda.
- Reality: rightsizing often grows some instances; the goal is fit, not small.
- Reality: most managed language runtimes run on Graviton with little more than an arm64 build.

**❌ Cons**

- Myth: Spot is only for throwaway experiments.
- Myth: committing to Savings Plans locks you to one instance type forever.
- Myth: rightsizing means shrinking everything.
- Myth: moving to Arm means rewriting the application.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Buying Savings Plans before rightsizing | You commit to paying for waste for a year or more | Fix size and hours first, then commit on the new baseline |
| Committing to 100% of current usage | When usage drops you still pay the full commitment | Cover the lowest steady usage, often 60 to 80% of it |
| Running a single node database on Spot | An interruption takes the database down | Use Spot only for stateless or retryable work |
| Using one Spot instance type in one AZ | A capacity shortage leaves the group short | Diversify types and AZs with price-capacity-optimized |
| Rightsizing on CPU alone | Memory heavy apps run out of memory after a downsize | Collect memory metrics with the CloudWatch agent first |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How would you cut an EC2 bill by 30%? | Rightsize, schedule, Graviton, Spot, then commit, in that order, with data |
| Savings Plans vs Reserved Instances? | Dollar per hour commitment vs instance attributes; Compute SP covers Fargate and Lambda |
| When is Spot a bad idea? | Stateful single nodes, long jobs that cannot checkpoint, strict latency with no spare capacity |
| How does an app learn of a Spot interruption? | 2 minute notice in instance metadata and EventBridge; rebalance recommendations come earlier |
| Why can a downsize cause an outage? | Memory not measured by default; check CloudWatch agent data and roll out gradually |

#### A weak answer and a strong one

> I would buy Reserved Instances and use Spot Instances because they are cheaper.

> First I measure: Compute Optimizer plus memory metrics from the CloudWatch agent. Then I fix size and hours, schedule non production off at night, and move suitable services to Graviton. Stateless tiers go into mixed instance groups with an On-Demand base and price-capacity-optimized Spot. Only then do I buy a Compute Savings Plan for the lowest steady baseline. On my last project that took EC2 from 7.2 to 3.9 lakh a month with no outage.

The strong answer has an order, names real tools and settings, explains the risk control and ends with a measured result.

---

## 11. Try This Today

All of this is free or costs a few paise, and none of it changes a running workload.

- **Opt in:** run `aws compute-optimizer update-enrollment-status --status Active` on your free tier account. Basic recommendations are free.
- **Read Spot prices:** run `aws ec2 describe-spot-price-history --region ap-south-1 --instance-types m7g.large --product-descriptions "Linux/UNIX" --max-items 6` and compare with the On-Demand price on the EC2 pricing page.
- **See your spend:** open Cost Explorer in the console, filter on EC2 compute and group by instance type.
- **Test the scheduler safely:** tag one instance `Schedule=office-hours` and run `aws ec2 stop-instances --instance-ids <id> --dry-run`. A *DryRunOperation* error means you have permission and nothing was stopped.

---

## 12. Key Takeaways

- Fix size and hours before you commit any money.
- Compute Optimizer gives free, data driven rightsizing; add memory metrics before trusting it fully.
- Savings Plans cover the steady baseline, Spot covers stateless extra capacity, On-Demand covers the rest.
- Mixed instance groups with an On-Demand base, several instance types and Capacity Rebalancing make Spot safe.
- Graviton and office hour schedules are some of the quickest wins on any bill.
- Next up is **Three-Tier Architecture**, which shows how the web, application and data tiers of a classic AWS app fit together.
