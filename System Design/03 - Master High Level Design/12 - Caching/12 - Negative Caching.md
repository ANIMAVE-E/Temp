# Negative Caching

*Master High Level Design › Caching*

Source: https://algorithmxlr8.io/hld/negative-caching

A furniture store in Mysuru sells online and has a cache in front of its product database. Last month it removed 50,000 old products from the catalogue. The cache hit rate for real products is above 95% and the database is usually calm.

A week later the database is running hot every afternoon. The logs show 6,000 requests per second for products that no longer exist. Old search engine links and a partner app keep asking for them. Each request finds nothing in the cache and goes straight to the database which also finds nothing.

The cache only remembered things that exist. It had no memory of things that do not.

![A lookup checks the cache and returns 404 from a stored not found marker or asks the database once and stores the marker](../images/negative-caching/overview.png)

*A negative cache remembers that something does not exist*

This topic explains **negative caching**. It is the simple idea of caching a not found answer so the same empty lookup does not hit the database again and again. By the end you will know how to build it and where it already runs on the internet and how attackers can abuse it.

---

## 1. What Is Negative Caching?

Negative caching stores the fact that a lookup returned nothing. The next request for the same key gets the not found answer from the cache without touching the source.

A normal cache stores values. A negative cache stores absences. Both save work but the negative one protects against a problem the normal cache cannot see.

> 💡 **Think of a Library Help Desk**
> 
> A student asks the librarian for a book that the library has never owned. The librarian searches the whole catalogue and comes back empty handed.
> 
> Ten more students ask for the same book that week because a teacher recommended it. A smart librarian puts a note on the desk that says not in our collection and answers each student in two seconds.
> 
> **That note is a negative cache entry. It turns an expensive search into a quick answer until the library buys the book.**

The two kinds of entries behave differently. This table compares them.

| Property | Positive Entry | Negative Entry |
|---|---|---|
| Stores | The value such as product details | A marker that says not found |
| Typical TTL | Minutes to hours | Seconds to a few minutes |
| Cleared when | The value changes | The item gets created |
| Risk when stale | Users see old data | Users cannot see a fresh item |
| Size | Can be large | Tiny |

---

## 2. Where You Already See It

Negative caching is used across the internet even when nobody calls it by name.

- **DNS:** resolvers cache answers that say a domain does not exist. The time comes from the zone's SOA record as described in RFC 2308.
- **CDNs and browsers:** a 404 response can be stored under the HTTP caching rules unless headers say otherwise.
- **Application caches:** user not found and coupon not valid and similar answers stored in Redis.
- **Service discovery:** clients remember that a service has no healthy instances for a short time instead of asking every millisecond.

Sections 5 and 6 look at DNS and HTTP in detail. Most of this topic uses the application cache because that is where you write the code yourself.

---

## 3. Cache Penetration

Requests for keys that do not exist pass straight through a normal cache and hit the database. This is called **cache penetration**. It shows up in three common ways.

| Cause | Example | Does a Negative Cache Help? |
|---|---|---|
| Deleted items | Old links to removed products | Yes because the same keys repeat |
| Bugs in clients | An app that asks for user ID 0 on every screen | Yes |
| Attacks with random keys | A bot that tries a fresh random ID every time | Barely because no key repeats |

For random keys the fix is a **Bloom filter** that knows which keys could exist and rejects the rest before the cache or the database. The **Bloom Filters** topic explains how it works. A Bloom filter can say maybe when the answer is no but it never says no to a key that exists. So a no is always safe to act on.

Negative caching and Bloom filters are often used together. The filter blocks keys that never existed. The negative cache absorbs repeated lookups for keys that slip through such as products deleted after the filter was built.

![A Bloom filter rejects impossible IDs first then the cache answers with a value or a marker and only an empty cache slot reaches the database](../images/negative-caching/layers.png)

*A Bloom filter and a negative cache working together*

---

## 4. How to Build It

The idea is simple but a few details decide whether it helps or causes bugs.

### 4.1 Store a Clear Marker

Do not store an empty string or a null value. Many cache clients treat those the same as a missing key. Store a special marker value such as **NOT_FOUND** so the code can tell a cached absence from a cache miss.

### 4.2 Use a Short TTL

A negative entry must expire. If a product is created later a stale not found marker would hide it. Typical TTLs are 30 to 300 seconds. Shorter is safer for data that appears often. Longer is fine for IDs that are gone for good.

### 4.3 Clear the Marker When the Item Appears

The write path should delete any negative entry when it creates the item. Then a fresh product shows up at once instead of after the TTL runs out.

