# Design Netflix

*High Level Design Interview Practice › Media Streaming & Delivery*

Difficulty: **Hard** · Asked: **High** · Companies: Netflix, Amazon, Disney · Full Access

Source: https://algorithmxlr8.io/hld-problems/design-netflix

## 1. Problem Statement

Design Netflix: a global, subscription based video streaming platform where a catalog of movies and TV shows can be uploaded once by content operations, encoded into many different quality levels, and then streamed smoothly to hundreds of millions of viewers on phones, laptops, game consoles, and televisions, on every kind of network connection from gigabit fiber to a single flaky bar of cellular signal on a subway train.

It helps to say up front what this problem is really testing. It is not really a database design question, and it is not really a video codec question either. It is a question about **asymmetric systems**: a small, comparatively simple amount of work happens once per title when it is uploaded and encoded, and then an almost unimaginably large amount of work happens over and over again every time someone presses play. Almost every interesting decision in this design falls out of taking that asymmetry seriously.

At a very high level, the system has two halves that barely resemble each other. One half is a **content pipeline**: a studio or licensing partner uploads a single high quality master file, and that file is asynchronously chewed through a transcoding pipeline that produces a whole ladder of renditions, from a tiny 240p stream for a weak connection up through 4K for a fast one, each in more than one codec. The other half is a **playback system**: hundreds of millions of client devices asking, from every corner of the planet, for tiny few-second chunks of that already-encoded video, chosen moment to moment to match whatever their network happens to be doing right now. Everything from here on is about designing both halves well, and, just as importantly, keeping them from getting in each other's way.

---

## 2. Functional Requirements

As with any system design interview, it pays to separate the requirements that define the product from the requirements that would be nice to have but are not the reason anyone is hiring for this role. For Netflix, the must-haves cluster tightly around two verbs: uploading content, and playing it back.

### 2.1 The must-haves

1. **Upload and encode content:** content operations can upload a raw master video file for a title, and the system automatically produces a full ladder of streamable renditions from it without any further manual work.
2. **Browse a catalog:** a signed in user can browse titles, see details, artwork, and availability, and search for something specific.
3. **Play a title:** a user can start playback of any title available to their account and region, on any supported device.
4. **Adapt quality automatically:** during playback, the client continuously picks the best video quality it can sustain given its current network conditions, without the user ever choosing a resolution manually.
5. **Resume across devices:** a user who pauses a show on their phone can open it later on their television and resume from roughly the same spot.

### 2.2 The features that make it a real product

1. **Personalized recommendations:** the home screen surfaces titles ranked specifically for each viewing profile, not a single global ranking shown to everyone.
2. **Multiple profiles per account:** one subscription supports several distinct viewing profiles, each with its own history, recommendations, and parental controls.
3. **Multi-device support:** the same account streams to phones, browsers, smart TVs, game consoles, and set-top boxes, often several at once.
4. **Offline downloads:** a mobile user can download an already-encoded rendition ahead of time and watch it with no network connection at all.
5. **Regional catalogs and licensing windows:** which titles are visible, and for how long, varies by country because of licensing agreements.

Notice how differently these two lists behave under load. The first list, upload and playback, is what every single one of hundreds of millions of daily sessions touches. The second list matters enormously to the product, but touches a much smaller slice of total system traffic. That distinction quietly shapes almost every capacity number in Section 6.

---

## 3. Non-Functional Requirements

Functional requirements describe what the system does. Non-functional requirements describe how well it needs to do it, and for a global streaming service, "how well" is really the entire interview. Getting the functional list right takes ten minutes. Getting the following right is the rest of the hour.

### 3.1 Scalability

The system needs to comfortably support on the order of hundreds of millions of subscribers, tens of millions of concurrent streams during peak hours, and a catalog that keeps growing every week. Crucially, the playback path and the encoding path need to scale independently of each other, since they grow for completely different reasons and at completely different rates.

### 3.2 Availability

A user who taps play and gets an error, or a spinner that never resolves, is a user who is one tap away from opening a competitor's app instead. Playback availability needs to be extremely high, effectively always on, even while individual data centers, edge caches, or backend services are having a bad day somewhere in the world.

### 3.3 Reliability

Once a title has been successfully encoded, it needs to stay playable indefinitely, or until it is deliberately removed for a licensing reason. A watch position, once saved, should not quietly vanish and force a viewer to hunt for where they left off. Reliability here is less about any single request succeeding and more about state not getting silently lost over time.

### 3.4 Performance

Two numbers matter more than almost anything else: how long it takes from tapping play to the first frame appearing, and how often playback has to pause to rebuffer. Both should be small enough that most viewers never consciously notice them at all.

### 3.5 Fault Tolerance and Consistency

When something in the system is unhealthy, an edge cache node down, a region degraded, a recommendation service slow, the system should degrade gracefully rather than fail outright. A slightly stale row of recommendations, or a watch position that is a few seconds behind reality, is a completely acceptable price to pay for keeping the video itself flowing without interruption.

### 3.6 Security

Video content is expensive, licensed intellectual property, and studios require real assurances that it cannot simply be downloaded and redistributed. Every stream needs to be delivered only to authenticated, authorized sessions, encrypted in transit, and protected by content protection technology that a casual attacker cannot trivially bypass.

### 3.7 Putting numbers on it

Vague words like fast and reliable do not mean much in an interview unless they are backed by numbers. Here is what the rest of this document is actually building toward.

| Requirement | Target |
|---|---|
| Playback start latency (p99) | Under 2 seconds from tap to first frame |
| Rebuffer rate | Under 0.5 percent of total playback time |
| Playback availability | 99.99 percent, about 52 minutes of downtime a year |
| Peak concurrent streams | Roughly 20 million globally |
| Watch position write throughput | Hundreds of thousands of writes per second, sustained |
| New title time to availability | Master upload to fully encoded and cached, under a few hours |

---

## 4. Clarifying Questions

Before sketching a single box on a whiteboard, it is worth stopping to ask the interviewer a few pointed questions. This is not stalling, it is exactly the instinct a real engineer needs before committing a team to months of building the wrong thing.

1. "Are we designing the whole platform, or is the focus specifically on the streaming and delivery path?" The answer decides whether billing, content licensing negotiation, and studio tooling are in scope at all.
2. "Roughly how many subscribers and how many peak concurrent streams should this handle?" This single number decides whether a modest CDN footprint is fine or whether the design needs to look like a real content delivery network.
3. "Should the design assume Netflix builds and operates its own CDN, or leans entirely on a third party CDN?" This changes almost everything about Sections 7 and 14.
4. "Do we need to support live streaming, such as live sports, or is this purely on demand video?" Live changes the encoding pipeline from asynchronous batch work into something closer to real time.
5. "How important is offline download support?" It is a real feature, but treating it as a first class requirement versus a footnote changes how much design time it deserves.

### 4.1 Why bother asking at all

It is tempting to skip straight to drawing boxes, especially for a product everyone in the room has personally used a hundred times. Resist that urge. An interviewer watching a candidate ask sharp, scoping questions before designing is watching exactly the behavior they want to see from a senior engineer on day one of a real project, and the answers genuinely do change which parts of this document deserve the most attention.

---

## 5. Assumptions & Constraints

An interviewer will rarely hand over every number needed to design this system, and that is deliberate, they want to see reasonable assumptions made out loud and defended, not silently guessed at. Here is the baseline this document works from for the rest of the sections.

1. **Scale:** roughly 260 million paying subscribers worldwide, with about 100 million daily active viewers.
2. **Watch time:** an active viewer streams for roughly 2 hours on an average day.
3. **Catalog size:** roughly 50,000 individually playable video assets, counting both movies and individual TV episodes, averaging about 45 minutes of runtime each.
4. **Rendition ladder:** every asset is encoded at 6 resolutions, 240p, 360p, 480p, 720p, 1080p, and 4K, in 2 codec families, one for broad device compatibility and one modern, more efficient codec, for 12 renditions total per asset.
5. **Read to write ratio on the data plane:** a single upload turns into millions of playback views over a title's lifetime, an extremely read heavy system on the video bytes themselves.
6. **Write frequency on watch position:** the opposite pattern, a tiny record updated extremely often for every single active viewer.
7. **Global footprint:** traffic is spread across every populated continent and time zone, which smooths some peaks but concentrates others around regional prime time viewing hours.

None of these numbers are exact, and they do not need to be. They were picked to be plausible for a service operating at real global streaming scale, precise enough to drive believable arithmetic in Section 6 without pretending to be an actual internal Netflix figure.

### 5.1 Business and licensing constraints

Content availability is not uniform. A title licensed for streaming in one country may be completely unavailable in another, and licensing windows expire, meaning a title that was playable yesterday may need to disappear from a region today. The catalog and playback authorization layers both need to treat "is this title available to this viewer, right now" as a first class question, not an afterthought bolted on later.

---

## 6. Capacity Estimation

This is the part of a system design interview that separates candidates who have actually thought about scale from candidates who have only read about it. The goal is not perfect precision, it is showing that every later architectural decision is grounded in a real number, not a guess.

### 6.1 Concurrency and bandwidth

Start with the daily active number from Section 5: 100 million viewers, each streaming for about 2 hours a day on average. That works out to 100,000,000 * 2, or 200 million user-hours of playback spread across a single day. If that were perfectly even across all 24 hours, average concurrency would be a modest 200,000,000 / 24, a little over 8 million simultaneous streams. Viewing is not even, though, it concentrates heavily around evening hours in every region, so a realistic peak factor of roughly 2.5x on top of that average lands peak concurrency at approximately **20 million simultaneous streams** worldwide.

![Peak concurrent streams multiplied by average bitrate per stream produces roughly 100 terabits per second of peak playback bandwidth](../images/design-netflix/1785208118783-689677825.png)

Now multiply that by bandwidth per stream. Netflix serves a mix of resolutions, mostly clustered around standard and high definition rather than 4K, so a reasonable blended average is about 5 Mbps per stream. Multiply it out: 20,000,000 streams * 5 Mbps comes out to **100 terabits per second** of playback bandwidth at peak, globally. That number alone is the entire justification for everything in Section 14: no single data center, or even a modest number of data centers, can push 100 Tbps directly to consumer devices. The only way this works is if the overwhelming majority of that bandwidth is served from caches sitting physically inside or next to the ISPs that carry the last mile, not from Netflix's own infrastructure at all.

### 6.2 Storage: what it costs to keep one title in every quality

![A single master file fans out into a full ladder of renditions, from a small 240p file up to a large 4K file](../images/design-netflix/1785208113585-261916322.png)

