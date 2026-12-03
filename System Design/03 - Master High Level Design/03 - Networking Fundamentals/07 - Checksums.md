# Checksums

*Master High Level Design › Networking Fundamentals*

Source: https://algorithmxlr8.io/hld/checksums

You upload a two gigabyte video file to cloud storage. The upload completes, the server reports success. But somewhere in transit, a few bytes got flipped, a cosmic ray hit a memory cell, a network cable had a momentary glitch, a disk sector degraded slightly. The file is now silently broken. The server does not know. You do not know. Nobody finds out until someone actually tries to play it and it crashes.

![Without a checksum, silently corrupted data looks identical to correct data until something finally tries to use it and fails](../images/checksums/1785396027099-61932449.png)

This is exactly what checksums exist to catch. This topic covers what a checksum actually is, why data corrupts more often than most engineers assume, the major checksum algorithms and when to use each, where checksums show up throughout real system design, from file uploads to database replication to message queues, and their genuine, honest limitations.

---

## 1. What Is a Checksum

![Even a single flipped bit produces a completely different, unpredictable checksum](../images/checksums/1785273797709-498071155.png)

A checksum is a small, fixed-size value computed from a block of data using a mathematical algorithm, acting as a fingerprint of that exact data. The core property that makes it useful is that even a tiny change, a single flipped bit, produces a completely different, unpredictable checksum, there is no such thing as a small change producing a similarly small change in the output.

This unpredictability is deliberate, not incidental, a checksum that changed only slightly for a slightly different input would be far less useful for detecting corruption, since a corrupted file could then still look suspiciously close to the correct one.

---

## 2. How Checksum Verification Actually Works

![The same basic flow applies whether you are transferring a file, storing it on disk, or replicating it between database nodes](../images/checksums/1785273799274-392103935.png)

The process is identical everywhere it is used. The sender computes a checksum from the original data and attaches it. The receiver, whether that means after a network transfer, after reading from disk, or after replication, independently recomputes the checksum from whatever data it actually received, and compares the two. A match means the data is trusted, a mismatch means it is rejected, re-fetched, or retried.

Crucially, the checksum itself stays small, typically 4 to 64 bytes, regardless of how large the underlying data is. You are never comparing the data byte by byte, only two tiny fingerprints against each other.

---

## 3. Why Data Actually Gets Corrupted

![Corruption is not exotic, it comes from a small set of ordinary, well understood causes](../images/checksums/1785273800958-866839978.png)

It helps to understand why corruption happens at all, since it is more common than most engineers assume. Hardware issues can corrupt data while it is being stored, read, or transferred. Bit rot describes disk sectors slowly degrading over years, silently flipping bits with no warning. Network errors introduce corruption during transfer itself, a packet arriving with a handful of bits different from what was actually sent.

> At small scale, these are rare events. At the scale of billions of files, petabytes of storage, and millions of network transfers per second, corruption happens constantly, as an ordinary background rate, not a freak occurrence.

---

## 4. Checksum Algorithms

![The right algorithm depends entirely on whether you need to catch accidents or defend against a deliberate attacker](../images/checksums/1785273802623-426904658.png)

Not all checksums are created equal, the right choice depends on whether you need raw speed or genuine security.

Getting this choice wrong in either direction has a real cost, using an unnecessarily slow, cryptographic algorithm where speed genuinely matters wastes CPU at scale, while using a fast but insecure algorithm where an attacker is part of the real threat model leaves a genuine, exploitable gap.

| Algorithm | Output Size | Best For | Not For |
|---|---|---|---|
| CRC32 | 32 bits, 4 bytes | Detecting accidental corruption in network packets, file transfers, disk sectors, built into TCP/IP, Ethernet, ZIP, PNG | Security, an attacker can deliberately craft data producing the same CRC32 |
| MD5 | 128 bits, 16 bytes | Legacy, non-security checksums needing more collision resistance than CRC32 | Security of any kind, cryptographically broken since 2004, attackers can generate real collisions |
| SHA-256 | 256 bits, 32 bytes | Security-sensitive verification, software downloads, digital signatures, API payload integrity | Nothing in particular, the main cost is being noticeably slower than CRC32 |

Newer options fill a middle ground, xxHash is an extremely fast non-cryptographic hash used purely when raw speed matters and no attacker needs to be defended against, while BLAKE3 is a modern cryptographic hash nearly as fast as CRC32 while still remaining genuinely secure.

