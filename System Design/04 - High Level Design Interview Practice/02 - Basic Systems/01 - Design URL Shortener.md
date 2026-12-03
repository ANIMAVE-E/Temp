# Design URL Shortener

*High Level Design Interview Practice › Basic Systems*

Difficulty: **Easy** · Asked: **High** · Companies: Google, Amazon, Bitly · Full Access

Source: https://algorithmxlr8.io/hld-problems/design-url-shortener

## 1. Problem Statement

Every time you paste a long, messy URL into a tweet, a text message, or a slide, something quietly clever happens the moment a platform shortens it for you. A link that used to sprawl across three lines of a chat window turns into something like `short.ly/a1B2c3D`. Click it, and somehow you land on the exact same page as before, cookies, query parameters, tracking tags, everything intact.That is the entire job of a **URL shortener**: take a long URL, hand back a short one, and make sure the short one always leads back to the right place. It sounds almost too simple to be an interesting interview question. Give it five minutes of thought, though, and it turns out to be a fantastic vehicle for talking about nearly everything that matters in system design, caching, database sharding, unique id generation at scale, the CAP theorem, all hiding behind what looks like a toy problem.

So before jumping into diagrams and database schemas, it is worth being precise about what we are actually building. We need a service that accepts a long URL and returns a short alias for it, and when anyone visits that short alias, redirects them to the original destination. Everything else, custom aliases, expiration dates, click analytics, is a refinement on top of that one core idea.

---

## 2. Functional Requirements

It helps to separate what this system absolutely must do from what would be a nice addition. Here is the core list, and for each one it is worth pausing on why a real product would actually want it, not just because it sounds good on a requirements slide.

### 2.1 The must-haves

- **Shorten a URL:** given any long URL, generate a short, unique alias for it.
- **Redirect on visit:** when someone opens the short URL, send them to the original long URL, quickly and correctly.

Those two alone would satisfy a bare-bones version of the product. But real URL shorteners, the ones people actually build companies around, tend to also support a handful of things users genuinely ask for.

### 2.2 The features that make it a real product

- **Custom aliases:** a marketing team does not want `short.ly/xK9dP2q` on a billboard, they want `short.ly/summer-sale`. Letting users pick their own alias (when it is available) is a small feature with an outsized effect on how usable the product feels.
- **Expiration:** a link created for a one-day flash sale should not keep working two years later. Letting a URL carry an expiration date keeps old, forgotten links from lingering forever and quietly bloating the database.
- **Click analytics:** nobody creates a marketing link out of curiosity alone, they want to know if it worked. A basic count of clicks, where they came from, and roughly where in the world they happened, turns this from a utility into something people pay for.
- **Link management:** a logged-in user should be able to see every link they have created, and delete the ones they no longer want active.

### 2.3 Rules for a custom alias

Letting users pick their own alias sounds simple until you actually have to validate one. A reasonable set of rules: 3 to 20 characters, letters, numbers, and hyphens only, and run through the same blacklist filter mentioned in §26, since a custom alias is exactly the kind of thing someone might try to abuse for something offensive or misleading.

---

## 3. Non-Functional Requirements

Functional requirements describe what the system does. Non-functional requirements describe how well it needs to do it, and for a URL shortener, these constraints end up shaping almost every architectural decision later in this document.

### 3.1 Scalability

This system needs to comfortably handle billions of shortened URLs sitting in storage, and tens of thousands of redirect requests every single second at peak. That scale, more than anything else, is why a naive single-server, single-database design will not survive contact with reality.

### 3.2 Availability

Think about what a broken short link actually looks like to a user: they click something in an email or a text message, and instead of the page they expected, they get an error. There is no graceful way to explain that to a confused user. Because the redirect path is so exposed and so unforgiving of downtime, availability matters more here than almost anywhere else in the system.

### 3.3 Reliability

Once a mapping between a short code and a long URL exists, it needs to keep existing, indefinitely, unless a user explicitly deletes it. Losing that mapping is not a performance hiccup, it is data loss, and data loss here means someone's business card, resume, or marketing campaign now points at a dead end.

### 3.4 Performance

A redirect should resolve in well under 100 milliseconds. Anything slower and users start to notice a hitch before the page loads, which is a strange thing to feel from what should be an invisible piece of plumbing.

### 3.5 Fault Tolerance and Consistency

When something in the system is unhealthy, cache down, one database shard slow, the system should bend, not break. A slightly stale redirect beats a hard error every time. On the flip side, the moment a short URL is created, it needs to work immediately, nobody wants to create a link and have it 404 for the first ten seconds of its life. Analytics counts, on the other hand, can lag by a few seconds without anyone noticing or caring.

### 3.6 Security

A URL shortener that gets abused as a phishing tool or an open redirect is a URL shortener that gets blocked by every email provider and browser on the internet within a week. Security is not an afterthought here, it is closer to an existential requirement.

### 3.7 Putting numbers on it

Vague words like "fast" and "reliable" do not mean much in an interview unless they are backed by numbers. Here is what this document is actually targeting, stated plainly so every later design choice can be measured against something concrete.

| Requirement | Target |
|---|---|
| Redirect latency (p99) | Under 100ms |
| Availability | 99.99% (about 52 minutes of downtime a year) |
| Write throughput | ~200/sec average, ~1,000/sec peak |
| Read throughput | ~19,300/sec average, ~100,000/sec peak |
| Data durability | Zero tolerance for losing an existing mapping |

A quick sanity check on that 99.99 percent availability number: it works out to a little under 53 minutes of allowed downtime across an entire year. That sounds generous until you realize a single mishandled deployment, one that takes five minutes to roll back, already burns almost 10 percent of the whole year budget in one incident, which is exactly why the canary rollout strategy in Section 27 exists.

---

## 4. Clarifying Questions

Before sketching a single box on a whiteboard, it is worth stopping to ask the interviewer a few pointed questions. This is not stalling, it is a signal that you understand how much a design can change depending on the answers.

1. "What scale are we actually targeting, roughly how many new links per day, and how many redirects?" The answer decides whether a single Postgres instance is fine or whether we need to think about sharding from day one.
2. "Do we need custom aliases, or is auto-generated good enough?" Custom aliases mean we need an availability check at write time, which auto-generated codes never have to worry about.
3. "Should links expire by default, or live forever?" This changes whether we need a background cleanup job at all.
4. "How important is analytics, is it a headline feature or a nice-to-have?" If it is central to the product, it deserves its own dedicated pipeline rather than being bolted on later.
5. "Do we need user accounts, or can anyone shorten a link anonymously?" Anonymous creation is simpler but opens the door to abuse that authenticated accounts naturally limit.
6. "Should short codes be sequential and predictable, or effectively random?" Sequential codes are trivial to enumerate, which is usually the opposite of what you want.

### 4.1 Why bother asking at all

It is tempting to skip straight to drawing boxes, especially for a problem that feels as familiar as this one. Resist that urge. An interviewer watching you ask sharp clarifying questions before committing to anything is watching you behave the way you would on a real team, where requirements are never handed to you complete and correct on day one. Every single question above changes something real about the design that follows, they are not just filler.

---

## 5. Assumptions & Constraints

An interviewer will rarely hand you every number you need, and that is deliberate, they want to see you make reasonable assumptions out loud and then design around them consistently. Here is what the rest of this document assumes, so every later calculation has a fixed, honest starting point.

- **Scale:** 500 million new short URLs created per month.
- **Read to write ratio:** roughly 100 redirects for every 1 URL created, which matches what real link-shortening services report.
- **Retention:** links live for 5 years by default unless a user deletes them sooner.
- **Short code shape:** 7 characters drawn from a base62 alphabet (the 26 lowercase letters, 26 uppercase letters, and 10 digits).
- **Custom aliases:** supported, capped at a reasonable length, checked for availability at creation time.
- **Analytics:** approximate and eventually consistent is completely fine, nobody is auditing click counts to the exact second.

None of these numbers are magic. They were picked to be plausible for a mid-sized, real-world link shortening product, large enough that "just use one server" clearly will not hold up, small enough that the design does not have to solve problems at the scale of, say, Twitter own link wrapper. If an interviewer hands you different numbers, the shape of this design mostly still holds, only the specific figures in §6 would need to be recalculated.

### 5.1 Why base62, specifically

![A plain number gets encoded into a short, URL-safe string using 62 possible characters per digit](../images/design-url-shortener/1785227822863-671714569.png)

*A plain number gets encoded into a short, URL-safe string using 62 possible characters per digit*

Base62 uses all 26 lowercase letters, all 26 uppercase letters, and the 10 digits, 62 symbols in total, every one of which is safe to drop directly into a URL with no escaping required. Seven characters of base62 gives `62^7`, which comes out to a little over 3.5 trillion possible combinations, comfortably more than the 30 billion total records projected in §6, with enormous headroom left over for years of future growth.

**javascript**

```javascript
function toBase62(num) {
  const chars = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
  let result = '';
  while (num > 0) {
    result = chars[num % 62] + result;
    num = Math.floor(num / 62);
  }
  return result.padStart(7, 'a');
}
```

**java**

```java
public class Main {
    static String toBase62(long num) {
        String chars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";
        StringBuilder result = new StringBuilder();
        while (num > 0) {
            result.insert(0, chars.charAt((int) (num % 62)));
            num /= 62;
        }
        while (result.length() < 7) {
            result.insert(0, 'a');
        }
        return result.toString();
    }

    public static void main(String[] args) {
        long num = 125;
        System.out.println(toBase62(num));
    }
}
```

**python**

```python
def to_base62(num):
    chars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
    result = ""
    while num > 0:
        result = chars[num % 62] + result
        num //= 62
    return result.rjust(7, "a")


if __name__ == "__main__":
    num = 125
    print(to_base62(num))
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string toBase62(long long num) {
    string chars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";
    string result = "";
    while (num > 0) {
        result = chars[num % 62] + result;
        num /= 62;
    }
    while (result.size() < 7) {
        result = "a" + result;
    }
    return result;
}

int main() {
    long long num = 125;
    cout << toBase62(num) << endl;
    return 0;
}
```

---

## 6. Capacity Estimation

This is the part of a system design interview that separates people who have actually built things at scale from people who have only read about it. The numbers do not need to be exact, they need to be roughly right, and more importantly, they need to visibly inform the decisions that follow.

### 6.1 How many writes and reads are we actually talking about

![For every one link created, roughly a hundred people go on to click it](../images/design-url-shortener/1785227824455-323110579.png)

*For every one link created, roughly a hundred people go on to click it*

Start with the raw write volume. 500 million new URLs a month works out to about `500,000,000 / (30 * 24 * 3600)`, which lands right around **193 writes per second** on average. That number alone sounds almost boring, a few hundred writes a second is not a hard problem.

The read side is where it gets interesting. With a 100:1 read to write ratio, we are looking at roughly **19,300 redirects per second** on average. And averages hide the real danger, real traffic is bursty, so a sane design targets 3 to 5 times the average for peak capacity, which puts peak reads somewhere around 80,000 to 100,000 requests per second. That is the number that actually shapes this whole design, not the 193 writes.

### 6.2 How much data are we storing

Multiply it out: 500 million URLs a month, times 12 months, times a 5 year retention window, comes out to roughly **30 billion URL records** sitting in storage by the time the system matures. Each record, short code, long URL, a user id, a couple of timestamps, and a flag or two, weighs in at around 500 bytes. Thirty billion times 500 bytes lands at roughly **15 terabytes** over five years, before we even account for replication overhead.

Fifteen terabytes sounds like a lot until you remember that a single modern SSD holds several terabytes on its own. The real constraint here is not raw disk space, it is spreading that write and read load across enough machines that no single one becomes a bottleneck, which is exactly the sharding conversation we get to in §18.

### 6.3 Bandwidth and cache sizing

Write bandwidth is trivial: 193 writes a second at roughly 500 bytes each is about 100 KB per second, nothing to lose sleep over. Read bandwidth at 19,300 requests a second, each maybe 500 bytes of response, comes to around 10 MB per second, still modest for a redirect payload that is mostly just a URL string.

Cache sizing follows the classic 80/20 pattern seen across almost every caching system: a relatively small, recently-created and frequently-visited slice of URLs accounts for the vast majority of redirect traffic. At this scale, caching that hot 20% comfortably fits in tens of gigabytes of memory, well within what a single Redis cluster handles without breaking a sweat.

### 6.4 A quick gut check: what if we are wrong by 10x

![A design worth trusting should not fall over just because the estimate was conservative](../images/design-url-shortener/1785227825923-208208775.png)

