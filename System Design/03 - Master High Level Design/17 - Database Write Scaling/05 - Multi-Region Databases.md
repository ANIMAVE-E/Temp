# Multi-Region Databases

*Master High Level Design › Database Write Scaling*

Source: https://algorithmxlr8.io/hld/multi-region-databases

## 1. Introduction

A multi-region database is a database system whose data and query serving capacity are spread across more than one geographic region, rather than living in a single data center or a single cloud availability zone. Instead of every user in the world talking to servers in one place, the system places copies of data, or partitions of data, closer to where the users actually are.

This sounds simple until you consider what "closer" actually costs. Every region you add brings its own set of tradeoffs around consistency, availability, operational complexity, and money. A single-region database is comparatively easy to reason about: one place where writes happen, one place where the source of truth lives. A multi-region database gives up that simplicity in exchange for lower latency, higher availability, and compliance with laws that require certain data to physically stay within certain borders.

> A multi-region database trades a single, simple source of truth for lower latency, higher availability, and legal compliance, at the cost of harder consistency guarantees.

This topic sits at the intersection of distributed systems theory and everyday product engineering. Nearly every large consumer product, from e-commerce platforms to social networks to messaging apps, eventually needs to answer the question of how to serve a global user base without making every request cross an ocean. Understanding the architectures, the failure modes, and the tradeoffs here is one of the most common deep dives in senior system design interviews.

> **Scope**
> 
> This lesson focuses on multi-region relational and NoSQL databases used for application data, not on content delivery networks or static asset replication, though the underlying replication concepts overlap.

---

## 2. Why Go Multi-Region

There are three distinct forces that push a company toward a multi-region database architecture. They are often discussed together, but each one alone can justify the investment, and each one pulls the design in a slightly different direction.

---

### 2.1 Latency for global users

Light in fiber optic cable travels at roughly two thirds the speed of light in a vacuum, which works out to about 200000 kilometers per second. The round trip time between New York and Mumbai, a distance of roughly 12500 kilometers each way, has a physical floor of around 125 milliseconds just for the signal to travel, before any processing happens. In practice, real network round trips over that distance are commonly 180 to 250 milliseconds due to routing, congestion, and protocol overhead.

If every database write for a user in Mumbai has to reach a single database in Virginia, that latency shows up directly in the user experience. A checkout button that takes 300 milliseconds to respond feels sluggish. A chat application where messages take a quarter second to be acknowledged feels laggy. By placing a copy of the data, or a region that owns that data, physically near the user, the round trip drops to single digit or low double digit milliseconds.

---

### 2.2 Disaster recovery and availability

A single region, no matter how well engineered, is a single blast radius. Cloud providers have had entire regions go dark due to power failures, fiber cuts, cooling system failures, and software bugs in their own control planes. If your entire database lives in one region, a regional outage becomes a full outage for your product.

Multi-region deployments let a company survive the loss of an entire region. Traffic can be redirected to a healthy region, and depending on the replication strategy, the failover can happen with little or no data loss. This is often expressed using two metrics: recovery time objective, how long the system is down before service is restored, and recovery point objective, how much data, measured in time, could be lost in a failover.

---

### 2.3 Regulatory data residency

Many jurisdictions have laws that require certain categories of data about their citizens to be stored, and sometimes processed, within that country or economic bloc. The European Union General Data Protection Regulation influences where personal data of EU citizens can live. Countries such as India, Russia, and China have their own data localization rules for financial and personal data. A company that wants to operate in these markets often has no choice but to run a database presence physically inside that region.

- Latency reduction for users far from the primary data center
- Business continuity if a single region fails
- Legal requirements to keep certain data within a country or region
- Reduced load on any single region during peak traffic events

![Primary region failing and a secondary region being promoted to serve traffic during a regional outage](../images/multi-region-databases/1785396523735-627467999.png)

---

## 3. Core Challenges

Spreading a database across regions does not just multiply the engineering work by the number of regions. It introduces qualitatively new problems that do not exist when everything lives in one place. Three of these dominate almost every design discussion.

---

### 3.1 Network latency between regions

Within a single data center, servers talk to each other in well under a millisecond. Between regions on different continents, that number jumps to somewhere between 50 and 300 milliseconds depending on distance and the quality of the network path. Any protocol that requires a round trip between regions before it can proceed, such as a synchronous consensus vote, pays that cost on every operation.

