# Azure Cost Management

*Azure › Cost Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-azure-cost-management

Advik was the only DevOps engineer at an edtech startup in Bengaluru that ran live classes for exam preparation. For a year the Azure bill sat close to ₹6.2 lakh a month, and nobody worried about it. On 5 October the finance head forwarded the September invoice with one line: "Why is this ₹11.8 lakh?"

Advik spent two days finding out. During exam week, the AKS node pool had scaled from 8 to 24 nodes, and someone had then raised the minimum count to 24 "just to be safe", so it never came back down. A debug flag left on in production had pushed about 600 GB of extra logs into Log Analytics. Eleven unattached premium disks were still waiting from a migration. Together that was ₹5.6 lakh of waste, and every rupee of it had been visible in Azure for weeks. Nobody had been looking.

![Map of this topic. A black header node, Azure Cost Management, points to six parts. What it is, free and built into Azure. Budgets and alerts, warned before the invoice. Scopes, from billing account down to resource group. Exports, tags and Advisor, to split and cut costs. Cost analysis, actual and amortized. And interview questions, what they really ask.](../images/azure-azure-cost-management/1796033999084-771351082.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Azure Cost Management Is

> 💡 **In one line**
> 
> Microsoft Cost Management is the free service inside the Azure portal that shows what your Azure usage costs, breaks it down by service, resource and tag, forecasts the month, and warns you through budgets and alerts before the invoice arrives.

In the portal it sits under **Cost Management + Billing**. The two halves do different jobs. *Billing* is about invoices, payment methods and billing accounts, which the next topic covers. *Cost Management* is about understanding and controlling the spend while the month is still running.

There is no extra charge for Cost Management on Azure usage. The main limit to remember is timing: cost data is not real time. Usage usually appears within 8 to 24 hours, so Cost Management tells you about yesterday, not the last five minutes.

> The invoice tells you what happened last month. Cost Management tells you what is happening this month, while you can still change it.

---

## 2. Scopes: Where You Look From

Every cost view, budget and export is attached to a **scope**. The scope decides how much of the bill you see. Which scopes exist depends on your billing account type.

| Scope | Who usually uses it | Available for |
|---|---|---|
| Billing account | Finance, the whole bill | Every billing account type |
| Billing profile and invoice section | Finance, per invoice or cost centre | Microsoft Customer Agreement |
| Department and enrollment account | Finance, per department | Enterprise Agreement |
| Management group | Platform team, groups of subscriptions | Most account types, with some limits |
| Subscription | Engineering leads and DevOps | Every account type |
| Resource group | Application teams | Every account type |

Access to Azure scopes follows Azure RBAC. The built in `Cost Management Reader` role lets someone see costs without touching resources, and `Cost Management Contributor` also lets them create budgets and exports. Billing scopes have their own billing roles.

> **Note**
> 
> Give developers Cost Management Reader on their own resource groups. Teams that can see their own spend tend to fix waste before anyone asks.

---

## 3. Cost Analysis: Reading the Spend

Cost analysis is where you spend most of your time. It starts from the cost dataset that every metered resource feeds into.

![How cost data flows, from top to bottom. Your resources run: VMs, AKS, storage and logs. Usage is metered with a meter, quantity and price. That builds the cost dataset in yellow, with actual and amortized cost. Three things read the dataset: cost analysis with views and forecasts, budgets and alerts in yellow that send email or trigger automation, and exports of CSV or Parquet files to storage. All three lead to the black final node, teams decide to scale, delete or reserve.](../images/azure-azure-cost-management/1796034001021-639062930.png)

*One cost dataset feeds the views, the budgets and the exports.*

#### The views worth knowing

- **Accumulated costs:** the running total for the month with a forecast line. The first chart to open every morning.
- **Daily costs:** one bar per day. A sudden tall bar is how Advik's node pool problem would have shown up.
- **Cost by service:** groups spend by service name, such as Virtual Machines, Storage and Log Analytics.
- **Cost by resource:** lists individual resources, so you can find the one disk or cluster behind a jump.

#### Actual cost versus amortized cost

**Actual cost** shows charges the way they are billed. If you buy a one year reservation upfront, the whole purchase appears on the day you buy it. **Amortized cost** spreads that purchase across each day of the term and assigns it to the resources that used the reservation. Finance usually wants actual cost to match the invoice. Engineering teams usually want amortized cost to see the true daily cost of their workloads.

---

## 4. Querying Cost From the Command Line

The portal is good for exploring. For scripts, reports and chat bots, call the Cost Management Query API with `az rest`. First save the query as `query.json`.

```json
{
  "type": "ActualCost",
  "timeframe": "MonthToDate",
  "dataset": {
    "granularity": "None",
    "aggregation": {
      "totalCost": {
        "name": "Cost",
        "function": "Sum"
      }
    },
    "grouping": [
      {
        "type": "Dimension",
        "name": "ServiceName"
      }
    ]
  }
}
```

*Month to date actual cost, summed and grouped by service name.*

```bash
SUB_ID=$(az account show --query id -o tsv)

az rest --method post \
  --url "https://management.azure.com/subscriptions/${SUB_ID}/providers/Microsoft.CostManagement/query?api-version=2023-11-01" \
  --body @query.json \
  --query "properties.rows" -o tsv | sort -t $'\t' -k1,1 -nr | head -4
```

*Run the query for the current subscription and show the four most expensive services.*

Each row holds the cost, the service name and the billing currency. On Advik's production subscription in mid September it looked like this; your services and numbers will differ.

```plaintext
512340.18	Virtual Machines	INR
142905.77	Log Analytics	INR
61208.40	Storage	INR
23114.92	Azure Database for PostgreSQL	INR
```

Virtual Machines at ₹5.1 lakh by the middle of the month, when the whole of August had been about ₹3.4 lakh for compute, was the clue. AKS nodes are virtual machine scale set instances, so they are billed under Virtual Machines.

---

## 5. Budgets and Alerts

A budget is a spending line for a scope and a period. When actual or forecast cost crosses a threshold, Cost Management notifies people or triggers an action group.

![A two row flow. Top row: usage is recorded every hour, the data is refreshed within about a day, and the budget is checked against actual and forecast cost, highlighted in yellow. Bottom row: a threshold is crossed, for example 80% of forecast, in yellow. An action group sends email or starts a Logic App. The black final node says the team acts the same week, not at month end.](../images/azure-azure-cost-management/1796034003488-584242576.png)

*Budget alerts follow the cost data refresh, so they arrive hours after the spend, not seconds.*

Advik defined the production budget in Terraform so it could not be quietly deleted. The amount is in the billing currency, here rupees.

```hcl
data "azurerm_subscription" "current" {}

resource "azurerm_monitor_action_group" "finops" {
  name                = "ag-finops"
  resource_group_name = "rg-finops"
  short_name          = "finops"

  email_receiver {
    name          = "devops-team"
    email_address = "devops@example.com"
  }
}

resource "azurerm_consumption_budget_subscription" "prod_monthly" {
  name            = "budget-prod-monthly"
  subscription_id = data.azurerm_subscription.current.id
  amount          = 700000
  time_grain      = "Monthly"

  time_period {
    start_date = "2026-12-01T00:00:00Z"
  }

  notification {
    enabled        = true
    threshold      = 80
    operator       = "GreaterThan"
    threshold_type = "Forecasted"
    contact_groups = [azurerm_monitor_action_group.finops.id]
  }

  notification {
    enabled        = true
    threshold      = 100
    operator       = "GreaterThan"
    threshold_type = "Actual"
    contact_emails = ["devops@example.com"]
  }
}
```

*A ₹7 lakh monthly budget with a forecast alert at 80% and an actual alert at 100%. The start date must be the first day of a month.*

Budgets are one kind of alert. Cost Management has a few more.

| Alert type | What triggers it | Good for |
|---|---|---|
| Budget alert | Actual or forecast cost crosses a threshold | Monthly limits per team or environment |
| Anomaly alert | Daily cost changes far from the usual pattern | Catching runaway resources within a day or so |
| Credit alert | Azure prepayment credit is running low | Accounts that pay through Azure prepayment |
| Department spending quota | A department passes its quota | Enterprise Agreement departments |

> **Note**
> 
> A budget never stops resources by itself. It only alerts. If you want an automatic action, such as scaling a dev cluster to zero, connect the action group to an Azure Automation runbook or a Logic App, and test it before you trust it.

---

## 6. Exports, Tags and Advisor

#### Exports for reporting

Exports write cost data on a schedule to a storage account, so finance can load it into Power BI, Excel or a data warehouse. The command below needs the `costmanagement` CLI extension. In the portal you can also choose the FOCUS format, the open FinOps standard for cost data.

```bash
az costmanagement export create \
  --name daily-actual-cost \
  --scope "subscriptions/${SUB_ID}" \
  --type ActualCost \
  --timeframe MonthToDate \
  --storage-account-id "$STORAGE_ID" \
  --storage-container cost-exports \
  --storage-directory prod \
  --recurrence Daily \
  --recurrence-period from="2026-12-01T00:00:00" to="2027-11-30T00:00:00" \
  --schedule-status Active
```

*A daily export of month to date actual cost into the cost-exports container.*

#### Tags for splitting the bill

Cost analysis can group by any tag, so tags like `team`, `env` and `costCenter` turn one big number into a bill per team. On Enterprise Agreement and Customer Agreement accounts, **tag inheritance** applies subscription and resource group tags to the cost records of resources inside them, which fixes most gaps in one setting. Cost allocation rules can also move shared costs, such as the hub network, to the teams that use it.

#### Advisor for quick wins

```bash
az advisor recommendation list --category Cost \
  --query "[].{Impact:impact, Resource:impactedValue, Problem:shortDescription.problem}" -o table
```

Azure Advisor reads your usage and suggests savings. On Advik's subscription the list looked like this; your recommendations will differ.

```plaintext
Impact    Resource                      Problem
--------  ----------------------------  ---------------------------------------------------------------------
High      aks-nodepool-exam-vmss        Right-size or shutdown underutilized virtual machine scale sets
Medium    disk-migration-data-07        Delete unattached disks to save costs
Medium    D8s_v5                        Buy reserved virtual machine instances to save money over pay-as-you-go costs
```

---

## 7. Advik's Next Month, Replayed Properly

Here is what Advik set up in the first week of October, all of it free.

1. **Look daily:** a saved Daily costs view grouped by service, pinned to the team dashboard.
2. **Fix the three leaks:** node pool minimum back to 8, the debug flag off with a daily cap on the Log Analytics workspace, and the eleven unattached disks deleted after a snapshot check.
3. **Add budgets:** ₹7 lakh for production and ₹80,000 for dev, each with a forecast alert at 80% and an actual alert at 100%.
4. **Turn on anomaly alerts:** on both subscriptions, sent to the DevOps channel email.
5. **Tag everything:** `team` and `env` on every resource group, so each team saw its own share.
6. **Export for finance:** a daily export to storage that the finance head opened in Excel.

> 💡 **What actually changed**
> 
> The tools were there all along. What changed was the habit: someone looked at yesterday's cost every morning, and Azure was set up to shout when a forecast went wrong. Cost became something the team managed during the month, not something it explained after the invoice.

The October bill came in at ₹6.9 lakh. In November, an anomaly alert fired on a Tuesday when a load test cluster was left running, and Advik deleted it the same afternoon. The finance head did not need to send any more one line emails.

---

## 8. Common Myths

**✅ Pros**

- Reality: Cost Management is free for Azure usage and already turned on.
- Reality: cost data lags by hours, so alerts warn early in the month, not in real time.
- Reality: budgets only notify; stopping resources needs your own automation.
- Reality: developers who see their own costs make cheaper design choices.

**❌ Cons**

- Myth: you need a paid third party tool to see Azure costs.
- Myth: cost data is live, so an alert fires the moment spend jumps.
- Myth: a budget will automatically shut things down when it runs out.
- Myth: cost is only finance's problem.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Only checking the invoice | Waste runs for a whole month before anyone sees it | Check Daily costs every morning |
| Budgets with only actual alerts at 100% | The alert arrives when the money is already spent | Add a forecast alert at 80% |
| Comparing actual cost with team spend | Reservation purchases look like one huge spike | Use amortized cost for team level views |
| No tags on resource groups | Nobody owns most of the bill | Enforce team and env tags, and use tag inheritance where available |
| Expecting budgets to stop resources | Spend keeps growing after the alert | Wire an action group to tested automation |

---

## 10. Interview Questions on This Topic

Cost questions now show up in most cloud and DevOps interviews, often as a story about a surprise bill.

| Question | What a strong answer includes |
|---|---|
| The Azure bill doubled. How do you investigate? | Daily costs, group by service then resource, compare with the previous month |
| Actual versus amortized cost? | Actual matches the invoice; amortized spreads reservations over the term |
| How do you get warned before overspending? | Budgets with forecast thresholds, anomaly alerts, action groups |
| How do you split cost between teams? | Tags, tag inheritance, subscriptions per team, cost allocation rules |
| Is cost data real time? | No, usually 8 to 24 hours behind, so plan alerts with that delay |

#### A weak answer and a strong one

> I would look at the invoice and ask the teams which resources they created.

> I would open Cost analysis at subscription scope, switch to Daily costs and group by service to find the day and service that jumped, then group by resource to find the exact item. Last time it was an AKS node pool stuck at 24 nodes and 600 GB of debug logs. After the fix I added forecast budgets at 80%, anomaly alerts and team tags, and the next bill dropped from ₹11.8 lakh to ₹6.9 lakh.

The strong answer follows a clear path from total to resource, names the exact views and ends with prevention and a measured result.

---

## 11. Try This Today

Everything here works on a free Azure account and costs nothing. Plan about 30 minutes.

- **Explore:** open Cost Management, pick your subscription scope and look at Accumulated costs, then Daily costs grouped by service.
- **Add a budget:** create a monthly budget of ₹500 with a forecast alert at 80% to your own email.
- **Query it:** save `query.json` from section 4 and run the `az rest` command in Cloud Shell.
- **Check Advisor:** run the `az advisor recommendation list` command and read what it suggests.
- **Tag:** add `team` and `env` tags to a resource group and group a cost view by tag a day later.

---

## 12. Key Takeaways

- Cost Management is free and built into Azure; it shows the spend while the month is still running.
- Scopes decide how much of the bill you see, from the billing account down to a resource group.
- Daily costs and grouping by service and resource find most surprises in minutes.
- Actual cost matches the invoice; amortized cost spreads reservations for fair team views.
- Budgets and anomaly alerts warn you, but they never stop resources on their own.
- Next up is **Billing**, which explains billing accounts, invoices and payment, the other half of Cost Management + Billing.
