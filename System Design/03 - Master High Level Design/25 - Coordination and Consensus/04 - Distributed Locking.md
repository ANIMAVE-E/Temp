# Distributed Locking

*Master High Level Design › Coordination and Consensus*

Source: https://algorithmxlr8.io/hld/distributed-locking

Picture a single Node.js server handling a book this seat button. You wrap a mutex around the booking code, and two requests for the same seat can never both get through. One waits, the other proceeds. Clean and simple.

Now picture three copies of that same server running behind a load balancer, because one server was never going to survive a flash sale. Your mutex is still there, but it only knows about the process it lives inside. Server one has no idea what server two is doing. Two customers can book the exact same seat at the exact same moment, one on each server, and your in process mutex happily lets both through.

That is the entire problem in one sentence. A mutex protects a critical section inside one process. The moment your system spans multiple processes, multiple servers, or multiple machines, you need a lock that all of them can see and respect together. That is a distributed lock.

![Two servers each holding their own local mutex both let a booking through, resulting in the same seat being booked twice](../images/distributed-locking/1785304563910-448535962.png)

---

## 1. Introduction

A distributed lock is not a new kind of lock. It is the same old idea, mutual exclusion so only one worker touches a shared resource at a time, except the lock now lives somewhere every worker can reach: a Redis instance, a Zookeeper cluster, a database row, anything all your processes can talk to over the network.

> A distributed lock is a coordination mechanism that lets multiple independent processes agree on who currently owns the right to touch a shared resource, even though none of them share memory.

The moment you run more than one instance of a service, or more than one machine doing background work, you run into situations where only one of these should happen needs to be enforced across process boundaries, not inside one. A few examples that come up constantly:

- Two cron workers on two different machines both wake up at midnight and both try to run the same daily billing job.
- Two API server instances both receive a retried webhook for the same order and both try to charge the customer.
- A pool of workers pulling from a job queue, where the same job accidentally gets picked up twice because a visibility timeout expired too early.
- A scenario where you want exactly one instance of a service doing something, like sending a scheduled digest email.

---

### 1.1 Why An In Process Mutex Is Not Enough

A mutex lives in the memory of one running process. It coordinates threads inside that process, and it has absolutely no way of reaching across the network to tell a mutex on a different machine anything. Two servers are, as far as their mutexes are concerned, two entirely separate universes.

Scale a service horizontally, which is the whole point of running multiple instances, and every guarantee your in process mutex used to give you quietly stops applying the moment two requests land on two different instances at once.

---

### 1.2 What Breaks Without Coordination

Every one of the examples from the introduction breaks if you assume an in process mutex is enough. You need something external that every process can check and agree on. And that something needs a few properties an ordinary mutex never had to worry about, because a mutex never had to think about a process crashing mid critical section while holding the lock forever.

> **The core shift**
> 
> A regular mutex assumes the holder is always reachable and always eventually calls unlock. A distributed lock cannot assume either of those things, because the holder might be a process on a machine that just lost power.

---

## 2. What A Distributed Lock Must Guarantee

Think about handing out the one spare key to a shared office bathroom. If whoever borrows the key never comes back, and there is no spare, everyone else is stuck outside forever. That is exactly the failure mode a naive distributed lock falls into: a worker grabs the lock, crashes before releasing it, and nobody can ever acquire that lock again.

A real distributed lock design has to answer four questions, and the fourth one is where almost every homegrown implementation quietly gets it wrong.

---

### 2.1 Mutual Exclusion

At any given instant, at most one process holds the lock. This is the baseline requirement, the same guarantee a regular mutex gives you, just enforced across the network instead of inside one process.

---

### 2.2 Automatic Release On Crash

If the process holding the lock dies, gets killed by an out of memory reaper, or its host loses power, the lock has to eventually free itself. Nobody is coming to call unlock on behalf of a dead process. This is usually solved with a lease, a time bound expiry attached to the lock, so even a silently dead holder loses the lock automatically once the lease runs out.

![A worker crashes while holding a lock with no expiry set, so the lock is held forever and every other worker is stuck](../images/distributed-locking/1785396030682-467423871.png)