This matters enormously for replication. If a database tries to confirm a write with a majority of nodes spread across three continents before acknowledging it to the client, every single write inherits the slowest cross-region round trip in that quorum. Designers spend a great deal of effort deciding which operations are allowed to be slow and cross-region, and which must stay fast and local.

---

### 3.2 Consistency versus availability, the CAP theorem in practice

The CAP theorem states that during a network partition, a distributed system must choose between consistency, meaning every read sees the latest write, and availability, meaning every request gets a response even if that response might be based on stale data. In a multi-region setup, network partitions between regions are not a rare edge case, they are a routine operational fact. Cross-region links do occasionally drop or degrade.

A multi-region database therefore has to make a deliberate, upfront choice about what happens when the link between regions is slow or unavailable. Does the system pause writes in the disconnected region until the link is restored, favoring consistency, or does it keep accepting writes locally and reconcile later, favoring availability? Neither answer is universally correct, it depends entirely on what the data represents.

> CAP is not a theoretical curiosity for multi-region systems, it is a decision the architecture makes explicitly, on every partition event, whether the team thinks about it or not.

---

### 3.3 Conflict resolution for multi-region writes

If more than one region is allowed to accept writes for the same piece of data, two users in different regions can update the same row at nearly the same time, before either region has heard about the other update. When the regions eventually synchronize, the system must decide which write wins, or how to merge them. This is the conflict resolution problem, and it has no perfect general solution, only tradeoffs suited to different kinds of data.

![Two regions accepting writes to the same record at the same time, producing a conflict that must be resolved](../images/multi-region-databases/1785396523735-36488303.png)

> **Rule of thumb**
> 
> The harder a piece of data is to correct after the fact, such as a payment, the more it benefits from strong consistency even at the cost of latency. The more forgiving it is to correct later, such as a display name, the more it can tolerate an available, eventually consistent design.

---

## 4. Common Architectures

Three architectural patterns cover the large majority of multi-region database designs in production today. They differ mainly in where writes are allowed to happen and how ownership of data is divided.

---

### 4.1 Single leader with regional read replicas

In this pattern, one region is designated the leader and is the only place that accepts writes. Every other region runs one or more follower replicas that continuously receive a stream of changes from the leader and apply them locally. Reads that can tolerate slightly stale data are served from the local follower, which is fast because it never leaves the region. Writes are sent across the network to the leader region, which is slow for users far from the leader, but simple to reason about because there is exactly one place where the truth lives.

- All writes funnel through a single leader region
- Followers in other regions replicate asynchronously or semi-synchronously
- Local reads are fast, writes from distant regions are slow
- Conflict resolution is unnecessary because there is only one writer

![A single leader region accepting all writes while follower regions replicate the data and serve local reads](../images/multi-region-databases/1785284876323-535565378.png)

This pattern is the default starting point for most companies expanding globally, because it preserves nearly all the simplicity of a single-region database. Systems like a traditional PostgreSQL primary with read replicas in other regions, or Amazon Aurora Global Database, follow this shape.

---

### 4.2 Multi leader with conflict resolution

Here, more than one region can accept writes for the same data set. Each region has its own leader, and the leaders replicate changes to each other, usually asynchronously. This removes the cross-region latency penalty on writes, since a user always writes to their nearest region, but it reintroduces the conflict problem described earlier, because two leaders can both accept a write to the same record before either knows about the other one.

- Every region has its own leader that accepts local writes
- Leaders exchange changes with each other asynchronously
- Write latency is low everywhere, since writes never leave the region
- Requires an explicit conflict resolution strategy for concurrent updates

Systems like CockroachDB in certain configurations, Cassandra with multiple data centers, and custom active-active setups on top of MySQL or PostgreSQL fall into this category. The operational cost is real: teams need monitoring for conflict rates, tooling to inspect and, when needed, manually resolve disputed writes, and careful schema design that minimizes the chance of conflicting updates in the first place.

---

### 4.3 Geo-partitioned data, each region owns its shard

Instead of replicating the same data everywhere, this pattern splits the data itself by geography. A user account created in Singapore lives, primarily and permanently, in the Asia region. A user account created in Germany lives in the Europe region. Each region is the single leader for its own slice of data, and there is little or no need to replicate that data to other regions unless disaster recovery requires it.

