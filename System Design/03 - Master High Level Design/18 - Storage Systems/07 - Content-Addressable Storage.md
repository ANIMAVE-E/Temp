# Content-Addressable Storage

*Master High Level Design › Storage Systems*

Source: https://algorithmxlr8.io/hld/content-addressable-storage

A chat app built in Siliguri lets people share photos and videos in groups. A funny meme starts going around before a big cricket match. In two days it is forwarded into about 5,000 groups. The app stores every forwarded copy as a new file with a new random name.

At the end of the month the storage bill has doubled. The team finds that a large share of all stored media is exact duplicates. The same 2 MB meme exists 5,000 times. The same viral video exists 20,000 times. Each copy was named after the message that carried it so the system had no idea they were identical.

The files were the same bytes. They only looked different because of how they were named.

![The same meme sent in group A and group B and 4,998 more groups is hashed with SHA-256 and stored once as a single object at sha256 ab12f9](../images/content-addressable-storage/overview.png)

*Content addressing stores identical bytes once*

This topic explains **content addressable storage** or **CAS**. You will learn how naming data by its hash works and the properties it gives for free. You will also see how Git and Docker and backup tools use it and how deletion and security work when many users share one object.

---

## 1. What Is Content Addressable Storage?

Content addressable storage names every piece of data by a cryptographic hash of its bytes. The hash is the address. To store data you hash it and save it under that hash. To read it you ask for the hash.

Two identical files always produce the same hash so they share one address. Change even one byte and the hash changes completely so the changed file gets a different address.

> 💡 **Think of a Fingerprint Register**
> 
> A police register files people by fingerprint instead of by name. Names can be misspelt or shared by two people. A fingerprint belongs to exactly one person.
> 
> If the same person is brought in twice the fingerprint matches an existing file so no new file is created. If someone tries to swap a file the fingerprint inside would not match the person in front of the officer.
> 
> **CAS is that register for data. The hash is the fingerprint of the bytes so duplicates match and tampering shows.**

---

## 2. Location Addressing Versus Content Addressing

Most storage uses location addressing. The name says where the data is and not what it is.

| Property | Location Addressing | Content Addressing |
|---|---|---|
| Example address | media/2026/10/msg_88213.jpg | sha256 ab12f9 followed by 58 more hex digits |
| Same content stored twice | Two copies under two names | One copy under one name |
| Content behind an address | Can change at any time | Can never change |
| Checking you got the right bytes | Needs a separate checksum | Hash the bytes and compare with the address |
| Human friendly | Yes | No so a separate name index is needed |

---

## 3. How It Works

Every CAS follows the same steps for writing and reading.

![The app asks the CAS service to store a 2 MB image which hashes to ab12f9 and finds it already exists so no upload is needed and later a read fetches ab12f9 and hashes the bytes again before returning them](../images/content-addressable-storage/put-get.png)

*Store by hash and verify on read*

### 3.1 Writing

1. Compute the hash of the bytes such as SHA-256.
2. Ask the store whether an object with that hash already exists.
3. If it exists skip the upload entirely.
4. If not store the bytes under the hash.
5. Return the hash to the caller who saves it wherever it needs to refer to the data.

Clients can hash before uploading. If the server already has that hash the client never sends the bytes. Phone apps save data and time this way when users forward popular media.

### 3.2 Reading

1. Ask the store for the object at a given hash.
2. Receive the bytes.
3. Hash them again and compare with the requested address.
4. If they match the data is exactly what was stored. If not reject it as corrupt.

---

## 4. Properties You Get for Free

Naming by hash brings several useful properties with no extra code.

| Property | Why It Holds | Benefit |
|---|---|---|
| Deduplication | Identical bytes give identical addresses | Each unique object is stored once |
| Immutability | Changing bytes changes the address | An address always means the same content |
| Integrity | The reader can recompute the hash | Corruption and tampering are detected |
| Cache forever | Content at an address never changes | Caches and CDNs can keep objects indefinitely |
| Untrusted sources are safe | Bytes are checked against the hash | Data can come from peers or mirrors |

Cache forever is especially handy. A CDN serving an object by its hash can use a one year lifetime with no invalidation. That is the same idea as fingerprinted file names in the **Browser Caching** topic.

---

## 5. Choosing a Hash Function

Everything depends on the hash. Two different objects with the same hash would silently overwrite or merge.

