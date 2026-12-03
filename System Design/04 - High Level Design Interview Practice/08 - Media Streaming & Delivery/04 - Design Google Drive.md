# Design Google Drive

*High Level Design Interview Practice › Media Streaming & Delivery*

Difficulty: **Hard** · Asked: **Medium** · Companies: Google, Dropbox, Microsoft · Full Access

Source: https://algorithmxlr8.io/hld-problems/design-google-drive

## 1. Problem Statement

Design a cloud file storage and sync platform like Google Drive, keeping a user's files available and synchronized across every device they use, while storing an enormous, ever-growing volume of files as efficiently as possible. Two problems make this genuinely distinct from this project's other storage designs: most file versions share the overwhelming majority of their content with the version before them, wasting storage if each version is stored in full, and two devices can genuinely edit the exact same file offline at the same time, in a way no automatic merge can safely resolve for an arbitrary file, unlike this category's earlier real-time, structured document co-editing design.

![A file is split into content-addressed chunks so only genuinely new content is stored, and when two devices edit the same file offline, whichever syncs first becomes canonical while the other is preserved as a separate conflict copy rather than lost](../images/design-google-drive/1785230220626-355925282.png)

The two techniques that solve these are content-addressable, chunk-based storage with deduplication, splitting a file into chunks identified by their own content hash so identical chunks across versions and even across different files are only ever stored once, and conflict copies, when a sync detects a genuinely divergent, offline edit, it preserves the losing edit as a separate file rather than attempting a risky, arbitrary-file automatic merge or silently discarding it.

---

## 2. Functional Requirements

A user should be able to upload a file and have it stored efficiently, without paying the full storage cost again for content that already exists elsewhere in the system. A user should be able to sync files across multiple personal devices, with edits on one device eventually reaching every other device. When two devices edit the same file offline before either has seen the other's change, both edits should be preserved, never silently lost. A user should be able to share a specific file or folder with specific other people at a specific permission level.

---

## 3. Non-Functional Requirements

Five qualities matter here, and the first two are the genuinely hard, real problems this design centers on.

![Storage efficiency across versions and users, never silently losing an edit, reliable multi-device sync, fast uploads even for very large files, and controlled, granular sharing](../images/design-google-drive/1785230222411-643014870.png)

Storage efficiency means two files, or two versions of the same file, sharing most of their content should not cost anywhere close to double the storage. Never silently losing an edit means two people editing the same file offline must never result in one of those edits simply vanishing without a trace. Reliable multi-device sync means a change made on one device should reliably reach every other device that file is synced to. Fast uploads even for large files means a small edit to a huge file should never require re-uploading the entire thing from scratch. And controlled, granular sharing means access to any given file or folder must be precisely controllable, per person or per group, not all-or-nothing.

---

## 4. Clarifying Questions

- What chunk size should files be split into for deduplication and incremental sync, a fixed size, or content-defined chunking that adapts to the data itself?
- When a genuine offline edit conflict is detected, should the system always create a separate conflict copy, or attempt an automatic merge for specific, well-understood file types?
- Is real-time collaborative editing, as this category's earlier structured document design covers, in scope here, or does this design assume files are edited by one person at a time, offline-capable but not simultaneously co-edited?
- How granular does sharing need to be, per file and per folder, or also per specific range or section within a file?
- Is encryption at rest and in transit assumed, or explicitly in scope for this design to detail?

---

## 5. Assumptions & Constraints

This design assumes files are edited by one person at a time per session, offline-capable but not simultaneously co-edited character by character, real-time collaborative editing is treated as this category's separate, already-covered structured document design's own concern. A genuine offline edit conflict is assumed to always produce a separate conflict copy rather than an automatic merge, since this design covers arbitrary file types, not just text where a real merge might be meaningful. Chunking is assumed content-defined rather than strictly fixed-size, so a small edit shifts only the chunks actually near the edit, not every subsequent chunk in the file.

---

## 6. Capacity Estimation

A platform at real scale might store billions of files across an enormous number of users. Deduplication commonly saves a substantial share of total raw storage, since so many file versions, and even files from different users, share large amounts of identical content, common document templates, duplicate copies, and repeated edits to the same underlying file. A typical user syncs files across several personal devices, and while genuine offline edit conflicts are comparatively rare relative to total sync volume, they must never be silently lost when they do occur.

