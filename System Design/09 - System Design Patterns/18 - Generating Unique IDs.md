# Generating Unique IDs

Difficulty: **Easy** · Plan: algorithmxlr8+ · By Himanshu Singour

> Create globally unique, sortable, time-ordered IDs without coordination overhead.

Source: https://algorithmxlr8.io/system-design/interview-pattern/generating-unique-ids

## 1. What is the Unique ID Problem?

**Generating unique IDs means assigning every record a value nobody else will ever assign**, even when many servers are creating records at the exact same moment with zero coordination between them.

![Three servers each generate a unique id at the same instant with zero coordination between them](images/generating-unique-ids/1785237380425-966039924.png)

> **One line definition:** generate globally unique ids across distributed servers using database auto-increment (single DB only), random UUIDs, or Snowflake-style time-based ids for sortable, distributed generation.

#### 1.1 What the ID actually needs to satisfy

Before picking a strategy, separate the **hard requirements** from the **nice-to-haves**. Every ID scheme must guarantee global uniqueness and support the throughput of the busiest write path in the system (thousands of ids per second for a large platform). Sortability and a compact representation are valuable but negotiable, most designs trade one of them away.

- **Global uniqueness:** two different entities must never receive the same id, even across data centers.
- **High throughput:** id generation cannot become the bottleneck during a traffic spike.
- **Sortable (nice-to-have):** ids that increase over time make range scans and pagination cheap.
- **Compact (nice-to-have):** shorter ids mean smaller indexes and less network payload.

This problem shows up everywhere: order ids in an e-commerce system, message ids in a chat app, event ids in an analytics pipeline. Any time multiple servers need to create records independently and simultaneously, they need a way to guarantee the ids they hand out never collide.

#### 1.2 Why this problem gets harder at scale

At small scale, a single database with an auto-increment column solves this trivially. The problem only becomes interesting once the system spans multiple servers or databases that all need to mint ids independently, without talking to each other for every single id.

---

## 2. Why Auto-Increment Breaks at Scale

A single database auto-increment column (1, 2, 3...) is simple and works great, **as long as there is only one database.**

![Multiple shards send id requests through a single auto-increment counter that must serialize every write](images/generating-unique-ids/1785237382353-474554084.png)

- The moment you shard your database (multiple independent database instances), each shard counting its own 1, 2, 3... produces duplicate ids across shards.
- A distributed system needs an id strategy that **works without a single shared counter.**

#### 2.1 Why a distributed counter does not fix it

A natural fix is to keep the counter but move it to a fast, shared store like Redis. This works for modest scale, but a **single shared counter is still a single serialization point**: every write across every shard has to round-trip to that one counter before it can proceed, which reintroduces the exact bottleneck sharding the database was meant to remove.

The practical fix is to give each shard or node its own counter, offset so the ranges never overlap (node 1 uses 1,2,3..., node 2 uses 1000000001, 1000000002...). This restores parallel writes but adds operational complexity: someone has to track and hand out those offset ranges.

---

## 3. Option 1: UUIDs (Random IDs)

**Generate 128 random bits, and trust the math: with that much randomness, the odds of two ids colliding are astronomically small.** No coordination needed at all.

![Each server independently generates its own random 128-bit UUID with no coordination required](images/generating-unique-ids/1785237383882-194843620.png)

```python
import uuid
order_id = uuid.uuid4()
# 550e8400-e29b-41d4-a716-446655440000
# generated on ANY server, no coordination, effectively unique
```

- **Pros:** zero coordination, generate anywhere, dead simple, no single point of failure.
- **Cons:** completely random order (see next section for why that matters), and 128 bits (16 bytes) is larger than a simple integer.

#### 3.1 UUIDv7: getting the best of both worlds

A newer UUID variant, **UUIDv7** (standardized in 2024), directly addresses the random-order weakness: it places a timestamp in the most significant bits, exactly like Snowflake, followed by random bits for uniqueness. The result is a UUID that is time-sortable, avoiding the B-tree page-split penalty, while remaining a standard 128-bit UUID that fits existing UUID database columns without any schema change.

```python
# UUIDv7 structure (128 bits total)
# 48 bits: unix timestamp in milliseconds
# 74 bits: random
# 6 bits: version/variant markers
import uuid  # Python 3.14+ has uuid.uuid7() natively; older versions need a library
new_id = uuid.uuid7()  # sortable AND a standard UUID
```

#### 3.2 Just how unlikely is a UUID collision?

It is worth internalizing just how safe UUIDv4 is against collisions. With 122 random bits, generating a billion UUIDs still carries only about a 1 in 2 x 10^18 chance of any collision, small enough that hardware failures are far more likely to corrupt your data first. This is why UUIDs need no coordination between nodes at all: the birthday-paradox math makes collisions a non-issue in practice.

---

## 4. The Hidden Cost of Random IDs: Database Indexes

**Random UUIDs quietly hurt database performance** in a way that trips up a lot of engineers who reach for them by default.

