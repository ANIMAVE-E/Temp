# Vector Updates

*AI Engineer › RAG & Vector Search › Vector Databases* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/vector-updates

The previous lesson covered persistence ensuring stored data survives restarts and failures. This lesson covers vector updates changing embeddings that are already stored in the database.

![Underlying data changing with the existing vector updated so the index stays consistent](../images/vector-updates/1785844840181-128265845.png)

*This is exactly what vector updates handle: keeping the index in sync as the underlying data changes.*

---

## 1. Introduction

### 1.1 What is it?

A vector update changes what is stored for an id that already exists. It can replace the embedding because the text changed or only change metadata such as a price or a status. Most databases expose this as upsert which inserts the record if the id is new and replaces it if the id already exists.

### 1.2 Why does it exist?

Source content keeps changing. Policies get edited product prices change and help articles are rewritten. If the stored vector still represents the old text a RAG assistant retrieves the old chunk and confidently answers with outdated facts. Updates keep the index in step with the source of truth.

### 1.3 Why should you learn it?

Keeping a vector index fresh is one of the main day two jobs of an AI engineer. You need to know how to detect what changed re-embed only that part clean up chunks that no longer exist and handle the special case of switching to a new embedding model.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A railway enquiry board shows train timings. When a train is rescheduled the staff change that one line on the board. They do not repaint the whole board and they do not leave the old timing next to the new one. A vector update does the same. It replaces just the changed chunk and removes the outdated one.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An insurance company in Chennai changes its claim settlement time from 30 days to 15 days in its policy PDF. The support bot keeps saying 30 days because the old chunk is still in the vector database. A sync job that re-embeds changed chunks and removes stale ones fixes this within minutes of the PDF being published.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without an update process the vector database slowly drifts away from the real documents. Users get wrong answers and nobody notices until a complaint arrives. A reliable update process makes freshness measurable and automatic.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Vector update | Changing the stored embedding or metadata for an existing id |
| Upsert | Insert if the id is new and replace if it already exists |
| Metadata only update | Changing payload fields such as price without re-embedding the text |
| Delete and reinsert | How many indexes apply an update internally by removing the old entry and adding a new one |
| Content hash | A fingerprint such as SHA-256 of a chunk's text used to detect whether it changed |
| Stale chunk | A chunk still in the index whose text no longer exists in the source document |
| Re-embedding | Computing a new vector for changed text or for all text after a model change |

### 3.2 Fundamental principles

When source content changes it gets re-embedded into a new embedding vector which then replaces the stored vector. Two rules keep this correct. Use stable ids so the same chunk always maps to the same record. Use the same embedding model for every vector in a collection because vectors from different models are not comparable.

![Source content changing getting re-embedded into a new embedding vector and updating the stored vector](../images/vector-updates/1785789742750-557159044.png)

*This exact flow is what keeps a vector database aligned with its constantly changing source content.*

### 3.3 Important components

- The source documents and a way to know when they change such as a timestamp a webhook or a content hash.
- A chunker that splits documents the same way every time so chunk ids stay stable.
- The same embedding model used when the collection was built.
- The vector database upsert update and delete operations.
- A record of what is currently indexed such as hashes per chunk id.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Detect that a source document changed using a timestamp an event or a content hash.
> - Chunk the new version with the same chunker settings.
> - Compare chunk hashes with the stored ones and keep only new or changed chunks.
> - Re-embed those chunks with the same model and upsert them.
> - Delete chunks of this document that no longer exist in the new version.
> - Update metadata only fields without re-embedding when only metadata changed.

### 4.2 Internal processing

Vector databases usually offer an in-place style update API but inside the index many implement it as delete and reinsert. HNSW graphs for example mark the old node as deleted and insert a new node with new links. Lucene based engines such as Elasticsearch write a new document version and mark the old one deleted. Either way the change becomes searchable quickly but the old entry still takes space until cleanup.

![Vector update strategies including in-place update and delete and reinsert](../images/vector-updates/1785789744320-972431452.png)

