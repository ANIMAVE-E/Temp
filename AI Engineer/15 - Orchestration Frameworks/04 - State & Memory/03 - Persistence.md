# Persistence

*AI Engineer › Orchestration Frameworks › State & Memory* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/orchestration-frameworks/persistence

The previous lesson covered compression reducing the storage size of embeddings. This lesson covers persistence ensuring that stored data survives restarts and failures instead of disappearing.

![Vectors in memory saved to durable storage surviving a restart or crash](../images/persistence/1785844838580-301652602.png)

*This is exactly what persistence does: it ensures vector data survives beyond a single running process.*

---

## 1. Introduction

### 1.1 What is it?

Persistence means a vector database keeps its vectors metadata and index on durable storage such as an SSD or object storage so they survive a process restart a crash or a power cut. Search may still run from RAM but RAM is treated as a fast cache that can always be rebuilt from disk.

### 1.2 Why does it exist?

Many vector search tools start in memory. A FAISS index or a Chroma EphemeralClient lives only inside the running Python process. When that process stops everything is gone and you must embed and index your documents again which can cost hours and real API money for a large corpus.

### 1.3 Why should you learn it?

Every RAG system you deploy must restart cleanly after a deploy or crash. Knowing how write-ahead logs snapshots and index files work helps you pick the right settings avoid silent data loss and estimate how long recovery takes.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A kirana shop owner writes every sale in a ledger as it happens. Once a month he copies the totals into a fresh book and starts a new ledger. If the shop loses power he still has the last monthly book plus the ledger pages since then. A vector database works the same way. The write-ahead log is the ledger and the snapshot is the monthly book.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A startup in Pune builds a support bot on an in memory FAISS index. Every deploy restarts the server and the index is rebuilt by re-embedding 2 million chunks which takes three hours and costs embedding API credits each time. Saving the index to disk and loading it at startup brings the restart down to under a minute.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without persistence every restart means rebuilding from the source documents and every crash loses writes that were never saved. With persistence the database recovers to the last confirmed write on its own.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Persistence | Keeping data on durable storage so it survives restarts and failures |
| Write-ahead log (WAL) | An append only file where each change is written before it is applied and confirmed |
| fsync | An operating system call that forces buffered file data onto the physical disk |
| Snapshot | A full copy of the database state at one point in time |
| Recovery | Loading the latest snapshot and replaying log entries written after it |
| Durability | The promise that a confirmed write will not be lost after a crash |
| Memory mapping | Letting the operating system page parts of an on disk file into RAM on demand |

### 3.2 Fundamental principles

Data kept only in memory is lost on restart or crash while data persisted to disk survives both. The key rule is write first then confirm. A database may confirm a write only after the change is safely in the log on disk. Everything else such as the in memory index can be rebuilt from the log and the snapshot.

![In-memory only data being lost on restart or crash and persisted to disk data surviving restart and crash](../images/persistence/1785789649272-261860592.png)

*This contrast is exactly why persistence matters for any production vector database.*

### 3.3 Important components

- The in memory vectors and index used for fast search.
- A write-ahead log that records every insert update and delete in order.
- Periodic snapshots or segment files that hold the full state so the log can be trimmed.
- Saved index files such as an HNSW graph so it does not have to be rebuilt on every start.
- Backups copied to another machine or object storage.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A new vector arrives.
> - The database appends the change to the write-ahead log and forces it to disk with fsync.
> - It applies the change to the in memory data and index.
> - Only now does it confirm the write to the client.
> - From time to time it writes a snapshot and trims the log.
> - After a crash it loads the latest snapshot and replays the log entries written after it.

### 4.2 Internal processing

The order matters. A write is logged to disk applied in memory and only then acknowledged. Calling flush in Python moves data from the program into the operating system buffer but the data can still be lost in a power cut. Only fsync asks the operating system to put it on the physical disk. Databases often group several writes into one fsync to keep this fast.

![A new vector arriving being written to memory written to a disk log and then acknowledged](../images/persistence/1785789650818-751651932.png)

*This exact sequence writing to disk before acknowledging is what guarantees a write is not lost even if a crash happens immediately after.*

### 4.3 Data flow

When a server crashes it restarts loads the latest snapshot from disk and then replays every complete log entry written after that snapshot. A log entry that was only half written during the crash is ignored because it was never confirmed to the client.

![A server crashing restarting reading persisted data from disk and becoming fully recovered](../images/persistence/1785789653048-844659.png)

