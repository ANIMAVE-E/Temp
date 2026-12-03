# Design Pastebin

*High Level Design Interview Practice › Basic Systems*

Difficulty: **Easy** · Asked: **Medium** · Companies: GitHub, Amazon · Full Access

Source: https://algorithmxlr8.io/hld-problems/design-pastebin

## 1. Problem Statement

Almost everyone who has worked with code has hit this moment: you have a stack trace, a config file, a log dump, or a snippet of code, and you need to hand it to someone else fast. Screenshots are clumsy, you cannot copy text out of them. Email is slow and formats everything wrong. So instead you paste the raw text into a box on a website, click a button, and get back a short link. You send that link, the other person opens it, and they see exactly what you saw, character for character.That is the entire job of a **pastebin**: accept a block of text, store it durably, and hand back a short, shareable link that reproduces that exact text on demand. It sounds almost identical to a URL shortener, and at a glance it is, both systems turn something long into something short and shareable. But the resemblance stops at the front door.

A URL shortener stores a pointer, a few hundred bytes that say "go here instead." A pastebin stores the actual content, sometimes a few lines, sometimes a ten thousand line log dump. A redirect is a stateless, instant operation with nothing to render. A paste means owning the entire read experience: how the text is stored, how long it lives, who is allowed to see it, and what happens the moment it stops being needed. Those differences are what make this an interesting system to design in its own right, not just a reskin of the URL shortener problem.

So before reaching for any diagrams, it is worth being precise about the job. We need a service that accepts a block of text, plus a handful of optional settings (how long it should live, who can see it, what language it is written in), and returns a short link. Visiting that link returns the original text, unmodified, for as long as the paste is supposed to exist, and not a moment longer.

---

## 2. Functional Requirements

As with any design, it helps to separate the handful of things this system absolutely must do from the features that make it a product people actually want to use.

### 2.1 The must haves

- **Create a paste:** accept a block of text and return a short, unique link for it.
- **View a paste:** given that link, return the exact original text, byte for byte.

Those two alone are a working, if bare bones, pastebin. Real pastebin products, the ones developers actually reach for instead of a screenshot, layer a handful of genuinely useful features on top.

### 2.2 The features that make it a real product

- **Syntax highlighting hints:** a user can tag a paste as Python, or JSON, or a raw log file, so the viewer can render it with proper coloring instead of a flat gray wall of text.
- **Expiration:** a paste can be set to expire after a fixed duration, a specific date, or after being read exactly once ("burn after reading"), so sensitive debug output does not sit around forever.
- **Visibility levels:** a paste can be public (discoverable), unlisted (viewable only by anyone who has the link), or private (viewable only by its owner, or explicitly, an authenticated set of collaborators).
- **Paste management:** a signed in user can see every paste they have created and delete the ones they no longer want live.
- **Raw content access:** a plain text endpoint that returns the body with no HTML wrapper at all, useful for piping straight into a terminal with curl.

### 2.3 What this system explicitly does not do

It is worth being just as clear about the boundary as about the feature list. This is a text pastebin, not a general file host, arbitrary binary uploads, images, and executables are out of scope. There is also no live collaborative editing, a paste is a write once, read many artifact, not a shared document that multiple people type into at the same time. Both of those are reasonable products, they are just different products with very different consistency and storage requirements.

---

## 3. Non-Functional Requirements

Functional requirements describe what the system does, non-functional requirements describe how well it needs to do it. For a pastebin, several of these targets end up genuinely different from a URL shortener's, and it is worth being explicit about why rather than copying numbers across.

### 3.1 Scalability

The system needs to comfortably absorb millions of new pastes a day and a modest multiple of that in reads. The interesting scaling pressure here is not raw request rate the way it is for a URL shortener, it is the sheer volume of bytes: a paste can be a few lines or a few hundred kilobytes, and the storage layer has to handle that variance gracefully.

### 3.2 Availability

A broken paste link is annoying, someone shared a debugging session or a snippet and it is suddenly unreachable, but it is rarely as visible or as business critical as a broken marketing redirect. That difference in blast radius is a legitimate reason to target a slightly less aggressive availability number here than a URL shortener would, and still take it seriously.

### 3.3 Reliability

Once a paste is created, its content must not change and must not disappear before its expiration time, if it has one. Losing a paste's body early, or silently corrupting it, is a correctness bug, not a performance hiccup, and it is exactly the kind of bug that erodes trust in a tool people use to share sensitive debugging context.

### 3.4 Performance

Reading a paste should feel instant, comfortably under a couple hundred milliseconds even when it involves a real fetch from blob storage. Creating a paste can tolerate a bit more latency than that, since a write happens once and is rarely on a tight interactive loop the way a redirect click is.

### 3.5 Fault Tolerance and Consistency

When a component is unhealthy, a slow cache node, a struggling shard, the system should degrade gracefully rather than fail outright. A slightly stale view count is a non-issue, nobody is watching it in real time. A paste that silently reappears after its expiration time, on the other hand, is a real problem, especially for anything set to self destruct for privacy reasons.

### 3.6 Security

A pastebin is a tempting target for abuse: it is an easy place to dump phishing kits, leaked credentials, or malware payloads behind an anonymous, disposable link. Rate limiting, content scanning, and careful handling of visibility are not an afterthought here, they are close to the core of what makes this a defensible design.

### 3.7 Putting numbers on it

Vague words like fast and reliable are not useful in an interview unless they are backed by targets. Here is what the rest of this document is actually aiming for.

| Requirement | Target |
|---|---|
| Read latency (p99) | Under 150ms |
| Create latency (p99) | Under 300ms |
| Availability | 99.95% (about 4.4 hours of downtime a year) |
| Write throughput | ~58/sec average, ~300/sec peak |
| Read throughput | ~580/sec average, ~3,000/sec peak |
| Data durability | Zero tolerance for losing a non-expired paste before its TTL |

Notice the availability target sits at 99.95% here, not the 99.99% a URL shortener demands. That is not laziness, it reflects the honest difference in stakes discussed in §3.2: fifty two minutes versus four and a half hours of allowed downtime a year is a real design choice, and it is one worth defending out loud in an interview rather than defaulting to "as available as possible."

---

## 4. Clarifying Questions

Before drawing a single box, it is worth pausing to ask the interviewer a few pointed questions. This signals that the design that follows is a response to real constraints, not a memorized template.

1. "Roughly how many pastes are created a day, and what is a typical size?" The answer decides whether a single blob store bucket is fine or whether the storage layer needs to be regional from day one.
2. "Do we need visibility levels, or is every paste effectively public once someone has the link?" Private, authenticated pastes require a real authorization check on every read, unlisted ones do not.
3. "Should pastes expire by default, or live forever unless deleted?" This decides whether a background reaper is a core piece of the system or an optional add on.
4. "Is syntax highlighting something the backend needs to render, or is it purely a client concern?" That single answer changes whether this system needs to know anything at all about programming languages.
5. "Do anonymous users get to create pastes, or is an account required?" Anonymous creation is friendlier but is also the main lever for abuse, and shapes how aggressive rate limiting needs to be.
6. "What is the maximum size for a single paste?" A hard cap changes everything about how the write path buffers and stores content.

### 4.1 Why this matters

It is tempting to skip straight past this step, especially on a problem that feels this familiar. Resist that urge, an interviewer watching sharp clarifying questions get asked is watching someone behave the way they would on a real team, where requirements are never handed over complete. Every question above changes something concrete about the design that follows.

---

## 5. Assumptions & Constraints

An interviewer will rarely supply every number needed, and that is deliberate, they want to see reasonable assumptions made out loud and then designed around consistently. Here is what the rest of this document assumes.

- **Scale:** 5 million new pastes created per day.
- **Read to write ratio:** roughly 10 reads for every 1 paste created, noticeably lower than a URL shortener's 100 to 1, because a paste is typically shared with a small group, a teammate, a support ticket, a handful of people in a chat, rather than broadcast to a mass audience.
- **Paste size:** 10 KB on average, with a hard cap of 1 MB per paste.
- **Retention:** anonymous pastes default to a 30 day expiration; signed in users may choose to keep a paste indefinitely.
- **Paste id shape:** 8 characters drawn randomly from a base62 alphabet (lowercase letters, uppercase letters, digits), not a sequential counter.
- **Content type:** plain text only, no binary uploads.

None of these numbers are sacred, they were picked to be plausible for a mid sized pastebin product used heavily by developers and support teams. If an interviewer hands over different figures, the shape of this design still holds, only the specific arithmetic in §6 would need to be redone.

### 5.1 Why a random id, not a sequential one

This is the first genuinely different decision from the URL shortener playbook, and it is worth dwelling on. A URL shortener can get away with a sequential counter encoded into base62, because the thing a short code points to is never secret, enumerating every code just wastes an attacker's time visiting random destinations. A pastebin is different the moment visibility levels enter the picture: an unlisted paste's entire security model rests on the id itself being effectively unguessable. If ids were sequential, walking the counter would let anyone enumerate every unlisted paste ever created, including ones their owners assumed were private by obscurity.

![A new paste draws a random 8 character base62 id and checks the metadata store for a collision before assigning it](../images/design-pastebin/1785396013271-74278876.png)

So paste ids here are drawn from true randomness, not derived from an incrementing counter. Eight characters of base62 gives 62 to the power of 8, which works out to a little over 218 trillion possible ids, comfortably larger than the roughly 1.2 billion pastes this system is projected to hold at maturity, as shown in §6. There is enormous headroom, but unlike a sequential scheme, headroom alone is not proof of safety, since two independent random draws really can collide. §24 works out exactly how often that happens and why it is still a non issue.

**java**

```java
import java.security.SecureRandom;

public class Main {
    static final String ALPHABET = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";
    static final SecureRandom RANDOM = new SecureRandom();

    // A cryptographically strong random draw, not a counter. Guessability
    // matters here in a way it never did for a URL shortener.
    static String randomPasteId(int length) {
        StringBuilder sb = new StringBuilder(length);
        for (int i = 0; i < length; i++) {
            sb.append(ALPHABET.charAt(RANDOM.nextInt(ALPHABET.length())));
        }
        return sb.toString();
    }

    public static void main(String[] args) {
        System.out.println(randomPasteId(8));
    }
}
```

**python**