*Choosing between these two strategies often depends on how the underlying index structure handles direct modification.*

### 4.3 Data flow

Frequent updates leave many deleted entries behind inside the index. Over time this slows search and can reduce graph quality so databases run background compaction or segment merges and some teams rebuild the index on a schedule. The next lesson covers this cleanup in detail.

![A vector being updated the index structure being affected and the index getting partially rebuilt](../images/vector-updates/1785789747288-51645311.png)

*This partial rebuild step is exactly why frequent vector updates can add meaningful overhead to a vector database.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

If content is updated but its vector is not a search returns a stale outdated chunk. If both are updated together a search returns the current chunk. The update pipeline sits between your document store and the vector database and keeps the two in sync.

![Content updated with vector not updated resulting in stale vector returned in search versus content updated with vector also updated resulting in accurate vector returned in search](../images/vector-updates/1785789745784-711697906.png)

*This contrast makes clear exactly why vector updates matter as much as updating the source content itself.*

### 5.2 Component interaction

- Persistence from the previous lesson makes sure an update is logged before it is confirmed.
- The indexes from earlier in this module decide how expensive an update is. Flat indexes update cheaply while graph indexes do more work per change.
- Deletion strategies covered in the next lesson explain how replaced entries are finally removed.
- Embedding model choice from the embeddings module matters because a model change forces a full re-embed.

### 5.3 Scalability considerations

Updating a few thousand chunks a day is easy. Updating millions needs batching rate limits on the embedding API and attention to index cleanup. Content hashes usually cut the work a lot because most edits touch only a few chunks of a long document.

### 5.4 Where it fits in production

Product catalogues help centres policy documents and news sites all need regular updates. Teams usually run a sync job on a schedule or trigger it from a content management system webhook whenever a document is published.

---

## 6. Examples

### 6.1 Beginner example

Upsert and metadata update in Chroma. p1 is replaced with new text and a new vector p2 is inserted and then only p2's price changes.

```python
import chromadb

client = chromadb.EphemeralClient()
products = client.create_collection("products", configuration={"hnsw": {"space": "cosine"}})

products.add(ids=["p1"], embeddings=[[1.0, 0.0, 0.0]],
             documents=["Blue cotton kurta"], metadatas=[{"price": 799}])

products.upsert(
    ids=["p1", "p2"],
    embeddings=[[0.0, 1.0, 0.0], [0.0, 0.0, 1.0]],
    documents=["Green cotton kurta", "Red silk saree"],
    metadatas=[{"price": 749}, {"price": 2499}],
)

products.update(ids=["p2"], metadatas=[{"price": 1999}])

print("Count:", products.count())
rows = products.get(ids=["p1", "p2"], include=["documents", "metadatas"])
for doc_id, text, meta in zip(rows["ids"], rows["documents"], rows["metadatas"]):
    print(doc_id, text, meta)

hit = products.query(query_embeddings=[[0.0, 1.0, 0.0]], n_results=1)
print("Nearest to the green vector:", hit["documents"][0][0])

```

Output:

```text
Count: 2
p1 Green cotton kurta {'price': 749}
p2 Red silk saree {'price': 1999}
Nearest to the green vector: Green cotton kurta
```

upsert replaced p1 completely and created p2. update changed only the price of p2 without sending a new embedding which is the cheap path when text has not changed.

### 6.2 Intermediate example

Incremental sync with the LangChain indexing API. A record manager remembers a hash of every indexed chunk so only changed chunks are embedded and removed chunks are deleted.

