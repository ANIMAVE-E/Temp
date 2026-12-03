# Design Likes Counting System

*High Level Design Interview Practice › Counting & Ranking Systems*

Difficulty: **Medium** · Asked: **High** · Companies: Meta, Twitter, YouTube · Full Access

Source: https://algorithmxlr8.io/hld-problems/design-likes-counting-system

## 1. Problem Statement

Design the counting system behind the like button, the small feature sitting underneath a photo, post, or video that has to survive one very specific, very brutal kind of load: a single post going viral and receiving tens of thousands of likes per second, every single one of them pointed at the exact same counter. This is a narrower, deeper problem than designing the whole of Instagram, it deliberately zooms in on one hard sub-problem, the same way a real system design interview often asks you to go deep on one specific mechanism rather than sketch an entire product. The two things that make this genuinely hard are that a single database row being incremented that fast will become a serialization bottleneck no matter how good the database is, and that the same user tapping like twice, whether by accident or through a flaky retry, must never count as two likes.The one idea that resolves most of the hard parts of this design is splitting a single logical counter into many independent shards that can be incremented in parallel, and treating the displayed count as a fast, slightly approximate number that converges to the true total rather than something that has to be exact on every single read.

---

## 2. Functional Requirements

A user should be able to like a post, and doing so a second time should have no additional effect, the count only ever reflects one like per user per post. A user should be able to unlike a post they previously liked, removing their contribution to the count. Anyone viewing a post should see its current like count, and the requesting user's own client should know whether they personally have already liked it, so the UI can show the button in the right state.

---

## 3. Non-Functional Requirements

Five qualities matter most, and the tension between the first two is really the whole problem.

![High write throughput on a single hot item, fast reads, strict idempotency, availability over exactness, and eventual exactness](../images/design-likes-counting-system/1785209234319-742007376.png)

Write throughput on one hot item is the defining constraint: an ordinary post might get a handful of likes an hour, a viral one can get tens of thousands a second, and the design has to handle both without treating the hot case as an outage. Reads need to stay fast regardless, nobody should wait on a database aggregation just to see a number on a screen. Idempotency is non-negotiable, since a double-counted like is a correctness bug a user could plausibly notice. And this system deliberately favors availability and a fast approximate answer over insisting on a perfectly exact count on every single read, as long as that approximate count keeps converging back to the truth.

---

## 4. Clarifying Questions

- Does the displayed count need to be exactly correct at all times, or is an approximate, eventually-accurate number acceptable, the way "10.2K" style rounding already implies?
- Is the like count ever used for anything beyond display, such as ranking or payouts, where exactness would matter more?
- Should unlike be supported at all, or is this a one-way, permanent action in this product?
- How quickly does a user need to see their own like reflected back to them, versus how quickly the aggregate count needs to update for everyone else?
- Is there a need to detect and filter bot-driven like manipulation, and if so, does that filtering happen before or after the count is incremented?

---

## 5. Assumptions & Constraints

The displayed like count is treated as approximate and eventually consistent, refreshed on the order of every one to two seconds, while whether a specific user has liked a specific post is treated as strongly consistent, since that is exactly what idempotency depends on. Every individual like and unlike is still recorded durably as an underlying fact, even though the fast aggregate count is optimized separately from that underlying record. Bot and spam filtering happens ahead of the counting pipeline entirely, this design assumes a request that reaches the Like API has already been judged legitimate.

---

## 6. Capacity Estimation

Across the whole platform, total daily likes could easily run into the several billions. But the number that actually threatens this design is not that average, it is the single hottest post: a genuinely viral post can plausibly receive fifty thousand likes in a single second at its peak. No ordinary database row survives fifty thousand writes a second without serious contention. Split across a hundred shards, though, that becomes five hundred writes per second per shard, comfortably within what a single row can absorb, which is exactly the arithmetic that makes sharded counters the right answer here rather than an unnecessary complication.

![Several billion total daily likes, a single viral post peaking at fifty thousand likes per second, and that same load spread across a hundred shards landing at roughly five hundred writes per second per shard](../images/design-likes-counting-system/1785209244729-61276101.png)

---

## 7. High-Level Architecture

