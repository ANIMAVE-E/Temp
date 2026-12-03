# Cost Explorer

*AWS › Cost Optimization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-cost-explorer

Aarav was a DevOps engineer at a logistics SaaS company in Bengaluru, the kind that tracks thousands of delivery trucks for big retailers. On the 3rd of November the finance head walked over with a printout. The October AWS bill was 26,500 USD, about ₹23 lakh, up from 18,400 USD in September. That was a 44% jump in one month, and the next board meeting was in ten days.

Everybody had a theory. The tracking team blamed the new customer in Gujarat. The platform team blamed RDS. Someone suggested switching clouds. Nobody had data, because nobody had ever opened Cost Explorer beyond the home page. Aarav had one afternoon to explain where 8,100 USD had gone, and this lesson follows that afternoon.

![Map of this topic. A black header node named Cost Explorer points to six parts. Reading the bill, filters, metrics and views, in yellow. Forecasts and recommendations. Group by, service and usage type, in yellow. Aarav's hunt, a 44 percent jump explained. Cost allocation tags, cost per team. Interview questions, what they really ask, in grey.](../images/aws-cost-explorer/1796024003034-340829974.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Cost Explorer Is

> 💡 **In one line**
> 
> AWS Cost Explorer is the free reporting tool inside AWS Billing and Cost Management that lets you slice your AWS costs and usage by service, account, Region, usage type and tag, see trends over time, forecast future spend and get savings recommendations.

Your AWS invoice tells you *how much*. Cost Explorer tells you *where* and *why*. It reads the same billing data, then lets you group and filter it until a vague number turns into a specific resource you can fix.

![How cost data flows. Your resources, such as EC2, RDS, S3 and NAT gateways, create billing data, which is usage times price. That data feeds Cost Explorer, shown in yellow, which is refreshed at least once a day. Cost Explorer is used through console reports, which are free, and through the Cost Explorer API with the aws ce commands, which is paid per request. Both lead to decisions in black: fix, tag or commit.](../images/aws-cost-explorer/1796024004585-369414383.png)

*Cost Explorer sits on top of your billing data. The console is free; the API charges per request.*

- **History:** by default you see up to 13 months of past data at daily or monthly granularity.
- **Freshness:** data refreshes at least once every 24 hours, so today's spend is not fully visible yet.
- **Cost:** the console is free. Each Cost Explorer API request costs 0.01 USD, and hourly or resource level data is an opt in that costs extra.

---

## 2. Reading the Default View

Open **Billing and Cost Management**, then **Cost Explorer**. If it has never been used in the account, it must be enabled first, and data can take up to 24 hours to appear. The report has four controls you will use every day.

- **Date range:** last 6 months by default. Pick the two months you want to compare.
- **Granularity:** monthly to see trends, daily to spot the exact day something started.
- **Group by:** the dimension that splits the bars: service, linked account, Region, usage type or a tag.
- **Filters:** include or exclude services, accounts, Regions, tags or charge types such as credits and refunds.

#### Which cost metric to choose

| Metric | What it shows | Use it when |
|---|---|---|
| Unblended cost | Charges on the day the usage happened | Default for most daily investigations |
| Amortized cost | Upfront Savings Plan and RI fees spread across the term | You bought commitments and want a smooth daily view |
| Net unblended cost | Unblended cost after discounts | You have private pricing or credits |
| Blended cost | Average rates across an organization | Rarely; mostly for older consolidated billing reports |
| Usage quantity | Hours, GB or requests, not money | You want to see if usage or price changed |

> **Note**
> 
> If you paid for a 1 year all upfront Savings Plan, unblended cost shows one big spike on the purchase day. Switch to amortized cost and that spike spreads evenly across the year.

---

## 3. Group By Service and Usage Type

The first question is always "which service grew?". Aarav ran the same report from the CLI so the numbers could go straight into the board note. Cost Explorer data comes through the `aws ce` commands, and the end date is exclusive.

```bash
aws ce get-cost-and-usage \
  --time-period Start=2026-10-01,End=2026-11-01 \
  --granularity MONTHLY \
  --metrics UnblendedCost \
  --group-by Type=DIMENSION,Key=SERVICE \
  --query "ResultsByTime[0].Groups[].[Keys[0],Metrics.UnblendedCost.Amount]" \
  --output text
```

*October costs grouped by service, trimmed to name and amount.*

```plaintext
Amazon Elastic Compute Cloud - Compute	11842.3612879
EC2 - Other	6918.0731245
Amazon Relational Database Service	4212.5518402
Amazon Simple Storage Service	1486.2047113
Amazon Elastic Load Balancing	812.4402961
Amazon CloudWatch	694.1833207
Amazon Virtual Private Cloud	538.9214470
```

This is what the output looks like for an account like Aarav's; your services and numbers will differ. Two lines stood out against September: EC2 compute was up about 2,400 USD, and **EC2 - Other** was up about 4,100 USD.

**EC2 - Other** confuses almost everyone. It is not instances. It holds EBS volumes and snapshots, NAT gateway hours and data processing, Elastic IPs and some data transfer. To see inside it, filter to that service and group by **usage type**.

```json
{
  "Dimensions": {
    "Key": "SERVICE",
    "Values": ["EC2 - Other"]
  }
}
```

*filter.json*

```bash
aws ce get-cost-and-usage \
  --time-period Start=2026-10-01,End=2026-11-01 \
  --granularity MONTHLY \
  --metrics UnblendedCost \
  --filter file://filter.json \
  --group-by Type=DIMENSION,Key=USAGE_TYPE \
  --query "ResultsByTime[0].Groups[].[Keys[0],Metrics.UnblendedCost.Amount]" \
  --output text
```

```plaintext
APS3-DataTransfer-Regional-Bytes	512.3311820
APS3-EBS:SnapshotUsage	393.3612004
APS3-EBS:VolumeUsage.gp3	1318.6402187
APS3-NatGateway-Bytes	4410.2711906
APS3-NatGateway-Hours	283.4693328
```

`APS3` is the usage type prefix for the Mumbai Region, ap-south-1. `NatGateway-Bytes` is the charge for data processed by NAT gateways, and it had grown more than tenfold. Something was pushing tens of terabytes through NAT.

---

## 4. Cost Allocation Tags: Cost per Team

Services tell you *what* costs money. Tags tell you *who*. A tag such as `team=tracking` on a resource does nothing for billing until you **activate** it as a cost allocation tag in the Billing console or with the CLI.

```bash
aws ce update-cost-allocation-tags-status \
  --cost-allocation-tags-status TagKey=team,Status=Active TagKey=env,Status=Active

aws ce get-cost-and-usage \
  --time-period Start=2026-11-01,End=2026-11-30 \
  --granularity MONTHLY \
  --metrics UnblendedCost \
  --group-by Type=TAG,Key=team \
  --query "ResultsByTime[0].Groups[].[Keys[0],Metrics.UnblendedCost.Amount]" \
  --output text
```

*Activates two tag keys, then groups this month's costs by team.*

```plaintext
team$	2764.3104416
team$payments	7012.4420931
team$platform	3120.0817652
team$tracking	9381.9025104
```

Each key is the tag name, a dollar sign and the value. `team$` with nothing after it means **untagged**: 2,764 USD that no team owns yet. Activated tags can take up to 24 hours to appear, and past costs are not retagged automatically, so activate tags early.

> A cost nobody owns is a cost nobody will reduce.

---

## 5. Forecasts and Recommendations

Cost Explorer also looks forward. The forecast uses your past spending pattern to estimate a future period, with a prediction range.

```bash
aws ce get-cost-forecast \
  --time-period Start=2026-12-01,End=2027-01-01 \
  --metric UNBLENDED_COST \
  --granularity MONTHLY \
  --query "Total" \
  --output json
```

```plaintext
{
    "Amount": "19870.4218",
    "Unit": "USD"
}
```

This was Aarav's forecast for December, run after the fixes in section 6; your number will differ. The start date must be today or later.

- **Rightsizing recommendations:** find EC2 instances with low CPU use and suggest a smaller type or stopping them. Turn them on in Cost Explorer preferences.
- **Savings Plans recommendations:** suggest an hourly commitment based on your steady usage, with the estimated monthly saving.
- **Reservation recommendations:** do the same for Reserved Instances on services such as RDS and ElastiCache.
- **Cost Anomaly Detection:** a separate free feature in Billing and Cost Management that watches spend with machine learning and alerts you about unusual jumps.

---

## 6. Aarav's Afternoon, Step by Step

![Investigation path. First row: the bill jumped 44 percent in October, shown in black. Grouping by service shows EC2 - Other is up. Grouping by usage type points to NatGateway-Bytes, in yellow. Second row: grouping by account points to the tracking team's production account. The root cause, in yellow, is S3 reads going through the NAT gateway. The fix, in black, is an S3 gateway endpoint.](../images/aws-cost-explorer/1796024005778-911595091.png)

*Each group by narrows the question until a single resource and owner are left.*

1. **Compare months:** monthly granularity, September vs October, grouped by service.
2. **Open EC2 - Other:** grouped by usage type, NatGateway-Bytes was up about 4,000 USD.
3. **Find the owner:** filtered to NatGateway-Bytes and grouped by linked account. Almost all of it came from the tracking team's production account.
4. **Find the cause:** a new pipeline in private subnets read about 70 TB of GPS files from S3 through the NAT gateway. An S3 gateway VPC endpoint is free and keeps that traffic off NAT.
5. **Second line item:** daily granularity on EC2 compute showed a step up on 6 October. Twelve `m6i.2xlarge` instances tagged `env=loadtest` had run for three weeks after the test ended.
6. **Prevent repeats:** the `team` and `env` tags were activated for cost allocation, untagged spend went on a weekly report, and Cost Anomaly Detection was set to email the team.

The S3 gateway endpoint went live the same evening and the load test fleet was terminated. The December forecast dropped to about 19,900 USD, and Aarav walked into the board meeting with one slide: two causes, two fixes, one owner each.

> 💡 **What changed**
> 
> The data was always there. Aarav simply asked Cost Explorer three questions in order: which service, which usage type, which owner. A 44% mystery became two tickets in one afternoon.

---

## 7. Cost Explorer Next to Other Cost Tools

| Tool | What it does | When to reach for it |
|---|---|---|
| Cost Explorer | Interactive reports, grouping, forecasts | Answering why the bill changed |
| AWS Budgets | Alerts and actions when spend crosses a limit | Getting warned before a surprise |
| Cost Anomaly Detection | ML alerts on unusual spend | Catching jumps within days |
| Data Exports (CUR 2.0) | Line item billing data to S3 | Deep analysis in Athena or a BI tool |
| Compute Optimizer | Rightsizing for EC2, EBS, Lambda and more | Choosing better instance sizes |

---

## 8. Common Myths

**✅ Pros**

- Reality: the Cost Explorer console is free; only API requests and extra granularity are charged.
- Reality: EC2 - Other is mostly EBS, NAT gateways and data transfer, not instances.
- Reality: tags show in Cost Explorer only after you activate them as cost allocation tags.
- Reality: data refreshes at least daily, so for real time alerts use Budgets or anomaly alerts.

**❌ Cons**

- Myth: Cost Explorer is a paid add on.
- Myth: EC2 - Other means extra EC2 instances.
- Myth: tagging a resource is enough for cost reports.
- Myth: Cost Explorer shows every cost the moment it happens.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Looking only at the total | You see the jump but not the cause | Group by service, then usage type |
| Never activating tags | No cost per team or project | Activate tag keys in cost allocation tags |
| Using unblended cost with upfront commitments | One huge spike, then cheap months | Switch to amortized cost |
| Scripting the API in a tight loop | A surprise API bill at 0.01 USD per request | Cache results, call once a day |
| Ignoring untagged spend | Costs nobody owns keep growing | Report the team$ empty bucket weekly |
| Treating it as an alert system | Jumps are found at month end | Add Budgets and Cost Anomaly Detection |

---

## 10. Interview Questions on This Topic

Cost questions show up more and more in DevOps and cloud interviews, because teams are judged on spend as well as uptime.

| Question | What a strong answer includes |
|---|---|
| The AWS bill jumped 40%. What do you do? | Compare months, group by service, then usage type, then tag; name the owner |
| What is EC2 - Other? | EBS, snapshots, NAT gateway, Elastic IPs, some data transfer |
| Unblended vs amortized cost? | Day of charge vs upfront commitments spread over the term |
| How do you show cost per team? | Consistent tags, activated as cost allocation tags, group by tag |
| Cost Explorer vs Budgets? | Explorer investigates; Budgets alerts when thresholds are crossed |

#### A weak answer and a strong one

> I would open the AWS bill, see which service is the biggest and ask that team to reduce it.

> I would compare the two months in Cost Explorer grouped by service, then drill into the service that grew by usage type and then by tag to find the owner. Last quarter that showed NatGateway-Bytes was up 4,000 USD because a pipeline read S3 through NAT. A free S3 gateway endpoint fixed it, and we added anomaly alerts so the next jump is caught in days.

The strong answer follows a repeatable drill down, knows the tricky line items and ends with a real fix and a guard against repeats.

---

## 11. Try This Today

This works on any AWS account, including a free tier one, and costs nothing if you stay in the console.

- **Open it:** go to Billing and Cost Management, then Cost Explorer, and enable it if asked.
- **Find your top service:** set the last 3 months, monthly granularity, group by service.
- **Look inside EC2 - Other:** filter to that service and group by usage type.
- **Tag something:** add `team=yourname` to one resource, then activate the `team` key under cost allocation tags.
- **Check the forecast:** look at the forecasted month end cost on the Cost Explorer home page.
- **Save a report:** save your view as a report so next month takes one click.

---

## 12. Key Takeaways

- Cost Explorer turns one invoice total into costs by service, usage type, account, Region and tag.
- Drill down in order: which service, which usage type, which owner.
- EC2 - Other hides EBS, NAT gateway and data transfer costs; group by usage type to see them.
- Tags count only after you activate them as cost allocation tags, and untagged spend shows as an empty tag value.
- Use amortized cost for commitments, forecasts for planning, and remember the console is free while the API costs 0.01 USD per request.
- Next up is **Budgets**, which sets spending limits and sends alerts before a month like Aarav's October happens again.
