# Data Deduplication

*Master High Level Design › Storage Systems*

Source: https://algorithmxlr8.io/hld/data-deduplication

An IT services company in Kolhapur backs up 5,000 employee laptops every night. Each laptop holds about 200 GB. The first backup system copied every file every night. That meant writing about 1 PB of data each night into the backup store.

The storage bill was huge and the office network was jammed every evening. Yet almost nothing had really changed. Every laptop had the same operating system files and the same office apps. Most documents had not been touched since the previous night. A typical laptop changed less than 1 GB a day.

The system was storing the same bytes thousands of times because it never checked whether it already had them.

![5,000 laptops back up every night by splitting files into chunks and hashing each one then storing only a reference when the hash was seen before and storing the chunk when it is new](../images/data-deduplication/overview.png)

*Deduplication stores each unique chunk once*

This topic explains **data deduplication**. You will learn file level and block level deduplication and why content defined chunking matters. You will also learn how the deduplication index scales and the trade offs between inline and post process designs and the hidden costs such as slow restores.

---

## 1. What Is Data Deduplication?

Data deduplication finds repeated data and stores it only once. Every later copy is replaced by a small reference to the stored copy. Reading the data follows the references and reassembles the original bytes exactly.

Deduplication is different from compression. Compression shrinks repeated patterns inside one file or one stream. Deduplication removes repeated pieces across many files and many users and many days. Systems usually do both.

> 💡 **Think of a College Library**
> 
> Five hundred students in one batch all need the same engineering maths textbook. If each student bought a copy the hostel would hold five hundred identical books.
> 
> The college library keeps a few copies and every student writes down the shelf number. When a new edition changes only two chapters the library adds just those two chapters as a supplement instead of a whole new book.
> 
> **Deduplication is that library. Store one copy of each piece and let everyone point to it.**

---

## 2. Where Duplicates Come From

Duplicate data is everywhere once you look for it.

| Source | Example | Typical Duplication |
|---|---|---|
| Repeated backups | Last night's files are mostly the same as tonight's | Very high |
| Many machines with one setup | 5,000 laptops with the same operating system | Very high |
| Virtual machine images | Hundreds of VMs cloned from one template | High |
| Shared attachments | One PDF emailed to 300 colleagues | High |
| Edited documents | A 50 MB presentation with one slide changed | High at the block level |
| Already compressed or encrypted data | Videos and zip files and encrypted archives | Low |

---

## 3. File Level Deduplication

The simplest approach hashes each whole file. If the hash already exists the file is stored as a reference. This is sometimes called single instance storage.

- **Strength:** very simple and the index has one entry per unique file.
- **Weakness:** change one byte in a 2 GB video project and the whole file is stored again.

File level deduplication is enough for email attachments and forwarded media. The **Content Addressable Storage** topic covers this whole object approach.

---

## 4. Block Level Deduplication

Block level deduplication splits each file into smaller chunks and deduplicates each chunk on its own. An edited file shares most of its chunks with the previous version so only the changed chunks are stored.

### 4.1 Fixed Size Chunks

The easy way splits files every 8 KB or every 4 MB. It works well for virtual disk images and databases where data stays at the same offsets.

It fails badly when bytes are inserted. Add one byte at the start of a document and every boundary shifts by one position. Every chunk now has different content and a different hash. The whole file looks new even though it is almost identical. This is called the **boundary shift problem**.

### 4.2 Content Defined Chunking

Content defined chunking places boundaries based on the data itself instead of fixed positions. A small window slides over the file one byte at a time and a fast rolling hash is computed for each position. Wherever the hash matches a chosen pattern such as its last 13 bits being zero a chunk boundary is placed.

![With fixed size chunks one byte added at the start shifts every boundary so every chunk looks new while with content defined chunks only the first chunk changes and the rest are reused](../images/data-deduplication/chunking.png)

*Content defined chunking survives inserted bytes*

Because boundaries depend on nearby bytes an insertion only changes the chunk where it happens. Later boundaries land on the same content as before so later chunks keep their hashes. A pattern on the last 13 bits gives an average chunk size of about 8 KB because a random hash matches it once every 8,192 positions.

- **Rabin fingerprints** were the classic rolling hash used by the Low Bandwidth File System in 2001.
- **FastCDC** published in 2016 uses a cheaper rolling hash and is several times faster.
- **Minimum and maximum sizes** stop chunks from becoming tiny or huge on unusual data.

---

## 5. Choosing a Chunk Size

Chunk size is the main tuning knob.