A like request first passes through an idempotency check, confirming this specific user has not already liked this specific post, before touching the counter at all. Once past that check, the increment is routed to one shard of that post's counter, chosen so that load spreads evenly rather than concentrating. Each shard lives in a fast, in-memory store and is flushed to a durable counter store asynchronously, on a short interval rather than on every single write. Reads never sum shards live on every request, they hit a cached aggregate that is itself refreshed on that same short interval, and a background reconciliation job periodically checks that cached aggregate against the true underlying set of likes to correct any drift that crept in.

![A like request is idempotency-checked, then routed to one of several counter shards, which flush asynchronously to durable storage; reads are served from a periodically refreshed cached aggregate, with a reconciliation job correcting drift over time](../images/design-likes-counting-system/1785396014227-603341816.png)

### 7.1 Sharded Counters

This is the load-bearing technique in the entire design. Instead of one row taking every single increment for a post, that post's count is represented as several independent shards, each of which can be incremented completely independently of the others, with no shared lock between them at all. Reading the true total just means summing every shard, which is cheap and can itself be cached rather than recomputed on every page view.

![One logical counter is represented as several independent shards that can each be incremented in parallel; the true total is the sum across every shard](../images/design-likes-counting-system/1785209265642-166517771.png)

### 7.2 Idempotency Before Anything Else

The idempotency check has to happen before a shard is ever touched, not after, since incrementing first and checking afterward would leave a window where a retried or duplicated request could double-count before anyone noticed.

![A like request checks for an existing idempotency record first; only a genuinely first-time like proceeds to record itself and increment a shard](../images/design-likes-counting-system/1785396014484-516306405.png)

---

## 8. Core Components

| Component | Responsibility | Why it exists | Scaling consideration |
|---|---|---|---|
| Like API | Accepts like and unlike requests, orchestrates the idempotency check and shard increment | A stateless front door for the whole write path | Scales horizontally with request volume, which is far lower than shard-level write volume |
| Idempotency Store | Tracks which user has liked which post | This is the source of truth preventing double counting | Partitioned by post id, alongside the counter shards it protects |
| Counter Shards | Hold the actual in-memory increment for one slice of a post's count | Splitting one hot counter into many is what makes viral-scale writes survivable | Shard count per post grows dynamically as that post's write rate rises |
| Durable Counter Store | The persisted, authoritative aggregate count per post | In-memory shard values need a durable home to survive a crash | Scales with total post count, not with any single post's write rate |
| Reconciliation Job | Periodically compares the cached aggregate against the true underlying likes and corrects drift | An approximate, fast-path count needs a slower, exact-path check keeping it honest | Runs continuously, prioritized toward the hottest, highest-drift-risk posts |

---

## 9. API Design

| Endpoint | Method | Purpose |
|---|---|---|
| /posts/:postId/like | POST | Like a post, idempotent per user per post |
| /posts/:postId/like | DELETE | Unlike a post the user previously liked |
| /posts/:postId/likes/count | GET | Fetch the current, approximate, cached like count |
| /posts/:postId/likes/me | GET | Fetch whether the requesting user has liked this post |

The like and unlike endpoints are both explicitly idempotent, a repeated identical request changes nothing beyond the first time it takes effect, which is exactly what lets a client safely retry a like request after a network timeout without any risk of double counting.

---

## 10. Database Design

![Post, LikeRecord, and CounterShard, with Post carrying a cached approximate count for fast reads separate from the authoritative underlying like records](../images/design-likes-counting-system/1785209327912-311895076.png)

LikeRecord is the true, authoritative fact of who liked what, and it is what the reconciliation job ultimately checks against. CounterShard exists purely as a fast-path optimization on top of that fact, one row per shard per post, so a read never has to scan every LikeRecord for a popular post just to answer "how many."

---

## 11. Data Modeling Decisions

This design deliberately keeps two representations of the same underlying fact: the individual LikeRecord rows, which are the source of truth and what idempotency and unlike both operate against, and the CounterShard aggregate, which is a derived, redundant value that exists purely because summing potentially millions of LikeRecord rows on every single read would be far too slow. Keeping these separate, rather than trying to make one representation serve both jobs well, is exactly what lets the read path stay fast and the write path stay correct at the same time.

---

## 12. High-Level Data Flow

### 12.1 Like Submission Flow

![A like request checks the idempotency store first, records a first-time like, then increments one counter shard, all before acknowledging the user](../images/design-likes-counting-system/1785209376242-521359862.png)

### 12.2 Reconciliation Flow

![A background job periodically compares the exact underlying like records against the currently stored aggregate and corrects it if the two have drifted apart](../images/design-likes-counting-system/1785209405135-51403897.png)

