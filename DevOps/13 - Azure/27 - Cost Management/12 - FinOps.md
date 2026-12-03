# FinOps

*Azure › Cost Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-finops

Advik was a platform engineer at a payroll software company in Bengaluru that processed salaries for about 3,000 small and mid sized businesses. Over six months the Azure bill went from ₹18 lakh to ₹31 lakh a month, while customers grew only about 20%. The CFO called a meeting and asked the obvious question: which team is spending this money, and on what?

Advik opened Cost Management and could not answer. About 38% of the spend had no cost center tag at all. The data team blamed the payroll team, the payroll team blamed the new employee app, and finance only saw one big invoice. Over the last few months Advik had bought a reservation, set a budget and rightsized some VMs, but each fix was a one off that nobody else followed up on. What was missing was not another tool. It was a way of working, and that way of working has a name: FinOps.

![Map of this topic. A black header node labelled FinOps points to a dashed box with six parts. What FinOps is, a practice and not a tool, in yellow. Inform, Optimize, Operate, the lifecycle, in yellow. Allocation with tags, using policy and Terraform. Showback and unit cost, using FOCUS data and cost per payslip. Optimize and operate, covering rate, usage and a monthly rhythm. And interview questions, what they really ask, in grey.](../images/azure-finops/1796033867918-700253746.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What FinOps Actually Is

> 💡 **In one line**
> 
> FinOps is a practice where engineering, finance and business teams share responsibility for cloud spend, using timely cost data to make decisions that get the most business value out of every rupee spent on the cloud.

The word comes from finance plus DevOps, and the idea is similar to DevOps. DevOps broke the wall between developers and operations. FinOps breaks the wall between the people who spend cloud money (engineers, with every `terraform apply`) and the people who pay for it (finance).

The framework most companies follow comes from the **FinOps Foundation**, part of the Linux Foundation. Microsoft aligns its own guidance with it and publishes the free, open source **FinOps toolkit**, which includes FinOps hubs, Power BI reports and workbooks for Azure.

> **Note**
> 
> FinOps is not about spending less. It is about spending well. If cost grows 20% while revenue grows 60%, that can be a great result.

---

## 2. Principles and Who Is Involved

The FinOps Foundation lists six principles. In plain words:

- **Teams need to collaborate:** finance, engineering and product work on cost together.
- **Business value drives technology decisions:** judge spend by what it delivers, not only by its size.
- **Everyone takes ownership for their technology usage:** the team that runs a service owns its cost.
- **FinOps data should be accessible, timely and accurate:** daily data, not a surprise at month end.
- **FinOps should be enabled centrally:** a small central team handles shared things like reservations and reports.
- **Take advantage of the variable cost model of the cloud:** scale down, switch off and change sizes freely.

| Persona | What they care about | What they do in FinOps |
|---|---|---|
| Engineering | Performance, reliability, speed | Tag resources, rightsize, fix waste in their services |
| Finance | Forecasts, budgets, accounting | Allocate costs, forecast, approve commitments |
| Product and business | Margins and growth | Set unit cost targets, weigh features against cost |
| Leadership | Overall value and risk | Sponsor the practice and set expectations |
| FinOps practitioner | Making all of this work | Run reports, the monthly review and commitment purchases |

---

## 3. The Lifecycle: Inform, Optimize, Operate

FinOps work moves through three phases again and again.

![FinOps lifecycle from top to bottom. Inform, which means allocate, show and benchmark costs, highlighted in yellow. Optimize, which covers rates and usage. Operate, which covers policies, cadence and ownership. Operate leads to More value per rupee, a lower unit cost, shown in black. A dashed arrow goes from Operate back to Inform because the cycle repeats.](../images/azure-finops/1796033869448-926495956.png)

*Each loop starts from better data than the last one.*

| Phase | Key question | Example on Azure |
|---|---|---|
| Inform | Who spends what, and is it worth it? | Tags, Cost Management, FOCUS exports, showback reports |
| Optimize | How do we pay less for the same value? | Reservations, savings plans, rightsizing, storage tiers, Azure Hybrid Benefit |
| Operate | How do we keep it this way? | Azure Policy, budgets, anomaly alerts, a monthly review |

The Foundation also describes maturity as **Crawl, Walk, Run**. Crawl means basic tagging and monthly reports. Walk means most spend is allocated and teams act on it. Run means automated policies, unit cost targets and forecasts that finance trusts. Advik's company was firmly at Crawl.

---

## 4. Inform: Allocation With Tags

You cannot ask a team to own a cost you cannot show them. Advik agreed a small tag standard with finance: `costCenter`, `owner`, `environment` and `product`. Then it was enforced with Azure Policy, looking up the built in definition by its display name instead of pasting a GUID.

```bash
SUBSCRIPTION_ID=$(az account show --query id --output tsv)
POLICY_ID=$(az policy definition list --query "[?displayName=='Require a tag on resource groups'].name" --output tsv)

az policy assignment create --name require-costcenter-rg --display-name "Require costCenter tag on resource groups" --policy "$POLICY_ID" --scope "/subscriptions/$SUBSCRIPTION_ID" --params '{"tagName": {"value": "costCenter"}}'
```

*New resource groups without a costCenter tag are now denied.*

Policy blocks new mistakes but does not fix old ones. A Resource Graph query listed every existing resource group missing the tag:

```bash
az graph query -q "ResourceContainers | where type =~ 'microsoft.resources/subscriptions/resourcegroups' | where isnull(tags.costCenter) | project name, subscriptionId" --query "data" --output table
```

Turning on **tag inheritance** in Cost Management settings then applies resource group and subscription tags to the cost records of the resources inside them, so one tag per resource group is enough for allocation. In Terraform the team kept tags in one place:

```hcl
locals {
  finops_tags = {
    costCenter  = "cc-payroll-engine"
    owner       = "team-payroll"
    environment = "prod"
    product     = "payroll"
  }
}

resource "azurerm_resource_group" "payroll" {
  name     = "rg-payroll-prod"
  location = "centralindia"
  tags     = local.finops_tags
}

resource "azurerm_service_plan" "payroll_api" {
  name                = "asp-payroll-api-prod"
  resource_group_name = azurerm_resource_group.payroll.name
  location            = azurerm_resource_group.payroll.location
  os_type             = "Linux"
  sku_name            = "P1v3"
  tags                = merge(local.finops_tags, { component = "api" })
}
```

*Validated with terraform validate on azurerm 4.x.*

---

## 5. Showback and Unit Economics

Cost Management can export cost data every day to a storage account. Advik chose the **Cost and usage (FOCUS)** dataset. FOCUS is the FinOps Open Cost and Usage Specification, a common column format across clouds, so columns like `EffectiveCost`, `ServiceName` and `Tags` mean the same thing everywhere. `EffectiveCost` spreads reservation and savings plan purchases over the hours that used them, which makes it the right column for showback.

```python
import csv
import json
import sys
from collections import defaultdict

PAYSLIPS = 1_780_000


def main(path):
    totals = defaultdict(float)
    with open(path, newline="", encoding="utf-8") as f:
        for row in csv.DictReader(f):
            tags = json.loads(row["Tags"] or "{}")
            team = tags.get("costCenter", "untagged")
            totals[team] += float(row["EffectiveCost"])

    grand = sum(totals.values())
    for team, cost in sorted(totals.items(), key=lambda t: -t[1]):
        print(f"{team:<18} Rs {cost:>12,.0f}  {cost / grand:6.1%}")
    print(f"{'total':<18} Rs {grand:>12,.0f}")
    print(f"cost per payslip   Rs {grand / PAYSLIPS:.2f}")


if __name__ == "__main__":
    main(sys.argv[1])
```

*showback.py groups a month of FOCUS rows by costCenter and works out the unit cost.*

Running `python3 showback.py focus-2026-10.csv` on the export from the fourth month of Advik's rollout printed:

```plaintext
cc-payroll-engine  Rs    1,032,000   43.0%
cc-employee-app    Rs      618,000   25.8%
cc-data-platform   Rs      436,000   18.2%
cc-shared-platform Rs      242,000   10.1%
untagged           Rs       72,000    3.0%
total              Rs    2,400,000
cost per payslip   Rs 1.35
```

This is **showback**: each team sees its share. **Chargeback** goes one step further and actually bills that amount to the team's budget. Most companies start with showback.

The last line is the most important. A **unit cost** ties spend to the business. Before FinOps, ₹31 lakh for 14.8 lakh payslips meant about ₹2.09 per payslip. Total spend alone says nothing about whether growth is healthy; cost per payslip does.

---

## 6. Optimize and Operate

Optimization has two levers, and they belong to different people.

| Lever | Examples on Azure | Usually owned by |
|---|---|---|
| Rate optimization | Reservations, savings plans, Azure Hybrid Benefit, dev/test pricing | Central FinOps team with finance |
| Usage optimization | Rightsizing, autoscale, shutting down dev at night, storage tiers, deleting orphaned disks | The engineering team that owns the service |

Commitments should be bought centrally after usage is cleaned up, otherwise you lock in waste for one or three years. Operating means turning all of this into a rhythm.

![Monthly FinOps rhythm in two rows. Top row: a daily FOCUS export to a storage account, a showback report of cost per team, highlighted in yellow, and a monthly review with finance and engineering. Bottom row: actions with owners and due dates, changes shipped as infrastructure as code pull requests, and unit cost tracked in rupees per payslip, shown in black.](../images/azure-finops/1796033870228-211556125.png)

*Data flows in daily; decisions happen once a month; the unit cost shows if it worked.*

Cost Management **anomaly alerts** cover the gaps between reviews by emailing owners when daily spend jumps outside its normal pattern.

---

## 7. Advik's Rollout

1. **Week 1:** agree the four tags and the payslip unit metric with the CFO and team leads.
2. **Week 2:** assign the tag policy, fix old resource groups from the Resource Graph list, turn on tag inheritance.
3. **Week 3:** start the daily FOCUS export and the showback script, shared as a simple report.
4. **Week 4:** first monthly review: each team lead walks through their top three cost lines.
5. **Month 2:** teams act on usage: the data team moves old exports to the Cool tier, the employee app scales to zero at night in dev.
6. **Month 3:** with usage stable, the central team buys a compute savings plan sized to the steady baseline.

> 💡 **What changed**
> 
> By month four untagged spend was down from 38% to 3%, the monthly bill was ₹24 lakh instead of ₹31 lakh, and payslips had grown to 17.8 lakh. Cost per payslip fell from about ₹2.09 to ₹1.35. The CFO stopped asking who was spending money, because every team lead already knew.

---

## 8. Common Myths

**✅ Pros**

- Reality: FinOps is about value; spending more can be right if unit cost falls.
- Reality: it is a shared practice; engineers make most cost decisions every day.
- Reality: tools help, but tags, ownership and a review rhythm come first.
- Reality: small teams can start with tags, one export and a monthly 30 minute review.

**❌ Cons**

- Myth: FinOps means cutting cloud spend as much as possible.
- Myth: FinOps is the finance team's job.
- Myth: buying a cost tool means you are doing FinOps.
- Myth: FinOps only makes sense for huge enterprises.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Buying reservations before cleanup | You commit to waste for one or three years | Rightsize first, then commit to the steady baseline |
| Tagging by hand in the portal | Tags are missed and drift | Tags in IaC plus Azure Policy enforcement |
| Reporting only total spend | Growth looks like waste and waste looks like growth | Track a unit cost such as rupees per payslip |
| Jumping straight to chargeback | Teams argue about shared costs instead of fixing waste | Start with showback and a fair split for shared costs |
| Using billed cost for showback | A big reservation purchase lands on one month and one team | Use EffectiveCost, which amortises commitments |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is FinOps? | Shared ownership of cloud spend across engineering, finance and business, focused on value |
| What are the FinOps lifecycle phases? | Inform, Optimize, Operate, repeated continuously |
| Showback versus chargeback? | Showback reports cost per team; chargeback bills it to their budget |
| What is a unit cost and why track it? | Cost per business unit like an order or payslip; shows efficiency as you grow |
| What is FOCUS? | A common open format for cost data; Azure exports it, EffectiveCost amortises commitments |

#### A weak answer and a strong one

> FinOps is about reducing cloud costs. We used reservations and deleted unused resources to save money.

> FinOps is a practice where engineering, finance and product share ownership of cloud spend. At my last company 38% of the Azure bill was untagged. We enforced a costCenter tag with Azure Policy, exported FOCUS data daily, ran a monthly showback review and tracked cost per payslip. Teams fixed their own waste, then we bought a savings plan for the baseline. Cost per payslip fell from about ₹2.09 to ₹1.35.

The strong answer explains the practice, follows the Inform, Optimize, Operate order and ends with a unit cost result.

---

## 11. Try This Today

All of this works on a free Azure account.

- **Find untagged groups:** run the Resource Graph query above with `az extension add --name resource-graph` installed.
- **Set up an export:** in Cost Management, create a daily export using the Cost and usage (FOCUS) dataset to a storage account.
- **Run the script:** download one export file and run `showback.py` on it, then pick a unit metric for your own project.
- **Explore the toolkit:** read the Microsoft FinOps toolkit documentation and open its Power BI cost summary report.

---

## 12. Key Takeaways

- FinOps is a shared practice that maximises value from cloud spend, not a tool and not just cost cutting.
- The lifecycle is Inform, Optimize, Operate, repeated with better data each time.
- Allocation needs a tag standard, enforced with Azure Policy and kept in IaC.
- Use FOCUS exports, EffectiveCost and a unit cost like rupees per payslip to judge efficiency.
- Clean up usage before buying commitments, and keep a monthly review rhythm; Advik's cost per payslip fell from ₹2.09 to ₹1.35.
- Next up is **Azure Well-Architected Framework**, which looks at cost alongside reliability, security, operations and performance as five pillars of one design review.