Take the rendition ladder from Section 5: 6 resolutions across 2 codec families, 12 renditions per asset. Summing typical bitrates across the resolution ladder, roughly 300 kbps at 240p up through roughly 16 Mbps at 4K, the full ladder for one codec family adds up to about 25 Mbps of combined bitrate across all six resolutions. The second, more efficient codec family achieves similar visual quality at roughly half the bitrate, adding about 12.5 Mbps more. Combined across all 12 renditions, that is roughly 37.5 Mbps of aggregate encoded bitrate per minute of source content, which works out to about 37,500 kbps / 8, or a little under 5 megabytes, of combined storage per second of runtime across every rendition put together.

For a 45 minute average asset, that is roughly 5 MB/sec * 45 * 60 sec, or about **13.5 GB** stored across all twelve renditions of a single asset. Multiply by the 50,000 assets in the catalog from Section 5: 50,000 * 13.5 GB lands at roughly **675 terabytes**, comfortably under a petabyte, for the complete encoded catalog sitting in origin storage. That number will feel small compared to public figures for Netflix's real infrastructure, and that is expected, real systems also store multiple audio tracks, subtitle files in dozens of languages, and regional dub variants, all of which multiply this baseline further. The arithmetic here is meant to show the shape of the problem, not to be an exact internal number.

### 6.3 Watch position: small records, enormous frequency

![One hundred million daily viewers, each sending a watch position heartbeat roughly every ten seconds during playback, adds up to hundreds of thousands of writes every second](../images/design-netflix/1785208123242-19106265.png)

This is the part of the system that looks tiny and turns out to be enormous. If a client sends a watch position update roughly every 10 seconds during active playback, and the 100 million daily active viewers collectively generate the 200 million user-hours of playback computed above, that is 200,000,000 * 3600 seconds of playback per day, or 720 billion device-seconds. Divide by a 10 second heartbeat interval and that is **72 billion watch position writes per day**. Spread evenly across 86,400 seconds in a day, that averages out to roughly 72,000,000,000 / 86,400, or about **833,000 writes per second**, sustained, around the clock, with peak hours pushing that comfortably past a million writes a second. Every one of those writes is tiny, a user id, a title id, a position, and a timestamp, but the sheer frequency means this unglamorous little service needs the write throughput characteristics of a serious distributed key-value store, not an afterthought bolted onto the catalog database.

### 6.4 A quick gut check: what if the estimate is wrong by a wide margin

Any estimate handed to an interviewer should survive being wrong by a large factor, because real projections usually are. If peak concurrency were actually 40 million instead of 20 million, bandwidth needs double to roughly 200 Tbps, which strengthens rather than weakens the case for CDN edge caching. If the catalog were 200,000 assets instead of 50,000, storage grows to a few petabytes, still a manageable number for object storage designed for exactly this purpose. The watch position write rate is the number most worth stress testing, because a distributed key-value store handling a few million writes a second at global scale is achievable but is not a decision to make lightly, and it drives real sizing conversations in Section 18.

---

## 7. High-Level Architecture

![The full system split into a control plane of metadata services on top and a data plane of video bytes flowing through transcoding, origin storage, and CDN edges on the bottom](../images/design-netflix/1785208060346-360797269.png)

This is the picture that everything else in this document zooms into. The single most important idea in the entire design sits right here: this system is really **two systems wearing one name**. One is a **control plane**, a comparatively small, low bandwidth collection of services that answer questions like who is this user, what can they watch, and what should we recommend. The other is a **data plane**, an enormous, high bandwidth pipeline that turns uploaded video into cached bytes and pushes those bytes to devices. The control plane makes decisions. The data plane moves the actual video. They scale for completely different reasons, they fail in completely different ways, and treating them as one undifferentiated blob of "the backend" is the single most common mistake a candidate can make on this problem.

### 7.1 The control plane

Everything a viewer does before pressing play, and everything that happens after pressing play besides the video itself, lives here: authentication, browsing the catalog, generating recommendations, tracking watch position, and authorizing a specific playback session. This half of the system is relatively modest in raw bandwidth terms, its job is answering questions quickly and correctly, not moving gigabytes. It looks, and largely behaves, like a fairly conventional set of horizontally scaled microservices sitting in front of a handful of databases, the kind of architecture that would not look out of place in Section 7 of almost any other system design document.

### 7.2 The data plane, and the transcoding pipeline that feeds it

![A raw master file is validated, chunked, and fanned out to a worker fleet that produces every rendition in the ladder, then quality checked and packaged into segments and a manifest before landing in origin storage](../images/design-netflix/1785208068401-807199876.png)

This half of the system could not look more different. Content operations uploads a single raw master file for a title, and that file gets validated, split into chunks that can be encoded in parallel, and fanned out across a large fleet of transcoding workers. Each worker handles one rendition of one chunk at a time, so a single title's encode job might run as hundreds of small parallel tasks rather than one long sequential one. This is genuinely heavy batch processing, an hour of raw 4K master footage can take a meaningful amount of compute time to fully transcode into all twelve renditions, which is exactly why it happens asynchronously, well ahead of when any viewer actually presses play, rather than on demand.

Once every rendition passes an automated quality check, a packaging step chops each rendition into short segments, a few seconds each, and writes out a manifest file listing every available quality for every segment. Both the segments and the manifest land in origin storage, and for titles expected to be popular, get proactively pushed out toward CDN edges before a single viewer has asked for them.

### 7.3 The CDN, from origin to the edge inside the ISP

![Video requests travel from the client to an ISP edge cache first, falling back to a regional cache and finally the origin only on a cache miss](../images/design-netflix/1785208082270-644570600.png)

Here is the piece of the architecture that most candidates underweight, and it is the piece that actually makes the 100 Tbps number from Section 6 survivable at all. Netflix's real world approach, known publicly as **Open Connect**, places purpose built caching appliances physically inside internet service provider networks, as close to the end viewer as the network topology allows. When a device requests a video segment, that request usually never leaves the ISP's own network at all, it hits a cache sitting a few network hops away and gets served in milliseconds. Only when that edge cache does not have the segment does the request travel further, first to a larger regional cache tier, and only as a last resort all the way back to Netflix's own origin storage. The overwhelming majority of playback traffic, by design, never touches a Netflix data center.

### 7.4 Where the two halves meet

The narrow bridge between these two very different worlds is the **playback authorization service**. When a client wants to play a title, it talks to the control plane, which checks entitlement, picks the nearest healthy CDN edge, and hands back a signed manifest URL along with whatever content protection token is required. From that moment forward, the client talks almost exclusively to the CDN, not back to the control plane, for the rest of that viewing session, aside from the lightweight watch position heartbeat running quietly in the background. That handoff, one small control plane decision unlocking a long, high bandwidth data plane session, is the architectural hinge the whole system turns on.

---

## 8. Core Components

With the overall shape in place, it is worth walking through each major component individually: what it actually does, why it needs to exist as its own thing rather than being folded into something else, and what scaling it specifically has to worry about.

### 8.1 Upload and Ingest Service

This is the front door for new content. Its only real job is accepting a large raw master file reliably, an upload that can be tens or hundreds of gigabytes and take a long time over the network, verifying its integrity, and handing it off to the transcoding pipeline. It exists as a separate component because ingest traffic is bursty, tied to content release schedules, and completely unrelated in shape to viewer facing traffic, mixing the two would make capacity planning for either one harder.

### 8.2 Transcoding Pipeline

Covered in depth in Section 7.2 and again in Section 15, this component turns one master file into a full ladder of streamable renditions. It scales primarily by adding more parallel encode workers, and its defining characteristic is that it is entirely asynchronous, nothing about the viewer facing experience ever waits on it directly.

### 8.3 Catalog and Metadata Service

![Content operations enters title metadata into the catalog service, which persists it to a datastore and keeps a search index synchronized](../images/design-netflix/1785208092447-295506489.png)

This service owns the descriptive information about every title: names, descriptions, artwork, cast, genre tags, and critically, which regions and licensing windows a title is currently available in. It is read heavy and relatively small in absolute data size, tens of thousands of titles is not a large dataset by modern standards, which means it scales comfortably through caching and wide replication rather than needing anything exotic.

### 8.4 CDN

Already covered at length in Section 7.3, the CDN is not a supporting component here, it is arguably the core of the entire data plane. It exists specifically to keep the overwhelming majority of the 100 Tbps of playback bandwidth computed in Section 6 off of Netflix's own infrastructure entirely.

### 8.5 Playback Authorization and Streaming Service

This is the control plane component that sits directly on the critical path of every single play. Given a user, a title, and a device, it checks entitlement, region availability, and any active session limits, then picks a nearby healthy CDN edge and issues a signed, time limited manifest URL. It has to be fast, since it gates every playback start, and it has to be highly available, since Section 23 will point out that it is one of the more consequential single points of failure in the whole design if not built with real redundancy.

### 8.6 Recommendation Service

![Viewing history feeds a nightly batch ranking job, which writes precomputed rankings that the recommendation service simply reads at request time](../images/design-netflix/1785208100105-332041412.png)

This service answers one question extremely quickly: for this specific profile, in what order should home screen rows be shown. The important design decision is that the actual ranking computation happens as a periodic batch job, refreshed on the order of once a day or so, not live on every request. By the time a viewer opens the app, their personalized ranking already exists as a precomputed row in a datastore, and the live request path just reads it back, which keeps request latency low and keeps the genuinely expensive machine learning computation decoupled from real time traffic entirely.

### 8.7 Watch Position Service

![Frequent small writes land in a fast key value store keyed by user and title, with much less frequent reads happening only when playback resumes](../images/design-netflix/1785208107211-30891126.png)

Small, humble, and, per Section 6.3, absolutely enormous in write volume. This service exists purely to answer one question, where did this profile last leave off on this title, and to keep that answer updated in near real time across every device the profile is watching from. It is deliberately kept as a separate, narrowly scoped service rather than folded into the catalog or user database, because its scaling profile, extremely write heavy, tiny record size, tolerant of brief staleness, is almost the exact opposite of every other component in the control plane.

---

## 9. API Design

The public surface splits cleanly along the same control plane and data plane line drawn in Section 7. Control plane endpoints are small, frequent, and JSON based. The actual video bytes are never fetched through this API at all, they come from CDN URLs handed back by the playback endpoint below.

### 9.1 Requesting playback of a title

**json**

```json
POST /v1/playback/start
{
  "profileId": "prf_88213",
  "titleId": "ttl_20451",
  "deviceType": "mobile",
  "idempotencyKey": "b7e2-4a91-9c3d-play-start"
}

Response 200 OK
{
  "sessionId": "ses_a91f",
  "manifestUrl": "https://oca-edge-14.isp-cache.example/ttl_20451/manifest.m3u8?sig=...",
  "drm": { "type": "widevine", "licenseUrl": "https://drm.example/license?sig=..." },
  "resumePositionSeconds": 754
}
```

