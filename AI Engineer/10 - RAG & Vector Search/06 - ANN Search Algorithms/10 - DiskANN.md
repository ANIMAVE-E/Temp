# DiskANN

*AI Engineer › RAG & Vector Search › ANN Search Algorithms* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/diskann

The previous lesson covered ScaNN a highly optimized approximate nearest neighbor algorithm from Google. This lesson closes out the ANN search module with DiskANN an approach designed to search vectors stored on disk rather than entirely in memory.

![Vectors too large for memory searched efficiently directly from disk scaling to billions of vectors affordably](../images/diskann/1785844904139-217946808.png)

*This is exactly what DiskANN does: it makes efficient search possible even when data is too large to fit in memory.*

---

## 1. Introduction

### 1.1 What is it?

DiskANN is an approximate nearest neighbor algorithm designed to search billions of vectors using a graph structure stored mostly on disk instead of memory.

### 1.2 Why does it exist?

DiskANN exists because keeping an entire index in memory as HNSW typically does becomes impossible once a dataset grows far beyond available RAM.

DiskANN comes from Microsoft Research and was presented at NeurIPS 2019 by Subramanya and others. The paper showed a billion point index served from a single workstation with 64 GB of RAM and an SSD at more than 95 percent recall@1 with latency of a few milliseconds.

### 1.3 Why should you learn it?

DiskANN shows how ANN search can scale to truly enormous datasets by rethinking where the index actually lives not just how it is built.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A librarian keeps a short index card for every book at the desk while the books themselves stay on shelves across the building. The cards are rough but good enough to decide which few shelves are worth walking to. DiskANN works the same way. Compressed copies of every vector stay in memory and the full vectors and graph links stay on disk and are fetched only for the few nodes the search visits.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team has billions of vectors to search but nowhere near enough memory to hold an in-memory index like HNSW. DiskANN solves this by keeping most of the index on disk using memory only for a small essential part.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without an approach like DiskANN searching truly massive datasets would require either impractically expensive memory or unacceptably slow brute force alternatives.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| DiskANN | An ANN system that keeps its graph and full vectors on SSD and only compressed vectors in RAM |
| Vamana | The single layer graph DiskANN builds. Its pruning keeps some long range edges so searches need few hops |
| Alpha | The pruning parameter of Vamana. Values above 1 such as 1.2 keep more long range edges |
| PQ codes in RAM | Product quantized copies of every vector used to guide the search without reading the disk |
| Beam width | How many nodes are read from SSD in parallel at each step of the search |
| Memory footprint | How much RAM an index actually requires to operate |

### 3.2 Fundamental principles

An in-memory index is fast but limited by available RAM. A DiskANN index answers in a few milliseconds instead of well under one millisecond but scales far beyond what RAM alone could hold.

![An in-memory index being fast but limited by RAM size and a DiskANN index being slightly slower but scaling far beyond RAM](../images/diskann/1785790667518-782944660.png)

*This trade-off is exactly why DiskANN exists: it accepts a small speed cost in exchange for handling far larger datasets.*

### 3.3 Important components

- A Vamana graph similar in spirit to HNSW covered in an earlier lesson but with a single layer and stored on SSD.
- PQ compressed copies of all vectors kept in RAM so the search can estimate distances without touching the disk.
- An SSD layout that stores each node's full vector next to its neighbour list in the same 4 KB block so one read fetches both.
- An optional in-memory cache of the nodes closest to the entry point since every search passes through them.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Start at a fixed entry point near the centre of the dataset.
> - Keep a candidate list whose size is the search complexity and score candidates with the PQ codes held in RAM.
> - Read the best beam width unvisited candidates from SSD in one parallel batch. Each read returns the full vector and the neighbour list.
> - Add those neighbours to the candidate list using their PQ distances and repeat until no better candidate remains.
> - Rerank the visited nodes with the full precision vectors that were read from disk and return the top K.

### 4.2 Internal processing