> Rule of thumb: use CRC32 when you only need to detect accidental corruption, and use SHA-256, or BLAKE3 where performance genuinely matters, when you need real protection against a deliberate attacker.

---

## 5. Checksums for File Uploads

![The client computes its own checksum before uploading, and the server independently verifies it matches before accepting the file at all](../images/checksums/1785273804134-373326294.png)

When a client uploads a file, the server computes a checksum and stores it alongside the file. When the file is later downloaded, the receiver recomputes the checksum and compares it against the stored value, catching any corruption that happened anywhere in between.

> Amazon S3 requires clients to send an MD5 checksum of the request body in the Content-MD5 header. If the checksum S3 computes on its own end does not match, the upload is rejected outright, rather than silently accepting corrupted data.

---

## 6. Checksums for Database Replication: Merkle Trees

In a distributed database, data is replicated across multiple nodes. Confirming a replica is a genuinely exact copy of the primary by comparing every row directly is far too slow at real scale. Instead, nodes exchange checksums, only transferring and comparing where a mismatch is actually found, dramatically more efficient than comparing everything.

![Comparing checksums from the root downward narrows a mismatch down to the exact corrupted chunk without ever touching most of the data](../images/checksums/1785273805839-450773508.png)

When there are millions of rows spread across replicas, even exchanging one checksum per row is expensive. Merkle trees solve this by building a tree of checksums, where every leaf is a checksum of one chunk of data, and every parent is a checksum of its own children's checksums combined.

- Compare the two replicas' root hashes first, a match means everything is in sync, confirmed in a single comparison
- If the roots mismatch, compare the left and right child hashes, whichever side matches needs no further attention at all
- Go one level deeper only on the side that actually mismatched, repeating the same comparison recursively
- Eventually arrive at the exact corrupted leaf chunk, having skipped comparing every chunk on the matching side entirely

> The result: finding the corrupted chunk in roughly log base 2 of N comparisons, not N. DynamoDB, Cassandra, and HDFS all use Merkle trees specifically to detect and repair replica divergence without ever comparing every single piece of data directly.

The example below builds exactly this kind of tree for two replicas holding four chunks each, one of them silently corrupted, and walks the same root-then-narrow-down comparison described above, correctly identifying the single corrupted chunk while never even comparing the two chunks on the matching side individually.

**java**

```java
public class Main {
    static final long MOD = 1_000_000_007L;

    public static void main(String[] args) {
        String[] replica1 = {"chunk-A-original", "chunk-B-original", "chunk-C-original", "chunk-D-original"};
        String[] replica2 = {"chunk-A-original", "chunk-B-original", "chunk-C-CORRUPTED", "chunk-D-original"};

        long[] h1 = buildLeafHashes(replica1);
        long[] h2 = buildLeafHashes(replica2);

        long ab1 = hashCombine(h1[0], h1[1]);
        long cd1 = hashCombine(h1[2], h1[3]);
        long root1 = hashCombine(ab1, cd1);

        long ab2 = hashCombine(h2[0], h2[1]);
        long cd2 = hashCombine(h2[2], h2[3]);
        long root2 = hashCombine(ab2, cd2);

        if (root1 == root2) {
            System.out.println("Root hashes match, replicas are fully in sync");
            return;
        }
        System.out.println("Root hashes mismatch, comparing subtrees");

        if (ab1 == ab2) {
            System.out.println("Left subtree (A, B) matches, skipped entirely, no need to check A or B individually");
        }
        if (cd1 != cd2) {
            System.out.println("Right subtree (C, D) mismatches, descending only into this side");
            if (h1[2] != h2[2]) {
                System.out.println("Chunk C is corrupted");
            }
            if (h1[3] == h2[3]) {
                System.out.println("Chunk D matches, confirmed fine");
            }
        }
    }

    static long[] buildLeafHashes(String[] chunks) {
        long[] hashes = new long[chunks.length];
        for (int i = 0; i < chunks.length; i++) {
            hashes[i] = djb2Hash(chunks[i]);
        }
        return hashes;
    }

    static long djb2Hash(String s) {
        long hash = 5381;
        for (int i = 0; i < s.length(); i++) {
            hash = ((hash * 33) + s.charAt(i)) % MOD;
        }
        return hash;
    }

    static long hashCombine(long left, long right) {
        return djb2Hash(left + "|" + right);
    }
}
```