> **Deadlock risk**
> 
> A distributed lock with no expiry is a ticking time bomb. One crashed worker and your entire pipeline is stuck forever, because nothing will ever call unlock. Always attach a TTL or lease to a distributed lock.

---

### 2.3 Fault Tolerance

The lock service itself should survive the failure of a node or two. If your lock lives on a single Redis instance with no replica and that instance goes down, every worker in your fleet is now unable to acquire or release locks, which usually means your whole background processing layer grinds to a halt.

---

### 2.4 Correctness Under Delay

This is the subtle one. A worker can pause for reasons completely outside its control: a garbage collection sweep, the OS scheduler deciding to run something else first, a slow disk write. If that pause lasts long enough for the lock to expire and get handed to someone else, the original worker can wake up still believing it owns the lock.

A correct design has to make sure a late, stale holder cannot cause damage even if it acts like it still owns the lock. Keep this one in mind, it is the whole reason fencing tokens exist, and we will come back to it in detail.

---

## 3. A Simple Distributed Lock With Redis

Say you already run Redis for caching. It turns out Redis gives you almost everything you need for a basic distributed lock in a single command, because SET can be told to only succeed if the key does not already exist, and to expire automatically after a fixed time.

---

### 3.1 The SET NX EX Command

The command is SET lock_key worker_id NX EX 30. Read it piece by piece.

- NX means only set this key if it does not already exist. If another worker already holds the lock, this command simply fails, telling you the lock is taken.
- EX 30 attaches a thirty second expiry to the key. Even if the worker holding it crashes, Redis deletes the key on its own after thirty seconds.
- worker_id as the value matters, it is a unique token identifying who currently owns the lock, and you need it again when releasing.

![Two workers race to run SET NX on Redis, only one gets the lock and the other backs off](../images/distributed-locking/1785304567264-264966543.png)

**text**

```text
# Worker tries to acquire the lock, expires automatically after 30s
SET order:42:lock worker-abc123 NX EX 30

# Redis replies OK only if the key did not already exist
# If someone else holds it, Redis replies nil, meaning acquire failed
```

If the command succeeds, you own the lock and have thirty seconds to do your work before Redis considers it expired. If it fails, someone else got there first, and you back off, maybe retrying after a short random delay.

![Sequence diagram of a worker acquiring a Redis lock with SET NX EX and releasing it with a compare and delete](../images/distributed-locking/1785304568761-802197073.png)

---

### 3.2 Releasing The Lock Safely

You cannot just blindly DEL the key when you finish. Here is the trap. Your worker acquires the lock, gets paused for twenty five seconds by an unlucky GC cycle, wakes up after the lock already expired and was handed to a different worker, then runs DEL anyway, deleting the new owner lock instead of its own. That is a self inflicted split brain bug.

The fix is to only delete the key if the value still matches your own worker id, done atomically with a small Lua script so the check and the delete happen as one indivisible step.

**lua**

```lua
-- Lua script run atomically inside Redis
if redis.call("GET", KEYS[1]) == ARGV[1] then
  return redis.call("DEL", KEYS[1])
else
  return 0
end
-- KEYS[1] = order:42:lock, ARGV[1] = worker-abc123
```

> **Why not just DEL**
> 
> A plain DEL does not check ownership. If your lease already expired and someone else grabbed the lock, a bare DEL from the old holder deletes the new holder lock by mistake. Always compare the token before deleting.

---

## 4. Why Naive Redis Locks Can Fail

Here is a scenario that trips up almost everyone the first time they build this. Worker A acquires the lock with a thirty second expiry and starts processing. Right after, its process pauses for a full forty seconds doing a big garbage collection sweep, or the container gets throttled by the CPU scheduler, or the machine clock quietly jumps forward because of an NTP correction.

While worker A is frozen, its lock silently expires. Worker B comes along, acquires the same lock, and starts processing the same job. Then worker A wakes back up, completely unaware time has passed, and keeps working as if it still owns the lock. Now two workers are touching the same resource at once, the exact failure a lock was supposed to prevent in the first place.

![A worker pauses for a long GC, its lock expires while it is paused, a second worker acquires the lock, and the first worker wakes up still believing it owns it](../images/distributed-locking/1785304570512-794893059.png)

