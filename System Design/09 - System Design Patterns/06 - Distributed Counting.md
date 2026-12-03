# Distributed Counting

Difficulty: **Easy** · Plan: algorithmxlr8+ · By Himanshu Singour

> Count events accurately across distributed nodes without creating hotspot contention.

Source: https://algorithmxlr8.io/system-design/interview-pattern/distributed-counting

It is Friday evening and you are the newest engineer on a fast growing video app. Your manager drops by your desk with a smile and says, "Easy first task. Show people how many times each video has been watched. Just a view count." You nod. It is a number. How hard could a number possibly be?

You add a column called views to the videos table. On every play, you add one to it. On the page, you read it and show it. You test it, it works, you ship it, and you go home feeling great.

For a whole week, life is perfect. The number goes up, everyone is happy, and you quietly think system design is overrated.

Then, on a Saturday night, one creator posts a video that catches fire. Thousands of people hit play every second. That innocent little view count is now being updated thousands of times per second, all on the same row, and your database begins to choke. Pages slow down. Other features start failing. Your phone lights up.

Welcome to the world of **distributed counting**: one of the most deceptively deep problems in all of system design. It looks like a beginner task and it hides a genuinely hard scaling challenge.

> **What you will learn.** By the end of this lesson you will understand why counting breaks at scale and every practical technique to fix it, from a simple database counter all the way to sharded counters, approximate counting, and streaming pipelines. We will go slow, use plenty of examples, and keep it simple.

---

## 1. What is a counter, really?

Before we solve the problem, let us be crystal clear about what a counter is, because they are hiding everywhere in the products you use every day.

A counter is simply a number that your system increases (and sometimes decreases) in response to events. Every time something happens, the number moves. That is it.

Here are counters you already know well:

- **Video views**: add one every time someone watches.
- **Likes and reactions**: add one on like, subtract one on unlike.
- **Followers and subscribers**: add one on follow, subtract one on unfollow.
- **Retweets, shares, and reposts**: add one each time content is shared.
- **Product page visits**: add one every time a shopper opens a product.
- **Cart and inventory counts**: how many items are left in stock.
- **Rate limit counters**: how many requests a user made in the last minute.
- **Analytics metrics**: signups today, orders this hour, errors this minute.

They all look different on the surface, but underneath they share one exact shape: **a lot of events all trying to change one number**. That shared shape is the whole reason this topic exists.

> **The big picture.** Whenever you see a number in a product that goes up as people do things, a counter is running behind it. Learning to count well means learning to build a huge slice of real products.

---

## 2. On one small machine, counting is trivial

Let us start where it is easy, because understanding the easy case makes the hard case obvious.

If your app is small and runs on a single server with a single database, a counter is genuinely a one line problem. You keep the number in a row and add to it when something happens.

#### SQL

```sql
UPDATE videos SET views = views + 1 WHERE id = 123;
```

#### Java

```java
String sql = "UPDATE videos SET views = views + 1 WHERE id = ?";
try (PreparedStatement stmt = connection.prepareStatement(sql)) {
    stmt.setInt(1, 123);
    stmt.executeUpdate();
}
```

#### C++

```cpp
pqxx::work txn(conn);
txn.exec_params("UPDATE videos SET views = views + 1 WHERE id = $1", 123);
txn.commit();
```

#### Python

```python
cursor.execute("UPDATE videos SET views = views + 1 WHERE id = %s", (123,))
connection.commit()
```

This is correct and simple. The database makes sure that even if two updates arrive close together, they do not clobber each other, so you never lose a count. You can read the exact number any time with a plain select.

For a small blog, an internal tool, or any counter that is touched a few times a second, this is the right answer and you should not build anything more complicated. Reaching for a fancy solution here would be a mistake.

> **A rule worth remembering.** Never solve a scale problem you do not have yet. A plain database counter is perfect until a single counter starts taking heavy traffic. Start simple, then upgrade only when the numbers force you to.

So if it is this easy, where does it all go wrong? The answer is one phrase you will hear again and again: **the hot key**.

---

## 3. Why counting breaks at scale

The problem is never the number itself. Numbers are tiny. The problem is that every single increment wants to touch the **same row, at the same time**.