- **Use a strong cryptographic hash** such as SHA-256 or BLAKE3.
- **Avoid MD5 and SHA-1** for new systems. Researchers produced the first practical SHA-1 collision in 2017 in a project called SHAttered. Creating MD5 collisions takes seconds on a laptop.
- **Store the algorithm with the hash** such as a sha256 prefix so the system can move to a new algorithm later.

With SHA-256 accidental collisions are not a practical worry. By the birthday rule you would expect the first random collision only after about 2 to the power 128 objects. That is far beyond any real system. Git started with SHA-1 and has been adding support for SHA-256 repositories since version 2.29 for exactly this reason.

Decide what exactly gets hashed. Hashing the original bytes before compression means the same file deduplicates no matter how it was compressed. Hashing the stored bytes lets a reader verify without decompressing. Most systems hash the original content and record the compression used as metadata.

---

## 6. Building Bigger Structures

Real data is more than single blobs. CAS builds larger structures by storing objects that list the hashes of other objects.

### 6.1 Chunked Files

A 4 GB video is split into chunks of a few MB each. Each chunk is stored by its own hash. A small manifest object lists the chunk hashes in order and the manifest itself is stored by its hash. Uploads can resume chunk by chunk and two videos that share chunks share storage. The **Data Deduplication** topic covers chunking methods.

### 6.2 Merkle Trees

When an object holds the hashes of its children the result is a **Merkle tree** or a Merkle DAG. The hash at the top covers everything below it. Change one byte in one file and every hash on the path to the top changes too.

![A Git commit c3f1 points to tree 9a2b which lists blobs 1d4e for README.md and 7c8f for app.js and 5b6a for logo.png](../images/content-addressable-storage/merkle.png)

*Git stores a commit as a tree of hashes*

Git is the best known example. A **blob** holds a file's bytes. A **tree** lists names and the hashes of blobs and subtrees. A **commit** points to one tree and to its parent commits. Two commits that share most files share most objects. Comparing two trees is fast because identical subtrees have identical hashes and can be skipped.

---

## 7. Where You Already Use It

Content addressing runs underneath many everyday tools.

| System | What Is Addressed by Hash |
|---|---|
| Git | Every file and directory and commit |
| Docker and OCI images | Each image layer and manifest is a sha256 digest so shared layers download once |
| IPFS | Files on a peer to peer network identified by content IDs |
| Bazel remote cache | Build outputs stored in a CAS so identical inputs reuse earlier results |
| Nix | Packages stored under paths that include a hash of their inputs |
| Backup tools such as restic and Borg | Chunks of files so unchanged data is never stored twice |

A general object store such as S3 is location addressed. You can still build CAS on top of it by using the hash as the object key. Many teams do exactly that for user uploads and build artefacts.

---

## 8. CAS at Scale

Hashes have a handy property for scaling. Their bits look random so objects spread evenly over any range of hashes.

- **Shard by prefix:** the first two hex digits of a hash give 256 groups of nearly equal size. Git stores loose objects in folders named after the first two digits for this reason.
- **Spread across storage nodes:** consistent hashing on the object hash balances load with no hot spots from naming patterns.
- **Pack small objects:** millions of tiny objects waste space and requests. Git groups them into pack files and stores similar objects as deltas against each other.
- **Verify on upload too:** an API such as PUT on a blobs path with the hash in the URL lets the server recompute the hash and reject uploads that do not match.

---

## 9. Names Live Somewhere Else

People cannot remember hashes. A CAS is almost always paired with a small mutable index that maps friendly names to hashes.

- **Git** keeps branch and tag names in refs that point to commit hashes.
- **Docker** tags such as myapp latest point to an image digest and can be moved to a new digest.
- **The chat app** keeps a messages table where each message row holds the hash of its media.

This split is powerful. The heavy data never changes and can be cached and copied freely. Only the tiny name index changes and it is easy to keep consistent. Pinning a deployment to a digest instead of a tag guarantees exactly the same image runs everywhere.

---

## 10. Deleting Data

When one object is shared by thousands of references deletion needs care. Deleting it for one user would break it for every other user.

| Approach | How It Works | Trade Off |
|---|---|---|
| Reference counting | Keep a count of references and delete at zero | Counts must stay exact under concurrency |
| Mark and sweep | Periodically mark every object reachable from live names and delete the rest | Simple and reliable but runs as a batch job |
| Grace period | Unreferenced objects wait some days before removal | Protects against races with new uploads |