```python
from langchain_core.documents import Document
from langchain_core.embeddings import DeterministicFakeEmbedding
from langchain_core.indexing import InMemoryRecordManager, index
from langchain_core.vectorstores import InMemoryVectorStore

store = InMemoryVectorStore(embedding=DeterministicFakeEmbedding(size=64))
records = InMemoryRecordManager(namespace="faq")
records.create_schema()

v1 = [
    Document(page_content="Refunds take 7 working days.", metadata={"source": "refunds.md"}),
    Document(page_content="Refunds go back to the original UPI ID.", metadata={"source": "refunds.md"}),
    Document(page_content="Orders ship in 2 days.", metadata={"source": "shipping.md"}),
]

def sync(docs):
    return index(docs, records, store, cleanup="incremental", source_id_key="source", key_encoder="sha256")

print("First load:", sync(v1))

v2 = [
    Document(page_content="Refunds take 3 working days.", metadata={"source": "refunds.md"}),
    Document(page_content="Refunds go back to the original UPI ID.", metadata={"source": "refunds.md"}),
]
print("refunds.md edited:", sync(v2))
print("Run again:", sync(v2))
for doc in sorted(store.similarity_search("refund", k=10), key=lambda d: d.page_content):
    print(" ", doc.page_content)

```

Output:

```text
First load: {'num_added': 3, 'num_updated': 0, 'num_skipped': 0, 'num_deleted': 0}
refunds.md edited: {'num_added': 1, 'num_updated': 0, 'num_skipped': 1, 'num_deleted': 1}
Run again: {'num_added': 0, 'num_updated': 0, 'num_skipped': 2, 'num_deleted': 0}
  Orders ship in 2 days.
  Refunds go back to the original UPI ID.
  Refunds take 3 working days.
```

On the edit one changed chunk was added and its old version deleted while the unchanged chunk was skipped. shipping.md was not touched because incremental cleanup only removes old chunks of sources that appear in the current batch. DeterministicFakeEmbedding stands in for a real embedding model so the example runs offline.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An e-commerce catalogue changes prices many times a day but descriptions rarely. Teams store price and stock as metadata and update them with metadata only calls such as set_payload in Qdrant and re-embed the description only when its text actually changes. This keeps embedding costs low while search filters always see the latest price.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example of a sync function that uses content hashes to re-embed only changed chunks and to delete stale ones. A small hashing embedder stands in for a real model.

```python
import hashlib

import numpy as np

DIM = 64

def embed(text):
    vec = np.zeros(DIM)
    for word in text.lower().replace(".", "").split():
        vec[int(hashlib.md5(word.encode()).hexdigest(), 16) % DIM] += 1
    return vec / (np.linalg.norm(vec) or 1)

class VectorIndex:
    def __init__(self):
        self.vectors, self.texts, self.hashes = {}, {}, {}
        self.embed_calls = 0

    def sync_document(self, doc_id, text):
        chunks = [line.strip() for line in text.split("\n") if line.strip()]
        wanted = {f"{doc_id}#{n}": chunk for n, chunk in enumerate(chunks)}
        stats = {"added": 0, "updated": 0, "skipped": 0, "deleted": 0}

        for chunk_id, chunk in wanted.items():
            digest = hashlib.sha256(chunk.encode()).hexdigest()
            if self.hashes.get(chunk_id) == digest:
                stats["skipped"] += 1
                continue
            stats["updated" if chunk_id in self.vectors else "added"] += 1
            self.vectors[chunk_id] = embed(chunk)
            self.texts[chunk_id] = chunk
            self.hashes[chunk_id] = digest
            self.embed_calls += 1

        stale = [cid for cid in self.vectors if cid.startswith(doc_id + "#") and cid not in wanted]
        for cid in stale:
            del self.vectors[cid], self.texts[cid], self.hashes[cid]
        stats["deleted"] = len(stale)
        return stats

    def search(self, query, k=1):
        q = embed(query)
        ranked = sorted(self.vectors, key=lambda cid: -float(self.vectors[cid] @ q))
        return [(cid, self.texts[cid]) for cid in ranked[:k]]

index = VectorIndex()
v1 = """Refunds take 7 working days.
Refunds go to the original UPI ID.
Cash on delivery orders get store credit."""
print("v1:", index.sync_document("refund-policy", v1))
print(index.search("how many days for refunds"))

v2 = """Refunds take 3 working days.
Refunds go to the original UPI ID."""
print("v2:", index.sync_document("refund-policy", v2))
print(index.search("how many days for refunds"))
print("Chunks left:", sorted(index.texts))
print("Embedding calls so far:", index.embed_calls)
print("v2 again:", index.sync_document("refund-policy", v2))

```

