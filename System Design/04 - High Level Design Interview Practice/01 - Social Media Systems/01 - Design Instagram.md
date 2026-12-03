# Design Instagram

*High Level Design Interview Practice › Social Media Systems*

Difficulty: **Hard** · Asked: **High** · Companies: Meta, Snap, Twitter

Source: https://algorithmxlr8.io/hld-problems/design-instagram

## 1. Problem Statement

Open Instagram and the first thing you see is a feed: a scrolling column of photos and videos from people you follow, sorted so the most relevant, most recent content sits at the top. That single screen is deceptively hard to build well at scale, because it sits at the intersection of two very different engineering problems bolted together. The first is a **media pipeline** problem: accepting a photo or video upload, storing it durably, generating the thumbnails and compressed renditions a mobile app actually needs, and serving all of that back through a CDN fast enough that scrolling feels instant. The second is a **fan-out** problem: the moment you post, that content somehow has to reach every one of your followers' feeds, and if you happen to have fifty million followers, "somehow" needs a genuinely different answer than it does for an account with two hundred.

Neither half of this problem is optional, and neither is trivial on its own. We are going to design the core of a photo and video sharing platform: users upload media, follow each other, and see a feed of posts from the people they follow, with likes and comments layered on top.

---

## 2. Functional Requirements

- **Upload a post:** a user submits a photo or video, optionally with a caption, and it becomes visible to their followers.
- **Follow and unfollow:** a user can follow or unfollow another user, which changes whose posts appear in their feed.
- **View a feed:** a user sees a reverse-chronological, or relevance-ranked, stream of posts from the accounts they follow.
- **Like and comment:** a user can like a post and leave comments, both visible to anyone who can see the post.
- **View a profile:** a user can see another account's own grid of posts, follower count, and following count.

---

## 3. Non-Functional Requirements

- **Low feed load latency:** opening the app and seeing a populated feed should feel close to instant.
- **High availability:** the feed and media delivery paths should stay up even during partial infrastructure failures.
- **Massive read scalability:** feed reads vastly outnumber post creations, and the system must handle that skew gracefully.
- **Eventual consistency is acceptable** for feed freshness and like counts, in exchange for speed and availability.
- **Durability:** once a post is confirmed uploaded, its media should never be lost.

| Requirement | Target |
|---|---|
| Feed load latency (p99) | Under 200ms |
| Availability | 99.95% |
| Read/write ratio | ~50:1 |
| Max post fan out delay | Under 10 seconds for 99% of posts |

---

## 4. Clarifying Questions

- Should the feed be strictly reverse chronological, or does it need relevance ranking beyond recency?
- How large can follower counts get, and is there a distinct "celebrity" tier that needs special handling?
- Are stories or ephemeral content in scope, or is this design limited to permanent feed posts?
- Is video upload in scope, requiring transcoding, or is this limited to photos for simplicity?
- Does the feed need to support real-time updates while the app is open, or is a pull-to-refresh model acceptable?

---

## 5. Assumptions & Constraints

- The feed is reverse chronological among followed accounts for this design, with relevance ranking noted as a future improvement.
- A "celebrity" account is defined as one with more than 1 million followers, and is handled with a different fan-out strategy.
- Video is in scope but transcoding pipeline depth is intentionally lighter here than in a video-first platform, since photos dominate the traffic profile.
- Like and comment counts are approximate and eventually consistent rather than exact in real time.

---

## 6. Capacity Estimation

### 6.1 Traffic Estimates

Consider a platform with **200 million daily active users**, each opening the app and refreshing their feed roughly 5 times a day, and **20 million posts created daily**. Feed reads work out to 200,000,000 times 5, which is **1 billion feed reads a day**, or roughly 1,000,000,000 divided by 86,400, about **11,600 reads per second on average**. Post creation, at 20 million a day, averages around 20,000,000 divided by 86,400, roughly **230 writes per second**. The ratio between those two numbers, about 50 to 1, is the single number that shapes almost every architectural decision that follows.

![A split showing roughly 98 percent of traffic being feed reads and 2 percent being post uploads](../images/design-instagram/1785229125770-923735493.png)

### 6.2 Fan Out Cost Estimate

