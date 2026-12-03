# RPO

*Azure › Reliability & Disaster Recovery*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-rpo

Aarav was one of three SREs at a digital lending company in Hyderabad. The app handled about 18,000 EMI repayments a day, and every repayment was written to one Azure SQL database in Central India. Loan agreements, signed as PDFs, went into a storage account. The disaster recovery document said one line: "Azure SQL has geo redundant backups, so we can restore in another region." Everyone had read it, and nobody had tested it.

Then the auditors asked for a DR drill. Aarav ran a geo restore into South India on a Tuesday morning and checked the newest row in the restored database. It was 47 minutes older than the newest row in production. In a real outage, those 47 minutes would have held 612 repayments worth about ₹41 lakh, money customers had already paid that the company would have no record of. The finance head asked a very fair question: how much data are we allowed to lose? Nobody had ever written that number down. That number has a name, and this lesson is about it.

![Map of this topic. A black header node labelled RPO points to a dashed box with six parts. What RPO means, data loss measured in time, in yellow. Azure options compared, backups, replicas and ASR, in yellow. Setting the target, per data type, with cost. Measuring the lag, SQL and storage checks. Replication is not backup, mistakes copy too. And interview questions, what they really ask, in grey.](../images/azure-rpo/1796033963348-267566513.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What RPO Actually Means

> 💡 **In one line**
> 
> Recovery Point Objective (RPO) is the maximum amount of data, measured as a window of time before a failure, that the business agrees it can afford to lose.

RPO looks backwards from the moment of disaster. If your RPO is 5 minutes, then after any failure you must be able to restore data that is no more than 5 minutes old.

RPO is an **objective**, a target the business sets. What your system actually achieves in a real event is sometimes called the recovery point actual. Aarav's company had no objective at all, and its actual was 47 minutes on a good day.

- **RPO answers:** how much data can we lose? It is about the age of your last good copy.
- **RTO answers:** how long can we be down? It is about time to restore service. That is the next topic.
- **Both are set per workload:** the payments ledger and the marketing blog never need the same numbers.

> RPO is not a feature you switch on. It is a promise, and your backup and replication design is how you keep it.

---

## 2. Where the Data Loss Comes From

Every protection method copies data from the primary to somewhere else. A backup copies on a schedule. Replication copies continuously but a little behind. Either way, there is a gap between the last safe copy and the moment of failure. That gap is your data loss.

![A vertical timeline of four steps. 10:00 recovery point, the last copy safely stored. Then 10:00 to 10:47, new writes only on the primary, highlighted in yellow as the risky window. Then 10:47 disaster, the primary region becomes unreachable. Finally, shown in black, restore from 10:00, so 47 minutes of writes are lost.](../images/azure-rpo/1796033964138-206558065.png)

*Whatever was written after the last recovery point lives only on the primary. If the primary goes, so does that data.*

This gives a simple rule: your real RPO is roughly the time between copies plus the time a copy takes to land safely. A daily backup gives an RPO of up to 24 hours. A replica that runs 3 seconds behind gives an RPO of about 3 seconds, as long as it stays healthy.

---

## 3. RPO of Common Azure Options

Each Azure data service offers several protection choices, and each lands at a very different RPO. The values below are the ones Microsoft documents for normal conditions. Check the current documentation for your tier before you promise anything.

| Option | How it copies data | Typical RPO |
|---|---|---|
| Azure SQL point in time restore | Automated full, differential and log backups, logs about every 10 minutes | Minutes, same region |
| Azure SQL geo restore | Backups copied to the paired region | Up to 1 hour |
| Azure SQL geo replication or failover group | Continuous asynchronous replication to another region | About 5 seconds |
| Storage account GRS or GZRS | Asynchronous copy to the secondary region | Typically under 15 minutes, no SLA |
| Azure Backup for VMs, standard policy | One snapshot a day | Up to 24 hours |
| Azure Backup for VMs, enhanced policy | Several snapshots a day | As low as 4 hours |
| Azure Site Recovery for VMs | Continuous disk replication, crash consistent points every 5 minutes | Minutes |
| Cosmos DB, multi region, strong consistency | Writes confirmed across regions | Zero |

The same database can sit anywhere from 5 seconds to 1 hour of loss, which is why the drill came back with 47 minutes.

---

## 4. Setting the RPO With the Business

Engineers should not pick the RPO alone. It is a business decision about money and risk, and engineering supplies the price of each option. Aarav ran it in five steps.

1. **List the data stores:** loans database, document storage, Redis cache, analytics warehouse.
2. **Ask what one hour of loss costs:** for the loans database it meant about 780 repayments and a manual reconciliation with the payment gateway reports.
3. **Agree a number per store:** loans database under 1 minute, documents under 15 minutes, analytics 24 hours, cache none because it can be rebuilt.
4. **Map each number to an Azure option:** failover group for the database, GZRS for documents, daily backup for analytics.
5. **Write it down and test it:** a DR drill every quarter, with the measured recovery point recorded.

| Data store | Agreed RPO | Azure option | Extra monthly cost (approx.) |
|---|---|---|---|
| Loans database | Under 1 minute | Failover group to South India | A second database of the same size |
| Loan agreement PDFs | Under 15 minutes | GZRS storage | Roughly double LRS storage price |
| Analytics warehouse | 24 hours | Daily geo redundant backup | Small |
| Redis cache | Not needed | Rebuild from the database | Nothing |

> **Note**
> 
> A smaller RPO always costs more. A tighter number for every store is the most common way DR budgets blow up.

---

## 5. Measuring Azure SQL Replication Lag

Once a geo replica exists, its lag is your live RPO. Azure SQL exposes it through a dynamic management view on the primary database. Aarav ran it with go sqlcmd using Microsoft Entra sign in.

```bash
sqlcmd -S tcp:lendfast-sql-ci.database.windows.net,1433 -d loans \
  --authentication-method ActiveDirectoryDefault \
  -Q "SELECT partner_server, role_desc, replication_state_desc, replication_lag_sec, last_replication FROM sys.dm_geo_replication_link_status;"
```

*Run on the primary. The view has one row per geo replication link.*

On a healthy link the output looks like this; your values will differ.

```plaintext
partner_server   role_desc  replication_state_desc  replication_lag_sec  last_replication
---------------  ---------  ----------------------  -------------------  ----------------------------------
lendfast-sql-si  PRIMARY    CATCH_UP                2                    2026-11-24 10:42:17.4810000 +00:00

(1 row affected)
```

- **replication_state_desc:** CATCH_UP means the secondary is in sync and receiving changes. SEEDING means the first copy is still being built.
- **replication_lag_sec:** how many seconds of committed data the secondary is behind. This is the number to graph and alert on.
- **last_replication:** when the primary last got an acknowledgement from the secondary.

A lag of 2 seconds fits a 1 minute RPO with lots of room. If a heavy batch job pushes it to 90 seconds, you are breaking the promise even though nothing is down.

---

## 6. Measuring Storage Lag With Last Sync Time

Geo redundant storage copies blobs asynchronously, so the secondary region is always a little behind. Azure reports how far behind as the **Last Sync Time**: every write before that time is safely in the secondary region, and anything after it might not be.

```bash
az storage account show --name lendfastdocs --resource-group rg-lendfast-prod \
  --expand geoReplicationStats --query geoReplicationStats
```

*Works in Azure Cloud Shell or any machine with the Azure CLI signed in.*

For an account with GZRS the output looks like this, trimmed to the fields that matter.

```plaintext
{
  "canFailover": true,
  "lastSyncTime": "2026-11-24T10:39:51+00:00",
  "status": "Live"
}
```

Aarav wrapped this in a small script that runs every 5 minutes from a pipeline and fails when the lag crosses the agreed 15 minutes.

```bash
#!/usr/bin/env bash
set -euo pipefail

ACCOUNT="lendfastdocs"
RG="rg-lendfast-prod"
RPO_MINUTES=15

last_sync=$(az storage account show \
  --name "$ACCOUNT" \
  --resource-group "$RG" \
  --expand geoReplicationStats \
  --query geoReplicationStats.lastSyncTime \
  --output tsv)

lag_seconds=$(( $(date -u +%s) - $(date -u -d "$last_sync" +%s) ))
lag_minutes=$(( lag_seconds / 60 ))

echo "Last sync: $last_sync (${lag_minutes} min behind)"

if (( lag_minutes > RPO_MINUTES )); then
  echo "ALERT: geo replication lag ${lag_minutes} min is above RPO ${RPO_MINUTES} min" >&2
  exit 1
fi
```

*check-geo-lag.sh, checked with shellcheck. It uses GNU date, which Cloud Shell and Linux runners have.*

```plaintext
Last sync: 2026-11-24T10:39:51+00:00 (2 min behind)
```

![Two rows showing how lag is watched. Top row: the loan app commits a repayment, the primary SQL database in Central India stores it, and asynchronous replication, highlighted in yellow, sends it on without making the commit wait. Bottom row: the geo secondary in South India stays a few seconds behind, a lag check highlighted in yellow runs every 5 minutes, and an alert in black fires when the lag goes above the RPO.](../images/azure-rpo/1796033964889-669636590.png)

*Asynchronous replication keeps writes fast, so the secondary is always slightly behind. Watching that gap is how you know the RPO still holds.*

---

## 7. Aarav's Fix, and Why Backups Still Matter

With numbers agreed, Aarav moved the loans database into a failover group with a secondary in South India. The team wrote it in Terraform so the DR setup lived in the same repository as everything else.

```hcl
resource "azurerm_mssql_database" "loans" {
  name      = "loans"
  server_id = azurerm_mssql_server.primary.id
  sku_name  = "GP_Gen5_4"
  short_term_retention_policy {
    retention_days = 14
  }
}

resource "azurerm_mssql_failover_group" "loans" {
  name      = "fg-lendfast"
  server_id = azurerm_mssql_server.primary.id
  databases = [azurerm_mssql_database.loans.id]

  partner_server {
    id = azurerm_mssql_server.secondary.id
  }

  read_write_endpoint_failover_policy {
    mode = "Manual"
  }
}
```

*Part of the module, checked with terraform validate on azurerm 4.x. The two servers are defined in the same file.*

Two details here protect the RPO. The failover policy is `Manual`, so a human decides when to switch regions. And point in time restore keeps 14 days of backups instead of the default 7.

#### Planned versus forced failover

When both regions are healthy, a planned failover waits until the secondary is fully in sync, so no data is lost. When the primary region is down, you have to force it, and whatever was still in flight is gone. That gap is exactly your replication lag.

```bash
az sql failover-group set-primary --name fg-lendfast \
  --resource-group rg-lendfast-prod --server lendfast-sql-si \
  --allow-data-loss
```

*Run against the secondary server. Without --allow-data-loss this is a planned failover with zero data loss.*

> 💡 **Replication copies mistakes too**
> 
> A replica protects you from losing a region, not from a bad query. If someone runs an UPDATE without a WHERE clause at 11:40, the replica has the same damage two seconds later. For that case your RPO comes from point in time restore, which can bring the database back to 11:39 as a new copy.

```bash
az sql db restore --resource-group rg-lendfast-prod --server lendfast-sql-ci \
  --name loans --dest-name loans-1139 --time "2026-11-24T06:09:00Z"
```

*Restores a new database as it was at 11:39 IST. The time is given in UTC.*

At the next drill, Aarav forced a failover of a test copy under load. The measured loss was 3 seconds of writes, well inside the 1 minute target, and the finance head finally had a number to give the auditors.

---

## 8. Common Myths

**✅ Pros**

- Reality: a replica with zero lag still copies deletes and bad updates, so you need backups as well.
- Reality: geo redundant backups have an RPO of up to an hour, which is very different from near zero.
- Reality: RPO is set per data store, and most stores can accept far more loss than the main ledger.
- Reality: only a drill tells you the recovery point you actually get.

**❌ Cons**

- Myth: once we have a replica, backups are optional.
- Myth: geo redundant means no data loss.
- Myth: every system should have an RPO of zero.
- Myth: if the dashboard says replication is healthy, the RPO is met.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No written RPO | Everyone assumes a different number until an outage | Agree a number per data store and document it |
| Treating geo restore as near zero loss | Up to an hour of data is missing after a regional outage | Use geo replication or a failover group for critical data |
| Only alerting when replication breaks | Lag grows quietly past the target | Alert on replication_lag_sec and Last Sync Time |
| Using a replica as the only protection | A bad delete reaches every copy | Keep point in time restore with enough retention |
| Forgetting non database data | Files in storage or VM disks lose far more than the database | Give storage and VMs their own RPO and option |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is RPO? | Maximum acceptable data loss measured in time, set by the business, per workload |
| How is RPO different from RTO? | RPO is data loss looking back, RTO is downtime looking forward |
| How do you get a low RPO for Azure SQL? | Geo replication or a failover group, monitored with replication_lag_sec |
| Does a replica replace backups? | No, replication copies logical damage, so point in time restore is still needed |
| What RPO does GRS give? | Asynchronous, typically under 15 minutes, no SLA, watch Last Sync Time |

#### A weak answer and a strong one

> RPO is recovery point objective. We keep it low by taking backups regularly in Azure.

> RPO is the most data the business agrees to lose, measured in time. I set it per data store: our loans database needed under a minute, so we used a failover group to South India and alerted when replication lag passed 30 seconds. Documents were fine at 15 minutes with GZRS. We still kept 14 days of point in time restore, because a replica copies a bad delete too. Our last drill measured 3 seconds of loss.

The strong answer gives a number per store, names the Azure option, explains how lag is watched and finishes with a measured result.

---

## 11. Try This Today

You can see a real recovery point in under an hour on an Azure free account.

- **Create a database:** make a small serverless Azure SQL database, using the free offer if your subscription has it, and add a table with a timestamp column.
- **Write rows:** insert a row every minute for 15 minutes with a small loop in Cloud Shell.
- **Restore:** run `az sql db restore` with `--time` set to 5 minutes ago, then check the newest row in the restored copy.
- **Check storage:** create a storage account with GRS and run the `geoReplicationStats` command to see its Last Sync Time.
- **Clean up:** delete the resource group so nothing keeps billing.

---

## 12. Key Takeaways

- RPO is the maximum data loss the business accepts, measured as time before the failure.
- Your real RPO is the gap between the last safe copy and the failure, so it comes from your backup and replication design.
- Azure options range from about 5 seconds with geo replication to 24 hours with daily VM backup.
- Watch replication_lag_sec for Azure SQL and Last Sync Time for storage, and alert before the target is crossed.
- Replication does not replace backups, because mistakes replicate too.
- Next up is **RTO**, which looks at the other side of the problem: how long the business can be down and how to restore service within that time.
