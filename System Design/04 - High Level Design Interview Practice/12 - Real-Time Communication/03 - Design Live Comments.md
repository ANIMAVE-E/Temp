# Design Live Comments

*High Level Design Interview Practice › Real-Time Communication*

Difficulty: **Medium** · Asked: **Medium** · Companies: YouTube, Meta, Twitter · Full Access

Source: https://algorithmxlr8.io/hld-problems/design-live-comments

## 1. Problem Statement

Design the real-time comment system behind a live stream, the kind of feature that sits underneath a YouTube Live broadcast or a Twitter Space, where thousands or even millions of people are watching the same event at once and typing comments that everyone else watching needs to see almost immediately. The problem sounds a lot like Slack or WhatsApp at first glance: people are sending text, other people are receiving it. But the shape of the traffic is completely different. A Slack channel has at most a few thousand members. A single viral livestream can have a million people connected to the exact same room at the exact same moment, all watching the same firehose of comments scroll by. That one fact, a single room with a million simultaneous readers, is what should drive almost every design decision in this problem.The goal is not to build a system that remembers every comment perfectly forever, the way Slack does for a work conversation people search through months later. The goal is to get a comment from one person's keyboard onto a million screens in under a second, survive the biggest traffic spike the platform has ever seen, and degrade gracefully rather than fall over when that happens.

---

## 2. Functional Requirements

A viewer watching a live stream should see comments appear in near real time as other viewers post them. A viewer joining partway through the stream should see a short window of recent comments so the conversation does not feel like it started from nothing. A user should be able to post a comment, subject to a rate limit that keeps any one person from flooding the room. Comments that violate content policy should be removed from view soon after they are posted, even if they were briefly visible before a moderation system caught them. The system should report a live, approximate count of current viewers and reactions on the stream.

---

## 3. Non-Functional Requirements

Five qualities matter more than anything else here, and they trade against each other in ways worth being explicit about.

![Scalability, availability, low-latency fan-out, eventual consistency, and graceful degradation](../images/design-live-comments/1785229365148-553584108.png)

Scalability means the system has to handle the gap between an ordinary stream with a hundred viewers and a viral one with a million, without a human manually provisioning anything in between. Availability means one gateway server crashing should drop the connections attached to it, not take down the stream for everyone else. Low latency matters more than perfect ordering, a comment showing up a second late is fine, a comment showing up in a different order on two different viewers' screens is also fine, but a comment taking ten seconds to appear is not. Consistency here is deliberately loose: this is not a banking ledger, it is a stream of chat messages, and eventual, approximately-ordered delivery is the right trade for speed. And under genuinely extreme load, the system should degrade gracefully, meaning it samples or throttles rather than crashing.

---

## 4. Clarifying Questions

- Does every single comment need to be delivered to every single viewer, or is showing a representative sample acceptable during an extreme spike?
- How long does comment history need to be retained and searchable, minutes, days, or indefinitely?
- Should moderation happen before a comment is shown to anyone, or is optimistic display followed by fast takedown acceptable?
- Is this feature attached to a single live video, or could the same comment room persist across multiple related streams?
- Do we need to support threaded replies within the comment stream, or is it a flat, scrolling feed?

---

## 5. Assumptions & Constraints

Comments are optimistically shown to viewers first and moderated asynchronously afterward, since blocking every comment on a synchronous moderation check would add latency to every single message for the sake of catching the rare bad one. Comment ordering only needs to be approximately correct, strict global ordering across every viewer is not required. Comment history is retained for a bounded window, days rather than years, since old livestream chat has much less lasting value than a Slack conversation people search through for work context. A viewer count is an approximation refreshed periodically, not an exact real-time tally, since exact counting across a million connections is its own hard problem that is not worth solving precisely here.

---

## 6. Capacity Estimation

Say the platform has ten million daily active viewers across all live streams combined, but the interesting number is not the average stream, it is the busiest one. A single viral stream, a major sports final or a celebrity announcement, could plausibly hold a million concurrent viewers in one room. Comment writes across the whole platform might average a few hundred per second, spiking to around two thousand per second during a major event. The number that actually threatens the architecture is not the write rate, it is the fan-out amplification: one comment on that viral stream needs to be delivered to up to a million open connections, essentially instantly. A write rate of two thousand per second sounds modest until you realize each of those writes, on the hottest stream, needs to multiply out to a million deliveries.

![Ten million daily viewers, a single viral stream peaking at a million concurrent viewers, two thousand writes per second at peak, with fan-out amplifying a single comment on the biggest stream to up to a million deliveries](../images/design-live-comments/1785229366649-990011649.png)

---

## 7. High-Level Architecture

The architecture splits cleanly into a write side and a read side, connected through a fan-out layer in the middle. On the write side, a commenter posts through a stateless Comment API, which checks a rate limit, then pushes the comment onto an ordered, per-stream write queue. That queue feeds two independent consumers: a persistence worker that writes the comment durably to a comment store, and a moderation worker that scans it asynchronously. On the read side, viewers hold long-lived WebSocket connections to realtime gateway servers, which subscribe to a pub/sub fan-out layer keyed by stream id. When a new comment is published, the fan-out layer pushes it to every gateway shard that has at least one viewer watching that stream, and each shard forwards it down the open sockets it owns.

![Full system: clients connect via WebSocket through an edge load balancer to gateway shards, and post comments via an API load balancer to the Comment API, which rate-limits, queues, persists, moderates, and fans out through a pub/sub layer back to the gateways](../images/design-live-comments/1785229368322-916799975.png)

### 7.1 The Fan-Out Tree

The single hardest problem in this design is not writing a comment, it is delivering one comment to a million open sockets fast. A flat pub/sub channel that every gateway shard subscribes to directly works fine at modest scale, but at a million subscribers a single publish would need to fan out to hundreds of gateway processes simultaneously, and a naive broker can become the bottleneck. The fix is a hierarchical fan-out tree: a comment is published once at the origin, forwarded to a small number of regional fan-out nodes, and each regional node forwards it to the gateway shards in its region, which then push it down their own open sockets. This is the exact same shape as a CDN's origin-to-edge distribution, applied to a live message stream instead of a cached file.

