# Heartbeats

*Master High Level Design › Failure Handling*

Source: https://algorithmxlr8.io/hld/heartbeats

## 1. Introduction

Every distributed system eventually has to answer an uncomfortable question. Is that other machine still there? A client waiting on a reply, a load balancer routing traffic, a cluster manager assigning work, all of them depend on knowing whether the node on the other end is alive, stuck, or gone entirely. Heartbeats are the simplest and most widely used mechanism for answering that question.

A heartbeat is a small, periodic signal a node sends to prove it is still functioning. It carries almost no payload, often just a timestamp or a sequence number, and it exists purely to say I am here, keep trusting me. The receiving side does not need to understand anything about the sender business logic to use a heartbeat. It only needs to notice when the signal stops arriving.

> A heartbeat is a periodic I am alive signal, and the interesting engineering is entirely in deciding how long to wait before you stop believing it.

![A worker node sending heartbeats to a monitor, which marks it alive or suspect depending on whether heartbeats keep arriving](../images/heartbeats/1785396524481-217202989.png)

This lesson covers what heartbeats are for, the two common architectures for sending them, how to pick timing parameters without either overreacting to jitter or underreacting to real failures, a more adaptive alternative called the phi accrual failure detector, how heartbeats connect to leader election and failover, and the pitfalls that show up once a system grows past a handful of nodes.

---

## 2. Why Distributed Systems Need Liveness Detection

On a single machine, knowing whether a process is alive is almost trivial. The operating system tracks it directly, and a crashed process leaves clear signals behind, an exit code, a core dump, a supervisor that notices immediately. Distributed systems do not get that convenience. A process on another machine is invisible except through the network, and the network gives no reliable, instantaneous signal when something goes wrong.

Worse, the network cannot tell you why a remote node has gone quiet. Silence might mean the process crashed. It might mean the machine lost power. It might mean a switch dropped a cable. It might mean the process is alive and busy but stuck behind a garbage collection pause or a slow disk write. From the outside these all look identical, an absence of response, and the system has to make a decision anyway.

---

### 2.1 The fundamental limitation

This is a restatement of a classic distributed systems result, sometimes summarized as the impossibility of distinguishing a slow node from a dead one over an asynchronous network with no bound on message delay. In practice this means every failure detector is a guess dressed up as a decision. You cannot wait forever to be sure, and you cannot decide instantly without risking a wrong call.

> **Why this matters operationally**
> 
> Every timeout value you choose is really a bet about how much you trust the network right now. A timeout that is too aggressive treats normal jitter as death. A timeout that is too relaxed lets real failures sit undetected, quietly corrupting throughput and correctness assumptions elsewhere in the system.

Heartbeats exist to convert this uncertainty into something a system can act on. Instead of trying to prove a node is dead, a heartbeat scheme proves the opposite. It continuously proves a node is alive, and the absence of that proof, sustained past some threshold, is treated as evidence of failure. It is an inference, not a certainty, and every design decision in this lesson follows from accepting that upfront.

---

## 3. What a Heartbeat Actually Is

Stripped down to its essentials, a heartbeat is a message sent on a fixed or roughly fixed schedule, from a node to whoever is responsible for tracking that node health. The receiver keeps a record of the last time it heard from each node it cares about. If that record grows stale past a threshold, the receiver stops trusting the node.

- A sender, typically the node whose liveness is in question.
- A receiver, typically a monitor, coordinator, or peer that cares about that liveness.
- A fixed sending interval, how often the heartbeat goes out.
- A timeout threshold, how long the receiver waits before declaring the sender dead.
- An action taken on timeout, such as removing the node from a pool or triggering failover.

That is the entire mechanism. The complexity in real systems comes from tuning the interval and timeout correctly, deciding who initiates the check, and deciding what happens the moment a node is declared dead. Those three decisions are the heart of this lesson.

---

## 4. Push Based Heartbeats Versus Pull Based Health Checks

There are two broad shapes a liveness check can take, and the difference between them matters more than it first appears.

---

### 4.1 Push based heartbeats

In a push model, each node proactively sends a heartbeat to a central monitor or to its peers, without being asked. The node owns the schedule. It sends a signal every fixed interval regardless of whether anyone is currently checking on it. This is the model used by things like a worker registering with a cluster manager, or a database replica reporting to its primary.

---

### 4.2 Pull based health checks

