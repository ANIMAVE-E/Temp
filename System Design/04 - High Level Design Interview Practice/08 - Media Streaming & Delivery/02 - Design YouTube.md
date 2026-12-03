# Design YouTube

*High Level Design Interview Practice › Media Streaming & Delivery*

Difficulty: **Hard** · Asked: **High** · Companies: Google, Netflix, Amazon · Full Access

Source: https://algorithmxlr8.io/hld-problems/design-youtube

## 1. Problem Statement

There is a version of "design a video platform" that is really "design Netflix": a curated catalog, professionally encoded masters, a controlled ingestion pipeline. This is not that problem. This is the harder, messier version, where **anyone with a phone and a spotty connection can upload anything at any moment**, uploads can be gigabytes in size and can fail halfway through, and the system somehow needs to turn that chaos into a platform where a video someone just finished uploading from their bedroom can be watched by millions of people within minutes, with an accurate-enough view count and a comment thread underneath it.

That distinction, **open, unmoderated, unpredictable user-generated uploads** rather than a curated pipeline, is the thread that runs through this entire design. We are going to build a platform where creators upload video, the system processes it into multiple streamable qualities, viewers watch and interact with it, and the whole thing counts views, threads comments, and helps people find what to watch next.

---

## 2. Functional Requirements

- **Upload a video:** a creator uploads a video file, potentially large and over an unreliable connection, and it becomes processed and watchable.
- **Watch a video:** a viewer streams a video at a quality appropriate to their connection.
- **Comment:** viewers can post comments and reply to other comments in a threaded structure.
- **Like a video:** viewers can like or dislike a video.
- **Search:** users can search for videos by title, description, and other metadata.
- **View count:** the platform tracks how many times a video has been watched.

---

## 3. Non-Functional Requirements

- **Resumable, reliable uploads:** a large upload interrupted partway through should be resumable, not restarted from scratch.
- **Low playback start latency:** a video should begin playing within a second or two of being requested.
- **High write throughput for views:** a viral video can generate an enormous burst of view events in a short window.
- **High availability for playback:** watching an existing video should almost never fail, even during infrastructure issues.
- **Eventually consistent counters:** view and like counts do not need to be exactly precise in real time.

| Requirement | Target |
|---|---|
| Playback start latency (p99) | Under 2 seconds |
| Availability (playback) | 99.95% |
| Upload resumability | Per chunk, survives connection drops |
| Peak view events/sec (one viral video) | ~50,000 |

---

## 4. Clarifying Questions

- How large can an uploaded video be, and is there a maximum duration?
- What counts as a "view" for counting purposes: any playback start, or only after some minimum watch duration?
- Is content moderation and copyright detection in scope for this design, or purely the upload-to-playback pipeline?
- Does search need to support full video content search (like searching spoken words), or just title, description, and tags?
- Should recommendations be computed live per request, or refreshed periodically in the background?

---

## 5. Assumptions & Constraints

- Uploads use a chunked, resumable protocol, since large files over unreliable mobile connections are the common case, not the exception.
- A "view" counts only after a viewer has watched at least a threshold duration (for example 30 seconds), to filter out accidental clicks and bot traffic from inflating counts.
- Content moderation and copyright detection are acknowledged as necessary in a real system but treated as a separate, external pipeline for this design, not built out in depth.
- Recommendations are computed in a periodic offline batch job, refreshed regularly, not calculated live on every single request.
- Comments support one level of threaded replies for this design, not unlimited nesting.

---

## 6. Capacity Estimation

### 6.1 Upload and View Volume

Suppose the platform sees **500 hours of video uploaded every minute** platform-wide, a genuinely enormous, continuous stream of raw content, alongside **5 billion video views a day**. That view volume works out to 5,000,000,000 divided by 86,400, or roughly **58,000 views per second on average**, and a single video going unexpectedly viral can spike far beyond that average all on its own, easily into the tens of thousands of view events per second just for that one piece of content.

![A split showing roughly 99 percent of traffic being video views and 1 percent being uploads](../images/design-youtube/1785229276759-415719961.png)

### 6.2 Storage Estimate

If each minute of uploaded video, once transcoded into multiple renditions (say six quality levels combined), averages roughly 500MB of total stored bytes, then 500 hours per minute, which is 30,000 minutes of raw footage every minute, times 500MB, is a genuinely staggering **15TB of new storage every single minute**. Even accounting for the fact that raw uploads are compressed and only the most-watched renditions need to stay on hot storage, this number is why tiered, cost-aware storage (section 25) is not optional at this scale, it is load bearing.

