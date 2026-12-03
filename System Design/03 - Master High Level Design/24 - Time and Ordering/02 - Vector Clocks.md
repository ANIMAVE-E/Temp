# Vector Clocks

*Master High Level Design › Time and Ordering*

Source: https://algorithmxlr8.io/hld/vector-clocks

Picture two friends editing the same shared shopping list from two different phones, in two different cities, on two different WiFi networks.

Both of them add an item at almost the same moment. Neither phone has any idea the other one just wrote something. Now the list has two versions floating around, and somebody has to answer a simple sounding question. Did my edit come after yours, or were we just typing at the exact same time without knowing it?

That is the exact problem distributed systems run into constantly, except instead of two phones it is database replicas scattered across data centers, and instead of a shopping list it is your shopping cart, your bank balance, or a shared document.

> A vector clock is a small piece of bookkeeping that lets every node in a distributed system answer that question honestly: did this event happen before that one, after it, or do we genuinely not know.

---

## 1. Introduction

---

### 1.1 The Problem: Ordering Events Without a Shared Clock

In a single process, ordering events is trivial. One instruction runs after another, and you can just look at a line number or a timestamp from one clock to know what happened first.

Distributed systems do not get that luxury. Every node has its own clock, its own memory, and its own view of the world. Two nodes can generate events that, from the outside, look like they happened at the same instant, and there is no single authority sitting above the system with a stopwatch.

- **Replication conflicts** two replicas accept writes to the same key while partitioned from each other, and later need to figure out which write should win, or whether both should be kept.
- **Debugging** when something goes wrong across five services, you need to reconstruct the true order of events, not just what each server logged locally.
- **Causal consistency** a reply to a message should never appear to have happened before the message itself, even if the servers involved disagree on wall clock time.

---

### 1.2 Why Physical Clocks Fall Short

The obvious fix sounds simple: stamp every event with the wall clock time and compare the numbers. It falls apart fast.

Clocks on different machines drift. NTP sync helps but never guarantees perfect agreement, and network delay means a message can arrive before its timestamp would suggest it was even sent. Two events on two different machines can carry timestamps that are milliseconds apart in either direction, and you still would not know which one actually happened first, or whether they were related at all.

![Node A and Node B showing different physical clock readings feeding into the same unanswered question of which event came first](../images/vector-clocks/1785286941973-24389512.png)

> **The core issue**
> 
> Physical time answers "what time was it here" but distributed systems need to answer "what did this node know about, before it did this". Those are different questions, and physical clocks were never built to answer the second one.

---

## 2. Lamport Timestamps, The First Attempt

---

### 2.1 How Lamport Timestamps Work

Before vector clocks, Leslie Lamport proposed a much simpler fix: forget wall clocks entirely and use a logical counter instead.

1. Every node keeps a single integer counter, starting at zero.
2. Before a local event, the node increments its own counter by one.
3. When sending a message, the node attaches its current counter value.
4. When receiving a message, the node sets its counter to the maximum of its own value and the received value, then increments by one more.

![A single Lamport counter incrementing on a local event and again after receiving a message from another node](../images/vector-clocks/1785396524934-596282226.png)

This guarantees one useful property. If event X happened before event Y in a way that could have causally influenced it, X gets a smaller number than Y. That is genuinely useful, and it costs almost nothing to implement: one integer per node, one comparison.

---

### 2.2 What Lamport Timestamps Cannot Tell You

Here is the catch. Lamport timestamps guarantee that causal order implies a smaller number, but they do not guarantee the reverse. Two completely unrelated events on two different nodes can end up with the exact same counter value, or with values in either order, and a single integer gives you no way to tell whether they were actually related or just happened to land on similar numbers.

![Node A and Node B each producing an event with the identical Lamport value, leaving it unclear which happened first or whether they were even related](../images/vector-clocks/1785286946692-27476334.png)

This matters a lot in practice. Imagine two replicas of a key value store both accept a write while network partitioned from each other. Their Lamport numbers might look completely ordered, and you would have no reliable way to detect that these were actually concurrent, conflicting writes rather than one legitimately overwriting the other.

> **The gap Lamport leaves open**
> 
> A single number can tell you "this could not have influenced that", but it cannot tell you "these two things definitely never saw each other". Vector clocks close exactly that gap.

---

## 3. Vector Clocks

---

