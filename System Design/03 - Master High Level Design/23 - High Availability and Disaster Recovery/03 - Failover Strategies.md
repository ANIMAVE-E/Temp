# Failover Strategies

*Master High Level Design › High Availability and Disaster Recovery*

Source: https://algorithmxlr8.io/hld/failover-strategies

An online store in Agra sells marble handicrafts across India. During a festival sale its payment gateway has a partial outage. For 40 minutes about four out of five payments fail. Customers retry and give up and some complain on social media. The store had a contract with a second payment gateway but switching needed an engineer to change a setting and redeploy. By the time anyone noticed the sale's peak hour was over.

Two weeks later the database primary crashes at night. The replica is healthy and up to date. But promotion is a manual runbook and the on call engineer takes 35 minutes to wake up and follow it.

In both cases a healthy backup existed. What was missing was a fast and reliable way to switch to it.

![Failover layers from the client retrying another endpoint to DNS sending users to a healthy region to the load balancer skipping a dead server to dependencies switching to a second provider to the database promoting a replica](../images/failover-strategies/layers.png)

*Failover happens at every layer of a system*

This topic explains **failover strategies**. You will learn how failover works at each layer and how to detect failure without false alarms. You will also learn when to automate and how database failover and fencing work and how to fail over between third party providers safely.

---

## 1. What Is Failover?

Failover is the act of moving work from a failed component to a healthy one. It can be automatic or manual and it can happen at any layer from a single server to a whole region.

Every failover has the same four parts. Something must detect the failure. Something must decide to move the work. The switch must happen. Then traffic and state must settle on the new component.

> 💡 **Think of a Hospital Generator**
> 
> When the city power goes out a hospital's generator starts within seconds. A switch detects that mains power is gone and connects the generator automatically. Nobody runs to flip it.
> 
> The switch also makes sure the generator and the mains are never connected at the same time. That would damage both.
> 
> **Good failover behaves like that transfer switch in the panel. It notices the failure and moves the load quickly and keeps the old and new sources from fighting.**

---

## 2. Failover at Every Layer

Failover is not one feature. Each layer has its own mechanism.

| Layer | What Fails Over | Typical Speed |
|---|---|---|
| Client | Retries go to another server address or region | Seconds |
| DNS and global routing | Users are sent to a healthy region | Seconds to minutes |
| Load balancer | Traffic stops going to an unhealthy server | Seconds |
| Application dependencies | Calls switch to a second provider or a fallback | Seconds to minutes |
| Database | A replica is promoted to primary | Tens of seconds to minutes |

Load balancer failover between servers is covered in the **Load Balancer Failover** topic and region level designs in the **Active-Active vs Active-Passive** topic. This topic focuses on detection and databases and dependencies.

---

## 3. Detecting Failure

Failover is only as good as its detection. Too slow and users suffer. Too eager and healthy systems get switched for no reason.

- **Health checks:** probe an endpoint every few seconds and mark it down after several failures in a row.
- **Heartbeats:** components send regular I am alive messages and silence means trouble.
- **Error and success rates:** watch the share of failed requests over a window such as two minutes.
- **Latency:** a dependency that suddenly takes ten seconds is effectively down.

### 3.1 Avoiding Flapping

A component that hovers around a threshold can bounce between healthy and unhealthy many times a minute. This is called flapping and it causes repeated failovers. Use **hysteresis**. Mark a component down after several failures and mark it healthy again only after several successes. Many systems also wait a minimum time before switching back.

The **Health Checks** and **Heartbeats** topics cover detection in more depth.

---

## 4. Automatic or Manual

Who presses the switch is a real design choice.

| Factor | Automatic Failover | Manual Failover |
|---|---|---|
| Speed | Seconds | Minutes to hours |
| Risk of false alarms | Higher | Lower because a person checks |
| Works at 3 AM | Yes | Depends on who wakes up |
| Handles odd failures | Only the cases it was built for | People can judge unusual situations |
| Best for | Clear failures such as a dead server or a dead primary | Region moves and ambiguous partial failures |

A common middle path automates clear cases and alerts a person for anything ambiguous. Add guardrails such as at most one automatic database failover per hour so a bug cannot trigger a chain of switches.

---

## 5. Database Failover

Database failover is the hardest because the database holds state. Done badly it loses data or creates two primaries.

