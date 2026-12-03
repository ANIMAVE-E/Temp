# Memorystore

*Google Cloud › Database Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-memorystore

Imagine your e-commerce homepage runs the same expensive product recommendation query for every single visitor even though the result barely changes minute to minute. Your database is straining under repeated identical work that a cache could absorb in microseconds instead.

Memorystore is Google's fully managed in memory data store service offering Redis and Memcached without the operational burden of patching monitoring and failover that running your own cache cluster demands. It sits in front of your database as a fast layer for exactly this kind of repeated read heavy workload.

Once you understand when to reach for Memorystore versus asking your primary database to handle more load directly you can shave enormous latency off hot paths in your application for a fraction of the engineering effort of running Redis yourself.

![Memorystore sits in front of the primary database absorbing repeated reads](../images/gcp-memorystore/1786817392421-3156029.png)

*Memorystore sits in front of the primary database absorbing repeated reads*

## 1. Core Concepts

### What Is Memorystore

Memorystore is a fully managed in memory data store service offering both Redis and Memcached engines. It removes the operational work of running your own cache cluster while giving you the same client libraries and commands you already know.

### Redis Versus Memcached

Redis supports rich data structures like sorted sets lists and hashes plus persistence and pub sub messaging while Memcached offers a simpler pure key value cache optimized purely for raw throughput. Pick Redis when you need more than plain caching and Memcached when you want the simplest fastest possible cache.

### Basic And Standard Tiers

Memorystore for Redis offers a Basic tier which is a single node cache with no failover and a Standard tier which adds a replica and automatic failover for higher availability. Basic tier suits pure caching where losing data on failure is acceptable.

### Everything Lives In Memory

Data in Memorystore lives in RAM which is what gives it sub millisecond latency but also means capacity is bounded by the memory size you provision and a full instance failure without replication can lose all cached data instantly.

### The Cache Aside Pattern

The most common way applications use Memorystore is the cache aside pattern where the application checks the cache first on a read and only queries the primary database on a cache miss populating the cache with the result for next time.

### Redis Data Structures In Practice

Beyond simple strings Redis sorted sets power leaderboards hashes model an object's fields compactly lists build simple queues and sets deduplicate values efficiently which lets a single Memorystore for Redis instance replace several purpose built tools in a smaller application.

### Expiration Versus Eviction

Expiration removes a key because its TTL passed while eviction removes a key because memory is full and something has to go regardless of TTL. Understanding the difference matters when debugging why a key you expected to still exist is suddenly missing.

### Persistence Options

Memorystore for Redis can optionally persist data to disk with RDB snapshots which lets an instance recover its data after a restart rather than starting completely empty though this is still not a substitute for a true durable primary database.

| Concept | What It Means |
|---|---|
| Redis | rich data structure cache with persistence options |
| Memcached | simple pure key value cache for raw speed |
| Basic tier | single node no failover |
| Standard tier | replica plus automatic failover |
| Cache aside | application checks cache before hitting the database |

## 2. How It Works

> 💡 **Life Of A Cached Read**
> 
> Application receives a request needing some piece of dataApplication checks Memorystore first for a matching keyOn a cache hit the value returns instantly with no database queryOn a cache miss the application queries the primary databaseThe application writes the fresh result into Memorystore for the next request

### Eviction Policies

When memory fills up Redis applies an eviction policy you choose such as removing the least recently used keys first. Picking the right eviction policy for your access pattern keeps the most valuable data resident in cache under memory pressure.

### TTL Based Expiration

Most cached entries are written with a time to live after which Redis or Memcached automatically expires them which keeps stale data from lingering forever and bounds how long a cache miss propagates a bad value if one is ever written by mistake.

### Pub Sub Messaging

Redis also offers a lightweight publish subscribe messaging feature that some applications use for simple real time notifications between services though for durable event delivery a dedicated service like Pub/Sub is the better fit.

## 3. Architecture

![Standard tier Memorystore for Redis replicates to a standby node with automatic failover](../images/gcp-memorystore/1786817392999-545304475.png)

*Standard tier Memorystore for Redis replicates to a standby node with automatic failover*

### VPC Native Placement

A Memorystore instance is provisioned directly inside your VPC with a private IP so application traffic never leaves your network which keeps cache access both fast and secure by default with no extra configuration.

### Read Endpoint Versus Primary Endpoint

Memorystore for Redis exposes a separate read endpoint that load balances across replicas so an application can send read only traffic there while sending writes to the primary endpoint keeping the two workloads cleanly separated.

### Read Replicas For Redis

Beyond the failover replica in Standard tier Memorystore for Redis Cluster supports additional read replicas that let you scale read throughput horizontally for workloads with far more reads than writes.

### Maintenance Windows