> **Why an idempotency key**
> 
> A mobile client on a flaky connection might send a play start request, lose the response before it arrives, and retry. Without an idempotency key, that retry could spin up two tracked playback sessions for the same intent. With one, the server recognizes the retry and simply returns the original session and manifest again.

### 9.2 Sending a watch position heartbeat

**json**

```json
POST /v1/watch-position/heartbeat
{
  "profileId": "prf_88213",
  "titleId": "ttl_20451",
  "positionSeconds": 761,
  "clientTimestamp": "2026-07-24T09:15:32Z"
}

Response 204 No Content
```

This endpoint is deliberately as thin as possible given how often it gets called, per the 833,000 writes per second average computed in Section 6.3. There is nothing to return besides an acknowledgement, and the write itself is a simple upsert keyed by profile and title, not an operation that needs to read anything back first.

### 9.3 Browsing recommended titles

**json**

```json
GET /v1/home/rows?profileId=prf_88213

Response 200 OK
{
  "rows": [
    { "title": "Continue Watching", "titles": ["ttl_20451", "ttl_88213"] },
    { "title": "Because you watched Stranger Things", "titles": ["ttl_50213", "ttl_50944"] },
    { "title": "Trending Now", "titles": ["ttl_77120", "ttl_10032"] }
  ]
}
```

Notice this endpoint reads a precomputed structure and returns it almost as is, per the batch ranking design from Section 8.6. There is no live scoring happening inside this request.

### 9.4 What a client sees when things go wrong

An API is only as good as its error responses. A client asking to play a title that is unavailable in its region, or hammering the heartbeat endpoint after losing its session, should get a response that says exactly what happened, not a generic failure.

**json**

```json
Response 403 Forbidden
{
  "error": "TITLE_NOT_AVAILABLE_IN_REGION",
  "message": "This title is not currently licensed for your region.",
  "retryable": false
}
```

---

## 10. Database Design

![Entity relationship diagram showing users owning profiles, profiles updating watch positions, titles grouping seasons and episodes, and titles being encoded into renditions and produced by transcoding jobs](../images/design-netflix/1785396013272-34544669.png)

The entities here fall into the same two families the rest of this document keeps returning to. User, Profile, Title, Season, Episode, and Recommendation rows are control plane metadata, comparatively small, relationally shaped, and a natural fit for a traditional schema. Rendition and TranscodingJob rows describe the data plane, they point at where video bytes live rather than containing those bytes directly. WatchPosition sits slightly apart from both, tiny and relational looking on paper, but behaving in production like a high frequency key value workload rather than a typical row in a relational table.

### 10.1 Key tables and indexing

1. **Title:** indexed by titleId for direct lookups, and by a composite of genre and region for catalog browsing queries.
2. **Rendition:** indexed by titleId, since the near universal access pattern is fetching every rendition for one title at once when building a manifest.
3. **WatchPosition:** indexed by a composite key of profileId and titleId, since every read and write names both explicitly, there is no browsing or range query against this table at all.
4. **TranscodingJob:** indexed by titleId and by status, so the pipeline can quickly find every in-flight job for a title or every job stuck in a failed state.

### 10.2 Regional and licensing availability

A title's availability is modeled as a small set of rows rather than a single flag, one row per region with a start and end date for the licensing window. This lets the catalog answer "is this title available to this viewer right now" with a simple indexed lookup, and lets a licensing window expire automatically without any code needing to run at the exact moment it does.

---

## 11. Data Modeling Decisions

Given how differently the control plane and data plane behave, it should not be surprising that they call for genuinely different storage technology, not just different schemas on the same kind of database.

### 11.1 SQL for the control plane core

User accounts, billing state, and catalog metadata benefit from real relational structure and, in the case of billing, real transactional guarantees. A relational database, comfortably replicated for read scaling as described in Section 18, is a fine fit here, the data volume is modest and the access patterns are relationally shaped, joins between titles, seasons, and episodes are natural and common.

### 11.2 A wide-column or key-value store for watch position

Watch position is the opposite case. It is accessed by a single composite key, never joined against anything else, and needs to absorb the enormous write volume computed in Section 6.3 without breaking a sweat. A distributed key-value or wide-column store, the kind purpose built for extremely high write throughput with simple key based access, is a far better fit than trying to force this workload through the same relational database handling billing.

### 11.3 Object storage for the video bytes themselves

Renditions and segments are not really database rows at all, they are large immutable binary objects, and the Rendition table in Section 10 only stores a pointer to where each one lives in object storage, not the bytes themselves. This is a deliberate, important distinction: a database is for describing and finding video, never for holding it.

### 11.4 Partitioning and sharding strategy

![Watch position records are distributed across shards by hashing the user or profile identifier](../images/design-netflix/1785208126598-323637951.png)

The watch position store is sharded by a hash of profileId, which spreads both the enormous write volume and the storage evenly across many shards, and conveniently means every read or write for a given profile always lands on exactly one shard, no cross-shard coordination required. The catalog, by contrast, is small enough in absolute terms that it does not need sharding at all, full replication across regions, covered in Section 18, is a simpler and entirely sufficient strategy.

---

## 12. High-Level Data Flow

Because the write side and read side of this system are so different in character, it genuinely helps to trace them as two entirely separate flows rather than one combined diagram.

### 12.1 The write flow: upload and encode

![Content operations uploads a master file, the ingest service stores it and enqueues a transcoding job, a worker encodes a rendition and reports completion, and the dispatcher prewarms the CDN](../images/design-netflix/1785229319100-335634794.png)

Content operations uploads a raw master file. The ingest service stores it in origin storage and enqueues a transcoding job. A worker in the encode fleet picks up that job, produces one rendition, writes it back to origin storage, and reports completion back to the dispatcher. Once every rendition for a title has completed and passed its quality check, the dispatcher proactively pushes the most likely to be popular renditions out toward CDN edges, ahead of any actual viewer demand. This entire flow happens once per title, is completely asynchronous, and can safely take anywhere from minutes to a few hours depending on runtime and how loaded the worker fleet currently is.

### 12.2 The read flow: playback

![A client requests to play a title, the gateway asks the playback authorization service for a signed manifest URL, and the client then fetches the manifest and segments directly from the CDN edge](../images/design-netflix/1785229321078-405734800.png)

A client asks to play a title. The API gateway forwards that to the playback authorization service, which checks entitlement and hands back a signed manifest URL pointing at a nearby CDN edge. From that point forward the client talks almost exclusively to the CDN: it fetches the manifest, sees every available quality for every segment, and starts pulling segments, choosing quality for each one based on current network conditions, a process covered in depth in Section 13. This flow happens millions of times a day for every single popular title, and, unlike the write flow, needs to complete its very first step in well under a second.

Put side by side, the asymmetry is the whole story of this system: one flow is rare, slow, and complex, and exists purely to feed the other flow, which is frequent, fast, and, by design, mostly does not even involve Netflix's own servers once it reaches the CDN edge.

---

## 13. Detailed Workflows

### 13.1 Adaptive bitrate streaming, concretely

![A single manifest file lists every available quality for every segment, letting the player choose independently for each one](../images/design-netflix/1785208129953-323473456.png)

Here is the idea that makes adaptive bitrate streaming, ABR, work, and it is worth being precise about why it beats the obvious alternative of just picking one fixed quality upfront. The video is chopped into short segments, a few seconds each, and for every single segment, every rendition produced back in Section 7.2 is available. The manifest lists all of them. Critically, the player is completely free to pick a different quality for segment six than it picked for segment five. Picking one fixed quality at the start of playback means guessing, once, about network conditions that might hold steady for two hours or might completely fall apart ninety seconds later on a subway train. Choosing per segment, continuously, based on real measured throughput and how much video is already sitting in the buffer, means the player never has to guess further ahead than a few seconds at a time.

### 13.2 The happy path

The two flows traced in Section 12 already describe the happy path directly: a valid play request, a healthy CDN edge, segments arriving faster than they are consumed, and the player comfortably sitting at or near the highest quality the connection can sustain. This is what the overwhelming majority of playback sessions look like from start to finish.

### 13.3 When things go wrong

![A cache miss on a requested segment causes the player to fall back to a lower quality or a nearby edge rather than stalling](../images/design-netflix/1785208133056-439517312.png)

1. **A CDN edge is unhealthy or overloaded:** the client's periodic health signal detects it and reroutes subsequent segment requests to the next nearest healthy edge, per Section 20.
2. **A segment request is slow or fails outright:** the player treats this exactly like a throughput drop, it steps down to a lower, smaller quality for the next segment rather than stalling playback waiting for a large one.
3. **The watch position service is temporarily unreachable:** heartbeats are buffered locally on the client and retried, and playback itself is never blocked waiting on a successful position write.
4. **A transcoding job fails partway through:** per Section 15, it retries with backoff, and the dispatcher simply does not mark the title fully available until every required rendition has succeeded.

### 13.4 A concrete walkthrough: Alice on the subway

![Alice starts playback at high quality on strong wifi, then as her train enters a tunnel and throughput drops sharply, the player steps down to a smaller segment size to keep playback smooth, then steps back up once signal recovers](../images/design-netflix/1785229323167-15185975.png)

Numbers and diagrams are useful, but it helps to ground all of it in one specific story. Alice is on her morning commute, phone in hand, and taps play on an episode she started last night. The app calls the playback endpoint from Section 9.1, gets back a manifest URL, and the player starts pulling 1080p segments over a strong initial wifi signal near the station. Buffer health is comfortable, throughput is high, everything looks like the happy path from Section 13.2.

Then her train enters a tunnel. Throughput on her cellular connection collapses almost instantly. The player is not making a single one-time decision here, it is continuously measuring two things: how fast the last few segments actually arrived, and how much buffered video is left before playback catches up to the front of what has downloaded. Both numbers start looking bad at the same time. Rather than stubbornly requesting another large 1080p segment and risking a stall, the player requests the next segment at 480p instead, a fraction of the size, and it arrives comfortably in time. Playback never stalls. A person standing next to Alice would notice the picture soften for a moment, if they noticed anything at all, they would almost certainly never see a spinner.

A few minutes later the train surfaces and signal recovers. The player does not jump straight back to 1080p, it steps up gradually, 480p to 720p to 1080p, confirming sustained throughput at each step before committing to the next, the same conservative logic in reverse. This entire adaptation, downward during the tunnel and back upward afterward, happens automatically, segment by segment, without Alice ever seeing a settings menu or making a single choice herself. That is the whole point of adaptive bitrate streaming: the fixed-quality alternative would have forced an impossible choice at the very start of the trip, either too high a quality that stalls constantly in the tunnel, or too low a quality that wastes Alice's excellent wifi connection for the rest of the ride.

---

## 14. Caching Strategy

In most system design interviews, caching is a supporting character, a nice optimization layered on top of a database. Here it is the opposite. The CDN edge cache is not a supporting character, it is the main character of the entire data plane, and it deserves to be treated with the same weight as the database itself.

