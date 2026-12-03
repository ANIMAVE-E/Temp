# Multi-Region Architecture

Difficulty: **Hard** · Plan: algorithmxlr8+ · By Himanshu Singour

> Deploy globally to reduce latency and survive regional failures with active-active setups.

Source: https://algorithmxlr8.io/system-design/interview-pattern/multi-region-architecture

## 1. What is Multi-Region Architecture?

**Multi-region architecture means running your application in more than one geographic region at the same time.** Each region is a full copy of your system: servers, databases, caches. Users are routed to the region nearest to them.

![Diagram showing a user in the US routed to a full US region copy with its own servers, database, and cache, and a user in the EU routed to an independent full EU region copy, illustrating that multi-region architecture runs complete, independent copies of the system in each region.](images/multi-region-architecture/1785233999631-284083956.png)

It solves exactly two problems, and it helps to keep them separate in your head:

- **Latency:** a user far from your only region waits 100 to 300 ms extra on every request, just for the data to travel.
- **Regional failure:** if your only region goes down, your entire product is offline for everyone.

> **One line definition:** deploy the whole system in multiple regions, route each user to the nearest one, and keep the data in sync between them.

---

## 2. The Two Problems It Solves

#### 2.1 Latency: distance is physics

Data in fibre travels at a fixed speed. Mumbai to New York is roughly **60 ms one way, 120 ms per round trip**, and no code optimisation can reduce it.

```text
Mumbai to New York round trip:        ~120 ms

One real page load:
DNS + TCP + TLS + request + 2 API calls = ~6 round trips
6 x 120 ms = ~720 ms of pure travel time
(before your server does ANY work)
```

#### 2.2 Regional failure: the blast radius

Cloud regions do fail, usually from bad configuration pushes or cascading software failures, not earthquakes. When your single region fails, **availability zones inside it do not save you**, because they share the region control plane.

- **Single region setup:** region down = product completely offline.
- **Multi-region setup:** region down = users rerouted to surviving regions, product stays up.

---

## 3. Region vs Availability Zone

These two terms get mixed up constantly. Keep them straight:

![Hierarchy diagram showing a global application split into two regions, US-East and EU-West, with each region containing multiple availability zones nested underneath it, illustrating that a region is a geographic location made up of several closer-together availability zones.](images/multi-region-architecture/1785234001973-358355202.png)

- **Availability Zone (AZ):** an isolated data centre inside a region, with its own power and networking. AZs sit a few kilometres apart with very fast links.
- **Region:** a separate geographic location, thousands of kilometres away, with its own set of AZs.

> **The rule of thumb**
> 
> Multi-AZ protects you from a building failure: fire, power cut, flooding. Only multi-region protects you from a whole region failure, and only multi-region reduces latency for faraway users.

---

## 4. Level 1: Single Region, Multi-AZ (the baseline)

Before going multi-region, every production system should already be multi-AZ. It is cheap and covers the most common failures.

- Application servers spread across 2 or 3 AZs behind a load balancer.
- Database primary in one AZ, a synchronous standby in another, with automatic failover.
- A zone failure costs some capacity, not the product.

**What it does not solve:** faraway users are still slow, and a region wide outage still takes you fully offline.

---

## 5. Level 2: Add a CDN for Static Content

The cheapest global win. Most of your bytes, images, JS, CSS, video, are identical for every user. A CDN caches them in hundreds of edge locations worldwide.

- **Fixed:** static content now loads from ~10 ms away instead of ~120 ms away.
- **Not fixed:** dynamic API calls (feed, checkout, search) still travel to your one region.

For content heavy apps, CDN alone makes the app feel much faster globally. For interactive apps, the API round trips still dominate, which pushes you to the next levels.

---

## 6. Level 3: Active-Passive (standby region)

Run everything in one active region. Keep a second passive region as a standby copy, receiving continuous database replication but serving no traffic.

![Sequence diagram of active-passive failover: the client sends traffic to the active region while the active region continuously replicates its database to the standby region; when the active region goes down, DNS health checks detect the failure, the standby database is promoted to primary, DNS is repointed, and the client resumes sending traffic to the former standby region.](images/multi-region-architecture/1785234003564-636246406.png)

#### 6.1 How failover works

1. Health checks detect the active region is down.
2. The standby database is promoted to primary.
3. DNS repoints your domain to the standby region.
4. The standby scales up and serves all traffic.

#### 6.2 The two numbers that define it

