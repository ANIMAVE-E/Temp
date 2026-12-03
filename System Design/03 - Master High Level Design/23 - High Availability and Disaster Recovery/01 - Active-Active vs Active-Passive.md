# Active-Active vs Active-Passive

*Master High Level Design › High Availability and Disaster Recovery*

Source: https://algorithmxlr8.io/hld/active-active-vs-active-passive

A stock broking app based in Navi Mumbai serves 3 million traders. Its servers and database run in a Mumbai cloud region. A full copy waits in a Hyderabad region in case Mumbai fails. The Hyderabad servers are switched on but receive no traffic.

One morning the Mumbai primary database fails at 9:20 AM five minutes after the market opens. The team gets paged and confirms the outage and decides to fail over. They promote the Hyderabad replica and change DNS. Many phones keep the old address for several more minutes. When traffic finally lands in Hyderabad its caches are empty and every request is slow. Trading is effectively down for 25 minutes during the busiest part of the day.

The backup region existed and worked. It was simply not ready to take over the moment it was needed.

![Traders reach a global DNS with health checks that sends all traffic to Mumbai with app servers and the primary database while Hyderabad holds idle app servers and a replica that receives traffic only after failover](../images/active-active-vs-active-passive/passive.png)

*Active-passive keeps a standby that waits for a failure*

This topic explains **active-passive** and **active-active** designs. You will learn how each handles failure and what each costs. You will also learn why data is the hardest part and how traffic is routed and how to test failover so it works on the day it matters.

---

## 1. What Are These Patterns?

Both patterns run the system in more than one place so a single failure does not take everything down. They differ in what the extra places do while nothing is wrong.

| Pattern | Normal Operation | When a Site Fails |
|---|---|---|
| Active-passive | One site serves all traffic and another waits as a standby | The standby is promoted and traffic moves to it |
| Active-active | Every site serves live traffic all the time | The remaining sites absorb the failed site's share |

A site can be a server or a data centre or a whole cloud region. The ideas are the same at every level. This topic uses regions because the tradeoffs are clearest there.

> 💡 **Think of a Hospital's Operation Theatres**
> 
> One hospital keeps a second operation theatre fully equipped but locked. If the main theatre's power fails the team moves the patient next door. Moving takes precious minutes and the spare room has to be prepared.
> 
> Another hospital uses both theatres every day for different surgeries. If one fails the other team already has everything running and simply takes more patients.
> 
> **The locked spare is active-passive. Two busy theatres sharing the work is active-active.**

---

## 2. Active-Passive in Detail

In active-passive the primary site does all the work. The standby receives a copy of the data and waits.

- **Data replication:** the primary database streams changes to a replica in the standby site.
- **Standby readiness:** the standby can range from fully running servers to nothing but backups. The **Hot Warm and Cold Standby** topic covers the levels.
- **Failover:** when the primary fails the replica is promoted to primary and traffic is pointed at the standby site.
- **Failback:** once the old primary is repaired traffic may move back or the roles may simply swap.

Active-passive is simpler because only one site writes data at a time. There are no write conflicts between sites. The cost is that standby capacity sits idle and failover takes time.

---

## 3. Active-Active in Detail

In this pattern all sites serve real users all the time.

![Traders reach a global load balancer that sends users homed in Mumbai to the Mumbai region and users homed in Hyderabad to the Hyderabad region while the regions replicate both ways](../images/active-active-vs-active-passive/active.png)

*Active-active shares live traffic across sites*

- **Traffic split:** a global traffic manager sends each user to a nearby or assigned site.
- **No idle capacity:** every site does useful work every day.
- **Fast recovery:** when one site fails the load balancer stops sending it traffic. Users move to healthy sites within seconds or minutes.
- **Always tested:** every site handles real traffic so a broken site is noticed immediately rather than during an emergency.

The price is complexity. Every site must be able to serve every request type and data must stay correct when several sites accept writes.

---

## 4. Side by Side

The two patterns trade simplicity against speed of recovery.

| Factor | Active-Passive | Active-Active |
|---|---|---|
| Normal use of the second site | Idle or nearly idle | Fully used |
| Failover time | Minutes to hours depending on readiness | Seconds to a few minutes |
| Data conflicts between sites | None because one site writes | Must be designed for |
| Complexity | Lower | Higher |
| Confidence in the backup | Low unless drills are frequent | High because it serves traffic daily |
| Latency for distant users | All users go to one site | Users can go to the nearest site |

### 4.1 Capacity Planning

