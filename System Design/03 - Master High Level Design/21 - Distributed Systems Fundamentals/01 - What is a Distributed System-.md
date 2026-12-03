# What is a Distributed System?

*Master High Level Design › Distributed Systems Fundamentals*

Source: https://algorithmxlr8.io/hld/what-is-a-distributed-system

A board exam results portal in Ajmer started on one powerful server. It ran the website and the database and handled everything well for most of the year. On results day traffic jumped from 200 requests per second to 20,000. The single server melted down and the site went offline for hours.

The next year the team spread the work across many machines. A load balancer sent traffic to a dozen app servers. The database had a replica and a cache sat in front of it. Results day went smoothly. But a new kind of problem appeared. One app server lost its network link for 40 seconds and some students got errors while others did not. A payment for rechecking timed out and nobody knew whether it had gone through.

The system could now handle huge traffic. It had also become a distributed system with all the strange failures that come with one.

![Students reach a load balancer that spreads traffic over three app servers which all use a shared cache and a primary database with a replica](../images/what-is-a-distributed-system/overview.png)

*Many machines working together as one system*

This topic explains **what a distributed system is**. You will learn why we build them and the classic false assumptions that make them hard. You will also learn the failure and timing models engineers use and the core building blocks that later topics explore in depth.

---

## 1. What Is a Distributed System?

A distributed system is a group of computers that work together over a network and appear to users as a single system. Each computer has its own memory and its own clock. They can only coordinate by sending messages to each other.

Leslie Lamport gave a famous and only half joking definition in 1987. A distributed system is one in which the failure of a computer you did not even know existed can render your own computer unusable. It captures the core difficulty. Many parts must cooperate and any of them can fail at any time.

> 💡 **Think of a Railway Network**
> 
> Indian Railways is not one machine. Thousands of stations and signal cabins and control offices each make local decisions. They coordinate through messages such as signals and phone calls and a central reservation system.
> 
> A signal failure near one junction can delay trains hundreds of kilometres away. Each station has its own clock and they must agree on timetables. Yet passengers see one railway.
> 
> **A distributed system is that railway. Many independent parts with their own view of the world cooperate through messages to behave like one.**

---

## 2. Why Build One

Distributed systems are harder than single machines. Teams accept that cost for good reasons.

| Reason | Explanation | Ajmer Example |
|---|---|---|
| Scale | One machine has limits on CPU and memory and disk | 20,000 requests a second need many servers |
| Availability | If one machine fails others keep serving | Results stay online when a server dies |
| Latency | Machines near users answer faster | A CDN serves results pages from nearby cities |
| Isolation | Separate services fail and deploy independently | Payments can break without hiding results |
| Cost | Many ordinary machines can be cheaper than one giant one | Rent extra servers only on results day |

---

## 3. Distributed Systems Around You

Most systems you use every day are distributed.

| System | What Is Distributed |
|---|---|
| A typical web app | Load balancers and app servers and databases and caches |
| DNS | Millions of servers answering name lookups worldwide |
| UPI payments | Payment apps and the NPCI switch and banks coordinating each transfer |
| Kafka and Cassandra | Data split and copied across many machines |
| CDNs | Hundreds of edge locations caching content |
| Blockchains | Thousands of nodes agreeing on one ledger without trusting each other |

---

## 4. The Fallacies of Distributed Computing

In the 1990s engineers at Sun Microsystems listed false assumptions that newcomers make about networks. Peter Deutsch wrote most of them and James Gosling added the last one. They are still the best checklist for spotting trouble.

![Eight fallacies each with its reality such as the network is reliable while packets get lost and latency is zero while every call takes time and topology never changes while servers come and go](../images/what-is-a-distributed-system/fallacies.png)

*The eight fallacies of distributed computing*

Code written as if these were true works in testing and fails in production. A function call inside one process never gets lost halfway. A network call can. Every remote call must be designed for loss and delay and duplication.

---

## 5. Partial Failure

On one machine things usually either work or crash completely. In a distributed system some parts fail while others keep running. This is called **partial failure** and it is the defining challenge.

### 5.1 Slow or Dead?

When a server does not reply you cannot tell why. It might have crashed. It might be overloaded and slow. The network might have dropped the request or the reply. From the caller's side all these look the same. They are just silence.

### 5.2 Did It Happen?

