# Vector Storage

*AI Engineer › Prompting & APIs › Embeddings APIs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/vector-storage

The previous lesson covered similarity search, finding the closest vectors to a query. This lesson covers vector storage: where those vectors live, how they are saved with their text and metadata, how they are kept up to date and how an index keeps search fast as the collection grows.

![A large collection of embedding vectors organized by vector storage for fast search resulting in similarity search running quickly even at large scale](../images/vector-storage/1785913463451-783175514.png)

*This is exactly what vector storage provides: organizing a large collection of embeddings so search stays fast at scale.*

---

## 1. Introduction

### 1.1 What is it?

Vector storage is the layer that saves embedding vectors permanently along with an ID, the original text and metadata, and lets you search, update and delete them. It can be as simple as a NumPy file on disk or as complete as a vector database such as Chroma, Qdrant, Milvus, Pinecone or PostgreSQL with the pgvector extension. Most vector databases also build an approximate nearest neighbour index such as HNSW so similarity search stays fast.

### 1.2 Why does it exist?

Keeping vectors in a Python list works until the program restarts and everything is lost, or until the collection reaches millions of items and brute force search gets slow. Real applications also need to add new documents, update changed ones, delete removed ones and filter results by fields such as user, language or date. Vector storage exists to handle all of that reliably.

### 1.3 Why should you learn it?

Every RAG system and semantic search feature you build will need somewhere to keep its vectors. Choosing the storage affects cost, speed, how you filter and how hard it is to operate. This lesson gives you a working mental model and a hands on start. The Vector Databases module in the RAG and Vector Search course later goes much deeper.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a big library like the Connemara Public Library in Chennai. The books are the stored items. The catalogue card for each book holds its details, which is the metadata. The shelf arrangement by subject lets a librarian walk straight to the right section instead of checking every shelf, which is the index. Vector storage gives your embeddings all three: the items, their details and a fast way to find neighbours.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A legal tech startup kept its document vectors in a pickle file that each server loaded at start up. Once the collection crossed two million chunks every deploy took minutes, memory use doubled and newly uploaded documents did not appear in search until the next deploy. Moving the vectors to a vector database with an HNSW index and metadata filters made new documents searchable within seconds and kept search fast.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Similarity search from the previous lesson assumed the vectors were already in memory. Vector storage answers the practical questions: where they are saved, how they survive restarts, how they are updated and how search stays fast at scale.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Vector database | A database built to store vectors with IDs and metadata and run similarity search on them |
| Collection (or index or table) | A named group of vectors that share one embedding model and dimension |
| Record | One stored item: ID, vector, original text (document) and metadata |
| Metadata | Extra fields such as source, category, user ID or date that can be used to filter results |
| Upsert | Insert a record or replace it if the ID already exists |
| HNSW | Hierarchical Navigable Small World, the most common graph index for fast approximate search |
| Distance metric | The measure the index uses, usually cosine, inner product or L2. It is fixed when the collection is created |
| pgvector | A PostgreSQL extension that adds a vector column type and similarity search operators |

### 3.2 Fundamental principles

A flat list compares the query with every stored vector. An indexed store builds a structure once, such as an HNSW graph that links each vector to its close neighbours, and at query time follows those links to reach the nearest vectors after visiting only a small fraction of them. The store also keeps the vectors on disk so they survive restarts and keeps metadata next to each vector so a filter like category equals billing can be applied during the search.

![Flat list having every search compare against every stored vector compared with vector storage with an index using a search structure that skips most comparisons](../images/vector-storage/1785913465596-182334001.png)

*This comparison shows exactly what makes indexed vector storage efficient: skipping most comparisons instead of checking every vector.*

### 3.3 Important components

