# Database Cost Optimization

*Azure › Cost Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-database-cost-optimization

Aarav was the platform engineer at a B2B billing SaaS company in Ahmedabad that generated GST invoices for about 140 small and medium businesses. Each customer had its own Azure SQL database, because that is what the first architect had built. In October the Azure invoice was ₹14.2 lakh, and databases alone were ₹6.4 lakh of it, more than all the VMs put together.

When Aarav listed the resources, the reasons were plain. The main database ran on Business Critical with 16 vCores at 18% average CPU. All 140 tenant databases sat on their own Standard S2 tier, most of them idle for 20 hours a day. Three PostgreSQL servers for QA ran General Purpose with zone redundant high availability, all night and all weekend. And a Cosmos DB container for audit events was fixed at 20,000 RU/s since a Diwali sale a year earlier, keeping every event forever. The founders wanted the database line cut in half without a single failed invoice.

![Map of this topic. A black header node reads Database Cost Optimization and points to six parts in a dashed box. Right tier and model, serverless and Hyperscale, in yellow. Cosmos DB throughput, autoscale, TTL and indexing, in yellow. Elastic pools for many small databases, in white. Commit and license, reserved capacity and Azure Hybrid Benefit, in white. PostgreSQL and MySQL, burstable sizes and stopping servers at night, in white. Interview questions, what they really ask, in grey.](../images/azure-database-cost-optimization/1796033722874-370517586.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Database Cost Optimization Means

> 💡 **In one line**
> 
> Database cost optimization means paying for the database capacity your queries actually use, by choosing the right service tier and compute model, sharing capacity where load is uneven, expiring data you do not need, and committing only to the steady baseline.

A managed database bill on Azure is never one number. Know which meter you are fighting before you change anything:

| Meter | Azure SQL Database | PostgreSQL or MySQL flexible server | Cosmos DB |
|---|---|---|---|
| Compute | vCores or DTUs per hour, or per second used on serverless | vCores of the chosen SKU per hour | Provisioned RU/s per hour, or RUs consumed on serverless |
| Storage | Data and log size | Provisioned storage size, even if empty | GB stored, including indexes |
| Backups | Extra charge beyond the included backup storage | Extra charge beyond the included backup storage | Two periodic backup copies included |
| High availability | Built into the tier | A standby server doubles compute | Each extra region multiplies throughput cost |
| Licence | Included unless you use Hybrid Benefit | No licence, open source engines | None |

---

## 2. Measure Before You Change a Tier

Start with an inventory. This shows every database on a logical server and what it is paying for:

```bash
az sql db list -g rg-billing -s sql-billing \
  --query "[].{Name:name, Sku:currentSku.name, Capacity:currentSku.capacity}" \
  --output table
```

*`currentSku.capacity` is vCores for vCore databases and DTUs for DTU databases.*

Trimmed output from Aarav's server; yours will differ:

```plaintext
Name             Sku       Capacity
---------------  --------  ----------
master           System    0
billing-main     BC_Gen5   16
reports-db       GP_Gen5   4
tenant-acme      Standard  50
tenant-bluefin   Standard  50
tenant-kesar     Standard  50
```

Then look at real usage for a full week, including the peak:

```bash
DB_ID=$(az sql db show -g rg-billing -s sql-billing -n billing-main --query id -o tsv)
az monitor metrics list --resource "$DB_ID" \
  --metric cpu_percent \
  --aggregation Average Maximum \
  --interval P1D --offset 7d --output table
```

```plaintext
Timestamp                  Name             Average    Maximum
-------------------------  ---------------  ---------  ---------
2026-11-23 00:00:00+00:00  CPU percentage   17.42      41.3
2026-11-24 00:00:00+00:00  CPU percentage   18.95      44.8
2026-11-25 00:00:00+00:00  CPU percentage   18.11      39.6
2026-11-26 00:00:00+00:00  CPU percentage   19.27      46.1
2026-11-27 00:00:00+00:00  CPU percentage   17.88      42.0
2026-11-28 00:00:00+00:00  CPU percentage   9.34       21.5
2026-11-29 00:00:00+00:00  CPU percentage   8.71       19.9
```

Before cutting vCores, open **Query Performance Insight** in the portal. Often two or three slow queries burn most of the CPU, and an index fixes them for free.

---

## 3. Azure SQL Database: Pick the Right Tier and Compute Model

| Tier | Built for | Cost angle |
|---|---|---|
| General Purpose | Most business apps | Cheapest vCore tier; remote storage |
| Business Critical | Very low latency, in memory OLTP, a free readable replica | Much more per vCore, because it runs extra replicas on local SSD |
| Hyperscale | Large or fast growing databases, quick scale and fast restores | Compute and storage billed separately; named replicas add cost |
| General Purpose serverless | Dev, test and apps with idle hours | Billed per second for vCores used; can auto pause |

Aarav's main database did not need Business Critical latency, so it moved to General Purpose with 8 vCores, which still left headroom over the 46% peak:

```bash
az sql db update -g rg-billing -s sql-billing -n billing-main \
  --edition GeneralPurpose --family Gen5 --capacity 8
```

*The change is online; connections drop briefly at the switch, so retry logic in the app matters.*

The reporting database was used only during office hours, so it went serverless with auto pause:

```bash
az sql db update -g rg-billing -s sql-billing -n reports-db \
  --edition GeneralPurpose --compute-model Serverless --family Gen5 \
  --capacity 4 --min-capacity 0.5 --auto-pause-delay 60
```

*Scales between 0.5 and 4 vCores. After 60 idle minutes it pauses and compute billing stops; storage is still billed.*

If the database is built with Terraform, the same settings live in code:

```hcl
resource "azurerm_mssql_database" "reports" {
  name                        = "reports-db"
  server_id                   = azurerm_mssql_server.billing.id
  sku_name                    = "GP_S_Gen5_4"
  min_capacity                = 0.5
  auto_pause_delay_in_minutes = 60
  max_size_gb                 = 64
}
```

*`GP_S` in the SKU name means General Purpose serverless.*

> **Note**
> 
> The first connection after a pause waits while the database resumes. That is fine for reports and dev, and wrong for a checkout API.

---

## 4. Elastic Pools for Many Small Databases

Per tenant databases are the classic case for an **elastic pool**. Each tenant is busy at a different hour, so 140 separate peaks waste money. A pool buys one block of vCores that all databases share.

![Elastic pool mechanism. A dashed box at the top holds three tenant databases side by side: Tenant A on S2 with 50 DTU and idle, Tenant B on S2 with 50 DTU and busy at 10 AM, and Tenant C on S2 with 50 DTU and idle. An arrow leads down to the elastic pool, 8 vCores shared by 140 databases, in yellow. Next, each database uses 0 to 2 vCores as needed. At the bottom, in black, one bill for the pool, not 140 separate peaks.](../images/azure-database-cost-optimization/1796033726137-590698665.png)

*Uneven load across many databases is exactly what a pool absorbs.*

```bash
az sql elastic-pool create -g rg-billing -s sql-billing -n tenants-pool \
  --edition GeneralPurpose --family Gen5 --capacity 8 \
  --db-min-capacity 0 --db-max-capacity 2
```

*Every database may use up to 2 vCores, and none reserves capacity while idle.*

Moving the tenants is a small loop. Each move is online:

```bash
#!/usr/bin/env bash
set -euo pipefail

RG=rg-billing
SERVER=sql-billing
POOL=tenants-pool

az sql db list -g "$RG" -s "$SERVER" \
  --query "[?starts_with(name, 'tenant-')].name" -o tsv |
while read -r db; do
  echo "Moving $db"
  az sql db update -g "$RG" -s "$SERVER" -n "$db" --elastic-pool "$POOL" --output none
done
```

```plaintext
Moving tenant-acme
Moving tenant-bluefin
Moving tenant-kesar
...
```

Watch the pool's `cpu_percent` for a week afterwards. If one tenant keeps hitting the per database cap, give that tenant its own database rather than growing the whole pool.

---

## 5. PostgreSQL and MySQL Flexible Server

Azure Database for PostgreSQL and Azure Database for MySQL flexible servers offer three compute tiers: Burstable, General Purpose and Memory Optimized. Dev and QA servers rarely need anything above Burstable, and they never need high availability. Burstable does not support HA, so turn HA off first:

```bash
az postgres flexible-server update -g rg-billing-dev -n pg-qa-01 --high-availability Disabled
az postgres flexible-server update -g rg-billing-dev -n pg-qa-01 --tier Burstable --sku-name Standard_B2ms
```

*Zone redundant HA runs a full standby server, which roughly doubles compute cost.*

Outside working hours, stop the server. A stopped flexible server does not bill compute, but Azure starts it again automatically after 7 days, so a weekly schedule must stop it again:

```bash
az postgres flexible-server stop -g rg-billing-dev -n pg-qa-01
az postgres flexible-server show -g rg-billing-dev -n pg-qa-01 --query state -o tsv
```

```plaintext
Stopped
```

Two storage facts catch people out. Provisioned storage is billed even when empty, and on flexible server you cannot shrink it later, so start small and let storage autogrow handle growth. Keep backup retention at the 7 day default for dev, and pay for geo redundant backups only where a recovery plan needs them.

---

## 6. Cosmos DB: Throughput, TTL and Indexing

Cosmos DB bills mainly for throughput in request units per second (RU/s). Choosing the right throughput model is the biggest lever.

![Cosmos DB throughput decision. A black node asks what traffic looks like for a container. It leads to a traffic pattern question with three branches. Low and rare traffic goes to serverless, pay per RU used, in yellow. Traffic that is spiky by hour goes to autoscale, which runs between 10% and 100% of the max RU/s, in yellow. Steady traffic all day goes to manual throughput plus reserved capacity, in white.](../images/azure-database-cost-optimization/1796033727636-764768724.png)

*Match the throughput model to the traffic shape of each container.*

Aarav's audit container peaked only during month end invoice runs, so autoscale fit it. Autoscale bills each hour for the highest RU/s it reached, and never drops below 10% of the maximum:

```bash
az cosmosdb sql container throughput migrate -g rg-billing -a cosmos-billing \
  -d audit -n events -t autoscale
az cosmosdb sql container throughput update -g rg-billing -a cosmos-billing \
  -d audit -n events --max-throughput 6000
```

*Quiet hours now bill at 600 RU/s instead of a fixed 20,000.*

Two more settings cut both RU and storage. A default time to live deletes old items automatically, and a lean indexing policy stops every write from updating indexes nobody queries:

```json
{
  "indexingMode": "consistent",
  "includedPaths": [
    { "path": "/tenantId/?" },
    { "path": "/createdAt/?" }
  ],
  "excludedPaths": [
    { "path": "/*" }
  ]
}
```

*index-policy.json: index only the two fields the app filters on.*

```bash
az cosmosdb sql container update -g rg-billing -a cosmos-billing \
  -d audit -n events --ttl 7776000 --idx @index-policy.json
```

*`--ttl` is in seconds, so 7776000 keeps events for 90 days.*

---

## 7. Reserved Capacity and Azure Hybrid Benefit

After the shape is right, commit to the steady part. Azure SQL Database, SQL Managed Instance, PostgreSQL and MySQL flexible servers support reservations on vCores for 1 or 3 years, and Cosmos DB supports reserved capacity in blocks of RU/s. If the company already owns SQL Server licences with Software Assurance, Azure Hybrid Benefit removes the licence part of the vCore price:

```bash
az sql db update -g rg-billing -s sql-billing -n billing-main --license-type BasePrice
```

*`BasePrice` turns on Hybrid Benefit; `LicenseIncluded` is the default. Confirm licence entitlement before using it.*

> 💡 **The rule that saves the most**
> 
> Fix the tier, pool the small databases, expire old data, then commit. A reservation on a 16 vCore Business Critical database that needed 8 General Purpose vCores is three years of paying for the mistake.

---

## 8. Aarav's Cleanup, Step by Step

1. **Week 1:** listed every database, its SKU and a week of CPU and storage metrics, and fixed the two heaviest queries with indexes.
2. **Week 2:** moved billing-main from Business Critical 16 vCores to General Purpose 8 vCores, with app retry logic tested in staging first.
3. **Week 3:** created tenants-pool and moved all 140 tenant databases into it with the loop above.
4. **Week 4:** made reports-db serverless, switched the QA PostgreSQL servers to Burstable without HA, and stopped them every evening.
5. **Week 5:** moved the audit container to autoscale with a 6,000 RU/s ceiling, a 90 day TTL and a lean indexing policy.
6. **Week 6:** bought a 1 year reservation for the pool and main database vCores, sized to the new baseline.

The November database line came to ₹3.1 lakh, down 52%, and the month end invoice run finished on time with the pool absorbing the spike.

---

## 9. Myths and Mistakes Beginners Make

**✅ Pros**

- Reality: most business apps run well on General Purpose; Business Critical is for specific latency needs.
- Reality: an elastic pool usually costs far less than many single databases with uneven load.
- Reality: a stopped flexible server restarts by itself after 7 days, so schedule the stop.

**❌ Cons**

- Myth: production databases must always be on the most expensive tier.
- Myth: one database per tenant means paying for each one separately.
- Myth: stopping a dev PostgreSQL server once keeps it off forever.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Sizing Cosmos DB for the sale day all year | Paying peak RU/s every hour | Use autoscale with a sensible max |
| Indexing every property in Cosmos DB | Every write costs more RUs | Include only the paths you query |
| Over provisioning flexible server storage | Billed for empty GB that cannot be shrunk | Start small and enable storage autogrow |
| Serverless for a latency sensitive API | Users wait while a paused database resumes | Use provisioned compute for always on apps |
| Zone redundant HA on dev servers | Compute cost roughly doubles | Keep HA for production only |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| When would you use an elastic pool? | Many databases with uneven, non overlapping peaks, per tenant SaaS |
| Serverless vs provisioned Azure SQL? | Per second billing and auto pause for idle hours; resume delay for the first connection |
| How do you cut Cosmos DB cost? | Right throughput model, autoscale max, TTL, lean indexing policy |
| General Purpose vs Business Critical? | Remote storage vs local SSD replicas, latency needs, much higher cost per vCore |
| What still bills on a stopped flexible server? | Storage and backups; it auto starts after 7 days |

#### A weak answer and a strong one

> I would move the database to a smaller tier to save money.

> First I measure CPU, storage and the top queries for a week, because a missing index often looks like a capacity problem. Then I match the model to the load: elastic pools for many small tenant databases, serverless for reports and dev, General Purpose unless latency truly needs Business Critical, and autoscale with TTL for Cosmos DB. Reservations come last on the new baseline. That plan took our database bill from ₹6.4 lakh to ₹3.1 lakh a month.

The strong answer treats cost as a design choice per workload, not one blunt downgrade.

---

## 11. Try This Today

Azure SQL Database has a free offer: each subscription can run up to 10 General Purpose serverless databases with a monthly free amount of vCore seconds and storage.

- **Create:** a free offer database from the portal, choosing the option to apply the free offer, with auto pause set when the free amount is used up.
- **Inspect:** run `az sql db show` on it and find `autoPauseDelay`, `minCapacity` and the SKU name.
- **Watch it pause:** leave it idle and check `az sql db show --query status -o tsv` until it shows Paused.
- **Cosmos DB:** create a free tier account and try changing a container to autoscale and adding a TTL.
- **Clean up:** delete the resource group so nothing keeps billing.

---

## 12. Key Takeaways

- Know the meter: compute, storage, backups, HA replicas and licences each cost separately.
- Measure CPU, storage and top queries before choosing a smaller tier.
- Use elastic pools for many small databases and serverless for idle hours.
- On flexible servers, use Burstable and no HA for dev, and remember the 7 day auto start.
- For Cosmos DB, match throughput to traffic, set TTL and index only what you query.
- Next up is **Compute Cost Optimization**, which applies the same thinking to VMs, scale sets and AKS nodes.