**python**

```python
MOD = 1_000_000_007


def djb2_hash(s):
    hash_value = 5381
    for ch in s:
        hash_value = ((hash_value * 33) + ord(ch)) % MOD
    return hash_value


def hash_combine(left, right):
    return djb2_hash(f"{left}|{right}")


def build_leaf_hashes(chunks):
    return [djb2_hash(chunk) for chunk in chunks]


def main():
    replica1 = ["chunk-A-original", "chunk-B-original", "chunk-C-original", "chunk-D-original"]
    replica2 = ["chunk-A-original", "chunk-B-original", "chunk-C-CORRUPTED", "chunk-D-original"]

    h1 = build_leaf_hashes(replica1)
    h2 = build_leaf_hashes(replica2)

    ab1 = hash_combine(h1[0], h1[1])
    cd1 = hash_combine(h1[2], h1[3])
    root1 = hash_combine(ab1, cd1)

    ab2 = hash_combine(h2[0], h2[1])
    cd2 = hash_combine(h2[2], h2[3])
    root2 = hash_combine(ab2, cd2)

    if root1 == root2:
        print("Root hashes match, replicas are fully in sync")
        return
    print("Root hashes mismatch, comparing subtrees")

    if ab1 == ab2:
        print("Left subtree (A, B) matches, skipped entirely, no need to check A or B individually")
    if cd1 != cd2:
        print("Right subtree (C, D) mismatches, descending only into this side")
        if h1[2] != h2[2]:
            print("Chunk C is corrupted")
        if h1[3] == h2[3]:
            print("Chunk D matches, confirmed fine")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

const long long MOD = 1000000007LL;

long long djb2Hash(const string& s) {
    long long hash = 5381;
    for (char c : s) {
        hash = ((hash * 33) + static_cast<unsigned char>(c)) % MOD;
    }
    return hash;
}

long long hashCombine(long long left, long long right) {
    return djb2Hash(to_string(left) + "|" + to_string(right));
}

vector<long long> buildLeafHashes(const vector<string>& chunks) {
    vector<long long> hashes;
    for (const auto& chunk : chunks) {
        hashes.push_back(djb2Hash(chunk));
    }
    return hashes;
}

int main() {
    vector<string> replica1 = {"chunk-A-original", "chunk-B-original", "chunk-C-original", "chunk-D-original"};
    vector<string> replica2 = {"chunk-A-original", "chunk-B-original", "chunk-C-CORRUPTED", "chunk-D-original"};

    vector<long long> h1 = buildLeafHashes(replica1);
    vector<long long> h2 = buildLeafHashes(replica2);

    long long ab1 = hashCombine(h1[0], h1[1]);
    long long cd1 = hashCombine(h1[2], h1[3]);
    long long root1 = hashCombine(ab1, cd1);

    long long ab2 = hashCombine(h2[0], h2[1]);
    long long cd2 = hashCombine(h2[2], h2[3]);
    long long root2 = hashCombine(ab2, cd2);

    if (root1 == root2) {
        cout << "Root hashes match, replicas are fully in sync" << endl;
        return 0;
    }
    cout << "Root hashes mismatch, comparing subtrees" << endl;

    if (ab1 == ab2) {
        cout << "Left subtree (A, B) matches, skipped entirely, no need to check A or B individually" << endl;
    }
    if (cd1 != cd2) {
        cout << "Right subtree (C, D) mismatches, descending only into this side" << endl;
        if (h1[2] != h2[2]) {
            cout << "Chunk C is corrupted" << endl;
        }
        if (h1[3] == h2[3]) {
            cout << "Chunk D matches, confirmed fine" << endl;
        }
    }

    return 0;
}
```

---

## 7. Checksums for Database Pages on Disk

![Storing a checksum alongside every page written to disk catches silent corruption the moment that page is next read](../images/checksums/1785396027281-917129858.png)

Databases store a checksum alongside each page of data on disk. Every time a page is read back, the database recomputes the checksum and compares it to the stored value before trusting the contents at all.

> PostgreSQL stores a CRC32 checksum for every 8KB data page. ZFS goes further, computing SHA-256 checksums for every block and storing them in a completely separate part of the disk, so even if the sector holding the actual data goes bad, the checksum protecting it survives independently.