![Random UUID inserts hit cold, uncached B-tree pages while sequential ids keep appending to the same hot cached page](images/generating-unique-ids/1785237385937-407363907.png)

- Databases store primary key indexes as B-trees, and sequential ids append cleanly to the end, which is cheap.
- Random ids insert at random points throughout the tree, causing expensive page splits and worse cache locality, measurably slower writes at scale.
- **This is exactly why time-sortable id schemes (next section) exist**: get the "generate anywhere" benefit of UUIDs without the random-insert index penalty.

#### 4.1 Why random inserts are slow: the buffer pool

The deeper reason random ids hurt write performance is the database **buffer pool** (its in-memory cache of index pages). Sequential ids always insert at the rightmost edge of the B-tree, so the same page stays hot in memory across many inserts. Random ids scatter inserts across the entire key range, constantly pulling cold pages off disk into memory, evicting other useful pages, and generating far more I/O per insert.

> **Rule of thumb**
> 
> If your table is small enough to fit entirely in memory, random ids cost little. The penalty shows up specifically once the index outgrows RAM, which is exactly when it starts to matter at scale.

---

## 5. Option 2: Snowflake-Style IDs

**Twitter Snowflake (and its many descendants) packs a timestamp, a machine id, and a sequence number into one 64-bit integer.** Unique, sortable by creation time, and needs no central coordinator.

![Bit layout of a 64-bit Snowflake id: unused sign bit, 41-bit timestamp, 10-bit machine id, 12-bit sequence](images/generating-unique-ids/1785237387631-100222737.png)

- **Timestamp (41 bits):** milliseconds since a custom epoch, giving about 69 years of range and making ids naturally sortable by time.
- **Machine id (10 bits):** up to 1024 machines can each generate ids independently, no coordination between them.
- **Sequence (12 bits):** up to 4096 unique ids per machine, per millisecond, for high-throughput bursts.

#### 5.1 Choosing your epoch

Snowflake implementations use a **custom epoch** (a reference start date) rather than the standard Unix epoch of January 1, 1970. Since only 41 bits are allocated to the timestamp, starting the count from, say, a company founding date instead of 1970 effectively extends the usable range further into the future before the bits run out, which is why nearly every real Snowflake implementation (Twitter, Discord, Instagram) defines its own custom epoch.

#### 5.2 Generating one id, step by step

Concretely, generating one id is a small local decision, no network call required. The generator reads its current timestamp; if it matches the timestamp used for the previous id, it increments a sequence counter (allowing multiple ids within the same millisecond); if the clock has moved to a new millisecond, the sequence resets to zero. The final id concatenates the timestamp, the fixed machine id, and this sequence value.

---

## 6. Why Time-Sortable IDs Matter

**Because the timestamp sits in the most significant bits, a larger id was always generated later.** Sorting by id is the same as sorting by creation time, with zero extra columns or indexes needed.

![Random-order id writes scatter across the index and slow down under load, while time-sortable ids append in order and stay fast](images/generating-unique-ids/1785237389218-513498062.png)

- Pagination ("give me the next 20 after this one") becomes a trivial range query on the id itself.
- This is precisely why Snowflake-style ids are the standard for feeds, chat messages, and any system that constantly needs "most recent first."

#### 6.1 A worked example: 64 bits, broken down

Concretely, a 64-bit Snowflake-style id typically reserves 1 bit (always zero, keeps the number positive), 41 bits for a millisecond timestamp, 10 bits for a machine or shard identifier, and 12 bits for a per-millisecond sequence counter. That budget allows up to 1,024 distinct machines, each capable of generating 4,096 unique ids within the same millisecond, and roughly 69 years of timestamps before the 41-bit field overflows.

```python
# reading a snowflake id back apart
id = 1541815603606036480
sequence   = id & 0xFFF                  # last 12 bits
machine_id = (id >> 12) & 0x3FF          # next 10 bits
timestamp  = (id >> 22) + CUSTOM_EPOCH_MS  # remaining 41 bits
```

Time-sortable ids also make debugging easier: given just an id, an engineer can immediately tell roughly when the record was created without a separate lookup, since the timestamp is embedded in the id itself.

---

## 7. The One Real Risk: Clock Issues

Snowflake-style schemes lean on the system clock, and **clocks are not perfectly reliable.**

![System clock jumps backward after an NTP correction; the id generator detects it and pauses before resuming safely](images/generating-unique-ids/1785237390866-66325610.png)

- **Clock skew:** if a machine clock is corrected backward (NTP adjustment), it could theoretically regenerate an id it already used.
- **The standard mitigation:** keep clocks synced via NTP, and have the id generator detect backward time and either wait or raise an error rather than silently reusing a timestamp.
- This is a known, well-handled edge case in every production Snowflake implementation, not a fatal flaw, but worth naming if asked.

#### 7.1 How real systems correct clock drift

