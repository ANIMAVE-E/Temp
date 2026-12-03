# Zones

*Google Cloud › GCP Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-zones

Advik ran infrastructure for a quick commerce startup in Hyderabad that promised groceries in 15 minutes. The whole backend lived in Google Cloud's Mumbai region: six VMs for the order API, one VM running PostgreSQL, and a Redis VM for carts. Advik had chosen asia-south1 for low latency, which was the right call. What nobody had chosen on purpose was the zone. Every single VM had been created in `asia-south1-a`, because that was what the console offered first and nobody changed it.

On a Saturday evening, during the 7 PM rush, a networking problem hit that one zone. Zones b and c in the same region were fine. For 52 minutes the app showed a spinner, about 3,800 orders failed, and the founders later estimated ₹19 lakh in lost sales plus a wave of one star reviews. The postmortem had one uncomfortable line: *the region had three zones and we used one*. Advik was asked to make sure a single zone could never take the business down again.

![Map of this topic. At the top is Zones. Below it are six parts: what a zone is, one failure domain. Names and scope, what zonal means. Spreading VMs, with a regional MIG. Data across zones, Cloud SQL high availability and disks. GKE across zones, with topology spread. And interview questions, what they really ask.](../images/gcp-zones/1796026334108-436557103.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Zone Actually Is

> 💡 **In one line**
> 
> A zone is a deployment area inside a Google Cloud region with its own independent power, cooling and networking, so it fails separately from the other zones in that region.

The previous topic called a region a geographic area. A zone is the unit inside it that actually fails. Google designs zones so that a problem in one, such as a power fault, a cooling failure or a network issue, should not spread to the others. That is why a region with three zones gives you three chances instead of one.

Zones in a region are connected by Google's own high bandwidth, low latency network. Round trips between zones are usually a few milliseconds or less, which is fast enough for a database to copy every write synchronously to another zone. That one fact makes almost every high availability design on Google Cloud possible.

Most regions have three zones. A few have more, for example us-central1 has four: a, b, c and f. The letter is just a label. It says nothing about age, size or quality.

---

## 2. Zone Names and Zonal Resources

A zone name is the region name plus a letter: `asia-south1-a`, `asia-south1-b`, `asia-south1-c`. Any resource tied to a zone name is **zonal**, and it shares the fate of that zone.

| Resource | Scope | What happens if one zone fails |
|---|---|---|
| Compute Engine VM | Zonal | The VM is unreachable until the zone recovers |
| Zonal persistent disk | Zonal | The disk cannot be attached elsewhere during the outage |
| Zonal managed instance group | Zonal | Every instance is in the failed zone |
| Regional managed instance group | Regional | Instances in the other zones keep serving |
| Regional persistent disk | Regional | Data is replicated to a second zone and can be attached there |
| Cloud SQL with high availability | Regional | Standby in another zone takes over automatically |
| GKE regional cluster | Regional | Control plane and nodes are spread across zones |

> **Note**
> 
> Zones also differ in what hardware they offer. A particular machine family or GPU type may exist in asia-south1-a but not in asia-south1-c. Check before you assume a template will work everywhere.

```bash
gcloud compute zones list --filter="region:asia-south1"
gcloud compute machine-types list --filter="name=c3-standard-4 AND zone ~ asia-south1" --format="value(zone)"
```

*The first command lists the zones and their status. The second shows which zones offer a specific machine type.*

```plaintext
NAME           REGION       STATUS  NEXT_MAINTENANCE  TURNDOWN_DATE
asia-south1-a  asia-south1  UP
asia-south1-b  asia-south1  UP
asia-south1-c  asia-south1  UP
asia-south1-a
asia-south1-b
asia-south1-c
```

Output is from Cloud Shell in late 2026; machine type availability changes over time, so run it yourself before planning.

---

## 3. How a Multi Zone Design Looks

The fix for Advik's outage was not more VMs. It was the same number of VMs spread across three zones, with a load balancer in front and a database that keeps a live copy in a second zone.

![Multi zone design. At the top is a load balancer that health checks every zone. It sends traffic to three zones side by side: asia-south1-a with 2 web VMs, asia-south1-b with 2 web VMs, and asia-south1-c with 2 web VMs. The middle zone points down to a dashed box where the Cloud SQL primary in zone a sends a synchronous copy of every write to the Cloud SQL standby in zone b, both highlighted in yellow.](../images/gcp-zones/1796026335355-158485394.png)

*Same six VMs as before, now split two per zone, with the database primary and standby in different zones.*

If zone a disappears, four VMs remain in b and c, the load balancer stops sending traffic to zone a, and the standby database becomes the primary. Users see a short blip instead of an hour long outage.

---

## 4. Spreading VMs with a Regional Managed Instance Group

A **regional managed instance group** (MIG) creates identical VMs from one template and spreads them across zones for you. If a VM or a whole zone goes bad, the group recreates instances where it can.

```bash
gcloud compute instance-templates create order-api-tmpl \
  --machine-type=e2-standard-2 \
  --image-family=debian-12 --image-project=debian-cloud \
  --tags=http-server

gcloud compute health-checks create http order-api-hc \
  --port=8080 --request-path=/healthz

gcloud compute instance-groups managed create order-api-mig \
  --region=asia-south1 \
  --zones=asia-south1-a,asia-south1-b,asia-south1-c \
  --template=order-api-tmpl --size=6 \
  --target-distribution-shape=EVEN \
  --health-check=order-api-hc --initial-delay=120
```

*Template, health check, then a regional group of six VMs spread evenly over three zones with autohealing.*

- **--region:** makes the group regional. Using `--zone` instead would create a zonal group, which is exactly the old problem.
- **--target-distribution-shape=EVEN:** keeps the same number of VMs in each zone. Other shapes such as BALANCED and ANY trade evenness for easier capacity.
- **--health-check:** enables autohealing, so a VM whose `/healthz` stops answering is recreated.
- **--initial-delay:** gives a new VM 120 seconds to boot before health checks count against it.

```bash
gcloud compute instance-groups managed list-instances order-api-mig --region=asia-south1
```

```plaintext
NAME                ZONE           STATUS   HEALTH_STATE  ACTION  INSTANCE_TEMPLATE  VERSION_NAME  LAST_ERROR
order-api-mig-4kzp  asia-south1-a  RUNNING  HEALTHY       NONE    order-api-tmpl
order-api-mig-9wqd  asia-south1-a  RUNNING  HEALTHY       NONE    order-api-tmpl
order-api-mig-b7tn  asia-south1-b  RUNNING  HEALTHY       NONE    order-api-tmpl
order-api-mig-h2xs  asia-south1-b  RUNNING  HEALTHY       NONE    order-api-tmpl
order-api-mig-m5vc  asia-south1-c  RUNNING  HEALTHY       NONE    order-api-tmpl
order-api-mig-r8jl  asia-south1-c  RUNNING  HEALTHY       NONE    order-api-tmpl
```

Two VMs in each zone, all healthy. This listing became Advik's proof in the follow up review.

---

## 5. Keeping Data Safe Across Zones

Stateless VMs are the easy part. Data is harder, because a disk or a database in one zone is a single point of failure. Google Cloud gives you two managed answers.

#### Cloud SQL with high availability

```bash
gcloud sql instances create orders-db \
  --database-version=POSTGRES_16 \
  --edition=ENTERPRISE \
  --tier=db-custom-2-8192 \
  --region=asia-south1 \
  --availability-type=REGIONAL
```

*`--availability-type=REGIONAL` puts a standby in a second zone and copies every write to it synchronously.*

If the primary's zone fails, Cloud SQL promotes the standby, usually within about a minute, and the instance keeps the same IP address, so apps reconnect without config changes. You can rehearse this with `gcloud sql instances failover orders-db`.

#### Regional persistent disks

```bash
gcloud compute disks create redis-data \
  --region=asia-south1 \
  --replica-zones=asia-south1-a,asia-south1-b \
  --size=100GB --type=pd-balanced
```

*A regional disk keeps a synchronous replica in two zones. If zone a fails, you attach it to a VM in zone b.*

For newer machine series, the Hyperdisk equivalent is Hyperdisk Balanced High Availability. The idea is the same: two zones hold the same blocks at the same time.

---

## 6. Zones on GKE

If you run Kubernetes, the same rule applies. A regional GKE cluster puts the control plane and nodes in several zones. `gcloud container clusters create shop --region=asia-south1 --num-nodes=1` creates one node in each zone, so three nodes in total. Autopilot clusters are always regional.

Nodes in three zones do not guarantee your pods are spread. The scheduler could still place all replicas in one zone. A topology spread constraint fixes that:

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: order-api
spec:
  replicas: 6
  selector:
    matchLabels:
      app: order-api
  template:
    metadata:
      labels:
        app: order-api
    spec:
      topologySpreadConstraints:
        - maxSkew: 1
          topologyKey: topology.kubernetes.io/zone
          whenUnsatisfiable: DoNotSchedule
          labelSelector:
            matchLabels:
              app: order-api
      containers:
        - name: api
          image: asia-south1-docker.pkg.dev/quickcart-prod/apps/order-api:2.3.1
          ports:
            - containerPort: 8080

```

*maxSkew: 1 means no zone may have more than one pod above any other zone.*

---

## 7. Advik's Zone Drill

A design that has never been tested is a guess. Before calling the work finished, Advik ran a drill in staging, which matched production with smaller machines.

1. **Baseline:** run a load test of 200 orders per minute and confirm all six VMs are healthy.
2. **Break zone a:** stop both VMs in asia-south1-a with `gcloud compute instances stop`.
3. **Watch traffic:** the load balancer marks them unhealthy within a few health check intervals and sends orders to b and c.
4. **Fail the database:** run `gcloud sql instances failover orders-db` and time the reconnect.
5. **Measure:** count failed requests during the drill and compare with the 52 minute outage.
6. **Repeat quarterly:** put the drill on the team calendar, because config drift quietly breaks redundancy.

![What happens when a zone fails, in two rows. First row: zone a fails, from a power or network issue, shown in grey. Health checks fail for VMs in zone a. The load balancer, highlighted in yellow, sends traffic to zones b and c. Second row: Cloud SQL fails over to the standby in zone b, highlighted in yellow. The final outcome: orders keep flowing, a short blip and no outage.](../images/gcp-zones/1796026336490-237552938.png)

*The drill rehearses exactly this sequence so the real event is boring.*

The result: 41 failed requests out of about 4,000 during a 70 second blip, almost all during the database failover. The app retried them automatically. The MIG also brought the stopped VMs back by itself, which was a nice surprise.

> 💡 **What changed**
> 
> Advik did not buy more servers or move regions. The six VMs and one database simply stopped sharing a single failure domain. Spreading across zones costs very little and turns a zone outage from a business incident into a log entry.

---

## 8. Common Myths

**✅ Pros**

- Reality: zones fail independently, so using one zone leaves the region's redundancy unused.
- Reality: zone letters are labels only; pick zones based on capacity and hardware, not the letter.
- Reality: a multi zone design needs replicated data too, such as Cloud SQL HA or regional disks.
- Reality: traffic between zones has a small per GB charge, which is usually tiny next to outage costs.

**❌ Cons**

- Myth: once you pick the right region, the zone does not matter.
- Myth: zone a is the main zone and the others are backups.
- Myth: spreading VMs across zones is enough on its own.
- Myth: multi zone designs are free in every way.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Every VM in the console's default zone | One zone issue takes down the whole app | Use a regional MIG across all zones |
| Database on a single VM | The data tier dies with its zone | Use Cloud SQL with --availability-type=REGIONAL |
| Using --zone when creating a MIG | You get a zonal group with the same weakness | Use --region and list the zones |
| Assuming every zone has every machine type | Templates fail in one zone with a resource error | Check machine types per zone first |
| Never testing failover | Redundancy silently breaks and nobody knows | Run a zone drill every quarter |

---

## 10. Interview Questions on This Topic

Zones are a favourite for testing whether a candidate thinks about failure.

| Question | What a strong answer includes |
|---|---|
| What is a zone? | An isolated failure domain inside a region with its own power, cooling and network |
| Zonal vs regional resources? | Examples of each, and what survives when one zone fails |
| How do you make VMs zone resilient? | Regional MIG, health checks, autohealing, a load balancer |
| How do you protect the database? | Cloud SQL HA with a standby in another zone, or regional disks |
| How do you know it works? | A failover drill with measured results, repeated regularly |

#### A weak answer and a strong one

> A zone is a data centre inside a region. For high availability you should use multiple zones.

> A zone is an isolated failure domain inside a region, like asia-south1-a, with independent power, cooling and network. Single VMs and zonal disks die with their zone, so I run stateless tiers in a regional MIG across all three zones behind a load balancer, and the database as Cloud SQL with regional availability. After a single zone outage cost us 52 minutes, I rebuilt it this way and a staging drill showed a 70 second blip instead.

The strong answer names the failure domain, separates compute from data, and proves the design with a measured drill.

---

## 11. Try This Today

This takes about 30 minutes on the free trial credit. Three e2-micro VMs for half an hour cost only a few rupees, and you delete everything at the end.

- **Explore:** in Cloud Shell run `gcloud compute zones list --filter="region:asia-south1"`.
- **Build:** create an instance template with `e2-micro` and a regional MIG of size 3 across the three zones, using the commands in section 4.
- **Verify:** run `list-instances` and confirm one VM per zone.
- **Break it:** stop the VM in zone a and watch the group recreate or restart it.
- **Clean up:** delete the MIG, template and health check with `gcloud compute instance-groups managed delete` and the matching delete commands.

---

## 12. Key Takeaways

- A zone is an independent failure domain inside a region, usually one of three.
- Zonal resources such as VMs and zonal disks share the fate of their zone.
- Regional MIGs, Cloud SQL HA and regional disks spread compute and data across zones.
- On GKE, use regional clusters and topology spread constraints on the zone label.
- Test failover with a drill, because untested redundancy is only a theory.
- Next up is **Points of Presence & Network Edge**, which shows how user traffic enters Google's network close to the user before it ever reaches a region or zone.
