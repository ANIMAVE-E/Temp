# Disaster Recovery Strategies

*Azure › Reliability & Disaster Recovery*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-disaster-recovery-strategies

Advik led a team of four DevOps engineers at a logistics software company in Chennai. Their platform tracked shipments for about 300 warehouses, and everything ran in Central India: a tracking API on App Service, an invoicing service on three VMs, a reporting database and a storage account full of proof of delivery photos. The whole Azure bill was about ₹4 lakh a month.

After a long outage at a competitor made the news, the largest customer asked for a written DR plan within 60 days. A consultant came back with one answer for everything: run all of it at full size in South India as well, active active. The quote added about ₹9.5 lakh a month, more than double the existing bill. The CFO refused, and Advik was asked to find a plan that kept the customer happy without that cost. The answer was not one strategy but four, matched carefully to each service.

![Map of this topic. A black header node labelled Disaster Recovery Strategies points to a dashed box with six parts. Four strategies, from cold to hot, in yellow. Backup and restore, cheapest and slowest. Pilot light, data ready and compute off. Warm standby, a small copy that scales up. Active active, both regions serve. And choosing, by RTO, RPO and rupees, in yellow.](../images/azure-disaster-recovery-strategies/1796034304469-729881356.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a DR Strategy Actually Is

> 💡 **In one line**
> 
> A disaster recovery strategy decides how much of your system is already running in a second location before disaster strikes, which in turn sets how fast you recover, how much data you lose and how much you pay every month.

In the last two topics you set two numbers for each workload: the RPO, how much data you can lose, and the RTO, how long you can be down. A strategy is the design that meets both. The rule behind all of them is simple: the more you keep ready in the secondary region, the faster you recover and the more you pay while nothing is wrong.

On Azure the second location is usually another region. Many Indian teams pair Central India with South India, which are Azure region pairs, so platform updates are rolled out to them one at a time and some services such as GRS storage replicate between them by default.

---

## 2. The Four Strategies at a Glance

![A vertical ladder of four strategies from top to bottom. Backup and restore, only backups in the DR region. Pilot light, data copied with compute switched off. Warm standby, a small full stack already running, highlighted in yellow. Active active, full capacity in both regions, shown in black at the bottom.](../images/azure-disaster-recovery-strategies/1796034305691-82272330.png)

*Each step down keeps more ready in the second region. Recovery gets faster and the monthly bill gets bigger.*

| Strategy | What runs in the DR region | Typical RTO | Typical RPO | Extra cost |
|---|---|---|---|---|
| Backup and restore | Nothing, only geo redundant backups | Hours to a day | Hours | Lowest |
| Pilot light | Data replicas; compute is defined but stopped or not created | Tens of minutes to a few hours | Seconds to minutes | Low |
| Warm standby | A complete but scaled down copy of the stack | Minutes | Seconds | Medium |
| Active active | Full capacity serving real users | Near zero | Near zero to seconds | Highest, often about double |

These ranges are typical, not promises. Your actual numbers depend on how well each step is automated and practised.

---

## 3. Backup and Restore

Here you keep only backups in another region. When disaster strikes, you build the infrastructure, then restore the data into it. On Azure that means Azure Backup with a geo redundant Recovery Services vault, Azure SQL geo restore and infrastructure as code that can recreate everything.

```bash
az backup vault backup-properties set --name rsv-track-prod --resource-group rg-track-prod \
  --backup-storage-redundancy GeoRedundant --cross-region-restore-flag true
```

*Makes vault backups geo redundant and enables Cross Region Restore, so VMs can be restored in the paired region. Set redundancy before you protect the first item.*

It is cheap: you pay for backup storage and nothing else. The price is time. Creating networks, restoring VM disks and restoring databases from backup often takes hours, and the RPO is only as good as the last backup that reached the other region.

> **Note**
> 
> Backup and restore is the right choice for internal reports, archives and dev environments. It is the wrong choice for anything customers use in real time.

---

## 4. Pilot Light

The name comes from a gas heater: a tiny flame always burns so the full heater can start quickly. In DR terms, the **data** is always replicated to the second region, but compute is stopped or not even created yet.

- **VMs:** Azure Site Recovery replicates disks continuously, and the VMs are only created in the target region at failover.
- **Databases:** an Azure SQL geo secondary or failover group keeps data seconds behind.
- **Everything else:** Terraform or Bicep code is ready to create App Service plans, load balancers and the rest in the DR region.

Advik used this pattern for the invoicing VMs. Invoices could wait a few hours in a real disaster, but losing invoice data was not acceptable. Site Recovery gave an RPO of minutes while the VMs cost nothing in South India until failover. Only the replicated disks and the per VM Site Recovery licence were billed.

---

## 5. Warm Standby

Warm standby runs a complete copy of the stack in the second region, just smaller. Every component exists and is healthy, so failover means scaling up, not building. This suited the tracking API: warehouses scan parcels all day, and the business set an RTO of 15 minutes with an RPO under 1 minute.

```hcl
variable "dr_active" {
  type    = bool
  default = false
}

resource "azurerm_service_plan" "dr" {
  name                = "asp-track-sin"
  resource_group_name = azurerm_resource_group.dr.name
  location            = "southindia"
  os_type             = "Linux"
  sku_name            = "P1v3"
  worker_count        = var.dr_active ? 6 : 1
}

resource "azurerm_cdn_frontdoor_origin" "cin" {
  name                           = "origin-cin"
  cdn_frontdoor_origin_group_id  = azurerm_cdn_frontdoor_origin_group.track.id
  enabled                        = true
  host_name                      = "app-track-cin.azurewebsites.net"
  origin_host_header             = "app-track-cin.azurewebsites.net"
  certificate_name_check_enabled = true
  priority                       = 1
  weight                         = 1000
}

resource "azurerm_cdn_frontdoor_origin" "sin" {
  name                           = "origin-sin"
  cdn_frontdoor_origin_group_id  = azurerm_cdn_frontdoor_origin_group.track.id
  enabled                        = true
  host_name                      = "app-track-sin.azurewebsites.net"
  origin_host_header             = "app-track-sin.azurewebsites.net"
  certificate_name_check_enabled = true
  priority                       = 2
  weight                         = 1000
}
```

*From the DR module, checked with terraform validate on azurerm 4.x. The origin group probes /healthz every 30 seconds.*

- **worker_count:** one worker in normal times keeps the standby warm and cheap. Setting `dr_active` to true scales it to match production.
- **priority:** Front Door sends all traffic to the priority 1 origin while it is healthy, and moves to priority 2 when health probes fail.

![Two rows showing warm standby. Top row: warehouse scanners call track.example.com. Front Door, highlighted in yellow, uses priority routing. Central India runs 6 workers as priority 1. Bottom row: South India runs 1 worker as priority 2. On failover, highlighted in yellow, it scales to 6 workers. In black, the failover group promotes the replica to primary.](../images/azure-disaster-recovery-strategies/1796034306852-868194632.png)

*Traffic moves on its own through Front Door. The runbook only has to scale up and promote the database.*

Front Door moves traffic by itself, so the runbook only has two jobs. Advik kept it as a short script in the repository.

```bash
#!/usr/bin/env bash
set -euo pipefail

RG_DR="rg-track-dr"
PLAN_DR="asp-track-sin"
FG="fg-track"
SQL_DR="track-sql-sin"

echo "Scaling the South India plan to 6 workers"
az appservice plan update --name "$PLAN_DR" --resource-group "$RG_DR" \
  --number-of-workers 6 --output none

echo "Promoting the South India database"
az sql failover-group set-primary --name "$FG" --resource-group "$RG_DR" \
  --server "$SQL_DR" --allow-data-loss --output none

workers=$(az appservice plan show --name "$PLAN_DR" --resource-group "$RG_DR" \
  --query sku.capacity --output tsv)
role=$(az sql failover-group show --name "$FG" --resource-group "$RG_DR" \
  --server "$SQL_DR" --query replicationRole --output tsv)
echo "Workers: $workers, database role: $role"
```

*failover-warm.sh, checked with shellcheck. It forces the database switch, which is what you need when Central India is down.*

In the drill on a test copy, the script printed this after about four minutes.

```plaintext
Scaling the South India plan to 6 workers
Promoting the South India database
Workers: 6, database role: Primary
```

---

## 6. Active Active

In active active, both regions serve real users all the time, and Front Door spreads traffic by latency or weight. If one region fails, the other is already carrying load and simply takes the rest. Recovery is close to instant because there is nothing to start.

The hard part is data. Azure SQL allows writes on only one primary, so two regions writing at once needs a different design:

- **Cosmos DB with multi region writes:** every region accepts writes, and you choose a conflict resolution policy such as last writer wins. Enable it with `az cosmosdb update --name cosmos-track --resource-group rg-track-prod --enable-multiple-write-locations true`.
- **Read local, write to one primary:** both regions serve reads from a local replica and send writes to the primary. Simple, but writes still fail over.
- **Partition by customer:** each customer lives in one home region, and only that region writes their data.

You also need each region sized to carry all traffic alone, which is why active active often costs about double. It made sense for none of Advik's services, which is exactly why the consultant's quote was so high.

---

## 7. Choosing a Strategy per Workload

Advik ran the same five steps for every service, and the plan fit on one page.

1. **Get the RTO and RPO** for the service from the business owner, in writing.
2. **Pick the cheapest strategy** whose typical RTO and RPO fit inside both numbers.
3. **Price it** as the extra monthly cost in the DR region.
4. **Automate the failover** with infrastructure as code and a runbook in the same repository.
5. **Drill it** every quarter and record the measured RTO and RPO next to the targets.

| Service | RTO and RPO agreed | Strategy | Extra per month (approx.) |
|---|---|---|---|
| Tracking API | 15 min and 1 min | Warm standby with Front Door and a failover group | ₹1.1 lakh |
| Invoicing VMs | 4 hours and 15 min | Pilot light with Site Recovery | ₹35,000 |
| Delivery photos | 8 hours and 15 min | GZRS storage, read access in the secondary | ₹22,000 |
| Reporting database | 24 hours and 24 hours | Backup and restore with geo restore | ₹8,000 |
| Total |  |  | About ₹1.75 lakh |

> 💡 **Mix strategies, do not pick one**
> 
> Most real DR plans are a mix. Spending active active money on a reports database protects nothing that matters, and putting the customer facing API on backup and restore breaks the RTO. Match each workload to its own numbers.

The first full drill measured 11 minutes for tracking, 2 hours 10 minutes for invoicing and 5 hours for reporting, all inside target. The customer signed the renewal, and the extra spend was less than a fifth of the consultant's quote.

---

## 8. Common Myths

**✅ Pros**

- Reality: most workloads are well served by pilot light or warm standby at a fraction of the cost.
- Reality: a replica protects against losing a region, but backups are still needed for bad deletes.
- Reality: a strategy that has never been drilled has an unknown RTO.
- Reality: active active needs a data design for writes in two places, not just a second deployment.

**❌ Cons**

- Myth: every serious company runs everything active active.
- Myth: once you have a hot secondary, backups are not needed.
- Myth: choosing the strategy is the hard part, and testing is optional.
- Myth: active active is just deploying the same app twice.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| One strategy for all workloads | Either a huge bill or broken targets | Choose per workload from its RTO and RPO |
| Pilot light without tested IaC | Templates fail at the worst time | Run the DR apply in drills, not just plan |
| Warm standby with no quota check | Scale up fails because the DR region lacks capacity or quota | Check quotas and request increases in advance |
| Forgetting secrets and DNS | Apps start but cannot reach Key Vault or certificates | Replicate Key Vault content and certificates per region |
| Active active on a single write database | Both regions break when the primary goes | Plan writes with Cosmos DB, routing or partitioning |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Name the main DR strategies. | Backup and restore, pilot light, warm standby, active active, with RTO, RPO and cost for each |
| Pilot light vs warm standby? | Pilot light keeps data only; warm standby runs a small full stack ready to scale |
| How do you choose? | Cheapest strategy that meets the workload's RTO and RPO, priced and drilled |
| How would you build warm standby on Azure? | Front Door priority origins, small App Service plan, SQL failover group, scale up runbook |
| What makes active active hard? | Concurrent writes, conflict handling and full capacity in both regions |

#### A weak answer and a strong one

> The best DR strategy is active active because it has zero downtime, so we should always use it.

> It depends on each workload's RTO and RPO. For our tracking API, 15 minutes and 1 minute, we ran warm standby: Front Door with priority origins, a one worker App Service plan in South India and a SQL failover group, with a script that scales to six workers and promotes the database. Invoicing used Site Recovery as pilot light, and reporting used geo restore. The whole plan cost about ₹1.75 lakh a month instead of ₹9.5 lakh, and drills met every target.

The strong answer starts from targets, uses different strategies for different services and proves it with cost and drill numbers.

---

## 11. Try This Today

Build a tiny warm standby on an Azure free account in about 45 minutes.

- **Two apps:** deploy the same small web app to App Service in two regions, using the lowest tier your subscription allows.
- **Front Door:** create a Standard Front Door profile with one origin group, adding the two apps as priority 1 and priority 2 origins.
- **Fail it:** stop the priority 1 app and keep refreshing the Front Door endpoint until the second region answers. Note how long it took.
- **Write it down:** record which strategy this is, your measured RTO and what the second region costs per month.
- **Clean up:** delete the resource group, because Front Door bills while it exists.

---

## 12. Key Takeaways

- A DR strategy decides how much is ready in the second region before disaster, which sets RTO, RPO and cost.
- Backup and restore is cheapest and slowest; pilot light replicates data with compute off; warm standby runs a small full copy; active active serves from both regions.
- Pick the cheapest strategy that meets each workload's RTO and RPO, and mix strategies across services.
- On Azure, Front Door, SQL failover groups, Site Recovery and geo redundant backups are the main building blocks.
- Only drills prove a strategy works.
- Next up is **Business Continuity**, which zooms out from technology to people, processes and communication so the whole company keeps working during a disaster.
