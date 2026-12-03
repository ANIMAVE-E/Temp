# Cost Analysis

*Azure › Cost Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-cost-analysis

Harsh was the only platform engineer at an edtech startup in Pune that ran live coding classes for about 40,000 students. The Azure invoice for August was ₹6.2 lakh. The invoice for September was ₹9.8 lakh. On the first Monday of October the CFO forwarded the PDF with one question: "What happened in September, and will it happen again?"

Harsh spent most of two days inside that PDF and a 60,000 row usage file in Excel. The invoice listed meters like "D8s v5" and "Analytics Logs Data Ingestion" but not which team or which project caused them. By Wednesday Harsh had a theory, no proof, and a CFO who was getting impatient. A colleague finally asked, "Did you try Cost analysis with daily granularity, grouped by resource group?" Twenty minutes later the answer was on the screen.

![Map of this topic. A black header node reads Cost Analysis and points to six parts in a dashed box. Scopes and access, who sees which costs, in yellow. Group, filter and tags, slice the bill your way, in yellow. Built in views, daily, service and resource, in white. Query API and exports, costs as data, in white. Actual versus amortized, two ways to count, in white. Interview questions, what they really ask, in grey.](../images/azure-cost-analysis/1796033778541-314612228.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Cost Analysis Actually Is

> 💡 **In one line**
> 
> Cost analysis is the interactive explorer inside Microsoft Cost Management that lets you break your Azure spend down by day, service, resource group, resource, location or tag, so you can explain exactly where money went and spot trends before the invoice arrives.

You open it from the portal under **Cost Management**, then **Cost analysis**. It is free to use. It uses the same usage data as your invoice, with your prices and discounts applied, in your billing currency.

The invoice tells you *how much*. Cost analysis tells you *what, where, when and who*.

> **Note**
> 
> Cost data is not real time. Usage usually shows up in Cost Management within 8 to 24 hours, so today's numbers are always incomplete. Judge a day once the next day is over.

---

## 2. Scopes and Who Can See Costs

Everything in cost analysis starts with a **scope**: the slice of your Azure estate you are looking at. You change it with the scope picker at the top of the page.

| Scope | What you see | Typical role needed |
|---|---|---|
| Billing account | Everything on the agreement, including purchases like reservations | Billing account reader or owner |
| Management group | All subscriptions under that group | Cost Management Reader on the group |
| Subscription | All resource groups in the subscription | Cost Management Reader or Reader |
| Resource group | Only resources in that group | Cost Management Reader or Reader |

The **Cost Management Reader** role is the clean choice for people who only need to see spend. It shows costs without letting them change any resource. Give team leads this role on their own resource group, and they can answer their own cost questions.

---

## 3. The Built In Views

Cost analysis ships with ready views. Each one answers a common question. You can switch between them from the view menu and save your own tweaks as a new view.

| View | Question it answers | When Harsh used it |
|---|---|---|
| Accumulated costs | Where is this month heading, including forecast? | Monthly check against the budget |
| Daily costs | On which day did spend change? | To find the day September jumped |
| Cost by service | Which Azure services cost the most? | To see VMs and Log Analytics on top |
| Cost by resource | Which single resources cost the most? | To name the exact scale set |
| Invoice details | How do the invoice lines map to resources? | To reconcile with finance |

Newer smart views such as **Resources**, **Resource groups** and **Services** also show insights at the top, including cost anomalies that Azure detects automatically at subscription scope. Treat those as hints and confirm them yourself.

Almost every investigation follows the same five moves:

![Five step flow in two rows. Row one: step 1, pick a scope, a subscription or resource group. Step 2, choose a view, such as daily costs. Step 3, group by service, resource group or tag, highlighted in yellow. Row two: step 4, filter to narrow down to the suspect. Step 5, the answer, the resource and the date the spend started, in black.](../images/azure-cost-analysis/1796033779568-712469903.png)

*Scope, view, group, filter. Repeat until one resource and one date are left.*

---

## 4. Actual Cost vs Amortized Cost

At the top of cost analysis there is a metric switch with two options. Picking the wrong one is the most common reason two people get different numbers for the same month.

- **Actual cost:** charges as they hit the bill. A one year reservation paid upfront appears as one large purchase on the day you bought it, and the VMs it covers show zero compute cost.
- **Amortized cost:** spreads upfront purchases evenly across the term and assigns each day's share to the resources that used the reservation. Unused reservation hours show up as their own line.

> 💡 **Which one to use**
> 
> Use actual cost when you match numbers to an invoice or a cash flow. Use amortized cost when you charge teams for what they consumed, because it gives every resource a fair share of the discount instead of one giant purchase line.

Harsh's company had no reservations yet, so both metrics matched.

---

## 5. Group By, Filters and Tags

Grouping splits one bar into coloured parts. Filtering removes everything you do not care about. Together they are the whole skill.

- **Group by:** service name, resource group name, resource, location, meter, pricing model or any tag key.
- **Filter:** keep only the values you pick, for example one resource group or one service.
- **Granularity:** daily or monthly bars, or accumulated for a running total.
- **Save and share:** save a view, download it as CSV, Excel or PNG, or copy a link for a colleague.

Tags are how you turn "Virtual Machines cost ₹4 lakh" into "the search team spent ₹1.1 lakh". Two rules catch people out. First, cost records only carry a tag from the time the tag was applied; tagging a VM today does not relabel last month. Second, many resources inherit nothing by default. The **tag inheritance** setting in Cost Management copies subscription and resource group tags onto usage records.

```bash
az tag update \
  --resource-id "/subscriptions/${SUB_ID}/resourceGroups/rg-loadtest" \
  --operation Merge \
  --tags team=platform env=test owner=harsh
```

*Merge adds these tags to the resource group without removing existing ones. With tag inheritance on, usage inside the group picks them up from then on.*

---

## 6. Getting Cost Data Out: Query API and Exports

For scripts and repeatable reports you want the data itself. There are two routes.

#### The Query API through az rest

The Cost Management Query API returns the same numbers the portal shows. You can call it with `az rest`, which signs the request with your current Azure CLI login. Save the body as `query.json`:

```json
{
  "type": "ActualCost",
  "timeframe": "Custom",
  "timePeriod": {
    "from": "2026-09-01T00:00:00Z",
    "to": "2026-09-30T23:59:59Z"
  },
  "dataset": {
    "granularity": "None",
    "aggregation": {
      "totalCost": { "name": "PreTaxCost", "function": "Sum" }
    },
    "grouping": [
      { "type": "Dimension", "name": "ServiceName" }
    ]
  }
}
```

*Actual cost for September, summed per service. The grouping name can be ServiceName, ResourceGroupName, ResourceId, ResourceLocation and more, or a tag with type TagKey.*

```bash
SUB_ID=$(az account show --query id -o tsv)
az rest --method post \
  --url "https://management.azure.com/subscriptions/${SUB_ID}/providers/Microsoft.CostManagement/query?api-version=2023-11-01" \
  --body @query.json \
  --query "reverse(sort_by(properties.rows, &[0]))[:5]" -o json
```

*The JMESPath query sorts rows by cost, highest first, and keeps the top five.*

Each row is cost, service name and currency. This is the kind of output Harsh got for September; your services and amounts will differ.

```plaintext
[
  [412880.42, "Virtual Machines", "INR"],
  [196412.71, "Log Analytics", "INR"],
  [121306.18, "Azure Database for PostgreSQL", "INR"],
  [88951.90, "Storage", "INR"],
  [61220.34, "Bandwidth", "INR"]
]
```

Change the grouping to `ResourceGroupName` and add a filter on `ServiceName` to see which group the VM spend came from. The API is rate limited, so never call it in a tight loop.

#### Scheduled exports

For bigger analysis, create an export under **Cost Management**, **Exports**. Azure writes your cost details to a storage account on a schedule, daily or monthly, as CSV or Parquet. You can choose the FOCUS format, an open cost data standard, which gives stable column names like `EffectiveCost` and `ServiceName` across clouds.

![Export pipeline in two rows. Row one: usage, meters per resource. Cost Management applies prices, highlighted in yellow. An export runs daily as CSV or Parquet. Row two: the storage account holds a folder per run. Your tools, such as Python or Power BI, read the files. The result is a team report showing cost per team, in black.](../images/azure-cost-analysis/1796033780733-379559103.png)

*Exports turn cost into plain files that any tool can read.*

A short Python script is enough to rank resource groups from a FOCUS export file:

```python
import argparse
import csv
from collections import defaultdict


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("export_csv")
    parser.add_argument("--by", default="x_ResourceGroupName")
    parser.add_argument("--top", type=int, default=5)
    args = parser.parse_args()

    totals = defaultdict(float)
    with open(args.export_csv, newline="", encoding="utf-8-sig") as f:
        for row in csv.DictReader(f):
            key = row.get(args.by) or "(none)"
            totals[key] += float(row.get("EffectiveCost") or 0)

    ranked = sorted(totals.items(), key=lambda kv: kv[1], reverse=True)
    for name, cost in ranked[: args.top]:
        print(f"{name:<28} {cost:>14,.2f}")
    print(f"{'TOTAL':<28} {sum(totals.values()):>14,.2f}")


if __name__ == "__main__":
    main()

```

*Sums EffectiveCost per resource group, or any column you pass with --by, and prints the top five.*

```bash
python3 rank_costs.py part_0_0001.csv --by x_ResourceGroupName
```

```plaintext
rg-prod-classes                  318,402.66
rg-loadtest                      191,240.10
rg-observability                 162,877.35
rg-prod-data                     121,306.18
rg-dev                           111,768.16
TOTAL                            980,113.47
```

The output above comes from Harsh's September export; your groups and amounts will differ. The TOTAL line includes every group, not only the five printed.

---

## 7. Harsh's Bill, Explained Properly

Here is the investigation as Harsh would run it today. It takes about twenty minutes.

1. **Scope:** select the production subscription and set the date range to 1 August to 30 September.
2. **View:** open Daily costs with the Actual cost metric. The bars step up sharply on 9 September and again on 14 September.
3. **Group by resource group:** the 9 September step is all `rg-loadtest`. The 14 September step is `rg-observability`.
4. **Drill into rg-loadtest:** filter to that group and group by resource. A scale set of 12 Standard_D8s_v5 VMs ran for 19 days after a load test, about ₹1.9 lakh.
5. **Drill into rg-observability:** group by meter. Log Analytics data ingestion rose from about 12 GB a day to 40 GB a day after debug logging was left on, about ₹1.4 lakh.
6. **Explain the rest:** about ₹0.3 lakh of normal growth from new students. Together that is the ₹3.6 lakh jump.
7. **Fix and prevent:** delete the scale set, set log level back to info, tag every resource group with `team` and `env`, and save the view as "Daily by RG" for the weekly review.

The CFO got a one page answer with a screenshot of the daily chart, three numbers and the fixes. October closed at ₹6.5 lakh.

---

## 8. Common Myths

**✅ Pros**

- Reality: cost data lags by 8 to 24 hours, so wait for a full day before judging it.
- Reality: cost analysis is free and works on every subscription scope you can read.
- Reality: tags apply to costs only from the time they are added, unless inheritance fills the gap.
- Reality: actual and amortized cost are both correct; they answer different questions.

**❌ Cons**

- Myth: cost analysis shows spend in real time, minute by minute.
- Myth: you need a paid FinOps tool before you can understand an Azure bill.
- Myth: tagging resources today will relabel last month's costs.
- Myth: if two reports show different totals, one of them must be wrong.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Only reading the invoice PDF | You see meters, not owners or dates | Start in cost analysis with daily granularity |
| Mixing actual and amortized | Two people report different totals for one month | Agree on one metric per report and name it |
| Judging today's spend | Numbers look low because data is still arriving | Look at yesterday and earlier |
| No tags on resource groups | Half the bill shows as untagged | Tag groups and turn on tag inheritance |
| Wrong scope selected | Costs look missing or doubled | Check the scope picker before reading any number |
| Polling the Query API in a loop | Requests get throttled | Schedule queries or use exports |

---

## 10. Interview Questions on This Topic

Cost questions now appear in most cloud interviews.

| Question | What a strong answer includes |
|---|---|
| How do you find why an Azure bill went up? | Daily view, group by resource group then resource, filter, find the date |
| Actual vs amortized cost? | Upfront purchases on the day bought versus spread over the term and assigned to resources |
| How do you show cost per team? | Tags, tag inheritance, group by tag, Cost Management Reader for team leads |
| How do you automate cost reports? | Query API with az rest for small pulls, scheduled exports to storage for full data |
| Why don't today's numbers match? | 8 to 24 hour data delay, scope, metric choice |

#### A weak answer and a strong one

> I would open the Azure portal and check the bill to see which service costs the most.

> I start in Cost analysis at subscription scope with daily granularity, so I can see the exact day spend changed. Then I group by resource group, filter to the one that moved and group by resource or meter. Last quarter that found a load test scale set left running for 19 days. After the fix I tagged every resource group, turned on tag inheritance and set up a daily FOCUS export so finance gets cost per team without asking me.

The strong answer shows a method and ends with a real outcome and a prevention step.

---

## 11. Try This Today

This takes about 30 minutes on any subscription you can read, including a free account.

- **Explore:** open Cost Management, Cost analysis, pick Daily costs for the last 30 days and group by resource group.
- **Switch metrics:** flip between Actual cost and Amortized cost and note whether anything changes.
- **Tag:** add `team` and `env` tags to one resource group, then check the next day whether new costs carry them.
- **Query:** save the JSON body above, run the `az rest` command with a timeframe of `MonthToDate`, and compare the total with the portal.
- **Save:** save your favourite view and download it as CSV.

---

## 12. Key Takeaways

- Cost analysis turns the invoice into answers: what, where, when and who.
- Always check the scope and the metric before trusting a number.
- Daily granularity plus group by resource group finds most spikes in minutes.
- Actual cost matches the invoice; amortized cost is fair for charging teams.
- Tags and tag inheritance make cost per team possible, but only from the day they apply.
- Use the Query API for quick automated pulls and exports for full, repeatable analysis.
- Next up is **Reserved Instances**, which shows how to commit to steady VM usage for one or three years and pay much less for it.
