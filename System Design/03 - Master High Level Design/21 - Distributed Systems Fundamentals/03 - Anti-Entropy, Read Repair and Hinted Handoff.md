# Anti-Entropy, Read Repair and Hinted Handoff

*Master High Level Design › Distributed Systems Fundamentals*

Source: https://algorithmxlr8.io/hld/anti-entropy-read-repair-hinted-handoff

A prepaid mobile recharge company in Cuttack stores recharge history and balances in a Cassandra cluster of 12 nodes. Every record is kept on 3 replicas. Writes succeed when 2 of the 3 replicas confirm and reads ask 2 replicas.

One evening a node goes down for two hours after a disk controller fails. The app keeps working because the other replicas answer. But the next week support gets odd complaints. A customer sees an old balance on one refresh and the right balance on the next. Another customer's recharge from the outage night seems to appear and disappear. A few rows that customers deleted months ago quietly come back.

The replicas had drifted apart. The cluster needed ways to notice and heal those differences.

![The app saves a ₹249 recharge and replicas A and B confirm while replica C is down so the coordinator stores a hint and reports success and replays the hint when C returns two hours later](../images/anti-entropy-read-repair-hinted-handoff/hinted.png)

*Hinted handoff remembers writes for a replica that is down*

This topic explains the three repair tools used by leaderless databases such as Cassandra and Riak. **Hinted handoff** repairs during writes. **Read repair** fixes data during reads. **Anti-entropy** repair compares whole replicas in the background. You will learn how each works and its limits and why skipping repair can bring deleted data back to life.

---

## 1. Why Replicas Drift

In a replicated database every write should reach every copy. In practice some copies miss some writes.

- **A node is down:** it misses every write that arrives while it is offline.
- **A message is lost:** a network blip drops the write to one replica.
- **A node is overloaded:** it drops writes it cannot keep up with.
- **A write is partial:** the client got enough confirmations and moved on while one replica never received it.

Systems that choose availability over strict consistency accept that copies differ for some time. They promise that copies will converge eventually. That promise is only true if something actively repairs the differences.

> 💡 **Think of Three Shop Ledgers**
> 
> A wholesaler keeps the same customer ledger in three branches so a fire at one branch loses nothing. Each sale is phoned to all three branches.
> 
> When one branch is closed for a day the others keep a note of the sales it missed and call it the next morning. When a customer asks two branches for their balance and they differ the clerk takes the more recent entry and corrects the other book. Once a month the three managers sit down and compare totals page by page.
> 
> **Those three habits are hinted handoff and read repair and anti-entropy. Each catches differences the others miss.**

---

## 2. A Quick Look at Quorums

Leaderless systems describe replication with three numbers.

| Symbol | Meaning | Cuttack Value |
|---|---|---|
| N | Number of replicas for each record | 3 |
| W | Replicas that must confirm a write | 2 |
| R | Replicas asked on a read | 2 |

When R + W is greater than N every read overlaps every successful write on at least one replica. With N = 3 and W = 2 and R = 2 the read always touches at least one replica that saw the latest write. That gives strong reads as long as the overlap holds. The third replica may still be stale and the repair tools exist to fix it.

---

## 3. Hinted Handoff

Hinted handoff repairs during writes. When a replica that should receive a write is down another node keeps the write as a **hint** and delivers it when the replica returns.

1. The coordinator sends the write to all three replicas.
2. Two replicas confirm. The third is marked down by failure detection.
3. The coordinator stores a hint saying this write belongs to replica C.
4. The client gets success because W = 2 was met.
5. When gossip reports that replica C is back the coordinator replays its hints.

### 3.1 Limits

- **Hint window:** Cassandra stops collecting hints for a node that has been down longer than a window of 3 hours unless configured otherwise. After that only full repair can catch it up.
- **Hints are not replicas:** in Cassandra a hint does not count toward the write's consistency level except at the weakest level called ANY.
- **Hints can be lost:** if the node holding hints also fails the hints go with it.
- **Replay load:** a node returning after a long outage receives a burst of hint traffic.

The original Amazon Dynamo paper from 2007 went further with a **sloppy quorum**. A write that cannot reach its usual replicas goes to the next healthy nodes with hints attached so writes keep succeeding even during bigger failures.

---

## 4. Read Repair

Read repair fixes stale replicas when data is read. The coordinator compares what each replica returns and corrects any that are behind.

