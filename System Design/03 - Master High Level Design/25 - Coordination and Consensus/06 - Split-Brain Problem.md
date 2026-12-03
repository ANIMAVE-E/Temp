# Split-Brain Problem

*Master High Level Design › Coordination and Consensus*

Source: https://algorithmxlr8.io/hld/split-brain-problem

A pharmacy chain in Hosur runs its stock database on two servers. One is the primary and the other is a standby. A small tool watches heartbeats between them. If the standby stops hearing from the primary for 10 seconds it promotes itself so the shops keep working.

One afternoon a network switch between the two servers fails. The servers themselves are fine and both can still reach the shops. The standby hears no heartbeat and promotes itself. The primary never learns about this and keeps accepting writes too. For 20 minutes half the shops sell from one database and half from the other. The same strip of medicine is sold twice from stock that existed once. Reconciling the two databases takes two days of manual work.

Both servers behaved exactly as designed. The design simply allowed two leaders at once.

![The primary sends heartbeats to the standby until the only network link between them fails and the standby promotes itself after 10 seconds while the primary is still healthy and accepting writes so two primaries accept writes for 20 minutes](../images/split-brain-problem/overview.png)

*A broken link makes two databases both act as primary*

This topic explains the **split brain problem**. You will learn how it happens and why it is so damaging. You will also learn the tools that prevent it such as majority quorums and witnesses and fencing and leases and epochs and how to recover if it happens anyway.

---

## 1. What Is Split Brain?

Split brain happens when a cluster that should have exactly one leader ends up with two or more. Each leader believes it is in charge. Each accepts writes or runs jobs that only one leader should run. Their views of the data drift apart.

The name comes from the idea of one body controlled by two brains that cannot talk to each other. Each half acts sensibly on its own information and together they cause chaos.

> 💡 **Think of Two Cricket Captains**
> 
> A team's captain leaves the field injured and the vice captain takes charge. Nobody tells the captain who walks back on after five minutes and starts setting the field again.
> 
> Now the bowler gets one field from the captain and another from the vice captain. Fielders run in different directions. The team was never short of leaders. It had one too many.
> 
> **Split brain is two captains on one field. The fix is a clear rule for who leads and a way to stop the old leader from giving orders.**

---

## 2. How It Happens

Split brain always starts the same way. Some nodes conclude that the leader is gone when it is not.

| Cause | What Happens |
|---|---|
| Network partition | Nodes cannot reach each other but each can still reach clients |
| Long pause | A leader freezes during garbage collection or a VM pause and others elect a new leader. The old one wakes up still thinking it leads |
| Asymmetric network | A can reach B but B cannot reach A so they disagree about who is alive |
| Overloaded leader | Heartbeats arrive late and followers declare the leader dead |
| Manual mistakes | An operator promotes a standby without confirming the old primary is down |

The core problem is that in a distributed system you cannot tell a dead node from a slow or unreachable one as the **What is a Distributed System?** topic explains. Any design that promotes a new leader on silence alone can create split brain.

---

## 3. Why It Is So Damaging

Split brain causes some of the worst failures in distributed systems.

- **Conflicting writes:** two leaders accept changes to the same records and the data diverges.
- **Lost writes:** when the split heals one side's changes are often thrown away.
- **Duplicate actions:** two schedulers both send the same payout or the same SMS.
- **Corrupted shared storage:** two nodes writing the same disk without coordination can destroy the file system.
- **Slow manual cleanup:** reconciling diverged data often needs people to decide which version is right.

Downtime is usually better than split brain. A system that refuses writes for a few minutes loses nothing. A system with two primaries loses correctness.

This is the CAP choice in practice. During a partition a system can stay available on both sides and accept divergence or stay consistent and refuse writes on one side. Stock and money usually demand consistency. A social feed can often accept a short divergence. The **CAP Theorem** topic explains the tradeoff.

---

## 4. Majority Quorums

The most important defence is a simple rule. **A leader may act only while it has the support of a majority of the cluster.**

![A network split leaves 3 of 5 nodes on one side which is a majority so it keeps a leader and accepts writes while 2 of 5 nodes on the other side are a minority and refuse writes until the split heals](../images/split-brain-problem/majority.png)

*Only the majority side may keep acting*

