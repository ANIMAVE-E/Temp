# Multi-Level Caching

*Master High Level Design › Caching*

Source: https://algorithmxlr8.io/hld/multi-level-caching

On election results day a news app in Bengaluru serves live seat counts to millions of readers. Its database can handle about 5,000 queries per second before it starts to slow down. The app receives more than 100,000 article reads every second even after the CDN has done its part.

The team already had a Redis cache in front of the database. On a normal day that was plenty. On results day it was not. Every read still crossed the network to Redis and the three or four hottest articles kept one Redis node pinned at full CPU. Response times crept up and the app servers spent most of their time waiting on the network.

The fix was not a bigger Redis cluster. The team added a small cache inside the memory of every app server and gave it a five second expiry. Redis traffic dropped by about eighty percent within minutes and the database barely noticed the rest of the day.

![A read passes the browser cache then the CDN edge then app memory then Redis and finally the database](../images/multi-level-caching/overview.png)

*Each level is slower and bigger than the one before it*

That is the idea behind **multi-level caching**. Several caches sit in a row and each one catches what the one before it missed. This topic explains every level in detail and shows the maths of how they combine. It also covers the hardest part which is keeping all the copies in agreement when data changes.

---

## 1. What Is Multi-Level Caching?

Multi-level caching places several caches between the reader and the source of truth. A request first checks the fastest and closest cache. Only on a miss does it move on to the next level which is a little slower and a little bigger. The source of truth is touched only when every cache has missed.

The idea comes straight from computer hardware. A CPU core checks its tiny L1 cache first and then the larger L2 and L3 caches before it goes to main memory. Each level is roughly ten times slower and much bigger than the one above it. Because programs read the same data again and again most reads never leave the top levels. System design borrows both the idea and the names.

> 💡 **Think of a Kitchen**
> 
> A cook keeps salt and chilli powder on the counter right next to the stove. Rice and dal sit in the kitchen cupboard a few steps away. The big sacks of flour and the extra oil stay in the storeroom at the back of the house.
> 
> Most of the time the cook reaches for the counter and never walks anywhere. When the counter jar runs out the cook refills it from the cupboard. A trip to the storeroom happens only once in a while when the cupboard is empty too.
> 
> **Each level holds less but sits closer. The nearest place serves most needs and the slow trip happens only when nothing nearer has the item. Multi-level caching arranges data the same way.**

### 1.1 Why One Cache Is Often Not Enough

A single shared cache such as Redis solves most problems for most services. It starts to struggle in a few specific situations.

- **Network cost on every read:** even a fast Redis read takes around a millisecond because it crosses the network and the data must be serialised and parsed. At a hundred thousand reads per second that adds up to a lot of time and CPU on both sides.
- **Hot keys:** when a few keys get most of the traffic they all land on one or two Redis nodes. Those nodes hit their limit while the rest of the cluster sits idle. The **Hot Keys** topic covers this problem in depth.
- **Cache outages:** if the shared cache goes down every request falls through to the database at once. A second level in each server softens that blow.
- **Distance:** users far from the data center pay a long network trip that no server side cache can shorten at all. Only a level near the user such as a CDN can fix that.

---

## 2. The Levels in Detail

Most web systems use some mix of five levels. Each one makes a different trade between speed and size and how widely the data is shared.

| Level | Where It Lives | Typical Read Time | Shared By | Typical Size |
|---|---|---|---|---|
| Browser cache | The user's device | No network trip at all | One user | Tens of MB per site |
| CDN edge | A server near the user | Tens of milliseconds | All users in a region | Terabytes across the network |
| L1 app memory | Inside each app server process | About a microsecond | One app server | Hundreds of MB |
| L2 shared cache | A Redis or Memcached cluster | About a millisecond | All app servers | Tens to hundreds of GB |
| Database | The primary store | About 10 ms for a simple query | Everyone | As large as the data |

### 2.1 Browser Cache

The browser keeps copies of responses on the user's device. When the same image or script or API response is needed again the browser can use its copy without any network trip. It is the fastest cache of all because nothing leaves the phone.

The server controls it through headers such as Cache-Control and ETag. Because it belongs to one user it is the right place for personal data that should never sit in a shared cache. The **Browser Caching** topic explains the rules in detail.