![A read of user 81 asks two replicas where replica A has ₹349 written at 10:05 and replica B has ₹100 written at 09:10 so the coordinator keeps the newest value and returns ₹349 and writes it back to replica B](../images/anti-entropy-read-repair-hinted-handoff/read-repair.png)

*Read repair returns the newest value and fixes the stale replica*

1. The coordinator asks R replicas. Often one returns full data and the others return only a digest which is a hash of the data.
2. If the digests match the read is done.
3. If they differ the coordinator fetches full data from all of them.
4. It picks the newest version using write timestamps.
5. It returns that version and writes it to the replicas that were stale.

### 4.1 Limits

- **Only read data gets repaired:** rows nobody reads stay inconsistent.
- **Only contacted replicas get repaired:** with R = 2 the third replica is not checked on that read.
- **Extra latency:** a mismatch adds round trips to that read.

Older Cassandra versions also ran read repair in the background on a random share of reads. Cassandra 4.0 removed that setting and keeps blocking read repair for quorum reads because the background version caused load and confusion.

---

## 5. Anti-Entropy Repair

Anti-entropy is the background process that compares entire replicas and fixes every difference including data nobody reads. The name comes from fighting entropy which is the natural drift toward disorder.

Comparing terabytes row by row over the network would be far too slow. Systems use **Merkle trees** instead.

![Two Merkle trees for replicas A and B have different roots so they compare children where keys 0 to 499 match and keys 500 to 999 differ and below that only keys 750 to 999 differ so only that range is copied](../images/anti-entropy-read-repair-hinted-handoff/merkle.png)

*Merkle trees find the differing range without comparing every row*

1. Each replica splits its data into key ranges and hashes each range.
2. It builds a tree where each parent holds a hash of its children's hashes.
3. Two replicas compare their root hashes. If they match the data is identical.
4. If roots differ they compare children and walk down only the branches that differ.
5. At the bottom they stream only the ranges that differ.

In the figure the replicas exchange a handful of hashes and copy one quarter of the data instead of all of it. In real clusters with millions of ranges the saving is enormous. The **Merkle Trees** topic covers the structure itself.

### 5.1 Repair in Cassandra

- **nodetool repair** runs anti-entropy for a node's ranges.
- **Full repair** compares all data. **Incremental repair** compares only data written since the last repair.
- **Scheduling tools** such as Cassandra Reaper split repair into small pieces and run them continuously across the cluster.
- **Cost:** building trees reads data from disk and streaming uses network so repairs are throttled.

---

## 6. Tombstones and Zombie Data

Deletes in these systems are special. A delete writes a marker called a **tombstone** instead of removing data at once. Tombstones are purged later during compaction after a grace period. In Cassandra the default grace period is 10 days.

Here is how deleted rows came back in the Cuttack story.

1. A customer deletes a saved number. Replicas A and B record a tombstone. Replica C is down and misses it.
2. No repair runs for weeks.
3. After 10 days A and B purge the tombstone during compaction. They now have no record of the row at all.
4. Replica C still has the old row. A later repair or read sees data on C and nothing on A and B.
5. The row is copied back to A and B. The deleted number is alive again.

The rule is simple and strict. **Run a full repair on every node more often than the tombstone grace period.** With a 10 day grace period teams typically repair every few days.

---

## 7. Deciding Which Version Wins

Every repair must choose between conflicting versions.

| Method | How It Decides | Risk |
|---|---|---|
| Last write wins | The version with the newest timestamp wins | Clock skew can make an older write look newer and silently drop data |
| Vector clocks | Track causality so true conflicts are detected | Clients must merge conflicts themselves as in Dynamo and Riak |
| CRDTs | Data types that merge automatically such as counters and sets | Only works for data that fits these types |

Cassandra uses last write wins per column with timestamps. That is why keeping clocks synced matters as the **Clock Skew** topic explains. The **Vector Clocks** topic covers the alternative.

---

## 8. Knowing Who Is Down

Hinted handoff only works if nodes know which replicas are down. Cassandra nodes spread membership and health information by gossip as the **Gossip Protocol** topic explains. They judge failure with a phi accrual detector that turns heartbeat delays into a suspicion level instead of a simple yes or no. A node marked down starts collecting hints and a node marked up triggers hint replay.

---

## 9. Comparing the Three

Each tool covers a gap the others leave.