### 14.1 What gets cached, and where

Video segments and manifests are cached at every tier described in Section 7.3: a large regional tier, and, most importantly, ISP edge appliances sitting as close to the viewer as the network allows. These objects are close to ideal cache candidates: they are immutable once packaged, requested identically by millions of different viewers, and enormous in aggregate size relative to how often any single byte changes.

### 14.2 Cache hits and misses

![A segment request checks the edge cache first, serving instantly on a hit, and only falling through to a regional or origin fetch on a miss](../images/design-netflix/1785208135143-645126644.png)

For a title that has already been playing for a few minutes anywhere in a given ISP's footprint, the overwhelming majority of segment requests are served straight from that ISP's edge cache, no trip back toward Netflix's own infrastructure at all. A miss only happens for genuinely cold content, or for a brand new release in its very first moments of availability, and even then it falls through gracefully to the regional tier before ever reaching origin, exactly as traced in Section 7.3.

### 14.3 Eviction and prewarming

![A least recently used eviction policy handles steady state cache pressure, while new or trending titles are proactively prewarmed to skip a slow cold start](../images/design-netflix/1785208137272-121357297.png)

Steady state eviction follows a fairly standard least recently used policy, an edge cache has finite disk space and titles nobody in that ISP's footprint is currently watching eventually get evicted to make room. The more interesting piece is prewarming: for a title expected to be popular, per Section 15, the system deliberately pushes its most likely to be requested renditions out to edges ahead of release, so the very first viewer to press play still gets a cache hit rather than becoming the unlucky one who triggers a cold origin fetch.

### 14.4 Cache consistency

This is one of the rare places in the whole system where caching gets genuinely easy, precisely because video segments never change once packaged. There is no invalidation problem to solve for a normal segment, a cached copy from an hour ago is byte for byte identical to a fresh copy from origin, forever. The one real exception is a title being pulled entirely, for a licensing reason covered in Section 26, which requires an explicit purge signal rather than waiting for natural eviction, since continuing to serve a legally unavailable title from a stale cache is a real business problem, not just a staleness inconvenience.

---

## 15. Message Queues & Asynchronous Processing

The transcoding pipeline introduced in Section 7.2 is the single best example of asynchronous processing anywhere in this design, and it deserves a closer look at exactly how the queue, workers, and failure handling fit together.

### 15.1 Producer and consumer design for transcoding

![The ingest service produces one job per rendition into a durable queue, an autoscaled worker pool consumes them, and jobs that fail repeatedly land in a dead letter queue](../images/design-netflix/1785208139718-878627939.png)

When a new master is validated, the ingest service does not encode anything itself, it produces one job per rendition, twelve jobs per title given the ladder from Section 5, and drops them onto a durable queue. A large, independently autoscaled pool of worker instances consumes from that queue, each worker pulling one job, encoding one rendition, writing the result to origin storage, and acknowledging the job only once that write succeeds. This decoupling is exactly why a slow encode of one 4K rendition never blocks the other eleven renditions of the same title, or any other title's jobs, from making progress in parallel.

### 15.2 Retries and dead lettering

![A failed job retries with exponential backoff, and only after exhausting its retry budget lands in a dead letter queue for human review](../images/design-netflix/1785208142042-676326313.png)

Encode jobs fail sometimes, a worker crashes mid-job, a chunk turns out to be malformed, a transient storage error occurs. A failed job is retried automatically with exponential backoff, spacing out retries so a systemic issue does not get hammered by every failed job retrying at once. Only after a small, fixed number of retries does a job get routed to a dead letter queue, which is deliberately treated as a signal for a human to look at, not something silently swallowed, since a rendition that never gets produced means a title stuck less than fully available.

### 15.3 Other asynchronous workloads

The transcoding pipeline is the heaviest consumer of async infrastructure, but not the only one. The recommendation batch job from Section 8.6 runs on a nightly schedule rather than being triggered by any single request. Playback quality metrics from client devices, covered in Section 22, stream through an event pipeline for offline analysis rather than being processed synchronously. In every one of these cases the same underlying principle from Section 7 applies: anything that does not need to happen inside the window of a single user-facing request should not happen inside one.

---

## 16. Load Balancing Strategy

![Clients are routed through geo aware DNS or anycast to a regional load balancer, which distributes requests across many service instances](../images/design-netflix/1785208149544-611816623.png)

Control plane traffic is load balanced in a fairly conventional way: geo aware DNS or anycast routing sends a client to a nearby regional entry point, and a standard layer 7 load balancer spreads requests across many stateless service instances behind it. What is worth calling out is that this is genuinely a different kind of load balancing than what the CDN does. Choosing which edge cache serves a given viewer, described in Section 7.3, is really a routing and capacity decision baked into the CDN's own topology, not a traditional load balancer sitting in front of a pool of identical servers.

### 16.1 Session handling

Nearly every control plane service here is stateless from the load balancer's point of view. Authentication is handled through short lived tokens rather than sticky server-side sessions, so any request can land on any healthy instance. The one piece of session-like state that matters, a viewer's current playback session and manifest URL, lives with the client and the CDN, not pinned to any particular control plane instance, which keeps failover from one instance to another invisible to the user.

---

## 17. Scaling Strategy

![Metrics like CPU usage and queue depth drive an auto scaling policy that adds instances during a spike and removes them during quiet hours](../images/design-netflix/1785208152486-864384781.png)

### 17.1 Horizontal scaling

Every control plane service in this design is built to scale horizontally, more instances behind a load balancer, rather than vertically. This matters especially for the transcoding worker fleet and the playback authorization service, both of which see genuinely spiky demand, a big new release or a regional evening prime time, and need to expand quickly without any single instance needing to get larger.

### 17.2 Vertical scaling, and where it still matters

Vertical scaling plays a smaller but real role for stateful pieces that are harder to shard further, particularly the primary node of a relational database handling billing writes, where correctness and transactional guarantees matter more than raw horizontal spread. Even there, it is treated as a ceiling to plan around, not a long term strategy.

### 17.3 Auto-scaling triggers

The transcoding worker fleet scales on queue depth, more backlog in the encode job queue directly triggers more workers, which is a cleaner signal than CPU alone since a big batch of new releases can arrive all at once. Control plane API services scale on request rate and latency. Notably, the CDN itself does not autoscale in this same reactive sense at all, edge appliance capacity is a physical, longer horizon capacity planning exercise covered further in Section 25, not something that reacts to a metric within minutes.

---

## 18. Database Scaling

![A primary database replicates asynchronously to read replicas both within its own region and across regions](../images/design-netflix/1785208154743-599464902.png)

### 18.1 Replication

Catalog and user metadata are replicated to multiple read replicas, both within a region for raw read throughput and across regions for locality, since a viewer in Tokyo should not be reading catalog data all the way from a primary sitting in Virginia. Writes to this data are relatively rare, a catalog changes far less often than it gets read, so a single writable primary per region with wide read replication is a comfortable fit.

### 18.2 Sharding

The watch position store, per Section 11.4, is sharded by a hash of profileId across many nodes. This is the one datastore in the whole design where sharding is not optional, the write volume computed in Section 6.3 simply does not fit on a single writable node no matter how it is tuned.

### 18.3 Multi-region operation

Control plane services are deployed in every major geographic region Netflix serves, each with its own local replica set, so that a regional outage anywhere in the world degrades only that region rather than the whole platform. The data plane is, in a sense, already inherently multi-region by construction: the CDN edge topology from Section 7.3 places compute and storage physically close to viewers everywhere, which is multi-region thinking taken to its logical extreme.

---

## 19. Consistency & Availability

Different pieces of this system sit at genuinely different points on the CAP spectrum, and being explicit about which is which is a good way to show real understanding rather than reciting the theorem.

### 19.1 Where strong consistency actually matters

Billing and subscription state are the one place strong consistency is worth its cost, a viewer should never be charged twice or see their subscription flip inconsistently between two states. Everything else in this design leans toward availability over strict consistency, on purpose.

### 19.2 Watch position: a concrete eventual consistency example

![When two devices update the same watch position at nearly the same time, the store resolves the conflict by keeping whichever write has the newer timestamp](../images/design-netflix/1785208157370-149681972.png)

This is the cleanest real example in the whole design. Suppose Alice is watching on her phone and also has the same title open, paused, on her television from earlier. Both devices might send a heartbeat within moments of each other. There is no need, and no time, for these two writes to coordinate strictly, the system simply keeps whichever write carries the newer client timestamp and lets the other one be silently overwritten. Occasionally that means a device resumes a few seconds off from exactly where a viewer expects, an outcome nobody has ever complained about, and a dramatically better trade than making every heartbeat wait on a distributed lock.

![A phone sends a heartbeat that gets stored, a TV later reads that position to resume and then overwrites it with a newer one, and a stale delayed heartbeat from the phone is correctly ignored because its timestamp is older](../images/design-netflix/1785229325255-1966404.png)

Trace it through concretely: the phone's heartbeat at 12 minutes 30 seconds gets stored with timestamp T1. Later, the TV opens the same title, reads that stored position back, and resumes from it. As the TV keeps playing it sends its own heartbeat at 25 minutes 10 seconds with a newer timestamp T2, which simply overwrites the earlier value. If a delayed, stale heartbeat from the phone then arrives carrying an older timestamp than T2, the store compares timestamps and discards it rather than accidentally rewinding Alice's progress. Last write wins, by timestamp, not by arrival order, is the entire consistency model this service needs.

### 19.3 Catalog and recommendation staleness

Both are read heavy and both tolerate a bounded amount of staleness comfortably. A recommendation row that is a day old, per the batch refresh model in Section 8.6, is completely fine. A catalog entry that takes a few minutes to propagate a licensing change across every region's replica is a minor, acceptable delay, not a correctness incident.

---

## 20. Reliability & Fault Tolerance

### 20.1 Redundancy and failover

![A health check watches the primary instance and promotes a standby the moment the primary is detected as unhealthy](../images/design-netflix/1785208159810-428075531.png)

Every control plane service runs as multiple instances behind a load balancer, with health checks continuously watching for unhealthy nodes, per the load balancing design in Section 16. The playback authorization service in particular gets extra redundancy attention, since Section 23 identifies it as sitting on the critical path of every single play request, and losing it entirely would be far more visible to viewers than losing almost any other single service.

### 20.2 Video durability

Once a rendition is written to origin storage, it needs to survive essentially forever, losing an encoded rendition would mean redoing real compute work and, worse, a temporary gap in what a title can offer. Origin storage relies on the kind of object storage built specifically for extreme durability through redundancy across multiple physical devices and facilities. CDN edge caches, by deliberate contrast, need no such durability guarantee at all, they are disposable by design, a lost edge node loses nothing permanently, it just means the next request for that content is a cache miss that gets repopulated from a higher tier.