In a pull model, the monitor initiates contact. It periodically reaches out to each node it tracks, usually over an HTTP health check endpoint or a lightweight ping, and waits for a response. If the node fails to respond within some window, the monitor treats it as unhealthy. This is the model used by most load balancer health checks and container orchestration liveness probes.

![Push based heartbeats where the node sends signals unprompted, versus pull based health checks where the monitor polls the node](../images/heartbeats/1785286494234-923294899.png)

| Aspect | Push based heartbeats | Pull based health checks |
|---|---|---|
| Who initiates | The node itself | The monitor |
| Scales with | Number of nodes reporting in | Number of nodes the monitor must poll |
| Failure on monitor side | Monitor down means heartbeats pile up unseen | Monitor down means no checks happen at all |
| Good fit | Large fleets reporting to a lightweight collector | Smaller pools where the monitor controls routing decisions |
| Typical example | Worker nodes registering liveness with a cluster manager | Load balancer probing backend instances |

Neither model is strictly better. Push based heartbeats scale naturally because each node only needs to know one destination to send to, and the monitor work grows linearly with the number of reports it receives, not with active polling effort. Pull based checks give the monitor more control, since it can decide exactly when and how aggressively to probe, and it can check a node it has never heard from before without waiting for that node to start reporting in.

> **A common hybrid**
> 
> Many real systems combine both. A pull based health check confirms a node is reachable and its process is up, while a push based heartbeat inside the application layer confirms the specific subsystem the monitor actually cares about, such as a database connection pool or a queue consumer, is making progress rather than just alive at the process level.

---

## 5. Choosing the Heartbeat Interval and Timeout

Two numbers govern every heartbeat scheme, the interval at which heartbeats are sent, and the timeout after which a missing heartbeat is treated as failure. Getting these numbers wrong is the single most common source of both slow failure detection and false alarms in production systems.

---

### 5.1 The interval

The interval is a straightforward cost tradeoff. A shorter interval means the monitor learns about a real failure sooner, but it also means more network traffic and more CPU spent processing heartbeats, which matters once you have thousands of nodes reporting every second. A longer interval reduces overhead but adds a floor to how quickly any failure can possibly be noticed, since you cannot detect a problem faster than the gap between two expected signals.

---

### 5.2 The timeout

The timeout is where the real tension lives. It has to be long enough to absorb normal variation in delivery time, commonly called jitter, which comes from network congestion, garbage collection pauses, or a scheduler briefly deprioritizing the sending process. If the timeout is too tight, the monitor will regularly declare healthy nodes dead simply because one heartbeat arrived a little late. If the timeout is too loose, a genuinely dead node sits undetected for an uncomfortably long time, during which requests keep getting routed to it or its work keeps sitting unassigned.

> 🧪 **A concrete starting point**
> 
> A common rule of thumb is to set the timeout to somewhere between three and five times the heartbeat interval. With a two second interval, a timeout of eight to ten seconds gives the system two to four missed heartbeats worth of slack before declaring failure, enough to absorb an ordinary network hiccup without waiting an unreasonably long time to catch a real crash.

| Pros | Cons |
|---|---|
| Short interval and tight timeout detects real failures within a few seconds | Short interval and tight timeout is prone to false positives under any network jitter |
| Long interval and loose timeout produces very few false positives and lower network overhead | Long interval and loose timeout delays failover, leaving dead work unassigned for longer |
| Multiplier based timeout is easy to reason about and tune | A single fixed multiplier does not adapt to a network that gets noisier or calmer over time |

---

### 5.3 Missed heartbeats and the timeout clock

It helps to think of the timeout not as a single event but as a clock that resets every time a heartbeat successfully arrives. Each missed heartbeat pushes the clock closer to expiry without resetting it. Only a successful heartbeat resets the countdown. This framing makes it clear why the multiplier matters more than either number in isolation, what the monitor actually cares about is how many consecutive misses it is willing to tolerate before acting.

![A sequence of heartbeats where two consecutive ones go missing and the monitor declares the worker dead once the timeout window is exceeded](../images/heartbeats/1785286495811-671251328.png)

---

## 6. The False Positive Problem

A false positive in this context means declaring a healthy node dead. This sounds like a minor inconvenience but it can cascade badly. If a cluster manager wrongly declares a worker dead, it reassigns that worker tasks to other nodes. If the original worker was actually fine and still processing those same tasks, you now have duplicate work happening, and in the worst case, duplicate writes to a database or duplicate side effects like sending the same notification twice.

