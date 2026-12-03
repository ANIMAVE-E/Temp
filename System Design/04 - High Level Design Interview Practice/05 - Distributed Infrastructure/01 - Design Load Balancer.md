# Design Load Balancer

*High Level Design Interview Practice › Distributed Infrastructure*

Difficulty: **Medium** · Asked: **High** · Companies: Amazon, Google, Cloudflare · Full Access

Source: https://algorithmxlr8.io/hld-problems/design-load-balancer

## 1. Problem Statement

Most system design interviews ask you to build a product that happens to sit behind a load balancer, a URL shortener, a chat app, a video platform, and the load balancer is treated as a box you draw once and never open again. This document flips that. The system being designed here is the load balancer itself: the thing every other system in this kind of interview quietly assumes already exists and just works.

Think about what a load balancer actually does, stripped of the jargon for a second. Picture a small doctor's office with one receptionist and ten waiting patients, but three doctors sitting idle in three different rooms. The receptionist's entire job is to glance at who just walked in, notice which doctor is free or about to be, and send the patient to the right room, all in the time it takes to say a name out loud. A load balancer is that receptionist, except instead of ten patients an hour it might be handling a hundred thousand requests a second, and instead of three doctors it might be routing across a fleet of servers spread across multiple continents, and it has to make that same fast decision correctly, every single time, without ever becoming the reason the whole office grinds to a halt.

1.1 What exactly are we building

At its core, this is a distributed system that accepts inbound connections on behalf of a pool of backend servers, spreads each one across that pool using a configurable algorithm, continuously verifies which backends are actually healthy, optionally terminates TLS on the client's behalf, and, critically, does all of this without itself becoming the single point of failure that everything else in the architecture now depends on.That last clause is the twist that makes this problem genuinely interesting rather than a checkbox exercise. Every other system in this course gets to treat its load balancer as a solved problem sitting outside the design. Here, the load balancer is the design, and it has to solve its own high availability problem using the exact same tools, redundancy, health checking, and failover, that it hands out to everything behind it.

---

## 2. Functional Requirements

### 2.1 The must-haves

- **Accept and distribute traffic:** take incoming connections or requests on behalf of a pool of backend servers and hand each one to exactly one healthy backend.
- **Support both L4 and L7 modes:** raw TCP/UDP forwarding for protocols that need it, and HTTP-aware routing on path, header, or cookie when the workload calls for it.
- **Run a choice of algorithms:** round robin, weighted round robin, least connections, least response time, consistent hashing, and IP hash, selectable per backend pool.
- **Continuously health check every backend:** detect a failing instance and pull it from rotation automatically, then restore it automatically once it recovers.
- **Add, remove, and reweight backends with zero downtime:** a fleet that is constantly scaling up and down cannot require a restart of the load balancer to reflect that.

### 2.2 The features that make it production-grade

- **TLS termination and passthrough:** decrypt once at the edge when backends should not have to manage certificates, or forward encrypted traffic untouched when they must.
- **Session persistence:** optionally pin a client to the same backend across a session, for the backends that are not yet fully stateless.
- **Graceful connection draining:** let in-flight requests on a backend finish before that backend is removed, instead of cutting them off mid-response.
- **Observability:** per-backend and per-node metrics, request logs, and health status, all exposed in a form a monitoring system can consume.
- **An administrative API:** a programmatic way to register backends, change weights, and adjust routing rules without touching a config file by hand.

### 2.3 What is explicitly out of scope

This document is not designing the backend application itself, only what fronts it. It is also not designing a full API gateway or service mesh, the kind of system that also handles authentication, request transformation, and fine-grained business routing, though the line between a sophisticated L7 load balancer and a lightweight API gateway is genuinely blurry, and that overlap gets called out explicitly wherever it matters.

---

## 3. Non-Functional Requirements

### 3.1 Scalability

The load balancer tier has to scale horizontally with traffic, adding nodes as request volume grows, without any single node becoming a ceiling on the whole system's throughput.

### 3.2 Availability

This is the requirement that matters more here than in almost any other system design problem. If the load balancer is down, everything behind it is unreachable, no matter how healthy those backends actually are. The load balancer has to be more available than the services it protects, not merely as available.

### 3.3 Reliability

A routing decision, once made, should be correct: traffic should never land on a backend that the health checker already knows is down, and a backend that is intentionally draining should never receive a brand new request.

### 3.4 Performance

The load balancer itself should add negligible latency to every request it touches, ideally well under a millisecond for the routing decision, since that overhead is paid on every single request that flows through the system, forever.

### 3.5 Fault Tolerance and Consistency

A single backend failing, a single LB node failing, even a single availability zone failing, should degrade the system gracefully rather than taking it down entirely. Routing state can afford to be eventually consistent across nodes; a client's actual request cannot afford to be dropped.

### 3.6 Security

The load balancer sits at the network edge, which makes it both the first line of defense and the first target. It needs to handle TLS correctly, authenticate and authorize its own administrative API, and absorb abusive traffic before that traffic ever reaches a backend.

### 3.7 Putting numbers on it

| Requirement | Target |
|---|---|
| Routing decision latency added (p99) | Under 1 millisecond |
| Availability | 99.99%, about 52 minutes of downtime a year |
| Peak throughput | Around 116,000 requests per second across the fleet |
| Peak concurrent connections | Around 1,000,000 across the fleet |
| Backend failure detection | Unhealthy backend removed from rotation within 5 to 10 seconds |

---

## 4. Clarifying Questions

### 4.1 Why bother asking at all

It would be easy to walk into this problem and just start drawing boxes, everyone already has an intuitive sense of what a load balancer does. That intuition is exactly the trap. The right set of clarifying questions here changes the entire shape of the design, L4 versus L7 alone determines whether path-based routing is even possible, and whether sessions need pinning determines whether the design has to fight against horizontal scalability or not.

- Is this L4, L7, or does it need to support both, depending on the protocol behind it?
- What is the expected peak in requests per second and concurrent connections?
- Is this a single-region deployment, or does it need to span multiple regions with global routing?
- Are the backends stateless, or is session persistence a hard requirement for some of them?
- Who owns TLS termination, the load balancer or the backend itself?
- Is this a piece of software being built from scratch, or is the real question how to configure and operate an existing appliance or a managed cloud offering?
- What availability SLA is this design being held to, and what is the acceptable failover time if the active load balancer itself goes down?

---

## 5. Assumptions & Constraints

### 5.1 Traffic assumptions

This design assumes a large web platform with 20 million daily active users, averaging 100 requests per user per day, spread across a mix of HTTP and HTTPS traffic. It assumes backends are mostly stateless but that a meaningful minority still rely on session persistence, which is exactly the tension explored in depth in §16. Traffic is assumed to be bursty rather than flat, with peaks running roughly five times the daily average.

### 5.2 Business and system constraints

The load balancer tier must be deployable across at least three regions to serve a global user base with acceptable latency, and it must survive the loss of any single node, any single availability zone, and even an entire region, without a full outage. It is assumed that backends expose a lightweight health endpoint the load balancer can probe, and that a control plane, however small, exists to hold configuration and backend registry state durably.

---

## 6. Capacity Estimation

This is the part of a system design interview that separates people who have actually reasoned about scale from people who have only read the word "scale" in a blog post. The numbers here do not need to be exact, they need to be roughly right, and more importantly, they need to visibly shape the decisions that follow in §7 onward.

### 6.1 How many connections and requests are we actually talking about

![Every incoming connection triggers exactly one routing decision, no matter how many are happening at once](../images/design-load-balancer/1785207966997-281672578.png)

Start with the daily total. 20 million daily active users, each firing off roughly 100 requests a day, works out to 20,000,000 * 100, which is **2 billion requests a day**. Divide that by the number of seconds in a day, 2,000,000,000 / 86,400, and the average lands right around **23,150 requests per second**. That number alone is almost boring, plenty of single machines can push tens of thousands of requests a second.

Real traffic is not flat, though. It spikes around lunch, around evenings, around whatever event is driving people to the platform that day. A sane design targets somewhere around five times the average for peak capacity, which puts peak throughput at roughly 23,150 * 5, or **just over 115,000 requests per second**. That is the number that actually sizes this fleet, not the 23,150 average.

### 6.2 How much state does a single LB node hold in memory

Assume roughly 5% of daily active users are connected concurrently at any given peak moment, thanks to HTTP keep-alive holding connections open between requests. That is 20,000,000 * 0.05, or **1,000,000 concurrent connections** spread across the entire fleet at peak. Each connection entry, a five-tuple, the backend it is pinned to, a little bit of session bookkeeping, weighs in at around 250 bytes. Spread evenly across a fleet of roughly 30 active nodes, that is about 33,333 connections per node, times 250 bytes, or **a little over 8 megabytes per node**. Trivial, and it is worth sitting with why: unlike a database holding petabytes of business data, a load balancer's own state is deliberately small, which is exactly what makes it possible to fail one node over to another in seconds rather than minutes.

### 6.3 Bandwidth

Assume an average request plus response pair weighs around 2 kilobytes combined. At the peak of 115,000 requests a second, that is 115,000 * 2 kilobytes per second, or roughly **230 megabytes a second**, about 1.86 gigabits, in aggregate across the whole fleet. Spread across 30 nodes, that is under 8 megabytes a second per node, comfortably inside even a modest network interface. The real constraint on a load balancer node is almost never raw bandwidth, it is CPU spent on TLS handshakes and the number of new connections it can accept per second, which is exactly why §16.12 spends real time on the termination-versus-passthrough decision.

### 6.4 A quick gut check: what if we are wrong by 10x

![A load balancer design worth trusting keeps working even when the real peak comes in far above the estimate](../images/design-load-balancer/1785207975712-806414249.png)

If real peak traffic came in at ten times this estimate, roughly 1.15 million requests a second and 10 million concurrent connections, does this design survive? Yes, and that is the entire point of building the LB tier around horizontal scaling from the start, covered in full in §17. More nodes, spread across more regions behind an anycast layer, is the same lever pulled harder. Nothing about the architecture itself needs to change, only the size of the fleet running it.

---

## 7. High-Level Architecture

![The full system in one picture: anycast DNS routes to a regional load balancer pair, which spreads traffic across a backend pool while a health checker and config store keep the routing table current](../images/design-load-balancer/1785207986264-150497113.png)

