# Disaster Recovery

*Master High Level Design › High Availability and Disaster Recovery*

Source: https://algorithmxlr8.io/hld/disaster-recovery

A lending company in Thane runs a loan app used by 800,000 borrowers. Its database has a hot standby in a second region and two read replicas. The team believes it is well protected against disasters.

One Tuesday at 10:42 AM an engineer runs a cleanup script meant for the test database against production by mistake. It deletes most of the loans table. Within a second every replica and the hot standby copy the same deletion. All the copies the team relied on are now empty. Recovery from the nightly backup and the archived logs takes six hours. For that time borrowers cannot see their loans and repayments pile up unprocessed.

The standby protected against a region going dark. It did nothing against a mistake that every copy faithfully repeated.

![A bad script deletes loans at 10:42 and replicas copy the delete within a second so every replica is empty while a nightly backup plus a continuous log archive can be restored to 10:41 so the loans table is back](../images/disaster-recovery/replicas-copy.png)

*Replicas copy mistakes but backups can go back in time*

This topic explains **disaster recovery**. You will learn the kinds of disasters and why replication alone does not cover them. You will also learn how to analyse business impact and write a recovery plan and decide the order of recovery and test it all so it works on the worst day.

---

## 1. What Is Disaster Recovery?

Disaster recovery or DR is the set of plans and tools and practices that bring a system and its data back after a major disruption. A disaster is anything that normal day to day redundancy cannot absorb. It might be a whole region failing or a ransomware attack or a bad script deleting data.

DR sits inside a broader idea called **business continuity**. Business continuity asks how the company keeps working at all including people and offices and suppliers. DR focuses on the technology part.

> 💡 **Think of a Fire Drill and a Fire Plan**
> 
> A school does not just install fire extinguishers. It writes a plan that says who leads each class out and where everyone gathers and who calls the fire brigade and the parents. It practises the drill every term.
> 
> On the day of a real fire nobody has to invent anything. Everyone already knows their part.
> 
> **Disaster recovery is that fire plan for your systems. The tools matter but the rehearsed plan is what saves the day.**

---

## 2. High Availability Versus Disaster Recovery

These ideas overlap but answer different questions.

| Question | High Availability | Disaster Recovery |
|---|---|---|
| What does it handle? | Everyday failures such as one server or one zone | Rare large failures and data loss |
| How fast? | Automatic within seconds | Minutes to hours with planned steps |
| Main tools | Redundancy and load balancing and failover | Backups and recovery sites and runbooks |
| Covers human error and corruption? | Usually not because copies follow the primary | Yes through backups and point in time restore |

A system needs both. High availability keeps small failures invisible. DR makes big failures survivable.

---

## 3. Kinds of Disasters

Different disasters need different defences. A plan that covers only one kind leaves the others open.

| Disaster | Example | Main Defence |
|---|---|---|
| Infrastructure failure | A cloud region goes down | A standby or active site in another region |
| Human error | A script deletes production data | Backups you can restore to any moment |
| Software bug | A release corrupts records for hours before anyone notices | Restorable history and data validation |
| Security attack | Ransomware encrypts servers and deletes backups | Immutable and isolated backups |
| Account or provider problem | The cloud account is suspended or compromised | Backups in a separate account or provider |
| Physical event | Flood or fire at an office or data centre | Geographic separation |

---

## 4. Why Replication Is Not Enough

Replication copies every change to another place. That includes bad changes. A delete or a corrupting bug or ransomware encryption spreads to every replica within seconds.

- **Replicas protect against hardware loss:** if the primary machine dies a copy survives.
- **Backups protect against bad changes:** they let you go back to a moment before the mistake.
- **Point in time recovery** combines a full backup with archived transaction logs so you can restore to any second such as 10:41:30.
- **Immutable copies** protect backups themselves from deletion by attackers as the **Immutable Storage** topic explains.

The **Backup and Point-in-Time Recovery** topic covers how this works in detail. The lesson here is simple. A DR plan must include copies that do not follow the primary instantly.

### 4.1 Delayed Replicas

A delayed replica deliberately applies changes an hour or so late. PostgreSQL supports this with a minimum apply delay setting and MySQL with a replication delay. When someone deletes a table by mistake the delayed replica still has it. The team pauses replication and copies the rows back within minutes. It is a cheap extra layer on top of real backups and not a replacement for them.

### 4.2 Catching Corruption Early