> **False positives are rarely free**
> 
> Treat every false positive as a correctness risk, not just an availability annoyance. The reassignment logic that fires after a declared failure often assumes the dead node has actually stopped, and that assumption is exactly what a false positive violates.

This is why production systems rarely act on a single missed heartbeat. Instead they require a run of consecutive misses, sometimes combined with a secondary confirmation such as attempting a direct connection to the suspect node before finalizing the failure declaration. The added confirmation step costs a small amount of extra latency in exchange for meaningfully lowering the false positive rate.

---

## 7. Phi Accrual Failure Detection

Fixed timeouts share one weakness no matter how carefully they are tuned, they assume the network behaves the same way at all times. Real networks do not. A network path might be consistently fast for hours and then briefly noisy during a deploy, a backup job, or a traffic spike. A single fixed timeout has to be conservative enough to survive the noisy periods, which makes it slower than necessary during the calm periods.

The phi accrual failure detector, first described in a paper on adaptive failure detection for cluster systems, takes a different approach. Instead of a fixed yes or no answer to is this node alive, it produces a continuously varying suspicion level, commonly written as phi, based on how the recent pattern of heartbeat arrivals compares to the historical pattern.

---

### 7.1 How it works

1. The detector keeps a sliding window of recent inter-arrival times between heartbeats.
2. It builds a simple statistical model of that distribution, typically an estimate of the mean and variance of arrival gaps.
3. When a new heartbeat is due, it computes how unlikely the current gap is given the historical distribution.
4. That unlikeliness is expressed as phi, where a higher phi means it is increasingly improbable the node is still alive given how long it has been silent.
5. The application picks a phi threshold, for example a value around 8 to 12, above which it treats the node as suspect.

![A phi accrual detector building a distribution model from recent heartbeat gaps and computing a suspicion value that crosses a threshold](../images/heartbeats/1785396524481-380243294.png)

The practical benefit is that the same detector automatically tightens up during calm network periods, catching failures faster when jitter is low, and automatically loosens during noisy periods, avoiding false positives when jitter is temporarily high. It adapts its own effective timeout instead of relying on a human picking one fixed number in advance.

> A phi accrual detector does not ask is the node dead. It asks how surprising is this silence given everything I have observed so far.

| Aspect | Fixed timeout | Phi accrual detection |
|---|---|---|
| Adapts to changing network conditions | No, requires manual retuning | Yes, adjusts automatically from recent history |
| Output | Binary alive or dead | Continuous suspicion level |
| Implementation complexity | Very simple, one number | Moderate, needs a rolling statistical model |
| Behavior during a noisy network blip | May trigger false failure if timeout is tight | Suspicion rises but threshold naturally requires more sustained silence |
| Used by | Most simple health check systems | Akka cluster, Cassandra gossip based failure detection |

> **Where phi accrual is actually used**
> 
> It shows up most often in gossip based cluster membership systems, where every node is independently forming an opinion about every other node liveness, and a single bad fixed timeout would create disagreement across the cluster about who is actually alive.

---

## 8. Heartbeats and Leader Election

Heartbeats are not only used to detect dead workers. They are also the backbone of most leader election and failover schemes. In systems like Raft, the elected leader sends heartbeats to every follower on a fixed interval, and those heartbeats double as a way of saying I am still the leader, do not start an election.

A follower that stops receiving heartbeats from the current leader within its election timeout assumes the leader has failed and starts a new election, requesting votes from its peers. This means the same mechanism used to detect a dead worker is, with small changes, used to detect a dead leader and trigger a completely different kind of recovery action, a vote rather than a task reassignment.

---

### 8.1 Why the timing rules are stricter here

Leader election timeouts are usually randomized slightly across followers, rather than fixed, specifically to avoid every follower timing out at the exact same moment and starting competing elections simultaneously. This randomization is a heartbeat specific detail worth remembering, since it solves a problem that is invisible in a simple two node heartbeat scheme but becomes real the moment more than a couple of nodes are involved in the same liveness decision.

> **A subtle but important distinction**
> 
> A worker failure usually triggers a task reassignment, a relatively contained operation. A leader failure triggers an election, which briefly pauses the whole system ability to accept new writes in many consensus protocols. The cost of a false positive is much higher for leader heartbeats than for ordinary worker heartbeats, so leader election timeouts tend to be tuned more conservatively.

---

## 9. Worked Example, a Cluster Manager Detecting a Dead Worker

Consider a job scheduling system with one cluster manager and a pool of worker nodes, each executing a share of a larger batch job. This is the same shape of problem solved by systems like a MapReduce style job tracker or a Kubernetes style controller managing pods.