![Each region owning a distinct partition of user data based on where that user is located](../images/multi-region-databases/1785284877893-374710252.png)

This is a natural fit whenever regulatory residency requirements exist, since the data for European users truly never has to leave Europe. It also sidesteps the conflict resolution problem for most operations, because a given piece of data only has one legitimate writer region. The cost shows up when a user travels, when a query needs to join across regions, such as a global leaderboard or a cross-border payment, or when the business wants a single global view of all data for analytics.

---

### 4.4 Comparing the three patterns

| Architecture | Write latency | Conflict handling | Best fit |
|---|---|---|---|
| Single leader with regional replicas | High for distant regions, low for the leader region | Not needed, one writer only | Read-heavy global apps, small teams, simplicity matters most |
| Multi leader, active in every region | Low everywhere | Required, ongoing operational cost | Write-heavy apps needing low latency in every region |
| Geo-partitioned by region | Low within the owning region | Rare, mostly avoided by design | Data residency requirements, clearly regional user bases |

| Pros | Cons |
|---|---|
| Single leader is simple to operate and reason about | Single leader punishes distant writers with high latency |
| Multi leader gives every region low write latency | Multi leader needs ongoing conflict resolution and monitoring |
| Geo-partitioning satisfies data residency with little extra work | Geo-partitioning struggles with cross-region queries and traveling users |

---

## 5. Conflict Resolution Strategies

Once a design allows more than one region to write the same data, some deterministic rule has to decide what happens when two writes to the same record disagree. These strategies range from simple heuristics to careful application-level design.

---

### 5.1 Last write wins

Every write carries a timestamp, and when a conflict is detected, the write with the later timestamp is kept, and the earlier one is discarded. This is easy to implement and understand, but it silently loses data. If two users each add an item to a shopping cart at nearly the same time from different regions, and the system treats the whole cart object as one row, last write wins can quietly drop one of those additions.

**javascript**

```javascript
function resolveConflict(writeA, writeB) {
  if (writeA.timestamp >= writeB.timestamp) {
    return writeA;
  }
  return writeB;
}
// writeA and writeB carry a region-tagged, clock-synchronized timestamp
// the loser is discarded entirely, its update is gone
```

> **Clock caveat**
> 
> Last write wins depends on clocks across regions being reasonably synchronized. Systems like Google Spanner invest heavily in specialized hardware clocks and a TrueTime API specifically to make timestamp-based ordering trustworthy across regions.

---

### 5.2 Application-level merge

Instead of picking one write and discarding the other, the application defines a merge function that combines both. A shopping cart can be merged by taking the union of items added in both regions. A counter, such as a like count, can be merged by summing the deltas rather than overwriting the total. This preserves more user intent but requires the data model to be designed with merging in mind from the start.

---

### 5.3 Conflict-free replicated data types

Conflict-free replicated data types, commonly abbreviated as CRDTs, are data structures mathematically designed so that concurrent updates always merge into the same final result, regardless of the order they are applied in. A grow-only counter, a last-writer-wins register, and an observed-remove set are common examples. CRDTs remove the need for an ad hoc merge function because the merge behavior is baked into the data structure itself.

- Grow-only counter, values only increase, merges by taking the maximum per region
- Last-writer-wins register, a single value field, merges by timestamp
- Observed-remove set, a collection where adds and removes both merge safely

---

### 5.4 Route by owner, avoid the conflict entirely

The simplest conflict resolution strategy is to make conflicts structurally rare. If every user is deterministically routed to write to the region that currently owns their data, whether through geo-partitioning or through a sticky session, two regions almost never contend for the same row. This does not eliminate conflicts entirely, since a user might move, or a failover might momentarily confuse ownership, but it reduces the frequency dramatically.

---

## 6. Replication Lag and Its Implications

Replication lag is the delay between a write being committed in the leader region and that same write becoming visible in a follower region. In cross-region replication, this lag is rarely zero. It is shaped directly by the network round trip time between regions, plus however long the follower takes to apply the change once it arrives.

For a leader in Virginia and a follower in Singapore, a round trip of roughly 220 milliseconds sets a rough floor on how quickly that follower can be caught up under ideal conditions. Under load, lag can stretch to seconds, and during network issues or follower overload, it has been known to stretch to minutes in poorly monitored systems.