A bug that quietly corrupts data is the hardest disaster because nobody notices for hours or days. By then backups may contain the bad data too. Regular checks shorten that window. Compare row counts and totals between related tables. Reconcile the loan ledger against the bank's statements every few hours. Alert when a nightly job changes far more rows than usual.

---

## 5. Business Impact Analysis

Not every system needs the same protection. A business impact analysis asks for each service what happens if it is down or loses data.

1. List every service and the business processes that depend on it.
2. Estimate the cost of each hour of downtime in money and customer harm and regulatory risk.
3. Estimate the cost of losing the last few minutes or hours of data.
4. Set a recovery time objective and a recovery point objective for each service.
5. Group services into tiers that share a recovery approach.

| Service at the Thane Lender | Impact of Downtime | Recovery Time Target | Data Loss Target |
|---|---|---|---|
| Repayments and loan ledger | Missed payments and regulatory issues | 1 hour | Under 1 minute |
| Loan applications | Lost new business | 4 hours | 15 minutes |
| Marketing site | Fewer sign ups | 24 hours | 1 day |
| Monthly analytics | Delayed reports | 3 days | 1 day |

The targets are called RTO and RPO as the **RTO and RPO** topic explains. They drive every later choice from standby level to backup frequency.

---

## 6. The Disaster Recovery Plan

A DR plan is a written document that people follow under pressure. It should be short and specific and easy to find even if your own systems are down.

- **Scope:** which services and which disasters the plan covers.
- **Roles:** an incident commander who makes decisions and a communications lead and technical leads for each area.
- **Contacts:** phone numbers for people and cloud support and key vendors kept outside your own systems.
- **When to declare:** clear criteria for switching from normal incident handling to DR.
- **Runbooks:** step by step recovery procedures for each scenario.
- **Recovery order:** which systems come back first.
- **Communication templates:** messages for customers and staff and regulators.

![A major incident leads to the question whether normal on call can restore service within the RTO and if yes the normal incident process runs while if no a disaster is declared and the disaster recovery runbook runs](../images/disaster-recovery/declare.png)

*Deciding when to declare a disaster*

Declaring early matters. Teams often spend an hour trying to fix the primary before admitting that recovery is needed. A clear rule such as declare if the ledger is down for 20 minutes with no fix in sight removes that hesitation.

---

## 7. Recovery Order

Systems depend on each other. Restoring them in the wrong order wastes time because a service cannot start without what it depends on.

![Recovery order goes from access to network and DNS to secrets and config to data stores to core services and finally everything else](../images/disaster-recovery/order.png)

*Restore the foundations before the services that need them*

A dependency map makes the order clear. Draw which services call which and which stores each needs. The items at the bottom of every chain such as identity and DNS and secrets come first. Customer facing features come after the data and core services they rely on. Internal tools and reports wait until the end.

---

## 8. Choosing Recovery Strategies

Each tier gets a strategy that meets its targets at a sensible cost.

| Tier Target | Typical Strategy |
|---|---|
| Recovery in seconds to minutes | Active-active or a hot standby in another region |
| Recovery within an hour | Warm standby with automated failover steps |
| Recovery within a day | Pilot light or restore from backups into a prepared environment |
| Recovery within days | Backups and infrastructure templates only |

Every tier also needs point in time backups for human error and corruption no matter how fast its failover is. The **Hot Warm and Cold Standby** and **Active-Active vs Active-Passive** topics cover the site strategies.

### 8.1 Partial Recovery

Restoring a whole database to an earlier moment also throws away every good write made after it. When only one table or a few customers are affected a partial recovery is better. Restore the backup into a separate database. Copy only the damaged rows back into production. Then check whether any later writes touched those rows and reconcile them by hand or by script. It is slower to plan but loses far less.

---

## 9. DR in the Cloud

The cloud makes DR cheaper but adds its own risks.

- **Cross region backups:** copy backups to another region automatically.
- **Separate accounts:** keep backups in a different cloud account with different admins so one compromised login cannot delete everything.
- **Infrastructure as code:** rebuild networks and servers from templates instead of by hand.
- **Quotas and capacity:** confirm the recovery region allows enough servers for a full recovery.
- **Provider risk:** for the most critical data keep a copy in a second provider or on premises.

---

## 10. Testing DR

A plan that has never been tested will fail in ways nobody expects. Testing comes in levels.