> **A simple analogy: one cashier line**
> 
> Imagine a huge supermarket that, no matter how many shoppers arrive, has exactly one checkout counter open. On a quiet day, nobody notices. On a busy day, a thousand shoppers form a single enormous line behind that one till. The cashier is not slow, there is just no way to serve a thousand people through one lane at once.
> 
> Your hot counter is that single checkout lane. The database is the cashier. Every increment is a shopper. When a video goes viral, a thousand shoppers a second all queue behind the same till.

#### What the database actually does

When you run "views = views + 1", the database cannot let two updates change the same row at the exact same instant, or one would overwrite the other and you would lose a count. So it uses a **lock**. Each update briefly locks the row, makes its change, then releases the lock for the next one.

With light traffic, this lock is held for such a tiny moment that nobody waits. With heavy traffic on one row, thousands of updates line up for that same lock, and each one waits its turn. The waiting is the problem.

#### The symptoms you will see

- **Lock contention**: every increment fights for the same row lock, so writes queue up behind each other and slow to a crawl.
- **A hot shard**: that one row lives on one machine, so all the load slams a single node while your other database servers sit almost idle.
- **Write amplification**: each tiny plus one can trigger a disk write, a copy to replicas, and an index update. Small change, surprising cost, multiplied by millions.
- **Blast radius**: the overloaded database is shared, so slow counter writes drag down unrelated queries too. One hot video can hurt your whole app.
- **No easy fix by adding machines**: you cannot split a single row across many servers, so throwing hardware at it does not help.

> **The one idea to hold onto.** The heart of distributed counting is a single point of very high write contention. Every technique in this lesson is really just a different way to spread that contention out, or to avoid it entirely.

Now that we know the enemy, let us defeat it one approach at a time, from simplest to most powerful. Each approach fixes a weakness of the one before it.

---

## 4. Approach 1: The plain database counter

We already met this one, but let us treat it seriously as our baseline, because knowing exactly when it works and when it fails is half the skill.

#### How it works

One row holds the count. Every event runs an update that adds one. Reads are a simple select. Nothing is cached, nothing is split.

#### SQL

```sql
-- increment on every view
UPDATE videos SET views = views + 1 WHERE id = 123;

-- read the exact count any time
SELECT views FROM videos WHERE id = 123;
```

#### Java

```java
// increment on every view
try (PreparedStatement update = connection.prepareStatement(
        "UPDATE videos SET views = views + 1 WHERE id = ?")) {
    update.setInt(1, 123);
    update.executeUpdate();
}

// read the exact count any time
try (PreparedStatement select = connection.prepareStatement(
        "SELECT views FROM videos WHERE id = ?")) {
    select.setInt(1, 123);
    ResultSet rs = select.executeQuery();
    if (rs.next()) {
        int views = rs.getInt("views");
    }
}
```

#### C++

```cpp
// increment on every view
pqxx::work update(conn);
update.exec_params("UPDATE videos SET views = views + 1 WHERE id = $1", 123);
update.commit();

// read the exact count any time
pqxx::work read(conn);
pqxx::result r = read.exec_params("SELECT views FROM videos WHERE id = $1", 123);
int views = r[0]["views"].as<int>();
```

#### Python

```python
# increment on every view
cursor.execute("UPDATE videos SET views = views + 1 WHERE id = %s", (123,))
connection.commit()

# read the exact count any time
cursor.execute("SELECT views FROM videos WHERE id = %s", (123,))
views = cursor.fetchone()[0]
```

#### What is great about it

- **Exact**: the number is always precisely correct.
- **Simple**: no extra systems, no moving parts, easy to reason about.
- **Instant reads**: the current value is right there in the row.
- **Durable**: once the database confirms the write, the count is safely stored.

#### Where it breaks

It falls apart the moment a single counter takes heavy concurrent writes. The row lock turns thousands of parallel increments into a slow single file line. Your write latency climbs, the database strains, and the pain spreads to everything sharing that database.

> **When to use it.** Use the plain database counter when writes to any single counter stay low, for example comments on a normal post or views on a small site. Only move on when you genuinely have a hot counter. Most counters in most apps never outgrow this.

