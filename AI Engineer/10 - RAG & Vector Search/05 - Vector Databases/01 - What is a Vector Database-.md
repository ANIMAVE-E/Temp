# What is a Vector Database?

*AI Engineer › RAG & Vector Search › Vector Databases* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/what-is-a-vector-database

The previous module covered embeddings and ended with embedding drift. This module covers vector databases which store those embeddings and search them quickly at scale. This lesson explains what a vector database is and how it differs from the databases you already know.

![Millions of vectors stored in a specialized database built for similarity search finding the closest vectors fast](../images/what-is-a-vector-database/1785844825591-70757797.png)

*This is exactly what a vector database is: a specialized system built to store and search vectors by similarity at scale.*

---

## 1. Introduction

### 1.1 What is it?

A vector database is a storage system built to save embeddings along with their original text and metadata and to answer one main question fast: which stored vectors are closest to this query vector? This is called nearest neighbour search or similarity search.

Each stored record usually has four parts: an id, the vector itself, the original text or a pointer to it, and metadata such as source file or date or user id. A query sends a vector and a number k and gets back the k closest records with their scores.

### 1.2 Why does it exist?

You could store vectors in a plain table and compare the query with every row. That exact scan is fine for a few thousand vectors. At a few crore vectors each query would scan gigabytes of numbers and take far too long. Vector databases add special indexes that look at only a small part of the data and still find almost the same best matches.

### 1.3 Why should you learn it?

Every RAG pipeline in this course retrieves its context through a vector store. The settings you meet here such as the similarity metric and the index type and metadata filters directly decide what context the LLM sees and how fast your app answers.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A library organized specifically for browsing by topic and theme works very differently from a plain storage room where items are just piled up. A vector database gives embeddings this same specialized purpose-built organization for fast meaningful search.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team has millions of document embeddings and needs to find the most relevant ones for a query in milliseconds not seconds or minutes. A vector database solves this by providing specialized indexing built specifically for this kind of fast similarity search.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a vector database a RAG system would have embeddings but no efficient way to actually search through them at any meaningful scale.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Vector database | A system for storing embeddings with metadata and searching them by similarity |
| Similarity search | Finding the stored vectors most similar to a query vector |
| k nearest neighbours (kNN) | The k stored vectors closest to the query |
| Approximate nearest neighbour (ANN) | A search that skips most vectors and returns almost the exact best matches much faster |
| Index | A data structure that makes similarity search fast. Covered in the next lesson |
| Collection | A named group of vectors with the same dimension and metric. Covered two lessons ahead |
| Metadata | Extra fields stored with each vector such as source or date used for filtering |

### 3.2 Fundamental principles

Millions of embeddings get stored in a vector database. When a query embedding arrives the database quickly returns fast ranked matches.

![Millions of embeddings stored in a vector database a query embedding arriving and fast ranked matches being returned](../images/what-is-a-vector-database/1785788687588-961879966.png)

*This store-and-search capability is exactly what defines a vector database's core purpose.*

### 3.3 Important components

- Stored embeddings from the previous module along with their ids and text.
- An index covered in the next lesson that avoids comparing every vector.
- Metadata fields used for filtering covered later in this module.
- A query interface that takes a query vector and k and optional filters and returns ranked matches with scores.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Store embeddings computed during ingestion in the vector database.
> - Build a specialized index over these stored vectors covered in the next lesson.
> - When a query arrives embed it the same way as the stored content.
> - Search the index to quickly find and return the most similar stored vectors.

### 4.2 Internal processing

A regular database such as MySQL searches by exact match or ranges: WHERE city = 'Pune' or WHERE price < 500. Its B tree indexes work because values can be sorted. Vectors cannot be sorted in a useful way. Closeness in 768 dimensions needs a different kind of index such as a graph of neighbours or clusters of vectors.

A vector database therefore answers a different question. It does not ask which rows equal this value. It asks which rows are nearest to this point.

![A regular database searching by exact match or simple filters and a vector database searching by meaning similarity](../images/what-is-a-vector-database/1785788689119-858528206.png)