This is the full picture. Everything from here to the end of this section, the data path, the control plane, the microservices behind the control plane, and the load balancer tier itself zoomed in, is really just a closer look at one piece of what is already shown above.

Here is the idea that shapes everything else in this design: the path a request actually travels through, listener to routing engine to backend, has almost nothing in common with the path that keeps that routing decision correct, health checks, config pushes, and an admin API. Those are two different systems wearing one name. The first has to be blazingly fast and touches every single request. The second can afford to be a little slower and touches nothing user-facing directly, it only ever updates the map the first one reads from.

### 7.1 The data path

![A request travels from client to load balancer to the chosen backend and the response travels straight back](../images/design-load-balancer/1785207996343-178053631.png)

A client opens a connection or sends a request. The load balancer's routing engine picks a backend using whichever algorithm is configured for that pool, forwards the request, and relays the response back. For an L4 balancer this is pure byte forwarding; for an L7 balancer it means actually parsing the HTTP request first. Either way, this path sees every single request this system will ever handle, which is why §16 exists as its own extra-deep section rather than a subsection of this one.

### 7.2 The control plane

![The health checker and the admin API both feed the same config store, which pushes the live routing table down to the data plane](../images/design-load-balancer/1785208013210-820593892.png)

The health checker continuously probes every backend and the admin API continuously accepts operator changes, weight updates, new registrations, drains. Both write into a shared config store, and that config store is the single source of truth that gets pushed down to every data-plane node. Notice that this path never touches a client request directly, it only ever changes what the data path in §7.1 sees the next time it makes a decision.

### 7.3 Reading that diagram left to right

Follow the arrows in the overall diagram and the whole design falls into place. A client request enters through **anycast DNS**, which resolves to whichever regional load balancer pair is actually closest to that client. The **active** node in that pair does the real routing work, while the **passive** standby sits idle, exchanging heartbeats, ready to take over the moment the active node stops responding, the exact mechanism covered in full in §16.13. Off to the side, the **health checker** is constantly probing every backend and writing status changes into the **config store**, which is the same store the **admin API** writes to when an operator registers a new backend or changes a weight. Every data-plane node polls or subscribes to that config store, so a health status flip or a weight change shows up on the next request, not on the next deployment. Metrics flow out asynchronously onto a queue toward monitoring, which is why that edge is drawn separately from the request-serving path itself.

### 7.4 Control-Plane Microservices Architecture

![Zooming into the control plane: an admin API, a backend registry service, a health check service, and a config distribution service each own one narrow job](../images/design-load-balancer/1785208026336-715633251.png)

Zooming into "the control plane" as a single blob hides an important decision: it is not one application, it is a handful of small, independently deployable services, each owning one narrow responsibility. The **backend registry service** owns the authoritative list of backends and their metadata, backed by its own database. The **health check service** only ever writes probe results into that registry, it never talks to a client. The **config distribution service** takes a versioned snapshot of the registry and pushes it out to every data-plane node, so a node restarting mid-deploy always picks up a known-good version rather than a half-written one. Splitting these apart means a slow health check service, say because a backend is timing out on probes rather than responding, can never block a completely unrelated weight update from an operator going through the admin API.

### 7.5 Zooming into the load-balancer tier itself

![Zooming into the load balancer tier itself: a global anycast layer routes to the nearest region, and each region runs its own active and standby load balancer pair](../images/design-load-balancer/1785208034495-699436715.png)

One box labeled "load balancer" hides a real, two-tier structure once you zoom in, and this is worth being precise about because it comes up in almost every follow-up question an interviewer will ask. A **global layer**, DNS-based or anycast, first routes an incoming request to the nearest healthy region. Only after that does a **regional layer** take over, and within that region, the actual routing across app instances happens, backed by its own active-passive pair for local failover. This two-tier shape is exactly why the multi-region discussion in §18.3 matters, without it, that first global routing decision would have nowhere useful to send traffic in the first place.

### 7.6 What is actually inside a single LB node

![Inside a single load balancer node: a listener hands off to TLS termination, then a routing engine consults the session table before picking a backend](../images/design-load-balancer/1785208046399-629018518.png)

Inside that one box called "LB node" sits a **listener** accepting raw connections, a **TLS termination** module decrypting them when configured to, a **routing engine** that consults the session table before running the configured algorithm, and finally an outbound connection to whichever backend won. Keeping TLS termination as a distinct stage matters, it means the routing engine downstream never has to know or care whether the original request arrived encrypted.

---

## 8. Core Components

### 8.1 Listener / Connection Acceptor

The listener is the first thing a client's packet touches. It accepts the raw TCP connection, and for L4 mode, that is nearly the entire job, hand the connection to the routing engine and get out of the way. For L7 mode it also has to buffer enough of the request to know it has a complete HTTP request to hand off. Scaling this component is mostly about the operating system's connection-handling limits, file descriptors, ephemeral port ranges, and the SYN backlog, more than it is about application logic.

### 8.2 Routing Engine

This is the piece that actually runs the chosen algorithm from §16, whether that is round robin, weighted round robin, least connections, or consistent hashing. It reads from the backend pool's current healthy list and, if session persistence is enabled, checks the session table before falling back to the algorithm at all. This component has to be fast above everything else, since its cost is paid on every single request.

### 8.3 Health Checker

Runs both active probes on a fixed interval and, in more sophisticated deployments, passively watches real traffic for signs of trouble, both covered in depth in §16.9. Its only real output is a health status flip that gets written into the backend pool, it never touches a client request directly.

### 8.4 Backend Pool / Server Registry

The authoritative, in-memory list of every backend behind this load balancer, along with its weight, current health status, and current connection count. Every other component reads from this one; nothing writes a routing decision without consulting it first.

### 8.5 Session Table

Maps a client's session identifier to the backend it was first pinned to, so an L7 load balancer running sticky sessions can honor that pin on every subsequent request. Entries need a TTL, otherwise this table grows without bound as clients come and go.

### 8.6 TLS Termination Module

Handles the TLS handshake, certificate presentation, and decryption when the load balancer owns TLS rather than passing it through untouched to the backend. This is usually the single most CPU-expensive part of the entire data path, which is exactly why §6.3 flagged CPU, not bandwidth, as the real bottleneck to watch.

### 8.7 Admin API and Config Distribution

The programmatic surface operators and automated tooling use to register backends, adjust weights, and trigger drains, backed by the config distribution service from §7.4 that pushes every change out to the full fleet of data-plane nodes.

### 8.8 How these pieces actually talk to each other

![The routing engine sits at the center, consulting the health checker, the backend pool, and the session store on every request](../images/design-load-balancer/1785208055558-803745542.png)

The routing engine is the hub. It never talks to a client directly, that is the listener's job, and it never probes a backend directly, that is the health checker's job. It only ever reads the backend pool's current state and, when persistence is configured, the session table, then makes one decision and hands the connection off. Keeping the routing engine this narrow is what keeps the hot path fast enough to meet the sub-millisecond target from §3.7.

---

## 9. API Design

### 9.1 Registering a backend

A new instance coming online calls this endpoint, or is registered on its behalf by an orchestrator like a deployment pipeline, to join a backend pool. It supports an idempotency key so a retried registration call, say after a network blip on the caller's side, cannot accidentally create the same backend twice.

**java**

```java
POST /admin/v1/pools/checkout-pool/backends
Idempotency-Key: reg-9f3a21-attempt-1

{
  "host": "10.0.4.17",
  "port": 8080,
  "weight": 100,
  "maxConnections": 5000
}

Response 201 Created
{
  "backendId": "be-9f3a21",
  "poolId": "checkout-pool",
  "status": "PENDING_HEALTH_CHECK",
  "registeredAt": "2026-07-24T10:15:00Z"
}
```

### 9.2 Draining and deregistering a backend

Draining is a distinct, gentler operation from an outright delete. It stops new connections from being routed to a backend while letting existing ones finish naturally, which is what makes a deployment or a scale-down safe rather than disruptive.

**java**

```java
POST /admin/v1/pools/checkout-pool/backends/be-9f3a21/drain
{
  "drainTimeoutSeconds": 30
}

Response 202 Accepted
{
  "backendId": "be-9f3a21",
  "status": "DRAINING",
  "connectionsRemaining": 142
}

DELETE /admin/v1/pools/checkout-pool/backends/be-9f3a21
Response 204 No Content
```

### 9.3 Health status query

Exposes the exact state the health checker is currently tracking for a given backend, useful both for a human debugging a flapping instance and for an automated dashboard.

**java**

```java
GET /admin/v1/pools/checkout-pool/backends/be-9f3a21/health

Response 200 OK
{
  "backendId": "be-9f3a21",
  "status": "HEALTHY",
  "consecutiveSuccesses": 12,
  "lastCheckedAt": "2026-07-24T10:22:41Z",
  "lastLatencyMs": 8
}
```

### 9.4 Updating routing weights

Weight changes take effect on the very next config push, without a restart, which is exactly what makes gradual traffic shifting, canary rollouts included, possible in the first place, a theme picked back up in §27.

**java**

```java
PATCH /admin/v1/pools/checkout-pool/backends/be-9f3a21
{
  "weight": 50
}

Response 200 OK
{
  "backendId": "be-9f3a21",
  "weight": 50,
  "updatedAt": "2026-07-24T10:25:03Z"
}
```

### 9.5 What a client of the admin API sees when things go wrong

![An operator call to the admin API updates the backend registry, which the routing engine reads on the very next request](../images/design-load-balancer/1785208068825-75026104.png)

A conflicting operation, trying to update the weight of a backend that is already mid-drain, does not fail silently. It returns a specific, machine-readable error so the caller, usually an automated deployment pipeline, knows exactly what state the backend was actually in.

**java**

```java
Response 409 Conflict
{
  "error": "BACKEND_ALREADY_DRAINING",
  "message": "Backend be-9f3a21 is already draining and cannot accept a new weight update",
  "requestId": "req-4471a9"
}
```

---

## 10. Database Design

![A backend pool contains many backends, each of which produces health check results and is governed by routing rules](../images/design-load-balancer/1785226996594-140701180.png)

