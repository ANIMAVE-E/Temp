# Cache Consistency

*Master High Level Design › Caching*

Source: https://algorithmxlr8.io/hld/cache-consistency

A cache is, by definition, a second copy of data that already lives somewhere else. The moment there are two copies of anything, a real question follows immediately: what happens the instant those two copies disagree, and how long is that disagreement allowed to last before it becomes a real problem. **Cache consistency** is the set of ideas and techniques for answering that question deliberately, rather than leaving it to chance.

![The instant data changes in the source of truth, a cached copy elsewhere becomes, at least briefly, out of date](../images/cache-consistency/1785396029480-925377850.png)

---

## 1. What Cache Consistency Actually Means

Consistency, in this context, is a statement about how closely a cached value tracks the true, current value in the source of truth, and how quickly it catches up after that true value changes. A perfectly consistent cache would reflect every change instantly, everywhere, which is both extremely expensive and, in most real systems, unnecessary.

This topic sits one level above Cache Invalidation, invalidation is a specific mechanism for removing or updating a stale entry, while consistency is the broader policy question of how much staleness a given piece of data can tolerate in the first place, a question invalidation strategy exists to implement.

It is worth being honest that perfect consistency and caching are, in a real sense, in tension with each other by design. The entire value of a cache comes from not checking the source of truth on every single read, and the entire risk of a cache comes from exactly that same decision, there is no version of caching that gets the speed benefit without accepting at least some window of possible staleness.

This is why experienced teams treat consistency as a design decision made deliberately at the start, for each meaningfully different kind of data in a system, rather than a single global setting applied uniformly and never revisited.

A closing way to hold this idea: every cache introduces a small window in time where two answers to the same question could both be technically true, the job of this topic is deciding, deliberately, how wide that window is allowed to be for each kind of data a system holds.

---

## 2. Strong vs Eventual Consistency, Applied to Caching

![Strong consistency guarantees the latest value every time, at the cost of speed; eventual consistency is faster, but briefly risks an older value](../images/cache-consistency/1785282050023-909823445.png)

This is the same strong-versus-eventual framing covered in the CAP theorem material elsewhere in this course, applied specifically to the cache layer. A **strongly consistent** cache guarantees every read reflects the most recent write, which usually means paying for coordination, a synchronous cache update on every write, or checking with the source of truth before trusting a cached value at all. An **eventually consistent** cache accepts that a read might briefly return an older value, in exchange for not paying that coordination cost on every single operation.

Most caching in practice defaults to eventual consistency, precisely because the entire point of caching is avoiding expensive, synchronous work on every read, and strong consistency tends to reintroduce exactly the cost caching was meant to remove.

A useful middle ground some systems reach for is bounded staleness, a guarantee that a cached value is never more than a specific, known amount of time out of date, say five seconds, rather than a vague, unspecified eventual. This gives an application team something concrete to design around, rather than an open ended promise that things will become consistent at some unspecified point.

It is worth noting these are not the only two points on the spectrum either, real systems often implement something in between, session consistency, causal consistency, each making a slightly different promise about exactly what a reader is guaranteed to see relative to writes that have already happened.

Naming the specific model a system uses, rather than describing it vaguely as just eventually consistent, is often what separates a strong system design answer from a merely adequate one, bounded staleness with a five second guarantee is a concrete, testable claim in a way that eventually is not.

---

## 3. The Read-Your-Own-Writes Problem

![A user updating their own data and immediately reloading the page needs to see their own change reflected right away, not a stale cached copy](../images/cache-consistency/1785282051737-729133865.png)

One specific consistency expectation matters more than almost any other in practice: a user who just changed something, their own profile, their own settings, expects to see that change immediately on the very next page load. Serving them a stale, pre-change cached value, even briefly, reads as a visible bug, "I just saved this, why does it still show the old value", in a way that a stranger seeing slightly stale data elsewhere in the system usually does not.

Systems that care about this explicitly invalidate a user own cached data synchronously as part of the write itself, guaranteeing their very next read is a clean miss that fetches the fresh value, even if other users continue reading a slightly stale cached copy for a little longer.