| Chunk Size | Deduplication | Index Size | Good For |
|---|---|---|---|
| About 4 to 16 KB | Finds the most duplicates | Very large | Backup appliances with big memory |
| About 64 KB to 1 MB | Good | Moderate | General backup tools |
| About 4 MB or more | Misses small changes | Small | Large files and sync services |

Smaller chunks find more duplicates but each chunk needs an index entry and a reference. Dropbox historically split files into 4 MB blocks which kept its index manageable at enormous scale. Backup appliances use far smaller chunks to squeeze out more savings.

---

## 6. Delta Encoding: A Close Cousin

Deduplication finds identical chunks. Delta encoding goes one step further and stores only the bytes that differ between two similar pieces.

- **rsync:** compares a local file with a remote one using a rolling checksum and sends only the changed regions.
- **Git pack files:** store many versions of a file as one full copy plus small deltas against it.
- **Database replication logs:** record changes rather than whole new copies of each row.

Delta encoding saves more when chunks are almost but not exactly the same. It also costs more to compute and to read back because a version may need several deltas applied in order. Many systems combine both. They deduplicate first and then delta encode chunks that are similar but not identical.

---

## 7. The Deduplication Index

Every chunk hash must be looked up to decide whether the chunk has been seen before. The index maps each hash to where the chunk is stored. Its size becomes the hardest part of the design.

Consider 1 PB of unique data in 8 KB chunks. That is about 125 billion chunks. At about 40 bytes per index entry the index needs about 5 TB. That does not fit in memory and a disk lookup for every chunk would be far too slow.

- **Bloom filters:** a compact filter in memory answers definitely new for most new chunks without touching the disk index. The **Bloom Filters** topic explains them.
- **Locality:** backups of the same machine repeat chunks in the same order. Loading the neighbours of one matched chunk into memory makes the next lookups hits. Data Domain described this approach in a well known 2008 paper.
- **Sparse indexing:** keep only a sample of hashes in memory and use them to find which earlier backup is most similar.
- **Scope:** deduplicate within one customer or one machine group to keep each index small.

---

## 8. Inline Versus Post Process

Deduplication can happen before data is written or afterwards.

![Inline deduplication chunks and hashes and looks up data before writing only new chunks while post process writes everything to a landing area and a background job removes duplicates later](../images/data-deduplication/inline-post.png)

*Inline saves space at once and post process keeps writes simple*

| Factor | Inline | Post Process |
|---|---|---|
| When duplicates are removed | Before writing | Later by a background job |
| Disk needed | Only for unique data | Extra landing space for raw data |
| Write path | Slower because of hashing and lookups | Fast |
| Network savings | Possible when done at the source | None |
| Example | Most backup appliances and tools | Windows Server Data Deduplication |

---

## 9. Source Versus Target Deduplication

Inline deduplication can run in two places.

- **Source side:** the client chunks and hashes data and asks the server which hashes it lacks. Only missing chunks cross the network. Backup tools such as restic and Borg and sync tools such as Dropbox work this way.
- **Target side:** the client sends everything and the storage system deduplicates on arrival. Clients stay simple but the network carries all the data.

For the Kolhapur laptops source side deduplication is the obvious choice. Office links are the bottleneck and each laptop changes very little each day.

---

## 10. What Affects the Savings

Deduplication ratio is logical data divided by stored data. A ratio of 20 to 1 means 20 TB of backups need 1 TB of disk.

| Data Type | Typical Ratio |
|---|---|
| Daily full backups kept for a month | 10 to 1 up to 50 to 1 |
| Virtual machine images from shared templates | 5 to 1 up to 20 to 1 |
| General file servers | 2 to 1 up to 3 to 1 |
| Photos and videos and compressed archives | Close to 1 to 1 |

Order of operations matters. Deduplicate first and then compress each unique chunk. Compressing first changes bytes unpredictably and hides duplicates. Encrypting with per user keys first makes identical files look completely different. Convergent encryption keeps deduplication working at a privacy cost as the **Content Addressable Storage** topic explains.

---

## 11. Hidden Costs

Deduplication is not free.

- **CPU and memory:** chunking and hashing every byte and maintaining a huge index.
- **Slower restores:** a file's chunks are spread across years of backups. Restoring it reads from many places on disk. This is called fragmentation and it can make restores much slower than backups.
- **Shared risk:** one corrupted chunk can damage thousands of files that reference it. Deduplicated stores need strong checksums and extra redundancy such as erasure coding.
- **Garbage collection:** deleting an old backup cannot remove chunks still used by newer ones. A collector must find chunks no backup references.
- **Memory hungry features:** ZFS deduplication is well known for needing a lot of RAM for its dedup table and is often left off for that reason.