*A design worth trusting should not fall over just because the estimate was conservative*

Any estimate handed to an interviewer should survive being wrong by a wide margin, because real traffic projections usually are wrong. If actual peak load came in at 10 times what §6 assumes, roughly a million reads a second, does this design survive? Yes, and that is precisely the point of building it around horizontal scaling from the start: more redirect service instances, more cache nodes, and more database shards are all the same lever pulled harder, nothing about the architecture itself needs to change, only the number of machines running it.

---

## 7. High-Level Architecture

![Every moving part in one picture: the load balancer routes creates to the shortening service and redirects to the redirect service, which leans on cache before the database, while click events flow through a queue into analytics, all watched over by monitoring](../images/design-url-shortener/1785227827447-945932458.png)

*Every moving part in one picture: the load balancer routes creates to the shortening service and redirects to the redirect service, which leans on cache before the database, while click events flow through a queue into analytics, all watched over by monitoring*

This is the full picture. Everything from here to the end of this section, the write path, the read path, the microservices breakdown, the load balancer and cache zoomed in, is really just a closer look at one piece of what is already shown above.

Here is the idea that shapes everything else in this design: writing a new short URL and reading (redirecting) an existing one are two completely different jobs, with wildly different volumes, and there is no good reason to force them through the same code path. Think of it like a restaurant that separates the kitchen crew cooking orders from the counter staff handing out to-go bags, both matter, but they scale independently and fail independently.

### 7.1 The write path

![Creating a short URL is a straightforward trip from the client to a service to the database](../images/design-url-shortener/1785227828913-944978739.png)

*Creating a short URL is a straightforward trip from the client to a service to the database*

A client sends a long URL to the shortening service. That service does its job, generates or validates a short code, writes the mapping, and hands back a finished short URL. Nothing fancy, and it does not need to be, because this path only sees a couple hundred requests a second.

### 7.2 The read path

![Resolving a short URL leans on the cache first, only reaching the database when it has to](../images/design-url-shortener/1785227830397-797787525.png)

*Resolving a short URL leans on the cache first, only reaching the database when it has to*

A client visits a short URL. The redirect service checks the cache first, and only falls through to the database on a miss. This path is where nearly all the traffic lives, so it is built, and scaled, completely differently from the write path.

Both paths sit behind the same load balancer, but from there they diverge into two independently-scalable services. Given the 100:1 read-to-write ratio from §6, it should come as no surprise that the redirect service ends up running on far more machines than the shortening service.

It is worth being honest that this split adds real operational cost too, two services to deploy and monitor instead of one, a bit more coordination when the API contract between them changes. That cost is worth paying here specifically because the two paths have such wildly different traffic profiles, a hundred to one, that scaling them together would mean either starving the read path or wildly over-provisioning the write path, there is no single sizing that fits both well.

### 7.3 Reading that diagram left to right

Follow the two arrows leaving the load balancer and the whole design falls into place. A **create** request goes to the shortening service, which asks the id generator service for a code and writes straight to the database, there is no cache involved on this path at all, since a brand new mapping has nothing to cache yet. A **redirect** request goes to the redirect service, which checks the cache first and only reaches the database on a miss. Off to the side, every redirect also fires a click event onto a queue, which an analytics service drains asynchronously into its own dedicated store, completely decoupled from the two paths that actually serve users. Monitoring watches both services from the outside, which is why it is drawn with a dashed line rather than sitting in the request path itself.

### 7.4 Microservices Architecture

![Each responsibility lives in its own service: an API gateway fronts everything, and each service owns its own dependency, not a shared do-everything database](../images/design-url-shortener/1785227831913-475494655.png)

*Each responsibility lives in its own service: an API gateway fronts everything, and each service owns its own dependency, not a shared do-everything database*

Zooming into "the backend" as a single blob hides an important decision: this is not one application, it is a handful of small, independently deployable services, each owning a narrow responsibility, sitting behind a shared **API gateway** that handles routing, authentication, and rate limiting once, instead of every service reimplementing it separately.

The **shortening service** and **redirect service** are the two you have already met. The **user service** is new here, it owns everything related to accounts, login, and "show me my links", backed by its own database, deliberately kept separate from the URL table itself. Splitting it out means the team that owns user accounts can change that schema, deploy on their own schedule, and scale independently, without ever touching the code path a redirect actually depends on. That isolation is the entire point of a microservices architecture: a bug or a slow deploy in the user service should never be able to take down a redirect.

### 7.5 Zooming into the load balancer itself

![A global layer routes to the nearest region; a regional layer then spreads load across instances there](../images/design-url-shortener/1785227833612-481691099.png)

*A global layer routes to the nearest region; a regional layer then spreads load across instances there*

One box labeled "load balancer" hides a real, two-tier structure once you zoom in. A global layer, usually DNS-based or an anycast setup, first routes an incoming request to the nearest healthy region. Only after that does a regional load balancer spread traffic across the actual app server instances running there. This two-tier shape is exactly why the multi-region replication discussed in §18 is worth the complexity, without it, that first global routing decision would have nowhere useful to send traffic.

### 7.6 Zooming into the cache layer

![The redirect service talks to a small cluster of cache nodes, not a single instance](../images/design-url-shortener/1785227835433-669578393.png)

*The redirect service talks to a small cluster of cache nodes, not a single instance*

The same is true of "the cache." In practice this is a small cluster of Redis nodes, not one machine, both for capacity (the tens of gigabytes estimated in §6 rarely fits comfortably on a single node once you leave room for overhead) and for availability (one cache node restarting should not mean every redirect suddenly misses and floods the database at once).

### 7.7 What is actually inside the redirect service

![A request handler that tries the cache first, and only falls back to the database logic when it has to](../images/design-url-shortener/1785396513107-189013212.png)

*A request handler that tries the cache first, and only falls back to the database logic when it has to*

Inside that one box called "redirect service" sits a request handler, a cache client, and a small piece of fallback logic that only activates on a cache miss. Keeping that fallback logic isolated from the main hot path matters, it means the common case, a cache hit, never pays the cost of even checking whether a database connection is healthy.

---

## 8. Core Components

![Two paths, each with their own supporting piece: the write path leans on the id generator, the read path leans on the cache](../images/design-url-shortener/1785227838597-399490010.png)

*Two paths, each with their own supporting piece: the write path leans on the id generator, the read path leans on the cache*

Let's walk through each piece and be honest about why it exists as its own thing, rather than just being a function buried inside a bigger service.

### 8.1 Shortening Service

**What it does:** takes a long URL (plus an optional custom alias or expiration date), gets a guaranteed-unique short code, and writes the mapping to the database.

**Why it is separate:** writes are rare enough, and can tolerate slightly more latency, that this service can be deployed, rate-limited, and scaled on a completely different schedule than the read path, without ever risking the thing users actually depend on every second of the day.

### 8.2 Redirect Service

**What it does:** takes a short code, resolves it to a long URL (cache first, database as a fallback), and issues the HTTP redirect.

**Why it is separate:** this is the single most latency-sensitive, highest-traffic piece of the entire system. Isolating it means it can be scaled far more aggressively, and protected far more carefully, than anything else here.

### 8.3 ID Generator

**What it does:** hands out short codes that are guaranteed unique across every instance of the shortening service, without requiring those instances to constantly check in with each other.

**Why it deserves its own section later:** get this wrong, and it quietly becomes the single most dangerous bottleneck in the whole design. §23 and §24 go into exactly why.

### 8.4 Cache Layer

**What it does:** absorbs the overwhelming majority of redirect lookups, so the database only ever sees a small slice of real read traffic.

### 8.5 Analytics Service

**What it does:** consumes click events off a queue and rolls them up into click counts, referrer breakdowns, and rough geography, entirely disconnected from the redirect path itself, so a slow analytics pipeline can never slow down an actual redirect.

### 8.6 How these five pieces actually talk to each other

None of these components exist in isolation, and it is worth being explicit about the boundaries. The shortening service only ever talks to the id generator and the database, never directly to the cache, since a fresh write does not need to warm the cache itself, the very first read will do that naturally. The redirect service only ever talks to the cache and the database, never to the id generator, since resolving an existing code never requires minting a new one. Keeping these boundaries strict is not just tidy, it means each component can be deployed, scaled, and debugged in isolation without needing to reason about the entire system at once.

---

## 9. API Design

The public surface here is intentionally tiny. Two endpoints carry nearly all the traffic this system will ever see; everything else exists to support link management and analytics.

### 9.1 Creating a short URL

**json**

```json
POST /api/v1/urls
Headers: Idempotency-Key: <client-generated-uuid>
Body: {
  "longUrl": "https://example.com/a/very/long/path?with=query",
  "customAlias": "summer-sale",       // optional
  "expiresAt": "2031-01-01T00:00:00Z"  // optional
}

Response 201:
{
  "shortUrl": "https://short.ly/a1B2c3D",
  "longUrl": "https://example.com/a/very/long/path?with=query",
  "expiresAt": "2031-01-01T00:00:00Z"
}
```

> **Why an idempotency key**
> 
> Networks are unreliable. A client might send a create request, lose the response to a timeout, and retry, even though the server actually succeeded the first time. Without an idempotency key, that retry creates a second, wasted mapping for the exact same URL. With one, the server recognizes the retry and simply returns the original short URL again.

### 9.2 Resolving a short URL

**json**

```json
GET /{shortCode}
Response: 302 Found
Location: https://example.com/a/very/long/path?with=query
```

### 9.3 Managing and inspecting a link

**json**

```json
DELETE /api/v1/urls/{shortCode}
Response: 204 No Content

GET /api/v1/urls/{shortCode}/stats
Response 200:
{
  "shortCode": "a1B2c3D",
  "totalClicks": 48213,
  "topReferrers": ["twitter.com", "direct"],
  "createdAt": "2026-01-04T10:00:00Z"
}
```

Notice what is missing: there is no bulk "list all short codes" endpoint anywhere in this API. That is deliberate. An endpoint like that would make it trivial for someone to enumerate every link in the system, which is exactly the kind of information leak this design goes out of its way to avoid.

### 9.4 What a client sees when things go wrong

An API is only as good as its error responses. A client hammering the create endpoint too fast, or asking for a short code that does not exist, should get a response that tells it exactly what happened and what to do next, not a generic 500.

**json**

```json
429 Too Many Requests
{
  "error": "rate_limit_exceeded",
  "retryAfterSeconds": 30
}

404 Not Found
{
  "error": "short_code_not_found",
  "message": "This link does not exist or has expired."
}

409 Conflict
{
  "error": "alias_unavailable",
  "message": "The alias 'summer-sale' is already taken."
}
```

### 9.5 Listing your own links

A signed-in user managing dozens of links needs a way to see all of them without the response ballooning out of control, so this endpoint is paginated by default rather than returning everything at once.

**json**

```json
GET /api/v1/urls?limit=20&cursor=eyJpZCI6...
Headers: Authorization: Bearer <token>

Response 200:
{
  "urls": [
    { "shortCode": "a1B2c3D", "longUrl": "...", "totalClicks": 48213 },
    { "shortCode": "xY7z9Qw", "longUrl": "...", "totalClicks": 112 }
  ],
  "nextCursor": "eyJpZCI6..."
}
```

Cursor-based pagination is preferred here over simple page numbers, since the underlying data can change between requests (new links created, old ones deleted), and a cursor stays stable in a way a raw page offset does not.

---

## 10. Database Design

![The URL is the central entity; everything else, users owning links, click events, hangs off of it](../images/design-url-shortener/1785396513109-267729437.png)

*The URL is the central entity; everything else, users owning links, click events, hangs off of it*

At the center of everything is a single table holding the URL mapping itself: `short_code` (the primary key), `long_url`, an optional `user_id` for links that belong to a signed-in account, `created_at`, `expires_at`, and an `is_active` flag for soft deletes.

The single most important index in the entire database is a unique index on `short_code`. Think about why: every single redirect, all 19,300-plus per second at average load, is a point lookup on exactly that column. Nothing else in this schema gets anywhere near that traffic, so nothing else needs anywhere near that level of indexing care. A secondary index on `user_id` is worth adding too, purely to support "show me my links" without a full table scan.

Click events live in their own table (or, at real scale, their own analytics-optimized store entirely), since they are high-volume and append-only, a fundamentally different access pattern from the low-volume, point-lookup-heavy URL table.

### 10.1 What the hot query actually looks like

It is worth writing out the one query that matters more than every other query in this system combined, purely to make the earlier point about indexing concrete rather than abstract.

**json**