---

## 5. Approach 2: Count in a fast cache, then flush

The first real upgrade is a small but powerful idea: stop touching the slow, durable database on every single event. Instead, count in a blazing fast in memory store, and save the total to the database only once in a while.

> **A simple analogy: the bar tab**
> 
> When you order several drinks at a bar, the bartender does not run to the bank to process a payment after each drink. That would be absurdly slow. Instead they keep a running tab and you settle up once at the end. The tab is the fast cache. Settling up is the flush to the database.

#### How it works

A tool like Redis keeps the count in memory. Redis has a built in increment command that is extremely fast and safe under heavy concurrency:

#### Redis CLI

```bash
INCR video:123:views
```

#### Java

```java
Jedis redis = new Jedis("localhost");
long views = redis.incr("video:123:views");
```

#### C++

```cpp
sw::redis::Redis redis("tcp://127.0.0.1:6379");
long long views = redis.incr("video:123:views");
```

#### Python

```python
r = redis.Redis(host="localhost", port=6379)
views = r.incr("video:123:views")
```

Every view just bumps this in memory number. Because memory is thousands of times faster than disk, Redis happily absorbs a flood of increments that would have crushed the database. Then a background job runs every few seconds and writes the current total back to the database in a single update.

#### Java

```java
// background job, runs every few seconds
String current = jedis.get("video:123:views");
try (PreparedStatement stmt = connection.prepareStatement(
        "UPDATE videos SET views = ? WHERE id = ?")) {
    stmt.setString(1, current);
    stmt.setInt(2, 123);
    stmt.executeUpdate();
}
```

#### C++

```cpp
// background job, runs every few seconds
auto current = redis.get("video:123:views");
pqxx::work txn(conn);
txn.exec_params("UPDATE videos SET views = $1 WHERE id = $2", *current, 123);
txn.commit();
```

#### Python

```python
# background job, runs every few seconds
current = redis_client.get("video:123:views")
cursor.execute("UPDATE videos SET views = %s WHERE id = %s", (current, 123))
connection.commit()
```

Notice what changed: the database used to see thousands of writes per second, and now it sees one write every few seconds. That is a massive reduction in load, and reads can be served straight from the fast cache too.

#### The honest tradeoff

You gain enormous write relief and fast reads. In exchange, you accept a small risk: if the cache crashes after some increments but before the next flush, those few increments can be lost, and the count can drift a tiny bit.

- **Huge write relief**: the database sees a trickle instead of a firehose.
- **Fast reads**: the live count is served from memory.
- **Small durability risk**: a crash between flushes can lose the most recent counts.
- **Slight staleness**: the database value lags the true value by one flush interval.

> **Is losing counts ok?.** For a view count or a like count, losing a handful of increments during a rare crash is completely acceptable. Nobody will ever notice if a video shows 1,000,204 instead of 1,000,211. Perfect accuracy is often simply not worth the cost.

This pattern alone carries most apps very far. But there is still one weak spot: even a single Redis key can become a hot key at the very top end of scale. When one key is too hot, we need the next idea.

---

## 6. Approach 3: Sharded counters

This is the single most important technique in distributed counting, so we will take our time with it. It is the classic answer to a hot key, and once you understand it you will see it everywhere.

#### The core idea

Stop treating the count as one number. Split it into many smaller numbers, often called **shards** or **buckets**. Each increment adds to just one randomly chosen bucket. The true total is simply the sum of all the buckets, added up only when someone actually reads the count.

> **Back to the supermarket**
> 
> Remember the single checkout lane drowning under a thousand shoppers? The obvious real world fix is to open more lanes. Twenty lanes each serve a twentieth of the crowd, and the queues vanish. At the end of the day, the manager adds up the totals from all twenty tills to get the grand total.
> 
> Sharded counters do exactly this. Instead of one hot counter, you keep, say, twenty counters. Each increment walks up to a random lane. To read the total, you sum the twenty lanes.

#### The write path

On every event, pick a random bucket number and increment only that bucket:

#### Java

```java
// there are N buckets, for example N = 20
int n = 20;
int bucket = ThreadLocalRandom.current().nextInt(n);   // choose a lane at random
jedis.incr("video:123:views:" + bucket);                // increment only that lane
```