### 20.3 Disaster recovery

![A primary region continuously replicates to a standby region and also takes periodic backups, so a regional failure has a path to recovery](../images/design-netflix/1785208162282-551336858.png)

Control plane data replicates continuously to a secondary region, and periodic backups exist as a second line of defense beyond replication alone, guarding against the rarer case of a logical corruption or an operational mistake that a live replica would faithfully copy. The data plane is comparatively resilient to a single region outage almost by accident, since the CDN edge topology from Section 7.3 means viewers are already being served from infrastructure close to them, not from a single origin region, most existing playback sessions can continue largely undisturbed even if one origin region has a bad day.

---

## 21. Security Considerations

### 21.1 Authentication and authorization

![A client authenticates once against the auth service, receives a short lived access token, and the API gateway validates that token on every subsequent request](../images/design-netflix/1785208164615-929462439.png)

Standard, short lived token based authentication protects the control plane API, validated on every single request at the gateway rather than trusted implicitly. Authorization goes a step further than simple login state, the playback authorization service from Section 8.5 checks not just who a viewer is but whether this specific title is licensed for this specific viewer's region and account tier before ever issuing a manifest URL.

### 21.2 Encryption

All traffic, control plane API calls and CDN segment fetches alike, travels over encrypted connections. At rest, video renditions in origin storage and CDN caches are also stored encrypted, so that physical access to storage hardware alone does not expose watchable content.

### 21.3 Content protection and DRM

![The player requests a license from a DRM server, receives a short lived decryption key tied to that device and session, and can only decrypt segments inside a secure player](../images/design-netflix/1785208169106-977594090.png)

This deserves real depth, since studios license content specifically on the condition that it cannot simply be downloaded and redistributed freely. Video segments are encrypted, and playing them requires a separate digital rights management license, fetched from a dedicated license server and tied to the specific device and session that requested playback. The decryption itself happens inside a secure execution environment on the client, deliberately architected so the raw decrypted video frames are never exposed to normal application code, which is what actually makes casual, wholesale content extraction meaningfully harder than it would be with encryption alone.

### 21.4 Rate limiting and DDoS protection

![Incoming traffic passes through an edge rate limiter and DDoS scrubbing layer before ever reaching application servers](../images/design-netflix/1785208173917-591099799.png)

Both the control plane API and the CDN edges sit behind rate limiting and traffic scrubbing at the network edge, well before a request ever reaches an application server. This protects against everything from a single misbehaving client hammering the heartbeat endpoint to a genuine distributed denial of service attempt aimed at knocking playback offline during, say, a high profile new release.

---

## 22. Monitoring & Observability

### 22.1 The basics: logging, metrics, and tracing

![Logs and metrics from every service flow into a collector, feeding dashboards for humans and alerting rules that fire automatically](../images/design-netflix/1785208177875-578892943.png)

Every control plane service emits structured logs and metrics into a central collection pipeline, feeding dashboards and automated alerting rules. Distributed tracing stitches together the handful of services a single play request touches, the gateway, auth, and playback authorization, so a slow or failing request can be traced back to exactly which hop caused it rather than guessing across service boundaries.

![A single play request generates spans across the gateway, auth, and playback authorization services that get assembled into one trace](../images/design-netflix/1785208185409-194557508.png)

### 22.2 Client-side playback quality metrics

![The client player measures its own rebuffer rate, startup time, and bitrate switch frequency, and beacons those metrics back for analysis](../images/design-netflix/1785208182601-60169106.png)

This is genuinely one of the most interesting signals anywhere in this design, and it is easy to overlook if a candidate only thinks in terms of server-side metrics. Server health can look perfect, every service green, every dashboard calm, while viewers on a particular ISP or device type are quietly having a terrible experience because of something happening entirely outside Netflix's own infrastructure, a congested last mile link, for instance. Client-side **quality of experience** metrics close that gap: rebuffer rate, how often and how long playback pauses to wait for data, startup time, how long from tap to first frame, and bitrate switch frequency, how often the ABR logic from Section 13.1 is having to step quality up or down. These get beaconed back from the player itself and aggregated by region, ISP, and device type, which is often the very first place a real world CDN or network problem becomes visible at all.

### 22.3 Alerting

Alerts are tiered by user impact rather than by raw technical severity. A spike in rebuffer rate concentrated in one region triggers a page immediately, since it is directly hurting viewers right now, while an elevated error rate on an internal batch job like the recommendation refresh from Section 8.6 can reasonably wait for business hours, since nothing user-facing degrades in the meantime.

---

## 23. Bottlenecks & Single Points of Failure

![Three components carry outsized risk if they fail: the transcoding dispatcher, the playback authorization service, and the watch position store, each mitigated through redundancy, sharding, or graceful degradation](../images/design-netflix/1785208187763-900339704.png)

It is worth being honest about where this design is most exposed, rather than pretending everything scales infinitely and fails gracefully by default.

1. **Playback authorization service:** it sits directly on the critical path of every single play request across the entire platform. If it goes down entirely, no new playback session can start anywhere, even though already-playing sessions, already holding a valid manifest URL, keep working fine. Mitigated with heavy redundancy and aggressive caching of recent authorization decisions.
2. **Transcoding job dispatcher:** a logical single coordination point for assigning encode work across the worker fleet. If it fails, no new titles can begin transcoding, though this is a much lower urgency failure than an authorization outage, since it delays new content rather than breaking playback of anything already live.
3. **Watch position store:** not a risk of total failure so much as a risk of being overwhelmed, given the write volume from Section 6.3. Mitigated through sharding, per Section 18.2, and by making watch position writes best effort rather than something playback ever blocks on.
4. **A single CDN edge node:** genuinely low risk by design, covered fully in Section 26, since the whole point of the multi-tier cache topology in Section 7.3 is that losing any one edge simply reroutes traffic to the next nearest healthy one.

---

## 24. Trade-Offs

### 24.1 HLS versus DASH

![The same encoded renditions can be described by either an HLS manifest or a DASH manifest, two different packaging formats over identical underlying video](../images/design-netflix/1785208189745-76259347.png)

|  | HLS | DASH |
|---|---|---|
| Origin | Developed by Apple | Open, vendor neutral standard |
| Device support | Native and excellent on Apple devices | Broad support across Android and web, with a player library |
| Manifest format | A playlist file listing segment URLs | An XML manifest describing segments and qualities |
| Segment format | Historically MPEG-TS, now commonly fragmented MP4 | Fragmented MP4 |

In practice a real streaming service supports both, HLS for Apple's ecosystem where it is the native, best supported choice, and DASH more broadly elsewhere, generated from the exact same encoded renditions produced back in Section 7.2. The underlying video bytes never change, only the manifest and segment packaging format layered on top of them does, which is exactly why the packager in Section 15 treats manifest generation as a distinct, final step after encoding rather than something baked into the encode itself.

### 24.2 CDN push versus pull caching

![Popular content can be proactively pushed to edge caches ahead of demand, while less predictable content is simply pulled and cached lazily on first request](../images/design-netflix/1785208191368-545228898.png)

Push, proactively prewarming edges for content expected to be popular, trades extra upfront bandwidth and coordination for guaranteeing the very first viewer gets a cache hit, which matters enormously for a coordinated release, per Section 26. Pull, caching lazily the first time any edge actually sees a request for something, is simpler and wastes no bandwidth on content that might never actually be requested in a given ISP's footprint. This design leans on push specifically for anticipated high demand titles and pull for everything else, which is the same 80/20 instinct behind most caching systems, spend the extra effort where it clearly pays off and let the simpler default handle the long tail.

### 24.3 A relational database versus a wide-column store for watch position

Covered in depth back in Section 11.2, but worth stating plainly as a trade-off: a relational database would have made watch position easier to reason about alongside the rest of the control plane schema, at the cost of being fundamentally the wrong tool for the write volume computed in Section 6.3. Accepting a second storage technology, and the operational complexity of running it, was judged worth it specifically because this one workload is so far outside the shape everything else in the control plane needs.

---

## 25. Cost Optimization

![Storage, transcoding compute, and network egress combine into the total cost of delivering video, with network typically dominating at this kind of scale](../images/design-netflix/1785208193051-330501056.png)

It is worth being honest that this design is genuinely expensive to run, and pretending otherwise would undersell what actually makes CDN-first architecture the right call in the first place.

### 25.1 Storage cost

Storing every title in a full twelve-rendition ladder, per the roughly 675 terabyte estimate from Section 6.2, is not free, and it only grows as the catalog grows. Cost is managed by tiering: an old, rarely watched title does not need to keep every single rendition warm at full redundancy forever, some renditions for the coldest tail of the catalog can move to cheaper, slower storage classes, produced on demand if a rare request actually comes in, rather than being kept instantly available at the same cost as this week's biggest new release.

![Cold, rarely watched titles get a leaner storage tier while new releases and hits keep the full rendition ladder prewarmed at every edge](../images/design-netflix/1785208195691-254373862.png)

### 25.2 Compute cost

Transcoding is bursty and, within reason, delay tolerant, a rendition finishing an hour later than ideal is a minor inconvenience, not an outage. That tolerance is exactly what makes it a strong candidate for cheaper, interruptible compute capacity rather than paying full price for a fleet sized for permanent peak load, with the autoscaling design from Section 17.3 naturally shrinking that fleet back down the moment queue depth drops.

### 25.3 Network cost, the real dominant factor

At this scale, network egress, the literal cost of moving those 100 Tbps of peak bandwidth from Section 6.1 to viewers, dwarfs both storage and compute combined. This is really the honest, unglamorous economic reason the Open Connect model from Section 7.3 exists at all: placing caching infrastructure physically inside ISP networks is not purely a latency optimization, it fundamentally changes who bears the cost of that last mile bandwidth, and at Netflix's real world traffic volume that difference is enormous.

---

## 26. Edge Cases

### 26.1 A big new release launches at midnight, globally

![A new season dropping at midnight triggers a sudden concurrency spike, which is absorbed by edges that were pre scaled and prewarmed ahead of the release](../images/design-netflix/1785208197680-16730078.png)

A hugely anticipated new season dropping simultaneously worldwide is close to the worst case load pattern this system faces, a huge, coordinated spike in demand for one specific title, arriving all at once rather than smoothing out over hours. This is exactly the scenario the push caching strategy from Section 24.2 exists for: the content team knows the release time well in advance, so every rendition gets prewarmed across CDN edges before a single viewer can request it, and the transcoding worker fleet, control plane services, and edge capacity are all deliberately scaled up ahead of the known release moment rather than reacting to the spike after it has already started.

### 26.2 A CDN edge node fails mid-stream