### 2.2 CDN Edge

A CDN runs servers in many cities. A user in Guwahati is served from a nearby edge instead of a data center in Mumbai. For public content such as article pages and images and scripts the edge removes most of the distance and absorbs most of the traffic.

The edge is shared by every user in a region so it must only store content that is the same for all of them. Teams usually give news pages a short lifetime such as 30 seconds and purge them when an article changes. The **Content Delivery Network (CDN)** topic covers how edges work.

### 2.3 L1 In Process Cache

An L1 cache is a small map that lives in the memory of each app server process. A lookup is a plain memory read with no network and no serialisation so it finishes in about a microsecond. That is roughly a thousand times faster than a Redis read.

Good L1 caches have a size limit and an expiry for each entry. When the cache is full it evicts the entries least likely to be used again. Caffeine for Java uses a policy called W-TinyLFU that keeps entries which are used often and recently. Node.js teams often use lru-cache and Python teams use cachetools.

L1 has two real weaknesses. Every server holds its own copy so fifty app servers mean fifty copies that can drift apart when data changes. The cache also disappears whenever the process restarts so a fresh deploy starts with every L1 empty.

### 2.4 L2 Shared Cache

An L2 cache such as Redis or Memcached is shared by every app server. One write updates the value for everyone so all servers agree. It survives app restarts and deploys and it can hold far more data than any single process.

Its cost is the round trip. Each read crosses the network and the value must be turned into bytes and back. At very high rates a single key can also overload one node which is exactly where an L1 level helps most.

### 2.5 The Database Has Caches Too

The database itself keeps recently used pages in memory. PostgreSQL has shared buffers and MySQL has the InnoDB buffer pool. A query that hits these buffers is far faster than one that reads from disk. They are not something your app controls directly but they explain why the same query can be fast one minute and slow the next.

---

## 3. How a Read Flows Through the Levels

Inside your servers the usual pattern is cache aside at each level. The app checks L1 and then L2 and then the database. On the way back it fills each level it missed so the next read stops earlier.

![The app misses in L1 and L2 then reads the database and stores the result in Redis for 10 minutes and in L1 for 5 seconds](../images/multi-level-caching/read-path.png)

*A full miss fills every level on the way back*

Notice the different lifetimes in the diagram. L2 keeps the article for ten minutes because it is shared and easy to clear. L1 keeps it for only five seconds because fifty separate copies are hard to clear. The short L1 lifetime still absorbs a huge burst of reads for a hot article while limiting how stale any one server can become.

A miss path also needs protection against stampedes. If a hot article expires in L2 and a thousand requests miss at once they should not all hit the database. The **Cache Stampede** and **Request Coalescing** topics show how to let one request rebuild the value while the others wait.

---

## 4. Why the Levels Multiply

The power of layering comes from how hit ratios combine. Each level only sees the misses of the level before it. So the share of reads that reach the database is the product of the miss ratios of every level.

**Share reaching the database = miss ratio of L1 × miss ratio of L2**

With an L1 hit ratio of 80% the L1 miss ratio is 20%. With an L2 hit ratio of 90% the L2 miss ratio is 10%. Multiply them and only 2% of reads reach the database. Two caches with quite ordinary hit ratios cut database load by fifty times.

| L1 Hit Ratio | L2 Hit Ratio | Share of Reads Reaching the Database |
|---|---|---|
| No L1 | 90% | 10% |
| 50% | 90% | 5% |
| 80% | 90% | 2% |
| 90% | 95% | 0.5% |

The same maths works for latency. Each level adds its own time only for the share of reads that reach it. That is why a fast L1 with a decent hit ratio lowers the average read time so sharply.

---

## 5. A Worked Example

The news app has 50 app servers and receives 100,000 reads per second after the CDN. L1 holds the hottest articles for 5 seconds and achieves an 80% hit ratio. Redis keeps articles for 10 minutes and serves 90% of what reaches it. An L1 read takes about 1 µs and a Redis read about 1 ms and a database read about 10 ms.