Both patterns must survive losing a site. With two active sites each one must be able to carry all traffic alone. So in normal operation each runs at no more than about half its capacity. With three active sites each must carry half the total when one fails so each normally runs at about two thirds. Active-passive needs the standby sized for full traffic too but it does not need to run it all the time if a slower start is acceptable.

### 4.2 What It Costs

A cold standby with only backups adds little cost but recovers slowly. A warm standby with a running database replica and a few small servers might add 30 to 50% to the bill. A hot standby sized for full traffic roughly doubles compute. Two active regions at half load each also roughly double compute but every rupee does useful work and recovery is much faster. For many teams that makes active-active the better deal once they need a hot standby anyway.

### 4.3 Within One Region

Inside a single region active-active is the normal choice. A load balancer spreads traffic across servers in two or three availability zones and losing one zone just shifts load to the others. It is cheap because zones are close together and data can replicate synchronously. The **Multi-AZ Deployment** topic covers this level. The harder decisions come when the sites are whole regions hundreds of kilometres apart.

---

## 5. Data Is the Hard Part

Stateless app servers are easy to run in many places. Databases are not. The real choice is how writes work across sites.

| Approach | How Writes Work | Tradeoff |
|---|---|---|
| Single primary | All sites send writes to one primary database | Simple and consistent but distant sites pay cross region latency on writes |
| Partitioned by user | Each user is homed in one site that owns their writes | No conflicts and local speed but moving a user during failure needs care |
| Multi primary | Every site accepts writes and they sync to each other | Fast local writes but conflicts must be resolved |
| Distributed SQL | A consensus database spans sites | Strong consistency with higher write latency |

Many teams run the app tier active-active and the database single primary. Reads are served locally from replicas and writes travel to the primary. Others partition users so that a trader's orders always go to their home region. The **Multi-Region Databases** topic goes deeper.

Multi primary is hardest for money. Two sites accepting conflicting orders for the same account at the same moment cannot simply pick the newest. For balances and orders most teams keep one writer per account.

### 5.1 Sessions and Caches

Users must be able to move between sites without logging in again. Keep sessions in signed tokens or in a store that both sites can read. In active-active each site keeps its own warm cache for its own users. In active-passive the standby's caches are cold unless it serves some traffic or a warming job runs regularly. Cold caches added five minutes to the Navi Mumbai outage.

---

## 6. Routing Traffic

Moving users between sites depends on how traffic is routed.

- **DNS with health checks:** simple and widely used. Changes take effect only as cached answers expire so low TTLs such as 60 seconds help. Some clients ignore TTLs and keep old answers longer.
- **Global load balancers and anycast:** one address announced from many places. Traffic shifts within seconds when a site stops answering.
- **Client side failover:** mobile apps can know two endpoints and switch after repeated failures.

The **Global vs Regional Load Balancers** and **Anycast Routing** topics cover these. In the story DNS caching alone added about ten minutes to the outage.

---

## 7. Anatomy of a Failover

An active-passive failover has several steps and each one adds time.

![A 25 minute failover made of 2 minutes to detect and 5 to decide and 3 to promote the database and 10 for the DNS change to spread and 5 to warm caches](../images/active-active-vs-active-passive/failover-time.png)

*Where the minutes of a failover go*

| Step | What Slows It | How to Speed It Up |
|---|---|---|
| Detect | Alerts with long windows | Health checks every few seconds |
| Decide | Waiting for a human to confirm | Automatic failover for clear failures |
| Promote the database | Replica far behind | Monitor lag and keep it low |
| Move traffic | DNS caching | Low TTLs or a global load balancer |
| Warm up | Empty caches and cold servers | Keep the standby warm with some real traffic |

Automatic failover is faster but riskier. A false alarm can trigger an unnecessary failover. Many teams automate clear cases and require a human for ambiguous ones. The **Failover Strategies** topic goes deeper.

---

## 8. Split Brain

The most dangerous failure happens when both sites believe they are the primary. A network partition can cut the link between them while both keep serving users. Each accepts writes and the data diverges.

- **Use a quorum:** a third location acts as a witness and a site may only act as primary with a majority vote.
- **Fence the old primary:** make sure it cannot accept writes after a new primary is chosen.
- **Prefer one writer per record:** partitioned designs avoid split brain for most data.

The **Split-Brain Problem** topic covers these protections in detail.

---

## 9. Testing

A standby that has never taken traffic is a hope and not a plan.