![One comment publish fans out through regional nodes to gateway shards, each of which pushes to the thousands of viewers connected to it](../images/design-live-comments/1785229369871-618007486.png)

### 7.2 Gateway Sharding

Viewers are routed to gateway shards by a consistent hash of the stream id, so all the viewers of an ordinary stream land on the same shard set and share one subscription to that stream's channel. A viral stream breaks this rule deliberately: instead of every viewer of that one stream landing on a single shard set, viewers are further split across many shard sets by a secondary hash of the viewer id, so no single shard is ever asked to hold all one million connections for one stream at once.

![Ordinary streams route to one shard by stream id; a viral stream is deliberately split across many shards by viewer id so no single shard holds a million connections alone](../images/design-live-comments/1785229371363-634128194.png)

---

## 8. Core Components

| Component | Responsibility | Why it exists | Scaling consideration |
|---|---|---|---|
| Realtime Gateway | Holds long-lived WebSocket connections, pushes comments down them | Someone has to own the actual open socket to each viewer | Sharded by stream id, with viral streams split further by viewer id |
| Comment API | Accepts new comments, checks rate limits, enqueues them | A stateless front door for writes, easy to scale horizontally | Scales with write volume, which is far lower than fan-out volume |
| Ordered Write Queue | Preserves per-stream ordering between the API and downstream consumers | Decouples the write path from persistence, fan-out, and moderation | Partitioned by stream id so ordering holds within a stream |
| Persistence Worker | Writes accepted comments durably to the comment store | Comment history needs to survive past the live moment | Scales independently of the fan-out path |
| Fan-Out Layer | Delivers a published comment to every gateway shard subscribed to that stream | This is the one-to-many multiplier at the heart of the system | Hierarchical, regional fan-out for the hottest streams |
| Moderation Worker | Scans comments asynchronously and issues takedowns | Blocking every comment on synchronous moderation would be too slow | Scales with comment volume, can fall behind under a surge without blocking new comments |

---

## 9. API Design

The write side is a simple REST endpoint, and the read side is a WebSocket subscription rather than a request-response call.

| Endpoint | Method | Purpose |
|---|---|---|
| /streams/:streamId/comments | POST | Post a new comment, body has userId and text, returns the accepted comment with its id |
| /streams/:streamId/comments/recent | GET | Fetch the last 50 comments, used when a viewer joins mid-stream |
| /streams/:streamId/live | WebSocket | Subscribe to this stream's live comment feed |

The POST endpoint is idempotent by client-generated comment id, so a client that retries a timed-out request does not risk posting the same comment twice. The WebSocket subscription is where almost all of the read traffic lives, and it deliberately has no equivalent polling REST endpoint, since polling a million clients on an interval would recreate the exact fan-out problem the WebSocket layer exists to solve.

---

## 10. Database Design

The schema is intentionally small: a stream, its comments, its active viewer sessions, and the users who write comments.

![Stream, Comment, ViewerSession, and User, with Comment carrying a moderationStatus field for the asynchronous takedown flow](../images/design-live-comments/1785229372889-735631645.png)

Comment rows are append-only and never updated in place except for the moderationStatus field, which flips from visible to removed when a takedown happens. ViewerSession exists mainly for operational visibility, to answer "which gateway shard is this viewer connected to" during debugging and rebalancing.

---

## 11. Data Modeling Decisions

The comment store is a wide-column, write-optimized database like Cassandra or DynamoDB rather than a traditional relational database, partitioned by stream id and clustered by timestamp. This matches the access pattern exactly: almost every read is "give me the most recent comments for this one stream", never a join across streams. A relational database would work at small scale but would need careful sharding to handle a viral stream's write volume, work that a wide-column store's partitioning already does by design. Old streams naturally age out of the hot working set, and a time-to-live policy on comment rows keeps storage bounded without a separate cleanup job.

---

## 12. High-Level Data Flow

The write flow and the read flow only meet at the fan-out layer, and it helps to trace each on its own.

### 12.1 Comment Write Flow

![A comment is rate-limited, queued, acknowledged to the sender, then persisted and published to the fan-out layer, which pushes it to every subscribed gateway shard](../images/design-live-comments/1785229374350-339479361.png)

### 12.2 Viewer Join Flow

![A new viewer connects, is routed to a gateway shard, receives recent history from the comment store, and subscribes to the live fan-out channel for everything from that point forward](../images/design-live-comments/1785229375866-90522288.png)

---

## 13. Detailed Workflows

The happy path for posting a comment during a normal stream is fast: the rate limiter has tokens available, the queue accepts it immediately, and within a few hundred milliseconds it has been persisted and pushed to every viewer. The interesting failure scenario is a viral spike: comment volume on one stream jumps by two orders of magnitude in seconds. The write queue absorbs the burst since it is just appending to a partition, the persistence worker may lag slightly behind but catches up because it processes asynchronously, and the fan-out layer is where the real pressure shows up, since it now has to push each comment to a shard set holding a million connections instead of a few thousand. This is exactly the scenario the sampling strategy in section 24 exists for.

---

## 14. Caching Strategy

The only thing worth caching aggressively is the "recent comments" list a newly joining viewer needs, since a viral stream can have thousands of people joining every second and hitting the comment store directly for each one would overwhelm it.

![A joining viewer checks a Redis-cached list of the last 50 comments for that stream first, falling back to the comment store only on a cache miss](../images/design-live-comments/1785229377450-257988932.png)

This cache is a capped-length list per stream id, trimmed as new comments arrive, so it never grows unbounded and never needs a separate eviction policy beyond the trim itself.

---

