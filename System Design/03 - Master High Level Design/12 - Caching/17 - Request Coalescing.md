# Request Coalescing

*Master High Level Design › Caching*

Source: https://algorithmxlr8.io/hld/request-coalescing

A food delivery app in Guwahati caches every restaurant menu in Redis for 10 minutes. On a Friday evening the most popular biryani place gets about 10,000 menu views a second at the dinner peak. The cache serves almost all of them and the database stays relaxed.

At 8:00 PM the cached menu for that restaurant expires. In the next 200 ms about 2,000 requests arrive for it. Every one of them finds the cache empty and every one of them runs the same heavy menu query against the database. Database CPU jumps to 100% and menus for every other restaurant slow down too.

All 2,000 requests wanted exactly the same answer. One query would have served them all.

![2,000 requests for menu 42 reach a coalescer which sends one database query for the first request and makes the rest wait so one answer is shared with all](../images/request-coalescing/overview.png)

*Request coalescing sends one fetch and shares the answer*

This topic explains **request coalescing**. You will learn how it works inside one server and across many servers and at the CDN. You will also learn its failure cases and the other tools that stop cache stampedes.

---

## 1. What Is Request Coalescing?

Request coalescing means that when many identical requests arrive at the same time only one of them does the real work. The others wait for that one and share its result.

It goes by several names. CDNs call it request collapsing. Go has a package called singleflight. Older blogs call the problem it solves the dogpile effect or the thundering herd.

Coalescing is not the same as caching. A cache helps after the first answer has been stored. Coalescing helps during the gap before that answer exists. That gap is short but it is exactly when a popular key does the most damage.

> 💡 **Think of an Office Lunch Query**
> 
> At 1 PM fifteen people in an office all wonder whether lunch has arrived at the canteen. If each one walks down to check the canteen staff answer the same question fifteen times.
> 
> Instead the first person to stand up says I am going to check and will tell everyone. The others wait at their desks. When that person returns they announce the answer to all fifteen at once.
> 
> **Request coalescing is that one person. The first request goes to the source and every identical request waits for its answer.**

Two words help in the rest of the topic. The first request that does the work is the **leader**. The requests that wait for it are **followers**.

---

## 2. The Cache Stampede Problem

Coalescing matters most when a cache suddenly has nothing for a popular key. That moment is called a **cache stampede** or cache miss storm. It happens in a few predictable ways.

| Trigger | What Happens |
|---|---|
| A popular key expires | Every request in the next few hundred ms misses together |
| A cache node restarts | All its keys vanish at once |
| A deploy clears local caches | Every server starts cold at the same time |
| A brand new item goes viral | Thousands ask for a key that was never cached |
| A cache cluster fails over | The new node starts empty |

The damage grows with the cost of the query. If the query takes 200 ms then every request arriving in that 200 ms window also misses. A slow query makes the window wider and the stampede bigger.

---

## 3. How Coalescing Works

The idea fits in a few steps.

1. A request misses the cache for key menu:42.
2. It checks a table of fetches that are already in flight.
3. No entry exists so it becomes the leader. It adds an entry for menu:42 and starts the database query.
4. More requests for menu:42 arrive. They find the entry and wait on it instead of querying.
5. The query finishes. The leader stores the result in the cache and hands it to every follower.
6. Finally the leader removes the entry so later misses start fresh.

![Request 1 triggers one query while requests 2 to 2000 wait on the coalescer and all receive the same answer](../images/request-coalescing/sequence.png)

*Followers wait on the leader's fetch*

The in flight table usually holds a promise or future for each key. Waiting on it costs almost nothing. Followers do not poll and do not hold database connections.

Followers do pay a little latency. A follower that arrives 150 ms into a 200 ms query waits only the remaining 50 ms. On average followers wait about half the query time which is less than they would wait if they ran the query themselves.

---

## 4. Coalescing Inside One Server

The simplest form lives in the memory of each app server. Many libraries already do it for you.

| Language | Tool | How It Coalesces |
|---|---|---|
| Go | singleflight package | Do with a key runs the function once and shares the result |
| Java | Guava LoadingCache and Caffeine | A second load for the same key waits for the first |
| Node.js | A map from key to promise | Followers await the stored promise |
| GraphQL servers | DataLoader | Merges identical keys within one tick before fetching |

This form is cheap and has no network cost. Its limit is that each server coalesces on its own. With 50 servers a stampede still produces up to 50 identical queries. That is far better than 2,000 but can still hurt for very heavy queries.

The key must include everything that changes the answer. A menu that depends on the city and the language needs a key such as menu:42:guwahati:en. Two requests with different answers must never share a key.

