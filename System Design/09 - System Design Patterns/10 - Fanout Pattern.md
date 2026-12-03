# Fanout Pattern

Difficulty: **Medium** · Plan: algorithmxlr8+ · By Himanshu Singour

> Broadcast one event to many consumers efficiently using queues or precomputed timelines.

Source: https://algorithmxlr8.io/system-design/interview-pattern/fanout-pattern

## 1. What is the Fanout Pattern?

**Fanout means one event must reach many consumers.** One tweet reaching fifty million follower feeds, or one order triggering email, invoicing, analytics, and inventory: same shape, wildly different scales.

![One event fanning out to many independent consumers, whether they are internal services or millions of user feeds](images/fanout-pattern/1785234840845-478821203.png)

> **One line definition:** broadcast one event to N consumers efficiently, using pub/sub for services and write time or read time fanout for user feeds.

This pattern shows up constantly in interviews specifically because it exposes a real, unavoidable tension: **the same design decision (push vs pull) looks completely different depending on scale.** A solution that is obviously correct at 1,000 followers is obviously wrong at 50 million.

#### 1.1 The two shapes of this problem

It helps to keep two distinct shapes separate in your head from the start: service fanout, where a fixed, small number of known services must react to an event, and user fanout, where an unbounded, unpredictable number of user feeds must be updated. They look similar on the surface but call for very different solutions, pub/sub topics for the former, push/pull hybrid strategies for the latter.

The core tension in every fanout design is when the fanout work happens: doing it upfront at write time makes reads instant but write time expensive and proportional to audience size; doing it at read time keeps writes cheap but makes every read reconstruct the result on demand.

---

## 2. The Naive Way: Direct Calls

![Calling every consumer directly and synchronously blocks on the slowest consumer and fails the whole request if any one of them is down](images/fanout-pattern/1785234843367-329177088.png)

- The producer must know every consumer, and be updated when one is added.
- The request is as slow as the slowest consumer, and fails if any consumer is down.
- Works for exactly one consumer. Falls apart at three.

#### 2.1 Why this matters even for internal systems

This is not just a public-facing feed problem. The same direct-call anti-pattern shows up internally: an order service directly calling email, invoicing, and analytics services one by one is the exact same mistake, just at a smaller fanout factor. The fix (pub/sub) is identical regardless of whether you are fanning out to 3 internal services or 50 million external followers.

---

## 3. Fanout Between Services: Pub/Sub

**The producer publishes one event to a topic and walks away.** Each consumer gets its own queue subscribed to the topic, and processes at its own pace.

![A producer publishes once to a topic; each consumer has its own queue and processes independently, decoupled from the producer and from each other](images/fanout-pattern/1785234845155-566120236.png)

- **Decoupled:** producers know nothing about consumers; add a consumer by adding a subscription.
- **Independent failure:** a slow invoice service delays only its own queue, not emails.
- **Durable:** queues hold events until consumers catch up.

> **Delivery is at least once**
> 
> Queues redeliver on timeout or crash, so every consumer must be idempotent: record processed event ids and skip repeats. Assume every event can arrive twice, and duplicates become harmless.

#### 3.1 Consumer groups: scaling the consumer side

When one consumer service cannot keep up with the volume of a topic alone, most pub/sub systems (Kafka especially) let you run **multiple instances of the same consumer as a group**, automatically splitting the topic partitions across them. Each event is still processed exactly once by the group as a whole, but throughput scales with the number of consumer instances.

#### 3.2 Ordering guarantees within fanout

A common requirement: events for the same entity (like one order) must be processed in the order they happened, even though the system processes millions of different orders in parallel. The fix is **partitioning by entity id**: all events for order #4021 always land on the same partition, so that partition consumer sees them strictly in order, while different orders are processed independently and in parallel across other partitions.

```javascript
// producer: partition key ensures ordering per entity
producer.send({
  topic: 'order-events',
  key: orderId,          // same order always -> same partition
  value: JSON.stringify(event),
});
```

#### 3.3 At-most-once vs at-least-once vs exactly-once

- At-most-once: fire and forget, an event can be lost if the consumer crashes before processing, rarely acceptable
- At-least-once: the standard for pub/sub, guarantees delivery but may deliver duplicates, requires idempotent consumers
- Exactly-once: theoretically ideal, practically expensive and complex to guarantee end to end; most systems achieve the same effect more cheaply via at-least-once plus idempotency

The publisher does not need to know how many subscribers exist or what any of them do with the event, which is what makes pub/sub the standard way to fan work out across independently-owned services without coupling them together.

---

## 4. Fanout to Users: The Feed Problem

The famous version of fanout: **social feeds.** When someone posts, how do millions of followers see it? Two opposite strategies exist, and the real answer combines them.

![Push fanout writes the post into every follower feed at write time for instant reads; pull fanout stores the post once and merges feeds at read time](images/fanout-pattern/1785234847163-827778946.png)

#### 4.1 Fanout on write (push)