![When a seller creates product 777 the service inserts it and deletes the not found marker so the next lookup reads the fresh product](../images/negative-caching/invalidate.png)

*Creating an item must clear its negative cache entry*

Delete the marker after the database insert succeeds and not before. If the delete happens first a reader can slip in between and store a fresh marker because the insert is not done yet.

### 4.4 Be Careful With Errors

A not found answer is a fact. A timeout or a 500 error is a temporary failure. Caching errors for long turns a two second blip into minutes of false failures. Cache errors for a few seconds at most or not at all.

### 4.5 Pick the Right Key

The negative entry must use exactly the same key the read path uses. If one service looks up usernames in lowercase and another keeps the original case the marker for Rahul_Dev will never match a lookup for rahul_dev. Normalize the input first and build the key from the normalized value.

Some teams keep negative entries under a separate prefix such as nf:product:777 so they are easy to count and easy to clear in bulk. Others store the marker under the normal key product:777 so one cache read answers both questions. The second way saves a round trip and is more common.

### 4.6 The Read Path Step by Step

Putting the rules together gives the read path below.

1. Build the cache key from the normalized product ID.
2. Read that key from the cache.
3. **Real value in the cache:** send it back.
4. **Marker in the cache:** answer 404 without touching the database.
5. **Key missing:** query the database.
6. **Product found in the database:** store it with the normal TTL and send it back.
7. **Nothing found:** store the marker with the short TTL and answer 404.
8. **Timeout or failure:** answer with an error and store nothing.

A popular missing key can cause a small stampede of its own. When its marker expires hundreds of requests may miss together and all query the database. The fixes used for real values apply here too. Let one request refresh the entry while the others wait for its answer as the **Request Coalescing** topic explains.

### 4.7 Local or Shared Cache?

Markers can live in the memory of each app server or in a shared cache such as Redis. Local markers are the fastest but every server builds its own. With 100 app servers one missing ID can reach the database up to 100 times per TTL. A shared cache means one database query per missing ID per TTL across the whole fleet.

Many systems use both. A local marker lives for about 5 seconds to absorb bursts on a single server. The shared marker lives for about 60 seconds to protect the database. The **Multi-Level Caching** topic covers this layering.

---

## 5. Negative Caching in DNS

DNS is the oldest and largest negative cache on the internet. When a resolver asks for a name that does not exist the authoritative server answers **NXDOMAIN**. The resolver keeps that answer so it does not ask again for every user.

RFC 2308 says how long to keep it. The resolver uses the smaller of two numbers from the zone's SOA record. One is the TTL of the SOA record itself and the other is its last field often called the minimum. Many zones set this to one hour.

| Answer | Meaning | Cached For |
|---|---|---|
| NXDOMAIN | The name does not exist at all | SOA negative TTL |
| NODATA | The name exists but has no record of the asked type | SOA negative TTL |
| SERVFAIL | The server could not answer | A few seconds and at most five minutes under RFC 9520 |

This explains a common puzzle. A developer on the Mysuru team looks up the subdomain for a festival sale before creating it and gets not found. Five minutes later the record exists yet the developer's laptop still cannot reach it for up to an hour. The resolver is faithfully serving its negative cache. The fix is to lower the SOA minimum before a launch and to avoid looking up names before they exist.

---

## 6. Negative Caching in HTTP and CDNs

HTTP has negative caching built in. Under the HTTP caching rules in RFC 9111 a 404 is heuristically cacheable. A browser or CDN may store it even without caching headers. Other statuses in the same group include 410 Gone and 405 and 501.

Relying on heuristics is risky because each cache picks its own time. Cloudflare for example keeps 404 and 410 for about three minutes when the origin sends nothing. Set the time yourself with a header such as Cache-Control: max-age=60 on every not found page.

Use the status that matches the truth. A product removed for good can return **410 Gone** with a long max-age because it will never come back. A product that might appear later should return 404 with a short max-age. Search engines also drop 410 pages from their index a little faster which cuts the old link traffic at its source.

The **HTTP Cache-Control** topic covers these headers in depth.

---

## 7. Memory and Abuse

Each negative entry is small. A key and a marker take roughly 100 bytes in Redis including overhead. One million markers need about 100 MB which is cheap.

The danger is an attacker who sends millions of random IDs. Every one creates a marker. The cache fills with junk and starts evicting real products to make room. Hit rate for real users falls and database load rises from the other side.