Like Cloud SQL you can set a preferred maintenance window for Memorystore so Google applies required patches and updates at a predictable time rather than at an arbitrary moment that might collide with peak traffic.

### Shard Topology In Cluster Mode

Memorystore for Redis Cluster distributes keys across shards using a hashing scheme similar to open source Redis Cluster which means client libraries need cluster aware configuration rather than pointing at a single endpoint.

## 4. Key Features

- Sub millisecond latency for cached reads and writes
- Automatic failover with Standard tier Redis
- Support for Redis data structures like sorted sets and hashes
- Fully managed patching and monitoring with no server maintenance
- Private VPC native networking by default
- Memorystore for Redis Cluster for horizontal scaling beyond a single node

### Redis Modules Support

Some managed Redis offerings support extension modules for things like search or JSON handling and Memorystore's supported module set is more limited than a fully self managed Redis so check module compatibility before relying on one heavily.

### Memorystore For Redis Cluster

For workloads outgrowing a single node Memorystore for Redis Cluster shards data across many nodes giving both far higher throughput and larger total capacity than the classic single instance Redis offering.

| Need | Best Choice |
|---|---|
| Simple caching layer in front of a database | Memorystore |
| Durable primary data store | Cloud SQL or Firestore |
| Massive wide column analytical storage | Bigtable |
| Pure key value cache with minimal features | Memorystore for Memcached |

### Import And Export RDB Snapshots

You can export a Redis instance's data to an RDB file in Cloud Storage and import it into a new instance which is useful for cloning a cache for a staging environment or migrating from a self managed Redis deployment.

## 5. Hands-on / CLI

### Create A Redis Instance

```bash
gcloud redis instances create product-cache \
  --size=5 \
  --region=asia-south1 \
  --tier=standard
```

### Connect With The Redis CLI

```bash
gcloud redis instances describe product-cache --region=asia-south1
redis-cli -h 10.0.0.5 -p 6379
```

### Set And Get A Key

```bash
redis-cli -h 10.0.0.5 SET product:123 '{"name":"Shoes"}'
redis-cli -h 10.0.0.5 GET product:123
```

### Resize A Redis Instance

```bash
gcloud redis instances update product-cache \
  --region=asia-south1 \
  --size=10
```

### Flush A Cache And Check Info

```bash
redis-cli -h 10.0.0.5 FLUSHALL
redis-cli -h 10.0.0.5 INFO stats
```

### List Redis Instances

```bash
gcloud redis instances list --region=asia-south1
```

### Create A Memcached Instance

```bash
gcloud memcache instances create session-cache \
  --region=asia-south1 \
  --node-count=3 \
  --node-cpu=2 \
  --node-memory=4GB
```

## 6. IAM & Security

### IAM Roles For Memorystore

The roles/redis.admin and roles/redis.editor roles control who can create and manage instances at the project level. Application access itself is controlled through network reachability and optional Redis AUTH rather than per key IAM.

### Redis AUTH And TLS

Memorystore for Redis supports enabling an AUTH password and in transit TLS encryption for connections which matters for any workload handling sensitive cached data even though the instance already sits privately inside your VPC.

- Enable AUTH and TLS for any instance caching sensitive data
- Restrict which subnets and service accounts can reach the instance's private IP
- Grant roles/redis.editor only to automation that truly needs to manage instances
- Avoid caching secrets or credentials in plain values without encryption

### Firewall Rules For Cache Access

Use VPC firewall rules scoped by network tag or service account to restrict which specific application workloads can reach the Memorystore instance's private IP rather than allowing the entire VPC broad access by default.

### VPC Service Controls

Memorystore instances can sit inside a VPC Service Controls perimeter for organizations that need to guard against data exfiltration on the management API path even though the data plane itself already stays private within your VPC.

## 7. Networking

### Private IP Only By Default

Memorystore instances are reachable only over private IP within your VPC by default with no public IP option which keeps the attack surface minimal and forces application traffic to originate from inside your trusted network.

### Cross Region Access Considerations

Reaching a Memorystore instance from a different region adds real latency that can erase much of the benefit caching was meant to provide so place application compute in the same region as the cache whenever possible.

### On Premises Access

On premises applications can reach a Memorystore instance over Cloud VPN or Cloud Interconnect the same way they reach other private VPC resources though this adds latency that can offset some of the caching benefit for a hybrid architecture.

### Private Service Connect Support

Newer Memorystore offerings support Private Service Connect which simplifies reaching a cache from a different VPC or even a different organization in a partner integration scenario without the peering setup Private Services Access requires.

## 8. Scaling & Availability

### Vertical Scaling

You scale a classic Memorystore for Redis instance by increasing its memory size with the operation completing without data loss on Standard tier since the failover replica keeps serving traffic during the resize.

