# Leader Election

Difficulty: **Hard** · Plan: algorithmxlr8+ · By Himanshu Singour

> Coordinate distributed nodes to elect a single primary that handles writes and critical state.

Source: https://algorithmxlr8.io/system-design/interview-pattern/leader-election

**The story starts with a single point of failure**

Imagine you're running a distributed database with 5 servers.

They all share work processing writes, coordinating transactions, keeping data consistent. Everything is humming along beautifully.

Then one server dies at 3am.

**Who's in charge now?** Who decides which server takes over? Who makes sure two servers don't both think *they're* the boss and start accepting conflicting writes corrupting your data forever?

This is the **Leader Election** problem. And it's one of the deepest, most mathematically interesting problems in all of distributed systems. The answer is not obvious. In fact, it's provably hard.

---

## 1. Why you need a leader in the first place

In a distributed system, you have multiple servers (called **nodes**) that need to coordinate. Coordination sounds simple, but consider: every node only knows what it can see.

It can't see inside other nodes. It communicates only by sending messages over a network a network that can drop messages, delay them, or deliver them out of order.

Without a designated leader, you get **split-brain**: two nodes independently decide they're in charge, both accept writes, and your data diverges into two inconsistent versions. Merging them back is sometimes impossible.

The leader's job is simple: **be the single decision-maker.** All writes go through the leader. All coordination decisions come from the leader. One voice, one truth.

The hard part: electing that leader when nodes can't fully trust each other or the network.

Split-brain is not a theoretical risk it has happened in production at banks, airlines, and database companies.

When it does, the resulting data corruption can take days to untangle. Leader election is the guard that prevents it.

## 

## 2. The fundamental challenge

Here's the cruel irony at the heart of leader election. The only reason you need a new leader is that the old one stopped responding. But there are two completely different reasons a node might stop responding:

- The leader **crashed:** it's actually dead. We need a new one immediately.
- The network **partitioned:** the leader is alive and healthy, but messages between nodes are being dropped. Elect a new leader now and you have two leaders.

From any follower node's perspective, these two situations are **in distinguishable.**

You send a heartbeat message. You get no reply. Is the leader dead, or is the wire cut? You genuinely cannot know.

This is the core reason leader election algorithms are so carefully designed. They must safely handle this ambiguity.

---

## 3. The Bully Algorithm: "Loudest wins"

This is the simplest approach, and a great place to start building intuition. Imagine every node has a unique ID number.

When a node suspects the leader is dead, it "bullies" its way to leadership by shouting: **"Is anyone with a higher ID than me still alive?"**

Let's walk through it step by step.

**Normal operation node 5 is leader**

Five nodes are running. Node 5 has the highest ID so it was elected leader. It sends regular heartbeat messages to all followers. Everything is healthy.

**Normal operation: node 5 is leader**

****

**Five nodes are running. Node 5 has the highest ID so it was elected leader. It sends regular heartbeat messages to all followers. Everything is healthy.  
**

**Node 5 crashes: silence**

****

**Node 5 goes down at 3am. Node 1 sends a heartbeat check to node 5 and gets no response. After a timeout period (say, 3 missed heartbeats), node 1 suspects the leader is dead.  
**

**Node 1 starts an election: sends ELECTION messages**

****

**Node 1 broadcasts an ELECTION message to all nodes with a higher ID than itself (nodes 2, 3, 4). **

**The message means: "**I want to be leader can any of you beat me?**"  
**

**Higher nodes respond: "I'm alive, step down"**

****

**Nodes 2, 3, and 4 all receive the ELECTION message. Since they each have a higher ID than node 1, they each reply with an OK (meaning "back off, I'll handle this"). Node 1 steps down it knows something bigger is out there.  
**

**Node 4 wins: broadcasts COORDINATOR**

****

**Nodes 2, 3, and 4 each start their own elections, sending ELECTION to all higher nodes. Only node 4 gets no response (node 5 is dead). Node 4 declares itself leader by broadcasting a COORDINATOR message to everyone.  
**

The **bully algorithm** is simple and easy to understand but it has a real weakness. It requires O(n²) messages** (every node messages every other node), which gets expensive in large clusters.

And it has no way to handle the case where node 5 comes back online after being slow it just bullies everyone back into submission, which can cause unnecessary re-elections.

In practice, the bully algorithm is rarely used in production. But it builds the right intuitions for the more sophisticated algorithms that are.

---

## 4. Raft: "Democracy with a heartbeat"

Raft is the algorithm behind etcd, CockroachDB, TiKV, and many other production systems.

It was designed specifically to be understandable the original paper is literally titled "***In Search of an Understandable Consensus Algorithm***."

**The core idea:** every node has a **term** number a monotonically increasing election epoch.

When a node suspects the leader is dead, it increments its term and starts an election.

To become leader, it must win a **majority vote** (a quorum) from other nodes. This quorum requirement is what makes split-brain impossible.