#### C++

```cpp
// there are N buckets, for example N = 20
int n = 20;
int bucket = rand() % n;                                 // choose a lane at random
redis.incr("video:123:views:" + std::to_string(bucket)); // increment only that lane
```

#### Python

```python
# there are N buckets, for example N = 20
N = 20
bucket = random.randint(0, N - 1)           # choose a lane at random
r.incr(f"video:123:views:{bucket}")         # increment only that lane
```

Because writes now scatter across N different keys, and those keys can live on N different machines, no single key takes the full load anymore. If one counter was drowning, twenty buckets each take about a twentieth of the traffic.

#### The read path

When someone opens the video and you need the total, you read all the buckets and add them together:

#### Java

```java
// read the total by summing every bucket
long total = 0;
for (int b = 0; b < n; b++) {
    String value = jedis.get("video:123:views:" + b);
    total += value == null ? 0 : Long.parseLong(value);
}
return total;
```

#### C++

```cpp
// read the total by summing every bucket
long long total = 0;
for (int b = 0; b < n; b++) {
    auto value = redis.get("video:123:views:" + std::to_string(b));
    total += value ? std::stoll(*value) : 0;
}
return total;
```

#### Python

```python
# read the total by summing every bucket
total = 0
for b in range(N):
    total += int(r.get(f"video:123:views:{b}") or 0)
return total
```

#### A worked example

Say a video is getting 20,000 views per second, which would melt a single row. With 20 buckets, each bucket receives on average only 1,000 increments per second, which is comfortable for any modern store. You turned one impossible counter into twenty easy ones.

To read, you fetch 20 small numbers and add them. Reading 20 values is cheap, and reads on a view count happen far less often than writes, so this trade is a bargain.

#### Choosing the number of buckets

N is a dial you tune to your traffic. More buckets spread writes better but make reads add up more values. Fewer buckets keep reads cheap but spread writes less.

- **Too few buckets**: each one is still hot, and you have not solved the problem.
- **Too many buckets**: reads must sum a long list, and most buckets sit nearly empty.
- **A good N**: enough that each bucket is comfortable at peak traffic, no more.

A neat refinement is to make N adjust to how hot a counter is. Cold counters (a normal post) can use just one bucket. Hot counters (a viral video) can use many. This way you only pay the read cost of many buckets where you actually need it.

> **The key insight.** Sharded counters trade slightly more expensive reads for dramatically cheaper writes. That is exactly the right trade for counters that are written far more often than they are read, which describes almost every counter in social products.

---

## 7. Approach 4: Approximate counting

So far we have counted exactly. But here is a liberating question: do you actually need the exact number? Very often you need a good estimate, and being willing to be slightly wrong unlocks solutions that use almost no memory.

#### Why exact can be expensive

Two counting questions are shockingly costly to answer exactly at scale. Approximate methods handle both beautifully.

#### Counting unique things: HyperLogLog

Question: how many **unique** people watched a video? Not total plays, but distinct viewers. To answer this exactly, you must remember every viewer id you have ever seen, so you do not count the same person twice. For a video with fifty million unique viewers, that is a giant set of ids eating huge memory.

HyperLogLog is a clever structure that estimates the number of unique items using a tiny, fixed amount of memory, often just a few kilobytes, no matter how many uniques there are. The catch is that the answer is an estimate, usually within about one to two percent of the truth.

#### Redis CLI

```bash
PFADD video:123:unique user_42     # note that a viewer was seen
PFADD video:123:unique user_99
PFCOUNT video:123:unique            # estimate the unique viewer count
```

#### Java

```java
jedis.pfadd("video:123:unique", "user_42");   // note that a viewer was seen
jedis.pfadd("video:123:unique", "user_99");
long uniqueViews = jedis.pfcount("video:123:unique");  // estimate the unique viewer count
```

#### C++

```cpp
redis.pfadd("video:123:unique", {"user_42"});   // note that a viewer was seen
redis.pfadd("video:123:unique", {"user_99"});
long long uniqueViews = redis.pfcount("video:123:unique");  // estimate the unique viewer count
```

