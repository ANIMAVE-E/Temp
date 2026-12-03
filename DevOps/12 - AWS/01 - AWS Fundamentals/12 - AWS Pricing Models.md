# AWS Pricing Models

*AWS › AWS Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-aws-pricing-models

Aarav was a platform engineer at an HR tech startup in Bengaluru. The product parsed resumes for recruiters, and it ran entirely on AWS in the Mumbai Region: 14 API servers that never turned off, 20 worker servers that parsed resumes for about 6 hours every night, a PostgreSQL database on RDS and a few dev machines. Every single resource was billed at the full On-Demand rate.

In March the monthly bill crossed ₹9.5 lakh. The CFO came to Aarav's desk with a printout and a simple target: cut 30% by the end of the quarter, and do not touch any feature. Aarav's first idea was to shut things down. But the API servers were busy all day, and the parsing jobs were the core of the product.

The real problem was not how much they used. It was how they paid for it. AWS sells the same server at very different prices depending on how you commit, and this lesson shows how Aarav used that.

![Map of this topic. A black header node, AWS Pricing Models, points to a dashed group of six parts in two rows. Top row: How AWS charges, compute, storage and transfer. On-Demand and Spot, flexible or interruptible. Savings Plans and RIs, commit and save. Bottom row: Picking a model, a simple decision path. Aarav's 9.5 lakh rupee bill, cut without losing features. Interview questions, what they really ask.](../images/aws-aws-pricing-models/1796033183711-850300583.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Pricing Model Is

> 💡 **In one line**
> 
> An AWS pricing model is the deal under which you pay for a resource: On-Demand with no commitment, Savings Plans or Reserved Instances for a 1 or 3 year commitment at a big discount, or Spot for spare capacity that is very cheap but can be taken back.

The server is the same in every case. An `m7g.large` bought On-Demand, covered by a Savings Plan or launched as Spot has the same CPU, memory and network. Only the price and the rules change.

AWS pricing follows three simple ideas: pay as you go, save when you commit, and pay less per unit as you use more. Most services also charge on more than one dimension.

- **Compute:** per second or per hour of running time, as with EC2, Fargate and RDS, or per request and duration, as with Lambda.
- **Storage:** per GB per month, such as S3 and EBS, often with different storage classes at different prices.
- **Data transfer:** data coming into AWS from the internet is free. Data going out to the internet, and data between Regions and between Availability Zones, is charged per GB.
- **Requests and features:** API calls, S3 requests, provisioned IOPS and extras like NAT Gateway hours.

> Two teams can run the exact same architecture and pay very different bills.

---

## 2. On-Demand: Full Price, Full Freedom

On-Demand is the default. You launch, you pay for what runs, you stop, and billing stops. Linux and Windows EC2 instances are billed per second with a 60 second minimum. There is no commitment and no upfront payment.

It is the right choice for new workloads whose size you do not know yet, short experiments, and spiky traffic above your steady baseline. It is the wrong choice for servers that run 24 hours a day for years, which is exactly what Aarav's API fleet was doing.

---

## 3. Savings Plans and Reserved Instances

If you know you will use a steady amount of compute, AWS rewards a 1 or 3 year commitment with a large discount. You can pay all upfront, partly upfront or nothing upfront; more upfront means a slightly bigger discount.

- **Compute Savings Plans:** you commit to a fixed amount of spend per hour, for example $6.40 an hour. The discount applies automatically to EC2 in any instance family, size, Region or OS, plus Fargate and Lambda. Up to 66% off.
- **EC2 Instance Savings Plans:** the same idea but locked to one instance family in one Region, such as m7g in Mumbai. Up to 72% off.
- **Reserved Instances:** the older model for EC2, and still the main way to reserve RDS, ElastiCache, OpenSearch and Redshift capacity. Standard RIs give up to 72% off; Convertible RIs allow changes for a smaller discount.

Cost Explorer can tell you how much to commit based on what you actually ran. Aarav asked it for a one year, no upfront Compute Savings Plan based on the last 30 days.

```bash
aws ce get-savings-plans-purchase-recommendation \
  --savings-plans-type COMPUTE_SP \
  --term-in-years ONE_YEAR \
  --payment-option NO_UPFRONT \
  --lookback-period-in-days THIRTY_DAYS \
  --query 'SavingsPlansPurchaseRecommendation.SavingsPlansPurchaseRecommendationSummary.{Hourly:HourlyCommitmentToPurchase,MonthlySavings:EstimatedMonthlySavingsAmount,Percent:EstimatedSavingsPercentage}' \
  --output table
```

*Recommendations need Cost Explorer turned on in the account. Amounts are in US dollars.*

For Aarav's account the result looked like this; your numbers will differ.

```plaintext
-------------------------------------------
|  GetSavingsPlansPurchaseRecommendation  |
+----------+------------------+-----------+
|  Hourly  |  MonthlySavings  |  Percent  |
+----------+------------------+-----------+
|  6.40    |  2914.30         |  38.72    |
+----------+------------------+-----------+
```

> **Note**
> 
> A Savings Plan is a billing discount, not a server. You keep launching normal instances, and AWS applies the discount to the matching usage every hour. Unused commitment for an hour is simply lost, so commit to your steady floor, not your peak.

---

## 4. Spot: Spare Capacity at a Steep Discount

Spot Instances use EC2 capacity that nobody else is paying for at that moment. They can cost up to 90% less than On-Demand. The catch: when AWS needs the capacity back, it gives a two minute interruption notice and then stops or terminates the instance.

That is perfect for work that can restart: batch jobs, CI runners, image processing, data pipelines and stateless workers in an Auto Scaling group. It is a poor fit for a single database or anything that must not stop. You can check recent Spot prices from the CLI.

```bash
aws ec2 describe-spot-price-history \
  --region ap-south-1 \
  --instance-types m7g.large \
  --product-descriptions "Linux/UNIX" \
  --start-time 2026-11-28T00:00:00Z \
  --query 'SpotPriceHistory[0:3].[AvailabilityZone,SpotPrice,Timestamp]' \
  --output table
```

```plaintext
------------------------------------------------------------
|                 DescribeSpotPriceHistory                 |
+---------------+------------+-----------------------------+
|  ap-south-1a  |  0.032400  |  2026-11-28T06:11:40+00:00  |
|  ap-south-1b  |  0.031800  |  2026-11-28T04:52:17+00:00  |
|  ap-south-1c  |  0.033100  |  2026-11-28T02:30:05+00:00  |
+---------------+------------+-----------------------------+
```

Prices are per hour in US dollars and change slowly with supply and demand. You never bid any more; you simply pay the current Spot price.

Aarav moved the night parsing workers into an Auto Scaling group that runs only on Spot and spreads across several instance types, so losing one type does not stop the jobs.

```hcl
resource "aws_autoscaling_group" "parser" {
  name                = "resume-parser"
  min_size            = 0
  max_size            = 20
  desired_capacity    = 0
  vpc_zone_identifier = var.private_subnet_ids

  mixed_instances_policy {
    instances_distribution {
      on_demand_base_capacity                  = 0
      on_demand_percentage_above_base_capacity = 0
      spot_allocation_strategy                 = "price-capacity-optimized"
    }

    launch_template {
      launch_template_specification {
        launch_template_id = aws_launch_template.parser.id
        version            = "$Latest"
      }

      override {
        instance_type = "m7g.large"
      }

      override {
        instance_type = "m6g.large"
      }

      override {
        instance_type = "c7g.xlarge"
      }
    }
  }
}
```

*`price-capacity-optimized` picks Spot pools that are both cheap and less likely to be interrupted.*

---

## 5. The Models Side by Side

| Model | Commitment | Typical discount vs On-Demand | Best for |
|---|---|---|---|
| On-Demand | None | 0% | New, unknown or spiky workloads |
| Compute Savings Plans | Spend per hour for 1 or 3 years | Up to 66% | Steady compute across EC2, Fargate and Lambda |
| EC2 Instance Savings Plans | One family in one Region, 1 or 3 years | Up to 72% | Stable fleets that will not change family |
| Reserved Instances | Specific instance or DB class, 1 or 3 years | Up to 72% | RDS, ElastiCache, OpenSearch, Redshift |
| Spot Instances | None, but can be interrupted | Up to 90% | Batch, CI, stateless and fault tolerant work |
| Dedicated Hosts | On-Demand or reserved | Costs more | Licences tied to physical cores, compliance |

---

## 6. Choosing the Right Model

![Decision flow from top to bottom. A black node, A workload to price, leads to a yellow decision, Runs steadily for 1 to 3 years? Yes leads to a white node, Savings Plan or RI, commit and save up to 72%. No leads to a second yellow decision, Fine if stopped with 2 minutes notice? Yes leads to a white node, Spot, up to 90% off. No leads to a white node, On-Demand, full price and no commitment.](../images/aws-aws-pricing-models/1796033185063-462670070.png)

*Two questions decide most pricing choices: is it steady, and can it be interrupted?*

Real accounts mix all three. The usual pattern is to cover the steady floor with a Savings Plan, run interruptible work on Spot, and let On-Demand absorb whatever is left.

![Blended bill in two rows. First row from left to right: Total compute need, one month of usage. Then a yellow node, Steady baseline, Compute Savings Plan. Then Daily peaks, On-Demand via scaling. That leads to the second row: a yellow node, Night batch jobs, Spot workers, then a black node, Blended bill, about 39% lower.](../images/aws-aws-pricing-models/1796033186978-434387654.png)

*Each slice of usage gets the cheapest model that fits its behaviour.*

---

## 7. Aarav's Bill, Fixed Properly

1. **Measure first:** group the last 3 months in Cost Explorer by service and by usage type to see what was steady and what was not.
2. **Rightsize and switch to Graviton:** move the API from m6i.xlarge to m7g.large where load tests allowed, before buying any commitment.
3. **Cover the floor:** buy a one year, no upfront Compute Savings Plan at $6.40 an hour, sized to the lowest hourly usage, not the average.
4. **Move batch to Spot:** the 20 night workers run in the Spot only Auto Scaling group, and the job queue retries any interrupted task.
5. **Reserve the database:** buy a one year Reserved Instance for the RDS instance, which had run unchanged for 18 months.
6. **Stop idle dev:** schedule dev servers to stop from 9 PM to 9 AM and on weekends.

> 💡 **What changed for Aarav**
> 
> No feature changed and no user noticed. The next full month came in at about ₹5.8 lakh instead of ₹9.5 lakh, a 39% drop, which beat the CFO's 30% target. Savings Plan coverage sat around 85% of steady compute, and the night jobs finished on time even on the two nights when some Spot workers were interrupted.

---

## 8. Common Myths and Mistakes

**✅ Pros**

- Reality: Spot is used in production every day for stateless and batch work with retries.
- Reality: Compute Savings Plans follow you across instance families, Regions, Fargate and Lambda.
- Reality: inbound data is free, but outbound, cross Region and cross AZ traffic is charged.
- Reality: rightsizing before committing avoids locking in waste for a year.

**❌ Cons**

- Myth: Spot is only for experiments and never for production.
- Myth: a commitment locks you to one server type forever.
- Myth: data transfer is free on AWS.
- Myth: buy the biggest Savings Plan first, then optimise later.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Committing to peak usage | You pay for unused commitment every quiet hour | Commit to the steady floor only |
| Buying a 3 year plan for a new product | The architecture changes and the discount is wasted | Start with 1 year, no upfront |
| Running a single database on Spot | An interruption takes the whole app down | Use On-Demand or a Reserved Instance for it |
| Ignoring data transfer | Cross AZ chatter and NAT Gateway costs surprise you | Check usage types in Cost Explorer |
| Committing before rightsizing | You lock in oversized instances | Rightsize and test Graviton first |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Name the EC2 pricing models | On-Demand, Savings Plans, Reserved Instances, Spot, Dedicated Hosts |
| Savings Plans vs Reserved Instances? | Spend per hour commitment and flexibility vs a specific instance; RIs still used for RDS |
| When is Spot a bad idea? | Stateful single instances and anything that cannot handle a 2 minute notice |
| How much should you commit? | The steady floor from Cost Explorer data, after rightsizing |
| What costs surprise teams most? | Data transfer out, cross AZ traffic, NAT Gateways, idle resources |

#### A weak answer and a strong one

> AWS has On-Demand and Reserved Instances. Reserved is cheaper so we should use it for everything.

> I match the model to the workload. The steady floor goes on a Compute Savings Plan, sized from Cost Explorer after rightsizing. Interruptible batch work runs on Spot with retries and several instance types. On-Demand covers peaks, and RDS gets a Reserved Instance. On an HR tech platform that took the bill from 9.5 to 5.8 lakh rupees a month without changing features.

The strong answer shows judgement about which workload gets which model, and proves it with a result.

---

## 10. Try This Today

Everything here is free to look at, even on a new account.

- **Step 1:** open the AWS Pricing Calculator and price one `m7g.large` in ap-south-1 for a month On-Demand, then with a one year Compute Savings Plan. Note the difference.
- **Step 2:** run the `describe-spot-price-history` command above for the same type and compare the hourly Spot price.
- **Step 3:** in Cost Explorer, group last month's cost by usage type and find your largest data transfer line.
- **Step 4:** write down which of your own workloads would fit Savings Plans, Spot or On-Demand, using the decision flow from section 6.

---

## 11. Key Takeaways

- The same server costs very different amounts depending on the pricing model.
- On-Demand is flexible, Savings Plans and RIs reward commitment, and Spot is cheapest but interruptible.
- Compute Savings Plans are the most flexible commitment; RIs still matter for RDS and other databases.
- Rightsize first, commit to the steady floor, put batch on Spot and let On-Demand take the peaks.
- Data transfer out and between AZs is a real cost line, so watch it.
- Next up is **AWS Free Tier**, which explains what a new account can use without paying and how to avoid surprise charges while you learn.