Output:

```text
v1: {'added': 3, 'updated': 0, 'skipped': 0, 'deleted': 0}
[('refund-policy#0', 'Refunds take 7 working days.')]
v2: {'added': 0, 'updated': 1, 'skipped': 1, 'deleted': 1}
[('refund-policy#0', 'Refunds take 3 working days.')]
Chunks left: ['refund-policy#0', 'refund-policy#1']
Embedding calls so far: 4
v2 again: {'added': 0, 'updated': 0, 'skipped': 2, 'deleted': 0}
```

### 7.2 Code explanation

- embed is a toy bag of words embedder so the example runs offline. In real code call your embedding model here.
- sync_document splits the text into chunks and gives each a stable id made of the document id and the chunk number.
- A chunk is re-embedded only when its SHA-256 hash differs from the stored one. Unchanged chunks are skipped.
- Chunks of this document that are no longer present are deleted. Without this step the old cash on delivery line would keep showing up in search.
- Running the same version again does no work at all which makes the sync safe to run on a schedule.

### 7.3 Best coding practices

- Use stable deterministic ids for chunks so upserts replace instead of duplicating.
- Always delete stale chunks of an edited document not only add new ones.
- Batch embedding calls and upserts to respect API rate limits.
- Ids based on position shift when text is inserted at the top. Ids based on content hashes avoid that at the cost of more deletes and inserts.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Qdrant upsert replaces points by id and set_payload updates metadata only.
- Pinecone upsert overwrites a record with the same id and update can change metadata.
- Milvus upsert replaces entities by primary key and works internally as a delete plus an insert.
- Chroma provides add upsert and update on collections.
- Weaviate supports replacing or patching objects by id.

### 8.2 Frameworks

LangChain has an indexing API with a record manager that tracks content hashes and supports incremental and full cleanup modes. LlamaIndex supports refreshing documents in an index by document id and hash. Both save you from writing the change detection shown above by hand.

### 8.3 Tools

Change detection can come from database change data capture tools from webhooks in a content management system or from a scheduled job that compares file hashes or last modified times in storage such as S3.

### 8.4 When to use each

Use metadata only updates when just fields like price status or tags change. Use upsert with re-embedding when text changes. Use a full rebuild into a new collection when you change the embedding model or chunking strategy.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Keeps answers current without rebuilding the whole index.
- Content hashes avoid paying to re-embed unchanged chunks.
- Metadata only updates are cheap and immediate.
- Stale chunk cleanup removes contradictions between old and new text.

### 9.2 Drawbacks

- Updates leave deleted entries inside the index until compaction runs.
- Graph indexes such as HNSW do more work per update than flat indexes.
- A chunker change can shift every chunk id and force a near full re-embed.
- Updates are only as fresh as the change detection that triggers them.

### 9.3 Trade-offs

Per document upserts keep the index fresh with small steady work but leave fragmentation behind. A full rebuild gives a clean index but costs a lot and needs a safe switch over. Most teams use incremental updates daily and a full rebuild only for model or chunking changes.

### 9.4 Common mistakes

- Upserting the new chunks of an edited document but never deleting the chunks that disappeared.
- Generating random ids for chunks so every sync creates duplicates.
- Re-embedding new text with a different model from the rest of the collection.
- Re-embedding everything on every run when only a few documents changed.

---

## 10. Best Practices

### 10.1 Industry standards

Make the sync idempotent so running it twice changes nothing. Store the content hash and the embedding model name with every chunk. Treat a model change as a migration into a new collection not as a series of updates.

### 10.2 Optimization techniques