![A failed ISP edge node is detected by a health check, and the client simply reroutes to the next nearest edge without playback stopping](../images/design-netflix/1785208199627-163488200.png)

A single edge appliance failing is treated as a routine, expected event rather than an incident, precisely because losing it destroys no durable data, per Section 20.2. The client's periodic health signaling notices the failure quickly and reroutes subsequent segment requests to the next nearest healthy edge. A viewer mid-episode might see a brief quality dip while the player readjusts, exactly like the tunnel scenario in Section 13.4, but playback itself does not need to stop.

### 26.3 A device goes offline mid-session

A mobile viewer losing connectivity entirely, going through an actual tunnel with no signal at all rather than just reduced throughput, simply pauses locally. Any heartbeats that could not be sent are buffered on the device and flushed once connectivity returns, consistent with the last-write-wins model from Section 19.2, since a slightly delayed watch position update causes no real harm.

### 26.4 A title is pulled mid-license-window

Occasionally a licensing agreement ends earlier than expected. Existing playback sessions already holding a valid signed manifest URL, per Section 8.5, are allowed to finish, since revoking an in-progress stream is a poor experience for very little benefit, but the catalog immediately stops offering that title for any new playback request, and the CDN cache purge mentioned in Section 14.4 clears it from edges so it cannot be started fresh elsewhere.

---

## 27. Production Considerations

### 27.1 Deployment and canary rollouts

![A new version first serves a small slice of traffic while error rate and latency are watched closely, then either rolls out fully or automatically rolls back](../images/design-netflix/1785208201323-360868507.png)

Control plane services deploy through a canary process: a new version first takes a small slice of real traffic, a few percent, while error rate and latency are watched closely against the existing version, and only rolls out further once it proves itself healthy. This matters especially for anything on the playback authorization critical path from Section 23, where a bad deploy could otherwise instantly affect every new play request platform wide rather than a contained few percent.

### 27.2 Backward compatibility

Client apps, especially on televisions and set-top boxes, stay installed and unmodified for years at a time, far longer than a typical mobile app update cycle. That means the manifest format, DRM handshake, and playback API from Section 9 all need to keep serving genuinely old client versions correctly for a long time, a change that breaks an old television app is not a minor bug, it can mean a customer's living room device simply stops working until they replace hardware.

### 27.3 CI/CD for the transcoding pipeline

Changes to the encoding pipeline itself, a codec upgrade or a new rendition added to the ladder, are rolled out gradually against a small sample of titles first, with automated quality checks, per Section 7.2, comparing output against the existing pipeline before it is trusted with the full catalog. A subtle bug in an encoder settings change is exactly the kind of thing that would otherwise silently degrade playback quality for millions of viewers before anyone noticed.

---

## 28. Future Improvements

![Today the platform covers major regions well, the near term focus is deeper local ISP partnerships, and further out lies richer offline sync and personalization](../images/design-netflix/1785208203555-860488375.png)

A few natural directions this design could grow in, beyond what has already been covered.

1. **Live streaming support:** live sports or events would require a genuinely different, lower latency variant of the transcoding pipeline from Section 15, encoding segments in near real time rather than well ahead of any viewer request.
2. **Deeper ISP edge partnerships:** continuing to push the CDN edge tier from Section 7.3 even closer to viewers in markets where it is currently thinner, further reducing reliance on the regional cache tier.
3. **Smarter, more personalized encoding:** generating a slightly different rendition ladder per title based on its actual content complexity, an animated show typically compresses far more efficiently than a fast-motion action film, rather than one fixed ladder for every title.
4. **Richer offline download sync:** extending the watch position model from Section 19.2 so downloaded, offline playback reconciles cleanly with the account's regular watch history the moment connectivity returns.

---

## 29. Follow-Up Questions

A strong candidate can expect an interviewer to keep pulling on threads after the main design is on the board. Some of the most common ones for this particular problem.

1. "How would this design change to support live sports streaming?" A good answer touches segment duration trade-offs, encoding latency, and why the batch-oriented transcoding pipeline from Section 15 does not translate directly.
2. "How would you reduce the storage and compute cost from Section 25 further?" Worth discussing smarter per-title encoding ladders and more aggressive tiering for the long tail of rarely watched content.
3. "What happens if a title unexpectedly goes viral overnight?" A good answer connects the auto-scaling triggers from Section 17.3 with the push prewarming strategy from Section 24.2, and is honest that a completely unanticipated spike is harder to fully prewarm for than a scheduled release.
4. "How do you prevent account credential sharing from inflating concurrent stream counts beyond what a plan allows?" Worth discussing device and session limits enforced at the playback authorization layer from Section 8.5.
5. "Why not just build the entire CDN as one enormous data center instead of Open Connect's distributed model?" A good answer returns to the bandwidth arithmetic from Section 6.1 and the network cost discussion in Section 25.3, no single, or even modest number of, data centers can economically absorb 100 Tbps of last-mile bandwidth.

---

## 30. Final Architecture Diagram

![The complete system: a client player at the top, the control plane of API gateway, catalog, recommendation, playback authorization, and watch position services in the middle, a CDN edge, regional cache, and origin storage tier on one side, and the asynchronous transcoding and recommendation batch jobs feeding it from below](../images/design-netflix/1785208205834-965718921.png)

Pulling everything together into one picture: a client player browses and requests to play through the control plane at the top of the diagram, catalog and recommendation services answering out of their own metadata stores. The playback authorization service is the hinge point, handing back a signed manifest URL that sends the client straight into the CDN tier, edge cache first, regional cache and origin storage only as fallbacks on a miss. Running quietly beneath all of it, and never on the critical path of a single play request, are the two big asynchronous systems that feed everything else: the transcoding pipeline turning uploaded masters into every rendition the CDN will ever serve, and the recommendation batch job periodically refreshing what each profile sees on their home screen. A steady trickle of watch position heartbeats flows from the client back into the control plane the entire time playback is happening, small, frequent, and, per Section 6.3, deceptively demanding all on its own.

### 30.1 Reading the whole system in one pass

If there is one sentence to leave an interviewer with, it might be this: almost every design decision in this document exists to keep an enormous, constantly flowing river of video bytes as far away from Netflix's own core infrastructure as physically possible, while a comparatively small, fast, highly available layer of control plane services makes all the decisions about what should flow, to whom, and at what quality, without ever getting anywhere close to the river itself.

---

## Complete Code Implementation

The sections above describe the architecture. The classes below illustrate five of its core mechanisms concretely: dispatching transcoding jobs across a worker fleet, building the adaptive bitrate manifest a player reads, an ABR quality selection algorithm reacting to throughput and buffer health, syncing watch position with a last-write-wins rule, and a CDN edge cache client that falls back to origin on a miss. Java is shown first, with Python and C++ ports alongside, matching the platform convention.

### TranscodingJobDispatcher

The full write path from Section 7.2 and Section 15: fan a title out into one job per rendition, hand jobs to a worker fleet, track per-title completion, and retry failed jobs with a bounded attempt count before giving up on them.

**java**

```java
import java.util.*;
import java.util.concurrent.*;

// Represents one rendition to be produced for a title, e.g. "1080p" in codec "av1".
class RenditionSpec {
    final String resolution;
    final String codec;
    RenditionSpec(String resolution, String codec) {
        this.resolution = resolution;
        this.codec = codec;
    }
    String key() { return resolution + ":" + codec; }
}

// One unit of encode work: a single rendition of a single title.
class TranscodeJob {
    final String jobId;
    final String titleId;
    final RenditionSpec rendition;
    int attempts = 0;
    TranscodeJob(String jobId, String titleId, RenditionSpec rendition) {
        this.jobId = jobId;
        this.titleId = titleId;
        this.rendition = rendition;
    }
}

// Dispatches one job per rendition in the ladder, tracks per-title completion,
// and retries failed jobs with a bounded attempt count before dead-lettering them.
class TranscodingJobDispatcher {
    private static final int MAX_ATTEMPTS = 3;
    private final BlockingQueue<TranscodeJob> jobQueue = new LinkedBlockingQueue<>();
    private final List<TranscodeJob> deadLetterQueue = new ArrayList<>();
    // Tracks how many renditions are still outstanding for each title.
    private final Map<String, Integer> outstandingByTitle = new ConcurrentHashMap<>();

    // Called once when a new master finishes validation. Fans out one job per
    // rendition in the ladder rather than one big job for the whole title, so
    // renditions encode in parallel instead of one after another.
    void submitTitle(String titleId, List<RenditionSpec> ladder) {
        outstandingByTitle.put(titleId, ladder.size());
        for (RenditionSpec r : ladder) {
            String jobId = titleId + ":" + r.key();
            jobQueue.offer(new TranscodeJob(jobId, titleId, r));
        }
    }

    // A worker calls this to pick up the next available unit of work.
    TranscodeJob pollNextJob() throws InterruptedException {
        return jobQueue.take();
    }

    // A worker reports success after writing the encoded rendition to origin storage.
    void reportSuccess(TranscodeJob job) {
        outstandingByTitle.computeIfPresent(job.titleId, (id, remaining) -> remaining - 1);
        if (outstandingByTitle.get(job.titleId) == 0) {
            onTitleFullyEncoded(job.titleId);
        }
    }

    // A worker reports failure. The job is retried up to MAX_ATTEMPTS times,
    // after which it is dead-lettered for a human to review.
    void reportFailure(TranscodeJob job) {
        job.attempts++;
        if (job.attempts < MAX_ATTEMPTS) {
            jobQueue.offer(job); // simple retry, a real system would add a backoff delay here
        } else {
            deadLetterQueue.add(job);
        }
    }

    // Hook for whatever should happen once every rendition for a title has landed,
    // such as triggering CDN prewarm.
    private void onTitleFullyEncoded(String titleId) {
        System.out.println("Title fully encoded and ready to prewarm: " + titleId);
    }

    List<TranscodeJob> getDeadLetterQueue() {
        return deadLetterQueue;
    }
}
```

**python**