- The records: ID, vector, original text and metadata.
- The index that speeds up similarity search, usually HNSW, sometimes IVF or a flat index for small data.
- Persistent storage on disk with write ahead logging so data is not lost on a crash.
- A query API for top k search with metadata filters, plus get, upsert and delete.
- Collection settings fixed at creation: dimension and distance metric.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Create a collection with the embedding dimension and distance metric.
> - Upsert records with stable IDs, vectors, texts and metadata.
> - The store writes them to disk and adds them to the index.
> - Query with a vector or text, top k and an optional metadata filter.
> - Upsert or delete records whenever the source content changes.

### 4.2 Internal processing

When you upsert, the store writes the record to its log and storage and inserts the vector into the index. For HNSW that means finding the new vector's close neighbours and linking it to them. When you query, the store embeds the query text if you gave text, walks the index to find candidate neighbours, applies the metadata filter and returns the best k records with their distances. Some stores apply the filter before the vector search and some during it. Very strict filters can reduce recall in some stores, so test filtered queries too.

![Storing generated embedding vectors in a vector database database building an index organizing the vectors for fast search new queries compared efficiently using the index search returning fast results even across a large collection](../images/vector-storage/1785913467203-868479397.png)

*This flow is exactly the practical process behind keeping similarity search fast as a stored collection grows.*

### 4.3 Data flow

Data comes in from your ingestion pipeline as batches of IDs, texts, vectors and metadata and is bulk upserted. At query time the application sends a query vector or text, the number of results and a filter. The store returns IDs, documents, metadata and distances. Note that many stores return a distance where smaller is better, for example cosine distance which equals 1 minus cosine similarity. The key features along this path are indexing for fast search, metadata storage next to each vector and filtering to narrow results.

![Vector storage features including indexing organizing vectors for fast search metadata storage keeping extra information alongside each vector and filtering narrowing search by metadata before comparing vectors](../images/vector-storage/1785913468892-646632711.png)

*Recognizing these features together is exactly what a developer needs to use a vector database effectively.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A typical design has an ingestion service that chunks and embeds documents and upserts them into the vector store, and a query service that embeds user queries and searches the store with filters. The source of truth for documents stays in a normal database or object storage. The vector store holds vectors plus enough metadata to filter and to link back to the source record.

![An application storing and searching a large embedding collection vectors stored and indexed in a vector database queries compared efficiently against the indexed collection application receiving fast relevant search results at scale](../images/vector-storage/1785913470396-373132484.png)

*This end-to-end view is exactly how vector storage fits into a real application searching a large embedding collection.*

### 5.2 Component interaction

- It builds on similarity search from the previous lesson. The index is what keeps that search fast at scale.
- The next lesson covers embedding optimization, making embeddings smaller, cheaper and better.
- The Vector Databases and ANN Search Algorithms modules in the RAG and Vector Search course later go deep into indexes, sharding and database choice.

### 5.3 Scalability considerations

Memory is usually the first limit. A 1536 dimension float32 vector takes 6 KB so ten million of them need over 60 GB before any index or metadata. Fewer dimensions, quantised vectors and disk based indexes reduce this. Beyond one machine, vector databases shard collections across nodes and keep replicas for higher query throughput.

### 5.4 Where it fits in production

In production the vector store is a core service for semantic search, RAG and recommendations. Teams choose between an embedded store (Chroma, FAISS files) for small apps, pgvector when they already run PostgreSQL and want vectors next to their relational data, and a dedicated vector database (Qdrant, Milvus, Weaviate, Pinecone) for large or fast growing collections.

---

## 6. Examples

### 6.1 Beginner example

Chroma is an open source vector database you can run inside a Python program. This example creates a persistent collection that uses cosine distance, stores support tickets with metadata, searches only billing tickets, then updates and deletes records. Chroma embeds the texts for you with the embedding function you pass.