- **RTO (Recovery Time Objective):** how long until you are back up. Minutes if automated, hours if manual.
- **RPO (Recovery Point Objective):** how much recent data you lose. If replication lagged 30 seconds behind, the last 30 seconds of writes are gone.

> **The trap: standby rot**
> 
> A standby that is never tested silently drifts: wrong configs, too little capacity, broken scripts. Companies that are serious about this run real failover drills a few times a year. An untested failover plan is not a plan.

- **Pros:** survives regional failure, much simpler than active-active, no data conflicts.
- **Cons:** failover takes minutes and may lose data (RPO), latency for far users is NOT improved, and you pay for an idle region.

---

## 7. Level 4: Active-Active (the full pattern)

**All regions are live at the same time.** Each serves the users nearest to it. This is the pattern the question is really about.

![Diagram showing active-active architecture where users in the US, EU, and APAC are each routed to their own live, traffic-serving region, and all three regions continuously synchronize data with one another.](images/multi-region-architecture/1785234005169-68911780.png)

- **Latency solved:** every user talks to a region 10 to 20 ms away.
- **Failure solved:** if one region dies, its users reroute to the survivors in seconds. Slower for a while, but never down.
- **The cost:** data must now be kept correct across regions that are all accepting traffic. This is the hard part (sections 9 and 10).

---

## 8. Routing Users to the Nearest Region

With multiple live regions, something must decide which region each user talks to. Two mechanisms, usually combined:

![Decision flowchart showing a user request being routed by either GeoDNS, which resolves to the nearest healthy region, or Anycast, which lets network routing deliver the packet to the nearest region announcing the address, with a dead region excluded from routing by health checks.](images/multi-region-architecture/1785234007223-32644121.png)

- **GeoDNS:** the DNS server looks at where the query comes from and answers with the nearest region IP. Health checks remove dead regions from answers automatically.
- **Anycast:** every region announces the same IP address, and internet routing itself delivers each packet to the nearest one. Used by CDNs and DNS providers; you usually get it through them.

```yaml
# GeoDNS policy, conceptually
from Americas      -> answer 34.12.8.9   (Virginia)
from South Asia    -> answer 65.20.11.4  (Mumbai)
from Europe        -> answer 18.51.3.22  (Frankfurt)
health check fails -> remove that region from answers
```

---

## 9. Data Across Regions: Reads (the easy half)

Replicate every write out to all regions, and serve reads from the local replica. Cross region replication takes **50 to 200 ms**, so local reads are always slightly behind.

- **Fine with slight staleness:** profiles, feeds, product pages, view counts. This is 95 percent of traffic.
- **Not fine:** payments, inventory of the last item, seat booking. These need the strategies in the next section.

---

## 10. Data Across Regions: Writes (the hard half)

The whole difficulty of multi-region is one question: **which region is allowed to accept a write for a given piece of data?** There are exactly three answers.

![Decision flowchart showing the three strategies for choosing which region can accept a write: a single write region with read replicas elsewhere, sharded ownership where each region owns a slice of the data, or multi-master where any region can write and conflicting writes become possible.](images/multi-region-architecture/1785234008878-789399007.png)

#### 10.1 Strategy 1: single write region

- One region (say Virginia) accepts ALL writes. Everyone else has read replicas.
- **Pros:** zero conflicts, simplest model, fast local reads everywhere.
- **Cons:** far away users pay full latency on writes; if the write region dies, the world goes read only until failover.
- **Use when:** read heavy workloads. This is the right first version for most systems.

#### 10.2 Strategy 2: per-user home region

- Each user (or tenant) is assigned a home region: Indian users homed in Mumbai, American users in Virginia.
- **Pros:** local fast writes for almost everyone, still no conflicts (one home per record), satisfies data residency laws.
- **Cons:** reading another region user data crosses the ocean or hits a stale replica; migrating a user home is work.
- **Use when:** data is clearly owned per user or tenant: banking, messaging, SaaS workspaces.

#### 10.3 Strategy 3: multi-master (every region writes)

- All regions accept writes for the same data and replicate to each other (for example DynamoDB global tables).
- **Pros:** best write latency everywhere, smoothest failover.
- **Cons:** two regions can write the same record at the same moment, a conflict. You must decide who wins.
- **Use when:** you truly need global local writes AND your data can tolerate conflict resolution.

---

## 11. Conflict Resolution in Multi-Master