### 3.1 The Data Structure

A vector clock swaps the single integer for a vector, one counter slot per node in the system. If your system has three nodes, A, B and C, every event carries a triple like [2, 0, 1], meaning node A has seen two of its own events, node B zero, and node C one, as far as the node holding this vector currently knows.

![A vector clock as one shared structure holding a separate counter slot for node A, node B and node C](../images/vector-clocks/1785286948621-209659816.png)

Each node owns exactly one slot in the vector, the one at its own index, and only that node is allowed to increment that slot. Every other slot in a node's local vector is really just its best current knowledge of what the other nodes have done, learned secondhand through messages.

| Field | Meaning |
|---|---|
| Vector length | Equal to the number of nodes participating in the system |
| Slot at your own index | Your own local event counter, only you increment it |
| Every other slot | Your most recent knowledge of that node's counter, updated when you receive a message from or about it |

---

### 3.2 The Two Rules: Increment and Merge

Vector clocks run on exactly two rules, and that simplicity is the whole point.

1. **Increment on your own event** whenever a node does something locally, a write, a send, anything worth recording, it bumps its own slot in the vector by one. Nobody else touches that slot, ever.
2. **Merge on receipt** whenever a node receives a message carrying a vector clock, it takes the elementwise maximum between its own vector and the incoming one, slot by slot, then increments its own slot by one for the receive event itself.

![Node A incrementing its own slot from one to two while Node B independently increments its own separate slot from one to two](../images/vector-clocks/1785286950443-675991729.png)

That second rule, elementwise max, is doing all the real work here. It means whatever the receiving node now knows is at least as up to date as both what it knew before and what the sender knew when it sent the message. Nothing gets lost, and nothing gets double counted.

![A sender node passing its vector clock in a message and the receiver merging it in with its own vector using elementwise maximum](../images/vector-clocks/1785286952363-222012118.png)

**javascript**

```javascript
// A owns slot 0, B owns slot 1, C owns slot 2
// Node A does a local write
A.clock = [2, 1, 0]  // A increments its own slot

// A sends a message to B, attaching [2, 1, 0]
// B currently holds [0, 3, 0]
B.clock = elementwiseMax([0, 3, 0], [2, 1, 0]) // -> [2, 3, 0]
B.clock[1] += 1 // B increments its own slot for the receive event
// B.clock is now [2, 4, 0]
```

> **Why increment on receive too**
> 
> The receive itself is an event in B's own history. If B skipped incrementing its own slot here, a later message from B would understate how much B has actually processed.

---

### 3.3 Comparing Two Vector Clocks

The entire reason vector clocks exist is this comparison. Given two vectors, you want to know one of three things: did the first happen before the second, did the second happen before the first, or were they concurrent, meaning neither node knew about the other's event.

1. Vector V1 happens before V2 if every slot in V1 is less than or equal to the matching slot in V2, and at least one slot is strictly smaller.
2. V2 happens before V1 if the same holds in reverse.
3. If neither condition holds, meaning some slots in V1 are bigger and some slots in V2 are bigger, the two events are concurrent. Neither one could have known about the other.

![Vector one,two,zero compared against vector one,three,zero, showing every slot less than or equal, meaning the first happens before the second](../images/vector-clocks/1785396524935-985386220.png)

![Vector two,one,zero compared against vector one,two,zero, where neither vector dominates the other, so they are flagged as concurrent](../images/vector-clocks/1785396524935-505763995.png)

| Comparison result | What it means |
|---|---|
| V1 before V2 | Every slot of V1 is less than or equal to V2, with at least one strictly smaller. V1's event causally precedes V2's. |
| V2 before V1 | Same rule, reversed. V2's event causally precedes V1's. |
| Concurrent | Some slots favor V1, others favor V2. Neither node saw the other's update. This is your conflict signal. |

> **This is the payoff**
> 
> Concurrent is not an error state to fix in the comparison logic itself. It is genuinely useful information: the system is telling you two writes happened without either side knowing about the other, and something upstream, your application or your storage layer, needs to decide what to do about it.

---

## 4. A Worked Example

---

### 4.1 Three Nodes, One Timeline

Say you have three replicas, A, B and C, each owning one slot in a three element vector, in that order.

