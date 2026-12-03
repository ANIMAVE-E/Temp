# Hot, Warm and Cold Standby

*Master High Level Design › High Availability and Disaster Recovery*

Source: https://algorithmxlr8.io/hld/hot-warm-cold-standby

A hospital management software company in Nellore runs clinics and pharmacies across Andhra Pradesh on its cloud platform. Doctors use it for prescriptions and receptionists use it for appointments and billing. Everything runs in one cloud region. Nightly backups are copied to a second region for safety.

One morning a major outage takes the whole region offline. The team starts rebuilding in the second region. They create servers and networks and load balancers by hand. They restore the database from last night's backup which takes hours on its own. Nine hours later the system is back. Clinics spent the whole day on paper and the morning's appointments made before the outage were lost because the newest backup was from midnight.

The backups had worked. But a pile of backups is the slowest possible kind of standby.

![Four standby levels from cold with backups only and recovery in hours through pilot light and warm to hot with a full size copy ready at once and recovery in seconds to minutes going from cheaper and slower to costlier and faster](../images/hot-warm-cold-standby/spectrum.png)

*Standby options range from cold to hot*

This topic explains **cold** and **pilot light** and **warm** and **hot** standby. You will learn what runs in each and what each costs and how fast each recovers. You will also learn how to keep standby data in sync and the many small things that break failovers and how to choose the right level for each system.

---

## 1. What Is a Standby?

A standby is a second environment that can take over when the primary one fails. It might be in another availability zone or another region or another cloud. The key question is how ready it is before disaster strikes.

More readiness means faster recovery and higher cost. Less readiness means lower cost and slower recovery. The levels form a spectrum and each system should sit at the point its business needs justify.

> 💡 **Think of a Spare Tyre**
> 
> A car owner can carry no spare and call a mechanic when a tyre bursts. That costs nothing until the day you wait three hours on a highway.
> 
> Most cars carry a spare that you fit yourself in twenty minutes. Racing teams keep a crew with fresh tyres ready in the pit and swap all four in seconds.
> 
> **Standby levels are those choices. The more ready the replacement the faster you move again and the more it costs to keep it waiting.**

---

## 2. The Four Levels

Cloud providers describe disaster recovery strategies in roughly these four levels. AWS calls them backup and restore then pilot light then warm standby then multi site active-active.

| Level | What Runs in the Standby | Typical Recovery Time | Typical Data Loss | Relative Cost |
|---|---|---|---|---|
| Cold | Nothing but backups and templates | Hours to a day | Since the last backup | Lowest |
| Pilot light | Live database replica and minimal core services | Tens of minutes | Seconds to minutes | Low |
| Warm | A scaled down but working copy of the whole system | Minutes | Seconds | Medium |
| Hot | Full capacity ready to take all traffic | Seconds to minutes | Near zero | High |

![A grid showing that cold has only backups while pilot light runs a live database replica with servers defined but off and warm runs a replica with 2 small app servers and hot runs a replica with 20 full size servers and warm caches](../images/hot-warm-cold-standby/what-runs.png)

*What actually runs in the standby region at each level*

Recovery time and data loss are measured as RTO and RPO. The **RTO and RPO** topic explains them in depth.

---

## 3. Cold Standby

A cold standby keeps only what is needed to rebuild.

- **Backups** copied regularly to another region.
- **Infrastructure templates** such as Terraform files that can recreate networks and servers.
- **Runbooks** describing every step to restore.

Recovery means creating everything and restoring data. Large databases take hours to restore. Data written after the last backup is lost unless transaction logs were shipped too. Cold standby suits internal tools and reports and anything that can be down for a day without serious harm.

---

## 4. Pilot Light

A pilot light keeps the hardest part to rebuild running all the time. That part is almost always the data.

- **A live database replica** in the standby region receives changes continuously.
- **App servers and load balancers** are defined in templates and images but stopped or set to zero.
- **On disaster** the replica is promoted and the servers are started and scaled up.

The name comes from gas heaters where a tiny flame stays lit so the full burner can ignite quickly. Recovery takes tens of minutes because servers still need to start and warm up. Data loss is small because the replica was only seconds behind.

---

## 5. Warm Standby

A warm standby runs a complete but smaller copy of the system.