![A write committing at the primary region, a replication lag window passing, and a follower serving a stale read before it catches up](../images/multi-region-databases/1785284879449-190693009.png)

---

### 6.1 Read-your-writes consistency

A common and jarring symptom of replication lag is a user submitting a change, such as updating their profile photo, and then immediately reloading the page to find their old photo still showing, because the read was served from a follower that had not yet caught up. This breaks a very basic user expectation, that you should always be able to see your own most recent action.

Common fixes include routing a user's reads to the same region their write went to for a short window after the write, tagging reads with a minimum acceptable replication position and waiting for the follower to reach it, or simply reading from the leader for a small set of sensitive operations right after a write.

---

### 6.2 Monotonic reads

Another subtle bug appears when a user issues two reads in a row that happen to land on two different followers with different amounts of lag. The second read can appear to go backward in time relative to the first, showing older data than the read that came before it. Pinning a user's session to a single follower for the duration of that session is a common way to prevent this.

---

### 6.3 Measuring and alerting on lag

- Track replication lag in seconds per follower region, not just an average across all regions
- Alert when lag crosses a threshold that would visibly affect users, commonly a few seconds
- Distinguish network-caused lag from follower CPU or disk saturation, they need different fixes
- Test failover regularly, a follower that has silently fallen far behind makes a poor failover target

---

## 7. Worked Example, a Global E-commerce Platform

Consider a company running an online marketplace with meaningful user bases in the United States, Europe, and Asia. Product catalog browsing, cart management, checkout, and order history all need a database strategy, and it turns out different parts of this system call for different multi-region choices.

---

### 7.1 Product catalog, read-heavy and slow-changing

The product catalog changes relatively rarely compared to how often it is read. A single leader in the US, with read replicas in Europe and Asia, works well here. Sellers update listings against the US leader, which is an acceptable latency cost since listing updates are not time-critical, while the overwhelming majority of browsing traffic reads from a nearby, fast, local replica.

---

### 7.2 Shopping cart, write-heavy and user-local

A shopping cart belongs to one user, is written to frequently during a session, and is almost never accessed by anyone other than that one user. This is a strong candidate for geo-partitioning by user home region, so a user in Berlin always writes their cart to the Europe region with low latency, and there is essentially no cross-region conflict to resolve, since no other region ever writes that same cart.

---

### 7.3 Checkout and payment, correctness over speed

The moment a user checks out, correctness becomes far more important than shaving off a few milliseconds. Double-charging a customer, or losing a payment record, is a serious problem, while an extra 100 milliseconds during checkout is a minor one. Many companies route payment writes to a single strongly consistent region, or use a globally consistent database like Google Spanner or CockroachDB configured for strong consistency, specifically for this part of the flow, accepting the latency cost for the correctness guarantee.

> 🧪 **A concrete conflict scenario**
> 
> A user in Tokyo adds a jacket to their cart on a phone, then opens the same account on a laptop while traveling in San Francisco a few hours later, before the Tokyo write has replicated. If the cart data is geo-partitioned by the account's home region in Asia, the laptop request in San Francisco is routed back to Asia rather than writing locally, so there is no conflict, only a small added latency for that one request while traveling.

---

### 7.4 Order history, append-mostly and globally visible

Past orders are written once at checkout time and then read many times, sometimes from a different region than where the order was placed, for example if the user travels and checks their order status abroad. This data can replicate from the region where the order was placed out to all other regions asynchronously, since a short delay in a new order appearing in the history view in a distant region is a minor inconvenience rather than a correctness problem.

![A user request being routed by latency to the nearest healthy region among Asia, Europe, and the US](../images/multi-region-databases/1785396523736-553366201.png)

---

### 7.5 Putting it together

| Data | Strategy | Reasoning |
|---|---|---|
| Product catalog | Single leader with replicas | Read-heavy, writes are infrequent and not time-critical |
| Shopping cart | Geo-partitioned by user region | Write-heavy, owned by exactly one user, low conflict risk |
| Checkout and payment | Single strongly consistent region or global consensus database | Correctness matters more than latency |
| Order history | Asynchronous replication to all regions | Append-mostly, tolerant of brief staleness |

