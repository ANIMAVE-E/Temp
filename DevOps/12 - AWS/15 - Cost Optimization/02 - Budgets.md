# Budgets

*AWS › Cost Optimization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-budgets

Aadhya ran the cloud setup for a 25 person edtech startup in Kochi. The AWS bill sat around ₹70,000 a month, and nobody looked at it closely because it never moved much. Then the October invoice arrived at ₹1.68 lakh. The founders asked one question in the team channel: how did nobody notice?

It took Aadhya an afternoon in Cost Explorer to find the answer. Two GPU instances launched for an ML demo before a long weekend had kept running for 19 days, and a misconfigured job had pushed about 900 GB through a NAT gateway. Together they added roughly ₹95,000. The money was gone. What hurt more was that the spend had been visible in the billing data on day two, and nothing had told anyone. The account had no budgets at all.

![Map of this topic. In the centre is Budgets. Around it are six parts: what a budget is, a limit plus alerts. Budget types, cost, usage, RI and Savings Plans. How alerts fire, actual and forecasted. CLI and Terraform, budgets as code. Budget actions, stop spend automatically. And interview questions, what they really ask.](../images/aws-budgets/1796034179580-79411890.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What AWS Budgets Actually Is

> 💡 **In one line**
> 
> AWS Budgets lets you set a spending or usage limit for a period, then alerts you by email or SNS when actual or forecasted numbers cross thresholds you choose, and can even run actions such as stopping EC2 instances.

A budget has three parts: a **limit** (for example 800 USD a month), an optional **scope** (the whole account, one service, one linked account, one tag), and one or more **alerts** (for example at 80% of actual spend and at 100% of forecasted spend).

Budgets do not block spending on their own. AWS keeps serving your resources whatever the budget says. A budget is an early warning system, and with budget actions it can also pull a brake you define in advance.

---

## 2. The Types of Budgets

When you create a budget in the Billing and Cost Management console, you pick one of these types.

| Budget type | What it tracks | Typical use |
|---|---|---|
| Cost budget | Money spent, in your billing currency | Monthly account limit, per team or per service limits |
| Usage budget | A usage quantity such as GB or hours | S3 storage GB, EC2 instance hours |
| Savings Plans budget | Utilization or coverage of Savings Plans | Make sure a commitment is actually used |
| Reservation budget | Utilization or coverage of Reserved Instances | Spot wasted RI hours |

Each budget runs over a period: daily, monthly, quarterly or annually. A monthly cost budget with a fixed amount is where nearly everyone starts. You can also scope a budget with filters such as service, linked account, Region, usage type or a cost allocation tag.

> **Note**
> 
> Tags only work as budget filters after you activate them as cost allocation tags in the Billing console. New tags can take up to a day to appear there.

---

## 3. How a Budget Alert Fires

Budgets work on billing data, not on live metrics. That one fact explains most of their behaviour.

![How a budget alert fires, in two rows. First row: your AWS usage, such as EC2, NAT, S3 and RDS, feeds a billing data refresh that happens up to three times a day. The budget then evaluates actual and forecasted spend, highlighted in yellow. Second row: when a threshold is crossed, for example 80 percent, also yellow, AWS sends an email or publishes to an SNS topic, shown in black, which can go on to Slack or a pager.](../images/aws-budgets/1796034180310-559961412.png)

*Budgets react to billing data, so they are hours behind reality, not seconds.*

- **Actual alerts:** fire when real spend so far in the period crosses the threshold. Good for 50%, 80% and 100% markers.
- **Forecasted alerts:** fire when AWS predicts the period will end above the threshold. These catch problems early in the month. AWS needs about five weeks of usage history before it can forecast.
- **Subscribers:** each alert can notify up to 10 email addresses and one SNS topic. From SNS you can reach Slack or Microsoft Teams through Amazon Q Developer in chat applications, or any webhook through a Lambda function.

Because billing data refreshes only a few times a day, an alert can arrive several hours after the spend happened. For a 19 day problem like Aadhya's, that delay barely matters. For a crypto mining attack on a leaked key, you also want faster signals such as Cost Anomaly Detection and CloudTrail alerts.

---

## 4. Creating a Budget with the AWS CLI

The CLI takes the budget and its alerts as two JSON files. Here is the account wide budget Aadhya created first.

```json
{
  "BudgetName": "monthly-total",
  "BudgetLimit": {
    "Amount": "800",
    "Unit": "USD"
  },
  "TimeUnit": "MONTHLY",
  "BudgetType": "COST"
}
```

*budget.json: an 800 USD monthly cost budget for the whole account.*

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
      { "SubscriptionType": "EMAIL", "Address": "cloud-alerts@example.in" }
    ]
  },
  {
    "Notification": {
      "NotificationType": "FORECASTED",
      "ComparisonOperator": "GREATER_THAN",
      "Threshold": 100,
      "ThresholdType": "PERCENTAGE"
    },
    "Subscribers": [
      { "SubscriptionType": "EMAIL", "Address": "cloud-alerts@example.in" },
      { "SubscriptionType": "SNS", "Address": "arn:aws:sns:us-east-1:123456789012:budget-alerts" }
    ]
  }
]
```

*notifications.json: an actual alert at 80% and a forecasted alert at 100%.*

```bash
aws budgets create-budget \
  --account-id 123456789012 \
  --budget file://budget.json \
  --notifications-with-subscribers file://notifications.json