---

### 4.1 The Usual Culprits

- Clock drift: expiry is time based, and clocks across machines are never perfectly in sync, so thirty seconds does not mean the same instant everywhere.
- GC or scheduler pauses: a process can be frozen by its own runtime for longer than the lease, with zero warning.
- Network delays: a slow network can make a worker SET or DEL arrive at Redis much later than the worker thinks it did.

![A lock holder crashes, the TTL timer keeps running, the key expires on its own, and the next worker acquires the lock](../images/distributed-locking/1785396031001-949362480.png)

---

### 4.2 The Redlock Debate

To make single node Redis locks more robust, the Redis community proposed Redlock, which acquires the same lock across several independent Redis nodes and only counts it as acquired if a majority agree, all within a tight time budget. A single node crashing or lagging cannot silently break your lock, because a majority still has to agree.

![A client requests a lock across three independent Redis nodes and a majority of two agreeing counts as the lock being acquired](../images/distributed-locking/1785304573884-205077282.png)

Redlock has been debated heavily by distributed systems folks for years. The short version, without getting lost in the argument: Redlock still fundamentally trusts wall clock timing to decide when a lease is valid, and clocks and pauses are exactly the thing that can betray you. Some engineers consider it good enough for most practical purposes, others argue it does not give you the airtight guarantees a system like Zookeeper does.

> **Practical takeaway**
> 
> You do not need to pick a side in the Redlock debate to build something solid. Know that a single Redis lock is a fast, pragmatic, best effort tool, and if you need a stronger guarantee, either add fencing tokens on top of it, or reach for a consensus backed system like Zookeeper.

---

## 5. Distributed Locking With Zookeeper

Think of a deli counter with a ticket machine. Everyone who walks in takes a numbered ticket, tickets are always handed out in strictly increasing order, and whoever holds the lowest active ticket gets served next. Nobody needs to shout over each other to figure out whose turn it is, the ticket number settles it.

Zookeeper implements a distributed lock using a very similar idea, built out of two primitives it is uniquely good at: sequential nodes and ephemeral nodes.

---

### 5.1 Ephemeral Sequential Nodes

- Sequential means every node you create under a parent path gets an automatically increasing suffix, so the order in which workers showed up is baked into the node name itself.
- Ephemeral means the node only exists while the client session is alive. The moment that client disconnects or crashes, Zookeeper deletes the node for you, no manual cleanup required.

![Three clients each create an ephemeral sequential node under a shared lock path, and the client holding the lowest sequence number owns the lock](../images/distributed-locking/1785304575513-797536482.png)

---

### 5.2 The Acquire Algorithm

**text**

```text
1. Create an ephemeral sequential node under /locks/order-42/lock-
   Zookeeper returns something like /locks/order-42/lock-0000000007

2. List all children under /locks/order-42

3. If your node has the lowest sequence number, you hold the lock

4. Otherwise, watch the node with the next lower sequence number
   When it disappears, released or crashed, re-check step 3
```

Because every worker only watches the node immediately before it in line, you avoid a thundering herd where everyone wakes up and re-checks at once whenever any node changes.

---

### 5.3 Why Ephemeral Nodes Solve The Crash Problem

This is the part that makes Zookeeper locks feel sturdier than a bare Redis SET NX. There is no manual expiry timer to guess at. If a worker holding the lock crashes, or its network connection to Zookeeper drops, Zookeeper own session mechanism notices the client is gone and deletes its ephemeral node immediately. The next worker in line is notified through its watch and takes over.

![A client holding the lock crashes, its Zookeeper session ends, its ephemeral node is deleted automatically, and the next client in the queue is notified](../images/distributed-locking/1785396030679-965343451.png)

> Zookeeper locks trade a bit of setup complexity for a stronger guarantee: cleanup happens because the session is provably gone, not because a timer happened to run out.

---

## 6. Split Brain And Fencing Tokens

Even a well built lock can run into the paused process problem described earlier. Worker A holds the lock, pauses for way too long, the lock expires and worker B takes over, then worker A wakes up and, believing nothing has changed, sends its write to the shared resource anyway. Both the lock system and worker A behaved exactly as designed, and you still get two writers touching the same data.

