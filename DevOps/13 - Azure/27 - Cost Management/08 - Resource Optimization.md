# Resource Optimization

*Azure › Cost Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-resource-optimization

Kartik was the only DevOps engineer at a logistics startup in Chennai. The company tracked about 6,000 delivery vans for retail clients, and its Azure bill had grown from ₹1.4 lakh to ₹3.8 lakh a month in one year. Traffic had not even doubled. The CTO forwarded the latest invoice with one line: "Get this under ₹2.5 lakh before we talk about reservations."

Kartik opened the portal and found what most growing teams find. Fourteen developer VMs ran all night and all weekend. The production API ran on D8s_v5 VMs that rarely crossed 20% CPU. There were 31 managed disks attached to nothing, 12 public IP addresses pointing nowhere, and a development AKS cluster that had not served a request since Friday evening. Nobody had done anything wrong. Nobody had been asked to clean up.

![Map of this topic. A black header node reads Resource Optimization and points to six parts. Where waste hides, idle, oversized and orphaned. Advisor first, free recommendations. Right sizing, real CPU and memory. Stop and schedule, deallocate and autoscale. Orphan cleanup, disks and public IPs. And interview questions, what they ask.](../images/azure-resource-optimization/1796033961626-51574636.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Resource Optimization Means

> 💡 **In one line**
> 
> Resource optimization is the regular practice of matching what you run on Azure to what your workloads actually need, by deleting unused resources, shutting down idle ones, right sizing oversized ones and scaling with demand.

It is different from the last two topics. Reservations and savings plans lower the *price* of usage. Optimization lowers the *usage* itself. Do it first, because a discount on a VM you did not need is still money wasted.

The order that saves the most with the least risk is simple: delete what is unused, schedule what is idle at night, right size what is oversized, autoscale what is spiky, and only then commit to reservations or a savings plan for what is left.

> The cheapest VM is the one you deleted. The second cheapest is the one that is deallocated at night.

---

## 2. Where the Waste Hides

| Waste | How you spot it | Typical fix |
|---|---|---|
| Idle VMs | Near zero CPU and network for weeks | Delete, or deallocate and keep the disk |
| Oversized VMs | Peak CPU and memory well under half | Resize one size down or to B series |
| Dev and test running 24x7 | Used only in office hours | Auto shutdown or a start and stop schedule |
| Unattached managed disks | Disk state shows Unattached | Snapshot if needed, then delete |
| Unused public IPs | Not associated with any NIC or gateway | Delete; Standard IPs bill even when unused |
| Overprovisioned plans and clusters | Fixed instance counts sized for peak | Autoscale App Service plans and AKS node pools |

![Decision flow for each resource, top to bottom. A black node, Every resource, look at 14 to 30 days. First question in yellow: Used at all? Traffic, owner and purpose. If no, Delete it, snapshot first if unsure. If yes, next question: Busy all day? Or office hours only. If office hours, Schedule it with auto shutdown or aks stop. If all day, next question: Peak CPU under 40%? Check average and max. If yes, Right size, one size smaller. If no, Keep and autoscale, then commit to the base, shown in black.](../images/azure-resource-optimization/1796033962345-223149535.png)

*Ask the same three questions of every resource, in this order.*

---

## 3. Start With Azure Advisor

Azure Advisor is free and already watching your subscription. Its Cost category flags VMs with low usage, unattached resources and commitment opportunities.

```bash
az advisor recommendation list --category Cost \
  --query "[].{Impact:impact, Resource:impactedValue, Problem:shortDescription.problem}" \
  --output table
```

*List cost recommendations for the current subscription.*

Kartik's subscription returned rows like these; your list will differ.

```plaintext
Impact    Resource          Problem
--------  ----------------  ---------------------------------------------------------------
High      vm-api-prod-01    Right-size or shutdown underutilized virtual machines
High      vm-api-prod-02    Right-size or shutdown underutilized virtual machines
Medium    pip-old-lb-01     Delete unassociated public IP addresses to save money
Medium    ReservedInstance  Buy virtual machine reserved instances to save money over pay-as-you-go costs
```

Treat Advisor as a starting list, not a verdict. It does not know that a quiet VM is the standby node for month end billing. Always check the metrics and the owner before acting.

---

## 4. Right Sizing VMs With Real Metrics

Look at both the average and the maximum, over at least 14 days, so a weekly batch job does not surprise you.

```bash
VM_ID=$(az vm show -g rg-prod -n vm-api-prod-01 --query id -o tsv)
az monitor metrics list --resource "$VM_ID" \
  --metric "Percentage CPU" --aggregation Average Maximum \
  --interval P1D --start-time 2026-11-01T00:00:00Z --end-time 2026-11-05T00:00:00Z \
  --output table
```

*Daily average and peak CPU for one VM. Shown here for four days to keep the output short.*

```plaintext
Timestamp             Name            Average    Maximum
--------------------  --------------  ---------  ---------
2026-11-01 00:00:00   Percentage CPU  6.12       18.4
2026-11-02 00:00:00   Percentage CPU  5.87       21.9
2026-11-03 00:00:00   Percentage CPU  6.40       19.7
2026-11-04 00:00:00   Percentage CPU  6.03       22.3
```

A peak of 22% on 8 vCPUs is less than 2 vCPUs of real work. Check memory too with the `Available Memory Bytes` metric, because a memory hungry Java service can be busy on RAM while the CPU looks idle. Then see which sizes the VM can move to and resize it.

```bash
az vm list-vm-resize-options -g rg-prod -n vm-api-prod-01 \
  --query "[?starts_with(name, 'Standard_D')].name" -o tsv | head -5
az vm resize -g rg-prod -n vm-api-prod-01 --size Standard_D4s_v5
```

*List available sizes, then resize. A resize restarts the VM, so do it one instance at a time behind the load balancer.*

> **Note**
> 
> Steady low usage with short bursts suits the B series burstable VMs. Constant moderate load suits a smaller D series. Do not jump straight to B series for a service that runs hot for hours, because it will run out of CPU credits.

---

## 5. Stop, Schedule and Scale

#### Stopped is not deallocated

| Power state | How you get there | Compute billed? | Disks billed? |
|---|---|---|---|
| VM running | Normal state | Yes | Yes |
| VM stopped | Shutdown from inside the OS | Yes | Yes |
| VM deallocated | Stop in the portal or az vm deallocate | No | Yes |

```bash
az vm list -d -g rg-dev --query "[].{Name:name, State:powerState}" -o table
```

*`-d` adds the power state to each VM.*

```plaintext
Name           State
-------------  --------------
vm-dev-01      VM running
vm-dev-02      VM stopped
vm-dev-03      VM deallocated
```

Here `vm-dev-02` was shut down from inside Linux and is still being charged for compute. Fix it with `az vm deallocate -g rg-dev -n vm-dev-02`.

#### Shut down dev VMs every evening

```bash
az vm auto-shutdown -g rg-dev -n vm-dev-01 --time 1400
```

*Auto shutdown time is in UTC. 1400 UTC is 7:30 PM in India.*

Auto shutdown only stops VMs. To also start them in the morning, use the Start/Stop VMs v2 solution from the marketplace, or a small scheduled pipeline that runs `az vm start`.

#### Stop clusters and autoscale plans

```bash
az aks stop -g rg-dev -n aks-dev
az aks nodepool update -g rg-prod --cluster-name aks-prod -n userpool \
  --enable-cluster-autoscaler --min-count 2 --max-count 6
PLAN_ID=$(az appservice plan show -g rg-prod -n plan-api --query id -o tsv)
az monitor autoscale create -g rg-prod --resource "$PLAN_ID" \
  --name plan-api-autoscale --min-count 1 --max-count 4 --count 2
az monitor autoscale rule create -g rg-prod --autoscale-name plan-api-autoscale \
  --condition "CpuPercentage > 70 avg 10m" --scale out 1
az monitor autoscale rule create -g rg-prod --autoscale-name plan-api-autoscale \
  --condition "CpuPercentage < 30 avg 15m" --scale in 1
```

*Stop the dev cluster for the weekend, let the production node pool scale between 2 and 6 nodes, and let the App Service plan scale between 1 and 4 instances on CPU.*

`az aks stop` deallocates all nodes and keeps the cluster configuration; `az aks start` brings it back. Always add a scale in rule with every scale out rule, or the plan will grow and never shrink.

---

## 6. Finding and Removing Orphaned Resources

Deleting a VM does not delete its disks or public IP by default unless you chose that at creation. Azure Resource Graph finds these leftovers across every subscription you can read, in seconds.

```bash
#!/usr/bin/env bash
set -euo pipefail

echo "== Unattached managed disks =="
az graph query --first 1000 -o table -q "Resources
| where type =~ 'microsoft.compute/disks'
| where properties.diskState =~ 'Unattached'
| project name, resourceGroup, sku = tostring(sku.name), sizeGB = toint(properties.diskSizeGB)"

echo "== Unassociated public IPs =="
az graph query --first 1000 -o table -q "Resources
| where type =~ 'microsoft.network/publicipaddresses'
| where isnull(properties.ipConfiguration) and isnull(properties.natGateway)
| project name, resourceGroup, sku = tostring(sku.name)"

echo "== Unattached network interfaces =="
az graph query --first 1000 -o table -q "Resources
| where type =~ 'microsoft.network/networkinterfaces'
| where isnull(properties.virtualMachine) and isnull(properties.privateEndpoint)
| project name, resourceGroup"
```

*find-orphans.sh: needs the extension from `az extension add --name resource-graph`.*

The first lines of Kartik's report looked like this.

```plaintext
== Unattached managed disks ==
Name                     ResourceGroup    Sku           SizeGB
-----------------------  ---------------  ------------  --------
vm-poc-ml-01_OsDisk_1    rg-poc           Premium_LRS   128
vm-test-k8s-03_disk2     rg-test          Premium_LRS   512
data-migration-temp      rg-prod          Standard_LRS  1024
== Unassociated public IPs ==
Name              ResourceGroup    Sku
----------------  ---------------  --------
pip-old-lb-01     rg-prod          Standard
pip-vm-poc-ml-01  rg-poc           Standard
```

Before deleting a disk you are unsure about, take a snapshot, which is cheaper to keep, then delete the disk.

```bash
az snapshot create -g rg-prod -n snap-data-migration-temp --source data-migration-temp --sku Standard_LRS
az disk delete -g rg-prod -n data-migration-temp --yes
az network public-ip delete -g rg-prod -n pip-old-lb-01
```

*Keep a snapshot, then delete the disk and the unused public IP.*

#### Run the report every week

![Weekly orphan report pipeline. Top row, left to right: Weekly schedule, GitHub Actions cron. OIDC login, no stored password. Resource Graph, disks, IPs and NICs, in yellow. Second row: Report artifact, orphans.txt. Then Owner reviews, delete or tag keep, in black.](../images/azure-resource-optimization/1796033963109-338316009.png)

*Cleanup that runs on a schedule never depends on someone remembering.*

```yaml
name: weekly-orphan-report

on:
  schedule:
    - cron: "30 3 * * 1"
  workflow_dispatch:

permissions:
  id-token: write
  contents: read

jobs:
  report:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: azure/login@v2
        with:
          client-id: ${{ secrets.AZURE_CLIENT_ID }}
          tenant-id: ${{ secrets.AZURE_TENANT_ID }}
          subscription-id: ${{ secrets.AZURE_SUBSCRIPTION_ID }}
      - name: Find orphaned resources
        run: |
          az extension add --name resource-graph --only-show-errors
          bash scripts/find-orphans.sh | tee orphans.txt
      - uses: actions/upload-artifact@v4
        with:
          name: orphan-report
          path: orphans.txt
```

*.github/workflows/orphans.yml: every Monday at 03:30 UTC (9 AM in India), log in with OIDC and attach the report to the run. The identity only needs the Reader role.*

---

## 7. Guardrails So Waste Does Not Return

Cleanup without guardrails lasts about three months. Two cheap guardrails make ownership visible.

- **Tags:** every resource group gets `owner` and `env` tags, so the weekly report can name a person.
- **Azure Policy:** deny new resource groups that have no owner tag.
- **Budgets:** a budget per subscription with an alert at 80%, covered earlier in this module.

```bash
SUB=$(az account show --query id -o tsv)
DEF=$(az policy definition list \
  --query "[?displayName=='Require a tag on resource groups'].name" -o tsv)
az policy assignment create --name require-owner-tag \
  --policy "$DEF" --scope "/subscriptions/$SUB" \
  --params '{"tagName": {"value": "owner"}}'
```

*Look up the built in policy by its display name, then assign it to the subscription with the tag name owner.*

---

## 8. Kartik's Cleanup, Done Properly

Kartik spent two weeks on this, one change at a time, using example rates of ₹8 an hour for a D2s_v5 and ₹16 for a D4s_v5.

1. **Asked owners first:** posted the orphan report in the team channel and waited three working days for objections.
2. **Deleted leftovers:** 31 disks after snapshots of four, and 12 public IPs, saving about ₹42,000 a month.
3. **Scheduled dev:** 14 D2s_v5 dev VMs now run about 220 hours a month instead of 730, saving about ₹57,000.
4. **Stopped aks-dev** every Friday night and started it Monday morning, saving about ₹13,000.
5. **Right sized six API VMs** from D8s_v5 to D4s_v5, one at a time, saving about ₹70,000.
6. **Added guardrails:** the owner tag policy, the weekly report and node pool autoscaling.

The next invoice came in at about ₹2 lakh, under the target with room to spare. Only then did Kartik size a small reservation for the API pool, now that its real baseline was known.

> 💡 **What changed**
> 
> Kartik did not hunt for one big saving. Kartik asked the same three questions of every resource: is it used, is it busy all day, is it sized for its peak. Then Kartik made the answers repeat every week with a report and a policy.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: an OS shutdown leaves the VM stopped and still billed; deallocate it.
- Reality: optimize first, then commit, or you lock in waste for years.
- Reality: Standard public IPs and unattached disks bill every hour until deleted.
- Reality: right sizing one step down, one VM at a time, is low risk with a load balancer.

**❌ Cons**

- Myth: shutting down a VM from inside Linux stops the charges.
- Myth: buy reservations first because they give the biggest saving.
- Myth: unused resources are free if nothing connects to them.
- Myth: resizing production VMs is too risky to try.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Trusting average CPU only | A nightly batch job fails after the resize | Check maximum and memory over 14 or more days |
| Deleting disks straight away | A needed data disk is lost | Snapshot, ask the owner, then delete |
| Auto shutdown time set in IST | VMs shut down at 1 AM, not 7:30 PM | Remember auto shutdown uses UTC |
| Scale out rule without scale in | The plan grows and never shrinks | Always add a matching scale in rule |
| One off cleanup | Waste is back in three months | Weekly report, owner tags and policy |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Stopped vs deallocated? | Stopped still pays compute, deallocated does not, disks bill in both |
| How do you right size a VM safely? | 14 to 30 days of average and peak CPU and memory, one size down, one instance at a time |
| How do you find orphaned resources? | Resource Graph queries for unattached disks, IPs and NICs, Advisor |
| Why optimize before buying reservations? | Commitments lock in today's size; shrink usage first |
| How do you stop waste coming back? | Tags, Azure Policy, budgets and a scheduled report with named owners |

#### A weak answer and a strong one

> I would look at Azure Advisor and delete the things it says are unused.

> I start with Advisor and Resource Graph to list idle VMs, unattached disks and unused public IPs. For each resource I check 14 to 30 days of CPU and memory, then delete, schedule, right size or autoscale. Dev VMs get auto shutdown, AKS dev clusters stop at weekends, and a weekly pipeline reports orphans to owners. Last time this cut our bill from ₹3.8 lakh to about ₹2 lakh before we bought any reservation.

---

## 11. Try This Today

All of this is free to run on a free Azure account.

- **Create a tiny VM:** a B1s in your nearest region, then shut it down from inside Linux with `sudo shutdown now` and run `az vm list -d` to see VM stopped.
- **Deallocate it:** with `az vm deallocate` and watch the state change.
- **Set auto shutdown:** for 7:30 PM India time, remembering to convert it to UTC.
- **Run find-orphans.sh:** from section 6 on your subscription. Then delete the VM without its disk and run it again to see the orphan appear.
- **Clean up:** delete the resource group with `az group delete -n <name> --yes`.

---

## 12. Key Takeaways

- Optimization lowers usage; reservations and savings plans lower price. Optimize first.
- Ask of every resource: is it used, is it busy all day, is it sized for its real peak.
- A VM stopped from inside the OS still bills compute; only deallocated VMs stop compute charges.
- Resource Graph finds unattached disks, public IPs and NICs across subscriptions in seconds.
- Tags, policy and a weekly report keep waste from coming back.
- Next up is **Storage Optimization**, which applies the same thinking to blobs, disks and backups using access tiers, lifecycle policies and the right redundancy.