- When a user posts, a background job inserts the post id into **every follower feed list** (usually a Redis list per user).
- **Reads are trivial:** a feed is one list lookup. Perfect for read heavy social apps.
- **The catch:** a celebrity with 50M followers means 50M writes for one post.

#### 4.2 Fanout on read (pull)

- The post is stored once. When a reader opens their feed, the system fetches recent posts from everyone they follow and merges them.
- **Writes are trivial**, but every feed read does the merging work.
- Fine for small follow counts; painful when users follow thousands.

#### 4.3 The numbers that make this real

If a fanout worker can insert into 100,000 feed lists per second, pushing one post to 50 million followers takes roughly **500 seconds, over 8 minutes**, just for that one post. And celebrities post often, and there are many celebrities. This is not a theoretical edge case, it is the exact reason Twitter famously built its "celebrity problem" handling into the core architecture rather than treating it as an afterthought.

#### 4.4 Storage cost of fanout on write

Fanout on write has a storage cost worth naming: if a user follows 500 accounts and each posts occasionally, their feed list itself becomes a real piece of storage, multiplied across every single user in the system. This is one more reason celebrities are excluded: pushing their posts into millions of feed lists would multiply storage costs enormously for content that read-time merging can serve just as well.

This is often called the celebrity problem: a single post from an account with millions of followers would otherwise trigger millions of individual write operations at the moment it is posted, all before the poster even sees their own post confirmed.

---

## 5. The Real Answer: Hybrid Fanout

![Hybrid fanout: normal users get pushed to their feed instantly, celebrities above the follower threshold are excluded and merged in live at read time](images/fanout-pattern/1785234849034-369171156.png)

1. Normal users (few followers): **fanout on write.** Cheap pushes, instant reads.
2. Celebrities (above a follower threshold): **fanout on read.** Their posts are stored once.
3. A reader feed = their precomputed list + a merge of the few celebrities they follow.

> **This hybrid is the textbook answer for Twitter style feeds**, and naming the celebrity threshold is exactly what interviewers listen for.

#### 5.1 Choosing the threshold

The threshold itself is a tuning parameter, not a fixed law. Twitter historically used a threshold in the tens of thousands of followers. **Below the threshold: fanout on write.** Above it: skip the push entirely and rely on read-time merging.

#### 5.2 The read-time merge in detail

1. Fetch the user own precomputed feed list (fast, already contains posts from normal accounts they follow).
2. Fetch recent posts from the small number of celebrities they follow (a direct, live query, since celebrities are few).
3. Merge both lists by timestamp and return the combined, sorted result.
4. This merge step is cheap specifically because the celebrity list is small, the expensive many-to-many fanout was avoided entirely for exactly the accounts that would have made it expensive.

#### 5.3 A subtlety: no backfill needed

When someone newly follows a celebrity, you do **not** need to retroactively insert that celebrity entire post history into the new follower feed list. Since celebrity posts are always fetched live at read time (never pushed), the new follower simply starts seeing their posts merged in from that point forward, with zero backfill work required.

#### 5.4 A simplified implementation sketch

```javascript
async function onNewPost(post, author) {
  const followerCount = await getFollowerCount(author.id);
  if (followerCount < CELEBRITY_THRESHOLD) {
    await enqueueFanoutJob(post, author);   // push to all follower feeds
  } else {
    await markAsCelebrityPost(post, author); // no push, read-time merge picks it up
  }
}
```

> **Why hybrid wins**
> 
> Most large-scale feed systems (Twitter, Instagram) use this exact split: push for the overwhelming majority of users, pull for the small set of accounts whose write-time fanout would otherwise be disproportionately expensive.

---

## 6. Absorbing the Burst: Queues and Backpressure

![A durable queue absorbs a burst of fanout jobs so workers can drain it in batches at a steady, checkpointed rate instead of falling over](images/fanout-pattern/1785234852546-317288025.png)

- Fanout work always goes through a **durable queue**: the post request returns instantly, workers do the N writes asynchronously.
- **Batch:** insert into thousands of feeds per operation, not one at a time.
- **Monitor queue lag:** growing lag = scale out workers. Lag is THE health metric of a fanout system.
- **Retries with idempotency:** re-running a fanout job must not duplicate posts in feeds.

#### 6.1 Handling partial failures

A fanout job pushing to millions of feeds can crash partway through. **The fix mirrors every other reliability pattern in this course:** checkpoint progress so a retry resumes rather than restarting from zero, and make the feed insertion itself idempotent (inserting the same post id twice into a feed is a no-op) so a partial retry never causes duplicate entries.

#### 6.2 Monitoring: the health metric that actually matters

The single most important dashboard for any fanout system is **queue lag over time**: is the queue depth growing, shrinking, or stable? Growing lag means fanout is falling behind real-time and users will notice delayed feeds; this is the trigger to scale out workers before it becomes visible to users.

#### 6.3 Priority within the fanout queue