#### Python

```python
r.pfadd("video:123:unique", "user_42")   # note that a viewer was seen
r.pfadd("video:123:unique", "user_99")
unique_views = r.pfcount("video:123:unique")   # estimate the unique viewer count
```

> **A simple intuition for how it works**
> 
> Imagine asking a huge crowd to each flip a coin repeatedly and remember their longest run of heads. If the most impressive person in the room got, say, ten heads in a row, you can guess the crowd was pretty large, because long streaks only tend to show up in big groups. HyperLogLog uses a mathematically sound version of this idea: it watches for rare patterns in hashed ids and, from how rare the rarest pattern is, estimates how many distinct items must have passed through. It never stores the ids themselves, which is why it stays tiny.

#### Counting frequencies: the Count Min Sketch

Question: how many times has each item appeared in a massive stream? For example, how many requests each user made this minute, across billions of requests. Storing an exact counter per user can be expensive when there are hundreds of millions of users.

A Count Min Sketch estimates the count for any item using a small fixed grid of counters. It may sometimes report a count a little higher than the truth, but never lower, which is often perfectly fine for tasks like spotting heavy users or rate limiting.

> **When to go approximate.** Approximate structures buy massive memory savings by giving up perfect accuracy. When "about 4.1 million unique viewers" is just as useful to your product as the exact figure, they are the right tool, and they can be thousands of times smaller than the exact version.

---

## 8. Approach 5: Streaming and log based counting

At the very largest scale, and especially when you want rich breakdowns and not just a single number, counting turns into a small data pipeline. Instead of updating a number on every event, you write down every event and let a separate system add them up.

> **A simple analogy: the security camera**
> 
> A shop does not ask a staff member to keep a running tally of every person who walks in. Instead, a camera simply records everything. Later, you can watch the tape and count however you like: total visitors, visitors per hour, visitors by entrance. The recording is your event log. Watching it to produce numbers is stream processing.

#### How it works

1. Every event, such as a view or a click, is appended to a durable event log like Kafka. Appending is cheap, ordered, and scales easily because you are only ever adding to the end.
2. A stream processor reads the log continuously and keeps running totals, often grouped into time windows such as per minute or per hour.
3. The computed totals are written to a fast store that serves reads for dashboards and product features.

This separates two jobs that used to be tangled together: recording that something happened, and computing the count. Because the raw events are safely stored, you get powerful superpowers.

- **Replay**: if you change how you count, or find a bug, you can recompute from the original events by replaying the log.
- **Rich breakdowns**: from the same log you can produce views per country, per device, per hour, and more.
- **Durability**: events are written once and safely kept, so nothing is silently lost.
- **Decoupling**: a slow counting step never slows down the fast event recording step.

The tradeoff is that these counts are **eventually consistent**. They appear a short time after the events, because the pipeline needs a moment to process. For analytics and most product counters, a delay of seconds is completely fine.

---

## 9. Approach 6: Counting across many regions

Big products do not run in one place. They run servers in many parts of the world so that users everywhere feel a fast, local experience. This adds a brand new twist to counting.

#### The problem with one global counter

Imagine a viewer in India and a viewer in Brazil both like the same post at the same moment. If there is a single counter living in one region, say the United States, then both likes must travel across oceans to reach it. That round trip can add hundreds of milliseconds, and if that one region has trouble, counting breaks for the entire planet.

Forcing the whole world to fight over one distant number is just the hot key problem again, now stretched across continents.

#### The idea: count locally, merge globally

Let each region keep its own local counter. A like in India bumps the India counter with no slow cross ocean trip. A like in Brazil bumps the Brazil counter. Then, in the background, the regional counters are merged into one global total.

This is the exact same "split it up, then add it up" idea as sharding. The only difference is that the split is now by **geography** instead of by random chance. Each region is simply a very sensible bucket.

#### Grow only counters and CRDTs

A clean and robust way to merge regional counts is a **grow only counter**. Each region only ever increases its own number, and the global total is the sum of all the regional numbers. Because every region owns its own slot and never touches anyone else, there are no conflicts to resolve, and the totals settle to the correct value no matter what order the merges arrive in.

