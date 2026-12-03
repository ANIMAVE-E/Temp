# AWS Free Tier

*AWS › AWS Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-aws-free-tier

Saanvi worked in L2 support at an IT services company in Pune and was preparing for a move into DevOps. In March 2025 Saanvi had opened a personal AWS account to practise, happy that everything said *Free Tier eligible*. A year and a half later, on a long October weekend, Saanvi followed a video tutorial that built a VPC with a private subnet, a NAT gateway and a small t3.micro server. The lab worked. The weekend ended. Nothing was deleted.

On 2 November the invoice email arrived: 48.90 US dollars plus GST, about ₹4,900 charged to Saanvi's card. The NAT gateway alone had run for 624 hours. The t3.micro, the 8 GB disk and two public IPv4 addresses added the rest. The console still showed the Free Tier eligible label, but that label describes an instance type, not your account. Saanvi's 12 month offers had ended in March 2026, and a NAT gateway was never free in the first place. This lesson is everything Saanvi learned that week.

![Map of this topic. A black header node reads AWS Free Tier and points to six parts. Two eras, before and after July 2025. Surprise bills, from NAT, IPv4 and leftovers. Free or paid plan, credits and the 6 month clock. Guard rails, budgets and cleanup. Always Free, Lambda, DynamoDB and SQS. And interview questions, what they really ask.](../images/aws-aws-free-tier/1796032567966-414640159.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the AWS Free Tier Actually Is

> 💡 **In one line**
> 
> The AWS Free Tier is a set of offers that let a new or existing account use some AWS services without paying, through monthly Always Free allowances on every account and, for accounts created after 15 July 2025, a pool of credits that runs out by time or by spending.

The Free Tier is not a free account. It applies to **specific services, sizes and amounts**. Anything outside those limits is billed at normal on demand prices. That one idea would have saved Saanvi ₹4,900.

AWS changed the Free Tier in a big way on **15 July 2025**. Old blog posts that promise "750 free hours of EC2 for 12 months" describe the older model, and interviewers still mix the two up.

---

## 2. Two Eras: Legacy Free Tier and the New Model

![Decision flow. A black node, your AWS account, leads to a yellow question: was it created before 15 July 2025? If yes, the account had the legacy Free Tier with 12 month offers, which have now ended, so today it runs on pay as you go plus Always Free, shown in grey. If no, the plan was chosen at sign up with up to 200 US dollars of credits. That splits into the free plan, with no charges and at most 6 months, and the paid plan, where credits are used first and then your card.](../images/aws-aws-free-tier/1796032568942-12036755.png)

*Which Free Tier you have depends only on when the account was created.*

|  | Legacy Free Tier | New Free Tier |
|---|---|---|
| Accounts | Created before 15 July 2025 | Created on or after 15 July 2025 |
| Main offer | 12 months of fixed allowances, such as 750 hours a month of a micro EC2 instance | Credits: 100 USD at sign up plus up to 100 USD more for activities |
| Plans | One kind of account | Free plan or paid plan, chosen at sign up |
| After the offer ends | Normal billing continues silently | Free plan account closes unless upgraded; paid plan keeps billing |
| Always Free offers | Yes | Yes |
| Status in late 2026 | Every 12 month offer has expired | Active for accounts made in the last year |

The legacy offers lasted 12 months from sign up. So every one of them had ended by July 2026, and older accounts now have only the Always Free offers.

The extra 100 USD comes from five console activities worth 20 USD each, such as launching an EC2 instance, setting up a cost budget and building a small Lambda web app.

---

## 3. Free Plan Versus Paid Plan

New accounts pick a plan during sign up, and it decides what happens when the free money runs out.

- **Free plan:** you are never charged. Credits cover usage. The plan ends after 6 months or when credits reach zero, whichever comes first. AWS then closes the account, with about 90 days to upgrade and recover resources before deletion. Some services and purchase options are blocked on this plan.
- **Paid plan:** credits are applied to your bill first and last up to 12 months. After that, normal charges hit your card. Every service is open.
- **Upgrade:** you can move from the free plan to the paid plan at any time, and your remaining credits carry over. You cannot go back to the free plan.

For learning, the free plan means no surprise bill is possible. The trade off is that the account stops at 6 months, so export anything you want to keep.

---

## 4. Always Free Offers

Some allowances renew every month on every account and never expire. Amounts can change, so confirm them on the AWS Free Tier page.

| Service | Always Free allowance per month | Good for |
|---|---|---|
| AWS Lambda | 1 million requests and 400,000 GB seconds of compute | Small APIs, cron style jobs |
| Amazon DynamoDB | 25 GB of storage plus 25 read and 25 write capacity units | Practice tables, small apps |
| Amazon SQS | 1 million requests | Queue experiments |
| Amazon SNS | 1 million publishes | Alert fan out |
| Amazon CloudWatch | 10 custom metrics and 10 alarms | Basic monitoring |

> **Note**
> 
> A practice project built on Lambda, DynamoDB and SQS can run every month for ₹0 on any account. A project built on EC2, a NAT gateway and RDS cannot, once the credits or the old 12 month offers are gone.

---

## 5. Where Surprise Bills Really Come From

![How a bill is worked out, from top to bottom. Your usage in hours, GB and requests goes first against the Always Free allowance, highlighted yellow, and whatever is left is covered by credits, also yellow. Then it splits: on the free plan the account closes when credits reach zero, and on the paid plan, shown in black, your card is billed for usage beyond the credits.](../images/aws-aws-free-tier/1796032569681-222274699.png)

*Usage is matched against Always Free first, then credits, and only then your card or the account limit.*

Most Free Tier horror stories come from this short list, and none of it is covered by Always Free.

| Resource | Why it costs money | Rough price in Mumbai (ap-south-1) |
|---|---|---|
| NAT gateway | Charged every hour it exists, plus per GB processed | About 0.056 USD an hour, around 40 USD a month idle |
| Public IPv4 address | Every public IPv4 address is charged since February 2024 | 0.005 USD an hour, about 3.60 USD a month each |
| Stopped EC2 instance | Compute stops, but the EBS volume is still billed | A few US cents per GB each month |
| RDS left running | Database instance hours plus storage | Varies by size; adds up fast |
| Resources in another Region | Easy to forget because the console shows one Region | Same prices, just invisible |

Saanvi's 624 NAT gateway hours at about 0.056 USD came to roughly 35 USD on their own, more than two thirds of the bill.

---

## 6. Seeing What You Are Spending From the CLI

The console has a Free Tier page under Billing and Cost Management that shows usage against each offer. From the terminal, Cost Explorer breaks your spend down by service. Each Cost Explorer API call costs 0.01 USD, so do not run it in a loop.

```bash
aws ce get-cost-and-usage \
  --time-period Start=2026-10-01,End=2026-11-01 \
  --granularity MONTHLY \
  --metrics UnblendedCost \
  --group-by Type=DIMENSION,Key=SERVICE \
  --query 'ResultsByTime[0].Groups[].[Keys[0],Metrics.UnblendedCost.Amount]' \
  --output text
```

*Spend for October grouped by service. The end date is exclusive, so 2026-11-01 covers the whole of October.*

This is what Saanvi saw for October; your numbers will differ. NAT gateway hours and EBS storage appear under *EC2 - Other*, and public IPv4 under Amazon Virtual Private Cloud.

```plaintext
EC2 - Other	35.6740
Amazon Elastic Compute Cloud - Compute	6.9888
Amazon Virtual Private Cloud	6.2400
Tax	8.8020
```

#### Find what is still running in every Region

```bash
#!/usr/bin/env bash
set -euo pipefail

for region in $(aws ec2 describe-regions --query 'Regions[].RegionName' --output text); do
  echo "== ${region}"
  aws ec2 describe-instances --region "${region}" \
    --filters Name=instance-state-name,Values=running,stopped \
    --query 'Reservations[].Instances[].[InstanceId,InstanceType,State.Name]' --output text
  aws ec2 describe-nat-gateways --region "${region}" \
    --filter Name=state,Values=available \
    --query 'NatGateways[].NatGatewayId' --output text
  aws ec2 describe-addresses --region "${region}" \
    --query 'Addresses[].[PublicIp,AllocationId]' --output text
done
```

*find-leftovers.sh lists instances, NAT gateways and Elastic IPs in every enabled Region. Note that describe-nat-gateways uses `--filter`, not `--filters`.*

```plaintext
== ap-south-1
i-0a1b2c3d4e5f67890	t3.micro	running
nat-0f1e2d3c4b5a69788
13.233.41.18	eipalloc-0c1d2e3f4a5b6c7d8
== eu-north-1
== us-east-1
```

Then Saanvi cleaned up. The Elastic IP can be released only after the NAT gateway finishes deleting.

```bash
aws ec2 delete-nat-gateway --nat-gateway-id nat-0f1e2d3c4b5a69788 --region ap-south-1
aws ec2 release-address --allocation-id eipalloc-0c1d2e3f4a5b6c7d8 --region ap-south-1
aws ec2 terminate-instances --instance-ids i-0a1b2c3d4e5f67890 --region ap-south-1
```

---

## 7. Guard Rails: A Budget Before Anything Else

AWS Budgets sends an email when actual or forecast spend crosses a line you choose. A simple cost budget like this one costs nothing. In the console there is even a ready made *Zero spend budget* template that alerts you the moment spend goes above 0.01 USD.

```json
{
  "BudgetName": "monthly-5-usd",
  "BudgetLimit": { "Amount": "5", "Unit": "USD" },
  "TimeUnit": "MONTHLY",
  "BudgetType": "COST"
}
```

*budget.json: a monthly cost budget of 5 USD.*

```json
[
  {
    "Notification": {
      "NotificationType": "ACTUAL",
      "ComparisonOperator": "GREATER_THAN",
      "Threshold": 50,
      "ThresholdType": "PERCENTAGE"
    },
    "Subscribers": [{ "SubscriptionType": "EMAIL", "Address": "saanvi@example.com" }]
  },
  {
    "Notification": {
      "NotificationType": "FORECASTED",
      "ComparisonOperator": "GREATER_THAN",
      "Threshold": 100,
      "ThresholdType": "PERCENTAGE"
    },
    "Subscribers": [{ "SubscriptionType": "EMAIL", "Address": "saanvi@example.com" }]
  }
]
```

*notifications.json: one alert at 50% of actual spend and one when the month is forecast to cross 100%.*

```bash
aws budgets create-budget \
  --account-id 111122223333 \
  --budget file://budget.json \
  --notifications-with-subscribers file://notifications.json

aws budgets describe-budgets --account-id 111122223333 \
  --query 'Budgets[].[BudgetName,BudgetLimit.Amount,CalculatedSpend.ActualSpend.Amount]' --output text
```

*create-budget prints nothing on success, so describe-budgets confirms it exists.*

```plaintext
monthly-5-usd	5.0	0.42
```

Budgets alert you; they do not stop resources on their own. Billing data also lags by several hours, so pair a budget with tearing labs down the same day.

---

## 8. Saanvi's Account, Fixed Properly

Here is what Saanvi did in the week after the invoice, and how November turned out.

1. **Found the cause:** ran the Cost Explorer query and saw that EC2 - Other, the NAT gateway, was most of the bill.
2. **Cleaned every Region:** ran find-leftovers.sh, deleted the NAT gateway, released the Elastic IP and terminated the lab instance.
3. **Added guard rails:** created the zero spend budget and the 5 USD budget with forecast alerts.
4. **Moved practice to Always Free:** rebuilt the practice API on Lambda and DynamoDB, which stay inside their monthly allowances.
5. **Kept EC2 labs short:** used a public subnet for labs instead of a NAT gateway, and terminated instances at the end of each session.
6. **Checked weekly:** opened the Free Tier and Bills pages every Sunday for two minutes.

The November bill was 0.42 USD, from a few hours of a t3.micro in one lab. The 50% budget email never fired.

> 💡 **What changed**
> 
> AWS did not change and the prices did not change. Saanvi stopped trusting labels and started trusting numbers: which era the account belongs to, which offers are still active, and what Cost Explorer says is actually running.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: Free Tier eligible describes an instance type, not your account's remaining allowance.
- Reality: on legacy accounts the 12 month offers ended a year after sign up, with no warning on the instance page.
- Reality: a NAT gateway and public IPv4 addresses are billed even on a brand new account.
- Reality: on the new free plan you cannot be charged, but the account closes after 6 months or zero credits.

**❌ Cons**

- Myth: if the console shows the Free Tier label, the resource is free for me.
- Myth: the Free Tier lasts forever as long as I use small instances.
- Myth: everything a tutorial creates in a new account is free.
- Myth: the free plan is a permanent free account for side projects.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Following a tutorial that creates a NAT gateway | About 40 USD a month even when idle | Use a public subnet for labs, or delete the NAT gateway the same day |
| Stopping instead of terminating | EBS volumes and Elastic IPs keep billing | Terminate lab instances and release Elastic IPs |
| Looking at one Region only | Forgotten resources run elsewhere for months | Run a script that checks every enabled Region |
| No budget on a personal account | You learn about spend from your bank SMS | Create a zero spend budget on day one |

---

## 10. Interview Questions on This Topic

Free Tier questions test cost awareness in fresher and cloud support interviews.

| Question | What a strong answer includes |
|---|---|
| What is the AWS Free Tier? | Always Free allowances, the July 2025 change to credits, free plan versus paid plan |
| What happens when the free plan ends? | Ends at 6 months or zero credits, account closes, about 90 days to upgrade |
| Name things that cost money on a new account | NAT gateway, public IPv4, EBS, data transfer, RDS beyond credits |
| How do you avoid a surprise bill? | Budgets with forecast alerts, Cost Explorer by service, cleanup across Regions |
| Which services suit a zero cost project? | Lambda, DynamoDB, SQS, SNS within Always Free limits |

#### A weak answer and a strong one

> The Free Tier gives you 12 months free on AWS if you use t2.micro instances.

> Since July 2025 new accounts get 100 USD of credits plus up to 100 more for activities, on either a free plan that never charges but closes after 6 months, or a paid plan that bills after credits. Older accounts had 12 month offers that have all expired now. Every account keeps Always Free allowances like 1 million Lambda requests. I learned the hard way that a NAT gateway is never free, so I start every account with a zero spend budget.

The weak answer describes a model that no longer exists. The strong one shows current facts, a real trap and a habit.

---

## 11. Try This Today

This takes about 20 minutes and costs nothing.

- **Check your era:** open Billing and Cost Management, then the Free Tier page, and note whether you see credits and a plan or a list of legacy offers.
- **Add the budget:** create a zero spend budget from the console template, or create the 5 USD budget above with the CLI.
- **Scan for leftovers:** save find-leftovers.sh, run `shellcheck find-leftovers.sh`, then run it with read only credentials.
- **Build on Always Free:** create a Lambda function from the console's Hello World blueprint and invoke it a few times. A day later, check that the Free Tier page counts the usage.

---

## 12. Key Takeaways

- The Free Tier is a set of limited offers, not a free account. Anything outside the limits is billed normally.
- Accounts created from 15 July 2025 get up to 200 USD of credits on a free plan or a paid plan; older accounts' 12 month offers have all ended.
- The free plan never charges you but closes after 6 months or when credits run out.
- Always Free allowances such as Lambda, DynamoDB, SQS and SNS stay on every account.
- NAT gateways, public IPv4 addresses and forgotten resources in other Regions cause most surprise bills. Budgets and Cost Explorer catch them.
- Next up is **IAM Users**, which shows how to stop using the root login and give every person their own identity and permissions.
