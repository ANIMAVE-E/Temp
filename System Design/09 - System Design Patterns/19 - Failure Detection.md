# Failure Detection

Difficulty: **Medium** · Plan: algorithmxlr8+ · By Himanshu Singour

> Detect unhealthy nodes quickly using heartbeats, gossip protocols, and health checks.

Source: https://algorithmxlr8.io/system-design/interview-pattern/failure-detection

## 1. What is Failure Detection?

**Failure detection means figuring out that a server, node, or service has died or become unreachable**, quickly enough to route around it before users notice.

![Flowchart contrasting an undetected node failure, which keeps receiving traffic and times out, against fast detection, which reroutes traffic to a healthy node](images/failure-detection/1785237687088-794868993.png)

> **One line definition:** detect dead nodes fast and accurately using heartbeats, health checks, or gossip protocols, while balancing speed against false positives.

#### 1.1 Why this matters in practice

Without failure detection, a crashed node simply keeps receiving traffic. A load balancer or client has no way to know the node stopped responding, so every request sent to it fails or hangs until some timeout expires, and this repeats for every subsequent request until something explicitly notices and removes that node from rotation. Failure detection is the mechanism that closes this gap.

Failure detection is distinct from failure recovery. Detection only answers one question, is this node still working, as fast and as accurately as possible. What happens next (failover, alerting, retrying elsewhere) is a separate concern that depends on the detector giving a timely, trustworthy answer.

The naive approach, having some central process poll every node one at a time on a loop, breaks down almost immediately at scale: with thousands of nodes, a single polling loop cannot cycle through them fast enough to catch a failure within a useful window, which is exactly the gap heartbeats and gossip protocols are built to close.

---

## 2. The Core Mechanism: Heartbeats

**Every node periodically announces "I am alive" to a monitor.** Stop hearing from a node, and after enough missed beats, declare it dead.

![Sequence diagram of a node sending periodic heartbeats, then going silent, with the monitor declaring it suspected failed after three missed intervals](images/failure-detection/1785237689033-728365679.png)

- A typical interval: every 1 to 2 seconds.
- A typical threshold: 3 missed intervals before declaring death, balancing speed against false alarms.

#### 2.1 A heartbeat exchange, step by step

In the simplest form, each node sends a small "I am alive" message to a monitor on a fixed interval, say every 2 seconds. The monitor resets a timer each time a heartbeat arrives. If that timer ever expires without a fresh heartbeat, the monitor marks the node as suspected failed and triggers whatever response the system has configured (removal from a load balancer pool, alerting, failover).

#### 2.2 Push vs. pull heartbeats

- **Push model:** each node proactively sends its own heartbeat. Simple and scales well since the work is distributed across nodes.
- **Pull model:** a central monitor actively polls every node on its own schedule. Gives the monitor precise control over timing, but the monitor does more work as the fleet grows.

- **Interval:** how often a node sends a heartbeat, typically every 1-5 seconds.
- **Timeout:** how long the monitor waits without a heartbeat before suspecting failure, usually a small multiple of the interval.
- **Grace period:** some detectors require multiple consecutive missed heartbeats before declaring failure, absorbing single blips.

Heartbeats are deliberately tiny, often just a node id and a timestamp, since the goal is minimal overhead: sending thousands of these per second across a large fleet should barely register on network bandwidth.

---

## 3. The Alternative: Active Health Checks

Instead of waiting for nodes to announce themselves, **a monitor actively polls each node** ("are you okay?") on a schedule.

![Flowchart of a monitor actively polling a /health endpoint and marking a node unhealthy after three consecutive failed checks](images/failure-detection/1785237690768-487591035.png)

- This is exactly what load balancer health checks do: GET /health every few seconds, remove the server from rotation on repeated failures.
- **Heartbeats vs health checks:** heartbeats push (node initiates), health checks pull (monitor initiates). Load balancers almost always use health checks; cluster membership systems often use heartbeats. Both solve the same underlying problem.

#### 3.1 What an active health check looks like

A typical implementation is a monitor issuing an HTTP GET to a `/health` endpoint on a fixed schedule. A single failed probe rarely triggers an immediate failure verdict; instead the monitor increments a failure counter and only declares the node unhealthy after several consecutive failures, smoothing over one-off blips.

#### 3.2 Active checks can look deeper than a heartbeat

The real advantage of an active health check is that it can do more than confirm the process is running. A well-built `/health` endpoint can verify the node can actually reach its database, has disk space free, and can serve a real request end to end, catching a class of failures (dependency down, disk full) that a bare heartbeat would completely miss.

Active checks do cost more: each probe consumes network and CPU on both the monitor and the target, so the check interval is usually longer than a lightweight heartbeat interval, trading a bit of detection speed for a much more meaningful signal.

Most production setups distinguish a liveness check (is the process running at all) from a readiness check (can it currently accept traffic), since a node can be alive but temporarily unable to serve requests, for example while warming a cache after a restart.

---