- **Regular drills:** fail over to the standby on a schedule such as every quarter and run there for some time.
- **Game days:** deliberately break a site in a controlled way and watch how the system and the team respond.
- **Measure each drill:** record how long every step took and fix the slowest one.
- **Active-active as continuous testing:** each site proves itself daily by serving users.

The **Chaos Engineering and Fault Injection** topic shows how to make this routine.

---

## 10. Real Systems

Large consumer services lean toward active-active. Netflix described running its streaming service active-active across several AWS regions and shifting all traffic away from a region during incidents and drills. Banks and many enterprise systems still use active-passive for core ledgers because one writer keeps the data simple and regulators are familiar with it. Both are valid when the failover is rehearsed.

---

## 11. Choosing a Pattern

The choice follows from how much downtime and data loss the business can accept. These targets are called RTO and RPO as the **RTO and RPO** topic explains.

| Situation | Good Fit |
|---|---|
| Internal tools where an hour of downtime is acceptable | Active-passive with a warm or cold standby |
| Customer apps that need recovery in minutes | Active-passive with a hot standby and automated steps |
| Trading and payments that need recovery in seconds | Active-active with partitioned or single writer data |
| Global users who want low latency everywhere | Active-active across regions |

---

## 12. A Worked Example

The Navi Mumbai broker moves from active-passive to active-active across Mumbai and Hyderabad. Peak load is 40,000 requests per second at market open.

> 💡 **Dry Run**
> 
> - **Before:** Mumbai handled the whole 40,000 load alone. Hyderabad sat idle with a database replica. Failover took about 25 minutes.
> - **Partitioning:** each trader is homed in one region by a hash of their account ID. Orders and balances for that trader are written only in their home region.
> - **Normal load:** each region serves about 20,000 requests per second and is sized for 45,000 so either can carry everything.
> - **Replication:** each region streams its writes to the other so a full copy of every account exists in both.
> - **Region failure:** the global load balancer marks Mumbai unhealthy within about 30 seconds. Hyderabad takes all traders.
> - **Ownership move:** Mumbai's accounts are promoted in Hyderabad. A witness in a third location confirms Mumbai is truly down so both cannot write the same account.
> - **Result:** recovery takes about 2 minutes instead of 25. Only orders in flight during the last second may need a retry.

| Measure | Old Standby Design | New Two Region Design |
|---|---|---|
| Recovery time | About 25 minutes | About 2 minutes |
| Second region usage | Idle | Serves half the traffic |
| Capacity per region | Mumbai 45,000 and Hyderabad idle | 45,000 each at 20,000 normal load |
| Confidence in failover | Tested once a year | Proven every day |

---

## 13. Common Mistakes

High availability designs fail in familiar ways.

- **Untested standbys:** the backup fails at the moment it is needed.
- **Active-active without enough headroom:** each site runs at 80% and the survivor collapses when the other fails.
- **Multi primary for money without a conflict plan:** double spending and lost orders.
- **Long DNS TTLs:** traffic keeps going to the dead site.
- **No protection against split brain:** both sites write and data diverges.
- **Forgetting dependencies:** a standby region that relies on a service only running in the primary region.

---

## 14. Questions Interviewers Ask

These patterns come up whenever a design must survive a data centre or region failure. These answers cover the usual follow ups.

- **What is the difference between active-active and active-passive?** Active-active serves traffic from every site all the time. Active-passive keeps a standby that takes over after a failure.
- **Which recovers faster?** Active-active because healthy sites are already serving and only traffic needs to move.
- **Why not always choose active-active?** Data across sites is hard. Conflicting writes need partitioning or conflict resolution and it costs more to build.
- **How much capacity does each site need?** Enough to carry the load of the failed site so about half with two sites.
- **What is split brain?** Both sites act as primary during a partition. Prevent it with quorum witnesses and fencing.
- **How do you make failover fast?** Fast detection and automation and low DNS TTLs or global load balancers and a warm standby.

> **Golden Rule**
> 
> A backup site only helps if it can take over the moment it is needed. Either keep it busy with real traffic or rehearse failover often and measure every minute.

---

## 15. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Active-passive | One site serves and a standby waits |
| Active-active | All sites serve live traffic |
| Failover time | Minutes for passive and seconds for active |
| Capacity | Each site must survive the loss of another |
| Data | Single primary or partitioned or multi primary |
| Money | One writer per account |
| Routing | DNS with low TTLs or global load balancers |
| Failover steps | Detect then decide then promote then move then warm |
| Split brain | Prevent with quorum and fencing |
| Testing | Drills and game days and daily traffic |