Only the PQ codes and a small cache of popular nodes stay in RAM. A full vector and its neighbour list are read from SSD only when the search actually visits that node. Because Vamana keeps long range edges a typical query needs only a few dozen SSD reads which a modern NVMe drive serves in a few milliseconds.

![An entry point cached in memory and graph nodes stored on disk](../images/diskann/1785790669025-357654417.png)

*This split between a small in-memory entry point and a much larger on-disk structure is exactly what lets DiskANN scale beyond available RAM.*

### 4.3 Data flow

A query vector navigates the graph reading from disk as needed following the closest neighbors at each step and returning the top K matches found.

![A query vector navigating the graph reading from disk following closest neighbors and returning top K matches](../images/diskann/1785790670552-831647906.png)

*This is structurally similar to how HNSW search works covered in an earlier lesson with the key difference being where the graph data actually lives.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

With billions of vectors and limited RAM a DiskANN index keeps search still feasible where a purely in-memory approach would simply not fit.

![Billions of vectors with limited RAM using a DiskANN index to keep search still feasible](../images/diskann/1785790671971-715982582.png)

*This is precisely the scenario DiskANN was designed to solve making massive-scale search possible on modest hardware.*

### 5.2 Component interaction

- DiskANN adapts graph-based navigation similar to HNSW covered earlier to work efficiently with data stored on disk.
- It complements compression techniques like product quantization covered earlier that can further reduce what needs to be read from disk.
- This lesson closes out the ANN search module. The next module covers retrieval using these search algorithms to power real information retrieval systems.

### 5.3 Scalability considerations

DiskANN is built for datasets far larger than RAM. The RAM need is roughly the number of vectors times the PQ bytes per vector. At 32 bytes per vector a billion vectors need about 30 GB of RAM while the full vectors and graph sit on SSD. Microsoft later published Fresh-DiskANN for inserts and deletes on a live index and Filtered-DiskANN for searches with label filters.

### 5.4 Where it fits in production

DiskANN fits production systems operating at extreme scale where fitting the entire index in memory is not economically or technically feasible.

---

## 6. Examples

### 6.1 Beginner example

Work out the memory plan before you build anything. The code compares an in-memory graph index with DiskANN for two dataset sizes.

```python
GB = 1024 ** 3

def plan(num_vectors, dimension, pq_bytes, graph_degree):
    full_vectors = num_vectors * dimension * 4
    graph_links = num_vectors * (graph_degree * 4 + 4)
    pq_codes = num_vectors * pq_bytes
    hnsw_style_ram = full_vectors + num_vectors * 2 * graph_degree * 4
    print(f"{num_vectors:,} vectors of {dimension} dims")
    print(f"  in-memory graph index needs about {hnsw_style_ram / GB:7.1f} GB of RAM")
    print(f"  DiskANN RAM for PQ codes        : {pq_codes / GB:7.1f} GB")
    print(f"  DiskANN SSD for vectors + graph : {(full_vectors + graph_links) / GB:7.1f} GB")

plan(100_000_000, 768, 32, 64)
plan(1_000_000_000, 128, 32, 64)

```

100 million vectors of 768 dimensions need about 334 GB of RAM as an in-memory graph but only about 3 GB of RAM with DiskANN and about 310 GB on SSD. For one billion 128 dimension vectors the RAM need drops from about 954 GB to about 30 GB. SSD space costs a small fraction of the same amount of server RAM which is the whole case for DiskANN.

### 6.2 Intermediate example

Build a small disk index with diskannpy and sweep the search complexity and beam width. Install the library with pip install diskannpy. The index files are written to the folder you pass.