```

*The command prints nothing when it succeeds.*

To check where the month stands, read the calculated spend back.

```bash
aws budgets describe-budget \
  --account-id 123456789012 \
  --budget-name monthly-total \
  --query 'Budget.CalculatedSpend'
```

```plaintext
{
    "ActualSpend": {
        "Amount": "212.47",
        "Unit": "USD"
    },
    "ForecastedSpend": {
        "Amount": "903.15",
        "Unit": "USD"
    }
}
```

This is AWS CLI v2 output from day six of a month; your amounts will differ. Actual spend is under the 80% mark, but the forecast is above 800, so the forecasted alert has already fired.

---

## 5. Budgets as Code with Terraform

Clicking budgets together works for one account. For many accounts and teams, Terraform keeps them reviewed and consistent. This example adds a second, narrower budget just for the ML lab's EC2 spend, using a service filter and a cost allocation tag.

```hcl
resource "aws_budgets_budget" "monthly_total" {
  name         = "monthly-total"
  budget_type  = "COST"
  limit_amount = "800"
  limit_unit   = "USD"
  time_unit    = "MONTHLY"

  notification {
    comparison_operator        = "GREATER_THAN"
    threshold                  = 80
    threshold_type             = "PERCENTAGE"
    notification_type          = "ACTUAL"
    subscriber_email_addresses = ["cloud-alerts@example.in"]
  }

  notification {
    comparison_operator        = "GREATER_THAN"
    threshold                  = 100
    threshold_type             = "PERCENTAGE"
    notification_type          = "FORECASTED"
    subscriber_email_addresses = ["cloud-alerts@example.in"]
    subscriber_sns_topic_arns  = [var.sns_topic_arn]
  }
}