---

## 8. Checksums for Message Queues

![A checksum travels with every message, letting the consumer independently confirm the payload was never corrupted in transit](../images/checksums/1785273809207-341288627.png)

In message queue systems such as Kafka, the producer generates a message and attaches a checksum before sending it to the queue, a fingerprint of that exact payload. When the consumer receives the message, it recomputes the checksum from the payload it actually received and compares it. A match means the message is processed normally, a mismatch means it is assumed corrupted, discarded, and a retry or retransmission is requested instead.

---

## 9. Checksums for API Payload Integrity

![A checksum travelling alongside a request lets the server independently confirm nothing was altered by anything in between](../images/checksums/1785273810824-530319388.png)

In distributed systems, services call each other constantly over HTTP, often through proxies, load balancers, or other intermediaries that could, in theory, alter a request in transit. A checksum header closes that gap. When a client sends a payment request, it calculates a checksum from the request body and includes it in the request headers. The server recomputes that same checksum from the request body it actually received and compares the two, processing the payment only if they match, and rejecting it as tampered otherwise.

---

## 10. Checksum vs Hash vs Encryption

![Three genuinely different tools, easily confused, each solving a different problem](../images/checksums/1785273812618-826521756.png)

These three are frequently confused, but they solve entirely different problems. A checksum, like CRC32, is fast, produces a small output, and is optimized purely for detecting accidental corruption, it is not designed to resist a deliberate attacker at all. A cryptographic hash, like SHA-256, detects both accidental corruption and deliberate tampering, is one-way, and is collision resistant. Encryption, like AES-256, protects confidentiality entirely, hiding what the data actually is, and unlike the other two, is deliberately reversible with the correct key.

> A checksum tells you if data changed. Encryption hides what the data is. A cryptographic hash does both, tells you if it changed and resists deliberate manipulation. In practice, TLS uses all three at once: SHA-256 for integrity, AES for encryption, and checksums for packet-level verification.

---

## 11. Limitations of Checksums

![A checksum can tell you something broke, it can never tell you exactly what changed or repair it automatically](../images/checksums/1785396027098-929033001.png)

Checksums are powerful, but not magic, worth knowing their real limits. A checksum tells you data is corrupted, it does not tell you what changed or fix it, self-correction requires a genuinely different tool, error-correcting codes like Reed-Solomon, which trade extra storage for the ability to reconstruct lost data automatically.

Two different inputs can, in principle, produce the same checksum, called a collision. CRC32's 32-bit output space has only around four billion possible values, and with enough data, collisions become a real, if rare, possibility, part of why CRC32 is never appropriate where security genuinely matters.

![Storing a checksum in the exact same failure domain as the data it protects defeats much of its own purpose](../images/checksums/1785396027281-539771479.png)

If a checksum is stored in the same disk sector as the data it protects, a single bad sector can corrupt both the data and its own verification value together, silently defeating the entire point. The safer practice, exactly what ZFS does, is storing checksums entirely separately from the data they protect.

Finally, by the time a mismatch is detected, the underlying data is already wrong, a checksum only ever detects this after the fact. The actual response to a mismatch has to be decided in advance: fetch a known-good copy from a replica, retry the original transfer, or restore from backup, the checksum itself is only the alarm, never the fix.

A system with checksums everywhere but no defined recovery path for a mismatch has, in practice, only built a very reliable way to notice a problem it still has no plan for actually solving.

---

## 12. A Common Mistake: Using MD5 for Security

![MD5 remains fine for accidental-corruption checks, but has been cryptographically broken for security purposes since 2004](../images/checksums/1785273817804-540379824.png)

MD5 is still perfectly adequate for catching accidental corruption, but it has been cryptographically broken since 2004, an attacker can deliberately construct a malicious file that produces the exact same MD5 as a legitimate one. Verifying a downloaded software installer against only an MD5 hash provides real protection against a corrupted download, but essentially none against a deliberately swapped, malicious one.

> **The Simple Fix**
> 
> Use SHA-256 as the practical minimum anywhere security matters at all, verifying software downloads, digital signatures, anything where a motivated attacker, not just bad luck, is the actual threat being defended against.

---

## 13. Rolling Checksums for Efficient File Sync

![A rolling checksum can be updated incrementally as a small window slides across the data, rather than rehashing everything from scratch](../images/checksums/1785273819555-409097957.png)