```json
SELECT long_url, expires_at, is_active
FROM urls
WHERE short_code = 'a1B2c3D';
```

With a unique index on `short_code`, this is an O(1)-ish point lookup regardless of whether the table holds a thousand rows or thirty billion. Without that index, it would degrade into a full table scan, which is the single fastest way to turn this entire design into a failure at any real scale.

---

## 11. Data Modeling Decisions

![Since almost every query here is a simple lookup by key, a NoSQL store fits the access pattern naturally](../images/design-url-shortener/1785227841905-140195622.png)

*Since almost every query here is a simple lookup by key, a NoSQL store fits the access pattern naturally*

### 11.1 SQL vs NoSQL

Look closely at how this table actually gets used: almost every single query is "give me the long URL for this short code." There are no complex joins, no multi-table transactions, nothing that benefits from a relational engine's strengths. That access pattern, simple key lookups at enormous scale, is exactly what a **NoSQL key-value or wide-column store** (DynamoDB, Cassandra) is built for, and it scales horizontally in a way that plays naturally with the sharding strategy in §18.

None of this is a knock on relational databases. If the interviewer is not pushing for extreme scale, starting with a plain relational table is a perfectly reasonable, arguably simpler choice, and one that is easy to explain and reason about.

### 11.2 Partitioning and Sharding

Partition by a hash of the short code. Since short codes are, by construction, close to uniformly random, hashing them spreads both storage and write load evenly across shards, with no single shard ever becoming a hot spot the way sharding by creation time or by user account tends to.

### 11.3 Picking an actual technology

![A key-value store gives O(1) lookups on exactly the access pattern this system relies on](../images/design-url-shortener/1785227843400-899229600.png)

*A key-value store gives O(1) lookups on exactly the access pattern this system relies on*

Naming a real technology, rather than just the category "NoSQL", tends to land well in an interview. **DynamoDB** is a strong fit here: it is a managed key-value store that scales horizontally without you having to run the servers yourself, it supports the exact partition-key lookup this system needs, and it has built-in support for a time-to-live field, which maps directly onto the `expires_at` column from §10. **Cassandra** is an equally valid alternative if the team already runs it, or needs multi-region active-active writes that DynamoDB global tables handle differently.

---

## 12. High-Level Data Flow

### 12.1 Write flow

![Three simple steps: send the long URL, save the mapping, get back a short URL](../images/design-url-shortener/1785227845005-471049278.png)

*Three simple steps: send the long URL, save the mapping, get back a short URL*

A client sends a long URL. The shortening service asks the id generator for a fresh, unique code, writes the (short_code, long_url) pair to the database, and returns the finished short URL. Start to finish, this is one database write and one id generation call, nothing more dramatic than that.

### 12.2 Read flow

![The redirect service checks the cache first and only asks the database when it truly has to](../images/design-url-shortener/1785227846459-576782471.png)

*The redirect service checks the cache first and only asks the database when it truly has to*

A client visits a short URL. The redirect service checks the cache. Almost always, especially for anything created in the last few days, that check is a hit, and the response comes back almost immediately. Only on a miss does the database get involved at all, and even then, the cache gets populated right afterward so the next visitor never has to wait.

Notice how differently these two flows treat failure. The write flow (Section 12.1) is not allowed to silently swallow an error, if the database write fails, the client needs to know their link was not actually created, since returning a fake success would leave someone sharing a short URL that quietly leads nowhere. The read flow (Section 12.2), by contrast, is built to bend rather than fail outright whenever it safely can, exactly the availability-over-consistency stance explained in full in Section 19.

---

## 13. Detailed Workflows

### 13.1 The happy path

The two flows in §12 already describe the happy path directly: a valid request, a healthy cache, a healthy database, a clean response. This is what the overwhelming majority of traffic looks like, day in and day out.

### 13.2 When things go wrong

![A cache miss simply falls through to the database, then quietly repopulates the cache for next time](../images/design-url-shortener/1785227849930-472516844.png)

*A cache miss simply falls through to the database, then quietly repopulates the cache for next time*

- **Cache is down:** the redirect service falls back to reading straight from the database. Slower, but still correct.
- **Database is down:** already-cached codes keep resolving just fine; uncached codes fail; new writes get queued or rejected with a clear, retriable error instead of hanging forever.
- **A generated short code collides with an existing one:** exceedingly rare by design (see §24), and handled by simply retrying with a freshly generated code rather than silently clobbering an existing mapping.
- **A create request gets retried:** the idempotency key from §9 makes sure this returns the original short URL instead of minting a wasteful second one.

### 13.3 A concrete walkthrough

![Alice creates a link once; Bob, and everyone else, just uses it](../images/design-url-shortener/1785227851612-583890616.png)

*Alice creates a link once; Bob, and everyone else, just uses it*

Numbers and diagrams are useful, but it helps to ground all of it in one specific story. Alice runs a small online store and wants to share a product page on social media. She pastes her long, ugly product URL into the shortening service and gets back `short.ly/xY7`. That one write touches the id generator once and the database once, and is done in a few milliseconds.

Over the next three days, that link gets shared and reshared, and ten thousand different people, Bob among them, click it. Every single one of those ten thousand redirects is a read, and after the very first one populates the cache, every subsequent click for those three days is served straight from memory, never touching the database again. That lopsided pattern, one write followed by a flood of reads, is not a special case, it is the normal case, and it is exactly why this entire design revolves around protecting the read path above everything else.

---

## 14. Caching Strategy

![Cache hits return instantly; misses fall back to asking the database](../images/design-url-shortener/1785227853095-249045470.png)

*Cache hits return instantly; misses fall back to asking the database*

The entire caching strategy rests on one pattern: **cache-aside**, sometimes called lazy loading. The redirect service checks the cache first, and if the data is not there, it reads from the database and then, importantly, populates the cache itself before responding. Nothing pre-warms the cache proactively, it fills up naturally based on what people are actually clicking.

### 14.1 Eviction and invalidation

Eviction uses **LRU** (least recently used), which fits perfectly here: yesterday viral link naturally ages out of the cache in favor of whatever is popular today, with zero manual intervention required.

Invalidation is handled explicitly rather than passively. When a user deletes a link, that cache entry is removed immediately, we do not want a just-deleted link to keep quietly resolving for however long a TTL happens to have left on it.

> **A word on hot keys**
> 
> One link going viral can dominate the traffic for a single cache key, which is a well-known failure mode covered in depth in the Handling Hot Keys pattern. The fix here is identical: a small, per-instance local cache sitting in front of the shared Redis cache absorbs the very hottest keys before they ever generate load on Redis itself.

### 14.2 Redis, specifically

![Redis brings persistence and richer data structures on top of what a plain in-memory map would give you](../images/design-url-shortener/1785227854614-657911540.png)

*Redis brings persistence and richer data structures on top of what a plain in-memory map would give you*

**Redis** is the natural choice for this cache layer, not just because it is fast, but because it optionally persists to disk, so a cache restart does not necessarily mean starting from a completely cold, empty cache and hammering the database while it refills. Memcached is a lighter, simpler alternative if persistence and richer data structures are not needed, but for a system this dependent on cache behavior, Redis reliability features tend to be worth the extra bit of operational overhead.

---

## 15. Message Queues & Asynchronous Processing

![A click event gets published and forgotten; analytics processes it whenever it gets around to it](../images/design-url-shortener/1785227856099-34115746.png)

*A click event gets published and forgotten; analytics processes it whenever it gets around to it*

Every redirect optionally fires off a small click event, short code, timestamp, referrer, rough geography, onto a queue (Kafka or SQS both work well here). Crucially, the redirect service never waits for that event to be processed. It publishes and moves on, which means a slow or even temporarily broken analytics pipeline can never add so much as a millisecond to an actual user-facing redirect.

A separate analytics consumer reads off that queue at its own pace, batching updates to click counts and referrer breakdowns. If a batch fails, it retries with backoff, and the worst-case outcome is a slightly delayed analytics dashboard, never a broken redirect.

### 15.1 Kafka or SQS

![Kafka keeps a full, replayable history of events; SQS is simpler to operate but does not](../images/design-url-shortener/1785227857510-56081615.png)

*Kafka keeps a full, replayable history of events; SQS is simpler to operate but does not*

**Kafka** is worth reaching for if there is ever a need to replay click events (say, to rebuild an analytics aggregate after a bug), since it retains a full ordered log rather than deleting a message the moment it is consumed. **SQS** is the simpler, fully-managed option if all that is needed is reliable, at-least-once delivery with no replay requirement, and for a first version of this system, that simplicity is a perfectly reasonable place to start.

---

## 16. Load Balancing Strategy

![One load balancer, many identical, stateless servers behind it](../images/design-url-shortener/1785227858947-939262982.png)

*One load balancer, many identical, stateless servers behind it*

An **L7 (application-aware) load balancer** sits in front of both services, since it needs to understand enough about each HTTP request to route it to the shortening service or the redirect service correctly, and to know which backend instances are actually healthy.

Because every request here is fully self-contained, there is no user session to keep pinned to one particular server, session stickiness simply is not a concern this design has to solve for. That leaves the load balancer free to use a simple, effective algorithm like least-connections or round-robin.

### 16.1 Why L7 and not L4

![An L4 balancer only sees IP and port; an L7 balancer can see and route on the actual request](../images/design-url-shortener/1785227860376-856605666.png)

*An L4 balancer only sees IP and port; an L7 balancer can see and route on the actual request*

It is worth being precise about the difference. An **L4 load balancer** makes its routing decision purely from IP address and port, it has no idea what HTTP path is being requested. An **L7 load balancer** reads the actual request and can route a `POST /api/v1/urls` to the shortening service while sending a `GET /{shortCode}` to the redirect service, all through the same public entry point. Given that this system explicitly needs two different backend services behind one address, L7 is not just a nice-to-have here, it is a requirement.

### 16.2 Health checks

The load balancer continuously pings a lightweight health endpoint on every backend instance. An instance that fails a few checks in a row gets pulled out of rotation automatically, before it ever has the chance to serve a real user a broken response.

---

## 17. Scaling Strategy

![More traffic is answered with more servers, nothing more complicated than that](../images/design-url-shortener/1785227861806-160365821.png)

*More traffic is answered with more servers, nothing more complicated than that*

Because both services are stateless, **horizontal scaling** is the primary lever here, adding another instance behind the load balancer scales throughput close to linearly, with no coordination required between instances.

Auto-scaling triggers off request rate and CPU utilization, and given the 100:1 read-to-write ratio, the redirect service fleet ends up far larger than the shortening service fleet almost all of the time. Vertical scaling still has a place for the cache and database tiers, but it hits a ceiling long before horizontal sharding does, which is exactly the conversation in §18.

### 17.1 What actually triggers a scale-out event

![Crossing a CPU threshold is the simplest, most common trigger for adding another instance](../images/design-url-shortener/1785227863313-522165474.png)

*Crossing a CPU threshold is the simplest, most common trigger for adding another instance*

A common, sensible rule: add another instance once average CPU across the fleet crosses roughly 70%, and remove one once it drops comfortably below 30% for a sustained period, with a cooldown window in between so the system does not thrash by scaling up and down every few minutes in response to a brief, noisy spike.

- The shortening service fleet stays comparatively small and steady, since write volume rarely spikes the way read volume does.
- The redirect service fleet is the one that grows and shrinks aggressively with traffic, since it carries essentially all of the load in this system.
- The cache and database tiers scale on a slower, more deliberate cadence, since resharding or adding replicas is a heavier operation than simply adding another stateless app server.

---

## 18. Database Scaling

![The short code is hashed, and that hash decides which shard owns the record](../images/design-url-shortener/1785227864827-257812372.png)

*The short code is hashed, and that hash decides which shard owns the record*

### 18.1 Sharding

The URL table shards by a hash of `short_code`. Because short codes are effectively random, this spreads writes evenly with none of the hot-shard problems that sharding by creation time (everyone writing to "today's" shard at once) or by user (a few power users dominating one shard) would create.

### 18.2 Replication

![Every primary shard has at least one replica standing by](../images/design-url-shortener/1785227866234-417683683.png)

*Every primary shard has at least one replica standing by*

Each shard gets one or more read replicas, which absorb the small fraction of reads that actually miss the cache and reach the database at all. If a primary shard becomes unreachable, a replica is promoted automatically, matching the failover approach in the Removing Single Points of Failure pattern.

### 18.3 Multi-region

For a genuinely global user base, replicating both the cache and the database across regions cuts redirect latency for users far from the primary region, at the cost of the consistency trade-offs discussed next in §19.

