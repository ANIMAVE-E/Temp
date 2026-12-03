# Handling Large Files

Difficulty: **Medium** · Plan: algorithmxlr8+ · By Himanshu Singour

> Upload, store, and process multi-GB files using chunked uploads and object storage.

Source: https://algorithmxlr8.io/system-design/interview-pattern/handling-large-files

## 1. What is the Large Files Problem?

**Handling large files means reliably uploading, storing, and serving files too big to treat as one simple request**: videos, backups, datasets, high-resolution images at scale.

![Overview flow of handling large files: from raw upload through chunking, presigned direct-to-storage transfer, to reliable serving](images/handling-large-files/1785237031425-733610028.png)

> **One line definition:** upload and serve large files reliably using chunking, resumable transfers, presigned direct-to-storage uploads, and CDN-backed streaming.

#### 1.1 What counts as large

There is no fixed universal threshold, but as a practical guideline: anything comfortably under 10MB rarely needs the techniques in this topic, a normal request handles it fine. Anything over 100MB almost always benefits from chunking at minimum. The zone in between depends on your specific network conditions and how critical upload reliability is to the product experience.

---

## 2. Why One Big Request Fails

![Sequence diagram showing why a single large upload request fails: an idle timeout drops the connection near completion and forces a full restart](images/handling-large-files/1785237033632-575594690.png)

- **Any network blip kills the whole upload:** a single 10GB request that fails at 95% must restart entirely.
- **Timeouts:** most HTTP infrastructure (proxies, load balancers) has request timeouts far shorter than a large upload takes.
- **Memory pressure:** a server buffering an entire large file in memory at once does not scale to many concurrent uploads.
- **The fix for all three is the same idea:** stop treating the file as one indivisible unit.

#### 2.1 The specific timeout numbers

- Most load balancers and reverse proxies default to a 30 to 60 second idle timeout, far shorter than a large file transfer on a slow connection.
- Mobile networks in particular can have brief multi-second dead spots (entering a tunnel, elevator) that a single long-lived request cannot survive, but that a chunk-by-chunk approach absorbs easily, one retried chunk.

---

## 3. Chunked Uploads

**Split the file into small chunks (typically 5 to 10MB) and upload them independently.** If one chunk fails, retry only that chunk.

![Chunked upload flow: a large file split into independent 5 to 10MB chunks, each retried on failure without restarting the whole transfer](images/handling-large-files/1785237035893-198168052.png)

- Each chunk is a small, fast, independent request, far less likely to time out or fail.
- A failure retries in seconds, not by restarting a 10GB transfer.
- Chunks can even upload in parallel, multiple connections at once, speeding up the total transfer.

#### 3.1 Parallel chunk uploads

Beyond just enabling retry-per-chunk, splitting into chunks unlocks another major win: **uploading multiple chunks in parallel** over several connections. Instead of one slow sequential stream, 4 or 8 chunks can transfer simultaneously, often reducing total upload time substantially, especially on connections with high latency but decent bandwidth (satellite, some mobile networks).

#### 3.2 Integrity verification per chunk

Each chunk should carry a checksum (MD5 or CRC32) computed client-side. **The server verifies this checksum immediately upon receiving the chunk**, catching network corruption right away and asking for just that one chunk to be resent, rather than discovering a corrupted file only after the entire multi-gigabyte upload completes and assembly fails.

---

## 4. Presigned URLs: Skip the App Server Entirely

**The biggest architectural win: let the client upload directly to object storage (S3), never routing the file bytes through your application server at all.**

![Sequence diagram of a presigned URL upload: the client requests a scoped URL from the app server, then uploads file bytes directly to object storage](images/handling-large-files/1785237037476-61788878.png)

```javascript
// server: generate a presigned URL, valid for 1 hour, PUT only
const url = await s3.getSignedUrlPromise('putObject', {
  Bucket: 'my-uploads',
  Key: 'videos/user123/clip.mp4',
  Expires: 3600,
});
// client uploads directly to the url, app server never sees the bytes
```

- **Why this matters:** your app servers do not need enough bandwidth or memory to handle thousands of concurrent large uploads, S3 does.
- The presigned URL is time-limited and scoped to one specific file, so it is safe to hand to an untrusted client.