```python
import queue
import threading


class RenditionSpec:
    """One rendition to produce for a title, e.g. 1080p in codec av1."""

    def __init__(self, resolution, codec):
        self.resolution = resolution
        self.codec = codec

    def key(self):
        return f"{self.resolution}:{self.codec}"


class TranscodeJob:
    """One unit of encode work: a single rendition of a single title."""

    def __init__(self, job_id, title_id, rendition):
        self.job_id = job_id
        self.title_id = title_id
        self.rendition = rendition
        self.attempts = 0


class TranscodingJobDispatcher:
    """Dispatches one job per rendition, tracks per-title completion, and
    retries failed jobs with a bounded attempt count before dead-lettering them."""

    MAX_ATTEMPTS = 3

    def __init__(self):
        self.job_queue = queue.Queue()
        self.dead_letter_queue = []
        self.outstanding_by_title = {}
        self.lock = threading.Lock()

    def submit_title(self, title_id, ladder):
        # Fan out one job per rendition so they encode in parallel, not sequentially.
        self.outstanding_by_title[title_id] = len(ladder)
        for rendition in ladder:
            job_id = f"{title_id}:{rendition.key()}"
            self.job_queue.put(TranscodeJob(job_id, title_id, rendition))

    def poll_next_job(self):
        return self.job_queue.get()

    def report_success(self, job):
        with self.lock:
            self.outstanding_by_title[job.title_id] -= 1
            if self.outstanding_by_title[job.title_id] == 0:
                self._on_title_fully_encoded(job.title_id)

    def report_failure(self, job):
        job.attempts += 1
        if job.attempts < self.MAX_ATTEMPTS:
            self.job_queue.put(job)  # simple retry, a real system adds a backoff delay
        else:
            self.dead_letter_queue.append(job)

    def _on_title_fully_encoded(self, title_id):
        # Hook for whatever should happen once every rendition has landed,
        # such as triggering CDN prewarm.
        print(f"Title fully encoded and ready to prewarm: {title_id}")
```

**cpp**

```cpp
#include <string>
#include <vector>
#include <queue>
#include <unordered_map>
#include <mutex>
#include <iostream>

// One rendition to produce for a title, e.g. 1080p in codec av1.
struct RenditionSpec {
    std::string resolution;
    std::string codec;
    std::string key() const { return resolution + ":" + codec; }
};

// One unit of encode work: a single rendition of a single title.
struct TranscodeJob {
    std::string jobId;
    std::string titleId;
    RenditionSpec rendition;
    int attempts = 0;
};

// Dispatches one job per rendition, tracks per-title completion, and retries
// failed jobs with a bounded attempt count before dead-lettering them.
class TranscodingJobDispatcher {
public:
    static const int MAX_ATTEMPTS = 3;

    void submitTitle(const std::string& titleId, const std::vector<RenditionSpec>& ladder) {
        std::lock_guard<std::mutex> lock(mutex_);
        outstandingByTitle_[titleId] = static_cast<int>(ladder.size());
        for (const auto& r : ladder) {
            TranscodeJob job{titleId + ":" + r.key(), titleId, r, 0};
            jobQueue_.push(job);
        }
    }

    // Non-blocking pop for this illustrative version; a real system would use a
    // condition variable to wait for new work instead of returning false.
    bool pollNextJob(TranscodeJob& out) {
        std::lock_guard<std::mutex> lock(mutex_);
        if (jobQueue_.empty()) return false;
        out = jobQueue_.front();
        jobQueue_.pop();
        return true;
    }

    void reportSuccess(const TranscodeJob& job) {
        std::lock_guard<std::mutex> lock(mutex_);
        if (--outstandingByTitle_[job.titleId] == 0) {
            onTitleFullyEncoded(job.titleId);
        }
    }

    void reportFailure(TranscodeJob job) {
        std::lock_guard<std::mutex> lock(mutex_);
        job.attempts++;
        if (job.attempts < MAX_ATTEMPTS) {
            jobQueue_.push(job); // simple retry, a real system adds a backoff delay
        } else {
            deadLetterQueue_.push_back(job);
        }
    }

    const std::vector<TranscodeJob>& getDeadLetterQueue() const { return deadLetterQueue_; }

private:
    std::queue<TranscodeJob> jobQueue_;
    std::vector<TranscodeJob> deadLetterQueue_;
    std::unordered_map<std::string, int> outstandingByTitle_;
    std::mutex mutex_;

    void onTitleFullyEncoded(const std::string& titleId) {
        std::cout << "Title fully encoded and ready to prewarm: " << titleId << std::endl;
    }
};
```

> **Why retries are bounded, not infinite**
> 
> A worker crash or a transient storage hiccup should not permanently block a title from becoming available, so a failed job is retried automatically. But an endlessly retried job that is failing for a real reason, a corrupt source chunk, for instance, would silently loop forever and never surface to anyone. Capping attempts and routing exhausted jobs to a dead letter queue turns a silent infinite loop into a visible signal a human can act on.

### AdaptiveBitrateManifestBuilder and AbrQualitySelector

Together these two classes are the concrete mechanism behind Section 13.1 and the Alice walkthrough in Section 13.4. The builder assembles the manifest, every quality available for every segment. The selector is the client-side logic that reads that manifest and picks a quality for the next segment based on measured throughput and buffer health.

**java**

```java
import java.util.*;

// One quality variant of one segment: which rendition, its bitrate, and its URL.
class SegmentVariant {
    final String resolution;
    final int bitrateKbps;
    final String url;
    SegmentVariant(String resolution, int bitrateKbps, String url) {
        this.resolution = resolution;
        this.bitrateKbps = bitrateKbps;
        this.url = url;
    }
}

// A single few-second chunk of video, available in every quality on the ladder.
class Segment {
    final int index;
    final List<SegmentVariant> variants = new ArrayList<>();
    Segment(int index) { this.index = index; }
}

// Builds the manifest a player reads: for every segment, every available quality.
// This is the concrete data structure behind an HLS or DASH manifest file.
class AdaptiveBitrateManifestBuilder {
    private final Map<Integer, Segment> segments = new LinkedHashMap<>();

    // Registers one encoded variant for one segment. Called once per rendition,
    // per segment, while the packaging step is writing the manifest out.
    void addVariant(int segmentIndex, String resolution, int bitrateKbps, String url) {
        Segment seg = segments.computeIfAbsent(segmentIndex, Segment::new);
        seg.variants.add(new SegmentVariant(resolution, bitrateKbps, url));
    }

    // Returns every quality available for a segment, sorted ascending by bitrate
    // so a player can walk the ladder up or down cleanly.
    List<SegmentVariant> variantsForSegment(int segmentIndex) {
        Segment seg = segments.get(segmentIndex);
        if (seg == null) return Collections.emptyList();
        List<SegmentVariant> sorted = new ArrayList<>(seg.variants);
        sorted.sort(Comparator.comparingInt(v -> v.bitrateKbps));
        return sorted;
    }

    int segmentCount() { return segments.size(); }
}

// Decides which quality to request for the next segment, given recently measured
// throughput and how much video is currently sitting in the client's buffer.
// This is the logic that lets Alice's player step down smoothly in a subway
// tunnel and step back up once signal recovers, without ever stalling playback.
class AbrQualitySelector {
    // Only step up in quality if the buffer is comfortably healthy, so a lucky
    // fast segment is not immediately followed by a stall.
    private static final double SAFE_BUFFER_SECONDS = 12.0;
    // Never request a quality whose bitrate is close to the full measured
    // throughput. This margin absorbs normal network jitter.
    private static final double SAFETY_MARGIN = 0.8;

    // variants must already be sorted ascending by bitrate, as returned by
    // AdaptiveBitrateManifestBuilder.variantsForSegment.
    SegmentVariant selectNext(List<SegmentVariant> variants, double measuredThroughputKbps, double bufferedSeconds) {
        double sustainableBitrate = measuredThroughputKbps * SAFETY_MARGIN;
        SegmentVariant choice = variants.get(0); // start from the lowest quality as a safe floor

        for (SegmentVariant v : variants) {
            boolean throughputSupportsIt = v.bitrateKbps <= sustainableBitrate;
            // Only allow stepping up to a demanding rendition if the buffer also
            // has headroom, so a brief throughput spike does not overcommit.
            boolean bufferSupportsIt = bufferedSeconds >= SAFE_BUFFER_SECONDS || v.bitrateKbps <= choice.bitrateKbps;
            if (throughputSupportsIt && bufferSupportsIt) {
                choice = v; // keep walking up the ladder while both conditions hold
            } else {
                break; // variants are sorted ascending, so nothing further will fit either
            }
        }
        return choice;
    }
}
```

**python**

```python
class SegmentVariant:
    """One quality variant of one segment: which rendition, its bitrate, and its URL."""

    def __init__(self, resolution, bitrate_kbps, url):
        self.resolution = resolution
        self.bitrate_kbps = bitrate_kbps
        self.url = url


class Segment:
    def __init__(self, index):
        self.index = index
        self.variants = []


class AdaptiveBitrateManifestBuilder:
    """Builds the manifest a player reads: for every segment, every available quality."""

    def __init__(self):
        self.segments = {}  # index -> Segment, dict keeps lookup O(1)

    def add_variant(self, segment_index, resolution, bitrate_kbps, url):
        segment = self.segments.setdefault(segment_index, Segment(segment_index))
        segment.variants.append(SegmentVariant(resolution, bitrate_kbps, url))

    def variants_for_segment(self, segment_index):
        segment = self.segments.get(segment_index)
        if segment is None:
            return []
        return sorted(segment.variants, key=lambda v: v.bitrate_kbps)

    def segment_count(self):
        return len(self.segments)


class AbrQualitySelector:
    """Decides which quality to request next, given recently measured throughput
    and buffered seconds. Lets a player step down smoothly in a dead zone and
    step back up once signal recovers, without ever stalling playback."""

    SAFE_BUFFER_SECONDS = 12.0
    SAFETY_MARGIN = 0.8  # never request a quality that eats the entire measured throughput

    def select_next(self, variants, measured_throughput_kbps, buffered_seconds):
        # variants must already be sorted ascending by bitrate.
        sustainable_bitrate = measured_throughput_kbps * self.SAFETY_MARGIN
        choice = variants[0]  # lowest quality as a safe floor
        for variant in variants:
            throughput_supports_it = variant.bitrate_kbps <= sustainable_bitrate
            buffer_supports_it = (
                buffered_seconds >= self.SAFE_BUFFER_SECONDS
                or variant.bitrate_kbps <= choice.bitrate_kbps
            )
            if throughput_supports_it and buffer_supports_it:
                choice = variant  # keep walking up the ladder while both conditions hold
            else:
                break  # sorted ascending, nothing further will fit either
        return choice
```

**cpp**