![](images/leader-election/1778602071976-268832450.png)

The quorum rule needing more than half the votes is the mathematical guarantee that prevents split-brain.

In a 5-node cluster, you need 3 votes. In a network partition where 2 nodes are on one side and 3 on the other, only the side with 3 nodes can ever elect a leader.

The 2-node partition can never reach majority, so it refuses to elect anyone and goes read-only. Two leaders become mathematically impossible.

---

## 5. The randomised election timer Raft's clever trick

Here's the cleverest piece of Raft's design.

If every node detects the leader's death at exactly the same time and starts an election simultaneously, they'll all vote for themselves, split the vote, and nobody wins. How do you prevent that?

**Randomise the timeout.** Each node waits a *random* amount of time (150–300ms) before starting an election.

The first one to time out almost always wins before the others even start. Simple, elegant, and statistically very effective.

![](images/leader-election/1778602072847-684661214.png)

Node 5 won! It timed out first at 217ms and became leader before others could react.

---

## 6. The CAP theorem

Leader election sits directly at the heart of the **CAP theorem** one of the most important results in distributed systems theory.

**CAP says:** during a network partition, you must choose between Consistency and Availability. You cannot have both.

The** CAP theorem** is about what a distributed system does when there is a network failure between servers.

Imagine you have multiple servers in different places, and suddenly they cannot talk to each other properly. This situation is called a network partition**.

At that moment, the system has to make a choice:

It can either protect **Consistency** or protect **Availability**.

Consistency means every user sees the same latest data everywhere.

Availability means the system always responds, even during failures.

You cannot fully guarantee both during a partition.

A **CP system** chooses consistency over availability.

Suppose you transfer money in a banking app. If two servers lose connection, the system would rather stop working for some users than risk showing wrong account balances.

So in CP systems, some requests are rejected until the servers agree again.

**Example**:

***You update your password. One server receives the update, another server does not because of the network issue. Instead of giving different answers to users, the system temporarily stops requests until synchronization is fixed.***

This is why systems like etcd, ZooKeeper, and HBase are CP systems. Correctness is more important than staying online.

The downside is availability suffers. During network problems, parts of the system may become unavailable even if the servers themselves are healthy.

Now let’s understand **AP systems**.

An AP system chooses availability over consistency.

Here, even if servers cannot communicate, every side still keeps accepting requests and responding to users.

This means users can continue using the application during failures.

But there is a tradeoff: different servers may temporarily have different data.

**Example**:

***Imag******ine Amazon shopping carts. You add an item from your phone while another request goes to a different server. During a partition, both servers may store slightly different cart versions. Later, when the network heals, the system merges the changes.***

This is acceptable because customers prefer the app working over seeing a perfectly synchronized cart instantly.

That’s why systems like Cassandra, DynamoDB, and CouchDB are AP systems.

The downside is temporary inconsistency. Users may see stale data or conflicts that must later be resolved.

Now about the “no partition” idea.

Some people think systems can simply choose both consistency and availability together.

In reality, distributed systems cannot avoid partitions forever. Networks fail, packets drop, servers disconnect.

So the “CA system” idea is mostly an illusion in distributed environments.

A single PostgreSQL database on one machine can be both consistent and available because there is no distributed network involved.

But once you distribute data across multiple nodes, partitions become possible, and you must decide between CP and AP during failures.

So the real meaning of CAP theorem is:

“***When a network partition happens, a distributed system must choose either consistency or availability.***”

Not both simultaneously.

---

## 7. Real world implementations

Leader election isn't just theory it's running inside nearly every distributed system you've ever used.

## 8. etcd + Raft

etcd is a distributed key-value store mainly used by Kubernetes.

**Kubernetes stores the entire cluster state inside etcd:** which pods exist, which nodes are alive, services, configs, secrets, everything.

Raft is the consensus algorithm etcd uses.

In a Raft cluster, one server becomes the **leader** and others become followers.

All writes go through the leader.

If the leader crashes, the remaining servers vote to elect a new leader.

But Raft needs a **majority quorum** to work.

**Example**:

***In a 5-node etcd cluster: at least 3 nodes must communicate. If only 2 nodes remain reachable, etcd refuses writes because it cannot safely guarantee consistency.***

That is why Kubernetes “freezes” when etcd loses quorum.

It prefers correctness over availability.

This is a CP system.

---

## 9. Apache ZooKeeper + ZAB

ZooKeeper is used for distributed coordination.

Systems like Kafka, Hadoop, and HBase used it to manage:  
leader election, locks, metadata, and cluster coordination.

ZooKeeper uses a protocol called ZAB (ZooKeeper Atomic Broadcast).

***ZAB is very similar to Raft: there is a leader, followers replicate data,  
and writes require agreement. If the leader dies, a new one is elected.***

ZooKeeper was created before Raft became popular, so its design is older and more complex.

