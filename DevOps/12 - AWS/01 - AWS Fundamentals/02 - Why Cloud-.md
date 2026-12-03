# Why Cloud?

*AWS › AWS Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-why-cloud

Saanvi was the DevOps engineer at a direct to consumer ethnic wear brand in Surat. Every Diwali the brand ran a five day sale, and traffic jumped about 15 times. Last year the company had spent ₹14 lakh on eight extra servers just for that week. The sale still went badly: checkout froze for 40 minutes on the first night because the single database server could not keep up, and around 2,300 carts were abandoned.

For the remaining 51 weeks those eight servers averaged 6% CPU. In July 2026 the CFO called Saanvi into a meeting room and asked the question every finance team asks sooner or later: "Our servers are already paid for. Give me real reasons, not buzzwords, for why we should move to the cloud." Saanvi had one week to build the case. This topic is that case, written the way you would present it to a CFO or an interviewer.

![Map of this topic. A black header node reads Why Cloud and points to six parts. Six advantages, the business case. Elasticity hands on, Auto Scaling for a sale. CapEx to OpEx, Saanvi's real numbers. Spend guard rails, AWS Budgets alerts. When not to, steady load, egress and skills. Interview questions, what they really ask.](../images/aws-why-cloud/1796032557964-537255049.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Question Really Is

> 💡 **In one line**
> 
> Companies move to the cloud because it turns large upfront hardware purchases into a pay as you go bill, lets capacity follow real demand, and lets small teams launch, scale and go global in minutes instead of months.

"Why cloud?" is rarely a technology question. It is a business question about money, speed and risk. A good answer talks about what changes for the company: how fast a feature reaches customers, what happens on the busiest day of the year, and how much money is locked up in machines that sit idle.

It is also a question with an honest "it depends" in it. The cloud is not automatically cheaper, and a strong engineer knows when it is not. Section 6 covers that side.

---

## 2. The Six Advantages AWS Lists

AWS sums up its business case as six advantages of cloud computing. Here they are, with what each one meant for Saanvi's brand.

| Advantage | What it means | For Saanvi's brand |
|---|---|---|
| Trade fixed expense for variable expense | Pay for usage instead of buying hardware upfront | No ₹14 lakh purchase before every Diwali |
| Benefit from massive economies of scale | AWS buys hardware at a scale no single company can | Lower unit prices than a small colocation contract |
| Stop guessing capacity | Scale up or down based on real demand | Capacity follows the sale, not a forecast made in March |
| Increase speed and agility | New resources in minutes, not weeks | A test environment for a new feature in one afternoon |
| Stop spending money running data centres | No racking, power, cooling or hardware repairs | The team spends time on checkout, not on disk failures |
| Go global in minutes | Deploy in Regions around the world | Serve NRI customers in the UAE from a nearby Region |

Two more benefits matter a lot in practice. **Reliability**: spreading servers across several Availability Zones means one data centre failing does not take the shop down. **Managed services**: Amazon RDS runs the database with automated backups and a standby copy, which would have prevented last year's checkout freeze.

---

## 3. From CapEx to OpEx, With Real Numbers

Finance teams talk about **CapEx** (capital expenditure, money spent upfront on assets like servers) and **OpEx** (operating expenditure, ongoing costs like rent and bills). The cloud moves infrastructure from the first column to the second. Saanvi built this rough three year comparison from the company's own bills and the AWS Pricing Calculator.

| Cost item over 3 years | Own servers in colocation | AWS in Mumbai |
|---|---|---|
| Hardware for normal load | ₹18 lakh upfront | ₹0 upfront |
| Extra hardware for Diwali | ₹14 lakh upfront, idle most of the year | Extra instances for about 5 days a year |
| Rack space, power, bandwidth | About ₹65,000 a month | Included in usage prices, data out billed per GB |
| Database high availability | Second server plus setup time | RDS Multi AZ option, billed monthly |
| Hardware failures and refresh | Team time and replacement parts | Handled by AWS |
| Cost when traffic drops | Same as before | Falls with usage |

The point was not that every line was cheaper. The point was that ₹32 lakh would not be locked in hardware on day one, and the monthly bill would rise and fall with sales.

> **Note**
> 
> The AWS Pricing Calculator at calculator.aws is free and needs no account. Always estimate before you migrate, and keep the estimate so you can compare it with the real bill later.

---

## 4. Elasticity in Practice: Auto Scaling for a Sale

"Stop guessing capacity" sounds abstract until you see the mechanism. On AWS it is usually **Amazon EC2 Auto Scaling** working with CloudWatch and a load balancer.

![Flow from top to bottom. Traffic rises as the Diwali sale opens. A CloudWatch alarm, highlighted in yellow, sees average CPU above 50%. A target tracking policy works out the new desired count of instances. The Auto Scaling group launches instances across three Availability Zones. At the bottom, in black, the load balancer sends shoppers to the new instances.](../images/aws-why-cloud/1796032558747-664916421.png)

*Elasticity is a loop of metrics, a policy and a group of identical instances.*

#### Step 1: keep average CPU near 50%

A target tracking policy is the simplest kind. You choose a metric and a target, and Auto Scaling creates the CloudWatch alarms for you. Save this as `cpu-50.json`.

```json
{
  "PredefinedMetricSpecification": {
    "PredefinedMetricType": "ASGAverageCPUUtilization"
  },
  "TargetValue": 50.0
}
```

*ASGAverageCPUUtilization is the average CPU across all instances in the group.*

```bash
aws autoscaling put-scaling-policy \
  --auto-scaling-group-name shop-web-asg \
  --policy-name cpu-50 \
  --policy-type TargetTrackingScaling \
  --target-tracking-configuration file://cpu-50.json
```

The response from the CLI shows the policy ARN and the two alarms AWS created: one to scale out, one to scale in. IDs will differ in your account.

```plaintext
{
    "PolicyARN": "arn:aws:autoscaling:ap-south-1:123456789012:scalingPolicy:4f1c2a7e-9b3d-4c8e-a1f2-6d5e7b8c9a01:autoScalingGroupName/shop-web-asg:policyName/cpu-50",
    "Alarms": [
        {
            "AlarmName": "TargetTracking-shop-web-asg-AlarmHigh-1d2e3f4a-5b6c-4d8e-9f0a-1b2c3d4e5f6a",
            "AlarmARN": "arn:aws:cloudwatch:ap-south-1:123456789012:alarm:TargetTracking-shop-web-asg-AlarmHigh-1d2e3f4a-5b6c-4d8e-9f0a-1b2c3d4e5f6a"
        },
        {
            "AlarmName": "TargetTracking-shop-web-asg-AlarmLow-7a8b9c0d-1e2f-4a3b-8c4d-5e6f7a8b9c0d",
            "AlarmARN": "arn:aws:cloudwatch:ap-south-1:123456789012:alarm:TargetTracking-shop-web-asg-AlarmLow-7a8b9c0d-1e2f-4a3b-8c4d-5e6f7a8b9c0d"
        }
    ]
}
```

#### Step 2: raise the floor before the sale starts

Target tracking reacts to load, and new instances take a few minutes to boot. For a sale that opens at midnight, Saanvi also raised the minimum size in advance with scheduled actions. Times are in UTC, so 18:30 UTC is midnight in India.

```bash
aws autoscaling put-scheduled-update-group-action \
  --auto-scaling-group-name shop-web-asg \
  --scheduled-action-name diwali-sale-start \
  --start-time "2026-11-04T18:30:00Z" \
  --min-size 12 --max-size 40 --desired-capacity 12

aws autoscaling put-scheduled-update-group-action \
  --auto-scaling-group-name shop-web-asg \
  --scheduled-action-name diwali-sale-end \
  --start-time "2026-11-09T18:30:00Z" \
  --min-size 3 --max-size 10 --desired-capacity 3
```

*One action raises the floor to 12 instances for the sale; the second brings it back to 3 after it ends.*

#### Step 3: check the group during the sale

```bash
aws autoscaling describe-auto-scaling-groups \
  --auto-scaling-group-names shop-web-asg \
  --query "AutoScalingGroups[0].[MinSize,DesiredCapacity,MaxSize]" --output text
```

On the first night of the sale the output looked like this: minimum 12, desired 26 because target tracking had added 14 more, maximum 40.

```plaintext
12	26	40
```

---

## 5. Guard Rails So the Bill Does Not Surprise You

Pay as you go also means a forgotten test cluster keeps billing. The CFO's biggest fear was an open ended bill, so Saanvi set up an **AWS Budgets** alert before moving anything. A couple of simple cost budgets like this one are free.

```json
{
  "BudgetName": "monthly-cloud-spend",
  "BudgetLimit": {
    "Amount": "3000",
    "Unit": "USD"
  },
  "TimeUnit": "MONTHLY",
  "BudgetType": "COST"
}
```

*budget.json: a monthly cost budget of 3000 USD.*

```json
[
  {
    "Notification": {
      "NotificationType": "ACTUAL",
      "ComparisonOperator": "GREATER_THAN",
      "Threshold": 80,
      "ThresholdType": "PERCENTAGE"
    },
    "Subscribers": [
      {
        "SubscriptionType": "EMAIL",
        "Address": "cloud-alerts@example.com"
      }
    ]
  }
]
```

*notify.json: email the team when actual spend crosses 80% of the budget.*

```bash
aws budgets create-budget \
  --account-id 123456789012 \
  --budget file://budget.json \
  --notifications-with-subscribers file://notify.json
```

*No output means success. The budget then appears in the Billing and Cost Management console.*

---

## 6. When the Cloud Is Not the Answer

A strong case is an honest one. Saanvi listed where the cloud would not help, so the CFO would trust the rest.

![Decision flow. The first question, in yellow, asks whether your load is spiky or growing. If yes, the answer in black is that cloud fits well because you pay only for the peaks. If no and the load is steady, a second yellow question asks whether you need speed, new Regions or managed services. If yes, use the cloud with commitments such as Savings Plans and right sizing. If no, shown in grey, compare total cost honestly because owned hardware may win.](../images/aws-why-cloud/1796032559687-34125228.png)

*A rough first filter. Real decisions also weigh skills, compliance and existing contracts.*

- **Steady, predictable load:** a workload that runs at the same level every hour of every day gains little from elasticity. Savings Plans or Reserved Instances help, but owned hardware can still be cheaper at large, stable scale.
- **Heavy data transfer out:** serving many terabytes to the internet each month adds a real data transfer bill. Caching with CloudFront helps, but it must be in the estimate.
- **Skills:** a team that clicks around the console without automation or cost checks can spend more than it saved.
- **Lock in:** deep use of provider specific services makes moving away harder. That is a trade off to accept knowingly, not a reason to avoid managed services.

---

## 7. Saanvi's Diwali Sale, Replayed Properly

The CFO approved a move of the storefront to AWS Mumbai in August 2026. This is how the November sale went.

1. **September:** the storefront moved to an Auto Scaling group across three Availability Zones behind an Application Load Balancer.
2. **October:** the database moved to Amazon RDS with Multi AZ, so a standby copy was ready in another zone.
3. **Before the sale:** the scheduled action raised the group to 12 instances at midnight IST on 5 November.
4. **First night:** traffic hit 15 times normal; target tracking grew the group to 26 instances and checkout stayed under 2 seconds.
5. **After the sale:** the group dropped back to 3 instances on its own, and the budget alert never fired.
6. **Result:** zero abandoned carts from errors, and the extra capacity cost a small fraction of last year's ₹14 lakh hardware.

> 💡 **What changed**
> 
> Nothing about the sale itself. Saanvi stopped buying for the busiest week of the year and started renting it, with a budget alert as a safety net and a managed database to remove the old single point of failure.

---

## 8. Common Myths

**✅ Pros**

- Reality: the cloud saves money when load varies and teams manage it; unmanaged, it can cost more.
- Reality: large companies use the cloud too, mainly for speed, scale and managed services.
- Reality: you still need engineers; their work shifts from hardware to automation and design.
- Reality: the cloud is a business choice made workload by workload, not all or nothing.

**❌ Cons**

- Myth: moving to the cloud always cuts the bill.
- Myth: the cloud is only for startups that cannot afford servers.
- Myth: with the cloud you do not need an operations team.
- Myth: you must move every system at once or not at all.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Lift and shift with the same server sizes | Paying cloud prices for 6% CPU machines | Right size from real metrics after migration |
| Relying only on reactive scaling for a known spike | Instances boot after the rush has already hit | Add a scheduled action before the event |
| No budget or cost alert | A forgotten cluster runs up a big bill | Create an AWS Budgets alert on day one |
| Ignoring data transfer in the estimate | The bill is higher than the calculator showed | Estimate GB out per month and use caching |
| Selling the cloud as always cheaper | Finance loses trust at the first big bill | Present cost, speed and risk honestly |

---

## 10. Interview Questions on This Topic

This is a favourite opening question for cloud and DevOps roles, because it shows whether a candidate thinks beyond tools.

| Question | What a strong answer includes |
|---|---|
| Why do companies move to the cloud? | Variable cost, elasticity, speed, managed services, reliability across AZs, global reach |
| What is CapEx vs OpEx? | Upfront asset spend versus ongoing operating cost, and how the cloud shifts spend to OpEx |
| What is elasticity? | Capacity that grows and shrinks with demand, for example Auto Scaling with target tracking |
| Is the cloud always cheaper? | No; steady load, heavy egress or poor cost control can make it costlier |
| How do you prevent bill shocks? | AWS Budgets alerts, tagging, right sizing, cleaning up unused resources |

#### A weak answer and a strong one

> Companies use the cloud because it is cheaper and more scalable and everyone is moving there.

> The cloud turns upfront hardware spend into a usage bill and lets capacity follow demand. For a Diwali sale we used target tracking at 50% CPU plus a scheduled action, so the group went from 3 to 26 instances and back. It is not always cheaper: for steady load you need Savings Plans and right sizing, and we set an AWS Budgets alert before migrating.

The second answer names the mechanism, gives numbers and admits the limits. Interviewers trust candidates who know where a tool stops helping.

---

## 11. Try This Today

Build your own small business case in about 30 minutes, entirely free.

- **Estimate:** open calculator.aws, choose Asia Pacific (Mumbai), and price 3 small EC2 instances running all month plus 20 more for 5 days.
- **Compare:** write down what the same peak would cost if you bought servers for it, even a rough figure.
- **Protect:** in CloudShell, create the `budget.json` and `notify.json` files above with your own email and account ID, and run `aws budgets create-budget`.
- **Verify:** run `aws budgets describe-budgets --account-id YOUR_ACCOUNT_ID --query "Budgets[].BudgetName"` and confirm the budget is listed.

---

## 12. Key Takeaways

- "Why cloud?" is a business question about cost, speed and risk, not a tool question.
- AWS lists six advantages, from variable expense and economies of scale to going global in minutes.
- Elasticity on AWS is usually Auto Scaling with target tracking, plus scheduled actions for known events.
- Set an AWS Budgets alert before migrating anything.
- Steady load, heavy data transfer and weak cost habits can make the cloud more expensive.
- Next up is **Cloud Deployment Models**, which explains public, private, hybrid and other ways to run the cloud and how to pick one per workload.