---

## 13. Detailed Workflows

The happy path for an ordinary post is unremarkable: a like arrives, passes the idempotency check, increments a shard, done. The workflow worth walking through is what happens as a post crosses from ordinary into viral. Its write rate climbs past what its current small shard count can comfortably absorb, the scaling trigger in section 17 kicks in and grows its shard count, and new increments spread across the larger set of shards. Meanwhile the displayed count keeps refreshing on its normal interval throughout, briefly showing a number that is a few seconds behind reality during the busiest moments, then catching back up, which is precisely the trade-off this design accepts on purpose rather than trying to eliminate.

---

## 14. Caching Strategy

![A read for a like count is served from a recently cached aggregate whenever one exists, and only recomputed by summing every shard when the cache has expired](../images/design-likes-counting-system/1785396014488-781421918.png)

This cache is refreshed on a short, fixed interval per post rather than invalidated eagerly on every single write, since eagerly recomputing on every increment would defeat the entire purpose of sharding the write path in the first place.

---

## 15. Message Queues & Async Processing

![Each counter shard flushes its accumulated delta to durable storage asynchronously through a write-behind queue, and a reconciliation job runs continuously on a schedule, correcting any drift it finds](../images/design-likes-counting-system/1785209477262-597350337.png)

Neither the flush nor the reconciliation pass ever blocks a user-facing like request, which is exactly why they are async: the thing a user is waiting on is the idempotency check and shard increment, both of which are fast, in-memory operations, not a durable write to a database.

---

## 16. Load Balancing Strategy

![An increment for a post is routed to one of that post's shards by hashing the acting user's id, spreading load evenly rather than concentrating on any single shard](../images/design-likes-counting-system/1785209493670-696193141.png)

Hashing by user id rather than, say, always picking a random shard, has a nice property: it is deterministic and requires no coordination between concurrent requests to spread evenly, since different users naturally hash to different shards.

---

## 17. Scaling Strategy

![An ordinary post stays on its default small shard count; a post whose write rate is approaching what its current shards can absorb has its shard count increased dynamically](../images/design-likes-counting-system/1785209516684-390833620.png)

Every post starts with a small, fixed number of shards, since most posts never need more, and paying the coordination cost of many shards for a post that gets ten likes total would be wasted overhead. Only once a post's write rate demonstrates it is going viral does its shard count grow, matching capacity to the specific post's actual load rather than provisioning every post for worst-case traffic.

---

## 18. Database Scaling

