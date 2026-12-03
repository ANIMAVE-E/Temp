# RTO and RPO

*Master High Level Design › High Availability and Disaster Recovery*

Source: https://algorithmxlr8.io/hld/rto-and-rpo

A hotel booking platform in Panaji handles stays across Goa. In the last week of December it takes more bookings in a day than in a quiet month. That week its database server fails at 10:20 PM. The CEO joins the call and asks two questions. When will we be back? How many bookings have we lost?

Nobody can answer. Backups run every night at 2 AM so maybe a whole day of bookings is gone. Restoring has never been timed. The team guesses an hour and it takes three. Guests arrive at hotels with confirmation emails for bookings the system no longer has.

The company had backups. What it did not have was a clear target for how fast to recover and how much data it could afford to lose.

![A timeline from the last recoverable point at 10:00 to the disaster at 10:20 which is an RPO of 20 minutes of data lost and from the disaster to service restored at 11:05 which is an RTO of 45 minutes of downtime](../images/rto-and-rpo/timeline.png)

*RPO looks back to the last safe point and RTO looks forward to recovery*

This topic explains **RTO** and **RPO**. You will learn exactly what each measures and how to set them from business impact. You will also learn which techniques achieve which targets and what they cost and how to measure your real numbers instead of guessing.

---

## 1. What Are RTO and RPO?

Two numbers describe how a system recovers from a disaster.

- **Recovery Time Objective or RTO** is the longest acceptable time from a disaster until the service works again. It measures downtime.
- **Recovery Point Objective or RPO** is the largest acceptable amount of data loss measured in time. It is the gap between the last moment you can restore to and the moment of the disaster.

An RTO of 30 minutes means the service must be back within half an hour. An RPO of 5 minutes means at most the last five minutes of changes may be lost. An RPO of zero means no committed data may be lost at all.

> 💡 **Think of Writing an Exam Answer on a Laptop**
> 
> A student types an essay and the laptop crashes. Two things matter. How much writing is lost depends on when the file was last saved. How long until they can type again depends on how fast the laptop restarts or a spare one is found.
> 
> Saving every minute keeps the loss tiny. A spare laptop on the desk makes the restart quick. Both cost a little effort.
> 
> **RPO is how much writing you can afford to lose. RTO is how long you can afford to stop writing.**

---

## 2. Related Terms

A few other terms often appear alongside RTO and RPO.

| Term | Meaning |
|---|---|
| Maximum tolerable downtime | The point beyond which the business suffers serious harm. RTO must be shorter than this |
| Work recovery time | Time after systems return to check data and catch up on backlog |
| Mean time to recover | The average real recovery time measured across incidents |
| Mean time between failures | The average time a component runs before failing |

RTO and RPO are targets. Mean time to recover and actual data lost are what really happens. The gap between targets and reality is what drills reveal.

---

## 3. Setting the Targets

Targets come from the business and not from engineers alone. Ask what an hour of downtime and an hour of lost data would cost.

- **Revenue:** how much money stops while the service is down?
- **Customer harm:** stranded guests or failed payments or missed medical appointments.
- **Legal and regulatory duties:** some sectors must report outages or keep certain records without loss.
- **Reputation:** social media complaints and lost trust.
- **Manual workarounds:** can staff take bookings on paper for a while?

Different services get different targets. The Panaji platform decided that bookings and payments need an RTO of 30 minutes and an RPO under 10 seconds. Its review system can be down for a day and lose a few hours of reviews.

---

## 4. What Determines RPO

RPO depends on how often data is copied somewhere safe.

![Techniques ranked by RPO and cost from a daily backup with RPO up to 24 h through hourly snapshots and log shipping every 5 minutes and async replication with a few seconds to sync replication with RPO zero which costs the most](../images/rto-and-rpo/ladder.png)

*Lower RPO needs more frequent copies and costs more*

| Technique | Achievable RPO | Cost and Tradeoff |
|---|---|---|
| Daily backups | Up to 24 hours | Cheap and simple |
| Hourly snapshots | Up to 1 hour | Low cost |
| Log shipping or continuous archiving | Minutes or less | Moderate and enables point in time restore |
| Asynchronous replication | Seconds of replication lag | Moderate and adds a running replica |
| Synchronous replication | Zero for committed writes | Every write waits for the copy so latency rises |