![Decision flowchart showing the three standard approaches to resolving conflicting writes in a multi-master setup: last-write-wins by timestamp (with a silent data loss risk), CRDTs that merge automatically, and application-level merge logic.](images/multi-region-architecture/1785234010473-543011819.png)

```text
14:00:00.000  Virginia: UPDATE user 42 SET name = "Alex M."
14:00:00.120  Mumbai:   UPDATE user 42 SET name = "Alexandra"
# Both succeeded locally. On sync: which one wins?
```

Three standard answers, from simplest to safest:

1. **Last Writer Wins (LWW):** keep the write with the later timestamp, silently drop the other. Simple, automatic, and it loses data quietly. OK for a display name, dangerous for money.
2. **Merge (CRDTs):** use data structures where concurrent updates combine instead of colliding: counters add up, cart items union together. Powers carts and collaborative editors.
3. **Keep both and resolve:** store both versions and let the app or user decide, like a sync service creating a conflicted copy.

> **The practical rule**
> 
> Teams that succeed with multi-master either make their data mergeable by design, or they keep critical data (money, inventory) OUT of multi-master, using strategy 1 or 2 for it. Mixing strategies per data type is normal and correct.

---

## 12. When a Region Dies in Active-Active

![Sequence diagram showing what happens when a region dies in an active-active setup: health checks detect the failure within seconds, GeoDNS and Anycast stop routing to the dead region, its users reroute to the nearest surviving region which absorbs the extra load at higher latency, and writes fail over according to the chosen data ownership strategy.](images/multi-region-architecture/1785234012022-304238206.png)

1. Health checks fail; GeoDNS and anycast stop routing to the dead region within seconds.
2. Its users land on the next nearest regions: higher latency, but everything works.
3. Writes homed in the dead region fail over per your data strategy; unreplicated last seconds are the RPO loss.
4. Survivors absorb the extra traffic.

#### 12.1 The capacity headroom rule

- With N active regions, run each below **(N-1)/N capacity** so survivors can absorb a dead region.
- 3 regions: stay under ~66 percent each. 2 regions: under 50 percent each.
- This spare capacity is the permanent insurance premium of multi-region.

---

## 13. What It Costs

- **Infrastructure multiplies:** full stacks in 2 or 3 regions, plus the headroom rule on top.
- **Cross region data transfer is billed** and replication never stops flowing.
- **Operational complexity:** deployments, schema migrations, and incidents now span regions.
- **People cost:** failover drills, region aware runbooks, more testing.

This is why the industry default is: **one region, multi-AZ, CDN in front, backups in a second region.** That survives everything except a full regional outage, at a fraction of the cost.

---

## 14. When Do You Actually Need It?

Go multi-region only when at least one of these is true:

1. **Global users + latency sensitive product:** consumer apps, real time collaboration, gaming.
2. **Downtime costs serious money or breaks an SLA:** a 4 hour regional outage is unacceptable.
3. **Data residency laws:** user data must stay in country, forcing per region homes.
4. **Very high availability targets:** beyond ~99.95 percent, one regional incident can blow the yearly budget.

> **The ladder:** multi-AZ, then CDN, then active-passive, then active-active with a single write home, then per-user homes, and multi-master last, only for mergeable data. Each rung costs more than the one below.

---

## 15. How to Answer This in an Interview

1. Name the two problems: latency for far users, and surviving a regional outage.
2. Start at the baseline: multi-AZ plus CDN covers most needs cheaply.
3. Escalate deliberately: active-passive for disaster recovery (quote RTO and RPO), active-active for global latency.
4. Attack data head on: reads replicate everywhere (slightly stale); for writes pick single home, per-user home, or multi-master, and say why.
5. Close with cost: capacity headroom, roughly doubled infrastructure, and only do it when requirements justify it.

## 16. Key Takeaways

- Multi-region = full copies of your system in multiple geographies, users routed to the nearest.
- It solves exactly two things: distance latency and regional blast radius.
- Multi-AZ is the baseline; it does NOT protect against region failure.
- Active-passive = standby + failover, judged by RTO and RPO.
- Active-active = all regions live; routing via GeoDNS and anycast.
- Reads are easy: replicate everywhere, accept slight staleness.
- Writes are the hard part: single write home, per-user home, or multi-master with conflicts.
- LWW loses data silently; CRDTs merge; critical data stays out of multi-master.
- Run each region below (N-1)/N capacity so survivors can absorb a failure.
- Most systems do not need this. Saying when NOT to use it is the senior answer.
