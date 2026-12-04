# HNSW

*AI Engineer › RAG & Vector Search › ANN Search Algorithms* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/hnsw

The previous lesson covered ANN approximating nearest neighbors for much faster search. This lesson covers HNSW one of the most widely used ANN algorithms built on a layered graph structure.

![A query navigating a layered graph of vectors reaching nearby vectors quickly](../images/hnsw/1785844894593-719147322.png)

*This is exactly what HNSW does: it uses a layered graph structure to reach nearby vectors efficiently.*

---

## 1. Introduction

### 1.1 What is it?

HNSW short for Hierarchical Navigable Small World is an approximate nearest neighbor algorithm that organizes vectors into a multi-layered graph for fast accurate search.

### 1.2 Why does it exist?

HNSW exists because a well-structured graph lets search quickly navigate toward the closest vectors without scanning the entire dataset.

The idea comes from small world networks where any two people are linked by a short chain of friends. If every vector keeps links to a few close vectors plus a few far ones then a search can cross the whole dataset in a handful of hops. HNSW was published by Malkov and Yashunin in 2016 and stacks several such graphs on top of each other so the far hops happen first and the fine hops happen last.

### 1.3 Why should you learn it?

HNSW is one of the most widely used ANN algorithms in production vector databases today making it essential to understand for anyone building real-world search systems.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Flying between cities often uses a hub airport for long distances then a smaller regional flight to reach the exact destination. HNSW searches the same way using a sparse top layer for long jumps and denser layers for fine-grained navigation.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A search system needs both high accuracy and very low latency across millions of vectors. HNSW solves this by organizing vectors into layers that let search quickly narrow down to the right neighborhood.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a well-structured graph like HNSW approximate search would need some other way to decide which regions of a dataset to explore and which to skip.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| HNSW | Hierarchical Navigable Small World a layered graph based ANN algorithm |
| Layer | A level of the graph. Layer 0 at the bottom holds every vector and each higher layer holds a smaller random subset |
| Entry point | The single node where every search starts. It sits in the topmost layer |
| M | How many links each node keeps per layer. FAISS keeps 2 x M links on layer 0 |
| efConstruction | How many candidates are explored while inserting a vector. Higher gives a better graph and slower builds |
| efSearch | How many candidates the search keeps on layer 0. Higher gives better recall and slower queries |

### 3.2 Fundamental principles

HNSW organizes vectors into layers. When a vector is inserted it gets a random top layer and the chance of reaching each higher layer drops sharply so most vectors live only on layer 0. With M set to 16 roughly 1 in 16 vectors also appears on layer 1 and roughly 1 in 256 on layer 2. The result is a sparse top layer with very few nodes and a dense bottom layer that holds every vector.

![A top sparse layer with an entry point a middle layer with more nodes and a bottom dense layer with every vector present connected across layers](../images/hnsw/1785790175304-162285706.png)

*This layered structure is exactly what lets HNSW jump quickly across large distances at the top then refine its search precisely at the bottom.*

### 3.3 Important components

- The multi-layer graph structure connecting vectors as navigable neighbors.
- The entry point where every search begins in the topmost layer.
- A greedy search strategy always moving toward the closest available neighbor.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Start the search at the entry point in the topmost layer.
> - On each upper layer move greedily to whichever linked neighbour is closest to the query until no neighbour is closer.
> - Drop to the next layer starting from the node you stopped at and repeat.
> - On layer 0 switch from a single path to a beam search that keeps the efSearch best candidates and keeps expanding their neighbours until no better candidate appears.
> - Return the closest K of those candidates.

### 4.2 Internal processing

Search starts at the entry point moves to closer neighbors as long as they are available and descends to the next layer once no closer neighbor remains.

![Search starting at the entry point moving to closer neighbors while available and descending to the next layer when no closer neighbor exists](../images/hnsw/1785790176904-677977851.png)

*This greedy layer-by-layer descent is exactly what makes HNSW search both fast and highly accurate in practice.*

### 4.3 Data flow

HNSW represents one major family of ANN algorithms using graph-based navigation. IVF covered in the next lesson instead uses cluster-based partitioning.

![HNSW using graph-based navigation and IVF using cluster-based partitioning both part of the ANN algorithm family](../images/hnsw/1785790178779-725434213.png)

*Seeing both approaches side by side makes clear that ANN is a family of different techniques not a single fixed algorithm.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Building an HNSW index requires higher memory use and build time but in exchange it provides very fast high recall search.

![Building an HNSW index requiring higher memory use and build time but providing very fast high recall search](../images/hnsw/1785790180365-369394337.png)

*This trade-off between build cost and search performance is central to deciding when HNSW is the right choice.*

### 5.2 Component interaction

- HNSW builds directly on the general ANN concept covered in the previous lesson.
- It gets used inside vector databases covered in an earlier module as one of the most common default index types.
- IVF covered in the next lesson offers an alternative approach with different memory and speed trade-offs.