![The failover manager sees no heartbeat from the primary for 15 seconds and fences the old primary then tells the replica to promote itself which then accepts writes and the endpoint is pointed at the new primary](../images/failover-strategies/db-failover.png)

*Automatic database failover with fencing*

1. **Detect:** a failover manager sees that the primary has stopped responding. Good managers ask several observers so one network glitch does not trigger failover.
2. **Choose:** pick the replica with the most recent data.
3. **Fence:** make sure the old primary can never accept writes again even if it comes back.
4. **Promote:** tell that replica to become the primary and accept writes.
5. **Redirect:** point applications at the new primary through DNS or a virtual IP or a proxy.
6. **Rebuild:** attach the remaining replicas to the new primary and replace the lost one.

### 5.1 Tools

| Tool | Database | Notes |
|---|---|---|
| Patroni | PostgreSQL | Uses etcd or a similar store to agree on the leader |
| Orchestrator | MySQL | Detects failures and promotes replicas |
| Managed Multi AZ databases | Amazon RDS and others | The cloud handles promotion and endpoint changes usually within one to two minutes |

### 5.2 Data Loss

With asynchronous replication the replica may be a few seconds behind. Writes the old primary accepted in those seconds can be lost on failover. Synchronous replication to at least one replica prevents that at the cost of slower writes. Most teams use synchronous replication within a region and asynchronous replication across regions.

---

## 6. Fencing

The worst outcome of failover is two primaries. The old primary was only slow or cut off from the network and comes back still believing it is in charge. Both accept writes and the data splits.

- **Fencing** means cutting the old primary off from doing harm. It can revoke its network access or its storage access or shut it down.
- **STONITH** stands for shoot the other node in the head. It powers off the old node through a management interface before promoting the new one.
- **Fencing tokens** give each new primary a higher number. Storage rejects writes carrying an old number.
- **Quorums** require a majority of observers to agree before promotion so a node cut off from the majority cannot promote itself.

The **Split-Brain Problem** topic goes deeper into these protections.

---

## 7. Failing Over Between Providers

Many critical dependencies are third party services. Payment gateways and SMS providers and email services and map APIs all have outages. A second provider turns their outage into a blip for you.

![Checkout asks whether the primary gateway success rate was above 90% in the last 2 minutes and sends the payment to the primary gateway if yes and to the secondary gateway if no so the order is placed either way](../images/failover-strategies/gateway.png)

*Route payments by recent success rate*

- **Route by health:** track success rates per provider over a short window and route away when one drops.
- **Use a circuit breaker:** stop calling a failing provider for a while instead of waiting for timeouts as the **Circuit Breaker Pattern** topic explains.
- **Never charge twice:** before retrying a payment with the second gateway confirm the first did not succeed. A timed out payment may still complete later.
- **Keep both warm:** send a small share of traffic to the secondary every day so its integration keeps working.
- **Watch costs and contracts:** providers may have different fees and limits.

SMS and email are easier because a duplicate message is a nuisance and not a loss. Payments need idempotency and a reconciliation step to catch rare double captures.

---

## 8. Caches and Queues and Connections

Databases are not the only stateful parts that need failover.

- **Redis:** Redis Sentinel watches a primary and its replicas and promotes a replica automatically. Redis Cluster does the same per shard.
- **Kafka:** every partition has a leader broker. When it dies the cluster elects a new leader from the in sync replicas within seconds.
- **RabbitMQ:** quorum queues use the Raft algorithm so a queue survives the loss of a minority of nodes.
- **Long lived connections:** when a WebSocket server dies thousands of clients reconnect at once. Add random delays to reconnects so the surviving servers are not flooded.

Sometimes the best failover target is not a copy at all. If the recommendations service is down the page can show a cached list of bestsellers instead. The **Graceful Degradation** topic covers these fallbacks.

---

## 9. Client Side Failover

Clients can fail over without any server help.

- **Several addresses:** a mobile app can know two API hosts and switch after repeated failures.
- **Database drivers:** PostgreSQL's client library accepts several hosts and can be told to connect only to the one accepting writes.
- **Retries with backoff:** spread retries out and add random jitter so a recovering server is not flooded.

Client failover must respect idempotency. Retrying a create order request on another server must not create two orders as the **Idempotency** topic explains.

---

## 10. Failing Back

