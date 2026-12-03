# Removing Single Points of Failure

Difficulty: **Hard** · Plan: algorithmxlr8+ · By Himanshu Singour

> Add redundancy at every layer so no single component can take down the entire system.

Source: https://algorithmxlr8.io/system-design/interview-pattern/removing-single-points-of-failure

## 1. What is a Single Point of Failure?

**A single point of failure (SPOF) is any one component whose failure takes down the whole system**, even if everything else is perfectly healthy.

![Redundant load balancer and app servers all writing to one single database, which remains the single point of failure whose crash takes the whole system down](images/removing-single-points-of-failure/1785236649648-453990346.png)

> **One line definition:** find every component with no backup, and add redundancy at each layer, load balancers, app servers, databases, and even whole regions.

#### 1.1 SPOFs are not always hardware

- **Hardware:** a server, a disk, a network switch.
- **Software:** a single instance of a stateful service with no replica.
- **Process:** a manual deployment step that only works if a specific person runs it correctly.
- **Organizational:** the one engineer who understands a critical legacy system, sometimes called the "bus factor" problem.

A useful test for any component: if this one thing crashed right now, does anything in the system stop working? If the answer is yes, that component is a single point of failure, regardless of how reliable it normally is.

---

## 2. Why "We Have 3 Servers" Is Not Enough

Teams often believe they are safe because app servers are replicated, while missing that **every other layer still has exactly one instance.**

![Three replicated app servers behind a load balancer still share one database, which is still the real single point of failure](images/removing-single-points-of-failure/1785236651569-433938770.png)

- Redundancy must exist at **every layer** a request passes through, not just the layer that is easiest to scale.
- The rule of thumb: trace one request from the user to the response, and check every single box it touches. Any box with a count of one is a SPOF.

#### 2.1 A systematic way to find them all

A reliable technique: literally trace the path of a single user request on a whiteboard, from DNS resolution through the load balancer, application servers, cache, database, and any third-party calls, writing the instance count at each hop. Any hop labeled 1 is a SPOF. This exercise, done honestly, reveals SPOFs that are otherwise invisible because each engineer typically only thinks carefully about their own layer.

- **Shared dependency:** all 3 servers pointing at the same single database means the database is still the real single point of failure.
- **Same failure domain:** 3 servers in the same rack or availability zone can all go down together in one power or network event.
- **Manual failover:** redundancy that requires a human to notice and act is not true redundancy under time pressure.

---

## 3. Fixing the Load Balancer

It sounds absurd, but a common real mistake: putting redundant app servers behind **one** load balancer, which is itself unreplicated.

![Sequence showing the active load balancer crashing, the health check detecting it, and the floating IP reassigning to the standby so traffic resumes automatically](images/removing-single-points-of-failure/1785236653065-233776585.png)

- Run an active-standby (or active-active) pair of load balancers.
- A floating IP or DNS health check moves traffic to the standby automatically if the active one dies.
- Cloud load balancers (ALB, Cloud Load Balancing) handle this for you, but self-hosted ones (HAProxy, Nginx) need it built explicitly.

#### 3.1 Cloud-managed load balancers as the simpler answer

Self-hosting a load balancer (HAProxy, Nginx) means you own building its redundancy yourself. Cloud-managed load balancers (AWS ALB, Google Cloud Load Balancing) are redundant by default as part of the managed service, which is precisely why most teams should default to a managed load balancer rather than reimplementing this redundancy from scratch, reserving self-hosted load balancers for cases with very specific requirements a managed service cannot meet.

A single load balancer instance is itself a single point of failure sitting in front of every other redundant component. The standard fix pairs two load balancers with a floating virtual IP address that fails over between them, so clients keep a stable address regardless of which instance is actually active.

---

## 4. Fixing the Database

The database is usually the hardest SPOF to remove, because it holds state. **Run a primary with at least one replica, and automate failover.**

![Sequence showing the primary database failing, the replica detecting the failure and auto-promoting itself, and the app server reconnecting to the new primary within seconds](images/removing-single-points-of-failure/1785236654636-543252096.png)

- A synchronous replica minimizes data loss on failover (at some write latency cost); asynchronous is faster but can lose the last few seconds of writes.
- **Automate the failover**: a manual "someone gets paged and promotes the replica by hand" process is itself a SPOF, the on-call human.
- This is exactly the multi-AZ database pattern used as the baseline in multi-region architecture.

#### 4.1 Automated vs manual failover

Manual failover, where an engineer must notice the primary is down and manually promote a replica, introduces exactly the human-dependency SPOF discussed elsewhere in this topic: it only works if someone is paying attention and available at that moment. Managed database services (RDS Multi-AZ, Cloud SQL high availability) automate this detection and promotion entirely, typically completing failover in under a minute without any human involvement, which is why they are preferred over self-managed failover in most modern architectures.

#### 4.1 Automatic failover, not just replicas

A read replica alone does not remove the single point of failure, it only offloads read traffic. True database redundancy needs automatic promotion: a replica that can be elected the new primary within seconds of the original primary failing, without a human being paged to run the promotion by hand.

