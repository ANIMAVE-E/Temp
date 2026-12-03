# Reliability

*Azure › Enterprise Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-reliability

Yuvan was the only SRE at an online pharmacy in Pune that delivered medicines to about 40,000 customers a day. The checkout API ran on an Azure App Service plan with two instances in Central India, and every order was written to a single Azure SQL database. It had worked for eighteen months without trouble, so nobody thought much about it.

Then on a Saturday evening, a hardware problem in one datacenter of the region made the database unreachable for 52 minutes. Both App Service instances were healthy and kept answering, but every checkout failed with a timeout. About 9,400 carts were abandoned and the finance team later put the loss at roughly ₹23 lakh. On Monday the CTO asked Yuvan a simple question: what availability are we promising, and how long are we allowed to be down? Yuvan had no number to give. This lesson walks through how Yuvan found that number and then built a design that could actually meet it.

![Map of this topic. A black header node labelled Reliability points to a dashed box with six parts. Targets first, covering SLA, SLO, RTO and RPO, in yellow. Zones and regions, the layers of redundancy, in yellow. Self healing, health checks and retries. Regional failover, Front Door and failover groups. Proving it works, drills and Chaos Studio. And interview questions, what they really ask, in grey.](../images/azure-reliability/1796033500236-812649237.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Reliability Means in the Well-Architected Framework

> 💡 **In one line**
> 
> Reliability is the Well-Architected pillar about a workload staying available and recovering quickly when things fail, measured against targets the business has agreed to, not against hope.

Reliability does not mean nothing ever fails. Disks die, deployments go wrong, a zone has a bad day. A reliable workload expects these failures, limits how far they spread and recovers within an agreed time. Microsoft describes the pillar with five design principles:

- **Design for business requirements:** set targets per user flow, because checkout matters more than the order history page.
- **Design for resilience:** remove single points of failure with redundancy and handle transient faults in code.
- **Design for recovery:** have a tested plan to restore service and data when resilience is not enough.
- **Design for operations:** build in health checks, monitoring and alerts so problems are seen early.
- **Keep it simple:** every extra moving part is one more thing that can break.

The pillar also has a checklist of recommendations numbered RE:01 to RE:10, covering things like identifying critical flows, failure mode analysis, setting reliability targets, redundancy, scaling, self preservation, testing, disaster recovery and health modelling. Yuvan used it as a to do list.

---

## 2. Targets First: SLA, SLO, RTO and RPO

Before buying any redundancy, agree on four numbers with the business.

| Term | What it means | Yuvan's checkout value |
|---|---|---|
| SLA | What Azure promises for one service, with service credits if missed | Read from the Azure SLA page per service |
| SLO | Your own internal availability target for a user flow | 99.95% per month for checkout |
| RTO | Maximum time to restore service after a failure | 15 minutes |
| RPO | Maximum data loss you accept, measured in time | Under 1 minute of orders |

An availability percentage is easier to discuss as minutes. For a 30 day month:

| Availability | Allowed downtime per month | Allowed downtime per year |
|---|---|---|
| 99% | 7 hours 12 minutes | About 3.65 days |
| 99.9% | 43.2 minutes | About 8.8 hours |
| 99.95% | 21.6 minutes | About 4.4 hours |
| 99.99% | 4.3 minutes | About 53 minutes |

#### Composite SLA

When a request passes through several services in a chain, you multiply their availabilities. Using example figures of 99.99% for Front Door, 99.95% for App Service and 99.99% for Azure SQL, the chain gives 0.9999 × 0.9995 × 0.9999, which is about 99.93%, or roughly 30 minutes of allowed downtime a month. That already misses a 99.95% SLO before a single bug ships. SLA figures depend on the tier and configuration and Microsoft updates them, so always read the current numbers for your exact setup.

> **Note**
> 
> A chain is weaker than its weakest link. Two independent copies of the chain in parallel are far stronger, which is why redundancy is the main tool of this pillar.

---

## 3. Layers of Redundancy in Azure

Azure gives you redundancy at several levels. Each level survives a bigger failure and costs more.

![A vertical ladder of four redundancy levels from top to bottom. Single instance, one VM, where one failure kills it. Availability set, which survives a rack failure. Availability zones, which survive a datacenter failure, highlighted in yellow. Two regions, which survive a regional outage, shown as the black final level.](../images/azure-reliability/1796033502128-893572302.png)

*Climb only as high as your targets need. Each step up adds cost and complexity.*

| Option | Protects against | Typical RTO | Extra cost |
|---|---|---|---|
| Availability set | Rack, power or host failure inside one datacenter | Minutes, automatic | Low |
| Zone redundant service | Loss of one datacenter (zone) in the region | Seconds to minutes, automatic | Low to medium |
| Active passive multi region | Loss of the whole region | Minutes, needs tested failover | High |
| Active active multi region | Loss of the whole region | Near zero | Highest, plus data complexity |

An **availability zone** is a physically separate group of datacenters inside a region, with its own power, cooling and network. Regions with zones usually have three. Many services, including App Service Premium plans and Azure SQL Database, offer a zone redundant option where Azure spreads instances or replicas across zones for you. Central India supports zones, and its paired region for disaster recovery is South India.

---

## 4. Building a Zone Redundant Checkout

Yuvan's first fix was to survive a single zone failure, which is exactly what hurt them. First check that the region and VM size support zones.

```bash
az vm list-skus --location centralindia --zone --resource-type virtualMachines --size Standard_D2s_v5 --output table
```

*Lists the zones where this VM size is available in Central India.*

```plaintext
ResourceType     Locations     Name             Zones    Restrictions
---------------  ------------  ---------------  -------  --------------
virtualMachines  centralindia  Standard_D2s_v5  1,2,3    None
```

A zone redundant App Service plan should run at least three instances, one per zone, and older plans cannot switch it on in place, so Yuvan created a new plan and moved the app to it. The database could be switched in place.

```bash
az appservice plan create --resource-group rg-pharma-prod --name asp-checkout-prod --location centralindia --sku P1v3 --is-linux --number-of-workers 3 --zone-redundant

az sql db update --resource-group rg-pharma-prod --server sql-pharma-cin --name pharmadb --zone-redundant true
```

*Three workers spread over three zones, and a database with replicas in different zones.*

```bash
az appservice plan show --resource-group rg-pharma-prod --name asp-checkout-prod --query "{sku:sku.name, workers:sku.capacity, zoneRedundant:zoneRedundant}" --output json
```

```plaintext
{
  "sku": "P1v3",
  "workers": 3,
  "zoneRedundant": true
}
```

The team keeps infrastructure in Terraform, so the same settings went into code. In the azurerm provider the flag for App Service is `zone_balancing_enabled`.

```hcl
resource "azurerm_service_plan" "checkout" {
  name                   = "asp-checkout-prod"
  resource_group_name    = azurerm_resource_group.prod.name
  location               = azurerm_resource_group.prod.location
  os_type                = "Linux"
  sku_name               = "P1v3"
  worker_count           = 3
  zone_balancing_enabled = true
}

resource "azurerm_mssql_database" "orders" {
  name           = "pharmadb"
  server_id      = var.sql_server_id
  sku_name       = "GP_Gen5_4"
  zone_redundant = true
}
```

*Validated with terraform validate on azurerm 4.x.*

---

## 5. Self Healing: Health Checks and Retries

Redundancy only helps if bad instances are noticed and avoided. Yuvan added two endpoints to the app: a shallow `/livez` that only says the process is alive, and a deep `/healthz` that also touches the database.

```python
import os

import pyodbc
from flask import Flask, jsonify

app = Flask(__name__)


@app.get("/livez")
def livez():
    return jsonify(status="ok"), 200


@app.get("/healthz")
def healthz():
    try:
        with pyodbc.connect(os.environ["SQL_CONN"], timeout=3) as conn:
            conn.execute("SELECT 1").fetchone()
        return jsonify(status="ok"), 200
    except pyodbc.Error:
        return jsonify(status="database unreachable"), 503
```

*Shallow and deep health endpoints.*

App Service health check uses the shallow one. It pings each instance and takes instances that keep failing out of rotation. Pointing it at a deep check is risky: if the database blips, every instance fails at once.

```bash
az webapp config set --resource-group rg-pharma-prod --name app-checkout-cin --generic-configurations '{"healthCheckPath": "/livez"}'
```

Short glitches, like a database replica failing over between zones, last a few seconds. Code should retry them with exponential backoff and jitter instead of failing the order.

```python
import random
import time

import pyodbc


def connect_with_retry(conn_str, attempts=5, base=0.5, cap=8.0):
    for attempt in range(1, attempts + 1):
        try:
            return pyodbc.connect(conn_str, timeout=5)
        except pyodbc.OperationalError:
            if attempt == attempts:
                raise
            delay = min(cap, base * 2 ** attempt)
            time.sleep(random.uniform(0, delay))
```

*Retry up to five times, waiting a random time up to a growing limit, so thousands of clients do not retry in lockstep.*

---

## 6. Regional Failover with Front Door and Failover Groups

Zones do not help if the whole region has a problem. For checkout, the business agreed to a warm standby in South India. Two pieces make it work: Azure Front Door routes users to a healthy region, and an Azure SQL failover group keeps a readable copy of the database in the other region.

```bash
az sql failover-group create --name fog-pharma --resource-group rg-pharma-prod --server sql-pharma-cin --partner-server sql-pharma-sin --partner-resource-group rg-pharma-dr --failover-policy Manual --add-db pharmadb
```

*Customer managed failover, which Microsoft recommends, so your team decides when to switch.*

```bash
az afd origin-group create --resource-group rg-pharma-prod --profile-name afd-pharma --origin-group-name og-checkout --probe-request-type GET --probe-protocol Https --probe-path /healthz --probe-interval-in-seconds 30 --sample-size 4 --successful-samples-required 3 --additional-latency-in-milliseconds 50

az afd origin create --resource-group rg-pharma-prod --profile-name afd-pharma --origin-group-name og-checkout --origin-name cin --host-name app-checkout-cin.azurewebsites.net --origin-host-header app-checkout-cin.azurewebsites.net --priority 1 --weight 1000 --enabled-state Enabled --http-port 80 --https-port 443

az afd origin create --resource-group rg-pharma-prod --profile-name afd-pharma --origin-group-name og-checkout --origin-name sin --host-name app-checkout-sin.azurewebsites.net --origin-host-header app-checkout-sin.azurewebsites.net --priority 2 --weight 1000 --enabled-state Enabled --http-port 80 --https-port 443
```

*Front Door probes the deep /healthz in each region. Priority 1 gets all traffic while healthy; priority 2 is the standby.*

Here Front Door uses the deep check on purpose: if Central India cannot reach its database, the whole region should be treated as unhealthy.

![Failover flow in two rows. Top row: a customer opens checkout, Front Door probes every 30 seconds, highlighted in yellow, and Central India is marked down when 3 of 4 probes fail. Bottom row: South India, the priority 2 origin, takes the traffic, the failover group promotes the secondary database, highlighted in yellow, and orders are flowing again on the same URL, shown in black.](../images/azure-reliability/1796033503769-480912484.png)

*Users keep the same URL. Front Door and the failover group move the traffic and the data.*

---

## 7. Proving It Works

A failover plan that has never run is a guess. Yuvan scheduled a drill on a quiet Tuesday at 6 AM, with the support team informed.

```bash
az sql failover-group show --name fog-pharma --resource-group rg-pharma-prod --server sql-pharma-cin --query "{Role:replicationRole, State:replicationState}" --output table
```

*Before the drill, confirm Central India is primary and replication is healthy.*

```plaintext
Role     State
-------  ---------
Primary  CATCH_UP
```

```bash
az sql failover-group set-primary --name fog-pharma --resource-group rg-pharma-dr --server sql-pharma-sin
```

*Planned failover, run against the server that should become primary. No data is lost because the switch waits for sync.*

1. **Agree the scope:** checkout only, 30 minute window, a named person to call off the drill.
2. **Check replication:** the failover group shows *CATCH_UP*, which means the secondary is in sync.
3. **Fail over the data:** run `set-primary` on the South India server.
4. **Fail over the traffic:** stop the Central India app so Front Door probes fail and traffic moves.
5. **Measure:** time from start to the first successful order in South India, compared with the 15 minute RTO.
6. **Fail back and write it up:** reverse the steps and record what was slow or manual.

For zone level failures, **Azure Chaos Studio** can run controlled experiments, for example shutting down the instances of a VM scale set in one zone or adding network latency, so you see the real behaviour instead of the diagram.

> 💡 **What changed**
> 
> The first drill took 22 minutes because a connection string pointed at the server name instead of the failover group listener. Fixing that one line brought the next drill down to 6 minutes. The design was fine; the drill found the bug.

---

## 8. Common Myths

**✅ Pros**

- Reality: an SLA is a refund promise for one service; your own design decides real uptime.
- Reality: zone redundancy covers most real incidents at a fraction of the cost of two regions.
- Reality: reliability targets are set per user flow, so not everything needs 99.99%.
- Reality: untested failover often fails on small details like connection strings and DNS.

**❌ Cons**

- Myth: Azure has a 99.99% SLA, so my app is 99.99% available.
- Myth: you need multi region for everything to be reliable.
- Myth: the whole system needs the same availability target.
- Myth: once a failover group exists, disaster recovery is done.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Redundant app, single database | The app survives but every request fails, like Yuvan's outage | Make every tier in the critical flow redundant |
| Deep health check on App Service | One database blip marks every instance unhealthy | Shallow check for instances, deep check for regional routing |
| Retrying instantly in a tight loop | Thousands of clients hammer a recovering service | Exponential backoff with jitter and a retry limit |
| App connects to the server name | After failover the app still points at the old primary | Use the failover group listener endpoint |
| No number for RTO and RPO | Nobody knows if a design is good enough | Agree targets with the business first |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is the difference between RTO and RPO? | Time to restore service versus how much data you can lose, both set by the business |
| How do you calculate a composite SLA? | Multiply services in a chain; parallel copies raise availability |
| Availability set or availability zones? | Sets cover rack failures; zones cover a whole datacenter; prefer zones where supported |
| How does a multi region failover work in Azure? | Front Door health probes, priority origins, SQL failover group, listener endpoint |
| How do you know your DR plan works? | Scheduled drills, Chaos Studio experiments, measured RTO against the target |

#### A weak answer and a strong one

> To make an app reliable on Azure, I would deploy it in two regions and use Azure's SLA.

> I start with the targets: our checkout SLO was 99.95% with a 15 minute RTO and near zero RPO. The chained SLA of our services was below that, so we made App Service and Azure SQL zone redundant, added health checks and retries, and put a warm standby in South India behind Front Door with a SQL failover group. Our first drill took 22 minutes because of a connection string, and after the fix it took 6.

The strong answer starts from business numbers, explains each choice and ends with a measured result.

---

## 11. Try This Today

All of this costs nothing beyond a free Azure account.

- **Do the maths:** list the services in one request path of an app you know, look up their current SLAs and calculate the composite figure.
- **Check zones:** run `az vm list-skus --location centralindia --zone --output table` and see which sizes support zones.
- **Read Advisor:** run `az advisor recommendation list --category HighAvailability --output table` on your subscription to see reliability findings.
- **Practise retries:** run the retry function locally against a database that is stopped, and watch the growing random delays.

---

## 12. Key Takeaways

- Reliability starts with agreed targets: SLO, RTO and RPO per user flow.
- Services in a chain multiply their SLAs, so the total is lower than any single one.
- Zone redundancy handles a datacenter failure cheaply; multi region handles a regional outage at higher cost.
- Health checks, retries with backoff and the failover group listener turn redundancy into real uptime.
- Only a tested drill proves the design; Yuvan's checkout went from 52 minutes down to a 6 minute planned failover.
- Next up is **Security**, which covers the Well-Architected pillar about protecting identities, networks and data in Azure.