This belongs to a family of structures called **conflict free replicated data types**, or CRDTs, which are designed to merge cleanly across many machines without coordination. You do not need the deep theory for most interviews. You just need the idea: give each region its own counter, then sum.

> **Same trick, new dimension.** The pattern never changes. A hot or distant single counter becomes many independent counters that you add up. Sharding splits by chance, regional counting splits by place, and both dodge the single point of contention.

Numbers that can go down, like unlikes across regions, are a little trickier, which leads us perfectly into the next topic.

---

## 10. Handling decrements: unlikes and unfollows

Not every counter only goes up. A like can be taken back, a follower can leave, an item can be removed from a cart. So far we mostly added one. Now we need to subtract one too, safely.

On a single database counter, this is trivial. You just subtract:

#### SQL

```sql
UPDATE posts SET likes = likes - 1 WHERE id = 55;
```

#### Java

```java
try (PreparedStatement stmt = connection.prepareStatement(
        "UPDATE posts SET likes = likes - 1 WHERE id = ?")) {
    stmt.setInt(1, 55);
    stmt.executeUpdate();
}
```

#### C++

```cpp
pqxx::work txn(conn);
txn.exec_params("UPDATE posts SET likes = likes - 1 WHERE id = $1", 55);
txn.commit();
```

#### Python

```python
cursor.execute("UPDATE posts SET likes = likes - 1 WHERE id = %s", (55,))
connection.commit()
```

In a cache, there is a matching decrement command. With sharded counters, you simply subtract from any one bucket, because only the sum of the buckets matters. There are two things to watch out for.

- **A single bucket can briefly go negative**, even when the true total is clearly positive. That is completely fine, because you only ever read the sum of all buckets, never one bucket on its own.
- **Retries can double a like or a unlike**, just like before. The same idempotency idea protects you: attach a unique id to the like and the unlike so neither is counted twice.

#### Decrements with grow only counters

Grow only counters, by design, cannot go down. To support decrements while keeping their clean merging, you keep **two** grow only counters per value: one that only counts additions, and one that only counts removals. The number you show is additions minus removals. You get subtraction without ever breaking the conflict free merging.

---

## 11. The sneaky problem: double counting

There is a subtle bug that trips up almost everyone the first time, and interviewers love to probe it. It comes from how networks really behave.

#### Why it happens

When a client sends "I watched this video" to your server, the network is unreliable. The message might be lost, or the reply might be lost. To be safe, clients and systems usually **retry**. But if the first request actually succeeded and only the reply got lost, the retry counts the same view a second time. This is called an **at least once** delivery, and it means events can arrive more than once.

#### The fix: make counting idempotent

Idempotent is a fancy word for a simple idea: doing the same thing twice has the same effect as doing it once. If you can make each event carry a unique id, you can safely ignore duplicates.

1. Give every event a unique id, for example a combination of user, video, and a timestamp or a random token.
2. Before counting an event, check whether you have already seen its id.
3. If it is new, count it and remember the id. If you have seen it, skip it.

Remembering every id forever is expensive, so in practice you often remember them only for a short window (say, a few minutes), which is long enough to catch retries, or you use an approximate structure to check for duplicates cheaply.

> **Interview gold.** Any time events can be retried, ask how duplicates are handled. Saying "I would attach a unique event id and dedupe so counting is idempotent" is a strong signal of real world experience.

---

## 12. The two questions that decide everything

Almost every counting decision comes down to two honest questions. Answer them and the right approach usually reveals itself.

#### Question one: exact or approximate?

Does the number need to be perfectly correct, or is a close estimate fine? Money, inventory, and billing need exact counts. Views, likes, and unique visitor counts almost never do. Being willing to be approximate opens the door to tiny, cheap solutions.

#### Question two: real time or eventual?

Does the number need to update the instant an event happens, or is a short delay fine? A like button should feel instant to the person who tapped it. An analytics dashboard can happily lag by seconds or even minutes.

> **The core tradeoff.** The one truly expensive combination is exact and instant, at massive write volume, all at once. If you can relax either the accuracy or the freshness, counting becomes dramatically cheaper and simpler. Great engineers negotiate these requirements instead of assuming the hardest one.

