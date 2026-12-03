# Compute Cost Optimization

*Google Cloud › Cost Optimization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-compute-cost-optimization

Anika was the only platform engineer at an edtech company in Pune that ran live classes for about 1.2 lakh school students. Everything sat on Google Cloud in `asia-south1`, and in October the Compute Engine part of the bill touched ₹8.2 lakh. The CFO sent one line on Slack: bring it under ₹5.5 lakh by January, and do not break live classes.

Anika opened the console and started counting. There were 46 VMs. The production API servers were `n2-standard-8` machines with an average CPU of 11 percent. Twelve dev and staging VMs ran all night and all weekend though nobody touched them after 9 PM. A nightly video transcoding job used 10 on demand VMs for four hours. And 9 persistent disks, about 3 TB in total, were attached to nothing at all. The money was not going into one big mistake. It was leaking from twenty small ones.

![Map of this topic. At the top is Compute Cost Optimization. Below it are six parts: rightsizing, match VMs to real usage. Machine families, E2, N2D, T2D and custom. Idle resources, schedules and cleanup. Spot and autoscaling, pay only when busy. Discounts in order, Anika's 35 percent cut. And interview questions, what they really ask.](../images/gcp-compute-cost-optimization/1796027169586-298668925.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Compute Cost Optimization Means

> 💡 **In one line**
> 
> Compute cost optimization is the habit of paying only for the vCPUs, memory and disks your workloads actually need, for only the hours they need them, at the lowest pricing model that still meets your reliability goals.

On Compute Engine you pay per second for vCPUs and memory while a VM runs, and per month for the disks and IP addresses it keeps, even when it is stopped. So there are only four ways to spend less: run fewer resources, run smaller ones, run them for fewer hours, or pay a lower rate for each hour.

This topic covers the first three in depth and shows where discounts fit. Commitments got their own topic earlier in this module; here you will see why they come last, not first.

> Discounts make waste cheaper. Optimization removes the waste. Do the second one first.

---

## 2. Rightsizing With the Recommender

Most teams pick a machine type on launch day, often by guessing big, and never look again. Google Cloud watches every VM for you. The **Recommender** service reads CPU and memory usage from Cloud Monitoring and suggests a smaller (or sometimes larger) machine type.

![How a rightsizing recommendation is made, in three rows. Top row: a running n2-standard-8 VM sends CPU and memory data to Cloud Monitoring. Middle row, in yellow: the Recommender reads recent days of usage and produces a recommendation to move to n2-standard-4. Bottom row: an engineer reviews it and runs stop, resize and start, and the outcome, in black, is a smaller bill on fewer vCPUs.](../images/gcp-compute-cost-optimization/1796027170451-663907396.png)

*The Recommender suggests. A human still decides and applies the change.*

```bash
gcloud recommender recommendations list \
  --project=edtech-prod \
  --location=asia-south1-a \
  --recommender=google.compute.instance.MachineTypeRecommender \
  --format="table(name.basename():label=ID, description, primaryImpact.costProjection.cost.units:label=MONTHLY_CHANGE)"
```

*Machine type recommendations are per zone, so run this for each zone you use.*

On Anika's project the output looked like this. Costs are in the billing account currency, here rupees, and a negative number is a saving. Your IDs and amounts will differ.

```plaintext
ID                                    DESCRIPTION                                                              MONTHLY_CHANGE
3f1c8e2a-7b44-4d0e-9a61-2c5d0e8b1f37  Save cost by changing machine type from n2-standard-8 to n2-standard-4.  -14212
9a0d51c4-1e26-4b8f-8c3a-6f27d9e4a210  Save cost by changing machine type from n2-standard-8 to n2-standard-4.  -14212
c7e2b9f0-5d13-4a6e-b1f8-0e93a4c6d582  Save cost by changing machine type from n2-highmem-4 to n2-standard-4.   -4980
```

Changing the machine type needs the VM to be stopped. In a managed instance group you change the instance template instead and roll it out. For a single VM:

```bash
gcloud compute instances stop api-3 --zone=asia-south1-a
gcloud compute instances set-machine-type api-3 \
  --zone=asia-south1-a --machine-type=n2-standard-4
gcloud compute instances start api-3 --zone=asia-south1-a
```

*Stop, resize, start. Do it one VM at a time behind a load balancer so users never notice.*

> **Note**
> 
> Install the Ops Agent on your VMs. Without it, Google Cloud cannot see memory usage from inside the guest, and memory based suggestions are less accurate.

---

## 3. Picking the Right Machine Family

The same 4 vCPUs cost different amounts on different machine families. Moving a workload to a cheaper family is often a bigger win than shrinking it.

| Family | What it is good at | Cost notes |
|---|---|---|
| E2 | Dev, staging, small web servers, internal tools | Lowest list price; shared core types like e2-small for tiny loads; no sustained use discount |
| N2 and N2D | General production apps and databases | Sustained use discounts apply; N2D on AMD is usually cheaper than N2 |
| T2D and C4A | Scale out web tiers, containers, microservices | Strong price performance; C4A uses Google's Arm based Axion CPU, so images must be built for Arm |
| C3 and C4 | Latency sensitive and CPU heavy work | Higher price per vCPU, worth it only when you need the speed |
| Custom machine types | Odd shapes like 6 vCPUs with 20 GB | Slightly higher price per unit than predefined types, cheaper than jumping to the next size |

```bash
gcloud compute instances create report-worker-1 \
  --zone=asia-south1-a \
  --machine-type=n2d-custom-6-20480 \
  --image-family=ubuntu-2404-lts-amd64 \
  --image-project=ubuntu-os-cloud
```

*A custom N2D machine with 6 vCPUs and 20 GB of memory. Memory in the name is in MB.*

Sustained use discounts are automatic. When an eligible VM, such as N1, N2 or N2D, runs for a large part of the month, Google Cloud lowers its rate without you doing anything. E2 and many newer families do not get them, which is fine because their base price is already low.

---

## 4. Stop Paying for Idle Resources

Idle waste comes in three shapes: VMs that run when nobody uses them, disks attached to nothing, and IP addresses reserved for nothing. A stopped VM stops vCPU and memory charges, but its persistent disks and any reserved IP keep billing.

#### Run dev VMs only in office hours

An **instance schedule** is a resource policy that starts and stops VMs on a cron schedule. Anika's 12 dev and staging VMs were busy about 60 hours a week out of 168.

```bash
gcloud compute resource-policies create instance-schedule dev-office-hours \
  --region=asia-south1 \
  --vm-start-schedule="0 9 * * MON-FRI" \
  --vm-stop-schedule="0 21 * * MON-FRI" \
  --timezone="Asia/Kolkata" \
  --description="Dev and staging run 9 AM to 9 PM on weekdays"

gcloud compute instances add-resource-policies dev-api-1 \
  --zone=asia-south1-a \
  --resource-policies=dev-office-hours
```

*Create the schedule once in the region, then attach it to each VM.*

The schedule runs as the Compute Engine Service Agent, so that agent needs permission to start and stop VMs, for example the Compute Instance Admin (v1) role on the project. Without it, the schedule silently does nothing. The same policy in Terraform looks like this:

```hcl
resource "google_compute_resource_policy" "office_hours" {
  name   = "dev-office-hours"
  region = "asia-south1"

  instance_schedule_policy {
    vm_start_schedule {
      schedule = "0 9 * * MON-FRI"
    }
    vm_stop_schedule {
      schedule = "0 21 * * MON-FRI"
    }
    time_zone = "Asia/Kolkata"
  }
}
```

*Attach it with resource_policies on each google_compute_instance.*

#### Find orphaned disks, IPs and stopped VMs

```bash
#!/usr/bin/env bash
set -euo pipefail

project="${1:?usage: compute-waste.sh PROJECT_ID}"

echo "Unattached disks"
gcloud compute disks list --project="$project" \
  --filter="-users:*" \
  --format="table(name,zone.basename(),sizeGb,type.basename())"

echo
echo "Reserved IPs not in use"
gcloud compute addresses list --project="$project" \
  --filter="status=RESERVED" \
  --format="table(name,region.basename(),address)"

echo
echo "Stopped VMs that still keep disks"
gcloud compute instances list --project="$project" \
  --filter="status=TERMINATED" \
  --format="table(name,zone.basename(),machineType.basename())"
```

*compute-waste.sh: a read only audit. Stopped VMs show the status TERMINATED in gcloud.*

```plaintext
Unattached disks
NAME                ZONE           SIZE_GB  TYPE
old-mongo-data      asia-south1-a  1000     pd-ssd
transcode-scratch   asia-south1-b  500      pd-balanced
backup-test-disk    asia-south1-c  500      pd-standard

Reserved IPs not in use
NAME           REGION       ADDRESS
legacy-lb-ip   asia-south1  34.93.112.48

Stopped VMs that still keep disks
NAME           ZONE           MACHINE_TYPE
load-test-01   asia-south1-a  n2-standard-16
```

Before deleting a disk, take a snapshot if there is any doubt. A snapshot of a mostly empty 1 TB SSD costs a small fraction of the disk itself. The Recommender also has idle resource recommenders for VMs, disks and addresses that flag the same things automatically.

---

## 5. Spot VMs and Autoscaling for Variable Work

**Spot VMs** use spare Google capacity at a 60 to 91 percent discount. The catch: Google can reclaim them at any moment with about 30 seconds of warning. They are perfect for work that can restart, like Anika's nightly video transcoding, CI runners and batch jobs.

```bash
gcloud compute instance-templates create transcode-spot \
  --machine-type=t2d-standard-8 \
  --provisioning-model=SPOT \
  --instance-termination-action=DELETE \
  --image-family=ubuntu-2404-lts-amd64 \
  --image-project=ubuntu-os-cloud
```

*A template for Spot workers. DELETE removes reclaimed VMs so their boot disks stop billing too.*

For web traffic that rises and falls, let a managed instance group grow and shrink instead of sizing for the peak all day.

```bash
gcloud compute instance-groups managed set-autoscaling api-mig \
  --region=asia-south1 \
  --min-num-replicas=3 \
  --max-num-replicas=12 \
  --target-cpu-utilization=0.65 \
  --cool-down-period=90
```

*Keep 3 VMs at night, grow to 12 during the 7 PM class rush, aim for 65 percent CPU.*

On GKE the same ideas apply: use Spot node pools for interruptible pods, set the cluster autoscaler profile to `optimize-utilization` so empty nodes are removed faster, or use Autopilot, where you pay for pod requests rather than whole nodes.

---

## 6. Discounts Come Last: The Right Order

Every lever affects the next one, so the order matters.

![Decision chain from top to bottom. First, is the VM needed? If no, delete or schedule it. Second, is it the right size? If no, apply rightsizing. Both of these are yellow. Third, can it be interrupted? If yes, move to Spot VMs. Fourth, does load swing? If yes, autoscale a managed instance group. Last, shown in black, is it steady all year? If yes, buy a commitment.](../images/gcp-compute-cost-optimization/1796027171212-894023776.png)

*Remove waste first, then pick the cheapest pricing model for what is left.*

> 💡 **Why order matters**
> 
> If Anika had bought a three year commitment for 46 VMs on day one, the company would have locked in paying for oversized machines and idle dev boxes until 2029. Rightsizing after a commitment does not reduce the commitment. Commit only to the small steady floor that remains after cleanup.

#### Anika's plan, in the order it ran

1. **Cleanup:** snapshotted and deleted the 9 orphaned disks and released 2 unused IPs.
2. **Schedules:** put the 12 dev and staging VMs on the office hours schedule.
3. **Rightsizing:** moved production API servers from `n2-standard-8` to `n2d-standard-4`, one VM at a time.
4. **Autoscaling:** replaced 10 fixed API VMs with a MIG of 3 to 12.
5. **Spot:** moved the nightly transcoding workers to Spot VMs with retry logic in the job queue.
6. **Commitment:** after a month of stable data, bought a one year commitment for the 3 VM floor only.

January's Compute Engine line came to ₹5.3 lakh, about 35 percent lower, with no change in class quality. The CPU graph on the API tier now sat near 60 percent instead of 11.

---

## 7. Common Myths

**✅ Pros**

- Reality: commitments help most after rightsizing, when you know your true steady floor.
- Reality: Spot VMs are safe for any job that can retry or checkpoint its work.
- Reality: a stopped VM still bills for its disks and reserved IPs.
- Reality: smaller VMs at 60 percent CPU often respond just as fast as big ones at 11 percent.

**❌ Cons**

- Myth: the quickest way to save is to buy a three year commitment.
- Myth: Spot VMs are too unreliable for anything real.
- Myth: stopping a VM makes it completely free.
- Myth: shrinking VMs always makes the app slower.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Applying every rightsizing suggestion blindly | A memory hungry service gets squeezed and crashes | Check the Ops Agent memory graph and test in staging first |
| Buying commitments before cleanup | You pay for waste at a discount for years | Clean up, rightsize, then commit to the floor |
| Spot VMs for a single stateful database | Data loss or long outages when the VM is reclaimed | Use Spot only for stateless or retryable work |
| Forgetting the service agent role for schedules | VMs never stop and nobody notices | Grant start and stop permissions and check the next morning |
| Deleting disks without a snapshot | Someone needed that old data after all | Snapshot, wait a few weeks, then delete the snapshot |

---

## 9. Interview Questions on This Topic

Cost questions are now common in cloud and SRE interviews, because every team is asked to spend less.

| Question | What a strong answer includes |
|---|---|
| How would you cut a Compute Engine bill by 30 percent? | Find waste first, rightsize, schedule dev, Spot for batch, autoscale, commit last |
| What does a stopped VM still cost? | Persistent disks, snapshots and reserved IP addresses |
| When would you not use Spot VMs? | Stateful single instances, work that cannot restart, strict latency SLOs |
| How do you find rightsizing candidates? | Recommender machine type recommendations, Ops Agent memory data, utilisation dashboards |
| Commitment or Spot for a steady database? | Commitment, because the database is steady and must not be interrupted |

#### A weak answer and a strong one

> I would buy committed use discounts and switch everything to cheaper machines.

> I would start with an audit: unattached disks, unused IPs and stopped VMs, then Recommender suggestions checked against memory data. Dev VMs go on an office hours schedule, batch work moves to Spot with retries, and the web tier autoscales. Only after a month of clean data would I commit to the steady floor. On one project that sequence cut compute spend by about 35 percent.

The strong answer shows an order, names real tools, respects reliability and ends with a measurable result.

---

## 10. Try This Today

Use a free trial or a personal project with one or two small VMs. Everything here is read only or costs a few rupees.

- **Audit:** save the compute-waste.sh script and run it against your project. Note anything you can remove.
- **Recommender:** run the machine type recommendations command for your zone. A brand new VM may need a few days of data first.
- **Schedule:** create an instance schedule that stops an e2-micro test VM at 10 PM and check the next morning that it is stopped.
- **Spot:** create a Spot e2-small VM, then run `gcloud compute instances describe` on it and find the `provisioningModel: SPOT` line.
- **Clean up:** delete the test VMs and the schedule when you are done.

---

## 11. Key Takeaways

- You pay for vCPUs and memory while a VM runs, and for disks and reserved IPs all the time.
- The Recommender suggests smaller machine types; check memory data before applying them.
- Cheaper families like E2, N2D and T2D, and custom shapes, often save more than shrinking alone.
- Instance schedules, cleanup scripts, Spot VMs and autoscaling remove most idle spend.
- Commit last, and only to the steady floor that remains after optimization.
- Next up is **Three-Tier Architecture**, which starts the architecture patterns module with the classic web, app and database layout on Google Cloud.
