# Reserved Instances

*Azure › Cost Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-reserved-instances

Samar ran the platform team at an edtech company in Pune. The product served live classes to about 2 lakh students, and the backend sat on 18 Standard_D4s_v5 Linux VMs in the Central India region. They had run 24 hours a day for 14 months straight. At an example rate of ₹16 an hour each, those VMs alone cost about ₹2.1 lakh every month, and nobody had ever asked whether that price was negotiable.

Then the finance head sent a short message: cut ₹60,000 a month from the Azure bill without slowing the app. Samar knew the word "reservation" but was nervous about it. A year earlier a teammate had bought a 3 year reservation for four E8s_v5 VMs used by a reporting job. Two months later the job moved to Databricks, and the reservation sat at 0% utilization for five months, quietly charging the company for machines that no longer existed. Samar did not want to repeat that.

![Map of this topic. A black header node reads Reserved Instances and points to six parts. Hourly discount, use it or lose it. What you can reserve, VMs, SQL and Cosmos DB. Scope and flexibility, where it lands. Finding candidates, Advisor and the CLI. Utilization, Samar's 98% month. And interview questions, what they ask.](../images/azure-reserved-instances/1796033617346-883264682.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Reservation Actually Is

> 💡 **In one line**
> 
> An Azure Reservation is a 1 year or 3 year commitment to a specific resource type, size family and region, in return for a large discount on that resource's pay as you go price, applied automatically every hour to matching usage.

Azure calls the feature **Azure Reservations**. For virtual machines the product is often called **Reserved VM Instances**, which is where the common name Reserved Instances comes from. You are not buying a server. You are buying a discount. Your VMs keep running exactly as before; only the bill changes.

Microsoft advertises savings of up to 72% on VMs compared with pay as you go, and more with Azure Hybrid Benefit. Real discounts depend on series, region and term, so check your exact SKU.

---

## 2. How the Discount Is Applied Every Hour

A reservation is not tied to a particular VM. Every hour, Azure looks at running VMs inside the reservation's scope, finds those matching the size family and region, and applies the reserved hours to them.

![How a reservation is applied. Top row, left to right: a black node, Reservation, 16 x D4s_v5. Then Scope check, shared, subscription or resource group. Then Hourly match, running VMs, in yellow. From the hourly match three results branch out on the second row: Covered hours, compute at zero, in yellow. Extra VMs, pay as you go. And Idle hours, lost with no carry over, in grey.](../images/azure-reserved-instances/1796033618562-214558444.png)

*Each hour stands alone. Covered hours are free of compute charge, extras pay full price and idle hours are wasted.*

- **Covered hours:** if 16 matching VMs run in an hour, all 16 get the reserved rate and their compute line shows zero.
- **Extra VMs:** if 20 run, 16 are covered and the other 4 are charged at the normal pay as you go rate.
- **Idle hours:** if only 12 run, the 4 unused reserved hours for that hour are gone. They do not roll over to the next hour.

The reservation covers only the compute part of the VM. Managed disks, bandwidth, public IPs and any Windows or SQL Server licence are billed separately, unless you use Azure Hybrid Benefit for the licence.

---

## 3. What You Can Reserve and How It Compares

Reservations exist for many services, not only VMs. Here are the common ones, then a comparison with other ways to pay.

| Service | What the reservation covers |
|---|---|
| Virtual Machines | Compute for a VM size family in one region |
| Azure SQL Database and SQL Managed Instance | vCores in the provisioned compute tier |
| Azure Cosmos DB | Provisioned throughput in RU/s |
| App Service | Premium v3 and Isolated v2 instances |
| Azure Database for PostgreSQL and MySQL | vCores for flexible server compute |
| Storage | Blob and Azure Files capacity in fixed blocks |

|  | Pay as you go | Reservation | Savings plan for compute | Spot VMs |
|---|---|---|---|---|
| Commitment | None | 1 or 3 years, specific family and region | 1 or 3 years, hourly spend | None |
| Typical discount | 0% | Highest | Lower than reservation | Very high, varies |
| Flexibility | Total | Size flexibility inside one series | Any eligible compute, any region | Can be evicted any time |
| Can cancel or exchange | Not needed | Yes, with limits | No | Not needed |
| Best for | Spiky or short work | Steady 24x7 baseline | Steady spend that changes shape | Batch jobs that can restart |

---

## 4. Scope, Size Flexibility and Payment

#### Scope decides where the discount can land

| Scope | Discount applies to | When to use it |
|---|---|---|
| Single resource group | Matching VMs in one resource group | One team pays for its own reservation |
| Single subscription | Matching VMs in one subscription | Chargeback per subscription |
| Management group | Subscriptions under that management group | A business unit with several subscriptions |
| Shared | All subscriptions in the billing context (EA enrollment or MCA billing profile) | Highest utilization, the safe default |

Shared scope gives the reservation the most places to find matching VMs, so utilization stays high. You can change scope later for free.

#### Instance size flexibility

For VM reservations, instance size flexibility is on by default. The reservation applies across sizes in the same series group using a ratio. In the DSv5 group the ratios look like this:

| Size | vCPUs | Ratio | What 1 reserved D4s_v5 can cover |
|---|---|---|---|
| Standard_D2s_v5 | 2 | 1 | Two D2s_v5 VMs |
| Standard_D4s_v5 | 4 | 2 | One D4s_v5 VM |
| Standard_D8s_v5 | 8 | 4 | Half of one D8s_v5 VM |
| Standard_D16s_v5 | 16 | 8 | A quarter of one D16s_v5 VM |

Flexibility works inside a series only. A DSv5 reservation does not cover a Dsv6, an Esv5 or a B series VM, and it never moves to another region.

#### Payment

You can pay upfront or monthly, and monthly usually costs nothing extra. The buyer needs the Owner or Reservation Purchaser role, and a billing administrator can turn purchases off for the billing account.

---

## 5. Finding What to Reserve

Never guess. Look at what actually ran over the last 30 to 60 days. Azure Advisor does this and lists reservation recommendations with other cost advice.

```bash
az advisor recommendation list --category Cost \
  --query "[].{Impact:impact, Resource:impactedValue, Problem:shortDescription.problem}" \
  --output table
```

*List cost recommendations from Azure Advisor. `--query` keeps only three useful fields.*

On Samar's subscription the output looked like this; your rows will differ.

```plaintext
Impact    Resource                          Problem
--------  --------------------------------  ------------------------------------------------------------------------
High      ReservedInstance                  Buy virtual machine reserved instances to save money over pay-as-you-go costs
Medium    vm-report-01                      Right-size or shutdown underutilized virtual machines
Low       pip-old-gateway                   Delete unassociated public IP addresses to save money
```

Next, confirm the SKU is offered for reservation in your region. The reservation commands live in a CLI extension.

```bash
az extension add --name reservation
SUB=$(az account show --query id -o tsv)
az reservations catalog show --subscription-id "$SUB" \
  --reserved-resource-type VirtualMachines --location centralindia \
  --query "[?name=='Standard_D4s_v5'].{Sku:name, Terms:join(',', terms)}" --output table
```

*Read the reservation catalog for Central India and filter it to one VM size.*

```plaintext
Sku              Terms
---------------  -------
Standard_D4s_v5  P1Y,P3Y
```

`P1Y` and `P3Y` are ISO 8601 durations for one and three years.

---

## 6. Buying and Watching Utilization With the CLI

A purchase is two steps. `calculate` returns a price quote and an order ID without buying anything. `purchase` uses that order ID to place the order.

```bash
az reservations reservation-order calculate \
  --reserved-resource-type VirtualMachines \
  --sku Standard_D4s_v5 \
  --location centralindia \
  --quantity 16 \
  --term P1Y \
  --billing-plan Monthly \
  --applied-scope-type Shared \
  --billing-scope "/subscriptions/$SUB" \
  --display-name ri-d4sv5-api-2026 \
  --instance-flexibility On \
  --query "properties.{OrderId:reservationOrderId, Total:billingCurrencyTotal.amount, Currency:billingCurrencyTotal.currencyCode}" \
  --output table
```

*Get a quote for 16 reserved D4s_v5 VMs for one year, paid monthly, with shared scope.*

```plaintext
OrderId                               Total      Currency
------------------------------------  ---------  ----------
7f3c2a91-4b6e-4d1f-9a0c-2e8b5d7f1c44  1345536.0  INR
```

The total is for the full year. Running `purchase` with the same flags plus `--reservation-order-id` places the real order. Many teams do the final purchase in the portal under *Reservations* so a second person can review it.

#### Check utilization every month

```bash
ORDER=7f3c2a91-4b6e-4d1f-9a0c-2e8b5d7f1c44
az consumption reservation summary list --grain monthly \
  --reservation-order-id "$ORDER" \
  --start-date 2026-10-01 --end-date 2026-10-31 \
  --query "[].{Month:usageDate, AvgPct:avgUtilizationPercentage, Reserved:reservedHours, Used:usedHours}" \
  --output table
```

*Monthly utilization for one reservation order.*

```plaintext
Month                 AvgPct    Reserved    Used
--------------------  --------  ----------  -------
2026-10-01T00:00:00Z  98.4      11904.0     11714.0
```

16 VMs for 31 days is 11,904 reserved hours, and 11,714 of them were used. The missing 190 hours came from two short maintenance windows. Anything above about 95% is healthy.

Samar turned this into a monthly script that flags any reservation below 90%.

```bash
#!/usr/bin/env bash
set -euo pipefail

start="${1:?usage: check-ri.sh START_DATE END_DATE}"
end="${2:?usage: check-ri.sh START_DATE END_DATE}"

for order in $(az reservations reservation-order list --query "[].name" -o tsv); do
  pct=$(az consumption reservation summary list --grain monthly \
    --reservation-order-id "$order" --start-date "$start" --end-date "$end" \
    --query "[0].avgUtilizationPercentage" -o tsv)
  if [ -z "$pct" ]; then
    echo "$order no data"
  elif [ "${pct%.*}" -lt 90 ]; then
    echo "$order LOW ${pct}%"
  else
    echo "$order ok ${pct}%"
  fi
done
```

*check-ri.sh: loops over every reservation order and prints its utilization for the month.*

In Cost Management, switch Cost analysis to **Amortized cost**. Reservation purchases are then spread across the days they cover, and wasted hours show up with the charge type `UnusedReservation`. That single filter is the fastest way to find a reservation that is losing money.

---

## 7. Exchanges, Refunds and Trade Ins

- **Change scope:** free at any time, for example from a single subscription to shared.
- **Exchange:** swap a reservation for another of equal or higher value; the unused value is credited to the new one. Microsoft announced it would end exchanges for compute reservations such as VMs, Dedicated Hosts and App Service, then extended them until further notice with advance warning promised. Check the current policy before relying on it.
- **Refund:** cancel a reservation and get the prorated remainder back, within a limit of USD 50,000 per rolling 12 months for the billing account or billing profile.
- **Trade in:** convert compute reservations into an Azure savings plan for compute. This cannot be undone.

> **Note**
> 
> Samar used an exchange to fix the old mistake. The idle E8s_v5 reservation still had about 2 years of value left, and that value moved into the new DSv5 order instead of being lost.

---

## 8. Samar's Purchase, Done Properly

Before buying, Samar ran every workload through a simple decision.

![Decision flow from top to bottom. First question, in yellow: Steady for a full year? Check 30 to 60 days of use. If no, stay pay as you go, autoscale and shut down. If yes, the next question in yellow: Same series and region? No migration planned. If no, choose a savings plan, a flexible hourly commitment. If yes, buy a reservation with shared scope and flexibility on, shown in black.](../images/azure-reserved-instances/1796033620200-501958409.png)

*Reserve only the baseline you are sure about. Everything else stays flexible.*

1. **Measure:** 60 days of usage showed the API pool never dropped below 17 running VMs, and the evening peak added up to 8 more through a scale set.
2. **Size the baseline:** reserve 16, not 18 or 26. The last two give room for maintenance and a possible move to Dsv6 next year.
3. **Pick the term:** 1 year. A 3 year term was cheaper but the team planned a series upgrade.
4. **Pick scope and payment:** shared scope, monthly payment, instance size flexibility on.
5. **Fix the past:** exchange the idle E8s_v5 reservation into the new order.
6. **Watch it:** the monthly script and an amortized cost view filtered on `UnusedReservation`.

With an example 1 year discount of about 40%, the 16 covered VMs dropped from ₹1.87 lakh to about ₹1.12 lakh a month. Together with the money recovered from the old reservation, the monthly saving cleared the ₹60,000 target, and October closed at 98.4% utilization.

> 💡 **What changed**
> 
> Samar did not reserve everything that was running. Samar reserved the floor, the capacity that had never gone away, and left the peaks on pay as you go. That is why the reservation stays near 100% used while the bill still falls.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: a reservation is a billing discount, so no VM is restarted or moved when you buy one.
- Reality: with shared scope and size flexibility, the discount follows whichever matching VMs run.
- Reality: monthly payment usually costs the same as upfront, so cash flow is not a blocker.
- Reality: reserving the steady floor and leaving peaks on pay as you go saves the most.

**❌ Cons**

- Myth: buying a reservation reserves physical capacity for one named VM.
- Myth: if you delete the VM, the reservation is wasted for the rest of the term.
- Myth: you must pay the full 1 or 3 years upfront.
- Myth: reserve every VM you run today to get the biggest saving.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Reserving peak capacity | Idle reserved hours every night and weekend | Reserve only the lowest steady count |
| Single subscription scope by default | Utilization falls when that team scales down | Start with shared scope |
| 3 years before a planned migration | The new VM series is not covered | Use 1 year or a savings plan during change |
| Expecting the licence to be covered | Windows charges still appear on the bill | Add Azure Hybrid Benefit if you own licences |
| Never checking utilization | A dead reservation burns money for months | Monthly check and an UnusedReservation filter |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How is a reservation discount applied? | Hourly, to matching usage in scope, unused hours are lost, not tied to one VM |
| What is instance size flexibility? | Covers other sizes in the same series group by ratio, same region only |
| Which scope would you choose and why? | Shared for highest utilization, narrower scopes for chargeback |
| Reservation or savings plan? | Reservation for stable series and region, savings plan when compute shape changes |
| A reservation shows 40% utilization. What do you do? | Check scope, check series changes, then widen scope, exchange or trade in |

#### A weak answer and a strong one

> Reserved Instances are cheaper VMs that you pay for in advance for one or three years.

> A reservation is a 1 or 3 year commitment to a VM size family in one region. Every hour Azure applies it to matching VMs in its scope, and unused hours are lost, so I reserve only the steady baseline. I use shared scope with size flexibility, pay monthly, and check utilization monthly in amortized cost. Last quarter I exchanged an idle E series reservation into a DSv5 order and got utilization to 98%.

---

## 11. Try This Today

You can do all of this on a free Azure account without buying anything.

- **Install:** the CLI extension with `az extension add --name reservation`.
- **Read the catalog:** run the `az reservations catalog show` command from section 5 for your nearest region and two VM sizes.
- **Compare prices:** open the Azure pricing calculator, pick Standard_D4s_v5 in Central India, and note the pay as you go, 1 year and 3 year prices.
- **Find break even:** if the 1 year price is 40% lower, the VM must run more than 60% of all hours to beat pay as you go. Work out the number for your own prices.

---

## 12. Key Takeaways

- A reservation is a 1 or 3 year billing commitment, not a physical server, and its discount applies to matching usage every hour.
- Unused reserved hours are lost, so reserve the steady floor and leave peaks on pay as you go.
- Shared scope and instance size flexibility keep utilization high; flexibility works only inside one series and region.
- Reservations cover compute only; disks, network and licences are billed separately.
- Check utilization monthly and look for the UnusedReservation charge type in amortized cost.
- Next up is **Savings Plans**, which trade a little of the discount for an hourly commitment that follows your compute across VM series, regions and services.