Here is a helpful way to see the four corners:

- **Exact and instant**: hardest and most costly. Reserve it for money and inventory.
- **Exact but eventual**: log the events and recompute exact totals a little later.
- **Approximate and instant**: cached or sharded counters, HyperLogLog for uniques.
- **Approximate and eventual**: the cheapest, great for analytics and trends.

---

## 13. Real world case studies

These patterns are not theory. They run behind products you use every day. Seeing them in the wild makes them stick.

#### The famous YouTube view count that froze at 301

For years, popular YouTube videos would shoot up in views and then appear stuck at exactly 301 for a while before jumping much higher. This was not a bug. YouTube was deliberately pausing the **displayed** count while it verified views against bots and spam in the background. It is a perfect real life reminder that the number you store, the number you can trust, and the number you show can all be different things, each computed at its own pace.

#### Likes, retweets, and follower counts

Social counters are the textbook case for cached and sharded counters. They take enormous write volume, they are read constantly, and nobody is harmed if a like count is off by a few for a second. This is exactly why these numbers sometimes wobble or update slightly late. That is eventual consistency working as designed, not a mistake.

#### Instagram and very large follower counts

When a celebrity with two hundred million followers gains a burst of new ones, updating a single follower row would be a classic hot key. Splitting the count across buckets, and updating the visible number a little behind real time, keeps the system healthy while the number still climbs before your eyes.

#### Rate limiting

Counting how many requests a user made in the last minute is counting wearing a disguise. It uses fast in memory counters that reset on a schedule, and often an approximate structure, because blocking a user one request early or late almost never matters. The same hot key lessons apply: a very active user is a hot counter.

#### Analytics dashboards

The charts showing signups today or orders this hour are almost always powered by the streaming approach. Events are logged, a pipeline aggregates them into time windows, and the dashboard reads the results. This is why analytics numbers often lag live activity by a short, comfortable delay.

---

## 14. How to choose an approach

Here is a practical guide you can use in an interview or a real design. Walk down the list and stop at the first row that fits.

- **Low write volume on any single counter**: use a plain database counter. Do not overengineer.
- **High writes, a tiny drift is acceptable**: increment in a cache like Redis and flush to the database periodically.
- **One extremely hot counter**: shard it into buckets and sum the buckets on read.
- **Counting unique items at scale**: use HyperLogLog for an estimate in tiny memory.
- **Counting frequencies in a huge stream**: use a Count Min Sketch.
- **Analytics, rich breakdowns, or you may recount later**: log the events and aggregate with stream processing.
- **Money, billing, or inventory**: keep it exact and durable in the database, and protect it with idempotency.

These are not exclusive. Real systems mix them. A view count might use sharded counters in a cache, flush to the database, and also feed an event log for analytics, all at once.

---

## 15. Common mistakes to avoid

These are the traps that catch people, both in interviews and in production.

- **Overengineering a cold counter**: adding sharding and streaming to a counter that gets ten writes a minute is wasted complexity. Match the tool to the traffic.
- **Assuming you need exact and instant**: not asking about accuracy and freshness leads you to the hardest, most costly design for no reason.
- **Ignoring double counting**: forgetting that retries cause duplicates gives you numbers that slowly inflate. Plan for idempotency.
- **Reading a sharded counter on every write**: summing all buckets constantly cancels out the benefit. Sum only when you actually need the total.
- **Trusting a cache as your only copy**: if the count matters, it must eventually reach durable storage, or a crash loses it.
- **Picking a fixed bucket count for every counter**: cold counters waste reads if they use many buckets. Scale buckets to heat.

---

## 16. How to answer this in an interview

Suppose the interviewer says: "Design the view counter for a video platform." Here is a calm, senior sounding way to walk through it, step by step.

