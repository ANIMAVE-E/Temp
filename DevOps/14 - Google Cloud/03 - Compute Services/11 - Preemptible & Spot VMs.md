# Preemptible & Spot VMs

*Google Cloud › Compute Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-preemptible-spot-vms

Meher was the only DevOps engineer at an edtech company in Pune that recorded about 1,200 hours of lecture video every week. Every night a batch job transcoded the new videos into four resolutions so students could stream them on slow mobile networks. The job ran on 40 `n2-standard-8` VMs in the Mumbai region from 11 PM to about 6 AM, and the compute bill for it alone had crossed ₹6.5 lakh a month. The CFO asked Meher a simple question: why are we paying full price for servers that do work nobody watches until morning?

Meher read about Spot VMs, saw discounts of 60 to 91 percent, and switched all 40 VMs to Spot the same afternoon. The first two nights went perfectly. On the third night, 17 of the 40 VMs were preempted between 2 and 3 AM. The transcoder kept progress only in memory, so every interrupted video started again from zero. By 8 AM, 140 lecture videos were still missing, and the support team spent the morning answering angry parents. The discount was real. The way Meher had used it was not.

![Map of this topic. At the top is Preemptible and Spot VMs. Below it are six parts: what Spot VMs are, spare capacity at a big discount. Spot versus preemptible and standard VMs. How preemption works, the signal and the stop or delete action. Clean shutdown, 30 seconds and checkpoints. Spot at scale, with managed instance groups and GKE node pools. And interview questions, what they really ask.](../images/gcp-preemptible-spot-vms/1796026455112-433276736.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Spot VMs Actually Are

> 💡 **In one line**
> 
> A Spot VM is a Compute Engine VM that runs on Google's spare capacity at a 60 to 91 percent discount, and Google can stop or delete it at any time with about 30 seconds of warning when it needs that capacity back.

Google keeps extra hardware in every zone so customers can create VMs whenever they want. Most of the time some of that hardware sits idle. Spot VMs let you rent it cheaply on one condition: when a standard customer needs the capacity, your VM is **preempted**. That is the whole deal. You trade reliability for price.

Spot prices are set per machine type and region, and Google can change them, at most once every 30 days. There is no bidding like the old AWS model. You simply choose the Spot provisioning model and pay the current Spot price.

Spot VMs are normal VMs in every other way. They run the same images, attach the same disks, can use GPUs, and join the same VPC. What they do not get is an availability SLA, live migration during host maintenance, or automatic restart.

> Spot is not a cheaper server. It is a cheaper server that you must be ready to lose.

---

## 2. Spot vs Preemptible vs Standard VMs

Preemptible VMs came first. Spot VMs are the newer model and Google recommends them for new workloads. Preemptible VMs still work, so you will see both in older projects and interview questions.

| Feature | Standard VM | Preemptible VM (legacy) | Spot VM |
|---|---|---|---|
| Price | Full on demand price | Large discount | 60 to 91 percent off on demand |
| Can be stopped by Google | No | Yes, any time | Yes, any time |
| Maximum run time | None | 24 hours, then always stopped | None |
| Warning before stop | Not applicable | About 30 seconds | About 30 seconds |
| Live migration on maintenance | Yes | No | No |
| Availability SLA | Yes | No | No |
| gcloud flag | default | --preemptible | --provisioning-model=SPOT |
| Committed use discounts apply | Yes | No | No |

The 24 hour limit is the big practical difference. A preemptible VM is stopped after 24 hours even if nobody else wants the capacity. A Spot VM can run for weeks if capacity stays free. That makes Spot a better fit for long running workers and Kubernetes nodes.

---

## 3. How Preemption Works

Preemption follows the same steps every time. Knowing them is how you design a workload that survives it.

![Preemption flow from top to bottom: Compute Engine needs capacity for standard workloads. A soft off signal is sent to your Spot VM. The shutdown script runs for about 30 seconds on a best effort basis. The termination action applies: STOP keeps the disks while DELETE removes the VM. Finally a managed instance group recreates the VM when capacity returns.](../images/gcp-preemptible-spot-vms/1796026456376-564204494.png)

*Your only window to react is the shutdown script. Everything after that is automatic.*

- **The signal:** Compute Engine sends an ACPI soft off signal, the same thing a power button press sends. The guest OS starts shutting down.
- **The window:** you get about 30 seconds. If the VM is still running after that, it is forced off. Shutdown scripts run in this window, but only on a best effort basis.
- **STOP:** the VM moves to TERMINATED state. Boot and data disks stay, and you keep paying for the disks. You can start it again later.
- **DELETE:** the VM and its boot disk (if set to auto delete) are removed. This suits managed instance groups, which create fresh VMs from a template.
- **No guarantee to start:** if Spot capacity is short, creating or starting a Spot VM can fail with an error such as `ZONE_RESOURCE_POOL_EXHAUSTED`.

---

## 4. Creating a Spot VM with gcloud

Two flags make a VM Spot: the provisioning model and the termination action.

```bash
gcloud compute instances create transcode-test-1 \
  --zone=asia-south1-a \
  --machine-type=n2-standard-8 \
  --provisioning-model=SPOT \
  --instance-termination-action=STOP \
  --image-family=debian-12 \
  --image-project=debian-cloud
```

*`--provisioning-model=SPOT` asks for Spot pricing. `--instance-termination-action` decides whether preemption stops or deletes the VM.*

In Meher's project the output looked like this; your IPs and project ID will differ. The *PREEMPTIBLE* column reads true for Spot VMs too.

```plaintext
Created [https://www.googleapis.com/compute/v1/projects/edtech-media-prod/zones/asia-south1-a/instances/transcode-test-1].
NAME              ZONE           MACHINE_TYPE   PREEMPTIBLE  INTERNAL_IP  EXTERNAL_IP   STATUS
transcode-test-1  asia-south1-a  n2-standard-8  true         10.160.0.12  34.93.118.40  RUNNING
```

#### Check the scheduling settings

```bash
gcloud compute instances describe transcode-test-1 \
  --zone=asia-south1-a \
  --format="value(scheduling.provisioningModel,scheduling.instanceTerminationAction,scheduling.automaticRestart,scheduling.onHostMaintenance)"
```

```plaintext
SPOT	STOP	False	TERMINATE
```

Automatic restart is off and host maintenance means terminate, because Spot VMs cannot be live migrated.

#### Find out which VMs were preempted

```bash
gcloud compute operations list \
  --filter="operationType=compute.instances.preempted" \
  --limit=2
```

*Every preemption is recorded as a system event operation, so you can count them per night.*

```plaintext
NAME                                                       TYPE                         TARGET                                     HTTP_STATUS  STATUS  TIMESTAMP
systemevent-1764469630412-6440b5d2e8f1a-3c1f9d0e-7a2b4c6d  compute.instances.preempted  asia-south1-a/instances/transcoder-mig-7k2p  200          DONE    2026-11-29T13:17:10.412-08:00
systemevent-1764469512083-6440b56a1c9e2-81d2a7f4-5e3c9b1a  compute.instances.preempted  asia-south1-b/instances/transcoder-mig-q4xm  200          DONE    2026-11-29T13:15:12.083-08:00
```

---

## 5. Shutting Down Cleanly in 30 Seconds

Meher's real mistake was not using Spot. It was keeping all progress in memory. A Spot workload must save its state somewhere durable, either continuously or in the last 30 seconds.

Inside the VM, the metadata server tells you whether the shutdown is a preemption. The `preempted` value returns `TRUE` once preemption has started.

```bash
curl -s -H "Metadata-Flavor: Google" \
  "http://metadata.google.internal/computeMetadata/v1/instance/preempted"
```

```plaintext
TRUE
```

Meher's shutdown script stops the worker so it writes its checkpoint, then copies checkpoints to Cloud Storage.

```bash
#!/bin/bash
set -euo pipefail

MD="http://metadata.google.internal/computeMetadata/v1"
PREEMPTED=$(curl -s -H "Metadata-Flavor: Google" "$MD/instance/preempted")

if [ "$PREEMPTED" = "TRUE" ]; then
  logger -t transcoder "Spot preemption, saving checkpoints"
  systemctl stop transcoder.service
  gcloud storage cp /data/checkpoints/*.json "gs://edtech-transcode-checkpoints/$(hostname)/"
fi
```

*Saved as `shutdown.sh` and attached with `--metadata-from-file=shutdown-script=shutdown.sh`.*

> **Note**
> 
> Treat the shutdown script as a bonus, not a guarantee. The safest design writes checkpoints every few minutes during normal work, so even a hard stop loses only a few minutes of progress.

---

## 6. Spot at Scale: Managed Instance Groups and GKE

Single Spot VMs are fine for experiments. In production you let a **managed instance group** (MIG) replace preempted VMs for you.

```bash
gcloud compute instance-templates create transcoder-spot-v1 \
  --machine-type=n2-standard-8 \
  --provisioning-model=SPOT \
  --instance-termination-action=DELETE \
  --image-family=debian-12 \
  --image-project=debian-cloud \
  --metadata-from-file=shutdown-script=shutdown.sh

gcloud compute instance-groups managed create transcoder-mig \
  --template=transcoder-spot-v1 \
  --size=40 \
  --region=asia-south1 \
  --target-distribution-shape=ANY
```

*A regional MIG with `--target-distribution-shape=ANY` can place VMs in whichever zone has Spot capacity.*

When a VM is preempted, the MIG notices it is missing and creates a new one from the template as soon as capacity is available. With DELETE as the action, you do not pay for stopped disks piling up.

#### Spot nodes in GKE

```bash
gcloud container node-pools create spot-pool \
  --cluster=media-cluster \
  --region=asia-south1 \
  --spot \
  --machine-type=n2-standard-8 \
  --enable-autoscaling \
  --min-nodes=0 \
  --max-nodes=10
```

GKE labels Spot nodes with `cloud.google.com/gke-spot=true`. Use that label to send only interruption tolerant pods there, and keep the grace period short because the node has only about 30 seconds in total.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: transcode-worker
spec:
  replicas: 20
  selector:
    matchLabels:
      app: transcode-worker
  template:
    metadata:
      labels:
        app: transcode-worker
    spec:
      terminationGracePeriodSeconds: 15
      nodeSelector:
        cloud.google.com/gke-spot: "true"
      containers:
        - name: worker
          image: asia-south1-docker.pkg.dev/edtech-media-prod/media/transcoder:2.4.1
          resources:
            requests:
              cpu: "2"
              memory: 4Gi
```

*Workers land only on Spot nodes and get 15 seconds to finish cleanly.*

---

## 7. Meher's Pipeline, Rebuilt Properly

Two weeks later Meher rebuilt the job around interruptions instead of hoping they would not happen.

![Rebuilt pipeline in two rows. First row: a Pub/Sub queue with one message per video feeds the Spot MIG workers, 40 regional VMs highlighted in yellow, which write checkpoints to a Cloud Storage bucket. Second row: a small standard pool of 4 VMs picks up deadline work, and the result is videos ready by 8 AM at a third of the cost.](../images/gcp-preemptible-spot-vms/1796026457723-52009934.png)

*Spot does the bulk of the work. A small standard pool protects the deadline.*

1. **Queue the work:** each video becomes one Pub/Sub message, acknowledged only after the upload finishes, so a preempted job simply goes back to the queue.
2. **Checkpoint often:** the transcoder saves progress to Cloud Storage every 2 minutes and resumes from the last checkpoint.
3. **Use a regional Spot MIG:** 40 VMs across all three Mumbai zones, recreated automatically after preemption.
4. **Keep a standard safety pool:** 4 standard VMs start at 5 AM and finish anything still in the queue.
5. **Watch preemptions:** a log based metric on `compute.instances.preempted` alerts if more than 30 percent of the group is lost in an hour.

The next month the bill for the batch job was about ₹2.2 lakh instead of ₹6.5 lakh. Preemptions still happened most nights, but every video was ready before 8 AM.

> 💡 **What changed**
> 
> Meher stopped treating preemption as a failure and started treating it as a normal event. Queue, checkpoint, recreate, and keep a small standard backup. That pattern is what makes Spot safe.

---

## 8. Common Myths

**✅ Pros**

- Reality: Spot VMs have no 24 hour limit; only legacy preemptible VMs do.
- Reality: many Spot VMs run for days, but you must design as if any one can vanish.
- Reality: Spot suits any stateless or checkpointed work, including GKE workers and CI runners.
- Reality: there is no bidding on Google Cloud; you pay the published Spot price.

**❌ Cons**

- Myth: Spot VMs are always stopped after 24 hours.
- Myth: Spot VMs are preempted every few minutes, so they are useless.
- Myth: Spot is only for research and big data jobs.
- Myth: you must bid a price to get Spot capacity, like old AWS Spot.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Keeping progress only in memory | Every preemption restarts the work from zero | Checkpoint to Cloud Storage every few minutes |
| Running a single primary database on Spot | Preemption causes an outage and possible data loss | Keep stateful primaries on standard VMs |
| Using STOP inside a MIG setup | Stopped VMs and their disks pile up and cost money | Use DELETE and let the MIG recreate VMs |
| Pinning Spot VMs to one zone | One zone running short of capacity stops all work | Use a regional MIG across zones |
| Long grace periods on Spot GKE pods | Pods are killed before they finish shutting down | Keep terminationGracePeriodSeconds at 15 or less |
| Buying CUDs for Spot capacity | Commitments do not apply to Spot VMs | Commit only to steady standard usage |

---

## 10. Interview Questions on This Topic

Cost optimisation questions almost always include Spot. Interviewers want to hear the trade off and the design that handles it.

| Question | What a strong answer includes |
|---|---|
| What is a Spot VM? | Spare capacity, 60 to 91 percent off, can be preempted any time, about 30 seconds notice |
| Spot vs preemptible? | Preemptible has a 24 hour limit; Spot does not; Spot is the recommended model now |
| How do you detect preemption? | Metadata server preempted value, shutdown script, compute.instances.preempted operations |
| Which workloads fit Spot? | Batch, CI runners, stateless workers, fault tolerant GKE pods; not single primary databases |
| How do you make Spot reliable? | Queues, checkpoints, regional MIGs, multiple zones, a small standard fallback pool |

#### A weak answer and a strong one

> Spot VMs are cheap VMs that can be shut down, so we use them to save money.

> Spot VMs use Google's spare capacity at 60 to 91 percent off, but Google can preempt them any time with about 30 seconds of notice, and there is no SLA. I used a regional Spot MIG for a video transcoding job with work in Pub/Sub and checkpoints in Cloud Storage, so a preempted VM lost at most two minutes. A small standard pool finished leftovers before the deadline, and the bill dropped by about two thirds.

The strong answer states the trade off, shows the mechanism that handles preemption, and gives a measured result.

---

## 11. Try This Today

This exercise costs a few rupees on the free trial credits. Delete everything at the end.

- **Create:** a small Spot VM: `gcloud compute instances create spot-lab --zone=us-central1-a --machine-type=e2-small --provisioning-model=SPOT --instance-termination-action=STOP`.
- **Add a shutdown script:** that runs `logger "spot shutdown started"`, using `--metadata=shutdown-script=...` on `gcloud compute instances add-metadata`.
- **Simulate preemption:** with `gcloud compute instances simulate-maintenance-event spot-lab --zone=us-central1-a` and watch the VM move to TERMINATED.
- **Check the logs:** in Logs Explorer for your shutdown message, then run `gcloud compute instances delete spot-lab --zone=us-central1-a`.

---

## 12. Key Takeaways

- Spot VMs run on spare capacity at 60 to 91 percent off and can be preempted at any time.
- Preemption gives about 30 seconds of warning; shutdown scripts run on a best effort basis.
- Spot VMs have no 24 hour limit; legacy preemptible VMs do.
- Queue the work, checkpoint often, use regional MIGs, and keep a small standard pool for deadlines.
- Keep single primary databases and anything that cannot be interrupted on standard VMs.
- Next up is **Committed Use Discounts**, which shows how to cut the cost of steady, always on workloads by committing to one or three years of usage.