At the center of the control plane's own storage sits the **backend** record itself: backend_id as the primary key, the pool_id it belongs to, its host and port, its configured weight, and its current status. A **backend pool** groups backends that serve the same logical service, and a **routing rule** attaches path or host-based matching to a pool for L7 deployments. **Health check results** are append-only, one row per probe, which is what lets the health checker in §16.9 look back at a short recent window rather than trusting a single point-in-time flag.

It is worth being clear about what this database is not: it is not on the hot path of a single client request. The routing engine in §8.2 reads an in-memory snapshot of this data, refreshed on a config push, never the database directly. That separation is the entire reason a routing decision can stay well under the one-millisecond target from §3.7 even though the underlying registry lives in a real, persistent store.

### 10.1 What the hot query actually looks like

The query that actually matters here is not a per-request lookup, it is the one the config distribution service runs on every push cycle: fetch every healthy backend for a given pool, ready to be turned into the in-memory routing table every data-plane node holds.

**java**

```java
SELECT backend_id, host, port, weight
FROM backends
WHERE pool_id = 'checkout-pool'
  AND status = 'HEALTHY';
```

A composite index on (pool_id, status) keeps this fast even as the registry grows to thousands of backends across hundreds of pools, since every single config push touches exactly this shape of query, over and over, for as long as the system runs.

---

## 11. Data Modeling Decisions

### 11.1 SQL vs NoSQL for the control plane

Look closely at how the registry from §10 actually gets used: config distribution reads it in full, in bulk, on every push cycle, and the admin API writes to it one backend at a time. There are no complex joins in the hot path, and the total number of rows, even at a fleet of thousands of backends, is small enough that a relational database handles it without breaking a sweat. A plain relational table, with the composite index from §10.1, is a perfectly reasonable choice here, arguably the simplest one that still gives strong consistency for what is genuinely a small amount of authoritative state.

NoSQL becomes worth reaching for specifically when this control plane itself needs to run at a scale where a single relational primary becomes the bottleneck, think a cloud provider running this as a multi-tenant product across millions of customer backend pools. At that scale, a key-value or wide-column store partitioned by pool_id plays more naturally with horizontal scaling than a single relational instance does.

### 11.2 Partitioning and Sharding the registry

![The backend registry is partitioned by pool id so no single partition has to hold every backend in the fleet](../images/design-load-balancer/1785208084697-765179188.png)

Partition by pool_id. Every read this system does, the config push in §10.1 included, is already scoped to one pool at a time, so partitioning along that same boundary means the vast majority of queries touch exactly one partition instead of scattering across the whole registry.

### 11.3 Picking an actual technology

Naming a real technology, rather than just the category, tends to land well in an interview. **PostgreSQL** is a strong, boring, reliable choice for the registry at the scale this document has estimated, strong consistency for a small amount of critical state, mature replication, and an ecosystem every operations team already knows. If this control plane needed to run as a genuinely global, multi-region, massive-multi-tenant product, something like **DynamoDB** or **Cassandra** would be worth reconsidering, for the same horizontal-write-scaling reasons discussed throughout this course.

---

## 12. High-Level Data Flow

### 12.1 Write flow

![A configuration change flows from an operator through the admin API into the config store and out to every load balancer node](../images/design-load-balancer/1785208091988-73227751.png)

An operator, or more commonly an automated deployment pipeline, calls the admin API to register a backend, change a weight, or trigger a drain. That call lands in the config store, which bumps a version number, and the config distribution service picks up that new version and pushes it out to every data-plane node in the fleet. Start to finish, this is one write and one fan-out, and it is explicitly allowed to take a few seconds to fully propagate, since it never sits between a client and a response.

### 12.2 Read flow

![A client request flows into the load balancer, gets matched to a backend by the routing algorithm, and the response flows straight back](../images/design-load-balancer/1785208099981-478075957.png)

A client sends a request. The routing engine checks the session table if persistence is enabled, otherwise it runs the configured algorithm straight against the current healthy backend list, forwards the request, and relays the response back. This is the path that has to complete in well under a millisecond of added latency, and it never once touches the actual database from §10, only the in-memory snapshot that the write flow above keeps current.

Notice how differently these two flows are allowed to treat time. The write flow can tolerate a few seconds of propagation delay across the fleet, that lag is the deliberate trade-off explored fully in §19. The read flow cannot tolerate delay at all, it is the thing every other requirement in this document ultimately exists to protect.

---

## 13. Detailed Workflows

### 13.1 The happy path

The two flows in §12 already describe the happy path directly: a healthy backend list, a fast routing decision, a forwarded request, a relayed response. This is what the overwhelming majority of traffic looks like on any given day.

### 13.2 When things go wrong

![A backend that fails three consecutive probes gets pulled from rotation and its share of traffic quietly moves to the backends still standing](../images/design-load-balancer/1785208107211-959706004.png)

- **A backend stops responding mid-connection:** the load balancer detects the broken connection, and for a new incoming request, simply does not consider that backend again once the health checker has flagged it.
- **The active LB node itself dies:** the passive standby from §16.13 promotes itself within seconds, using the exact heartbeat mechanism described there.
- **A config push fails to reach one node:** that node keeps serving traffic on its last known-good routing table rather than falling over, and simply retries the push, which is the availability-favoring stance explained in §19.
- **All backends in a pool are simultaneously unhealthy:** the load balancer has nothing correct to route to, and the honest answer is a fast, explicit error back to the client rather than a silent hang, covered again as an edge case in §26.

### 13.3 A concrete walkthrough

