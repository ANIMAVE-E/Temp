# Fault Tolerance

*Azure › Reliability & Disaster Recovery*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-fault-tolerance

Esha was the platform engineer at a cloud kitchen startup in Hyderabad that ran 60 kitchens and took about 18,000 orders on a busy evening. The ordering API ran on three Azure VMs in Central India, placed in an availability set, with one Azure SQL database behind them. Everyone believed that setup was safe.

One Friday at 8:10 PM, right in the dinner rush, a cooling problem hit one datacenter in the region. All three VMs went down together, because an availability set protects against a rack failure, not against the whole datacenter going away. The database, which was not zone redundant, went with them. For 47 minutes nobody could place an order. About 5,800 orders were lost and the refunds, coupons and missed sales came to roughly ₹11 lakh. On Saturday the founder asked Esha how to make sure one broken building never stops the business again. This lesson follows the answer.

![Map of this topic. A black header node labelled Fault Tolerance points to a dashed box with six parts. What it means, fault tolerance versus high availability versus disaster recovery, in yellow. Failure domains, rack, zone and region, in yellow. Sets and zones, where your VMs land. Zone redundant tier, load balancer and scale set. Data and code, ZRS, SQL and retries. And interview questions, what they really ask, in grey.](../images/azure-fault-tolerance/1796034064786-608730649.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Fault Tolerance Means

> 💡 **In one line**
> 
> Fault tolerance is the ability of a system to keep serving users correctly while one of its parts has failed, because every critical part has a spare that takes over automatically, inside the same region.

The key word is **automatically**. No human logs in to start a new server. The spare is already running, health checks find the broken part, and traffic moves away in seconds.

| Idea | Question it answers | Typical Azure tools | Typical recovery time |
|---|---|---|---|
| Fault tolerance | Can we survive a part failing with no visible outage? | Availability zones, zone redundant services, health probes | Seconds |
| High availability | What percentage of time is the service up? | SLAs, redundancy, autoscale | Seconds to minutes |
| Disaster recovery | Can we come back after a whole region or dataset is lost? | Paired regions, Azure Site Recovery, backups, geo replication | Minutes to hours |

This topic is about the first row, inside one region. Surviving the loss of a whole region is the next topic.

---

## 2. Failure Domains: From a Rack to a Region

A **failure domain** is a group of things that fail together. Your copies must sit in different ones.

| Failure domain | What can break it | How you spread across it | VM uptime SLA |
|---|---|---|---|
| Single host or rack | Power supply, top of rack switch, host reboot | Availability set (fault domains) | 99.95% for two or more VMs in a set |
| Datacenter (zone) | Cooling, power, network failure in one building | Availability zones 1, 2 and 3 | 99.99% for two or more VMs across zones |
| Region | Large outage, bad regional change, natural disaster | Second region (next topic) | Your own design |

A single VM with Premium SSD gets a 99.9% SLA. Over a month that allows about 43 minutes of downtime, while 99.99% allows about 4 minutes. Esha's outage alone used more than a month of the 99.9% budget.

---

## 3. Availability Sets and Availability Zones

#### Availability sets

An availability set spreads VMs across **fault domains** (separate racks with their own power and network switch) and **update domains** (groups that Azure reboots one at a time during planned maintenance). Everything still lives in one datacenter.

```bash
az vm availability-set create \
  --resource-group rg-orders-prod \
  --name avset-orders \
  --platform-fault-domain-count 2 \
  --platform-update-domain-count 5 \
  --query "{name:name, fd:platformFaultDomainCount, ud:platformUpdateDomainCount}" \
  --output json
```

*Creates an availability set with 2 fault domains and 5 update domains. Some regions allow up to 3 fault domains.*

```plaintext
{
  "fd": 2,
  "name": "avset-orders",
  "ud": 5
}
```

#### Availability zones

An **availability zone** is one or more physically separate datacenters inside a region, with independent power, cooling and network. Central India, like most large Azure regions, has three zones. Resources in Azure use zones in two ways:

- **Zonal:** you pin a resource to one zone, such as a VM in zone 2. It survives failures in other zones, but not in its own. You must create copies in other zones yourself.
- **Zone redundant:** Azure spreads the resource across zones for you, such as zone redundant storage, a zone redundant SQL database or a Standard public IP with zones 1, 2 and 3.
- **Non zonal:** no zone chosen, so Azure places it anywhere. This is what Esha had.

Before you design, check that the VM size you want is offered in all three zones of your region. The output below is from Azure CLI 2.6x against Central India; your list can differ by subscription.

```bash
az vm list-skus --location centralindia --size Standard_D2s_v5 --zone --output table
```

```plaintext
ResourceType     Locations     Name             Zones    Restrictions
---------------  ------------  ---------------  -------  --------------
virtualMachines  centralindia  Standard_D2s_v5  1,2,3    None
```

> **Note**
> 
> Zone numbers are logical. Zone 1 in your subscription may be a different building from zone 1 in another subscription, so never assume two teams' zone 1 resources share a datacenter.

---

## 4. Building a Zone Redundant Web Tier

Esha replaced the availability set with a **Virtual Machine Scale Set** in Flexible orchestration mode, spread across all three zones, behind a Standard Load Balancer whose frontend IP is zone redundant. Basic Load Balancer and Basic public IP were retired in September 2025, so Standard is the only option now.

![Architecture of the zone redundant ordering API. Customers, in black, send orders to a Standard Load Balancer with a zone redundant frontend, in yellow. The load balancer sends traffic to three white boxes: zone 1 with 2 scale set VMs, zone 2 with 2 scale set VMs and zone 3 with 2 scale set VMs. All three zones connect to an Azure SQL Database with zone redundant replicas, in yellow.](../images/azure-fault-tolerance/1796034066101-988041838.png)

*Every layer has a copy in more than one zone, so losing one building removes only a third of the capacity.*

```bash
#!/usr/bin/env bash
set -euo pipefail

RG="rg-orders-prod"
LOC="centralindia"

az group create --name "$RG" --location "$LOC"

az network public-ip create \
  --resource-group "$RG" \
  --name pip-orders \
  --sku Standard \
  --zone 1 2 3

az network lb create \
  --resource-group "$RG" \
  --name lb-orders \
  --sku Standard \
  --public-ip-address pip-orders \
  --frontend-ip-name fe-orders \
  --backend-pool-name be-orders

az network lb probe create \
  --resource-group "$RG" \
  --lb-name lb-orders \
  --name probe-health \
  --protocol Http \
  --port 8080 \
  --path /healthz \
  --interval 5

az network lb rule create \
  --resource-group "$RG" \
  --lb-name lb-orders \
  --name rule-http \
  --protocol Tcp \
  --frontend-port 80 \
  --backend-port 8080 \
  --frontend-ip-name fe-orders \
  --backend-pool-name be-orders \
  --probe-name probe-health

az vmss create \
  --resource-group "$RG" \
  --name vmss-orders \
  --orchestration-mode Flexible \
  --image Ubuntu2404 \
  --vm-sku Standard_D2s_v5 \
  --instance-count 6 \
  --zones 1 2 3 \
  --platform-fault-domain-count 1 \
  --lb lb-orders \
  --backend-pool-name be-orders \
  --admin-username azureuser \
  --generate-ssh-keys

az vmss extension set \
  --resource-group "$RG" \
  --vmss-name vmss-orders \
  --name ApplicationHealthLinux \
  --publisher Microsoft.ManagedServices \
  --version 2.0 \
  --settings '{"protocol":"http","port":8080,"requestPath":"/healthz"}'

az vmss update \
  --resource-group "$RG" \
  --name vmss-orders \
  --enable-automatic-repairs true \
  --automatic-repairs-grace-period 30
```

*zone-tier.sh: the whole web tier in one script. Run it in Cloud Shell or any machine with Azure CLI logged in.*

- **--sku Standard --zone 1 2 3:** makes the entry point itself zone redundant.
- **lb probe --path /healthz --interval 5:** checks every instance every 5 seconds and pulls failing ones out of rotation.
- **--zones 1 2 3 with --instance-count 6:** puts two VMs in each zone. `--platform-fault-domain-count 1` lets Azure spread them widely inside each zone.
- **ApplicationHealthLinux extension:** reports each VM's health from inside, which automatic repairs rely on.
- **--enable-automatic-repairs:** recreates an instance that stays unhealthy after the 30 minute grace period.

To confirm the spread, list the instances with their zones. On Esha's subscription the output looked like this; instance names are random suffixes.

```bash
az vm list --resource-group rg-orders-prod --query "[].{Name:name, Zone:zones[0]}" --output table
```

```plaintext
Name                  Zone
--------------------  ------
vmss-orders_3f1c9a02  1
vmss-orders_8b27d4e5  1
vmss-orders_c41e0b7a  2
vmss-orders_19d6f3c8  2
vmss-orders_e7a05d21  3
vmss-orders_5b8c2f94  3
```

---

## 5. Data Has to Survive Too

A web tier across three zones is useless if the database lives in one of them. Esha changed two data services.

```bash
az sql db update \
  --resource-group rg-orders-prod \
  --server sql-orders-prod \
  --name ordersdb \
  --zone-redundant true

az storage account create \
  --resource-group rg-orders-prod \
  --name stordersmenu01 \
  --location centralindia \
  --sku Standard_ZRS \
  --kind StorageV2
```

*Turns on zone redundancy for an existing Azure SQL database and creates a storage account with zone redundant storage for menu images.*

Zone redundant Azure SQL works on the vCore General Purpose, Business Critical and Hyperscale tiers and the DTU Premium tier. Azure keeps replicas in other zones and fails over automatically, with a short connection drop that the retry logic in the next section absorbs.

| Storage redundancy | Copies | Survives | Use it for |
|---|---|---|---|
| LRS | 3 copies in one datacenter | Disk or rack failure | Scratch data, easy to rebuild |
| ZRS | 3 copies across 3 zones | A full zone failure | Production data in one region |
| GRS | LRS here plus LRS in the paired region | Regional disaster, not a zone outage without failover | Backups and archives |
| GZRS | ZRS here plus LRS in the paired region | Zone failure and regional disaster | Critical data that must survive both |

---

## 6. Fault Tolerance Inside Your Code

Even with perfect infrastructure, a zone failover causes a few seconds of failed calls. Code that gives up on the first error turns that blip into an outage. Four habits fix that:

- **Timeouts:** a call to a dead instance should fail in seconds, not hang for minutes.
- **Retries with exponential backoff and jitter:** try again after 0.5, 1, 2 and 4 seconds, with random jitter so thousands of clients do not retry at the same instant.
- **Idempotency:** a retried *place order* call must not create two orders. Send an idempotency key and let the server ignore duplicates.
- **Circuit breaker:** after repeated failures, stop calling a dependency for a while and serve a fallback.

```python
import random
import time
import urllib.error
import urllib.request

RETRYABLE = {429, 500, 502, 503, 504}


def call_with_retry(url, attempts=4, base=0.5, cap=8.0, timeout=3):
    for attempt in range(1, attempts + 1):
        try:
            with urllib.request.urlopen(url, timeout=timeout) as resp:
                return resp.read()
        except urllib.error.HTTPError as err:
            if err.code not in RETRYABLE or attempt == attempts:
                raise
        except (urllib.error.URLError, TimeoutError):
            if attempt == attempts:
                raise
        delay = min(cap, base * 2 ** (attempt - 1))
        time.sleep(random.uniform(0, delay))
    return None


if __name__ == "__main__":
    print(call_with_retry("http://localhost:8080/healthz"))
```

*retry.py: a small retry helper with a 3 second timeout, exponential backoff and full jitter. It only retries errors that are worth retrying.*

In production the Azure SDKs ship retry policies, and teams use Polly in .NET or Resilience4j in Java. Retry a 503 or a timeout; never retry a 400 Bad Request.

> 💡 **The real lesson**
> 
> Infrastructure decides whether a spare exists. Code decides whether users notice the switch. Esha needed both: zones for the spare, and retries with timeouts so the few seconds of failover never reached a customer's screen.

---

## 7. Esha's Zone Failure, Replayed Properly

Four months after the redesign, a power problem hit one zone in Central India again, on a Sunday at lunch. This time the sequence looked like this.

![Sequence during a zone failure, in two rows. Top row: zone 1 fails because of a power issue. Probes fail as 2 VMs go quiet, in yellow. The load balancer drops them. Bottom row: autoscale adds VMs in zones 2 and 3. Auto repairs replace the bad VMs, in yellow. Orders flow on the same URL with no page, in black.](../images/azure-fault-tolerance/1796034072119-138280781.png)

*No human action was needed for customers to keep ordering.*

1. **Detect:** the load balancer probes to the two zone 1 VMs failed within seconds, and they left the rotation.
2. **Absorb:** the four VMs in zones 2 and 3 took the load. CPU rose from 40% to 65%, which was inside plan.
3. **Scale:** an autoscale rule on CPU above 60% added two more instances, placed in the healthy zones.
4. **Data:** the zone redundant SQL database failed over to a replica in another zone. The app saw a few dropped connections and the retry helper absorbed them.
5. **Repair:** when zone 1 came back, automatic repairs replaced the instances that stayed unhealthy, and autoscale scaled back in.

On Monday the metrics showed 312 retried requests, zero lost orders and nobody paged. The extra cost was about ₹38,000 a month, against ₹11 lakh lost on one Friday evening.

---

## 8. Common Myths

**✅ Pros**

- Reality: an availability set protects against rack and maintenance failures in one datacenter only.
- Reality: zones protect against a building failure, but a regional outage needs a second region.
- Reality: the app tier, the database, storage and the entry point all need redundancy, or the weakest one decides.
- Reality: failover causes short errors, so code needs timeouts, retries and idempotency to hide them.

**❌ Cons**

- Myth: VMs in an availability set are safe from any datacenter problem.
- Myth: once you use availability zones you never need disaster recovery.
- Myth: three VMs in three zones make the whole system fault tolerant.
- Myth: if the infrastructure is redundant, application code does not matter.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Spreading VMs across zones but keeping a non zonal database | One zone failure still takes down every order | Make SQL, storage and caches zone redundant too |
| Running exactly enough instances for normal load | Losing a zone overloads the survivors | Size so two zones can carry peak load, or autoscale fast |
| Health probe on a port instead of a real endpoint | A hung app still passes a TCP check | Use an HTTP /healthz path that checks the app itself |
| Retrying every error immediately | Retry storms make the outage worse | Retry only transient errors, with backoff and jitter |
| Never testing a zone loss | The first real test is an outage | Run a drill with Azure Chaos Studio |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Fault domain vs update domain? | Fault domain is shared power and switch; update domain is a maintenance reboot group |
| Availability set vs availability zone? | Set spreads racks in one datacenter; zones are separate datacenters with their own power and cooling |
| Zonal vs zone redundant? | Zonal is pinned to one zone; zone redundant is spread by Azure across zones |
| How would you make a VM web tier survive a zone failure? | Scale set across zones 1 to 3, Standard LB with HTTP probe, zone redundant IP and data, spare capacity |
| Why add jitter to retries? | Stops thousands of clients retrying at the same moment and overloading a recovering service |

#### A weak answer and a strong one

> I would put the VMs in an availability set so they are highly available.

> An availability set only covers racks in one datacenter, so I would use a Flexible scale set across zones 1, 2 and 3 behind a Standard Load Balancer with an HTTP probe. The public IP, SQL and storage would be zone redundant, with enough capacity for two zones to carry peak. In code I would add timeouts and retries with jitter, then prove it with a zone down drill.

The strong answer names the failure domain each tool covers, includes data as well as compute, and ends with testing.

---

## 11. Try This Today

Use an Azure free account (USD 200 credit for 30 days) and delete everything the same day.

- **Check zones:** run `az vm list-skus --location centralindia --size Standard_B1s --zone --output table` and confirm the size has zones.
- **Build:** run the zone-tier.sh script with `--vm-sku Standard_B1s` and `--instance-count 3`, so you get one VM per zone.
- **Break one:** stop one VM with `az vm deallocate` and keep calling the load balancer IP with `curl` in a loop. Requests keep working.
- **Clean up:** run `az group delete --name rg-orders-prod --yes --no-wait`.

---

## 12. Key Takeaways

- Fault tolerance means a failed part is replaced by a running spare automatically, with no visible outage.
- Availability sets cover racks in one datacenter; availability zones cover a whole datacenter failing.
- Spread compute across zones with a Flexible scale set behind a Standard Load Balancer with an HTTP health probe.
- Data must be zone redundant too: ZRS storage and zone redundant Azure SQL.
- Timeouts, retries with backoff and jitter, and idempotency hide the few seconds of failover from users.
- Next up is **Multi-Region Architecture**, which takes the same thinking one level higher so the business survives an entire Azure region going down.