| Metric | Estimate |
|---|---|
| Video uploaded per minute | 500 hours |
| Daily views | 5 billion |
| Average views/sec | ~58,000 |
| Peak view events for one viral video | ~50,000/sec |
| New storage per minute (all renditions) | ~15TB |

---

## 7. High-Level Architecture

The upload path and the playback path are almost entirely separate systems joined by shared video metadata. A creator uploads chunk by chunk to an upload service, which assembles and validates the file before handing it to an asynchronous transcoding pipeline; only once that pipeline finishes does a video become watchable. Playback, by contrast, almost never touches the upload path at all, it reads a manifest of available renditions and streams segments through a CDN.

![A comprehensive architecture diagram showing chunked resumable upload into raw storage, a transcoding queue and workers producing multiple renditions, video metadata storage, and viewer playback through a CDN with view events flowing into an aggregator](../images/design-youtube/1785229278322-428747212.png)

Breaking the service layer apart by responsibility separates the upload-side concerns from the very different playback-side and interaction-side concerns.

![A microservices architecture diagram showing an API gateway routing chunked uploads, playback requests, and comments to dedicated services, with a chunk validator, a transcoding service, a view count aggregator, and a search service](../images/design-youtube/1785229279902-349073399.png)

The upload path itself, given how central resumability is to this design, deserves a close, dedicated look.

![A zoomed-in diagram of the chunked resumable upload flow: split the file into chunks, upload each with a checksum, retry only the chunk that fails validation, and assemble the complete file once every chunk succeeds](../images/design-youtube/1785396013930-692239646.png)

---

## 8. Core Components

### 8.1 Upload Service

Accepts video in chunks, verifies each chunk's checksum before accepting it, tracks which chunks have been received so an interrupted upload can resume from where it left off, and assembles the complete file once every chunk arrives successfully.

### 8.2 Transcoding Service

A pool of asynchronous workers pulling jobs off a queue, each job taking one uploaded video and producing multiple output renditions at different resolutions and bitrates, writing the results to storage and updating the video's status once complete.

### 8.3 Playback Service

Serves the manifest describing available renditions for a video, letting the client player pick the appropriate quality and stream segments from the CDN.

### 8.4 View Count Aggregator

Buffers view events in memory and periodically flushes approximate counts to storage, the same write-behind pattern used for like counts on other high-traffic content platforms.

### 8.5 Search and Recommendation Service

Maintains a search index over video metadata and periodically recomputes personalized recommendations in a batch pipeline, deliberately kept separate from the low-latency playback path.

![A diagram showing video title and description metadata feeding an inverted index builder, with search queries reading from that index](../images/design-youtube/1785229283060-221604146.png)

---

## 9. API Design

- POST /api/uploads initiates a resumable upload session and returns an upload id.
- PUT /api/uploads/{id}/chunks/{chunkNumber} uploads a single chunk with its checksum, idempotent by chunk number so a retried chunk upload is safe.
- GET /api/uploads/{id}/status lets the client check which chunks have already been received, so it knows exactly where to resume after a connection drop.
- GET /api/videos/{id}/manifest returns the list of available renditions for playback.
- POST /api/videos/{id}/views records a view event once the watch-time threshold is crossed client side.

> **Why chunk uploads are idempotent by chunk number**
> 
> A mobile connection dropping mid-upload is not a rare edge case here, it is an expected, routine occurrence. If re-uploading a chunk that actually succeeded the first time (but whose acknowledgement was lost) created a duplicate or corrupted the assembled file, resumable upload would not actually be reliable. Keying each chunk upload by its chunk number, and having the server simply accept an already-received chunk as a no-op success, makes retries completely safe.

---

## 10. Database Design

![An entity relationship diagram showing a creator uploading videos, each video receiving comments (with a parent comment reference for threading) and view events](../images/design-youtube/1785229284664-365625536.png)

The **Video** table's **status** field (uploading, processing, ready, failed) is what the playback path checks before ever attempting to serve a manifest, and it is what the creator's dashboard polls to show upload and processing progress. **Comment** self-references via **parentCommentId** to support the one level of threaded replies described in the assumptions.

![A diagram showing a video with a top level comment that has two replies attached to it](../images/design-youtube/1785229286190-159035123.png)

---

