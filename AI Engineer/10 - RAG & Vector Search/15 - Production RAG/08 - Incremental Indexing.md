# Incremental Indexing

*AI Engineer › RAG & Vector Search › Production RAG* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/incremental-indexing

The previous lesson covered real-time updates which turn each source change into an event. This lesson covers incremental indexing: the bookkeeping that lets any sync job, whether event driven or scheduled, process only what changed instead of rebuilding the whole index.

![An existing index with new documents added without a full rebuild giving faster cheaper updates](../images/incremental-indexing/1785845485502-732168454.png)

*This is exactly what incremental indexing does: it adds new content without the cost of rebuilding the entire index.*

---

## 1. Introduction

### 1.1 What is it?

Incremental indexing updates an existing index by processing only the delta: documents that were added, changed or deleted since the last run. Unchanged documents are skipped completely, so they are not re-chunked or re-embedded.

To do this the indexer keeps a small record for every document it has indexed: its ID, a hash of its content and the IDs of the chunks it produced. This record store is often called a record manager. On each run the indexer compares the source with these records. A new ID means add. A different hash means re-index. The same hash means skip. An ID that is in the records but no longer in the source means delete its chunks.

### 1.2 Why does it exist?

Rebuilding a large index is slow and expensive. Re-embedding one million chunks with a hosted model costs real money and can take hours, and the index may be unavailable or stale while it rebuilds. If only 0.5 percent of documents changed today, a full rebuild wastes over 99 percent of that work.

### 1.3 Why should you learn it?

Incremental indexing is what makes frequent syncs affordable. The real-time pipeline from the previous lesson, a nightly sync and a reconciliation job all depend on the same idea: know exactly what was indexed and compare it with the source.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> When a library receives ten new books it adds ten catalogue entries. It does not reprint the catalogue for all fifty thousand books. When a book is withdrawn its entry is removed. Incremental indexing keeps the catalogue right with the least work.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A company's knowledge base has 80,000 documents and grows by a few hundred a day. A full nightly rebuild takes four hours and re-embeds everything. With incremental indexing the nightly job finishes in minutes and embeds only the few hundred new or edited documents.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without incremental indexing every sync would be a full rebuild. Real-time updates would be impractical, and deleted documents would only disappear when the next rebuild happened.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Incremental indexing | Updating an index by processing only added, changed and deleted documents |
| Full reindex | Rebuilding the whole index from every source document |
| Delta | The set of added, changed and deleted documents since the last run |
| Content hash | A fingerprint of a document's text used to tell whether it really changed |
| Record manager | A store of doc ID, content hash and chunk IDs for everything indexed |
| Watermark | The last updated_at timestamp processed, used to fetch only newer changes |
| Orphan chunk | A chunk whose source document was deleted or changed but is still in the index |

### 3.2 Fundamental principles

New documents are added to the existing index while unchanged documents stay exactly as they are. Changed documents have their old chunks replaced and deleted documents have their chunks removed.

![An existing index adding new documents only leaving existing index unchanged while new content gets added](../images/incremental-indexing/1785797679136-496788879.png)

*This add-only minimal-disruption pattern is exactly what defines incremental indexing avoiding the cost of touching content that has not actually changed.*

### 3.3 Important components

- The existing vector index from the vector database module.
- A record manager storing doc ID, content hash and chunk IDs for every indexed document.
- A change source: a full listing of source IDs and hashes, a watermark query on updated_at, or events.
- A sync step that adds, replaces and deletes chunks based on the comparison.
- A periodic full comparison to catch deletes and anything the fast path missed.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - List the source documents to consider, either all of them or those changed since the watermark.
> - Compute each document's content hash and compare it with the record manager.
> - Skip documents whose hash is unchanged.
> - For new or changed documents, chunk and embed them, insert the new chunks and delete the old chunk IDs.
> - Delete chunks for document IDs that are in the records but no longer in the source.
> - Update the record manager and the watermark only after the writes succeed.

### 4.2 Internal processing

There are two ways to find the delta. A watermark query asks the source for rows with updated_at after the last run. It is cheap but cannot see hard deletes and can miss rows that share the exact boundary timestamp. A hash comparison lists all source IDs and hashes and compares them with the records. It is slower to list but catches edits, deletes and false updates where updated_at changed but the text did not.