---

### 9.1 Normal operation

1. Each worker sends a heartbeat to the cluster manager every 2 seconds, including its current task list and a short progress summary.
2. The cluster manager stores, for every worker, the timestamp of its most recently received heartbeat.
3. The manager runs a background sweep every second, checking whether any worker last heartbeat is older than an 8 second timeout, four missed intervals.
4. As long as heartbeats keep arriving inside that window, the worker stays in the active pool and continues receiving new task assignments.

---

### 9.2 When a worker actually dies

Suppose worker 7 crashes mid task, perhaps an out of memory kill from the operating system. Its heartbeats simply stop. The manager sweep notices, on some pass, that worker 7 last heartbeat is now older than 8 seconds. It marks worker 7 as dead, removes it from the active pool, and looks up every task that was assigned to it at the time of failure.

1. Tasks that had already completed and reported results before the crash are left alone.
2. Tasks that were in progress on worker 7 are reset to a pending state.
3. The scheduler immediately reassigns those pending tasks to healthy workers with spare capacity.
4. Worker 7 is logged as failed, and an alert fires so an operator can investigate the underlying cause.

![A worker node that stops sending heartbeats being declared dead after a manager timeout, followed by its tasks being reassigned](../images/heartbeats/1785396524482-530646898.png)

**python**

```python
HEARTBEAT_INTERVAL = 2      # seconds between heartbeats sent by a worker
TIMEOUT = 8                 # seconds of silence before a worker is declared dead

def worker_loop(worker_id, manager):
    while True:
        manager.send_heartbeat(worker_id, timestamp=now())
        sleep(HEARTBEAT_INTERVAL)

def manager_sweep(last_seen, active_workers, task_table):
    deadline = now() - TIMEOUT
    for worker_id in list(active_workers):
        if last_seen[worker_id] < deadline:
            active_workers.remove(worker_id)
            orphaned = task_table.tasks_in_progress_for(worker_id)
            for task in orphaned:
                task.mark_pending()
                scheduler.reassign(task)
            log_failure(worker_id)
```

**javascript**

```javascript
const HEARTBEAT_INTERVAL_MS = 2000;
const TIMEOUT_MS = 8000;

function workerLoop(workerId, manager) {
  setInterval(() => {
    manager.sendHeartbeat(workerId, Date.now());
  }, HEARTBEAT_INTERVAL_MS);
}

function managerSweep(lastSeen, activeWorkers, taskTable) {
  const deadline = Date.now() - TIMEOUT_MS;
  for (const workerId of [...activeWorkers]) {
    if (lastSeen[workerId] < deadline) {
      activeWorkers.delete(workerId);
      const orphaned = taskTable.tasksInProgressFor(workerId);
      for (const task of orphaned) {
        task.markPending();
        scheduler.reassign(task);
      }
      logFailure(workerId);
    }
  }
}
```

This small example already captures the shape of most heartbeat based failover in production. A sender loop, a receiver bookkeeping structure, a sweep that compares last seen timestamps against a deadline, and a recovery action triggered on timeout. Everything else in a real system, phi accrual scoring, gossip propagation, randomized election timers, is a refinement layered on top of this same skeleton.

---

## 10. Common Pitfalls

---

### 10.1 Network partitions causing false failure detection

A network partition is the sharpest illustration of the fundamental limitation covered earlier. If the link between the manager and a worker is cut, but the worker itself is perfectly healthy and still running, the manager sees exactly the same symptom as a real crash, silence. It declares the worker dead and reassigns its tasks, while the worker, unaware anything is wrong, keeps processing the very same tasks it was already given.

![A worker node cut off by a network partition being wrongly declared dead while it continues processing, creating a duplicate work risk](../images/heartbeats/1785286501441-761922580.png)

The result is duplicate execution, and depending on what the tasks do, duplicate side effects. This is why systems that care about correctness under partitions add fencing mechanisms, such as requiring a worker to check a lease or generation number before committing results, so a partitioned worker that later reconnects cannot silently overwrite or duplicate work assigned to its replacement.

> **Heartbeats detect failure, they do not prevent split brain**
> 
> A heartbeat timeout tells you a node might be dead. It does not tell you the node has actually stopped acting. Anything that depends on the old node truly being inactive, not just unreachable, needs a separate mechanism such as fencing tokens or leases, not just a missed heartbeat.

---

### 10.2 Heartbeat storms at scale