Production machines run **NTP (Network Time Protocol)** in the background, which continuously nudges the local clock toward the correct time in small steps. Well-behaved NTP configurations avoid large backward jumps entirely; instead of stepping the clock back, the id generator briefly pauses (refusing to hand out new ids for the few milliseconds it takes for real time to catch up to the last-used timestamp).

#### 7.2 An alternative: Hybrid Logical Clocks

Some distributed databases (CockroachDB, MongoDB) use a **Hybrid Logical Clock** instead of a raw timestamp: a physical clock reading combined with a logical counter that only ever moves forward. This guarantees monotonically increasing values for ordering purposes even if the underlying machine clock briefly jumps backward, at the cost of extra bookkeeping most simple id generators skip.

This is also why cloud providers publish guarantees around clock synchronization (AWS Time Sync Service, Google TrueTime): teams building id generators at scale often lean on these managed services rather than running their own NTP setup from scratch.

---

## 8. Choosing Your ID Strategy

![Decision tree for choosing an id strategy based on sortability need and infrastructure control, leading to UUIDv4, UUIDv7, or Snowflake](images/generating-unique-ids/1785237392438-251392225.png)

- **Single database, no sharding planned:** plain auto-increment. Simplest option, do not overthink it.
- **Fully distributed, order does not matter:** UUID v4. Zero coordination, accept the index cost or use a UUID variant designed to be less random (like UUIDv7, which embeds a timestamp prefix).
- **Distributed AND need time-ordering** (feeds, messages, event logs): Snowflake-style ids. The industry default for this exact combination.

#### 8.1 An alternative: a centralized ID generation service

Some architectures use a **dedicated ID generation microservice** rather than distributing generation logic to every application server. This service hands out IDs, often in pre-allocated batches (a range of 1000 ids at a time) to each requesting server, so most ID assignment still happens locally without a network call, while a shared service ensures no overlap between ranges.

- **Pros:** centralizes the uniqueness logic in one auditable place, easy to reason about and monitor.
- **Cons:** the ID service itself becomes a dependency, needing its own redundancy (see the Removing Single Points of Failure pattern) to avoid becoming a bottleneck or SPOF.

#### 8.2 A quick decision tree

Boiled down to two questions: **do you need sortability**, and **do you control your own server infrastructure**? If sortability does not matter, a plain UUIDv4 is simplest. If it does matter but you are on managed infrastructure without dedicated machine ids to hand out, UUIDv7 gives you sortability for free. If you fully control your infrastructure and want the smallest, fastest ids, a Snowflake-style generator is worth the added operational ownership.

> **Default choice**
> 
> When in doubt, most teams today reach for UUIDv7: it needs zero coordination, fits existing UUID columns, and is sortable. Reach for full Snowflake only when the extra compactness or throughput is worth owning the machine-id allocation problem.

There is no universally correct answer here. The right choice depends entirely on whether your bottleneck is write throughput, index performance, or operational simplicity, which is exactly the kind of tradeoff interviewers want to hear you reason through out loud.

---

## 9. How to Answer This in an Interview

1. State why auto-increment breaks: it needs one shared counter, which sharded/distributed systems do not have.
2. Present UUIDs as the zero-coordination answer, then immediately flag the index performance cost of random insertion order.
3. Introduce Snowflake as the standard fix: timestamp plus machine id plus sequence, packed into one sortable integer.
4. Explain why sortability matters: pagination and "most recent" queries become trivial range scans.
5. Mention the clock skew edge case briefly, it shows depth without over-focusing on a rare failure mode.

#### 9.1 What real companies actually chose

It helps to cite real precedent in an interview. **Twitter** published the original Snowflake design (64-bit, decentralized, time-sortable) in 2010 to replace an auto-increment MySQL column that could not keep up. **Discord** uses a near-identical Snowflake format with its own custom epoch. **Instagram** took a related approach, encoding a shard id and a per-shard sequence into a 64-bit id backed by Postgres, showing the same bit-packing idea adapts across very different storage layers.

> **Interview tip**
> 
> Lead with the auto-increment bottleneck, then present UUIDs and Snowflake as two ends of a spectrum (coordination-free vs. sortable-and-compact), and land on the tradeoff your specific system cares about most.

## 10. Key Takeaways

- Auto-increment works great for one database, and breaks the moment you shard or distribute.
- UUIDs need zero coordination but are randomly ordered, which hurts database index performance.
- Snowflake-style ids combine timestamp, machine id, and sequence into one sortable, unique 64-bit integer.
- Time-sortable ids make "most recent" queries and pagination free, just sort by id.
- Clock skew is the one real risk in time-based schemes, handled with NTP sync and backward-time detection.
- Pick based on your actual constraint: single DB simplicity, zero-coordination randomness, or distributed sortability.

- **Auto-increment does not survive sharding:** once writes fan out across multiple databases, a single incrementing counter becomes a bottleneck and a single point of failure.
- **UUIDs trade index locality for zero coordination:** great for uniqueness, but random ordering can hurt write-heavy tables at scale.
- **Snowflake-style ids give you both:** sortable and coordination-free, at the cost of owning machine-id allocation and clock discipline.