- **Every component runs** at reduced size such as 2 app servers instead of 20.
- **It can serve real requests** so it is easy to test with a small share of traffic.
- **On disaster** it scales out to full size while already serving users at reduced capacity.

![When the primary region fails the team promotes the database replica and scales app servers from 2 to 20 and points DNS at the standby so clinics work again in about 20 minutes](../images/hot-warm-cold-standby/warm-switch.png)

*A warm standby takes over by promoting data and scaling out*

Warm standby is often the best balance for important customer systems. It costs a fraction of a full copy and recovers in minutes. Because it runs constantly problems with the standby are found before a disaster.

---

## 6. Hot Standby

A hot standby is a full size copy of production that is ready to take every request immediately.

- **Full capacity** is running all the time.
- **Data is in sync** through replication with very little lag.
- **Failover** is mostly a matter of moving traffic.

A hot standby that receives no traffic is active passive as the **Active-Active vs Active-Passive** topic describes. Since the cost is close to running two full systems many teams take the next step and let both serve traffic.

---

## 7. Keeping Standby Data in Sync

How data reaches the standby decides how much can be lost.

| Method | Data Loss | Cost to Performance | Typical Use |
|---|---|---|---|
| Periodic backups | Everything since the last backup | None during normal work | Cold standby |
| Log shipping | Up to the last shipped log such as 5 minutes | Small | Cold or pilot light |
| Asynchronous replication | Usually seconds of replication lag | Small | All the faster levels across regions |
| Synchronous replication | None for committed writes | Every write waits for the standby | Zones in one region or nearby data centres |

Synchronous replication across distant regions adds the network round trip to every write. That is why most cross region standbys use asynchronous replication and accept a few seconds of possible loss. Monitor replication lag closely because a standby that has fallen an hour behind silently turns a small RPO into a large one.

---

## 8. Everything Else That Must Be Ready

Failovers often fail because of something other than servers and data. Check every item on this list for the standby.

- **Container images and packages:** are they replicated to the standby region's registry?
- **Secrets and certificates:** do they exist and are they current in the standby?
- **Configuration:** does the standby point to the right databases and queues and not back at the dead region?
- **Third party allow lists:** do payment gateways and SMS providers and partner hospitals accept calls from the standby region's IP addresses?
- **Cloud quotas:** can the standby region actually start 20 large servers or will it hit an account limit?
- **DNS and certificates for domains:** can traffic be pointed at the standby quickly?
- **People and runbooks:** does the on call engineer know the steps and have access?

The Nellore team found later that their SMS provider only accepted messages from IP addresses in the primary region. Even a perfect failover would have left appointment reminders broken.

---

## 9. Zones or Regions or Clouds

Where the standby lives decides which disasters it covers.

| Standby Location | Protects Against | Cost and Complexity |
|---|---|---|
| Another availability zone | A data centre losing power or network | Low and synchronous replication is possible |
| Another region | A whole region going down | Medium with asynchronous replication |
| Another cloud provider | A provider wide failure or account problem | High because every service must work in two clouds |

Most systems run across zones in their primary region and keep a standby in a second region. A second cloud is rarely worth the effort except for the most critical systems.

### 9.1 Capacity During a Big Outage

When a whole region fails many companies fail over to the same nearby region at once. On demand servers there can run short. Teams that need guaranteed capacity buy capacity reservations in the standby region. They cost money while unused but make sure the servers exist when everyone is scrambling.

---

## 10. Automation

Manual recovery is slow and error prone under stress.

- **Infrastructure as code:** the standby is created from the same templates as production so the two never drift apart.
- **Scripted failover:** promoting the replica and scaling servers and switching DNS run as one tested script.
- **Health based triggers:** clear failures can start failover automatically. Ambiguous ones page a human.

Automation turns a nine hour scramble into a twenty minute procedure. It also makes drills cheap enough to run often.

---

## 11. Testing the Standby

An untested standby is the most expensive kind because you pay for it and it still fails.

- **Restore tests:** restore a cold backup into a fresh environment every month and time it.
- **Failover drills:** switch traffic to the warm or hot standby every quarter.
- **Partial drills:** send a small share of real traffic to the standby every day.
- **Record the results:** compare measured recovery time with the target and fix the slowest steps.

The **Chaos Engineering and Fault Injection** topic shows how to make these tests routine and safe.