| Test | What Happens | How Often |
|---|---|---|
| Tabletop exercise | The team talks through a scenario step by step using the plan | Every quarter |
| Restore test | Restore a real backup into an isolated environment and verify the data | Every month |
| Partial failover | Move one service to the recovery site | Every quarter |
| Full DR drill | Run production from the recovery site for a planned period | Once or twice a year |

Record how long every step takes and what went wrong. Fix the findings and update the plan. Indian regulators such as RBI and SEBI expect regulated firms to maintain business continuity plans and run DR drills so evidence of testing also matters for audits.

---

## 11. People and Communication

Disasters are as much about people as servers.

- **Avoid single experts:** if only one engineer can restore the database the plan fails when that person is unreachable.
- **Keep a status page** hosted outside your own infrastructure.
- **Communicate early and often:** customers forgive outages more easily than silence.
- **Hold a blameless review:** after recovery study what happened and fix the system rather than blaming a person.

The engineer in the Thane story ran a script against the wrong database. The fix was not to punish them. It was to block production access from test tools and require a second approval for destructive scripts.

---

## 12. A Worked Example

The Thane lender rebuilds its DR approach after the incident. The loans database is 1.5 TB.

> 💡 **Dry Run**
> 
> - **Before:** hot standby and replicas only plus a nightly logical dump. Restoring the 1.5 TB dump took about 5 hours and replaying changes another hour.
> - **Continuous log archiving:** write ahead logs are archived constantly alongside daily snapshots. Restoring a snapshot to a point just before 10:42 now takes about 40 minutes.
> - **Faster option for small mistakes:** a delayed replica that stays one hour behind lets the team copy back just the deleted rows within minutes.
> - **Separate backup account:** snapshots are copied to another account with immutable retention of 35 days.
> - **Plan and roles:** the ledger tier has a written runbook and a rule to declare a disaster after 20 minutes without a fix.
> - **Drills:** a monthly restore test measures the real recovery time. The first test found a missing permission that would have added an hour.
> - **Guardrails:** destructive scripts now need a second person's approval and cannot connect to production from test machines.

| Scenario | Before | After |
|---|---|---|
| Accidental delete of a table | About 6 hours | Minutes with the delayed replica or about 40 minutes with point in time restore |
| Region outage | Hot standby takeover | Hot standby takeover |
| Ransomware deleting backups | Backups in the same account | Immutable copies in a separate account |
| Evidence for regulators | None | Monthly restore reports and yearly DR drill |

---

## 13. Common Mistakes

DR plans fail for familiar reasons.

- **Treating replicas as backups:** mistakes and corruption spread to every copy.
- **Never restoring a backup:** backups turn out to be incomplete or too slow to restore.
- **Plans stored only in the systems that failed:** nobody can read the runbook during the outage.
- **Ignoring recovery order:** services start before their dependencies and fail.
- **Backups reachable by the same admin accounts:** attackers delete them first.
- **Waiting too long to declare a disaster:** time is lost hoping the primary recovers.

---

## 14. Questions Interviewers Ask

DR questions often come at the end of a design round. These answers cover the usual follow ups.

- **What is disaster recovery?** The plans and tools that bring service and data back after a big failure.
- **How is it different from high availability?** HA handles everyday failures automatically. DR handles rare large failures and data loss with planned steps.
- **Why are replicas not enough?** They copy deletes and corruption instantly so you also need point in time backups.
- **How do you decide recovery targets?** A business impact analysis sets RTO and RPO for each service.
- **What goes in a DR plan?** Roles and contacts and declaration rules and runbooks and recovery order and communication templates.
- **How do you know DR works?** Regular restore tests and drills that measure real recovery time.

> **Golden Rule**
> 
> Plan for mistakes and attacks as well as outages. Keep copies that can go back in time and live out of reach and rehearse recovery until it is routine.

---

## 15. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| DR | Recovery of systems and data from a disaster |
| HA versus DR | Everyday failures versus rare disasters |
| Disaster kinds | Infrastructure and human error and bugs and attacks and provider issues |
| Replication | Copies mistakes so it is not a backup |
| Impact analysis | Sets RTO and RPO per service |
| Plan | Roles and contacts and runbooks and order and messages |
| Declare | Clear rule to switch to DR |
| Order | Access then network then secrets then data then services |
| Cloud | Separate accounts and templates and quotas |
| Testing | Tabletops and restores and drills |