```cpp
#include <string>
#include <vector>
#include <unordered_map>
#include <algorithm>

// One quality variant of one segment: which rendition, its bitrate, and its URL.
struct SegmentVariant {
    std::string resolution;
    int bitrateKbps;
    std::string url;
};

struct Segment {
    int index;
    std::vector<SegmentVariant> variants;
};

// Builds the manifest a player reads: for every segment, every available quality.
class AdaptiveBitrateManifestBuilder {
public:
    void addVariant(int segmentIndex, const std::string& resolution, int bitrateKbps, const std::string& url) {
        auto& segment = segments_[segmentIndex]; // creates the Segment if it does not exist yet
        segment.index = segmentIndex;
        segment.variants.push_back({resolution, bitrateKbps, url});
    }

    std::vector<SegmentVariant> variantsForSegment(int segmentIndex) const {
        auto it = segments_.find(segmentIndex);
        if (it == segments_.end()) return {};
        std::vector<SegmentVariant> sorted = it->second.variants;
        std::sort(sorted.begin(), sorted.end(),
            [](const SegmentVariant& a, const SegmentVariant& b) { return a.bitrateKbps < b.bitrateKbps; });
        return sorted;
    }

    size_t segmentCount() const { return segments_.size(); }

private:
    std::unordered_map<int, Segment> segments_;
};

// Decides which quality to request next, given measured throughput and
// buffered seconds. Lets a player step down smoothly in a dead zone and step
// back up once signal recovers, without ever stalling playback.
class AbrQualitySelector {
public:
    // variants must already be sorted ascending by bitrate.
    SegmentVariant selectNext(const std::vector<SegmentVariant>& variants, double measuredThroughputKbps, double bufferedSeconds) {
        double sustainableBitrate = measuredThroughputKbps * SAFETY_MARGIN;
        SegmentVariant choice = variants[0]; // lowest quality as a safe floor

        for (const auto& v : variants) {
            bool throughputSupportsIt = v.bitrateKbps <= sustainableBitrate;
            bool bufferSupportsIt = bufferedSeconds >= SAFE_BUFFER_SECONDS || v.bitrateKbps <= choice.bitrateKbps;
            if (throughputSupportsIt && bufferSupportsIt) {
                choice = v; // keep walking up the ladder while both conditions hold
            } else {
                break; // sorted ascending, nothing further will fit either
            }
        }
        return choice;
    }

private:
    static constexpr double SAFE_BUFFER_SECONDS = 12.0;
    static constexpr double SAFETY_MARGIN = 0.8;
};
```

### WatchPositionSyncService

The last-write-wins mechanism from Section 19.2, the same one that resolves Alice's phone and television updating the same title moments apart, implemented as a small, focused service.

**java**

```java
import java.time.Instant;
import java.util.*;
import java.util.concurrent.*;

// One stored watch position for a profile and title, with the timestamp it was written at.
class WatchPositionRecord {
    final int positionSeconds;
    final Instant updatedAt;
    WatchPositionRecord(int positionSeconds, Instant updatedAt) {
        this.positionSeconds = positionSeconds;
        this.updatedAt = updatedAt;
    }
}

// Keeps the latest watch position per (profileId, titleId), resolving concurrent
// updates from multiple devices with a simple last-write-wins rule by timestamp.
class WatchPositionSyncService {
    // Keyed by "profileId:titleId" to keep the lookup a single hash operation,
    // matching the composite shard key used by the real datastore.
    private final ConcurrentHashMap<String, WatchPositionRecord> store = new ConcurrentHashMap<>();

    private String key(String profileId, String titleId) {
        return profileId + ":" + titleId;
    }

    // Applies an incoming heartbeat. If a newer record already exists, per its
    // own timestamp, this update is silently discarded rather than applied,
    // which is what protects against a delayed heartbeat rewinding progress.
    void heartbeat(String profileId, String titleId, int positionSeconds, Instant clientTimestamp) {
        String k = key(profileId, titleId);
        store.merge(k, new WatchPositionRecord(positionSeconds, clientTimestamp),
            (existing, incoming) -> incoming.updatedAt.isAfter(existing.updatedAt) ? incoming : existing);
    }

    // Reads the current resume position for a title, used when a new device
    // opens something already in progress elsewhere.
    Optional<Integer> resumePosition(String profileId, String titleId) {
        WatchPositionRecord r = store.get(key(profileId, titleId));
        return r == null ? Optional.empty() : Optional.of(r.positionSeconds);
    }
}
```

**python**

```python
from dataclasses import dataclass
from datetime import datetime
from typing import Optional


@dataclass
class WatchPositionRecord:
    position_seconds: int
    updated_at: datetime


class WatchPositionSyncService:
    """Keeps the latest watch position per profile and title, resolving
    concurrent updates from multiple devices with last-write-wins by timestamp."""

    def __init__(self):
        self.store = {}  # "profileId:titleId" -> WatchPositionRecord

    def _key(self, profile_id, title_id):
        return f"{profile_id}:{title_id}"

    def heartbeat(self, profile_id, title_id, position_seconds, client_timestamp):
        k = self._key(profile_id, title_id)
        existing = self.store.get(k)
        # Discard the update if a newer record already exists, which is what
        # protects against a delayed heartbeat rewinding progress.
        if existing is None or client_timestamp > existing.updated_at:
            self.store[k] = WatchPositionRecord(position_seconds, client_timestamp)

    def resume_position(self, profile_id, title_id) -> Optional[int]:
        record = self.store.get(self._key(profile_id, title_id))
        return record.position_seconds if record else None
```

**cpp**

```cpp
#include <string>
#include <unordered_map>
#include <chrono>
#include <optional>

struct WatchPositionRecord {
    int positionSeconds;
    std::chrono::system_clock::time_point updatedAt;
};

// Keeps the latest watch position per profile and title, resolving concurrent
// updates from multiple devices with last-write-wins by timestamp.
class WatchPositionSyncService {
public:
    void heartbeat(const std::string& profileId, const std::string& titleId,
                   int positionSeconds, std::chrono::system_clock::time_point clientTimestamp) {
        std::string k = key(profileId, titleId);
        auto it = store_.find(k);
        // Discard the update if a newer record already exists, protecting
        // against a delayed heartbeat rewinding progress.
        if (it == store_.end() || clientTimestamp > it->second.updatedAt) {
            store_[k] = {positionSeconds, clientTimestamp};
        }
    }

    std::optional<int> resumePosition(const std::string& profileId, const std::string& titleId) const {
        auto it = store_.find(key(profileId, titleId));
        if (it == store_.end()) return std::nullopt;
        return it->second.positionSeconds;
    }

private:
    std::unordered_map<std::string, WatchPositionRecord> store_;

    std::string key(const std::string& profileId, const std::string& titleId) const {
        return profileId + ":" + titleId;
    }
};
```

> **Why timestamps beat arrival order**
> 
> A network can reorder or delay messages, so the order a server happens to receive two updates in is not reliable evidence of which one actually happened more recently on the two devices. Comparing the client-supplied timestamp, not arrival order, is what correctly lets the TV's later update win even if, for whatever reason, a delayed message from the phone happened to arrive at the server afterward.

### CdnEdgeCacheClient

The hit and miss mechanism from Section 14.2: check the local edge cache first, and only reach upstream, toward the regional tier or origin, on a miss, then populate the cache so the next request for that same segment is a hit.

**java**

```java
import java.util.*;
import java.util.function.*;

// A small illustrative stand-in for an ISP edge cache appliance: a bounded
// LRU-style cache of segment bytes that falls back to a slower upstream, the
// regional tier or origin, on a miss, then populates itself for next time.
class CdnEdgeCacheClient {
    private final int capacity;
    // LinkedHashMap in access order gives a cheap LRU eviction policy for free.
    private final LinkedHashMap<String, byte[]> cache;
    // Represents the next tier up: regional cache first, origin storage beyond that.
    private final Function<String, byte[]> upstreamFetch;

    CdnEdgeCacheClient(int capacity, Function<String, byte[]> upstreamFetch) {
        this.capacity = capacity;
        this.upstreamFetch = upstreamFetch;
        this.cache = new LinkedHashMap<String, byte[]>(16, 0.75f, true) {
            @Override
            protected boolean removeEldestEntry(Map.Entry<String, byte[]> eldest) {
                return size() > CdnEdgeCacheClient.this.capacity; // evict least recently used once full
            }
        };
    }

    // Fetches a segment, serving from the local cache when possible and only
    // reaching upstream on a miss.
    byte[] fetchSegment(String segmentKey) {
        byte[] cached = cache.get(segmentKey);
        if (cached != null) {
            return cached; // cache hit, no upstream trip at all
        }
        byte[] fetched = upstreamFetch.apply(segmentKey); // cache miss, pull from regional or origin
        cache.put(segmentKey, fetched); // populate so the next request for this segment is a hit
        return fetched;
    }
}
```

**python**

```python
from collections import OrderedDict


class CdnEdgeCacheClient:
    """A small illustrative stand-in for an ISP edge cache appliance: a bounded
    LRU cache of segment bytes that falls back to a slower upstream on a miss,
    then populates itself for next time."""

    def __init__(self, capacity, upstream_fetch):
        self.capacity = capacity
        self.upstream_fetch = upstream_fetch  # callable: segment_key -> bytes
        self.cache = OrderedDict()  # ordered so we can evict the least recently used

    def fetch_segment(self, segment_key):
        if segment_key in self.cache:
            self.cache.move_to_end(segment_key)  # mark as most recently used
            return self.cache[segment_key]  # cache hit, no upstream trip

        fetched = self.upstream_fetch(segment_key)  # cache miss, pull from regional or origin
        self.cache[segment_key] = fetched
        if len(self.cache) > self.capacity:
            self.cache.popitem(last=False)  # evict least recently used
        return fetched
```

**cpp**

```cpp
#include <string>
#include <list>
#include <unordered_map>
#include <vector>
#include <functional>

// A small illustrative stand-in for an ISP edge cache appliance: a bounded
// LRU cache of segment bytes that falls back to a slower upstream on a miss.
class CdnEdgeCacheClient {
public:
    using Bytes = std::vector<char>;
    using UpstreamFetch = std::function<Bytes(const std::string&)>;

    CdnEdgeCacheClient(size_t capacity, UpstreamFetch upstreamFetch)
        : capacity_(capacity), upstreamFetch_(std::move(upstreamFetch)) {}

    Bytes fetchSegment(const std::string& segmentKey) {
        auto it = index_.find(segmentKey);
        if (it != index_.end()) {
            // Move to the front of the list to mark it most recently used.
            lru_.splice(lru_.begin(), lru_, it->second);
            return it->second->second; // cache hit, no upstream trip
        }

        Bytes fetched = upstreamFetch_(segmentKey); // cache miss, pull from regional or origin
        lru_.emplace_front(segmentKey, fetched);
        index_[segmentKey] = lru_.begin();
        if (lru_.size() > capacity_) {
            index_.erase(lru_.back().first); // evict least recently used
            lru_.pop_back();
        }
        return fetched;
    }

private:
    size_t capacity_;
    UpstreamFetch upstreamFetch_;
    std::list<std::pair<std::string, Bytes>> lru_;
    std::unordered_map<std::string, std::list<std::pair<std::string, Bytes>>::iterator> index_;
};
```

> **Why an edge cache needs no durability guarantee**
> 
> Notice this class never worries about persisting its cache to disk safely or surviving a crash. That is deliberate, per Section 20.2: an edge cache losing its contents loses nothing that cannot be re-fetched from upstream a moment later. That is precisely what makes it safe to run CDN edge caches as disposable, replaceable infrastructure rather than durable stores.