```python
import random
import string

ALPHABET = string.ascii_lowercase + string.ascii_uppercase + string.digits


def random_paste_id(length: int) -> str:
    # random.SystemRandom draws from the OS entropy source, unlike the
    # default PRNG, which matters once an id doubles as a secret.
    return "".join(random.SystemRandom().choice(ALPHABET) for _ in range(length))


if __name__ == "__main__":
    print(random_paste_id(8))
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string randomPasteId(int length) {
    static const string alphabet = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";
    static mt19937_64 rng(random_device{}());
    uniform_int_distribution<int> dist(0, (int)alphabet.size() - 1);
    string id(length, ' ');
    for (int i = 0; i < length; i++) {
        id[i] = alphabet[dist(rng)];
    }
    return id;
}

int main() {
    cout << randomPasteId(8) << endl;
    return 0;
}
```

---

## 6. Capacity Estimation

This is the part of the interview that separates people who have actually operated something at scale from people who have only read about it. The numbers do not need to be exact, they need to visibly drive the decisions that follow.

### 6.1 Writes and reads

![Every paste created is followed by roughly ten reads over its lifetime, a far lower ratio than a URL shortener](../images/design-pastebin/1785228638649-357364996.png)

Start with writes. 5 million pastes a day works out to 5,000,000 divided by 86,400 seconds, which lands right around **58 writes per second** on average. On its own that is a small number, nowhere close to a hard problem.

Reads follow from the 10 to 1 ratio assumed in §5: 58 times 10 is roughly **580 reads per second** on average. Real traffic is bursty, not smooth, so a sane design plans for 3 to 5 times the average at peak, putting peak reads somewhere around **2,000 to 3,000 requests per second** and peak writes around 200 to 300 per second. Those peak figures, not the calm averages, are what actually size the fleet.

### 6.2 How much data are we storing

![Eighty percent of daily pastes are anonymous and expire in about thirty days, keeping their footprint bounded, while the other twenty percent persist indefinitely and grow the corpus every day](../images/design-pastebin/1785228640132-299814155.png)

Storage here behaves very differently from a URL shortener, because retention is not uniform. Assume 80% of the 5 million daily pastes are anonymous and expire after the default 30 days: that group holds a roughly steady state population of 0.8 times 5,000,000 times 30, which is **120 million pastes** resident at any given time, since old ones age out about as fast as new ones arrive.

The other 20%, from signed in users who chose not to set an expiration, never age out on their own. Over a 3 year design horizon that is 0.2 times 5,000,000 times 1,095 days, which comes out to roughly **1.1 billion pastes** that just keep accumulating. Add the steady 120 million ephemeral ones and the system is holding around **1.2 billion pastes** at the 3 year mark, still growing, driven entirely by that permanent slice.

At 10 KB average per paste body, 1.2 billion times 10 KB is 12,000,000,000 KB, which is **12 terabytes** of blob storage. Metadata is a different story: each row, paste id, owner id, visibility, a content hash, a size, a couple of timestamps, weighs in around 200 bytes, so 1.2 billion rows is about **240 gigabytes**. That twenty to one ratio between blob storage and metadata storage is exactly the argument for splitting them onto different systems in the first place, covered in full in §7.7 and §11.

### 6.3 Bandwidth

Write bandwidth is trivial: 58 writes a second at 10 KB each is about 580 KB per second. Read bandwidth at 580 reads a second, same average size, is about 5.8 MB per second. Even at peak, 3,000 reads a second times 10 KB tops out around 30 MB per second, well within what a handful of instances push without strain. Bandwidth was never going to be the bottleneck here, storage growth is.

### 6.4 Cache sizing

It is tempting to assume the hot set is every paste created in the last day or two, but that overstates it. A typical paste is shared with a small group and gets almost all of its reads within the first few hours of its life, after which interest falls off a cliff. A generous estimate of the top 100,000 pastes that are actually relevant at any given moment, at 10 KB each, is only about **1 gigabyte**, trivially small for even a modest cache cluster.

### 6.5 A gut check: what if we are off by 10x

If real traffic came in at ten times these estimates, peak reads would land around 20,000 to 30,000 a second and the 3 year storage figure would be closer to 120 terabytes. Neither number breaks this design, more read service instances, more cache nodes, more metadata shards, and a blob store that was always going to scale near linearly with capacity purchased. That resilience to being wrong is the entire point of building around horizontal scaling and a storage split from the start, rather than bolting it on after the first outage.

---

## 7. High-Level Architecture

![Every moving part in one picture: the write service persists to metadata DB and blob store while queuing an async scan, the read service leans on cache before falling back to storage, and a reaper cleans up expired pastes](../images/design-pastebin/1785228642893-8061419.png)

This is the full picture. Everything from here to the end of this section, the write path, the read path, the microservices split, the load balancer and cache zoomed in, is a closer look at one piece of what is already shown above.

The idea that shapes everything else in this design is the same one that shaped the URL shortener: creating a paste and reading one are different jobs with different volumes, and there is no good reason to force them through the same code path. But a second idea, unique to this system, sits right alongside it: a paste has two very differently shaped pieces, a tiny amount of metadata and a potentially large body, and those two pieces belong in two different kinds of storage entirely. Keep both ideas in mind, they explain almost every box in the diagram above.

### 7.1 The write path

![Creating a paste touches the id generator, then writes to both the metadata DB and the blob store](../images/design-pastebin/1785228645848-609992126.png)

A client sends the paste body, plus optional settings, to the write service. That service gets a unique id, writes the small metadata row to the metadata DB, writes the actual body to the blob store, and hands back a finished link. This path only sees a couple hundred requests a second even at peak, so it optimizes for correctness and durability over raw speed.

### 7.2 The read path

![Resolving a paste checks the cache first and only reaches the metadata DB and blob store on a miss](../images/design-pastebin/1785228647488-188523612.png)

A client visits a paste link. The read service checks the cache first, and only falls through to the metadata DB and blob store on a miss. This is where almost all the traffic lives, and because a paste never changes once created, this path gets to lean on caching far more aggressively than almost any mutable system could.

### 7.3 Reading the diagram left to right

Follow the two arrows leaving the API gateway and the design falls into place. A **create** request goes to the write service, which asks the id generator for a code, writes the body to the blob store, writes the metadata row, and separately drops a message on the scan queue so an abuse scanner can inspect the content without blocking the response. A **read** request goes to the read service, which checks the cache and only touches the metadata DB and blob store on a miss. Off to the side, the expiration reaper watches for pastes whose time has come and quietly removes them from both storage tiers and the cache. Monitoring watches everything from the outside, which is why it is drawn with dashed lines rather than sitting in the request path.

### 7.4 Microservices architecture

![Each responsibility lives in its own service behind a shared API gateway, and each service owns its own dependency rather than a shared do everything database](../images/design-pastebin/1785228649365-390781615.png)

Zooming into "the backend" as one blob hides a real decision: this is several small, independently deployable services sitting behind a shared **API gateway** that handles routing, authentication, and rate limiting once instead of every service reimplementing it. The **write service** and **read service** are the two already introduced. The **user service** owns accounts, login, and "show me my pastes," backed by its own database, deliberately separate from paste metadata so a schema change or a slow deploy in the user service can never take down a read.

### 7.5 Zooming into the load balancer

![A global layer routes to the nearest healthy region, then a regional layer spreads load across instances there](../images/design-pastebin/1785228651221-468887469.png)

One box labeled "load balancer" is really a two tier structure. A global layer, DNS based or anycast, routes an incoming request to the nearest healthy region first. Only after that does a regional load balancer spread traffic across the actual instances running there. This shape is what makes the multi region replication in §18 worth the added complexity, without it, that global routing decision would have nowhere useful to send anyone.

### 7.6 Zooming into the cache layer

![The read service talks to a small cluster of cache nodes rather than a single instance](../images/design-pastebin/1785228652806-820988990.png)

"The cache" is a small cluster, not one machine, both for capacity, the gigabyte or so of hot working set from §6.4 still deserves headroom and replicas, and for availability, one cache node restarting should never mean every read suddenly floods the database at once.

### 7.7 Zooming into the storage split

![The write service sends a tiny row to a fast metadata database and the large raw body to a cheap blob store, keyed by a content hash](../images/design-pastebin/1785228654952-661252262.png)

This is the single most distinctive decision in the whole design, so it earns its own diagram. The metadata database stores small, fixed shape rows, paste id, owner, visibility, a content hash, a size, timestamps, the kind of data a relational or wide column store handles beautifully with fast point lookups and cheap indexing. The blob store holds the actual text bodies, which vary wildly in size and do not need to be queried, only fetched by key. Cramming a potentially 1 MB body into a row in the same database that serves millisecond metadata lookups would bloat the buffer cache, blow up backup and replication traffic, and slow down every other query sharing that database, for content that is, from the database's point of view, an opaque blob it never actually needs to look inside.

---

## 8. Core Components

![Two paths, each leaning on its own supporting piece: the write path on the id generator, the read path on the cache](../images/design-pastebin/1785228656628-800114360.png)

Walking through each piece and being honest about why it deserves to exist on its own, rather than as a function buried inside a bigger service, is worth doing before diving into APIs and schemas.

### 8.1 Paste Write Service

**What it does:** accepts a paste body plus optional settings, gets a unique id, and persists both the metadata row and the body.

**Why it is separate:** writes can tolerate more latency than reads and happen at a fraction of the rate, so this service scales, deploys, and gets rate limited on its own schedule without risking the read path everyone actually depends on.

### 8.2 Paste Read Service

**What it does:** takes a paste id, resolves it to content through the cache first and storage as a fallback, and enforces the visibility check before returning anything.

**Why it is separate:** this is the highest traffic, most latency sensitive piece of the whole system, and isolating it means it can be scaled and protected far more aggressively than anything else here.

### 8.3 Paste Id Generator

**What it does:** hands out random ids that are checked against the metadata store for uniqueness before being assigned.

**Why it deserves its own section later:** the choice of random over sequential ids is a security requirement, not a style preference, and §24 works out exactly what that trade costs in collision handling.

### 8.4 Metadata Database

**What it does:** stores the small, structured row for every paste, and is the source of truth for visibility, ownership, and expiration.

### 8.5 Blob Store

**What it does:** stores the actual paste bodies, keyed by content hash, cheaply and at whatever scale the corpus grows to.

### 8.6 Cache Layer

