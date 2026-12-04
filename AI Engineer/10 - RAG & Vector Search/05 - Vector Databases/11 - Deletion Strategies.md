# Deletion Strategies

*AI Engineer › RAG & Vector Search › Vector Databases* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/deletion-strategies

The previous lesson covered vector updates changing embeddings that are already stored in the database. This lesson covers deletion strategies removing vectors from the database cleanly when content is no longer needed.

![A vector no longer needed safely and efficiently removed keeping the index updated without corruption](../images/deletion-strategies/1785844841708-310833709.png)

*This is exactly what deletion strategies address: removing vectors cleanly without corrupting the rest of the index.*

---

## 1. Introduction

### 1.1 What is it?

A deletion strategy decides how a vector database removes embeddings. A soft delete marks a vector as deleted with a tombstone so search skips it straight away. A hard delete physically removes it from storage and from the index. Most databases combine both. They tombstone first and reclaim the space later in a background step called compaction or vacuum.

### 1.2 Why does it exist?

Removing a point from a graph index such as HNSW is expensive because other nodes link to it and those links must be repaired. Rewriting storage files for every single delete would also be slow. Tombstones make deletes cheap and immediate while compaction does the heavy work in batches.

### 1.3 Why should you learn it?

Deletes are part of every real RAG system. Products are discontinued documents expire users close accounts and laws such as India's Digital Personal Data Protection Act 2023 give people a right to have their personal data erased. You need to know how to delete the right chunks how quickly the data really disappears and what it costs.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> In a library a book that is withdrawn first gets a red sticker and is removed from the catalogue so nobody can borrow it. The shelf is reorganised only at the end of the month. Tombstones are the red sticker and compaction is the monthly reshelving.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A quick commerce app removes 5000 discontinued items every week. Its assistant keeps recommending them because only the product table was updated and the vectors were never deleted. Deleting the vectors by product id and running regular compaction stops the bad recommendations and keeps the index from slowly filling with dead entries.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a clear deletion strategy removed content keeps appearing in answers storage keeps growing and erasure requests cannot be proven to be complete. A good strategy covers what to delete how it is hidden from search and when the bytes are really gone.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Soft delete | Marking a vector as deleted so search skips it while it still sits in storage |
| Hard delete | Physically removing a vector from storage and from the index |
| Tombstone | The marker that records a deleted id until storage is reclaimed |
| Compaction or vacuum | A background job that rewrites segments or rebuilds the index without tombstoned entries |
| Delete by filter | Removing every vector whose metadata matches a condition such as source equals refunds.md |
| TTL | Time to live. Data that expires and is deleted automatically after a set time |
| Deleted ratio | The share of entries in a segment or index that are tombstones |

### 3.2 Fundamental principles

Soft delete marks a vector as deleted and hides it from search while hard delete removes it from storage entirely. Two rules matter. A delete must hide the vector from every search immediately. Space and index quality must be recovered later before the deleted ratio grows large enough to slow search or waste memory.

![Deletion strategies including soft delete marking as deleted and hiding from search and hard delete removing from storage entirely](../images/deletion-strategies/1785789831275-543329689.png)

*This distinction is exactly why many systems use soft delete first followed by a hard delete later during routine maintenance.*

### 3.3 Important components

- A way to find what to delete such as ids or a metadata filter on document id or user id.
- A tombstone list or deleted bitmap checked during every search.
- A compaction or vacuum process that rewrites storage without deleted entries.
- Persisted delete records so a crash does not bring deleted vectors back.
- Backups and snapshots that also need an expiry policy for full erasure.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A delete arrives for an id or for all vectors matching a filter.
> - The database writes the delete to its log and records tombstones for the matching ids.
> - Every search from now on skips tombstoned ids.
> - When the deleted ratio passes a threshold compaction rewrites the affected segments or rebuilds the index without them.
> - Old snapshots and backups that still contain the data expire on their own schedule.

### 4.2 Internal processing

During search the index still visits tombstoned entries and then drops them from the results. So a search for the top 10 might find only 8 live results if 2 of the candidates were deleted. Databases handle this by fetching extra candidates. This is also why a high deleted ratio slows search and why graph indexes lose quality when many nodes are tombstoned.

![A delete being requested marked as tombstone hidden from search results and reclaimed during compaction](../images/deletion-strategies/1785789834255-658372300.png)

*This tombstone-then-compaction pattern is exactly how many production vector databases handle deletion efficiently.*

### 4.3 Data flow

Not every index supports hard delete of single vectors. In FAISS a flat index wrapped in IndexIDMap can remove ids but an HNSW index cannot so you filter deleted ids at search time and rebuild later. Vector databases hide this detail and run compaction for you.

![A vector being deleted the index structure being affected and the index getting partially rebuilt](../images/deletion-strategies/1785789835733-651154523.png)