> 💡 **Dry Run**
> 
> - **L1:** 80% of 100,000 reads are served from app memory. That is 80,000 every second with no network trip at all.
> - **L2:** the remaining 20,000 reads go to Redis. Nine out of ten of them hit so Redis serves 18,000 per second.
> - **Database:** only 2,000 a second reach the database. That is well under its limit of 5,000.
> - **Average latency:** every read pays about 1 µs for the L1 check. The 20% that miss pay about 1 ms more for Redis. A tenth of those pay about 10 ms more for the database. That is 0.2 × 1 ms plus 0.02 × 10 ms which comes to about 0.4 ms per read.
> - **L1 memory:** each server keeps the 10,000 hottest articles at about 20 KB each. That is about 200 MB per server which fits easily.
> - **Worst case staleness:** an L1 copy lives at most 5 seconds so a reader can see an old seat count for up to 5 seconds unless an invalidation message clears it sooner.

| Setup | Reads Reaching Redis | Reads Reaching the Database | Average Read Time |
|---|---|---|---|
| No cache | None | All 100,000 each second | Database overload |
| Redis only | All 100,000 each second | 10,000 each second | About 2 ms |
| L1 plus Redis | 20,000 each second | 2,000 each second | About 0.4 ms |

Adding L1 cut Redis traffic by 80% and database traffic by another 80% compared with Redis alone. It cost about 200 MB of memory per server and a staleness window of a few seconds.

---

## 6. Keeping Levels in Agreement

Every level is another copy of the data and every copy can go stale. Reading is the easy part of multi-level caching. Invalidation is where the real work is.

![When article 9 changes the system deletes it in Redis and tells app servers to drop their L1 copy and purges the CDN](../images/multi-level-caching/invalidate.png)

*Clearing every level when data changes*

### 6.1 Tools for Invalidation

- **Layered TTLs:** give the hardest to clear level the shortest lifetime. L1 copies live seconds and L2 copies live minutes and CDN pages live as long as the content can safely be old.
- **Invalidation messages:** when data changes publish an event such as a Redis pub/sub message or a Kafka event. Every app server listens and drops its L1 copy at once.
- **Versioned keys:** store article:9:v42 and bump the version whenever the article changes. Readers ask for the newest version so old copies are simply never read again.
- **CDN purge:** call the purge API of the CDN for pages that must change at once. For everything else rely on a short max-age.

### 6.2 Clear From the Inside Out

Order matters. Update the database first. Then clear L2 and then L1 and finally the CDN. If you clear an outer level first it can refill from an inner level that still holds the old value and the stale copy spreads outward again.

### 6.3 The Stale Refill Race

There is a classic race even with careful deletes. A reader misses the cache and reads the old value from the database. Before it writes that value back a writer updates the database and deletes the cache key. Then the slow reader stores the old value in the cache and it stays there until it expires.

Short TTLs limit how long this bad copy lives. Some teams also delete the key a second time a moment after the write. Others use versioned values so a cache only accepts a newer version than the one it holds.

---

## 7. Sizing and Eviction

Each level needs its own size and eviction policy because each one sees different traffic.

| Level | What to Keep | Eviction Policy |
|---|---|---|
| L1 | Only the hottest few thousand keys | Size limited with an LFU style policy |
| L2 | The working set of the whole service | LRU or LFU with enough memory to hit 90% or more |
| CDN | Public pages and static files | Managed by the CDN based on headers |

Keep L1 small. A huge L1 multiplied by fifty servers wastes memory and slows garbage collection in languages such as Java and Go. Measure the hit ratio of each level and grow it only while the hit ratio keeps rising.

---

## 8. Restarts and Deploys

An L1 cache lives inside a process so it starts empty every time that process starts. This catches teams by surprise during deploys.

Imagine all 50 app servers restart within one minute during a release. Every L1 is empty at the same moment. The 80% of reads that L1 used to absorb now go to Redis. Redis suddenly sees five times its normal traffic exactly when the release is already a risky moment.

1. **Rolling deploys:** restart a few servers at a time so most L1 caches stay warm while the new ones fill.
2. **Warm up on start:** let a new server load the hottest keys from Redis before it joins the load balancer. A readiness check can wait until the warm up finishes.
3. **Refresh ahead:** for very hot keys reload the value in the background shortly before it expires. Readers never see a miss for those keys.
4. **Watch L2 during releases:** a dashboard of Redis traffic during a deploy shows at once if L1 warm up is missing.