*This recovery flow is exactly how persistence protects against data loss during unexpected failures.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Snapshots alone are simple but lose every write since the last snapshot. A write-ahead log alone loses nothing but recovery gets slower as the log grows. Real systems combine both. The log gives fine grained durability and regular snapshots keep the log short.

![Periodic snapshots and write-ahead log both being common persistence strategies](../images/persistence/1785789654590-712399538.png)

*These two strategies are often combined in real systems using a write-ahead log for fine-grained durability and periodic snapshots to keep recovery fast.*

### 5.2 Component interaction

- Replication from earlier in this module protects against losing a whole machine. Persistence protects one machine's data across restarts. You need both.
- Compressed codes from the previous lesson are persisted along with the original vectors used for rescoring.
- Vector updates covered in the next lesson and deletes after it are also log entries and must be persisted before they are confirmed.
- Index files matter as much as raw vectors. Rebuilding a large HNSW graph can take far longer than loading it.

### 5.3 Scalability considerations

Recovery time grows with the size of the snapshot and the length of the log. Large systems keep logs short with frequent snapshots or immutable segment files. Some keep vectors in memory mapped files so a restart can begin serving before all data is loaded into RAM.

### 5.4 Where it fits in production

Every production vector database runs with persistence on. In development use a persistent mode too such as chromadb.PersistentClient or a saved FAISS index so that restarting your notebook does not force you to re-embed everything.

---

## 6. Examples

### 6.1 Beginner example

Saving a FAISS index to a file and loading it back. Without write_index this index would vanish when the Python process ends.

```python
import os
import tempfile

import faiss
import numpy as np

rng = np.random.default_rng(7)
vectors = rng.random((1000, 64)).astype("float32")
query = vectors[:1]

index = faiss.IndexHNSWFlat(64, 32)
index.add(vectors)
before = index.search(query, 3)[1]

path = os.path.join(tempfile.mkdtemp(), "faq.index")
faiss.write_index(index, path)
del index

loaded = faiss.read_index(path)
after = loaded.search(query, 3)[1]
print("Vectors in loaded index:", loaded.ntotal)
print("File size MB:", round(os.path.getsize(path) / 1e6, 2))
print("Same results after reload:", (before == after).all())

```

Output:

```text
Vectors in loaded index: 1000
File size MB: 0.53
Same results after reload: True
```

The whole HNSW graph is saved so loading it is far faster than building it again. FAISS itself has no write-ahead log so vectors added after the last write_index call are lost on a crash.

### 6.2 Intermediate example

Using Chroma in persistent mode. PersistentClient stores data in a folder on disk so a new client opened on the same path sees the same collection.

```python
import tempfile
import chromadb

path = tempfile.mkdtemp()

client = chromadb.PersistentClient(path=path)
docs = client.get_or_create_collection("faq", configuration={"hnsw": {"space": "cosine"}})
docs.add(
    ids=["refund", "shipping", "gst"],
    embeddings=[[0.9, 0.1, 0.0], [0.1, 0.9, 0.0], [0.0, 0.2, 0.9]],
    documents=["Refunds take 5 days", "Shipping takes 2 days", "GST invoice is emailed"],
)
del client, docs

reopened = chromadb.PersistentClient(path=path)
faq = reopened.get_collection("faq")
print("Count after reopening:", faq.count())
result = faq.query(query_embeddings=[[1.0, 0.0, 0.0]], n_results=1)
print("Top match:", result["documents"][0][0])

```

Output:

```text
Count after reopening: 3
Top match: Refunds take 5 days
```

The embeddings are passed in directly so no model is downloaded. To see a real restart run the add part and the query part as two separate scripts. EphemeralClient would keep everything in memory only.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Qdrant writes every change to a write-ahead log before applying it and offers a snapshot API to copy a collection elsewhere. Milvus writes incoming data to a log service and stores sealed segments and index files in object storage such as S3 or MinIO. Restarting a node in either system replays or reloads this data instead of re-embedding documents.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example of a small vector store with a write-ahead log fsync and snapshots. It simulates a crash in the middle of a write and then recovers.