### 18.4 Why hashing alone is not quite enough

![Nodes sit at fixed points on a ring; each key belongs to the nearest node clockwise from it](../images/design-url-shortener/1785227867709-720795581.png)

*Nodes sit at fixed points on a ring; each key belongs to the nearest node clockwise from it*

A naive hash-and-mod scheme, `shard = hash(short_code) % number_of_shards`, has one nasty property: the moment you add or remove a single shard, that modulo changes for almost every key in the system, and nearly everything has to move at once. **Consistent hashing** fixes exactly this. Shards sit at fixed points around a conceptual ring, and each key belongs to whichever shard is nearest to it going clockwise. Add a new shard, and it only takes over a small slice of keys from its immediate neighbor, the rest of the ring is completely undisturbed. This is the same underlying idea that powers resharding in DynamoDB and Cassandra under the hood.

---

## 19. Consistency & Availability

![When a network partition forces the issue, this system chooses to keep serving redirects rather than halt](../images/design-url-shortener/1785227869131-610881127.png)

*When a network partition forces the issue, this system chooses to keep serving redirects rather than halt*

The **CAP theorem**, stripped of jargon, says something fairly intuitive: when part of your system loses the ability to talk to another part, you have to pick between giving people a perfectly up-to-date answer or giving them an answer at all. You cannot always promise both.

This design leans **available over strictly consistent** for redirects. Serving a redirect from a slightly stale cache or replica is a far better outcome than returning an error because the absolute latest copy of the data could not be confirmed in time. The one place strong consistency genuinely cannot be compromised is short code uniqueness at creation time, and that guarantee is handled entirely by the id generator design in §24, not by forcing the whole system into strict consistency.

Concretely, "available but slightly stale" means something like this: a user deletes a link, and for the next few seconds, on one particular read replica that has not yet caught up, that link might still resolve successfully instead of returning a clean error. That is a deliberate, accepted trade-off, not a bug, given that the alternative would mean every single redirect had to confirm with every replica before responding, which would make the p99 latency target from §3 completely unreachable.

### 19.1 Not every piece of data needs the same guarantee

![Creating a link needs a hard guarantee against duplicates; a click counter can be a little behind and nobody minds](../images/design-url-shortener/1785227870661-701682161.png)

*Creating a link needs a hard guarantee against duplicates; a click counter can be a little behind and nobody minds*

It is worth stating the consistency requirement per piece of data rather than for the system as a whole, since lumping everything into one blanket policy hides real nuance. **Creating a short code** needs strong consistency, two different long URLs must never silently end up sharing one code. **Resolving a redirect** can tolerate a few seconds of staleness from a lagging replica without anyone noticing. **Click counts** can lag by minutes with zero practical impact, nobody is checking their analytics dashboard to the second. Naming this explicitly, rather than picking one consistency model for the entire system, is exactly the kind of nuance that separates a thoughtful design from a textbook one.

---

## 20. Reliability & Fault Tolerance

![Spreading everything across multiple zones means one zone failing does not mean the system failing](../images/design-url-shortener/1785227872162-435023815.png)

*Spreading everything across multiple zones means one zone failing does not mean the system failing*

- **Redundancy:** every stateless service, and the database and cache alongside it, runs multiple copies spread across multiple availability zones.
- **Failover:** a replica gets promoted automatically the moment the primary it was following becomes unreachable, no human needs to be paged at 3am just to keep redirects working.
- **Disaster recovery:** regular backups of the primary database, plus multi-region replication for the highest tiers of this service, protect against losing an entire region, not just a single machine.

### 20.1 Recovery targets

| Metric | Target |
|---|---|
| RTO (recovery time objective) | Under 5 minutes for a single-zone failure |
| RPO (recovery point objective) | Under 1 minute of data loss in the worst case, thanks to continuous replication |

These two numbers are what actually get discussed in a real production readiness review, RTO is how long an outage is allowed to last before it counts as a real incident, and RPO is how much data, if any, is acceptable to lose in the worst case. Continuous replication to a standby replica is what makes that sub-minute RPO realistic here.

It is worth noting that redundancy is never free, running three copies of every service and database shard roughly triples the baseline infrastructure cost compared to running one of each. That is a trade-off worth stating out loud in an interview rather than glossing over: this design is deliberately paying that cost because the alternative, a redirect service that can go down, fails the very first non-functional requirement listed back in Section 3.

---

## 21. Security Considerations

A URL shortener sits in an unusually exposed position: it exists specifically to make links look trustworthy while hiding where they actually go. That is a genuinely useful feature and also exactly what a phishing campaign wants. Security here is not a checkbox, it is close to the whole game.

- **Authentication and authorization:** only the account that created a link, or an admin, can delete it or see its analytics. Anonymous creation can stay open, but with much tighter rate limits.
- **Encryption:** HTTPS everywhere, for the API and for the redirect itself.
- **Rate limiting:** specifically on the creation endpoint, since that is the one an abuser would hammer to spin up thousands of spam links.
- **Malicious URL screening:** every submitted long URL gets checked against known phishing and malware blacklists at creation time, and periodically rechecked, since a URL that was safe last month is not guaranteed to still be safe today.
- **Open redirect prevention:** strict validation of the long URL format so this service itself can never be repurposed as a generic redirect gadget for someone else's phishing link.

### 21.1 How the rate limiter actually works

![Every request spends one token; an empty bucket means the request gets rejected until it refills](../images/design-url-shortener/1785227873611-908799196.png)

*Every request spends one token; an empty bucket means the request gets rejected until it refills*

A **token bucket** is the standard algorithm for this. Picture a bucket that holds, say, 10 tokens, and refills at a steady rate of 1 token per second. Every incoming request spends one token. Plenty of tokens available means traffic is well within bounds and sails through. An empty bucket means the caller is going faster than the allowed rate, and the request gets rejected with the `429` response shown back in §9, along with a `retryAfterSeconds` hint telling the client exactly how long to wait.

The advantage over a simpler fixed-window counter is that a token bucket naturally tolerates short bursts (spend a few extra tokens all at once, as long as the bucket has them) while still enforcing a steady average rate over time, which matches how real client behavior actually looks far better than a rigid "100 requests per minute, reset on the minute" rule does.

---

## 22. Monitoring & Observability

If the redirect path is the most important part of this system, it should also be the most closely watched part of this system. That means four things working together, not just one dashboard.

- **Logging:** structured logs on every creation and redirect, cache hit or miss included, for debugging and for auditing abuse later.
- **Metrics:** redirect latency at p50/p95/p99, cache hit ratio, error rate, and requests per second, tracked separately for each service.
- **Tracing:** a request traced end to end across the load balancer, redirect service, cache, and database, to see exactly where latency creeps in when it does.
- **Alerting:** pages fire the moment p99 latency drifts up, cache hit ratio drops sharply, or error rates spike, since those three signals are usually the earliest warning of the exact failure scenarios covered in §13.

### 22.1 What actually pages someone at 2am

Not every metric deserves an alert, most just deserve a dashboard. The handful that genuinely justify waking someone up are: redirect p99 latency breaching its target for more than two minutes straight, error rate on the redirect path exceeding 1%, and cache hit ratio dropping below roughly 90% unexpectedly, since that last one is often the earliest sign that something upstream (a bad deploy, a cold cache after a restart) is about to turn into a much bigger problem.

One more habit worth building in early: tag every metric and log line with which service, which shard, and which availability zone it came from. Without that tagging, a p99 latency spike that is actually isolated to one unhealthy shard looks, from a dashboard, identical to a spike affecting the entire fleet, and those two situations call for completely different responses.

---

## 23. Bottlenecks & Single Points of Failure

![A shared, naive id generator forces every write through one place; a pre-built key pool removes that requirement entirely](../images/design-url-shortener/1785227875086-386590945.png)

*A shared, naive id generator forces every write through one place; a pre-built key pool removes that requirement entirely*

- **The id generator:** implemented naively, as a single shared counter, it forces every single write in the entire system to serialize through one component. §24 covers the fix.
- **Hot keys:** one link going viral can concentrate enormous read traffic onto a single cache key, addressed by the local-cache trick from §14.
- **Database write throughput:** a single unsharded database has a hard ceiling on writes no matter how many read replicas sit behind it, which is exactly why §18 shards by short code instead of relying on replication alone.

### 23.1 Two more worth naming

![A single load balancer instance is itself a single point of failure sitting in front of everything else](../images/design-url-shortener/1785227876513-821443480.png)

*A single load balancer instance is itself a single point of failure sitting in front of everything else*

- **The load balancer itself:** a single instance in front of every other redundant piece is still a single point of failure. The standard fix is an active-standby pair sharing a floating IP, exactly the approach covered in the Removing Single Points of Failure pattern.
- **A backed-up analytics queue:** if the analytics consumer falls behind for long enough, the queue itself can grow large enough to become a cost and operational concern, even though it never affects a single user-facing redirect. Monitoring queue depth, not just consumer errors, catches this before it becomes expensive.

---

## 24. Trade-Offs

### 24.1 Generating the short code itself

![Three real options, ordered roughly by how much coordination they require](../images/design-url-shortener/1785227877995-730365639.png)

*Three real options, ordered roughly by how much coordination they require*

| Approach | The good | The bad |
|---|---|---|
| Counter + base62 | Dead simple, guaranteed unique, zero collision checks | Sequential codes are guessable, and a single shared counter needs coordination across every server |
| Random string + collision check | No coordination needed between servers at all | Wastes a growing number of attempts as the keyspace fills up over time |
| Pre-generated key pool | Fast, collision-free, no per-request coordination | One more small service to build, run, and monitor |

This design recommends the **pre-generated key pool**. A small, dedicated key generation service produces batches of guaranteed-unique codes ahead of time and hands them to shortening service instances in chunks, so the hot write path never has to coordinate, or check for collisions, on a single request.

### 24.2 301 vs 302 redirects

![A 301 gets cached by the browser itself; a 302 keeps hitting the server every single time](../images/design-url-shortener/1785227879580-9700110.png)

*A 301 gets cached by the browser itself; a 302 keeps hitting the server every single time*

A 301 (permanent redirect) gets cached by the visitor's browser, which cuts load on the redirect service for repeat visits, but that same browser-side caching means the server, and by extension the analytics pipeline, may never see those repeat visits again. Since accurate click analytics was called out as a real requirement back in §2, this design uses **302** on purpose, trading a bit of server load for genuinely accurate click counts.

### 24.3 Why not just hash the URL itself

![Two genuinely different URLs can, rarely but really, produce the same hash](../images/design-url-shortener/1785227881082-161770293.png)

*Two genuinely different URLs can, rarely but really, produce the same hash*

A tempting shortcut is to skip the id generator entirely and just take an MD5 or SHA hash of the long URL, then truncate it to 7 characters. It is worth explicitly naming why this is a trap. First, hash collisions on a truncated hash are far more likely than most people intuitively expect, and now the write path needs a collision-check-and-retry loop anyway, the exact coordination cost this design was trying to avoid. Second, and more subtly, the same long URL always produces the same short code, which sounds convenient until two different users try to shorten the same URL and unexpectedly end up sharing one link and one set of analytics, quietly breaking the "my link, my clicks" expectation from §2.

---

## 25. Cost Optimization

- **Tiered storage:** move old, rarely-touched analytics data (and eventually, ancient unused URL records) onto cheaper cold storage rather than premium database disks forever.
- **CDN caching:** serving the most popular redirects straight from a CDN edge cuts both latency and origin load in one move.
- **Right-sized cache:** the 80/20 estimate from §6 says the cache only needs to hold the genuinely hot slice of data, over-provisioning cache memory is an easy, avoidable cost to fall into.

### 25.1 A rough sense of where the money goes

At the scale estimated in §6, roughly 15 terabytes of storage and a cache in the tens of gigabytes, storage and cache costs are genuinely modest, typically a few thousand dollars a month on a major cloud provider, dwarfed by the cost of running enough compute to handle 100,000 requests a second at peak. That is precisely why the cache hit ratio matters so much economically, and not only for latency, every percentage point of cache misses translates directly into more database read capacity that has to be paid for around the clock.

---

## 26. Edge Cases

- **A link suddenly goes viral:** handled by the hot-key mitigation in §14 and the CDN caching in §25.
- **A custom alias is already taken:** checked synchronously at creation time, failing clearly rather than silently overwriting someone else's link.
- **An absurdly long input URL:** capped at a sane maximum (2048 characters is a common choice) with a clear validation error beyond that.
- **Someone visits an expired link:** the redirect service checks `expires_at` and `is_active` before redirecting at all, and shows a clear "this link has expired" message instead of a confusing broken redirect.
- **A URL gets edited after creation:** if that is even supported, it must explicitly bust the cache entry rather than hoping a TTL happens to expire soon.