*This is the same kind of index impact seen with updates covered in the previous lesson since both operations change what the index needs to represent.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

If a vector is only removed from the index its data still occupies disk storage. If it is removed from both the index and storage the space is fully reclaimed. A complete strategy therefore covers hiding reclaiming and finally expiring copies in backups.

![A vector deleted from index only still occupying disk storage versus a vector deleted from index and storage with storage fully reclaimed](../images/deletion-strategies/1785789832741-30804050.png)

*This is exactly why a complete deletion strategy needs both an index update and an eventual storage reclaim step.*

### 5.2 Component interaction

- Persistence from earlier in this module stores delete records in the write-ahead log so deletes survive restarts.
- Vector updates from the previous lesson create tombstones too because many indexes apply an update as delete and reinsert.
- Replication copies deletes to every replica so a delete must reach a quorum like any write.
- The next module on ANN search shows why graph and cluster indexes find deletes harder than flat indexes.

### 5.3 Scalability considerations

Many small deletes are cheap with tombstones but the deleted ratio keeps rising. Qdrant for example starts its vacuum optimizer when a segment's deleted ratio passes a configurable threshold of 20 percent by default. Bulk deletes such as removing a whole tenant are often cheaper as a drop of the tenant's partition or collection than as millions of single deletes.

### 5.4 Where it fits in production

Typical delete triggers are a document removed from the source system a product discontinued a user account closed or content that expired. Partitioning by tenant or by date from earlier in this module makes such deletes much cheaper because a whole partition can be dropped at once.

---

## 6. Examples

### 6.1 Beginner example

Deleting by id and by metadata filter in Chroma. Deleting by source removes every chunk of a document in one call.

```python
import chromadb

client = chromadb.EphemeralClient()
chunks = client.create_collection("chunks")
chunks.add(
    ids=["refunds#0", "refunds#1", "shipping#0", "old-offer#0"],
    embeddings=[[0.9, 0.1], [0.8, 0.2], [0.1, 0.9], [0.5, 0.5]],
    documents=["Refunds take 3 days", "Refunds go to UPI", "Ships in 2 days", "Diwali offer 2024"],
    metadatas=[{"source": "refunds.md"}, {"source": "refunds.md"},
               {"source": "shipping.md"}, {"source": "offers.md"}],
)
print("Start:", chunks.count())

chunks.delete(ids=["old-offer#0"])
print("After delete by id:", chunks.count())

chunks.delete(where={"source": "refunds.md"})
print("After delete by source:", chunks.count(), chunks.get()["ids"])

```

Output:

```text
Start: 4
After delete by id: 3
After delete by source: 1 ['shipping#0']
```

Storing a source or document id in metadata on every chunk is what makes delete by filter possible. Without it you would have to track every chunk id yourself.

### 6.2 Intermediate example

FAISS shows the difference between index types. A flat index with IndexIDMap supports hard delete while HNSW does not so deleted ids are filtered out at search time.

```python
import faiss
import numpy as np

rng = np.random.default_rng(1)
vectors = rng.random((1000, 32)).astype("float32")
query = vectors[:1]

flat = faiss.IndexIDMap(faiss.IndexFlatL2(32))
flat.add_with_ids(vectors, np.arange(1000).astype("int64"))
print("Flat before:", flat.search(query, 3)[1][0])
removed = flat.remove_ids(np.array([0], dtype="int64"))
print("Flat removed", removed, "-> ntotal", flat.ntotal, "top 3:", flat.search(query, 3)[1][0])

hnsw = faiss.IndexHNSWFlat(32, 16)
hnsw.add(vectors)
try:
    hnsw.remove_ids(np.array([0], dtype="int64"))
except RuntimeError:
    print("HNSW remove_ids: not supported")

deleted = faiss.IDSelectorBatch(np.array([0], dtype="int64"))
params = faiss.SearchParametersHNSW(sel=faiss.IDSelectorNot(deleted))
print("HNSW with tombstone filter, ntotal", hnsw.ntotal, "top 3:", hnsw.search(query, 3, params=params)[1][0])

```

Output:

```text
Flat before: [  0 732 791]
Flat removed 1 -> ntotal 999 top 3: [732 791  77]
HNSW remove_ids: not supported
HNSW with tombstone filter, ntotal 1000 top 3: [732 791  77]
```

Both return the same live results but the HNSW index still holds all 1000 vectors. To reclaim that memory you rebuild the HNSW index from the live vectors which is the manual form of compaction.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Lucene based engines such as Elasticsearch and OpenSearch mark deleted documents in each segment and drop them for good when segments merge. Until then deleted documents still use disk and are skipped at query time. The same tombstone then compaction pattern appears in Milvus Qdrant and Weaviate.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example of a small vector index with tombstones and automatic compaction once 20 percent of entries are deleted.