1. A writes locally. A was at [0,0,0], now it is at [1,0,0].
2. A sends a replication message to B, carrying [1,0,0].
3. B merges: its own [0,0,0] combined with [1,0,0] gives [1,0,0], then B increments its own slot for the receive, landing on [1,1,0].
4. B writes locally on top of that. B increments again to [1,2,0].
5. B forwards its state to C, carrying [1,2,0].
6. C merges: [0,0,0] combined with [1,2,0] gives [1,2,0], then C increments for the receive, landing on [1,2,1].

![Node A writing, forwarding to Node B, Node B forwarding to Node C, with the vector growing at each hop and Node A later seeing the fully merged state](../images/vector-clocks/1785286959016-197771889.png)

Now suppose, at the same moment B was writing locally, A also made a second independent write without hearing from B first. A would move from [1,0,0] to [2,0,0]. Compare that against B's [1,2,0]: A's second slot is 0, B's second slot is 2, but A's first slot is 2 while B's first slot is only 1. Neither vector dominates the other. That is a concurrent write, caught cleanly, with no wall clock involved anywhere in the calculation.

---

## 5. Real World Usage

---

### 5.1 Dynamo Style Stores and Conflict Detection

Amazon's Dynamo paper is the reason vector clocks became a mainstream distributed systems tool rather than a theory curiosity. Dynamo style stores favor availability over strict consistency: a write can succeed even if only some replicas are reachable, which means the same key can genuinely receive two different writes on two different replicas before either replica hears about the other.

![A client writing to two replicas that each accept a different version, producing sibling versions stored under the same key](../images/vector-clocks/1785286961793-783568730.png)

Instead of silently picking a winner, and losing data, the store attaches a vector clock to every version of the object. When a read comes back with multiple versions whose vector clocks are concurrent, the store hands all of them back to the caller rather than guessing.

---

### 5.2 Riak and Sibling Resolution

Riak, which is directly modeled on the Dynamo paper, calls these concurrent versions siblings. If you write to Riak without first reading the current vector clock, Riak has no basis to determine if your write supersedes the existing value or conflicts with it, so it just keeps both.

![A client reading a key and getting back two sibling versions, then merging them in the application before writing back one resolved value](../images/vector-clocks/1785286963616-136083823.png)

1. Read the key first, get back the current value along with its vector clock.
2. Make your change locally.
3. Write back your new value along with the vector clock you just read, so the store knows what you were building on top of.
4. If someone else wrote concurrently in the meantime, you get siblings back on the next read, and your application decides how to merge them, whether that means a simple last write wins rule, or something smarter like merging a shopping cart's contents together.

> **The application still has to decide**
> 
> Vector clocks tell you a conflict exists. They deliberately do not tell you how to resolve it, because that is a business logic decision. Merging two shopping carts is different from merging two counter increments, and the store cannot know which one you need.

---

## 6. The Cost of Vector Clocks

---

### 6.1 Vector Size Grows With Node Count

Nothing here is free. A vector clock needs one slot per participating node, so the vector grows linearly with the size of your cluster. In a system with three nodes that is trivial. In a system with thousands of client devices, each potentially acting as a writer, that vector can balloon into something genuinely expensive to store and transmit on every single object.

Dynamo's own paper flags this directly: in practice, vectors were observed growing unbounded in some deployments, because nodes that had written once and then disappeared kept their slot forever, with nobody around to prune it.

---

### 6.2 Pruning and Practical Workarounds

- **Truncate old entries** drop the oldest, least recently updated slots once the vector passes a size threshold, accepting a small risk of losing precision for very stale nodes.
- **Use client IDs instead of node IDs** Dynamo actually keys vector clock slots by the coordinating node that handled a write, not by every client, which keeps the vector bounded by cluster size rather than client count.
- **Dotted version vectors** a refinement that tracks exactly which write produced which slot update, avoiding some of the sibling explosion that plain vector clocks can cause under heavy concurrent writes to the same key.

> **A practical rule of thumb**
> 
> Vector clocks work great for cluster to cluster or replica to replica coordination where the participant count is small and mostly stable. They get painful fast once every mobile client is a potential writer with its own slot.

---

## 7. Implementation

---

### 7.1 A Minimal Vector Clock in Code

None of this needs a library. Here is a working vector clock in plain JavaScript, using a map keyed by node id so the vector does not need a fixed size known in advance.

**javascript**

