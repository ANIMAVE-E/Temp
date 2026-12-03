# Multi-Region Architecture

*Azure › Reliability & Disaster Recovery*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-multi-region-architecture

Harsh was an SRE at an investment app in Mumbai that processed monthly SIP payments for about 1.4 lakh investors. Everything ran in Central India: two App Service plans spread across availability zones, a zone redundant Azure SQL database and zone redundant storage. After a year of careful work, the team was proud that a single datacenter failure could not hurt them.

Then on the 5th of the month, the busiest SIP date, a networking problem affected the whole Central India region for 2 hours and 40 minutes. Zones did not help, because all three were in the same region. About 31,000 SIP instructions missed their cut off time, the support team got 9,000 tickets, and the compliance head wanted a written explanation by evening. Harsh had a backup of the database in another region, but no plan, no running app and no way to move traffic there. This lesson follows how Harsh built one.

![Map of this topic. A black header node labelled Multi-Region Architecture points to a dashed box with six parts. Picking regions, pairs, latency and residency, in yellow. Patterns, passive or active, in yellow. Global routing, Front Door and probes. Data across regions, failover groups and GZRS. One code, two regions, Terraform for_each. And interview questions, what they really ask, in grey.](../images/azure-multi-region-architecture/1796034283619-882353770.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Multi-Region Architecture Means

> 💡 **In one line**
> 
> Multi-region architecture runs a workload in two or more Azure regions, with traffic routing and data replication between them, so the business keeps working even when an entire region is unavailable.

Availability zones protect you from a building failure. A region can still have a bad day as a whole: a faulty network change, a widespread storage issue or a natural disaster. Multi-region design answers a bigger question: if Central India disappears for three hours, what still works, and how fast do we get back?

Two numbers drive every decision. **RTO** (recovery time objective) is how long you may be down. **RPO** (recovery point objective) is how much recent data you may lose. Harsh's business set an RTO of 15 minutes and an RPO of under 1 minute.

---

## 2. Picking the Second Region

Most Azure regions have a **paired region** in the same geography. Central India and West India are both paired with South India. Pairs matter for three reasons:

- **Geo redundant storage:** GRS and GZRS copy data to the paired region automatically.
- **Sequential updates:** Azure rolls out planned platform updates to one region of a pair at a time.
- **Recovery priority:** in a very wide outage, Azure prioritises restoring one region of each pair.

You are not forced to use the pair. Check three things before choosing:

| Check | Why it matters | Harsh's answer |
|---|---|---|
| Data residency | Regulators may require data to stay in India | South India keeps data in the country |
| Latency between regions | Replication lag and RPO grow with distance | Mumbai to Chennai is a short hop |
| Services and zones offered | Not every region has every service or availability zones | Checked App Service, SQL and Front Door support |
| Capacity and quota | A failover needs cores available in the second region | Raised vCPU quota in South India in advance |

---

## 3. Active Passive or Active Active

There are four common patterns. They trade cost against recovery time.

| Pattern | Second region runs | Typical RTO | Cost |
|---|---|---|---|
| Backup and restore | Nothing, only backups | Hours | Lowest |
| Cold standby | Infrastructure code ready, no servers | 1 to 4 hours | Low |
| Warm standby (active passive) | Small copy of the app plus a live database replica | Minutes | Medium |
| Active active | Full copy serving live traffic all the time | Seconds | Highest, data design is hard |

Active active sounds best, but it needs a database that accepts writes in both regions, such as Azure Cosmos DB with multi-region writes, plus a plan for conflicts. A relational database like Azure SQL has one writable primary at a time. Harsh chose **warm standby**: one App Service instance always running in South India, scaled up by autoscale after failover, with a live SQL replica.

---

## 4. Global Routing With Azure Front Door

Users need one address that points to whichever region is healthy. Azure offers three global routing services.

| Service | Layer | How failover works | Good for |
|---|---|---|---|
| Azure Front Door | Layer 7 HTTP and HTTPS, global anycast | Health probes per origin, priority and weight | Web apps and APIs, with WAF and caching |
| Traffic Manager | DNS | Returns a healthy endpoint; clients follow DNS TTL | Any protocol, simple DNS failover |
| Cross-region Load Balancer | Layer 4 TCP and UDP | Global frontend over regional Standard Load Balancers | Non HTTP traffic needing a static IP |

Harsh used Front Door Standard with two origins: Central India at priority 1 and South India at priority 2.

```bash
#!/usr/bin/env bash
set -euo pipefail

RG="rg-sip-global"
PROFILE="afd-sip"

az afd profile create \
  --resource-group "$RG" \
  --profile-name "$PROFILE" \
  --sku Standard_AzureFrontDoor

az afd endpoint create \
  --resource-group "$RG" \
  --profile-name "$PROFILE" \
  --endpoint-name sip-api \
  --enabled-state Enabled

az afd origin-group create \
  --resource-group "$RG" \
  --profile-name "$PROFILE" \
  --origin-group-name og-api \
  --probe-request-type GET \
  --probe-protocol Https \
  --probe-path /healthz \
  --probe-interval-in-seconds 30 \
  --sample-size 4 \
  --successful-samples-required 3 \
  --additional-latency-in-milliseconds 50

az afd origin create \
  --resource-group "$RG" \
  --profile-name "$PROFILE" \
  --origin-group-name og-api \
  --origin-name cin \
  --host-name app-sip-api-primary.azurewebsites.net \
  --origin-host-header app-sip-api-primary.azurewebsites.net \
  --priority 1 --weight 1000 --enabled-state Enabled \
  --http-port 80 --https-port 443

az afd origin create \
  --resource-group "$RG" \
  --profile-name "$PROFILE" \
  --origin-group-name og-api \
  --origin-name sin \
  --host-name app-sip-api-secondary.azurewebsites.net \
  --origin-host-header app-sip-api-secondary.azurewebsites.net \
  --priority 2 --weight 1000 --enabled-state Enabled \
  --http-port 80 --https-port 443

az afd route create \
  --resource-group "$RG" \
  --profile-name "$PROFILE" \
  --endpoint-name sip-api \
  --route-name route-api \
  --origin-group og-api \
  --supported-protocols Https \
  --forwarding-protocol HttpsOnly \
  --https-redirect Disabled \
  --link-to-default-domain Enabled
```

*front-door.sh: one endpoint, one origin group with an HTTPS health probe, and two origins at different priorities.*

- **--sample-size 4 --successful-samples-required 3:** an origin is healthy only if 3 of the last 4 probes pass, so one slow reply does not trigger failover.
- **--priority 1 and 2:** all traffic goes to priority 1 while it is healthy; priority 2 is used only when it is not.
- **--additional-latency-in-milliseconds 50:** used when origins share a priority, to treat origins within 50 ms of the fastest as equal.

![Architecture of the warm standby design. Investors, using the app and website, in black, connect to Azure Front Door, the global entry with health probes, in yellow. A solid arrow labelled priority 1 goes to Central India, where App Service is live. A dotted arrow labelled priority 2 goes to South India, where App Service is warm. Central India connects to the primary SQL database, read and write, in yellow. South India connects to the secondary SQL database, an async replica of the primary.](../images/azure-multi-region-architecture/1796034284285-302800911.png)

*Front Door sends traffic to the healthy region; SQL replicates data asynchronously in the background.*

---

## 5. Data Across Regions

Moving traffic is easy. Moving data is the hard part. Harsh put the SQL database in a **failover group**, which keeps a readable secondary in South India and gives the app a listener name that always points to the current primary.

```bash
az sql failover-group create \
  --name fog-sip \
  --resource-group rg-sip-primary \
  --server sql-sip-cin \
  --partner-server sql-sip-sin \
  --partner-resource-group rg-sip-secondary \
  --add-db sipdb \
  --failover-policy Manual

az sql failover-group show \
  --name fog-sip \
  --resource-group rg-sip-primary \
  --server sql-sip-cin \
  --query "{name:name, role:replicationRole, state:replicationState}" \
  --output table
```

*Creates the failover group and checks its role and replication state.*

When the replica is in sync, the output looks like this:

```plaintext
Name     Role     State
-------  -------  --------
fog-sip  Primary  CATCH_UP
```

The app connects to `fog-sip.database.windows.net` for writes and `fog-sip.secondary.database.windows.net` for read only reports. After a failover those names follow the new primary, so no connection string changes.

Microsoft recommends the customer managed (`Manual`) failover policy for most workloads. With the Microsoft managed policy, Azure fails over only for a widespread outage and only after the grace period, so you do not control the timing. Replication is asynchronous, so RPO is usually a few seconds, not zero.

| Data service | Multi-region option | Writes |
|---|---|---|
| Azure SQL Database | Failover group with listener names | One primary region |
| Azure Cosmos DB | Multiple regions, optional multi-region writes | One or many regions |
| Azure Storage | GZRS or RA-GZRS to the paired region | Primary, secondary after failover |
| Key Vault and config | A vault per region, deployed from code | Each region separately |

---

## 6. One Code Base, Two Regions

If the second region is built by hand, it drifts. A setting changed in Central India is forgotten in South India, and failover breaks. Harsh used one Terraform module with `for_each` over a map of regions.

```hcl
terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}
}

variable "regions" {
  type = map(string)
  default = {
    primary   = "centralindia"
    secondary = "southindia"
  }
}

resource "azurerm_resource_group" "app" {
  for_each = var.regions
  name     = "rg-sip-${each.key}"
  location = each.value
}

resource "azurerm_service_plan" "app" {
  for_each            = var.regions
  name                = "asp-sip-${each.key}"
  resource_group_name = azurerm_resource_group.app[each.key].name
  location            = each.value
  os_type             = "Linux"
  sku_name            = "P1v3"
}

resource "azurerm_linux_web_app" "api" {
  for_each            = var.regions
  name                = "app-sip-api-${each.key}"
  resource_group_name = azurerm_resource_group.app[each.key].name
  location            = each.value
  service_plan_id     = azurerm_service_plan.app[each.key].id

  site_config {
    always_on                         = true
    health_check_path                 = "/healthz"
    health_check_eviction_time_in_min = 5
  }
}
```

*main.tf: every resource is created once per region from the same code, so both regions always match.*

Adding a third region later is one line in the map. The same idea applies to Bicep with a loop, or to a pipeline that deploys the same template to two regions one after the other.

---

## 7. Failover, Replayed Properly

Seven months later, Central India had another regional networking incident, this time at 10:20 AM on a SIP date. Here is what happened.

![Failover sequence in two rows. Top row: Central India stops answering. Front Door probes see 3 of 4 fail, in yellow. Traffic moves to South India. Bottom row: an alert fires and the on call engineer runs the runbook. set-primary makes the South India SQL database writable, in yellow. SIPs are processed on the same URL, in black.](../images/azure-multi-region-architecture/1796034284951-188979459.png)

*Front Door moves reads in about two minutes; the runbook moves writes.*

1. **Detect:** Front Door probes to Central India failed, and within about two minutes all traffic went to South India.
2. **Decide:** an Azure Monitor alert paged Harsh. The runbook said: if the primary is unreachable for 5 minutes, fail over the data.
3. **Fail over data:** Harsh ran the forced failover command below against the South India server.
4. **Scale:** autoscale grew the South India plan from 1 to 6 instances in a few minutes.
5. **Verify:** SIP instructions flowed again 11 minutes after the incident began. Idempotency keys meant the few payments in flight were retried safely.
6. **Fail back:** after Central India recovered, a planned `set-primary` without data loss moved writes back at 11 PM.

```bash
az sql failover-group set-primary \
  --name fog-sip \
  --resource-group rg-sip-secondary \
  --server sql-sip-sin \
  --allow-data-loss
```

*Forced failover, run against the secondary server. Without --allow-data-loss it is a planned failover that waits for full sync.*

> 💡 **Why practice matters**
> 
> The commands took Harsh under a minute. What made the 11 minute recovery possible was the quarterly drill: the team had already failed over twice on a quiet Sunday, found a missing Key Vault secret in South India and fixed it before it mattered.

Not one SIP missed its cut off. The second region cost about ₹1.6 lakh a month, a small number next to the previous outage.

---

## 8. Common Myths

**✅ Pros**

- Reality: zones protect against a datacenter failure, not a region wide problem.
- Reality: warm standby meets most RTO targets at a fraction of the cost of active active.
- Reality: async replication means some recent writes can be lost in a forced failover.
- Reality: an untested failover plan usually fails on something small, like a missing secret.

**❌ Cons**

- Myth: three availability zones make a second region unnecessary.
- Myth: multi-region always means expensive active active everywhere.
- Myth: geo replication gives zero data loss.
- Myth: once the second region is deployed, the job is done.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Building the second region by hand | Settings drift and failover breaks | Deploy both regions from the same IaC code |
| Connection string points at a server name | App keeps writing to the dead primary | Use the failover group listener name |
| No quota in the secondary region | Autoscale fails exactly when needed | Raise vCPU quota there in advance |
| Only infrastructure replicated | Secrets, certificates and DNS are missing | Replicate Key Vault, certs and config too |
| Never failing back | Team does not know how to return | Practise failover and fail back every quarter |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why go multi-region if you already use zones? | Zones stop at the region boundary; RTO and RPO for a regional outage |
| Active passive vs active active? | Cost, RTO, and the database write model deciding what is possible |
| Front Door vs Traffic Manager? | Layer 7 anycast with probes versus DNS with TTL |
| How does an Azure SQL failover group work? | Async replica, listener names, planned vs forced failover |
| How do you prove the design works? | Scheduled drills, runbooks, fail back, measured RTO |

#### A weak answer and a strong one

> I would deploy the app in two regions so if one goes down the other one works.

> First I would agree RTO and RPO with the business. For a 15 minute RTO I would run warm standby: Front Door with priority origins and HTTPS probes, App Service in both regions from the same Terraform code, and an Azure SQL failover group with listener names. Replication is async, so I would add idempotency keys for payments. Then I would run a quarterly failover and fail back drill.

The strong answer starts from business targets, names concrete services, admits the data loss trade off and ends with testing.

---

## 11. Try This Today

Use an Azure free account and two free tier web apps. Delete everything afterwards.

- **Deploy:** create two F1 App Service web apps, one in Central India and one in South India, each returning its region name at `/healthz`.
- **Route:** run front-door.sh with your two host names. Front Door Standard has a small monthly base fee, so remove it the same day.
- **Fail:** stop the Central India app with `az webapp stop` and keep calling the Front Door endpoint with `curl`. Note how long until South India answers.
- **Clean up:** delete both resource groups.

---

## 12. Key Takeaways

- Zones protect a datacenter; a second region protects against a whole region failing.
- RTO and RPO decide the pattern: backup and restore, cold, warm standby or active active.
- Front Door gives one global URL with health probes and priority based failover.
- Azure SQL failover groups replicate asynchronously and give listener names that follow the primary.
- Build both regions from the same code and practise failover and fail back regularly.
- Next up is **Backup**, which covers the last line of defence when data itself is deleted or corrupted, something no replica can fix.