*This difference in search style is exactly what makes a vector database a genuinely different specialized kind of system from a regular database.*

### 4.3 Data flow

At ingestion time chunks are embedded and written to the database with their metadata and the index is updated. At query time the user question is embedded with the same model and sent to the index. The index returns ids and scores and the database attaches the text and metadata before returning results to the RAG pipeline.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A vector database provides several core operations: storing embeddings searching by similarity filtering by metadata and updating or deleting entries.

![A vector database providing storing embeddings searching by similarity filtering by metadata and updating or deleting entries](../images/what-is-a-vector-database/1785788690704-222364555.png)

*These core operations are exactly what the rest of this module explores in detail one capability at a time.*

### 5.2 Component interaction

- A vector database stores the embeddings covered in the previous module. The same embedding model must be used for documents and queries.
- Metadata filtering covered later in this module combines similarity search with the metadata extracted during document ingestion.
- Indexing covered in the next lesson is what makes search fast at scale. The ANN Search Algorithms module explains the index algorithms in depth.

### 5.3 Scalability considerations

Memory is the main limit. One crore vectors of 768 float32 values need about 30 GB just for the raw numbers. That is why later lessons in this module cover partitioning and sharding and replication and compression.

### 5.4 Where it fits in production

In a RAG system the vector database sits between the ingestion pipeline and the retriever. Options range from dedicated services such as Pinecone and Qdrant and Weaviate and Milvus to vector support inside databases you may already run such as PostgreSQL with pgvector or OpenSearch or MongoDB Atlas Vector Search.

---

## 6. Examples

### 6.1 Beginner example

Store three tiny vectors in Chroma and run a search. We pass our own embeddings so no model download is needed.

```python
import chromadb

client = chromadb.EphemeralClient()
collection = client.create_collection(
    name="faq",
    configuration={"hnsw": {"space": "cosine"}},
)

collection.add(
    ids=["doc1", "doc2", "doc3"],
    embeddings=[[0.9, 0.1, 0.0], [0.1, 0.9, 0.0], [0.0, 0.2, 0.9]],
    documents=["Refunds take 5 days.", "Shipping takes 2 days.", "Support hours are 9 to 5."],
    metadatas=[{"topic": "refunds"}, {"topic": "shipping"}, {"topic": "support"}],
)

results = collection.query(query_embeddings=[[0.8, 0.2, 0.0]], n_results=2)
print(results["ids"][0])
print(results["documents"][0])
print([round(d, 3) for d in results["distances"][0]])
```

Output:

```text
['doc1', 'doc2']
['Refunds take 5 days.', 'Shipping takes 2 days.']
[0.009, 0.652]
```

Chroma returns cosine distance which is 1 minus cosine similarity. So a smaller number means a closer match and the refunds document wins.

### 6.2 Intermediate example

Compare an exact scan with an HNSW index from FAISS on 5 lakh random vectors. One thread is used so the timings are fair.

```python
import time
import numpy as np
import faiss

faiss.omp_set_num_threads(1)
rng = np.random.default_rng(0)
dim, n = 128, 500_000
vectors = rng.normal(size=(n, dim)).astype("float32")
faiss.normalize_L2(vectors)
queries = vectors[:200] + 0.05 * rng.normal(size=(200, dim)).astype("float32")
faiss.normalize_L2(queries)

exact = faiss.IndexFlatIP(dim)
exact.add(vectors)

hnsw = faiss.IndexHNSWFlat(dim, 32, faiss.METRIC_INNER_PRODUCT)
hnsw.add(vectors)
hnsw.hnsw.efSearch = 128

def per_query_ms(index):
    start = time.perf_counter()
    found = [index.search(q.reshape(1, -1), 1)[1][0, 0] for q in queries]
    return (time.perf_counter() - start) * 1000 / len(queries), np.array(found)

exact_ms, exact_ids = per_query_ms(exact)
hnsw_ms, hnsw_ids = per_query_ms(hnsw)

print(f"exact scan : {exact_ms:.2f} ms per query")
print(f"HNSW index : {hnsw_ms:.2f} ms per query")
print(f"HNSW found the exact best match {np.mean(exact_ids == hnsw_ids):.0%} of the time")
```