Replication lag is your real RPO for asynchronous replicas. If the target is 10 seconds but lag climbs to 3 minutes during a busy hour the effective RPO is 3 minutes. Alert on lag well before it reaches the target.

---

## 5. What Determines RTO

RTO is the sum of every step from the failure to working service.

![A recovery budget of 3 minutes to detect and 5 to decide and 5 to promote the replica and 7 to move traffic and 10 to verify which adds up to restored in 30 minutes](../images/rto-and-rpo/budget.png)

*RTO is the sum of every recovery step*

| Step | What Speeds It Up |
|---|---|
| Detection | Fast health checks and good alerts |
| Decision | Clear rules and automation for common failures |
| Restore or promote | A running replica instead of restoring from backup |
| Moving traffic | Low DNS TTLs or a global load balancer |
| Warm up and verify | Warm standbys and scripted checks |

### 5.1 The Speed of Restores

Restoring from backup is often the slowest step. Data moves at a finite speed. Restoring 1 TB at 500 MB per second takes 1,000,000 ÷ 500 = 2,000 seconds or about 33 minutes before any log replay or index rebuild. A 5 TB database takes hours. If the RTO is 30 minutes a full restore from backup cannot meet it and a live replica is needed.

---

## 6. Beyond the Database

A service holds data in more places than its main database. Each one has its own RPO.

| Data Store | What Sets Its RPO | Example |
|---|---|---|
| Uploaded files | How quickly objects are copied to another region | S3 Replication Time Control promises 99.99% of new objects within 15 minutes |
| Message queues | Whether messages are replicated before being acknowledged | Messages accepted but not yet copied can vanish with a broker |
| Caches | Usually rebuilt from the database | Losing them costs speed and not data |
| Search indexes | Rebuilt from the source of truth | Rebuild time adds to RTO |

The service level RPO is the worst of these for any data that cannot be rebuilt. A booking database with an RPO of 10 seconds does not help if the uploaded ID documents can lag by an hour.

### 6.1 Dependencies Set a Floor

A service can never recover faster than the things it depends on. If the login provider takes an hour to recover the booking app is effectively down for an hour no matter how fast its own failover is. List every critical dependency including payment gateways and identity providers and DNS providers. Check their published recovery targets and plan fallbacks for those that are too slow.

---

## 7. The Cost Curve

Lower targets cost more and the cost rises steeply near zero.

| Target | Typical Approach | Relative Cost |
|---|---|---|
| RTO of days and RPO of a day | Backups and rebuild by hand | Lowest |
| RTO of hours and RPO of an hour | Snapshots and infrastructure templates | Low |
| RTO of minutes and RPO of seconds | Warm or hot standby with async replication | Medium to high |
| RTO of seconds and RPO of zero | Active sites with synchronous or consensus replication | Highest |

Pushing every system to the top row wastes money. The right target is the one where the cost of better protection starts to exceed the cost of the outage it prevents.

---

## 8. Different Disasters Different Numbers

RTO and RPO are not single numbers for a system. They differ by scenario.

| Scenario | RPO | RTO |
|---|---|---|
| Primary database server dies | Seconds with a replica | Minutes with automatic promotion |
| Whole region goes down | Seconds to minutes with cross region replication | Tens of minutes with a warm standby |
| Bad script deletes data | Back to just before the script ran | Depends on point in time restore speed |
| Bug silently corrupts data for a day | Back to before the bug began | Hours plus fixing the good writes made since |

Corruption is tricky. Replicas copy bad data instantly so they do not help. The real RPO depends on how quickly the problem is noticed. Restoring to before the bug also removes good writes made since then. Teams often restore to a separate place and copy back only the damaged records as the **Disaster Recovery** topic explains.

---

## 9. Measuring Real Numbers

Targets mean nothing until they are measured.

- **Drills:** run failovers and restores and time every step.
- **Replication lag:** graph it and alert when it nears the RPO target.
- **Backup freshness:** alert if the newest successful backup or archived log is older than expected.
- **Restore tests:** restore real backups monthly and record how long they took.
- **Incident reviews:** after real outages compare actual recovery time and data loss with the targets.

The Panaji team's first drill took 2 hours 40 minutes against a 30 minute RTO target. Each step was timed. The longest was restoring from backup. Adding a live replica cut that step from 2 hours to 5 minutes.

