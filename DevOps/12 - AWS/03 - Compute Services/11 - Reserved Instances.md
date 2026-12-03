# Reserved Instances

*AWS › Compute Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-reserved-instances

Yuvan joined a payroll SaaS company in Chennai as its second DevOps engineer. The product ran on 24 `m6i.xlarge` instances in Mumbai, eight in each Availability Zone, and they had been running around the clock for 18 months. The bill for those servers alone was about ₹3 lakh a month at On-Demand rates. Six months earlier, a teammate had tried to fix that by buying Reserved Instances.

In the first week Yuvan opened Cost Explorer and saw something strange. The company was paying for 24 Reserved Instances and still paying On-Demand for 16 servers. Reservation utilization for October was 33 percent. The teammate had bought *zonal* RIs, all in `ap-south-1a`, but the Auto Scaling group spread servers over three zones. Only the eight servers in `1a` matched. The other 16 RIs sat unused, and the company had been paying twice for two thirds of the fleet.

Reserved Instances are simple once you see that they are a billing rule, not a server. This lesson shows how the rule works, how to buy correctly and how Yuvan fixed the mess with one command.

![Map of this topic. A black header node named Reserved Instances points to six parts. What an RI is, a billing discount. Buying and checking, offerings and utilization. The four choices, term, payment, class and scope. Yuvan's fix, zonal to regional. Size flexibility, normalization factors. And interview questions, what they ask.](../images/aws-reserved-instances/1796032905078-776014346.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Reserved Instance Actually Is

> 💡 **In one line**
> 
> A Reserved Instance is a one or three year commitment to pay for a specific kind of EC2 usage, which AWS rewards with a lower hourly rate that is applied automatically to matching running instances.

The name misleads many people. You do not get a special server, and nothing changes on your instances. Every hour, AWS billing looks at the instances you ran and the RIs you own. Where the attributes match, those hours are billed at the reserved rate. Standard RIs can save up to about 72 percent compared with On-Demand, with three year terms saving the most.

- **Instance attributes:** instance type or family, Region, platform such as Linux/UNIX, and tenancy. These must match for the discount to apply.
- **Hourly:** each RI covers up to one instance hour of matching usage every clock hour. Unused hours are lost, not carried forward.
- **Paid regardless:** you pay for every hour of the term whether you run matching instances or not.
- **Shared:** in an AWS Organization with consolidated billing, RI discounts are shared across member accounts by default.

![How billing applies Reserved Instances each hour. Hourly usage, 24 m6i.xlarge running, flows into a yellow step where billing matches RIs by type, Region, OS and tenancy. The result splits into three boxes side by side: matched hours billed at the RI rate in black, extra hours billed On-Demand in white, and unused RI hours that are still paid for in grey.](../images/aws-reserved-instances/1796032906314-989325475.png)

*Every hour, usage meets reservations. Matched hours are cheap, extra hours are On-Demand, and unused reservations are wasted money.*

---

## 2. The Four Choices You Make

| Choice | Options | What it changes |
|---|---|---|
| Term | 1 year or 3 years | Longer term gives a bigger discount and a longer lock in |
| Payment | All Upfront, Partial Upfront, No Upfront | More upfront gives a bigger discount |
| Offering class | Standard or Convertible | Standard is cheaper; Convertible can be exchanged |
| Scope | Regional or zonal | Regional is flexible; zonal also reserves capacity in one zone |

#### Standard versus Convertible

|  | Standard RI | Convertible RI |
|---|---|---|
| Discount | Highest | Lower than Standard |
| Change instance family | No | Yes, by exchanging for equal or greater value |
| Modify zone, scope or size in the family | Yes | Yes |
| Sell on the RI Marketplace | Yes, with conditions | No |

RIs do not renew by themselves. When a term ends, the instances simply go back to On-Demand rates. For regional RIs you can queue a purchase in advance so the new one starts the moment the old one ends.

---

## 3. Regional Scope and Size Flexibility

A **regional** RI applies to matching usage in any Availability Zone in its Region. For Linux/UNIX with default tenancy it also has **instance size flexibility**: it covers any size in the same family, using normalization factors.

| Size | Normalization factor | Example |
|---|---|---|
| large | 4 | One m6i.xlarge RI covers two m6i.large |
| xlarge | 8 | The baseline in Yuvan's fleet |
| 2xlarge | 16 | One m6i.2xlarge RI covers two m6i.xlarge |
| 4xlarge | 32 | Covers four m6i.xlarge |

A **zonal** RI applies only in one zone and only to the exact size. In exchange it gives a capacity reservation in that zone, which matters only if you truly fear not being able to launch instances there. For most fleets spread across zones, regional is the right default.

> **Note**
> 
> If you need guaranteed capacity, AWS also offers On-Demand Capacity Reservations, which you can pair with a regional RI or a Savings Plan for the discount. That keeps the capacity guarantee and the price discount as separate decisions.

---

## 4. Finding What to Buy

Never guess the count. Start with what AWS recommends from your real usage.

```bash
aws ce get-reservation-purchase-recommendation \
  --service "Amazon Elastic Compute Cloud - Compute" \
  --term-in-years ONE_YEAR \
  --payment-option NO_UPFRONT \
  --lookback-period-in-days SIXTY_DAYS \
  --query 'Recommendations[0].RecommendationDetails[0].{Type:InstanceDetails.EC2InstanceDetails.InstanceType,Count:RecommendedNumberOfInstancesToPurchase,MonthlySavings:EstimatedMonthlySavingsAmount,SavingsPct:EstimatedMonthlySavingsPercentage}'
```

*Recommendation from the last 60 days of usage. Each Cost Explorer API call costs 0.01 USD.*

```plaintext
{
    "Type": "m6i.xlarge",
    "Count": "22",
    "MonthlySavings": "1104.37",
    "SavingsPct": "31.2"
}
```

Output shaped like a real response; your numbers will differ. Notice it suggests 22, not 24. During two quiet weekends the group scaled down to 22, so AWS only recommends what ran nearly every hour.

#### Comparing payment options

```bash
aws ec2 describe-reserved-instances-offerings \
  --region ap-south-1 \
  --instance-type m6i.xlarge \
  --product-description "Linux/UNIX" \
  --instance-tenancy default \
  --offering-class standard \
  --min-duration 31536000 \
  --max-duration 31536000 \
  --no-include-marketplace \
  --filters Name=scope,Values=Region \
  --query 'ReservedInstancesOfferings[].[OfferingType,FixedPrice,RecurringCharges[0].Amount]' \
  --output text
```

*31536000 seconds is one year. The query prints upfront fee and hourly charge for each payment option.*

```plaintext
All Upfront	1111.0	0.0
Partial Upfront	567.0	0.065
No Upfront	0.0	0.135
```

With On-Demand at about 0.202 USD an hour, one instance costs roughly 1,770 USD a year. No Upfront works out to about 1,183 USD and All Upfront to 1,111 USD. The extra discount for paying upfront is real but small; many Indian startups pick No Upfront to protect cash flow.

---

## 5. Buying and Checking

Purchases are hard to undo, so always try a dry run first. It checks permissions and parameters without buying anything.

```bash
aws ec2 purchase-reserved-instances-offering \
  --reserved-instances-offering-id 4b2293b4-5813-4cc8-9ce3-1957fc1dcfc8 \
  --instance-count 22 \
  --dry-run
```

```plaintext
An error occurred (DryRunOperation) when calling the PurchaseReservedInstancesOffering operation: Request would have succeeded, but DryRun flag is set.
```

To see what you already own, list active RIs.

```bash
aws ec2 describe-reserved-instances \
  --filters Name=state,Values=active \
  --query 'ReservedInstances[].[ReservedInstancesId,InstanceType,InstanceCount,Scope,AvailabilityZone,End]' \
  --output text
```

```plaintext
9d5c1a2e-7f43-4c1b-a1d8-3e0b5f6a7c21	m6i.xlarge	24	Availability Zone	ap-south-1a	2027-05-14T09:31:22+00:00
```

This is the line Yuvan found. Scope says *Availability Zone* and the zone is `ap-south-1a`. Then check how well your RIs are used.

```bash
aws ce get-reservation-utilization \
  --time-period Start=2026-10-01,End=2026-11-01 \
  --query 'Total.{Utilization:UtilizationPercentage,UnusedHours:UnusedHours}'
```

```plaintext
{
    "Utilization": "33.33",
    "UnusedHours": "11904"
}
```

October has 744 hours, so 24 RIs give 17,856 reserved hours. Only the eight servers in `1a` used them, leaving 11,904 hours paid for and wasted.

---

## 6. Yuvan's Fix, Step by Step

Standard RIs can be modified without extra cost: you can change zone, scope, or size within the family. Changing scope from zonal to regional was all that was needed.

```bash
aws ec2 modify-reserved-instances \
  --reserved-instances-ids 9d5c1a2e-7f43-4c1b-a1d8-3e0b5f6a7c21 \
  --target-configurations Scope=Region,InstanceCount=24
```

```plaintext
{
    "ReservedInstancesModificationId": "rimod-6e2f1a9b-3c47-4d8e-b5a2-0f7c9d1e4b36"
}
```

1. **Read the evidence:** utilization at 33 percent and 16 servers still on On-Demand.
2. **Find the cause:** `describe-reserved-instances` showed zonal scope in one zone.
3. **Modify:** one `modify-reserved-instances` call moved all 24 to regional scope.
4. **Verify:** after the modification completed, November utilization climbed close to 100 percent on most days.
5. **Alert:** a reservation utilization budget in AWS Budgets now emails the team if utilization drops below 90 percent.
6. **Plan renewal:** a calendar reminder 60 days before expiry to review usage and queue the next purchase.

> 💡 **What changed**
> 
> Yuvan did not buy a single new RI. The commitment was already paid for. Making it regional let the discount follow servers into any zone, and the compute bill for those 24 servers dropped from about ₹3 lakh to about ₹2 lakh a month.

![Decision flow for buying Reserved Instances. A yellow question asks whether usage is steady 24x7 for the next 12 months. If no, stay flexible with On-Demand or Spot. If yes, a second yellow question asks whether the instance family will change or the workload will move off EC2. If maybe, choose a Savings Plan or a Convertible RI. If no, choose a Standard regional RI for the deepest discount, shown in black.](../images/aws-reserved-instances/1796032907465-867922413.png)

*Commit only to what is steady, and only as rigidly as you are sure.*

---

## 7. RIs Compared With Other Pricing Models

| Model | Commitment | Typical saving | Best for |
|---|---|---|---|
| On-Demand | None | 0 percent | Spiky, short lived or new workloads |
| Spot | None, can be interrupted | Up to 90 percent | Batch, CI, stateless fleets |
| Reserved Instances | Instance attributes, 1 or 3 years | Up to 72 percent | Fixed EC2 fleets, and RDS, ElastiCache, OpenSearch, Redshift |
| Savings Plans | USD per hour, 1 or 3 years | Up to 72 percent | Steady spend that may change shape |

For EC2, many teams now prefer Savings Plans because they are more flexible. Reserved pricing still matters a lot for managed databases and caches, where reserved DB instances and reserved nodes work the same way you learned here.

---

## 8. Common Myths

**✅ Pros**

- Reality: an RI is a billing discount; no server is set aside unless it is zonal.
- Reality: Standard RIs can change zone, scope and size within a family.
- Reality: regional Linux RIs cover any size in the family through normalization.
- Reality: No Upfront RIs still save around 30 percent with zero upfront cash.

**❌ Cons**

- Myth: buying an RI launches or reserves a dedicated server for you.
- Myth: once bought, an RI can never be changed.
- Myth: an RI only covers the exact size you bought.
- Myth: RIs only make sense if you can pay three years in advance.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Buying zonal RIs for a multi zone fleet | Only one zone matches, the rest are wasted | Buy regional scope unless you need capacity |
| Buying for peak, not baseline | Unused hours are paid every quiet night | Commit to what runs nearly every hour |
| Buying before rightsizing | You lock in oversized instances for years | Rightsize first, then commit |
| Ignoring utilization reports | Waste runs for months unnoticed | Set an RI utilization alert in AWS Budgets |
| Forgetting expiry | Bill jumps back to On-Demand overnight | Review 60 days early and queue purchases |

---

## 10. Interview Questions on This Topic

RIs come up in cost optimisation rounds and in cloud architect interviews, often as a billing puzzle.

| Question | What a strong answer includes |
|---|---|
| What is a Reserved Instance? | Billing discount for matching usage, 1 or 3 years, not a server |
| Standard vs Convertible? | Discount vs flexibility, exchange rules, Marketplace selling |
| Regional vs zonal? | Any zone and size flexibility vs one zone with capacity reservation |
| RI utilization is 40 percent. What now? | Check scope and attributes, modify, then fix the purchase process |
| RIs or Savings Plans? | Fixed fleets and databases vs changing compute shape |

#### A weak answer and a strong one

> Reserved Instances are servers you book for a year so they are cheaper than On-Demand.

> An RI is a one or three year billing commitment that applies a lower rate to running instances whose type, Region, platform and tenancy match. I prefer regional Standard RIs for fixed fleets because they cover any zone and any size in the family. I size them from 60 days of recommendations and watch utilization. In my last role, zonal RIs were sitting at 33 percent utilization; I changed them to regional scope with modify-reserved-instances and cut about a third of that server bill without buying anything new.

The strong answer explains matching, picks a scope with a reason and shows a real problem solved. Expect a follow up on size flexibility, so know the normalization factors.

---

## 11. Try This Today

About 20 minutes, with no purchase and almost no cost.

- **Browse offerings:** run the `describe-reserved-instances-offerings` command from section 4 for `t3.medium` in your Region. It is free.
- **Do the maths:** work out the yearly cost of each payment option and compare it with 8,760 hours of On-Demand.
- **Practise safely:** run `purchase-reserved-instances-offering` with `--dry-run` and read the DryRunOperation message.
- **Read the console:** open Billing and Cost Management, then Reservations, and look at the recommendation and utilization pages. The console pages are free; Cost Explorer API calls cost 0.01 USD each.

---

## 12. Key Takeaways

- A Reserved Instance is a billing discount for matching usage, paid for every hour whether used or not.
- You choose term, payment option, Standard or Convertible, and regional or zonal scope.
- Regional Linux RIs cover any zone and any size in the family through normalization factors.
- Buy for the steady baseline from real usage data, then watch utilization every month.
- Standard RIs can be modified, which is often the cheapest fix for a bad purchase.
- Next up is **Savings Plans**, which gives a similar discount for committing to hourly spend instead of specific instances, so it keeps working when your fleet changes shape.