```python
import numpy as np

class TombstoneIndex:
    def __init__(self, dim, compact_ratio=0.2):
        self.ids, self.vectors = [], np.empty((0, dim), dtype="float32")
        self.tombstones = set()
        self.compact_ratio = compact_ratio

    def add(self, ids, vectors):
        self.ids.extend(ids)
        self.vectors = np.vstack([self.vectors, vectors])

    def delete(self, doc_id):
        self.tombstones.add(doc_id)
        if len(self.tombstones) / len(self.ids) >= self.compact_ratio:
            self.compact()

    def search(self, query, k):
        scores = self.vectors @ query
        order = np.argsort(-scores)[: k + len(self.tombstones)]
        live = [self.ids[i] for i in order if self.ids[i] not in self.tombstones]
        return live[:k]

    def compact(self):
        keep = [i for i, doc_id in enumerate(self.ids) if doc_id not in self.tombstones]
        print(f"  compaction: removing {len(self.ids) - len(keep)} of {len(self.ids)} vectors")
        self.ids = [self.ids[i] for i in keep]
        self.vectors = self.vectors[keep]
        self.tombstones.clear()

rng = np.random.default_rng(3)
vectors = rng.normal(size=(10, 8)).astype("float32")
index = TombstoneIndex(dim=8)
index.add([f"doc-{i}" for i in range(10)], vectors)

query = vectors[4]
print("Top 3:", index.search(query, 3))
index.delete("doc-4")
print("Top 3 after deleting doc-4:", index.search(query, 3))
print("Stored vectors:", len(index.ids), "tombstones:", len(index.tombstones))
index.delete("doc-1")
print("Stored vectors:", len(index.ids), "tombstones:", len(index.tombstones))
print("Top 3 after compaction:", index.search(query, 3))

```

Output:

```text
Top 3: ['doc-4', 'doc-8', 'doc-7']
Top 3 after deleting doc-4: ['doc-8', 'doc-7', 'doc-0']
Stored vectors: 10 tombstones: 1
  compaction: removing 2 of 10 vectors
Stored vectors: 8 tombstones: 0
Top 3 after compaction: ['doc-8', 'doc-7', 'doc-0']
```

### 7.2 Code explanation

- delete only adds the id to tombstones so it is instant and doc-4 vanishes from the very next search.
- search fetches k plus the number of tombstones candidates so it can still return k live results after skipping deleted ones.
- When tombstones reach 20 percent of stored entries compact rewrites the arrays without them and clears the tombstone set.
- Search results before and after compaction are identical. Only the storage changed.

### 7.3 Best coding practices

- Check tombstones in every search path including filtered and hybrid search.
- Over fetch candidates so deletes do not leave you with fewer than k results.
- Trigger compaction by deleted ratio rather than on every delete.
- Store a document id in metadata on every chunk so a whole document can be deleted with one filter.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Qdrant marks deleted points and its vacuum optimizer rebuilds segments when the deleted ratio passes deleted_threshold.
- Milvus records deletes separately and removes the data during compaction. Collections can also have a TTL so old data expires.
- Weaviate uses tombstones in its HNSW index and cleans them up in a background cycle.
- Chroma supports delete by ids and by where filters.
- FAISS supports remove_ids on flat and IVF indexes but not on HNSW indexes.

### 8.2 Frameworks

In LangChain vector stores expose delete with ids and the indexing API removes stale chunks automatically with its cleanup modes. In pgvector a SQL DELETE marks rows dead and PostgreSQL VACUUM reclaims the space including in the vector index.

### 8.3 Tools

Database metrics show segment counts and deleted entries. Elasticsearch shows docs.deleted in its index stats. Use these numbers to confirm that compaction keeps up with your delete rate.

### 8.4 When to use each

Use delete by id for single items. Use delete by filter for all chunks of a document or user. Drop a whole partition or collection when a tenant leaves. Use TTL for data with a natural expiry such as news or offers.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Deleted content disappears from search immediately.
- Each delete is cheap because the heavy work is batched in compaction.
- Delete by filter removes a whole document or user in one call.
- Compaction restores search speed and memory use.

### 9.2 Drawbacks

- Deleted data still uses memory and disk until compaction runs.
- A high deleted ratio slows search and can reduce graph index quality.
- Compaction uses CPU and IO and can affect live traffic.
- Data may survive in old snapshots and backups until they expire.

### 9.3 Trade-offs

Hard deleting right away frees space at once but is slow and not supported by every index. Soft delete is fast and safe but delays the real removal. For most systems soft delete plus threshold based compaction is the right balance. For legal erasure you also need a deadline by which compaction and backup expiry are complete.

### 9.4 Common mistakes

