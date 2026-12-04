# Redis

*skill roadmap* · about 80 hours · Databases

> Step by step guide to learning Redis in 2026

Source: https://roadmap.algorithmxlr8.io/redis

Redis is an in memory data store that answers in microseconds. Teams use it as a cache, a session store, a message broker, a rate limiter, a leaderboard and increasingly as a vector store for AI features.
This roadmap starts with the core data types and commands, then covers expiry, persistence, messaging, scripting, replication, clustering and the patterns that make Redis safe in production.

## 1. Introduction

### Overview *(rec)*

Learn what Redis is and where it fits in an architecture.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-redis-fundamentals

- *official*: [Redis documentation](https://redis.io/docs/)
- *article*: [Redis](https://en.wikipedia.org/wiki/Redis)

### In memory data store

Data lives in RAM, which makes reads and writes extremely fast and capacity more expensive.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-key-value-store

### Common use cases

Caching, sessions, queues, rate limits, counters, leaderboards and pub sub.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-redis-in-microservices

### Redis vs Memcached

Redis offers rich types and persistence while Memcached is a simple cache.

Lesson: https://algorithmxlr8.io/hld/topic/distributed-caching

### Valkey and forks

Compatible open source alternatives to know about.

## 2. Setup

### Overview *(rec)*

Run Redis and connect to it.

### Docker *(rec)*

Start a server with one command on any machine.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-docker-run

### Package or source *(alt)*

Install with your OS package manager or build from source.

### redis-cli

The command line client for sending commands and inspecting keys.

- *official*: [redis-cli](https://redis.io/docs/latest/develop/tools/cli/)

### Redis Insight *(rec)*

A GUI to browse keys, run commands and profile memory.

- *tool*: [Redis Insight](https://redis.io/insight/)

### Managed Redis

Redis Cloud, ElastiCache and Memorystore run it for you.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-elasticache

## 3. Strings and Keys

### Overview *(rec)*

The simplest type and the way keys work.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-string

- *official*: [Data types](https://redis.io/docs/latest/develop/data-types/)

### SET and GET

Store and read a value. Strings can hold text, numbers or binary data.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-string

### Key naming

Use clear patterns such as user colon 42 colon profile. Avoid very long keys.

### Counters

INCR and DECR are atomic, perfect for counts and rate limiting.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-string

### EXPIRE and TTL

Give keys a lifetime so they delete themselves.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-expiration

### SCAN vs KEYS

Use SCAN to iterate safely. KEYS blocks the server on large datasets.

## 4. Core Data Structures

### Overview *(rec)*

Redis shines because of its typed structures.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-redis-data-types

### Hashes *(rec)*

Field value maps, good for objects such as user profiles.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-hash

### Lists *(rec)*

Ordered sequences. Push and pop at either end for queues and stacks.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-list

### Sets

Unique unordered values with union, intersection and difference.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-set

### Sorted sets *(rec)*

Members with scores, ideal for leaderboards and priority queues.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-sorted-set

### Bitmaps

Compact flags per id, useful for daily active user tracking.

### HyperLogLog

Count unique items with tiny memory and small error.

Lesson: https://algorithmxlr8.io/hld/topic/hyperloglog

### Geospatial

Store coordinates and query by radius.

Lesson: https://algorithmxlr8.io/hld/topic/geohash

### Bloom filters and probabilistic types *(opt)*

Fast membership checks with some false positives.

Lesson: https://algorithmxlr8.io/hld/topic/bloom-filters

### More

#### checkpoint

Checkpoint: Data modeller. You can now choose the right Redis type for counters, queues, sets and rankings.

## 5. Streams and Messaging

### Overview *(rec)*

Move events between parts of a system.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-redis-pubsub

- *official*: [Streams](https://redis.io/docs/latest/develop/data-types/streams/)

### Pub Sub

Fire and forget messages to current subscribers. Nothing is stored.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-redis-pubsub

### Streams *(rec)*

An append only log with consumer groups, acknowledgements and replay.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-redis-streams

### Lists as queues

Simple work queues with blocking pops.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-list

### Consumer groups

Share work among several workers with at least once delivery.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-consumer-groups

### Delivery trade offs

Know when to use Redis messaging and when a broker like Kafka fits better.

Lesson: https://algorithmxlr8.io/hld/topic/message-delivery-semantics

## 6. JSON and Search

### Overview *(rec)*

Query documents and text inside Redis.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-serialization-m38

- *official*: [Redis Stack](https://redis.io/docs/latest/operate/oss_and_stack/)

### JSON

Store and update JSON documents with path expressions.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-serialization-m38

### Search and query

Secondary indexes and full text search over hashes and JSON.

### Vector search

Store embeddings for similarity search and retrieval for AI apps.

### Time series

Append and aggregate metrics over time.

### Graph and other modules *(opt)*

Check current support before relying on extra modules.

## 7. Caching Patterns

### Overview *(rec)*

Use Redis to speed up applications safely.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-redis-cache-m38

### Cache aside *(rec)*

The app reads the cache first, loads from the database on a miss and fills the cache.

Lesson: https://algorithmxlr8.io/hld/topic/caching-strategies

### Write through and write behind

Update cache and database together or later in the background.

Lesson: https://algorithmxlr8.io/hld/topic/read-through-vs-write-through-cache

### TTL strategy

Pick lifetimes that balance freshness and load.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-ttl-m38

### Cache invalidation

The hard part. Delete or update keys when data changes.

Lesson: https://algorithmxlr8.io/hld/topic/cache-invalidation

### Stampedes

Prevent many requests rebuilding the same expired key at once with locks or jitter.

Lesson: https://algorithmxlr8.io/hld/topic/cache-stampede

### Eviction policies

allkeys-lru, volatile-ttl and others decide what leaves when memory is full.

Lesson: https://algorithmxlr8.io/hld/topic/cache-eviction-policies

- *official*: [Key eviction](https://redis.io/docs/latest/develop/reference/eviction/)

## 8. Transactions and Scripting

### Overview *(rec)*

Run several steps atomically.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-redis-transactions

- *official*: [Transactions](https://redis.io/docs/latest/develop/interact/transactions/)

### MULTI and EXEC

Queue commands and run them as one unit.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-redis-transactions

### WATCH

Optimistic locking that aborts if a key changed.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-optimistic-locking

### Lua scripts

Run custom atomic logic on the server with EVAL.

### Functions

The newer, managed way to store server side logic.

### Pipelining

Send many commands in one round trip to cut latency.

## 9. Persistence

### Overview *(rec)*

Decide how much data you can afford to lose.

- *official*: [Persistence](https://redis.io/docs/latest/operate/oss_and_stack/management/persistence/)

### RDB snapshots

Point in time dumps that are compact and fast to restore.

### AOF

An append only log of writes with configurable fsync for stronger durability.

### Combining RDB and AOF

Use both for fast restarts and better safety.

### Backups

Copy snapshots off the machine regularly.

### Durability limits

Understand what each setting loses on a crash.

## 10. Replication and HA

### Overview *(rec)*

Keep running when a node fails.

Lesson: https://algorithmxlr8.io/hld/topic/read-replicas

- *official*: [Replication](https://redis.io/docs/latest/operate/oss_and_stack/management/replication/)

### Primary and replicas

Copy data to replicas for read scaling and safety.

Lesson: https://algorithmxlr8.io/hld/topic/read-replicas

### Sentinel

Monitors nodes and promotes a replica automatically.

### Failover behaviour

Replication is asynchronous, so a failover can lose recent writes.

### Client side handling

Retry and reconnect logic in your drivers.

## 11. Scaling

### Overview *(rec)*

Grow past one machine.

Lesson: https://algorithmxlr8.io/hld/topic/vertical-vs-horizontal-scaling

- *official*: [Redis Cluster](https://redis.io/docs/latest/operate/oss_and_stack/management/scaling/)

### Redis Cluster

Data is split into hash slots across several primaries.

### Hash tags

Force related keys into the same slot so multi key commands work.

Lesson: https://algorithmxlr8.io/hld/topic/consistent-hashing

### Client sharding

Spread keys in the application as a simpler approach.

Lesson: https://algorithmxlr8.io/hld/topic/sharding

### Proxies

Tools that hide topology from clients.

### Memory planning

Estimate dataset size and overhead before choosing node sizes.

## 12. Security

### Overview *(rec)*

A default open Redis is a serious risk.

Lesson: https://algorithmxlr8.io/hld/topic/authentication-vs-authorization

- *official*: [Security](https://redis.io/docs/latest/operate/oss_and_stack/management/security/)

### Authentication and ACLs

Set strong passwords and per user command permissions.

### Network exposure

Bind to private interfaces and never expose Redis to the public internet.

### TLS

Encrypt traffic between clients and servers.

Lesson: https://algorithmxlr8.io/hld/topic/ssl-tls-deep-dive

### Dangerous commands

Restrict or rename FLUSHALL, CONFIG and similar.

### Secrets in keys

Avoid storing sensitive data without expiry or encryption.

Lesson: https://algorithmxlr8.io/hld/topic/secrets-management

### More

#### checkpoint

Checkpoint: Safe in production. You can now cache correctly, persist data and run Redis with failover and security.

## 13. Using Redis in Apps

### Overview *(rec)*

Connect from code and use it well.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-redis-in-microservices

### Client libraries

ioredis and node-redis for Node, redis-py for Python and Jedis for Java.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-redistemplate

### Connection pooling

Reuse connections and set timeouts.

Lesson: https://algorithmxlr8.io/hld/topic/connection-pooling

### Rate limiting

Fixed window, sliding window and token bucket with counters or sorted sets.

Lesson: https://algorithmxlr8.io/hld/topic/rate-limiting

### Distributed locks

Use SET with NX and expiry, and understand the limits of the Redlock idea.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-distributed-lock

### Sessions

Store login sessions with expiry for stateless web servers.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-session

### Job queues *(opt)*

Libraries such as BullMQ build reliable queues on Redis.

Lesson: https://algorithmxlr8.io/hld/topic/message-queues

## 14. Operations

### Overview *(opt)*

Watch and tune a running instance.

### INFO and monitoring

Memory use, hit rate, connected clients and evictions.

### Slow log

Find commands that take too long.

### Latency tuning

Avoid big keys and blocking commands.

Lesson: https://algorithmxlr8.io/hld/topic/latency-throughput-bandwidth

### Memory optimisation

Use compact encodings, short keys and the right types.

### Benchmarking

redis-benchmark gives a baseline for your hardware.

## FAQ

**Is Redis a database or a cache?**

Both. It is most often used as a cache, but it can persist data to disk and serve as a primary store for the right workloads. Always decide what happens if the data is lost.

**Does Redis lose data when it restarts?**

Not necessarily. With RDB snapshots or the append only file it can recover after a restart. Without persistence everything in memory is gone, which is fine for a pure cache.

**Is Redis single threaded?**

Command execution is mostly single threaded, which makes operations atomic and simple to reason about. Newer versions use extra threads for network I/O. You scale further with replicas and clusters.

**What about Valkey and other forks?**

Valkey is an open source fork that stays compatible with Redis commands, and several managed services offer it. Everything you learn here applies, so check licences and features when you choose.

## Related roadmaps

- [backend](backend.md)
- [system-design](system-design.md)
- [postgresql](postgresql.md)

