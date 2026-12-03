# Horizontal Scaling

*Google Cloud › Scalability & Performance*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-horizontal-scaling

Jiya was a DevOps engineer at a movie and events ticketing startup in Hyderabad. The booking API ran on two large `n2-standard-16` VMs in the Mumbai region, behind a load balancer. On a normal day they sat at 20% CPU and the team felt they had plenty of room. Then a big Telugu film opened its advance booking on a Friday at 10 AM, and traffic went from about 300 requests per second to 6,000 in four minutes.

Both VMs hit 100% CPU. For 25 minutes about 38% of requests failed with 502 errors, and roughly 9,000 bookings worth around ₹27 lakh never went through. In a panic, a teammate cloned the VM by hand and added four copies to the load balancer, which took 20 minutes. It made things worse in a new way: users were logged out mid payment, because sessions and carts lived in each VM's memory and the load balancer now sent their next click to a different machine. Jiya's team did not need bigger servers. They needed many small, identical servers that could appear in minutes, and an app that did not care which one answered.

![Map of this topic. At the top is Horizontal Scaling in a black box. Below it are six parts: what it means, more machines, not bigger. Where on Google Cloud, MIGs, GKE and Cloud Run. Jiya's Friday sale, 6,000 requests a second. Stateless apps, sessions out of the VM. Scaling out for real, gcloud and kubectl. And interview questions, what they really ask.](../images/gcp-horizontal-scaling/1796027107243-237199770.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Horizontal Scaling Means

> 💡 **In one line**
> 
> Horizontal scaling means handling more load by adding more machines or copies of your app (scaling out) and removing them when load drops (scaling in), with a load balancer spreading requests across all of them.

There are only two ways to give an app more capacity. You can make one machine bigger, which is **vertical scaling**, or you can run more machines side by side, which is **horizontal scaling**. The second one has no hard ceiling: if one VM handles 500 requests per second, twelve similar VMs handle roughly 6,000.

Horizontal scaling also gives you resilience for free. With two big VMs, losing one means losing half your capacity. With twelve small VMs spread across three zones, losing one means losing about 8%, and the rest barely notice.

|  | Horizontal (scale out) | Vertical (scale up) |
|---|---|---|
| What changes | Number of VMs, pods or instances | Size of one machine |
| Upper limit | Very high, mostly your quota and budget | The largest machine type available |
| Downtime to scale | None, new copies join while old ones serve | Usually a restart |
| Failure impact | Losing one copy loses a small slice | Losing the machine loses everything |
| What the app needs | Stateless design and a load balancer | Nothing special |

---

## 2. Where Horizontal Scaling Lives on Google Cloud

Almost every compute and data service on Google Cloud has a horizontal knob.

| Service | What you add | How it scales out |
|---|---|---|
| Compute Engine | VMs in a managed instance group (MIG) | Resize the MIG or attach an autoscaler |
| Google Kubernetes Engine | Pods, and nodes under them | Horizontal Pod Autoscaler plus cluster autoscaler |
| Cloud Run | Container instances | Automatic, between min and max instances |
| Cloud SQL | Read replicas | Send read queries to replicas |
| Spanner and Bigtable | Compute capacity or nodes | Add capacity, data is spread automatically |
| Pub/Sub workers | Subscriber VMs or pods | Scale on undelivered message count |

A regional MIG can hold up to 2,000 VMs and a zonal MIG up to 1,000, so the real limits are usually your project's CPU quota, your budget and your database. Check the **Quotas** page before a big event.

---

## 3. The Golden Rule: Keep Instances Stateless

Horizontal scaling only works if any copy can answer any request. That means nothing important lives only inside one VM or pod.

![Architecture from top to bottom. A black box, users on phones and browsers, sends traffic to a yellow box, the Application Load Balancer, one IP that spreads requests. It sends requests to the booking VMs in a managed instance group, 4 to 40 of them, all identical. The VMs keep sessions and carts in a yellow box, Memorystore for Redis, and store data in Cloud SQL, a primary plus read replicas.](../images/gcp-horizontal-scaling/1796027108005-537430185.png)

*The VMs hold no state of their own, so the load balancer can send any request to any of them.*

- **Sessions and carts:** move them to Memorystore for Redis or Valkey, or use signed tokens like JWTs that any VM can verify.
- **Uploaded files:** write them to Cloud Storage, never to the VM's local disk.
- **Data:** keep it in Cloud SQL, Spanner or Firestore, shared by every copy.
- **Config and secrets:** read them from instance metadata or Secret Manager at startup, so every new VM configures itself.
- **Logs:** send them to Cloud Logging through the Ops Agent, so they survive when a VM is removed.

```bash
gcloud redis instances create booking-sessions \
  --size=5 \
  --region=asia-south1 \
  --tier=standard \
  --redis-version=redis_7_2
```

*A 5 GB Standard tier Redis instance with a replica in a second zone. The app stores session data here instead of in memory.*

> **Note**
> 
> Load balancer session affinity (sticky sessions) can hide the problem, but it is a patch, not a fix. When a sticky VM is removed during scale in, those users still lose their sessions.

---

## 4. Scaling Out a Managed Instance Group

These commands assume a regional MIG called `booking-mig` already exists, built from an instance template as in the Managed Instance Groups topic. Outputs are from a test project in asia-south1; your names will differ.

#### Scale out by hand

```bash
gcloud compute instance-groups managed resize booking-mig \
  --region=asia-south1 \
  --size=10

gcloud compute instance-groups managed list --filter="name=booking-mig"
```

*Set the target size to 10, then check the group. The MIG creates the missing VMs from its template.*

```plaintext
NAME         LOCATION     SCOPE   BASE_INSTANCE_NAME  SIZE  TARGET_SIZE  INSTANCE_TEMPLATE  AUTOSCALED
booking-mig  asia-south1  region  booking             6     10           booking-v3         no
```

`SIZE` is how many VMs exist right now and `TARGET_SIZE` is how many the MIG is working towards. A minute or two later both read 10.

#### Let an autoscaler do it

```bash
gcloud compute instance-groups managed set-autoscaling booking-mig \
  --region=asia-south1 \
  --min-num-replicas=4 \
  --max-num-replicas=40 \
  --target-cpu-utilization=0.6 \
  --cool-down-period=120
```

*Keep average CPU near 60%, never go below 4 VMs or above 40, and give each new VM 120 seconds to warm up before its CPU counts.*

```plaintext
NAME         LOCATION     SCOPE   BASE_INSTANCE_NAME  SIZE  TARGET_SIZE  INSTANCE_TEMPLATE  AUTOSCALED
booking-mig  asia-south1  region  booking             18    18           booking-v3         yes
```

That second output is from the same group during a load test. The autoscaler chose 18 VMs by itself. The 60% target leaves headroom while new VMs boot.

---

## 5. Scaling Out on GKE and Cloud Run

#### GKE: more pods

```bash
kubectl scale deployment booking-api --replicas=12
kubectl get deployment booking-api
```

```plaintext
NAME          READY   UP-TO-DATE   AVAILABLE   AGE
booking-api   12/12   12           12          41d
```

A manual replica count is fine for a test, but production uses a **HorizontalPodAutoscaler** (HPA), which changes the replica count from metrics.

```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: booking-api
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: booking-api
  minReplicas: 4
  maxReplicas: 60
  metrics:
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: 60
```

*Keep average pod CPU near 60% of each pod's CPU request, between 4 and 60 replicas. The pods must set CPU requests for this to work.*

```plaintext
NAME          REFERENCE                TARGETS       MINPODS   MAXPODS   REPLICAS   AGE
booking-api   Deployment/booking-api   cpu: 71%/60%  4         60        14         6d
```

That is `kubectl get hpa` on a GKE cluster during a sale. Pods need nodes to run on, so on GKE Standard you also turn on the **cluster autoscaler** for the node pool. On GKE Autopilot, Google adds the nodes for you.

#### Cloud Run: instances

```bash
gcloud run deploy booking-api \
  --image=asia-south1-docker.pkg.dev/booking-prod-4821/apps/booking-api:3.4.1 \
  --region=asia-south1 \
  --min-instances=3 \
  --max-instances=200 \
  --concurrency=80
```

*Cloud Run adds container instances as requests arrive. Each instance takes up to 80 requests at once, 3 stay warm and the service never goes past 200.*

Your job on Cloud Run is choosing limits: a minimum to avoid cold starts at peak, and a maximum that protects your database.

---

## 6. What Happens When Traffic Arrives

![Flow of a scale out in two rows. First row, left to right: traffic jumps from 300 to 6,000 requests per second. CPU goes above 60% and the autoscaler notices, highlighted in yellow. The target size grows and the MIG creates VMs. Second row: each new VM boots and passes its health check in about 90 seconds. Then, in a black box, the load balancer adds them and CPU per VM drops.](../images/gcp-horizontal-scaling/1796027108823-552402880.png)

*Scaling out is not instant. Every step between the spike and relief takes time.*

The weak point is the time gap. A Compute Engine VM usually needs one to three minutes to boot, start the app and pass its health check. A pod on an existing node needs seconds, and a Cloud Run instance can start in about a second for a small container. During that gap, the existing copies carry the extra load, which is why you target 60% CPU and not 90%.

The second weak point is whatever sits behind the app. Twenty VMs with a pool of 50 database connections each means 1,000 connections, and a mid size Cloud SQL instance may refuse them. Scaling the app tier out often just moves the bottleneck to the database.

> 💡 **The bottleneck moves**
> 
> Every time you scale one tier out, check the next tier down. Put a connection pooler like PgBouncer in front of Cloud SQL, send read queries to read replicas, and cache hot data in Memorystore. Horizontal scaling is a property of the whole path, not of one tier.

---

## 7. Jiya's Friday, Replayed Properly

Before the next big release, Jiya rebuilt the booking tier for scaling out. The work took two weeks.

1. **Make the app stateless:** move sessions and carts to a Memorystore for Redis instance, and seat holds to Cloud SQL.
2. **Go small and many:** replace the two `n2-standard-16` VMs with a regional MIG of `n2-standard-4` VMs, built from an instance template with a startup script.
3. **Add an autoscaler:** minimum 4, maximum 40, target CPU 60%, 120 second warm up.
4. **Protect the database:** add PgBouncer, two read replicas for seat map reads, and a cap of 20 connections per VM.
5. **Raise quotas early:** request a higher N2 CPU quota in asia-south1 a week ahead.
6. **Load test:** replay 8,000 requests per second for 30 minutes and watch the MIG grow from 4 to 22 VMs.

On release day traffic again jumped from 300 to over 6,000 requests per second. The MIG grew to 19 VMs within five minutes, p99 latency stayed under 700 ms, and nobody was logged out because no VM held a session. When booking calmed down at noon, the group scaled back in to 5 VMs and the daily compute bill dropped below what the two big VMs had cost.

---

## 8. Common Myths

**✅ Pros**

- Reality: scaling out needs a stateless app first; extra VMs alone do not fix a stateful design.
- Reality: new VMs take minutes to help, so you keep headroom and scale early.
- Reality: many small VMs often cost the same or less, because you scale in when traffic drops.
- Reality: the database usually becomes the next bottleneck and needs its own plan.

**❌ Cons**

- Myth: if traffic grows, just add more VMs and you are done.
- Myth: autoscaling reacts instantly, so you can run at 90% CPU.
- Myth: more machines always means a bigger bill.
- Myth: once the app tier scales, the whole system scales.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Sessions in VM memory | Users are logged out when requests land on another VM | Store sessions in Memorystore or use signed tokens |
| Writing uploads to local disk | Files vanish when a VM is removed in scale in | Write files to Cloud Storage |
| Cloning VMs by hand in an incident | Slow, and copies drift from each other | Use a MIG with an instance template |
| No maximum on replicas | A traffic spike or bug creates hundreds of VMs and a huge bill | Always set a sensible max |
| Ignoring CPU quota | Scale out stops halfway through a sale | Request quota increases before big events |
| Forgetting the database | Hundreds of app copies exhaust database connections | Use pooling, read replicas and caching |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Horizontal vs vertical scaling? | More copies vs bigger machine, limits, downtime, failure impact |
| What makes an app scale horizontally? | Stateless design, shared session store, shared storage, load balancer |
| How do you scale VMs on Google Cloud? | Instance template, regional MIG, autoscaler with min, max and target |
| How do pods scale on GKE? | HPA for pods, cluster autoscaler or Autopilot for nodes, CPU requests set |
| Traffic doubles and errors rise even after scaling out. Why? | Boot time gap, quota limits, database connections, a hot shared dependency |

#### A weak answer and a strong one

> Horizontal scaling is adding more servers. On Google Cloud you can turn on autoscaling and it handles the traffic.

> Horizontal scaling means adding identical copies behind a load balancer instead of growing one machine. It only works if the app is stateless, so sessions go to Memorystore and files to Cloud Storage. On Compute Engine I use a regional MIG with an autoscaler at about 60% CPU, so there is headroom while new VMs boot. Then I check the database, because more app copies mean more connections. On a ticketing project we went from two big VMs to a MIG of 4 to 40 small ones and stopped losing sessions.

The strong answer names the precondition, the building blocks, the reason for the target and the next bottleneck.

---

## 11. Try This Today

Watch horizontal scaling happen in about 30 minutes using the free trial credit, or the free tier for the Cloud Run part.

- **Cloud Run:** deploy the public sample with `gcloud run deploy hello --image=us-docker.pkg.dev/cloudrun/container/hello --region=asia-south1 --allow-unauthenticated --max-instances=5`.
- **Send load:** run `hey -z 60s -c 200 YOUR_URL` from Cloud Shell after installing hey with `go install github.com/rakyll/hey@latest`.
- **Watch it scale:** open the service's Metrics tab and look at the container instance count climb, then stop at 5.
- **Clean up:** delete the service with `gcloud run services delete hello --region=asia-south1`.

---

## 12. Key Takeaways

- Horizontal scaling adds copies of your app behind a load balancer; vertical scaling makes one machine bigger.
- It only works when instances are stateless: sessions in Memorystore, files in Cloud Storage, data in a shared database.
- On Google Cloud you scale out with MIGs and autoscalers, GKE HPAs with the cluster autoscaler, and Cloud Run instance limits.
- New copies take time to become useful, so target around 60% CPU and always set a maximum.
- Every scale out moves pressure to the next tier, usually the database.
- Next up is **Vertical Scaling**, which covers when one bigger machine is the right answer and how to resize VMs, databases and containers safely.