- Deleting the source document but not its chunks in the vector database.
- Deleting only some chunks of a document because chunk ids were not tracked.
- Never checking the deleted ratio so compaction falls far behind.
- Telling a user their data is erased while it still sits in snapshots with no expiry.

---

## 10. Best Practices

### 10.1 Industry standards

Attach document id tenant id and user id metadata to every chunk at ingestion so deletes can target them. Rely on the database's own tombstone and compaction features. Write down how long deleted data can survive in backups and enforce it.

### 10.2 Optimization techniques

Batch many deletes into one call with a filter or id list. Partition data by tenant or date so large deletes become partition drops. Schedule heavy compaction or index rebuilds at low traffic hours.

### 10.3 Performance recommendations

Keep the deleted ratio low. Alert when it passes the threshold your database uses and when search latency rises along with it.

---

## 11. Real Company Usage

### 11.1 Google

### 11.1 Qdrant

Qdrant hides deleted points immediately and its vacuum optimizer rebuilds a segment once the share of deleted points passes deleted_threshold which is 0.2 by default.

### 11.2 Milvus

Milvus stores deletes as separate delete records that are applied at query time and folded in by compaction. A collection TTL setting expires old entities automatically.

### 11.3 Weaviate

Weaviate marks deleted objects in its HNSW index with tombstones and a background cleanup reassigns their neighbours and removes them.

### 11.4 Elasticsearch and OpenSearch

Lucene marks deleted documents per segment and removes them when segments are merged. Index stats report docs.deleted so you can see how much space is waiting to be reclaimed.

### 11.5 PostgreSQL with pgvector

A DELETE marks rows as dead and VACUUM later frees their space and cleans up the HNSW or IVFFlat index entries.

### 11.6 FAISS

FAISS supports remove_ids for flat and IVF indexes. HNSW indexes do not support removal so applications filter deleted ids with an ID selector and rebuild the index from time to time.

A typical production system deletes by document or user id filter writes deletes to the log replicates them hides tombstoned ids from search and lets the database compact segments in the background. Backups expire on a fixed schedule so erasure is complete within a known time.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a deletion workflow for a small RAG index that handles single deletes document deletes and a full user erasure request with proof that the data is gone.

### 12.2 Step-by-step implementation

1. Load 2000 chunks into Chroma with metadata for doc_id and user_id.
2. Delete one chunk by id and one whole document with a where filter and confirm searches no longer return them.
3. Implement an erase_user function that deletes every chunk with that user_id and returns the count.
4. Extend the TombstoneIndex from section 7 to measure search time as the deleted ratio grows to 50 percent.
5. Write a short checklist of where else the user's data may live such as caches logs and backups.

### 12.3 Production-ready approach

In production use filters on stable metadata for deletes let the database handle tombstones and compaction track the deleted ratio and keep a written erasure procedure that covers backups caches and logs.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are deleted documents still answering questions because only some of their chunks were deleted searches returning fewer than k results after many deletes and deleted vectors coming back after a restore from an old snapshot.

### 13.2 Debugging techniques

If deleted content still appears search by its document id in metadata to find leftover chunks check the delete reached every replica and check whether the result came from a cache rather than the database.

### 13.3 Monitoring

Track deletes per hour the deleted ratio per collection compaction run time and search latency. A rising deleted ratio with flat compaction activity means cleanup is falling behind.

### 13.4 Logging

Log every delete with what was deleted by which service and why such as a user erasure request id. Keep these logs without the deleted content itself so you can prove the deletion without keeping the data.

### 13.5 Security

Restrict delete by filter permissions because a wrong filter can wipe a whole collection. Require a non empty filter in code and test filters with a count before running the delete.

### 13.6 Cost optimization

Compaction gives back memory and disk that tombstoned vectors still hold. Dropping whole partitions for expired tenants or old data is usually the cheapest way to delete at scale.

---

## 14. Summary

### 14.1 Key takeaways

- Soft delete hides a vector at once with a tombstone and hard delete removes it from storage.
- Compaction or vacuum reclaims space once the deleted ratio passes a threshold.
- Delete by metadata filter removes all chunks of a document or user in one call.
- Some indexes such as FAISS HNSW cannot remove single vectors and need a rebuild.

### 14.2 Important points to remember

- Always store document and user ids on every chunk so deletes can find them.
- Full erasure includes replicas snapshots backups and caches. This lesson completes the vector databases module.
- The next module covers ANN search algorithms starting with brute force search.

### 14.3 Quick revision

Deletion strategies remove vectors cleanly. Tombstones hide deleted vectors from search immediately and compaction later reclaims their space. Delete by filter keeps whole documents consistent and backups need an expiry for complete erasure. This completes the vector databases module. The next module covers ANN search algorithms starting with brute force search as the exact baseline.