---

## 5. Making App Servers Genuinely Redundant

**Redundant app servers only help if any one of them can serve any request**, meaning they must be stateless.

![A stateful app server holding a local session cannot be freely replaced, while a stateless app server backed by shared Redis can be killed and replaced at will](images/removing-single-points-of-failure/1785236656312-389983991.png)

- No session data, no local file state, no in-memory data that only exists on one server.
- Session state goes in a shared store (Redis), files go in shared/object storage (S3), so any server is interchangeable.
- With this in place, losing any single app server is invisible to users, the load balancer simply stops routing to it.

#### 5.1 N+1 and N+2 redundancy

**N+1 redundancy** means provisioning one more instance than the minimum needed to handle normal load, so a single failure never causes a capacity shortfall. For systems where two simultaneous failures are a real concern (during a deployment, for instance, while also handling a hardware failure), **N+2** provides an extra margin. This is the same logic as the capacity headroom rule from the Multi-Region Architecture pattern, applied at the single-region, single-layer level.

#### 5.2 Verifying statelessness in practice

```python
# a simple test: does this endpoint work identically
# regardless of which server instance handles it?
for server in [server1, server2, server3]:
    response = call_endpoint(server, session_token)
    assert response == expected_response  # must be identical everywhere
```

A practical way to verify true statelessness: run the exact same request against every server instance in rotation and confirm identical behavior. If server 2 behaves differently because it happens to be holding some local session data that server 1 does not have, that is a concrete, testable sign of hidden state that undermines your redundancy.

> **Statelessness enables this**
> 
> App servers can only be freely killed and replaced if they hold no important state locally. Any session data or in-memory cache that only one instance has needs to move to a shared store (Redis, the database) before that instance can be treated as disposable.

---

## 6. The Region as a Single Point of Failure

Even with every layer replicated across multiple servers, **if they are all in one region, the region itself is a SPOF.**

![Everything running in a single region goes down together in a region outage, while a multi-region setup shifts traffic between regions and stays up](images/removing-single-points-of-failure/1785236658019-642634189.png)

- Multi-AZ (multiple data centres within a region) protects against a building-level failure, power, fire, flooding.
- It does NOT protect against a region-wide failure: bad control-plane deployment, cascading internal failure.
- True protection against this needs multi-region (see the Multi-Region Architecture pattern) if that level of availability is actually required.

#### 6.1 Multi-AZ as the mandatory first step

Before even discussing multi-region, **confirm every layer is spread across at least 3 availability zones within the current region.** This single change, often just a configuration setting on managed load balancers and databases, eliminates the most statistically common failure mode (a single data center issue) at a fraction of the cost and complexity of full multi-region redundancy.

Multi-region redundancy is the most expensive tier of this pattern, and for good reason, it defends against an entire cloud region going down, a rare but real event (power, networking, or a cloud provider outage), and is usually reserved for systems where that risk is unacceptable.

---

## 7. Preventing Cascading Failures: Circuit Breakers

Sometimes the SPOF is not a crash, it is **one slow or unresponsive dependency dragging everything else down with it.**

![Sequence showing repeated timeouts from a slow dependency opening the circuit breaker so it fails fast and Service A stays responsive instead of piling up waiting threads](images/removing-single-points-of-failure/1785236659564-701437051.png)

- Service A calls service B. B is slow or erroring. Without protection, A own threads pile up waiting on B, and A becomes unresponsive too.
- A circuit breaker detects repeated failures, "opens," and starts failing fast (or returning a fallback) instead of waiting.
- This does not remove a SPOF, but it stops one failing component from taking down components that depend on it, containing the blast radius.

#### 7.1 A concrete cascading failure example

Here is exactly how a cascading failure unfolds without circuit breakers: the database slows down under load, requests to it start timing out, application code retries those timed-out requests (as it should for transient failures), **but those retries add even more load to an already-struggling database**, slowing it down further, causing more timeouts, causing more retries. This retry storm is a well-documented failure mode, and it is precisely why retries (see the Handling Failures pattern) must always be paired with backoff and, ideally, a circuit breaker that stops the pile-on entirely once failures cross a threshold.

Redundancy at one layer can accidentally create a new single point of failure at another: if every redundant app server calls the same unprotected downstream dependency, that dependency failing still takes the whole system down, which is exactly why this pattern pairs with the Handling Failures pattern rather than replacing it.

---

## 8. Auditing Your System for SPOFs

The practical exercise, whether in an interview or in real architecture reviews: **draw the system and interrogate every box.**

1. Draw every component a request touches: DNS, load balancer, app servers, cache, database, message queue, third-party APIs.
2. For each one, ask: "if this specific instance dies right now, does the system keep working?"
3. Any "no" is a SPOF. Add redundancy: another instance, automated failover, or a circuit breaker to contain the blast radius.
4. Do not forget less obvious SPOFs: a single DNS provider, a single certificate, a single person who knows how to run the failover.

#### 8.1 The DNS provider: an easy-to-miss SPOF