### 26.1 A few more worth naming out loud

- **Two people submit the exact same long URL at the same moment:** both succeed independently and get different short codes, this system does not attempt to deduplicate identical long URLs, since two different users may have very different reasons for wanting their own separate link and their own separate analytics.
- **A short code the id generator hands out happens to spell something offensive:** a small denylist filter on generated codes, checked before handing one out, quietly skips over anything on the list and generates a replacement.
- **The database is fully caught up but the cache still holds a stale value from just before a delete:** covered already by the explicit invalidation in §14, this is precisely the scenario that pattern exists to prevent.

---

## 27. Production Considerations

![New versions of the redirect service roll out to a small slice of traffic first, and only expand once they prove themselves](../images/design-url-shortener/1785227882631-81729084.png)

*New versions of the redirect service roll out to a small slice of traffic first, and only expand once they prove themselves*

The redirect service is the single most important thing to get right during a deployment, so it ships through **canary releases**: a small percentage of traffic first, watched closely, with an automatic rollback the instant latency or error rates so much as twitch in the wrong direction.

Automated tests specifically cover two properties that would be brutal to debug in production if they silently broke: the id generator uniqueness guarantee, and cache invalidation firing correctly on delete. API versioning keeps existing integrations working even as the API evolves underneath them.

### 27.1 Testing this before it ever reaches production

![Unit tests catch logic bugs early; load tests catch the bugs that only show up under real traffic](../images/design-url-shortener/1785227884065-499840648.png)

*Unit tests catch logic bugs early; load tests catch the bugs that only show up under real traffic*

**Unit tests** cover the pieces that are easy to get subtly wrong: the base62 encoder round-trips correctly, the id generator never hands out a duplicate within a single batch, cache invalidation actually fires on every delete path. **Load tests** are just as important and easy to skip, deliberately hammering a staging environment at the peak numbers from §6 is the only real way to find out whether the cache hit ratio, connection pool sizes, and auto-scaling triggers actually behave the way §14 through §17 assume they will, before real users find out the hard way.

---

## 28. Future Improvements

- Custom branded domains, so a business can use their own domain instead of the shared one.
- QR codes generated automatically alongside every short link.
- Richer analytics: device breakdowns, click heatmaps over time, geographic maps rather than a flat country list.
- A bulk shortening endpoint for programmatic, high-volume use cases.
- Rotating or A/B redirect targets behind a single, stable short URL.

### 28.1 A little more on each

**Custom domains** matter most to business customers who do not want their brand diluted by a shared, generic short domain, it is a small technical change (a domain-to-account lookup at redirect time) with an outsized effect on how professional the product feels.

**Richer analytics** is usually the single most requested feature once a business starts actually relying on this service for marketing, a flat click count stops being enough the moment someone wants to know which campaign, which country, or which device actually drove the traffic.

**Bulk shortening** matters for programmatic customers, an e-commerce catalog with a million products wants to shorten a million URLs through one API call, not one at a time.

---

## 29. Follow-Up Questions

1. "What happens if one link starts getting a million redirects a second?" Point back to the hot-key mitigation in §14 and the CDN layer in §25.
2. "How would you stop someone from scraping every short URL in the system?" No bulk listing endpoint, and codes are randomized rather than sequential, so there is nothing predictable to enumerate.
3. "How would you add support for custom branded domains per customer?" A domain-to-account mapping consulted at redirect time, otherwise the flow is identical.
4. "How would you swap out the id generation scheme with zero downtime?" Run the old and new schemes side by side behind a feature flag, and cut traffic over gradually.
5. "What if two data centers each think they are the primary at the same time?" That is the split-brain scenario from the Failure Detection pattern, and it is resolved with quorum-based leader election, never by letting both sides keep accepting writes.

- "How would you version the API without breaking existing integrations?" URL-based versioning (`/api/v1/`, then `/api/v2/` alongside it), with the old version kept alive on a clearly communicated deprecation timeline.
- "How would you detect and take down a link once it is reported as malicious after the fact?" A takedown endpoint flips `is_active` to false immediately, which is instantly visible everywhere since it is checked on every single redirect, no cache purge race condition to worry about.

---

## 30. Final Architecture Diagram

![Everything from this document in one picture: a split write and read path, a cache in front of a sharded database, and an async queue feeding analytics](../images/design-url-shortener/1785227885563-723035076.png)

*Everything from this document in one picture: a split write and read path, a cache in front of a sharded database, and an async queue feeding analytics*

Pull back far enough and every earlier section is really just an elaboration on this one small picture: requests split cleanly into a write path and a read path (§7-8), the read path leans on a cache before ever touching the database (§12, §14), the database itself is sharded and replicated to survive real scale (§18), and analytics rides along asynchronously on a queue, entirely out of the way of the actual user experience (§15). Every number in §6 exists to justify exactly this shape, and every trade-off in §24 exists to explain why it looks like this instead of something simpler.

---

---

## Complete Code Implementation

Everything so far has described the shape of the system. This section makes it concrete with real, working Java, the four pieces that actually carry the write and read paths described in §7 through §13. This is not pseudocode, it is a genuine implementation that could be dropped into a real service with minimal changes.

### Base62Encoder

The smallest building block in the whole system: turning a plain incrementing number into a short, URL-safe string, and being able to reverse that conversion.

**java**

```java
final class Base62Encoder {

    private static final String ALPHABET =
        "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";
    private static final int BASE = ALPHABET.length();
    private static final int CODE_LENGTH = 7;

    public static String encode(long id) {
        StringBuilder sb = new StringBuilder();
        long value = id;
        while (value > 0) {
            sb.append(ALPHABET.charAt((int) (value % BASE)));
            value /= BASE;
        }
        while (sb.length() < CODE_LENGTH) {
            sb.append(ALPHABET.charAt(0));
        }
        return sb.reverse().toString();
    }

    public static long decode(String shortCode) {
        long value = 0;
        for (char ch : shortCode.toCharArray()) {
            value = value * BASE + ALPHABET.indexOf(ch);
        }
        return value;
    }
}

public class Main {
    public static void main(String[] args) {
        long id = 125;
        String code = Base62Encoder.encode(id);
        long decoded = Base62Encoder.decode(code);
        System.out.println("id=" + id + " -> code=" + code + " -> decoded=" + decoded);
    }
}
```

**python**

```python
class Base62Encoder:
    ALPHABET = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
    BASE = len(ALPHABET)
    CODE_LENGTH = 7

    @staticmethod
    def encode(id_value):
        chars = []
        value = id_value
        while value > 0:
            chars.append(Base62Encoder.ALPHABET[value % Base62Encoder.BASE])
            value //= Base62Encoder.BASE
        while len(chars) < Base62Encoder.CODE_LENGTH:
            chars.append(Base62Encoder.ALPHABET[0])
        return "".join(reversed(chars))

    @staticmethod
    def decode(short_code):
        value = 0
        for ch in short_code:
            value = value * Base62Encoder.BASE + Base62Encoder.ALPHABET.index(ch)
        return value


if __name__ == "__main__":
    id_value = 125
    code = Base62Encoder.encode(id_value)
    decoded = Base62Encoder.decode(code)
    print(f"id={id_value} -> code={code} -> decoded={decoded}")
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Base62Encoder {
public:
    static const string ALPHABET;
    static const int BASE = 62;
    static const int CODE_LENGTH = 7;

    static string encode(long long id) {
        string result;
        long long value = id;
        while (value > 0) {
            result += ALPHABET[value % BASE];
            value /= BASE;
        }
        while ((int)result.size() < CODE_LENGTH) {
            result += ALPHABET[0];
        }
        reverse(result.begin(), result.end());
        return result;
    }

    static long long decode(const string& shortCode) {
        long long value = 0;
        for (char ch : shortCode) {
            value = value * BASE + ALPHABET.find(ch);
        }
        return value;
    }
};

const string Base62Encoder::ALPHABET = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";

int main() {
    long long id = 125;
    string code = Base62Encoder::encode(id);
    long long decoded = Base62Encoder::decode(code);
    cout << "id=" << id << " -> code=" << code << " -> decoded=" << decoded << endl;
    return 0;
}
```

```java
public final class Base62Encoder {

    private static final String ALPHABET =
        "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";
    private static final int BASE = ALPHABET.length();
    private static final int CODE_LENGTH = 7;

    public static String encode(long id) {
        StringBuilder sb = new StringBuilder();
        long value = id;
        while (value > 0) {
            sb.append(ALPHABET.charAt((int) (value % BASE)));
            value /= BASE;
        }
        while (sb.length() < CODE_LENGTH) {
            sb.append(ALPHABET.charAt(0));
        }
        return sb.reverse().toString();
    }

    public static long decode(String shortCode) {
        long value = 0;
        for (char ch : shortCode.toCharArray()) {
            value = value * BASE + ALPHABET.indexOf(ch);
        }
        return value;
    }
}
```

### IdGeneratorService

This is the pre-generated key pool approach recommended back in §24. Rather than every shortening request coordinating over the network to get a globally unique number, each service instance keeps a small local block of ids in memory and only reaches out for a fresh block when it runs low.

**java**

```java
import java.util.concurrent.atomic.AtomicLong;

interface IdRangeRepository {
    long reserveNextBlock(int blockSize);
}

// a trivial in-memory stand-in, a real implementation would atomically
// increment a counter row in the database
class InMemoryIdRangeRepository implements IdRangeRepository {
    private final AtomicLong nextBlockStart = new AtomicLong(0);

    public synchronized long reserveNextBlock(int blockSize) {
        long start = nextBlockStart.get();
        nextBlockStart.addAndGet(blockSize);
        return start;
    }
}

class IdGeneratorService {

    private static final int BLOCK_SIZE = 1000;

    private final IdRangeRepository idRangeRepository;
    private final AtomicLong currentId = new AtomicLong(0);
    private final AtomicLong maxIdInBlock = new AtomicLong(0);
    private final Object lock = new Object();

    IdGeneratorService(IdRangeRepository idRangeRepository) {
        this.idRangeRepository = idRangeRepository;
    }

    long nextId() {
        long id = currentId.incrementAndGet();
        if (id > maxIdInBlock.get()) {
            synchronized (lock) {
                // Double-checked: another thread may have already refilled the block.
                if (id > maxIdInBlock.get()) {
                    allocateNewBlock();
                    id = currentId.incrementAndGet();
                }
            }
        }
        return id;
    }

    private void allocateNewBlock() {
        // Atomically reserves the next BLOCK_SIZE ids in a single database
        // round trip, so no other instance can ever claim the same range.
        long blockStart = idRangeRepository.reserveNextBlock(BLOCK_SIZE);
        currentId.set(blockStart);
        maxIdInBlock.set(blockStart + BLOCK_SIZE);
    }
}

public class Main {
    public static void main(String[] args) {
        IdGeneratorService idGeneratorService = new IdGeneratorService(new InMemoryIdRangeRepository());
        for (int i = 0; i < 5; i++) {
            System.out.println("Generated id: " + idGeneratorService.nextId());
        }
    }
}
```

**python**