**What it does:** absorbs the overwhelming majority of reads for recently created and actively shared pastes, so storage only ever sees a small slice of real traffic.

### 8.7 Abuse Scanner

**What it does:** consumes newly created pastes off a queue and checks them for known malicious patterns, entirely decoupled from the write path so a slow scan can never slow down a create request.

### 8.8 Expiration Reaper

**What it does:** finds pastes whose expiration time has passed and removes them from the metadata store, the blob store, and the cache, on a schedule rather than instantly.

### 8.9 How these pieces talk to each other

None of these exist in isolation, and the boundaries are deliberate. The write service never talks to the cache directly, a fresh write does not need to warm it, the first read will do that naturally. The read service never talks to the id generator, resolving an existing paste never requires minting a new one. Keeping these boundaries strict means each component can be deployed, scaled, and debugged without needing to reason about the whole system at once.

---

## 9. API Design

The public surface here is small on purpose. A handful of endpoints carry nearly all the traffic; everything else supports account management and paste administration.

### 9.1 Creating a paste

**json**

```json
POST /api/v1/pastes
Headers: Idempotency-Key: <client-generated-uuid>
Body: {
  "content": "Traceback (most recent call last): ...",
  "language": "python",             // optional, a rendering hint only
  "visibility": "unlisted",         // public | unlisted | private
  "expiresIn": "7d",                // optional, or "burn" for burn-after-read
  "title": "prod worker crash"      // optional
}

Response 201:
{
  "pasteId": "x7Qk2R9p",
  "url": "https://paste.ly/x7Qk2R9p",
  "visibility": "unlisted",
  "expiresAt": "2026-07-31T00:00:00Z"
}
```

> **Why an idempotency key**
> 
> A client can send a create request, lose the response to a flaky connection, and retry, even though the server already succeeded the first time. Without an idempotency key, that retry creates a second, wasted paste with duplicate content. With one, the server recognizes the retry and returns the original paste's link again instead of creating a new one.

### 9.2 Reading a paste

**json**

```json
GET /api/v1/pastes/{pasteId}
Response 200:
{
  "pasteId": "x7Qk2R9p",
  "content": "Traceback (most recent call last): ...",
  "language": "python",
  "title": "prod worker crash",
  "createdAt": "2026-07-24T10:00:00Z",
  "expiresAt": "2026-07-31T00:00:00Z",
  "viewCount": 4213
}

GET /raw/{pasteId}
Response 200 (text/plain): the body, with no JSON wrapper at all
```

The raw endpoint exists specifically so a paste can be piped straight into a terminal, curl paste.ly/raw/x7Qk2R9p and get exactly the file contents back, nothing else. It is also the endpoint a CDN can cache most aggressively, since the response is nothing but immutable bytes.

### 9.3 Managing a paste

**json**

```json
DELETE /api/v1/pastes/{pasteId}
Headers: Authorization: Bearer <token>
Response: 204 No Content

GET /api/v1/pastes?limit=20&cursor=eyJpZCI6...
Headers: Authorization: Bearer <token>
Response 200:
{
  "pastes": [
    { "pasteId": "x7Qk2R9p", "title": "prod worker crash", "viewCount": 4213 },
    { "pasteId": "aB3dE9fG", "title": "nginx config", "viewCount": 12 }
  ],
  "nextCursor": "eyJpZCI6..."
}
```

Cursor based pagination is used here rather than raw page numbers, because the underlying set of pastes changes between requests, new ones created, old ones expiring, and a cursor stays stable in a way an offset does not.

### 9.4 What a client sees when things go wrong

**json**

```json
429 Too Many Requests
{ "error": "rate_limit_exceeded", "retryAfterSeconds": 30 }

404 Not Found
{ "error": "paste_not_found", "message": "This paste does not exist, has expired, or you do not have access to it." }

413 Payload Too Large
{ "error": "paste_too_large", "message": "Pastes are limited to 1 MB." }
```

Notice that a private paste viewed by a non-owner returns the exact same 404 as a paste id that never existed at all. That is deliberate, and it is discussed at length in §13 and §21, returning a distinct 403 would confirm to an attacker that a given id is real, which is exactly the kind of information leak this API goes out of its way to avoid.

---

## 10. Database Design

![A user creates many pastes, and many pastes can point at the same underlying blob reference through a shared content hash](../images/design-pastebin/1785396013273-542690526.png)

Three entities carry the whole system. **User** holds accounts for anyone who signs in to manage pastes. **Paste** is the metadata row: an id, an owner (nullable, since anonymous pastes are allowed), a visibility level, a language hint, a content hash pointing at the body, a size, timestamps, and a burn after read flag. **BlobRef** is the piece that makes deduplication possible, it tracks a content hash, the actual storage key, and a reference count, so the system always knows whether a given blob is still needed by anyone before deleting it.

That reference count deserves a moment of attention, because it is easy to get wrong. Two different users can paste identical content, a common boilerplate error message, a default config file, and end up with two different paste ids pointing at the same content hash. If the first user's paste expires and gets reaped, a naive implementation might delete the blob outright, silently breaking the second user's still-active paste. Tracking a reference count and only deleting the physical object once it hits zero is what makes deduplication safe rather than a landmine.

### 10.1 Indexing

The Paste table needs a unique index on pasteId, since every read is a point lookup by id and nothing else. A secondary index on ownerId supports the "list my pastes" endpoint from §9.3. A TTL-oriented index on expiresAt is what makes the reaper's sweep in §15 efficient, letting it ask directly for "everything due to expire" instead of scanning the whole table. BlobRef needs a unique index on contentHash, since that is its primary lookup and increment path.

---

## 11. Data Modeling Decisions

Two decisions matter more than any others here: what kind of database holds the metadata, and how it gets partitioned once a single instance cannot hold it all.

### 11.1 SQL vs NoSQL for metadata

| Dimension | SQL (e.g. sharded Postgres) | NoSQL (e.g. DynamoDB, Cassandra) |
|---|---|---|
| Access pattern fit | Great, but overkill for pure key lookups | Excellent, this is a key value workload |
| Native TTL support | Requires a custom expiry column and job | Often built in, expired rows vanish automatically |
| Horizontal write scaling | Needs manual sharding | Designed for it from the start |
| Joins across entities | Native and easy | Awkward, usually denormalized instead |

The Paste table has exactly one access pattern that matters at scale: fetch by pasteId. There are no complex joins on the hot path, a list of a user's own pastes is a secondary, lower volume query. That access pattern, combined with the need for painless horizontal write scaling and ideally native TTL support, points toward a NoSQL, wide column or document store for metadata rather than a traditional relational database, even though the schema itself is simple enough that either would technically work.

### 11.2 Partitioning the metadata store

![A paste id is hashed and the result decides which shard owns that row](../images/design-pastebin/1785228658133-713972190.png)

Partitioning by a hash of the paste id, rather than by creation time or owner, is the natural choice, and it is a direct payoff of the random id decision back in §5.1. Because paste ids are uniformly random, hashing them spreads rows evenly across shards automatically, with no hot shard problem the way a sequential id scheme would create, since a monotonically increasing id would concentrate all recent writes on whichever shard currently owns the top of the range.

### 11.3 Content addressable storage and deduplication

![Two different pastes with identical content hash to the same value and share one physical blob object with a reference count of two](../images/design-pastebin/1785228659743-612377870.png)

Because a paste is immutable once created, the blob store gets to do something a URL shortener has no equivalent of: use the content itself as the storage key. Every paste body is hashed with SHA-256, and that hash becomes both the lookup key in the blob store and the identity tracked by BlobRef. If two users happen to paste identical content, boilerplate stack traces and default config files are surprisingly common, the second write is a reference count increment, not a second multi-kilobyte upload. It is a small optimization on any individual paste, but at a billion plus paste scale, real world duplication rates make it a meaningful storage saving for close to zero extra complexity.

---

## 12. High-Level Data Flow

With the components and the schema in place, it helps to trace a request end to end, once for a write and once for a read.

### 12.1 The write flow

![A client posts to the gateway, the write service gets an id, stores the body by content hash, then writes the metadata row before responding](../images/design-pastebin/1785228698216-559672664.png)

The client sends the body and settings to the API gateway, which forwards it to the write service. The write service asks the id generator for a unique id, stores the body in the blob store keyed by its content hash, writes the metadata row pointing at that hash, and returns the finished link. Every one of those steps happens before the client gets a response, this path favors correctness over speed, which is affordable given how much lower its volume is than the read path.

### 12.2 The read flow

![A client requests a paste, the read service checks the cache, and only falls through to the metadata DB and blob store on a miss](../images/design-pastebin/1785228700115-743573468.png)

The client asks for a paste id. The read service checks the cache first, and on a hit, returns immediately with no other system involved at all. On a miss, it fetches the metadata row to find the content hash and check visibility, fetches the body from the blob store using that hash, and populates the cache before returning, so the next read for that same paste is a hit.

---

## 13. Detailed Workflows

### 13.1 The happy path

The two flows in §12 already describe the happy path directly: valid input, a healthy cache, healthy storage, a clean response. That is what the overwhelming majority of traffic looks like on any ordinary day.

### 13.2 When the write path partially fails

![The write service stores the body first; if the metadata write fails afterward, the orphaned blob is harmless and expires on its own, while the client simply retries](../images/design-pastebin/1785228701695-231765871.png)

Order matters more than it looks like it should here. The write service stores the body in the blob store before it writes the metadata row, never the other way around. If the metadata write then fails for any reason, a lock timeout, a network blip, the result is an orphaned blob object with no metadata pointing at it, which is completely harmless, a lifecycle rule quietly expires it later, and the client simply sees an error and retries the whole create. Flip that order, write metadata first, and a failure after that point would leave a metadata row pointing at content that was never actually saved, a broken paste that looks like it exists but returns nothing when opened. One ordering fails safe, the other does not, and that is worth being explicit about in an interview rather than treating storage writes as interchangeable.

### 13.3 A concrete walkthrough

![Alice creates an unlisted paste and shares the link; Bob opens it, causing a cache miss and populate, then opens it again later, causing a cache hit](../images/design-pastebin/1785228703144-137897688.png)

Alice is debugging a production crash and pastes the stack trace, marking it unlisted with a 7 day expiration, since it might contain internal hostnames she does not want indexed anywhere. She gets back paste.ly/x7Qk2R9p in under a second. That one write touches the id generator once, the blob store once, and the metadata DB once.