### Automatic Failover

Standard tier automatically promotes the replica to primary if the primary node fails with no manual intervention needed which is the main reason to choose Standard over Basic tier for any production caching workload.

### Scaling Memcached By Node Count

Memcached scales by adding more nodes rather than growing a single node's memory and the client library handles distributing keys across nodes which gives Memcached a naturally horizontal scaling model out of the box.

### Scaling With Cluster Mode

Memorystore for Redis Cluster scales by adding shards rather than growing a single node's memory which removes the upper capacity ceiling that a classic single instance Redis deployment eventually hits.

## 9. Pricing & Cost Optimization

### How Memorystore Is Billed

Memorystore bills per GB of provisioned memory capacity per hour with Standard tier costing roughly double Basic tier since it maintains a full replica continuously. There is no separate charge for read and write operations themselves.

### Cost Optimization Tips

Right size cache capacity based on your actual working set rather than over provisioning for headroom you will never use. Use Basic tier for non critical caches where a brief outage is acceptable and reserve Standard tier for caches your application truly cannot do without.

### Memcached Versus Redis Pricing

| Engine | Pricing Basis |
|---|---|
| Redis | provisioned memory capacity |
| Memcached | provisioned node count and size |

### Basic Versus Standard Tier Cost

| Tier | Relative Cost | Failover |
|---|---|---|
| Basic | lower baseline cost | none |
| Standard | roughly double due to replica | automatic |

## 10. Monitoring & Troubleshooting

### Key Metrics To Watch

Cloud Monitoring exposes memory usage cache hit ratio and connected client count for Memorystore. A falling cache hit ratio often signals either an undersized cache evicting useful data too soon or a change in application access patterns.

- Watch memory usage against provisioned capacity to avoid unexpected evictions
- Track cache hit ratio as the clearest signal of whether caching is truly helping
- Alert on failover events so a team knows immediately when a Standard tier instance switches primary
- Monitor connected client count against the instance's connection limit

> **Common Beginner Mistake**
> 
> Teams sometimes treat Memorystore as a durable primary data store and are surprised when a Basic tier instance loses everything after a failure. Memorystore should back a system that can always recompute or reload data from a real source of truth.

### Watching For Connection Spikes

A sudden spike in connected clients often points to an application not reusing connections properly such as opening a fresh connection per request instead of using a connection pool which adds unnecessary overhead on every call.

### Using The Slow Log

Redis keeps a slow log of commands that took longer than a configured threshold which is the fastest way to find an expensive command like a large unbounded key scan hiding inside an otherwise fast application.

## 11. Real-World Use Cases

E-commerce platforms use Memorystore to cache product catalog and pricing data that changes infrequently but is read on nearly every page view.

Web applications use Memorystore for session storage so a user's login state stays fast and available regardless of which backend instance handles their next request.

Gaming backends use Memorystore for Redis's sorted set data structure to power real time leaderboards that need instant ranking updates.

API platforms use Memorystore to implement rate limiting counters that need to be checked and incremented with extremely low latency on every incoming request.

Content delivery platforms use Memorystore to cache rendered page fragments so a popular article does not require regenerating the same HTML for every visitor.

Real time bidding platforms use Memorystore for fast lookup of user segment and budget data during the tight time window of a live ad auction.

Ticketing platforms use Memorystore backed counters to enforce ticket inventory limits during a high demand on sale moment where a database alone would struggle with the write concurrency.

News and media sites use Memorystore to cache trending and most read article lists which are read constantly but only need to update every few minutes.

Feature flag and configuration systems use Memorystore to serve flag values with very low latency to every service checking a flag on nearly every request.

Social apps use Memorystore to cache follower counts and engagement metrics that are read far more often than they change.

Search platforms use Memorystore to cache popular search results and autocomplete suggestions where recomputing every keystroke against the primary index would be wasteful.

Travel booking sites use Memorystore to cache flight and hotel search results for a brief window since identical searches happen constantly for the same popular routes and dates.

Multiplayer game backends use Memorystore to hold live match state that needs to be read and updated many times per second while a match is in progress.

## 12. Common Mistakes

Memorystore's simplicity hides a few real design decisions that teams often skip until a production incident forces the issue.

- Treating a cache as a durable source of truth instead of a performance layer
- Choosing Basic tier for a workload that truly needs Standard tier's failover
- Never setting a TTL and letting stale data accumulate indefinitely
- Undersizing memory and suffering from constant unwanted evictions
- Placing application compute in a different region than the cache
- Skipping AUTH and TLS for a cache holding sensitive session or user data

Treat Memorystore as a deliberate performance layer with a clear eviction and expiration strategy and it delivers dramatic latency improvements for very little operational cost.
