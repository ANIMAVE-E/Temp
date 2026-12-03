# Budgets

*Azure › Cost Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-budgets

Yuvan was the DevOps engineer at an HR software company in Chennai. Four teams shared one Azure subscription that normally cost about ₹9 lakh a month. Nobody owned a number. Each team assumed someone else was watching the bill, and the finance team only looked at the invoice when it arrived.

In October the invoice came to ₹12.1 lakh. The cause turned out to be two `Standard_NC24ads_A100_v4` GPU VMs that a data science intern had started for an experiment and forgot about. They ran for 21 days and cost about ₹3.1 lakh. The intern had done nothing wrong; nobody had told them what the team could spend. The CTO gave Yuvan a clear brief: every team gets a monthly number, every team hears when it is in danger, and dev machines should not be able to run up a bill like that again.

![Map of this topic. A black header node reads Budgets and points to six parts in a dashed box. What a budget is, amount, period and scope, in yellow. Scopes and filters, resource group, tag and service, in yellow. Reset and dates, monthly, quarterly and yearly, in white. CLI and Terraform, budgets as code, in white. Budgets that act, a runbook stops dev VMs, in white. Interview questions, what they really ask, in grey.](../images/azure-budgets/1796034149482-176434189.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Azure Budget Is

> 💡 **In one line**
> 
> An Azure budget is a spending limit you set in Microsoft Cost Management for a scope such as a subscription or resource group, with a reset period and one or more thresholds that notify people, or trigger automation, when actual or forecasted cost crosses them.

You create budgets under **Cost Management**, then **Budgets**, or from the CLI, REST API, Bicep or Terraform. They are free. Azure checks each budget against your cost data, which arrives 8 to 24 hours after usage, so a budget reacts within about a day, not within minutes.

> **Note**
> 
> A budget never blocks spending on its own. Azure keeps running and billing every resource after a budget is crossed. A budget is a tripwire that tells people, and optionally starts automation that you build.

---

## 2. The Parts of a Budget

| Setting | What it means | Yuvan's choice for the data team |
|---|---|---|
| Scope | Where the budget looks: billing account down to a resource group | The shared subscription |
| Filter | Narrows the scope by resource group, tag, service, location and more | Tag `team=data` |
| Amount | The limit in your billing currency | ₹2.5 lakh |
| Reset period | Monthly, Quarterly or Annually, or billing month, quarter or year on some agreements | Monthly |
| Start and end date | Start is the first of a month; end decides when the budget expires | 1 December 2026 to 30 November 2029 |
| Alert conditions | Up to five, each a % plus Actual or Forecasted | Forecasted 90%, Actual 100% |
| Recipients | Emails, roles at the scope, or action groups | Team lead list, platform team, Owner role |

The amount should come from data, not hope. Open cost analysis, look at the last three months for the scope, and set the budget a little above a normal month. A budget that fires every month gets ignored. A budget nobody could ever reach protects nothing.

---

## 3. Scopes, Filters and Who Can Create Them

Budgets can live at a billing account, billing profile, management group, subscription or resource group, and at department or enrollment scope on an Enterprise Agreement. Budgets at subscription and resource group scope are the only ones that can trigger action groups.

- **To create or change:** Owner, Contributor or Cost Management Contributor at that scope.
- **To view:** Reader or Cost Management Reader at that scope.
- **Filters:** a budget on the subscription with a tag filter tracks only that team's tagged resources, even though they sit next to everyone else's.

Yuvan used one budget for the whole subscription plus one per team, filtered by the `team` tag:

![Budget hierarchy. At the top, in black, a subscription budget of ₹12 lakh that catches everything. Below it three team budgets on the same subscription: payroll team filtered by tag team=payroll at ₹4 lakh, in white. Data team filtered by tag team=data at ₹2.5 lakh, in yellow. Platform team filtered by tag team=platform at ₹3 lakh, in white.](../images/azure-budgets/1796034150646-509372056.png)

*Team budgets give ownership. The subscription budget catches untagged spend that no team budget sees.*

The top budget matters more than it looks. A tag filter only counts tagged cost, so an untagged VM is invisible to every team budget. The subscription budget still sees it.

---

## 4. Creating a Budget From the CLI

The Azure CLI can create a simple budget with `az consumption budget create`. This command is still marked preview and does not add notification thresholds, so it suits quick budgets that you then finish in the portal or manage in Terraform.

```bash
az consumption budget create \
  --budget-name budget-rg-data-science \
  --resource-group rg-data-science \
  --amount 250000 \
  --category cost \
  --time-grain monthly \
  --start-date 2026-12-01 \
  --end-date 2029-11-30
```

*A ₹2.5 lakh monthly cost budget on one resource group. The amount is in the billing currency.*

```bash
az consumption budget show \
  --budget-name budget-rg-data-science \
  --resource-group rg-data-science \
  --query "{amount:amount, spent:currentSpend.amount, unit:currentSpend.unit, grain:timeGrain}" -o json
```

Midway through December the output looks like this; your amounts will differ.

```plaintext
{
  "amount": "250000",
  "grain": "Monthly",
  "spent": "118406.37",
  "unit": "INR"
}
```

---

## 5. Budgets as Code With Terraform

Clicking budgets together works for one team. For many teams, or many subscriptions, Yuvan put them in Terraform with the `azurerm` provider version 4. Adding a team is now a one line pull request.

```hcl
data "azurerm_subscription" "current" {}

locals {
  team_budgets = {
    payroll  = 400000
    data     = 250000
    platform = 300000
  }
}

resource "azurerm_consumption_budget_subscription" "team" {
  for_each        = local.team_budgets
  name            = "budget-team-${each.key}"
  subscription_id = data.azurerm_subscription.current.id
  amount          = each.value
  time_grain      = "Monthly"

  time_period {
    start_date = "2026-12-01T00:00:00Z"
    end_date   = "2029-11-30T00:00:00Z"
  }

  filter {
    tag {
      name   = "team"
      values = [each.key]
    }
  }

  notification {
    enabled        = true
    threshold      = 90
    operator       = "GreaterThanOrEqualTo"
    threshold_type = "Forecasted"
    contact_emails = ["${each.key}-leads@example.in"]
  }

  notification {
    enabled        = true
    threshold      = 100
    operator       = "GreaterThanOrEqualTo"
    threshold_type = "Actual"
    contact_emails = ["${each.key}-leads@example.in", "platform@example.in"]
    contact_roles  = ["Owner"]
  }
}
```

*One budget per team on the shared subscription, each filtered by its team tag, with a forecasted warning and an actual 100% alert.*

- **for_each:** creates three budgets from the map, named budget-team-payroll and so on.
- **filter tag:** only costs carrying `team=<name>` count towards that budget.
- **Forecasted 90%:** warns the team lead early in the month if the trend is heading over.
- **contact_roles Owner:** also emails everyone with the Owner role on the subscription at 100%.
- **end_date:** set it years ahead, because an expired budget silently stops alerting.

```plaintext
Plan: 3 to add, 0 to change, 0 to destroy.
```

---

## 6. Budgets That Act

Emails fix most problems, but dev and test spend often happens at night when nobody reads email. For those scopes Yuvan made the budget act.

![A budget that acts, in two rows. Row one: dev spend reaches 100%. The budget fires on its actual threshold, highlighted in yellow. The action group runs its runbook action. Row two: an Azure Automation runbook signs in with a managed identity, highlighted in yellow. VMs tagged autoshutdown are deallocated, in black.](../images/azure-budgets/1796034151806-648131852.png)

*The budget only signals. The action group and runbook do the work.*

1. Create an Azure Automation account with a system assigned managed identity and give it the Virtual Machine Contributor role on the dev subscription.
2. Import the PowerShell runbook below and publish it.
3. Create an action group with an **Automation Runbook** action that points at the runbook.
4. On the dev budget, set an Actual 100% condition that uses that action group.

```powershell
param([object]$WebhookData)

Connect-AzAccount -Identity | Out-Null

$vms = Get-AzVM -Status | Where-Object {
    $_.Tags -and $_.Tags['autoshutdown'] -eq 'true' -and $_.PowerState -eq 'VM running'
}

foreach ($vm in $vms) {
    Stop-AzVM -ResourceGroupName $vm.ResourceGroupName -Name $vm.Name -Force -NoWait | Out-Null
    Write-Output "Deallocating $($vm.Name) in $($vm.ResourceGroupName)"
}
```

*Stop-AzVM deallocates by default, which stops compute billing. Only running VMs tagged autoshutdown=true are touched.*

When it runs, the job output in the Automation account looks like this:

```plaintext
Deallocating vm-ds-a100-01 in rg-data-science
Deallocating vm-ds-a100-02 in rg-data-science
Deallocating vm-qa-api-03 in rg-qa
```

> 💡 **Why a tag and not every VM**
> 
> A runbook that stops every VM in a subscription will one day stop something important. Making teams opt in with a tag keeps the blast radius small, and anyone can see from the portal which machines the budget is allowed to stop.

---

## 7. Yuvan's Rollout, Step by Step

1. **Measure:** three months of cost analysis per team showed normal months of ₹3.6 lakh, ₹2.1 lakh and ₹2.7 lakh.
2. **Tag:** every resource group got a `team` tag, with tag inheritance turned on so usage records carry it.
3. **Set amounts:** a little above normal: ₹4 lakh, ₹2.5 lakh and ₹3 lakh, plus ₹12 lakh for the whole subscription.
4. **Write Terraform:** the team budgets above, reviewed by each team lead in the pull request.
5. **Add the safety net:** the runbook budget on the dev resource groups, with GPU VMs tagged `autoshutdown=true`.
6. **Review monthly:** any budget that fired gets a two line note on why and whether the amount should change.

In January the data team started another GPU experiment. On day 9 the forecasted alert told the team lead the month would end at ₹3.4 lakh. The team planned around it, and when an idle VM was forgotten over a weekend, the runbook deallocated it the next morning. The month closed at ₹2.6 lakh, and the whole subscription at ₹9.3 lakh.

---

## 8. Common Myths

**✅ Pros**

- Reality: a budget notifies; only automation you add can stop resources.
- Reality: budgets react within about a day because cost data lags usage.
- Reality: tag filtered budgets miss untagged spend, so keep a scope wide budget too.
- Reality: budgets are free, so there is no reason to skip them.

**❌ Cons**

- Myth: setting a budget caps your Azure bill at that amount.
- Myth: a budget alert arrives the minute a threshold is crossed.
- Myth: team budgets add up to complete coverage of the subscription.
- Myth: budgets are an extra paid feature of Cost Management.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Guessing the amount | Budget fires every month or never | Base it on the last three months |
| Only tag filtered budgets | Untagged resources escape every budget | Add a subscription wide budget |
| Short end date | Budget expires and alerts stop silently | Set end dates years ahead and review them |
| One person as recipient | Alerts vanish when they leave | Use a team list or an action group |
| Runbook stops every VM | Production goes down at month end | Only touch VMs tagged to opt in |
| No forecasted condition | You learn after the money is spent | Add a forecasted threshold below 100% |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Does an Azure budget stop spending? | No; it notifies, and action groups can trigger automation |
| How do you give each team its own budget? | Tags or resource groups, filtered budgets, plus a scope wide one |
| Actual vs forecasted conditions? | Spent so far versus predicted for the period; forecasted warns earlier |
| How do you pick the amount? | From recent cost analysis, slightly above a normal period |
| How do you auto stop dev VMs on overspend? | Budget, action group, Automation runbook with managed identity, opt in tag |

#### A weak answer and a strong one

> I would set a budget on the subscription so Azure does not let us spend more than that.

> A budget does not cap spend; it notifies. I set one budget on the subscription to catch everything, then one per team filtered by a team tag, with amounts from the last three months. Each has a forecasted condition at 90% and an actual one at 100%, managed in Terraform. On dev scopes the 100% condition calls an action group that runs an Automation runbook, which deallocates VMs tagged autoshutdown=true. That stopped a forgotten GPU VM within a day at my last company.

---

## 11. Try This Today

This takes about 20 minutes and is free.

- **Look first:** open cost analysis for your subscription and note the last three monthly totals.
- **Create:** add a monthly budget slightly above that number with forecasted 90% and actual 100% conditions to your own email.
- **Filter:** tag one resource group with `team=lab` and create a second budget filtered on that tag.
- **CLI:** run the `az consumption budget show` command above against your budget and compare the spent amount with the portal.
- **Stretch:** write the Terraform for both budgets and run `terraform validate`.

---

## 12. Key Takeaways

- A budget is an amount, a reset period and a scope, with up to five thresholds.
- Budgets notify; they never stop resources on their own.
- Use a scope wide budget plus filtered team budgets so untagged spend is still caught.
- Set amounts from real history and end dates far in the future.
- Action groups and Automation runbooks turn a budget into a safety net for dev spend.
- Next up is **Cost Alerts**, which covers every alert type in Cost Management and how to get them to the right people quickly.