![Rohan's checkout request survives a failing backend because the load balancer already knew to route around it](../images/design-load-balancer/1785226999577-859545447.png)

Numbers and diagrams are useful, but it helps to ground all of it in one specific story. Rohan is checking out on a retail site during a flash sale, and his request happens to get routed to a backend called web-07, which, unknown to him, has just started timing out on every request because of a stuck database connection on its end. The load balancer forwards his request to web-07, waits, gets nothing back within its configured timeout, and immediately retries the same request against web-12, a backend it already knows is healthy. Rohan gets his 200 response and never notices anything happened.

In parallel, the health checker has been probing web-07 on its normal interval, and this is its third consecutive failed probe, which crosses the unhealthy threshold from §16.9. It writes that status change into the registry, an alert fires, and Priya, the on-call engineer, gets paged. By the time she opens her laptop, web-07 has already been pulled out of rotation for several minutes, quietly, without a single other user experiencing what Rohan almost did. She restarts the instance, the health checker sees three consecutive successful probes, and web-07 rejoins the pool on its own, no manual re-enable required.

---

## 14. Caching Strategy

![A load balancer node caches DNS resolutions, TLS session tickets, and the consistent hash ring itself, not application data](../images/design-load-balancer/1785208118616-358007469.png)

It is worth being precise about what "caching" even means for a system like this, since a load balancer does not cache application data the way a typical backend does. What it caches is the state it needs to make its own job faster: a resolved DNS lookup for an upstream it talks to, a TLS session ticket so a returning client can skip a full handshake, and the current consistent hash ring from §16.6, rebuilt only when the backend set actually changes rather than on every single request.

### 14.1 Eviction and invalidation

DNS and TLS session caches use a straightforward TTL, they age out naturally and get refreshed on the next lookup. The hash ring and the healthy-backend snapshot, by contrast, are invalidated explicitly the moment a config push arrives, never left to expire on a timer, because stale routing state is a correctness bug, not a performance nuisance.

> **A word on cache staleness across nodes**
> 
> A config push does not land on every node in the fleet at exactly the same instant. For a few hundred milliseconds during propagation, different nodes may be routing off slightly different snapshots of the backend list. That window is deliberately tolerated rather than solved with a synchronous, all-or-nothing update, for the same availability-over-consistency reasoning laid out in full in §19.

### 14.2 What is cached where, specifically

The session table from §8.5 is technically a cache too, a mapping from session id to backend that exists purely to avoid recomputing an assignment that was already made. It gets its own TTL, distinct from DNS or TLS caching, because losing a session pin is a user-visible event, covered in depth in §16.11, not just a minor performance hit.

---

## 15. Message Queues & Asynchronous Processing

![Health and metric events get published once and consumed independently by a metrics aggregator and an alerting service](../images/design-load-balancer/1785208123242-90366478.png)

Every health check result and every per-request metric gets published onto a queue rather than written synchronously into a metrics store on the request path. The routing engine publishes and moves on immediately, which means a slow or even temporarily broken metrics pipeline can never add so much as a millisecond to an actual routed request.

### 15.1 Kafka or a simpler queue

**Kafka** is worth reaching for if there is ever a need to replay historical health check results, say to reconstruct exactly when a backend started degrading during an incident review, since it retains a full ordered log rather than deleting a message the moment it is consumed. A simpler, fully-managed queue like **SQS** is a perfectly reasonable starting point if all that is needed is reliable, at-least-once delivery of metric events with no replay requirement.

---

## 16. Load Balancing Strategy

Every other section in this document exists to support this one. This is, after all, a document about designing a load balancer, and the actual balancing logic, the algorithms, the health checking, the session handling, the high availability of the load balancer itself, is the part that separates a real design from a diagram with a box labeled "load balancer" on it. It gets more room here than any other section, deliberately.

### 16.1 L4 vs L7: what is the actual difference

![An L4 balancer sees only the IP address and port of a packet, while an L7 balancer reads the entire HTTP request](../images/design-load-balancer/1785208126597-359196555.png)

An **L4, transport-layer, load balancer** makes its routing decision purely from the IP address and port in a packet header. It has no idea what HTTP path is being requested, what cookie is attached, or what the request body contains, and it does not need to, it is just forwarding connections. That ignorance is a feature: with nothing to parse, an L4 balancer can push enormous throughput at very low latency, and it works equally well for protocols that have nothing to do with HTTP at all, raw TCP services, UDP-based game servers, database connections.

An **L7, application-layer, load balancer** actually reads the request. It can route a POST /api/v1/orders to an orders service while sending a GET /api/v1/search to an entirely different search service, all through the same public endpoint, and it can make that decision based on a header, a cookie, or even the request body. That intelligence has a cost: parsing HTTP, and usually terminating TLS to be able to read it at all, is meaningfully more CPU-expensive per request than L4's simple byte forwarding.

| Dimension | L4 | L7 |
|---|---|---|
| What it sees | IP address and port only | Full HTTP request: path, headers, cookies, body |
| Routing intelligence | None, pure connection forwarding | Can route by path, host, header, or cookie |
| Performance overhead | Very low, near wire speed | Higher, must parse and often terminate TLS |
| TLS handling | Usually passthrough | Usually terminates |
| Best fit | Raw TCP/UDP, non-HTTP protocols, extreme throughput | Microservices, path-based routing, A/B testing |

Neither one is universally correct. A payments platform running a mix of HTTP APIs and a raw TCP protocol for internal service-to-service calls often runs both at once, L4 in front of the TCP services, L7 in front of everything HTTP, and that mixed deployment is a completely normal answer to give in an interview rather than a compromise to apologize for.

### 16.2 Round robin

The simplest algorithm there is: cycle through the backend list in order, one request each. Three identical backends, A, B, and C, receiving nine requests, get exactly three apiece. It works beautifully precisely when its one assumption holds: every backend has equal capacity and every request costs roughly the same to serve. The moment either of those stops being true, round robin quietly starts sending equal shares of traffic to unequal machines, which is exactly the gap weighted round robin closes.

### 16.3 Weighted round robin

Give each backend a weight reflecting its actual capacity, say a 5 vCPU instance gets weight 5, a 3 vCPU instance gets weight 3, and a smaller 2 vCPU instance gets weight 2, and the algorithm should send traffic in that same 5 to 3 to 2 proportion rather than splitting it evenly. Naive weighted round robin does this by just repeating each backend weight times in a row, A, A, A, A, A, B, B, B, C, C, which technically hits the right ratio but bursts five requests at the biggest backend before touching anything else, exactly the kind of momentary imbalance a smoothed version avoids.

The smooth version used by servers like nginx tracks a running current weight per backend, adds each backend's static weight to it on every pick, selects whichever backend now has the highest running total, and then discounts that winner by the total weight across all backends. Tracing it by hand for weights 5, 3, and 2 across ten picks produces the sequence A, B, C, A, A, B, A, C, B, A, five A picks, three B picks, two C picks, matching the configured ratio exactly, while never sending more than two of the same backend back to back. That smoothing is the entire reason production load balancers use this version instead of the naive one.

### 16.4 Least connections

Round robin and weighted round robin both assume every request costs roughly the same to serve, and that assumption breaks the moment request duration varies a lot. Picture backend A already holding 40 long-lived connections, maybe it is serving a handful of slow, streaming responses, while backends B and C are sitting at 5 connections each. Round robin would still cheerfully send every third new request to A, piling onto an instance that is already the most loaded one in the pool. Least connections instead looks at the live connection count on each backend and always picks whichever one currently has the fewest, correctly steering new traffic toward B and C until the numbers even back out.

### 16.5 Least response time

Least connections is a good proxy for load, but it is still only a proxy. Picture backend D holding just 2 connections, each one a slow, 800 millisecond database-heavy query, next to backend E holding 10 connections, each a fast 20 millisecond lookup. Least connections alone would favor D, the exact opposite of what should happen, since D is actually the more overloaded machine per unit of useful work. Least response time factors in actual measured latency alongside connection count, and correctly favors E despite its higher raw connection number, because E is demonstrably the more responsive backend right now.

### 16.6 Consistent hashing for cache-affinity workloads

![A key lands on the hash ring and gets assigned to whichever backend node sits next going clockwise](../images/design-load-balancer/1785208129960-105122487.png)

None of the algorithms above care which specific backend a given request lands on, only that load stays even. Some workloads care a great deal. A caching tier is the classic example: if requests for a given user's session data can land on any backend at random, every single backend ends up holding a partial, mostly-cold copy of that user's data, and the underlying database gets hit far more than it should.

Consistent hashing solves this by placing every backend at several points, virtual nodes, on a hash ring spanning a fixed numeric range, say 0 to 2 to the 32nd. A request key, say user:8842, hashes to a point on that same ring, and gets routed to whichever backend owns the next point clockwise from it. Every request for that same key lands on that same backend, every time, for as long as the ring does not change, which is exactly the affinity a cache-heavy workload needs.

The real payoff shows up when the backend set changes. Add a fourth cache node to a ring that previously had three, and only the keys that happen to fall between the new node's position and its immediate predecessor move, roughly one over the new total number of nodes of all keys, not the whole keyspace. Compare that to a plain modulo hash, hash(key) % N, where changing N from 3 to 4 reshuffles almost every key at once, since the modulus itself changed. That difference, a small, bounded reshuffle instead of a near-total one, is the entire reason consistent hashing exists.

### 16.7 IP hash

A simpler tool for a narrower job: hash the client's IP address to deterministically pick a backend, so every connection from that same IP, across multiple separate TCP sessions, lands on the same backend without needing a cookie at all. That matters for protocols that have no concept of a cookie to set in the first place, which is most non-HTTP traffic.

Its failure mode is worth naming explicitly: an office of 500 employees sitting behind one shared corporate NAT address all hash to the exact same backend, overloading that one instance while every other backend in the pool sits comparatively idle. IP hash is a fine choice when clients are genuinely distributed, and a poor one behind a large shared NAT.

### 16.8 Which algorithm actually wins, and when

| Algorithm | Wins when | Loses when |
|---|---|---|
| Round robin | Backends are truly identical in capacity | Backends differ in capacity, or requests vary wildly in cost |
| Weighted round robin | Backends have known, stable capacity differences | Request cost varies more than backend capacity does |
| Least connections | Request duration varies a lot between requests | Backends are already roughly equal and stateless |
| Least response time | Real backend latency can be measured cheaply | Health probe latency is noisy or unrepresentative |
| Consistent hashing | Cache affinity matters more than perfectly even load | A handful of keys are far hotter than the rest |
| IP hash | Same-client stickiness is needed without cookies | Many clients sit behind one shared NAT or proxy |

### 16.9 Health checking: active probes vs passive detection

![A backend moves from healthy to suspect to unhealthy and only back to healthy after a run of consecutive successful probes](../images/design-load-balancer/1785208132926-889921503.png)

**Active health checking** means the load balancer independently reaches out to every backend on a fixed interval, hitting a lightweight endpoint like /healthz, and judges health purely from that probe's outcome. It catches a backend that has quietly wedged itself even if no real traffic happens to be flowing to it at that exact moment. **Passive health checking** instead watches real requests as they flow through, if a backend starts timing out or returning errors on actual traffic, it gets marked down without ever needing a dedicated probe. The strongest designs run both together: active checks catch a silently broken backend before a real user ever reaches it, and passive checks catch the failure modes an artificial probe endpoint might not reproduce, like a specific slow database query path that only real traffic exercises.

### 16.10 How fast can you safely mark a backend unhealthy

There is real tension buried in this question. Mark a backend down after a single failed probe, and one dropped packet on an otherwise healthy instance yanks it out of rotation for no good reason, a phenomenon called flapping. Wait too long, requiring ten consecutive failures before acting, and real users keep getting routed to a genuinely broken backend the entire time.

A practical middle ground, and the one assumed throughout this document, checks every backend every 2 seconds, and requires **3 consecutive failures** before marking a backend unhealthy, which pulls a truly broken backend out within about 6 seconds. Recovery is made deliberately slower than failure: **2 consecutive successes** are required before a backend is trusted again, roughly 4 seconds of sustained good behavior, which is asymmetric on purpose, quick to distrust, a little slower to trust again, and that asymmetry is what keeps a marginal, barely-recovering backend from bouncing in and out of rotation every few seconds.

> **Why asymmetric thresholds matter**
> 
> A backend recovering from something like a JVM garbage collection pause or a brief database reconnect often looks healthy for one probe and then fails the next one as the underlying issue resurfaces. Requiring more than one clean probe before trusting it again is a small, cheap insurance policy against exactly that pattern.

### 16.11 Session persistence and sticky sessions

![Each client gets pinned to one server by a cookie, and losing that one server means losing every session pinned to it](../images/design-load-balancer/1785208135064-535569839.png)

Some backends still hold state in local memory, a shopping cart, an in-progress multi-step form, a WebSocket connection, and for those, every request from a given client needs to land on the exact same backend for the session to work at all. Sticky sessions solve this the obvious way: the load balancer sets a cookie identifying which backend a client was first routed to, and honors it on every subsequent request.

Here is the problem worth being honest about: sticky sessions actively fight against horizontal scalability. A backend that is quietly overloaded cannot shed its pinned clients to a less busy neighbor, they are stuck there by design. Worse, if that one backend dies, every session pinned to it dies too, there is no other instance holding a copy of that state to fail over to. The real fix is not a cleverer stickiness algorithm, it is removing the need for stickiness entirely by moving session state into a shared store like Redis that any backend can read, which is the direction every mature system eventually moves in, sticky sessions are usually a stepping stone, not a destination.

### 16.12 SSL/TLS termination vs passthrough

![Terminating TLS at the load balancer decrypts once and forwards plain traffic inward, while passthrough keeps every hop encrypted](../images/design-load-balancer/1785208137219-605680101.png)

**Termination** means the load balancer holds the certificate, completes the TLS handshake itself, and forwards plain, unencrypted traffic inward to the backend. This centralizes certificate management in one place and gives the L7 routing engine something it can actually read, which is a prerequisite for path-based routing at all. **Passthrough** means the load balancer never decrypts anything, it just forwards the encrypted bytes, and the backend itself terminates TLS. This keeps traffic encrypted for the entire hop, which some compliance regimes require, but it also means the load balancer is flying blind, an L4 passthrough setup cannot route on an HTTP path it has never actually read.

### 16.13 The load balancer's own single point of failure problem

![An active load balancer holds the virtual IP while a passive standby waits, ready to claim it the moment a heartbeat stops arriving](../images/design-load-balancer/1785208139616-2992877.png)

This is the twist called out back in §1: everything so far has assumed the load balancer itself is always there. It is not, by default, it is one more machine that can crash, run out of file descriptors, or lose network connectivity, and unlike a single backend failing, a load balancer failing takes down every single backend behind it at once, healthy or not.

The classic fix is **active-passive failover** around a shared virtual IP address. The active node holds that IP and serves all traffic. The passive node sits idle, exchanging a heartbeat with the active node every second or two. The instant that heartbeat stops arriving, typically within a few seconds, the passive node claims the virtual IP for itself and starts serving traffic, and clients, who only ever knew about the IP address, not which specific machine held it, never have to be told anything changed.

![The moment the active load balancer stops sending heartbeats, the passive standby claims the virtual IP and starts serving traffic itself](../images/design-load-balancer/1785227001230-603051827.png)

Notice what this costs: the passive node is, by definition, sitting idle almost all the time, paying for capacity that only earns its keep during a failure. That is a real, deliberate trade-off, discussed again in §25, and it is the price of not having a single point of failure at the very front door of the entire system.

### 16.14 Multi-LB fronting: DNS-based vs anycast-based

![DNS-based routing hands the client several addresses to choose from, while anycast lets the network itself route the same address to the nearest healthy location](../images/design-load-balancer/1785208149576-729245744.png)

Active-passive failover solves for one load balancer dying. It does nothing for an entire region going dark. Two broader strategies handle that. **DNS-based multi-LB** returns multiple A records, one per region, and lets either the client or a DNS-level health check decide which one to actually use, simple to reason about, but bound by DNS TTLs, a resolver can keep handing out a dead region's address for as long as its cache says that answer is still valid. **Anycast** takes a different approach entirely: the exact same IP address is announced from every region at once, and the network's own routing layer, via BGP, sends a client's packets to whichever announcing location is topologically closest and currently healthy. Anycast reacts to a regional failure in the time it takes routes to reconverge, typically seconds, rather than waiting out a DNS TTL that could be minutes.

### 16.15 A real cloud load balancer is a fleet, not a box

![A single public endpoint actually hides a whole auto-scaled fleet of load balancer nodes behind it, not one box](../images/design-load-balancer/1785208152446-38700811.png)

Put §16.13 and §16.14 together and the picture that falls out is exactly how a production cloud load balancer, an AWS ALB or ELB, a Google Cloud Load Balancer, actually works under the hood. What looks like a single DNS name or a single IP from the outside is, in reality, an auto-scaled fleet of nodes behind that one entry point, spread across multiple availability zones, individually replaceable, individually unhealthy-able, with the cloud provider's own control plane doing exactly the health checking, config distribution, and failover described throughout this section. Naming that explicitly in an interview, "this is architecturally what an ALB already is, not a simplification of it", tends to land well, because it shows the design converges with what the industry actually ships rather than inventing something novel for its own sake.

---

## 17. Scaling Strategy

![Rising connection counts push the load balancer tier from a small fleet up to a much larger one](../images/design-load-balancer/1785208154479-132382447.png)

### 17.1 Horizontal scaling the LB tier itself

Since LB nodes are stateless with respect to backend data, add more nodes behind the same virtual IP or anycast address and traffic spreads across the larger fleet automatically. This is the primary lever, and it is the one that made the 10x gut check in §6.4 survivable without a redesign.

### 17.2 Vertical scaling limits

A bigger instance helps, more CPU cores for TLS handshakes, a faster network interface, but it hits real ceilings: the operating system's ephemeral port range caps outbound connections per node, and TLS handshake cost scales with CPU in a way that eventually makes horizontal scaling the only real answer once a single node's core count stops growing economically.

### 17.3 What actually triggers a scale-out event

CPU utilization alone is a weak signal for a load balancer, since a node can be CPU-light on forwarding but still close to its connection-table ceiling. A healthier trigger combines active connection count against the estimate from §6.2, CPU spent specifically on TLS handshakes, and new-connections-per-second, scaling out before any single one of those gets close to its configured ceiling, not after.

---

## 18. Database Scaling

![The backend registry runs as a primary with two replicas, so a lost primary still leaves the data readable](../images/design-load-balancer/1785208157609-867365594.png)

### 18.1 Replication of the backend registry

The registry runs as a primary with at least two replicas. Writes, registrations, weight changes, drains, go to the primary; the config distribution service in §7.4 can read from either the primary or a replica, since a few hundred milliseconds of replication lag there is well within the tolerance already established in §14 and §19.

### 18.2 Partitioning

As described in §11.2, partitioning by pool_id keeps any single partition's write volume bounded even as the total number of managed pools grows into the thousands.

### 18.3 Multi-region

![Two regional registries replicate asynchronously to each other so each region keeps working during a cross-region network partition](../images/design-load-balancer/1785208159921-658948343.png)

Each region runs its own registry, replicating asynchronously to the others, so a cross-region network partition never stops a region from serving traffic off its own last-known-good state, it simply falls a little behind on picking up changes made elsewhere until connectivity returns.

### 18.4 Why hashing alone is not quite enough

Partitioning by pool_id assumes pools are roughly similar in size. In practice, one enormous, heavily-trafficked pool can still become a hot partition even with a clean hashing scheme, which is exactly why the consistent hashing discussion in §16.6 matters at the request-routing layer even when a simpler scheme is good enough for the registry's own storage layer.

---

## 19. Consistency & Availability

![Both configuration propagation and health status favor availability and eventual consistency over strict, synchronous agreement](../images/design-load-balancer/1785208162283-996607248.png)

### 19.1 Not every piece of state needs the same guarantee

Config propagation across the fleet is deliberately **eventually consistent**. A weight change or a new backend registration reaching every node within a second or two, rather than atomically everywhere at once, is a trade worth making, because the alternative, blocking every node's routing decisions until every other node confirms the same update, would turn a control-plane hiccup into a full outage of the data path. Health status follows the same logic: a node running on a routing table that is a few hundred milliseconds stale is a far smaller problem than a node that refuses to route anything while it waits for perfect agreement.

This is the practical shape of the CAP theorem for this specific system: when a network partition separates a node from the config store, that node keeps serving traffic on its last known state rather than refusing requests, choosing **availability** over strict consistency, because a load balancer that stops routing is strictly worse than one routing off slightly stale data.

---

## 20. Reliability & Fault Tolerance

![Every tier of the system, load balancer nodes, backends, and the registry database, runs with at least one redundant peer](../images/design-load-balancer/1785208164648-973988495.png)

Reliability here is built the same way at every layer: nothing exists as a single instance. LB nodes run active-passive pairs per region, backends run in pools large enough to absorb one instance failing without a capacity crunch, and the registry runs with replicas, exactly the redundancy stack shown in the diagram above.

### 20.1 Recovery targets

| Metric | Target |
|---|---|
| RTO, recovery time objective | Under 10 seconds for an active LB node failing over to its standby |
| RPO, recovery point objective | Zero loss of routing configuration; in-flight connections on a failed node are dropped and safely retried by the client |

---

## 21. Security Considerations

![SYN cookies and rate limiting at the edge filter out a flood of forged connection attempts before they ever reach the routing engine](../images/design-load-balancer/1785208169109-241731910.png)

The load balancer sits at the network edge, which makes it both the first line of defense for everything behind it and the first thing an attacker actually touches. Its own admin API needs real authentication and authorization, mutual TLS or signed API keys backed by role-based access control, since anyone able to call it can silently redirect an entire pool's traffic. Every certificate it terminates needs to be kept current, and every backend connection it opens, even internally, is worth encrypting rather than assumed to be safely inside a trusted network.

### 21.1 How the load balancer defends against a flood

A **SYN flood** tries to exhaust a server's connection table by opening huge numbers of half-finished TCP handshakes and never completing them. **SYN cookies** defend against exactly this: instead of allocating real state for every incoming SYN, the load balancer encodes enough information into the SYN-ACK response itself to reconstruct the connection only once the client actually completes the handshake, which means a flood of never-completed connections costs almost nothing to absorb. Layered on top of that, per-client connection rate limiting catches abusive but technically valid traffic, and for genuinely large volumetric attacks, beyond what the LB fleet alone can absorb, the honest answer is routing through an upstream scrubbing service or a provider-level DDoS protection layer sitting in front of the anycast tier itself.

---

## 22. Monitoring & Observability

![Load balancer nodes emit metrics continuously, which feed dashboards during the day and page someone the moment a threshold breaks](../images/design-load-balancer/1785208173917-760582450.png)

Every LB node continuously emits request rate, error rate, and latency percentiles, both for itself and broken down per backend, along with connection counts against the ceilings from §17.3. Distributed tracing on the L7 path ties a single request's journey from client to backend together, which turns "why was this one request slow" from a guessing game into a lookup.

### 22.1 What actually pages someone at 2am

Not every metric deserves a page. A single backend flipping unhealthy and getting pulled from rotation is normal, self-healing behavior and belongs on a dashboard, not in someone's pocket. What earns an actual page is a whole pool losing more than a configured fraction of its healthy backends at once, an active LB node failing to fail over to its standby within the RTO from §20.1, or p99 latency added by the routing decision itself climbing well past the sub-millisecond target from §3.7, all signals that something structural is wrong, not just one instance having a bad moment.

---

## 23. Bottlenecks & Single Points of Failure

![Three single points of failure worth naming out loud: an unclustered load balancer node, a single-writer registry database, and a stale DNS cache on the client](../images/design-load-balancer/1785208177845-647771162.png)

The obvious one is a single LB node with no standby, solved outright by the active-passive pairing in §16.13. Less obvious is the registry database's single writer, mitigated by the replication in §18.1, though a genuinely catastrophic primary failure still costs a brief promotion window before writes resume, an acceptable trade given how rarely config actually changes compared to how often requests are routed.

### 23.1 Two more worth naming

- **A stale client-side DNS cache:** a resolver that cached a now-dead region's address for the full length of its TTL keeps sending a client into a dead end regardless of how fast the anycast layer itself reacts, which is exactly why anycast, reacting at the network routing layer rather than depending on DNS at all, is preferred over pure DNS-based failover wherever it is available.
- **A thundering herd on the health checker itself:** probing thousands of backends every 2 seconds from a single health check service can turn that service into its own bottleneck; sharding probe responsibility across multiple health checker instances, each owning a slice of the backend fleet, avoids that.

---

## 24. Trade-Offs

### 24.1 How to keep session state, if it is needed at all

| Approach | The good | The bad |
|---|---|---|
| Sticky sessions at the LB | Simple, works with zero backend changes | Breaks even load distribution, and losing that one backend loses the session |
| Shared session store, e.g. Redis | Any backend can serve any request | One more moving part, and a network hop added to every request |
| Stateless tokens, e.g. JWT | No server-side session state at all | Cannot be revoked instantly, and token size adds to every request |

### 24.2 L4 vs L7, revisited as a trade-off

L4's speed comes directly from its ignorance, and L7's intelligence comes directly at the cost of that speed. Neither is a strictly better default; the honest framing for an interview is that the protocol and the routing requirements decide this, not a general preference for one over the other.

### 24.3 Software vs hardware vs cloud-managed

A hardware appliance, the kind vendors sold for decades before cloud load balancing matured, offers predictable, dedicated performance but is expensive, slow to scale, since scaling means buying another box, and turns into its own fleet-management problem at real scale. A software load balancer running on commodity instances, nginx, Envoy, HAProxy, trades a bit of raw performance for the ability to scale horizontally the same way any other stateless service does. A cloud-managed offering, an ALB or an equivalent, hands the entire high-availability problem described in §16.13 through §16.15 to the provider, at the cost of losing some low-level control. For most teams building on public cloud today, the managed option is the pragmatic default, and the value of this whole document is understanding exactly what that managed service is doing on your behalf.

---

## 25. Cost Optimization

### 25.1 A rough sense of where the money goes

The single biggest lever is right-sizing the fleet against the real numbers from §6 rather than provisioning for a worst case that never arrives, auto-scaling the LB tier the same way §17 scales it, up ahead of a known traffic pattern and back down afterward. The passive standby from §16.13 is a deliberate, ongoing cost, capacity that earns nothing most of the time, and it is worth paying precisely because the alternative, an unprotected single point of failure at the front door of the entire system, is far more expensive the one time it actually matters. TLS termination, being CPU-heavy as established in §6.3, is often cheaper to hand off to purpose-built hardware acceleration or a managed offering's optimized termination path than to keep scaling generic compute purely to keep up with handshake volume.

---

## 26. Edge Cases

### 26.1 A few more worth naming out loud

- **A brand new backend joins during a traffic spike:** sending it full-weight traffic immediately risks overwhelming an instance that has not even finished warming up its own caches; a short ramp-up period that gradually increases its weight avoids that.
- **Every backend in a pool is unhealthy at once:** covered already in §13.2, the correct behavior is a fast, explicit error to the client, never a silent hang waiting for a backend that is not coming back.
- **Clock skew between LB nodes and backends:** health check timestamps and TTL-based session expiry both depend on roughly synchronized clocks; NTP drift large enough to matter is rare but worth monitoring for, since it can make a perfectly healthy backend look intermittently unhealthy.
- **Split brain during active-passive failover:** a network partition that lets both the active and the passive node believe they alone hold the virtual IP is the single most dangerous failure mode in §16.13, resolved with a quorum-based arbitration step rather than letting either side decide unilaterally.

---

## 27. Production Considerations

![A new configuration first takes a small slice of traffic, and only earns the rest once it proves itself healthy](../images/design-load-balancer/1785208182602-749926310.png)

### 27.1 Testing this before it ever reaches production

A routing config change is exactly the kind of thing that should never go straight from zero traffic to everything at once. The weight-update API from §9.4 makes a canary rollout a first-class operation: push a new backend or a new algorithm configuration at a small weight, watch its error rate and latency against the existing fleet for a fixed observation window, and only ramp it up toward full weight once it has proven itself. If it has not, rolling back is just another weight update, not an emergency deploy. The same mechanism doubles as the safe way to test an entirely new load-balancing algorithm in production, on a small, real slice of traffic, before trusting it with all of it.

---

## 28. Future Improvements

![Global server load balancing extends the same idea one level up, routing across entire regional load balancer fleets, not just backends within one](../images/design-load-balancer/1785208185346-827176784.png)

### 28.1 A little more on each

- **Global Server Load Balancing:** the same routing philosophy from §16 applied one layer up, choosing which entire regional fleet a client should be sent to, based on health, latency, and even cost, not just which backend within one region.
- **Adaptive, learned load balancing:** an algorithm that adjusts its own routing weights from observed real-world latency and error patterns rather than relying purely on the static rules in §16, closing the gap between a human-tuned config and what the traffic is actually telling the system.
- **Service-mesh sidecar load balancing:** pushing load-balancing logic out to a lightweight proxy running alongside every service instance, the Envoy-and-Istio model, which trades one central load balancer for a fully distributed one and changes several of the trade-offs discussed throughout §16.

---

## 29. Follow-Up Questions

- "How would you support WebSocket connections that need to stay open for hours?" Treat them as an L4 concern once the initial HTTP upgrade handshake completes, and make sure health checks and connection draining both account for a connection that is expected to be long-lived rather than assumed dead after a normal timeout.
- "What happens if the health check endpoint itself is slow, but the rest of the backend is fine?" That is exactly why passive detection in §16.9 matters alongside active probing, a probe endpoint is still just a proxy for real health, not a guarantee of it.
- "How would you roll out a completely new load-balancing algorithm with zero downtime?" The canary mechanism from §27.1, at a small weight, watched, ramped gradually, exactly as it would for a new backend.
- "What if two regions each think they are the primary during a network partition?" That is the split-brain scenario named in §26.1, resolved through quorum-based arbitration rather than letting either side keep serving unilaterally.
- "How would you rate-limit individual clients without penalizing everyone behind a shared corporate NAT?" Move the rate-limiting key from raw IP to something more specific, an API key or a session token, whenever the client can supply one, and fall back to IP only when it cannot.

---

## 30. Final Architecture Diagram

![Every piece from this document assembled into one system: anycast DNS, an active-passive load balancer pair, a health-checked backend pool, and monitoring that pages an engineer the moment something breaks](../images/design-load-balancer/1785208187841-127980387.png)

Pull back far enough and every earlier section is really just an elaboration on this one picture: a client reaches the nearest region through anycast DNS, an active load balancer node routes each request using whichever algorithm §16 recommends for that workload, a passive standby stands ready to take over the moment a heartbeat stops, a health checker keeps the routing table honest, and monitoring watches the whole thing from the outside, ready to page a human the instant something structural breaks. Every number in §6 exists to justify exactly this shape, and every trade-off in §24 exists to explain why it looks like this instead of something simpler.

---

## Complete Code Implementation

Everything so far has described the shape of the system. This section makes it concrete with real, working code across Java, Python, and C++, five pieces that together carry the routing, health checking, and session logic described throughout §8 and §16. This is not pseudocode, it is a genuine implementation that could be dropped into a real load balancer with minimal changes.

### WeightedRoundRobinBalancer

The smooth weighted round robin algorithm traced by hand in §16.3, implemented exactly as described: bump every backend's running weight, pick the highest, discount the winner by the total.

**java**

```java
import java.util.List;
import java.util.ArrayList;

/**
 * Smooth weighted round robin selects a backend on every call such that,
 * over any window of N calls (N = total weight), each backend is chosen
 * proportional to its weight, while avoiding bursty back-to-back picks
 * of the same high-weight backend, the problem with naive weighted RR.
 */
public class WeightedRoundRobinBalancer {

    private static class Backend {
        final String id;
        final int weight;      // configured, static capacity weight
        int currentWeight;     // mutable running score used for selection

        Backend(String id, int weight) {
            this.id = id;
            this.weight = weight;
            this.currentWeight = 0;
        }
    }

    private final List<Backend> backends;
    private final int totalWeight;

    public WeightedRoundRobinBalancer(List<String> ids, List<Integer> weights) {
        this.backends = new ArrayList<>();
        int sum = 0;
        for (int i = 0; i < ids.size(); i++) {
            backends.add(new Backend(ids.get(i), weights.get(i)));
            sum += weights.get(i);
        }
        this.totalWeight = sum;
    }

    // Every backend's currentWeight is bumped by its static weight each
    // call, the highest currentWeight wins, and the winner's currentWeight
    // is reduced by the total weight so it does not win again until the
    // others have had a fair turn.
    public synchronized String selectBackend() {
        Backend best = null;
        for (Backend b : backends) {
            b.currentWeight += b.weight;
            if (best == null || b.currentWeight > best.currentWeight) {
                best = b;
            }
        }
        best.currentWeight -= totalWeight;
        return best.id;
    }
}
```

**python**

```python
import threading


class _Backend:
    def __init__(self, backend_id, weight):
        self.id = backend_id
        self.weight = weight
        self.current_weight = 0


class WeightedRoundRobinBalancer:
    """Smooth weighted round robin: same nginx-style algorithm as the Java
    version, ported directly so the running current_weight logic matches
    exactly."""

    def __init__(self, ids, weights):
        self.backends = [_Backend(i, w) for i, w in zip(ids, weights)]
        self.total_weight = sum(weights)
        self._lock = threading.Lock()

    def select_backend(self):
        with self._lock:
            best = None
            for b in self.backends:
                b.current_weight += b.weight
                if best is None or b.current_weight > best.current_weight:
                    best = b
            best.current_weight -= self.total_weight
            return best.id
```

**cpp**

```cpp
#include <string>
#include <vector>
#include <mutex>

class WeightedRoundRobinBalancer {
public:
    WeightedRoundRobinBalancer(const std::vector<std::string>& ids,
                                const std::vector<int>& weights) {
        totalWeight_ = 0;
        for (size_t i = 0; i < ids.size(); ++i) {
            backends_.push_back({ids[i], weights[i], 0});
            totalWeight_ += weights[i];
        }
    }

    // Same smooth weighted round robin selection as the Java and Python
    // versions: bump every current weight, pick the max, discount the winner.
    std::string selectBackend() {
        std::lock_guard<std::mutex> lock(mutex_);
        int bestIndex = -1;
        for (size_t i = 0; i < backends_.size(); ++i) {
            backends_[i].currentWeight += backends_[i].weight;
            if (bestIndex == -1 ||
                backends_[i].currentWeight > backends_[bestIndex].currentWeight) {
                bestIndex = static_cast<int>(i);
            }
        }
        backends_[bestIndex].currentWeight -= totalWeight_;
        return backends_[bestIndex].id;
    }

private:
    struct Backend {
        std::string id;
        int weight;
        int currentWeight;
    };
    std::vector<Backend> backends_;
    int totalWeight_;
    std::mutex mutex_;
};
```

### ConsistentHashRing

The cache-affinity ring from §16.6, with virtual nodes so removing one backend only reshuffles its own fair share of keys instead of the whole ring.

**java**

```java
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.io.UnsupportedEncodingException;
import java.util.SortedMap;
import java.util.TreeMap;

/**
 * A consistent hash ring for cache-affinity routing. Each real backend is
 * placed at several points on the ring (virtual nodes) so that removing one
 * backend redistributes only its share of keys, roughly total_keys divided
 * by node_count, instead of reshuffling everything the way a plain modulo
 * hash would.
 */
public class ConsistentHashRing {

    private final SortedMap<Long, String> ring = new TreeMap<>();
    private final int virtualNodesPerBackend;

    public ConsistentHashRing(int virtualNodesPerBackend) {
        this.virtualNodesPerBackend = virtualNodesPerBackend;
    }

    public void addBackend(String backendId) {
        for (int i = 0; i < virtualNodesPerBackend; i++) {
            ring.put(hash(backendId + "#" + i), backendId);
        }
    }

    public void removeBackend(String backendId) {
        for (int i = 0; i < virtualNodesPerBackend; i++) {
            ring.remove(hash(backendId + "#" + i));
        }
    }

    // Walks clockwise from the key's hash to the first virtual node point
    // greater than or equal to it, wrapping back to the start of the ring
    // if the key hashes past the last point.
    public String getBackendFor(String key) {
        if (ring.isEmpty()) return null;
        long point = hash(key);
        SortedMap<Long, String> tail = ring.tailMap(point);
        long targetPoint = tail.isEmpty() ? ring.firstKey() : tail.firstKey();
        return ring.get(targetPoint);
    }

    private long hash(String input) {
        try {
            MessageDigest md5 = MessageDigest.getInstance("MD5");
            byte[] digest = md5.digest(input.getBytes("UTF-8"));
            // Use the first 8 bytes of the digest as a long so points spread
            // evenly across the ring's full numeric range.
            long h = 0;
            for (int i = 0; i < 8; i++) {
                h = (h << 8) | (digest[i] & 0xFF);
            }
            return h;
        } catch (NoSuchAlgorithmException | UnsupportedEncodingException e) {
            throw new RuntimeException(e);
        }
    }
}
```

**python**

```python
import hashlib
import bisect


class ConsistentHashRing:
    """Same virtual-node ring as the Java version. bisect on a sorted list of
    points stands in for the TreeMap tailMap lookup."""

    def __init__(self, virtual_nodes_per_backend):
        self.virtual_nodes_per_backend = virtual_nodes_per_backend
        self.ring = {}
        self.sorted_points = []

    def _hash(self, key):
        digest = hashlib.md5(key.encode("utf-8")).digest()
        return int.from_bytes(digest[:8], byteorder="big")

    def add_backend(self, backend_id):
        for i in range(self.virtual_nodes_per_backend):
            point = self._hash(f"{backend_id}#{i}")
            self.ring[point] = backend_id
            bisect.insort(self.sorted_points, point)

    def remove_backend(self, backend_id):
        for i in range(self.virtual_nodes_per_backend):
            point = self._hash(f"{backend_id}#{i}")
            if point in self.ring:
                del self.ring[point]
                self.sorted_points.remove(point)

    def get_backend_for(self, key):
        if not self.sorted_points:
            return None
        point = self._hash(key)
        idx = bisect.bisect_left(self.sorted_points, point)
        if idx == len(self.sorted_points):
            idx = 0  # wrap around to the start of the ring
        return self.ring[self.sorted_points[idx]]
```

**cpp**

```cpp
#include <map>
#include <string>
#include <cstdint>
#include <openssl/md5.h>

class ConsistentHashRing {
public:
    explicit ConsistentHashRing(int virtualNodesPerBackend)
        : virtualNodesPerBackend_(virtualNodesPerBackend) {}

    void addBackend(const std::string& backendId) {
        for (int i = 0; i < virtualNodesPerBackend_; ++i) {
            uint64_t point = hash(backendId + "#" + std::to_string(i));
            ring_[point] = backendId;
        }
    }

    void removeBackend(const std::string& backendId) {
        for (int i = 0; i < virtualNodesPerBackend_; ++i) {
            ring_.erase(hash(backendId + "#" + std::to_string(i)));
        }
    }

    // std::map keeps keys sorted, so lower_bound gives the same "next point
    // clockwise" lookup as the Java TreeMap tailMap and the Python bisect version.
    std::string getBackendFor(const std::string& key) {
        if (ring_.empty()) return "";
        uint64_t point = hash(key);
        auto it = ring_.lower_bound(point);
        if (it == ring_.end()) it = ring_.begin();
        return it->second;
    }

private:
    uint64_t hash(const std::string& input) {
        unsigned char digest[MD5_DIGEST_LENGTH];
        MD5(reinterpret_cast<const unsigned char*>(input.c_str()), input.size(), digest);
        uint64_t h = 0;
        for (int i = 0; i < 8; ++i) {
            h = (h << 8) | digest[i];
        }
        return h;
    }

    std::map<uint64_t, std::string> ring_;
    int virtualNodesPerBackend_;
};
```

### BackendPool

The registry from §8.4, the single source of truth every routing algorithm and every health check result reads from and writes into.

**java**

```java
import java.util.*;
import java.util.concurrent.*;

/**
 * The registry of every backend behind this load balancer, and the single
 * source of truth every routing algorithm reads from. Health state changes
 * here are what actually pull a backend out of rotation; the algorithms
 * themselves only ever see the currently-healthy list.
 */
public class BackendPool {

    private final ConcurrentHashMap<String, Boolean> healthStatus = new ConcurrentHashMap<>();
    private final ConcurrentHashMap<String, Integer> weights = new ConcurrentHashMap<>();

    public void register(String backendId, int weight) {
        weights.put(backendId, weight);
        healthStatus.put(backendId, true); // assume healthy until the first probe says otherwise
    }

    public void deregister(String backendId) {
        weights.remove(backendId);
        healthStatus.remove(backendId);
    }

    public void markHealthy(String backendId) {
        if (weights.containsKey(backendId)) healthStatus.put(backendId, true);
    }

    public void markUnhealthy(String backendId) {
        if (weights.containsKey(backendId)) healthStatus.put(backendId, false);
    }

    public List<String> allBackendIds() {
        return new ArrayList<>(weights.keySet());
    }

    // The only list the routing algorithms are allowed to pick from.
    public List<String> healthyBackendIds() {
        List<String> healthy = new ArrayList<>();
        for (Map.Entry<String, Boolean> entry : healthStatus.entrySet()) {
            if (Boolean.TRUE.equals(entry.getValue())) healthy.add(entry.getKey());
        }
        return healthy;
    }

    public int weightOf(String backendId) {
        return weights.getOrDefault(backendId, 0);
    }
}
```

**python**

```python
import threading


class BackendPool:
    """Same registry as the Java version: the single source of truth every
    routing algorithm reads the current healthy list from."""

    def __init__(self):
        self._lock = threading.Lock()
        self._weights = {}
        self._healthy = {}

    def register(self, backend_id, weight):
        with self._lock:
            self._weights[backend_id] = weight
            self._healthy[backend_id] = True  # assume healthy until the first probe

    def deregister(self, backend_id):
        with self._lock:
            self._weights.pop(backend_id, None)
            self._healthy.pop(backend_id, None)

    def mark_healthy(self, backend_id):
        with self._lock:
            if backend_id in self._weights:
                self._healthy[backend_id] = True

    def mark_unhealthy(self, backend_id):
        with self._lock:
            if backend_id in self._weights:
                self._healthy[backend_id] = False

    def all_backend_ids(self):
        with self._lock:
            return list(self._weights.keys())

    def healthy_backend_ids(self):
        with self._lock:
            return [b for b, healthy in self._healthy.items() if healthy]

    def weight_of(self, backend_id):
        with self._lock:
            return self._weights.get(backend_id, 0)
```

**cpp**

```cpp
#include <string>
#include <unordered_map>
#include <vector>
#include <mutex>

class BackendPool {
public:
    void registerBackend(const std::string& backendId, int weight) {
        std::lock_guard<std::mutex> lock(mutex_);
        weights_[backendId] = weight;
        healthy_[backendId] = true; // assume healthy until the first probe says otherwise
    }

    void deregister(const std::string& backendId) {
        std::lock_guard<std::mutex> lock(mutex_);
        weights_.erase(backendId);
        healthy_.erase(backendId);
    }

    void markHealthy(const std::string& backendId) {
        std::lock_guard<std::mutex> lock(mutex_);
        if (weights_.count(backendId)) healthy_[backendId] = true;
    }

    void markUnhealthy(const std::string& backendId) {
        std::lock_guard<std::mutex> lock(mutex_);
        if (weights_.count(backendId)) healthy_[backendId] = false;
    }

    std::vector<std::string> allBackendIds() {
        std::lock_guard<std::mutex> lock(mutex_);
        std::vector<std::string> ids;
        for (const auto& entry : weights_) ids.push_back(entry.first);
        return ids;
    }

    // The only list the routing algorithms are allowed to pick from.
    std::vector<std::string> healthyBackendIds() {
        std::lock_guard<std::mutex> lock(mutex_);
        std::vector<std::string> ids;
        for (const auto& entry : healthy_) {
            if (entry.second) ids.push_back(entry.first);
        }
        return ids;
    }

    int weightOf(const std::string& backendId) {
        std::lock_guard<std::mutex> lock(mutex_);
        auto it = weights_.find(backendId);
        return it == weights_.end() ? 0 : it->second;
    }

private:
    std::unordered_map<std::string, int> weights_;
    std::unordered_map<std::string, bool> healthy_;
    std::mutex mutex_;
};
```

### HealthChecker

The active probing loop from §16.9 and §16.10, with the exact asymmetric consecutive-threshold logic described there: quick to pull a backend, a little slower to trust it again.

**java**

```java
import java.util.concurrent.*;
import java.util.function.Predicate;

/**
 * Active health checking: probes every registered backend on a fixed
 * interval and only flips its status after a run of consecutive results,
 * which is what keeps a single flaky probe from flapping a backend in and
 * out of rotation.
 */
public class HealthChecker {

    private final BackendPool pool;
    private final Predicate<String> probe;  // true if the backend responded healthy
    private final int unhealthyThreshold;   // consecutive failures before pulling a backend
    private final int healthyThreshold;     // consecutive successes before restoring it
    private final ConcurrentHashMap<String, Integer> consecutiveFailures = new ConcurrentHashMap<>();
    private final ConcurrentHashMap<String, Integer> consecutiveSuccesses = new ConcurrentHashMap<>();
    private final ScheduledExecutorService scheduler = Executors.newScheduledThreadPool(4);

    public HealthChecker(BackendPool pool, Predicate<String> probe,
                          int unhealthyThreshold, int healthyThreshold) {
        this.pool = pool;
        this.probe = probe;
        this.unhealthyThreshold = unhealthyThreshold;
        this.healthyThreshold = healthyThreshold;
    }

    public void start(long intervalMillis) {
        scheduler.scheduleAtFixedRate(this::probeAll, 0, intervalMillis, TimeUnit.MILLISECONDS);
    }

    private void probeAll() {
        for (String backendId : pool.allBackendIds()) {
            recordResult(backendId, safeProbe(backendId));
        }
    }

    // Wraps the actual probe call so a thrown exception (connection refused,
    // timeout) is treated as a failed check rather than crashing the checker.
    private boolean safeProbe(String backendId) {
        try {
            return probe.test(backendId);
        } catch (Exception e) {
            return false;
        }
    }

    private void recordResult(String backendId, boolean healthy) {
        if (healthy) {
            consecutiveFailures.put(backendId, 0);
            int successes = consecutiveSuccesses.merge(backendId, 1, Integer::sum);
            if (successes >= healthyThreshold) pool.markHealthy(backendId);
        } else {
            consecutiveSuccesses.put(backendId, 0);
            int failures = consecutiveFailures.merge(backendId, 1, Integer::sum);
            if (failures >= unhealthyThreshold) pool.markUnhealthy(backendId);
        }
    }

    public void stop() {
        scheduler.shutdownNow();
    }
}
```

**python**

```python
import threading


class HealthChecker:
    """Same consecutive-threshold active probing as the Java version, using
    a background thread instead of a scheduled executor service."""

    def __init__(self, pool, probe_fn, unhealthy_threshold, healthy_threshold):
        self.pool = pool
        self.probe_fn = probe_fn
        self.unhealthy_threshold = unhealthy_threshold
        self.healthy_threshold = healthy_threshold
        self.consecutive_failures = {}
        self.consecutive_successes = {}
        self._stop_event = threading.Event()
        self._thread = None

    def start(self, interval_seconds):
        def loop():
            while not self._stop_event.is_set():
                self._probe_all()
                self._stop_event.wait(interval_seconds)
        self._thread = threading.Thread(target=loop, daemon=True)
        self._thread.start()

    def _probe_all(self):
        for backend_id in self.pool.all_backend_ids():
            self._record_result(backend_id, self._safe_probe(backend_id))

    def _safe_probe(self, backend_id):
        # A timeout or connection error counts as a failed check, exactly
        # like the Java version's try/catch around the probe call.
        try:
            return self.probe_fn(backend_id)
        except Exception:
            return False

    def _record_result(self, backend_id, healthy):
        if healthy:
            self.consecutive_failures[backend_id] = 0
            successes = self.consecutive_successes.get(backend_id, 0) + 1
            self.consecutive_successes[backend_id] = successes
            if successes >= self.healthy_threshold:
                self.pool.mark_healthy(backend_id)
        else:
            self.consecutive_successes[backend_id] = 0
            failures = self.consecutive_failures.get(backend_id, 0) + 1
            self.consecutive_failures[backend_id] = failures
            if failures >= self.unhealthy_threshold:
                self.pool.mark_unhealthy(backend_id)

    def stop(self):
        self._stop_event.set()
```

**cpp**

```cpp
#include <atomic>
#include <chrono>
#include <functional>
#include <thread>
#include <unordered_map>
#include <mutex>
#include <string>

class HealthChecker {
public:
    using ProbeFn = std::function<bool(const std::string&)>;

    HealthChecker(BackendPool& pool, ProbeFn probe,
                   int unhealthyThreshold, int healthyThreshold)
        : pool_(pool), probe_(std::move(probe)),
          unhealthyThreshold_(unhealthyThreshold),
          healthyThreshold_(healthyThreshold), running_(false) {}

    void start(int intervalMs) {
        running_ = true;
        worker_ = std::thread([this, intervalMs]() {
            while (running_) {
                probeAll();
                std::this_thread::sleep_for(std::chrono::milliseconds(intervalMs));
            }
        });
    }

    void stop() {
        running_ = false;
        if (worker_.joinable()) worker_.join();
    }

private:
    void probeAll() {
        for (const auto& backendId : pool_.allBackendIds()) {
            recordResult(backendId, safeProbe(backendId));
        }
    }

    // A thrown exception from the probe function counts as a failure, same
    // fail-safe behavior as the Java and Python versions.
    bool safeProbe(const std::string& backendId) {
        try {
            return probe_(backendId);
        } catch (...) {
            return false;
        }
    }

    void recordResult(const std::string& backendId, bool healthy) {
        std::lock_guard<std::mutex> lock(mutex_);
        if (healthy) {
            failures_[backendId] = 0;
            int successes = ++successes_[backendId];
            if (successes >= healthyThreshold_) pool_.markHealthy(backendId);
        } else {
            successes_[backendId] = 0;
            int failures = ++failures_[backendId];
            if (failures >= unhealthyThreshold_) pool_.markUnhealthy(backendId);
        }
    }

    BackendPool& pool_;
    ProbeFn probe_;
    int unhealthyThreshold_;
    int healthyThreshold_;
    std::atomic<bool> running_;
    std::thread worker_;
    std::unordered_map<std::string, int> failures_;
    std::unordered_map<std::string, int> successes_;
    std::mutex mutex_;
};
```

> **Why the thresholds are asymmetric**
> 
> unhealthyThreshold defaults to 3 and healthyThreshold to 2 across all three languages above, matching the worked timing from §16.10: roughly 6 seconds to distrust a backend at a 2 second probe interval, roughly 4 seconds of sustained good behavior to trust it again. Quick to pull, a little slower to restore.

### StickySessionManager

The cookie-based affinity from §16.11, including the release-on-failure path that unpins every session the moment its backend is marked unhealthy, so a client is never left silently pinned to a dead instance.

**java**

```java
import java.util.concurrent.*;

/**
 * Maps a client's session identifier (typically a cookie value) to the
 * backend it was first routed to, so subsequent requests in the same
 * session keep landing on the same instance. Entries expire on their own
 * so a client that never comes back does not leak memory forever.
 */
public class StickySessionManager {

    private static class Entry {
        final String backendId;
        final long expiresAtMillis;

        Entry(String backendId, long expiresAtMillis) {
            this.backendId = backendId;
            this.expiresAtMillis = expiresAtMillis;
        }
    }

    private final ConcurrentHashMap<String, Entry> sessions = new ConcurrentHashMap<>();
    private final long ttlMillis;

    public StickySessionManager(long ttlMillis) {
        this.ttlMillis = ttlMillis;
    }

    // Called once, the first time a session is seen, to pin it to whichever
    // backend the normal load-balancing algorithm just picked.
    public void bind(String sessionId, String backendId) {
        sessions.put(sessionId, new Entry(backendId, System.currentTimeMillis() + ttlMillis));
    }

    // Returns the pinned backend if the session is known and not expired, or
    // null if the caller should fall through to the normal algorithm, which
    // covers both a brand new session and one whose TTL lapsed.
    public String getPinnedBackend(String sessionId) {
        Entry entry = sessions.get(sessionId);
        if (entry == null) return null;
        if (System.currentTimeMillis() > entry.expiresAtMillis) {
            sessions.remove(sessionId);
            return null;
        }
        return entry.backendId;
    }

    // Called by the health checker when a backend is marked unhealthy, so
    // every session pinned to it gets released back to the normal algorithm
    // instead of staying stuck retrying a dead instance.
    public void releaseAllFor(String backendId) {
        sessions.entrySet().removeIf(e -> e.getValue().backendId.equals(backendId));
    }
}
```

**python**

```python
import time
import threading


class StickySessionManager:
    """Cookie-based session affinity, same TTL and release-on-failure
    behavior as the Java version."""

    def __init__(self, ttl_seconds):
        self.ttl_seconds = ttl_seconds
        self._sessions = {}
        self._lock = threading.Lock()

    def bind(self, session_id, backend_id):
        with self._lock:
            self._sessions[session_id] = (backend_id, time.time() + self.ttl_seconds)

    def get_pinned_backend(self, session_id):
        with self._lock:
            entry = self._sessions.get(session_id)
            if entry is None:
                return None
            backend_id, expires_at = entry
            if time.time() > expires_at:
                del self._sessions[session_id]
                return None
            return backend_id

    def release_all_for(self, backend_id):
        with self._lock:
            expired = [sid for sid, (bid, _) in self._sessions.items() if bid == backend_id]
            for sid in expired:
                del self._sessions[sid]
```

**cpp**

```cpp
#include <string>
#include <unordered_map>
#include <chrono>
#include <mutex>

class StickySessionManager {
public:
    explicit StickySessionManager(long ttlSeconds) : ttlSeconds_(ttlSeconds) {}

    void bind(const std::string& sessionId, const std::string& backendId) {
        std::lock_guard<std::mutex> lock(mutex_);
        sessions_[sessionId] = {backendId, now() + ttlSeconds_};
    }

    // Returns an empty string if the session is unknown or expired, telling
    // the caller to fall through to the normal load-balancing algorithm.
    std::string getPinnedBackend(const std::string& sessionId) {
        std::lock_guard<std::mutex> lock(mutex_);
        auto it = sessions_.find(sessionId);
        if (it == sessions_.end()) return "";
        if (now() > it->second.expiresAt) {
            sessions_.erase(it);
            return "";
        }
        return it->second.backendId;
    }

    void releaseAllFor(const std::string& backendId) {
        std::lock_guard<std::mutex> lock(mutex_);
        for (auto it = sessions_.begin(); it != sessions_.end();) {
            if (it->second.backendId == backendId) {
                it = sessions_.erase(it);
            } else {
                ++it;
            }
        }
    }

private:
    struct Entry {
        std::string backendId;
        long expiresAt;
    };

    long now() {
        return std::chrono::duration_cast<std::chrono::seconds>(
            std::chrono::system_clock::now().time_since_epoch()).count();
    }

    long ttlSeconds_;
    std::unordered_map<std::string, Entry> sessions_;
    std::mutex mutex_;
};
```