---

### 6.1 The Paused Process Problem

The fix does not live in the lock itself, it lives in the resource being protected. Every time a worker acquires the lock, hand it a fencing token, a number that only ever increases, say 33, then 34, then 35 for each successive lock holder. The worker includes this token with every write it sends to the protected resource.

![A paused process wakes up late and sends a stale fencing token while a second process has already acquired the lock with a newer token, and the storage layer rejects the stale write](../images/distributed-locking/1785304578576-547298758.png)

---

### 6.2 How A Fencing Token Fixes It

The resource itself, the database, the file store, whatever is being protected, remembers the highest fencing token it has seen so far. If a write comes in with a token lower than the highest one already seen, the resource rejects it outright, no matter how confident the sender is that it still owns the lock.

**javascript**

```javascript
// Storage layer keeps track of the highest fencing token it has accepted
function applyWrite(resourceId, fencingToken, payload) {
  const lastSeenToken = getLastToken(resourceId);
  if (fencingToken <= lastSeenToken) {
    throw new Error('stale fencing token, write rejected');
  }
  setLastToken(resourceId, fencingToken);
  persist(resourceId, payload);
}
```

Notice what this fixes and what it does not. It does not stop the paused worker from waking up and trying to write, it still tries. What it stops is that stale write from actually landing. The responsibility moves from trusting the lock holder to behave, to letting the resource itself be the final judge.

- The lock service hands out a strictly increasing token with every successful acquire.
- Every write to the protected resource must carry the token it was issued.
- The resource compares the incoming token against the highest one it has already accepted.
- Anything older than the highest seen token is rejected, even if the sender genuinely believes it still holds the lock.

---

### 6.3 Where The Token Comes From

A monotonically increasing counter is easy to get from Zookeeper, the sequence number on your ephemeral node already is one. With Redis you can get the same effect using INCR on a dedicated counter key every time the lock is acquired.

> **Not a nice to have**
> 
> This is why fencing tokens are considered the real fix for split brain locking, not an optional extra. A lock alone only tells you who is supposed to be in charge. A fencing token lets the resource enforce that, even when the lock system and the worker disagree about reality.

---

## 7. Worked Example: Two Workers Racing For A Scheduled Job

Say you run a nightly report generation job at 2 AM. You run three worker instances for redundancy, and all three wake up at 2 AM sharp because they all read the same cron schedule. Without coordination, all three would generate and email the same report three times.

---

### 7.1 Without A Lock

> 🧪 **Without a lock**
> 
> Worker A, Worker B, and Worker C all wake up at 2 AM. All three query the jobs table, all three see the report job is due, and all three start generating and sending it. The customer gets the same email three times, and your report generation service does three times the necessary work for nothing.

---

### 7.2 With A Redis Lock In Place

With a distributed lock in place, the flow changes completely.

**javascript**

```javascript
async function runNightlyReport(workerId) {
  const acquired = await redis.set(
    'lock:nightly-report:2026-07-08',
    workerId,
    'NX', 'EX', 120
  );

  if (!acquired) {
    console.log(workerId + ' did not get the lock, skipping');
    return;
  }

  try {
    await generateAndSendReport();
  } finally {
    await releaseLockIfOwner('lock:nightly-report:2026-07-08', workerId);
  }
}
```

All three workers race to run SET NX at 2 AM. Redis, being single threaded for this operation, resolves the race cleanly: exactly one SET succeeds, the other two get nothing back and simply skip the job for tonight. The winning worker generates the report, sends it once, then releases the lock using the compare and delete pattern from earlier.

![A job scheduler triggers two worker instances that both go through a shared Redis lock service before touching a shared job store](../images/distributed-locking/1785396030998-347728099.png)

If the winning worker happens to crash mid report, the 120 second expiry means the lock frees itself, and the next scheduled run, or a manual retry, can pick it up again instead of the job being stuck forever waiting on a dead worker.

---

## 8. Redis Lock Versus Zookeeper Lock