### 5.3 Scalability considerations

HNSW scales well to tens of millions of vectors on one machine but its memory grows with the graph. In FAISS each vector stores its raw floats plus 2 x M links of 4 bytes on layer 0. For 128 dimension float vectors with M set to 32 that is 512 bytes of data plus 256 bytes of links so the index is about 1.5 times the size of the raw vectors. At a billion vectors this extra memory alone runs into hundreds of gigabytes.

### 5.4 Where it fits in production

HNSW is the default or recommended index type in many popular vector databases due to its strong balance of speed and accuracy.

---

## 6. Examples

### 6.1 Beginner example

Build a small HNSW index and look inside it. The code prints the top layer, the entry point and how many nodes live on each layer.

```python
import faiss
import numpy as np

rng = np.random.default_rng(1)
dimension = 32
vectors = rng.random((5000, dimension), dtype=np.float32)

index = faiss.IndexHNSWFlat(dimension, 16)
index.add(vectors)

levels = faiss.vector_to_array(index.hnsw.levels) - 1
print("top layer:", index.hnsw.max_level)
print("entry point id:", index.hnsw.entry_point)
for layer in range(index.hnsw.max_level + 1):
    print(f"layer {layer}: {(levels >= layer).sum()} nodes")

index.hnsw.efSearch = 32
distances, ids = index.search(vectors[:1], 3)
print("query = vector 0, nearest ids:", ids[0])

```

It prints a top layer of 3 with 5000 nodes on layer 0, 288 on layer 1, 12 on layer 2 and 2 on layer 3. That is the pyramid the diagrams above describe. The query for vector 0 returns id 0 first since a vector is always its own nearest neighbour.

### 6.2 Intermediate example

Change M and measure build time, index size and recall@10 at a fixed efSearch of 32.

```python
import time
import faiss
import numpy as np

rng = np.random.default_rng(3)
dimension = 64
centres = rng.normal(size=(200, dimension)).astype("float32")
data = centres[rng.integers(0, 200, 50000)] + 0.3 * rng.normal(size=(50000, dimension)).astype("float32")
queries = data[rng.choice(len(data), 500, replace=False)] + 0.05
k = 10

flat = faiss.IndexFlatL2(dimension)
flat.add(data)
_, true_ids = flat.search(queries, k)

for M in [8, 16, 32, 64]:
    index = faiss.IndexHNSWFlat(dimension, M)
    index.hnsw.efConstruction = 80
    start = time.perf_counter()
    index.add(data)
    build_s = time.perf_counter() - start
    index.hnsw.efSearch = 32
    _, ids = index.search(queries, k)
    recall = sum(len(set(a) & set(t)) for a, t in zip(ids, true_ids)) / true_ids.size
    size_mb = faiss.serialize_index(index).nbytes / 1e6
    print(f"M={M:<3} build={build_s:5.2f}s  size={size_mb:6.1f} MB  recall@10={recall:.3f}")
print(f"raw vectors alone: {data.nbytes / 1e6:.1f} MB")

```

On clustered test data recall jumps from about 0.95 at M 8 to about 1.0 at M 32 while the index grows from about 17 MB to about 39 MB at M 64 against 12.8 MB of raw vectors. Values between 16 and 64 are the usual range. Raise M for high dimensional embeddings and keep it low when memory is tight.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Qdrant and Weaviate both build HNSW as their main vector index and expose M and ef style settings in their collection configuration. Teams usually start from the defaults and raise ef at query time when their recall checks fall short.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example that builds an HNSW index over fifty thousand vectors and checks that a query placed next to vector 42 finds it first.

```python
import faiss
import numpy as np

rng = np.random.default_rng(0)
dimension = 128
vectors = rng.random((50000, dimension), dtype=np.float32)

index = faiss.IndexHNSWFlat(dimension, 32)
index.hnsw.efConstruction = 200
index.add(vectors)

index.hnsw.efSearch = 64
query = vectors[42:43] + 0.01
distances, indices = index.search(query, 5)
print("nearest ids:", indices[0])
print("found vector 42 first:", indices[0][0] == 42)

```

### 7.2 Code explanation

- The number 32 is M. Each node keeps up to 32 links on upper layers and 64 on layer 0 which decides both graph quality and memory use.
- efConstruction set to 200 makes insertion explore more candidates. FAISS uses 40 by default. A better graph costs build time once and helps every query after.
- efSearch set to 64 controls how thoroughly layer 0 is searched. FAISS uses 16 by default which often gives low recall. efSearch should be at least K.
- The printed ids start with 42 and the other four depend on the random data.

### 7.3 Best coding practices

- Tune efSearch based on the required balance between search speed and recall for the specific application.
- Monitor memory usage carefully since HNSW graphs can consume significant memory at large scale.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- FAISS providing a well-optimized HNSW implementation.
- HNSWlib a dedicated lightweight library focused specifically on HNSW.
- Qdrant Weaviate and Milvus all offering HNSW as a built-in index option.

