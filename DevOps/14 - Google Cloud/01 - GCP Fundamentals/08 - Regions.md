# Regions

*Google Cloud › GCP Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-regions

Navya was the second DevOps hire at a digital lending startup in Bengaluru with about 4 lakh borrowers on its app. When the first engineers set up Google Cloud two years earlier, they followed a quickstart tutorial and clicked through the defaults. Everything landed in `us-central1` in Iowa: the API on Cloud Run, a Cloud SQL database and a bucket of KYC documents. Nobody noticed until the app grew. Each API call now took about 240 ms just to cross the Pacific and back, and a loan application screen that made six calls felt sluggish on Indian mobile networks.

Then a compliance review arrived. RBI rules for digital lenders require borrower data to be stored on servers in India, and the bucket holding 900 GB of PAN and Aadhaar scans was sitting in the United States. The CTO gave Navya six weeks to move everything, prove where the data lived, and make sure nobody could ever repeat the mistake. That job starts with one word that looks simple and is not: **region**.

![Map of this topic. At the top is Regions. Below it are six parts: what a region is, one area with several zones. Names and India regions, asia-south1 and asia-south2. Resource scope, global, regional and zonal. Choosing a region, users, law, price and services. Data residency, an org policy guardrail. And interview questions, what they really ask.](../images/gcp-regions/1796026175761-115289494.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Region Actually Is

> 💡 **In one line**
> 
> A Google Cloud region is an independent geographic area, such as Mumbai or Iowa, that contains several zones, and it is the place where your regional resources and your data physically live.

A region is not a single data centre. Each region is split into **zones**, usually three, and each zone is a separate failure domain with its own power, cooling and networking. The zones in a region are close enough to talk to each other with very low latency, typically well under 5 ms round trip, but far enough apart that one power or cooling failure should not take down the others.

Google Cloud runs more than 40 regions across the Americas, Europe, Asia, the Middle East, Africa and Australia, and new ones keep opening. The exact count changes, so always check the official locations page rather than a number in an old blog post.

Why does the word matter so much? Because almost every resource you create asks you for a location, and that answer decides three things at once: how far your users' requests travel, which country's laws apply to your data, and what you pay.

---

## 2. Region Names and the Regions Near India

Region names follow a pattern: a continent or area, a direction, and a number. `asia-south1` is the first region in South Asia. A zone adds a letter, so `asia-south1-a` is one zone inside it. You will see these names in every gcloud command, Terraform file and console page.

| Region | City | Why an Indian team might pick it |
|---|---|---|
| asia-south1 | Mumbai, India | Lowest latency for most Indian users, data stays in India |
| asia-south2 | Delhi, India | Second Indian region, a natural disaster recovery pair for Mumbai |
| asia-southeast1 | Jurong West, Singapore | Many services launch here early, good for South East Asia users |
| us-central1 | Council Bluffs, Iowa, USA | Common tutorial default, wide service availability, far from India |
| europe-west1 | St. Ghislain, Belgium | Serving European customers, EU data rules |

> **Note**
> 
> The number in a region name is not a ranking. asia-south2 is not newer technology or a backup of asia-south1. It is simply the second region Google opened in that area.

---

## 3. Global, Regional and Zonal Resources

Every Google Cloud resource has a **scope**. Knowing the scope tells you what survives a failure and what you have to replicate yourself.

![Resource scopes in a project. At the top is project kredit-prod, where resources live at three scopes. It points to Global, which covers the VPC network, images and the global load balancer. It points to Regional, highlighted in yellow, which covers subnets, Cloud Run and Cloud SQL. It points to Zonal, which covers VMs and zonal persistent disks. Regional leads to asia-south1, which survives one zone failing. Zonal leads to asia-south1-a, shown in grey, which is lost if that zone fails.](../images/gcp-regions/1796026176544-930732539.png)

*The scope of a resource decides how much of an outage it can survive.*

| Resource | Scope | What that means in practice |
|---|---|---|
| VPC network | Global | One network can have subnets in Mumbai and Delhi |
| Subnet | Regional | Each subnet belongs to exactly one region |
| Cloud Run service | Regional | Google spreads instances across zones for you |
| Cloud SQL with high availability | Regional | Primary and standby sit in two different zones |
| Compute Engine VM | Zonal | Lives in one zone; you design redundancy yourself |
| Cloud Storage bucket | Region, dual region or multi region | Location is fixed when the bucket is created |
| Global external Application Load Balancer | Global | One anycast IP that routes users to healthy backends |

Notice the last column for buckets. You cannot change a bucket's location after creating it. The same is true for most regional resources: moving regions means creating new resources and migrating data, never editing a field.

---

## 4. Exploring Regions with gcloud

You can see regions and zones from Cloud Shell or any machine with the Google Cloud CLI installed. The outputs below are from a fresh project in late 2026; your quota numbers will differ.

#### List the regions near India

```bash
gcloud compute regions list --filter="name~^asia-south"
```

*`--filter` with `~` matches a regular expression on the region name.*

```plaintext
NAME         CPUS  DISKS_GB  ADDRESSES  RESERVED_ADDRESSES  STATUS  TURNDOWN_DATE
asia-south1  0/24  0/4096    0/8        0/8                 UP
asia-south2  0/24  0/4096    0/8        0/8                 UP
```

The CPUS, DISKS_GB and address columns show usage against your quota in that region. Quotas are per region, which is a common surprise: a project can have spare CPU quota in Iowa and none in Mumbai.

#### See the zones inside one region

```bash
gcloud compute zones list --filter="region:asia-south1"
```

```plaintext
NAME           REGION       STATUS  NEXT_MAINTENANCE  TURNDOWN_DATE
asia-south1-a  asia-south1  UP
asia-south1-b  asia-south1  UP
asia-south1-c  asia-south1  UP
```

#### Set a default region so commands stop guessing

```bash
gcloud config set compute/region asia-south1
gcloud config set run/region asia-south1
gcloud config list compute/
```

*Cloud Run reads its own `run/region` property, so set both.*

```plaintext
Updated property [compute/region].
Updated property [run/region].
[compute]
region = asia-south1

Your active configuration is: [default]
```

#### Create resources in a specific region

```bash
gcloud storage buckets create gs://kredit-kyc-docs-in --location=asia-south1 --uniform-bucket-level-access
gcloud storage buckets describe gs://kredit-kyc-docs-in --format="value(location)"
```

*Bucket names are globally unique, so pick your own name when you try this.*

```plaintext
Creating gs://kredit-kyc-docs-in/...
ASIA-SOUTH1
```

---

## 5. How to Choose a Region

Picking a region is a decision with four or five inputs, not a dropdown you click past. Work through them in order, because the earlier ones can rule out a region completely.

![Decision flow for choosing a region, in two rows. First row: where are users, measure latency first. Then any data law, such as RBI, DPDP or contracts, highlighted in yellow. Then services available, such as GPUs, AlloyDB or models. Second row: price and carbon, compare two candidates. Then the final outcome, a primary plus disaster recovery region such as asia-south1 and asia-south2.](../images/gcp-regions/1796026177223-883320935.png)

*Law and service availability can veto a region; latency and price decide between the rest.*

1. **Users:** find where most requests come from and measure latency from there. A Bengaluru user typically sees 20 to 30 ms to Mumbai and 200 ms or more to Iowa.
2. **Law and contracts:** RBI rules for payments and digital lending, the DPDP Act and customer contracts can require data to stay in India. This is a hard requirement, not a preference.
3. **Services:** not every product, machine type, GPU or AI model is offered in every region. Check before you commit.
4. **Price:** the same machine type can cost noticeably more in one region than another, and network egress pricing also differs.
5. **Carbon:** Google publishes a carbon free energy percentage per region and marks the cleaner ones as Low CO2 in the console.
6. **Disaster recovery:** choose a second region for backups and failover, ideally one that satisfies the same legal rules.

```bash
gcloud compute accelerator-types list --filter="zone ~ asia-south1" --format="value(name,zone.basename())" | sort
```

*A quick way to see which GPU types a region offers before planning an AI workload there.*

---

## 6. Data Residency with an Organization Policy

Moving data to Mumbai fixes today. An organization policy fixes tomorrow. The `gcp.resourceLocations` constraint makes Google Cloud refuse to create supported resources outside the locations you allow. Navya applied it to the production project:

```yaml
name: projects/kredit-prod/policies/gcp.resourceLocations
spec:
  rules:
    - values:
        allowedValues:
          - in:asia-south1-locations
          - in:asia-south2-locations

```

*policy.yaml: allow only the Mumbai and Delhi regions and their zones.*

```bash
gcloud org-policies set-policy policy.yaml
gcloud storage buckets create gs://kredit-test-us --location=us-central1
```

*Apply the policy, then test it by trying to create a bucket in Iowa. The second command prints this error:*

```plaintext
ERROR: (gcloud.storage.buckets.create) HTTPError 412: Request violates constraint 'constraints/gcp.resourceLocations'
```

The `in:` prefix means a value group, so `in:asia-south1-locations` covers the region and all its zones. The policy checks resources when they are created. It does not move or delete anything that already exists, and some global resources are not covered by it, so you still need the inventory check from section 4.

---

## 7. Navya's Migration, Replayed Properly

Here is how the six weeks actually went once Navya treated region as a design decision instead of a default.

- **Week 1:** listed every resource with `gcloud asset search-all-resources --scope=projects/kredit-prod` and noted each location.
- **Week 2:** created new resources in asia-south1: a Cloud SQL instance with high availability, a new bucket and an Artifact Registry repository in the same region.
- **Week 3:** copied 900 GB of KYC files with `gcloud storage rsync -r gs://kredit-kyc-docs gs://kredit-kyc-docs-in` and checked object counts on both sides.
- **Week 4:** created a cross region read replica of Cloud SQL in asia-south1 and promoted it during a 15 minute window at 1 AM.
- **Week 5:** pointed the load balancer at the new Cloud Run service, set up backups to asia-south2, and applied the location policy.
- **Week 6:** deleted the old US resources after a week of clean traffic.

The results were easy to show. Median API latency for Indian users dropped from about 260 ms to 35 ms, the loan screen loaded in under a second, and the compliance report listed every data store with a location of ASIA-SOUTH1 or ASIA-SOUTH2.

> 💡 **What changed**
> 
> The services were the same: Cloud Run, Cloud SQL and Cloud Storage. What changed was asking three questions before creating anything: where are the users, what does the law say, and what is the backup region.

---

## 8. Common Myths

**✅ Pros**

- Reality: a region holds several independent zones, so it can survive a single zone failure.
- Reality: the closest region is usually best for latency, but law, services and price can overrule it.
- Reality: changing region means creating new resources and migrating data.
- Reality: prices and product availability differ from region to region.

**❌ Cons**

- Myth: a region is just one big data centre.
- Myth: you should always pick the region nearest to your office.
- Myth: you can switch a bucket or database to another region later with one setting.
- Myth: every region has the same services at the same price.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Accepting the tutorial default region | Workloads end up in us-central1, far from Indian users | Set compute/region and run/region on day one |
| Splitting app and database across regions | Every query pays cross region latency and egress charges | Keep tightly coupled services in the same region |
| Assuming quotas are global | Deploys fail with quota errors in a new region | Check quotas per region before a launch |
| Ignoring data laws | Audit findings and a forced migration later | Apply the resourceLocations policy early |
| No second region for backups | A regional outage means no way to restore | Copy backups to a paired region like asia-south2 |

---

## 10. Interview Questions on This Topic

Regions come up in cloud and DevOps interviews as both a definition question and a design question.

| Question | What a strong answer includes |
|---|---|
| What is a region in Google Cloud? | An independent geographic area containing several zones, with examples like asia-south1 |
| Region vs zone? | A zone is one failure domain inside a region; regional resources span zones |
| How do you choose a region? | Users and latency, data laws, service availability, price, carbon, DR region |
| How do you enforce data residency? | The gcp.resourceLocations org policy plus an inventory of existing resources |
| Can you move a bucket to another region? | No, you create a new bucket and copy the data |

#### A weak answer and a strong one

> A region is a data centre where Google keeps its servers. You choose the one nearest to you.

> A region is an independent geographic area like asia-south1 in Mumbai, made of usually three zones that fail independently. I choose a region by user latency first, then any data law such as RBI rules for Indian financial data, then service availability and price, and I pick a second region for backups. At my last job we moved a lending app from us-central1 to asia-south1, cut latency from about 260 ms to 35 ms, and locked new resources to India with the resourceLocations policy.

The strong answer gets the structure right, lists real selection criteria in a sensible order and ends with a measured result.

---

## 11. Try This Today

This takes about 20 minutes and costs nothing. Cloud Shell is free, and listing regions does not create any billable resource.

- **Measure latency:** open gcping.com in your browser and note the five fastest regions from your city.
- **Explore:** in Cloud Shell run `gcloud compute regions list` and `gcloud compute zones list --filter="region:asia-south1"`.
- **Set defaults:** run `gcloud config set compute/region asia-south1` and confirm with `gcloud config list compute/`.
- **Check a service:** list GPU types in asia-south1 and in us-central1 and compare the two lists.
- **Write it down:** pick a primary and a backup region for an app you know, with one line of reasoning for each.

---

## 12. Key Takeaways

- A region is an independent geographic area made of several zones, not a single building.
- Resources are global, regional or zonal, and the scope decides what survives a failure.
- For most Indian users, asia-south1 in Mumbai is the default choice, with asia-south2 in Delhi as the backup.
- Choose by latency, data law, service availability, price and carbon, in that rough order.
- Locations are fixed at creation, so use the resourceLocations policy to stop mistakes before they happen.
- Next up is **Zones**, which looks inside a region at the independent failure domains and how to spread a workload across them.