## 4. The Core Tension: Speed vs False Positives

**Detect too fast and you get false positives** (a node that is just briefly slow gets wrongly evicted). **Detect too slowly and users suffer** longer against a genuinely dead node.

![Flowchart comparing an aggressive one-missed-beat timeout, which detects fast but risks false alarms, against a conservative ten-missed-beat timeout, which avoids false alarms but detects real failures slowly](images/failure-detection/1785237692413-949725295.png)

- **Aggressive timeout** (1 missed beat = dead): fast detection, but a garbage collection pause or brief network blip triggers false alarms.
- **Conservative timeout** (10 missed beats = dead): fewer false alarms, but a genuinely dead node keeps receiving traffic for much longer.
- This tradeoff has no perfect answer, only better and worse tuning, which is exactly why adaptive approaches exist.

#### 4.1 What a false positive actually costs

A **false positive** happens when a node is alive and working, just briefly slow (a garbage collection pause, a momentary network blip), and it misses its heartbeat deadline anyway. The monitor wrongly marks it failed, triggers a failover, and generates alert noise for an outage that was never real. This is why failure detectors are tuned rather than set to the most aggressive timeout possible.

#### 4.2 Picking a timeout is a balancing act

Choosing the heartbeat timeout is the single most consequential tuning decision in a failure detector. Set it too short and normal jitter (a garbage collection pause, a brief network hiccup) gets misread as failure, causing nodes to flap in and out of the healthy pool. Set it too long and genuine failures sit undetected for longer than necessary, extending the window where traffic keeps hitting a dead node.

Different parts of the same system often justify different tuning: a stateless web server behind a load balancer can tolerate an aggressive timeout since rerouting is cheap, while a stateful database replica warrants a more conservative one since triggering an unnecessary failover there is far more disruptive.

---

## 5. A Smarter Approach: Phi Accrual Failure Detection

**Instead of a fixed timeout, track the history of heartbeat arrival times per node and compute a continuously adjusting "suspicion level."** Used by Cassandra and Akka.

![Flowchart of a phi accrual detector computing mean and variance of heartbeat history, calculating a phi suspicion value, and raising failure suspicion once it crosses an adaptive threshold](images/failure-detection/1785237694047-389096966.png)

- A node with naturally jittery, irregular heartbeats gets a more lenient threshold automatically.
- A node with very regular heartbeats gets flagged as suspicious faster if it suddenly goes quiet, since that is a bigger deviation from its own normal.
- **The benefit:** fewer false positives than one global fixed timeout applied uniformly to every node, regardless of that node normal behavior.

#### 5.1 How phi accrual actually computes its verdict

Rather than a hard timeout, a phi accrual detector keeps a short history of recent heartbeat arrival gaps for each node and builds a statistical picture of what "normal" looks like for that specific node. When a heartbeat is late, it computes a **phi value** representing how statistically unlikely this much silence is given that node's own history, and only raises a failure suspicion once phi crosses a configured threshold.

This matters because a fixed timeout has to pick one number for every node on every network, forcing a tradeoff between being too slow on fast, reliable links and too twitchy on slower or flakier ones. Phi accrual sidesteps this by adapting automatically: a node with historically jittery heartbeats needs a longer silence before it looks suspicious, while a node with a rock-steady heartbeat pattern gets flagged much sooner.

> **Tradeoff**
> 
> Phi accrual is more accurate but harder to reason about than a fixed timeout, since the effective threshold is now a statistical function of recent history rather than a single configurable number.

---

## 6. Scaling Failure Detection: Gossip Protocols

A central monitor polling thousands of nodes becomes **a bottleneck, and a single point of failure in itself.** Gossip protocols spread failure information peer-to-peer instead.

![Sequence diagram of a detected node failure spreading peer-to-peer across gossip rounds until the whole cluster is informed](images/failure-detection/1785237695561-601710563.png)

- Each node periodically shares its view of cluster health with a few random other nodes.
- Information about a failure spreads exponentially through the cluster, without any single node needing to talk to everyone.
- This is how large systems like Cassandra, Consul, and many container orchestrators track node health at scale, referenced here, detailed fully in the SWIM/gossip protocol literature.

#### 6.1 How the news spreads

Once one node detects that another has failed, it does not need to inform every other node directly. Instead it tells a small random handful of peers on its next gossip round, and each of those tells another handful on the following round. This peer-to-peer spread reaches the entire cluster in a number of rounds proportional to the logarithm of cluster size, rather than needing a central broadcaster that itself becomes a bottleneck.

Gossip also makes the system resilient to the monitor itself failing: there is no single central node whose crash blinds the whole cluster, since every node holds a copy of the membership and failure state.

---

## 7. The Danger: Split Brain

**A network partition can make each side of the cluster believe the other side has died**, when in fact both sides are alive but simply cannot see each other.

![Sequence diagram of a network partition where the minority side loses quorum and cannot promote itself to primary, while the majority side safely remains primary, preventing split brain](images/failure-detection/1785237697013-661172070.png)