```python
import chromadb
from chromadb.utils.embedding_functions import SentenceTransformerEmbeddingFunction

client = chromadb.PersistentClient(path="./support_db")
embed = SentenceTransformerEmbeddingFunction(model_name="sentence-transformers/all-MiniLM-L6-v2")
tickets = client.get_or_create_collection(
    name="tickets",
    embedding_function=embed,
    configuration={"hnsw": {"space": "cosine"}},
)

tickets.upsert(
    ids=["t1", "t2", "t3", "t4"],
    documents=[
        "Money debited but UPI payment shows failed",
        "App crashes when I open my cart",
        "Amount deducted twice for one order",
        "Refund not received after cancellation",
    ],
    metadatas=[
        {"category": "billing", "city": "Pune"},
        {"category": "technical", "city": "Delhi"},
        {"category": "billing", "city": "Delhi"},
        {"category": "billing", "city": "Pune"},
    ],
)
print("stored:", tickets.count())

result = tickets.query(
    query_texts=["I was charged two times"],
    n_results=2,
    where={"category": "billing"},
)
for doc_id, doc, dist in zip(result["ids"][0], result["documents"][0], result["distances"][0]):
    print(f"{doc_id}  distance={dist:.3f}  {doc}")

tickets.upsert(ids=["t2"], documents=["App crashes on the payment screen"],
               metadatas=[{"category": "technical", "city": "Delhi"}])
tickets.delete(ids=["t4"])
print("after update and delete:", tickets.count())
print(tickets.get(ids=["t2"])["documents"][0])
```

Output:

```text
stored: 4
t3  distance=0.578  Amount deducted twice for one order
t4  distance=0.727  Refund not received after cancellation
after update and delete: 3
App crashes on the payment screen
```

The where filter kept the technical ticket out of the results. Distances here are cosine distances, so 0.578 means a cosine similarity of about 0.42. Running the script again prints the same counts because upsert replaces records with the same IDs instead of adding duplicates.

### 6.2 Intermediate example

If you already use PostgreSQL, pgvector lets you keep vectors in a normal table and filter with plain SQL. The  operator is cosine distance and the HNSW index makes the search fast.

```sql
CREATE EXTENSION IF NOT EXISTS vector;

CREATE TABLE tickets (
    id bigserial PRIMARY KEY,
    body text NOT NULL,
    category text NOT NULL,
    city text,
    embedding vector(384) NOT NULL
);

CREATE INDEX ON tickets USING hnsw (embedding vector_cosine_ops);

SELECT id, body, embedding <=> $1 AS distance
FROM tickets
WHERE category = 'billing'
ORDER BY embedding <=> $1
LIMIT 5;
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A knowledge base platform stores millions of document chunks in a vector database with metadata for workspace ID, document ID and last updated time. Every query filters by workspace so customers only see their own content. When a document is edited only its chunks are deleted and upserted again, so search reflects the change within seconds.

---

## 7. Code Implementation

### 7.1 Complete implementation

Before you choose storage, estimate the size. Each float32 value takes 4 bytes. An HNSW graph adds about 2 times M links of 4 bytes per vector at its base layer (M is the number of neighbours, often 16). Metadata and text come on top of this.

```python
def storage_gb(num_vectors, dims, bytes_per_value=4, hnsw_m=16):
    vectors = num_vectors * dims * bytes_per_value
    graph = num_vectors * 2 * hnsw_m * 4
    return vectors / 1e9, graph / 1e9

if __name__ == "__main__":
    for n, dims, label in [
        (100_000, 384, "100k chunks x 384"),
        (1_000_000, 1536, "1M chunks x 1536"),
        (10_000_000, 1536, "10M chunks x 1536"),
        (10_000_000, 256, "10M chunks x 256"),
    ]:
        vectors, graph = storage_gb(n, dims)
        print(f"{label:18} vectors {vectors:6.2f} GB + HNSW links {graph:5.2f} GB = {vectors + graph:6.2f} GB")