![An ordinary post is served by a small, fixed shard set; a viral post's shard count grows dynamically alongside its write rate](../images/design-likes-counting-system/1785209564498-528330090.png)

The underlying LikeRecord table is partitioned by post id as well, which keeps a single popular post's records from overloading one partition's worth of storage, and matches the same partitioning the counter shards themselves already use.

---

## 19. Consistency & Availability

![The displayed like count is approximate and eventually consistent; whether a specific user has liked a specific post is strongly consistent, since idempotency depends on it](../images/design-likes-counting-system/1785209651489-683437975.png)

This is a deliberately split consistency model within one feature. A count that is briefly a little stale is invisible to a user scrolling past a post. A user being allowed to like the same post twice, or being told they have not liked something they clearly remember liking, is a visible, confusing bug, which is exactly why those two pieces of data get different consistency guarantees rather than one blanket policy applied to both.

---

## 20. Reliability & Fault Tolerance

![If a shard's server crashes before flushing, its value is rebuilt exactly by replaying the durable log of individual like events recorded since the last successful flush](../images/design-likes-counting-system/1785396014487-94894891.png)

Because every individual like is durably recorded as a LikeRecord the moment it passes the idempotency check, an in-memory shard value is never the only place that increment exists, it is always reconstructable by replaying the underlying facts, which is what makes an in-memory shard crash a recoverable event rather than a data-loss one.

---

## 21. Security Considerations

![A like or unlike request within a user's normal rate is accepted; a pattern that looks like bot-driven manipulation is rejected before it ever reaches a counter shard](../images/design-likes-counting-system/1785396014221-291786298.png)

Like counts are a real target for manipulation, whether to inflate a post's apparent popularity or harass someone by mass-unliking, so rate limiting per user, and anomaly detection on unusual like velocity from a single account or a coordinated group of accounts, sits ahead of the counting pipeline as a first line of defense.

---

## 22. Monitoring & Observability

The most telling metric here is shard skew, how evenly load is actually spreading across a post's shards, since a skewed distribution defeats the whole purpose of sharding in the first place. Alongside it: flush lag from in-memory shards to durable storage, and the measured drift between the cached approximate count and the reconciliation job's exact recount, since a growing drift is the earliest sign the caching interval needs tightening for a particular post.

---

## 23. Bottlenecks & Single Points of Failure

![A shard count that does not grow fast enough for a sudden viral spike, the idempotency store itself under a flood of simultaneous first-time likes, and reconciliation falling behind specifically on the single hottest post](../images/design-likes-counting-system/1785209709631-547648694.png)

The idempotency store deserves particular attention here, since a genuinely viral moment means a huge burst of first-time likes all needing that same existence check at once, and if that store is not itself horizontally scalable and partitioned the same way the counter shards are, it quietly becomes the new bottleneck even after the counter itself has been solved.

---

## 24. Trade-Offs

The central trade-off in this whole design is exact, always-correct counting versus a fast, approximate count that converges to correct.

| Approach | Read latency | Write scalability | Where it breaks down |
|---|---|---|---|
| Single counter row, read and written directly | Very fast | Collapses under viral load, a single row cannot absorb tens of thousands of writes per second | Any genuinely popular post |
| Sharded counters, cached aggregate reads | Fast, served from a periodically refreshed cache | Scales by adding shards per post as needed | Requires accepting a few seconds of staleness on the displayed count |
| Exact count computed live from underlying records on every read | Slow, especially for a popular post with millions of likes | Write side is fine, read side degrades badly | Any post with a large accumulated like count, not just a viral spike |

> Sharded counters with a periodically refreshed cache is the only option on this list whose weaknesses are survivable rather than catastrophic, which is exactly why it is the right default despite giving up strict, always-exact reads.

---

## 25. Cost Optimization

Giving every post a large, fixed shard count regardless of its actual popularity would waste real resources, since the overwhelming majority of posts never come close to needing it, which is exactly why shard count grows dynamically per post rather than being provisioned uniformly at whatever the worst-case viral scenario requires. Refreshing the cached aggregate on a fixed short interval, rather than recomputing it on every single like, keeps read-side compute cost proportional to viewer traffic instead of write traffic, which matters since a popular post is usually read far more often than it is liked.

---

## 26. Edge Cases

- A user rapidly toggles like, unlike, like again within a second or two, which should settle into exactly one consistent final state rather than causing the count to jitter or drift.
- A shard's value must never be allowed to go negative from an unlike outracing its corresponding like on the same shard, which the increment and decrement logic guards against explicitly.
- A post's shard count is increased while writes are actively in flight, requiring existing shard values to be preserved rather than reset during the rebalance.
- The reconciliation job itself must never overwrite a cached count with a stale exact recount that started before a burst of very recent likes it has not yet accounted for.

---

## 27. Production Considerations

Rolling out a change to the shard-count scaling logic needs careful canarying against a genuinely popular, currently-trending post before a full rollout, since that is exactly the traffic pattern most likely to expose a subtle bug, and a bug there is far more visible in production than in any synthetic load test. The reconciliation job's own load needs monitoring in its own right, since a reconciliation pass that is too aggressive can itself become a meaningful load source against the underlying like records table.

---

## 28. Future Improvements

Predictive pre-sharding, growing a post's shard count ahead of an anticipated spike rather than reactively after write rate already climbed, could smooth out the very beginning of a viral moment, the window where reactive scaling is still catching up. Exposing exact, non-approximate counts for internal analytics and creator-facing dashboards, separate from the fast approximate count shown to ordinary viewers, would serve the cases where precision genuinely matters more than speed.

---

## 29. Follow-Up Questions

- How would you decide the right shard count for a post automatically, rather than reacting after contention has already started?
- How would you detect coordinated, bot-driven like manipulation without simply rate limiting every individual user more aggressively?
- How would this design change if likes needed to support undo across multiple devices with occasionally conflicting offline state?

---

## 30. Final Architecture Diagram

![The complete system: idempotency-checked likes route to dynamically sized counter shards that flush durably, reads hit a periodically refreshed cached aggregate, and a continuous reconciliation job keeps that cache honest, all watched by monitoring](../images/design-likes-counting-system/1785396014225-393738972.png)

---

## Complete Code Implementation

A real, self-contained, directly runnable implementation of the sharded counter and the idempotent like handler sitting in front of it, exactly as you would actually copy, compile and run it, demonstrating a duplicate like being correctly ignored and an unlike correctly reversing a count.

**java**

```java
import java.util.*;
import java.util.concurrent.*;
import java.util.concurrent.atomic.AtomicLong;

public class Main {
    public static void main(String[] args) {
        LikeService likeService = new LikeService(); // the whole like counting system

        likeService.like("post-1", "alice");                                      // alice's first, genuine like
        System.out.println("After Alice likes: " + likeService.approximateCount("post-1"));

        likeService.like("post-1", "alice");                                      // alice retries or double taps
        System.out.println("After Alice likes again (duplicate): " + likeService.approximateCount("post-1"));

        likeService.like("post-1", "bob");                                        // bob's first, genuine like
        System.out.println("After Bob likes: " + likeService.approximateCount("post-1"));

        likeService.unlike("post-1", "bob");                                      // bob changes his mind
        System.out.println("After Bob unlikes: " + likeService.approximateCount("post-1"));

        likeService.unlike("post-1", "carol");                                    // carol never liked this post
        System.out.println("After Carol's no-op unlike: " + likeService.approximateCount("post-1"));

        System.out.println("Final count is exactly one, from Alice's single genuine like: " + (likeService.approximateCount("post-1") == 1));
    }
}

// One post's counter, represented as several independent shards that
// can each be incremented without contending with each other.
class ShardedCounter {
    private final AtomicLong[] shards; // independent, lock free counters

    public ShardedCounter(int shardCount) {
        shards = new AtomicLong[shardCount];                          // allocate the shard array
        for (int i = 0; i < shardCount; i++) shards[i] = new AtomicLong(0); // every shard starts at zero
    }

    // Routes an increment to one shard, chosen by hashing the acting user's id
    // so load spreads evenly rather than concentrating on one shard.
    public void increment(String userId) {
        int index = Math.floorMod(userId.hashCode(), shards.length); // which shard this user's action lands on
        shards[index].incrementAndGet();                                // bump that shard only
    }

    public void decrement(String userId) {
        int index = Math.floorMod(userId.hashCode(), shards.length); // same routing as increment
        shards[index].decrementAndGet();                                // reduce that shard only
    }

    // Sums every shard to produce the true current total. Cheap, but still
    // not free, which is exactly why callers cache this rather than call it
    // on every single read.
    public long readTotal() {
        long total = 0;                                    // running sum across every shard
        for (AtomicLong shard : shards) total += shard.get(); // add each shard's current value
        return total;                                          // the true total right now
    }
}

// Guarantees a like or unlike from the same user on the same post only
// ever takes effect once, regardless of retries or duplicate requests.
class LikeService {
    private final Map<String, Set<String>> likedByUserForPost = new ConcurrentHashMap<>(); // postId -> set of userIds who have liked it
    private final Map<String, ShardedCounter> counterByPost = new ConcurrentHashMap<>();      // postId -> its sharded counter

    public void like(String postId, String userId) {
        Set<String> likedUsers = likedByUserForPost.computeIfAbsent(postId, id -> ConcurrentHashMap.newKeySet()); // this post's like set
        boolean firstTime = likedUsers.add(userId); // returns false if userId was already present
        if (!firstTime) {
            return; // already liked, this call has no additional effect
        }
        ShardedCounter counter = counterByPost.computeIfAbsent(postId, id -> new ShardedCounter(defaultShardCountFor(postId))); // this post's counter
        counter.increment(userId); // count this genuinely new like
    }

    public void unlike(String postId, String userId) {
        Set<String> likedUsers = likedByUserForPost.get(postId); // this post's like set, if it exists
        if (likedUsers == null || !likedUsers.remove(userId)) {
            return; // was never liked, nothing to undo
        }
        ShardedCounter counter = counterByPost.get(postId); // this post's counter
        if (counter != null) counter.decrement(userId);        // reverse the earlier increment
    }

    public long approximateCount(String postId) {
        ShardedCounter counter = counterByPost.get(postId);          // this post's counter, if it exists
        return counter == null ? 0 : counter.readTotal();               // zero if nobody has liked it yet
    }

    private int defaultShardCountFor(String postId) {
        return 8; // small default, grown dynamically as a post's write rate rises
    }
}
```

**cpp**

```cpp
#include <atomic>
#include <functional>
#include <iostream>
#include <map>
#include <mutex>
#include <set>
#include <string>
#include <vector>

// One post's counter, represented as several independent shards that
// can each be incremented without contending with each other.
class ShardedCounter {
public:
    explicit ShardedCounter(int shardCount) : shards_(shardCount) {
        for (auto& s : shards_) s = 0;
    }

    // Routes an increment to one shard, chosen by hashing the acting user's id
    // so load spreads evenly rather than concentrating on one shard.
    void increment(const std::string& userId) {
        size_t index = std::hash<std::string>{}(userId) % shards_.size();   // which shard this user's action lands on
        shards_[index]++;                                                     // bump that shard only
    }
    void decrement(const std::string& userId) {
        size_t index = std::hash<std::string>{}(userId) % shards_.size();   // same routing as increment
        shards_[index]--;                                                     // reduce that shard only
    }

    // Sums every shard to produce the true current total. Cheap, but still
    // not free, which is exactly why callers cache this rather than call it
    // on every single read.
    long readTotal() {
        long total = 0;                                    // running sum across every shard
        for (auto& s : shards_) total += s.load();             // add each shard's current value
        return total;                                          // the true total right now
    }

private:
    std::vector<std::atomic<long>> shards_;   // independent, lock free counters
};

// Guarantees a like or unlike from the same user on the same post only
// ever takes effect once, regardless of retries or duplicate requests.
class LikeService {
public:
    void like(const std::string& postId, const std::string& userId) {
        std::lock_guard<std::mutex> lock(mutex_);
        auto& likedUsers = likedByUserForPost_[postId];             // this post's like set
        bool firstTime = likedUsers.find(userId) == likedUsers.end();   // false if userId was already present
        likedUsers.insert(userId);
        if (!firstTime) return;                                          // already liked, this call has no additional effect
        if (counterByPost_.find(postId) == counterByPost_.end()) {
            counterByPost_.emplace(postId, defaultShardCountFor(postId));   // this post's counter
        }
        counterByPost_.at(postId).increment(userId);                        // count this genuinely new like
    }

    void unlike(const std::string& postId, const std::string& userId) {
        std::lock_guard<std::mutex> lock(mutex_);
        auto it = likedByUserForPost_.find(postId);                     // this post's like set, if it exists
        if (it == likedByUserForPost_.end() || it->second.erase(userId) == 0) {
            return;                                                          // was never liked, nothing to undo
        }
        auto cit = counterByPost_.find(postId);                         // this post's counter
        if (cit != counterByPost_.end()) cit->second.decrement(userId);     // reverse the earlier increment
    }

    long approximateCount(const std::string& postId) {
        std::lock_guard<std::mutex> lock(mutex_);
        auto it = counterByPost_.find(postId);                          // this post's counter, if it exists
        return it == counterByPost_.end() ? 0 : it->second.readTotal();     // zero if nobody has liked it yet
    }

private:
    int defaultShardCountFor(const std::string&) { return 8; }   // small default, grown dynamically as a post's write rate rises

    std::map<std::string, std::set<std::string>> likedByUserForPost_;   // postId -> set of userIds who have liked it
    std::map<std::string, ShardedCounter> counterByPost_;                  // postId -> its sharded counter
    std::mutex mutex_;
};

int main() {
    std::cout << std::boolalpha;
    LikeService likeService;   // the whole like counting system

    likeService.like("post-1", "alice");   // alice's first, genuine like
    std::cout << "After Alice likes: " << likeService.approximateCount("post-1") << "\n";

    likeService.like("post-1", "alice");   // alice retries or double taps
    std::cout << "After Alice likes again (duplicate): " << likeService.approximateCount("post-1") << "\n";

    likeService.like("post-1", "bob");   // bob's first, genuine like
    std::cout << "After Bob likes: " << likeService.approximateCount("post-1") << "\n";

    likeService.unlike("post-1", "bob");   // bob changes his mind
    std::cout << "After Bob unlikes: " << likeService.approximateCount("post-1") << "\n";

    likeService.unlike("post-1", "carol");   // carol never liked this post
    std::cout << "After Carol's no-op unlike: " << likeService.approximateCount("post-1") << "\n";

    std::cout << "Final count is exactly one, from Alice's single genuine like: "
              << (likeService.approximateCount("post-1") == 1) << "\n";
    return 0;
}

```

**python**

```python
import threading
from typing import Dict, Set


# One post's counter, represented as several independent shards that
# can each be incremented without contending with each other.
class ShardedCounter:
    def __init__(self, shard_count: int):
        self._shards = [0] * shard_count           # independent counters
        self._locks = [threading.Lock() for _ in range(shard_count)]

    # Routes an increment to one shard, chosen by hashing the acting user's id
    # so load spreads evenly rather than concentrating on one shard.
    def increment(self, user_id: str) -> None:
        index = hash(user_id) % len(self._shards)      # which shard this user's action lands on
        with self._locks[index]:
            self._shards[index] += 1                       # bump that shard only

    def decrement(self, user_id: str) -> None:
        index = hash(user_id) % len(self._shards)      # same routing as increment
        with self._locks[index]:
            self._shards[index] -= 1                       # reduce that shard only

    # Sums every shard to produce the true current total. Cheap, but still
    # not free, which is exactly why callers cache this rather than call it
    # on every single read.
    def read_total(self) -> int:
        return sum(self._shards)                       # the true total right now


# Guarantees a like or unlike from the same user on the same post only
# ever takes effect once, regardless of retries or duplicate requests.
class LikeService:
    def __init__(self):
        self._liked_by_user_for_post: Dict[str, Set[str]] = {}   # postId -> set of userIds who have liked it
        self._counter_by_post: Dict[str, ShardedCounter] = {}       # postId -> its sharded counter
        self._lock = threading.Lock()

    def like(self, post_id: str, user_id: str) -> None:
        with self._lock:
            liked_users = self._liked_by_user_for_post.setdefault(post_id, set())   # this post's like set
            first_time = user_id not in liked_users   # false if userId was already present
            liked_users.add(user_id)
            if not first_time:
                return   # already liked, this call has no additional effect
            if post_id not in self._counter_by_post:
                self._counter_by_post[post_id] = ShardedCounter(self._default_shard_count_for(post_id))   # this post's counter
        self._counter_by_post[post_id].increment(user_id)   # count this genuinely new like

    def unlike(self, post_id: str, user_id: str) -> None:
        with self._lock:
            liked_users = self._liked_by_user_for_post.get(post_id)   # this post's like set, if it exists
            if liked_users is None or user_id not in liked_users:
                return   # was never liked, nothing to undo
            liked_users.discard(user_id)
            counter = self._counter_by_post.get(post_id)   # this post's counter
        if counter is not None:
            counter.decrement(user_id)   # reverse the earlier increment

    def approximate_count(self, post_id: str) -> int:
        with self._lock:
            counter = self._counter_by_post.get(post_id)   # this post's counter, if it exists
        return 0 if counter is None else counter.read_total()   # zero if nobody has liked it yet

    def _default_shard_count_for(self, post_id: str) -> int:
        return 8   # small default, grown dynamically as a post's write rate rises


if __name__ == "__main__":
    like_service = LikeService()   # the whole like counting system

    like_service.like("post-1", "alice")   # alice's first, genuine like
    print(f"After Alice likes: {like_service.approximate_count('post-1')}")

    like_service.like("post-1", "alice")   # alice retries or double taps
    print(f"After Alice likes again (duplicate): {like_service.approximate_count('post-1')}")

    like_service.like("post-1", "bob")   # bob's first, genuine like
    print(f"After Bob likes: {like_service.approximate_count('post-1')}")

    like_service.unlike("post-1", "bob")   # bob changes his mind
    print(f"After Bob unlikes: {like_service.approximate_count('post-1')}")

    like_service.unlike("post-1", "carol")   # carol never liked this post
    print(f"After Carol's no-op unlike: {like_service.approximate_count('post-1')}")

    is_one = like_service.approximate_count("post-1") == 1
    print(f"Final count is exactly one, from Alice's single genuine like: {str(is_one).lower()}")

```

```java
import java.util.*;
import java.util.concurrent.*;
import java.util.concurrent.atomic.AtomicLong;

// One post's counter, represented as several independent shards that
// can each be incremented without contending with each other.
class ShardedCounter {
    private final AtomicLong[] shards; // independent, lock free counters

    public ShardedCounter(int shardCount) {
        shards = new AtomicLong[shardCount];                          // allocate the shard array
        for (int i = 0; i < shardCount; i++) shards[i] = new AtomicLong(0); // every shard starts at zero
    }

    // Routes an increment to one shard, chosen by hashing the acting user's id
    // so load spreads evenly rather than concentrating on one shard.
    public void increment(String userId) {
        int index = Math.floorMod(userId.hashCode(), shards.length); // which shard this user's action lands on
        shards[index].incrementAndGet();                                // bump that shard only
    }

    public void decrement(String userId) {
        int index = Math.floorMod(userId.hashCode(), shards.length); // same routing as increment
        shards[index].decrementAndGet();                                // reduce that shard only
    }

    // Sums every shard to produce the true current total. Cheap, but still
    // not free, which is exactly why callers cache this rather than call it
    // on every single read.
    public long readTotal() {
        long total = 0;                                    // running sum across every shard
        for (AtomicLong shard : shards) total += shard.get(); // add each shard's current value
        return total;                                          // the true total right now
    }
}

// Guarantees a like or unlike from the same user on the same post only
// ever takes effect once, regardless of retries or duplicate requests.
class LikeService {
    private final Map<String, Set<String>> likedByUserForPost = new ConcurrentHashMap<>(); // postId -> set of userIds who have liked it
    private final Map<String, ShardedCounter> counterByPost = new ConcurrentHashMap<>();      // postId -> its sharded counter

    public void like(String postId, String userId) {
        Set<String> likedUsers = likedByUserForPost.computeIfAbsent(postId, id -> ConcurrentHashMap.newKeySet()); // this post's like set
        boolean firstTime = likedUsers.add(userId); // returns false if userId was already present
        if (!firstTime) {
            return; // already liked, this call has no additional effect
        }
        ShardedCounter counter = counterByPost.computeIfAbsent(postId, id -> new ShardedCounter(defaultShardCountFor(postId))); // this post's counter
        counter.increment(userId); // count this genuinely new like
    }

    public void unlike(String postId, String userId) {
        Set<String> likedUsers = likedByUserForPost.get(postId); // this post's like set, if it exists
        if (likedUsers == null || !likedUsers.remove(userId)) {
            return; // was never liked, nothing to undo
        }
        ShardedCounter counter = counterByPost.get(postId); // this post's counter
        if (counter != null) counter.decrement(userId);        // reverse the earlier increment
    }

    public long approximateCount(String postId) {
        ShardedCounter counter = counterByPost.get(postId);          // this post's counter, if it exists
        return counter == null ? 0 : counter.readTotal();               // zero if nobody has liked it yet
    }

    private int defaultShardCountFor(String postId) {
        return 8; // small default, grown dynamically as a post's write rate rises
    }
}

public class Main {
    public static void main(String[] args) {
        LikeService likeService = new LikeService(); // the whole like counting system

        likeService.like("post-1", "alice");                                      // alice's first, genuine like
        System.out.println("After Alice likes: " + likeService.approximateCount("post-1"));

        likeService.like("post-1", "alice");                                      // alice retries or double taps
        System.out.println("After Alice likes again (duplicate): " + likeService.approximateCount("post-1"));

        likeService.like("post-1", "bob");                                        // bob's first, genuine like
        System.out.println("After Bob likes: " + likeService.approximateCount("post-1"));

        likeService.unlike("post-1", "bob");                                      // bob changes his mind
        System.out.println("After Bob unlikes: " + likeService.approximateCount("post-1"));

        likeService.unlike("post-1", "carol");                                    // carol never liked this post
        System.out.println("After Carol's no-op unlike: " + likeService.approximateCount("post-1"));

        System.out.println("Final count is exactly one, from Alice's single genuine like: " + (likeService.approximateCount("post-1") == 1));
    }
}
```

---

## Deliverables Recap

- Architecture: idempotency-checked likes routed to dynamically-sized sharded counters, flushed asynchronously to durable storage, read through a periodically refreshed cache.
- Capacity: several billion daily likes platform-wide, a single viral post peaking at fifty thousand likes per second, spread across a hundred shards down to a manageable five hundred writes per second each.
- The core technique: counter sharding, worked through with a concrete before-and-after write-throughput comparison.
- Database: individual like records as the source of truth, a separate derived aggregate for fast reads, kept honest by a continuous reconciliation job.
- Consistency: a deliberately split model, approximate for the displayed count, strongly consistent for per-user like state, since only the second one is what idempotency actually depends on.
- Trade-offs: exact-but-slow versus approximate-but-fast counting, worked through with a direct three-way comparison table.
- Production considerations: canarying scaling changes against a real trending post, and monitoring the reconciliation job's own load as a resource in its own right.