For a model change build the new collection in the background then switch traffic with a collection alias which Qdrant Milvus and Elasticsearch all support. This gives zero downtime and an easy rollback.

### 10.3 Performance recommendations

Batch upserts into groups of a few hundred and watch search latency during large update runs. Schedule big re-embedding jobs at low traffic hours and let compaction catch up afterwards.

---

## 11. Real Company Usage

### 11.1 Google

### 11.1 Pinecone

Pinecone's upsert writes a record and overwrites any existing record with the same id. Its documentation recommends stable ids such as document id plus chunk number so that edits replace old chunks.

### 11.2 Qdrant

Qdrant upsert replaces whole points while set_payload and overwrite_payload change only metadata. Collection aliases let a new collection built with a new model replace the old one in a single switch.

### 11.3 Milvus

Milvus provides upsert by primary key. Internally it deletes the old entity and inserts the new one and background compaction later removes the old data.

### 11.4 Elasticsearch and OpenSearch

Lucene segments are immutable so an update writes a new document version and marks the old one deleted. Changes become searchable after a refresh which happens every second by default.

### 11.5 LangChain indexing API

LangChain's index function with a record manager skips unchanged documents re-embeds changed ones and cleans up removed ones with the incremental or full cleanup modes.

### 11.6 Chroma

Chroma collections offer upsert to insert or replace by id and update to change embeddings documents or metadata of existing ids.

A typical production system listens to document change events computes chunk hashes re-embeds only changed chunks upserts them deletes stale chunks and logs every change. Model changes are handled by building a new collection and switching an alias.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a document sync job for a folder of Markdown files that keeps a vector index fresh as files are edited added and removed.

### 12.2 Step-by-step implementation

1. Read every .md file in a folder and chunk it by paragraph.
2. Use the sync_document logic from section 7 or the LangChain indexing API with a real or fake embedding model.
3. Edit one file add a new file and delete another then run the sync again.
4. Print how many chunks were added updated skipped and deleted.
5. Search for a fact that was edited and confirm the old version never appears.

### 12.3 Production-ready approach

In production run the sync from a queue or a scheduled job store chunk hashes in a durable record store and alert when the number of failed updates or the age of the oldest pending change grows.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are duplicate chunks from random ids stale chunks left behind after an edit and mixed embedding models in one collection after someone changed the model name in config.

### 13.2 Debugging techniques

If search returns outdated text fetch all chunks for that document id and compare their hashes and timestamps with the source. If you find two versions of a chunk the cleanup step did not run or ids were not stable.

### 13.3 Monitoring

Track the time between a source change and its index update the number of chunks per document and the share of chunks embedded with the current model version.

### 13.4 Logging

Log each sync with the document id counts of added updated skipped and deleted chunks and the embedding model version. These logs answer when did this chunk last change.

### 13.5 Security

Only the sync service should have write access to the collection. Validate source documents before indexing so a bad edit cannot inject misleading text that your assistant will retrieve.

### 13.6 Cost optimization

Content hashes and metadata only updates avoid most embedding cost. Re-embed in batches and use cheaper batch embedding endpoints where your provider offers them for large backfills.

---

## 14. Summary

### 14.1 Key takeaways

- A vector update replaces the embedding or metadata stored for an existing id usually through upsert.
- Content hashes detect changed chunks so only those are re-embedded.
- Stale chunks of an edited document must be deleted or old facts keep appearing.
- Many indexes apply updates as delete and reinsert so cleanup is needed later.

### 14.2 Important points to remember

- Use stable chunk ids and the same embedding model for the whole collection.
- Handle a model change with a new collection and an alias switch.
- The next lesson covers deletion strategies which remove vectors cleanly and reclaim their space.

### 14.3 Quick revision

Vector updates keep a vector database in step with changing content. Detect changes with hashes re-embed only changed chunks upsert them by stable id and delete chunks that disappeared. Use metadata only updates for fields like price and a new collection for model changes. The next lesson covers deletion strategies which remove vectors cleanly when content is no longer needed.