resource "aws_budgets_budget" "ml_lab" {
  name         = "ml-lab-ec2"
  budget_type  = "COST"
  limit_amount = "150"
  limit_unit   = "USD"
  time_unit    = "MONTHLY"

  cost_filter {
    name   = "Service"
    values = ["Amazon Elastic Compute Cloud - Compute"]
  }

  cost_filter {
    name   = "TagKeyValue"
    values = ["user:team$ml-lab"]
  }

  notification {
    comparison_operator        = "GREATER_THAN"
    threshold                  = 90
    threshold_type             = "PERCENTAGE"
    notification_type          = "ACTUAL"
    subscriber_email_addresses = ["ml-lab@example.in"]
  }
}
```

*The TagKeyValue filter uses the format user:key$value for a user defined cost allocation tag.*

If you send alerts to SNS, the topic's access policy must allow the `budgets.amazonaws.com` service principal to publish. Without that, emails arrive but the SNS alerts silently never do.

---

## 6. Budget Actions: Letting AWS Pull the Brake

Alerts depend on a human reading them. **Budget actions** go further. When a threshold is crossed, Budgets can apply an IAM policy that denies new resources, apply a service control policy to an account in AWS Organizations, or stop specific EC2 or RDS instances through Systems Manager. Actions can run automatically or wait for someone to approve them.

![Budget action flow from top to bottom. The ml-lab-ec2 budget is set at 150 USD a month. When actual spend hits 100 percent, the action threshold is reached, highlighted in yellow. Budgets then assumes the execution role you created. Systems Manager stops the instances using STOP_EC2_INSTANCES, also yellow. Finally spend stops growing and the team gets an email, shown in black.](../images/aws-budgets/1796034180989-505461228.png)

*An action needs an execution role that Budgets can assume, with permission to do exactly what the action describes.*

```hcl
resource "aws_budgets_budget_action" "stop_ml_lab" {
  budget_name        = aws_budgets_budget.ml_lab.name
  action_type        = "RUN_SSM_DOCUMENTS"
  approval_model     = "AUTOMATIC"
  notification_type  = "ACTUAL"
  execution_role_arn = var.budget_action_role_arn

  action_threshold {
    action_threshold_type  = "PERCENTAGE"
    action_threshold_value = 100
  }

  definition {
    ssm_action_definition {
      action_sub_type = "STOP_EC2_INSTANCES"
      region          = "ap-south-1"
      instance_ids    = ["i-0a7c3e91d2b4f6081", "i-0d5b8f27c1e3a9462"]
    }
  }

  subscriber {
    address           = "ml-lab@example.in"
    subscription_type = "EMAIL"
  }
}
```

*Stops the two ML lab GPU instances in Mumbai when the lab budget is fully used.*

Use automatic stop actions only on things that are safe to stop, like lab, demo and dev machines. For production, set `approval_model` to `MANUAL` so a person decides.

---

## 7. Budgets Compared with Other Cost Tools

| Tool | What it answers | Speed | Cost |
|---|---|---|---|
| AWS Budgets | Are we on track against a limit we set? | Billing data, a few refreshes a day | Alert only budgets are free; action budgets beyond two are billed daily |
| Cost Explorer | Where did the money go, by service, tag, day? | Same billing data | Console use is free; API calls are billed per request |
| Cost Anomaly Detection | Is this spend unusual compared with the past? | Runs on billing data, often daily | Free |
| CloudWatch billing alarm | Has the estimated total crossed a number? | Estimated charges metric, several times a day | Normal CloudWatch alarm pricing |

They work best together. Budgets give you limits, Anomaly Detection catches surprises you did not think to budget for, and Cost Explorer is where you go to explain a number.

---

## 8. Aadhya's Setup, Step by Step

The week after the invoice, Aadhya set up cost guardrails in about two hours.

1. **Tag first:** every resource gets a `team` tag, and the tag is activated as a cost allocation tag.
2. **Account budget:** 800 USD monthly with actual alerts at 50% and 80%, and a forecasted alert at 100%.
3. **Team budgets:** one per team tag, alerts going to that team's own email list.
4. **ML lab brake:** a 150 USD budget with an automatic action that stops the GPU instances.
5. **Slack:** an SNS topic wired to the engineering channel through Amazon Q Developer in chat applications.
6. **Anomaly Detection:** a cost monitor per service with a daily summary.

> 💡 **What changed**
> 
> Aadhya did not get better at reading invoices. The account now tells the team about spend while it is still small, and the riskiest machines stop themselves. The month end bill became a confirmation, not a surprise.

Two months later, a developer left a load test cluster running on a Friday. On Sunday morning the forecasted alert landed in Slack, showing a forecast of about 903 USD against the 800 limit. The cluster was gone within an hour. The waste was around ₹3,000 instead of another ₹90,000.

---

## 9. Common Myths and Mistakes

**✅ Pros**

- Reality: budgets alert and can trigger actions, but AWS never blocks spend by itself.
- Reality: billing data lags by hours, so pair budgets with anomaly and security alerts.
- Reality: alert only budgets cost nothing, so even a student account should have one.
- Reality: forecasts need history, so new accounts should lean on actual alerts first.

**❌ Cons**

- Myth: a budget is a hard spending cap.
- Myth: budget alerts are real time.
- Myth: budgets are only worth it for big companies.
- Myth: forecasted alerts work from day one on a new account.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Only a 100% actual alert | You hear about it when the money is already spent | Add 50% and 80% actual plus a forecasted alert |
| Alerts to one person's inbox | Leave, filters or job changes hide them | Use a shared list and an SNS topic |
| SNS topic without a Budgets policy | SNS alerts never arrive | Allow budgets.amazonaws.com to publish |
| Tag filters on tags not activated | The budget shows zero spend | Activate cost allocation tags first |
| Automatic stop on production | A budget action takes the site down | Use manual approval for production |

---

## 10. Interview Questions on This Topic

Cost questions are now common in DevOps and cloud interviews, especially for startups.

| Question | What a strong answer includes |
|---|---|
| What is AWS Budgets? | Limits per period with actual and forecasted alerts, scoped by filters |
| Does a budget stop spending? | No by default; budget actions can apply IAM or SCP policies or stop instances |
| Why might an alert arrive late? | Budgets use billing data refreshed a few times a day |
| How do you budget per team? | Cost allocation tags, activated, then tag filtered budgets |
| Budgets or Anomaly Detection? | Budgets for known limits, Anomaly Detection for unexpected spikes; use both |

#### A weak answer and a strong one

> I would set a budget so that AWS stops charging us after the limit.

> A budget does not cap spend, so I set a monthly cost budget with 50% and 80% actual alerts and a 100% forecasted alert to a shared SNS topic, plus team budgets filtered on an activated team tag. For lab accounts I add a budget action that stops instances automatically. I pair it with Cost Anomaly Detection because billing data lags by hours.

The strong answer corrects the cap myth, shows layered alerts, uses tags for ownership and admits the timing limit.

---

## 11. Try This Today

This costs nothing on any AWS account, including a free tier or new free plan account.

- **Create a zero spend budget:** in the Billing and Cost Management console, open Budgets, choose the zero spend template and add your email. It alerts as soon as you are charged anything.
- **Create a monthly budget:** use the CLI files above with a small amount like 5 USD, then run `aws budgets describe-budgets --account-id YOUR_ID` to see it.
- **Read your spend:** run the `describe-budget` query above and compare actual and forecasted numbers.
- **Turn on Cost Anomaly Detection:** add a service monitor with a daily email summary.

---

## 12. Key Takeaways

- AWS Budgets sets limits for a period and alerts on actual or forecasted spend or usage.
- Budgets warn, they do not cap; budget actions can stop instances or apply deny policies.
- Alerts run on billing data that refreshes a few times a day, so expect hours of lag.
- Use layered thresholds, shared subscribers, tag filtered team budgets and Terraform.
- Pair Budgets with Cost Anomaly Detection and Cost Explorer for full cost visibility.
- Next up is **Lifecycle Policies**, which shows how to move old S3 objects to cheaper storage classes or delete them automatically so storage costs stop creeping up.