```python
import os
import time
import numpy as np
import diskannpy as dap

rng = np.random.default_rng(0)
data = rng.random((20000, 128), dtype=np.float32)
queries = data[:200] + 0.01
k = 10
squared = (queries ** 2).sum(1)[:, None] - 2 * queries @ data.T + (data ** 2).sum(1)[None, :]
true_ids = np.argsort(squared, axis=1)[:, :k]

os.makedirs("disk_index_small", exist_ok=True)
dap.build_disk_index(
    data=data,
    distance_metric="l2",
    index_directory="disk_index_small",
    complexity=64,
    graph_degree=32,
    search_memory_maximum=0.01,
    build_memory_maximum=2.0,
    num_threads=4,
)
index = dap.StaticDiskIndex(index_directory="disk_index_small", num_threads=4, num_nodes_to_cache=1000)

for complexity, beam_width in [(16, 2), (32, 2), (64, 4), (128, 4)]:
    start = time.perf_counter()
    ids = [index.search(q, k_neighbors=k, complexity=complexity, beam_width=beam_width).identifiers for q in queries]
    ms = (time.perf_counter() - start) * 1000 / len(queries)
    recall = sum(len(set(a) & set(t)) for a, t in zip(ids, true_ids)) / true_ids.size
    print(f"complexity={complexity:<4} beam_width={beam_width}  recall@10={recall:.3f}  {ms:.2f} ms per query")

```

Expect recall to rise with complexity because the candidate list is longer. A larger beam width reads more nodes per round trip which cuts the number of sequential SSD waits but reads more data in total. On a real SSD bound index latency is driven mostly by the number of sequential read rounds.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Azure Cosmos DB offers DiskANN as a vector index type and SQL Server 2025 uses DiskANN for its vector indexes. In both the database stores vectors on SSD backed storage while the compressed codes and cache stay in memory.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example building and querying a disk index with the diskannpy library from Microsoft. It was checked against the library API but builds files on disk so run it in a folder where that is fine.

```python
import os
import numpy as np
import diskannpy as dap

rng = np.random.default_rng(0)
vectors = rng.random((100000, 128), dtype=np.float32)

os.makedirs("disk_index", exist_ok=True)
dap.build_disk_index(
    data=vectors,
    distance_metric="l2",
    index_directory="disk_index",
    complexity=64,
    graph_degree=32,
    search_memory_maximum=0.05,
    build_memory_maximum=4.0,
    num_threads=4,
)

index = dap.StaticDiskIndex(
    index_directory="disk_index",
    num_threads=4,
    num_nodes_to_cache=10000,
)
query = vectors[3] + 0.01
ids, distances = index.search(query, k_neighbors=5, complexity=64, beam_width=4)
print(ids)
print("vector 3 found first:", ids[0] == 3)

```

### 7.2 Code explanation

- build_disk_index requires the index folder to exist so the code creates it first.
- complexity is the candidate list size used while building and graph_degree caps the neighbours per node.
- search_memory_maximum is the RAM budget in GB for the PQ codes used at search time. A smaller budget means fewer PQ bytes per vector and rougher distance estimates. build_memory_maximum limits RAM used while building.
- num_nodes_to_cache is required when loading and keeps that many nodes near the entry point in memory.
- search returns the ids and distances. beam_width sets how many SSD reads happen in parallel per step.

### 7.3 Best coding practices

- Use fast NVMe SSD storage for the disk index since random read latency directly sets query latency.
- Size search_memory_maximum from your RAM budget and check recall since it sets how compressed the in-memory codes are.
- Raise num_nodes_to_cache when RAM allows because the nodes near the entry point are visited by almost every query.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- DiskANN the original open source library from Microsoft Research with the diskannpy Python bindings.
- Milvus offering a DISKANN index type for collections larger than memory.
- pgvectorscale from Timescale adding a StreamingDiskANN index to PostgreSQL.

### 8.2 Frameworks

Azure Cosmos DB SQL Server 2025 and the pg_diskann extension for Azure Database for PostgreSQL all expose DiskANN based vector indexes.

### 8.3 Tools

Benchmarking tools can measure DiskANN's query latency and memory footprint against fully in-memory alternatives like HNSW.

### 8.4 When to use each

Use DiskANN when dataset size significantly exceeds available memory. Use HNSW or IVF both covered in earlier lessons when the dataset comfortably fits in RAM.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Scales to datasets far larger than available memory would otherwise allow.
- Uses fast SSD storage to keep query latency reasonably low despite living mostly on disk.

### 9.2 Drawbacks