As a cluster grows from tens to thousands of nodes, naive heartbeat schemes can become a scaling problem in their own right. If every node sends a heartbeat to a single central monitor every 2 seconds, a cluster of 10,000 nodes generates 5,000 heartbeats per second landing on one process, which can itself become a bottleneck or a single point of failure.

- Aggregating heartbeats through intermediate collectors instead of a single central point.
- Using gossip protocols where nodes exchange liveness information with a few random peers instead of everyone reporting to one place.
- Staggering heartbeat schedules across nodes so they do not all fire in the same instant, avoiding synchronized traffic spikes.
- Batching heartbeat processing on the receiver side rather than handling each one as a fully separate event.

A related but subtler storm happens right after a monitor restarts or a network partition heals. Every node that had been silently queuing up state suddenly sends a burst of heartbeats at once, momentarily overwhelming the monitor exactly when it is least prepared for load, right after recovering from an outage.

> **Thundering herd after recovery**
> 
> When designing recovery behavior, remember that the moment right after an outage ends is often the highest load moment the monitor will see, not the calmest. Jittering reconnect and re-registration timing avoids turning a recovery into a second outage.

---

## 11. Tuning Heartbeats in Practice

A few practical guidelines carry across most systems, independent of the specific technology involved.

1. Start with a timeout multiplier of three to five times the interval, and adjust based on observed false positive rates rather than intuition.
2. Prefer requiring multiple consecutive missed heartbeats over acting on a single miss.
3. Separate detection from action where the cost of action is high, such as adding a confirmation probe before triggering an expensive failover.
4. Monitor your own false positive rate as a first class metric, not just failure detection latency.
5. Consider an adaptive detector such as phi accrual once a fixed timeout starts requiring frequent manual retuning.

> 🧪 **Sizing the interval against real cost**
> 
> A payments processing cluster might use a 1 second heartbeat interval with a 4 second timeout, accepting the added network overhead because a stuck payment worker sitting undetected for even 10 seconds is expensive. A background analytics cluster processing non urgent batch jobs might use a 10 second interval with a 40 second timeout, since a slower failover there costs nothing more than a short delay in a report nobody is waiting on right now.

---

## 12. Interview Angle

Heartbeats come up often in system design interviews because they sit at the intersection of several important ideas, failure detection, timing tradeoffs, and the fundamental impossibility of perfect certainty over an unreliable network. Interviewers are usually less interested in whether you know the term heartbeat and more interested in whether you can reason about the tradeoff between fast detection and false positives.

---

### 12.1 Questions you should be ready for

- How would you choose a heartbeat interval and timeout for a given system, and what would make you choose different values for two different systems?
- What happens to your design if the monitor node itself dies, who is watching the watcher?
- How would a network partition break your heartbeat scheme, and what would you add to handle it safely?
- Why might a fixed timeout be worse than an adaptive detector like phi accrual, and when would the added complexity not be worth it?
- How does heartbeat design change once you go from a handful of nodes to thousands?

> **A strong answer pattern**
> 
> Name the failure mode you are protecting against, state the timing tradeoff explicitly in numbers rather than vaguely, and acknowledge that a missed heartbeat is a probability signal, not proof of death. That framing alone signals you understand the core idea rather than having memorized a term.

---

## 13. Summary

Heartbeats convert an unanswerable question, is that node dead, into a workable one, has that node stopped proving it is alive within an acceptable window. Push based heartbeats let nodes proactively report in, pull based health checks let a monitor stay in control of the polling schedule, and most large systems end up using a blend of both.

Choosing the interval and timeout is fundamentally a tradeoff between detection speed and false positive risk, and a fixed multiplier is a reasonable starting point that fixed timeout schemes never fully escape. Adaptive detectors like phi accrual remove some of that manual tuning burden by scoring suspicion continuously instead of applying one static cutoff.

The same mechanism that detects a dead worker also underlies leader election in consensus systems, just with tighter tolerances because the cost of a false positive is higher. And at scale, the heartbeat mechanism itself becomes something you have to design carefully, not just tune, to avoid overwhelming the very monitor that is supposed to be keeping the system healthy.

- A heartbeat is a periodic proof of life, not a guarantee.
- The timeout is really a bet about how much network jitter you are willing to absorb.
- Consecutive misses and confirmation probes reduce the cost of false positives.
- Phi accrual detection adapts to changing network conditions instead of relying on one fixed number.
- Network partitions and heartbeat storms are the two failure modes that catch most systems off guard at scale.