```

Output:

```text
100k chunks x 384  vectors   0.15 GB + HNSW links  0.01 GB =   0.17 GB
1M chunks x 1536   vectors   6.14 GB + HNSW links  0.13 GB =   6.27 GB
10M chunks x 1536  vectors  61.44 GB + HNSW links  1.28 GB =  62.72 GB
10M chunks x 256   vectors  10.24 GB + HNSW links  1.28 GB =  11.52 GB
```

### 7.2 Code explanation

- The vectors themselves dominate storage. The HNSW links are small in comparison.
- Ten million 1536 dimension vectors need over 60 GB of RAM for an in memory index, which is why large systems shard, quantise or use disk based indexes.
- Cutting the dimension to 256, for example with the dimensions option of text-embedding-3 models, shrinks the vectors by six times. The next lesson covers this kind of optimisation.
- In the Chroma example, configuration sets the distance metric at creation time. It cannot be changed later without rebuilding the collection.

### 7.3 Best coding practices

- Use stable IDs from your source data, such as document ID plus chunk number, so you can upsert and delete reliably.
- Store the original text or a pointer to it, plus the embedding model name, with every record.
- Set the distance metric to match your embedding model when you create the collection.
- Keep one embedding model per collection. Create a new collection when you change models.
- Add metadata you will filter on, such as tenant, language, source and date.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Embedded or local: Chroma, LanceDB and FAISS (index files you save and load yourself).
- Inside an existing database: PostgreSQL with pgvector, MongoDB Atlas Vector Search, Elasticsearch and OpenSearch vector fields, Redis vector search.
- Dedicated vector databases: Qdrant, Milvus, Weaviate and Pinecone.
- ANN libraries used inside many of these: hnswlib and FAISS.

### 8.2 Frameworks

LangChain and LlamaIndex have integrations for almost every vector store listed above. They expose the same add_documents and similarity_search style methods so you can switch stores with little code change, which is useful when you move from a laptop prototype to production.

### 8.3 Tools

Most vector databases ship a web console or dashboard to browse collections and run test queries, plus Prometheus metrics for latency and memory. ANN benchmark sites such as ann-benchmarks compare index speed and recall on public datasets.

### 8.4 When to use each

Use Chroma or FAISS for learning, notebooks and small apps. Use pgvector when you already run PostgreSQL and have up to a few million vectors. Use a dedicated vector database when you have tens of millions of vectors, heavy query traffic or need advanced features such as hybrid search and multi tenancy at scale.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Vectors survive restarts and can be shared by many application servers.
- An index keeps search fast as the collection grows.
- Metadata filters narrow results to the right user, language or category.
- Upsert and delete keep search in sync with changing content.

### 9.2 Drawbacks

- An approximate index can occasionally miss the exact closest match in exchange for speed.
- Another service to run, back up and monitor, or another bill for a managed service.
- Large high dimension collections need a lot of RAM.
- Changing the embedding model means re embedding and re indexing everything.

### 9.3 Trade-offs

A simple file or embedded store is easy but limited. A dedicated vector database scales and has more features but adds cost and operational work. Pick the simplest option that meets your size, speed and filtering needs today and keep your code behind a small interface so you can move later.

### 9.4 Common mistakes

- Using random IDs so the same document is inserted again on every run and results fill with duplicates.
- Creating a collection with the wrong distance metric for the embedding model.
- Mixing vectors from two embedding models in one collection.
- Not storing the tenant or user ID, so filters for access control are impossible later.

---

## 10. Best Practices

### 10.1 Industry standards

Teams use stable IDs and upserts, keep one model per collection, store tenant and source metadata on every record, back up the store and test filtered queries for recall as well as speed.

### 10.2 Optimization techniques

Use metadata filtering to narrow searches. Reduce vector dimensions or quantise vectors where quality allows. Tune index settings such as HNSW M and ef values against measured recall. Batch upserts instead of inserting one record at a time.

### 10.3 Performance recommendations

Load test with realistic data size and filters. Check p95 query latency and recall at your expected collection size, not just on a small sample.

---

## 11. Real Company Usage

### 11.1 Pinecone

Pinecone is a fully managed vector database offering indexed storage, metadata filtering and namespaces for multi tenant data.

### 11.2 Google

Google Cloud offers Vertex AI Vector Search for large scale vector storage and search, and AlloyDB and Cloud SQL for PostgreSQL support pgvector.

### 11.3 Supabase

Supabase builds its vector features on PostgreSQL and pgvector so developers can store embeddings in the same database as their app data.

### 11.4 MongoDB

MongoDB Atlas Vector Search lets you store vectors inside normal documents and query them with a vector search stage in an aggregation pipeline.

### 11.5 Qdrant, Milvus and Weaviate

These open source vector databases can be self hosted or used as managed cloud services and support HNSW indexes, metadata filtering and horizontal scaling.

### 11.6 Amazon Web Services

AWS offers vector search in Amazon OpenSearch Service and pgvector in Amazon RDS and Aurora PostgreSQL.

### 11.7 Production architecture

A typical production architecture stores embeddings with metadata in an indexed vector database filtering and searching efficiently as the collection grows.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a persistent searchable notes store. Save your study notes with subject and date metadata in Chroma, search them by meaning with a subject filter and keep the store in sync when notes change.

### 12.2 Step-by-step implementation

1. Create a persistent Chroma collection with cosine distance and a sentence-transformers embedding function.
2. Upsert 30 notes with IDs like subject-number and metadata for subject and date.
3. Write a search function that takes a query, a subject filter and k and prints IDs, distances and text.
4. Edit two notes and delete one, then confirm the search reflects the changes without duplicates.
5. Estimate the storage your notes would need at one million entries with the size calculator.

### 12.3 Production-ready approach

A production ready approach uses stable IDs and upserts, stores tenant and source metadata, keeps one embedding model per collection, backs up the store and combines metadata filtering with similarity search for relevant, fast results.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are dimension mismatch errors after switching embedding models, duplicate results because IDs were not stable, deleted documents still showing up because their chunks were never removed and slow searches because no index was built or the data no longer fits in memory.

### 13.2 Debugging techniques

Check the collection's dimension and metric, count records before and after an ingestion run, fetch a known ID with get to confirm its text and metadata and run the same query with and without filters to see whether filtering is the cause of missing results.

### 13.3 Monitoring

Monitor record count, index memory, query latency at p50 and p95, ingestion lag and error rate. A sudden jump in record count often means duplicate inserts.

### 13.4 Logging

Log every ingestion run with records upserted and deleted, and log query latency and result counts so you can spot performance and freshness problems.

### 13.5 Security

Store a tenant or user ID on every record and always filter by it so search respects the same permissions as the underlying content. Embeddings can leak information about the original text, so protect the vector store like the source data and enable authentication and encryption.

### 13.6 Cost optimization

Choose a vector storage plan and index type matched to the actual collection size. Fewer dimensions, quantisation and deleting stale records all cut memory and cost.

---

## 14. Summary

### 14.1 Key takeaways

- Vector storage saves vectors with IDs, text and metadata so they survive restarts and can be updated.
- An index such as HNSW keeps similarity search fast at scale.
- Metadata filters narrow search to the right tenant, category or date.
- Options range from Chroma and FAISS to pgvector and dedicated vector databases.

### 14.2 Important points to remember

- Use stable IDs and upserts to avoid duplicates.
- Set the distance metric and keep one embedding model per collection.
- Estimate memory: 4 bytes per dimension per vector before the index.
- The next lesson covers embedding optimization, improving embedding quality and efficiency.

### 14.3 Quick revision

Vector storage keeps embeddings with their IDs, text and metadata on disk and indexes them so similarity search stays fast as the collection grows. Use stable IDs, matching metrics and metadata filters. The next lesson covers embedding optimization, improving embedding quality and efficiency.