She drops the link in her team's chat. Bob opens it two minutes later, that first read is a cache miss, so the read service fetches the metadata row and the body from storage and populates the cache on its way back to him. A teammate, Carol, opens the same link the next morning while triaging the same incident, and because the cache entry from Bob's visit is still warm, her read never touches storage at all, it is served straight from memory. Seven days later, the expiration reaper notices this paste's time is up and removes it from the metadata store, the blob store, and the cache, all without anyone having to remember to clean it up manually.

---

## 14. Caching Strategy

Caching is where a pastebin genuinely has it easier than most systems, and it is worth pausing on exactly why.

### 14.1 What gets cached

![A read checks the cache first; on a miss it reads storage and populates the cache before returning](../images/design-pastebin/1785228661285-624548281.png)

A standard cache aside pattern: a read checks the cache first, and on a miss, reads through to the metadata DB and blob store, then writes the result into the cache before returning it to the caller. The next read for that same paste id is then a hit. Both the metadata and the body get cached together as a single entry keyed by paste id, since a read almost always needs both.

### 14.2 Why immutability makes this almost trivial

![Mutable data forces every write to invalidate the cache; an immutable paste can be cached until its own TTL with no invalidation logic at all](../images/design-pastebin/1785228662916-529989304.png)

Most systems that cache something mutable have to solve a genuinely hard problem: what happens to the cached copy when the underlying data changes. A paste sidesteps that problem entirely, once created, its content never changes. There is no write that needs to invalidate a cached read, no race between an update and a stale cache hit to worry about. The only way a cached paste ever needs to leave the cache before natural eviction is if it gets deleted or expires, and even that case has a clean answer: set the cache entry's own TTL to match the paste's expiresAt, so the cache entry disappears on its own schedule, in sync with the source of truth, rather than needing an explicit invalidation call from the reaper.

> **Keeping cache TTL aligned with expiresAt**
> 
> If a cache entry's TTL ran longer than the paste's actual expiration, a request could still get served content that is supposed to be gone. Aligning the two means the cache never has to be told about an expiration separately, it just naturally stops serving the paste at the same moment the source of truth would.

### 14.3 Eviction policy

With a working set this small relative to total storage, as estimated in §6.4, a straightforward least recently used eviction policy is more than sufficient. There is no need for anything fancier, the natural pattern of "heavily read right after creation, then rarely touched again" means LRU keeps exactly the right pastes warm without any custom logic.

---

## 15. Message Queues & Asynchronous Processing

Two jobs in this system are a poor fit for the synchronous request path, and both get handed off to queues instead.

### 15.1 Abuse scanning

![The write service publishes a new paste event to a queue; a scanner service consumes it and flags or takes down malicious content after the fact](../images/design-pastebin/1785228664419-699530204.png)

Scanning a paste's content for known malicious patterns, phishing kit signatures, leaked credential formats, malware payloads, takes real time, more than a create request should ever have to wait on. So the write service publishes a lightweight event, just the paste id, onto a scan queue the moment a paste is created, and returns to the client immediately. A pool of scanner service consumers drains that queue independently, and a paste that gets flagged is taken down after the fact rather than being blocked before it ever exists. That trade means a small window exists where a bad paste is briefly live, but it keeps the create path fast for the overwhelming majority of legitimate pastes, and §24.3 works through why that trade is worth making.

### 15.2 Expiration and cleanup

![A TTL index or scheduled scan feeds the reaper, which decrements the blob reference count, deletes the metadata row, and evicts the cache entry](../images/design-pastebin/1785228666250-872615566.png)

The reaper runs on a schedule, querying the expiresAt index from §10.1 for anything past due, in small batches rather than one giant sweep, so it never holds a long scan against the metadata table. For each expired paste it releases the blob reference (only actually deleting the object once the reference count hits zero, per §11.3), deletes the metadata row, and evicts the cache entry as a safety net in case that entry's own TTL has not yet fired.

> **Retries and a dead letter queue**
> 
> A blob delete or a metadata delete can fail transiently, a network blip, a throttled API call. Failed reaper operations get retried with exponential backoff, and after a small number of attempts, land on a dead letter queue for manual inspection rather than being silently dropped or retried forever. Losing track of a paste that should have expired is a privacy bug, not just an inconvenience, so failures here are treated seriously rather than best effort.

---

## 16. Load Balancing Strategy

Load balancing here follows a familiar shape, but it is worth being explicit about why it is needed and how session handling, or the lack of it, simplifies things.

### 16.1 Why a load balancer at all

![A load balancer spreads requests across multiple stateless read service instances](../images/design-pastebin/1785228667990-342109231.png)

A single instance of the read or write service can only handle so many concurrent requests before latency starts climbing. A load balancer spreads incoming traffic across a fleet of instances, so capacity scales by adding machines rather than by making one machine impossibly fast.

### 16.2 Session handling

This is genuinely simple here: reads and writes are stateless. A request carries everything it needs, a paste id, an optional auth token, there is no server side session state tying a client to a specific instance. That means the load balancer never needs sticky sessions, any healthy instance can serve any request, which keeps both the load balancer configuration and the failover story simple.

![The load balancer health checks each instance regularly and removes any unhealthy one from rotation](../images/design-pastebin/1785228669797-638317963.png)

Health checks run continuously against every instance behind the load balancer, and an instance that starts failing them gets pulled out of rotation automatically, before it can serve a wave of errors to real users.

---

## 17. Scaling Strategy

### 17.1 Horizontal over vertical

![A single bigger machine eventually hits a ceiling, while adding more machines scales cleanly thanks to random id based sharding](../images/design-pastebin/1785228673800-361348471.png)

Every stateless piece of this system, the write service, the read service, the scanner, scales horizontally: add more instances behind the load balancer as load grows. Vertical scaling, a bigger single machine, hits a ceiling fast and creates a much scarier single point of failure. The metadata store scales the same way, and it works cleanly here specifically because paste ids are random, which spreads load evenly across shards as capacity gets added, unlike a sequential scheme that would concentrate write pressure on one shard at a time.

### 17.2 Auto-scaling

![Rising queue depth or request rate triggers the auto scaler to spin up new instances](../images/design-pastebin/1785228671629-327569801.png)

The read service scales on request rate and latency, since that is the traffic that spikes unpredictably, a paste going viral on a forum is the pastebin equivalent of the reddit hug of death discussed in §23.2. The scanner service scales on a different signal entirely, scan queue depth, since a backlog there is a direct measure of how far behind the async pipeline has fallen, independent of how busy the read or write paths happen to be at that moment.

---

## 18. Database Scaling

### 18.1 Replication

![A leader accepts writes and replicates to several followers that serve reads](../images/design-pastebin/1785228676137-607172081.png)

Each metadata shard runs as a leader with several follower replicas. Writes go to the leader, reads can be served from followers, which spreads read load further and gives the system somewhere to fail over to if a leader goes down.

### 18.2 Sharding

![A consistent hash ring maps paste ids across shards, and adding or removing a shard only reshuffles a small slice of the keyspace](../images/design-pastebin/1785228677651-446721758.png)

Consistent hashing, rather than a fixed modulo scheme, is the right approach for distributing paste ids across shards. It means adding or removing a shard as the corpus grows only reshuffles a small fraction of the keyspace instead of nearly all of it, which matters a great deal at the billion plus row scale projected in §6.2.

### 18.3 Multi-region

![Metadata and blob storage replicate across regions so a paste created in one region is readable from another](../images/design-pastebin/1785228679081-813264277.png)

The blob store replicates cross region natively, most object storage services support this out of the box. The metadata store needs an explicit multi region replication strategy, since a paste created in one region should be readable from another with reasonably low latency. Given metadata rows are small and writes are infrequent relative to reads, asynchronous cross region replication is an easy trade to make here, the small window of replication lag almost never matters for a piece of content nobody was querying before it existed.

---

## 19. Consistency & Availability

### 19.1 CAP trade-offs by path

![Paste creation needs strong consistency to avoid a duplicate id, while a paste read can tolerate eventual consistency](../images/design-pastebin/1785228680658-733090174.png)

Not every operation in this system needs the same consistency guarantee, and pretending otherwise would over-engineer half of it. Creating a paste needs strong consistency for exactly one thing, the uniqueness check on the paste id, a duplicate id assigned to two different pastes would be a real correctness bug. Everything else about a read, view counts, cache freshness within the TTL window, is comfortably fine with eventual consistency, nobody is auditing a view counter to the exact second.

### 19.2 Availability over strict consistency on reads

| Component | Consistency model | Why |
|---|---|---|
| Paste id assignment | Strong | Two pastes must never share an id |
| Metadata read | Eventually consistent replica reads are fine | A few seconds of staleness is invisible to a reader |
| Blob store, cross region | Eventually consistent | Content is immutable, staleness means not-found-yet, never wrong-content |
| View count | Eventually consistent | Approximate is completely acceptable |

That last row is worth calling out: because a paste is immutable, eventual consistency across regions can never surface stale or wrong content the way it could for a mutable record, the only failure mode is a very brief window where a just-created paste is not yet visible in a region it has not replicated to. That is a far gentler failure mode than serving an out of date version of something that changes, which is exactly the class of bug eventual consistency usually has to be defended against.

---

## 20. Reliability & Fault Tolerance

![The metadata database and blob store both replicate across availability zones so a single zone failure never means data loss](../images/design-pastebin/1785228682057-269595526.png)

Every stateful piece of this system runs with redundancy baked in: metadata replicas span multiple availability zones, and the blob store's own durability guarantees are already built around storing multiple copies of every object. Losing a single machine, or even a full availability zone, should never cost a single paste's data.

| Component | Redundancy | Failure behavior |
|---|---|---|
| Read / write services | Many stateless instances behind a load balancer | Unhealthy instances are pulled from rotation automatically |
| Metadata DB | Leader plus multiple follower replicas | A follower is promoted on leader failure |
| Blob store | Multi copy, multi AZ by default | Object survives a single AZ outage |
| Cache | Clustered, not a single node | A node restart causes a partial, not total, cache loss |

Disaster recovery leans on the same multi region replication discussed in §18.3, a full region becoming unreachable is survivable because both metadata and blob content already exist elsewhere, even if a small window of the most recent writes has not yet replicated over.

---

## 21. Security Considerations