Here is where the celebrity problem becomes concrete with real numbers. An average user with 300 followers posting once generates 300 feed-cache writes, trivial. A celebrity account with 50 million followers posting once would naively generate **50 million feed-cache writes for that single post**, an amount of work that would visibly strain the system, all triggered by one tap of a button. That single worked example is the entire justification for the hybrid fan-out strategy covered in section 7.

| Metric | Estimate |
|---|---|
| Daily active users | 200 million |
| Daily posts created | 20 million |
| Average feed reads/sec | ~11,600 |
| Average writes/sec | ~230 |
| Celebrity post fan out (naive) | up to 50 million writes for one post |

---

## 7. High-Level Architecture

Uploads and reads travel through almost entirely separate paths in this system. A client uploads media directly to blob storage using a short-lived, pre-signed URL, so raw photo and video bytes never pass through the application servers at all; once the upload finishes, the client confirms with the API, which kicks off asynchronous processing and fan-out. Reads, by contrast, almost never touch blob storage or the processing pipeline directly, instead hitting a precomputed feed cache.

![A comprehensive architecture diagram showing direct client-to-blob-storage upload, async media processing, post metadata storage, a fan out queue and workers populating a per user feed cache, and a feed API reading from that cache, with a CDN in front of blob storage](../images/design-instagram/1785229127238-760667755.png)

Splitting the service layer itself by responsibility makes the celebrity-handling logic easier to isolate.

![A microservices architecture diagram splitting upload, feed, and follow-graph services, with the feed service branching into a fan out service for normal accounts and a celebrity merge service for accounts above the follower threshold](../images/design-instagram/1785229128966-469393175.png)

The actual fan-out decision deserves its own close look, since it is the single most consequential branch point in the whole design.

![A zoomed-in diagram of the fan out decision: a new post checks the author's follower count, pushing to every follower's feed cache for normal accounts, or skipping the proactive push and merging at read time for celebrity accounts](../images/design-instagram/1785229130580-187982743.png)

---

## 8. Core Components

### 8.1 Upload Service

Issues pre-signed upload URLs, confirms completed uploads, writes the post metadata row, and kicks off both media processing and feed fan out. It never touches the raw media bytes itself.

### 8.2 Media Processing Workers

A pool of asynchronous workers that pick jobs off a queue, generate thumbnails and compressed renditions of the uploaded media, and write those renditions back to blob storage alongside the original.

### 8.3 Fan Out Service

Implements the hybrid push and pull strategy: for a normal account, it proactively writes the new post id into every follower's feed cache; for a celebrity account, it skips that expensive proactive step entirely and relies on the feed service merging in celebrity posts at read time instead.

### 8.4 Follow Graph Service

Owns the who-follows-whom relationship, which both the fan out service and the feed-read merge step depend on to know which accounts to consider.

### 8.5 Feed Service

Reads a user's precomputed feed cache and, for users following any celebrity accounts, merges in that celebrity's recent posts on the fly before returning the combined, sorted result.

---

## 9. API Design

- POST /api/posts initiates an upload, returning a pre-signed URL for the client to upload media directly to blob storage.
- POST /api/posts/{id}/confirm tells the backend an upload finished, triggering processing and fan out.
- GET /api/feed returns the caller's current feed, paginated.
- POST /api/follows/{userId} and DELETE /api/follows/{userId} manage the follow graph.
- POST /api/posts/{id}/likes registers a like, feeding into the asynchronous counter aggregation described in the caching section.

> **Why upload directly to blob storage**
> 
> Routing every photo and video byte through the application servers would turn upload traffic into a bandwidth and compute bottleneck for no real benefit. A pre-signed URL lets the client talk to blob storage directly, with the application server only involved in issuing that short-lived, scoped credential and later confirming the upload finished, keeping the actual heavy data transfer entirely off the request-serving fleet.

---

## 10. Database Design

![An entity relationship diagram showing users authoring posts and following each other, with posts receiving likes](../images/design-instagram/1785396013272-366282526.png)

