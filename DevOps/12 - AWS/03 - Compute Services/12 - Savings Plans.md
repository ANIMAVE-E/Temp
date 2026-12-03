# Savings Plans

*AWS › Compute Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-savings-plans

Esha ran the platform team at a lending fintech in Gurugram. In January the company had bought three year Standard Reserved Instances for 20 `m5.2xlarge` servers to cut costs. In March the engineering team moved the main API to Graviton `m7g` instances because load tests showed about 20 percent better price performance. Nobody told finance. The `m5` RIs stopped matching anything, and for nine months the company paid for reservations nobody used while also paying On-Demand for the new servers.

By the time Esha noticed, the waste had crossed ₹14 lakh. The CFO wanted a rule: no more commitments that break when engineers make good technical decisions. The company's compute had also spread out. Part of it now ran on EKS with Fargate, and a growing set of Lambda functions handled loan document checks. Total compute was about 9,400 USD a month at On-Demand rates.

Esha needed a discount that followed the money, not the machine. That is exactly what a Savings Plan is.

![Map of this topic. A black header node named Savings Plans points to six parts. What a plan is, commit USD per hour. Sizing it right, steady floor and SP rates. The plan types, Compute and EC2 Instance. Buying and tracking, utilization and coverage. How an hour bills, the order of discounts. And interview questions, what they ask.](../images/aws-savings-plans/1796033047186-115235850.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Savings Plan Actually Is

> 💡 **In one line**
> 
> A Savings Plan is a one or three year promise to spend a fixed amount of US dollars per hour on eligible compute, which AWS rewards by billing that usage at lower Savings Plan rates no matter which instance you run.

With a Reserved Instance you commit to instance attributes. With a Savings Plan you commit to **spend**, for example 7.50 USD per hour. Every hour, AWS applies that amount to your eligible usage at discounted rates. Anything above it is billed On-Demand. Anything below it is still paid.

- **Term:** one year or three years.
- **Payment:** All Upfront, Partial Upfront or No Upfront, just like RIs.
- **Automatic:** nothing to attach to instances. The discount is applied on the bill.
- **Shared:** in an AWS Organization the benefit is shared across accounts by default, and you can restrict this in billing preferences.

---

## 2. The Plan Types

| Plan type | Discount | Applies to | Flexibility |
|---|---|---|---|
| Compute Savings Plans | Up to 66 percent | EC2, Fargate on ECS and EKS, Lambda | Any family, size, Region, OS, tenancy |
| EC2 Instance Savings Plans | Up to 72 percent | EC2 in one family in one Region | Any size, OS, tenancy and zone in that family |
| SageMaker AI Savings Plans | Up to 64 percent | SageMaker AI instance usage | Any instance family, size and Region |

AWS has added Savings Plans for other services over time, so check the Savings Plans page in the Billing and Cost Management console for the current list. For DevOps work, the first two types matter most.

> **Note**
> 
> Savings Plans never apply to Spot Instances. Spot is already discounted, and it is billed at the Spot price whether or not you own a plan.

---

## 3. How an Hour Gets Billed

![Order in which discounts apply each hour, in two rows. Top row: eligible usage on EC2, Fargate and Lambda, then Reserved Instances applied first, then EC2 Instance Savings Plans applied next, highlighted yellow. Bottom row: Compute Savings Plans applied to the highest discount usage first, highlighted yellow, then remaining usage billed On-Demand, then unused commitment lost for that hour, shown in black.](../images/aws-savings-plans/1796033047841-960260497.png)

*RIs go first, then the narrow plan, then the flexible plan. What is left is On-Demand.*

- **RIs first:** if you still own Reserved Instances, they cover matching usage before any Savings Plan.
- **Narrow before broad:** EC2 Instance Savings Plans apply before Compute Savings Plans.
- **Best discount first:** within a plan, AWS applies the commitment to the usage with the highest savings percentage first, which gets you the most value.
- **Use it or lose it:** commitment not used in an hour does not roll into the next hour.

One detail trips up almost everyone: the commitment is measured at **Savings Plan rates**, not On-Demand rates. If your plan saves about 30 percent, a 7.50 USD commitment covers roughly 10.70 USD of On-Demand usage every hour.

---

## 4. Sizing the Commitment

The safe rule is to commit to the floor of your hourly spend, not the average. Esha pulled 60 days of hourly data. Usage peaked at about 17 USD an hour on weekday afternoons but never fell below about 10.70 USD at night and on weekends.

![Steps to size a Savings Plan, in two rows. Top row: hourly spend over the last 60 days, then the steady floor of 10.7 USD an hour at On-Demand rates highlighted yellow, then convert it to the Savings Plan rate, about 30 percent lower. Bottom row: commit below it at 7.50 USD per hour highlighted yellow, then track utilization and coverage monthly, then layer more later with small extra plans, shown in black.](../images/aws-savings-plans/1796033048638-643410241.png)

*Commit to the floor, convert to SP rates, and add more in small steps.*

```bash
aws ce get-savings-plans-purchase-recommendation \
  --savings-plans-type COMPUTE_SP \
  --term-in-years ONE_YEAR \
  --payment-option NO_UPFRONT \
  --lookback-period-in-days SIXTY_DAYS \
  --query 'SavingsPlansPurchaseRecommendation.SavingsPlansPurchaseRecommendationSummary.{Commitment:HourlyCommitmentToPurchase,SavingsPct:EstimatedSavingsPercentage,MonthlySavings:EstimatedMonthlySavingsAmount}'
```

*Cost Explorer recommendation for a one year, No Upfront Compute Savings Plan. Each Cost Explorer API call costs 0.01 USD.*

```plaintext
{
    "Commitment": "7.612",
    "SavingsPct": "23.8",
    "MonthlySavings": "2241.06"
}
```

This output is shaped like a real response; your numbers will differ. The savings percentage is across all eligible spend, including the peak hours the plan does not cover, so it is lower than the plan's own discount. Esha rounded down to 7.50 USD, leaving room for a quieter month.

---

## 5. Buying and Tracking a Plan

#### Find the offering

```bash
aws savingsplans describe-savings-plans-offerings \
  --plan-types Compute \
  --durations 31536000 \
  --payment-options "No Upfront" \
  --currencies USD \
  --query 'searchResults[].{Id:offeringId,Type:planType,Payment:paymentOption}'
```

*31536000 seconds is one year. A Compute plan is global, so there is no Region filter.*

```plaintext
[
    {
        "Id": "7d1f6c3a-2b84-4e95-a0c7-5e9b8d2f1a46",
        "Type": "Compute",
        "Payment": "No Upfront"
    }
]
```

#### Buy it

```bash
aws savingsplans create-savings-plan \
  --savings-plan-offering-id 7d1f6c3a-2b84-4e95-a0c7-5e9b8d2f1a46 \
  --commitment "7.50"
```

*This is a real purchase with no dry run option. Most teams buy through the console, where the cost is shown before you confirm.*

You can also pass `--purchase-time` to queue a plan for a future date, which is how teams line up a renewal before the old plan expires. AWS lets you return a recently bought plan only within a short window and under conditions such as a small hourly commitment, so read the current terms before relying on that.

#### Check utilization and coverage

```bash
aws ce get-savings-plans-utilization \
  --time-period Start=2026-11-01,End=2026-11-30 \
  --query 'Total.Utilization'
```

```plaintext
{
    "TotalCommitment": "5220",
    "UsedCommitment": "5194.9",
    "UnusedCommitment": "25.1",
    "UtilizationPercentage": "99.52"
}
```

29 days is 696 hours, and 696 times 7.50 is the 5,220 USD total commitment. Utilization near 100 percent means the plan is sized well. Coverage answers the other question: how much of your eligible spend ran under a plan.

```bash
aws ce get-savings-plans-coverage \
  --time-period Start=2026-11-01,End=2026-11-30 \
  --granularity MONTHLY \
  --query 'SavingsPlansCoverages[0].Coverage'
```

```plaintext
{
    "SpendCoveredBySavingsPlans": "7421.3",
    "OnDemandCost": "2041.3",
    "TotalCost": "9462.6",
    "CoveragePercentage": "78.43"
}
```

Healthy pattern: utilization close to 100 percent and coverage somewhere around 70 to 85 percent. The uncovered part is the peak, which is cheaper to leave On-Demand or move to Spot than to over commit.

---

## 6. Savings Plans Compared With Reserved Instances

|  | Reserved Instances | Compute Savings Plans | EC2 Instance Savings Plans |
|---|---|---|---|
| You commit to | Instance attributes | USD per hour | USD per hour in one family and Region |
| Change instance family | Only Convertible, by exchange | Yes, automatically | No |
| Change Region | No | Yes | No |
| Covers Fargate and Lambda | No | Yes | No |
| Capacity reservation | Zonal RIs only | No | No |
| Sell if unused | Standard RIs on the Marketplace | No | No |

If you need guaranteed capacity, pair a Savings Plan with an On-Demand Capacity Reservation. The plan gives the price, the reservation gives the capacity.

---

## 7. Esha's Commitment, Done Properly

1. **Rightsize first:** finish the Graviton move and trim idle dev servers so the floor reflects the real future fleet.
2. **Measure the floor:** 60 days of hourly spend showed about 10.70 USD at On-Demand rates.
3. **Pick the flexible type:** a one year, No Upfront Compute Savings Plan, because the team was still moving work to Fargate and Lambda.
4. **Commit below the floor:** 7.50 USD per hour instead of the 7.61 recommended.
5. **Alert on waste:** AWS Budgets now emails the team if Savings Plans utilization drops below 95 percent.
6. **Layer later:** after three steady months, add a second small plan rather than one large one.

> 💡 **What changed**
> 
> In June the payments team moved a batch service from EC2 to Fargate and rewrote two jobs as Lambda functions. Under the old RIs that would have stranded more money. This time utilization stayed above 99 percent, because the Compute Savings Plan simply followed the spend. The company saves about ₹1.9 lakh a month, and engineers no longer need finance's permission to change instance types.

---

## 8. Common Myths

**✅ Pros**

- Reality: Compute Savings Plans follow you across families, Regions, Fargate and Lambda.
- Reality: usage above the commitment is simply billed On-Demand, with no penalty.
- Reality: the commitment is measured at Savings Plan rates, so it covers more On-Demand usage than its face value.
- Reality: Spot is never covered, so plan Spot and Savings Plans as separate layers.

**❌ Cons**

- Myth: a Savings Plan locks you to one instance type like an RI.
- Myth: going above your commitment costs extra fees.
- Myth: a 7.50 USD commitment covers exactly 7.50 USD of On-Demand usage.
- Myth: a Savings Plan makes Spot even cheaper.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Committing to average spend | Nights and weekends leave commitment unused | Commit to the floor of hourly spend |
| Buying before rightsizing | You pay for oversized servers for years | Rightsize and migrate first, then commit |
| One big three year plan | Hard to adjust as the business changes | Layer several smaller plans over time |
| Ignoring existing RIs | RIs cover usage first, the plan sits idle | Check RI coverage before sizing the plan |
| Never checking utilization | Waste grows silently for months | Set a Budgets alert on utilization |

---

## 10. Interview Questions on This Topic

Expect Savings Plans in FinOps, cloud architect and senior DevOps interviews, often next to RIs and Spot.

| Question | What a strong answer includes |
|---|---|
| What is a Savings Plan? | USD per hour commitment, 1 or 3 years, applied automatically at lower rates |
| Compute vs EC2 Instance plan? | Flexibility across services and Regions vs deeper discount in one family |
| How do you size it? | Floor of hourly spend, convert to SP rates, commit slightly below |
| What does Savings Plans not cover? | Spot, and services outside the plan type |
| Utilization vs coverage? | How much of the commitment is used vs how much of the spend is covered |

#### A weak answer and a strong one

> Savings Plans are like Reserved Instances but more flexible, so we buy them to save money.

> A Savings Plan commits to a USD amount per hour for one or three years. A Compute plan applies across EC2 families, Regions, Fargate and Lambda, while an EC2 Instance plan gives a deeper discount in one family and Region. I size it from the hourly floor, not the average, remembering the commitment is at SP rates. At my last company, RIs were stranded by a Graviton move, so we switched to a 7.50 USD Compute plan, kept utilization above 99 percent and saved about ₹1.9 lakh a month.

The strong answer compares the two types, explains sizing and the SP rate detail, and ties it to a real result. A common follow up is "would you still buy RIs?", so be ready to mention RDS and other services with reserved pricing.

---

## 11. Try This Today

About 20 minutes and no purchase.

- **Open the console:** go to Billing and Cost Management, then Savings Plans, and read the Recommendations page for a Compute plan. Console pages are free.
- **Read the offerings:** run the `describe-savings-plans-offerings` command from section 5 with All Upfront and No Upfront and compare.
- **Do the sizing maths:** take any steady hourly spend, say 2 USD at On-Demand rates, apply a 30 percent discount, and work out the commitment that covers it.
- **Find your floor:** in Cost Explorer, group EC2, Fargate and Lambda cost by hour for 14 days and write down the lowest steady hour.

---

## 12. Key Takeaways

- A Savings Plan commits to USD per hour of spend, not to specific instances.
- Compute plans cover EC2, Fargate and Lambda across families and Regions; EC2 Instance plans trade flexibility for a deeper discount.
- RIs apply first, then EC2 Instance plans, then Compute plans, and unused commitment is lost each hour.
- Size from the hourly floor at SP rates, then layer extra plans over time.
- Watch utilization and coverage monthly, and never expect a plan to touch Spot.
- Next up is **Lambda**, which runs your code without servers to manage at all, and whose usage a Compute Savings Plan can also cover.