1. Start by clarifying, not coding. Ask: does the count need to be exact, or is a close number fine? Does it need to update instantly, or is a small delay acceptable? What is the peak write rate on the hottest video?
2. State the core challenge out loud: a single counter is a point of very high write contention, the hot key problem. This shows you see the real issue.
3. Give the baseline: a database counter works but does not survive a hot counter, because of row lock contention.
4. Upgrade to a cache: increment in Redis for speed and flush to the database periodically, accepting a tiny drift.
5. Handle the hottest counters: shard the counter into buckets so writes spread across keys and machines, and sum on read.
6. Mention uniques if asked: use HyperLogLog to estimate unique viewers in tiny memory.
7. Add analytics: log events to a stream and aggregate for dashboards and breakdowns.
8. Close the loop on correctness: attach a unique id to each event and dedupe so retries do not double count.

> **The winning structure.** Notice the pattern: you began with questions, named the real problem, then layered simple solutions from cheap to powerful. That structure, more than any single tool, is what separates a strong answer from a shaky one.

---

## 17. A quick glossary

The plain English meaning of the words we used, so nothing feels like jargon.

- **Counter**: a number your system increases as events happen.
- **Hot key**: a single value that is written so often it becomes a bottleneck.
- **Contention**: many operations fighting for the same resource, so they wait in line.
- **Shard or bucket**: one of several smaller counters that a big counter is split into.
- **Throughput**: how many operations per second a system can handle.
- **Latency**: how long one operation takes to finish.
- **Eventual consistency**: the number becomes correct soon, but not the very instant an event happens.
- **Idempotent**: doing the same operation twice has the same effect as doing it once.
- **Flush**: writing the cached total back to durable storage such as a database.
- **HyperLogLog**: a tiny structure that estimates how many unique items were seen.
- **CRDT**: a structure designed to merge cleanly across many machines without coordination.

---

## 18. Frequently asked questions

#### Do I always need Redis or sharding for a counter?

No. Most counters in most apps are perfectly happy as a plain database column. Only reach for a cache or sharding when a single counter actually gets heavy traffic. Complexity you do not need is a cost, not a feature.

#### Will sharded counters ever give a wrong total?

The sum of the buckets is exact if every increment is recorded. Any small drift usually comes from the caching layer, not from sharding itself. Sharding is about spreading load, not about approximation.

#### Is HyperLogLog ever exact?

No, it is always an estimate, typically within one to two percent. If you truly need the precise number of unique items, you must store the ids, which costs far more memory. HyperLogLog trades a little accuracy for enormous savings.

#### What happens if my cache restarts and loses the count?

You lose the increments that had not been flushed to the database yet. For views and likes this is acceptable. For anything important, flush more often, or write to durable storage first, and treat the cache as a fast helper rather than the source of truth.

#### How do I count things like unique daily visitors?

Use one HyperLogLog per day. Add each visitor id to the day bucket, and read the estimate whenever you like. Old days can be discarded or archived. This gives daily uniques in tiny memory.

#### Should the like button feel instant even if the real count lags?

Yes, and there is a lovely trick for it called an optimistic update. The moment a user taps like, their own screen instantly shows the liked state and a slightly higher number, while the true global count catches up in the background. The user feels instant speed, and the system stays healthy because the heavy counting is still eventual behind the scenes.

#### How do very large sites keep counts both fast and correct?

They layer the techniques rather than picking one. Sharded counters in a cache give speed, a periodic flush to a database gives durability, an event log gives analytics and the ability to recount, and idempotency keeps everything from drifting. No single trick does it all, and that is completely normal.

---

## 19. Key takeaways

If you remember nothing else, remember these.

- Counting is easy on one machine and genuinely hard at scale, because many writes hit one value: the hot key.
- A plain database counter is the right choice until a single counter gets heavy concurrent writes.
- Count in a fast cache and flush to the database periodically to relieve write load, accepting a tiny drift.
- Shard a hot counter into buckets to spread writes across keys and machines, and sum the buckets on read.
- Use HyperLogLog for unique counts and a Count Min Sketch for frequencies when an estimate is good enough.
- For analytics and rich breakdowns, log events and aggregate them with stream processing.
- Guard against double counting with unique event ids and idempotent updates.
- Above all, ask two questions first: exact or approximate, and real time or eventual.

Distributed counting is the perfect example of a problem that looks like a beginner task and turns out to be a deep, beautiful system design challenge. Master the hot key insight and the handful of tradeoffs above, and you can confidently design a counter for anything, from a small personal blog to a platform serving a billion people.