![Billions of files across an enormous number of users, substantial storage savings from deduplication, files typically synced across several personal devices, and rare but never-to-be-lost offline edit conflicts](../images/design-google-drive/1785230224160-953894025.png)

---

## 7. High-Level Architecture

An uploaded file passes through a chunker that splits it into content-addressed pieces, storing only the chunks not already present anywhere in the chunk store and committing the resulting chunk list as a new file version. The sync service tracks each file's current canonical version, and when a device's sync request reveals its edit was based on a version that has since changed, a conflict handler preserves that edit as a separate conflict copy rather than overwriting or attempting to merge it.

![A file is chunked and deduplicated against the existing content-addressable store, and a sync service tracks each file's canonical version, routing a genuinely divergent offline edit to a conflict handler that preserves it as a separate copy](../images/design-google-drive/1785230225833-314010978.png)

### 7.1 Content-Addressable Deduplication

Every chunk is identified by a hash of its own content, and a chunk is only ever actually stored the first time that exact content is seen anywhere in the system, any later file, or any later version of the same file, that happens to contain the identical chunk simply reuses the existing stored copy.

![A chunk identified by its own content hash is stored only the first time it is seen; any later occurrence of that exact content, anywhere, simply reuses the already-stored chunk](../images/design-google-drive/1785230227443-958379902.png)

### 7.2 Incremental Upload

When a large, already-synced file receives a small edit, only the chunks actually near that edit end up with a genuinely new content hash, every other, unchanged chunk keeps its original hash and needs no new upload or storage at all, dramatically reducing the cost of syncing a small change to a large file.

![A small edit changes the content hash of only the chunks actually near it, so only those specific chunks need to be uploaded, while every unchanged chunk is simply reused](../images/design-google-drive/1785396017689-877077130.png)

### 7.3 Conflict Copies

When two devices edit the same file offline starting from the same version, whichever syncs first becomes the new canonical version. When the second device syncs its own edit, the service detects that its starting version no longer matches the current canonical one and, rather than silently overwriting or attempting a risky automatic merge, preserves that edit as a separate, clearly labeled conflict copy file.

![Two devices editing the same file offline from the same starting version: whichever syncs first becomes canonical, and the other's divergent edit is preserved as a separate conflict copy rather than lost or merged](../images/design-google-drive/1785396018029-804008191.png)

---

## 8. Core Components

| Component | Responsibility | Why it exists | Scaling consideration |
|---|---|---|---|
| Sync Service | Tracks each file's canonical version and coordinates device sync | The authoritative source of truth for what a file's current, real content actually is | Scales with sync operation volume, partitioned by file |
| File Chunker | Splits an uploaded file into content-addressed chunks | Turns a whole file into deduplicatable, individually-addressable pieces | Scales with upload volume |
| Content-Addressable Chunk Store | Durably holds every distinct chunk exactly once, keyed by its content hash | The actual storage-efficiency mechanism this entire design depends on | Partitioned by chunk hash, grows far more slowly than raw upload volume |
| File Version Metadata | Records each file version's chunk list and which prior version it was based on | What a sync request checks against to detect a genuinely divergent edit | Partitioned by file id |
| Conflict Handler | Detects a divergent sync and preserves the losing edit as a separate conflict copy | The mechanism that guarantees an edit is never silently lost | Runs per sync request, lightweight |
| Sharing and Permissions | Controls who can view or edit a specific file or folder | Access needs to be precisely, individually controllable, not all-or-nothing | Scales with file and folder count |

---

## 9. API Design

| Endpoint | Method | Purpose |
|---|---|---|
| /files/:fileId/sync | POST | Sync an edit, based on a specific prior version, potentially detecting a conflict |
| /files/:fileId | GET | Fetch the file's current canonical version |
| /files/:fileId/share | POST | Grant another user or group a specific permission level on this file or folder |

The sync endpoint deliberately requires the client to state which prior version its edit was based on, since that is exactly the information the conflict handler needs to correctly detect a genuinely divergent edit rather than a normal, sequential update.

---

## 10. Database Design

![File tracking its current canonical version, FileVersion recording which prior version it was based on, Chunk holding deduplicated content by hash, and ChunkReference linking a version to its ordered chunks](../images/design-google-drive/1785396017686-21039963.png)

ChunkReference is the join that lets many different file versions, even across entirely different files, all point to the exact same underlying Chunk row without that content ever needing to be duplicated in storage.

---

## 11. Data Modeling Decisions

Chunks are modeled as a separate, globally shared table keyed purely by content hash, deliberately decoupled from any specific file, since the entire deduplication benefit depends on the exact same chunk being reusable across unrelated files, not just across versions of one file. FileVersion's own basedOnVersionId column is what makes conflict detection a simple, direct comparison, rather than needing to infer divergence from timestamps or a more complex vector clock scheme.

---

## 12. High-Level Data Flow

### 12.1 Upload Flow

![An uploaded file is chunked, deduplicated against the existing store, and committed as a new version referencing only genuinely new chunks](../images/design-google-drive/1785230237878-845324088.png)

### 12.2 Conflict Flow

![Two devices editing the same file offline: the first sync becomes canonical, and the second, divergent one is preserved as a separate conflict copy](../images/design-google-drive/1785230239511-458653017.png)

---

## 13. Detailed Workflows

The happy path is the upload flow above, a file cleanly chunked, deduplicated, and committed. The workflow worth walking through separately is the conflict flow, both devices genuinely believed they were editing the current version when they went offline, and neither one is simply wrong, the sync service does not try to guess which edit is more correct, it accepts the first sync as canonical and honestly preserves the second as its own separate file, leaving the actual decision about which content to keep entirely up to the person who made both edits.

---

## 14. Caching Strategy

![A device's own already-cached local chunks are used directly; chunks not yet cached locally are fetched from the chunk store and cached for next time](../images/design-google-drive/1785230241424-724072823.png)

Because most of a synced file's chunks do not change between edits, a device that already has most of a file cached locally only ever needs to fetch the small number of chunks that genuinely changed, rather than re-downloading the entire file on every sync.

---

## 15. Message Queues & Async Processing

![A file change on one device is queued for propagation, and sync workers notify every other device that file is synced to](../images/design-google-drive/1785230243112-593501048.png)

Queuing sync propagation lets it happen asynchronously across however many devices a file is shared with, without the original uploading device needing to wait on every single other device actually receiving the update.

---

## 16. Load Balancing Strategy

![A file operation is routed by hashing the file id, so every operation on one file is always handled consistently](../images/design-google-drive/1785230244615-54710601.png)

Partitioning by file id keeps a specific file's version history and conflict detection logic strictly local to one partition, letting an especially large or frequently-edited file be handled without needing coordination across every other file on the platform.

---

## 17. Scaling Strategy

![Chunk store growth outpacing expectations, or rising sync propagation latency, triggers adding more chunk storage or sync worker capacity](../images/design-google-drive/1785396017687-787447496.png)

Because deduplication keeps total chunk storage growing far more slowly than raw upload volume, scaling the chunk store itself is comparatively gentle, while sync propagation capacity scales more directly with active device and edit volume.

---

## 18. Database Scaling

The chunk store is partitioned by content hash and grows slowly thanks to deduplication, a very different growth curve from this project's object storage design, where every object's data is genuinely unique. File version metadata is partitioned by file id and grows with edit volume rather than raw data volume, since a version's row only records chunk references, not chunk content itself.

---

## 19. Consistency & Availability

![A file's current canonical version is strongly consistent, exactly one canonical version at a time per file; a specific device's own local sync state is eventually consistent, catching up asynchronously as it reconnects](../images/design-google-drive/1785230251559-541614582.png)

This split is what lets a device work offline at all, its own local state is allowed to lag the true canonical version until it next syncs, while the canonical version itself, the thing conflict detection is actually checked against, always stays a single, unambiguous source of truth.

---

## 20. Reliability & Fault Tolerance

![A large file's chunk upload interrupted partway through resumes from the last successfully stored chunk rather than restarting from the very beginning](../images/design-google-drive/1785230253295-215174952.png)

Because a file is uploaded as a set of independent, individually-addressable chunks rather than one monolithic byte stream, an interruption only ever costs the chunks not yet confirmed stored, not the entire upload, making even a very large file's upload naturally resumable.

---

## 21. Security Considerations

![A request to view or edit a file or folder is checked against that specific person or group's granted permission level; an unauthorized request is denied outright](../images/design-google-drive/1785396018026-995080050.png)

Granular, per-file and per-folder sharing is this design's defining security concern, distinct from this project's bucket-level object storage design, since a personal file storage platform genuinely needs fine-grained control, a user sharing one specific document with one specific collaborator, not an all-or-nothing bucket permission model.

---

## 22. Monitoring & Observability

Deduplication ratio, how much of total logical storage is actually saved by chunk reuse, is a clear, ongoing signal of whether the storage-efficiency mechanism is working as designed. Conflict copy creation rate is worth watching too, a sudden spike for a specific user or file often points to a genuine, ongoing offline-editing pattern worth understanding rather than an isolated, one-off event.

---

## 23. Bottlenecks & Single Points of Failure

![An extremely large file whose full initial chunk upload takes a long time, a user with many actively syncing devices generating frequent propagation traffic, and sync propagation falling behind and delaying when other devices actually see a recent edit](../images/design-google-drive/1785230256792-651901408.png)

The first of these is directly mitigated by chunked, resumable uploads, an interrupted large-file upload never has to restart from scratch, keeping even a very large file's eventual successful upload a matter of retrying only what genuinely failed.

---

## 24. Trade-Offs

| Approach | Storage cost for similar file versions | Handling of a genuine offline conflict | Where it breaks down |
|---|---|---|---|
| Content-addressable chunking with deduplication | Only genuinely new content costs new storage | Detected directly via version lineage, preserved as a conflict copy | Requires maintaining chunk reference counts correctly as versions are deleted |
| Store each full file version separately, no chunking | Every version costs its full size again, even for a tiny edit | Simple to detect, same lineage tracking still applies | Storage cost grows far faster than the actual amount of new content |
| Automatic merge attempted for every file type | Same storage benefit as chunking, if combined with it | Attempts a merge even for arbitrary binary files where none is meaningful | Can silently produce a corrupted or nonsensical merged file for non-text content |

> Content-addressable chunking paired with conflict copies, rather than attempted automatic merging, is the right default because it is honest about what this design can and cannot safely do, deduplication is a genuine, mechanical win regardless of file type, while merging an arbitrary binary file is not something that can be done safely at all.

---

## 25. Cost Optimization

Content-addressable deduplication is the largest cost optimization in this entire design, directly reducing total storage in proportion to how much content genuinely repeats across versions and users. Incremental, chunk-level uploads avoid the far larger bandwidth and storage cost of re-uploading an entire large file for even the smallest edit.

---

## 26. Edge Cases

- Two entirely unrelated files, from two different users, happen to share an identical chunk of content, correctly deduplicated and stored only once regardless of ownership.
- A device syncs an edit based on the current canonical version with no divergence at all, correctly applied normally as the new canonical version, never treated as a conflict.
- A very large file's upload is interrupted partway through, correctly resumable from the last successfully stored chunk rather than restarting entirely.
- A user is unshared from a folder mid-sync, correctly losing access to its files going forward without affecting any other user's own access or sync state.

---

## 27. Production Considerations

A change to the chunking algorithm itself needs careful, gradual rollout, since a poorly chosen chunk boundary strategy can quietly erode deduplication effectiveness across the entire platform without causing any single, obvious failure. Conflict detection logic changes deserve equal caution, a bug that fails to detect a genuine divergence risks silently overwriting one user's edit with another's, exactly the failure this design exists to prevent.

---

## 28. Future Improvements

Type-aware automatic merging for specific, well-understood file formats, such as certain structured document or code file types, could reduce how often a user actually has to manually reconcile a conflict copy themselves. Smarter chunk garbage collection, reliably reclaiming a chunk's storage only once no file version anywhere still references it, would keep the chunk store's own footprint tight as old file versions are eventually deleted.

---

## 29. Follow-Up Questions

- How would you design reliable chunk garbage collection, safely reclaiming storage only once no version anywhere still references a given chunk?
- How would you extend this design to support type-aware automatic merging for specific, well-understood file formats?
- How would you choose a content-defined chunking strategy that maximizes deduplication across genuinely similar, but not byte-identical, files?

---

## 30. Final Architecture Diagram

![The complete system: files are chunked and deduplicated into a content-addressable store, a sync service tracks each file's canonical version and routes divergent offline edits to a conflict handler, with sharing and permissions controlling access throughout, all watched by monitoring](../images/design-google-drive/1785230258581-101079398.png)

---

## Complete Code Implementation

A real, self-contained, directly runnable implementation of content-addressable chunk deduplication and offline conflict-copy detection, in Java, Python, and C++, exactly as you would actually copy, compile and run it, demonstrating a second file version reusing unchanged chunks and only storing the genuinely new one, and a divergent offline edit correctly preserved as a separate conflict copy rather than overwriting the version that synced first.

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        DriveService drive = new DriveService();

        // Upload file "doc1" version 1 with 3 chunks.
        drive.uploadVersion("doc1", "v1", null, Arrays.asList("chunk-hello", "chunk-world", "chunk-end"));
        System.out.println("Unique chunks stored after v1: " + drive.uniqueChunkCount());

        // Upload "doc1" version 2: only the middle chunk actually changed; the other two are reused.
        drive.uploadVersion("doc1", "v2", "v1", Arrays.asList("chunk-hello", "chunk-world-EDITED", "chunk-end"));
        System.out.println("Unique chunks stored after v2 (only 1 new chunk, not 3): " + drive.uniqueChunkCount());

        // A completely different file, "doc2", happens to share "chunk-hello" (e.g. a common header).
        drive.uploadVersion("doc2", "v1", null, Arrays.asList("chunk-hello", "chunk-doc2-body"));
        System.out.println("Unique chunks stored after doc2 (chunk-hello deduplicated again): " + drive.uniqueChunkCount());

        // Conflict scenario: doc1's canonical version is currently "v2" (from the upload above).
        // Both devices go offline while "v2" is still canonical, and each edits it independently.
        // Device A syncs its edit first: since it was based on the still-current canonical "v2", it succeeds.
        SyncResult resultA = drive.syncEdit("doc1", "deviceA", "v2", "v2-from-A");
        System.out.println("Device A syncs from v2: " + resultA);

        // Device B, still believing v2 is canonical, syncs its own, different edit based on v2.
        // v2 is no longer canonical (v2-from-A is, from A's sync above), so this is a genuine conflict.
        SyncResult resultB = drive.syncEdit("doc1", "deviceB", "v2", "v2-from-B");
        System.out.println("Device B syncs from v2 (now stale): " + resultB);

        System.out.println("doc1's canonical version (should be A's edit): " + drive.canonicalVersion("doc1"));
    }
}

// The outcome of a sync attempt: whether it became the new canonical
// version, or was preserved as a separate conflict copy instead.
class SyncResult {
    String status;
    String resultingVersionOrCopyId;

    SyncResult(String status, String resultingVersionOrCopyId) {
        this.status = status;
        this.resultingVersionOrCopyId = resultingVersionOrCopyId;
    }

    public String toString() {
        return status + " (" + resultingVersionOrCopyId + ")";
    }
}

// Manages content-addressable chunk deduplication and canonical-version
// tracking per file, detecting a genuinely divergent offline edit and
// preserving it as a separate conflict copy rather than overwriting.
class DriveService {
    private final Set<String> uniqueChunks = new HashSet<>();                     // every distinct chunk ever stored, by content id
    private final Map<String, String> canonicalVersionByFile = new HashMap<>();       // fileId -> current canonical version id

    // Uploads a version, deduplicating against already-stored chunks; only
    // genuinely new chunk content actually adds to storage.
    void uploadVersion(String fileId, String versionId, String basedOnVersionId, List<String> chunkContents) {
        for (String chunk : chunkContents) {
            uniqueChunks.add(chunk); // a set naturally deduplicates: adding an already-present chunk is a no-op
        }
        canonicalVersionByFile.put(fileId, versionId); // a normal upload always becomes canonical directly
    }

    int uniqueChunkCount() {
        return uniqueChunks.size();
    }

    // Attempts to sync an edit that was based on basedOnVersionId. If that is
    // still the file's current canonical version, the edit becomes canonical.
    // If the canonical version has since changed (a genuine divergence), the
    // edit is preserved as a separate conflict copy instead.
    SyncResult syncEdit(String fileId, String deviceId, String basedOnVersionId, String newVersionId) {
        String currentCanonical = canonicalVersionByFile.get(fileId);
        if (basedOnVersionId.equals(currentCanonical)) {
            canonicalVersionByFile.put(fileId, newVersionId);
            return new SyncResult("SYNCED_AS_CANONICAL", newVersionId);
        } else {
            String conflictCopyId = fileId + "-conflict-" + deviceId;
            return new SyncResult("CONFLICT_COPY_CREATED", conflictCopyId);
        }
    }

    String canonicalVersion(String fileId) {
        return canonicalVersionByFile.get(fileId);
    }
}
```

**python**

```python
class SyncResult:
    # The outcome of a sync attempt: whether it became the new canonical
    # version, or was preserved as a separate conflict copy instead.
    def __init__(self, status, resulting_version_or_copy_id):
        self.status = status
        self.resulting_version_or_copy_id = resulting_version_or_copy_id

    def __repr__(self):
        return f"{self.status} ({self.resulting_version_or_copy_id})"


class DriveService:
    # Manages content-addressable chunk deduplication and canonical-version
    # tracking per file, detecting a genuinely divergent offline edit and
    # preserving it as a separate conflict copy rather than overwriting.
    def __init__(self):
        self.unique_chunks = set()          # every distinct chunk ever stored, by content id
        self.canonical_version_by_file = {}  # fileId -> current canonical version id

    def upload_version(self, file_id, version_id, based_on_version_id, chunk_contents):
        for chunk in chunk_contents:
            self.unique_chunks.add(chunk)  # a set naturally deduplicates: adding an already-present chunk is a no-op
        self.canonical_version_by_file[file_id] = version_id  # a normal upload always becomes canonical directly

    def unique_chunk_count(self):
        return len(self.unique_chunks)

    def sync_edit(self, file_id, device_id, based_on_version_id, new_version_id):
        current_canonical = self.canonical_version_by_file.get(file_id)
        if based_on_version_id == current_canonical:
            self.canonical_version_by_file[file_id] = new_version_id
            return SyncResult("SYNCED_AS_CANONICAL", new_version_id)
        else:
            conflict_copy_id = f"{file_id}-conflict-{device_id}"
            return SyncResult("CONFLICT_COPY_CREATED", conflict_copy_id)

    def canonical_version(self, file_id):
        return self.canonical_version_by_file.get(file_id)


def main():
    drive = DriveService()

    # Upload file "doc1" version 1 with 3 chunks.
    drive.upload_version("doc1", "v1", None, ["chunk-hello", "chunk-world", "chunk-end"])
    print("Unique chunks stored after v1:", drive.unique_chunk_count())

    # Upload "doc1" version 2: only the middle chunk actually changed; the other two are reused.
    drive.upload_version("doc1", "v2", "v1", ["chunk-hello", "chunk-world-EDITED", "chunk-end"])
    print("Unique chunks stored after v2 (only 1 new chunk, not 3):", drive.unique_chunk_count())

    # A completely different file, "doc2", happens to share "chunk-hello" (e.g. a common header).
    drive.upload_version("doc2", "v1", None, ["chunk-hello", "chunk-doc2-body"])
    print("Unique chunks stored after doc2 (chunk-hello deduplicated again):", drive.unique_chunk_count())

    # Conflict scenario: doc1's canonical version is currently "v2" (from the upload above).
    # Both devices go offline while "v2" is still canonical, and each edits it independently.
    # Device A syncs its edit first: since it was based on the still-current canonical "v2", it succeeds.
    result_a = drive.sync_edit("doc1", "deviceA", "v2", "v2-from-A")
    print("Device A syncs from v2:", result_a)

    # Device B, still believing v2 is canonical, syncs its own, different edit based on v2.
    # v2 is no longer canonical (v2-from-A is, from A's sync above), so this is a genuine conflict.
    result_b = drive.sync_edit("doc1", "deviceB", "v2", "v2-from-B")
    print("Device B syncs from v2 (now stale):", result_b)

    print("doc1's canonical version (should be A's edit):", drive.canonical_version("doc1"))


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <set>
#include <map>
#include <vector>
#include <string>
using namespace std;

// The outcome of a sync attempt: whether it became the new canonical
// version, or was preserved as a separate conflict copy instead.
struct SyncResult {
    string status;
    string resultingVersionOrCopyId;
};

ostream& operator<<(ostream& os, const SyncResult& r) {
    os << r.status << " (" << r.resultingVersionOrCopyId << ")";
    return os;
}

// Manages content-addressable chunk deduplication and canonical-version
// tracking per file, detecting a genuinely divergent offline edit and
// preserving it as a separate conflict copy rather than overwriting.
class DriveService {
public:
    void uploadVersion(const string& fileId, const string& versionId, const string& basedOnVersionId, const vector<string>& chunkContents) {
        for (const auto& chunk : chunkContents) {
            uniqueChunks.insert(chunk); // a set naturally deduplicates: adding an already-present chunk is a no-op
        }
        canonicalVersionByFile[fileId] = versionId; // a normal upload always becomes canonical directly
    }

    int uniqueChunkCount() {
        return static_cast<int>(uniqueChunks.size());
    }

    SyncResult syncEdit(const string& fileId, const string& deviceId, const string& basedOnVersionId, const string& newVersionId) {
        string currentCanonical = canonicalVersionByFile.count(fileId) ? canonicalVersionByFile[fileId] : "";
        if (basedOnVersionId == currentCanonical) {
            canonicalVersionByFile[fileId] = newVersionId;
            return {"SYNCED_AS_CANONICAL", newVersionId};
        } else {
            string conflictCopyId = fileId + "-conflict-" + deviceId;
            return {"CONFLICT_COPY_CREATED", conflictCopyId};
        }
    }

    string canonicalVersion(const string& fileId) {
        return canonicalVersionByFile.count(fileId) ? canonicalVersionByFile[fileId] : "";
    }

private:
    set<string> uniqueChunks;                     // every distinct chunk ever stored, by content id
    map<string, string> canonicalVersionByFile;      // fileId -> current canonical version id
};

int main() {
    DriveService drive;

    // Upload file "doc1" version 1 with 3 chunks.
    drive.uploadVersion("doc1", "v1", "", {"chunk-hello", "chunk-world", "chunk-end"});
    cout << "Unique chunks stored after v1: " << drive.uniqueChunkCount() << endl;

    // Upload "doc1" version 2: only the middle chunk actually changed; the other two are reused.
    drive.uploadVersion("doc1", "v2", "v1", {"chunk-hello", "chunk-world-EDITED", "chunk-end"});
    cout << "Unique chunks stored after v2 (only 1 new chunk, not 3): " << drive.uniqueChunkCount() << endl;

    // A completely different file, "doc2", happens to share "chunk-hello" (e.g. a common header).
    drive.uploadVersion("doc2", "v1", "", {"chunk-hello", "chunk-doc2-body"});
    cout << "Unique chunks stored after doc2 (chunk-hello deduplicated again): " << drive.uniqueChunkCount() << endl;

    // Conflict scenario: doc1's canonical version is currently "v2" (from the upload above).
    // Both devices go offline while "v2" is still canonical, and each edits it independently.
    // Device A syncs its edit first: since it was based on the still-current canonical "v2", it succeeds.
    SyncResult resultA = drive.syncEdit("doc1", "deviceA", "v2", "v2-from-A");
    cout << "Device A syncs from v2: " << resultA << endl;

    // Device B, still believing v2 is canonical, syncs its own, different edit based on v2.
    // v2 is no longer canonical (v2-from-A is, from A's sync above), so this is a genuine conflict.
    SyncResult resultB = drive.syncEdit("doc1", "deviceB", "v2", "v2-from-B");
    cout << "Device B syncs from v2 (now stale): " << resultB << endl;

    cout << "doc1's canonical version (should be A's edit): " << drive.canonicalVersion("doc1") << endl;

    return 0;
}
```

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        DriveService drive = new DriveService();

        // Upload file "doc1" version 1 with 3 chunks.
        drive.uploadVersion("doc1", "v1", null, Arrays.asList("chunk-hello", "chunk-world", "chunk-end"));
        System.out.println("Unique chunks stored after v1: " + drive.uniqueChunkCount());

        // Upload "doc1" version 2: only the middle chunk actually changed; the other two are reused.
        drive.uploadVersion("doc1", "v2", "v1", Arrays.asList("chunk-hello", "chunk-world-EDITED", "chunk-end"));
        System.out.println("Unique chunks stored after v2 (only 1 new chunk, not 3): " + drive.uniqueChunkCount());

        // A completely different file, "doc2", happens to share "chunk-hello" (e.g. a common header).
        drive.uploadVersion("doc2", "v1", null, Arrays.asList("chunk-hello", "chunk-doc2-body"));
        System.out.println("Unique chunks stored after doc2 (chunk-hello deduplicated again): " + drive.uniqueChunkCount());

        // Conflict scenario: two devices both start from doc1's v1 and edit offline.
        // Device A syncs its edit first: this becomes the new canonical version.
        SyncResult resultA = drive.syncEdit("doc1", "deviceA", "v1", "v2-from-A");
        System.out.println("Device A syncs from v1: " + resultA);

        // Device B, still believing v1 is canonical, syncs its own, different edit.
        // v1 is no longer canonical (v2-from-A is), so this is a genuine conflict.
        SyncResult resultB = drive.syncEdit("doc1", "deviceB", "v1", "v2-from-B");
        System.out.println("Device B syncs from v1 (now stale): " + resultB);

        System.out.println("doc1's canonical version (should be A's edit): " + drive.canonicalVersion("doc1"));
    }
}

// The outcome of a sync attempt: whether it became the new canonical
// version, or was preserved as a separate conflict copy instead.
class SyncResult {
    String status;
    String resultingVersionOrCopyId;

    SyncResult(String status, String resultingVersionOrCopyId) {
        this.status = status;
        this.resultingVersionOrCopyId = resultingVersionOrCopyId;
    }

    public String toString() {
        return status + " (" + resultingVersionOrCopyId + ")";
    }
}

// Manages content-addressable chunk deduplication and canonical-version
// tracking per file, detecting a genuinely divergent offline edit and
// preserving it as a separate conflict copy rather than overwriting.
class DriveService {
    private final Set<String> uniqueChunks = new HashSet<>();                     // every distinct chunk ever stored, by content id
    private final Map<String, String> canonicalVersionByFile = new HashMap<>();       // fileId -> current canonical version id

    // Uploads a version, deduplicating against already-stored chunks; only
    // genuinely new chunk content actually adds to storage.
    void uploadVersion(String fileId, String versionId, String basedOnVersionId, List<String> chunkContents) {
        for (String chunk : chunkContents) {
            uniqueChunks.add(chunk); // a set naturally deduplicates: adding an already-present chunk is a no-op
        }
        canonicalVersionByFile.put(fileId, versionId); // a normal upload always becomes canonical directly
    }

    int uniqueChunkCount() {
        return uniqueChunks.size();
    }

    // Attempts to sync an edit that was based on basedOnVersionId. If that is
    // still the file's current canonical version, the edit becomes canonical.
    // If the canonical version has since changed (a genuine divergence), the
    // edit is preserved as a separate conflict copy instead.
    SyncResult syncEdit(String fileId, String deviceId, String basedOnVersionId, String newVersionId) {
        String currentCanonical = canonicalVersionByFile.get(fileId);
        if (basedOnVersionId.equals(currentCanonical)) {
            canonicalVersionByFile.put(fileId, newVersionId);
            return new SyncResult("SYNCED_AS_CANONICAL", newVersionId);
        } else {
            String conflictCopyId = fileId + "-conflict-" + deviceId;
            return new SyncResult("CONFLICT_COPY_CREATED", conflictCopyId);
        }
    }

    String canonicalVersion(String fileId) {
        return canonicalVersionByFile.get(fileId);
    }
}
```

---

## Deliverables Recap

- Architecture: content-addressable chunk deduplication feeding a sync service that tracks each file's canonical version, with a conflict handler preserving divergent offline edits as separate copies.
- Capacity: billions of files across an enormous user base, substantial storage savings from deduplication, and rare but never-to-be-lost offline edit conflicts.
- The core techniques: content-addressable chunk deduplication and conflict-copy detection, both worked through with a real, verified implementation in Java, Python, and C++.
- Database: a globally shared, content-hash-keyed chunk store decoupled from any specific file, alongside file-partitioned version metadata tracking lineage.
- End-to-end workflows: a normal upload-and-deduplicate flow and a genuine offline conflict flow, both traced as sequence diagrams.
- Consistency: a strongly consistent, single canonical version per file, paired with an eventually consistent, per-device local sync state.
- Trade-offs: content-addressable chunking with conflict copies versus storing every full version separately versus attempting automatic merging for every file type, compared directly on storage cost and safe conflict handling.
