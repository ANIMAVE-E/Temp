# GCP Global Infrastructure

*Google Cloud › GCP Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-gcp-global-infrastructure

Vanya was the only SRE at a Telugu film streaming startup in Hyderabad with about 6 lakh paying subscribers. Around 18% of them lived abroad, mostly in Dallas, New Jersey, London and Dubai. The whole platform ran on four VMs in a single zone, `asia-south1-a`, behind a regional load balancer. For viewers in India it worked well. For a viewer in Dallas, every request crossed the public internet to Mumbai and back, about 280 ms each way, and a film took nearly six seconds to start playing.

Then on the Friday night of a big release, the one zone the team depended on had a problem with the disks their VMs used. For 52 minutes, about 40,000 people stared at a spinning wheel, and the support inbox filled with refund requests. The founder asked Vanya a fair question: "Google runs data centres all over the world. Why are we not using any of that?" The honest answer was that the team had never learned how Google's global infrastructure is shaped. Once Vanya did, both problems had clear fixes.

![Map of this topic. At the top is GCP Global Infrastructure. Below it are six parts: the building blocks, regions, zones and edge. The footprint and the two India regions. Network tiers, Premium versus Standard. How a request travels, through the edge, the backbone and a region. Hands on with gcloud, regions, zones and tiers. And interview questions, what they really ask.](../images/gcp-gcp-global-infrastructure/1796034373450-123861831.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Google's Global Infrastructure Is

> 💡 **In one line**
> 
> Google Cloud's global infrastructure is a worldwide set of regions, each split into isolated zones, connected by Google's own private fibre backbone and fronted by edge locations close to users, so you can place workloads near your users and survive failures.

Think of it in four layers. **Data centres** hold the servers. They are grouped into **zones**, which are independent failure domains. A group of zones in one geographic area forms a **region**. Everything is tied together by a **private network** that Google owns and runs, with **edge locations** in many cities where user traffic first enters that network.

You never pick a data centre building. You pick a region and, for some resources, a zone. The rest is Google's job, which matches what you learned in the shared responsibility model.

---

## 2. The Building Blocks

| Block | What it is | Example | Why you care |
|---|---|---|---|
| Region | A geographic area with several zones | asia-south1 (Mumbai) | Latency to users, data residency, price |
| Zone | An isolated deployment area inside a region | asia-south1-b | One zone can fail; spread across zones |
| Edge location | A Google network point of presence in a city | Points of presence in many countries | User traffic joins Google's network early |
| Cloud CDN cache | Content cached at the edge | Video segments, images | Repeat content never travels to the region |
| Private backbone | Google owned fibre, including subsea cables | Mumbai to Iowa link | Faster, steadier than the public internet |

![Structure of Google's infrastructure. At the top, in black, the private global backbone of fibre and subsea cables. It connects region asia-south1 in Mumbai, highlighted in yellow, region us-central1 in Iowa, and edge locations where users enter. Mumbai contains zones a, b and c, with separate power and cooling, highlighted in yellow. Iowa contains zones a, b, c and f, separate failure domains. Edge locations host Cloud CDN caches that keep content near users.](../images/gcp-gcp-global-infrastructure/1796034374628-435007037.png)

*Regions hold zones. The backbone links regions and edge locations into one network.*

Zone names are the region name plus a letter. The letters are not always a, b, c in order: `us-central1` has zones `a`, `b`, `c` and `f`. Always list zones instead of guessing them in scripts.

---

## 3. The Footprint, and India

Google Cloud runs more than 40 regions with well over 120 zones, and its network has more than 200 edge locations across many countries. These numbers grow every year, so check the official Google Cloud locations page before quoting them in a design document.

- **asia-south1, Mumbai:** three zones, the most common choice for Indian workloads.
- **asia-south2, Delhi:** three zones, often used as the second Indian region for disaster recovery while keeping data in India.
- **Not every service is everywhere:** newer services and some GPU or machine types reach a few regions first, so confirm availability before you commit.

> **Note**
> 
> Most regions have three zones, and a few have more. Designing for three zones is the safe default, because that is what almost every region offers.

---

## 4. How a Request Travels

Here is the path a Dallas viewer's request takes once Vanya's platform uses the global network properly.

![Request path in two rows. First row: a viewer in Dallas opens the app. The request reaches the nearest edge, where the anycast IP answers, highlighted in yellow. A CDN cache hit is served at the edge. Second row: on a cache miss, the request travels over the Google backbone, highlighted in yellow, to asia-south1 in black, where a healthy zone serves it.](../images/gcp-gcp-global-infrastructure/1796034375985-820454554.png)

*The viewer reaches Google in their own city. Only cache misses travel to Mumbai, and they ride Google's backbone, not the public internet.*

Two features make this work. A **global external Application Load Balancer** gives you one anycast IP address that is announced from Google's edge locations worldwide, so users connect to the nearest one. **Premium Tier** networking keeps traffic on Google's backbone from that edge all the way to your region.

#### Premium Tier versus Standard Tier

|  | Premium Tier (default) | Standard Tier |
|---|---|---|
| Where traffic enters Google | The edge location nearest the user | Near the region hosting your resource |
| Path over long distances | Google's private backbone | Mostly the public internet |
| Global load balancing | Supported, one anycast IP | Not supported, regional only |
| Cost | Higher egress price | Lower egress price |
| Good fit | Users spread across countries | Users close to one region, cost sensitive |

---

## 5. Hands On: Exploring the Infrastructure With gcloud

Run these in Cloud Shell. The outputs below are from a project with default quotas; your quota numbers will differ.

#### Which regions can I use?

```bash
gcloud compute regions list --filter="name~^asia-south"
```

*Lists regions whose name starts with asia-south, with your quota usage in each.*

```plaintext
NAME         CPUS  DISKS_GB  ADDRESSES  RESERVED_ADDRESSES  STATUS  TURNDOWN_DATE
asia-south1  4/24  80/4096   1/8        0/8                 UP
asia-south2  0/24  0/4096    0/8        0/8                 UP
```

#### Which zones are in Mumbai?

```bash
gcloud compute zones list --filter="region:asia-south1"
```

```plaintext
NAME           REGION       STATUS  NEXT_MAINTENANCE  TURNDOWN_DATE
asia-south1-a  asia-south1  UP
asia-south1-b  asia-south1  UP
asia-south1-c  asia-south1  UP
```

#### Compare candidate regions in a script

```bash
#!/usr/bin/env bash
set -euo pipefail

for region in asia-south1 asia-south2 us-central1 europe-west2; do
  count=$(gcloud compute zones list --filter="region:${region}" --format="value(name)" | wc -l)
  echo "${region}: ${count// /} zones"
done
```

*zone-count.sh prints how many zones each candidate region offers.*

```plaintext
asia-south1: 3 zones
asia-south2: 3 zones
us-central1: 4 zones
europe-west2: 3 zones
```

#### Is the machine type I need offered in this zone?

```bash
gcloud compute machine-types list --zones=asia-south1-a --filter="name=e2-standard-4"
```

```plaintext
NAME           ZONE           CPUS  MEMORY_GB  DEPRECATED
e2-standard-4  asia-south1-a  4     16.00
```

#### Spread across zones and go global

```bash
gcloud compute instance-groups managed create vod-web \
  --region=asia-south1 \
  --zones=asia-south1-a,asia-south1-b,asia-south1-c \
  --template=vod-web-tpl --size=3

gcloud compute addresses create vod-ip --global --ip-version=IPV4

gcloud compute backend-services update vod-backend --global --enable-cdn
```

*A regional managed instance group across three zones, a global anycast IP for the load balancer, and Cloud CDN on the backend service.*

---

## 6. Vanya's Platform, Rebuilt Properly

1. **Measure first:** latency from Dallas, London and Dubai to `asia-south1` was recorded so the fix could be proven.
2. **Spread across zones:** the four single zone VMs became a regional managed instance group across `asia-south1-a`, `-b` and `-c`.
3. **One global front door:** a global external Application Load Balancer with a reserved anycast IP replaced the regional one.
4. **Cache at the edge:** Cloud CDN was enabled for video segments and posters, which hardly ever change.
5. **Keep Premium Tier:** traffic from abroad now joins Google's backbone in the viewer's own region of the world.
6. **Plan the next step:** a copy of the catalogue database in `asia-south2` for regional disaster recovery.

Six weeks later, start time for Dallas viewers dropped from about six seconds to under two, and more than 85% of video bytes were served from CDN caches. A month after that, one zone had trouble again. The load balancer simply stopped sending traffic to the unhealthy instances, the group recreated them in the other zones, and viewers noticed nothing.

> 💡 **What changed**
> 
> Vanya did not buy more servers. The team used the shape Google had already built: zones for failure, edge locations and CDN for distance, and the backbone for everything in between.

---

## 7. Common Myths

**✅ Pros**

- Reality: zones are separate failure domains, so spreading across them protects you from a single zone failure.
- Reality: with Premium Tier and a global load balancer, users connect at a nearby edge location.
- Reality: services and machine types vary by region, so check availability first.
- Reality: many apps are well served by one region with three zones and a CDN.

**❌ Cons**

- Myth: one zone is enough because Google data centres never fail.
- Myth: a region far away always means slow connections for every user.
- Myth: every Google Cloud service runs in every region.
- Myth: a global app must run in many regions from day one.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running production in one zone | One zonal problem takes the whole app down | Use regional managed instance groups or regional services |
| Accepting the tutorial default region | Data lands far from users, sometimes in another country | Choose the region on purpose and set it in gcloud config |
| Hardcoding zone letters like -a, -b, -c | Scripts break in regions with other letters | List zones with gcloud before using them |
| Switching to Standard Tier only to save money | Global load balancing stops working and latency rises | Compare egress savings against user experience first |
| No CDN for static or video content | Every request travels to the region | Enable Cloud CDN on the backend service |

---

## 9. Interview Questions on This Topic

Expect these in cloud and SRE interviews, often as the opening for a design question.

| Question | What a strong answer includes |
|---|---|
| What is the difference between a region and a zone? | Region is a geographic area; zones are isolated failure domains inside it |
| How do you make an app survive a zone failure? | Regional MIG or regional services across at least three zones, health checks |
| What does Premium Tier give you? | Entry at the nearest edge, Google backbone, global load balancing |
| How does a user in the US get fast responses from Mumbai? | Anycast IP at the edge, Cloud CDN caching, backbone for misses |
| Which India regions exist? | asia-south1 Mumbai and asia-south2 Delhi, each with three zones |

#### A weak answer and a strong one

> Google has data centres all over the world, so the app is automatically fast and highly available everywhere.

> Google Cloud is split into regions, each with isolated zones, linked by a private backbone and fronted by edge locations. Availability comes from spreading across zones, for example a regional managed instance group in asia-south1. Global speed comes from a global load balancer with an anycast IP on Premium Tier plus Cloud CDN. At my last job that cut video start time for US viewers from six seconds to under two.

The strong answer separates the two goals, availability and latency, and names the exact feature that delivers each one.

---

## 10. Try This Today

Everything here is read only and free. Open Cloud Shell in any Google Cloud project.

- **List the regions:** run `gcloud compute regions list` and count how many there are today.
- **Find the India zones:** run `gcloud compute zones list --filter="region:asia-south2"`.
- **Run the zone count script:** save `zone-count.sh`, add two regions you care about, and run it.
- **Check latency:** open `gcping.com` in your browser and note your three fastest regions.
- **Set a default:** run `gcloud config set compute/region asia-south1` so you never fall back to a far away default.

---

## 11. Key Takeaways

- Google Cloud is built from regions, zones, edge locations and a private global backbone.
- Zones are separate failure domains; spread production across at least three of them.
- India has two regions, asia-south1 in Mumbai and asia-south2 in Delhi.
- Premium Tier, a global anycast IP and Cloud CDN bring far away users close to your app.
- Not every service or machine type is in every region, so check with gcloud before you design.
- Next up is **Regions**, which goes deeper into how to choose a region, resource scope and keeping data inside India.
