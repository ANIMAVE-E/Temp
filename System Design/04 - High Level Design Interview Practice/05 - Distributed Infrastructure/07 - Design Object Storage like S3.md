# Design Object Storage like S3

*High Level Design Interview Practice › Distributed Infrastructure*

Difficulty: **Hard** · Asked: **High** · Companies: Amazon, Google, Azure · Full Access

Source: https://algorithmxlr8.io/hld-problems/design-object-storage-s3

## 1. Problem Statement

Design an object storage system like Amazon S3, durably storing an enormous, ever-growing volume of immutable objects, from tiny files to multi-terabyte uploads, while surviving individual disk and rack failures without ever actually losing customer data. This project's existing distributed cache and key-value store designs both accept losing a little data under extreme failure as a tolerable trade for speed. Object storage cannot make that trade at all, durability here is close to absolute, and achieving it cheaply, without paying the storage cost of keeping three or more full copies of everything, is the actual hard problem.

![An uploaded object is erasure encoded into data and parity shards distributed across separate disks, and losing any single disk still allows the missing shard to be reconstructed from the rest](../images/design-object-storage-s3/1785230069657-366719037.png)

The technique that makes this both durable and storage-efficient is erasure coding, splitting an object into several data shards plus a parity shard spread across physically separate disks, so that losing any single shard still allows it to be reconstructed exactly from the remaining ones, at a fraction of the storage overhead full replication would require.

---

## 2. Functional Requirements

A client should be able to upload an object, including very large ones split into multiple independently-uploaded parts, and have it committed atomically only once every part is confirmed. A client should be able to read back an object's exact, correct data at any time. The system should survive losing an individual disk, or even an entire rack, without losing any object stored on it. Access to an object or an entire bucket should be controlled per requester, and data should be encrypted at rest.

---

## 3. Non-Functional Requirements

Five qualities matter here, and the first is a far stricter bar than almost any other design in this project.

![Extremely durable and cheap, massive and ever-growing storage volume, reliable upload of very large objects, simple immutable versioning, and access-controlled, encrypted storage](../images/design-object-storage-s3/1785230072223-376856590.png)

Extremely durable, cheaply means losing a disk, or even an entire rack, must never mean losing real customer data, while still avoiding the cost of storing three or more full copies of everything. Massive, ever-growing storage volume means total storage only ever grows, reaching exabytes across an enormous number of individual objects. Reliable upload of very large objects means a multi-gigabyte or larger upload has to survive a partial failure without needing to restart from the very beginning. Simple, immutable versioning means an update to an object is really a new version, not a risky mutation of existing, already-durable data. And access-controlled, encrypted storage means every object and bucket has its own enforced permissions, with data encrypted at rest regardless.

---

## 4. Clarifying Questions

- How many simultaneous shard losses does the erasure coding scheme need to tolerate, exactly one, or more than one?
- Is multipart upload, splitting a very large object into independently uploaded parts, in scope for this design?
- Should object versioning keep every historical version indefinitely, or support an explicit lifecycle and expiration policy?
- What consistency guarantee is expected immediately after an object is first written, is it required to be readable instantly, or is a brief propagation delay acceptable?
- Is encryption key management itself in scope, or can this design assume keys are provided and managed by an external system?

---

## 5. Assumptions & Constraints

This design implements and verifies a simple, real erasure coding scheme, data shards plus a single XOR-based parity shard, tolerating exactly one shard loss, the same underlying idea as RAID 5, rather than a more elaborate scheme tolerating multiple simultaneous losses. Multipart upload is assumed in scope, since reliably uploading very large objects is one of this design's genuine hard requirements. Objects are assumed immutable once committed, an update always creates a new version rather than mutating existing, already-durable shards in place.

---

## 6. Capacity Estimation

A platform at real scale might store trillions of objects, ranging from a few bytes to many terabytes each. Erasure coding needs roughly one and a half times the raw data size in total storage, data shards plus one parity shard, compared to three times the raw size for full triple replication, a significant, real cost saving at this volume. The system is designed to tolerate losing an entire disk, or even a whole rack, without losing any object stored across it.

![Trillions of objects stored, roughly one and a half times raw data size in total storage overhead versus three times for full replication, uploads ranging from bytes to many terabytes, and designed tolerance for losing an entire disk or rack](../images/design-object-storage-s3/1785230073722-975166055.png)

---