| Tool | When It Runs | What It Fixes | What It Misses |
|---|---|---|---|
| Hinted handoff | During writes when a replica is down | Writes missed during short outages | Outages longer than the hint window and lost hints |
| Read repair | During reads | Stale replicas for data that is read | Data that is never read and replicas not contacted |
| Anti-entropy repair | In the background on a schedule | Every difference including cold data | Nothing but it is the slowest and most expensive |

A healthy cluster uses all three. Hinted handoff and read repair keep most data fresh cheaply. Scheduled anti-entropy guarantees full convergence and prevents zombie data.

---

## 10. Operating Repairs

Repair is an ongoing operational task.

- **Schedule repair continuously** so every range is repaired well within the grace period.
- **Monitor hints:** a growing hint backlog means a node is down or slow.
- **Alert on long outages:** a node down longer than the hint window needs a full repair before it serves reads again.
- **Throttle streaming** so repair does not hurt user traffic.
- **Track repair completion** per table and per node so gaps are visible.

---

## 11. A Worked Example

The Cuttack cluster has 12 nodes with 3 replicas per record. It takes about 5,000 writes per second. One node is down for 2 hours.

> 💡 **Dry Run**
> 
> - **Writes during the outage:** 5,000 × 7,200 seconds = 36 million writes.
> - **Writes that involve the down node:** each write goes to 3 of 12 nodes so about a quarter touch the down node. That is about 9 million hints.
> - **Hint storage:** at about 200 bytes each that is about 1.8 GB spread across the coordinators.
> - **Return:** the node comes back within the 3 hour window. Hints replay over about 15 minutes and the node catches up.
> - **Reads meanwhile:** quorum reads of 2 replicas always include a node that saw the latest write. Read repair fixes stale copies it touches.
> - **If the outage had lasted 5 hours:** hints stop after 3 hours. The last 2 hours of missed writes need a full repair before the node is trusted.
> - **The zombie rows:** the team had not run repair for 6 weeks. They now repair every node every 3 days with a scheduler and the deleted rows stay deleted.

| Problem | Cause | Fix |
|---|---|---|
| Old balance on some reads | A stale replica answered at a weak read level | Quorum reads with read repair |
| Recharge appearing and disappearing | Writes missed during the outage | Hint replay and a repair after the outage |
| Deleted rows coming back | Tombstones purged before repair reached the stale replica | Full repair every 3 days within the 10 day grace period |

---

## 12. Common Mistakes

Most data inconsistency in leaderless clusters comes from skipped maintenance.

- **Never running repair:** cold data drifts and deleted data resurrects.
- **Repairing less often than the grace period:** zombie data appears.
- **Trusting hints after a long outage:** writes beyond the hint window are missing.
- **Reading at the weakest level:** stale replicas answer and read repair never compares.
- **Ignoring clock sync:** last write wins picks the wrong version.
- **Running huge unthrottled repairs at peak:** latency spikes for users.

---

## 13. Questions Interviewers Ask

These mechanisms come up when designing or discussing Dynamo style databases. These answers cover the usual follow ups.

- **What is hinted handoff?** A node stores writes meant for a down replica and replays them when it returns.
- **What is read repair?** On a read the coordinator compares replicas and writes the newest value back to stale ones.
- **What is anti-entropy?** A background comparison of whole replicas using Merkle trees that fixes every difference.
- **Why Merkle trees?** Replicas compare a few hashes and copy only the ranges that differ.
- **What is zombie data?** Deleted rows that return because a replica missed the delete and the tombstone was purged before repair.
- **Why do you need all three?** Hints cover short outages and read repair covers hot data and anti-entropy guarantees everything converges.

> **Golden Rule**
> 
> Copies drift apart all the time. Fix them during writes with hints and during reads with read repair and in the background with Merkle tree repair run more often than the tombstone grace period.

---

## 14. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Drift | Down nodes and lost messages leave replicas behind |
| Quorum | R + W greater than N gives overlapping reads |
| Hinted handoff | Store writes for a down replica and replay later |
| Hint window | 3 hours by default in Cassandra |
| Read repair | Compare on read and fix stale replicas |
| Anti-entropy | Background repair with Merkle trees |
| Merkle trees | Compare hashes and copy only differing ranges |
| Tombstones | Delete markers purged after a grace period of 10 days |
| Zombies | Deleted data returns if repair is skipped |
| Winner | Last write wins or vector clocks or CRDTs |