The **Post** table holds metadata, not media bytes, mirroring the same split seen in other read-heavy content systems. An index on **authorId plus createdAt** supports both profile-grid views and, for celebrity accounts, the read-time merge described earlier. The **Follow** table is queried in both directions: "who does this user follow" for fan out, and "who follows this user" less often but still needed for follower-count display.

---

## 11. Data Modeling Decisions

The feed cache itself deserves a specific data-modeling call-out. For each user, it stores an ordered list, typically implemented as a sorted set keyed by post timestamp, of the post ids that belong in their feed. This is deliberately a thin index of ids, not a copy of the full post content, so a single new post being fanned out to a million followers means writing a million small, cheap entries, not a million copies of the actual post data.

### 11.1 Sharding the Follow Graph

The follow graph shards naturally by user id, since almost every query (who do I follow, who follows me) is scoped to a single user's relationships.

![A shard router splitting the follow graph and post metadata by a hash of the user id](../images/design-instagram/1785229133851-191675435.png)

---

## 12. High-Level Data Flow

### 12.1 Upload Flow

![A sequence diagram showing a client uploading media directly to blob storage via a presigned URL, then confirming with the upload API, which enqueues processing](../images/design-instagram/1785229135283-92148088.png)

### 12.2 Read Flow

![A sequence diagram showing a client requesting their feed, which is read directly from a precomputed feed cache](../images/design-instagram/1785229136795-175364857.png)

---

## 13. Detailed Workflows

