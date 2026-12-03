# Distributed State

*Master High Level Design › Distributed Systems Fundamentals*

Source: https://algorithmxlr8.io/hld/distributed-state

An auto rickshaw booking app in Vijayawada connects riders with nearby drivers. The first version kept each active trip and each driver's status in the memory of the app server that handled it. With one server this worked perfectly.

As rides grew the team added a second and then a third server behind a load balancer. Strange bugs began. A rider's trip vanished when the server holding it restarted during a deploy. Twice in one evening the same driver was assigned to two riders at once because two servers each believed that driver was free. Drivers kept appearing on the map minutes after they had gone offline.

The code had not changed. The state had simply been split across machines that did not know what the others knew.

![When state sits in each server's memory servers A and B both think driver 18 is free and send him to two riders while with one shared store the assignment happens only if driver 18 is still free so the second one fails cleanly](../images/distributed-state/overview.png)

*Where state lives decides whether servers agree*

This topic explains **distributed state**. You will learn the kinds of state a system keeps and the places it can live and the tradeoffs of each. You will also learn single owner designs and safe updates and soft state with expiry and how explicit state machines prevent impossible situations.

---

## 1. What Is Distributed State?

State is anything a system must remember between requests. A rider's current trip and a driver's location and a shopping cart and a login session are all state. Distributed state is state that more than one machine needs to read or change.

Logic is easy to copy to many servers. State is not. Two copies of a value can drift apart. A value held on one machine disappears when that machine dies. Almost every hard problem in distributed systems is really a problem about state.

> 💡 **Think of a Hospital Ward**
> 
> Doctors and nurses on different shifts care for the same patients. If each nurse kept the medicine schedule only in their head the next shift would not know which dose was given. Two nurses might give the same dose twice.
> 
> So the ward keeps one chart at each bed. Everyone reads it and writes on it. The chart outlives every shift.
> 
> **Distributed state needs that bedside chart. One trusted place that every worker reads and updates instead of private memories.**

---

## 2. Kinds of State

Different state has different needs.

| Kind | Example | What It Needs |
|---|---|---|
| Business records | Trips and payments and driver profiles | Durability and correctness |
| Session state | Who is logged in on this phone | Fast reads and expiry |
| Soft state | Driver location updated every few seconds | Speed and automatic expiry if updates stop |
| Coordination state | Which node is the leader and who holds a lock | Agreement even during failures |
| Derived state | Caches and search indexes and counters | Can be rebuilt from the source |
| Configuration | Fare rules and feature flags | Same value seen by every server |

Matching each kind to the right home is most of the design work. Business records belong in a durable database. Driver location belongs in a fast store with expiry. Leader identity belongs in a consensus system.

---

## 3. Where State Can Live

There are five common homes for state.

| Home | Strength | Weakness |
|---|---|---|
| Server memory | Fastest possible access | Lost on restart and invisible to other servers |
| The client | No server storage needed such as a signed token | Limited size and can be tampered with unless signed |
| A shared external store | Every server sees the same data | Extra network hop and the store must scale |
| Replicated inside the service | No external dependency and survives node loss | Needs consensus or careful replication |
| Partitioned across nodes | Scales by giving each node a slice | Requests must reach the node that owns the key |

Most web systems use the shared external store pattern. App servers stay **stateless** and keep all lasting state in databases and caches. Any server can handle any request and servers can be added or restarted freely. The **Stateful vs Stateless Architecture** topic compares the two styles.

---

## 4. State on the Client

Some state can live with the user instead of on servers.

- **Signed tokens:** a login session can be a signed token such as a JWT that the server verifies on each request without a lookup. The **JWT** topic explains the tradeoffs.
- **Never trust client values for money:** a fare or price sent by the app must be recalculated on the server.
- **Offline first apps:** the driver app can queue trip updates while the signal drops and sync them later. The server must accept them in order and ignore duplicates.

Client state reduces server load but it is visible to the user and can be stale. Keep it small and verifiable.

---

## 5. Single Owner Designs

Another approach gives every piece of state exactly one owner at a time. Only the owner may change it. Conflicts cannot happen because there is only one writer.

![A location update for driver 18 is hashed by driver ID to node B which owns driver 18 and is its only writer while nodes A and C own other drivers](../images/distributed-state/owner.png)

*Each driver's state has exactly one owner node*

- **Routing:** a hash of the key decides the owner as the **Consistent Hashing** topic explains.
- **In memory speed:** the owner can keep the state in memory and answer instantly.
- **Durability:** the owner writes changes to a log or database so a new owner can take over after a crash.
- **Hand over:** when nodes join or leave ownership moves and the new owner loads the state.

Actor frameworks such as Akka and Microsoft Orleans build whole systems this way. Each user or driver or game room is an actor with its own state that processes one message at a time. Kafka partitions apply the same idea to streams because each partition has one consumer in a group.

---

## 6. Replicated State

Important state is copied to several machines so it survives failures. Copies must be kept in step.

| Approach | How It Works | Tradeoff |
|---|---|---|
| Leader and followers | One leader takes writes and followers copy them | Simple but the leader is a bottleneck and failover takes time |
| Multi leader | Several leaders accept writes and sync with each other | Good for many regions but conflicts must be resolved |
| Leaderless quorums | Writes go to W of N copies and reads ask R of N | R + W greater than N means reads see the latest write |
| Consensus groups | Raft or Paxos agree on every change | Strong agreement at the cost of a majority round trip |

The **Data Durability and Replication** topic covers these in depth. For coordination state such as leader identity and locks teams usually rely on a consensus system such as etcd or ZooKeeper rather than building their own.

---

## 7. Changing Shared State Safely

When many servers change the same state at once updates can be lost or duplicated.

- **Atomic operations:** a store applies the whole change in one step such as Redis INCR for counters.
- **Conditional updates:** change a value only if it still matches what you expect such as assign driver 18 only if its status is free.
- **Versions:** keep a version number and reject writes based on an old version.
- **Leases and locks:** hold exclusive rights for a limited time and use fencing tokens so an expired holder cannot write.

The double assigned driver in the story came from a read then decide then write pattern on two servers. One conditional update in a shared store makes the second assignment fail at once. The **Optimistic vs Pessimistic Locking** and **Distributed Locking** topics go deeper.

---

## 8. Soft State and Expiry

Some state is only true while it keeps being refreshed. A driver's location is useful for a few seconds. If the driver's phone stops sending updates the location should disappear.

- **Store with a time to live:** each location update rewrites the driver's entry with a 30 second expiry.
- **Silence means gone:** if no update arrives for 30 seconds the entry expires and the driver leaves the map.
- **No cleanup jobs:** expiry removes stale entries automatically.
- **Same idea elsewhere:** online presence and leases and service registrations all work this way.

The ghost drivers in the story came from locations stored without expiry. Soft state is forgiving because a missed update fixes itself on the next refresh.

### 8.1 Caches and Configuration Are State Too

A cache is a copy of state that can go stale. Every cache needs a rule for when it expires or how it is invalidated as the **Cache Invalidation** topic explains. Configuration such as fare rules is state that every server must agree on. Store it in one versioned place and let servers pull or receive updates so they all switch to the new version within seconds. The **Distributed Configuration** topic covers the details.

---

## 9. Explicit State Machines

Business entities move through a lifecycle. Writing that lifecycle down as an explicit state machine prevents impossible combinations.

![A trip moves from requested to assigned to driver arrived to in trip to completed and can move to cancelled from requested or assigned](../images/distributed-state/trip.png)

*A trip as an explicit state machine*

1. List every state such as requested and assigned and driver arrived and in trip and completed and cancelled.
2. List the allowed transitions between them.
3. Store the current state in the shared store.
4. Apply each transition as a conditional update that checks the current state first.

A cancel request that arrives after the trip started is rejected because in trip to cancelled is not an allowed transition. Two servers racing to assign the same trip cannot both succeed because only one can move it from requested to assigned.

---

## 10. State in Stream Processing

Stream processors such as Apache Flink and Kafka Streams keep state too. Examples are running totals per driver and windows of recent events.

- **Local state:** each task keeps its slice of state on local disk or in memory for speed.
- **Changelogs and checkpoints:** Kafka Streams writes state changes to a changelog topic and Flink takes periodic checkpoints to durable storage.
- **Recovery:** a restarted task restores its state from the changelog or the last checkpoint and continues.

This is the single owner pattern again with durability built in.

---

## 11. Recovering State

Each kind of state needs a recovery story.

| State | If Lost | Recovery |
|---|---|---|
| Trips and payments | Unacceptable | Durable database with replicas and backups |
| Driver locations | Fine for a few seconds | Rebuilt by the next round of updates |
| Caches | Slower until warm | Rebuilt from the database |
| Leader identity | Brief pause | New election in the consensus system |
| Owner node memory | Must reload | Replay the log or load from the database |

Asking what happens if this machine disappears right now for every component quickly reveals state that has no recovery plan.

Test it for real. Kill servers during a load test and then check invariants such as no driver is in two trips and every paid trip has a payment record. Failures in a test are far cheaper than failures on a busy Friday night.

---

## 12. A Worked Example

The Vijayawada app has 20,000 drivers online at peak and about 2,000 active trips. It moves to stateless app servers with a shared store.

> 💡 **Dry Run**
> 
> - **Driver locations:** each driver sends a location every 4 seconds. That is 20,000 ÷ 4 = 5,000 updates per second written to Redis with a 30 second expiry.
> - **Memory:** about 100 bytes per driver entry means about 2 MB for all locations which is tiny.
> - **Trips:** stored in PostgreSQL with an explicit status column and allowed transitions.
> - **Assignment:** an update sets the trip to assigned and the driver to busy only where the trip is requested and the driver is free. One server wins and the other sees zero rows changed.
> - **Deploys:** app servers restart one by one. No trip is lost because no trip lives in server memory.
> - **Ghost drivers:** a driver whose phone loses signal disappears from the map within 30 seconds.
> - **Scaling:** the team adds servers on Friday evenings without any sticky sessions.

| Problem | State in Server Memory | Shared Store With Expiry and State Machine |
|---|---|---|
| Trip lost on restart | Yes | No |
| Driver assigned twice | Possible | Prevented by a conditional update |
| Ghost drivers on the map | For minutes | Gone within 30 seconds |
| Adding servers | Needs sticky routing | Any server handles any request |

---

## 13. Common Mistakes

State bugs are some of the hardest to reproduce.

- **Keeping important state in server memory:** it vanishes on restart and other servers cannot see it.
- **Read then write on shared state:** races cause double bookings and lost updates.
- **Soft state with no expiry:** stale entries linger forever.
- **Implicit lifecycles:** scattered status flags allow impossible combinations such as cancelled and in trip.
- **Several writers for one key without coordination:** conflicting changes overwrite each other.
- **No recovery plan:** a crash loses state nobody knew was important.

---

## 14. Questions Interviewers Ask

Questions about state appear in every design that scales beyond one server. These answers cover the usual follow ups.

- **Why make app servers stateless?** So any server can handle any request and servers can scale and restart freely.
- **Where would you keep sessions?** In a signed token on the client or in a shared store such as Redis with expiry.
- **How do you stop double assignment?** A conditional update in a shared store or a single owner for each driver.
- **How do you handle data that changes every few seconds?** Soft state with a short expiry refreshed whenever new data arrives.
- **What is a single owner design?** Each key has one node allowed to change it so no write conflicts happen.
- **Why model a lifecycle as a state machine?** It blocks impossible transitions and makes races fail cleanly.

> **Golden Rule**
> 
> Decide where every piece of state lives and who may change it. Keep lasting state in a shared durable store and let short lived state expire on its own.

---

## 15. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| State | Anything remembered between requests |
| Distributed state | State more than one machine reads or changes |
| Kinds | Records and sessions and soft state and coordination and derived |
| Homes | Memory and client and shared store and replicated and partitioned |
| Stateless servers | All lasting state in external stores |
| Single owner | One writer per key and no conflicts |
| Safe updates | Atomic operations and conditional writes and versions |
| Soft state | Refresh with a time to live |
| State machines | Allowed transitions checked on every change |
| Recovery | Know how each kind of state comes back |