### 9.1 After Systems Return

Recovery does not end when the service answers again. Work recovery time covers what comes after. Payments queued during the outage must be processed. Bookings that may have been lost must be checked against payment records. Customers must be told what happened. Plan this time into the target. A system that is technically up but still clearing a two hour backlog is not fully recovered from the customer's point of view.

---

## 10. Writing Them Down

Record targets where everyone can see them.

| Service | Tier | RTO | RPO | Approach | Last Drill Result |
|---|---|---|---|---|---|
| Bookings and payments | 1 | 30 min | 10 s | Warm standby with async replica | 22 min and 3 s |
| Hotel partner portal | 2 | 4 h | 15 min | Pilot light and log shipping | 3 h 10 min and 6 min |
| Reviews | 3 | 24 h | 4 h | Snapshots | Not yet tested |

Promises to customers in a service level agreement should never be tighter than what drills prove. The **SLOs and SLIs and SLAs** topic covers how such promises are written.

---

## 11. A Worked Example

The Panaji platform takes about 120 bookings per minute at peak with an average value of ₹9,000.

> 💡 **Dry Run**
> 
> - **Old RPO from nightly backups:** a failure at 10:20 PM loses everything since 2 AM which is up to 20 hours. At peak rates that could be tens of thousands of bookings.
> - **RPO of 5 minutes with log shipping:** up to 120 × 5 = 600 bookings lost which is about ₹54 lakh of bookings to chase.
> - **RPO of 10 seconds with async replication:** up to about 20 bookings lost. Support can call those guests from payment records.
> - **Old RTO with backup restore:** about 3 hours. At 120 bookings a minute that is about 21,600 bookings that could not be made.
> - **New RTO with a warm standby:** about 22 minutes measured in a drill. That is about 2,640 missed bookings and many customers retry later.
> - **Cost:** the replica and warm standby add about ₹1.2 lakh a month. One prevented peak outage pays for years of it.

| Setup | RPO | RTO | Bookings at Risk at Peak |
|---|---|---|---|
| Nightly backups | Up to 20 hours | About 3 hours | Tens of thousands |
| Log shipping | 5 minutes | About 1 hour | About 600 lost plus about 7,200 not made |
| Async replica and warm standby | About 10 seconds | About 22 minutes | About 20 lost plus about 2,640 not made |

---

## 12. Common Mistakes

Teams get these numbers wrong in predictable ways.

- **No targets at all:** nobody can answer how long or how much during an outage.
- **Targets set by engineers alone:** they do not reflect what the business can tolerate.
- **One number for every scenario:** corruption and region loss behave very differently.
- **Ignoring replication lag:** the real RPO quietly grows past the target.
- **Assuming restore speed:** large restores take hours that nobody measured.
- **Promising customers more than drills prove:** the SLA is broken on the first real disaster.

---

## 13. Questions Interviewers Ask

RTO and RPO appear in every disaster recovery discussion. These answers cover the usual follow ups.

- **What is RTO?** The maximum acceptable time to restore service after a disaster.
- **What is RPO?** The maximum acceptable data loss measured as time before the disaster.
- **How do you achieve an RPO of zero?** Synchronous replication so every committed write exists in more than one place.
- **How do you lower RTO?** Live replicas and automation and fast traffic switching instead of restores from backup.
- **Who sets the targets?** The business through an impact analysis with engineering explaining costs.
- **How do you know you meet them?** Drills and restore tests and monitoring of replication lag and backup freshness.

> **Golden Rule**
> 
> Agree on how long you can be down and how much you can lose before the disaster happens. Then choose techniques that meet those numbers and prove them with drills.

---

## 14. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| RTO | Maximum acceptable downtime |
| RPO | Maximum acceptable data loss in time |
| RPO drivers | Backup frequency and replication mode and lag |
| RTO drivers | Detect and decide and restore and redirect and verify |
| RPO zero | Synchronous replication |
| Restore speed | 1 TB at 500 MB per second takes about 33 minutes |
| Cost | Rises steeply as targets approach zero |
| Scenarios | Different numbers for crashes and regions and corruption |
| Measure | Drills and lag alerts and restore tests |
| SLA | Never promise more than drills prove |
| Dependencies | A service recovers no faster than what it needs |