- Not all fanout jobs are equally urgent: a direct reply notification usually matters more to deliver quickly than a general feed update
- Some systems run separate queues per priority tier, so a burst of low-priority fanout work never delays high-priority, time-sensitive notifications
- This is the same load shedding and prioritization principle from the Handling Traffic Spikes pattern, applied specifically inside the fanout pipeline

Backpressure signals (a queue reporting it is falling behind) should feed back into upstream rate limiting or load shedding decisions, rather than letting the queue grow unbounded until it runs out of memory or disk.

---

## 7. Choosing Your Fanout

![Decision tree for picking a fanout strategy: pub/sub for a handful of known services, hybrid push/pull for millions of feeds split by a follower threshold, per-device collapsed queues for notifications](images/fanout-pattern/1785234855403-98316799.png)

- **A handful of known consumers (services):** pub/sub topic, one queue per consumer.
- **Millions of consumers (feeds, notifications):** write time fanout for most, read time for the huge accounts.
- **Notifications to devices:** same hybrid thinking, with per device queues and collapse keys for spammy events.

#### 7.1 A related use case: notification fanout

Notification fanout has its own twist worth naming: **a burst of related events should collapse into one notification**, not flood the user with a hundred separate pushes. If your post gets 100 likes in one minute, the system should batch and collapse them into "John and 99 others liked your post," delivered as a single push notification, rather than 100 individual ones.

#### 7.2 How real systems actually do this

- **Twitter/X:** the canonical hybrid fanout, push for regular accounts, pull-and-merge for high-follower accounts.
- **Discord:** only fans out messages to members who are currently online and have that server open, offline members simply query on next login rather than receiving a push they cannot see anyway.
- **Slack:** fanout is scoped to workspace membership, and heavily leverages WebSocket connections (see the Realtime Updates pattern) rather than polling, since most active Slack usage is a long-lived open tab.

> **The common thread**
> 
> Every real system tunes the basic push-vs-pull decision to its own specific traffic shape. There is no universal fanout architecture, only the hybrid principle applied with different thresholds and different signals (follower count, online status, workspace membership).

#### 7.3 A quick self-check

- Is this a fixed, known set of consumers reacting to an event? Use pub/sub topics.
- Is this an unbounded, growing set of user feeds? Consider the hybrid push/pull approach.
- Does the number of recipients vary by orders of magnitude between users? That variance itself is the signal to introduce a threshold.

- **Small, uniform audience sizes:** push (fanout-on-write) alone is usually simplest and fast enough.
- **A few accounts with huge audiences:** hybrid fanout, pulling just for those outliers, avoids the write-time cost blowing up.
- **Unpredictable, highly skewed audience sizes:** pull (fanout-on-read) keeps writes cheap at the cost of slower reads.

---

## 8. How to Answer This in an Interview

1. Recognise which fanout it is: services reacting to events, or users receiving content.
2. For services: pub/sub, one queue per consumer, idempotent handlers.
3. For feeds: explain push vs pull, then give the hybrid with a celebrity threshold.
4. Always add the queue: post returns fast, workers fan out asynchronously in batches.
5. Close with queue lag monitoring and idempotent retries.

#### Common follow-up: "What if fanout falls behind during a huge spike?"

1. The queue absorbs the burst (section 6), so nothing is lost, delivery is just delayed.
2. Scale out fanout workers horizontally in response to growing queue lag.
3. For extreme spikes, consider temporarily raising the celebrity threshold, treating more accounts as pull-based until the spike subsides, trading a bit of read latency for write relief.

Fanout is fundamentally about picking WHERE you pay the computational cost: at write time (fast reads, expensive writes) or at read time (cheap writes, more work per read). Every technique in this topic is a variation on choosing that tradeoff deliberately instead of by accident.

- Batch fanout writes rather than inserting one at a time, for meaningfully better throughput
- Track queue lag as your primary health signal, not just error rates
- Idempotent inserts mean retries after partial failure are always safe

## 9. Key Takeaways

![Push trades expensive writes for fast reads, pull trades cheap writes for slower reads, and hybrid combines both to get the best of each](images/fanout-pattern/1785234857948-750643794.png)

- Fanout = one event to N consumers; the design changes with N.
- Direct calls couple and break; pub/sub decouples services cleanly.
- Fanout on write: pay at post time, instant reads, breaks for celebrities.
- Fanout on read: store once, pay per read, breaks for heavy followers.
- Hybrid with a follower threshold is the production answer for feeds.
- Durable queues absorb bursts; batching and lag monitoring keep it healthy.
- At least once delivery means idempotent consumers, always.

1. Identify whether this is a service-to-service fanout (use pub/sub) or a user-facing feed fanout (consider push vs pull)
2. For feeds, pick a follower count threshold that separates normal accounts from high-fanout accounts
3. Push for the common case, pull-and-merge for the exceptional case, this hybrid is the production standard
4. Always put fanout work behind a durable queue so bursts do not overwhelm the system directly
5. Make every fanout operation idempotent so partial failures can retry safely