Git and Docker registries use garbage collection in the mark and sweep style. A race to watch for is a new upload that finds an object already stored just as garbage collection decides to delete it. A grace period before deletion avoids losing it.

Privacy laws add a twist. When one user asks for their photo to be deleted the shared object may stay if other users still reference it. What gets deleted is that user's reference and any metadata about them.

---

## 11. Security Considerations

Sharing objects across users creates subtle risks.

- **Existence leaks:** if an upload of a known file finishes instantly an attacker learns that someone already stored it. Systems that worry about this deduplicate only within one user's data.
- **Encryption breaks deduplication:** if each user encrypts with their own key identical files produce different bytes and different hashes.
- **Convergent encryption:** deriving the key from the content hash makes identical files encrypt identically so deduplication works again. The cost is that anyone holding the file can confirm someone stored it.
- **Access control still matters:** knowing a hash should not be enough to read an object. Check permissions through the name index before serving bytes.

---

## 12. A Worked Example

The Siliguri chat app stores 800 TB of media. Analysis shows that 35% of stored bytes are exact duplicates of another file. The team moves to content addressing with SHA-256 keys in object storage.

> 💡 **Dry Run**
> 
> - **Storage saved:** 35% of 800 TB is 280 TB of duplicates that no longer need their own copies. Storage drops to about 520 TB.
> - **The viral meme:** 5,000 forwards × 2 MB was 10 GB. Now it is one 2 MB object and 5,000 small message rows holding its hash.
> - **Upload savings:** the phone hashes a forwarded file before sending. For a popular file the server already has the hash so the phone sends a few hundred bytes instead of 2 MB.
> - **Hashing cost:** SHA-256 runs at hundreds of MB per second on a modern phone so a 2 MB image takes a few milliseconds.
> - **CDN caching:** media URLs now contain the hash so the CDN caches them for a year with no invalidation.
> - **Deletion:** a nightly mark and sweep job deletes objects that no message has referenced for 30 days.

| Measure | Random File Names | Content Addressed |
|---|---|---|
| Total media storage | About 800 TB | About 520 TB |
| Storage for one meme forwarded 5,000 times | 10 GB | 2 MB |
| Upload for a popular forward | Full file | Hash only |
| CDN cache lifetime | Short with invalidation | One year with none |

---

## 13. Common Mistakes

CAS is simple to start and easy to get subtly wrong.

- **Weak hashes:** MD5 or SHA-1 make deliberate collisions possible.
- **Not verifying on read:** corrupted bytes reach users unnoticed.
- **Deleting shared objects directly:** one user's delete breaks everyone else's copy.
- **Garbage collection without a grace period:** a fresh upload loses its object in a race.
- **Skipping access checks because hashes look secret:** hashes leak through logs and links.
- **Hashing metadata with content:** including the file name or upload time in the hash defeats deduplication.

---

## 14. Questions Interviewers Ask

CAS comes up in designs for file storage and chat media and build systems and version control. These answers cover the usual follow ups.

- **What is content addressable storage?** Storage where each object's address is a hash of its bytes.
- **What do you get from it?** Free deduplication and immutability and integrity checks and caching forever.
- **Which hash would you use?** SHA-256 or BLAKE3 with the algorithm recorded next to the hash.
- **How do people find objects by name?** A separate mutable index maps names to hashes such as Git refs or Docker tags.
- **How do you delete shared objects?** Reference counting or mark and sweep garbage collection with a grace period.
- **How does Git use CAS?** Blobs and trees and commits are all stored by hash and form a Merkle tree.

> **Golden Rule**
> 
> Name data by what it is and not where it sits. Identical bytes then share one copy and every reader can prove they got exactly what was stored.

---

## 15. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| CAS | Address equals the hash of the content |
| Same bytes | Same address and one stored copy |
| Changed bytes | New address so objects never change |
| Read check | Rehash and compare with the address |
| Hash choice | A modern cryptographic hash and never MD5 or SHA-1 |
| Big files | Chunks plus a manifest of chunk hashes |
| Merkle tree | Parents hold child hashes and the root covers all |
| Names | Separate mutable index such as refs or tags |
| Deletion | Reference counts or mark and sweep with a grace period |
| Security | Existence leaks and encryption versus deduplication |
| Examples | Git and Docker layers and IPFS and backup tools |
