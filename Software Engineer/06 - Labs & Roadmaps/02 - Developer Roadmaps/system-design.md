# System Design

*skill roadmap* · about 240 hours · Computer Science

> Everything you need to know about designing large scale systems

Source: https://roadmap.algorithmxlr8.io/system-design

System design is the practice of deciding how the parts of a software system fit together so it stays fast, reliable and affordable as usage grows. It covers storage, networking, caching, messaging and the trade offs between them.
This roadmap helps you build the vocabulary and mental models used in real architecture work and in design interviews. Focus on why each choice is made, not on memorizing diagrams.

## 1. Foundations

### Overview

Start with the goals every design must balance. Clear requirements prevent most bad architectures.

Lesson: https://algorithmxlr8.io/hld/topic/what-is-system-design

- *article*: [Systems design](https://en.wikipedia.org/wiki/Systems_design)

### Functional requirements

What the system must do. Write them as user visible behaviors.

Lesson: https://algorithmxlr8.io/hld/topic/requirement-clarification-and-assumptions

### Non functional requirements

Latency, throughput, availability, durability and cost targets.

Lesson: https://algorithmxlr8.io/hld/topic/reliability

### Back of the envelope math

Estimate requests per second, storage and bandwidth to size a system.

Lesson: https://algorithmxlr8.io/hld/topic/back-of-the-envelope-estimation

### HLD vs LLD

How high level design, low level design and machine coding differ.

Lesson: https://algorithmxlr8.io/hld/topic/hld-vs-lld-vs-machine-coding

### Scalability

Handle more load by adding resources. Learn the difference between vertical and horizontal scaling.

Lesson: https://algorithmxlr8.io/hld/topic/scalability

- *article*: [Scalability](https://en.wikipedia.org/wiki/Scalability)

### Reliability and availability

Measure uptime in nines and design for failure instead of hoping to avoid it.

Lesson: https://algorithmxlr8.io/hld/topic/availability

- *article*: [High availability](https://en.wikipedia.org/wiki/High_availability)

### Single point of failure

Find the parts whose failure takes the whole system down.

Lesson: https://algorithmxlr8.io/hld/topic/single-point-of-failure

### Trade offs

Every choice costs something. Practice naming what you give up.

Lesson: https://algorithmxlr8.io/hld/topic/latency-vs-consistency-tradeoffs

## 2. Networking Basics

### Overview *(rec)*

Systems talk over networks, so know how data travels and where delays come from.

Lesson: https://algorithmxlr8.io/hld/topic/osi-model

- *article*: [Computer network](https://en.wikipedia.org/wiki/Computer_network)

### TCP and UDP

Reliable streams versus fast, lossy datagrams.

Lesson: https://algorithmxlr8.io/hld/topic/tcp-vs-udp

- *article*: [Transmission Control Protocol](https://en.wikipedia.org/wiki/Transmission_Control_Protocol)

### HTTP and HTTPS

The request and response protocol of the web and its secure form.

Lesson: https://algorithmxlr8.io/hld/topic/http-vs-https

- *official*: [MDN: HTTP](https://developer.mozilla.org/en-US/docs/Web/HTTP)

### DNS

How names resolve to addresses, and how DNS can steer traffic.

Lesson: https://algorithmxlr8.io/hld/topic/dns

- *article*: [Domain Name System](https://en.wikipedia.org/wiki/Domain_Name_System)

### IP addressing

How machines are addressed and how subnets divide a network.

Lesson: https://algorithmxlr8.io/hld/topic/ip-addressing

### Checksums

Detect data that was corrupted in transit or on disk.

Lesson: https://algorithmxlr8.io/hld/topic/checksums

### Latency numbers

Know rough costs of memory, disk and network access.

Lesson: https://algorithmxlr8.io/hld/topic/latency-throughput-bandwidth

### WebSockets and SSE

Push data to clients in real time.

Lesson: https://algorithmxlr8.io/hld/topic/websockets

- *article*: [WebSocket](https://en.wikipedia.org/wiki/WebSocket)

### Long polling

Keep a request open until the server has news.

Lesson: https://algorithmxlr8.io/hld/topic/long-polling

### WebRTC

Peer to peer audio, video and data between browsers.

Lesson: https://algorithmxlr8.io/hld/topic/webrtc

### TLS

Encrypt traffic and verify identity with certificates.

Lesson: https://algorithmxlr8.io/hld/topic/tls-handshake

### NAT and firewalls

How private networks reach the internet and which traffic gets in.

Lesson: https://algorithmxlr8.io/hld/topic/nat-and-firewalls

## 3. Real Time Communication

### Overview *(rec)*

Keep users up to date the moment something changes.

Lesson: https://algorithmxlr8.io/hld/topic/real-time-communication

### Server sent events

A one way stream of updates from server to browser.

Lesson: https://algorithmxlr8.io/hld/topic/server-sent-events

### Notifications and emails

Send transactional messages reliably and on time.

Lesson: https://algorithmxlr8.io/hld/topic/transactional-emails-and-notifications

## 4. APIs and Communication

### Overview *(rec)*

Services need clear contracts. Choose a style that fits the clients.

Lesson: https://algorithmxlr8.io/hld/topic/api-architectural-styles

### REST

Resource oriented APIs over HTTP, easy to cache and understand.

Lesson: https://algorithmxlr8.io/hld/topic/rest-api-design

### GraphQL

Clients ask for exactly the fields they need.

Lesson: https://algorithmxlr8.io/hld/topic/graphql-deep-dive

- *official*: [GraphQL](https://graphql.org/)

### gRPC

Fast typed RPC over HTTP2, common between internal services.

Lesson: https://algorithmxlr8.io/hld/topic/grpc-deep-dive

- *official*: [gRPC](https://grpc.io/)

### Data formats

JSON, Protocol Buffers and how payloads are serialized.

Lesson: https://algorithmxlr8.io/hld/topic/data-formats

### API versioning

Change an API without breaking the clients that use it.

Lesson: https://algorithmxlr8.io/hld/topic/api-versioning-strategies

### Pagination

Return large lists in pages using offsets or cursors.

Lesson: https://algorithmxlr8.io/hld/topic/pagination-and-filtering

### Idempotency

Make retries safe so duplicate requests do not duplicate effects.

Lesson: https://algorithmxlr8.io/hld/topic/idempotency

### Rate limiting

Protect services with token bucket or sliding window limits.

Lesson: https://algorithmxlr8.io/hld/topic/rate-limiting

- *article*: [Token bucket](https://en.wikipedia.org/wiki/Token_bucket)

### Webhooks

Let other systems call you back when something happens.

Lesson: https://algorithmxlr8.io/hld/topic/webhooks

### API documentation

Describe endpoints with OpenAPI so clients can rely on them.

Lesson: https://algorithmxlr8.io/hld/topic/openapi-and-api-documentation

### More

#### checkpoint

Checkpoint: Design Vocabulary. You can describe requirements, estimate load and pick a sensible API style.

## 5. API Building Blocks

### Overview

The pieces every API server needs, from routing to validation.

Lesson: https://algorithmxlr8.io/hld/topic/what-is-an-api

### Routing

Map each request to the code that handles it.

Lesson: https://algorithmxlr8.io/hld/topic/routing

### Serialization

Turn objects into bytes on the wire and back again.

Lesson: https://algorithmxlr8.io/hld/topic/serialization-deserialization

### Request validation

Reject bad input early and shape it for the handler.

Lesson: https://algorithmxlr8.io/hld/topic/request-validation-and-transformation

### CRUD API design

Create, read, update and delete endpoints done cleanly.

Lesson: https://algorithmxlr8.io/hld/topic/crud-api-design

### Throttling

Slow clients down instead of rejecting them outright.

Lesson: https://algorithmxlr8.io/hld/topic/throttling-vs-rate-limiting

## 6. Load Balancing

### Overview *(rec)*

Spread traffic across many servers so no single machine is a bottleneck or a single point of failure.

Lesson: https://algorithmxlr8.io/hld/topic/what-are-load-balancers

- *article*: [Load balancing](https://en.wikipedia.org/wiki/Load_balancing_(computing))

### Layer 4 and layer 7

Balance on connections or on HTTP content.

Lesson: https://algorithmxlr8.io/hld/topic/what-are-load-balancers

### Algorithms

Round robin, least connections and consistent hashing.

Lesson: https://algorithmxlr8.io/hld/topic/load-balancing-algorithms

### DNS load balancing

Spread users across servers and regions by answering DNS differently.

Lesson: https://algorithmxlr8.io/hld/topic/dns-load-balancing

### Anycast routing

One address served from many places, so users reach the closest.

Lesson: https://algorithmxlr8.io/hld/topic/anycast-routing

### Health checks

Remove unhealthy nodes automatically.

Lesson: https://algorithmxlr8.io/hld/topic/heartbeats

### Reverse proxies

Terminate TLS, cache and route requests in front of apps.

Lesson: https://algorithmxlr8.io/hld/topic/proxy-vs-reverse-proxy

- *official*: [NGINX](https://nginx.org/en/docs/)

### Service discovery

Find healthy instances in a changing fleet.

Lesson: https://algorithmxlr8.io/hld/topic/service-discovery

### Global load balancers

Route users between regions, not only between servers.

Lesson: https://algorithmxlr8.io/hld/topic/global-vs-regional-load-balancers

## 7. Caching

### Overview *(rec)*

Cache what is expensive to compute or fetch. It is the cheapest way to speed up a system and the easiest way to introduce bugs.

Lesson: https://algorithmxlr8.io/hld/topic/caching-fundamentals

- *article*: [Cache](https://en.wikipedia.org/wiki/Cache_(computing))

### Cache patterns

Cache aside, read through, write through and write behind.

Lesson: https://algorithmxlr8.io/hld/topic/caching-strategies

### What is caching

Why a copy of data closer to the reader makes systems faster.

Lesson: https://algorithmxlr8.io/hld/topic/what-is-caching

### Read and write through

Where the cache sits when you read and when you write.

Lesson: https://algorithmxlr8.io/hld/topic/read-through-vs-write-through-cache

### Eviction policies

LRU, LFU and TTL based expiry.

Lesson: https://algorithmxlr8.io/hld/topic/cache-eviction-policies

- *article*: [Cache replacement policies](https://en.wikipedia.org/wiki/Cache_replacement_policies)

### Invalidation

Keep cached data fresh. It is famously hard to get right.

Lesson: https://algorithmxlr8.io/hld/topic/cache-invalidation

### CDN

Serve static and cacheable content from locations near users.

Lesson: https://algorithmxlr8.io/hld/topic/content-delivery-network

- *article*: [Content delivery network](https://en.wikipedia.org/wiki/Content_delivery_network)

### Redis and Memcached

Common in memory stores for application caches.

Lesson: https://algorithmxlr8.io/hld/topic/distributed-caching

- *official*: [Redis](https://redis.io/docs/)

### Cache stampede

Prevent many requests from rebuilding the same value at once.

Lesson: https://algorithmxlr8.io/hld/topic/cache-stampede

### Cache warming

Fill the cache before the traffic arrives.

Lesson: https://algorithmxlr8.io/hld/topic/cache-warming

### Cache consistency

Keep the cache and the database in agreement.

Lesson: https://algorithmxlr8.io/hld/topic/cache-consistency

### Distributed cache architecture

Spread a cache over many nodes and keep it available.

Lesson: https://algorithmxlr8.io/hld/topic/distributed-cache-architecture

## 8. Databases

### Overview *(rec)*

Choosing a data store is the most lasting decision in a design.

Lesson: https://algorithmxlr8.io/hld/topic/database-types

- *article*: [Database](https://en.wikipedia.org/wiki/Database)

### Relational databases

Tables, SQL, joins and ACID transactions.

Lesson: https://algorithmxlr8.io/hld/topic/sql-vs-nosql

- *official*: [PostgreSQL](https://www.postgresql.org/docs/)

### Document stores

Flexible JSON like records for evolving data.

Lesson: https://algorithmxlr8.io/hld/topic/database-types

- *official*: [MongoDB](https://www.mongodb.com/docs/)

### Key value stores

Simple, very fast lookup by key.

Lesson: https://algorithmxlr8.io/hld-lab/design-key-value-store

### ACID vs BASE

Strict transactions versus availability first guarantees.

Lesson: https://algorithmxlr8.io/hld/topic/acid-vs-base

### Wide column stores

Large scale write heavy workloads such as Cassandra.

Lesson: https://algorithmxlr8.io/hld/topic/database-types

- *official*: [Apache Cassandra](https://cassandra.apache.org/)

### Graph databases

Model relationships first class.

Lesson: https://algorithmxlr8.io/hld/topic/database-types

### Time series and search

Specialized stores for metrics and full text queries.

Lesson: https://algorithmxlr8.io/hld/topic/elasticsearch-and-search-systems

- *official*: [Elasticsearch](https://www.elastic.co/docs)

### Indexes

B trees and how indexes speed up reads but slow writes.

Lesson: https://algorithmxlr8.io/hld/topic/indexing

- *article*: [B-tree](https://en.wikipedia.org/wiki/B-tree)

### Durability

How committed data survives crashes and power loss.

Lesson: https://algorithmxlr8.io/hld/topic/database-durability

## 9. Storage Engines

### Overview *(rec)*

How a database lays data out on disk decides how fast it reads and writes.

Lesson: https://algorithmxlr8.io/hld/topic/database-internals

### B trees and B+ trees

Balanced trees behind most relational indexes.

Lesson: https://algorithmxlr8.io/hld/topic/b-trees-and-b-plus-trees

### LSM trees

Write optimized storage used by Cassandra and RocksDB.

Lesson: https://algorithmxlr8.io/hld/topic/lsm-trees

### Write ahead log

Log every change first so a crash never loses committed data.

Lesson: https://algorithmxlr8.io/hld/topic/write-ahead-logging

### Bloom filters

Skip disk reads for keys that are surely absent.

Lesson: https://algorithmxlr8.io/hld/topic/bloom-filters

## 10. Database Performance

### Overview *(rec)*

Make one database fast before you add more of them.

Lesson: https://algorithmxlr8.io/hld/topic/query-optimization

### Connection pooling

Reuse database connections instead of opening one per request.

Lesson: https://algorithmxlr8.io/hld/topic/connection-pooling

### Denormalization

Duplicate data on purpose so reads need fewer joins.

Lesson: https://algorithmxlr8.io/hld/topic/denormalization

### Materialized views

Precompute query results and keep them up to date.

Lesson: https://algorithmxlr8.io/hld/topic/materialized-views

### Vertical partitioning

Split wide tables so hot columns stay small.

Lesson: https://algorithmxlr8.io/hld/topic/vertical-partitioning

### Data compression

Store and send less data at the cost of some CPU.

Lesson: https://algorithmxlr8.io/hld/topic/data-compression

## 11. Scaling Data

### Overview *(rec)*

When one database is not enough, split the load without losing correctness.

Lesson: https://algorithmxlr8.io/hld/topic/sharding-vs-partitioning

### Replication

Copy data to followers for read scaling and failover.

Lesson: https://algorithmxlr8.io/hld/topic/read-replicas

- *article*: [Replication](https://en.wikipedia.org/wiki/Replication_(computing))

### Sharding

Partition data across machines by key or range.

Lesson: https://algorithmxlr8.io/hld/topic/sharding

- *article*: [Shard](https://en.wikipedia.org/wiki/Shard_(database_architecture))

### Consistent hashing

Reduce data movement when nodes join or leave.

Lesson: https://algorithmxlr8.io/hld/topic/consistent-hashing

- *article*: [Consistent hashing](https://en.wikipedia.org/wiki/Consistent_hashing)

### Two phase commit

Commit one transaction across several databases.

Lesson: https://algorithmxlr8.io/hld/topic/two-phase-commit

### CAP theorem

In a partition you choose consistency or availability.

Lesson: https://algorithmxlr8.io/hld/topic/cap-theorem

- *article*: [CAP theorem](https://en.wikipedia.org/wiki/CAP_theorem)

### Consistency models

Strong, eventual and causal consistency.

Lesson: https://algorithmxlr8.io/hld/topic/consistency-models

### Transactions

ACID, isolation levels and distributed transactions.

Lesson: https://algorithmxlr8.io/hld/topic/acid-transactions

### Three phase commit

A non blocking variant of two phase commit and its limits.

Lesson: https://algorithmxlr8.io/hld/topic/three-phase-commit

### Hot keys and skew

Find and handle uneven load across partitions.

Lesson: https://algorithmxlr8.io/hld/topic/sharding

### More

#### checkpoint

Checkpoint: Data Layer Thinking. You can choose a database, explain replication and sharding and reason about consistency.

## 12. Messaging and Streams

### Overview *(rec)*

Queues decouple services and smooth traffic spikes.

Lesson: https://algorithmxlr8.io/hld/topic/asynchronous-communication

- *article*: [Message queue](https://en.wikipedia.org/wiki/Message_queue)

### Queues

Work distribution with RabbitMQ or SQS.

Lesson: https://algorithmxlr8.io/hld/topic/message-queues

- *official*: [RabbitMQ](https://www.rabbitmq.com/docs)

### Pub sub

Publish events to many subscribers.

Lesson: https://algorithmxlr8.io/hld/topic/publish-subscribe

### Event streaming

Durable ordered logs with Apache Kafka.

Lesson: https://algorithmxlr8.io/hld/topic/streaming-engines

- *official*: [Apache Kafka](https://kafka.apache.org/documentation/)

### Sync vs async

When to call and wait, and when to send and move on.

Lesson: https://algorithmxlr8.io/hld/topic/synchronous-communication

### Delivery guarantees

At most once, at least once and exactly once effects.

Lesson: https://algorithmxlr8.io/hld/topic/message-delivery-semantics

### Dead letter queues

Park messages that keep failing.

Lesson: https://algorithmxlr8.io/hld/topic/dead-letter-queues

### Backpressure

Slow producers when consumers fall behind.

Lesson: https://algorithmxlr8.io/hld/topic/backpressure-handling

### Outbox pattern

Publish events reliably alongside database writes.

Lesson: https://algorithmxlr8.io/hld/topic/change-data-capture

### Exactly once processing

Get correct results even when messages arrive twice.

Lesson: https://algorithmxlr8.io/hld/topic/exactly-once-processing-semantics

### Event sourcing

Store every change as an event and rebuild state from them.

Lesson: https://algorithmxlr8.io/hld/topic/event-sourcing

## 13. Big Data Processing

### Overview *(rec)*

Move and transform huge volumes of data in batches or as streams.

Lesson: https://algorithmxlr8.io/hld/topic/batch-vs-stream-processing

### MapReduce

Split a big job into map and reduce steps across many machines.

Lesson: https://algorithmxlr8.io/hld/topic/mapreduce

### ETL pipelines

Extract, transform and load data between systems.

Lesson: https://algorithmxlr8.io/hld/topic/etl-pipelines

### Data lakes

Keep raw data of any shape cheaply in one place.

Lesson: https://algorithmxlr8.io/hld/topic/data-lakes

### Data warehouses

Structured stores built for analytics queries.

Lesson: https://algorithmxlr8.io/hld/topic/data-warehousing

### Lakehouse

Warehouse features on top of lake storage.

Lesson: https://algorithmxlr8.io/hld/topic/data-lakehouse

### Lambda architecture

A batch layer and a speed layer side by side.

Lesson: https://algorithmxlr8.io/hld/topic/lambda-architecture

### Kappa architecture

Everything as one stream that can be replayed.

Lesson: https://algorithmxlr8.io/hld/topic/kappa-architecture

## 14. Architecture Styles

### Overview *(rec)*

Pick the simplest structure that meets your needs.

Lesson: https://algorithmxlr8.io/hld/topic/client-server-architecture

### Monolith

One deployable unit. Often the right start.

Lesson: https://algorithmxlr8.io/hld/topic/monolithic-architecture

### Microservices

Independent services with their own data and teams.

Lesson: https://algorithmxlr8.io/hld/topic/microservices-architecture

- *article*: [Microservices](https://en.wikipedia.org/wiki/Microservices)

### Event driven architecture

Services react to events instead of calling each other.

Lesson: https://algorithmxlr8.io/hld/topic/event-driven-architecture

### Layered architecture

Presentation, business and data layers with clear rules.

Lesson: https://algorithmxlr8.io/hld/topic/layered-architecture

### Hexagonal architecture

Keep business logic independent of databases and frameworks.

Lesson: https://algorithmxlr8.io/hld/topic/hexagonal-architecture

### Serverless

Functions and managed services that scale to zero.

Lesson: https://algorithmxlr8.io/hld/topic/serverless-architecture

### CQRS and event sourcing

Separate reads from writes and store changes as events.

Lesson: https://algorithmxlr8.io/hld/topic/cqrs

- *article*: [Command Query Responsibility Segregation](https://en.wikipedia.org/wiki/Command_Query_Responsibility_Segregation)

### API gateway

A single entry point for routing, auth and limits.

Lesson: https://algorithmxlr8.io/hld/topic/api-gateways

### Saga pattern

Coordinate multi step workflows without distributed locks.

Lesson: https://algorithmxlr8.io/hld/topic/saga-pattern

### Peer to peer

Nodes that act as both client and server.

Lesson: https://algorithmxlr8.io/hld/topic/peer-to-peer-architecture

### Twelve factor app

Rules for apps that deploy and scale cleanly in the cloud.

Lesson: https://algorithmxlr8.io/hld/topic/twelve-factor-app

## 15. Microservices Patterns

### Overview *(rec)*

Proven ways to split, connect and evolve services.

Lesson: https://algorithmxlr8.io/hld/topic/api-gateway-pattern

### Backend for frontend

A tailored API layer for each kind of client.

Lesson: https://algorithmxlr8.io/hld/topic/backend-for-frontend

### Sidecar pattern

Run helpers next to each service for logging, proxies and config.

Lesson: https://algorithmxlr8.io/hld/topic/sidecar-pattern

### Service mesh

Handle service to service traffic, retries and security in the platform.

Lesson: https://algorithmxlr8.io/hld/topic/service-mesh

### Strangler fig

Replace a legacy system piece by piece.

Lesson: https://algorithmxlr8.io/hld/topic/strangler-fig-pattern

### Distributed configuration

Change settings across a fleet without redeploying.

Lesson: https://algorithmxlr8.io/hld/topic/distributed-configuration

### Configuration management

Keep environment settings versioned and consistent.

Lesson: https://algorithmxlr8.io/hld/topic/configuration-management

## 16. Distributed Systems

### Overview *(rec)*

Many machines means partial failure is normal. Learn the ideas that keep systems correct.

Lesson: https://algorithmxlr8.io/hld/topic/consensus-algorithms-overview

- *article*: [Distributed computing](https://en.wikipedia.org/wiki/Distributed_computing)

### Consensus

Paxos and Raft agree on one value across nodes.

Lesson: https://algorithmxlr8.io/hld/topic/consensus-algorithms-overview

- *article*: [Raft](https://en.wikipedia.org/wiki/Raft_(algorithm))

### Leader election

Pick one coordinator and survive its failure.

Lesson: https://algorithmxlr8.io/hld/topic/leader-election

### Clocks and ordering

Logical and vector clocks when wall clocks cannot be trusted.

Lesson: https://algorithmxlr8.io/hld/topic/clock-skew

### Vector clocks

Track which events happened before others across nodes.

Lesson: https://algorithmxlr8.io/hld/topic/vector-clocks

### Distributed locks

Mutual exclusion across machines, and its pitfalls.

Lesson: https://algorithmxlr8.io/hld/topic/distributed-locking

### Failure detection

Heartbeats and timeouts.

Lesson: https://algorithmxlr8.io/hld/topic/failure-detection-mechanisms

### Gossip protocol

Spread membership and state the way rumors spread.

Lesson: https://algorithmxlr8.io/hld/topic/gossip-protocol

### Fallacies of distributed computing

Wrong assumptions that cause real outages.

Lesson: https://algorithmxlr8.io/hld/topic/handling-failures-in-distributed-systems

- *article*: [Fallacies of distributed computing](https://en.wikipedia.org/wiki/Fallacies_of_distributed_computing)

## 17. Data Structures for Scale

### Overview *(rec)*

Compact and clever structures that make huge datasets manageable.

Lesson: https://algorithmxlr8.io/hld/topic/hyperloglog

### Geohash

Encode locations as short strings for nearby searches.

Lesson: https://algorithmxlr8.io/hld/topic/geohash

### Quadtrees

Split a map into cells to find points near a location.

Lesson: https://algorithmxlr8.io/hld/topic/quad-trees

### R trees

Index rectangles and shapes for spatial queries.

Lesson: https://algorithmxlr8.io/hld/topic/r-trees

### Skip lists

Sorted lists with fast search, used by Redis sorted sets.

Lesson: https://algorithmxlr8.io/hld/topic/skip-lists

### Merkle trees

Compare large datasets by comparing hashes.

Lesson: https://algorithmxlr8.io/hld/topic/merkle-trees

### HyperLogLog

Count unique items with a tiny amount of memory.

Lesson: https://algorithmxlr8.io/hld/topic/hyperloglog

### Count min sketch

Estimate how often items appear in a stream.

Lesson: https://algorithmxlr8.io/hld/topic/count-min-sketch

## 18. Storage Systems

### Overview *(rec)*

Pick between object, file and block storage for each kind of data.

Lesson: https://algorithmxlr8.io/hld/topic/object-storage

### File storage

Shared folders and files over the network.

Lesson: https://algorithmxlr8.io/hld/topic/file-storage

### Block storage

Raw disks attached to machines, used by databases.

Lesson: https://algorithmxlr8.io/hld/topic/block-storage

### Distributed file systems

Spread huge files across many machines.

Lesson: https://algorithmxlr8.io/hld/topic/distributed-file-systems

### Replication for durability

Keep copies so data survives disk and machine loss.

Lesson: https://algorithmxlr8.io/hld/topic/data-durability-and-replication

## 19. Resilience

### Overview *(rec)*

Plan for things going wrong so users barely notice.

Lesson: https://algorithmxlr8.io/hld/topic/handling-failures-in-distributed-systems

### Retries and backoff

Retry with exponential backoff and jitter.

Lesson: https://algorithmxlr8.io/hld/topic/handling-failures-in-distributed-systems

### Circuit breaker

Stop calling a failing dependency for a while.

Lesson: https://algorithmxlr8.io/hld/topic/circuit-breaker-pattern

- *article*: [Circuit breaker design pattern](https://en.wikipedia.org/wiki/Circuit_breaker_design_pattern)

### Timeouts

Every remote call needs one.

Lesson: https://algorithmxlr8.io/hld/topic/handling-failures-in-distributed-systems

### Graceful shutdown

Finish in flight work before a server stops.

Lesson: https://algorithmxlr8.io/hld/topic/graceful-shutdown

### Bulkheads

Isolate resources so one failure does not spread.

Lesson: https://algorithmxlr8.io/hld/topic/bulkhead-pattern

### Graceful degradation

Serve a reduced experience instead of an error.

Lesson: https://algorithmxlr8.io/hld/topic/handling-failures-in-distributed-systems

### Multi region

Disaster recovery, failover and data residency.

Lesson: https://algorithmxlr8.io/hld/topic/multi-region-databases

### Chaos testing

Break things on purpose to learn how they fail.

## 20. Observability

### Overview *(rec)*

You cannot run what you cannot see.

Lesson: https://algorithmxlr8.io/hld/topic/three-pillars-of-observability

- *article*: [Observability](https://en.wikipedia.org/wiki/Observability_(software))

### Logs

Structured logs with correlation ids.

Lesson: https://algorithmxlr8.io/hld/topic/logging-best-practices

### Log aggregation

Collect logs from every service into one searchable place.

Lesson: https://algorithmxlr8.io/hld/topic/log-aggregation

### Correlation ids

Tag a request with one id so you can follow it everywhere.

Lesson: https://algorithmxlr8.io/hld/topic/correlation-ids

### Metrics

Rates, errors and durations, plus SLIs and SLOs.

Lesson: https://algorithmxlr8.io/hld/topic/metrics-and-instrumentation

- *official*: [Prometheus](https://prometheus.io/docs/)

### Tracing

Follow one request across many services.

Lesson: https://algorithmxlr8.io/hld/topic/distributed-tracing

- *official*: [OpenTelemetry](https://opentelemetry.io/docs/)

### Alerting

Page on symptoms users feel, not every blip.

Lesson: https://algorithmxlr8.io/hld/topic/alerting-and-monitoring

### Dashboards

Show health at a glance with Grafana.

Lesson: https://algorithmxlr8.io/hld/topic/dashboards-and-runbooks

- *official*: [Grafana](https://grafana.com/docs/)

### Incident response

Runbooks, postmortems and blameless culture.

Lesson: https://algorithmxlr8.io/hld/topic/dashboards-and-runbooks

### SLOs, SLIs and SLAs

Define reliability targets and what you promise users.

Lesson: https://algorithmxlr8.io/hld/topic/slos-slis-slas

## 21. Security

### Overview *(rec)*

Security is a design property, not an afterthought.

Lesson: https://algorithmxlr8.io/hld/topic/authentication-vs-authorization

### Authentication

Sessions, tokens, OAuth 2.0 and OpenID Connect.

Lesson: https://algorithmxlr8.io/hld/topic/session-vs-token-authentication

- *official*: [OAuth](https://oauth.net/2/)

### Authorization

Roles, permissions and least privilege.

Lesson: https://algorithmxlr8.io/hld/topic/rbac

### Encryption

In transit and at rest, with sound key management.

Lesson: https://algorithmxlr8.io/hld/topic/encryption-at-rest-and-in-transit

### JWT

Signed tokens that carry identity between services.

Lesson: https://algorithmxlr8.io/hld/topic/jwt

### OAuth 2.0

Let users grant access without sharing passwords.

Lesson: https://algorithmxlr8.io/hld/topic/oauth-oauth2

### Common attacks

Injection, XSS, CSRF and DDoS.

Lesson: https://algorithmxlr8.io/ai/engineering/home/security/common-attacks/sql-injection

- *official*: [OWASP](https://owasp.org/)

### Secrets management

Keep keys out of code and rotate them.

Lesson: https://algorithmxlr8.io/hld/topic/secrets-management

### Single sign on

One login across many applications.

Lesson: https://algorithmxlr8.io/hld/topic/single-sign-on

### SAML

XML based single sign on used by enterprises.

Lesson: https://algorithmxlr8.io/hld/topic/saml

### Zero trust

Verify every request, even inside your own network.

Lesson: https://algorithmxlr8.io/hld/topic/zero-trust-architecture

### TLS certificates

How certificates, chains and authorities make TLS trustworthy.

Lesson: https://algorithmxlr8.io/hld/topic/ssl-tls-deep-dive

## 22. Classic Trade Offs

### Overview *(rec)*

Most design questions come down to a few well known tensions.

Lesson: https://algorithmxlr8.io/hld/topic/tradeoff-justification

### Vertical vs horizontal scaling

Bigger machines or more machines.

Lesson: https://algorithmxlr8.io/hld/topic/vertical-vs-horizontal-scaling

### Stateful vs stateless

Where session data lives and how that affects scaling.

Lesson: https://algorithmxlr8.io/hld/topic/stateful-vs-stateless-architecture

### Strong vs eventual consistency

Correct right away or correct soon.

Lesson: https://algorithmxlr8.io/hld/topic/strong-vs-eventual-consistency

### Push vs pull

Who starts the data flow, the producer or the consumer.

Lesson: https://algorithmxlr8.io/hld/topic/push-vs-pull-architecture

### Long polling vs WebSockets

Two ways to deliver updates and when each wins.

Lesson: https://algorithmxlr8.io/hld/topic/long-polling-vs-websockets

### Concurrency vs parallelism

Dealing with many things versus doing many things at once.

Lesson: https://algorithmxlr8.io/hld/topic/concurrency-vs-parallelism

## 23. Design Interviews

### Overview *(rec)*

A repeatable way to run a 45 minute design round.

Lesson: https://algorithmxlr8.io/hld/topic/how-to-approach-hld-interviews

### Clarify requirements

Ask the right questions and state your assumptions.

Lesson: https://algorithmxlr8.io/hld/topic/requirement-clarification-and-assumptions

### Capacity estimation

Turn users and actions into servers, storage and bandwidth.

Lesson: https://algorithmxlr8.io/hld/topic/capacity-estimation

### Find bottlenecks

Spot the part that breaks first as load grows.

Lesson: https://algorithmxlr8.io/hld/topic/bottleneck-identification

### Common mistakes

Errors that cost candidates the round.

Lesson: https://algorithmxlr8.io/hld/topic/common-system-design-mistakes

### Case studies

Walk through complete designs from start to finish.

Lesson: https://algorithmxlr8.io/hld/topic/end-to-end-case-studies

### What interviewers check

How a design round is actually scored.

Lesson: https://algorithmxlr8.io/hld/topic/system-design-interview-evaluation

## 24. Practice Designs

### Overview *(rec)*

Apply everything on classic problems. Write requirements, estimates and a diagram for each.

Lesson: https://algorithmxlr8.io/hld-lab

### URL shortener

Key generation, storage and heavy read traffic.

Lesson: https://algorithmxlr8.io/hld-lab/design-url-shortener

### Chat application

Real time delivery, presence and history.

Lesson: https://algorithmxlr8.io/hld-lab/design-whatsapp

### News feed

Fan out on write versus on read.

Lesson: https://algorithmxlr8.io/hld-lab/design-facebook-news-feed

### Web crawler

Fetch and index billions of pages politely and without repeats.

Lesson: https://algorithmxlr8.io/hld-lab/design-web-crawler

### Search autocomplete

Suggest completions within milliseconds as the user types.

Lesson: https://algorithmxlr8.io/hld-lab/design-search-autocomplete

### File storage and sync

Chunking, deduplication and metadata.

Lesson: https://algorithmxlr8.io/hld-lab/design-google-drive

### Video streaming

Encoding, CDNs and adaptive bitrate.

Lesson: https://algorithmxlr8.io/hld-lab/design-youtube

### Ride sharing

Geospatial indexing and matching.

Lesson: https://algorithmxlr8.io/hld-lab/design-uber

### Notification system

Multi channel delivery with retries.

Lesson: https://algorithmxlr8.io/hld-lab/design-notification-service

### Payment system

Move money exactly once with ledgers, idempotency and reconciliation.

Lesson: https://algorithmxlr8.io/hld-lab/design-payment-system

### More

#### checkpoint

Checkpoint: Interview Ready. You can lead a 45 minute design discussion, justify trade offs and handle failure scenarios.

## FAQ

**Do I need system design as a junior developer?**

You do not need deep expertise, but knowing the basics of databases, caching and APIs makes you a stronger engineer. Interviews for mid and senior roles almost always include a design round.

**How do I practice system design?**

Pick a familiar product such as a URL shortener or chat app. Write requirements, estimate load, sketch components and defend the trade offs out loud or to a friend. Then read how real companies built similar systems.

**Is there one right answer in a design interview?**

No. Interviewers care about how you clarify requirements, reason about trade offs and handle failure. A simple design you can justify beats a complicated one you cannot.

**Do I need to know every technology listed?**

No. Learn the concepts and one or two tools in each category. Concepts such as consistency, partitioning and idempotency apply no matter which product you pick.

## Related roadmaps

- [datastructures-and-algorithms](datastructures-and-algorithms.md)
- [software-architect](software-architect.md)
- [backend](backend.md)
- [api-design](api-design.md)