```python
import threading


class IdRangeRepository:
    def reserve_next_block(self, block_size):
        raise NotImplementedError


# a trivial in-memory stand-in, a real implementation would atomically
# increment a counter row in the database
class InMemoryIdRangeRepository(IdRangeRepository):
    def __init__(self):
        self._next_block_start = 0
        self._lock = threading.Lock()

    def reserve_next_block(self, block_size):
        with self._lock:
            start = self._next_block_start
            self._next_block_start += block_size
            return start


class IdGeneratorService:
    BLOCK_SIZE = 1000

    def __init__(self, id_range_repository):
        self._id_range_repository = id_range_repository
        self._current_id = 0
        self._max_id_in_block = 0
        self._lock = threading.Lock()

    def next_id(self):
        with self._lock:
            self._current_id += 1
            if self._current_id > self._max_id_in_block:
                self._allocate_new_block()
                self._current_id += 1
            return self._current_id

    def _allocate_new_block(self):
        # Atomically reserves the next BLOCK_SIZE ids in a single database
        # round trip, so no other instance can ever claim the same range.
        block_start = self._id_range_repository.reserve_next_block(self.BLOCK_SIZE)
        self._current_id = block_start
        self._max_id_in_block = block_start + self.BLOCK_SIZE


if __name__ == "__main__":
    id_generator_service = IdGeneratorService(InMemoryIdRangeRepository())
    for _ in range(5):
        print(f"Generated id: {id_generator_service.next_id()}")
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class IdRangeRepository {
public:
    virtual long long reserveNextBlock(int blockSize) = 0;
    virtual ~IdRangeRepository() = default;
};

// a trivial in-memory stand-in, a real implementation would atomically
// increment a counter row in the database
class InMemoryIdRangeRepository : public IdRangeRepository {
    long long nextBlockStart = 0;
    mutex mtx;
public:
    long long reserveNextBlock(int blockSize) override {
        lock_guard<mutex> guard(mtx);
        long long start = nextBlockStart;
        nextBlockStart += blockSize;
        return start;
    }
};

class IdGeneratorService {
    static const int BLOCK_SIZE = 1000;
    IdRangeRepository& idRangeRepository;
    long long currentId = 0;
    long long maxIdInBlock = 0;
    mutex lockMtx;

public:
    IdGeneratorService(IdRangeRepository& idRangeRepository) : idRangeRepository(idRangeRepository) {}

    long long nextId() {
        lock_guard<mutex> guard(lockMtx);
        currentId++;
        if (currentId > maxIdInBlock) {
            allocateNewBlock();
            currentId++;
        }
        return currentId;
    }

private:
    void allocateNewBlock() {
        // Atomically reserves the next BLOCK_SIZE ids in a single database
        // round trip, so no other instance can ever claim the same range.
        long long blockStart = idRangeRepository.reserveNextBlock(BLOCK_SIZE);
        currentId = blockStart;
        maxIdInBlock = blockStart + BLOCK_SIZE;
    }
};

int main() {
    InMemoryIdRangeRepository repo;
    IdGeneratorService idGeneratorService(repo);
    for (int i = 0; i < 5; i++) {
        cout << "Generated id: " << idGeneratorService.nextId() << endl;
    }
    return 0;
}
```

```java
@Service
public class IdGeneratorService {

    private static final int BLOCK_SIZE = 1000;

    private final IdRangeRepository idRangeRepository;
    private final AtomicLong currentId = new AtomicLong(0);
    private final AtomicLong maxIdInBlock = new AtomicLong(0);
    private final Object lock = new Object();

    public IdGeneratorService(IdRangeRepository idRangeRepository) {
        this.idRangeRepository = idRangeRepository;
    }

    public long nextId() {
        long id = currentId.incrementAndGet();
        if (id > maxIdInBlock.get()) {
            synchronized (lock) {
                // Double-checked: another thread may have already refilled the block.
                if (id > maxIdInBlock.get()) {
                    allocateNewBlock();
                    id = currentId.incrementAndGet();
                }
            }
        }
        return id;
    }

    private void allocateNewBlock() {
        // Atomically reserves the next BLOCK_SIZE ids in a single database
        // round trip, so no other instance can ever claim the same range.
        long blockStart = idRangeRepository.reserveNextBlock(BLOCK_SIZE);
        currentId.set(blockStart);
        maxIdInBlock.set(blockStart + BLOCK_SIZE);
    }
}
```

> **Why this scales**
> 
> A network round trip only happens once every 1,000 ids handed out, not once per id. At the 193 writes per second average from §6, a single instance touches the database for a fresh block roughly once every five seconds, nowhere close to a bottleneck.

### UrlMapping

The plain entity behind the schema described back in §10.

**java**

```java
import java.time.Instant;

class UrlMapping {
    private String shortCode;
    private String longUrl;
    private String userId;       // nullable, anonymous links allowed
    private Instant createdAt;
    private Instant expiresAt;   // nullable, links can live forever
    private boolean isActive;

    String getShortCode() { return shortCode; }
    void setShortCode(String shortCode) { this.shortCode = shortCode; }
    String getLongUrl() { return longUrl; }
    void setLongUrl(String longUrl) { this.longUrl = longUrl; }
    void setUserId(String userId) { this.userId = userId; }
    void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }
    void setExpiresAt(Instant expiresAt) { this.expiresAt = expiresAt; }
    void setActive(boolean active) { isActive = active; }

    public boolean isExpired() {
        return expiresAt != null && Instant.now().isAfter(expiresAt);
    }

    public boolean isResolvable() {
        return isActive && !isExpired();
    }
}

public class Main {
    public static void main(String[] args) {
        UrlMapping mapping = new UrlMapping();
        mapping.setShortCode("a1B2c3D");
        mapping.setLongUrl("https://example.com/a/very/long/path");
        mapping.setCreatedAt(Instant.now());
        mapping.setActive(true);

        System.out.println("Is resolvable: " + mapping.isResolvable());
    }
}
```

**python**

```python
from datetime import datetime, timezone


class UrlMapping:
    def __init__(self):
        self.short_code = None
        self.long_url = None
        self.user_id = None          # nullable, anonymous links allowed
        self.created_at = None
        self.expires_at = None       # nullable, links can live forever
        self.is_active = False

    def is_expired(self):
        return self.expires_at is not None and datetime.now(timezone.utc) > self.expires_at

    def is_resolvable(self):
        return self.is_active and not self.is_expired()


if __name__ == "__main__":
    mapping = UrlMapping()
    mapping.short_code = "a1B2c3D"
    mapping.long_url = "https://example.com/a/very/long/path"
    mapping.created_at = datetime.now(timezone.utc)
    mapping.is_active = True

    print(f"Is resolvable: {mapping.is_resolvable()}")
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;
using Clock = chrono::system_clock;

class UrlMapping {
public:
    string shortCode;
    string longUrl;
    string userId;                        // empty means anonymous links allowed
    Clock::time_point createdAt;
    optional<Clock::time_point> expiresAt; // nullopt means links can live forever
    bool isActive = false;

    bool isExpired() const {
        return expiresAt.has_value() && Clock::now() > expiresAt.value();
    }

    bool isResolvable() const {
        return isActive && !isExpired();
    }
};

int main() {
    UrlMapping mapping;
    mapping.shortCode = "a1B2c3D";
    mapping.longUrl = "https://example.com/a/very/long/path";
    mapping.createdAt = Clock::now();
    mapping.isActive = true;

    cout << "Is resolvable: " << (mapping.isResolvable() ? "true" : "false") << endl;
    return 0;
}
```

```java
public class UrlMapping {
    private String shortCode;
    private String longUrl;
    private String userId;       // nullable, anonymous links allowed
    private Instant createdAt;
    private Instant expiresAt;   // nullable, links can live forever
    private boolean isActive;

    // constructor, getters and setters omitted for brevity

    public boolean isExpired() {
        return expiresAt != null && Instant.now().isAfter(expiresAt);
    }

    public boolean isResolvable() {
        return isActive && !isExpired();
    }
}
```

### ShorteningService

The full write path from §12.1: validate the input, get a unique code, persist the mapping, hand back the finished short URL. A custom alias skips the id generator entirely and instead runs an availability check.

**java**

```java
import java.time.Instant;
import java.util.*;
import java.util.concurrent.atomic.AtomicLong;

// ---- Base62Encoder (shared with the id-generation building block) ----
class Base62Encoder {
    private static final String ALPHABET =
        "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";
    private static final int BASE = ALPHABET.length();
    private static final int CODE_LENGTH = 7;

    static String encode(long id) {
        StringBuilder sb = new StringBuilder();
        long value = id;
        while (value > 0) {
            sb.append(ALPHABET.charAt((int) (value % BASE)));
            value /= BASE;
        }
        while (sb.length() < CODE_LENGTH) {
            sb.append(ALPHABET.charAt(0));
        }
        return sb.reverse().toString();
    }
}

// ---- Id generation building block ----
interface IdRangeRepository {
    long reserveNextBlock(int blockSize);
}

class InMemoryIdRangeRepository implements IdRangeRepository {
    private final AtomicLong nextBlockStart = new AtomicLong(0);
    public synchronized long reserveNextBlock(int blockSize) {
        long start = nextBlockStart.get();
        nextBlockStart.addAndGet(blockSize);
        return start;
    }
}

class IdGeneratorService {
    private static final int BLOCK_SIZE = 1000;
    private final IdRangeRepository idRangeRepository;
    private final AtomicLong currentId = new AtomicLong(0);
    private final AtomicLong maxIdInBlock = new AtomicLong(0);
    private final Object lock = new Object();

    IdGeneratorService(IdRangeRepository idRangeRepository) {
        this.idRangeRepository = idRangeRepository;
    }

    long nextId() {
        long id = currentId.incrementAndGet();
        if (id > maxIdInBlock.get()) {
            synchronized (lock) {
                if (id > maxIdInBlock.get()) {
                    allocateNewBlock();
                    id = currentId.incrementAndGet();
                }
            }
        }
        return id;
    }

    private void allocateNewBlock() {
        long blockStart = idRangeRepository.reserveNextBlock(BLOCK_SIZE);
        currentId.set(blockStart);
        maxIdInBlock.set(blockStart + BLOCK_SIZE);
    }
}

// ---- UrlMapping ----
class UrlMapping {
    private String shortCode;
    private String longUrl;
    private String userId;
    private Instant createdAt;
    private Instant expiresAt;
    private boolean isActive;

    String getShortCode() { return shortCode; }
    void setShortCode(String shortCode) { this.shortCode = shortCode; }
    String getLongUrl() { return longUrl; }
    void setLongUrl(String longUrl) { this.longUrl = longUrl; }
    void setUserId(String userId) { this.userId = userId; }
    void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }
    void setExpiresAt(Instant expiresAt) { this.expiresAt = expiresAt; }
    void setActive(boolean active) { isActive = active; }
}

// ---- supporting interfaces/exceptions this service needs ----
interface UrlRepository {
    boolean existsByShortCode(String shortCode);
    void save(UrlMapping mapping);
}

class InMemoryUrlRepository implements UrlRepository {
    private final Map<String, UrlMapping> store = new HashMap<>();
    public boolean existsByShortCode(String shortCode) { return store.containsKey(shortCode); }
    public void save(UrlMapping mapping) {
        if (store.containsKey(mapping.getShortCode())) {
            throw new DuplicateKeyException(mapping.getShortCode());
        }
        store.put(mapping.getShortCode(), mapping);
    }
}

interface UrlValidator {
    void validate(String longUrl);
}

class SimpleUrlValidator implements UrlValidator {
    public void validate(String longUrl) {
        if (longUrl == null || !(longUrl.startsWith("http://") || longUrl.startsWith("https://"))) {
            throw new IllegalArgumentException("Invalid URL: " + longUrl);
        }
    }
}

class AliasUnavailableException extends RuntimeException {
    AliasUnavailableException(String alias) { super("Alias already taken: " + alias); }
}

class DuplicateKeyException extends RuntimeException {
    DuplicateKeyException(String key) { super("Duplicate key: " + key); }
}

// ---- ShorteningService itself ----
class ShorteningService {

    private final IdGeneratorService idGeneratorService;
    private final UrlRepository urlRepository;
    private final UrlValidator urlValidator;

    ShorteningService(IdGeneratorService idGeneratorService,
                       UrlRepository urlRepository,
                       UrlValidator urlValidator) {
        this.idGeneratorService = idGeneratorService;
        this.urlRepository = urlRepository;
        this.urlValidator = urlValidator;
    }

    UrlMapping createShortUrl(String longUrl, String customAlias,
                               Instant expiresAt, String userId) {
        urlValidator.validate(longUrl);  // length, format, blacklist check

        String shortCode;
        if (customAlias != null) {
            if (urlRepository.existsByShortCode(customAlias)) {
                throw new AliasUnavailableException(customAlias);
            }
            shortCode = customAlias;
        } else {
            shortCode = Base62Encoder.encode(idGeneratorService.nextId());
        }

        UrlMapping mapping = new UrlMapping();
        mapping.setShortCode(shortCode);
        mapping.setLongUrl(longUrl);
        mapping.setUserId(userId);
        mapping.setCreatedAt(Instant.now());
        mapping.setExpiresAt(expiresAt);
        mapping.setActive(true);

        try {
            urlRepository.save(mapping);
        } catch (DuplicateKeyException e) {
            if (customAlias != null) throw new AliasUnavailableException(customAlias);
            mapping.setShortCode(Base62Encoder.encode(idGeneratorService.nextId()));
            urlRepository.save(mapping);
        }
        return mapping;
    }
}

public class Main {
    public static void main(String[] args) {
        ShorteningService shorteningService = new ShorteningService(
            new IdGeneratorService(new InMemoryIdRangeRepository()),
            new InMemoryUrlRepository(),
            new SimpleUrlValidator()
        );

        UrlMapping mapping = shorteningService.createShortUrl(
            "https://example.com/a/very/long/path?with=query", null, null, "user-1");

        System.out.println("Short code: " + mapping.getShortCode());
        System.out.println("Long URL: " + mapping.getLongUrl());
    }
}
```