## 11. Data Modeling Decisions

Video content itself lives in blob storage, addressed by videoId and rendition, never in the relational metadata store, for exactly the same reasons this split shows up in every media-heavy system: large binary payloads do not belong in a row-oriented database built for fast structured queries. Metadata and comments shard by **videoId**, since nearly every read (fetch a video's details, fetch its comments, fetch its view count) is scoped to one video.

![A shard router splitting video metadata and comments by a hash of the video id](../images/design-youtube/1785229287627-940440240.png)

---

## 12. High-Level Data Flow

### 12.1 Upload and Transcode Flow

![A sequence diagram showing chunked upload with per chunk acknowledgement, followed by assembly and enqueueing a transcode job once every chunk is received](../images/design-youtube/1785229289137-223520145.png)

### 12.2 Playback Flow

![A sequence diagram showing a viewer requesting a video manifest and then streaming segments directly from a CDN edge](../images/design-youtube/1785229290686-542754920.png)

---

## 13. Detailed Workflows

![A worked example sequence diagram: Alice's upload drops mid transfer and resumes from the last confirmed chunk, gets transcoded, and Bob watches it later with his view counted only after crossing the watch threshold](../images/design-youtube/1785229292147-105504353.png)

**Alice** is uploading a fifteen-minute video from her phone on a train, and partway through, the connection drops entirely. Because the upload was chunked, she does not need to start over: her app queries the upload status endpoint, learns exactly which chunks already made it through, and resumes from the next one once she has signal again. Once every chunk is confirmed, the upload service assembles the complete file and enqueues a transcoding job. A few minutes later, transcoding finishes and the video flips to a ready status. **Bob** finds it later that day and starts watching; the player reports a view event once he has watched past the counting threshold, not the instant he taps play, so a viewer who clicks and immediately clicks away does not inflate the count.

The failure branch worth walking through is what happens when transcoding itself fails, perhaps because of a corrupted or unsupported input file: the video needs to move to a clear failed status with an actionable message back to Alice, rather than silently staying stuck in a "processing" state forever.

---

## 14. Caching Strategy

Video manifests and metadata for popular videos are cached aggressively, since they change rarely once a video is published. The actual video segments themselves are effectively cached at the CDN edge layer, which is really the dominant caching strategy in this entire system, discussed in more depth as part of the architecture.

---

## 15. Message Queues & Async Processing

The transcoding pipeline is the clearest async workload in the system: uploads arrive in unpredictable bursts (a popular creator publishing at a scheduled time, a sudden trend causing many people to upload related content at once) and the queue absorbs that burst, letting a fixed or auto-scaling pool of workers process jobs at a sustainable, controlled rate rather than the upload path itself being coupled to processing capacity.

![A flowchart showing a burst of uploads filling a transcoding queue, triggering additional worker capacity when queue depth crosses a threshold](../images/design-youtube/1785396013929-351454816.png)

View counting is the second major async workload.

![A diagram showing a playback event crossing the watch threshold, landing in an in memory increment buffer, and being flushed periodically by an aggregator into the metadata database as an approximate count](../images/design-youtube/1785396013931-636606936.png)

---

## 16. Load Balancing Strategy

![A load balancer distributing creator and viewer traffic across stateless API instances](../images/design-youtube/1785229296920-912695519.png)

Upload, playback, and comment services are all stateless and load balance with straightforward round robin, with the one caveat that a long-running chunked upload session should ideally continue routing to a consistent backend for the duration of that session to avoid unnecessary cross-instance state lookups, though the design does not strictly require it since upload state itself lives in shared storage, not instance memory.

---

## 17. Scaling Strategy

![A flowchart showing transcoding workers being added when upload burst rate exceeds current capacity](../images/design-youtube/1785229298383-514554931.png)

Transcoding workers scale off queue depth, the same pattern used elsewhere for bursty async pipelines. Playback and API services scale off request rate in the conventional way, with playback typically needing far more capacity than upload given the roughly 99 to 1 view-to-upload ratio established in the capacity estimates.

---

## 18. Database Scaling

Metadata and comments shard by videoId as discussed, with read replicas absorbing the heavy read volume from playback and comment-loading traffic, since writes (new uploads, new comments) are a comparatively tiny fraction of total database load next to reads.

---

## 19. Consistency & Availability

![A diagram showing the choice of availability plus eventual consistency, justified by the fact that a view count or comment ordering being a few seconds stale is harmless](../images/design-youtube/1785229299865-881303852.png)

View counts, like counts, and even comment visibility ordering all tolerate a small amount of staleness without any real user-facing harm, so this system leans firmly toward availability. The one place needing real care is upload chunk tracking itself: losing track of which chunks were actually received would break resumability entirely, so that specific piece of state is written with stronger durability guarantees than the rest of the system.

---

## 20. Reliability & Fault Tolerance

![A primary transcoding worker pool with a standby pool, failing over if the primary pool degrades](../images/design-youtube/1785229301500-633476824.png)

Transcoding jobs are retried automatically on worker failure, since a job is naturally idempotent (re-running it just regenerates the same renditions). Playback, being read-heavy and served largely through the CDN, is resilient to origin-side issues for any content already cached at the edge, which given typical view patterns is the vast majority of actual playback traffic.

---

## 21. Security Considerations

Beyond standard authentication and rate limiting on upload and comment endpoints, an open upload platform genuinely needs **automated content moderation and copyright detection** as a security-adjacent concern unique to user-generated content at this scale, screening uploads for known-infringing or clearly abusive material before or shortly after they become publicly playable. This is treated as an external pipeline for this design per the assumptions, but it is worth naming explicitly since it is the single biggest practical risk of an open upload model.

---

## 22. Monitoring & Observability

The signals that matter most are **transcoding queue depth and job failure rate** (a backlog here directly delays creators from being watchable), **playback start latency and rebuffer rate** per CDN region, and **view-count aggregator flush lag**. A sustained spike in transcoding failures for a particular input format is often the earliest sign of an upstream codec or format-handling bug worth investigating immediately.

---

## 23. Bottlenecks & Single Points of Failure

![A map of two bottlenecks: the transcoding queue backing up during upload bursts, fixed by auto scaling the worker pool off queue depth, and a video going viral overnight, fixed by CDN absorption of playback traffic](../images/design-youtube/1785229303088-873043372.png)

A burst of simultaneous uploads, say from a viral trend prompting thousands of creators to post related content at once, is the clearest write-side bottleneck, addressed by auto-scaling transcoding capacity against queue depth. On the read side, a single video going unexpectedly viral overnight is handled the way it always is in a CDN-fronted architecture: the edge cache absorbs nearly all of that traffic before it ever threatens origin storage.

---

## 24. Trade-Offs

Defining a "view" as requiring a minimum watch duration, rather than counting every playback start, is a deliberate trade: it produces a more meaningful, harder-to-game number at the cost of slightly more complex client-side and event-aggregation logic than a naive click counter would need. Batch-computed recommendations, rather than live personalized ranking on every request, trade some freshness (a just-watched video will not immediately reshape recommendations) for dramatically lower serving-time cost and complexity, which is the right call for the vast majority of a general-purpose recommendation feed.

---

## 25. Cost Optimization

![A cost breakdown dominated by multi rendition storage, with variable CDN bandwidth cost scaling with views](../images/design-youtube/1785229304824-866200045.png)

Given the earlier estimate of roughly 15TB of new storage every minute across all renditions, storage cost management is not optional at this scale.

![A diagram showing recently uploaded, actively watched video staying on a fast storage tier while old, rarely watched video moves to a cheap cold storage tier](../images/design-youtube/1785229306438-439996296.png)

Moving videos that have not been watched in a long time to a cheaper, slower storage tier, while keeping recently-uploaded and actively-trending content on fast storage, is the single biggest lever for controlling this cost without degrading the experience for the content people are actually watching.

---

## 26. Edge Cases

- An upload session is abandoned partway through and never resumed, requiring a cleanup job to eventually reclaim the partial chunks sitting in storage.
- A malformed or corrupted video file fails transcoding entirely, needing a clear failed state rather than an indefinitely stuck processing status.
- A comment reply is posted to a comment that was deleted moments earlier, requiring a defined behavior (orphaned reply still shown, or reply rejected) rather than an undefined error.
- A video receives an enormous, sudden burst of view events far exceeding normal traffic, which the view aggregator needs to absorb without falling critically behind.

---

## 27. Production Considerations

![A canary deployment flowchart routing a small percentage of traffic to a new version before a full rollout](../images/design-youtube/1785229308044-1996479.png)

Transcoding pipeline changes, in particular, warrant careful canary rollout, processing a small sample of real uploads through the new pipeline version and comparing output quality and job success rate against the existing version before shifting all traffic over, since a subtle transcoding regression could silently degrade video quality for a large number of creators before being noticed.

---

## 28. Future Improvements

- Live streaming support, which is architecturally quite different from on-demand upload and playback and would need its own dedicated real-time pipeline.
- Real-time (rather than periodic batch) recommendation updates reflecting a viewer's most recent watch session.
- More granular content moderation, including automated detection tuned to specific policy categories.
- Multi-audio-track and multi-subtitle support for international audiences, layered onto the existing rendition model.

---

## 29. Follow-Up Questions

- How would you extend this design to support live streaming in addition to on-demand video?
- How would you detect and mitigate view-count fraud from bots or coordinated manipulation?
- What changes if comments needed to support unlimited nested threading rather than a single reply level?
- How would you design the recommendation pipeline's feature store if it needed to incorporate near-real-time watch signals?

---

## 30. Final Architecture Diagram

Pulling every piece together: creators upload in resumable chunks through an upload service, which hands off to an async transcoding pipeline; viewers stream through a playback service and CDN; view events flow through an aggregator; search and recommendation run as their own batch-refreshed subsystem; and monitoring watches the whole thing end to end.

![A final, complete architecture diagram showing global DNS, load balancing, an API gateway, an upload service and transcoding pipeline, a playback service backed by a CDN, a view count aggregator, a search and recommendation service, and monitoring](../images/design-youtube/1785229309647-929340555.png)

---

## Complete Code Implementation

The following classes illustrate the core mechanisms discussed above: resumable chunked upload, transcoding job dispatch, and the view-count write-behind aggregator.

**java**

```java
import java.util.*;
import java.security.MessageDigest;

// Tracks which chunks of a resumable upload have been received, letting a
// client resume exactly where it left off after a connection drop.
public class ChunkedUploadService {
    private final Map<String, Set<Integer>> receivedChunks = new HashMap<>();
    private final Map<String, Integer> totalChunks = new HashMap<>();

    public void startUpload(String uploadId, int chunkCount) {
        receivedChunks.put(uploadId, new HashSet<>());
        totalChunks.put(uploadId, chunkCount);
    }

    public boolean acceptChunk(String uploadId, int chunkNumber, byte[] data, String expectedChecksum) {
        String actualChecksum = computeChecksum(data);
        if (!actualChecksum.equals(expectedChecksum)) {
            return false; // caller should retry just this chunk
        }
        receivedChunks.get(uploadId).add(chunkNumber);
        return true;
    }

    public boolean isComplete(String uploadId) {
        return receivedChunks.get(uploadId).size() == totalChunks.get(uploadId);
    }

    public Set<Integer> missingChunks(String uploadId) {
        Set<Integer> missing = new HashSet<>();
        int total = totalChunks.get(uploadId);
        Set<Integer> received = receivedChunks.get(uploadId);
        for (int i = 0; i < total; i++) {
            if (!received.contains(i)) missing.add(i);
        }
        return missing;
    }

    private String computeChecksum(byte[] data) {
        try {
            MessageDigest md5 = MessageDigest.getInstance("MD5");
            byte[] digest = md5.digest(data);
            StringBuilder hex = new StringBuilder();
            for (byte b : digest) hex.append(String.format("%02x", b));
            return hex.toString();
        } catch (Exception e) {
            throw new RuntimeException(e);
        }
    }
}
```

**python**

```python
import hashlib

# Tracks which chunks of a resumable upload have been received, letting a
# client resume exactly where it left off after a connection drop.
class ChunkedUploadService:
    def __init__(self):
        self.received_chunks = {}
        self.total_chunks = {}

    def start_upload(self, upload_id, chunk_count):
        self.received_chunks[upload_id] = set()
        self.total_chunks[upload_id] = chunk_count

    def accept_chunk(self, upload_id, chunk_number, data, expected_checksum):
        actual_checksum = hashlib.md5(data).hexdigest()
        if actual_checksum != expected_checksum:
            return False  # caller should retry just this chunk
        self.received_chunks[upload_id].add(chunk_number)
        return True

    def is_complete(self, upload_id):
        return len(self.received_chunks[upload_id]) == self.total_chunks[upload_id]

    def missing_chunks(self, upload_id):
        total = self.total_chunks[upload_id]
        received = self.received_chunks[upload_id]
        return {i for i in range(total) if i not in received}
```

**cpp**

```cpp
#include <map>
#include <set>
#include <string>
#include <openssl/md5.h>
using namespace std;

// Tracks which chunks of a resumable upload have been received, letting a
// client resume exactly where it left off after a connection drop.
class ChunkedUploadService {
    map<string, set<int>> receivedChunks;
    map<string, int> totalChunks;

    string computeChecksum(const string& data) {
        unsigned char digest[MD5_DIGEST_LENGTH];
        MD5((const unsigned char*)data.c_str(), data.size(), digest);
        char hex[33];
        for (int i = 0; i < MD5_DIGEST_LENGTH; i++) sprintf(hex + i * 2, "%02x", digest[i]);
        return string(hex, 32);
    }

public:
    void startUpload(string uploadId, int chunkCount) {
        receivedChunks[uploadId] = {};
        totalChunks[uploadId] = chunkCount;
    }

    bool acceptChunk(string uploadId, int chunkNumber, const string& data, string expectedChecksum) {
        if (computeChecksum(data) != expectedChecksum) {
            return false; // caller should retry just this chunk
        }
        receivedChunks[uploadId].insert(chunkNumber);
        return true;
    }

    bool isComplete(string uploadId) {
        return (int)receivedChunks[uploadId].size() == totalChunks[uploadId];
    }
};
```

The view-count aggregator implementing the write-behind approximate counter:

**java**

```java
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

// Buffers view increments in memory and flushes them to the database in
// batches, avoiding a write per individual view event on a viral video.
public class ViewCountAggregator {
    private final Map<String, Integer> pendingViews = new ConcurrentHashMap<>();
    private static final int MIN_WATCH_SECONDS_TO_COUNT = 30;

    public void recordPlayback(String videoId, int watchedSeconds) {
        if (watchedSeconds >= MIN_WATCH_SECONDS_TO_COUNT) {
            pendingViews.merge(videoId, 1, Integer::sum);
        }
    }

    public void flush(VideoDatabase db) {
        for (Map.Entry<String, Integer> entry : pendingViews.entrySet()) {
            db.incrementViewCount(entry.getKey(), entry.getValue());
        }
        pendingViews.clear();
    }

    public interface VideoDatabase {
        void incrementViewCount(String videoId, int amount);
    }
}
```

**cpp**

```cpp
#include <map>
#include <string>

struct VideoDatabase {
    virtual void incrementViewCount(const std::string& videoId, int amount) = 0;
    virtual ~VideoDatabase() = default;
};

// Buffers view increments in memory and flushes them to the database in
// batches, avoiding a write per individual view event on a viral video.
class ViewCountAggregator {
public:
    static constexpr int MIN_WATCH_SECONDS_TO_COUNT = 30;

    void recordPlayback(const std::string& videoId, int watchedSeconds) {
        if (watchedSeconds >= MIN_WATCH_SECONDS_TO_COUNT) pendingViews_[videoId]++;
    }
    void flush(VideoDatabase& db) {
        for (auto& [videoId, amount] : pendingViews_) db.incrementViewCount(videoId, amount);
        pendingViews_.clear();
    }

private:
    std::map<std::string, int> pendingViews_;
};

```

**python**

```python
from typing import Dict, Protocol


class VideoDatabase(Protocol):
    def increment_view_count(self, video_id: str, amount: int) -> None: ...


# Buffers view increments in memory and flushes them to the database in
# batches, avoiding a write per individual view event on a viral video.
class ViewCountAggregator:
    MIN_WATCH_SECONDS_TO_COUNT = 30

    def __init__(self):
        self._pending_views: Dict[str, int] = {}

    def record_playback(self, video_id: str, watched_seconds: int) -> None:
        if watched_seconds >= ViewCountAggregator.MIN_WATCH_SECONDS_TO_COUNT:
            self._pending_views[video_id] = self._pending_views.get(video_id, 0) + 1

    def flush(self, db: VideoDatabase) -> None:
        for video_id, amount in self._pending_views.items():
            db.increment_view_count(video_id, amount)
        self._pending_views.clear()

```

---

## Deliverables Recap

This design covers a resumable, checksum-verified chunked upload protocol built for unreliable connections, an asynchronous transcoding pipeline that scales against unpredictable upload bursts, a threshold-based view counting model resistant to accidental and low-effort gaming, tiered storage to control the cost of an ever-growing catalog, and a batch-refreshed search and recommendation layer kept deliberately separate from the low-latency playback path.