## 15. Message Queues & Async Processing

A single Kafka topic partitioned by stream id sits between the Comment API and everything downstream, and three independent consumer groups read from it: persistence, fan-out publishing, and moderation. Keeping these as separate consumer groups means a slow moderation pass never delays persistence or delivery, and a fan-out spike never blocks moderation from eventually catching up and issuing a takedown.

![One partitioned topic, read independently by a persistence worker group, a fan-out publisher group, and a moderation worker group](../images/design-live-comments/1785229378980-265651592.png)

---

## 16. Load Balancing Strategy

WebSocket connections need sticky, long-lived routing, which is a different problem than balancing stateless HTTP requests. Global DNS routes a viewer to their nearest region, a regional load balancer picks a healthy gateway instance, and from there the connection is sticky for its entire lifetime, since a WebSocket cannot simply be re-routed mid-connection the way a stateless request can.

![Global DNS routes by latency to a region, a regional load balancer picks an instance, and the connection stays sticky to that instance for its lifetime](../images/design-live-comments/1785229380448-187373896.png)

---

## 17. Scaling Strategy

Scaling here is really about scaling connection capacity, not request throughput. Each gateway instance has a practical ceiling on how many open sockets it can hold, and the system watches that number directly rather than a proxy metric like CPU.

![When a gateway shard crosses 80 percent of its connection budget, a new shard is spun up and new connections are routed onto it](../images/design-live-comments/1785396014224-440879858.png)

The API and worker tiers scale on the more familiar throughput and queue-lag metrics, since they are stateless and easy to add capacity to on demand.

---

## 18. Database Scaling

The comment store's natural partition key, stream id, already spreads write load across nodes for the common case of many concurrent streams. The single stream that breaks this assumption is the viral one, whose comment volume alone could overload a single partition's owning nodes.