![Indexing approaches including full rebuild reprocessing everything from scratch and incremental processing only what changed](../images/incremental-indexing/1785797680663-303909798.png)

*This distinction is exactly what separates incremental indexing from the much more expensive full rebuild approach.*

### 4.3 Data flow

A full rebuild costs time proportional to the whole corpus on every run. Incremental indexing costs time proportional to the delta, plus a cheap comparison step. For a corpus that changes slowly the difference is often a hundredfold or more.

![Full rebuild on every small change being wasteful and slow at large scale and incremental indexing being efficient and fast at any scale](../images/incremental-indexing/1785797682120-787892339.png)

*This efficiency at scale is exactly the practical value that makes incremental indexing essential for any growing production RAG system.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Real-time updates from the previous lesson are incremental indexing driven by events, one document at a time. Scheduled syncs are incremental indexing driven by a comparison over many documents. Both use the same record manager and the same delete then insert logic.

![Real-time updates covered in previous lesson relying on incremental indexing to stay efficient](../images/incremental-indexing/1785797683674-175648291.png)

*This dependency confirms exactly why incremental indexing is such a natural essential follow-up to the real-time updates covered in the previous lesson.*

### 5.2 Component interaction

- Incremental indexing provides the bookkeeping behind the real-time updates from the previous lesson.
- It uses the upsert and delete operations from the vector database module.
- The embedding cache from earlier in this module means even a changed document only pays for its changed chunks.
- Versioning in the next lesson tracks which version of content, chunking and embedding model the index holds.

### 5.3 Scalability considerations

Incremental cost depends on the delta, but index structure still matters. HNSW indexes handle inserts well, while deletes are often soft deletes that leave gaps until compaction. IVF style indexes cluster vectors around centroids learned from old data, so heavy growth can lower recall until the index is retrained. Plan an occasional full rebuild or compaction even with incremental indexing.

### 5.4 Where it fits in production

Incremental indexing is the default for almost every production RAG system with growing or changing content. Full rebuilds are kept for changes that affect every chunk: a new embedding model, a new chunking strategy or new metadata fields.

---

## 6. Examples

### 6.1 Beginner example

Index three documents, run the sync again without changes and confirm nothing is embedded. Then edit one, add one and delete one and confirm only those are processed. The code in section 7 does exactly this.

### 6.2 Intermediate example

Replace the full listing with a watermark query on updated_at. Delete a row in the source and notice that the watermark job never sees it. Then add a weekly full comparison that removes orphan chunks. This shows why most pipelines combine both methods.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> LangChain's indexing API is a public example of this pattern. Its record manager stores a hash for each document and chunk. In incremental cleanup mode it skips unchanged content and removes old versions of changed documents. In full cleanup mode it also deletes anything not present in the current batch, which catches deleted sources.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable example with a record manager, content hashes and deletion handling. It uses an in memory Chroma collection and a stateless HashingVectorizer in place of a real embedding model so it runs offline.

```python
import hashlib

import chromadb
from sklearn.feature_extraction.text import HashingVectorizer

vectorizer = HashingVectorizer(n_features=256, alternate_sign=False, norm="l2")
stats = {"texts_embedded": 0}


def embed(texts):
    stats["texts_embedded"] += len(texts)
    return vectorizer.transform(texts).toarray().tolist()


def chunk(text, max_words=8):
    words = text.split()
    return [" ".join(words[i:i + max_words]) for i in range(0, len(words), max_words)]


def content_hash(text):
    return hashlib.sha256(text.encode()).hexdigest()[:16]


client = chromadb.EphemeralClient()
collection = client.get_or_create_collection("knowledge_base")
record_manager = {}


def sync(source_docs):
    added = updated = unchanged = deleted = 0
    for doc_id, text in source_docs.items():
        new_hash = content_hash(text)
        old = record_manager.get(doc_id)
        if old and old["hash"] == new_hash:
            unchanged += 1
            continue
        if old:
            collection.delete(ids=old["chunk_ids"])
            updated += 1
        else:
            added += 1
        chunks = chunk(text)
        ids = [f"{doc_id}:{new_hash}:{i}" for i in range(len(chunks))]
        collection.add(ids=ids, documents=chunks, embeddings=embed(chunks),
                       metadatas=[{"doc_id": doc_id} for _ in chunks])
        record_manager[doc_id] = {"hash": new_hash, "chunk_ids": ids}
    for doc_id in list(record_manager.keys() - source_docs.keys()):
        collection.delete(ids=record_manager.pop(doc_id)["chunk_ids"])
        deleted += 1
    print(f"added={added} updated={updated} unchanged={unchanged} deleted={deleted} "
          f"chunks_in_index={collection.count()} texts_embedded_so_far={stats['texts_embedded']}")


docs = {
    "returns": "Items can be returned within 30 days of delivery if unused and in original packaging.",
    "shipping": "Standard shipping takes 3 to 5 working days across India.",
    "warranty": "Electronics carry a one year manufacturer warranty from the invoice date.",
}
sync(docs)
sync(docs)

docs["shipping"] = "Standard shipping takes 2 to 4 working days across India. Express takes 1 day in metro cities."
docs["cod"] = "Cash on delivery is available for orders below 10000 rupees."
del docs["warranty"]
sync(docs)
```

