# Business Continuity

*Azure › Reliability & Disaster Recovery*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-business-continuity

Aadhya ran the four person DevOps team at a health insurance company in Pune. Their claims platform handled cashless approvals for about 900 partner hospitals. Everything ran in Azure Central India: 14 VMs, an Azure SQL database, a storage account full of scanned bills and a Recovery Services vault with nightly backups. The audit file even had a document titled "DR Plan".

Then on the last Monday of the month, a networking fault in the region made the platform unreachable for 4 hours and 10 minutes. The DR plan was two pages written three years earlier. The vault used locally redundant storage, so every backup sat in the failed region. Nobody knew who could say "fail over", DNS was changed by hand from one laptop, and 2,600 claims queued up. The company later paid ₹11 lakh in partner penalties. Aadhya's manager asked one question in the review: "If this happens again next month, what exactly do we do?"

![Map of this topic. A black header node labelled Business Continuity points to a dashed box with six parts. Impact analysis, covering tiers, RTO and RPO, in yellow. Azure building blocks, covering backup, replication and failover, in yellow. Data outside the region, covering GRS vaults and restore tests. Hidden dependencies, covering DNS, secrets and quota. Runbooks and drills, covering Aadhya's second outage. And interview questions, what they really ask, in grey.](../images/azure-business-continuity/1796033983510-443537335.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Business Continuity Really Means

> 💡 **In one line**
> 
> Business continuity is the ability of the business to keep its critical services running, or bring them back within agreed limits, during and after a disruption, and disaster recovery is the technical part of that plan that restores systems and data.

People mix up three ideas, and that is how teams end up with a "DR plan" that cannot save them.

| Idea | Question it answers | Azure examples |
|---|---|---|
| High availability | Can the service survive a small failure without anyone noticing? | Availability zones, zone redundant SQL, load balancers |
| Disaster recovery | Can we restore systems and data after a big failure? | Azure Backup, Azure Site Recovery, SQL failover groups, GRS storage |
| Business continuity | Can the business keep serving customers, including people, process and communication? | All of the above plus runbooks, roles, partner contacts and drills |

Resiliency in Azure is a shared responsibility. Azure runs the platform and offers zones, region pairs and replication. Choosing, configuring and testing them is your job. A vault Microsoft runs perfectly does not help if you picked LRS for it.

---

## 2. Start With a Business Impact Analysis

A business impact analysis, or BIA, lists each business process, what it costs when it stops, and how long the business can live without it. You do it with operations, finance and support. Each resulting tier gets an RTO (how long it may be down) and an RPO (how much recent data it may lose).

| Process | Cost of one hour down | Tier | RTO | RPO |
|---|---|---|---|---|
| Cashless approvals for hospitals | Patients waiting, penalties per claim | 1 | 30 minutes | 5 minutes |
| Agent and broker portal | New policies delayed, no penalty | 2 | 4 hours | 1 hour |
| Monthly regulatory and finance reports | Small, can run a day late | 3 | 24 hours | 24 hours |

The numbers come from the business and someone senior signs them. Protection costs money, so tier 3 is allowed to be cheap. Aadhya found that only 4 of the 14 VMs were really tier 1.

---

## 3. Mapping Tiers to Azure Building Blocks

Once tiers exist, each one gets a recovery pattern that can actually meet its RTO and RPO.

![A decision diagram. A black node at the top, business impact analysis, rank every process, points to three tiers in a row. Tier 1, cashless approvals with RTO 30 minutes and RPO 5 minutes, in yellow. Tier 2, agent portal with RTO 4 hours and RPO 1 hour. Tier 3, monthly reports with RTO 24 hours and RPO 24 hours. Below, tier 1 leads to warm standby with a failover group and Site Recovery in yellow, tier 2 to pilot light with Site Recovery and a scripted deploy, and tier 3 to backup and restore with a GRS vault and cross region restore.](../images/azure-business-continuity/1796033984561-435544523.png)

*Each tier gets the cheapest pattern that still meets its RTO and RPO.*

| Pattern | What runs in the second region | Typical RTO | Relative cost |
|---|---|---|---|
| Active active | Full copy taking live traffic | Seconds to minutes | Highest, about double |
| Warm standby | Smaller running copy, data replicating | Minutes | High |
| Pilot light | Data replicating, compute created on failover | Tens of minutes to hours | Medium |
| Backup and restore | Only backup copies | Hours to a day | Lowest |

Azure Site Recovery replicates Azure VMs to another region continuously, with crash consistent recovery points every few minutes. You pay for replicated disks and the Site Recovery licence, but no compute runs in the target region until a failover, which suits pilot light and, with a database failover group, warm standby.

---

## 4. Data First: Copies Outside the Region

Rule one of the new plan: no tier 1 or tier 2 data may exist only inside Central India. The vault was recreated with geo redundant storage and Cross Region Restore. Vault redundancy can only be changed before any item is protected, so the old vault had to be replaced.

```bash
az backup vault create --name rsv-claims-cin --resource-group rg-claims-prod --location centralindia

az backup vault backup-properties set --name rsv-claims-cin --resource-group rg-claims-prod --backup-storage-redundancy GeoRedundant --cross-region-restore-flag True

az backup protection enable-for-vm --resource-group rg-claims-prod --vault-name rsv-claims-cin --vm vm-claims-app-01 --policy-name DefaultPolicy
```

*Create the vault, switch it to GRS with Cross Region Restore before protecting anything, then protect a VM.*

Cross Region Restore lets you restore in the paired region (South India for Central India) whenever you want, not only when Microsoft declares a disaster, so you can test it. Aadhya then checked that the nightly backups really ran.

```bash
az backup job list --resource-group rg-claims-prod --vault-name rsv-claims-cin --query "[].{op:properties.operation, item:properties.entityFriendlyName, status:properties.status, start:properties.startTime}" --output table
```

```plaintext
Op                    Item              Status     Start
--------------------  ----------------  ---------  -------------------------
Backup                vm-claims-app-01  Completed  2026-11-28T20:31:07+00:00
Backup                vm-claims-app-02  Completed  2026-11-28T20:31:09+00:00
ConfigureBackup       vm-claims-app-02  Completed  2026-11-28T09:12:44+00:00
```

The output above is from a Cloud Shell session; your names and times will differ. Backups also need protection from people. Keep soft delete on (14 days by default, longer with enhanced soft delete), and consider an immutable vault and multi user authorization with a Resource Guard so one compromised account cannot wipe every recovery point.

---

## 5. Replication and Failover for Tier 1

Backups have an RPO of hours. Tier 1 needed minutes, so the claims database and the documents got continuous replication.

```bash
az sql failover-group create --name fg-claims --resource-group rg-claims-prod --server sql-claims-cin --partner-server sql-claims-sin --partner-resource-group rg-claims-dr --failover-policy Manual --add-db claimsdb

az storage account update --name stclaimsdocs --resource-group rg-claims-prod --sku Standard_GZRS
```

*A failover group with a customer managed failover policy, and the documents account moved to geo zone redundant storage.*

The app now connects to the listener name `fg-claims.database.windows.net`, which always points at the current primary, so a failover does not need a connection string change. For the storage account, the most useful number during an incident is how far the secondary is behind.

```bash
az storage account show --name stclaimsdocs --resource-group rg-claims-prod --expand geoReplicationStats --query "geoReplicationStats.{status:status, lastSync:lastSyncTime, canFailover:canFailover}"
```

```plaintext
{
  "canFailover": true,
  "lastSync": "2026-11-29T06:48:12+00:00",
  "status": "Live"
}
```

Writes before *lastSync* are safe in the secondary region; later ones may be lost if you fail over now, so that gap is your real storage RPO. The four tier 1 VMs were protected with Site Recovery into South India and grouped into one recovery plan that fails them over in order.

---

## 6. The Dependencies Everyone Forgets

Aadhya traced one real claim request end to end and wrote down everything it touched. These items would have broken a perfectly replicated app.

| Dependency | What breaks in the other region | Fix |
|---|---|---|
| DNS records | Users still go to the dead region | Azure Front Door or Traffic Manager with health probes, low TTLs |
| Key Vault secrets and certificates | App starts but cannot read secrets | A second vault in the DR region kept in sync by the pipeline |
| Container images | New pods cannot pull images | Azure Container Registry Premium with geo replication |
| vCPU quota | Failover VMs fail to start | Request quota in South India ahead of time, consider capacity reservations |
| Firewall and partner IP allow lists | Hospital integrations reject the new IPs | Share DR public IPs with partners in advance |
| People access | On call cannot log in under pressure | Tested break glass accounts and documented roles |

> **Note**
> 
> Assume the primary region is completely gone. Every runbook step must work using only the secondary region and global services like Microsoft Entra ID.

---

## 7. The Runbook and the People

Half of the first outage was lost to confusion. The new plan named an incident commander per shift and a simple flow everyone rehearsed.

![Incident flow in two rows. First row, left to right: detect, from alerts and probes. Assess, for 15 minutes at most. Declare, where the commander decides, in yellow. An arrow goes down to the second row: fail over with the recovery plan, in yellow. Verify with smoke tests. Communicate through the status page, in black.](../images/azure-business-continuity/1796033985275-727289634.png)

*The hardest step is the decision in the middle, so the plan names who makes it and how long they may wait.*

1. **Detect:** Azure Monitor alerts and Front Door health probes page the on call engineer.
2. **Assess for at most 15 minutes:** check Azure Service Health and your dashboards.
3. **Declare:** the incident commander decides to fail over and records the time.
4. **Fail over data first:** run `az sql failover-group set-primary --name fg-claims --resource-group rg-claims-dr --server sql-claims-sin`, then the Site Recovery recovery plan for the VMs.
5. **Verify:** run smoke tests and check the latest claim IDs.
6. **Communicate:** update the status page and email partner hospitals from a prepared template.
7. **Fail back later:** once the primary is healthy, re protect and fail back in a planned window.

---

## 8. Drills, and Aadhya's Second Outage

A plan never run is a guess. A readiness check now runs every morning in a pipeline, and every quarter a Site Recovery test failover brings VMs up in an isolated virtual network while production replication carries on.

```bash
#!/usr/bin/env bash
set -euo pipefail

RG="rg-claims-prod"
VAULT="rsv-claims-cin"
STORAGE="stclaimsdocs"
SQL_SERVER="sql-claims-cin"
FG="fg-claims"
MAX_LAG=900
status=0

failed=$(az backup job list --resource-group "$RG" --vault-name "$VAULT" \
  --status Failed --query "length(@)" --output tsv)
echo "Failed backup jobs: $failed"
if [ "$failed" -gt 0 ]; then status=1; fi

last_sync=$(az storage account show --name "$STORAGE" --resource-group "$RG" \
  --expand geoReplicationStats --query geoReplicationStats.lastSyncTime --output tsv)
lag=$(( $(date -u +%s) - $(date -u -d "$last_sync" +%s) ))
echo "Storage geo sync lag: ${lag}s"
if [ "$lag" -gt "$MAX_LAG" ]; then status=1; fi

role=$(az sql failover-group show --name "$FG" --resource-group "$RG" \
  --server "$SQL_SERVER" --query replicationRole --output tsv)
echo "SQL failover group role on $SQL_SERVER: $role"
if [ "$role" != "Primary" ]; then status=1; fi

if [ "$status" -eq 0 ]; then echo "READY: all checks passed"; else echo "NOT READY: fix the items above"; fi
exit "$status"
```

*bc-check.sh: fails the pipeline if backups failed, storage replication is lagging more than 15 minutes, or the database is not primary where expected.*

```plaintext
Failed backup jobs: 0
Storage geo sync lag: 412s
SQL failover group role on sql-claims-cin: Primary
READY: all checks passed
```

The output above is from the daily pipeline run on a Linux agent; the lag will vary. For harder tests, Azure Chaos Studio experiments can shut down VMs or block traffic to prove the alerts and runbook work.

Seven months later the platform hit another serious regional problem. This time the alert fired at 10:02, the incident commander declared failover at 10:14, the failover group and recovery plan completed by 10:27, and Front Door was sending hospitals to South India at 10:31. Total impact was 29 minutes against a tier 1 RTO of 30, with no lost claims. Penalties paid: zero.

> 💡 **What changed**
> 
> Azure did not get more reliable between the two outages. What changed was a signed list of tiers, data that already lived in another region, a runbook with a named decision maker, and four rehearsals before the real thing.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: a BC plan covers people, decisions and communication, not only replicated infrastructure.
- Reality: Azure gives you the tools, but choosing redundancy and testing it is your responsibility.
- Reality: different tiers deserve different patterns, and most systems are fine with backup and restore.
- Reality: a restore is only proven once you have actually restored and opened the data.

**❌ Cons**

- Myth: we have backups, so we have business continuity.
- Myth: Microsoft will automatically move my workload if a region fails.
- Myth: everything must be active active across two regions.
- Myth: green backup jobs mean we can recover.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Vault left on LRS | Backups die with the region they protect | Choose GRS and Cross Region Restore before protecting items |
| RTO and RPO invented by engineers | Targets nobody funds or trusts | Run a BIA with the business and get sign off |
| No named decision maker | An hour lost debating whether to fail over | Name an incident commander and a time box |
| Testing only the happy path | Quota, DNS or secrets fail on the real day | Quarterly test failover using only the DR region |
| Forgetting failback | Stuck in DR for weeks, data drifting | Write and rehearse the failback steps too |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Difference between HA, DR and BC? | HA survives small failures, DR restores after big ones, BC adds people and process |
| How do you pick RTO and RPO? | Business impact analysis with stakeholders, tiers, cost trade off |
| Which Azure services do you use for DR? | Azure Backup with GRS and CRR, Site Recovery, failover groups, GZRS, Front Door |
| How do you know your DR works? | Scheduled test failovers, restore tests, daily readiness checks, Chaos Studio |
| What breaks during a real failover? | DNS, secrets, images, quota, partner allow lists, access |

#### A weak answer and a strong one

> We take daily backups of all VMs and the database, so if anything happens we can restore.

> We ran a business impact analysis and split systems into three tiers. Tier 1 uses a SQL failover group and Site Recovery into the paired region behind Front Door, tier 3 relies on a GRS vault with Cross Region Restore. A daily pipeline checks backups and replication lag, and every quarter we test failover using only the DR region. Our last real incident took 29 minutes against a 30 minute RTO.

---

## 11. Try This Today

Use an Azure free account and its starting credit, and delete the resource group afterwards.

- **Write a mini BIA:** for any app you know, list four processes with a tier, RTO and RPO.
- **Create a vault:** make a Recovery Services vault, set it to GeoRedundant with Cross Region Restore before protecting anything.
- **Protect and back up:** create a small B series VM, enable backup with DefaultPolicy and trigger an on demand backup from the portal.
- **Restore it:** restore it as a new VM, log in and time it; that is your real RTO for this pattern.
- **Check replication:** create a GZRS or GRS storage account and run the `geoReplicationStats` query from section 5.

---

## 12. Key Takeaways

- Business continuity is about keeping the business serving customers, and disaster recovery is the technical part of it.
- Start with a business impact analysis, then give each tier an RTO, an RPO and the cheapest pattern that meets them.
- Keep important data outside the region: GRS vaults with Cross Region Restore, GZRS storage, failover groups.
- Plan for hidden dependencies like DNS, secrets, images, quota and partner allow lists.
- Name a decision maker, rehearse with test failovers, and check readiness every day.
- Next up is **Resource Locks**, which starts the Governance module by showing how to stop anyone, including you, from deleting or changing critical resources by mistake.