- Two groups cannot both hold a majority of the same cluster. So at most one side can have a leader.
- Use an odd number of nodes such as 3 or 5 so a split always leaves one clear majority.
- The minority side stops accepting writes. Its clients see errors instead of silently diverging data.

Consensus protocols such as Raft and Paxos build this rule in. Tools such as etcd and ZooKeeper and Consul give applications a majority based leader so they do not have to build it themselves. The **Leader Election** topic covers how they choose a leader.

### 4.1 Two Node Clusters

Two nodes cannot form a majority after a split because each side has exactly half. The Hosur design had this flaw. Common fixes add a third voter.

| Fix | How It Works | Example |
|---|---|---|
| Witness or arbiter | A small third node that votes but stores no data | MongoDB arbiters and Windows cluster witnesses |
| Quorum device | A tie breaker service in another location | Pacemaker quorum devices |
| Third full node | Add a real third replica | Three node database clusters |

Place the witness in a third location such as another zone. If it sits next to one of the nodes a single failure can take out both and leave no majority.

---

## 5. Fencing

A majority stops a new leader from being chosen wrongly. Fencing stops an old leader from doing harm after it has been replaced.

- **STONITH:** shoot the other node in the head. Before promoting a standby the cluster powers off the old primary through its hardware management controller.
- **Storage fencing:** shared disks refuse writes from the old node using storage reservations.
- **Network fencing:** the old node's network access is cut so clients cannot reach it.
- **Fencing tokens:** every new leader gets a higher number and storage rejects writes carrying an older number.

### 5.1 Fencing Tokens

![The old leader holds token 33 then pauses for 30 seconds while the new leader writes with token 34 which storage accepts and when the old leader wakes and writes with token 33 storage rejects it because 33 is older than 34](../images/split-brain-problem/fencing.png)

*Fencing tokens let storage reject a stale leader*

Fencing tokens work even when the old leader has no idea it was replaced. Martin Kleppmann popularised this pattern when discussing distributed locks. The storage or service that receives writes must check the token. A lock service alone cannot stop a paused process from acting after it wakes up. The **Distributed Locking** topic covers this in detail.

---

## 6. Leases

A **lease** is leadership with an expiry time. The leader must renew it regularly through the majority. If it cannot renew it must stop acting before the lease runs out.

1. The leader gets a 10 second lease from the majority.
2. It renews every 3 seconds while it can reach the majority.
3. If renewals fail it stops accepting writes before the 10 seconds end.
4. The cluster waits for the full lease plus a safety margin before electing a new leader.

Leases depend on clocks running at similar speeds. Use generous safety margins and combine leases with fencing tokens for protection against long pauses.

---

## 7. Epochs and Terms

Many systems number each leadership period. Raft calls it a term. Kafka uses a controller epoch. Each new leader gets a higher number.

- Every message carries the sender's epoch.
- A node that sees a higher epoch knows it is out of date and steps down.
- Messages from an older epoch are ignored.

Epochs are the same idea as fencing tokens applied to every message between nodes. They make stale leaders harmless once anyone with a newer epoch talks to them.

---

## 8. Split Brain in Real Systems

Many well known systems have faced split brain and added protections.

| System | Risk | Protection |
|---|---|---|
| Redis with Sentinel | An old primary keeps accepting writes during a partition | A setting that makes a primary stop writes when too few replicas acknowledge |
| Elasticsearch before version 7 | A wrong minimum master nodes setting allowed two masters | Version 7 replaced it with automatic quorum based coordination |
| Kafka | Unclean leader election can pick a replica that missed data | Keep unclean election off for important topics |
| Keepalived virtual IPs | Both servers claim the same IP during a split | Add a witness check and fencing |

Managed databases with Multi AZ failover handle quorum and fencing inside the service. Self built failover scripts are where split brain most often appears.

---

## 9. Split Brain in Application Code

Databases are not the only place split brain appears. Application jobs that should run once are just as exposed.

- **Scheduled jobs:** a nightly payout job deployed on three servers runs three times unless one leader is chosen.
- **Leader election for workers:** use a lease from etcd or ZooKeeper or a database row so only one instance runs the job.
- **Idempotent jobs as a backstop:** give each payout an ID so a second run cannot pay twice even if two leaders appear.
- **Queue consumers:** let a queue hand each message to one consumer instead of every server polling the same table.