- Generally slower than a fully in-memory index like HNSW.
- Requires fast SSD storage to achieve acceptable performance.

### 9.3 Trade-offs

DiskANN trades some search speed for the ability to scale far beyond what memory alone could support a trade-off well suited to extreme-scale systems.

### 9.4 Common mistakes

- Using slow disk storage that significantly hurts DiskANN's query latency.
- Choosing DiskANN for a dataset small enough to comfortably fit in memory adding unnecessary complexity.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice reserves DiskANN for datasets that genuinely exceed available memory using in-memory options otherwise.

### 10.2 Optimization techniques

Tune the PQ budget and graph degree together. More PQ bytes per vector give better distance estimates and fewer wasted SSD reads but use more RAM. A larger graph degree shortens paths but makes each node's disk block bigger.

### 10.3 Performance recommendations

Use the fastest available SSD storage and tune the in-memory cache size to minimize disk access during search.

---

## 11. Real Company Usage

### 11.1 Google

Google's main ANN engine ScaNN covered in the previous lesson is mostly an in-memory design. The DiskANN idea of compressed codes in RAM and full data on SSD appears in many other systems listed below.

### 11.2 Milvus

Milvus offers a DISKANN index type based on Vamana so collections larger than node memory can be searched from local NVMe disks.

### 11.3 Timescale

Timescale's open source pgvectorscale extension adds a StreamingDiskANN index to PostgreSQL inspired by DiskANN.

### 11.4 Azure Cosmos DB

Azure Cosmos DB for NoSQL offers diskANN as a vector index type and Azure Cosmos DB for MongoDB vCore offers a vector-diskann index kind.

### 11.5 SQL Server

SQL Server 2025 and Azure SQL use DiskANN for their approximate vector indexes.

### 11.6 Microsoft

Microsoft Research developed DiskANN and has said it is used in Bing and other Microsoft products. The code is open source on GitHub.

### 11.7 Production architecture

A typical production system adopts DiskANN only once dataset size genuinely outgrows what an in-memory index like HNSW can support.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a DiskANN-style index and compare its memory usage and query latency against an in-memory HNSW index.

### 12.2 Step-by-step implementation

1. Generate a dataset of one million random vectors.
2. Build both a DiskANN index and an in-memory HNSW index over this dataset.
3. Measure and compare memory usage between the two approaches.
4. Run the same queries against both and compare query latency.

### 12.3 Production-ready approach

A production-ready approach monitors both memory usage and disk read latency continuously adjusting cache size as data grows.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is deploying DiskANN on slow disk storage causing search latency far higher than expected.

### 13.2 Debugging techniques

If query latency looks too high check disk read speed and whether the in-memory cache size is appropriately configured.

### 13.3 Monitoring

Monitor disk I/O and cache hit rates closely since both directly affect DiskANN query latency.

### 13.4 Logging

Log query latency alongside disk read counts making it easier to diagnose whether disk access is the actual bottleneck.

### 13.5 Security

Ensure the disk storage holding the index is protected with the same access controls as any other sensitive production data.

### 13.6 Cost optimization

DiskANN can significantly reduce infrastructure cost at extreme scale since disk storage is far cheaper than the RAM an in-memory index would require.

---

## 14. Summary

### 14.1 Key takeaways

- DiskANN stores most of its graph structure on disk enabling search over datasets far larger than available memory.
- It trades some query speed for the ability to scale to truly massive datasets.
- Fast SSD storage is essential for DiskANN to achieve acceptable performance.

### 14.2 Important points to remember

- Reserve DiskANN for datasets that genuinely exceed available memory.
- Combine it with compression techniques for further efficiency gains.
- This closes out the ANN search algorithms module. The next module covers retrieval using these algorithms to power real search systems.

### 14.3 Quick revision

DiskANN stores most of its graph on disk instead of memory trading some speed for the ability to scale to truly massive datasets that would not fit in RAM. This completes the ANN search algorithms module. The next module covers retrieval exploring how to turn a stored index into useful real-world search results.