Some systems fight fragmentation by occasionally rewriting chunks of recent backups next to each other. Restores of recent data are the most common so keeping them fast matters most.

### 11.1 Garbage Collection in Practice

Chunks are usually packed into containers of a few MB rather than stored one per file. When old backups expire the collector marks every chunk still referenced by a live backup. Containers whose chunks are all dead are deleted. Containers that are mostly dead are rewritten with only their live chunks so the space is reclaimed. This compaction runs in the background and is throttled so it does not slow down backups.

### 11.2 Trusting the Hash

With SHA-256 the chance of two different chunks sharing a hash is far smaller than the chance of disk errors. Most systems trust the hash. Some offer a stricter mode that compares the bytes whenever a hash matches. ZFS calls this the verify option. It costs an extra read but removes even the theoretical risk.

---

## 12. A Worked Example

The Kolhapur company has 5,000 laptops with about 200 GB each. About 150 GB per laptop is common operating system and application data. Each laptop changes about 1 GB a day and backups are kept for 30 days.

> 💡 **Dry Run**
> 
> - **Without deduplication:** 5,000 × 200 GB = 1 PB per night. Thirty nights is 30 PB.
> - **First backup with deduplication:** the shared 150 GB is stored once. Each laptop adds about 50 GB of personal data. Total is 150 GB + 5,000 × 50 GB = about 250 TB.
> - **Each later night:** only changed chunks need storing. 5,000 × 1 GB = about 5 TB per night.
> - **Thirty days:** 250 TB + 29 × 5 TB = about 395 TB instead of 30 PB. The ratio is about 76 to 1.
> - **Network:** with source side deduplication each laptop sends about 1 GB per night instead of 200 GB.
> - **Index:** 395 TB in chunks averaging 64 KB is about 6 billion chunks. At 40 bytes each the index is about 240 GB so it is split across servers and fronted by Bloom filters.
> - **Restore of one laptop:** its 200 GB is spread across 30 nights of containers. The team keeps the latest night's chunks packed together so a full restore runs at close to disk speed.

| Measure | Full Copies | Deduplicated |
|---|---|---|
| Stored for 30 days | About 30 PB | About 395 TB |
| Sent per laptop per night | About 200 GB | About 1 GB |
| Deduplication ratio | 1 to 1 | About 76 to 1 |
| Restore of a whole laptop | Sequential reads | Slower because chunks are scattered |

---

## 13. Common Mistakes

Deduplication projects disappoint for a few repeat reasons.

- **Fixed size chunks for documents:** one inserted byte defeats deduplication.
- **Compressing or encrypting before deduplicating:** duplicates become invisible.
- **Index sized for today:** the index outgrows memory and every write slows down.
- **Ignoring restore speed:** backups are fast and restores crawl during an emergency.
- **No extra protection for shared chunks:** one bad chunk damages many files.
- **Expecting savings on media:** photos and videos rarely deduplicate.

---

## 14. Questions Interviewers Ask

Deduplication comes up in designs for backup systems and file sync and cloud drives. These answers cover the usual follow ups.

- **What is deduplication?** Storing each unique piece of data once and replacing repeats with references.
- **File level or block level?** File level is simple. Block level saves far more when files are edited.
- **Why content defined chunking?** Boundaries follow the content so inserted bytes change only nearby chunks.
- **How do you scale the index?** Bloom filters and locality aware caching and sharding the index.
- **Inline or post process?** Inline saves space and network at once. Post process keeps the write path fast.
- **What are the downsides?** CPU and memory use and slower fragmented restores and shared risk from one bad chunk.

> **Golden Rule**
> 
> Split data where the content says and store each unique chunk once. Size the index from day one and remember that restores matter more than backups.

---

## 15. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Deduplication | Store each unique piece once and reference repeats |
| File level | Whole file hashes and misses small edits |
| Fixed chunks | Simple but one inserted byte shifts everything |
| Content defined | Rolling hash picks boundaries from the data |
| Chunk size | Smaller finds more and needs a bigger index |
| Index | Bloom filters and locality and sharding |
| Inline | Before writing and saves space at once |
| Post process | After writing and needs landing space |
| Source side | Client sends only missing chunks |
| Order | Deduplicate then compress then encrypt |
| Costs | Fragmented restores and shared chunk risk |
| Delta encoding | Store differences between similar chunks |