Output:

```text
added=3 updated=0 unchanged=0 deleted=0 chunks_in_index=6 texts_embedded_so_far=6
added=0 updated=0 unchanged=3 deleted=0 chunks_in_index=6 texts_embedded_so_far=6
added=1 updated=1 unchanged=1 deleted=1 chunks_in_index=7 texts_embedded_so_far=11
```

The first run embeds six chunks. The second run embeds nothing because every hash matches. The third run embeds only the five chunks of the edited shipping page and the new COD page, and removes the warranty page's chunks. A full rebuild would have re-embedded every chunk on every run.

### 7.2 Code explanation

- content_hash fingerprints each document so a sync can tell a real edit from a document that was only touched.
- record_manager maps doc ID to its hash and chunk IDs. In production this lives in a database such as PostgreSQL or SQLite, not in memory.
- For a changed document the old chunk IDs from the record are deleted and new chunks are added with IDs that include the new hash.
- Document IDs present in the records but missing from the source are deleted, which a timestamp watermark alone cannot detect.

### 7.3 Best coding practices

- Keep the record manager durable and update it only after the vector store writes succeed.
- Hash the normalised text and the metadata that affects retrieval, such as access rules.
- Use a watermark for speed but run a periodic full comparison to catch deletes.
- When using a watermark, query with an overlap such as updated_at greater than or equal to the last value minus a few minutes and rely on hashes to skip repeats.
- Batch embedding calls across all changed chunks in a run.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangChain's indexing API with a SQL record manager supports none, incremental and full cleanup modes.
- LlamaIndex IngestionPipeline with a docstore detects duplicate and changed documents by hash and can upsert them.
- Vector databases such as Qdrant, Pinecone, Weaviate, Milvus and pgvector provide upsert and delete by ID.
- Change data capture tools such as Debezium provide a stream of inserts, updates and deletes.

### 8.2 Frameworks

RAG frameworks provide incremental indexing helpers, but they only work if every document has a stable ID. Choose IDs from the source system, such as a page ID or file path, not random IDs generated at load time.

### 8.3 Tools

Pipeline dashboards should show delta size per run, documents skipped, chunks deleted and run duration. Data orchestration tools such as Airflow or Dagster are often used to schedule the sync and the periodic reconciliation.

### 8.4 When to use each

Use incremental syncs for daily operations. Use a full rebuild, preferably into a new index that you switch to when ready, when changing the embedding model, chunking or index type.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Cost and time scale with the delta, not the corpus size.
- Allows frequent syncs and real-time updates.
- Handles deletes cleanly when combined with a full comparison.

### 9.2 Drawbacks

- Needs stable document IDs and a reliable record manager.
- Watermark based detection misses hard deletes.
- Some index types degrade with many incremental changes and need periodic compaction or retraining.

### 9.3 Trade-offs

Incremental indexing trades extra bookkeeping for far cheaper and faster syncs. The bookkeeping is the part that must be correct, because a lost record leads to orphan chunks or duplicates.

### 9.4 Common mistakes