![An ordinary stream is handled by one shard set; a viral stream's viewers are additionally split by a secondary hash so no single shard set bears its full connection or write load alone](../images/design-live-comments/1785229383489-197028550.png)

The same secondary-hash trick used for gateway sharding in section 7.2 applies here: an unusually hot stream id is given extra partitions rather than being forced through the same single partition every other stream uses.

---

## 19. Consistency & Availability

This system deliberately picks availability and low latency over strict consistency, because the data itself does not need strong guarantees.

![Comments are eventually consistent, tolerating roughly a second of reordering; viewer and reaction counts are treated as approximate, refreshed periodically rather than computed exactly in real time](../images/design-live-comments/1785229385083-340565592.png)

A viewer seeing two comments swap order by a few hundred milliseconds, or a viewer count that is a few seconds stale, causes no real harm. Choosing strong consistency here would mean coordinating writes across the fan-out tree in a way that directly fights the low-latency goal that matters far more for this feature.

---

## 20. Reliability & Fault Tolerance

The failure that matters most is a gateway shard going down mid-stream, since it is holding real, live connections when it happens.

![When a gateway shard crashes, its connected viewers reconnect through the load balancer to a healthy shard, which resubscribes to that stream's fan-out channel on their behalf](../images/design-live-comments/1785229386595-638573500.png)

Because the fan-out layer and comment store are independent of any single gateway shard, a shard crashing loses nothing durable, it only forces a brief reconnect for the viewers it was holding, which is a far better failure mode than losing comments.

---

## 21. Security Considerations

The main abuse vector is spam and flooding, which the rate limiter exists specifically to blunt.

![Each user has a token bucket for comment posting; an empty bucket rejects the comment and asks the user to slow down rather than accepting it](../images/design-live-comments/1785229388147-291786044.png)

Beyond rate limiting, every WebSocket connection and API call is authenticated, and the asynchronous moderation pass exists precisely because pre-publish moderation would add latency to every comment for the sake of catching the rare violation, a trade this design makes deliberately in favor of speed.

---

## 22. Monitoring & Observability

The metric worth watching above all others is fan-out delivery latency per stream, since that number degrading is the earliest sign that a stream is going viral faster than the system has scaled to match. Alongside it: open connections per gateway shard, write queue lag per partition, and moderation queue lag, since a moderation backlog growing unbounded means bad comments stay visible longer than intended.

---

## 23. Bottlenecks & Single Points of Failure

![A single hot stream overwhelming one shard set, the fan-out broker itself becoming a bottleneck, and a moderation worker falling behind under a comment surge](../images/design-live-comments/1785229389672-266277871.png)

Every one of these is mitigated by the same underlying idea used throughout this design: split the hot thing further rather than scaling it as one unit, whether that thing is a shard set, a broker channel, or a worker pool.

---

## 24. Trade-Offs

The single most interesting trade-off in this whole design is what happens when comment volume on one stream becomes so extreme that delivering literally every comment to literally every viewer is no longer realistic.

![Under normal volume every viewer sees every comment; under an extreme viral spike, viewers see a representative sample instead of the full, unthrottled firehose](../images/design-live-comments/1785229391312-643768151.png)

Sampling trades completeness for stability: a viewer during a massive spike sees a fast-scrolling, representative slice of the conversation rather than a perfectly complete one, which is exactly the trade real large-scale chat systems make, since a completely accurate but frozen or lagging feed is worse than a fast, slightly incomplete one.

> This is the same instinct behind load shedding in any high-traffic system: under true overload, doing less work per request and serving everyone something is better than doing all the work for a shrinking few while everyone else times out.

---

## 25. Cost Optimization

Comment data has a short useful life compared to most durable application data, so a time-to-live policy that ages old comments out of the hot store after a matter of days, rather than keeping them indefinitely on expensive storage, is a straightforward cost win with no real product downside. Gateway capacity is the other major cost lever, and since connection counts vary enormously between an ordinary stream and a viral one, auto-scaling gateway shards down aggressively during quiet periods avoids paying for peak capacity around the clock.

---

## 26. Edge Cases

- A stream goes viral in seconds, jumping from a thousand to a million viewers, requiring the gateway tier to scale far faster than a typical traffic ramp.
- A viewer's connection drops and reconnects rapidly in a poor network, which should not be treated as spam or trigger repeated full history refetches.
- A comment is moderated and removed after already being pushed to a million viewers, requiring a takedown signal to propagate through the same fan-out path as a new comment.
- Two streams that are related, such as a main broadcast and a simulcast, may need to share one comment room, which the stream id partitioning scheme needs to accommodate cleanly.

---

## 27. Production Considerations

Gateway deployments use a rolling, connection-draining strategy rather than an instant restart, since killing a gateway instance outright would drop every connection it holds at once; draining lets existing connections finish or migrate gracefully while new connections land on already-updated instances. Canary releases for the fan-out layer are especially important, since a subtle bug there could silently drop comments for a large slice of viewers without any obvious error, exactly the kind of failure that is easy to miss without deliberate monitoring.

---

## 28. Future Improvements

Threaded replies within the comment stream would make sense for less time-sensitive formats like recorded premieres, though they add complexity that a fast-scrolling live chat mostly does not need. Personalized filtering, such as letting a viewer follow only comments from accounts they follow, is a natural extension once the base fan-out problem is solved. Multi-region active-active fan-out, rather than a single origin region publishing outward, would reduce cross-region latency further for a truly global audience.

---

## 29. Follow-Up Questions

- How would you detect that a stream is about to go viral before the connection spike actually hits, rather than reacting after the fact?
- How would you change the design if strict, guaranteed ordering of comments were suddenly a hard requirement?
- What would you change if comment history needed to be fully searchable indefinitely, the way Slack's does?

---

## 30. Final Architecture Diagram

![The complete system: clients connect through load balancers to the gateway and API tiers, writes flow through the queue to persistence, moderation, and fan-out, and monitoring watches every tier for the earliest signs of a viral spike](../images/design-live-comments/1785229393036-992329426.png)

---

## Complete Code Implementation

A real, self-contained, directly runnable implementation of the write path and the fan-out layer, exactly as you would actually copy, compile and run it, demonstrating rate limiting rejecting a burst of comments and a single published comment fanning out to every connected viewer.

**java**

```java
import java.util.*;
import java.util.concurrent.*;

public class Main {
    public static void main(String[] args) {
        PubSubBroker broker = new PubSubBroker();                                  // the fan out layer
        FanOutPublisher fanOutPublisher = new FanOutPublisher(broker);                // publishes accepted comments to it
        CommentQueueProducer queueProducer = new CommentQueueProducer(fanOutPublisher); // stands in for the write queue
        RateLimiter rateLimiter = new RateLimiter(3);                                    // allow 3 comments before throttling
        CommentApiService commentApi = new CommentApiService(rateLimiter, queueProducer);  // the write path entry point

        GatewayShard gatewayShard = new GatewayShard();      // one shard holding this stream's viewers
        broker.subscribe("stream.streamA", gatewayShard);       // subscribe it to streamA's fan out channel

        ViewerConnection alice = new ViewerConnection("alice");   // first connected viewer
        ViewerConnection bob = new ViewerConnection("bob");          // second connected viewer
        gatewayShard.onViewerJoin("streamA", alice, Collections.emptyList()); // alice joins with no prior history
        gatewayShard.onViewerJoin("streamA", bob, Collections.emptyList());      // bob joins with no prior history

        commentApi.postComment("streamA", "carol", "This game is amazing!");  // 1st comment, within limit
        commentApi.postComment("streamA", "carol", "What a goal!");             // 2nd comment, within limit
        commentApi.postComment("streamA", "carol", "Unbelievable finish!");        // 3rd comment, exactly at limit

        System.out.println("Alice received " + alice.getReceived().size() + " comments"); // confirm fan out reached alice
        System.out.println("Bob received " + bob.getReceived().size() + " comments");        // confirm fan out reached bob too
        for (Comment c : alice.getReceived()) {
            System.out.println("Alice saw: " + c.getText()); // print each comment alice actually received
        }

        try {
            commentApi.postComment("streamA", "carol", "One more!"); // 4th comment, exceeds the limit of 3
        } catch (RateLimitExceededException e) {
            System.out.println("Caught expected: " + e.getMessage()); // confirm the rate limiter correctly rejected it
        }
    }
}

// One comment posted to a live stream.
class Comment {
    private final String commentId;
    private final String streamId;
    private final String userId;
    private final String text;

    public Comment(String commentId, String streamId, String userId, String text) {
        this.commentId = commentId; // store id
        this.streamId = streamId;     // store which stream this belongs to
        this.userId = userId;           // store who posted it
        this.text = text;                 // store the comment text
    }

    public String getCommentId() { return commentId; } // id getter
    public String getStreamId() { return streamId; }       // stream getter
    public String getText() { return text; }                 // text getter
}

// Thrown when a user posts faster than their rate limit allows.
class RateLimitExceededException extends RuntimeException {
    public RateLimitExceededException(String message) { super(message); }
}

// A single viewer's open connection, capturing what has actually been
// pushed to it so this demo can verify fan-out reached every viewer.
class ViewerConnection {
    private final String viewerId;                              // who this connection belongs to
    private final List<Comment> received = new ArrayList<>();      // every comment delivered so far

    public ViewerConnection(String viewerId) {
        this.viewerId = viewerId; // store id
    }

    public void send(Comment comment) {
        received.add(comment); // record one comment as delivered
    }

    public void send(List<Comment> recentHistory) {
        received.addAll(recentHistory); // record a batch, used for join-time history
    }

    public List<Comment> getReceived() { return received; } // full delivery history getter
}

// In memory pub/sub broker: gateway shards subscribe to a stream's topic,
// and every publish is fanned out to every currently subscribed shard.
class PubSubBroker {
    private final Map<String, List<GatewayShard>> subscribersByTopic = new ConcurrentHashMap<>(); // topic -> subscribed shards

    public void subscribe(String topic, GatewayShard shard) {
        subscribersByTopic.computeIfAbsent(topic, k -> new ArrayList<>()).add(shard); // register this shard for the topic
    }

    public void publish(String topic, Comment comment) {
        List<GatewayShard> shards = subscribersByTopic.getOrDefault(topic, Collections.emptyList()); // every subscribed shard
        for (GatewayShard shard : shards) {
            shard.onFannedOutComment(comment.getStreamId(), comment); // deliver to each one
        }
    }
}

// Publishes accepted comments straight to the fan out layer.
class CommentQueueProducer {
    private final FanOutPublisher fanOutPublisher; // where accepted comments get published

    public CommentQueueProducer(FanOutPublisher fanOutPublisher) {
        this.fanOutPublisher = fanOutPublisher; // store the publisher
    }

    public void publish(String streamId, Comment comment) {
        fanOutPublisher.onCommentAccepted(comment); // hand off for fan out
    }
}

// Token bucket rate limiter, one bucket per user, refilled on a timer.
class RateLimiter {
    private final Map<String, Integer> tokens = new ConcurrentHashMap<>(); // userId -> tokens remaining
    private final int maxTokens;                                             // bucket capacity per user

    public RateLimiter(int maxTokens) {
        this.maxTokens = maxTokens; // store the per-user bucket capacity
    }

    // Called once per second per user by a background refill task.
    public void refill(String userId) {
        tokens.put(userId, maxTokens); // reset this user's bucket back to full
    }

    // Returns true if this comment is allowed, consuming one token if so.
    public boolean tryConsume(String userId) {
        int current = tokens.getOrDefault(userId, maxTokens); // this user's remaining tokens, full bucket if never seen before
        if (current <= 0) return false;                          // no tokens left, reject
        tokens.put(userId, current-1);                              // consume one token
        return true;                                                   // allowed
    }
}

// Comment API: validates, rate limits, then enqueues for downstream processing.
class CommentApiService {
    private final RateLimiter rateLimiter;             // gates how fast one user can post
    private final CommentQueueProducer queueProducer;    // hands accepted comments to the write path

    public CommentApiService(RateLimiter rateLimiter, CommentQueueProducer queueProducer) {
        this.rateLimiter = rateLimiter;       // store the rate limiter
        this.queueProducer = queueProducer;     // store the queue producer
    }

    public Comment postComment(String streamId, String userId, String text) {
        if (!rateLimiter.tryConsume(userId)) {                                     // this user is posting too fast
            throw new RateLimitExceededException("User " + userId + " is posting too fast");
        }
        Comment comment = new Comment(UUID.randomUUID().toString(), streamId, userId, text); // build the comment
        queueProducer.publish(streamId, comment); // ordered by streamId partition, hands off to the write path
        return comment; // hand back the accepted comment
    }
}

// Fan-out publisher: consumes accepted comments and pushes them to every
// gateway shard subscribed to that stream's channel.
class FanOutPublisher {
    private final PubSubBroker broker; // the pub/sub layer this publisher writes into

    public FanOutPublisher(PubSubBroker broker) {
        this.broker = broker; // store the broker
    }

    public void onCommentAccepted(Comment comment) {
        broker.publish("stream." + comment.getStreamId(), comment); // publish onto this stream's own channel
    }
}

// Gateway shard: holds live viewer connections and forwards fanned-out comments.
class GatewayShard {
    private final Map<String, List<ViewerConnection>> connectionsByStream = new ConcurrentHashMap<>(); // streamId -> connected viewers

    public void onViewerJoin(String streamId, ViewerConnection connection, List<Comment> recentHistory) {
        connectionsByStream.computeIfAbsent(streamId, k -> new CopyOnWriteArrayList<>()).add(connection); // register this viewer
        connection.send(recentHistory); // send recent history immediately on join
    }

    // Called by the pub/sub client whenever a new comment arrives for a subscribed stream.
    public void onFannedOutComment(String streamId, Comment comment) {
        List<ViewerConnection> viewers = connectionsByStream.getOrDefault(streamId, Collections.emptyList()); // every viewer on this stream
        for (ViewerConnection viewer : viewers) {
            viewer.send(comment); // push to every open socket for this stream
        }
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <map>
#include <memory>
#include <mutex>
#include <random>
#include <sstream>
#include <stdexcept>
#include <string>
#include <vector>

class Comment {
public:
    Comment(std::string commentId, std::string streamId, std::string userId, std::string text)
        : commentId_(std::move(commentId)), streamId_(std::move(streamId)), userId_(std::move(userId)), text_(std::move(text)) {}
    const std::string& getCommentId() const { return commentId_; }
    const std::string& getStreamId() const { return streamId_; }
    const std::string& getText() const { return text_; }

private:
    std::string commentId_, streamId_, userId_, text_;
};

class RateLimitExceededException : public std::runtime_error {
public:
    explicit RateLimitExceededException(const std::string& message) : std::runtime_error(message) {}
};

class ViewerConnection {
public:
    explicit ViewerConnection(std::string viewerId) : viewerId_(std::move(viewerId)) {}
    void send(const Comment& comment) { received_.push_back(comment); }
    void send(const std::vector<Comment>& recentHistory) {
        received_.insert(received_.end(), recentHistory.begin(), recentHistory.end());
    }
    const std::vector<Comment>& getReceived() const { return received_; }

private:
    std::string viewerId_;
    std::vector<Comment> received_;
};

class GatewayShard;

class PubSubBroker {
public:
    void subscribe(const std::string& topic, GatewayShard* shard) {
        std::lock_guard<std::mutex> lock(mutex_);
        subscribersByTopic_[topic].push_back(shard);
    }
    void publish(const std::string& topic, const Comment& comment);

private:
    std::map<std::string, std::vector<GatewayShard*>> subscribersByTopic_;
    std::mutex mutex_;
};

class FanOutPublisher {
public:
    explicit FanOutPublisher(PubSubBroker* broker) : broker_(broker) {}
    void onCommentAccepted(const Comment& comment) {
        broker_->publish("stream." + comment.getStreamId(), comment);
    }

private:
    PubSubBroker* broker_;
};

class CommentQueueProducer {
public:
    explicit CommentQueueProducer(FanOutPublisher* fanOutPublisher) : fanOutPublisher_(fanOutPublisher) {}
    void publish(const std::string&, const Comment& comment) { fanOutPublisher_->onCommentAccepted(comment); }

private:
    FanOutPublisher* fanOutPublisher_;
};

class RateLimiter {
public:
    explicit RateLimiter(int maxTokens) : maxTokens_(maxTokens) {}
    void refill(const std::string& userId) { tokens_[userId] = maxTokens_; }
    bool tryConsume(const std::string& userId) {
        int current = tokens_.count(userId) ? tokens_[userId] : maxTokens_;
        if (current <= 0) return false;
        tokens_[userId] = current - 1;
        return true;
    }

private:
    std::map<std::string, int> tokens_;
    int maxTokens_;
};

std::string randomId() {
    static std::mt19937_64 rng(std::random_device{}());
    std::ostringstream oss;
    oss << std::hex << rng();
    return oss.str();
}

class CommentApiService {
public:
    CommentApiService(RateLimiter* rateLimiter, CommentQueueProducer* queueProducer)
        : rateLimiter_(rateLimiter), queueProducer_(queueProducer) {}

    Comment postComment(const std::string& streamId, const std::string& userId, const std::string& text) {
        if (!rateLimiter_->tryConsume(userId)) {
            throw RateLimitExceededException("User " + userId + " is posting too fast");
        }
        Comment comment(randomId(), streamId, userId, text);
        queueProducer_->publish(streamId, comment);
        return comment;
    }

private:
    RateLimiter* rateLimiter_;
    CommentQueueProducer* queueProducer_;
};

class GatewayShard {
public:
    void onViewerJoin(const std::string& streamId, ViewerConnection* connection, const std::vector<Comment>& recentHistory) {
        connectionsByStream_[streamId].push_back(connection);
        connection->send(recentHistory);
    }
    void onFannedOutComment(const std::string& streamId, const Comment& comment) {
        auto it = connectionsByStream_.find(streamId);
        if (it == connectionsByStream_.end()) return;
        for (auto* viewer : it->second) viewer->send(comment);
    }

private:
    std::map<std::string, std::vector<ViewerConnection*>> connectionsByStream_;
};

void PubSubBroker::publish(const std::string& topic, const Comment& comment) {
    auto it = subscribersByTopic_.find(topic);
    if (it == subscribersByTopic_.end()) return;
    for (auto* shard : it->second) shard->onFannedOutComment(comment.getStreamId(), comment);
}

int main() {
    PubSubBroker broker;
    FanOutPublisher fanOutPublisher(&broker);
    CommentQueueProducer queueProducer(&fanOutPublisher);
    RateLimiter rateLimiter(3);
    CommentApiService commentApi(&rateLimiter, &queueProducer);

    GatewayShard gatewayShard;
    broker.subscribe("stream.streamA", &gatewayShard);

    ViewerConnection alice("alice");
    ViewerConnection bob("bob");
    gatewayShard.onViewerJoin("streamA", &alice, {});
    gatewayShard.onViewerJoin("streamA", &bob, {});

    commentApi.postComment("streamA", "carol", "This game is amazing!");
    commentApi.postComment("streamA", "carol", "What a goal!");
    commentApi.postComment("streamA", "carol", "Unbelievable finish!");

    std::cout << "Alice received " << alice.getReceived().size() << " comments\n";
    std::cout << "Bob received " << bob.getReceived().size() << " comments\n";
    for (auto& c : alice.getReceived()) std::cout << "Alice saw: " << c.getText() << "\n";

    try {
        commentApi.postComment("streamA", "carol", "One more!");
    } catch (const RateLimitExceededException& e) {
        std::cout << "Caught expected: " << e.what() << "\n";
    }
    return 0;
}

```

**python**

```python
import threading
import uuid
from typing import Dict, List


class Comment:
    def __init__(self, comment_id: str, stream_id: str, user_id: str, text: str):
        self._comment_id = comment_id
        self._stream_id = stream_id
        self._user_id = user_id
        self._text = text

    def get_comment_id(self) -> str: return self._comment_id
    def get_stream_id(self) -> str: return self._stream_id
    def get_text(self) -> str: return self._text


class RateLimitExceededException(Exception):
    pass


class ViewerConnection:
    def __init__(self, viewer_id: str):
        self._viewer_id = viewer_id
        self._received: List[Comment] = []

    def send(self, comment: Comment) -> None:
        self._received.append(comment)

    def send_history(self, recent_history: List[Comment]) -> None:
        self._received.extend(recent_history)

    def get_received(self) -> List[Comment]:
        return self._received


class PubSubBroker:
    def __init__(self):
        self._subscribers_by_topic: Dict[str, List["GatewayShard"]] = {}
        self._lock = threading.Lock()

    def subscribe(self, topic: str, shard: "GatewayShard") -> None:
        with self._lock:
            self._subscribers_by_topic.setdefault(topic, []).append(shard)

    def publish(self, topic: str, comment: Comment) -> None:
        shards = self._subscribers_by_topic.get(topic, [])
        for shard in shards:
            shard.on_fanned_out_comment(comment.get_stream_id(), comment)


class CommentQueueProducer:
    def __init__(self, fan_out_publisher: "FanOutPublisher"):
        self._fan_out_publisher = fan_out_publisher

    def publish(self, stream_id: str, comment: Comment) -> None:
        self._fan_out_publisher.on_comment_accepted(comment)


class RateLimiter:
    def __init__(self, max_tokens: int):
        self._tokens: Dict[str, int] = {}
        self._max_tokens = max_tokens

    def refill(self, user_id: str) -> None:
        self._tokens[user_id] = self._max_tokens

    def try_consume(self, user_id: str) -> bool:
        current = self._tokens.get(user_id, self._max_tokens)
        if current <= 0:
            return False
        self._tokens[user_id] = current - 1
        return True


class CommentApiService:
    def __init__(self, rate_limiter: RateLimiter, queue_producer: CommentQueueProducer):
        self._rate_limiter = rate_limiter
        self._queue_producer = queue_producer

    def post_comment(self, stream_id: str, user_id: str, text: str) -> Comment:
        if not self._rate_limiter.try_consume(user_id):
            raise RateLimitExceededException(f"User {user_id} is posting too fast")
        comment = Comment(str(uuid.uuid4()), stream_id, user_id, text)
        self._queue_producer.publish(stream_id, comment)
        return comment


class FanOutPublisher:
    def __init__(self, broker: PubSubBroker):
        self._broker = broker

    def on_comment_accepted(self, comment: Comment) -> None:
        self._broker.publish("stream." + comment.get_stream_id(), comment)


class GatewayShard:
    def __init__(self):
        self._connections_by_stream: Dict[str, List[ViewerConnection]] = {}

    def on_viewer_join(self, stream_id: str, connection: ViewerConnection, recent_history: List[Comment]) -> None:
        self._connections_by_stream.setdefault(stream_id, []).append(connection)
        connection.send_history(recent_history)

    def on_fanned_out_comment(self, stream_id: str, comment: Comment) -> None:
        viewers = self._connections_by_stream.get(stream_id, [])
        for viewer in viewers:
            viewer.send(comment)


if __name__ == "__main__":
    broker = PubSubBroker()
    fan_out_publisher = FanOutPublisher(broker)
    queue_producer = CommentQueueProducer(fan_out_publisher)
    rate_limiter = RateLimiter(3)
    comment_api = CommentApiService(rate_limiter, queue_producer)

    gateway_shard = GatewayShard()
    broker.subscribe("stream.streamA", gateway_shard)

    alice = ViewerConnection("alice")
    bob = ViewerConnection("bob")
    gateway_shard.on_viewer_join("streamA", alice, [])
    gateway_shard.on_viewer_join("streamA", bob, [])

    comment_api.post_comment("streamA", "carol", "This game is amazing!")
    comment_api.post_comment("streamA", "carol", "What a goal!")
    comment_api.post_comment("streamA", "carol", "Unbelievable finish!")

    print(f"Alice received {len(alice.get_received())} comments")
    print(f"Bob received {len(bob.get_received())} comments")
    for c in alice.get_received():
        print(f"Alice saw: {c.get_text()}")

    try:
        comment_api.post_comment("streamA", "carol", "One more!")
    except RateLimitExceededException as e:
        print(f"Caught expected: {e}")

```

```java
import java.util.*;
import java.util.concurrent.*;

// One comment posted to a live stream.
class Comment {
    private final String commentId;
    private final String streamId;
    private final String userId;
    private final String text;

    public Comment(String commentId, String streamId, String userId, String text) {
        this.commentId = commentId; // store id
        this.streamId = streamId;     // store which stream this belongs to
        this.userId = userId;           // store who posted it
        this.text = text;                 // store the comment text
    }

    public String getCommentId() { return commentId; } // id getter
    public String getStreamId() { return streamId; }       // stream getter
    public String getText() { return text; }                 // text getter
}

// Thrown when a user posts faster than their rate limit allows.
class RateLimitExceededException extends RuntimeException {
    public RateLimitExceededException(String message) { super(message); }
}

// A single viewer's open connection, capturing what has actually been
// pushed to it so this demo can verify fan-out reached every viewer.
class ViewerConnection {
    private final String viewerId;                              // who this connection belongs to
    private final List<Comment> received = new ArrayList<>();      // every comment delivered so far

    public ViewerConnection(String viewerId) {
        this.viewerId = viewerId; // store id
    }

    public void send(Comment comment) {
        received.add(comment); // record one comment as delivered
    }

    public void send(List<Comment> recentHistory) {
        received.addAll(recentHistory); // record a batch, used for join-time history
    }

    public List<Comment> getReceived() { return received; } // full delivery history getter
}

// In memory pub/sub broker: gateway shards subscribe to a stream's topic,
// and every publish is fanned out to every currently subscribed shard.
class PubSubBroker {
    private final Map<String, List<GatewayShard>> subscribersByTopic = new ConcurrentHashMap<>(); // topic -> subscribed shards

    public void subscribe(String topic, GatewayShard shard) {
        subscribersByTopic.computeIfAbsent(topic, k -> new ArrayList<>()).add(shard); // register this shard for the topic
    }

    public void publish(String topic, Comment comment) {
        List<GatewayShard> shards = subscribersByTopic.getOrDefault(topic, Collections.emptyList()); // every subscribed shard
        for (GatewayShard shard : shards) {
            shard.onFannedOutComment(comment.getStreamId(), comment); // deliver to each one
        }
    }
}

// Publishes accepted comments straight to the fan out layer.
class CommentQueueProducer {
    private final FanOutPublisher fanOutPublisher; // where accepted comments get published

    public CommentQueueProducer(FanOutPublisher fanOutPublisher) {
        this.fanOutPublisher = fanOutPublisher; // store the publisher
    }

    public void publish(String streamId, Comment comment) {
        fanOutPublisher.onCommentAccepted(comment); // hand off for fan out
    }
}

// Token bucket rate limiter, one bucket per user, refilled on a timer.
class RateLimiter {
    private final Map<String, Integer> tokens = new ConcurrentHashMap<>(); // userId -> tokens remaining
    private final int maxTokens;                                             // bucket capacity per user

    public RateLimiter(int maxTokens) {
        this.maxTokens = maxTokens; // store the per-user bucket capacity
    }

    // Called once per second per user by a background refill task.
    public void refill(String userId) {
        tokens.put(userId, maxTokens); // reset this user's bucket back to full
    }

    // Returns true if this comment is allowed, consuming one token if so.
    public boolean tryConsume(String userId) {
        int current = tokens.getOrDefault(userId, maxTokens); // this user's remaining tokens, full bucket if never seen before
        if (current <= 0) return false;                          // no tokens left, reject
        tokens.put(userId, current-1);                              // consume one token
        return true;                                                   // allowed
    }
}

// Comment API: validates, rate limits, then enqueues for downstream processing.
class CommentApiService {
    private final RateLimiter rateLimiter;             // gates how fast one user can post
    private final CommentQueueProducer queueProducer;    // hands accepted comments to the write path

    public CommentApiService(RateLimiter rateLimiter, CommentQueueProducer queueProducer) {
        this.rateLimiter = rateLimiter;       // store the rate limiter
        this.queueProducer = queueProducer;     // store the queue producer
    }

    public Comment postComment(String streamId, String userId, String text) {
        if (!rateLimiter.tryConsume(userId)) {                                     // this user is posting too fast
            throw new RateLimitExceededException("User " + userId + " is posting too fast");
        }
        Comment comment = new Comment(UUID.randomUUID().toString(), streamId, userId, text); // build the comment
        queueProducer.publish(streamId, comment); // ordered by streamId partition, hands off to the write path
        return comment; // hand back the accepted comment
    }
}

// Fan-out publisher: consumes accepted comments and pushes them to every
// gateway shard subscribed to that stream's channel.
class FanOutPublisher {
    private final PubSubBroker broker; // the pub/sub layer this publisher writes into

    public FanOutPublisher(PubSubBroker broker) {
        this.broker = broker; // store the broker
    }

    public void onCommentAccepted(Comment comment) {
        broker.publish("stream." + comment.getStreamId(), comment); // publish onto this stream's own channel
    }
}

// Gateway shard: holds live viewer connections and forwards fanned-out comments.
class GatewayShard {
    private final Map<String, List<ViewerConnection>> connectionsByStream = new ConcurrentHashMap<>(); // streamId -> connected viewers

    public void onViewerJoin(String streamId, ViewerConnection connection, List<Comment> recentHistory) {
        connectionsByStream.computeIfAbsent(streamId, k -> new CopyOnWriteArrayList<>()).add(connection); // register this viewer
        connection.send(recentHistory); // send recent history immediately on join
    }

    // Called by the pub/sub client whenever a new comment arrives for a subscribed stream.
    public void onFannedOutComment(String streamId, Comment comment) {
        List<ViewerConnection> viewers = connectionsByStream.getOrDefault(streamId, Collections.emptyList()); // every viewer on this stream
        for (ViewerConnection viewer : viewers) {
            viewer.send(comment); // push to every open socket for this stream
        }
    }
}

public class Main {
    public static void main(String[] args) {
        PubSubBroker broker = new PubSubBroker();                                  // the fan out layer
        FanOutPublisher fanOutPublisher = new FanOutPublisher(broker);                // publishes accepted comments to it
        CommentQueueProducer queueProducer = new CommentQueueProducer(fanOutPublisher); // stands in for the write queue
        RateLimiter rateLimiter = new RateLimiter(3);                                    // allow 3 comments before throttling
        CommentApiService commentApi = new CommentApiService(rateLimiter, queueProducer);  // the write path entry point

        GatewayShard gatewayShard = new GatewayShard();      // one shard holding this stream's viewers
        broker.subscribe("stream.streamA", gatewayShard);       // subscribe it to streamA's fan out channel

        ViewerConnection alice = new ViewerConnection("alice");   // first connected viewer
        ViewerConnection bob = new ViewerConnection("bob");          // second connected viewer
        gatewayShard.onViewerJoin("streamA", alice, Collections.emptyList()); // alice joins with no prior history
        gatewayShard.onViewerJoin("streamA", bob, Collections.emptyList());      // bob joins with no prior history

        commentApi.postComment("streamA", "carol", "This game is amazing!");  // 1st comment, within limit
        commentApi.postComment("streamA", "carol", "What a goal!");             // 2nd comment, within limit
        commentApi.postComment("streamA", "carol", "Unbelievable finish!");        // 3rd comment, exactly at limit

        System.out.println("Alice received " + alice.getReceived().size() + " comments"); // confirm fan out reached alice
        System.out.println("Bob received " + bob.getReceived().size() + " comments");        // confirm fan out reached bob too
        for (Comment c : alice.getReceived()) {
            System.out.println("Alice saw: " + c.getText()); // print each comment alice actually received
        }

        try {
            commentApi.postComment("streamA", "carol", "One more!"); // 4th comment, exceeds the limit of 3
        } catch (RateLimitExceededException e) {
            System.out.println("Caught expected: " + e.getMessage()); // confirm the rate limiter correctly rejected it
        }
    }
}
```

---

## Deliverables Recap

- Architecture: a write path (rate limit, queue, persist, moderate) and a read path (gateway shards subscribed through a hierarchical fan-out layer), meeting only at the fan-out step.
- Capacity: ten million daily viewers, a single viral stream peaking near a million concurrent connections, and a fan-out amplification factor that matters far more than the raw write rate.
- Database: a wide-column store partitioned by stream id, clustered by time, with a bounded retention window.
- End-to-end workflows: comment write and viewer join, both traced as sequence diagrams.
- Scaling: connection-count-driven gateway scaling, with viral streams deliberately split across extra shards by a secondary hash.
- Trade-offs: eventual consistency and approximate counts over strict guarantees, and sampling over completeness under extreme load.
- Production considerations: connection-draining rolling deploys and careful canarying of the fan-out layer specifically.