### 8.2 Frameworks

Most modern vector database frameworks default to or strongly recommend HNSW for general-purpose approximate search.

### 8.3 Tools

Benchmarking tools help compare HNSW against other ANN algorithms covered later in this module across recall and latency.

### 8.4 When to use each

Use HNSW when strong recall and low latency both matter and sufficient memory is available. Consider IVF covered in the next lesson when memory is more constrained.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Provides very fast search with consistently high recall.
- Supports adding vectors one at a time without retraining so it suits datasets that grow continuously.
- Needs no training step unlike IVF and PQ which must learn centroids first.

### 9.2 Drawbacks

- Consumes more memory than IVF or PQ based indexes since it stores links for every vector on top of the full vectors.
- Building the index is slower than IVF because each insertion runs a search.
- Deleting vectors is awkward. FAISS IndexHNSWFlat does not support remove_ids and most libraries only mark deleted nodes and rebuild later.

### 9.3 Trade-offs

HNSW trades higher memory usage for excellent search speed and recall a trade-off that works well whenever sufficient memory is available.

### 9.4 Common mistakes

- Setting efSearch too low sacrificing recall for speed unnecessarily.
- Not accounting for the memory overhead of the graph structure when planning infrastructure.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice tunes HNSW parameters carefully against real evaluation data before deploying it in production.

### 10.2 Optimization techniques

Increase efSearch gradually while measuring recall stopping once further increases provide little additional benefit.

### 10.3 Performance recommendations

Monitor both memory usage and query latency in production since HNSW graphs can grow significantly as data volume increases.

---

## 11. Real Company Usage

### 11.1 Google

Google's own production ANN library is ScaNN which is partition and quantization based rather than HNSW. HNSW still appears across Google Cloud through managed databases such as Cloud SQL for PostgreSQL and AlloyDB that support the pgvector hnsw index.

### 11.2 Spotify

Spotify released Voyager in 2023 an open source nearest neighbour library built on HNSW as the successor to its older Annoy library.

### 11.3 Meta

Meta's FAISS library ships IndexHNSWFlat and HNSW variants that store compressed vectors such as IndexHNSWPQ and IndexHNSWSQ.

### 11.4 Open source vector databases

Qdrant and Weaviate use HNSW as their default index. Milvus offers HNSW as an index type and pgvector added an hnsw index type in version 0.5.0.

### 11.5 Amazon

Amazon OpenSearch Service builds HNSW indexes through its k-NN plugin using the Faiss or Lucene engines and lets users set m and ef_construction per index.

### 11.6 Microsoft

Elasticsearch and Lucene based search products use HNSW for their dense vector fields. Microsoft's own disk based approach DiskANN covered at the end of this module also uses a graph but a single layer one.

### 11.7 Production architecture

A typical production system uses HNSW as its default vector index tuning efSearch to meet specific latency and recall targets.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an HNSW index and tune its parameters to find a good balance between search speed and recall.

### 12.2 Step-by-step implementation

1. Generate a dataset of fifty thousand random vectors.
2. Build an HNSW index with a chosen number of connections per node.
3. Run a batch of queries at several different efSearch values.
4. Measure recall against brute force search and record latency at each setting.

### 12.3 Production-ready approach

A production-ready approach continuously monitors recall in production and adjusts efSearch if quality drifts as data grows.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is leaving efSearch at the library default which is 16 in FAISS. Set it explicitly from a recall measurement and make sure it is never smaller than K or the search cannot return K good results.

### 13.2 Debugging techniques

If recall looks low try increasing efSearch and measure whether accuracy improves as expected.

### 13.3 Monitoring

Monitor memory usage of the HNSW graph over time especially as new vectors get added continuously.

### 13.4 Logging

Log efSearch and efConstruction values used making it easier to trace performance issues back to specific settings.

### 13.5 Security

Ensure HNSW search results still respect the same access control and filtering rules as any other search method.

### 13.6 Cost optimization

Balance efSearch and connection count carefully since higher values improve recall but increase both memory and compute cost.

---

## 14. Summary

### 14.1 Key takeaways

- HNSW organizes vectors into a multi-layer graph enabling fast accurate approximate search.
- Search starts at a sparse top layer and descends through denser layers toward the query.
- HNSW offers a strong balance of speed and recall at the cost of higher memory usage.

### 14.2 Important points to remember

- Tune efSearch based on the specific speed and accuracy needs of the application.
- HNSW is widely used as a default index type in modern vector databases.
- The next lesson covers IVF partitioning vectors into clusters for faster search.

### 14.3 Quick revision

HNSW organizes vectors into a layered graph using greedy navigation from a sparse entry point down to dense bottom layers to achieve fast accurate approximate search. The next lesson covers IVF exploring how partitioning vectors into clusters offers a different way to speed up search.