**python**

```python
import threading
from datetime import datetime, timezone


# ---- Base62Encoder (shared with the id-generation building block) ----
class Base62Encoder:
    ALPHABET = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
    BASE = len(ALPHABET)
    CODE_LENGTH = 7

    @staticmethod
    def encode(id_value):
        chars = []
        value = id_value
        while value > 0:
            chars.append(Base62Encoder.ALPHABET[value % Base62Encoder.BASE])
            value //= Base62Encoder.BASE
        while len(chars) < Base62Encoder.CODE_LENGTH:
            chars.append(Base62Encoder.ALPHABET[0])
        return "".join(reversed(chars))


# ---- Id generation building block ----
class IdRangeRepository:
    def reserve_next_block(self, block_size):
        raise NotImplementedError


class InMemoryIdRangeRepository(IdRangeRepository):
    def __init__(self):
        self._next_block_start = 0
        self._lock = threading.Lock()

    def reserve_next_block(self, block_size):
        with self._lock:
            start = self._next_block_start
            self._next_block_start += block_size
            return start


class IdGeneratorService:
    BLOCK_SIZE = 1000

    def __init__(self, id_range_repository):
        self._id_range_repository = id_range_repository
        self._current_id = 0
        self._max_id_in_block = 0
        self._lock = threading.Lock()

    def next_id(self):
        with self._lock:
            self._current_id += 1
            if self._current_id > self._max_id_in_block:
                self._allocate_new_block()
                self._current_id += 1
            return self._current_id

    def _allocate_new_block(self):
        block_start = self._id_range_repository.reserve_next_block(self.BLOCK_SIZE)
        self._current_id = block_start
        self._max_id_in_block = block_start + self.BLOCK_SIZE


# ---- UrlMapping ----
class UrlMapping:
    def __init__(self):
        self.short_code = None
        self.long_url = None
        self.user_id = None
        self.created_at = None
        self.expires_at = None
        self.is_active = False


# ---- supporting interfaces/exceptions this service needs ----
class AliasUnavailableError(Exception):
    def __init__(self, alias):
        super().__init__(f"Alias already taken: {alias}")


class DuplicateKeyError(Exception):
    def __init__(self, key):
        super().__init__(f"Duplicate key: {key}")


class UrlRepository:
    def exists_by_short_code(self, short_code):
        raise NotImplementedError

    def save(self, mapping):
        raise NotImplementedError


class InMemoryUrlRepository(UrlRepository):
    def __init__(self):
        self._store = {}

    def exists_by_short_code(self, short_code):
        return short_code in self._store

    def save(self, mapping):
        if mapping.short_code in self._store:
            raise DuplicateKeyError(mapping.short_code)
        self._store[mapping.short_code] = mapping


class UrlValidator:
    def validate(self, long_url):
        raise NotImplementedError


class SimpleUrlValidator(UrlValidator):
    def validate(self, long_url):
        if not long_url or not (long_url.startswith("http://") or long_url.startswith("https://")):
            raise ValueError(f"Invalid URL: {long_url}")


# ---- ShorteningService itself ----
class ShorteningService:
    def __init__(self, id_generator_service, url_repository, url_validator):
        self._id_generator_service = id_generator_service
        self._url_repository = url_repository
        self._url_validator = url_validator

    def create_short_url(self, long_url, custom_alias, expires_at, user_id):
        self._url_validator.validate(long_url)  # length, format, blacklist check

        if custom_alias is not None:
            if self._url_repository.exists_by_short_code(custom_alias):
                raise AliasUnavailableError(custom_alias)
            short_code = custom_alias
        else:
            short_code = Base62Encoder.encode(self._id_generator_service.next_id())

        mapping = UrlMapping()
        mapping.short_code = short_code
        mapping.long_url = long_url
        mapping.user_id = user_id
        mapping.created_at = datetime.now(timezone.utc)
        mapping.expires_at = expires_at
        mapping.is_active = True

        try:
            self._url_repository.save(mapping)
        except DuplicateKeyError:
            if custom_alias is not None:
                raise AliasUnavailableError(custom_alias)
            mapping.short_code = Base62Encoder.encode(self._id_generator_service.next_id())
            self._url_repository.save(mapping)
        return mapping


if __name__ == "__main__":
    shortening_service = ShorteningService(
        IdGeneratorService(InMemoryIdRangeRepository()),
        InMemoryUrlRepository(),
        SimpleUrlValidator(),
    )

    mapping = shortening_service.create_short_url(
        "https://example.com/a/very/long/path?with=query", None, None, "user-1"
    )

    print(f"Short code: {mapping.short_code}")
    print(f"Long URL: {mapping.long_url}")
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;
using Clock = chrono::system_clock;

// ---- Base62Encoder (shared with the id-generation building block) ----
class Base62Encoder {
public:
    static const string ALPHABET;
    static const int BASE = 62;
    static const int CODE_LENGTH = 7;

    static string encode(long long id) {
        string result;
        long long value = id;
        while (value > 0) {
            result += ALPHABET[value % BASE];
            value /= BASE;
        }
        while ((int)result.size() < CODE_LENGTH) {
            result += ALPHABET[0];
        }
        reverse(result.begin(), result.end());
        return result;
    }
};
const string Base62Encoder::ALPHABET = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";

// ---- Id generation building block ----
class IdRangeRepository {
public:
    virtual long long reserveNextBlock(int blockSize) = 0;
    virtual ~IdRangeRepository() = default;
};

class InMemoryIdRangeRepository : public IdRangeRepository {
    long long nextBlockStart = 0;
    mutex mtx;
public:
    long long reserveNextBlock(int blockSize) override {
        lock_guard<mutex> guard(mtx);
        long long start = nextBlockStart;
        nextBlockStart += blockSize;
        return start;
    }
};

class IdGeneratorService {
    static const int BLOCK_SIZE = 1000;
    IdRangeRepository& idRangeRepository;
    long long currentId = 0;
    long long maxIdInBlock = 0;
    mutex lockMtx;
public:
    IdGeneratorService(IdRangeRepository& idRangeRepository) : idRangeRepository(idRangeRepository) {}

    long long nextId() {
        lock_guard<mutex> guard(lockMtx);
        currentId++;
        if (currentId > maxIdInBlock) {
            allocateNewBlock();
            currentId++;
        }
        return currentId;
    }

private:
    void allocateNewBlock() {
        long long blockStart = idRangeRepository.reserveNextBlock(BLOCK_SIZE);
        currentId = blockStart;
        maxIdInBlock = blockStart + BLOCK_SIZE;
    }
};

// ---- UrlMapping ----
struct UrlMapping {
    string shortCode;
    string longUrl;
    string userId;
    Clock::time_point createdAt;
    optional<Clock::time_point> expiresAt;
    bool isActive = false;
};

// ---- supporting interfaces/exceptions this service needs ----
struct AliasUnavailableException : public runtime_error {
    AliasUnavailableException(const string& alias) : runtime_error("Alias already taken: " + alias) {}
};

struct DuplicateKeyException : public runtime_error {
    DuplicateKeyException(const string& key) : runtime_error("Duplicate key: " + key) {}
};

class UrlRepository {
public:
    virtual bool existsByShortCode(const string& shortCode) = 0;
    virtual void save(const UrlMapping& mapping) = 0;
    virtual ~UrlRepository() = default;
};

class InMemoryUrlRepository : public UrlRepository {
    unordered_map<string, UrlMapping> store;
public:
    bool existsByShortCode(const string& shortCode) override {
        return store.count(shortCode) > 0;
    }
    void save(const UrlMapping& mapping) override {
        if (store.count(mapping.shortCode)) {
            throw DuplicateKeyException(mapping.shortCode);
        }
        store[mapping.shortCode] = mapping;
    }
};

class UrlValidator {
public:
    virtual void validate(const string& longUrl) = 0;
    virtual ~UrlValidator() = default;
};

class SimpleUrlValidator : public UrlValidator {
public:
    void validate(const string& longUrl) override {
        if (longUrl.empty() || !(longUrl.rfind("http://", 0) == 0 || longUrl.rfind("https://", 0) == 0)) {
            throw invalid_argument("Invalid URL: " + longUrl);
        }
    }
};

// ---- ShorteningService itself ----
class ShorteningService {
    IdGeneratorService& idGeneratorService;
    UrlRepository& urlRepository;
    UrlValidator& urlValidator;
public:
    ShorteningService(IdGeneratorService& idGeneratorService,
                       UrlRepository& urlRepository,
                       UrlValidator& urlValidator)
        : idGeneratorService(idGeneratorService), urlRepository(urlRepository), urlValidator(urlValidator) {}

    UrlMapping createShortUrl(const string& longUrl, const optional<string>& customAlias,
                               optional<Clock::time_point> expiresAt, const string& userId) {
        urlValidator.validate(longUrl);  // length, format, blacklist check

        string shortCode;
        if (customAlias.has_value()) {
            if (urlRepository.existsByShortCode(customAlias.value())) {
                throw AliasUnavailableException(customAlias.value());
            }
            shortCode = customAlias.value();
        } else {
            shortCode = Base62Encoder::encode(idGeneratorService.nextId());
        }

        UrlMapping mapping;
        mapping.shortCode = shortCode;
        mapping.longUrl = longUrl;
        mapping.userId = userId;
        mapping.createdAt = Clock::now();
        mapping.expiresAt = expiresAt;
        mapping.isActive = true;

        try {
            urlRepository.save(mapping);
        } catch (const DuplicateKeyException&) {
            if (customAlias.has_value()) throw AliasUnavailableException(customAlias.value());
            mapping.shortCode = Base62Encoder::encode(idGeneratorService.nextId());
            urlRepository.save(mapping);
        }
        return mapping;
    }
};

int main() {
    InMemoryIdRangeRepository idRangeRepo;
    IdGeneratorService idGeneratorService(idRangeRepo);
    InMemoryUrlRepository urlRepository;
    SimpleUrlValidator urlValidator;

    ShorteningService shorteningService(idGeneratorService, urlRepository, urlValidator);

    UrlMapping mapping = shorteningService.createShortUrl(
        "https://example.com/a/very/long/path?with=query", nullopt, nullopt, "user-1");

    cout << "Short code: " << mapping.shortCode << endl;
    cout << "Long URL: " << mapping.longUrl << endl;
    return 0;
}
```

```java
@Service
public class ShorteningService {

    private final IdGeneratorService idGeneratorService;
    private final UrlRepository urlRepository;
    private final UrlValidator urlValidator;

    public ShorteningService(IdGeneratorService idGeneratorService,
                              UrlRepository urlRepository,
                              UrlValidator urlValidator) {
        this.idGeneratorService = idGeneratorService;
        this.urlRepository = urlRepository;
        this.urlValidator = urlValidator;
    }

    public UrlMapping createShortUrl(String longUrl, String customAlias,
                                      Instant expiresAt, String userId) {
        urlValidator.validate(longUrl);  // length, format, blacklist check from §21

        String shortCode;
        if (customAlias != null) {
            if (urlRepository.existsByShortCode(customAlias)) {
                throw new AliasUnavailableException(customAlias);
            }
            shortCode = customAlias;
        } else {
            shortCode = Base62Encoder.encode(idGeneratorService.nextId());
        }

        UrlMapping mapping = new UrlMapping();
        mapping.setShortCode(shortCode);
        mapping.setLongUrl(longUrl);
        mapping.setUserId(userId);
        mapping.setCreatedAt(Instant.now());
        mapping.setExpiresAt(expiresAt);
        mapping.setActive(true);

        // Retry once on the rare chance an auto-generated code collides.
        try {
            urlRepository.save(mapping);
        } catch (DuplicateKeyException e) {
            if (customAlias != null) throw new AliasUnavailableException(customAlias);
            mapping.setShortCode(Base62Encoder.encode(idGeneratorService.nextId()));
            urlRepository.save(mapping);
        }
        return mapping;
    }
}
```

### RedirectService

The full read path from §12.2 and the caching pattern from §14: check the cache, fall through to the database on a miss, repopulate the cache before returning.

**java**