---

## 9. Monitoring Each Level

A multi-level cache is only as good as its weakest level and you cannot see that without metrics for each one.

| Metric | What It Tells You | Warning Sign |
|---|---|---|
| Hit ratio per level | How much work each level saves | A level below 50% may not be worth its staleness |
| Latency per level | Where reads spend their time | L2 latency rising toward database latency |
| Evictions per second | Whether a level is too small | Many evictions with a falling hit ratio |
| Memory used by L1 | How close servers are to their limit | Steady growth that never levels off |
| Invalidation messages | Whether writes reach every server | Messages sent but L1 copies not dropped |

Plot these per level on one dashboard. When reads slow down the team can see at a glance which level stopped doing its job.

---

## 10. Real Systems That Use It

Layered caching is everywhere once you look for it.

- **CPUs:** L1 and L2 and L3 caches sit between every processor core and main memory.
- **Facebook:** its well known paper on scaling Memcache describes caches per cluster and per region in front of MySQL and the tricks used to keep them in sync.
- **Java services:** many teams pair Caffeine inside each process with Redis as the shared level.
- **Web apps:** almost every large site uses browser caching and a CDN in front of its own server side caches.

---

## 11. When Not to Add Levels

More levels mean more copies and more ways to show old data. Skip extra levels when they do not pay off.

- **Data that must be exact:** account balances and stock left at checkout should come from the source or from a cache that is updated in the same step as the source.
- **Low traffic:** a single Redis cache is simpler and fast enough for most services.
- **Huge key spaces with little reuse:** an L1 cache with a low hit ratio wastes memory in every server and adds staleness for no gain.
- **Data that changes every second:** live trading prices change faster than any L1 lifetime so caching them in L1 only adds confusion.

---

## 12. Common Mistakes

These mistakes usually show up as users seeing new data on one refresh and old data on the next.

- **Long L1 TTLs without invalidation:** different app servers serve different versions of the same article for minutes.
- **Clearing caches in the wrong order:** the outer level refills from an inner level that is still stale.
- **Unbounded L1 caches:** without a size limit the cache grows until the process runs out of memory.
- **Caching personal data in shared levels:** a CDN must never store one user's private page and show it to others.
- **No metrics per level:** without a hit ratio for each level nobody can tell which layer is actually helping.

> **Golden Rule**
> 
> Put the smallest and fastest cache closest to the reader and the biggest one closest to the data. Give every level a clear lifetime and a way to be cleared when the truth changes.

---

## 13. Questions Interviewers Ask

These questions come up often when caching is part of a design. Short and clear answers work best.

- **Why add L1 if Redis is already fast?** Redis still costs a network trip and can be overloaded by hot keys. L1 removes both problems for the hottest data at the cost of a few seconds of staleness.
- **How do you keep fifty L1 caches in sync?** Give them a short lifetime and publish an invalidation message on every write so each server drops its copy.
- **What happens if Redis goes down?** L1 keeps serving the hottest keys and protects the database while Redis recovers. Without L1 every read would hit the database at once.
- **Which level should hold user specific data?** The browser cache and server side levels with keys that include the user ID. Never the shared CDN.
- **How do you choose TTLs?** Shortest for the level that is hardest to clear and longest for the level that is easiest to clear. Base each one on how stale the data is allowed to be.

---

## 14. Quick Revision

Use this page to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Idea | Several caches in a row and each one catches the misses of the one before |
| Levels | Browser then CDN then L1 app memory then L2 Redis then the database |
| Hit ratio maths | Share reaching the database is the product of all miss ratios |
| Example | 80% L1 and 90% L2 means only 2% of reads reach the database |
| L1 strengths | About a microsecond per read and immune to network and hot key limits |
| L1 weaknesses | One copy per server and empty after every restart |
| Invalidation | Short L1 TTLs plus pub/sub messages plus versioned keys |
| Order on writes | Database first then clear caches from the inside out |
| Deploys | Roll servers slowly and warm L1 before taking traffic |
| Avoid | Unbounded L1 and private data in shared levels and long L1 TTLs |