```javascript
class VectorClock {
  constructor(nodeId, initial = {}) {
    this.nodeId = nodeId;
    this.counters = { ...initial }; // e.g. { A: 2, B: 1, C: 0 }
  }

  // Rule 1: bump your own slot on any local event
  tick() {
    this.counters[this.nodeId] = (this.counters[this.nodeId] || 0) + 1;
    return { ...this.counters };
  }

  // Rule 2: elementwise max on receipt, then tick your own slot
  merge(incoming) {
    const allNodes = new Set([...Object.keys(this.counters), ...Object.keys(incoming)]);
    for (const node of allNodes) {
      this.counters[node] = Math.max(this.counters[node] || 0, incoming[node] || 0);
    }
    this.tick();
    return { ...this.counters };
  }

  // Compare against another vector: 'before', 'after', 'equal' or 'concurrent'
  compareTo(other) {
    const allNodes = new Set([...Object.keys(this.counters), ...Object.keys(other)]);
    let selfSmallerSomewhere = false;
    let otherSmallerSomewhere = false;

    for (const node of allNodes) {
      const a = this.counters[node] || 0;
      const b = other[node] || 0;
      if (a < b) selfSmallerSomewhere = true;
      if (a > b) otherSmallerSomewhere = true;
    }

    if (!selfSmallerSomewhere && !otherSmallerSomewhere) return 'equal';
    if (selfSmallerSomewhere && !otherSmallerSomewhere) return 'before';
    if (!selfSmallerSomewhere && otherSmallerSomewhere) return 'after';
    return 'concurrent';
  }
}

// Usage
const a = new VectorClock('A');
a.tick(); // A: { A: 1 }
const b = new VectorClock('B');
b.tick(); // B: { B: 1 }

b.merge(a.counters); // B: { A: 1, B: 2 }
console.log(a.compareTo(b.counters)); // 'before'
```

> **Watch the node id keying**
> 
> Using a map keyed by node id instead of a fixed size array means new nodes can join the cluster without every existing vector needing to be reshaped up front. Missing keys are just treated as zero.

---

## 8. The Interview Angle

---

### 8.1 How This Comes Up in System Design Interviews

Vector clocks show up almost exclusively when a design leans on eventual consistency, think a Dynamo style key value store, a shopping cart service, or any multi region setup where you accept writes locally and replicate asynchronously.

1. Interviewers ask "how do you detect two replicas got conflicting writes for the same key" and vector clocks are the textbook answer, right alongside explaining what happens next.
2. A strong answer does not stop at "attach a vector clock". It explains what happens when a conflict is found, do you keep both versions as siblings, do you merge them in the app, do you fall back to last write wins for low stakes fields.
3. Bring up the cost tradeoff unprompted. Mentioning that vector size grows with writer count, and that Dynamo mitigates this by keying on coordinating nodes rather than clients, signals you understand this is an engineering tradeoff, not a free lunch.
4. Know the one line difference from Lamport timestamps: Lamport orders events with one number but cannot reliably detect concurrency, vector clocks can.

> **A common follow up question**
> 
> Interviewers often ask what you would do instead at massive scale with millions of writers. The honest answer is that plain vector clocks stop being practical there, and you would look at bounded structures like dotted version vectors, or lean on CRDTs that sidestep explicit conflict detection by making merges commutative by construction.

---

## 9. Summary

---

### 9.1 When to Reach for Vector Clocks

Vector clocks earn their keep whenever you have multiple writers that can act independently and later need to reconcile, and you cannot trust wall clock time to tell you what actually happened in what order.

![A decision flow asking whether nodes need to detect concurrent writes, routing to plain timestamps for a single writer, vector clocks for a small cluster, or dotted version vectors and CRDTs for a huge fleet](../images/vector-clocks/1785286965525-977990158.png)

| Pros | Cons |
|---|---|
| Accurately detects true concurrency, not just rough ordering | Vector size grows with the number of writers in the system |
| No dependency on synchronized wall clocks | Every message has to carry the extra vector payload |
| Well proven in production systems like Dynamo and Riak | The application still has to decide how to resolve a detected conflict |

If your system has one writer per key, or you are fine with simple last write wins semantics, you probably do not need this machinery at all. But the moment you are building something like a distributed key value store, a multi region cart service, or anything that has to survive network partitions without silently losing writes, vector clocks are the clean, well understood way to know exactly when two things really did happen independently.
