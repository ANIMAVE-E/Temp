# Three-Tier Architecture

*Google Cloud › Architecture Patterns*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-three-tier-architecture

Reyansh ran infrastructure for an online pharmacy startup in Hyderabad. The whole product lived on one Compute Engine VM: nginx, a Django app and PostgreSQL, all on a single `n2-standard-8` machine in `asia-south1-a`. It had worked fine for two years with about 2,000 orders a day.

Then marketing ran a Monsoon Health Sale. At 8 PM, 18,000 people opened the app within ten minutes. Django workers and PostgreSQL fought over the same 8 vCPUs, the database ran out of memory, and the VM stopped answering health checks. The site was down for 47 minutes, and the team later estimated about ₹6 lakh of lost orders. The postmortem had one line in bold: everything shares one machine, so everything fails together. Reyansh was asked to fix that before the Diwali sale, six weeks away.

![Map of this topic. At the top is Three-Tier Architecture. Below it are six parts: the three tiers, web, app and data. Network first, VPC, subnets and firewall. Web and app tiers, load balancers and managed instance groups. Data tier, Cloud SQL on private IP. Zone failure, Reyansh's sale day. And interview questions, what they really ask.](../images/gcp-three-tier-architecture/1796027327806-194695907.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Three-Tier Architecture Is

> 💡 **In one line**
> 
> Three-tier architecture splits an application into a presentation tier that faces users, an application tier that runs business logic, and a data tier that stores state, so each tier can be scaled, secured and recovered on its own.

The idea is decades old and still the backbone of most business apps: banking portals, ecommerce sites, HR systems. What the cloud adds is that each tier can be a managed, self healing service instead of a box someone has to babysit.

The golden rule is simple. Each tier talks only to the tier next to it. Users never reach the app tier directly, and nothing except the app tier ever reaches the database.

> Split by responsibility, connect by private network, and let only one door face the internet.

---

## 2. The Three Tiers on Google Cloud

Here is the layout Reyansh designed. Every box except the load balancer lives on private IP addresses.

![Three-tier layout from top to bottom. Users on browsers and mobile apps, in black, reach a global external Application Load Balancer with Cloud Armor and Cloud CDN, in yellow. It sends traffic to the web tier, a regional managed instance group in web-subnet. The web tier calls an internal load balancer that has a private IP only. That forwards to the app tier, a regional managed instance group in app-subnet. The app tier reads and writes the data tier, Cloud SQL with high availability on a private IP, in yellow, and also uses Memorystore for sessions and cache, in grey.](../images/gcp-three-tier-architecture/1796027329175-740607620.png)

*One public entry point. Everything behind it is private.*

| Tier | Common Google Cloud choices | What it does |
|---|---|---|
| Presentation | External Application Load Balancer, Cloud CDN, Cloud Armor, web MIG or Cloud Storage for static files | Terminates TLS, blocks bad traffic, serves pages and assets |
| Application | Regional MIG behind an internal load balancer, Cloud Run, or GKE | Runs business logic, talks to the database and other APIs |
| Data | Cloud SQL, AlloyDB, Memorystore, Cloud Storage | Stores orders, users, sessions and files |

A modern variant keeps the same three tiers but swaps the parts: static frontend in Cloud Storage behind the load balancer, app tier on Cloud Run, data in Cloud SQL. The pattern is about separation, not about VMs.

---

## 3. Network First: VPC, Subnets and Firewall Rules

Start with a custom mode VPC and one subnet per compute tier. The database gets its own range through private services access later.

```bash
gcloud compute networks create shop-vpc --subnet-mode=custom

gcloud compute networks subnets create web-subnet \
  --network=shop-vpc --region=asia-south1 --range=10.10.1.0/24

gcloud compute networks subnets create app-subnet \
  --network=shop-vpc --region=asia-south1 --range=10.10.2.0/24 \
  --enable-private-ip-google-access
```

*Custom mode means no surprise subnets in every region.*

Firewall rules enforce the golden rule. Google Cloud health checks and load balancer proxies come from `35.191.0.0/16` and `130.211.0.0/22`, so the web tier allows only those. The app tier allows only VMs tagged `web`, plus health checks.

```bash
gcloud compute firewall-rules create allow-lb-to-web \
  --network=shop-vpc --direction=INGRESS --action=ALLOW \
  --rules=tcp:80 \
  --source-ranges=35.191.0.0/16,130.211.0.0/22 \
  --target-tags=web

gcloud compute firewall-rules create allow-web-to-app \
  --network=shop-vpc --direction=INGRESS --action=ALLOW \
  --rules=tcp:8000 \
  --source-tags=web \
  --target-tags=app

gcloud compute firewall-rules create allow-hc-to-app \
  --network=shop-vpc --direction=INGRESS --action=ALLOW \
  --rules=tcp:8000 \
  --source-ranges=35.191.0.0/16,130.211.0.0/22 \
  --target-tags=app
```

*No rule allows the internet to reach the app tier, and no VM has an external IP.*

> **Note**
> 
> Since no VM has an external IP, add Cloud NAT on the region so VMs can still download OS updates and call payment gateway APIs. Inbound traffic stays blocked.

---

## 4. The Presentation Tier: Load Balancer, CDN and Web VMs

The global external Application Load Balancer gives one anycast IP, a Google managed TLS certificate, Cloud CDN for images and scripts, and Cloud Armor to block abusive traffic before it reaches your VMs.

```bash
gcloud compute health-checks create http web-hc \
  --port=80 --request-path=/healthz

gcloud compute backend-services create web-backend --global \
  --load-balancing-scheme=EXTERNAL_MANAGED \
  --protocol=HTTP --port-name=http \
  --health-checks=web-hc --enable-cdn

gcloud compute backend-services add-backend web-backend --global \
  --instance-group=web-mig --instance-group-region=asia-south1

gcloud compute url-maps create shop-map --default-service=web-backend

gcloud compute ssl-certificates create shop-cert \
  --domains=shop.example.com --global

gcloud compute target-https-proxies create shop-proxy \
  --url-map=shop-map --ssl-certificates=shop-cert

gcloud compute forwarding-rules create shop-https --global \
  --load-balancing-scheme=EXTERNAL_MANAGED \
  --target-https-proxy=shop-proxy --ports=443
```

*Health check, backend service, URL map, certificate, proxy and forwarding rule: the six pieces of an HTTPS load balancer.*

Check that the load balancer sees healthy web VMs. On Reyansh's project the output looked like this; names and IPs will differ for you.

```bash
gcloud compute backend-services get-health web-backend --global
```

```plaintext
---
backend: https://www.googleapis.com/compute/v1/projects/shop-prod/regions/asia-south1/instanceGroups/web-mig
status:
  healthStatus:
  - healthState: HEALTHY
    instance: https://www.googleapis.com/compute/v1/projects/shop-prod/zones/asia-south1-a/instances/web-mig-7k2p
    ipAddress: 10.10.1.5
    port: 80
  - healthState: HEALTHY
    instance: https://www.googleapis.com/compute/v1/projects/shop-prod/zones/asia-south1-b/instances/web-mig-q9xd
    ipAddress: 10.10.1.6
    port: 80
  kind: compute#backendServiceGroupHealth
```

---

## 5. The Application Tier: Private and Scalable

The app tier is a regional managed instance group spread over three zones, reached only through an internal load balancer. Each VM runs as its own service account, which is allowed to read secrets and connect to Cloud SQL and nothing else.

```bash
gcloud compute instance-templates create app-tpl-v1 \
  --machine-type=n2d-standard-4 \
  --network=shop-vpc --subnet=app-subnet --region=asia-south1 \
  --no-address --tags=app \
  --service-account=app-tier@shop-prod.iam.gserviceaccount.com \
  --scopes=cloud-platform \
  --image-family=ubuntu-2404-lts-amd64 --image-project=ubuntu-os-cloud

gcloud compute instance-groups managed create app-mig \
  --region=asia-south1 --template=app-tpl-v1 --size=3
```

*No external IP, tagged app, one dedicated service account, three VMs across zones.*

- **Stateless app VMs:** keep sessions in Memorystore, not on local disk, so any VM can serve any request and the MIG can replace VMs freely.
- **Secrets:** database passwords come from Secret Manager at startup, never baked into the image.
- **Scaling:** the web and app MIGs autoscale separately. During a sale the app tier usually needs more VMs than the web tier.

---

## 6. The Data Tier: Cloud SQL on a Private IP

Cloud SQL should have no public IP at all. Private services access reserves a range in your VPC and peers it with Google's service network, where Cloud SQL lives.

```bash
gcloud compute addresses create google-managed-services-shop-vpc \
  --global --purpose=VPC_PEERING --prefix-length=16 --network=shop-vpc

gcloud services vpc-peerings connect \
  --service=servicenetworking.googleapis.com \
  --ranges=google-managed-services-shop-vpc --network=shop-vpc

gcloud sql instances create shop-db \
  --database-version=POSTGRES_16 --edition=ENTERPRISE \
  --tier=db-custom-4-16384 --region=asia-south1 \
  --availability-type=REGIONAL \
  --network=projects/shop-prod/global/networks/shop-vpc \
  --no-assign-ip
```

*REGIONAL adds a standby in a second zone. --no-assign-ip means no public address.*

```bash
gcloud sql instances describe shop-db \
  --format="value(settings.availabilityType,ipAddresses[0].type,ipAddresses[0].ipAddress,gceZone,secondaryGceZone)"
```

```plaintext
REGIONAL	PRIVATE	10.20.0.3	asia-south1-a	asia-south1-c
```

Reads that do not need to be perfectly fresh, like product listings, can go to a read replica, and hot data like cart sessions goes to Memorystore for Redis. The database finally gets its own 16 GB of memory instead of fighting Django for it.

---

## 7. Surviving a Zone Failure

The real test of the design is what happens when a zone has a bad day.

![What happens when a zone fails, in two rows. Top row: zone a goes down, in black, and its VMs and the database primary are lost. Health checks fail, so the load balancer stops sending traffic there. The managed instance groups recreate VMs in zones b and c, in yellow. Bottom row: Cloud SQL fails over, in yellow, and the standby becomes primary. Orders keep flowing, in black, with the same database IP and only a short blip.](../images/gcp-three-tier-architecture/1796027330365-17534915.png)

*Each tier recovers on its own, so the whole app survives.*

> 💡 **Why separate tiers matter here**
> 
> On one VM, a zone failure meant total downtime until someone rebuilt the machine by hand. With three tiers, the load balancer, the MIGs and Cloud SQL each heal their own layer automatically, and the app reconnects to the same private IP after failover.

#### Reyansh's migration, step by step

1. Built `shop-vpc`, subnets, firewall rules and Cloud NAT with Terraform.
2. Created the Cloud SQL instance with HA and moved data with a dump and restore during a 20 minute night window.
3. Baked the Django app into an image and launched `app-mig` behind an internal load balancer.
4. Put nginx and static assets in `web-mig` behind the external load balancer with Cloud CDN.
5. Switched DNS to the new load balancer IP and kept the old VM for a week as a fallback.
6. Load tested at 3 times the Monsoon peak before Diwali.

On Diwali night 31,000 users arrived in the first 15 minutes. The app MIG grew from 3 to 9 VMs, Cloud SQL CPU peaked at 58 percent, and the site stayed up the whole evening.

---

## 8. Common Myths

**✅ Pros**

- Reality: three tiers is about separation of concerns, and works with Cloud Run or GKE too.
- Reality: a private database with no public IP is a basic security requirement, not an extra.
- Reality: separate tiers let you scale only the busy part, which usually costs less.
- Reality: monoliths can still be three tier; the split is about layers, not services.

**❌ Cons**

- Myth: three-tier means old style VMs and nothing else.
- Myth: a database password is enough protection on a public IP.
- Myth: more tiers always means a bigger bill.
- Myth: you must break the app into microservices before using tiers.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Giving app VMs external IPs | Anyone can scan and attack the business logic directly | Use --no-address and Cloud NAT for outbound calls |
| Cloud SQL with a public IP and 0.0.0.0/0 | Database is exposed to the whole internet | Private IP through private services access only |
| Storing sessions on the app VM | Users get logged out when the MIG replaces a VM | Keep sessions in Memorystore or the database |
| Forgetting health check ranges in firewall rules | Every backend shows UNHEALTHY and the site returns 502 | Allow 35.191.0.0/16 and 130.211.0.0/22 |
| Zonal database for a regional app | A zone outage takes the data tier down | Use availability type REGIONAL |

---

## 10. Interview Questions on This Topic

Three-tier design is a common warm up in cloud architecture rounds, and it quickly turns into networking and failure questions.

| Question | What a strong answer includes |
|---|---|
| Design a three-tier app on Google Cloud | External ALB, web MIG, internal LB, app MIG, Cloud SQL HA on private IP |
| How do you keep the database private? | Private services access, --no-assign-ip, firewall and IAM on the app tier only |
| What happens if one zone fails? | Regional MIGs recreate VMs, health checks steer traffic, Cloud SQL fails over |
| How do private VMs reach the internet? | Cloud NAT for outbound only, no inbound exposure |
| Why are backends unhealthy right after setup? | Firewall missing the health check ranges or wrong port or path |

#### A weak answer and a strong one

> I would put the frontend, backend and database on separate VMs so they are separated.

> Users hit a global external Application Load Balancer with Cloud Armor and CDN. Web and app tiers are regional MIGs in separate subnets with no external IPs, linked through an internal load balancer, and firewall rules use tags so only web reaches app. The app tier uses Cloud SQL with regional HA on a private IP, sessions in Memorystore, and Cloud NAT for outbound calls. A zone failure is absorbed by the MIGs and Cloud SQL failover.

The strong answer names real services, shows how traffic is restricted and explains failure handling without being asked.

---

## 11. Try This Today

Use the Google Cloud free trial credit or the always free tier. The network parts cost nothing.

- **Network:** create `shop-vpc`, the two subnets and the three firewall rules from section 3.
- **App VM:** launch one `e2-micro` in `us-central1`, which is in the free tier, with `--no-address --tags=app` in a subnet you create there.
- **Verify:** run `gcloud compute firewall-rules list --filter=network:shop-vpc` and explain in one line which tier each rule protects.
- **Stretch:** connect to the VM with `gcloud compute ssh --tunnel-through-iap` after allowing `35.235.240.0/20` on port 22, since it has no external IP.
- **Clean up:** delete the VM, firewall rules, subnets and VPC.

---

## 12. Key Takeaways

- Three-tier splits presentation, application and data so each can scale and fail on its own.
- Only the external load balancer faces the internet; web, app and data stay on private IPs.
- Firewall rules with tags enforce that each tier talks only to its neighbour.
- Regional MIGs and Cloud SQL with REGIONAL availability survive a zone failure.
- Stateless app VMs with sessions in Memorystore make scaling and healing safe.
- Next up is **Microservices**, which breaks the app tier into small independent services and shows how they run on Google Cloud.