- **Keep negative TTLs short** so junk expires on its own.
- **Cap the space:** put markers in a separate small cache or a separate Redis instance with its own memory limit.
- **Validate input first:** reject IDs with the wrong format before any lookup.
- **Filter impossible IDs:** a Bloom filter stops keys that never existed from creating markers.
- **Rate limit by client:** one client asking for thousands of missing IDs per minute is a scraper or a bug.

Watch a few numbers on a dashboard. Track how many lookups are answered by a marker and how many markers exist and which missing keys are asked for most. A sudden jump usually points to a broken link on a popular page or a client bug or a scraper. Each of those is better fixed at its source than absorbed forever.

---

## 8. A Worked Example

The Mysuru database handles about 5,000 queries per second comfortably. Requests for the 50,000 deleted products add 6,000 per second on top of normal traffic.

> 💡 **Dry Run**
> 
> - **Without negative caching:** every one of the 6,000 requests per second misses the cache and queries the database. Together with normal traffic the database is pushed past its limit.
> - **With a 60 second negative TTL:** each deleted product ID reaches the database at most once per minute. The first request stores the marker and the rest are answered from the cache.
> - **Worst case load:** even if all 50,000 deleted IDs are requested every minute the database sees at most 50,000 ÷ 60 = about 833 queries per second.
> - **Typical load:** most traffic goes to a few thousand popular old links so the real number is far lower.
> - **Memory:** 50,000 markers at about 100 bytes each take about 5 MB of cache.
> - **A bot with random IDs:** it still gets through because no ID ever repeats. A Bloom filter of real product IDs stops it before the database.

| Traffic Type | Database Queries per Second Without | With a 60 s Negative Cache |
|---|---|---|
| 6,000 requests for deleted products | 6,000 | At most about 833 |
| Bot asking for random IDs | All of them | Still all of them |
| Random IDs with a Bloom filter in front | All of them | Close to 0 |

The store also changed removed products to answer 410 Gone with a one day max-age at the CDN. Within a few weeks search engines stopped sending traffic to most of the old links.

---

## 9. Choosing the TTL

The TTL balances protection against freshness. These questions help pick it.

| Question | Shorter TTL When | Longer TTL When |
|---|---|---|
| Can the item appear later? | Yes such as a username nobody has taken | No such as a deleted order |
| How bad is a late appearance? | Users notice at once | Nobody notices |
| Is creation able to clear the marker? | No | Yes |
| How heavy is the lookup? | Light | Very heavy |

Usernames are a good test. A signup form checks whether a name is free. If the result that says a name is free stays cached for an hour and someone takes the name a minute later the form can wrongly say the name is free. Checks that guard a uniqueness rule must always confirm in the database before the final write.

---

## 10. Common Mistakes

Negative caching is easy to add and easy to get subtly wrong.

- **No expiry on negative entries:** fresh items stay invisible for days.
- **Forgetting to clear the marker on create:** a seller adds a product and customers see not found for the next few minutes.
- **Caching timeouts as not found:** a short database hiccup becomes a long outage for every affected key.
- **Storing null:** the client cannot tell a cached absence from a miss so every request still reaches the database.
- **Expecting it to stop random key attacks:** it cannot. Use a Bloom filter and rate limiting.
- **Unlimited marker space:** junk markers push out real values and the hit rate drops.

---

## 11. Questions Interviewers Ask

Negative caching is a great follow up when an interviewer asks about cache penetration or hot misses. These answers cover the usual questions.

- **What is cache penetration?** Requests for keys that do not exist pass through the cache and reach the database every time.
- **How do you stop it?** Cache the empty result with a short TTL. Add a Bloom filter when keys are random.
- **How does a newly created item become visible quickly?** The write path deletes the marker right after it creates the item.
- **Should you cache errors?** Only for a few seconds. A timeout says nothing about whether the item exists.
- **Can negative caching hurt?** Yes. Long TTLs hide fresh items and random keys can fill the cache with markers.
- **Where else does this happen?** DNS caches NXDOMAIN answers and CDNs cache 404 pages.

> **Golden Rule**
> 
> Cache the answer nothing here with a short TTL and clear it the moment something arrives. Never treat a temporary error as a permanent absence.

---

## 12. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Definition | Cache the fact that something does not exist |
| Problem solved | Cache penetration from repeated missing keys |
| Marker | A special value such as NOT_FOUND and never an empty value |
| TTL | Short such as 30 to 300 seconds |
| On create | Delete the marker in the write path after the insert |
| Errors | Never cache them as not found |
| Random keys | Bloom filter and input checks and rate limits |
| DNS | NXDOMAIN kept for the SOA negative TTL |
| HTTP | Set max-age on 404 and use 410 for items gone forever |
| Memory | Cap marker space so junk cannot evict real data |