#### 4.1 The multipart upload protocol

```python
# S3 multipart upload, conceptually
upload_id = s3.create_multipart_upload(bucket, key)

# each part can be uploaded independently, in parallel, with its own presigned URL
etags = []
for i, chunk in enumerate(chunks):
    url = s3.get_presigned_url_for_part(upload_id, part_number=i+1)
    etag = upload_chunk_to(url, chunk)
    etags.append(etag)

s3.complete_multipart_upload(upload_id, etags)  # assembles the final file
```

This is exactly how S3 (and equivalent services on other clouds) natively support chunked, resumable, presigned uploads: each part gets its own presigned URL, parts can upload in parallel from different chunks of the client, and a final "complete" call assembles them server-side, entirely without your application server ever touching the file bytes.

#### 4.2 Security considerations for presigned URLs

- Always set a short expiration (minutes to a few hours), not days, to limit the exposure window if a URL leaks
- Scope the URL to exactly one object key and one HTTP method (PUT only, not PUT and DELETE)
- Validate content type and size limits server-side after upload completes, since a presigned URL cannot enforce business rules like file type validation on its own

---

## 5. Resumable Uploads

Chunking sets up the real prize: **if the connection drops mid-upload, resume from where you left off instead of starting over.**

![Sequence diagram of a resumable upload recovering after a network drop by asking the server which chunks were already received](images/handling-large-files/1785237039114-310550266.png)

- The client asks the server (or storage service) which chunks have already been received.
- Only the missing chunks are (re)sent. Protocols like the Google/AWS multipart upload APIs and the tus.io resumable upload protocol implement exactly this.
- This is the difference between "my upload failed at 95% twice in a row on bad hotel wifi" and "my upload just quietly kept going."

#### 5.1 Progress tracking for the user

Chunking naturally enables an accurate progress bar: since the client knows exactly how many chunks exist and how many have successfully uploaded, **"34.7% complete" can be a genuinely accurate figure** rather than an estimate, which matters enormously for user trust during a multi-minute upload of a large file.

#### 5.2 Cleaning up abandoned uploads

Not every started upload finishes, a user closes their laptop, a mobile app is killed. **Storage services let you configure a lifecycle rule** that automatically deletes incomplete multipart upload parts after a set period (commonly 24 hours to 7 days), preventing abandoned partial uploads from silently accumulating storage costs forever.

```json
# S3 lifecycle rule to clean up abandoned multipart uploads
{
  "Rules": [{
    "AbortIncompleteMultipartUpload": { "DaysAfterInitiation": 1 }
  }]
}
```

---

## 6. Async Processing After Upload

The upload finishing is rarely the end of the story: **the file often needs transcoding, thumbnailing, virus scanning, or validation**, and none of that should block the upload response.

![Async processing pipeline after upload: a queued job triggers transcoding, thumbnailing, and a virus scan before the file is marked ready](images/handling-large-files/1785237040810-239204465.png)

- Once the raw file lands in storage, enqueue a processing job (this is the same durable queue idea used across every scaling pattern).
- A worker picks it up: transcodes video into multiple resolutions, generates thumbnails, scans for malware.
- The file is marked "ready" only once processing succeeds, and the UI shows "processing" in the meantime.

#### 6.1 Security scanning as part of the pipeline

For any system accepting user uploads that other users might download (attachments, shared documents, profile media), **a malware/virus scan is a mandatory step in the async processing pipeline**, not optional. Files are marked unavailable or "processing" until the scan completes clean, preventing a compromised upload from ever being served to another user, even briefly.

#### 6.2 Video transcoding into multiple qualities

For video specifically, the async processing step typically produces **several resolution variants** (1080p, 720p, 480p, 240p) from the single uploaded source, enabling adaptive bitrate streaming: the video player automatically selects the resolution matching the viewer current connection speed, switching seamlessly if that speed changes mid-playback. This is covered in more depth in the Media Streaming pattern.

---

## 7. Serving Large Files: CDN and Range Requests

Serving is its own problem. **Nobody should download an entire 2-hour video file just to watch the first 10 seconds**, and nobody should hit your origin server for every playback.

