# Compute Cost Optimization

*Azure › Cost Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-compute-cost-optimization

Saanvi was the DevOps lead at a test preparation edtech company in Pune that ran mock exams for about 3 lakh students. In October the Azure invoice came to ₹19.4 lakh, and virtual machines plus AKS nodes were ₹11.8 lakh of it. The CFO sent one line on Teams: "Compute is growing faster than revenue. Can we bring it down by a third before the January exam season?"

Saanvi opened the portal and counted 64 VMs and two AKS clusters. Twenty two dev and QA VMs ran all night and all weekend, though the team used them for about 50 hours a week. Nine production API servers were Standard_D8s_v5 machines averaging 6% CPU. A nightly video transcoding job ran on four regular VMs that sat idle 18 hours a day. And a few developers "stopped" their VMs by running `sudo shutdown` inside Linux, which meant Azure kept billing for them. Saanvi had eight weeks and one rule: no outage during exam windows.

![Map of this topic. A black header node reads Compute Cost Optimization and points to six parts in a dashed box. Measure and rightsize, using Advisor and VM metrics, in yellow. Spot capacity, up to 90% off, in yellow. Stop paying for idle, deallocate and auto shutdown, in white. Commit and license, reservations and Azure Hybrid Benefit, in white. Autoscale, with VM scale sets, AKS and scale to zero, in white. Interview questions, what they really ask, in grey.](../images/azure-compute-cost-optimization/1796033542895-891557021.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Compute Cost Optimization Means on Azure

> 💡 **In one line**
> 
> Compute cost optimization on Azure means running the right VM size and family, only for the hours you need it, at the cheapest pricing model the workload can safely use, whether that is pay as you go, Spot, a reservation or a savings plan.

Compute covers VMs, scale sets, AKS nodes, App Service plans, Container Apps and Functions. On most Azure bills it is the largest line.

The first thing to understand is what actually stops the meter. This single detail caused a big part of Saanvi's waste.

| VM state | How it gets there | Compute billed? | Disks and static IP billed? |
|---|---|---|---|
| Running | Started from portal, CLI or API | Yes | Yes |
| Stopped | `shutdown` inside the OS or `az vm stop` | Yes, the host is still reserved | Yes |
| Stopped (deallocated) | Portal Stop button or `az vm deallocate` | No | Yes |
| Deleted | `az vm delete` | No | Only if disks and IPs were left behind |

So a VM is only free of compute charges when Azure shows *Stopped (deallocated)*. Managed disks and Standard static public IPs keep billing in every state until you delete them.

Once each VM is the right size, every workload goes through a simple decision:

![Decision flow for one workload that is already rightsized, shown as a black node at the top. First question, needed 24x7? If no, schedule it with auto shutdown and deallocate, in yellow. If yes, the next question is can it be interrupted? If yes, use Spot VMs or an AKS spot node pool, in yellow. If no, the last question is steady for 1 to 3 years? If yes, use a commitment discount, a reservation or savings plan, in yellow. If no, stay on pay as you go plus autoscale, in white.](../images/azure-compute-cost-optimization/1796033543863-59124692.png)

*Each workload lands on one pricing lever. Most fleets end up using all four.*

---

## 2. Measure Before You Cut

Never resize on gut feeling. Azure Advisor flags underused VMs for free. Its lookback period is configurable, so use a longer window for workloads with monthly peaks.

```bash
az advisor recommendation list --category Cost \
  --query "[].{Name:impactedValue, Impact:impact, Problem:shortDescription.problem}" \
  --output table
```

*Lists cost recommendations in the current subscription. `impactedValue` is the resource name.*

In Saanvi's subscription the output looked like this; yours will differ:

```plaintext
Name             Impact    Problem
---------------  --------  ------------------------------------------------------
api-prod-01      High      Right-size or shutdown underutilized virtual machines
api-prod-02      High      Right-size or shutdown underutilized virtual machines
qa-runner-07     High      Right-size or shutdown underutilized virtual machines
transcode-01     Medium    Consider virtual machine reserved instance to save over your on-demand costs
```

Advisor tells you where to look. Confirm with the VM's own metrics before changing anything, and look at the peak as well as the average:

```bash
VM_ID=$(az vm show -g rg-exam-prod -n api-prod-01 --query id -o tsv)
az monitor metrics list --resource "$VM_ID" \
  --metric "Percentage CPU" \
  --aggregation Average Maximum \
  --interval P1D --offset 7d \
  --output table
```

*Daily average and peak CPU for the last 7 days. Memory needs the Azure Monitor agent or VM insights, because the host cannot see inside the guest.*

```plaintext
Timestamp                  Name            Average    Maximum
-------------------------  --------------  ---------  ---------
2026-11-23 00:00:00+00:00  Percentage CPU  5.81       21.4
2026-11-24 00:00:00+00:00  Percentage CPU  6.32       24.9
2026-11-25 00:00:00+00:00  Percentage CPU  6.07       19.7
2026-11-26 00:00:00+00:00  Percentage CPU  7.15       31.2
2026-11-27 00:00:00+00:00  Percentage CPU  6.44       22.8
2026-11-28 00:00:00+00:00  Percentage CPU  3.12       9.6
2026-11-29 00:00:00+00:00  Percentage CPU  2.98       8.4
```

An 8 vCPU machine peaking at 31% would comfortably fit in 4 vCPUs, with headroom left for exam day spikes.

---

## 3. Rightsizing and Picking the Right VM Family

First check which sizes the VM can move to on its current hardware cluster, then resize. A resize restarts the VM, so do it in a maintenance window or one node at a time behind a load balancer.

```bash
az vm list-vm-resize-options -g rg-exam-prod -n api-prod-01 --query '[?numberOfCores==`4`].name' -o tsv
az vm resize -g rg-exam-prod -n api-prod-01 --size Standard_D4as_v5
```

*The first command lists 4 vCPU sizes available for this VM. The second moves it to an AMD based D series size.*

Size is only half the choice. The family matters just as much:

| Family | Good for | Cost angle |
|---|---|---|
| B series (Bsv2, Basv2, Bpsv2) | Dev boxes, small sites, jump hosts with low average CPU | Burstable; you bank CPU credits while idle and spend them in short spikes |
| D series with `a` (Dasv5, Dasv6) | General web and API servers | AMD based sizes are usually cheaper per hour than the Intel size with the same vCPU and RAM |
| D series with `p` (Dpsv5, Dpsv6) | Linux apps that build for Arm64 | Arm based Ampere and Azure Cobalt sizes are often the cheapest general purpose option |
| E series | Memory heavy work like caches and JVM apps with big heaps | Pay for RAM only where the workload really needs it |

> **Note**
> 
> A B series VM that runs above its baseline all day will run out of credits and slow down. If the metrics show steady load, a D series size is the honest choice.

---

## 4. Stop Paying for Idle Machines

A dev VM used 50 hours a week but running 168 hours wastes about 70% of its compute cost. The simplest fix is the built in auto shutdown schedule. The time is in UTC, so 8 PM IST is 1430 UTC.

```bash
az vm auto-shutdown -g rg-exam-dev -n qa-runner-07 --time 1430 --email devops@example.in
```

*Deallocates the VM every day at 1430 UTC (8 PM IST) and emails a notice before it shuts down.*

For a whole team, tag every dev and QA VM with `env=dev` and deallocate them from a scheduled pipeline or Azure Automation runbook. This script only touches VMs that are running:

```bash
#!/usr/bin/env bash
set -euo pipefail

mapfile -t ids < <(az vm list -d \
  --query "[?tags.env=='dev' && powerState=='VM running'].id" -o tsv)

if [ "${#ids[@]}" -eq 0 ]; then
  echo "No running dev VMs"
  exit 0
fi

echo "Deallocating ${#ids[@]} VMs"
az vm deallocate --no-wait --ids "${ids[@]}"
```

*`-d` adds the power state to each VM. `--no-wait` returns at once instead of waiting for every VM.*

```plaintext
Deallocating 22 VMs
```

If your VMs are built with Terraform, keep the schedule in code so a rebuilt VM never loses it:

```hcl
resource "azurerm_dev_test_global_vm_shutdown_schedule" "qa_runner" {
  virtual_machine_id    = azurerm_linux_virtual_machine.qa_runner.id
  location              = azurerm_resource_group.dev.location
  enabled               = true
  daily_recurrence_time = "2000"
  timezone              = "India Standard Time"

  notification_settings {
    enabled = false
  }
}
```

*Here the time is in the timezone you name, so 2000 really means 8 PM IST.*

Microsoft also offers **Start/Stop VMs v2**, which you deploy into your subscription to run start and stop schedules. For a whole AKS dev cluster, `az aks stop -g rg-exam-dev -n aks-dev` stops the control plane and deallocates all node VMs, and `az aks start` brings it back.

---

## 5. Autoscale and Scale to Zero

Production cannot be switched off at night, but it does not need peak capacity at 3 AM either. Put stateless servers in a Virtual Machine Scale Set and let Azure Monitor autoscale add and remove instances.

```bash
az monitor autoscale create -g rg-exam-prod \
  --resource vmss-api --resource-type Microsoft.Compute/virtualMachineScaleSets \
  --name api-autoscale --min-count 2 --max-count 12 --count 2

az monitor autoscale rule create -g rg-exam-prod --autoscale-name api-autoscale \
  --condition "Percentage CPU > 70 avg 5m" --scale out 2

az monitor autoscale rule create -g rg-exam-prod --autoscale-name api-autoscale \
  --condition "Percentage CPU < 30 avg 10m" --scale in 1
```

*Never fewer than 2 instances for availability, never more than 12. Scale out fast, scale in slowly.*

On AKS, the cluster autoscaler does the same job for nodes. Set a minimum and maximum per node pool:

```bash
az aks nodepool update -g rg-exam-prod --cluster-name aks-prod -n userpool \
  --enable-cluster-autoscaler --min-count 2 --max-count 10
```

Low traffic services can scale to zero on Azure Container Apps or Functions Flex Consumption. Saanvi moved an admin API with 200 requests a day to Container Apps:

```bash
az containerapp update -g rg-exam-prod -n admin-api --min-replicas 0 --max-replicas 3
```

---

## 6. Spot VMs for Work That Can Be Interrupted

Azure Spot VMs use spare capacity at a discount of up to 90% compared with pay as you go. The catch is that Azure can evict them when it needs the capacity back, with about 30 seconds of notice through Scheduled Events, and they have no SLA. That is perfect for batch jobs, CI agents, rendering and transcoding, and wrong for a single database.

```bash
az vm create -g rg-exam-batch -n transcode-spot-01 \
  --image Ubuntu2404 --size Standard_F8s_v2 \
  --priority Spot --max-price -1 --eviction-policy Deallocate \
  --admin-username azureuser --generate-ssh-keys
```

*`--max-price -1` means you pay the current Spot price and are never evicted for price, only for capacity.*

On AKS, add a spot node pool that can scale down to zero. AKS puts a taint on spot nodes so normal pods never land there by accident:

```bash
az aks nodepool add -g rg-exam-prod --cluster-name aks-prod -n spotpool \
  --priority Spot --eviction-policy Delete --spot-max-price -1 \
  --node-vm-size Standard_D4as_v5 \
  --enable-cluster-autoscaler --min-count 0 --max-count 10
```

Only workloads that tolerate the taint and prefer spot nodes will run there:

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: transcode-batch
spec:
  backoffLimit: 6
  template:
    spec:
      restartPolicy: OnFailure
      tolerations:
        - key: kubernetes.azure.com/scalesetpriority
          operator: Equal
          value: spot
          effect: NoSchedule
      affinity:
        nodeAffinity:
          requiredDuringSchedulingIgnoredDuringExecution:
            nodeSelectorTerms:
              - matchExpressions:
                  - key: kubernetes.azure.com/scalesetpriority
                    operator: In
                    values:
                      - spot
      containers:
        - name: transcoder
          image: examacr.azurecr.io/transcoder:2.4.1
          resources:
            requests:
              cpu: "2"
              memory: 4Gi
```

*`backoffLimit: 6` lets the Job retry when a spot node is evicted mid run.*

---

## 7. Reservations, Savings Plans and Azure Hybrid Benefit

Commitment discounts are the last step, not the first. Commit only to the baseline that is left after rightsizing, scheduling and autoscaling.

![The order of compute savings in two rows. Top row: 1, measure with Advisor and metrics. 2, rightsize the size and family, in yellow. 3, schedule dev VMs off at night. Bottom row: 4, autoscale to match the load. 5, Spot for batch and stateless work. 6, commit last on the new baseline, in black.](../images/azure-compute-cost-optimization/1796033544824-695651215.png)

*Buy commitments last. Committing first locks waste in for one or three years.*

|  | Azure Reservations | Azure savings plan for compute | Azure Hybrid Benefit |
|---|---|---|---|
| What you commit | A VM size family in a region for 1 or 3 years | A fixed spend per hour for 1 or 3 years | Licences you already own with Software Assurance or subscriptions |
| Discount | Up to 72% versus pay as you go | Up to 65% versus pay as you go | Removes the Windows Server or SQL Server licence charge |
| Flexibility | Instance size flexibility inside the same group | Any region, size and many compute services | Applies per VM or SQL resource |
| Best for | Stable fleets that will not change size or region | Fleets that keep changing shape | Windows and SQL workloads |

Turning on Azure Hybrid Benefit for a Windows VM is one command once licensing confirms you are entitled to it:

```bash
az vm update -g rg-exam-prod -n win-reports-01 --license-type Windows_Server
```

Commitments apply automatically to matching usage. Check utilisation every month, because a reservation at 60% utilisation is still paid at 100%.

---

## 8. Saanvi's Cleanup, Step by Step

Here is how the eight weeks went, in the same order as the diagram above.

1. **Week 1, measure:** exported Advisor cost recommendations and 30 days of CPU and memory metrics for all 64 VMs into one sheet.
2. **Week 2, fix the stop habit:** found 6 VMs in the Stopped state that were still billing and deallocated them. Removed SSH shutdown from the team runbook.
3. **Week 3, schedule:** tagged 22 dev and QA VMs with `env=dev`, ran the deallocate script at 8 PM IST from a pipeline, and stopped the AKS dev cluster at night and on weekends.
4. **Weeks 4 and 5, rightsize:** moved the nine Standard_D8s_v5 API servers into a scale set of Standard_D4as_v5 with 2 to 12 instances and CPU based autoscale.
5. **Week 6, Spot:** moved video transcoding to an AKS spot node pool that scales from 0 to 10 nodes only while the nightly job runs.
6. **Weeks 7 and 8, commit:** bought a 1 year savings plan sized to the new steady baseline, and enabled Hybrid Benefit on three Windows reporting VMs the company already had licences for.

> 💡 **What changed**
> 
> No new tool and no rewrite. Saanvi stopped paying for hours nobody used, sizes nobody needed and flexibility the batch job did not care about. The November compute line came to ₹6.9 lakh, down 42%, and the January exam season ran with autoscale adding instances on its own.

---

## 9. Myths and Mistakes Beginners Make

**✅ Pros**

- Reality: Stopped only saves compute when it says deallocated; an OS shutdown keeps billing.
- Reality: reservations come last; buying first locks in today's oversized fleet.
- Reality: Spot is reliable for work that can retry, like batch, CI and stateless pods.

**❌ Cons**

- Myth: shutting down the VM from inside Linux stops the bill.
- Myth: the first step to save money is a 3 year reservation.
- Myth: Spot VMs are too risky for any real work.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using `az vm stop` to save money | Compute keeps billing because the VM is not deallocated | Use `az vm deallocate` or the portal Stop button |
| Setting auto shutdown time in IST | The CLI time is UTC, so VMs stop 5.5 hours late | Convert to UTC, or set the timezone in Terraform |
| Rightsizing on average CPU alone | The VM chokes at peak and someone resizes it back up | Check the maximum and memory before resizing |
| Running stateful databases on Spot | An eviction takes the database down | Use Spot only for work that can restart |
| Never checking reservation utilisation | Unused commitment is paid in full | Review utilisation monthly and adjust scope |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Stopped vs Stopped (deallocated)? | Only deallocated releases the host and stops compute billing; disks still bill |
| How do you find oversized VMs? | Advisor cost recommendations, then metrics for peak CPU and memory over a real lookback |
| Reservations or savings plan? | Reservations for stable size and region, savings plan for changing fleets, both after rightsizing |
| When would you use Spot VMs? | Interruptible work, eviction notice via Scheduled Events, AKS spot pools with taints and tolerations |
| How do you cut dev and test cost? | Auto shutdown, tag based deallocation, az aks stop, B series sizes |

#### A weak answer and a strong one

> I would buy reserved instances for all the VMs because that gives the biggest discount.

> I start with data: Advisor recommendations and 30 days of CPU and memory metrics. Then I rightsize, deallocate dev and test outside office hours, and put stateless tiers behind autoscale. Interruptible batch work goes to Spot or an AKS spot pool. Only then do I buy a savings plan or reservation for the steady baseline. In my last role that order took compute from ₹11.8 lakh to ₹6.9 lakh a month.

The strong answer shows the order of operations. Interviewers listen for that more than for discount percentages.

---

## 11. Try This Today

Use a free Azure account and keep everything in one resource group so you can delete it in one go.

- **Create:** a small Linux VM with `az vm create -g rg-lab -n lab-vm --image Ubuntu2404 --size Standard_B1s --generate-ssh-keys`.
- **Compare states:** run `az vm stop`, check `az vm get-instance-view -g rg-lab -n lab-vm --query "instanceView.statuses[1].displayStatus"`, then run `az vm deallocate` and check again.
- **Schedule:** add `az vm auto-shutdown` with a UTC time 10 minutes from now and watch it deallocate.
- **Read Advisor:** run the Advisor cost query from section 2 on your subscription.
- **Clean up:** `az group delete -n rg-lab --yes --no-wait` so the disk and IP stop billing too.

---

## 12. Key Takeaways

- Azure stops compute billing only when a VM is Stopped (deallocated); disks and static IPs keep billing until deleted.
- Measure with Advisor and real metrics, including peaks and memory, before resizing.
- Pick the family as carefully as the size: B series for bursty, AMD and Arm sizes for cheaper general purpose.
- Schedule dev and test, autoscale production, and send interruptible work to Spot.
- Buy reservations or a savings plan last, on the smaller baseline, and check utilisation every month.
- Next up is **FinOps**, which turns one cleanup like Saanvi's into a regular practice shared by engineering, finance and product teams.