![A request passes through a rate limiter, then an auth check for private pastes, before content is ever rendered, always escaped and never executed](../images/design-pastebin/1785228683576-885562910.png)

A pastebin is a soft target, and security here is not an afterthought layered on at the end, it shapes several core decisions already covered elsewhere in this document.

- **Authentication and authorization:** private pastes require a valid auth token belonging to the paste's owner, checked on every single read, never cached as a one-time decision.
- **Encryption:** all traffic is TLS in transit, and both the metadata store and the blob store encrypt data at rest.
- **Rate limiting:** paste creation is rate limited per user, and per IP for anonymous callers, to blunt automated abuse, the mechanism is covered in full with real code in the Complete Code Implementation section.
- **Never render pasted content as executable:** a paste's body is always served as escaped, plain text, never interpreted as HTML or executed server side. Rendering pasted content unsafely would turn every paste creation into a potential stored cross-site scripting attack against every future viewer.
- **DDoS protection:** the CDN and global load balancer layer absorb volumetric attacks before they ever reach application instances.
- **Existence should not leak:** as covered in §9.4 and §13, a private paste a caller cannot access returns the identical response as an id that was never used, so probing ids never confirms anything.

---

## 22. Monitoring & Observability

A system this dependent on background processes, the reaper, the scanner, needs observability that goes beyond simple request counting, since a silently stalled background job is invisible in a request-rate dashboard until its consequences show up somewhere else entirely.

- **Logging:** structured logs for every create, read, delete, and reaper sweep, with a paste id present so any incident can be traced end to end.
- **Metrics:** request rate and latency per endpoint, cache hit ratio, scan queue depth, reaper sweep lag, blob store error rate.
- **Tracing:** distributed traces across the gateway, read or write service, cache, and storage, so a slow read can be attributed to the exact hop responsible.
- **Alerting:** paged alerts on cache hit ratio dropping sharply (a sign of a cache cluster problem or a sudden traffic pattern shift), reaper lag growing past a threshold (a sign expired, supposedly-gone content is still reachable), and scan queue depth climbing unbounded (a sign the scanner fleet cannot keep up).

Reaper lag deserves particular attention as a metric, because unlike most backlogs, letting it grow is not just a performance problem, it is a correctness and trust problem: a user who set a paste to expire, or to burn after reading, is relying on that promise being kept close to on time.

---

## 23. Bottlenecks & Single Points of Failure

### 23.1 Where this design could break

![The metadata DB, the blob store, and the id generator are each potential bottlenecks, with specific mitigations for each](../images/design-pastebin/1785228685064-655316353.png)

The metadata database would become a hot shard risk if paste ids were ever changed to something non-random, which is exactly why §5.1 and §11.2 treat random id generation as a load distribution mechanism, not just a security one. The blob store is a regional single point of failure without the cross region replication from §18.3. The id generator could, in principle, spiral into a collision retry storm if the id space were too small relative to the corpus, which is precisely the arithmetic worked out in §24.1.

### 23.2 The viral paste problem

![A suddenly viral paste can cause its cache entry to expire under heavy load, sending a thundering herd of requests to the database at once](../images/design-pastebin/1785228687227-84414639.png)

A paste that unexpectedly gets shared to a huge audience, posted to a large forum or picked up by a bot, can see its read rate spike by orders of magnitude in minutes. If that paste's cache entry happens to expire during the spike, every one of those simultaneous requests falls through to storage at once, a thundering herd that can overload the database far more than the raw read volume alone would suggest. Request coalescing, where the first miss for a given id triggers the storage fetch and every concurrent request for that same id waits on that one in-flight fetch rather than starting its own, is the standard defense, and it is worth naming explicitly as the mitigation for this scenario in an interview.

---

## 24. Trade-Offs

### 24.1 Random ids vs sequential ids

![A sequential counter is guessable and creates a hot shard, while a random high entropy id is unguessable and spreads load evenly](../images/design-pastebin/1785228688796-984358464.png)

| Approach | Guessability | Shard distribution | Collision handling needed |
|---|---|---|---|
| Sequential counter, base62 encoded | Fully enumerable | Hot, concentrated on the newest shard | None, uniqueness is automatic |
| Random 8 char base62 id | Effectively unguessable | Uniform across shards | Yes, a rare retry on conflict |

It is worth working out exactly how rare that collision retry actually is, since "rare" alone is not a convincing argument. The birthday style estimate for expected collisions across N random draws from a space of size M is roughly N squared divided by 2M. With N at 1.2 billion pastes and M at about 218 trillion possible 8 character ids, that comes out to roughly 1.44 times 10 to the 18th, divided by about 4.36 times 10 to the 14th, which lands around **3,300 expected collisions** over the entire lifetime of the system. Out of 1.2 billion creates, that is a collision rate of roughly 0.000275%, a number small enough that the retry path in §5.1's code sample almost never actually executes, but real enough that skipping the existence check entirely would eventually corrupt a paste's data by silently overwriting it.

### 24.2 Body in the database vs body in a blob store

![Storing the body in a database row bloats the buffer cache and backups, while a blob store keeps it cheap and independently scalable](../images/design-pastebin/1785228690258-966959727.png)

Storing the raw text directly in a column on the metadata row would be simpler to build on day one, one write, one table. It falls apart at scale for reasons covered in §7.7: large row values inflate the database's buffer cache with data that is never actually queried by content, bloat every backup and replication stream, and tie the cost and scaling curve of cheap, bulky text storage to the cost and scaling curve of a database built for fast structured lookups. Splitting the two, as this design does, lets each piece scale on its own economics.

### 24.3 Synchronous vs asynchronous abuse scanning

![Scanning synchronously makes every create pay the latency cost, while async scanning keeps creates fast and takes down flagged content after the fact](../images/design-pastebin/1785228691743-492072039.png)

Scanning every paste before confirming its creation would catch malicious content before it is ever reachable, at the cost of making every single create request, including the overwhelming majority that are completely legitimate, pay for a scan that usually finds nothing. Scanning asynchronously keeps the create path fast for everyone and accepts a short window where a bad paste could theoretically be live before takedown. Given how the vast majority of pastebin abuse is discovered and reported over a longer timescale than that brief window anyway, this design accepts that trade in favor of not punishing every legitimate user's create latency for the sake of the rare malicious one.

---

## 25. Cost Optimization

With storage growing every day as shown in §6.2, cost optimization here is mostly a storage tiering problem, not a compute one.

- **Storage class tiering:** pastes that have not been read in a long time, especially from the permanent, signed-in-user slice of the corpus, can be moved to a cheaper, less immediately accessible storage class automatically, since a paste nobody has opened in months is unlikely to need millisecond retrieval.
- **CDN caching for raw content:** serving the raw text endpoint through a CDN with long cache headers, safe because content is immutable, cuts origin bandwidth and compute for popular pastes dramatically.
- **Deduplication:** the content addressable storage from §11.3 is itself a cost optimization, not just a neat trick, every duplicate paste avoided is real storage never purchased.
- **Right sized reaper batching:** a reaper that runs frequent, small sweeps rather than one enormous daily job avoids paying for a burst of compute and database load once a day, spreading the cost evenly instead.

---

## 26. Edge Cases

A handful of scenarios are worth naming explicitly, since each one exposes a decision made earlier in this document.

- **A paste right at the size cap:** a 1 MB paste should stream to the blob store rather than being buffered entirely in application memory, so a burst of maximum-size creates cannot exhaust a service instance's memory.
- **A paste going viral mid-life:** covered in §23.2, request coalescing prevents a cache expiry from turning into a thundering herd.
- **Clock skew across regions affecting TTL:** if one region's clock drifts ahead, it could expire a paste slightly before another region does. Using a single, centrally assigned expiresAt timestamp computed at creation time, rather than having each region compute its own countdown independently, keeps expiration consistent regardless of any single region's local clock drift.
- **A shared blob reference during expiry:** the reference counting from §11.3 exists specifically so reaping one paste's expired row never deletes content another, still-active paste still depends on.
- **An unlisted link forwarded somewhere unintended:** this is a real risk with the unlisted visibility tier, and it is an inherent trade of that model, not a bug. Anything genuinely sensitive belongs in the private tier, which enforces ownership rather than relying on the link staying secret.
- **Burn-after-read racing two simultaneous opens:** if two requests for the same burn-after-read paste arrive at nearly the same instant, the read service's mark-as-expired step needs to be atomic, so exactly one of the two requests successfully reads the content and the other sees it as already gone, rather than both succeeding.

---

## 27. Production Considerations

### 27.1 Canary rollouts

![A new version first gets a small slice of traffic, is watched for errors, then either ramps to full traffic or rolls back automatically](../images/design-pastebin/1785228693342-894002608.png)

New versions of the read service, given how latency sensitive and high traffic that path is, roll out to a small percentage of traffic first, get watched closely for error rate and latency regressions, and either ramp up automatically or roll back automatically, rather than deploying to the entire fleet in one step.

### 27.2 Blue-green for the write path

![A new version runs warmed up alongside the live one, and the load balancer cuts traffic over once it is verified healthy](../images/design-pastebin/1785228694863-439354290.png)

The write service, which touches durable storage on every request, favors a blue-green deployment: a fully warmed up new version running alongside the current live one, with traffic cut over at the load balancer only once the new version is verified healthy, giving an instant, clean rollback path if something is wrong.

### 27.3 Schema migrations and feature flags

Changes to the metadata schema roll out as additive, backward compatible changes, a new optional column deployed and populated before any code path starts depending on it, never a breaking change shipped in lockstep with application code. New features, like a future password protected visibility tier, ship behind a feature flag, so they can be enabled gradually and disabled instantly if something goes wrong, without a full redeploy.

---

## 28. Future Improvements

None of these are needed for the core system described so far, but each is a natural next step an interviewer might probe.

- **Paste revisions:** letting an owner save a new version of a paste while keeping the old ones accessible, closer to how a code snippet tool like a gist behaves, would require rethinking the immutability assumption this entire caching strategy leans on.
- **Password protected pastes:** a visibility tier between unlisted and private, viewable by anyone with both the link and a shared password, useful for sharing outside a system's own user base.
- **Full text search across public pastes:** would need a dedicated search index fed asynchronously off the same creation event already published to the scan queue, rather than querying the metadata store directly.
- **Programmatic access via API keys:** for tools and scripts that create pastes automatically, with their own, separate rate limiting tier from interactive users.
- **Active-active multi region writes:** today writes are effectively single-region per request; a more ambitious version could accept writes in any region and reconcile, though the random id scheme already means this would not introduce new collision risk beyond what §24.1 already accounts for.