```python
import json
import os
import tempfile

class DurableVectorStore:
    def __init__(self, folder):
        self.wal_path = os.path.join(folder, "wal.log")
        self.snapshot_path = os.path.join(folder, "snapshot.json")
        self.vectors = {}
        self.recover()
        self.wal = open(self.wal_path, "a")

    def upsert(self, doc_id, vector):
        entry = json.dumps({"op": "upsert", "id": doc_id, "vector": vector})
        self.wal.write(entry + "\n")
        self.wal.flush()
        os.fsync(self.wal.fileno())
        self.vectors[doc_id] = vector

    def snapshot(self):
        tmp = self.snapshot_path + ".tmp"
        with open(tmp, "w") as f:
            json.dump(self.vectors, f)
            f.flush()
            os.fsync(f.fileno())
        os.replace(tmp, self.snapshot_path)
        self.wal.close()
        self.wal = open(self.wal_path, "w")

    def recover(self):
        if os.path.exists(self.snapshot_path):
            with open(self.snapshot_path) as f:
                self.vectors = json.load(f)
        replayed = 0
        if os.path.exists(self.wal_path):
            good_bytes = 0
            with open(self.wal_path, "rb") as f:
                for line in f:
                    try:
                        entry = json.loads(line)
                    except json.JSONDecodeError:
                        break
                    self.vectors[entry["id"]] = entry["vector"]
                    good_bytes += len(line)
                    replayed += 1
            os.truncate(self.wal_path, good_bytes)
        print(f"recovered {len(self.vectors)} vectors, replayed {replayed} log entries")

folder = tempfile.mkdtemp()
store = DurableVectorStore(folder)
store.upsert("refund", [0.9, 0.1])
store.upsert("shipping", [0.1, 0.9])
store.snapshot()
store.upsert("gst", [0.0, 1.0])
store.upsert("refund", [0.8, 0.2])

with open(store.wal_path, "a") as f:
    f.write('{"op": "upsert", "id": "half-writ')

del store
restarted = DurableVectorStore(folder)
print(restarted.vectors)

```

Output:

```text
recovered 0 vectors, replayed 0 log entries
recovered 3 vectors, replayed 2 log entries
{'refund': [0.8, 0.2], 'shipping': [0.1, 0.9], 'gst': [0.0, 1.0]}
```

### 7.2 Code explanation

- upsert writes the change to wal.log then calls flush and os.fsync and only then updates the in memory dictionary.
- snapshot writes the full state to a temporary file and renames it with os.replace so a crash never leaves a half written snapshot. Then it starts an empty log.
- recover loads the snapshot then replays log lines. It stops at the half written line and truncates it because that write was never confirmed.
- After the restart the store has all three ids and refund has its newer vector which shows that the log was replayed on top of the snapshot.

### 7.3 Best coding practices

- Call fsync on the log before you confirm a write. flush alone is not durable.
- Write snapshots to a temporary file and rename them into place.
- Trim or rotate the log after each successful snapshot.
- Test recovery by killing the process during writes not only by clean shutdowns.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Qdrant keeps a write-ahead log and segment files on disk and can store vectors on disk with memory mapping.
- Milvus persists data and index files to object storage and uses a log service for incoming writes.
- Weaviate keeps a write-ahead log and LSM tree based stores per shard.
- Chroma PersistentClient stores collections in a local folder.
- FAISS saves and loads whole indexes with write_index and read_index.
- pgvector stores vectors in PostgreSQL tables protected by the Postgres write-ahead log.

### 8.2 Frameworks

LangChain vector store wrappers expose persistence through the store they wrap. For example the FAISS wrapper has save_local and load_local and the Chroma wrapper takes a persist_directory. LlamaIndex has a StorageContext with persist for its default stores.

### 8.3 Tools

Database snapshot and backup commands such as the Qdrant snapshot API and Milvus Backup copy data to object storage. Disk level snapshots from your cloud provider add another layer for full machine recovery.

### 8.4 When to use each

Use a saved FAISS index or Chroma PersistentClient for small single machine projects. Use a database with a write-ahead log such as Qdrant Milvus Weaviate or pgvector when writes arrive continuously and must not be lost.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Confirmed writes survive crashes restarts and deploys.
- Restarts load data instead of re-embedding documents.
- Snapshots make it easy to copy or back up a collection.
- Memory mapped storage lets collections larger than RAM still be served.

### 9.2 Drawbacks

- Each confirmed write waits for a disk sync which adds latency.
- Logs and snapshots use extra disk space.
- Recovery from a long log can be slow.
- Persistence on one disk does not protect against that disk failing.

### 9.3 Trade-offs

More frequent fsync calls and snapshots improve durability and recovery speed but cost write throughput and disk IO. Grouping writes into batches before one fsync and taking snapshots on a schedule gives a good balance.

### 9.4 Common mistakes

- Using an in memory index in production and rebuilding it on every restart.
- Confirming writes after flush but before fsync.
- Never trimming the log so recovery takes longer every week.
- Treating persistence as a backup and keeping no copy off the machine.