Neither option is universally better, they solve the same problem with different tradeoffs. Redis gives you speed and simplicity if you already run it. Zookeeper gives you stronger guarantees at the cost of running and operating an extra consensus system.

![A small summary diagram showing Redis lock leading to a fast best effort guarantee and Zookeeper lock leading to a strong consensus backed guarantee](../images/distributed-locking/1785304581689-938002755.png)

---

### 8.1 Side By Side

| Aspect | Redis Lock | Zookeeper Lock |
|---|---|---|
| Guarantee strength | Best effort, time based | Strong, backed by consensus |
| Setup complexity | Low, most teams already run Redis | Higher, needs a Zookeeper ensemble |
| Latency | Very low, single round trip | Higher, consensus adds overhead |
| Crash cleanup | TTL expiry, a guess based on time | Ephemeral node tied to session liveness |
| Best fit | High throughput, soft locks like deduplication | Critical coordination like leader election |

If you are only trying to stop duplicate processing of a job that is not catastrophic to run twice, a Redis lock with a sane TTL and a fencing token is usually enough, and it is fast to build. If you are protecting something where a double write is genuinely dangerous, like a financial ledger or exclusive leadership of a critical service, lean toward Zookeeper or an equivalent consensus backed coordinator.

---

### 8.2 Redis Lock Pros And Cons

Zooming in specifically on the plain Redis SET NX approach, here is the honest tradeoff.

| Pros | Cons |
|---|---|
| Extremely fast, usually sub millisecond | Not linearizable by default, best effort under network delay |
| Simple to implement, most teams already run Redis | TTL expiry is a guess, not tied to actual work duration |
| Good enough for soft locks like deduplication | A single Redis node is a single point of failure unless clustered |
| Easy to add a fencing token with INCR | Requires care to release safely with a compare and delete |

---

## 9. Where This Shows Up In System Design Interviews

Distributed locking rarely shows up as its own dedicated interview question. It shows up as a follow up, right after you casually mention that you will run multiple worker instances for reliability. The interviewer immediately asks what stops two of those instances from processing the same job.

- Coordinating a fleet of background workers pulling from the same queue, so a message is not processed twice.
- A scheduled cron job replicated across instances for high availability, where only one instance should actually run it.
- Preventing double charging when a payment webhook is retried and delivered to two different API server instances.
- Ensuring only one instance of a service performs a task, like rebalancing a cluster or sending a batch digest.

> If you mention multiple instances of anything doing work, immediately ask yourself out loud: what stops two of them from doing the same work at the same time. That question is usually the whole point of the follow up.

A strong answer walks through exactly the shape of this lesson: name the shared resource, propose a lock with an expiry so a crash cannot deadlock the system, explain how you release it safely, and then proactively bring up the paused worker edge case and fencing tokens before the interviewer has to ask. That last part is what separates someone who memorized use Redis SET NX from someone who actually understands why it can fail.

---

## 10. Key Takeaways

- An in process mutex only protects one process. Once you have multiple servers or workers, you need a lock all of them can see, a distributed lock.
- A distributed lock must guarantee mutual exclusion, automatic release when the holder crashes, tolerate the loss of a node in the lock service, and stay correct even when a holder pauses for longer than expected.
- Redis SET with NX and EX gives you a fast, simple lock. Always release it with a compare and delete, never a bare DEL.
- Clock drift, GC pauses, and slow networks can all cause a lock to expire while its holder still thinks it owns it. Redlock tries to harden this across multiple Redis nodes, but the debate around it is really about how much you trust wall clock timing.
- Zookeeper locks use ephemeral sequential nodes, cleanup is tied to session liveness instead of a timer, which is a stronger guarantee than a plain TTL.
- Fencing tokens fix split brain by moving the final check from the lock itself to the resource being protected. A monotonically increasing token lets the resource reject stale writes from a holder that woke up too late.
- In interviews, naming the failure mode before being asked, a crashed holder, a paused holder, is what shows real understanding of distributed locking.

Get comfortable with this pattern and you will recognize it everywhere: job queues, leader election, rate limiting, inventory decrements, anywhere only one of these should happen right now needs to hold true across machines that cannot read each other minds.