```java
import java.time.Duration;
import java.time.Instant;
import java.util.*;

// ---- UrlMapping (shared data class) ----
class UrlMapping {
    private String shortCode;
    private String longUrl;
    private Instant expiresAt;
    private boolean isActive;

    String getShortCode() { return shortCode; }
    void setShortCode(String shortCode) { this.shortCode = shortCode; }
    String getLongUrl() { return longUrl; }
    void setLongUrl(String longUrl) { this.longUrl = longUrl; }
    void setExpiresAt(Instant expiresAt) { this.expiresAt = expiresAt; }
    void setActive(boolean active) { isActive = active; }

    boolean isExpired() {
        return expiresAt != null && Instant.now().isAfter(expiresAt);
    }

    boolean isResolvable() {
        return isActive && !isExpired();
    }
}

// ---- supporting interfaces/exceptions this service needs ----
interface CacheClient {
    String get(String key);
    void set(String key, String value, Duration ttl);
}

// a trivial in-memory stand-in, a real implementation would be a thin wrapper over Redis
class InMemoryCacheClient implements CacheClient {
    private final Map<String, String> store = new HashMap<>();
    public String get(String key) { return store.get(key); }
    public void set(String key, String value, Duration ttl) { store.put(key, value); }
}

interface UrlRepository {
    Optional<UrlMapping> findByShortCode(String shortCode);
}

class InMemoryUrlRepository implements UrlRepository {
    private final Map<String, UrlMapping> store = new HashMap<>();

    // seeded here only so the demo below has something to resolve
    void seed(UrlMapping mapping) { store.put(mapping.getShortCode(), mapping); }

    public Optional<UrlMapping> findByShortCode(String shortCode) {
        return Optional.ofNullable(store.get(shortCode));
    }
}

class ShortCodeNotFoundException extends RuntimeException {
    ShortCodeNotFoundException(String shortCode) { super("Short code not found: " + shortCode); }
}

class LinkExpiredException extends RuntimeException {
    LinkExpiredException(String shortCode) { super("Link expired: " + shortCode); }
}

// ---- RedirectService itself ----
class RedirectService {

    private static final Duration CACHE_TTL = Duration.ofHours(24);

    private final CacheClient cacheClient;
    private final UrlRepository urlRepository;

    RedirectService(CacheClient cacheClient, UrlRepository urlRepository) {
        this.cacheClient = cacheClient;
        this.urlRepository = urlRepository;
    }

    String resolve(String shortCode) {
        String cached = cacheClient.get(shortCode);
        if (cached != null) {
            return cached;
        }

        UrlMapping mapping = urlRepository.findByShortCode(shortCode)
            .orElseThrow(() -> new ShortCodeNotFoundException(shortCode));

        if (!mapping.isResolvable()) {
            throw new LinkExpiredException(shortCode);
        }

        // Cache-aside: populate on our way out so the next request is a hit.
        cacheClient.set(shortCode, mapping.getLongUrl(), CACHE_TTL);
        return mapping.getLongUrl();
    }
}

public class Main {
    public static void main(String[] args) {
        InMemoryUrlRepository urlRepository = new InMemoryUrlRepository();
        UrlMapping mapping = new UrlMapping();
        mapping.setShortCode("a1B2c3D");
        mapping.setLongUrl("https://example.com/a/very/long/path");
        mapping.setActive(true);
        urlRepository.seed(mapping);

        RedirectService redirectService = new RedirectService(new InMemoryCacheClient(), urlRepository);

        System.out.println("First resolve (cache miss): " + redirectService.resolve("a1B2c3D"));
        System.out.println("Second resolve (cache hit): " + redirectService.resolve("a1B2c3D"));
    }
}
```

**python**

```python
from datetime import datetime, timedelta, timezone


# ---- UrlMapping (shared data class) ----
class UrlMapping:
    def __init__(self):
        self.short_code = None
        self.long_url = None
        self.expires_at = None
        self.is_active = False

    def is_expired(self):
        return self.expires_at is not None and datetime.now(timezone.utc) > self.expires_at

    def is_resolvable(self):
        return self.is_active and not self.is_expired()


# ---- supporting interfaces/exceptions this service needs ----
class ShortCodeNotFoundError(Exception):
    def __init__(self, short_code):
        super().__init__(f"Short code not found: {short_code}")


class LinkExpiredError(Exception):
    def __init__(self, short_code):
        super().__init__(f"Link expired: {short_code}")


class CacheClient:
    def get(self, key):
        raise NotImplementedError

    def set(self, key, value, ttl):
        raise NotImplementedError


# a trivial in-memory stand-in, a real implementation would be a thin wrapper over Redis
class InMemoryCacheClient(CacheClient):
    def __init__(self):
        self._store = {}

    def get(self, key):
        return self._store.get(key)

    def set(self, key, value, ttl):
        self._store[key] = value


class UrlRepository:
    def find_by_short_code(self, short_code):
        raise NotImplementedError


class InMemoryUrlRepository(UrlRepository):
    def __init__(self):
        self._store = {}

    # seeded here only so the demo below has something to resolve
    def seed(self, mapping):
        self._store[mapping.short_code] = mapping

    def find_by_short_code(self, short_code):
        return self._store.get(short_code)


# ---- RedirectService itself ----
class RedirectService:
    CACHE_TTL = timedelta(hours=24)

    def __init__(self, cache_client, url_repository):
        self._cache_client = cache_client
        self._url_repository = url_repository

    def resolve(self, short_code):
        cached = self._cache_client.get(short_code)
        if cached is not None:
            return cached

        mapping = self._url_repository.find_by_short_code(short_code)
        if mapping is None:
            raise ShortCodeNotFoundError(short_code)

        if not mapping.is_resolvable():
            raise LinkExpiredError(short_code)

        # Cache-aside: populate on our way out so the next request is a hit.
        self._cache_client.set(short_code, mapping.long_url, self.CACHE_TTL)
        return mapping.long_url


if __name__ == "__main__":
    url_repository = InMemoryUrlRepository()
    mapping = UrlMapping()
    mapping.short_code = "a1B2c3D"
    mapping.long_url = "https://example.com/a/very/long/path"
    mapping.is_active = True
    url_repository.seed(mapping)

    redirect_service = RedirectService(InMemoryCacheClient(), url_repository)

    print(f"First resolve (cache miss): {redirect_service.resolve('a1B2c3D')}")
    print(f"Second resolve (cache hit): {redirect_service.resolve('a1B2c3D')}")
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;
using Clock = chrono::system_clock;

// ---- UrlMapping (shared data class) ----
struct UrlMapping {
    string shortCode;
    string longUrl;
    optional<Clock::time_point> expiresAt;
    bool isActive = false;

    bool isExpired() const {
        return expiresAt.has_value() && Clock::now() > expiresAt.value();
    }

    bool isResolvable() const {
        return isActive && !isExpired();
    }
};

// ---- supporting interfaces/exceptions this service needs ----
struct ShortCodeNotFoundException : public runtime_error {
    ShortCodeNotFoundException(const string& shortCode) : runtime_error("Short code not found: " + shortCode) {}
};

struct LinkExpiredException : public runtime_error {
    LinkExpiredException(const string& shortCode) : runtime_error("Link expired: " + shortCode) {}
};

class CacheClient {
public:
    virtual optional<string> get(const string& key) = 0;
    virtual void set(const string& key, const string& value, chrono::seconds ttl) = 0;
    virtual ~CacheClient() = default;
};

// a trivial in-memory stand-in, a real implementation would be a thin wrapper over Redis
class InMemoryCacheClient : public CacheClient {
    unordered_map<string, string> store;
public:
    optional<string> get(const string& key) override {
        auto it = store.find(key);
        if (it == store.end()) return nullopt;
        return it->second;
    }
    void set(const string& key, const string& value, chrono::seconds ttl) override {
        store[key] = value;
    }
};

class UrlRepository {
public:
    virtual optional<UrlMapping> findByShortCode(const string& shortCode) = 0;
    virtual ~UrlRepository() = default;
};

class InMemoryUrlRepository : public UrlRepository {
    unordered_map<string, UrlMapping> store;
public:
    // seeded here only so the demo below has something to resolve
    void seed(const UrlMapping& mapping) { store[mapping.shortCode] = mapping; }

    optional<UrlMapping> findByShortCode(const string& shortCode) override {
        auto it = store.find(shortCode);
        if (it == store.end()) return nullopt;
        return it->second;
    }
};

// ---- RedirectService itself ----
class RedirectService {
    static constexpr int CACHE_TTL_HOURS = 24;
    CacheClient& cacheClient;
    UrlRepository& urlRepository;
public:
    RedirectService(CacheClient& cacheClient, UrlRepository& urlRepository)
        : cacheClient(cacheClient), urlRepository(urlRepository) {}

    string resolve(const string& shortCode) {
        auto cached = cacheClient.get(shortCode);
        if (cached.has_value()) {
            return cached.value();
        }

        auto mappingOpt = urlRepository.findByShortCode(shortCode);
        if (!mappingOpt.has_value()) {
            throw ShortCodeNotFoundException(shortCode);
        }
        UrlMapping mapping = mappingOpt.value();

        if (!mapping.isResolvable()) {
            throw LinkExpiredException(shortCode);
        }

        // Cache-aside: populate on our way out so the next request is a hit.
        cacheClient.set(shortCode, mapping.longUrl, chrono::hours(CACHE_TTL_HOURS));
        return mapping.longUrl;
    }
};

int main() {
    InMemoryUrlRepository urlRepository;
    UrlMapping mapping;
    mapping.shortCode = "a1B2c3D";
    mapping.longUrl = "https://example.com/a/very/long/path";
    mapping.isActive = true;
    urlRepository.seed(mapping);

    InMemoryCacheClient cacheClient;
    RedirectService redirectService(cacheClient, urlRepository);

    cout << "First resolve (cache miss): " << redirectService.resolve("a1B2c3D") << endl;
    cout << "Second resolve (cache hit): " << redirectService.resolve("a1B2c3D") << endl;
    return 0;
}
```

```java
@Service
public class RedirectService {

    private static final Duration CACHE_TTL = Duration.ofHours(24);

    private final CacheClient cacheClient;     // thin wrapper over Redis
    private final UrlRepository urlRepository;

    public RedirectService(CacheClient cacheClient, UrlRepository urlRepository) {
        this.cacheClient = cacheClient;
        this.urlRepository = urlRepository;
    }

    public String resolve(String shortCode) {
        String cached = cacheClient.get(shortCode);
        if (cached != null) {
            return cached;
        }

        UrlMapping mapping = urlRepository.findByShortCode(shortCode)
            .orElseThrow(() -> new ShortCodeNotFoundException(shortCode));

        if (!mapping.isResolvable()) {
            throw new LinkExpiredException(shortCode);
        }

        // Cache-aside: populate on our way out so the next request is a hit.
        cacheClient.set(shortCode, mapping.getLongUrl(), CACHE_TTL);
        return mapping.getLongUrl();
    }
}
```

> **Why the fallback never blocks a hit**
> 
> The database call only happens inside the branch that runs on a cache miss. A cache hit returns on the very first line of this method, which is exactly the "common case never pays for the fallback" idea explained back in §7.7.

## Deliverables Recap

- **Architecture diagram:** §7 and §30.
- **Capacity estimation calculations:** §6.
- **Database schema:** §10.
- **API definitions:** §9.
- **End-to-end workflows:** §12 and §13.
- **Scaling strategies:** §17 and §18.
- **Trade-offs and alternative designs:** §24.
- **Production considerations and best practices:** §27.

### How this compares to real services

![Bit.ly, TinyURL, and Twitter t.co all converge on the same core ideas covered in this document](../images/design-url-shortener/1785227887469-180900920.png)

*Bit.ly, TinyURL, and Twitter t.co all converge on the same core ideas covered in this document*

It is worth knowing that this is not a hypothetical exercise, every major link shortener in production today, **Bit.ly**, **TinyURL**, Twitter own **t.co** wrapper, converges on the same handful of ideas covered here: a cache-first read path, a dedicated id generation scheme rather than a naive database auto-increment, and asynchronous analytics that never sits in the critical path of an actual redirect. Bringing up that real-world convergence in an interview is a strong signal that this is not just a theoretical design, it is how the industry has already converged on solving this exact problem.

### A closing thought

It is worth sitting with why this particular problem shows up so often in interviews. It looks small enough to finish in forty five minutes, and yet it touches caching, sharding, unique id generation, the CAP theorem, and security, nearly the entire syllabus of system design, inside one deceptively simple product. A candidate who treats it as trivial usually stops at the two-endpoint version from Section 2. A candidate who treats it with the seriousness this document has, who asks why before reaching for how, tends to walk out of that interview having demonstrated a great deal more than just knowing what a load balancer is.