---

## 5. Coalescing Across Servers

To get down to one query across the whole fleet the servers need to agree on a leader. A short lock in Redis is the common way.

1. A server misses the cache and tries to take a lock called lock:menu:42 using SET with the NX and PX options so it only succeeds when no lock exists and it expires by itself after 5 seconds.
2. The server that gets the lock runs the query and fills the cache and then releases the lock.
3. Servers that fail to get the lock wait about 50 ms and read the cache again. They repeat this a few times.
4. If the cache is still empty after the wait limit a server may query the database itself as a last resort.

The expiry on the lock matters. If the leader crashes the lock disappears after 5 seconds and another server takes over. Without it a crash would block the key forever.

Release the lock carefully. Store a random token as the lock value and delete the lock only if it still holds your token. Redis runs that check and delete together in a small Lua script. Otherwise a slow leader whose lock already expired could delete a lock that now belongs to another server.

Teams usually combine both layers. Each server coalesces locally first so only one request per server even tries the lock. The lock then picks one server for the whole fleet.

![2,000 cache misses across 50 servers become 50 fetches after in process coalescing and 1 database query after a Redis lock](../images/request-coalescing/funnel.png)

*Two layers of coalescing turn 2,000 misses into one query*

A lock for a cache fill does not need perfect correctness. If two servers both end up querying once in a rare race the result is one extra query and not wrong data. That is why a simple Redis lock is acceptable here even though it would not be safe for something like payments.

---

## 6. Coalescing at the CDN

CDNs face the same problem at a larger scale. When a popular file expires at an edge location thousands of users may ask for it in the same second.

- **Varnish** coalesces identical misses by default and sends one request to the backend.
- **Nginx** does it with the proxy_cache_lock setting so only one request per key goes to the upstream.
- **Amazon CloudFront** collapses simultaneous requests for the same object at an edge into one origin request.
- **Origin shield** or tiered caching adds a middle layer so many edges ask one shield location which then asks the origin once.

Coalescing at the CDN only works for responses that can be shared. Responses marked private or no-store cannot be collapsed because each user may get a different answer.

Live video depends heavily on collapsing. A live stream publishes a fresh video segment every few seconds and every viewer asks for it within moments. Without collapsing at the edge a cricket final with millions of viewers would send millions of identical segment requests to the origin every few seconds.

---

## 7. Errors and Timeouts

Coalescing ties many requests to one fetch. That makes failure handling important.

### 7.1 One Failure Hits Everyone

If the leader's query fails every follower gets the same error. One database blip becomes 2,000 failed requests. Do not cache the error. Let followers retry once or serve a stale copy if one exists.

### 7.2 One Slow Fetch Slows Everyone

If the leader's query hangs for 10 seconds all followers hang with it. Give followers their own timeout. When it passes they can return a stale copy or a friendly error instead of waiting forever.

### 7.3 Leader Crashes

Inside one process a crash takes the followers down with it so nothing is left waiting. Across servers the lock expiry handles it as section 5 explained.

---

## 8. What Must Never Be Coalesced

Coalescing is safe only when every waiting request truly wants the same answer.

- **Personal data across users:** coalescing my orders for two users would show one user's orders to the other. Always include the user ID in the key or skip coalescing.
- **Writes and actions:** two users both placing an order must create two orders. Coalescing them would lose one.
- **Requests with different parameters:** page 1 and page 2 of a list are different questions.
- **Requests that need strictly fresh data:** a follower that arrives just after the leader started may get data from a few ms earlier. For most reads that is fine and for a balance check before a payment it is not.

---

## 9. Other Ways to Stop Stampedes

Coalescing handles the moment of a miss. These techniques reduce how often a hot key misses in the first place. Most systems use several together.

Jitter is the cheapest of these. With a 10 minute TTL plus or minus 10% the expiries of keys written together spread across a two minute window instead of landing in the same second.

| Technique | How It Works | Best For |
|---|---|---|
| TTL jitter | Add a random few seconds to each TTL so keys do not expire together | Many keys written at the same time |
| Early probabilistic refresh | Requests near expiry refresh the key early with a chance that grows as expiry approaches | Hot keys with costly queries |
| Background refresh | A job reloads known hot keys before they expire | A small set of very hot keys |
| Stale while revalidate | Serve the old value and refresh it in the background | Data that may be a few seconds old |
| Request coalescing | One fetch per key when a miss does happen | Every cache as a safety net |

Early probabilistic refresh comes from a 2015 paper on optimal cache stampede prevention and is often called XFetch. Each request close to expiry rolls a die weighted by how close expiry is and by how slow the query is. Usually one request refreshes the key a little before it expires and nobody sees a miss at all.