---

## 29. Follow-Up Questions

A few questions an interviewer is likely to reach for once the core design is on the board.

- "What stops someone from writing a script that creates a million pastes a minute?" The rate limiter from §21 and the Complete Code Implementation section, plus a hard per-paste size cap, are the first line of defense.
- "How would you support a paste with a hundred million views?" That is exactly the cache stampede scenario from §23.2, request coalescing plus a sufficiently long cache TTL for hot content handles it without every read touching storage.
- "What happens if the scanner falls behind?" The scan queue depth metric from §22 pages someone, and the scanner service auto-scales on that same signal per §17.2, before a meaningful amount of unscanned content accumulates.
- "Could you make paste ids shorter?" Only by giving up either the random id space needed for unguessability, discussed in §5.1, or by accepting a meaningfully higher collision rate than the one worked out in §24.1, there is a real trade there, not a free lunch.
- "How is this different from designing a URL shortener?" The redirect target in a URL shortener is a pointer to someone else's content and is never secret; a paste's body is the actual content, self-hosted, filterable for abuse, and in some visibility tiers, genuinely intended to stay confidential, which changes the storage, caching, and security model throughout.

---

## 30. Final Architecture Diagram

![The complete system: CDN and global load balancing in front, an API gateway routing to write, read, auth, and reaper services, a storage split between a sharded metadata database and a cross region replicated blob store, an async scan pipeline, and monitoring watching every service](../images/design-pastebin/1785228696459-411771177.png)

Every piece discussed across the last twenty nine sections is in this one diagram: the write and read paths splitting immediately after the gateway, the storage split between fast metadata and cheap blob content that runs through nearly every section of this document, the async scan and reaper pipelines running independently of the request path, and multi region replication underneath all of it. Nothing here is a new idea, it is the same system, assembled.

---

## Complete Code Implementation

Everything so far has described the shape of the system. This section makes it concrete with real, working Java, Python, and C++, the six pieces that actually carry the write path, the read path, and the background cleanup described in §7 through §15. These are not pseudocode, they are genuine implementations that could be dropped into a real service with minimal changes.

### PasteIdGenerator

The random, collision-checked id allocation strategy from §5.1 and §24.1. Notice how small the retry loop is, it exists to be correct, not because it is expected to run more than once in the overwhelming majority of calls.

**java**

```java
import java.security.SecureRandom;

public class PasteIdGenerator {

    private static final String ALPHABET = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";
    private static final int ID_LENGTH = 8;
    private static final int MAX_ATTEMPTS = 5;

    private final SecureRandom random = new SecureRandom();
    private final PasteRepository pasteRepository;

    public PasteIdGenerator(PasteRepository pasteRepository) {
        this.pasteRepository = pasteRepository;
    }

    // Draws a fresh random id and retries on the rare chance it already
    // exists. At 8 characters of base62 this loop almost never runs
    // more than once, see the worked collision math in the doc's Trade-Offs
    // section for exactly how rare.
    public String generate() {
        for (int attempt = 0; attempt < MAX_ATTEMPTS; attempt++) {
            String candidate = randomId();
            if (!pasteRepository.exists(candidate)) {
                return candidate;
            }
        }
        throw new IllegalStateException("Could not allocate a unique paste id, id space may need widening");
    }

    private String randomId() {
        StringBuilder sb = new StringBuilder(ID_LENGTH);
        for (int i = 0; i < ID_LENGTH; i++) {
            sb.append(ALPHABET.charAt(random.nextInt(ALPHABET.length())));
        }
        return sb.toString();
    }
}
```

**python**

```python
import random
import string


class PasteIdGenerator:
    ALPHABET = string.ascii_lowercase + string.ascii_uppercase + string.digits
    ID_LENGTH = 8
    MAX_ATTEMPTS = 5

    def __init__(self, paste_repository):
        self.paste_repository = paste_repository

    def generate(self) -> str:
        # Draws a fresh random id and retries on the rare chance it
        # already exists. At 8 characters of base62 this loop almost
        # never runs more than once.
        for _ in range(self.MAX_ATTEMPTS):
            candidate = self._random_id()
            if not self.paste_repository.exists(candidate):
                return candidate
        raise RuntimeError("Could not allocate a unique paste id, id space may need widening")

    def _random_id(self) -> str:
        rng = random.SystemRandom()
        return "".join(rng.choice(self.ALPHABET) for _ in range(self.ID_LENGTH))
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class PasteRepository {
public:
    virtual bool exists(const string& candidate) = 0;
    virtual ~PasteRepository() = default;
};

class PasteIdGenerator {
    static constexpr int ID_LENGTH = 8;
    static constexpr int MAX_ATTEMPTS = 5;
    const string alphabet = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";
    PasteRepository* pasteRepository;
    mt19937_64 rng{random_device{}()};

public:
    explicit PasteIdGenerator(PasteRepository* repo) : pasteRepository(repo) {}

    // Draws a fresh random id and retries on the rare chance it already
    // exists. At 8 characters of base62 this loop almost never runs
    // more than once.
    string generate() {
        for (int attempt = 0; attempt < MAX_ATTEMPTS; attempt++) {
            string candidate = randomId();
            if (!pasteRepository->exists(candidate)) {
                return candidate;
            }
        }
        throw runtime_error("Could not allocate a unique paste id, id space may need widening");
    }

private:
    string randomId() {
        uniform_int_distribution<int> dist(0, (int)alphabet.size() - 1);
        string id(ID_LENGTH, ' ');
        for (int i = 0; i < ID_LENGTH; i++) {
            id[i] = alphabet[dist(rng)];
        }
        return id;
    }
};
```

### ContentAddressableBlobStore

The storage split from §7.7, plus the deduplication and reference counting logic from §11.3. Two pastes with identical content end up sharing one physical object.

**java**

```java
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;

public class ContentAddressableBlobStore {

    private final S3Client s3Client;
    private final BlobRefRepository blobRefRepository;
    private final String bucket;

    public ContentAddressableBlobStore(S3Client s3Client, BlobRefRepository blobRefRepository, String bucket) {
        this.s3Client = s3Client;
        this.blobRefRepository = blobRefRepository;
        this.bucket = bucket;
    }

    // The hash of the body doubles as its key, so writing identical
    // content twice becomes a reference count increment, not a second
    // upload.
    public String store(byte[] body) {
        String contentHash = sha256Hex(body);
        if (blobRefRepository.incrementIfExists(contentHash)) {
            return contentHash;
        }
        String key = "pastes/" + contentHash;
        s3Client.putObject(bucket, key, body);
        blobRefRepository.createWithRefCount(contentHash, key, 1);
        return contentHash;
    }

    public byte[] fetch(String contentHash) {
        return s3Client.getObject(bucket, "pastes/" + contentHash);
    }

    // Called by the reaper. The physical object is only removed once no
    // paste anywhere in the system still references it.
    public void release(String contentHash) {
        int remaining = blobRefRepository.decrementAndGet(contentHash);
        if (remaining <= 0) {
            s3Client.deleteObject(bucket, "pastes/" + contentHash);
            blobRefRepository.delete(contentHash);
        }
    }

    private String sha256Hex(byte[] body) {
        try {
            MessageDigest digest = MessageDigest.getInstance("SHA-256");
            byte[] hash = digest.digest(body);
            StringBuilder hex = new StringBuilder();
            for (byte b : hash) {
                hex.append(String.format("%02x", b));
            }
            return hex.toString();
        } catch (NoSuchAlgorithmException e) {
            throw new IllegalStateException(e);
        }
    }
}
```

**python**

```python
import hashlib


class ContentAddressableBlobStore:
    def __init__(self, s3_client, blob_ref_repository, bucket):
        self.s3_client = s3_client
        self.blob_ref_repository = blob_ref_repository
        self.bucket = bucket

    def store(self, body: bytes) -> str:
        # Two pastes with identical content share one physical object.
        content_hash = hashlib.sha256(body).hexdigest()
        if self.blob_ref_repository.increment_if_exists(content_hash):
            return content_hash
        key = f"pastes/{content_hash}"
        self.s3_client.put_object(self.bucket, key, body)
        self.blob_ref_repository.create_with_ref_count(content_hash, key, 1)
        return content_hash

    def fetch(self, content_hash: str) -> bytes:
        return self.s3_client.get_object(self.bucket, f"pastes/{content_hash}")

    def release(self, content_hash: str) -> None:
        # Called by the reaper, only removes the object once nothing
        # anywhere in the system still references it.
        remaining = self.blob_ref_repository.decrement_and_get(content_hash)
        if remaining <= 0:
            self.s3_client.delete_object(self.bucket, f"pastes/{content_hash}")
            self.blob_ref_repository.delete(content_hash)
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class S3Client {
public:
    virtual void putObject(const string& bucket, const string& key, const string& body) = 0;
    virtual string getObject(const string& bucket, const string& key) = 0;
    virtual void deleteObject(const string& bucket, const string& key) = 0;
    virtual ~S3Client() = default;
};

class BlobRefRepository {
public:
    virtual bool incrementIfExists(const string& contentHash) = 0;
    virtual void createWithRefCount(const string& contentHash, const string& key, int refCount) = 0;
    virtual int decrementAndGet(const string& contentHash) = 0;
    virtual void remove(const string& contentHash) = 0;
    virtual ~BlobRefRepository() = default;
};

class ContentAddressableBlobStore {
    S3Client* s3Client;
    BlobRefRepository* blobRefRepository;
    string bucket;

public:
    ContentAddressableBlobStore(S3Client* s3, BlobRefRepository* refs, string bucketName)
        : s3Client(s3), blobRefRepository(refs), bucket(move(bucketName)) {}

    // Two pastes with identical content share one physical object, the
    // hash of the body doubles as its key.
    string store(const string& body) {
        string contentHash = sha256Hex(body);
        if (blobRefRepository->incrementIfExists(contentHash)) {
            return contentHash;
        }
        string key = "pastes/" + contentHash;
        s3Client->putObject(bucket, key, body);
        blobRefRepository->createWithRefCount(contentHash, key, 1);
        return contentHash;
    }

    string fetch(const string& contentHash) {
        return s3Client->getObject(bucket, "pastes/" + contentHash);
    }

    // Called by the reaper, only removes the object once nothing else
    // in the system still references it.
    void release(const string& contentHash) {
        int remaining = blobRefRepository->decrementAndGet(contentHash);
        if (remaining <= 0) {
            s3Client->deleteObject(bucket, "pastes/" + contentHash);
            blobRefRepository->remove(contentHash);
        }
    }

private:
    // A placeholder hash so this snippet stays dependency free. A real
    // deployment would swap this for a proper SHA-256 implementation,
    // for example via a crypto library like OpenSSL.
    string sha256Hex(const string& body) {
        size_t h = hash<string>{}(body);
        ostringstream oss;
        oss << hex << h;
        return oss.str();
    }
};
```