This example illustrates a broader lesson: a real system rarely picks one multi-region architecture for the whole database. Different data has different consistency needs, and mature systems mix single leader, multi leader, and geo-partitioned patterns across different tables or services within the same product.

---

## 8. Trade-offs

Every multi-region decision is really a series of smaller decisions about what to optimize for at the cost of something else. Being explicit about these tradeoffs, rather than discovering them in production, is what separates a resilient design from a fragile one.

---

### 8.1 Latency versus consistency

Strong consistency across regions generally requires a round trip to reach agreement before a write is acknowledged, which directly adds cross-region latency to every write. Weaker consistency lets writes complete locally and propagate later, which is fast, but opens the door to stale reads and conflicts. There is no way to get the low latency of local writes and the certainty of strong global consistency at the same time, this is a direct consequence of the physical speed of light combined with the CAP theorem.

---

### 8.2 Operational complexity versus user experience

Multi leader and geo-partitioned architectures deliver a noticeably better experience to users far from a single primary region, but they multiply the number of things that can go wrong. More regions means more monitoring dashboards, more failure modes to test, more subtle bugs around conflict resolution and clock skew, and a steeper on-call learning curve for engineers.

---

### 8.3 Cost

Running full database capacity in three or more regions, rather than one region plus lightweight replicas, roughly multiplies infrastructure cost by the number of active regions. Cross-region data transfer itself is billed by cloud providers and can become a meaningful line item at scale. Companies weigh this against the revenue and retention gained from better latency and availability in each market.

| Pros | Cons |
|---|---|
| Lower latency for users far from a single central region | Higher infrastructure and data transfer cost |
| Higher availability during regional outages | More complex failure modes and harder debugging |
| Compliance with data residency laws unlocks new markets | Conflict resolution and clock synchronization become real engineering problems |

---

## 9. How This Surfaces in System Design Interviews

Multi-region database design rarely appears as the entire question in an interview, it more often appears as a follow-up once the candidate has already designed a working single-region system. The interviewer wants to see whether the candidate understands that scaling globally is not just adding more servers, it is a set of consistency and ownership decisions.

---

### 9.1 Questions to expect

- How would you serve users in Europe and Asia with low latency if your primary database is in the US
- What happens to a write if the region a user is connected to goes down
- How do you handle two writes to the same record arriving in different regions at nearly the same time
- Which parts of this system need strong consistency, and which can tolerate eventual consistency
- How would data residency requirements in the European Union change your design

---

### 9.2 What strong answers do

Strong candidates do not reach for a single architecture and apply it everywhere. They separate the data model into pieces, identify which pieces are read-heavy versus write-heavy, which pieces are owned by a single user versus shared globally, and which pieces have strict correctness requirements versus tolerant ones, and then propose a different strategy for each, similar to the worked example above.

Strong candidates also proactively mention replication lag and its user-facing symptoms, such as a user not seeing their own recent write, rather than waiting to be asked. Mentioning concrete numbers, such as typical cross-region round trip times, and naming real systems, such as Spanner's use of synchronized clocks or Cassandra's multi-datacenter replication, signals depth beyond a purely theoretical understanding.

> **Common trap**
> 
> Proposing a single multi leader architecture for the entire database without acknowledging that it requires conflict resolution is a common way candidates lose points, because it signals they have not thought through what happens when two regions disagree.

---

## 10. Summary

Multi-region databases exist to solve three real problems: latency for a global user base, survival of a regional outage, and compliance with data residency law. Solving these problems means confronting network latency between continents, the CAP theorem tradeoff between consistency and availability during a partition, and the conflict resolution problem whenever more than one region is allowed to write the same data.

Three architectural patterns cover most real designs: single leader with regional replicas for simplicity and read-heavy workloads, multi leader for low write latency everywhere at the cost of conflict handling, and geo-partitioning by region for data residency and naturally regional data. Replication lag is an unavoidable side effect of cross-region replication and shows up to users as stale reads or writes that seem to vanish, both of which have known mitigations.

The strongest designs do not choose one pattern for an entire system. They map each category of data to the pattern that fits its access pattern and correctness requirements, exactly as a global e-commerce platform might use a single leader for its catalog, geo-partitioning for carts, a strongly consistent region for payments, and asynchronous replication for order history.

> There is no universally correct multi-region architecture, only the right tradeoff for a specific piece of data and a specific business requirement.