---

## 10. Coalescing Compared With Similar Ideas

A few ideas sound close to coalescing. They solve different problems.

| Idea | What It Merges | Example |
|---|---|---|
| Request coalescing | Identical requests at the same moment | 2,000 reads of menu 42 become one query |
| Batching | Different requests into one bigger call | Menus 42 and 43 and 44 fetched in one query |
| Caching | Requests over time | The menu is reused for 10 minutes |
| Idempotency keys | Retries of the same write | A double tapped pay button charges once |

DataLoader in GraphQL does both coalescing and batching. It merges identical keys and then fetches the remaining distinct keys in one call.

---

## 11. A Worked Example

The Guwahati app runs 50 app servers. The menu query takes 200 ms. Its database has 100 connections. When the cache entry for menu 42 expires 2,000 requests arrive within the next 200 ms.

> 💡 **Dry Run**
> 
> - **No coalescing:** 2,000 identical queries hit the database. With 100 connections they run in 20 waves of 200 ms each. The last request waits about 4 seconds and other restaurants' queries queue behind them.
> - **Coalescing inside each server:** each of the 50 servers sends one query and its other requests wait. The database runs 50 queries which fit into its 100 connections in a single wave. Every request finishes in about 200 ms.
> - **Adding a Redis lock:** one server wins the lock and runs one query. The other 49 servers wait about 50 ms at a time and then read the filled cache. The database runs exactly 1 query.
> - **Adding TTL jitter of up to 60 seconds:** menus cached at the same moment no longer expire together so the database never sees many different menus missing at once.
> - **Adding early refresh:** one request a few seconds before 8:00 PM refreshes menu 42 early. At expiry time nothing misses at all.

| Setup | Database Queries for the Expiry | Slowest Request |
|---|---|---|
| No coalescing | 2,000 | About 4 seconds |
| Coalescing in each server | 50 | About 200 ms |
| Plus a Redis lock | 1 | About 250 ms |
| Plus early refresh | 1 and done before expiry | A normal cache hit |

---

## 12. Measuring Coalescing

Coalescing is invisible unless you measure it. A few numbers show whether it works.

- **Coalesced ratio:** followers divided by all misses. A high ratio during a spike means coalescing is doing its job.
- **Follower wait time:** how long followers wait. It should stay close to the query time.
- **In flight entries:** a number that keeps rising points to entries that are never removed.
- **Lock contention:** how often servers fail to get the Redis lock and how many retries they need before the cache fills.

---

## 13. Common Mistakes

Coalescing is simple to add and has a few sharp edges.

- **A key that misses a parameter:** requests that need different answers share one result.
- **Coalescing personal data:** one user sees another user's information.
- **No follower timeout:** one stuck query freezes thousands of requests.
- **Caching the leader's error:** a short blip turns into minutes of failures.
- **A distributed lock with no expiry:** a crashed leader blocks the key forever.
- **Forgetting to remove the in flight entry:** later requests wait on a fetch that finished long ago.
- **Relying on coalescing alone:** without jitter and early refresh the system still lives through a miss on every expiry.

---

## 14. Questions Interviewers Ask

Request coalescing is a strong follow up whenever a design has a cache in front of a database. These answers cover the usual questions.

- **What is a cache stampede?** Many requests miss the same key together and all hit the database with the same query.
- **How does coalescing fix it?** The first request fetches and the identical ones wait and share its result.
- **How do you coalesce across many servers?** Coalesce locally first and then use a short Redis lock with an expiry to pick one leader.
- **What happens if the leader fails?** Followers get the error or a stale copy and the lock expiry lets another server take over.
- **When should you not coalesce?** For writes and for personal data shared across users.
- **What else prevents stampedes?** TTL jitter and early probabilistic refresh and serving stale data while refreshing.

> **Golden Rule**
> 
> When many requests want the same answer at the same moment let one of them fetch it and make the rest wait. Never merge requests that could need different answers.

---

## 15. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Definition | Identical concurrent requests share one fetch |
| Other names | Request collapsing and singleflight and dogpile prevention |
| Problem solved | Cache stampede on a hot key miss |
| Leader | The first request that does the work |
| Followers | Requests that wait on the leader's result |
| In one server | A map from key to promise |
| Across servers | Redis lock with NX and an expiry |
| At the CDN | Request collapsing and origin shield |
| Failure rules | Follower timeouts and never cache errors |
| Never coalesce | Writes and personal data across users |
| Companions | TTL jitter and early refresh and stale while revalidate |