---

## 10. Best Practices

### 10.1 Industry standards

Run every production vector database with its durability settings on. Keep regular snapshots in object storage in a different region or account and test restoring them.

### 10.2 Optimization techniques

Batch writes so one fsync covers many changes. Save index files so restarts do not rebuild graphs. Use memory mapping or on disk vectors when the collection is larger than RAM.

### 10.3 Performance recommendations

Put the write-ahead log on a fast SSD because every confirmed write waits for it. Measure restart time with a full dataset and keep it within your recovery time target.

---

## 11. Real Company Usage

### 11.1 Google

### 11.1 Qdrant

Qdrant writes changes to a write-ahead log before applying them to segments and provides a snapshot API to create and restore copies of a collection.

### 11.2 Milvus

Milvus separates compute from storage. Incoming data goes through a log service and sealed segments and index files are stored in object storage so query nodes can be replaced and reload them.

### 11.3 Weaviate

Weaviate persists each shard with a write-ahead log and LSM tree based storage and also writes its HNSW index changes to a commit log so the graph can be restored after a restart.

### 11.4 PostgreSQL with pgvector

pgvector stores embeddings as ordinary Postgres columns. Durability crash recovery replication and backups all come from the standard Postgres write-ahead log.

### 11.5 Redis

Redis offers RDB snapshots and an append only file. Teams using Redis for vector search choose between these modes to trade durability against write speed.

### 11.6 FAISS and Chroma

FAISS saves whole indexes with write_index and has no log so unsaved additions are lost on a crash. Chroma offers PersistentClient for local disk storage and EphemeralClient for in memory use.

A typical production system keeps a write-ahead log on local SSD takes periodic snapshots or sealed segments uploads them to object storage and replicates shards to other nodes. After a crash a node replays its log and if the node is lost a replica or a restored snapshot takes over.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Turn the DurableVectorStore from section 7 into a small persistent search service and prove that it never loses a confirmed write.

### 12.2 Step-by-step implementation

1. Add a delete method that writes a delete entry to the log.
2. Add brute force cosine search over the stored vectors.
3. Write a test script that inserts 10000 vectors and kills the process at a random moment with os._exit.
4. Restart the store and check that every write confirmed before the kill is present.
5. Take a snapshot every 1000 writes and measure how recovery time changes with and without snapshots.

### 12.3 Production-ready approach

In production rely on the database's write-ahead log and snapshot features instead of your own. Automate backups to object storage and run a monthly restore drill to prove the backups work.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The classic bug is confirming a write after flush but before fsync so a power cut loses data that clients think is saved. Others are running Chroma or FAISS in memory by accident and mounting the database data folder on a temporary container volume that is wiped on redeploy.

### 13.2 Debugging techniques

If data is missing after a restart check that the data folder is on a persistent volume check the database logs for recovery messages and compare the last confirmed write time with the latest snapshot and log entries.

### 13.3 Monitoring

Monitor disk usage log size time since the last snapshot write latency and restart recovery time. Alert when the last successful backup is older than your recovery point target.

### 13.4 Logging

Log every snapshot backup and recovery with its duration and the number of entries replayed. These logs tell you how much data was at risk during an incident.

### 13.5 Security

Data on disk can be copied by anyone with access to the volume or the backup bucket. Encrypt disks and backups restrict bucket access and remember that deleted documents may survive in old snapshots until they expire.

### 13.6 Cost optimization

Keep a few recent snapshots and expire older ones with object storage lifecycle rules. Store backups in a cheaper storage class and keep only the write-ahead log on fast expensive SSD.

---

## 14. Summary

### 14.1 Key takeaways

- Persistence keeps vectors metadata and indexes on durable storage so they survive restarts and crashes.
- A write-ahead log records each change and must be synced to disk before the write is confirmed.
- Snapshots hold the full state so the log can be trimmed and recovery stays fast.
- Recovery loads the snapshot and replays complete log entries after it.

### 14.2 Important points to remember

- flush is not enough. fsync is what makes a write durable.
- Persistence is not a backup. Copy snapshots off the machine.
- The next lesson covers vector updates which change embeddings that are already stored.

### 14.3 Quick revision

Persistence makes stored vectors survive restarts and failures by writing every change to a write-ahead log on disk before confirming it and by taking periodic snapshots so recovery stays quick. Save index files so restarts do not rebuild them and keep backups elsewhere. The next lesson covers vector updates which change embeddings that are already stored in the database.