### PasteMetadataService

The write path from §12.1: store the body first, then write metadata, in that order, exactly as reasoned through in §13.2's failure scenario, and publish a scan event without waiting on it.

**java**

```java
import java.time.Instant;

public class PasteMetadataService {

    private final PasteIdGenerator idGenerator;
    private final ContentAddressableBlobStore blobStore;
    private final PasteRepository pasteRepository;
    private final ScanQueuePublisher scanQueuePublisher;

    public PasteMetadataService(PasteIdGenerator idGenerator, ContentAddressableBlobStore blobStore,
                                 PasteRepository pasteRepository, ScanQueuePublisher scanQueuePublisher) {
        this.idGenerator = idGenerator;
        this.blobStore = blobStore;
        this.pasteRepository = pasteRepository;
        this.scanQueuePublisher = scanQueuePublisher;
    }

    public Paste create(CreatePasteRequest request) {
        // Store the body first. If the metadata write below fails, the
        // orphaned blob is harmless and expires on its own lifecycle rule,
        // whereas the opposite order could leave a metadata row pointing
        // at content that was never actually saved.
        String contentHash = blobStore.store(request.getBody());

        Paste paste = new Paste(
            idGenerator.generate(),
            request.getOwnerId(),
            request.getVisibility(),
            request.getLanguageHint(),
            contentHash,
            request.getBody().length,
            Instant.now(),
            request.getExpiresAt(),
            request.isBurnAfterRead()
        );

        pasteRepository.save(paste);
        // Scanning happens off the hot path, a flagged paste gets pulled
        // down after the fact rather than blocking every legitimate create.
        scanQueuePublisher.publish(paste.getPasteId());
        return paste;
    }
}
```

**python**

```python
from datetime import datetime


class PasteMetadataService:
    def __init__(self, id_generator, blob_store, paste_repository, scan_queue_publisher):
        self.id_generator = id_generator
        self.blob_store = blob_store
        self.paste_repository = paste_repository
        self.scan_queue_publisher = scan_queue_publisher

    def create(self, request):
        # Store the body first, an orphaned blob on a later failure is
        # harmless, an orphaned metadata row pointing at nothing is not.
        content_hash = self.blob_store.store(request.body)

        paste = Paste(
            paste_id=self.id_generator.generate(),
            owner_id=request.owner_id,
            visibility=request.visibility,
            language_hint=request.language_hint,
            content_hash=content_hash,
            size_bytes=len(request.body),
            created_at=datetime.utcnow(),
            expires_at=request.expires_at,
            burn_after_read=request.burn_after_read,
        )

        self.paste_repository.save(paste)
        # Off the hot path: a flagged paste gets pulled down after the
        # fact instead of blocking every legitimate create request.
        self.scan_queue_publisher.publish(paste.paste_id)
        return paste
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

struct CreatePasteRequest {
    string body;
    string ownerId;
    string visibility;
    string languageHint;
    optional<chrono::system_clock::time_point> expiresAt;
    bool burnAfterRead;
};

struct Paste {
    string pasteId;
    string ownerId;
    string visibility;
    string languageHint;
    string contentHash;
    size_t sizeBytes;
    chrono::system_clock::time_point createdAt;
    optional<chrono::system_clock::time_point> expiresAt;
    bool burnAfterRead;
};

class PasteIdGenerator { public: virtual string generate() = 0; virtual ~PasteIdGenerator() = default; };
class ContentAddressableBlobStore { public: virtual string store(const string& body) = 0; virtual ~ContentAddressableBlobStore() = default; };
class PasteRepository { public: virtual void save(const Paste& paste) = 0; virtual ~PasteRepository() = default; };
class ScanQueuePublisher { public: virtual void publish(const string& pasteId) = 0; virtual ~ScanQueuePublisher() = default; };

class PasteMetadataService {
    PasteIdGenerator* idGenerator;
    ContentAddressableBlobStore* blobStore;
    PasteRepository* pasteRepository;
    ScanQueuePublisher* scanQueuePublisher;

public:
    PasteMetadataService(PasteIdGenerator* idGen, ContentAddressableBlobStore* blobs,
                          PasteRepository* repo, ScanQueuePublisher* scanner)
        : idGenerator(idGen), blobStore(blobs), pasteRepository(repo), scanQueuePublisher(scanner) {}

    Paste create(const CreatePasteRequest& request) {
        // Store the body first, an orphaned blob on a later failure is
        // harmless, an orphaned metadata row pointing at nothing is not.
        string contentHash = blobStore->store(request.body);

        Paste paste{
            idGenerator->generate(), request.ownerId, request.visibility, request.languageHint,
            contentHash, request.body.size(), chrono::system_clock::now(),
            request.expiresAt, request.burnAfterRead
        };

        pasteRepository->save(paste);
        // Off the hot path, a flagged paste gets pulled down after the
        // fact rather than blocking every legitimate create.
        scanQueuePublisher->publish(paste.pasteId);
        return paste;
    }
};
```

### PasteReadService

The cache-aside read path from §12.2 and §14, plus the visibility enforcement from §13 and the burn-after-read handling from §2.2. A cache hit returns almost immediately, the enforcement and burn logic run either way.

**java**

```java
public class PasteReadService {

    private final CacheClient cache;
    private final PasteRepository pasteRepository;
    private final ContentAddressableBlobStore blobStore;

    public PasteReadService(CacheClient cache, PasteRepository pasteRepository, ContentAddressableBlobStore blobStore) {
        this.cache = cache;
        this.pasteRepository = pasteRepository;
        this.blobStore = blobStore;
    }

    public PasteView read(String pasteId, String requestingUserId) {
        PasteView cached = cache.get(pasteId);
        if (cached != null) {
            return finishRead(cached, requestingUserId);
        }

        Paste paste = pasteRepository.findById(pasteId)
            .orElseThrow(() -> new PasteNotFoundException(pasteId));

        if (paste.isExpired()) {
            // Treat an expired-but-not-yet-reaped row the same as missing,
            // the background reaper cleans it up on its own schedule.
            throw new PasteNotFoundException(pasteId);
        }

        byte[] body = blobStore.fetch(paste.getContentHash());
        PasteView view = new PasteView(paste, body);

        // Content is immutable once created, so this cache entry never
        // needs invalidation, only an expiry aligned to the paste's own TTL.
        cache.put(pasteId, view, paste.getExpiresAt());
        return finishRead(view, requestingUserId);
    }

    private PasteView finishRead(PasteView view, String requestingUserId) {
        enforceVisibility(view.getPaste(), requestingUserId);
        if (view.getPaste().isBurnAfterRead()) {
            pasteRepository.markExpiredImmediately(view.getPaste().getPasteId());
            cache.evict(view.getPaste().getPasteId());
        }
        return view;
    }

    private void enforceVisibility(Paste paste, String requestingUserId) {
        boolean isPrivate = paste.getVisibility() == Visibility.PRIVATE;
        boolean isOwner = requestingUserId != null && requestingUserId.equals(paste.getOwnerId());
        if (isPrivate && !isOwner) {
            // A private paste returns the same not-found error a missing
            // id would, so existence is never leaked to a non-owner.
            throw new PasteNotFoundException(paste.getPasteId());
        }
    }
}
```

**python**

```python
class PasteNotFoundException(Exception):
    pass


class PasteReadService:
    def __init__(self, cache, paste_repository, blob_store):
        self.cache = cache
        self.paste_repository = paste_repository
        self.blob_store = blob_store

    def read(self, paste_id, requesting_user_id=None):
        cached = self.cache.get(paste_id)
        if cached is not None:
            return self._finish_read(cached, requesting_user_id)

        paste = self.paste_repository.find_by_id(paste_id)
        if paste is None or paste.is_expired():
            # Not-yet-reaped but expired rows are treated as missing.
            raise PasteNotFoundException(paste_id)

        body = self.blob_store.fetch(paste.content_hash)
        view = PasteView(paste, body)

        # Immutable content never needs cache invalidation, only an
        # expiry aligned to the paste's own TTL.
        self.cache.put(paste_id, view, paste.expires_at)
        return self._finish_read(view, requesting_user_id)

    def _finish_read(self, view, requesting_user_id):
        self._enforce_visibility(view.paste, requesting_user_id)
        if view.paste.burn_after_read:
            self.paste_repository.mark_expired_immediately(view.paste.paste_id)
            self.cache.evict(view.paste.paste_id)
        return view

    def _enforce_visibility(self, paste, requesting_user_id):
        is_private = paste.visibility == "PRIVATE"
        is_owner = requesting_user_id is not None and requesting_user_id == paste.owner_id
        if is_private and not is_owner:
            # Same error as a missing id, so existence of a private paste
            # is never leaked to a non-owner.
            raise PasteNotFoundException(paste.paste_id)
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

struct Paste {
    string pasteId;
    string ownerId;
    string visibility;
    string contentHash;
    optional<chrono::system_clock::time_point> expiresAt;
    bool burnAfterRead;
};

struct PasteView {
    Paste paste;
    string body;
};

class PasteNotFoundException : public runtime_error {
public:
    explicit PasteNotFoundException(const string& pasteId) : runtime_error("paste not found: " + pasteId) {}
};

class CacheClient {
public:
    virtual optional<PasteView> get(const string& pasteId) = 0;
    virtual void put(const string& pasteId, const PasteView& view, optional<chrono::system_clock::time_point> expiresAt) = 0;
    virtual void evict(const string& pasteId) = 0;
    virtual ~CacheClient() = default;
};

class PasteRepository {
public:
    virtual optional<Paste> findById(const string& pasteId) = 0;
    virtual void markExpiredImmediately(const string& pasteId) = 0;
    virtual ~PasteRepository() = default;
};

class BlobStore {
public:
    virtual string fetch(const string& contentHash) = 0;
    virtual ~BlobStore() = default;
};

class PasteReadService {
    CacheClient* cache;
    PasteRepository* pasteRepository;
    BlobStore* blobStore;

public:
    PasteReadService(CacheClient* c, PasteRepository* repo, BlobStore* blobs)
        : cache(c), pasteRepository(repo), blobStore(blobs) {}

    PasteView read(const string& pasteId, const optional<string>& requestingUserId) {
        auto cached = cache->get(pasteId);
        if (cached.has_value()) {
            return finishRead(cached.value(), requestingUserId);
        }

        auto pasteOpt = pasteRepository->findById(pasteId);
        bool expired = pasteOpt.has_value() && pasteOpt->expiresAt.has_value()
            && pasteOpt->expiresAt.value() < chrono::system_clock::now();
        if (!pasteOpt.has_value() || expired) {
            // Not-yet-reaped but expired rows are treated as missing.
            throw PasteNotFoundException(pasteId);
        }

        string body = blobStore->fetch(pasteOpt->contentHash);
        PasteView view{pasteOpt.value(), body};

        // Immutable content never needs invalidation, only an expiry
        // aligned to the paste's own TTL.
        cache->put(pasteId, view, pasteOpt->expiresAt);
        return finishRead(view, requestingUserId);
    }

private:
    PasteView finishRead(PasteView view, const optional<string>& requestingUserId) {
        enforceVisibility(view.paste, requestingUserId);
        if (view.paste.burnAfterRead) {
            pasteRepository->markExpiredImmediately(view.paste.pasteId);
            cache->evict(view.paste.pasteId);
        }
        return view;
    }

    void enforceVisibility(const Paste& paste, const optional<string>& requestingUserId) {
        bool isPrivate = paste.visibility == "PRIVATE";
        bool isOwner = requestingUserId.has_value() && requestingUserId.value() == paste.ownerId;
        if (isPrivate && !isOwner) {
            // Same error as a missing id, existence is never leaked.
            throw PasteNotFoundException(paste.pasteId);
        }
    }
};
```