Tools like rsync need to detect exactly which parts of a large file changed without transferring the entire file again. A rolling checksum is specifically designed so that sliding its comparison window forward by one byte can update the checksum incrementally, without recomputing it from scratch over the whole new window, making it practical to scan an entire large file for the smallest set of genuinely changed regions efficiently.

> **Why This Matters at Scale**
> 
> Without a rolling checksum, detecting a single small edit inside a multi-gigabyte file would mean rehashing the entire file just to confirm which part actually changed, exactly the cost efficient file synchronization exists to avoid.

---

## 14. Checksum Overhead: The Cost of Verification

![Computing a checksum on every byte is not free, and some systems deliberately skip it where the data genuinely does not warrant the cost](../images/checksums/1785396027099-46463003.png)

Computing a checksum costs real CPU time, negligible for CRC32 on modest data volumes, more noticeable for SHA-256 across very large or very high throughput data. For anything valuable, a user's uploaded file, a financial transaction, a replicated database page, that cost is cheap insurance against silent, hard to diagnose corruption. For genuinely disposable, low value data, some systems deliberately skip checksumming specifically to shave off that CPU cost, an explicit, considered trade-off rather than an oversight.

---

## 15. How to Choose the Right Checksum

| Situation | Use |
|---|---|
| Just detecting accidental corruption, no attacker involved | CRC32, fast and hardware-accelerated |
| Security verification: downloads, signatures, APIs | SHA-256, cryptographically secure |
| Need both high performance and cryptographic security | BLAKE3, nearly as fast as CRC32 while remaining secure |
| Comparing large distributed datasets for sync | Merkle trees, built from CRC32 or SHA-256 per chunk |
| Legacy code still using MD5 or SHA-1 | Migrate to SHA-256 as the practical minimum |

---

## Worked Example

A distributed file storage system replicates every uploaded file across three separate nodes. Rather than comparing entire files byte by byte across all three copies on every consistency check, each node maintains a Merkle tree over its own stored chunks and periodically exchanges just the root hash with the other two.

When one node's root hash disagrees with the other two, the system descends the tree exactly as described earlier in this topic, narrowing down through mismatching subtrees until the one genuinely corrupted chunk is identified, then re-fetches only that specific chunk from a healthy replica, never re-transferring the entire file.

For a file split into a million small chunks, this reduces a worst case comparison of a million chunks down to roughly twenty comparisons, the base two logarithm of a million, a genuinely enormous, structural saving rather than a marginal optimization.

---

## Common Mistakes

- Using MD5 or CRC32 anywhere a deliberate attacker, not just accidental corruption, is a genuine part of the threat model
- Storing a checksum in the same physical failure domain as the data it is meant to protect
- Treating a checksum mismatch as something the system will somehow fix itself, rather than deciding in advance exactly how to respond, retry, re-fetch, or restore
- Comparing large replicated datasets row by row instead of reaching for a Merkle tree once the dataset is large enough to make that comparison genuinely expensive

---

## Practice

Take a small text file, compute its checksum using any tool available, then flip exactly one character in a copy of it and recompute. Confirm the two checksums look nothing alike, despite only one character differing, and explain in your own words why that unpredictability is exactly the property that makes checksums useful for catching corruption.

Then design a Merkle tree layout for a system replicating 1024 equally sized chunks across three nodes, and explain how many comparisons, at most, it would take to locate a single corrupted chunk, compared to comparing all 1024 directly.

As a third exercise, decide which checksum algorithm you would choose for each of the following, and justify each choice in one sentence: a ZIP file's internal integrity check, a downloaded operating system installer, and a real-time video call's individual packets.

---

## Key Takeaway

A checksum is a small, fast fingerprint of data, sensitive to even a single flipped bit, and it is the primary mechanism systems use to catch silent corruption before it causes real damage. The right algorithm depends entirely on the threat being defended against, CRC32 for ordinary accidents, SHA-256 or BLAKE3 wherever a deliberate attacker is part of the picture, and Merkle trees whenever comparing large, distributed datasets directly would be too expensive. A checksum only ever detects that something is wrong, never what changed or how to fix it, which is exactly why the honest question worth asking about any real data pipeline is not do we have checksums, it is if a byte flips anywhere in this pipeline, will we actually know.