![A worked example sequence diagram: Alice posts a photo, it gets fanned out to her followers' feed caches, and Bob, one of her followers, opens the app moments later and already sees it](../images/design-instagram/1785229138263-406708041.png)

**Alice**, an account with a modest 400 followers, posts a photo of her lunch. The upload service confirms the media landed in blob storage, kicks off thumbnail generation, and immediately triggers fan out: since 400 is nowhere near the celebrity threshold, the fan out service pushes her new post id directly into all 400 of her followers' feed caches. Moments later, **Bob**, one of those followers, opens the app; his feed read hits his already-updated cache and Alice's post appears right at the top, with no extra work needed at read time.

Now picture the same sequence for a celebrity account with 50 million followers. Proactively pushing to 50 million feed caches synchronously (or even asynchronously, in one giant burst) would be an enormous, wasteful spike of write load, most of which serves followers who will not open the app again for hours. Instead, that post is simply written once to the celebrity's own posts table, and each follower's feed read merges it in on the fly, at read time, spreading that cost across millions of separate, cheap read requests instead of one massive write storm.

---

## 14. Caching Strategy

The feed cache, described throughout this doc, is the centerpiece of the entire read path: every normal feed read is, ideally, a single cache lookup and nothing more. Like and comment counts get their own lighter-weight caching and aggregation story.

![A diagram showing like taps landing in an in-memory increment buffer, flushed periodically by an aggregation worker into the post metadata database as an approximate count](../images/design-instagram/1785396013273-608858914.png)

Rather than issuing a database write on every single like tap, which would create enormous write contention on a viral post's single counter row, likes accumulate briefly in a fast in-memory buffer and get flushed to the database in small batches every few seconds. The displayed like count is therefore **approximate and slightly delayed**, which is an entirely acceptable trade for a number nobody is relying on to be perfectly precise in real time.

---

## 15. Message Queues & Async Processing

![A diagram showing a raw uploaded photo branching into thumbnail generation and full size compression, both writing their outputs to blob storage](../images/design-instagram/1785229141147-889968214.png)

Two asynchronous pipelines run off queues here: **media processing**, which takes a raw upload and produces the various thumbnail and compressed renditions the mobile app actually requests, and **fan out**, which takes a confirmed post and pushes it into follower feed caches. Both are decoupled from the user-facing upload request specifically so a slow processing job never makes the uploader sit and wait; the post appears as "processing" almost immediately and becomes fully visible once the async work finishes, typically within a few seconds.

---

## 16. Load Balancing Strategy

![A load balancer distributing requests across stateless API instances](../images/design-instagram/1785229142591-377152854.png)

Every API-facing service here is stateless, so straightforward round robin or least-connections load balancing works fine, with no sticky session requirement, since nothing about a client's session lives on any one particular instance.

---

## 17. Scaling Strategy

![A flowchart showing fan out workers being added when the fan out queue depth grows](../images/design-instagram/1785229144148-334747295.png)

The feed and upload services scale horizontally with request volume in the usual way. The fan out workers scale specifically off **queue depth** rather than request rate, since their workload is bursty and driven by how many posts are actively being fanned out at any given moment, which does not track cleanly with raw API request volume.

---

## 18. Database Scaling

Post metadata and the follow graph both shard by user id, as shown earlier. The feed cache, being a Redis-style in-memory store, shards the same way, with each user's feed entirely owned by one shard, which keeps a feed read a single, targeted lookup rather than a fan-out query across the whole cache cluster.

---

## 19. Consistency & Availability

![A diagram showing the choice of availability plus eventual consistency, justified by the fact that a feed a few seconds stale or a like count slightly off is harmless](../images/design-instagram/1785229145580-438152345.png)

Almost everything in this system leans toward **availability and eventual consistency** over strict correctness. A feed that is a few seconds behind the absolute latest post, or a like count that is briefly a little low because a batch has not flushed yet, causes no real harm to anyone and is invisible to the vast majority of users. The one place worth being more careful is the follow graph itself: a user unfollowing someone and then still briefly seeing their posts is a mild annoyance, but the system tolerates it as an acceptable, short-lived inconsistency rather than paying for synchronous, strongly consistent updates everywhere.

---

## 20. Reliability & Fault Tolerance

![A primary feed cache node with a replica node, failing over if the primary goes down](../images/design-instagram/1785229147017-731352284.png)

The feed cache runs with replicas so a single node failure does not wipe out a slice of users' feeds entirely, just briefly increases read latency during failover. If the fan out queue backs up or a worker crashes mid-job, the job simply gets retried, since fan out writes are idempotent (writing the same post id into a feed cache twice has no different effect than writing it once).

---

## 21. Security Considerations

Pre-signed upload URLs are scoped narrowly (a specific bucket path, a short expiration window, a maximum file size) so they cannot be abused to upload arbitrary content elsewhere. Private accounts need their follow-graph and feed logic to actually enforce visibility, not just hide content in the client UI, since a determined user could otherwise query the API directly and bypass a client-side-only privacy check. Standard authentication and rate limiting protect the upload and follow endpoints from abuse.

---

## 22. Monitoring & Observability

The two most important operational signals here are **fan out queue depth and lag** (a growing backlog means users are not seeing new posts from their followed accounts promptly) and **feed cache hit rate** (a drop usually means either a cache eviction storm or a fan out pipeline that has fallen behind). Media processing job failure rate and latency round out the picture, since a stuck processing pipeline leaves posts visibly "still processing" for users.

---

## 23. Bottlenecks & Single Points of Failure

![A map of two bottlenecks: a celebrity post triggering a massive naive fan out, fixed by the hybrid strategy skipping proactive push for celebrity accounts, and a viral post overwhelming blob storage reads, fixed by CDN absorption](../images/design-instagram/1785229148461-440033166.png)

The celebrity fan-out problem is the headline architectural challenge in this entire system, and the hybrid push and pull strategy exists specifically to defuse it. The second pressure point, a single photo suddenly going viral and being fetched an enormous number of times, is handled the same way most read-heavy media systems handle it: lean on the CDN to absorb nearly all of that traffic before it ever reaches origin blob storage.

---

## 24. Trade-Offs

![A comparison of fan out on write, cheap reads but expensive celebrity writes, versus fan out on read, cheap writes but an expensive merge on every read](../images/design-instagram/1785229149993-870695839.png)

**Fan out on write** makes every feed read trivially cheap (just look up the precomputed list), at the cost of a write amplifying into potentially millions of feed-cache writes for a popular account. **Fan out on read** makes every write cheap (write the post once), at the cost of every single feed read needing to merge content from every followed account live, which does not scale as follower counts and following counts both grow. The hybrid approach used throughout this design takes the cheap-read benefit of fan-out-on-write for the 99.9 percent of accounts that are not celebrities, and falls back to fan-out-on-read merging specifically for the rare celebrity accounts where proactive fan out would be prohibitively expensive.

---

## 25. Cost Optimization

![A cost breakdown dominated by media storage, with variable CDN bandwidth cost scaling with views](../images/design-instagram/1785229151618-360824340.png)

Media storage is the largest and steadily growing cost, since photos and videos accumulate and are rarely deleted. Storing older, rarely-viewed media on a cheaper storage tier after an inactivity window, while keeping recent and actively-viewed content on faster storage, is the most effective lever here without touching the user experience at all.

---

## 26. Edge Cases

- A user follows and unfollows the same account rapidly, which the fan out logic needs to handle without leaving stale entries in a feed cache.
- A celebrity account crosses the follower threshold mid-stream, requiring a clean transition from fan-out-on-write to fan-out-on-read behavior for that account going forward.
- Media processing fails for a specific upload (a corrupted file, an unsupported format), and the post needs a clear failed state rather than staying stuck "processing" forever.
- A follower's feed cache is cold (a brand new account with an empty cache), requiring a fallback path that queries recent posts directly rather than assuming the cache is always populated.

---

## 27. Production Considerations

![A canary deployment flowchart routing a small percentage of traffic to a new version before a full rollout](../images/design-instagram/1785229153078-995788990.png)

New versions of the feed and fan out services roll out via canary deployment, watched closely on feed-cache hit rate and fan out latency specifically, since those are the metrics most likely to reveal a subtle regression in the core algorithms that a generic error-rate dashboard might miss.

---

## 28. Future Improvements

- Relevance-ranked feeds instead of strictly reverse chronological, using engagement signals to reorder.
- Ephemeral stories content with its own, much shorter-lived storage and expiration lifecycle.
- Real-time feed updates while the app is open, rather than a pull-to-refresh model.
- Smarter celebrity-threshold detection that adapts per account based on actual fan-out cost rather than a single fixed follower-count cutoff.

---

## 29. Follow-Up Questions

- How would you extend the hybrid fan out model to handle an account whose follower count is growing quickly but has not yet crossed the celebrity threshold?
- How would you design the ranking algorithm if the feed needed to move beyond pure recency?
- What changes if the platform needs to support "close friends" style sub-audiences with their own visibility rules?
- How would you detect and handle a coordinated bot-driven like or follow campaign gaming the aggregation pipeline?

---

## 30. Final Architecture Diagram

Pulling every piece together: global DNS and load balancing route into an API gateway split across upload, feed, and follow-graph services; uploads flow to blob storage and an async media pipeline; new posts trigger a hybrid fan out that writes to per-user feed caches for normal accounts and merges celebrity posts at read time; a CDN sits in front of blob storage for the heaviest read traffic; and monitoring watches the whole thing end to end.

![A final, complete architecture diagram showing global DNS, load balancing, an API gateway, upload/feed/follow-graph services, a media processing queue and workers, a fan out queue and workers, a feed cache, blob storage, a CDN, and monitoring](../images/design-instagram/1785229154984-338522071.png)

---

## Complete Code Implementation

The following classes illustrate the core mechanisms discussed above: the hybrid fan out decision, pre-signed upload handling, and the like-counter aggregator.

**java**

```java
import java.util.List;

// Decides, for a new post, whether to proactively fan out to every follower's
// feed cache or skip that step for celebrity accounts whose follower count
// would make proactive fan out prohibitively expensive.
public class FeedFanoutService {
    private static final int CELEBRITY_THRESHOLD = 1_000_000;
    private final FollowGraphClient followGraph;
    private final FeedCacheClient feedCache;

    public FeedFanoutService(FollowGraphClient followGraph, FeedCacheClient feedCache) {
        this.followGraph = followGraph;
        this.feedCache = feedCache;
    }

    public void handleNewPost(String authorId, String postId, int authorFollowerCount) {
        if (authorFollowerCount >= CELEBRITY_THRESHOLD) {
            // Celebrity account: skip proactive push, rely on read time merge.
            return;
        }
        List<String> followers = followGraph.getFollowers(authorId);
        for (String followerId : followers) {
            feedCache.pushToFeed(followerId, postId);
        }
    }

    public interface FollowGraphClient {
        List<String> getFollowers(String userId);
    }

    public interface FeedCacheClient {
        void pushToFeed(String userId, String postId);
    }
}
```

**python**

```python
# Decides, for a new post, whether to proactively fan out to every follower's
# feed cache or skip that step for celebrity accounts whose follower count
# would make proactive fan out prohibitively expensive.
class FeedFanoutService:
    CELEBRITY_THRESHOLD = 1_000_000

    def __init__(self, follow_graph, feed_cache):
        self.follow_graph = follow_graph
        self.feed_cache = feed_cache

    def handle_new_post(self, author_id, post_id, author_follower_count):
        if author_follower_count >= self.CELEBRITY_THRESHOLD:
            # Celebrity account: skip proactive push, rely on read time merge.
            return
        followers = self.follow_graph.get_followers(author_id)
        for follower_id in followers:
            self.feed_cache.push_to_feed(follower_id, post_id)
```

**cpp**

```cpp
#include <string>
#include <vector>
using namespace std;

// Decides, for a new post, whether to proactively fan out to every follower's
// feed cache or skip that step for celebrity accounts whose follower count
// would make proactive fan out prohibitively expensive.
class FeedFanoutService {
    static const int CELEBRITY_THRESHOLD = 1000000;

public:
    virtual vector<string> getFollowers(string userId) = 0;
    virtual void pushToFeed(string userId, string postId) = 0;

    void handleNewPost(string authorId, string postId, int authorFollowerCount) {
        if (authorFollowerCount >= CELEBRITY_THRESHOLD) {
            // Celebrity account: skip proactive push, rely on read time merge.
            return;
        }
        vector<string> followers = getFollowers(authorId);
        for (auto& followerId : followers) {
            pushToFeed(followerId, postId);
        }
    }
};
```

The like-count aggregator that buffers increments before flushing them in batches:

**java**

```java
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

// Buffers like increments in memory and periodically flushes accumulated
// counts to the database, avoiding a write per individual like tap.
public class LikeCounterAggregator {
    private final Map<String, Integer> pendingIncrements = new ConcurrentHashMap<>();

    public void recordLike(String postId) {
        pendingIncrements.merge(postId, 1, Integer::sum);
    }

    public void flush(PostDatabase db) {
        for (Map.Entry<String, Integer> entry : pendingIncrements.entrySet()) {
            db.incrementLikeCount(entry.getKey(), entry.getValue());
        }
        pendingIncrements.clear();
    }

    public interface PostDatabase {
        void incrementLikeCount(String postId, int amount);
    }
}
```

**cpp**

```cpp
#include <map>
#include <string>

struct PostDatabase {
    virtual void incrementLikeCount(const std::string& postId, int amount) = 0;
    virtual ~PostDatabase() = default;
};

// Buffers like increments in memory and periodically flushes accumulated
// counts to the database, avoiding a write per individual like tap.
class LikeCounterAggregator {
public:
    void recordLike(const std::string& postId) { pendingIncrements_[postId]++; }

    void flush(PostDatabase& db) {
        for (auto& [postId, amount] : pendingIncrements_) db.incrementLikeCount(postId, amount);
        pendingIncrements_.clear();
    }

private:
    std::map<std::string, int> pendingIncrements_;
};

```

**python**

```python
from typing import Dict, Protocol


class PostDatabase(Protocol):
    def increment_like_count(self, post_id: str, amount: int) -> None: ...


# Buffers like increments in memory and periodically flushes accumulated
# counts to the database, avoiding a write per individual like tap.
class LikeCounterAggregator:
    def __init__(self):
        self._pending_increments: Dict[str, int] = {}

    def record_like(self, post_id: str) -> None:
        self._pending_increments[post_id] = self._pending_increments.get(post_id, 0) + 1

    def flush(self, db: PostDatabase) -> None:
        for post_id, amount in self._pending_increments.items():
            db.increment_like_count(post_id, amount)
        self._pending_increments.clear()

```

---

## Deliverables Recap

This design covers the split between a media upload pipeline and a feed fan out pipeline, the hybrid fan-out-on-write plus fan-out-on-read strategy that specifically solves the celebrity problem, an approximate and asynchronously aggregated like counter, CDN-backed media delivery, and a clear-eyed set of trade-offs justifying every major decision along the way.