- **The dangerous outcome:** both sides promote themselves to primary/leader, and now two parts of the system are independently accepting writes, a classic and serious consistency bug.
- **The standard fix:** require a quorum (a majority of nodes) to agree before declaring a leader or promoting a new primary. A minority partition simply cannot form a quorum, and refuses to act as primary, even though it, too, believes it is isolated.

#### 7.1 How a partition creates two leaders

The dangerous case is a network partition that splits the cluster into two halves that can each still talk internally, but not to each other. Each half's failure detector sees only silence from the other half and concludes it died. If both halves independently promote their own new leader, the cluster now has two leaders simultaneously believing they are the sole authority, a direct path to data corruption if both accept writes.

#### 7.2 Quorum: the standard fix

The standard defense is a **quorum requirement**: a node may only act as leader if it can confirm votes from more than half the cluster. In a clean split, only one side can possibly hold a majority, so the minority side is forced to step down and refuse writes, guaranteeing at most one active leader even during a partition.

> **Why this is worse than downtime**
> 
> A split-brain scenario is often more damaging than an outage would have been: two leaders accepting writes independently can silently corrupt data in ways that are difficult, sometimes impossible, to reconcile after the fact.

Split brain is not unique to leader election, it can surface anywhere two independent parts of a system make conflicting decisions about who owns a resource during a partition, which is why quorum-based reasoning shows up across consensus algorithms, distributed locks, and the Distributed Transactions pattern alike.

---

## 8. Choosing Your Approach

![Decision flowchart for choosing a failure detection approach based on cluster size, need for fewer false positives, and whether leader election requires a quorum](images/failure-detection/1785237698663-834426391.png)

- **Small, simple clusters:** fixed-interval heartbeats or health checks with a sensible missed-beat threshold.
- **Need to reduce false positives** without hand-tuning per environment: a phi accrual style adaptive detector.
- **Very large clusters** (hundreds to thousands of nodes): gossip protocols, to avoid a central bottleneck.
- **Anything doing leader election off the back of failure detection:** always require a quorum to prevent split brain.

#### 8.1 Real systems layer multiple checks

In practice, production systems rarely rely on just one detection method. A common layering is a low-level TCP keepalive (confirms the network connection itself is still open), a heartbeat (confirms the process is alive and responsive), and a deeper active health check (confirms the application can actually serve real traffic, including its dependencies). Each layer catches failures the others miss.

**Kubernetes** combines active liveness and readiness probes with configurable thresholds. **Cassandra** popularized the phi accrual detector for its gossip-based cluster membership. **Consul** uses SWIM, a gossip protocol purpose-built for scalable failure detection. All three ultimately combine the same primitives covered in this pattern: heartbeats or active checks, tunable thresholds, and peer-to-peer information spread.

- **Small, low-traffic system:** a simple fixed-timeout heartbeat is usually enough.
- **Latency-sensitive production system:** phi accrual or an equivalent adaptive detector reduces false positives without sacrificing detection speed.
- **Large cluster (hundreds+ of nodes):** gossip-based propagation avoids a central monitor becoming a bottleneck or SPOF.

Whichever approach you pick, treat the detector as a tunable subsystem, not a one-time setting: revisit the timeout and grace period as traffic patterns, deployment topology, or network conditions change.

---

## 9. How to Answer This in an Interview

1. Present the two basic mechanisms: heartbeats (push) and health checks (pull), both solving the same problem.
2. Name the core tradeoff explicitly: fast detection risks false positives, slow detection risks longer outages.
3. Mention phi accrual detection as the answer for "how do we do better than a fixed timeout."
4. Bring up gossip protocols when the interviewer pushes on scale ("what about thousands of nodes?").
5. Always close with split brain and quorum, this is often the exact follow-up question interviewers ask next.

#### 9.1 A strong structure for the answer

Start with why naive polling does not scale, introduce heartbeats as the baseline mechanism, name the false-positive-vs-detection-speed tradeoff explicitly, then mention phi accrual and gossip as the two upgrades that address speed and scale respectively, and close by naming split brain as the failure mode any design must guard against.

## 10. Key Takeaways

- Failure detection finds dead nodes fast enough to route around them before users are affected.
- Heartbeats (push) and health checks (pull) are the two basic mechanisms, solving the same problem differently.
- The core tension is speed vs false positives; there is no free lunch, only better tuning.
- Phi accrual detection adapts its threshold per node based on that node own normal heartbeat rhythm.
- Gossip protocols spread failure information peer-to-peer, avoiding a centralized bottleneck at scale.
- Network partitions can cause split brain; quorum-based decisions are the standard defense.
- Failure detection is the foundation underneath load balancer health checks, cluster membership, and leader election.

Failure detection is a foundational building block other patterns lean on directly: load balancing needs it to route around dead nodes, leader election needs it to know when to trigger a new vote, and the Removing Single Points of Failure pattern assumes a working failure detector to make failover possible at all.