![The results app charges ₹500 with id 77 and the charge succeeds but the reply is lost so the app times out not knowing then retries with the same id 77 and the service answers already done with no second charge](../images/what-is-a-distributed-system/timeout.png)

*A timeout does not tell you whether the work happened*

The worst case is a timeout after the work was done. The caller does not know whether to retry. Retrying blindly can charge twice. Not retrying can lose the request. The fix is **idempotency**. Each request carries a unique ID and the server remembers IDs it has processed so a retry is safe. The **Idempotency** topic covers this in detail.

---

## 6. Network Partitions

Sometimes the network splits machines into groups that cannot talk to each other. Each group may still be running and serving users. This is a **network partition**.

During a partition a system must choose. It can keep answering in every group and risk giving inconsistent answers. Or it can refuse some requests to stay consistent. This choice is the heart of the **CAP Theorem** topic. Partitions are rare in a good data centre but they do happen and a design must say what it does when they occur.

---

## 7. No Shared Clock

Every machine has its own clock and clocks drift apart. Even with time sync they can differ by milliseconds or more. A message can appear to arrive before it was sent if you compare timestamps from two machines.

- **Ordering events by wall clock time is unreliable** across machines.
- **Logical clocks** such as Lamport timestamps and vector clocks track order by counting events instead of reading clocks.
- **Special hardware** such as the GPS and atomic clocks behind Google Spanner's TrueTime bounds the uncertainty instead of ignoring it.

The **Clock Skew** and **Vector Clocks** topics go deeper.

---

## 8. Copies That Disagree

Distributed systems keep several copies of data for safety and speed. Copies cannot all change at the exact same instant. For a short time they can disagree.

- **Strong consistency:** every read sees the latest write. It needs coordination and costs latency.
- **Eventual consistency:** copies catch up after a short delay. Reads may briefly see old data.
- **Read your own writes:** a user always sees their own changes even if others see them a moment later.

A results portal can live with a replica that is a second behind. A bank balance cannot show money that has already been spent. The **Consistency Models** topic explains the full range.

---

## 9. Agreeing on Things

Many tasks need machines to agree. Which node is the leader? Who holds this lock? What is the next entry in the log? Agreement must survive crashed nodes and lost messages.

Consensus protocols such as Raft and Paxos solve this with majorities. A group of 2f + 1 nodes can keep working while up to f of them fail. Three nodes survive one failure and five survive two. A decision counts only when a majority accepts it so two groups split by a partition can never both decide. The **Consensus Algorithms Overview** and **Leader Election** topics go further.

---

## 10. Failure and Timing Models

Engineers describe the kind of failures a design can survive using models.

| Failure Model | What Can Go Wrong |
|---|---|
| Crash stop | A node stops and never comes back |
| Crash recovery | A node stops and later restarts possibly losing what was in memory |
| Omission | Messages are lost on the way |
| Byzantine | A node behaves arbitrarily or maliciously and may lie |

| Timing Model | Assumption | Realism |
|---|---|---|
| Synchronous | Messages and steps finish within known time limits | Rare in real networks |
| Asynchronous | No time limits at all | Very safe but makes some problems impossible to solve |
| Partially synchronous | Usually timely with occasional long delays | Matches real systems and is what most protocols assume |

A famous 1985 result by Fischer and Lynch and Paterson showed that in a fully asynchronous system no deterministic algorithm can always reach agreement if even one node may crash. Practical protocols such as Raft get around this by assuming partial synchrony and using timeouts.

---

## 11. Core Building Blocks

Most distributed systems are built from the same handful of ideas.

| Building Block | Problem It Solves | Topic to Read |
|---|---|---|
| Replication | Keeping copies so data survives failures and reads scale | Data Durability and Replication |
| Partitioning | Splitting data so no machine holds everything | Sharding |
| Consensus | Agreeing on a leader or a value despite failures | Consensus Algorithms Overview |
| Failure detection | Noticing when a node is gone | Heartbeats |
| Idempotent retries | Recovering safely from lost messages | Idempotency |
| Asynchronous messaging | Decoupling services and smoothing load | Message Queues |
| Gossip | Spreading state across many nodes without a centre | Gossip Protocol |

---

## 12. Latency Is Physics

Distance adds delay that no amount of money removes. Light in fibre covers roughly 200 km per millisecond. Real routes are longer than straight lines and add equipment delays.