Output on one laptop (your timings will differ):

```text
exact scan : 4.96 ms per query
HNSW index : 0.58 ms per query
HNSW found the exact best match 92% of the time
```

The index is about eight times faster here and the gap grows with more vectors because an exact scan grows linearly. The price is accuracy: the approximate search missed the true best match for some queries. Tuning that trade off is the subject of the next lesson.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Many teams start with pgvector because their data already lives in PostgreSQL. They move to a dedicated vector database such as Qdrant or Pinecone or Milvus when the number of vectors or the query load outgrows a single Postgres server.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example that stores text in a persistent Chroma collection and searches it with a plain text question.

```python
import chromadb

client = chromadb.PersistentClient(path="./chroma_data")
collection = client.get_or_create_collection(
    name="documents",
    configuration={"hnsw": {"space": "cosine"}},
)

collection.upsert(
    ids=["doc1", "doc2", "doc3"],
    documents=["Refunds take 5 days.", "Shipping takes 2 days.", "Support hours are 9 to 5."],
    metadatas=[{"topic": "refunds"}, {"topic": "shipping"}, {"topic": "support"}],
)

results = collection.query(query_texts=["How long do refunds take?"], n_results=2)
print(results["ids"][0])
print(results["documents"][0])
print(results["distances"][0])
```

### 7.2 Code explanation

- PersistentClient saves data to the chroma_data folder so it survives restarts. EphemeralClient keeps everything in memory.
- get_or_create_collection creates a named collection with cosine distance or opens it if it exists.
- upsert adds new ids or replaces existing ones. Because no embeddings are passed Chroma embeds the text with its default model all-MiniLM-L6-v2. The first run downloads this small model.
- query embeds the question with the same model and returns the closest ids and documents and distances. The refunds document should come first.

### 7.3 Best coding practices

- Always set the similarity metric when you create a collection. It cannot be changed later without rebuilding.
- Use the same embedding model for documents and queries.
- Store useful metadata such as source and date and tenant with every vector.
- Use upsert with stable ids such as file name plus chunk number so re ingesting a file does not create duplicates.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Dedicated vector databases: Pinecone (managed) and Qdrant and Weaviate and Milvus (open source with managed options).
- Embedded and local: Chroma and LanceDB.
- Libraries rather than databases: FAISS and hnswlib give fast indexes but no storage or metadata or server.
- Vector support in existing databases: pgvector for PostgreSQL and OpenSearch and Elasticsearch and MongoDB Atlas Vector Search and Redis.

### 8.2 Frameworks

LangChain and LlamaIndex provide a common vector store interface over most of these databases. You can switch from Chroma in development to Qdrant or pgvector in production with small code changes.

### 8.3 Tools

ANN Benchmarks and VectorDBBench compare recall and queries per second across index types and databases. Always confirm with your own data since results depend on dimension and filters.

### 8.4 When to use each

| Option | Good for | Watch out for |
|---|---|---|
| Chroma or LanceDB | Learning and prototypes and small apps | Fewer production features for scaling out |
| pgvector | Teams already on PostgreSQL with up to a few crore vectors | Tuning is needed at very large scale |
| Qdrant or Weaviate or Milvus | Large self hosted or managed deployments with heavy filtering | Another system to run and monitor |
| Pinecone | Fully managed service with no servers to run | Cost and data leaving your own cloud |
| FAISS | Fast in process search inside your own service | No persistence or metadata unless you build it |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Fast similarity search over crores of vectors.
- Metadata filtering and updates and deletes in one place.
- Persistence and replication and backups that a plain library does not give you.

### 9.2 Drawbacks

- Another piece of infrastructure to run and monitor and pay for.
- Approximate search can miss some true best matches.
- Large indexes need a lot of RAM.