![CDN and range request flow for serving large files: edge cache hits serve a byte range directly, misses pull from origin storage](images/handling-large-files/1785237042339-232492004.png)

- **CDN:** the file (or its transcoded chunks, for video) is cached at edge locations near users, exactly like the CDN pattern used for any static content.
- **HTTP Range requests:** the client asks for specific byte ranges ("give me bytes 0 to 500000"), so playback starts immediately and streams the rest as needed, standard for video and audio.

#### 7.1 Resumable downloads with Range requests

The same Range request mechanism that enables instant-start video streaming also enables **resumable downloads**: if a large file download is interrupted at 60%, a well-built client sends a follow-up request with Range: bytes=60%-, asking only for the remaining bytes, rather than restarting the entire download from zero.

#### 7.2 Storage cost tiers

Large files often follow a predictable access pattern: **very frequently accessed right after upload, rarely accessed months later.** Cloud storage offers tiered pricing exactly for this (S3 Standard, Infrequent Access, Glacier), and lifecycle policies can automatically move older files to cheaper, slower-to-retrieve tiers, meaningfully reducing storage costs for platforms holding years of accumulated user uploads.

#### 7.3 Signed URLs for private content

For files that should not be publicly accessible (private documents, paid video content), CDNs support signed URLs or signed cookies: the CDN edge validates a cryptographic signature and an expiration time before serving content, so the speed benefit of edge caching is retained even for access-controlled files, without funneling every single request back through your origin for an authorization check.

---

## 8. Choosing Your Approach

![Decision flow for choosing an upload approach based on file size, frequency, and post-upload processing needs](images/handling-large-files/1785237043979-32995350.png)

- **Small files (a few MB), infrequent:** a plain direct upload through your app server is fine, do not over engineer.
- **Large files (video, datasets):** chunked upload, ideally with resumability.
- **Want your app servers out of the bandwidth path entirely:** presigned URLs direct to object storage.
- **Serving many users:** CDN caching plus Range request support for streaming.

#### 8.1 A quick self-check

1. Is the file under a few MB and uploaded rarely? A direct upload through your app server is fine, do not over-engineer.
2. Is the file large (100MB+) or uploaded frequently at scale? Chunk it, and strongly consider presigned URLs.
3. Is upload reliability on unreliable networks (mobile) a real concern? Add resumability on top of chunking.
4. Does the file need transformation before use (video, images)? Queue async processing after upload completes.
5. Will many users download this file? Put it behind a CDN and ensure Range request support.

---

## 9. How to Answer This in an Interview

1. State why one big request fails: timeouts, memory pressure, all-or-nothing retries.
2. Introduce chunking as the fix: independent, retryable pieces of the file.
3. Bring in presigned URLs as the architectural win: client talks directly to storage, app server stays out of the data path.
4. Add resumability on top of chunking for a genuinely production-grade upload experience.
5. For serving: CDN for distribution, Range requests for instant-start streaming.
6. Mention async post-processing (transcode, thumbnail, scan) as a queued job, not part of the upload request itself.

The unifying idea across this whole topic is refusing to treat a large file as one indivisible unit, whether for upload, storage, or delivery, breaking it into independently retryable, independently servable pieces is what turns an operation that fails all-or-nothing into one that degrades gracefully and recovers quickly.

- Chunk uploads so failures cost seconds, not the entire transfer
- Presigned URLs remove your app servers from the bandwidth-heavy data path entirely
- Async processing keeps the upload response fast while heavy work happens in the background
- CDN and Range requests mean playback starts instantly and downloads can resume, never restart from zero

## 10. Key Takeaways

- One giant request for a large file is fragile: any blip means starting over.
- Chunking splits the file so failures retry small pieces, not the whole thing.
- Presigned URLs let clients upload directly to storage, keeping app servers out of the bandwidth path.
- Resumable uploads continue from the last successful chunk instead of restarting.
- Heavy processing (transcode, scan, thumbnail) happens asynchronously after upload, via a queue.
- Serving large files uses CDN caching and HTTP Range requests so playback starts instantly.
- Match the technique to the file size: do not chunk a 2MB file, do not direct-upload a 10GB one.