- Generating random IDs at load time so every run looks like all new documents and creates duplicates.
- Relying only on updated_at and never removing deleted documents.
- Advancing the watermark before the writes succeed so a failed run loses changes.
- Deleting by document ID without deleting the chunk IDs that belong to it.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is stable source IDs, content hashing, a durable record manager, fast incremental runs and a scheduled full comparison, with full rebuilds reserved for model or chunking changes.

### 10.2 Optimization techniques

Hash at chunk level as well as document level. When one paragraph of a long document changes, only its chunks need new embeddings, especially with an embedding cache in front of the model.

### 10.3 Performance recommendations

Run a periodic consistency check: count documents in the source and in the record manager and sample a few chunks to confirm their text matches the source.

---

## 11. Real Company Usage

### 11.1 LangChain

LangChain's indexing API documents a record manager that tracks document hashes and write times so that re-indexing skips unchanged content and cleans up outdated chunks.

### 11.2 LlamaIndex

LlamaIndex documents document management in its IngestionPipeline, where a docstore stores document hashes so that re-running ingestion only processes new or changed documents.

### 11.3 Elasticsearch and OpenSearch

Search engines built on Lucene write new segments for added documents and mark deleted ones, merging segments in the background. This is incremental indexing at the storage level.

### 11.4 Vector databases

Qdrant, Pinecone, Weaviate and Milvus document upsert and delete operations that let you change individual vectors without rebuilding the collection.

### 11.5 Debezium

Debezium streams inserts, updates and deletes from databases, giving an exact delta including deletions without a full comparison.

### 11.6 Data orchestration tools

Airflow and Dagster are widely used to schedule incremental sync jobs and track which partitions of data have already been processed.

### 11.7 Production architecture

A typical production RAG system runs incremental syncs on a schedule or from events, keeps a record manager in a SQL database, runs a weekly full comparison to remove orphans and does full rebuilds into a new index only when the model or chunking changes.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an incremental indexing pipeline and compare its cost with a full rebuild as the corpus grows.

### 12.2 Step-by-step implementation

1. Index 1,000 small documents with stable IDs and a record manager.
2. Change 10, add 10 and delete 10 documents.
3. Run a full rebuild and an incremental sync and compare time and texts embedded.
4. Confirm both produce the same set of chunks by comparing IDs and texts.
5. Simulate a crash before the record update and confirm the next run recovers correctly.

### 12.3 Production-ready approach

A production ready approach uses a durable record manager, hashes at document and chunk level, watermark runs for speed, scheduled full comparisons for deletes and alerts when delta size suddenly jumps.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a loader that creates a new random ID for each document on every run. The record manager never finds a match, so every run adds a full duplicate copy of the corpus and retrieval returns the same chunk several times.

### 13.2 Debugging techniques

If results show text that no longer exists in the source, look for orphan chunks: search the index by doc_id and compare with the record manager and the source. If you see duplicates, check whether document IDs are stable across runs.

### 13.3 Monitoring

Monitor delta size, run duration, chunk count against expected count and the number of orphans found by each reconciliation. A sudden delta of the whole corpus usually means IDs or hashing changed.

### 13.4 Logging

Log each run's watermark, counts of added, updated, unchanged and deleted documents and any failed document IDs.

### 13.5 Security

Include access control metadata in what you hash. If a document's permissions change but its text does not, a text only hash would skip it and the index would keep the old permissions.

### 13.6 Cost optimization

Incremental indexing usually cuts embedding cost by orders of magnitude compared with nightly full rebuilds. Chunk level hashing and an embedding cache cut it further for long documents with small edits.

---

## 14. Summary

### 14.1 Key takeaways

- Incremental indexing processes only added, changed and deleted documents.
- A record manager with stable IDs and content hashes makes it possible.
- Watermarks are fast but miss deletes; full comparisons catch them.
- Full rebuilds are still needed for embedding model or chunking changes.

### 14.2 Important points to remember

- Use stable source IDs, never random ones.
- Update the record manager and watermark only after writes succeed.
- Include permissions in the hash.
- The next lesson covers versioning which tracks versions of content, chunking and models in the index.

### 14.3 Quick revision

Incremental indexing keeps an index current by comparing the source with a record of what was indexed and touching only the delta. Hashes detect real changes, full comparisons catch deletes, and full rebuilds are saved for model or chunking changes. The next lesson covers versioning and how to track versions of content and indexes over time.