### 9.3 Trade-offs

Comparing a query against every stored vector gives perfect results but becomes too slow at crores of vectors. A vector database's index trades a little accuracy for a large speed gain.

![Comparing a query against every single vector among millions being far too slow for real-time use](../images/what-is-a-vector-database/1785788692521-786650201.png)

*This scale problem is precisely why specialized vector databases and the indexing techniques covered in the next lesson are necessary.*

### 9.4 Common mistakes

- Using an exact scan at a scale where it becomes too slow.
- Picking a database before measuring the expected number of vectors and queries per second and filter needs.
- Embedding queries with a different model from the one used for documents.
- Storing vectors without metadata and then needing filters later.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is to start with the vector support in a database you already run or a light local store. Move to a dedicated vector database when scale or filtering needs grow.

### 10.2 Optimization techniques

Choose a database with good support for the filters and update patterns your app needs. Heavy filtering and frequent updates stress some indexes more than others.

### 10.3 Performance recommendations

Benchmark candidate databases with your real vector dimension and data size and filters. Measure recall against an exact scan and the p95 latency at your target load.

---

## 11. Real Company Usage

### 11.1 Google

Google Cloud offers Vertex AI Vector Search which is based on Google's ScaNN approximate nearest neighbour research.

### 11.2 OpenAI

OpenAI's file search tool in its API stores uploaded files in vector stores that it chunks and embeds and searches for you.

### 11.3 Meta

Meta's FAISS library is one of the most widely used libraries for similarity search and is used inside several vector databases.

### 11.4 Microsoft

Microsoft offers vector search in Azure AI Search and in Azure Cosmos DB.

### 11.5 Amazon

AWS offers vector search in Amazon OpenSearch Service and in Aurora PostgreSQL with pgvector and through Amazon S3 Vectors.

### 11.6 Production architecture

A typical production RAG system has an ingestion job that writes chunks and vectors and metadata into the vector database and a retriever service that embeds each question and queries the database with filters.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small FAQ search app that stores answers in Chroma and returns the best matches for a typed question.

### 12.2 Step-by-step implementation

- Install chromadb and create a PersistentClient.
- Create a collection with cosine distance and upsert 20 FAQ answers with topic metadata.
- Query with a few natural language questions and print ids and distances.
- Restart the script and confirm the data is still there.
- Add a where filter on topic and see how results change.

### 12.3 Production-ready approach

A production ready approach picks the database from measured scale and filter needs. It keeps stable ids and versioned embeddings and tests recall and latency with real data before launch.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is an exact scan that is fast in testing with a thousand vectors but slow with a crore. Another is a metric mismatch: the collection uses Euclidean distance while the model expects cosine.

### 13.2 Debugging techniques

If search is slow check whether an index is built and used. If results look wrong embed a known document and query with that same text. It should come back first with a distance near zero.

### 13.3 Monitoring

Monitor query latency and throughput as the vector database grows watching for signs it needs additional scaling.

### 13.4 Logging

Log query performance metrics for the vector database supporting easier capacity planning and troubleshooting.

### 13.5 Security

Apply appropriate access controls to the vector database since it holds the actual searchable content of the knowledge base.

### 13.6 Cost optimization

Choose a vector database pricing model and configuration that matches actual expected usage avoiding over-provisioning.

---

## 14. Summary

### 14.1 Key takeaways

- A vector database stores embeddings with ids and text and metadata and searches them by similarity.
- Indexes make search fast by not comparing every vector. The result is approximate.
- Options range from Chroma and pgvector to Qdrant and Pinecone and Milvus.

### 14.2 Important points to remember

- A vector database searches by nearness in vector space while a regular database searches by exact values.
- Set the metric to match the embedding model when creating a collection.
- The next lesson covers indexing which is what makes fast search possible.

### 14.3 Quick revision

A vector database stores embeddings with their text and metadata and finds the nearest ones to a query vector fast. It uses an index that trades a little accuracy for a lot of speed. The next lesson covers indexing.

