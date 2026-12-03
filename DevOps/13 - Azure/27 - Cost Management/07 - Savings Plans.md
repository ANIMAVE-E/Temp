# Savings Plans

*Azure › Cost Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-savings-plans

Vanya was the DevOps lead at a B2B SaaS company in Hyderabad. Their Azure compute bill was about ₹9 lakh a month, spread across Linux VMs, two AKS clusters, a few App Service Premium v3 apps, Azure Functions on the Premium plan and some new Azure Container Apps. Most of it ran in Central India, with a disaster recovery copy in South India.

Finance wanted ₹2 lakh a month back. Reservations looked like the obvious answer, but Vanya had a problem. The team was halfway through moving VMs from Dsv5 to the newer Dasv6 series, and two services were leaving VMs for Container Apps next quarter. Any reservation bought for today's VM sizes would be half empty in six months. Vanya needed a discount that would follow the compute wherever it moved.

![Map of this topic. A black header node reads Savings Plans and points to six parts. Hourly commitment, spend, not machines. What it covers, VMs, App Service and Azure Container Apps. Order of benefits, reservations go first. Sizing it, the floor at plan rates. Buying and checking, Vanya's first month. And interview questions, what they ask.](../images/azure-savings-plans/1796033783044-296548001.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Savings Plan Is

> 💡 **In one line**
> 
> An Azure savings plan for compute is a 1 year or 3 year commitment to spend a fixed amount every hour on eligible compute, in return for lower prices on that compute across VM series, regions and several services.

With a reservation you promise to run a specific thing: this VM series, in this region. With a savings plan you promise to spend money: for example the equivalent of ₹650 every hour, on any eligible compute. Azure then prices that usage at savings plan rates, which are lower than pay as you go, until your hourly commitment is used up.

Microsoft advertises savings of up to 65% compared with pay as you go. The real number depends on the service, series, region and term. Depending on your billing agreement, the portal may show the commitment in US dollars rather than rupees.

> A reservation follows a machine. A savings plan follows your money.

---

## 2. What It Covers and What It Does Not

| Covered | Not covered |
|---|---|
| Most VM series in any region, including AKS nodes | Spot VMs |
| Azure Dedicated Host | Software licences such as Windows and SQL Server |
| Azure Container Instances | Storage, including managed disks |
| App Service Premium v3 and Isolated v2 | Networking and bandwidth |
| Azure Functions Premium plan | Databases such as Azure SQL and Cosmos DB |
| Azure Container Apps | App Service Basic and Standard tiers |

Because AKS worker nodes are ordinary VMs underneath, a savings plan covers them automatically. Databases are the big gap: the compute plan does not touch Azure SQL, Cosmos DB or the PostgreSQL and MySQL flexible servers, so those still need reservations for a commitment discount.

---

## 3. How Each Hour Is Billed

Every hour, Azure applies your discounts in a fixed order. Understanding this order is the key to sizing both reservations and savings plans together.

![Billing order for one hour, top to bottom. Usage in one hour, VMs, containers and apps. Then Reservations first, matching usage covered. Then Savings plan next, biggest discount first, highlighted in yellow. From the savings plan two outcomes branch: Pay as you go, whatever is left over. And Unused commitment, lost for that hour, in grey.](../images/azure-savings-plans/1796033784273-142456982.png)

*Reservations apply first, then the savings plan, then pay as you go.*

- **Reservations first:** any usage that matches a reservation is covered by it and never touches the savings plan.
- **Savings plan next:** remaining eligible usage is priced at savings plan rates and drawn from the hourly commitment, starting with the usage that gets the biggest percentage discount.
- **Pay as you go:** once the commitment for that hour is spent, the rest is billed at normal prices.
- **Unused commitment:** if eligible usage at plan rates is less than the commitment, the gap is still charged and does not carry over.

A worked example with Vanya's numbers: the commitment is ₹650 an hour. At 3 AM the eligible usage at plan rates is ₹700, so ₹650 is covered and ₹50 worth of usage spills to pay as you go at its full price. At 2 PM it is ₹900 at plan rates, so more spills over. The plan is fully used every hour, which is exactly what you want.

> **Note**
> 
> The commitment is measured at the discounted plan rates, not at pay as you go prices. ₹650 of commitment covers usage that would have cost roughly ₹1,000 at pay as you go if the blended discount is 35%.

---

## 4. Savings Plan or Reservation?

|  | Reservation | Savings plan for compute |
|---|---|---|
| You commit to | A resource type, size family and region | An hourly spend on eligible compute |
| Discount | Higher | Lower, but still large |
| Changes VM series or region | Not covered | Covered |
| Moves to Container Apps or App Service | Not covered | Covered |
| Databases and storage | Available for many | Not available |
| Cancel, exchange or refund | Possible within limits | Not possible |
| Scope options | Resource group, subscription, management group, shared | The same four |

Most mature teams use both. Reservations take the part of the estate that will not change, such as databases and a stable VM pool. The savings plan sits on top and catches compute that is moving.

---

## 5. Sizing the Commitment

Azure shows savings plan recommendations in Cost Management and Azure Advisor, based on your hourly usage over the last 7, 30 or 60 days. Read them, but also check the floor yourself, because a recommendation cannot know about a migration you have planned.

![Sizing steps. Top row, left to right: Export 60 days, cost details CSV. Keep eligible compute, on demand rows only. Find the floor, lowest hourly spend, in yellow. Second row: Convert to plan rates, apply the discount, in yellow. Then Commit just below, about 95% of the floor, in black.](../images/azure-savings-plans/1796033785323-435826539.png)

*Commit to the floor you are sure about, measured at plan rates.*

Vanya exported 60 days of cost details from Cost Management as a CSV and ran this script on it.

```python
import csv
import statistics
import sys
from collections import defaultdict

ELIGIBLE = {
    "Virtual Machines",
    "Container Instances",
    "Azure App Service",
    "Functions",
    "Azure Container Apps",
}

daily = defaultdict(float)
with open(sys.argv[1], newline="", encoding="utf-8-sig") as f:
    for row in csv.DictReader(f):
        if row["meterCategory"] in ELIGIBLE and row["pricingModel"] == "OnDemand":
            daily[row["date"]] += float(row["costInBillingCurrency"])

hourly = sorted(v / 24 for v in daily.values())
print(f"days analysed : {len(hourly)}")
print(f"lowest hour   : {hourly[0]:,.0f}")
print(f"10th pct hour : {hourly[len(hourly) // 10]:,.0f}")
print(f"median hour   : {statistics.median(hourly):,.0f}")
```

*floor.py: sums on demand spend on eligible compute per day, then shows the average hourly spend for the quietest days.*

```bash
python3 floor.py cost-details-60d.csv
```

```plaintext
days analysed : 60
lowest hour   : 1,052
10th pct hour : 1,088
median hour   : 1,174
```

These are pay as you go rupees per hour. Daily averages hide dips inside a day, so this is a sanity check next to the hourly recommendation, not a replacement for it. The filter is also a little generous, because App Service Basic and Standard plans share the Azure App Service category but are not eligible.

1. Take the floor: ₹1,052 an hour at pay as you go.
2. Convert to plan rates with an example blended 1 year discount of 35%: ₹1,052 x 0.65 is about ₹684.
3. Commit a little below that, about 95%, to absorb quiet hours: ₹650 an hour.
4. Monthly cost of the commitment: ₹650 x 730 hours is ₹4,74,500.
5. Usage it covers at pay as you go prices: about ₹1,000 x 730, or ₹7,30,000. The monthly saving is about ₹2,55,500.

---

## 6. Buying and Checking a Savings Plan

You buy a savings plan in the Azure portal: search for *Savings plans*, choose *Add*, then pick the billing subscription, scope, term, billing frequency and hourly commitment. You need a role such as Owner or Savings plan purchaser, and your billing administrator must allow purchases. Pick **Shared** scope unless you need chargeback per team, and decide on auto renew so the discount does not end silently after the term.

After purchase, you can read your plans through the Azure Resource Manager API with `az rest`, which needs no extra extension.

```bash
az rest --method get \
  --url "https://management.azure.com/providers/Microsoft.BillingBenefits/savingsPlans?api-version=2022-11-01" \
  --query "value[].{Name:properties.displayName, Term:properties.term, Scope:properties.appliedScopeType, State:properties.displayProvisioningState}" \
  --output table
```

*List every savings plan you can see, with its term, scope and state.*

```plaintext
Name             Term    Scope    State
---------------  ------  -------  ---------
sp-compute-2026  P1Y     Shared   Succeeded
```

```bash
az rest --method get \
  --url "https://management.azure.com/providers/Microsoft.BillingBenefits/savingsPlans?api-version=2022-11-01" \
  --query "value[0].properties.utilization.aggregates" --output table
```

*Utilization of the first plan over the last 1, 7 and 30 days.*

```plaintext
Grain    GrainUnit    Value    ValueUnit
-------  -----------  -------  ----------
1.0      days         100.0    percentage
7.0      days         99.6     percentage
30.0     days         99.1     percentage
```

In Cost analysis, switch to **Amortized cost** and group by *Pricing model* to see how much usage was covered by `SavingsPlan`. Wasted commitment appears with the charge type `UnusedSavingsPlan`. If that line grows, your commitment is too high for your current usage.

---

## 7. Vanya's Plan, Done Properly

1. **Reserve what will not move:** 1 year reservations for the Azure SQL vCores and the six VMs running a licensed vendor appliance that stays on Dsv5.
2. **Measure the rest:** 60 days of on demand eligible compute, quietest hour about ₹1,052.
3. **Commit below the floor:** ₹650 an hour at plan rates, 1 year term, shared scope, monthly billing.
4. **Turn on auto renew** and a calendar reminder 30 days before expiry to resize the commitment.
5. **Check weekly for a month:** utilization stayed above 99% while VMs moved to Dasv6 and two services moved to Container Apps.

The first full month showed the commitment fully used, the reservations near 100% and the compute bill down by about ₹2.5 lakh. The migration to Dasv6 and Container Apps went ahead without anyone asking finance for permission, because the discount simply followed the new compute.

> 💡 **Why it worked**
> 
> Vanya did not try to predict which VM sizes would exist next year. Vanya committed only to a level of spending that had never dropped in 60 days, measured at plan rates, and let Azure match it to whatever compute was running each hour.

---

## 8. Myths and Mistakes

**✅ Pros**

- Reality: a savings plan covers compute across VM series, regions and several services.
- Reality: reservations are applied first, so the two work well together.
- Reality: the commitment is measured at discounted plan rates.
- Reality: committing slightly below your floor keeps utilization near 100%.

**❌ Cons**

- Myth: a savings plan only works for one VM size, like a reservation.
- Myth: you must choose either reservations or a savings plan, never both.
- Myth: the hourly commitment equals your pay as you go hourly bill.
- Myth: commit to your average spend to save the most.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Sizing at pay as you go prices | Commitment is far too high and goes unused at night | Convert the floor to plan rates first |
| Committing to average spend | Quiet hours waste commitment every day | Commit to the floor, not the average |
| Expecting databases to be covered | Azure SQL stays at full price | Use reservations for databases |
| Buying 3 years before a big platform change | No refunds or exchanges if usage falls | Start with 1 year and a smaller commitment |
| Forgetting the expiry date | Prices jump back to pay as you go overnight | Auto renew plus a 30 day review |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does a savings plan differ from a reservation? | Hourly spend versus specific family and region, flexibility versus discount |
| In what order are discounts applied? | Reservations, then savings plan by biggest discount, then pay as you go |
| How do you size the commitment? | Floor of eligible hourly usage, converted to plan rates, a little below it |
| What does a compute savings plan not cover? | Spot, licences, storage, networking, databases |
| Can you cancel a savings plan? | No, so start small; compute reservations can be traded in for one |

#### A weak answer and a strong one

> A savings plan is like a reservation but more flexible, so it is always the better choice.

> A savings plan is a 1 or 3 year hourly spend commitment on eligible compute. Reservations apply first, then the plan prices the remaining usage at plan rates starting with the biggest discount. I size it from the floor of eligible usage at plan rates and keep reservations for databases and fixed VM pools. In my last role a ₹650 an hour plan stayed above 99% used while we moved VMs to a new series and into Container Apps.

---

## 10. Try This Today

- **Open Cost Management:** on any subscription, including a free account, and find the savings plan recommendations page. Note the suggested hourly commitment and lookback period.
- **Export cost details:** for the last 30 days as a CSV from Cost Management, then run `floor.py` from section 5 on it.
- **Do the maths:** convert the lowest hour to plan rates using a 30% example discount, then commit at 95% of that on paper.
- **Run the az rest command:** from section 6. An empty table simply means you have no savings plans yet, and nothing is bought.

---

## 11. Key Takeaways

- A savings plan for compute is a 1 or 3 year hourly spend commitment, not a commitment to a VM size or region.
- It covers most VMs, AKS nodes, Container Instances, Container Apps, Functions Premium and App Service Premium v3 and Isolated v2.
- Reservations apply first, then the savings plan, then pay as you go; unused commitment is lost each hour.
- Size the commitment from the floor of eligible usage, measured at plan rates, and stay a little below it.
- Savings plans cannot be cancelled or exchanged, so start with a smaller commitment and grow it.
- Next up is **Resource Optimization**, which cuts the usage itself by right sizing, shutting down and cleaning up resources before you commit to anything.
