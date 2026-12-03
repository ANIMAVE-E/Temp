# Vertical Scaling

*Google Cloud › Scalability & Performance*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-vertical-scaling

Aditya was a platform engineer at an online test prep company in Noida. Every Sunday evening, results for the national mock test went live at 6 PM, and about 1.8 lakh students opened the app within fifteen minutes to see their rank. The results database was PostgreSQL on Cloud SQL with 4 vCPUs and 16 GB of RAM. It had coped for a year. This Sunday a new rank comparison feature ran an extra query per student, and by 6:05 PM the database sat at 98% CPU with queries taking 9 seconds.

Adding app VMs would not help, because all of them talked to the same single primary database. Aditya opened the console and bumped the instance to 16 vCPUs at 6:20 PM. The change worked, but it restarted the database, and the whole app returned errors for about four minutes at the worst possible moment. Support got over 600 angry messages. The fix itself was right. The timing and the preparation were wrong, and this lesson is about doing vertical scaling the calm way.

![Map of this topic. At the top is Vertical Scaling in a black box. Below it are six parts: what it means, one bigger machine. When to scale up, databases and big processes. Aditya's results night, 98% CPU at 6 PM. Resizing a VM, stop, change, start. Cloud SQL, containers, tier, CPU and memory. And interview questions, what they really ask.](../images/gcp-vertical-scaling/1796027260222-609839816.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Vertical Scaling Means

> 💡 **In one line**
> 
> Vertical scaling means giving a single machine more power, more vCPUs, memory, disk or IOPS (scaling up), or less of it to save money (scaling down), without changing how many machines you run.

On Google Cloud that means changing a VM's **machine type**, a Cloud SQL instance's **tier**, a disk's size or performance, or the CPU and memory given to a container. The app does not change at all, which is why vertical scaling is often the fastest relief in an incident.

It has two limits. First, there is a ceiling: once you are on the largest machine type that fits your workload, there is nowhere left to go. Second, most changes need a restart, so there is a short outage unless the service is built to hide it.

| Resource | What you change | Restart needed? |
|---|---|---|
| Compute Engine VM | Machine type, for example n2-standard-4 to n2-standard-8 | Yes, the VM must be stopped |
| Persistent Disk or Hyperdisk | Size, and IOPS or throughput on Hyperdisk | No, it is done online |
| Cloud SQL | Tier: vCPUs and memory | Yes on Enterprise edition; near zero downtime on Enterprise Plus |
| Cloud Run | CPU and memory per instance | No, a new revision takes over |
| GKE pod | CPU and memory requests and limits | Usually the pod is recreated |

---

## 2. When Scaling Up Is the Right Call

Scaling out is the default for stateless web tiers, but some workloads cannot be split across copies easily. That is where scaling up wins.

![Decision flow from top to bottom. A yellow question box: is the load in one place, a database primary or one process? If yes, a black box: scale up, a bigger machine type or tier. If no, a second yellow question: is the app stateless, can any copy answer? If yes, a black box: scale out with a MIG, HPA or Cloud Run. If no, a white box: scale up now, then make it stateless.](../images/gcp-vertical-scaling/1796027262760-870989324.png)

*Scale out when you can, scale up when the work cannot be split, and treat a stateful app as a reason to fix the design later.*

- **A single database primary:** all writes go to one Cloud SQL or self managed primary. Read replicas help reads, but writes need a bigger primary.
- **One big process:** a Java service with a 40 GB heap, an in memory cache or an analytics job that must hold a dataset in RAM.
- **Licences per server:** some commercial software is priced per machine, so fewer bigger machines cost less.
- **Quick relief:** a stateful legacy app that cannot scale out yet. Scale up today, redesign later.

Picking the right machine family matters as much as the size.

| Family | Good for | Notes |
|---|---|---|
| E2 | General purpose, small and medium apps | Lowest cost, up to 32 vCPUs |
| N2, N2D, N4 | Balanced production workloads | Larger sizes, N2 goes up to 128 vCPUs |
| C3, C4 | CPU heavy work, high per core speed | Compute optimized |
| M3 and other M series | Very large in memory databases like SAP HANA | Memory optimized, terabytes of RAM |
| Custom machine types | An exact mix, like 6 vCPUs and 32 GB | Available on E2, N2, N2D and some others |

---

## 3. Resizing a Compute Engine VM

Compute Engine cannot change a running VM's machine type. You stop it, change it and start it again. Disks, the internal IP and metadata stay the same.

![Resize flow in two rows. First row, left to right: plan a window, 2 AM with low traffic. Stop the VM, disks stay attached. Set the machine type to n2-highmem-8, highlighted in yellow. Second row: start the VM, with the same disks and internal IP. Then, in a black box, verify that the app is healthy and memory is OK.](../images/gcp-vertical-scaling/1796027261579-276507534.png)

*A VM resize is a planned restart. Pick a quiet time, or take the VM out of the load balancer first.*

```bash
gcloud compute instances stop report-vm --zone=asia-south1-a

gcloud compute instances set-machine-type report-vm \
  --zone=asia-south1-a \
  --machine-type=n2-highmem-8

gcloud compute instances start report-vm --zone=asia-south1-a

gcloud compute instances describe report-vm \
  --zone=asia-south1-a \
  --format="value(machineType.basename(),status)"
```

*Stop, change to 8 vCPUs and 64 GB, start, then confirm the new type.*

```plaintext
n2-highmem-8	RUNNING
```

For an exact size, use a custom machine type name such as `n2-custom-6-32768`, which means 6 vCPUs and 32 GB. Memory is given in MB and must be a multiple of 256.

> **Note**
> 
> An ephemeral external IP is released when a VM stops, so the VM may come back with a new public IP. Reserve a static external IP for anything users or partners reach directly.

#### Growing a disk without downtime

```bash
gcloud compute disks resize report-data \
  --size=500GB \
  --zone=asia-south1-a

sudo resize2fs /dev/sdb
df -h /mnt/data
```

*Grow the disk from Google Cloud, then grow the ext4 file system inside the VM. Both run while the app keeps working.*

```plaintext
Filesystem      Size  Used Avail Use% Mounted on
/dev/sdb        492G  171G  321G  35% /mnt/data
```

That output is from a Debian 12 VM where the data disk has no partition table. A disk can only grow, never shrink, so increase it in sensible steps. On Hyperdisk you can also raise IOPS and throughput online with `gcloud compute disks update` and its `--provisioned-iops` flag.

---

## 4. Scaling Up Cloud SQL

```bash
gcloud sql instances patch results-db \
  --tier=db-custom-16-65536
```

*Move the instance to 16 vCPUs and 64 GB. gcloud warns that the instance will restart and asks you to confirm.*

```plaintext
Patching Cloud SQL instance...done.
Updated [https://sqladmin.googleapis.com/sql/v1beta4/projects/exam-results-prod/instances/results-db].
```

On the **Enterprise** edition this restart usually means a few minutes without the database. On **Enterprise Plus**, changing the machine type is a near zero downtime operation, with a pause that is usually under a second. Either way, applications should retry failed connections.

Storage is separate from the tier. Turn on automatic storage increase with `--storage-auto-increase` so a growing database never runs out of disk, and remember that Cloud SQL storage cannot be shrunk later.

---

## 5. Scaling Up Containers

#### Cloud Run

```bash
gcloud run services update results-api \
  --region=asia-south1 \
  --cpu=4 \
  --memory=8Gi
```

*This creates a new revision with 4 vCPUs and 8 GiB per instance. Traffic moves to it once it is ready, so there is no outage.*

#### GKE with the Vertical Pod Autoscaler

Guessing pod sizes is hard. The **Vertical Pod Autoscaler** (VPA) watches real usage and recommends CPU and memory requests. It is built into GKE: Autopilot has it on, and on Standard clusters you enable it with `gcloud container clusters update CLUSTER --enable-vertical-pod-autoscaling`.

```yaml
apiVersion: autoscaling.k8s.io/v1
kind: VerticalPodAutoscaler
metadata:
  name: results-api
spec:
  targetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: results-api
  updatePolicy:
    updateMode: "Off"
```

*updateMode Off only gives recommendations. Auto lets VPA apply them by recreating pods, which you should not combine with an HPA scaling on the same CPU or memory metric.*

```plaintext
NAME          MODE   CPU    MEM      PROVIDED   AGE
results-api   Off    850m   1438Mi   True       3d
```

That is `kubectl get vpa` after three days. The pods asked for 500m CPU, so VPA is saying they really need about 850m.

---

## 6. Right Sizing: Scaling Down Matters Too

Vertical scaling works in both directions. Many teams scale up during an incident and never scale back down, paying for idle cores for months. Google Cloud's Recommender watches VM usage and suggests better machine types.

```bash
gcloud recommender recommendations list \
  --project=exam-results-prod \
  --location=asia-south1-a \
  --recommender=google.compute.instance.MachineTypeRecommender \
  --format="value(description)"
```

```plaintext
Save cost by changing machine type from n2-standard-8 to n2-standard-4.
Save cost by changing machine type from e2-standard-16 to e2-standard-8.
```

Cloud SQL has similar overprovisioned and underprovisioned instance recommendations in the console. Review them once a month.

> 💡 **Vertical scaling buys time**
> 
> A bigger machine is a quick, honest fix, but it keeps one machine as the single point of failure and it has a ceiling. Use it to get through today, then ask whether the work can be split, cached or optimised so you do not need the next size up.

---

## 7. Aditya's Results Night, Replayed Properly

The week after the incident, Aditya made a plan for the next Sunday.

1. **Find the real cause:** Query Insights showed the rank query doing a full table scan; an index cut it from 1.2 s to 40 ms.
2. **Size ahead, not during:** scale the database to 8 vCPUs and 32 GB at 2 AM on Saturday, inside the maintenance window.
3. **Move to Enterprise Plus:** so future tier changes cause a pause of about a second, not minutes.
4. **Add retries:** the app retries database connections with backoff, so a brief pause is invisible.
5. **Scale down after:** a scheduled job drops the tier on Monday morning, when the rush is over.

At 6 PM the next Sunday, 1.9 lakh students checked results. CPU peaked at 55%, p99 latency stayed under 300 ms, and nobody on the support team got an angry message. The bigger tier ran for about 30 hours a week instead of all week.

---

## 8. Myths and Mistakes

**✅ Pros**

- Reality: most VM and Cloud SQL Enterprise resizes need a restart, so plan a window.
- Reality: a bigger machine does not fix a missing index or a slow query.
- Reality: scaling down saves real money and is just as important as scaling up.
- Reality: vertical scaling is fine for databases and big single processes.

**❌ Cons**

- Myth: you can resize any VM live with no downtime.
- Myth: more vCPUs will always make the app faster.
- Myth: once a machine is upsized, leave it that way to be safe.
- Myth: vertical scaling is old fashioned and always the wrong choice.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Resizing a database at peak | The restart causes an outage during the busiest minutes | Resize in a quiet window, or use Enterprise Plus |
| Scaling up to hide a bad query | Cost goes up and the problem returns with more data | Check Query Insights and fix the query first |
| Relying on an ephemeral external IP | The VM returns with a new public IP after a stop | Reserve a static IP |
| Growing the disk but not the file system | df still shows the old size | Run resize2fs or xfs_growfs inside the VM |
| Never scaling down | You pay for idle cores for months | Review Recommender suggestions monthly |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Vertical vs horizontal scaling? | Bigger machine vs more copies, ceiling, restart, single point of failure |
| How do you change a VM's machine type? | Stop, set-machine-type, start; disks and internal IP stay |
| When would you choose to scale up? | Single write primary, big in memory process, licences, quick relief |
| What happens when you change a Cloud SQL tier? | Restart on Enterprise, near zero downtime on Enterprise Plus, retries in the app |
| How do you size pods on GKE? | Vertical Pod Autoscaler recommendations, careful mixing with HPA |

#### A weak answer and a strong one

> Vertical scaling is increasing CPU and RAM. You just change the machine type when the server is slow.

> Vertical scaling means giving one machine more vCPUs, memory or IOPS. On Compute Engine you stop the VM, change the machine type and start it, so I plan a window. I use it where work cannot be split, like a single Cloud SQL primary. Before scaling I check whether a slow query is the real cause, and afterwards I watch Recommender so we scale back down. On a results platform we added one index and a planned tier change at 2 AM, and stopped the Sunday outages.

The strong answer covers the restart, when the approach fits, the check before spending money and the habit of scaling down.

---

## 10. Try This Today

Resize a VM yourself in about 15 minutes, inside the free trial credit.

- **Create:** `gcloud compute instances create lab-vm --zone=asia-south1-a --machine-type=e2-small`.
- **Check:** SSH in and run `nproc` and `free -h`. Note the numbers.
- **Resize:** stop the VM, run `set-machine-type` with `e2-standard-2`, then start it.
- **Compare:** run `nproc` and `free -h` again, and see whether the external IP changed.
- **Clean up:** `gcloud compute instances delete lab-vm --zone=asia-south1-a`.

---

## 11. Key Takeaways

- Vertical scaling changes the size of one machine; it is quick but has a ceiling and keeps a single point of failure.
- Compute Engine VMs must be stopped to change machine type; disks can grow online but never shrink.
- Cloud SQL tier changes restart Enterprise instances; Enterprise Plus makes them near zero downtime.
- Cloud Run and GKE scale containers up through CPU and memory settings, and VPA recommends the numbers.
- Fix slow queries before buying bigger machines, and scale back down when the rush is over.
- Next up is **Autoscaling Policies**, which shows how to tell Google Cloud exactly when to add and remove capacity, using CPU, load balancer, custom metrics and schedules.
