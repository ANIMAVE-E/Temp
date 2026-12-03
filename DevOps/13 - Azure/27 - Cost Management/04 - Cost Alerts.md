# Cost Alerts

*Azure › Cost Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-cost-alerts

Esha was an SRE at a food delivery startup in Hyderabad that handled about 90,000 orders a day on Azure. On a Friday evening a developer turned on AKS diagnostic settings to chase a login bug and sent every control plane log category, including `kube-audit`, to Log Analytics. Ingestion jumped from about 15 GB a day to 180 GB a day. The bug was fixed on Saturday. The diagnostic setting stayed.

The company did have a budget. It sent one email when actual spend crossed 100%, to a shared mailbox that nobody had opened since the person who created it left. That email arrived on the 24th of the month. By then the extra logs had cost about ₹4.1 lakh over 11 days. In the review meeting the CTO asked the question everyone was thinking: "We pay for alerts. Why did nobody know for eleven days?"

![Map of this topic. A black header node reads Cost Alerts and points to six parts in a dashed box. Alert types, budget, anomaly and scheduled, in yellow. Action groups, email, SMS and webhook, in yellow. Forecast versus actual, warn before overspend, in white. Fast signals, daily cap and Monitor alerts, in white. Alerts as code, Terraform reviewed in Git, in white. Interview questions, what they really ask, in grey.](../images/azure-cost-alerts/1796033960803-803799134.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Cost Alerts Are

> 💡 **In one line**
> 
> Cost alerts are notifications from Microsoft Cost Management that fire when spend crosses a budget threshold, when Azure detects an unusual change in daily cost, or on a schedule you choose, so the right people hear about money problems while there is still time to act.

You see every alert that has fired under **Cost Management**, then **Cost alerts**. Most of them also arrive by email, and budget alerts can trigger an Azure Monitor action group that sends SMS, calls a webhook or runs automation.

The key thing to understand is timing. Cost alerts are built on cost data, and cost data arrives 8 to 24 hours after usage. A cost alert can never fire within minutes of a mistake. That is fine for most money problems, as long as you design for it.

> **Note**
> 
> Cost alerts only notify. They never stop, scale down or delete a resource on their own. If you want an action, you wire it up yourself through an action group.

---

## 2. The Alert Types in Cost Management

| Alert | Fires when | Scope | How it is delivered |
|---|---|---|---|
| Budget, actual | Actual cost crosses a % of the budget | Billing account to resource group | Email; action group at subscription and resource group scope |
| Budget, forecasted | Forecast for the period crosses a % | Same as above | Same as above |
| Anomaly | Daily cost changes in an unusual way | Subscription | Email |
| Scheduled | On a schedule, with a saved view attached | Any scope with a saved view | Email with chart and link |
| Credit | Azure Prepayment credit use reaches set levels | EA billing account | Email |
| Department quota | Department spend reaches its quota threshold | EA department | Email |

Most teams use the first four. Credit and department alerts only matter on an Enterprise Agreement.

#### Anomaly alerts

Cost Management runs anomaly detection on each subscription every day, comparing the day with your recent history. When it spots an unusual rise or drop, it shows an insight in cost analysis. An anomaly alert emails those findings to the people you list. You need no threshold, so it catches surprises you never thought to budget for, like Esha's log spike. Expect it a day or two after the unusual day.

#### Scheduled alerts

Open a saved view in cost analysis, such as Daily costs grouped by resource group, and subscribe to it. Azure emails a picture of the chart with a link, daily, weekly or monthly. It is not a threshold alert. It is a habit: everyone sees the shape of spend over morning tea.

---

## 3. Forecasted vs Actual Thresholds

A budget can have up to five notification conditions. Each one is a percentage plus a type.

- **Actual:** fires when money already spent this period crosses the threshold. It tells you that you have spent too much.
- **Forecasted:** fires when Azure predicts the period will end above the threshold. It tells you that you are going to spend too much.

Take a ₹4 lakh monthly budget. By the 10th, actual spend is ₹1.9 lakh, only 47%, so no actual alert fires. But the forecast for the month is ₹5.6 lakh, 140% of budget. A forecasted alert at 100% fires on the 10th. An actual alert at 100% would have waited until around the 22nd.

> 💡 **A good default**
> 
> Set a forecasted alert at 100% for early warning, an actual alert at 80% so people know the period is getting tight, and an actual alert at 100% as the last line. Send them to a group that changes when people leave, not to one person's inbox.

---

## 4. Action Groups: Getting Alerts to the Right People

An **action group** is an Azure Monitor resource that lists who to notify and how. The same action group can serve cost alerts and normal monitoring alerts. A budget at subscription or resource group scope can point at one or more action groups.

![Flow of a budget alert in two rows. Row one: resource usage from VMs, logs and storage. Cost data arrives 8 to 24 hours later. A budget check asks whether a threshold is crossed, highlighted in yellow. Row two: the action group fans out the alert, highlighted in yellow. Email, SMS and webhook reach the right people. Someone acts the same day, in black.](../images/azure-cost-alerts/1796033961543-18778334.png)

*The delay is in the cost data, not in the alert. Once a threshold is crossed, the action group delivers quickly.*

| Action group option | Good for |
|---|---|
| Email receiver | A team distribution list, never one person |
| SMS or voice | On call for big thresholds only, to avoid noise |
| Webhook | Posting into Teams or Slack through a workflow |
| Logic App or Function | Opening a ticket or posting a rich message |
| Automation runbook | Deallocating dev VMs when a dev budget is hit |

---

## 5. Alerts as Code With Terraform

Alerts created by hand in the portal are the ones that end up pointing at a mailbox nobody reads. Esha moved them into Terraform, so every change is reviewed in a pull request. This uses the `azurerm` provider version 4.

```hcl
data "azurerm_subscription" "current" {}

data "azurerm_resource_group" "prod" {
  name = "rg-prod-orders"
}

resource "azurerm_monitor_action_group" "cost" {
  name                = "ag-cost-alerts"
  resource_group_name = data.azurerm_resource_group.prod.name
  short_name          = "costalerts"

  email_receiver {
    name          = "platform-team"
    email_address = "platform@example.in"
  }

  sms_receiver {
    name         = "oncall"
    country_code = "91"
    phone_number = "9800000000"
  }

  webhook_receiver {
    name                    = "chatops"
    service_uri             = "https://hooks.example.in/azure-cost"
    use_common_alert_schema = false
  }
}

resource "azurerm_consumption_budget_resource_group" "orders" {
  name              = "budget-rg-prod-orders"
  resource_group_id = data.azurerm_resource_group.prod.id
  amount            = 400000
  time_grain        = "Monthly"

  time_period {
    start_date = "2026-12-01T00:00:00Z"
  }

  notification {
    enabled        = true
    threshold      = 80
    operator       = "GreaterThanOrEqualTo"
    threshold_type = "Actual"
    contact_groups = [azurerm_monitor_action_group.cost.id]
  }

  notification {
    enabled        = true
    threshold      = 100
    operator       = "GreaterThanOrEqualTo"
    threshold_type = "Forecasted"
    contact_groups = [azurerm_monitor_action_group.cost.id]
  }
}

resource "azurerm_cost_anomaly_alert" "daily" {
  name            = "anomaly-prod-subscription"
  display_name    = "Prod subscription anomalies"
  subscription_id = data.azurerm_subscription.current.id
  email_subject   = "Cost anomaly in prod subscription"
  email_addresses = ["platform@example.in", "finance@example.in"]
}
```

*One action group, a resource group budget with an actual and a forecasted condition, and a daily anomaly alert for the subscription.*

- **short_name:** up to 12 characters; it shows in SMS messages.
- **country_code 91:** India; the number is written without it.
- **time_period start_date:** must be the first day of a month.
- **contact_groups:** action group IDs. You can also use contact_emails or contact_roles like Owner.
- **azurerm_cost_anomaly_alert:** creates the anomaly alert for the subscription in its `subscription_id`.

```bash
terraform init
terraform plan -out cost.tfplan
terraform apply cost.tfplan
```

The plan summary for a fresh subscription looks like this; resource names will match yours.

```plaintext
  # azurerm_consumption_budget_resource_group.orders will be created
  # azurerm_cost_anomaly_alert.daily will be created
  # azurerm_monitor_action_group.cost will be created

Plan: 3 to add, 0 to change, 0 to destroy.
```

---

## 6. Fast Signals and Checking What Fired

Because cost alerts lag, the costliest problems also need a signal on the usage itself. For Log Analytics the simplest one is a **daily cap**: once a workspace ingests that many GB in a day, it stops collecting billable data until the next reset, and an event is logged that you can alert on.

```bash
az monitor log-analytics workspace update \
  --resource-group rg-observability \
  --workspace-name law-prod \
  --quota 40 \
  --query workspaceCapping
```

*--quota sets the daily cap in GB. Pick a number well above a normal day, since data beyond the cap is lost.*

```plaintext
{
  "dailyQuotaGb": 40.0,
  "dataIngestionStatus": "RespectQuota",
  "quotaNextResetTime": "2026-12-01T04:00:00Z"
}
```

For other services, an Azure Monitor metric or log alert on the thing that drives cost works the same way: node count on an AKS pool, VM count in a scale set, egress bytes on a storage account.

![Layers of cost alerting from fastest to slowest, in two rows. Row one: 1, within an hour, a Monitor alert or Log Analytics daily cap, in yellow. 2, next day or two, an anomaly alert. 3, every morning, a scheduled view email. Row two: 4, mid month, a forecasted budget alert. 5, the last line, actual cost at 100%, in black.](../images/azure-cost-alerts/1796033962215-646130016.png)

*Each layer catches what the faster one missed. Relying only on the last one is how bills surprise people.*

To check which cost alerts have fired, use the Cost Management Alerts API through `az rest`:

```bash
SUB_ID=$(az account show --query id -o tsv)
az rest --method get \
  --url "https://management.azure.com/subscriptions/${SUB_ID}/providers/Microsoft.CostManagement/alerts?api-version=2023-11-01" \
  --query "value[].{type:properties.definition.type, status:properties.status, created:properties.creationTime}" -o table
```

```plaintext
Type    Status    Created
------  --------  ----------------------------
Budget  Active    2026-11-24T05:12:41.0000000Z
```

That single row was Esha's late 100% email. It is the one thing the old setup produced.

---

## 7. Esha's Fix, Step by Step

1. **Stop the bleeding:** remove the `kube-audit` category from the AKS diagnostic setting and keep only the categories the team uses.
2. **Add a fast signal:** set a 40 GB daily cap on the workspace and an alert on the cap event to the on call action group.
3. **Create one action group:** team email list, SMS to on call, and a webhook into the team chat.
4. **Fix the budgets:** forecasted 100%, actual 80% and actual 100% on each production resource group, all pointing at the action group.
5. **Turn on anomaly alerts:** one per subscription, to platform and finance.
6. **Subscribe to a view:** Daily costs by resource group, emailed every morning.
7. **Put it in Terraform:** so nobody can quietly point alerts at a dead mailbox again.

Two months later another developer enabled verbose logging on a Friday night. The workspace hit its cap at 2 AM, the on call engineer got an SMS, and the setting was reverted before breakfast. The anomaly email arrived on Sunday and simply confirmed it. Total damage: about ₹9,000.

---

## 8. Common Myths

**✅ Pros**

- Reality: cost alerts only notify; actions need an action group and automation.
- Reality: cost data lags by up to a day, so cost alerts are never instant.
- Reality: forecasted alerts warn days or weeks before actual ones.
- Reality: anomaly alerts need no threshold and catch spikes you never planned for.

**❌ Cons**

- Myth: a budget alert at 100% stops Azure from charging more.
- Myth: a cost alert tells you within minutes of a mistake.
- Myth: an actual alert at 100% is enough protection.
- Myth: if a spike is not in any budget, nothing can catch it.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Alerts to one person's email | The person leaves and alerts go nowhere | Use a team list inside an action group |
| Only an actual 100% alert | You hear about overspend after it happened | Add forecasted 100% and actual 80% |
| SMS for every threshold | People mute the alerts | SMS only for big or fast moving problems |
| No usage level signal | A spike runs for a day before anyone knows | Daily caps and Monitor alerts on cost drivers |
| Alerts made by hand | Nobody knows what exists or who gets it | Manage alerts in Terraform |
| Ignoring anomaly alerts | Unplanned spikes slip past budgets | Enable them on every subscription |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Does a budget alert stop spending? | No; it notifies, and an action group can trigger automation |
| Actual vs forecasted thresholds? | Already spent versus predicted end of period; forecasted warns earlier |
| Why can't cost alerts be instant? | Cost data lags 8 to 24 hours; use Monitor alerts or caps for fast signals |
| How do you catch a spike you did not budget for? | Anomaly alerts per subscription plus a daily view email |
| How do you manage alerts across 30 subscriptions? | Terraform or policy, shared action groups, team lists |

#### A weak answer and a strong one

> I would create a budget in Azure and set an alert at 100% so we get an email when we cross it.

> I layer alerts by speed. Usage signals like a Log Analytics daily cap or an AKS node count alert fire within the hour. Anomaly alerts on each subscription catch unplanned spikes in a day or two. Budgets have a forecasted 100% condition plus actual 80% and 100%, all sent to an action group with a team list and a chat webhook, and everything lives in Terraform. In my last team that turned an 11 day ₹4 lakh log spike into a ₹9,000 one.

---

## 11. Try This Today

This takes about 30 minutes and costs nothing beyond what you already run.

- **Action group:** create one in Azure Monitor with your own email as the only receiver.
- **Budget:** create a small monthly budget on a test resource group, for example ₹500, with forecasted 100% and actual 50% conditions pointing at the action group.
- **Anomaly alert:** in Cost Management, open Cost alerts, add an anomaly alert for your subscription.
- **Scheduled alert:** save a Daily costs view and subscribe to it daily.
- **Check:** run the `az rest` alerts command above over the next few days and see what appears.

---

## 12. Key Takeaways

- Cost alerts cover budgets, anomalies, scheduled views, credits and EA quotas.
- They notify only; action groups add SMS, webhooks and automation.
- Cost data lags 8 to 24 hours, so pair cost alerts with fast usage signals.
- Forecasted thresholds warn early; actual thresholds confirm.
- Send alerts to teams, not people, and keep them in Terraform.
- Next up is **Cost Analysis**, which shows how to dig into the bill and find exactly which resource caused the spike an alert warned you about.