Kafka originally depended heavily on ZooKeeper, but modern Kafka is removing it and using its own Raft-based system called KRaft.

---

## 10. CockroachDB + Raft per Range

CockroachDB is a distributed SQL database.

Instead of having one giant Raft group for the whole database, it splits data into many small ranges.

Each range has its own independent Raft group.

Imagine:

- Range A → one leader
- Range B → another leader
- Range C → another leader

This allows massive scalability.

A large cluster may run thousands of Raft elections simultaneously because every data range manages itself independently.

This distributes load very efficiently.

---

## 11. MongoDB + Raft-like Elections

MongoDB replica sets work similarly to Raft.

One node becomes the **primary**.

All writes go to the primary.

Other nodes are secondaries that replicate data.

If the primary crashes, the remaining nodes hold an election and pick a new primary.

This prevents two servers from both accepting writes at the same time.

MongoDB focuses heavily on consistency for writes.

---

## 12. Redis Sentinel + Quorum Voting

Redis itself is usually single-leader.

Redis Sentinel is a monitoring system around Redis.

Sentinels continuously check whether the Redis master is alive.

If the master dies:

sentinels communicate and vote on which replica should become the new master.

This voting prevents split-brain situations where multiple replicas think they are master.

Why odd numbers like 3 or 5 sentinels?

Because majority voting works best with odd counts.

**Example**:

> 5 sentinels → need 3 votes for agreement.

This avoids ties.

---

## 13. Kafka KRaft Mode

Older Kafka versions used ZooKeeper for cluster coordination.

Modern Kafka introduced KRaft mode, which removes ZooKeeper completely.

Kafka now uses its own Raft-based metadata quorum.

A controller leader manages:

broker registration,  
partition assignments,  
topic metadata,  
and cluster coordination.

This simplifies Kafka architecture because everything is handled internally.

---

The big common idea across all these systems is:

“***In distributed systems, only one leader should make important decisions at a time***.”

Consensus algorithms like Raft and ZAB help nodes agree on:

**who** the leader is,  
**what** data is correct,

and when it is safe to accept writes.

Without this, distributed systems would easily corrupt data during failures.

---

## 14. The five things that can go wrong

Leader election looks clean on paper.

In production, it's where some of the most famous distributed systems outages have occurred.

- The network heals at the wrong time.** Node 5 (old leader) was isolated by a partition. Nodes elect node 4 as new leader. Then the partition heals and node 5 comes back thinking it's still the leader. Raft handles this with terms: node 5 sees a higher term from node 4 and immediately steps down. Older algorithms don't always handle this cleanly.
- Clock skew causes false timeouts.** Your election timeout is 300ms, but a node's clock is drifting. It thinks 300ms have passed when only 150ms have. False election starts thrash the cluster. Always use monotonic clocks, never wall clocks, for timing.
- Disk or CPU stall mimics a crash.** The leader is alive but a garbage collection pause freezes it for 400ms. Every follower starts an election. When GC finishes, the old leader rejoins chaos. JVM-based systems (older Kafka, HBase) were particularly prone to this.
- Even cluster sizes are dangerous.** 4-node clusters can tie: 2 votes each, nobody wins. Always run an odd number** of nodes (3, 5, 7). This ensures a majority is always achievable and ties are impossible.
- The leader is slow, not dead.** A leader under extreme CPU load responds to heartbeats, but very slowly. Followers timeout and start an election. The old leader fights back. You get a "livelock" constant elections, no stable leader, system makes no progress. Solutions: adaptive timeouts, pre-vote phase (Raft extension).

---

## 15. The complete mental model

Here's the single picture to hold in your head:

![](images/leader-election/1778602074462-79626611.jpeg)

**The deepest insight:** leader election is not about finding the *best* node. It's about finding *any* node that a majority agrees on and then making sure every other node in the cluster knows who that is and respects their authority.

The math of quorums is what makes this provably safe.

---

## 16. Interview Tips

When a system design interviewer asks about leader election:

- **Name the problem first.** "We need a single coordinator to avoid split-brain. Without one, two nodes can both accept conflicting writes."
- **Mention the quorum rule.** "To elect a leader safely, we need a majority more than N/2 nodes to agree. This mathematically prevents two leaders in a partition."
- **Name Raft by default.** "I'd use Raft or a Raft-based system like etcd. It's well-understood, battle-tested, and handles all the edge cases."
- **State the CAP trade-off.** "This makes us a CP system during a partition, the minority side goes unavailable rather than risk a second leader. That's the right call for consistency-critical data."
- **Mention cluster sizing.** "We run an odd number of nodes 3 or 5 so a majority is always achievable and we never deadlock on a tie."

And the one thing that separates senior engineers from juniors: knowing that **the hard part isn't the election itself it's everything after.**

Log replication, ensuring the new leader has all committed entries, handling the old leader returning, and graceful leadership transfer without a full election. Raft handles all of these, which is why it won.