### 9.1 Testing for Split Brain

Split brain hides until the network misbehaves. Test it on purpose. Cut the link between nodes with firewall rules and check that only one side keeps writing. Pause the leader process for longer than its lease and check that it cannot write when it resumes. Tools in the style of Jepsen automate these checks for databases. The **Chaos Engineering and Fault Injection** topic covers running such tests safely.

---

## 10. Recovering From Split Brain

If split brain happens anyway recovery is careful work.

1. **Stop the bleeding:** make one side read only or shut it down as soon as split brain is detected.
2. **Pick a winner:** usually the side with the most important or the most recent writes.
3. **Find the differences:** compare records changed on each side during the split.
4. **Reconcile:** merge where possible and resolve conflicts with business rules or people.
5. **Rebuild the loser:** resync the losing node from the winner.
6. **Fix the cause:** add a quorum or fencing so it cannot happen again.

Detection matters. Alert when more than one node reports itself as primary. Many teams also compare write counts on all nodes and alert on unexpected writes on a standby.

---

## 11. A Worked Example

The Hosur chain fixes its stock database. It serves 120 shops with about 40 stock changes per second at peak.

> 💡 **Dry Run**
> 
> - **Before:** two nodes and a heartbeat over one link. During the 20 minute split about 40 × 1,200 = 48,000 stock changes landed on two different databases.
> - **Conflicts found:** about 1,900 items were sold on both sides from the same stock and needed manual review.
> - **New design:** a managed three zone database cluster where a primary needs a majority of 2 out of 3 nodes.
> - **Same failure again:** if the primary loses contact with both other nodes it can no longer reach a majority. It stops accepting writes within its lease time of 10 seconds.
> - **New primary:** the two connected nodes elect a new primary after the old lease expires. Shops see about 15 to 30 seconds of errors and retries.
> - **Fencing:** the failover process blocks the old primary's network access before promoting the new one.
> - **Result:** no stock change is ever accepted by two primaries. The worst case is half a minute of failed writes that the shop app retries.

| Measure | Two Nodes With Heartbeats | Three Nodes With Quorum and Fencing |
|---|---|---|
| Leaders during a split | Two | At most one |
| Conflicting stock changes | About 1,900 items to reconcile | None |
| Downtime during failover | None but data diverged | About 15 to 30 seconds |
| Cleanup after the incident | Two days | None |

---

## 12. Common Mistakes

Split brain comes from small design shortcuts.

- **Promoting on silence alone:** a broken link looks exactly like a dead node.
- **Two node clusters without a witness:** no side can form a majority.
- **A witness in the same rack or zone as one node:** one failure removes both votes.
- **No fencing:** a paused or isolated old leader keeps writing.
- **A single heartbeat path:** one cable or switch decides who is alive.
- **Choosing availability for money and stock:** keeping both sides writable trades a short outage for lasting damage.

---

## 13. Questions Interviewers Ask

Split brain appears in every discussion of failover and leader election. These answers cover the usual follow ups.

- **What is split brain?** Two or more nodes acting as leader at the same time so their data or actions conflict.
- **How does it happen?** Nodes mistake a partitioned or paused leader for a dead one and elect another.
- **How do you prevent it?** Require a majority quorum for leadership and fence the old leader.
- **Why use an odd number of nodes?** A split always leaves exactly one side with a majority.
- **What is a fencing token?** An increasing number given to each new leader so storage rejects writes from older leaders.
- **What about two node clusters?** Add a witness or quorum device in a third location.

> **Golden Rule**
> 
> Let a leader act only while a majority agrees and make sure a replaced leader can never write again. A short outage is far cheaper than two leaders.

---

## 14. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Split brain | Two leaders at the same time |
| Causes | Partitions and pauses and slow heartbeats |
| Damage | Conflicting and lost writes and duplicate actions |
| Majority | Only the side with more than half may lead |
| Odd sizes | 3 or 5 nodes |
| Two nodes | Add a witness in a third location |
| Fencing | STONITH and storage or network fencing and tokens |
| Leases | Leadership that expires unless renewed |
| Epochs | Higher numbers win and stale leaders step down |
| Recovery | Stop one side then pick a winner then reconcile |