### 11.1 Failing Back

After the primary region recovers the team must decide whether to move traffic back. Failing back is a second failover and deserves the same care. The old primary's database is out of date so it must first catch up from the standby which is now the source of truth. Then traffic moves back at a quiet hour with the same checks as any failover. Some teams simply swap roles and keep running in the former standby until the next planned move.

---

## 12. Choosing the Right Level

Different parts of one company deserve different levels. Group systems into tiers by business impact.

| Tier | Example in the Nellore Company | Standby Level |
|---|---|---|
| Tier 1 | Prescriptions and appointments and billing | Warm or hot |
| Tier 2 | Pharmacy inventory and lab reports | Pilot light |
| Tier 3 | Monthly analytics and admin dashboards | Cold |

Spending on hot standby for monthly reports wastes money. Relying on cold backups for prescriptions risks patient care. Tiering puts the budget where an outage hurts most.

---

## 13. A Worked Example

The Nellore company redesigns recovery for its tier 1 system. Production runs 20 app servers and a 2 TB database. Assume an app server costs about ₹12,000 a month and the database server about ₹80,000.

> 💡 **Dry Run**
> 
> - **Cold standby before:** extra cost was only backup storage. Recovery took 9 hours and lost up to a day of data.
> - **Hot standby option:** 20 more app servers and a second database cost about 20 × ₹12,000 + ₹80,000 = ₹3.2 lakh a month extra.
> - **Warm standby option:** 2 app servers and a database replica cost about 2 × ₹12,000 + ₹80,000 = ₹1.04 lakh a month extra.
> - **Warm recovery steps:** promote the replica in about 2 minutes then scale to 20 servers in about 8 minutes then switch DNS with a 60 second TTL and allow caches to warm. Total about 20 minutes.
> - **Data loss:** asynchronous replication lag averages under 5 seconds so at most a few seconds of appointments are at risk.
> - **Fixes found by the first drill:** the SMS provider allow list and a cloud quota limit on large servers in the standby region.
> - **Decision:** warm standby for tier 1 and pilot light for tier 2 and cold for tier 3.

| Option | Extra Monthly Cost | Recovery Time | Data Loss |
|---|---|---|---|
| Cold | Backup storage only | About 9 hours | Up to a day |
| Warm | About ₹1.04 lakh | About 20 minutes | A few seconds |
| Hot | About ₹3.2 lakh | A few minutes | A few seconds |

---

## 14. Common Mistakes

Standby plans fail for predictable reasons.

- **Backups mistaken for a recovery plan:** nobody measured how long a restore takes.
- **Never testing failover:** the standby fails on the day it is needed.
- **Standby drift:** production changed and the standby was not updated.
- **Forgotten dependencies:** credentials and partner IP rules and server limits missing in the standby region.
- **Ignoring replication lag:** the standby is far behind and data loss is larger than planned.
- **One level for everything:** overpaying for minor systems and underprotecting critical ones.

---

## 15. Questions Interviewers Ask

Standby levels come up whenever an interviewer asks how a system recovers from a region outage. These answers cover the usual follow ups.

- **What are cold and warm and hot standby?** Increasing levels of readiness from backups only to a small running copy to a full running copy.
- **What is a pilot light?** A standby where only the data layer runs continuously and servers start on demand.
- **How do you choose a level?** Match recovery time and data loss targets to business impact and budget.
- **How do you keep standby data current?** Asynchronous replication across regions and synchronous replication within a region.
- **What usually breaks failovers?** Missing secrets and allow lists and quotas and untested runbooks.
- **How do you know the standby works?** Regular drills that measure real recovery time.

> **Golden Rule**
> 
> Pick the cheapest standby that meets your recovery targets and then prove it works with regular drills. A standby nobody has tested is just an expensive hope.

---

## 16. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Cold | Backups only and recovery in hours |
| Pilot light | Live data replica and servers start on demand |
| Warm | Small running copy that scales out |
| Hot | Full running copy ready at once |
| Tradeoff | More readiness costs more and recovers faster |
| Sync | Async across regions and sync within a region |
| Lag | Monitor it because it sets real data loss |
| Checklist | Images and credentials and partner allow lists and limits |
| Automation | Templates and scripted failover |
| Tiers | Critical systems warm or hot and minor ones cold |