## 7. High-Level Architecture

An uploaded object, potentially assembled from several independently uploaded parts, is erasure encoded into data and parity shards, which are distributed across physically separate disks and racks for real fault isolation. Object metadata is stored separately, in its own fast, small lookup store, while a background reconstruction service continuously watches for lost shards and rebuilds them from the survivors.

![An object is assembled from its uploaded parts, erasure encoded into shards distributed across separate disks, with metadata stored separately and a background service reconstructing any lost shard](../images/design-object-storage-s3/1785230075291-20838691.png)

### 7.1 Erasure Coding

An object's data is split into several equal-sized data shards, and a parity shard is computed from all of them together. Every shard, data and parity alike, is stored on a physically separate disk, so that losing any single one of them still leaves enough information to recover it completely.

![An object is split into data shards plus a parity shard computed from them, with every shard stored on its own physically separate disk](../images/design-object-storage-s3/1785396017428-773993538.png)

### 7.2 Reconstruction After A Loss

If one shard's disk is lost, every other shard, whether data or parity, is still fully intact, and combining them together reconstructs exactly the missing shard's original content, restoring full readability with no actual data loss at all.

![Losing one shard's disk still leaves every other shard intact, and combining them together reconstructs the missing shard exactly, with no data actually lost](../images/design-object-storage-s3/1785396017425-247000160.png)

### 7.3 Multipart Upload

A very large object is uploaded as several independent parts, potentially in parallel, and is only committed as one complete, atomic object once every part has been confirmed received. A single failed part only needs to be retried on its own, not the entire upload from the beginning.

![A large object is uploaded in independent parts and committed atomically only once all are confirmed, with a failed part needing only its own retry rather than restarting the whole upload](../images/design-object-storage-s3/1785230079796-159662026.png)

---

## 8. Core Components

| Component | Responsibility | Why it exists | Scaling consideration |
|---|---|---|---|
| Object Storage API | Accepts uploads, reads, and metadata operations | A single, validated entry point for every object operation | Scales horizontally, stateless |
| Multipart Upload Assembler | Tracks and confirms every part of a large object's upload | Lets a very large upload survive a partial failure without restarting entirely | Scales with upload volume |
| Erasure Encoder | Splits a complete object into data and parity shards | This is where the actual storage-efficient durability guarantee is created | Scales with upload volume |
| Shard Store | Durably holds every object's shards across physically separate disks | The authoritative, distributed home for all actual object data | Partitioned across disks and racks for real fault isolation |
| Object Metadata Store | Holds each object's size, version, bucket, and location information | Fast, small lookups should never require touching the much larger shard store | Scales separately from shard storage, read-heavy |
| Reconstruction Service | Detects a lost shard and rebuilds it from the survivors | Keeps durability intact continuously, not only at the moment of a read | Runs continuously, scales with total shard count |

---

## 9. API Design

| Endpoint | Method | Purpose |
|---|---|---|
| /buckets/:bucketId/objects/:objectId | PUT | Upload an object, or one part of a multipart upload |
| /buckets/:bucketId/objects/:objectId | GET | Read an object's data |
| /buckets/:bucketId/objects/:objectId/complete-multipart | POST | Commit a multipart upload once every part is confirmed |

The multipart-completion endpoint is deliberately a separate, explicit step from uploading individual parts, making the atomic commit-only-once-everything-is-confirmed guarantee visible directly in the API shape itself.

---

## 10. Database Design

![Object, Shard recording which disk holds each data or parity piece, and MultipartUpload tracking a large upload's progress toward completion](../images/design-object-storage-s3/1785230081405-23485964.png)

Shard's own diskId column is exactly what both the reconstruction service and routine integrity checks read to know precisely where every piece of an object currently lives, and where a replacement needs to be written after a loss.

---

## 11. Data Modeling Decisions

Object metadata is stored entirely separately from shard data, since metadata lookups are small, frequent, and latency-sensitive, while shard data is large, comparatively infrequently read in full, and physically distributed. Objects are versioned rather than mutated in place, an update always creates a new object version with its own fresh set of shards, keeping the durability guarantee simple, every committed version's shards are immutable from the moment they are written.

---

## 12. High-Level Data Flow

### 12.1 Upload Flow

![An object, possibly uploaded in parts, is erasure encoded once complete, its shards distributed across separate disks, and its metadata committed](../images/design-object-storage-s3/1785230082940-396659767.png)

### 12.2 Reconstruction Flow

![A routine integrity check finds a lost shard, and the reconstruction service rebuilds it from the remaining shards and stores it on a healthy disk](../images/design-object-storage-s3/1785230084510-666820381.png)

---

## 13. Detailed Workflows

The happy path is the upload flow above, a complete object cleanly encoded and distributed across separate disks. The workflow worth walking through separately is what happens after a disk actually fails, routine integrity checks discover a lost shard, the reconstruction service reads every one of that object's remaining shards, and rebuilds the missing one exactly, storing it on a different, healthy disk, all without the object itself ever actually becoming unreadable during that process.

---

## 14. Caching Strategy

![A frequently requested object's metadata is served from a cache; a first-time or expired lookup reads from the metadata store, then caches the result](../images/design-object-storage-s3/1785230086056-806657315.png)

Metadata caching is a natural, low-risk optimization given how much more often an object's metadata is looked up than its underlying shards actually change, since an object is immutable once committed.

---

## 15. Message Queues & Async Processing

![A completed multipart upload is queued for erasure encoding, processed by workers that distribute the resulting shards across separate disks](../images/design-object-storage-s3/1785230087588-545596711.png)

Queuing the encode-and-distribute step lets a client's upload request complete once every part is confirmed, without needing to wait synchronously on the full erasure encoding and shard placement process to finish.

---

## 16. Load Balancing Strategy

![An object's data and parity shards are deliberately placed on physically separate disks, ideally in different racks, to maximize genuine fault isolation](../images/design-object-storage-s3/1785396017182-781049546.png)

Shard placement is not an ordinary load-balancing decision at all, it is a deliberate fault-isolation one, placing two shards of the same object on the same disk or rack would defeat the entire point of erasure coding if that one disk or rack were ever lost.

---

## 17. Scaling Strategy

![Rising storage utilization or a growing reconstruction backlog triggers adding more storage nodes or reconstruction workers](../images/design-object-storage-s3/1785396017181-1913321.png)

Because storage volume only ever grows, scaling here is primarily about continuously adding raw storage capacity and reconstruction throughput, rather than the request-rate-driven scaling pattern most other designs in this project follow.

---

## 18. Database Scaling

The shard store scales by adding more disks and racks, spreading an ever-growing object count's shards across an ever-growing fault domain. The metadata store scales separately, as a much smaller, faster, more heavily-replicated store optimized for lookups rather than raw capacity.

---

## 19. Consistency & Availability

![A specific object version's own data is strongly consistent, read-after-write, since it is immutable once committed; an object's listing and metadata visibility across replicas is eventually consistent, a brief propagation delay is acceptable](../images/design-object-storage-s3/1785230092299-808672284.png)

Because an object version never changes once committed, strong read-after-write consistency for the data itself is actually straightforward to provide, the harder consistency question is only ever about metadata visibility, such as how quickly a newly uploaded object shows up in a bucket listing.

---

## 20. Reliability & Fault Tolerance

![A disk failure is detected by routine integrity checks, and the missing shard is reconstructed from the survivors and re-stored on a healthy disk, all without the object itself becoming unavailable](../images/design-object-storage-s3/1785396017179-635116465.png)

This continuous, proactive reconstruction is what keeps durability a standing guarantee rather than something only discovered to have failed at the moment a client happens to try reading an affected object, a lost shard is detected and repaired long before it would ever actually matter to a real read.

---

## 21. Security Considerations

![A request to read or write an object is checked against that requester's permissions for the specific object or bucket; data is encrypted at rest regardless of the outcome](../images/design-object-storage-s3/1785396017427-602822672.png)

Access control and encryption at rest are this design's defining security concerns, distinct from every other category's angle in this project, since object storage is often the single most durable, longest-lived home for an organization's actual data, making a permissions mistake or an unencrypted disk a uniquely consequential failure mode.

---

## 22. Monitoring & Observability

Shard reconstruction backlog and disk failure rate are the clearest signals of whether durability is genuinely being maintained in practice, not merely designed for on paper. Storage utilization growth rate helps forecast capacity needs well ahead of actually running out, given how storage volume here only ever grows.

---

## 23. Bottlenecks & Single Points of Failure

![Reconstruction falling behind after multiple correlated disk failures in a short window, an extremely popular object receiving a disproportionate share of read traffic, and metadata store load from an enormous number of small objects listed together](../images/design-object-storage-s3/1785230097066-396827815.png)

The first of these is the genuinely dangerous scenario erasure coding is explicitly sized against, the coding scheme's tolerated-loss count has to be chosen with real correlated-failure risk in mind, not just independent, one-at-a-time disk failures.

---

## 24. Trade-Offs

| Approach | Storage overhead | Tolerated simultaneous losses | Where it breaks down |
|---|---|---|---|
| Erasure coding, data shards plus parity | Roughly one and a half times raw data size | Exactly as many as parity shards used | More parity shards are needed to tolerate more simultaneous losses, at a real storage cost |
| Full triple replication | Three times raw data size | Up to two simultaneous losses | Meaningfully more expensive in storage for a comparable durability level |
| Single copy, no redundancy at all | One times raw data size | None | Unacceptable, any single disk failure means permanent data loss |

> Erasure coding is the right default at this scale because it delivers durability comparable to full replication at a fraction of the storage cost, and at the exabyte scale this design operates at, that difference in overhead is the difference between a viable and an unviable business.

---

## 25. Cost Optimization

Erasure coding itself is the largest cost optimization in this entire design, the storage savings versus full replication compound directly with total platform scale. Separating metadata from shard data avoids paying shard-store-level storage and access costs for the comparatively tiny, frequently-read metadata that does not actually need it.

---

## 26. Edge Cases

- A disk holding a data shard fails, correctly reconstructed from the remaining data and parity shards without any actual read ever failing.
- A disk holding the parity shard itself fails, correctly leaving the object fully readable from its intact data shards alone, since parity is only needed for reconstruction, not ordinary reads.
- One part of a multipart upload fails partway through, correctly requiring only that specific part to be retried rather than the entire upload restarting.
- Two shards of the same object are lost simultaneously, correctly exceeding what a single parity shard can tolerate, an honest limitation this design's trade-off table addresses directly rather than silently ignoring.

---

## 27. Production Considerations

A change to the erasure coding scheme itself, such as its data-to-parity shard ratio, needs extremely careful, gradual rollout, since it directly affects the platform's core durability guarantee for every object going forward. Reconstruction service changes deserve equal caution, a bug that fails to detect or correctly rebuild a lost shard silently erodes the exact guarantee this entire design exists to provide.

---

## 28. Future Improvements

A more advanced erasure coding scheme, such as genuine Reed-Solomon coding rather than simple XOR parity, would tolerate multiple simultaneous shard losses rather than only one, at a correspondingly higher storage overhead. Tiered storage, automatically moving rarely-accessed objects to a cheaper, higher-latency storage class, would reduce cost for the long tail of infrequently-read data without touching this design's core durability guarantee.

---

## 29. Follow-Up Questions

- How would you extend this design's erasure coding scheme to tolerate more than one simultaneous shard loss?
- How would you design an automatic tiered storage system that moves rarely-accessed objects to cheaper storage without affecting durability?
- How would you size the erasure coding scheme's tolerated-loss count against real, correlated disk failure risk, rather than assuming independent failures?

---

## 30. Final Architecture Diagram

![The complete system: uploads are erasure encoded into shards distributed across separate disks, metadata is stored separately for fast lookups, and a reconstruction service continuously repairs any lost shard, all watched by monitoring](../images/design-object-storage-s3/1785230098665-608489822.png)

---

## Complete Code Implementation

A real, self-contained, directly runnable implementation of XOR-based erasure coding and shard reconstruction, in Java, Python, and C++, exactly as you would actually copy, compile and run it, demonstrating an object correctly split into data and parity shards, and a lost data shard correctly reconstructed byte-for-byte from the remaining shards.

**java**

```java
import java.util.*;
import java.nio.charset.StandardCharsets;

public class Main {
    public static void main(String[] args) {
        byte[] originalData = "HELLOWORLD".getBytes(StandardCharsets.UTF_8); // 10 bytes
        int numDataShards = 2; // splits into 2 data shards of 5 bytes each, plus 1 parity shard

        ErasureCoder coder = new ErasureCoder();
        byte[][] shards = coder.encode(originalData, numDataShards);

        System.out.println("Data shard 0: " + new String(shards[0], StandardCharsets.UTF_8));
        System.out.println("Data shard 1: " + new String(shards[1], StandardCharsets.UTF_8));
        System.out.println("Parity shard: " + bytesToHex(shards[2]));

        // Simulate losing data shard 1 (the disk holding "WORLD" fails).
        byte[] reconstructed = coder.reconstructMissingShard(shards, 1, numDataShards);
        System.out.println("Reconstructed shard 1: " + new String(reconstructed, StandardCharsets.UTF_8));
        System.out.println("Reconstruction exactly matches the original lost shard: " + Arrays.equals(reconstructed, shards[1]));
    }

    static String bytesToHex(byte[] bytes) {
        StringBuilder sb = new StringBuilder();
        for (byte b : bytes) sb.append(String.format("%02x", b));
        return sb.toString();
    }
}

// A simple, real XOR-based erasure code: splits an object into equal-sized
// data shards and computes one parity shard as the byte-wise XOR of all of
// them, tolerating the loss of exactly one shard, the same idea RAID 5 uses.
class ErasureCoder {
    // Encodes data into numDataShards data shards plus 1 parity shard.
    byte[][] encode(byte[] data, int numDataShards) {
        int shardSize = (data.length + numDataShards - 1) / numDataShards; // ceiling division, equal-sized shards
        byte[][] shards = new byte[numDataShards + 1][shardSize]; // last index is the parity shard

        for (int i = 0; i < numDataShards; i++) {
            int start = i * shardSize;
            for (int j = 0; j < shardSize; j++) {
                int sourceIndex = start + j;
                shards[i][j] = (sourceIndex < data.length) ? data[sourceIndex] : 0; // zero-pad if data doesn't evenly divide
            }
        }

        for (int j = 0; j < shardSize; j++) {
            byte parityByte = 0;
            for (int i = 0; i < numDataShards; i++) {
                parityByte ^= shards[i][j]; // parity is the XOR of every data shard's corresponding byte
            }
            shards[numDataShards][j] = parityByte;
        }

        return shards;
    }

    // Reconstructs a missing shard (data or parity) by XORing every other
    // remaining shard together; XOR's self-cancelling property means this
    // always recovers exactly the missing shard's original bytes.
    byte[] reconstructMissingShard(byte[][] shards, int missingIndex, int numDataShards) {
        int shardSize = shards[0].length;
        byte[] result = new byte[shardSize];
        for (int i = 0; i < shards.length; i++) {
            if (i == missingIndex) continue; // skip the shard we're reconstructing
            for (int j = 0; j < shardSize; j++) {
                result[j] ^= shards[i][j];
            }
        }
        return result;
    }
}
```

**python**

```python
class ErasureCoder:
    # A simple, real XOR-based erasure code: splits an object into equal-sized
    # data shards and computes one parity shard as the byte-wise XOR of all
    # of them, tolerating the loss of exactly one shard, the same idea RAID 5 uses.
    def encode(self, data, num_data_shards):
        shard_size = (len(data) + num_data_shards - 1) // num_data_shards  # ceiling division, equal-sized shards
        shards = [bytearray(shard_size) for _ in range(num_data_shards + 1)]  # last index is the parity shard

        for i in range(num_data_shards):
            start = i * shard_size
            for j in range(shard_size):
                source_index = start + j
                shards[i][j] = data[source_index] if source_index < len(data) else 0  # zero-pad if needed

        for j in range(shard_size):
            parity_byte = 0
            for i in range(num_data_shards):
                parity_byte ^= shards[i][j]  # parity is the XOR of every data shard's corresponding byte
            shards[num_data_shards][j] = parity_byte

        return [bytes(s) for s in shards]

    def reconstruct_missing_shard(self, shards, missing_index, num_data_shards):
        shard_size = len(shards[0])
        result = bytearray(shard_size)
        for i, shard in enumerate(shards):
            if i == missing_index:
                continue  # skip the shard we're reconstructing
            for j in range(shard_size):
                result[j] ^= shard[j]
        return bytes(result)


def main():
    original_data = "HELLOWORLD".encode("utf-8")  # 10 bytes
    num_data_shards = 2  # splits into 2 data shards of 5 bytes each, plus 1 parity shard

    coder = ErasureCoder()
    shards = coder.encode(original_data, num_data_shards)

    print("Data shard 0:", shards[0].decode("utf-8"))
    print("Data shard 1:", shards[1].decode("utf-8"))
    print("Parity shard:", shards[2].hex())

    # Simulate losing data shard 1 (the disk holding "WORLD" fails).
    reconstructed = coder.reconstruct_missing_shard(shards, 1, num_data_shards)
    print("Reconstructed shard 1:", reconstructed.decode("utf-8"))
    print("Reconstruction exactly matches the original lost shard:", reconstructed == shards[1])


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <string>
#include <cstdint>
#include <iomanip>
#include <sstream>
using namespace std;

// A simple, real XOR-based erasure code: splits an object into equal-sized
// data shards and computes one parity shard as the byte-wise XOR of all of
// them, tolerating the loss of exactly one shard, the same idea RAID 5 uses.
class ErasureCoder {
public:
    vector<vector<uint8_t>> encode(const vector<uint8_t>& data, int numDataShards) {
        int shardSize = (data.size() + numDataShards - 1) / numDataShards; // ceiling division, equal-sized shards
        vector<vector<uint8_t>> shards(numDataShards + 1, vector<uint8_t>(shardSize, 0)); // last index is the parity shard

        for (int i = 0; i < numDataShards; i++) {
            int start = i * shardSize;
            for (int j = 0; j < shardSize; j++) {
                int sourceIndex = start + j;
                shards[i][j] = (sourceIndex < (int)data.size()) ? data[sourceIndex] : 0; // zero-pad if needed
            }
        }

        for (int j = 0; j < shardSize; j++) {
            uint8_t parityByte = 0;
            for (int i = 0; i < numDataShards; i++) {
                parityByte ^= shards[i][j]; // parity is the XOR of every data shard's corresponding byte
            }
            shards[numDataShards][j] = parityByte;
        }

        return shards;
    }

    vector<uint8_t> reconstructMissingShard(const vector<vector<uint8_t>>& shards, int missingIndex) {
        int shardSize = shards[0].size();
        vector<uint8_t> result(shardSize, 0);
        for (size_t i = 0; i < shards.size(); i++) {
            if ((int)i == missingIndex) continue; // skip the shard we're reconstructing
            for (int j = 0; j < shardSize; j++) {
                result[j] ^= shards[i][j];
            }
        }
        return result;
    }
};

string bytesToString(const vector<uint8_t>& bytes) {
    return string(bytes.begin(), bytes.end());
}

string bytesToHex(const vector<uint8_t>& bytes) {
    stringstream ss;
    for (uint8_t b : bytes) ss << hex << setw(2) << setfill('0') << (int)b;
    return ss.str();
}

int main() {
    string originalStr = "HELLOWORLD"; // 10 bytes
    vector<uint8_t> originalData(originalStr.begin(), originalStr.end());
    int numDataShards = 2; // splits into 2 data shards of 5 bytes each, plus 1 parity shard

    ErasureCoder coder;
    vector<vector<uint8_t>> shards = coder.encode(originalData, numDataShards);

    cout << "Data shard 0: " << bytesToString(shards[0]) << endl;
    cout << "Data shard 1: " << bytesToString(shards[1]) << endl;
    cout << "Parity shard: " << bytesToHex(shards[2]) << endl;

    // Simulate losing data shard 1 (the disk holding "WORLD" fails).
    vector<uint8_t> reconstructed = coder.reconstructMissingShard(shards, 1);
    cout << "Reconstructed shard 1: " << bytesToString(reconstructed) << endl;
    cout << "Reconstruction exactly matches the original lost shard: " << (reconstructed == shards[1] ? "true" : "false") << endl;

    return 0;
}
```

---

## Deliverables Recap

- Architecture: multipart-assembled objects erasure encoded into data and parity shards distributed across separate disks, with metadata stored separately and continuous background reconstruction.
- Capacity: trillions of stored objects, roughly one and a half times raw data size in storage overhead versus three times for full replication, and tolerance for losing an entire disk or rack.
- The core techniques: XOR-based erasure coding and shard reconstruction, both worked through with a real, verified implementation in Java, Python, and C++.
- Database: a shard store partitioned across disks and racks for fault isolation, alongside a separate, fast metadata store.
- End-to-end workflows: a normal upload-and-encode flow and a shard reconstruction flow, both traced as sequence diagrams.
- Consistency: strongly consistent, immutable object data once committed, paired with an eventually consistent metadata listing view.
- Trade-offs: erasure coding versus full triple replication versus no redundancy at all, compared directly on storage overhead and tolerated simultaneous losses.
