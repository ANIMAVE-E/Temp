# Cost Optimization

*Azure › Enterprise Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-cost-optimization

Harsh ran DevOps for an edtech company in Noida that streamed live coaching classes to about 1.8 lakh students. Board exam season went well. Then the Azure invoice for March arrived at ₹14.6 lakh, up from ₹9.2 lakh in January. Student numbers had grown only 12%. The CFO called a meeting and asked a simple question nobody could answer: what exactly are we paying for?

Harsh opened Cost Management and found a mess. Eight video transcoding VMs ran at 9% average CPU. Twenty two developer VMs ran all night and all weekend. Class recordings, 60 TB of them, sat in the Hot tier although almost nobody watched a recording after a month. There were orphaned disks from VMs deleted months ago. The target was clear: get under ₹10 lakh in 60 days, without one dropped live class.

Harsh used the Cost Optimization pillar of the Azure Well-Architected Framework as the plan. This lesson follows it step by step.

![Map of this topic. A black header node reads Cost Optimization and points to six parts in a dashed box. Usage times rate, where money goes. Commit wisely with reservations and savings plans. See the spend with tags, budgets and alerts. Cost at work, Harsh's 5 lakh rupee cut. Cut the waste by rightsizing, scheduling and tiering. And interview questions, what they really ask.](../images/azure-cost-optimization/1796033711309-80075929.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Cost Optimization Actually Is

> 💡 **In one line**
> 
> Cost Optimization is the Well-Architected pillar about getting the business value you need from Azure at the lowest sensible cost, by paying only for resources you use, at the best rate, while still meeting your reliability, security and performance targets.

Cost optimization is not cost cutting. Turning off the production database saves money and also ends the company. The pillar asks a better question: for each rupee, what value do we get, and is there a cheaper way to get the same result? Microsoft describes it with five design principles.

| Design principle | What it means in practice | Azure tools |
|---|---|---|
| Develop cost management discipline | Budgets, owners and a regular cost review | Cost Management, budgets, tags |
| Design with a cost efficiency mindset | Pick the cheapest design that meets the requirement | Pricing calculator, PaaS and serverless options |
| Design for usage optimization | Use what you pay for and stop what you do not | Advisor, autoscale, auto shutdown, lifecycle rules |
| Design for rate optimization | Pay less per unit for steady usage | Reservations, savings plans, Azure Hybrid Benefit, Spot |
| Monitor and optimize over time | Costs drift, so review and adjust every month | Cost alerts, anomaly alerts, Advisor score |

---

## 2. Where Azure Money Actually Goes

Every line on an Azure bill is usage multiplied by rate. There are only two ways to make it smaller: use less, or pay less per unit. Teams that jump straight to buying reservations often lock in a discount on resources they should have deleted.

![How a bill shrinks. At the top, in black, the monthly Azure bill, which is usage times rate. It splits into two yellow nodes. Usage, reduced by rightsizing, scheduling and autoscale. Rate, reduced by reservations, savings plans and Azure Hybrid Benefit. Both lead to a white node: lower bill, same SLO for users.](../images/azure-cost-optimization/1796033712489-227899845.png)

*Fix usage first, then fix the rate on what is left.*

| Lever | Type | Typical effort | Risk |
|---|---|---|---|
| Delete orphaned disks and public IPs | Usage | Minutes | Very low after a check |
| Auto shutdown for dev and test VMs | Usage | One hour | Low |
| Rightsize underused VMs | Usage | A day with testing | Medium, test performance |
| Storage lifecycle tiering | Usage | One hour | Low, watch retrieval costs |
| Reservations or savings plans | Rate | A finance approval | Commitment for 1 or 3 years |
| Spot VMs for batch jobs | Rate | Code changes for eviction | VMs can be evicted |

---

## 3. See the Spend: Tags, Cost Analysis and Budgets

You cannot optimize what you cannot attribute. Harsh's first rule was that every resource carries `owner`, `env` and `team` tags, enforced with an Azure Policy that requires them on resource groups. In Cost Management, Cost analysis can then group spend by tag, service or resource group.

Next came a budget, defined in Terraform so it lives in Git with everything else. The amount is in the billing currency of the account, rupees in Harsh's case.

```hcl
data "azurerm_subscription" "current" {}

resource "azurerm_consumption_budget_subscription" "monthly" {
  name            = "budget-learnly-prod-monthly"
  subscription_id = data.azurerm_subscription.current.id
  amount          = 1000000
  time_grain      = "Monthly"

  time_period {
    start_date = "2026-12-01T00:00:00Z"
  }

  notification {
    enabled        = true
    threshold      = 80
    operator       = "GreaterThan"
    threshold_type = "Forecasted"
    contact_emails = ["platform@learnly.example"]
  }

  notification {
    enabled        = true
    threshold      = 100
    operator       = "GreaterThan"
    threshold_type = "Actual"
    contact_emails = ["platform@learnly.example", "finance@learnly.example"]
  }
}
```

*A ₹10 lakh monthly budget that warns on forecast at 80% and on actual spend at 100%. Validated with the azurerm 4.x provider.*

> **Note**
> 
> A budget only sends alerts. It never stops or deletes resources. If you want an automatic action, connect the alert to an action group that runs an Automation runbook or Logic App, and think hard before letting it touch production.

---

## 4. Find the Waste: Advisor and Orphaned Resources

Azure Advisor studies usage and suggests savings. Harsh pulled its cost recommendations along with two quick checks for leftovers.

```bash
az advisor recommendation list --category Cost \
  --query "[].{Impact:impact, Problem:shortDescription.problem, Resource:impactedValue}" -o table

az disk list --query "[?diskState=='Unattached'].{Name:name, SizeGb:diskSizeGB, Sku:sku.name}" -o table

az network public-ip list --query "[?ipConfiguration==null].{Name:name, Sku:sku.name}" -o table
```

*Advisor cost advice, then managed disks with no VM, then public IPs attached to nothing.*

On Harsh's subscription the output looked like this; your resources will differ.

```plaintext
Impact    Problem                                                                                  Resource
--------  ---------------------------------------------------------------------------------------  ---------------
High      Right-size or shutdown underutilized virtual machines                                    vm-transcode-01
High      Right-size or shutdown underutilized virtual machines                                    vm-transcode-02
Medium    Consider virtual machine reserved instance to save money over your pay-as-you-go costs  learnly-prod

Name                     SizeGb    Sku
-----------------------  --------  -----------
vm-old-batch_OsDisk_1    256       Premium_LRS
vm-demo-api-data         1024      Premium_LRS

Name           Sku
-------------  --------
pip-old-demo   Standard
```

Unattached Premium disks keep billing every hour. Standard public IPs bill even when idle. Harsh snapshotted the 1 TB data disk to cheaper Standard storage before deleting it, just in case someone needed the data.

---

## 5. Use Less: Rightsize, Schedule, Autoscale and Tier

#### Rightsize the busy looking but idle VMs

The transcoding VMs were Standard_D16s_v5 at 9% CPU. Halving the size roughly halves the compute cost. Harsh tested one VM for a week, then resized the rest during a quiet window, because a resize restarts the VM.

```bash
az vm resize -g rg-live-prod -n vm-transcode-01 --size Standard_D8s_v5
```

#### Stop paying for dev VMs at night

A stopped VM is still billed for compute if it is only stopped from inside the OS. It must be **deallocated**. Harsh ran this script from a scheduled pipeline at 9 PM IST, and added auto shutdown as a safety net.

```bash
#!/usr/bin/env bash
set -euo pipefail
az vm list --query "[?tags.env=='dev'].id" -o tsv | while read -r id; do
  echo "Deallocating $id"
  az vm deallocate --ids "$id" --no-wait
done
```

*Deallocate every VM tagged env=dev. Disks are still billed, compute is not.*

```bash
az vm auto-shutdown -g rg-dev -n vm-dev-api --time 1530
```

*The time is in UTC, so 1530 is 9 PM IST.*

#### Scale with demand

The live class API needed 10 instances at 7 PM and 2 at 3 AM. A VM Scale Set with autoscale rules handles that without anyone watching.

```bash
az monitor autoscale create -g rg-live-prod --resource vmss-live-api \
  --resource-type Microsoft.Compute/virtualMachineScaleSets \
  --name autoscale-live-api --min-count 2 --max-count 12 --count 2

az monitor autoscale rule create -g rg-live-prod --autoscale-name autoscale-live-api \
  --condition "Percentage CPU > 70 avg 5m" --scale out 2

az monitor autoscale rule create -g rg-live-prod --autoscale-name autoscale-live-api \
  --condition "Percentage CPU < 30 avg 10m" --scale in 1
```

*Add 2 instances when CPU stays above 70%, remove 1 when it stays below 30%.*

#### Move old recordings to cheaper tiers

A lifecycle management policy moves blobs between tiers automatically. Cool is cheaper to store than Hot, and Archive is cheaper still, but reading archived data takes hours and costs more per GB.

```json
{
  "rules": [
    {
      "enabled": true,
      "name": "recordings-tiering",
      "type": "Lifecycle",
      "definition": {
        "filters": {
          "blobTypes": ["blockBlob"],
          "prefixMatch": ["recordings/"]
        },
        "actions": {
          "baseBlob": {
            "tierToCool": { "daysAfterModificationGreaterThan": 30 },
            "tierToArchive": { "daysAfterModificationGreaterThan": 180 },
            "delete": { "daysAfterModificationGreaterThan": 730 }
          }
        }
      }
    }
  ]
}
```

*Apply it with az storage account management-policy create --account-name stlearnlyrec -g rg-live-prod --policy @lifecycle.json*

---

## 6. Pay Less: Reservations, Savings Plans, Hybrid Benefit and Spot

Once usage was clean, Harsh looked at the rate. Azure offers several discounts, each with a different catch.

| Option | Discount vs pay as you go | What you give up | Best for |
|---|---|---|---|
| Azure Reservations | Up to about 72% on VMs | 1 or 3 year commitment to a VM family and region | Steady 24x7 baseline |
| Azure savings plan for compute | Up to about 65% | 1 or 3 year hourly spend commitment | Steady spend that moves across sizes or regions |
| Azure Hybrid Benefit | Removes Windows Server or SQL licence cost | Needs eligible licences with Software Assurance | Windows and SQL Server workloads |
| Spot VMs | Up to about 90% | Azure can evict with 30 seconds notice | Batch, CI agents, transcoding queues |
| Dev/Test pricing | Lower rates on many services | Only for non production use | Dev and test subscriptions |

```bash
az vm update -g rg-erp-prod -n vm-erp-sql --license-type Windows_Server
```

*Turn on Azure Hybrid Benefit for a Windows VM when the company already owns eligible licences.*

> 💡 **Commit last, not first**
> 
> A reservation is a promise to pay for 1 or 3 years whether you use it or not. Rightsize and clean up first, look at at least 30 days of steady usage, and reserve only the baseline that never goes away. Let autoscale and pay as you go cover the peaks.

---

## 7. Harsh's 60 Days, Done Properly

Harsh turned the pillar into a monthly loop that the team still runs.

![Monthly cost loop in two rows. Top row: tag resources with owner, env and team. Then analyze in Cost Management views, highlighted in yellow. Then act on Advisor, rightsizing and tiering. Bottom row: commit, reserve the baseline, highlighted in yellow. Then watch with budgets and alerts, in black.](../images/azure-cost-optimization/1796033713690-728028962.png)

*Tag, analyze, act, commit, watch. Then do it again next month.*

1. **Week 1:** required tags with Azure Policy and built a Cost analysis view grouped by team.
2. **Week 1:** deleted orphaned disks and public IPs after snapshots. Saved about ₹40,000 a month.
3. **Week 2:** deallocated dev VMs nightly and at weekends. Saved about ₹90,000 a month.
4. **Week 3:** rightsized eight transcoding VMs after a one week test. Saved about ₹1.6 lakh a month.
5. **Week 4:** applied the recordings lifecycle policy. Saved about ₹1.1 lakh a month as data moved to Cool and Archive.
6. **Week 6:** bought 1 year reservations for the steady baseline of API and database VMs. Saved about ₹1.2 lakh a month.

The May invoice came to ₹9.4 lakh, a cut of ₹5.2 lakh a month with no dropped classes. More useful than the number: every team now gets a monthly cost view with its own name on it, and the 80% forecast alert reaches Harsh before the CFO does.

---

## 8. Common Myths

**✅ Pros**

- Reality: reservations on oversized VMs just lock in waste at a discount.
- Reality: a VM stopped from the OS is still billed for compute until it is deallocated.
- Reality: budgets only alert; actions need an action group and automation.
- Reality: Archive is cheapest to store, but slow and costly to read back.

**❌ Cons**

- Myth: buying reservations is always the first step to save money.
- Myth: shutting down a VM from inside Windows or Linux stops the bill.
- Myth: setting a budget caps your spending automatically.
- Myth: moving everything to Archive is always the cheapest storage choice.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No tags on resources | Nobody knows who owns a ₹2 lakh line item | Require owner, env and team tags with Azure Policy |
| Deleting VMs but not their disks | Unattached Premium disks keep billing for months | Check for unattached disks and public IPs monthly |
| Reserving before rightsizing | Paying 1 to 3 years for capacity you do not need | Clean up usage first, then reserve the baseline |
| Putting user facing APIs on Spot VMs | Evictions drop live traffic | Use Spot only for interruptible batch work |
| Archiving data people still read | Rehydration delays and retrieval charges | Check access patterns before choosing tiers |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How would you reduce an Azure bill by 30%? | Visibility with tags first, usage fixes, then rate fixes, with numbers |
| Reservation or savings plan? | Reservation for a fixed family and region; savings plan for flexible compute spend |
| Stopped vs deallocated VM? | Stopped in the OS keeps compute billing; deallocated releases it, disks still bill |
| When are Spot VMs a good idea? | Interruptible work that can handle a 30 second eviction notice |
| How do you stop costs creeping back? | Budgets, anomaly alerts, required tags and a monthly review with owners |

#### A weak answer and a strong one

> I would buy reserved instances and move to smaller VMs to save money.

> I treat the bill as usage times rate. First I tag everything and group costs by team in Cost Management. Then I fix usage: delete orphaned disks, deallocate dev VMs at night, rightsize from Advisor data after a test, and add lifecycle rules for old blobs. Only then I reserve the steady baseline. Last year that took a bill from ₹14.6 lakh to ₹9.4 lakh a month, and budgets with forecast alerts kept it there.

The strong answer has an order, real tools, a reason for that order and a measured result.

---

## 11. Try This Today

All of this works on a free Azure account in about 30 minutes.

- **Look at your spend:** open Cost Management, then Cost analysis, and group by resource group and by tag.
- **Set a budget:** create a ₹500 monthly budget with a forecast alert at 80% so you never get a surprise.
- **Hunt leftovers:** run the disk and public IP queries above and note anything unattached.
- **Try auto shutdown:** create a B1s VM, set `az vm auto-shutdown` for tonight, and confirm it shows as deallocated tomorrow.
- **Clean up:** delete the resource group when you are done.

---

## 12. Key Takeaways

- Cost optimization means best value per rupee, not cutting things that users need.
- Every bill is usage times rate; fix usage first, then the rate.
- Tags, Cost analysis and budgets give visibility, but budgets only alert.
- Deallocate idle VMs, rightsize from data, autoscale with demand and tier old blobs.
- Reserve only the steady baseline, use savings plans for flexible spend and Spot for interruptible work.
- Next up is **Operational Excellence**, which covers how to deploy, monitor and run Azure workloads safely and repeatably.