> **Why the not-found error is reused for private pastes**
> 
> Returning a distinct forbidden response for a private paste a caller cannot access would confirm that the id is real, even if the content stays hidden. Returning the identical not-found response for both cases means probing random ids never reveals which ones actually exist.

### PasteExpirationReaper

The background sweep from §15.2, working through the expired batch and releasing the blob reference before deleting the metadata row, exactly the ordering that keeps deduplicated content safe.

**java**

```java
import java.time.Instant;
import java.util.List;

public class PasteExpirationReaper {

    private static final int BATCH_SIZE = 500;

    private final PasteRepository pasteRepository;
    private final ContentAddressableBlobStore blobStore;
    private final CacheClient cache;

    public PasteExpirationReaper(PasteRepository pasteRepository, ContentAddressableBlobStore blobStore, CacheClient cache) {
        this.pasteRepository = pasteRepository;
        this.blobStore = blobStore;
        this.cache = cache;
    }

    // Runs on a schedule (every minute is plenty). Deletes in small
    // batches so a slow sweep never holds a long-lived lock or scan
    // against the metadata table.
    public void sweep() {
        List<Paste> expired = pasteRepository.findExpiredBatch(Instant.now(), BATCH_SIZE);
        for (Paste paste : expired) {
            // Only drops the physical object once its reference count
            // hits zero, so a duplicate-content paste created by someone
            // else is never affected by this paste's own expiry.
            blobStore.release(paste.getContentHash());
            pasteRepository.delete(paste.getPasteId());
            cache.evict(paste.getPasteId());
        }
    }
}
```

**python**

```python
from datetime import datetime

BATCH_SIZE = 500


class PasteExpirationReaper:
    def __init__(self, paste_repository, blob_store, cache):
        self.paste_repository = paste_repository
        self.blob_store = blob_store
        self.cache = cache

    def sweep(self):
        # Runs on a schedule, small batches so a slow sweep never holds
        # a long-lived scan against the metadata table.
        expired = self.paste_repository.find_expired_batch(datetime.utcnow(), BATCH_SIZE)
        for paste in expired:
            # Only drops the object once its reference count hits zero.
            self.blob_store.release(paste.content_hash)
            self.paste_repository.delete(paste.paste_id)
            self.cache.evict(paste.paste_id)
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

constexpr int BATCH_SIZE = 500;

struct Paste { string pasteId; string contentHash; };

class PasteRepository {
public:
    virtual vector<Paste> findExpiredBatch(chrono::system_clock::time_point now, int batchSize) = 0;
    virtual void remove(const string& pasteId) = 0;
    virtual ~PasteRepository() = default;
};

class ContentAddressableBlobStore {
public:
    virtual void release(const string& contentHash) = 0;
    virtual ~ContentAddressableBlobStore() = default;
};

class CacheClient {
public:
    virtual void evict(const string& pasteId) = 0;
    virtual ~CacheClient() = default;
};

class PasteExpirationReaper {
    PasteRepository* pasteRepository;
    ContentAddressableBlobStore* blobStore;
    CacheClient* cache;

public:
    PasteExpirationReaper(PasteRepository* repo, ContentAddressableBlobStore* blobs, CacheClient* c)
        : pasteRepository(repo), blobStore(blobs), cache(c) {}

    // Runs on a schedule, small batches so a slow sweep never holds a
    // long-lived scan against the metadata table.
    void sweep() {
        auto expired = pasteRepository->findExpiredBatch(chrono::system_clock::now(), BATCH_SIZE);
        for (const auto& paste : expired) {
            // Only drops the object once its reference count hits zero.
            blobStore->release(paste.contentHash);
            pasteRepository->remove(paste.pasteId);
            cache->evict(paste.pasteId);
        }
    }
};
```

### PasteRateLimiter

The token bucket rate limiter behind the abuse prevention discussion in §21, keyed per user or per IP for anonymous callers, guarding the create endpoint from §9.1.

**java**

```java
import java.time.Duration;
import java.time.Instant;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

public class PasteRateLimiter {

    private static final int MAX_TOKENS = 20;
    private static final double REFILL_PER_SECOND = 0.5; // one new paste every 2 seconds, sustained

    private final Map<String, Bucket> buckets = new ConcurrentHashMap<>();

    // Called once per create request, keyed by user id or IP for
    // anonymous callers. Returns false when the caller should get a 429.
    public boolean tryAcquire(String key) {
        Bucket bucket = buckets.computeIfAbsent(key, k -> new Bucket(MAX_TOKENS, Instant.now()));
        synchronized (bucket) {
            refill(bucket);
            if (bucket.tokens >= 1.0) {
                bucket.tokens -= 1.0;
                return true;
            }
            return false;
        }
    }

    private void refill(Bucket bucket) {
        Instant now = Instant.now();
        double elapsedSeconds = Duration.between(bucket.lastRefill, now).toMillis() / 1000.0;
        bucket.tokens = Math.min(MAX_TOKENS, bucket.tokens + elapsedSeconds * REFILL_PER_SECOND);
        bucket.lastRefill = now;
    }

    private static class Bucket {
        double tokens;
        Instant lastRefill;

        Bucket(double tokens, Instant lastRefill) {
            this.tokens = tokens;
            this.lastRefill = lastRefill;
        }
    }
}
```

**python**

```python
import threading
import time

MAX_TOKENS = 20
REFILL_PER_SECOND = 0.5  # one new paste every 2 seconds, sustained


class _Bucket:
    def __init__(self, tokens, last_refill):
        self.tokens = tokens
        self.last_refill = last_refill
        self.lock = threading.Lock()


class PasteRateLimiter:
    def __init__(self):
        self.buckets = {}
        self.buckets_lock = threading.Lock()

    def try_acquire(self, key: str) -> bool:
        # Called once per create request, keyed by user id or IP for
        # anonymous callers.
        with self.buckets_lock:
            bucket = self.buckets.setdefault(key, _Bucket(MAX_TOKENS, time.monotonic()))

        with bucket.lock:
            self._refill(bucket)
            if bucket.tokens >= 1.0:
                bucket.tokens -= 1.0
                return True
            return False

    def _refill(self, bucket):
        now = time.monotonic()
        elapsed = now - bucket.last_refill
        bucket.tokens = min(MAX_TOKENS, bucket.tokens + elapsed * REFILL_PER_SECOND)
        bucket.last_refill = now
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

constexpr double MAX_TOKENS = 20.0;
constexpr double REFILL_PER_SECOND = 0.5; // one new paste every 2 seconds, sustained

struct Bucket {
    double tokens;
    chrono::steady_clock::time_point lastRefill;
    mutex bucketMutex;
};

class PasteRateLimiter {
    unordered_map<string, unique_ptr<Bucket>> buckets;
    mutex bucketsMutex;

public:
    // Called once per create request, keyed by user id or IP for
    // anonymous callers. Returns false when the caller should get a 429.
    bool tryAcquire(const string& key) {
        Bucket* bucket;
        {
            lock_guard<mutex> lock(bucketsMutex);
            auto it = buckets.find(key);
            if (it == buckets.end()) {
                auto newBucket = make_unique<Bucket>();
                newBucket->tokens = MAX_TOKENS;
                newBucket->lastRefill = chrono::steady_clock::now();
                bucket = newBucket.get();
                buckets.emplace(key, move(newBucket));
            } else {
                bucket = it->second.get();
            }
        }

        lock_guard<mutex> lock(bucket->bucketMutex);
        refill(*bucket);
        if (bucket->tokens >= 1.0) {
            bucket->tokens -= 1.0;
            return true;
        }
        return false;
    }

private:
    void refill(Bucket& bucket) {
        auto now = chrono::steady_clock::now();
        double elapsedSeconds = chrono::duration<double>(now - bucket.lastRefill).count();
        bucket.tokens = min(MAX_TOKENS, bucket.tokens + elapsedSeconds * REFILL_PER_SECOND);
        bucket.lastRefill = now;
    }
};
```

> **Sizing the refill rate**
> 
> A refill rate of 0.5 tokens a second with a 20 token bucket allows a legitimate burst, someone pasting several files in quick succession, while still capping sustained abuse at one paste every two seconds per key, far below what any real automated attack would find useful.