This guarantee gets harder, not easier, in a distributed cache cluster, the write might invalidate a key on one replica while the very next read happens to land on a different replica entirely that never received that invalidation yet. Handling this properly usually means the write path explicitly invalidating across every replica, not just one, or routing that specific user follow-up read through the primary rather than any replica.

---

### 3.1 Monotonic reads: a related, subtler guarantee

![Once a user has seen a newer version of the data, they should never see an older version afterward, even if that older version is technically still cached somewhere](../images/cache-consistency/1785282053394-560646995.png)

A related guarantee, **monotonic reads**, says that once a user has observed a given version of the data, they should never observe an older version afterward, even from a different cache replica. Without this guarantee, a user could refresh a page and see their comment count go from 10 to 12 back down to 10, technically explainable by which replica answered which request, but confusing and buggy-looking to the actual person watching it happen.

![Pinning a user's session consistently to the same cache replica is a simple, common way to provide this guarantee without coordinating every replica globally](../images/cache-consistency/1785282055095-7934954.png)

A common, pragmatic way to provide this without full global coordination is **session affinity**, routing a given user consistently to the same cache replica for the duration of their session, so whatever that replica has already shown them cannot un-happen from their perspective, even if other replicas are at slightly different points in catching up.

It is worth distinguishing this from read-your-own-writes explicitly, read-your-own-writes is about a user seeing their own recent change, monotonic reads is about a user never going backward in time relative to anything they have already seen, their own change or otherwise. A system can satisfy one without automatically satisfying the other.

---

## 4. Write-Behind and the Consistency It Risks

![Writing to the cache first and the database later speeds up the write path, but risks losing the pending write if something crashes in between](../images/cache-consistency/1785282056775-962960181.png)

A **write-behind** (or write-back) cache accepts a write into the cache immediately, and asynchronously flushes it to the database sometime shortly after, rather than waiting for the database write to complete before responding. This makes writes feel very fast, but introduces a real consistency risk: if the cache crashes before that asynchronous flush completes, the write is lost entirely, and the database never learns it was supposed to happen at all.

This trade-off is why write-behind is reserved for data where losing a very recent write occasionally is genuinely tolerable, view counts, analytics increments, rather than anything resembling a financial transaction or an inventory count.

Some systems reduce this risk by pairing write-behind with a durable, persisted queue for the pending writes, so a cache crash loses the in-memory copy but not the record that a write was still owed to the database, which can be replayed once the cache recovers. This narrows, though does not fully eliminate, the window of real risk.

Contrast this with write-through, covered under Cache Invalidation, which updates the cache and the database as part of the same synchronous operation. Write-through is slower per write, but never has this specific data-loss window, an intentional trade of latency for a stronger consistency guarantee.

---

## 5. Consistency Across Multiple Cache Replicas

![A replica of the cache itself can briefly lag behind its primary, meaning even two reads of the same cache can disagree for a moment](../images/cache-consistency/1785282058541-454090894.png)

In a replicated cache cluster, covered in more depth under Distributed Cache Architecture, the replicas themselves can briefly lag behind their primary. This means even asking "the cache" the same question twice, if those two reads happen to land on different replicas, can return two different answers for a brief window, a second, independent layer of potential staleness on top of whatever staleness exists between the cache and the database.

- Reading from a primary only, guaranteeing consistency at the cost of concentrating all read load onto one node.
- Reading from any replica, spreading load evenly at the cost of the brief lag described above.
- Reading with session affinity, a practical middle ground covered in the next section.

Most cache technologies expose configuration for exactly this trade-off, letting a team choose read-from-primary for data that cannot tolerate the lag, and read-from-any-replica for data where spreading load matters more than perfect synchronization.

This lag is usually measured in single-digit milliseconds under normal healthy operation, small enough to be irrelevant for most data, but worth remembering it is never literally zero, replication takes real, physical time no matter how fast the underlying network is.

---

## 6. Consistency Across Regions

![A write in one region needs time to propagate to a cache cluster running in another region entirely](../images/cache-consistency/1785396029480-409985523.png)

For a multi-region deployment, covered under Distributed Cache Architecture as well, a write in one region has to physically travel to reach a cache cluster running in another region, which takes real time, often tens to hundreds of milliseconds depending on distance. During that window, a user in the second region can see genuinely older data than a user in the first region sees, a real, physical consequence of the CAP theorem rather than a bug to be engineered away entirely.

This is precisely why globally distributed systems are often explicit about which operations are allowed to be region-local and eventually consistent, and which absolutely require a round trip to a single authoritative region regardless of the latency cost, a decision that belongs to the business logic, not just the caching layer.

---

### 6.1 A concrete example

Imagine a user in Tokyo updating their profile, served by a cache cluster in the Asia region, while a user in London reads that same profile a moment later, served by a completely separate cache cluster in Europe. Until the write physically propagates across regions, the London user may briefly see the old profile, not because anything is broken, but because two different physical caches, on two different continents, simply have not had time to agree yet.

Whether that brief gap is acceptable is ultimately a product decision as much as a technical one, for most social profile data, a few hundred milliseconds of lag between regions is unnoticeable and harmless. For something like a real-time collaborative document, that same lag might be genuinely unacceptable, calling for a fundamentally different architecture rather than just a faster cache.

---

## 7. The Dual-Write Problem

![Writing to the database and the cache as two separate operations creates a window where one can succeed while the other fails](../images/cache-consistency/1785282061876-909097836.png)

A subtle but common source of inconsistency comes from treating "update the database" and "update the cache" as two separate operations in application code. If the database write succeeds but the cache write fails, for any reason, a dropped connection, a timeout, a crash between the two calls, the cache and database are left disagreeing, with nothing in the system aware that this happened.

**python**

```python
# the dangerous pattern
db.save(user)          # succeeds
cache.set(key, user)   # fails silently, or the process crashes right here
# now the database and cache permanently disagree, with no error raised anywhere
```

What makes this problem particularly dangerous in practice is how quiet it is, nothing crashes loudly, no error necessarily surfaces anywhere, the system simply keeps running with two disagreeing copies of the truth until someone notices a specific piece of data looks wrong, sometimes long after the inconsistency actually happened.

Reversing the order, writing to the cache first and the database second, does not actually solve this, it just relocates which operation is allowed to fail silently. The underlying issue is having two separate writes at all, not which one happens first.

---

## 8. Using Change Data Capture to Avoid Dual Writes

![Writing to only the database, and letting a change data capture stream reliably drive cache updates afterward, removes the dual-write race entirely](../images/cache-consistency/1785396029477-709513131.png)

The most robust fix, already introduced under Cache Invalidation, is to stop writing to the cache directly from application code entirely. Instead, the application writes only to the database, and a **Change Data Capture (CDC)** stream watching the database write-ahead log reliably picks up that change and drives the cache update from there. This collapses two independent operations that could fail separately back into a single source of truth for what actually changed, removing the dual-write race by construction rather than by careful discipline in application code.

Beyond fixing the dual-write race, this approach has a second, quieter benefit, it works uniformly no matter how many different code paths eventually write to that database table, a new feature added months later automatically gets correct cache invalidation for free, without anyone needing to remember to wire it up by hand.

---

### 8.1 The trade-off CDC introduces

This is not a free fix either, it introduces a small delay between the database write completing and the cache reflecting it, since the CDC pipeline needs a moment to notice and process the change. For most data this delay, typically milliseconds to a few seconds, is a perfectly acceptable trade for eliminating an entire class of silent, hard-to-debug inconsistency bugs.

---

## 9. Choosing a Consistency Model Per Data Type

| Data | Reasonable model |
|---|---|
| A user own recent changes | Strong (synchronous invalidation on write) |
| Another user public profile | Eventual, a short staleness window is fine |
| A view or like count | Eventual, even write-behind is often acceptable |
| An account balance or inventory count | Strong, staleness risks real business harm |

- Ask how visible staleness would actually be to a real user, an invisible one-second lag on a rarely-viewed field matters far less than a visible, jarring one on a frequently-checked one.
- Ask what the actual cost of being wrong is, a stale like count is embarrassing at worst, a stale account balance can mean real financial harm.
- Ask how often this specific data actually changes, data that changes rarely tolerates a stronger consistency model cheaply, simply because there is little to keep synchronized most of the time.

---

### 9.1 Weighing the actual cost of each option

![Strong consistency has a real, ongoing coordination cost; eventual consistency has a real, if usually smaller, risk of a stale read causing harm](../images/cache-consistency/1785282066056-91065575.png)

It helps to make this trade-off concrete rather than abstract. Strong consistency costs something on every single operation, extra coordination, extra latency, sometimes extra infrastructure. A stale read under eventual consistency costs something only when it actually happens to matter, most of the time, a slightly old cached value causes no harm at all. Choosing between them is really a bet about how often, and how expensively, that second cost actually shows up for a specific piece of data.

A useful habit is writing this reasoning down explicitly for each major piece of cached data during design review, a short note like account balance: strong, synchronous invalidation required, becomes a durable decision the team can point back to later, rather than an unstated assumption that quietly erodes as the system evolves and new engineers join.

---

## 10. Common Mistakes

- Applying one blanket consistency model to an entire system, rather than choosing deliberately per data type based on what staleness actually costs.
- Writing to the cache and database as two separate, uncoordinated operations in application code, recreating the dual-write problem repeatedly across different code paths.
- Forgetting the read-your-own-writes expectation specifically, which is often the single most user-visible consistency failure in an otherwise reasonable design.
- Assuming a cache replica is always in sync with its primary, and being surprised when two reads a moment apart disagree.

A related mistake worth calling out specifically: assuming that because a system uses a message queue somewhere, it has automatically solved the dual-write problem. The dual-write problem can just as easily reappear between a database and a queue, or a queue and a cache, it is a general shape of problem, not one specific to any single pair of systems.

It is also a mistake to treat consistency purely as a backend concern, the frontend can compound a backend staleness window into something far more visible, for instance by aggressively caching an API response client-side on top of an already-eventually-consistent backend cache, stacking two separate staleness windows without anyone having deliberately decided the combined delay was acceptable.

Finally, it is a mistake to only think about consistency at design time and never verify it in practice, a targeted test that writes a value and immediately checks every layer, cache, replica, region, actually returns the fresh result is worth having for any data where the strong consistency guarantee genuinely matters.

---

## 11. HLD Interview: How to Talk About This

Strong answers here connect consistency directly back to the CAP theorem rather than treating caching as a special case exempt from it, a cache is just one more replica of data, subject to the exact same trade-offs as any other. Being able to name read-your-own-writes as a specific, commonly-cared-about guarantee, and explaining how CDC avoids the dual-write problem, shows real depth beyond a textbook definition of strong versus eventual consistency.

> A cache is never truly a separate concern from consistency, it is simply one more place the question "how stale can this be" has to be answered on purpose.

It is also worth being ready to walk through a specific example end to end if asked, describing exactly how a user updating their own display name should behave, what gets invalidated, in what order, and what that user would see if they refreshed the page one second later, tends to demonstrate real understanding far better than reciting definitions of strong and eventual consistency in the abstract.

This topic also tends to invite a natural closing question worth anticipating, how would you actually test that a consistency guarantee holds under real concurrent load, rather than just in a single-threaded example, since consistency bugs are notorious for only surfacing under genuine concurrency that a simple manual test never exercises.

---

## Key Takeaways

- Cache consistency is the policy question of how closely a cached value tracks its source of truth, and how quickly it catches up after a change.
- Most caching defaults to eventual consistency deliberately, since strong consistency reintroduces the coordination cost caching exists to avoid.
- Read-your-own-writes is a specific consistency guarantee worth handling explicitly, since users notice their own stale data far more than they notice anyone else.
- Write-behind caching speeds up writes at the real risk of losing a recent write if the cache crashes before flushing to the database.
- The dual-write problem, updating the database and cache as two separate operations, is best avoided entirely using Change Data Capture rather than careful application-level discipline.
- The right consistency model differs by data type, an account balance and a view counter do not deserve the same treatment.

Every technique covered elsewhere in this section, invalidation, warming, distributed architecture, ultimately exists in service of some specific consistency guarantee. This topic is, in that sense, the thread that ties the rest of the caching section together into one coherent set of trade-offs rather than a list of unrelated techniques.

Read this topic alongside Cache Invalidation and Cache Stampede as a set, together they cover the full lifecycle of a cached value: how consistent it needs to be, how it gets removed or refreshed when it no longer is, and what happens when many requests discover that removal at the same unfortunate moment.