| Path | Rough Round Trip |
|---|---|
| Two servers in the same data centre | About 0.5 ms |
| Mumbai to Delhi | About 25 to 35 ms |
| Mumbai to Singapore | About 60 ms |
| Mumbai to the US east coast | About 190 ms or more |

A design that makes five sequential calls across regions spends close to a second just waiting. Keep chatty components close together and replicate data near users when latency matters.

---

## 13. Seeing Inside the System

Debugging one program means reading one log. Debugging a distributed system means following one request across many machines. Give every request a correlation ID and pass it along on every call. Collect logs and metrics and traces in one place. The **Distributed Tracing** and **Correlation IDs** topics show how. Without them a slow page becomes a hunt across a dozen servers.

### 13.1 When Not to Distribute

One modern server with dozens of cores and hundreds of GB of memory can serve a large business. A well built monolith with one database and a replica is simpler to run and debug. Distribute when a real limit forces it such as traffic beyond one machine or an availability target one machine cannot meet. Do not distribute just to copy what large companies run.

---

## 14. A Worked Example

The Ajmer portal moves from one server to many. Assume each app server is up 99.5% of the time and failures are independent.

> 💡 **Dry Run**
> 
> - **Capacity:** one app server handles about 2,000 requests per second. Results day needs 20,000 so at least 10 servers plus spares. The team runs 12.
> - **Failures become normal:** the chance that all 12 servers are up at once is 0.995 to the power 12 which is about 94%. So about 6% of the time at least one server is down.
> - **But the service stays up:** with health checks the load balancer stops sending traffic to a failed server. 11 servers still carry 22,000 requests of capacity each second.
> - **Database:** a primary with a replica. If both are up 99.5% independently the chance that both are down together is 0.005 × 0.005 which is 0.0025%.
> - **New risks:** a 40 second network blip on one server causes errors for the requests it was serving. Retries with request IDs turn most of those into successes.
> - **Payments:** rechecking payments use idempotency keys so a timeout followed by a retry never charges twice.

| Measure | One Server | Distributed Setup |
|---|---|---|
| Peak capacity | About 2,000 per second | About 24,000 per second |
| Chance some machine is down | 0.5% | About 6% |
| Chance the whole site is down | 0.5% | Far lower with health checks and spares |
| New problems | None | Partial failures and timeouts and coordination |

This trade is the heart of distributed systems. Individual failures happen more often because there are more parts. The system as a whole becomes far more available because no single part is essential.

---

## 15. Common Mistakes

Newcomers to distributed systems repeat a few errors.

- **Treating remote calls like local ones:** no timeouts and no retries and no plan for lost replies.
- **Retrying without idempotency:** duplicate payments and duplicate orders.
- **Trusting timestamps across machines:** events appear in the wrong order.
- **Ignoring partial failure:** testing only all up and all down and never half working.
- **Distributing too early:** splitting a small app into many services adds failures without real benefit.
- **Chatty cross region calls:** latency adds up to seconds.

---

## 16. Questions Interviewers Ask

These fundamentals underpin almost every system design answer. These answers cover the usual follow ups.

- **What is a distributed system?** Several computers that coordinate over a network by passing messages and appear to users as one system.
- **Why build one?** For scale and availability and lower latency near users and team independence.
- **What makes them hard?** Partial failure and unreliable networks and no shared clock and the need to agree despite failures.
- **How do you handle a timeout?** Treat the outcome as unknown and retry safely with an idempotency key.
- **What is a network partition?** A split where groups of nodes cannot reach each other. The system must choose between consistency and availability.
- **Why not order events by timestamp?** Clocks drift between machines. Use logical clocks or a single ordering point.

> **Golden Rule**
> 
> Assume every message can be lost or delayed or repeated and every machine can fail. Design so the system as a whole keeps working when any one part does not.

---

## 17. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Definition | Many computers coordinating by messages as one system |
| Why | Scale and availability and latency and isolation |
| Fallacies | Eight false assumptions about networks |
| Partial failure | Some parts fail while others run |
| Timeouts | Unknown outcome so retry with idempotency |
| Partitions | Groups cut off from each other and CAP applies |
| Clocks | Drift apart so use logical clocks for order |
| Failure models | Crash and recovery and omission and Byzantine |
| Timing models | Real systems are partially synchronous |
| Building blocks | Replication and partitioning and consensus and failure detection |
| Latency | Physics sets a floor on distance |
| Majorities | 2f + 1 nodes survive f failures |