After the failed component is repaired the system may move back. Treat failback as a planned failover.

- **Resync first:** a repaired database must catch up from the current primary before it can take over again.
- **Choose a quiet time:** move back during low traffic with people watching.
- **Consider not moving back:** if the new primary is just as good simply keep it and make the old one the replica.
- **Avoid automatic failback:** a component that recovers briefly and fails again causes repeated switches.

---

## 11. Testing Failover

Failover paths are used rarely so they rot quietly. Exercise them on purpose.

- **Scheduled drills:** fail over the database to a replica every month during business hours.
- **Provider drills:** force payments through the secondary gateway for an hour.
- **Measure every step:** detection time and decision time and switch time and recovery of normal latency.
- **Practise the runbook:** new on call engineers run the manual steps with a mentor.

The **Chaos Engineering and Fault Injection** topic shows how to turn this into a routine.

Track two numbers over time. Mean time to detect measures how long a failure goes unnoticed. Mean time to recover measures how long until users are fine again. Good failover design shrinks both and drills show whether it really does.

---

## 12. A Worked Example

The Agra store sees about 600 checkouts per minute during its sale with an average order of ₹1,500.

> 💡 **Dry Run**
> 
> - **Gateway outage before:** 80% of payments fail for 40 minutes. That is 600 × 40 × 0.8 = 19,200 failed checkouts.
> - **Revenue at risk:** if half of those customers never return the store loses about 9,600 orders or about ₹1.4 crore in sales.
> - **Automatic routing:** the router checks the primary gateway's success rate over a 2 minute window and switches when it drops below 90%.
> - **Detection:** the outage is detected within about 2 minutes. About 600 × 2 × 0.8 = 960 checkouts fail before traffic moves.
> - **Double charge guard:** payments that timed out on the primary are checked by status before any retry on the secondary.
> - **Database failover:** Patroni promotes the replica in about 30 seconds instead of a 35 minute manual runbook. Synchronous replication to one local replica means no committed orders are lost.
> - **Fencing:** the old primary is shut off from the network by the failover manager before the new one takes writes.

| Failure | Before | After |
|---|---|---|
| Gateway outage | 40 minutes with 19,200 failed checkouts | About 2 minutes with about 960 failed checkouts |
| Database primary crash | 35 minutes of manual work | About 30 seconds automatic |
| Risk of two primaries | Not considered | Fenced by the failover manager |

---

## 13. Common Mistakes

Failover often fails exactly when it is needed.

- **Manual steps for common failures:** recovery waits for a person to wake up.
- **Hair trigger detection:** brief blips cause unnecessary failovers and flapping.
- **No fencing:** the old primary returns and two primaries accept writes.
- **Retrying payments on another gateway blindly:** customers are charged twice.
- **Cold secondary providers:** the backup integration broke months ago and nobody noticed.
- **Untested failover:** the first real use reveals missing permissions and stale runbooks.

---

## 14. Questions Interviewers Ask

Failover questions follow almost any high availability design. These answers cover the usual follow ups.

- **What is failover?** Moving work from a failed component to a healthy one by detecting and deciding and switching.
- **Automatic or manual?** Automatic for clear and common failures with guardrails and manual for ambiguous or very large moves.
- **How does database failover work?** Detect the dead primary and promote the freshest replica and fence the old one and redirect clients.
- **What is fencing?** Making sure the old primary can never accept writes again so there are not two primaries.
- **How do you avoid flapping?** Require several failures to switch and several successes to switch back.
- **How would you fail over a payment gateway?** Route by recent success rate and confirm a payment did not succeed before retrying elsewhere.

> **Golden Rule**
> 
> Detect failure carefully and switch fast and make sure the old component can never come back and fight the new one. Then practise until failover is boring.

---

## 15. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Failover | Detect then decide then switch then settle |
| Layers | Client and DNS and load balancer and dependencies and database |
| Detection | Health checks and heartbeats and success rates |
| Flapping | Use hysteresis with several failures and successes |
| Automatic | Clear failures with guardrails |
| Database | Promote the freshest replica and redirect clients |
| Fencing | Stop the old primary from writing |
| Providers | Route by success rate and never charge twice |
| Failback | A planned move after resync or none at all |
| Other state | Redis Sentinel and Kafka leaders and quorum queues |
| Testing | Monthly drills with measured steps |