A classic real-world example that catches even experienced teams: a system can have redundant servers, load balancers, and databases across multiple regions, and still go completely down because **the single DNS provider resolving the domain had an outage.** Several major outages at large companies have traced back to exactly this. The fix is running DNS across two independent providers, which is uncommon enough in practice that naming it explicitly is a strong interview signal.

#### 8.2 Third-party dependencies as hidden SPOFs

The same audit applies to **external vendors**: a single payment processor, a single email delivery provider, a single SMS gateway. If checkout entirely depends on one payment vendor with no fallback, that vendor outage is your outage too, even though it is completely outside your own infrastructure. Mature systems often integrate a secondary vendor specifically for critical paths like payments, with automatic failover if the primary is unresponsive.

#### 8.3 Making failover a routine, not a crisis

Two practices turn "we have redundancy" into "we have redundancy that actually works when needed":

- **Game days:** scheduled exercises where the team deliberately kills a production instance (or an entire AZ, in mature organizations) and observes whether automated systems and the team itself respond correctly.
- **Written runbooks:** the exact failover steps documented clearly enough that any on-call engineer, not just the one person who built the system, can execute them correctly at 3 AM under pressure.

> **The single person SPOF**
> 
> A subtle but very real SPOF: a system whose failover procedure only one senior engineer actually knows how to execute. That person is now a single point of failure for your single point of failure fix. Documentation and cross-training close this gap.

A useful exercise is walking through every request end to end and, at each hop, asking what happens if this specific component is unreachable right now. Anything without a clear, automatic answer is a SPOF that has not been addressed yet.

---

## 9. Choosing the Fix Per Layer

![Summary of the fix chosen per layer: active-standby load balancer, auto-failover database replica, stateless app servers, multi-region redundancy, and circuit breakers for cascading calls](images/removing-single-points-of-failure/1785236661365-205050962.png)

- **Load balancer:** active-standby pair with health check based failover.
- **App servers:** stateless design, N replicas behind the load balancer.
- **Database:** primary plus replica(s), automated promotion on failure.
- **Entire region:** multi-region active-active or active-passive, only when the availability requirement justifies the cost.
- **Cascading dependency failures:** circuit breakers and timeouts, not more replicas.

#### 9.1 Cost vs risk tradeoff per layer

- Load balancer redundancy: cheap, almost always worth it unconditionally
- Database replicas: moderate cost, worth it for anything beyond a hobby project
- Multi-region: expensive, only worth it when downtime cost or latency genuinely demands it
- Circuit breakers: nearly free to add, should be default practice for all service-to-service calls

- **Load balancer:** active-passive pair with a floating IP, cheap and standard.
- **Database:** automatic-failover replication, the highest priority fix since data loss is the worst outcome.
- **App servers:** make them stateless, then redundancy is just a matter of running more than one.
- **Region:** reserve for systems where a full regional outage is genuinely unacceptable, given the cost involved.

---

## 10. How to Answer This in an Interview

1. Define it precisely: any one component whose failure takes down the whole system.
2. Walk the request path layer by layer: DNS, load balancer, app servers, cache, database.
3. Give the standard fix per layer: LB pair, stateless app replicas, DB primary/replica with auto failover.
4. Mention statelessness explicitly, redundant servers with local session state are not actually redundant.
5. Add circuit breakers for the "slow dependency drags everyone down" failure mode.
6. Close by naming the region itself as the final SPOF, and when multi-region is actually worth it.

#### Common follow-up: How would you find SPOFs in a system you did not build?

Ask for or draw the architecture diagram, then apply the same trace-the-request exercise: follow one request end to end and count instances at every hop. This works even on unfamiliar systems because it does not require deep implementation knowledge, only an accurate picture of the topology, which is exactly the kind of structured thinking interviewers want to see applied to a system you are seeing for the first time.

Removing single points of failure is never fully finished, it is an ongoing discipline of tracing request paths, questioning every box with a count of one, and validating fixes with real game days rather than trusting they work in theory.

- Redundancy at one layer is worthless if any other layer in the request path has none
- Automated failover beats manual failover, since manual processes depend on a human being available and correct
- Game days and written runbooks turn untested redundancy into redundancy you can actually trust
- Third-party vendors and even a single knowledgeable engineer can be SPOFs just as much as a server

Naming the specific failure domain each fix defends against (a single machine, a rack, an availability zone, a region) shows a level of precision interviewers are specifically listening for, rather than a generic "add redundancy everywhere" answer.

## 11. Key Takeaways

- A SPOF is any single component whose failure takes the whole system down.
- Redundancy at one layer is not enough; every layer a request touches must be checked.
- Load balancers need a standby too, not just the servers behind them.
- Databases need a replica plus automated (not manual) failover.
- App servers are only truly redundant if they are stateless.
- Circuit breakers stop one failing dependency from cascading into everything that calls it.
- The region itself is the final SPOF; multi-region fixes it, at real cost, for systems that need it.
- Audit by drawing the system and asking "what if this dies right now?" for every single box.
