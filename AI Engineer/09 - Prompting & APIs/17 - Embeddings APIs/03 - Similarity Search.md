# Similarity Search

*AI Engineer › Prompting & APIs › Embeddings APIs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/similarity-search

The previous lesson covered batch embeddings for turning large collections of text into vectors. This lesson covers similarity search: given a new query, find the stored vectors closest to it and return their texts ranked by how similar they are.

![A query vector compared against many stored vectors with similarity search finding the closest matches resulting in a ranked list of the most meaningfully similar results](../images/similarity-search/1785913354582-347079658.png)

*This is exactly what similarity search does: comparing a query vector against many stored vectors and ranking the closest matches.*

---

## 1. Introduction

### 1.1 What is it?

Similarity search, also called nearest neighbour search, takes a query vector and a collection of stored vectors and returns the k stored vectors that are most similar to the query. The score comes from a similarity metric such as cosine similarity. When the vectors are text embeddings this becomes semantic search: results are ranked by meaning, not by shared words.

### 1.2 Why does it exist?

Embeddings alone are just numbers in a table. They become useful only when you can ask which stored items are closest to this one. Similarity search is that question. It powers "related articles", duplicate ticket detection, product recommendations and the retrieval step of every RAG system.

### 1.3 Why should you learn it?

It builds on embedding generation and batch embeddings from this module and on cosine similarity from the Statistics and Probability course. The RAG and Vector Search course that comes later builds whole retrieval systems on this step, so understanding the metrics and the brute force baseline now will make those lessons much easier.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a paint shop that matches your wall colour. The shopkeeper does not search by colour name. He scans your sample and the machine finds the closest shades in its catalogue by comparing the colour values. Similarity search does the same for meaning. It compares number patterns, not words.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A food delivery support team kept answering the same complaint again and again because agents could not find earlier tickets. Keyword search for "charged twice" missed tickets saying "amount deducted two times". Similarity search over ticket embeddings surfaced those matches and their solutions within the first few results.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Batch embeddings covered in the previous lesson generate the stored vectors. Similarity search is the step that actually uses those vectors to find meaningful matches.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Query vector | The embedding of the user's search query, made with the same model as the stored vectors |
| Cosine similarity | The cosine of the angle between two vectors. 1 means same direction and 0 means unrelated |
| Dot product | Sum of element wise products. Equals cosine similarity when both vectors have length 1 |
| Euclidean distance (L2) | Straight line distance between two vectors. Smaller means more similar |
| Top k | The k best scoring results returned by the search |
| Brute force (exact) search | Comparing the query with every stored vector. Always correct but slow at very large scale |
| Approximate nearest neighbour (ANN) | Index based search that checks only part of the data. Much faster with a small chance of missing a true neighbour |
| Recall at k | The share of the true top k results that an approximate search actually returns |

### 3.2 Fundamental principles

Keyword search asks whether the same words appear. Similarity search asks whether two vectors point in nearly the same direction. With normalised embeddings cosine similarity, dot product and Euclidean distance give the same ranking, so you can choose whichever is fastest. Without normalisation they can disagree because dot product and Euclidean distance are affected by vector length.

![Keyword matching finding results sharing the exact same words compared with similarity search finding results closest in meaning](../images/similarity-search/1785913356684-117013525.png)

*This comparison shows exactly what makes similarity search powerful: finding meaningfully related results even when the wording differs.*

### 3.3 Important components

- A query vector created with the same embedding model, prefixes and normalisation as the stored vectors.
- A matrix of stored vectors with their IDs and texts.
- A similarity metric that the embedding model was trained for, usually cosine similarity.
- A top k selection step and often a minimum score threshold to drop weak matches.
- For large collections an index such as HNSW or IVF that avoids comparing against every vector.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Embed the query with the same model used for the stored vectors and normalise it.
> - Score it against the stored vectors with the chosen metric, either all of them or through an index.
> - Pick the top k scores.
> - Drop results below a minimum score.
> - Return the matching IDs, texts and scores.

### 4.2 Internal processing

For brute force search the scoring is one matrix multiplication. If the stored vectors form an N by d matrix and the query is a d length vector, the scores are an N length array. With 100,000 stored vectors of 384 dimensions that is about 38 million multiply add operations which a laptop does in a few milliseconds. Picking the top k then needs a partial sort. An ANN index such as HNSW instead walks a graph of neighbours and only scores a small fraction of the vectors.

![Generating an embedding for the search query comparing the query vector against every stored vector calculating a similarity score for each comparison returning the top results ranked by similarity score](../images/similarity-search/1785913358439-19838721.png)

*This flow is exactly the practical process behind finding the most meaningfully similar results to a query.*

### 4.3 Data flow

The query text goes to the embedding model and becomes a vector. The vector is compared with the stored vectors and the scores are ranked. Only IDs and scores come out of the search step. The application then looks up the texts or records for those IDs and sends them to the user interface or into an LLM prompt. The three common metrics are cosine similarity, which compares direction, Euclidean distance, which compares straight line distance, and dot product, which mixes direction and length.

![Common similarity metrics including cosine similarity comparing vector direction Euclidean distance comparing straight-line distance and dot product combining direction and magnitude](../images/similarity-search/1785913360106-865112754.png)

*Recognizing these metrics together is exactly what a developer needs to choose the right way to measure vector similarity.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A small system keeps all vectors in a NumPy array in memory and does brute force search. A larger one stores vectors in a vector index such as FAISS or a vector database. In both cases the query path is the same: embed the query, search the index for top k IDs, fetch the matching records, apply any filters such as user permissions and return the results.

![An application needing to find the most relevant stored content query embedded and compared against stored vectors similarity scores calculated across the stored collection application returning the top-ranked most similar results](../images/similarity-search/1785913361701-896935492.png)

*This end-to-end view is exactly how similarity search fits into a real application needing to find the most relevant stored content.*

### 5.2 Component interaction

- It builds on embedding generation and batch embeddings from this module.
- The cosine similarity and cosine distance lessons in Statistics and Probability explain the maths behind the scores.
- The next lesson covers vector storage, keeping embeddings organised for fast search.
- The RAG and Vector Search course later covers semantic search, vector databases and ANN algorithms in depth.

### 5.3 Scalability considerations

Brute force cost grows linearly with the number of vectors. It is fine up to a few hundred thousand vectors on one machine. Beyond that, or with many queries per second, use an ANN index. ANN trades a little recall for a large speed up and its settings, such as efSearch for HNSW, let you choose how much accuracy to keep.

### 5.4 Where it fits in production

Production systems use similarity search for semantic search boxes, related item widgets, duplicate detection, recommendations and RAG retrieval. Most add metadata filters, for example only this user's documents or only products in stock, alongside the vector score.

---

## 6. Examples

### 6.1 Beginner example

Start with the maths. This script compares the three metrics on three small vectors. doc-3 points in almost the same direction as doc-1 but is about three times longer.

```python
import numpy as np

def cosine_similarity(a, b):
    return float(a @ b / (np.linalg.norm(a) * np.linalg.norm(b)))

def euclidean_distance(a, b):
    return float(np.linalg.norm(a - b))

def normalize(v):
    return v / np.linalg.norm(v)

if __name__ == "__main__":
    query = np.array([0.12, 0.78, 0.32])
    stored = {
        "doc-1": np.array([0.1, 0.8, 0.3]),
        "doc-2": np.array([0.9, 0.1, 0.05]),
        "doc-3": np.array([0.3, 2.2, 0.9]),
    }
    print("id     cosine   dot     euclid  euclid(normalised)")
    for doc_id, vec in stored.items():
        print(f"{doc_id}  {cosine_similarity(query, vec):.3f}   {float(query @ vec):.3f}   "
              f"{euclidean_distance(query, vec):.3f}   {euclidean_distance(normalize(query), normalize(vec)):.3f}")
```

Output:

```text
id     cosine   dot     euclid  euclid(normalised)
doc-1  0.999   0.732   0.035   0.039
doc-2  0.262   0.202   1.069   1.215
doc-3  1.000   2.040   1.544   0.016
```

Cosine ranks doc-3 and doc-1 as equally close because they point the same way. The raw dot product prefers doc-3 only because it is longer and raw Euclidean distance calls doc-3 the farthest for the same reason. After normalising, Euclidean distance agrees with cosine. This is why you normalise embeddings once and then use a fast dot product.

### 6.2 Intermediate example

Now a real semantic search over support tickets with a minimum score threshold. The query "Charged two times" shares no words with "Amount deducted twice for one order" but still finds it, and an off topic query returns nothing.

```python
import numpy as np
from sentence_transformers import SentenceTransformer

model = SentenceTransformer("sentence-transformers/all-MiniLM-L6-v2")

tickets = [
    "Money debited but UPI payment shows failed",
    "How do I change my delivery address?",
    "Refund not received after order cancellation",
    "App crashes when I open my cart",
    "Amount deducted twice for one order",
    "Can I get a GST invoice for my purchase?",
]
ticket_vectors = model.encode(tickets, normalize_embeddings=True)

def search(query, top_k=3, min_score=0.3):
    q = model.encode(query, normalize_embeddings=True)
    scores = ticket_vectors @ q
    top = np.argsort(-scores)[:top_k]
    return [(tickets[i], round(float(scores[i]), 3)) for i in top if scores[i] >= min_score]

for query in ["Paid via UPI but order not confirmed", "Charged two times", "What is the weather in Delhi?"]:
    print(query)
    results = search(query)
    for text, score in results:
        print(f"   {score:.3f}  {text}")
    if not results:
        print("   no good match")
```

Output:

```text
Paid via UPI but order not confirmed
   0.600  Money debited but UPI payment shows failed
   0.488  Refund not received after order cancellation
   0.373  Amount deducted twice for one order
Charged two times
   0.422  Amount deducted twice for one order
What is the weather in Delhi?
   no good match
```

The right threshold depends on the model. Scores from all-MiniLM-L6-v2 are not on the same scale as scores from another model so tune the threshold on your own labelled examples.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A support platform embeds every resolved ticket. When a new ticket arrives it runs similarity search, shows the five closest past tickets with their resolutions to the agent and also flags likely duplicates when the top score is very high.

---

## 7. Code Implementation

### 7.1 Complete implementation

At larger scale use a library built for vector search. The script below builds 100,000 clustered 384 dimension vectors, then compares NumPy brute force, FAISS exact search (IndexFlatIP) and FAISS approximate search (HNSW) on 100 queries. Inner product on normalised vectors is cosine similarity.

```python
import time
import faiss
import numpy as np

rng = np.random.default_rng(42)
dim, n = 384, 100_000
centers = rng.standard_normal((1000, dim))
vectors = (centers[rng.integers(0, 1000, n)] + 0.5 * rng.standard_normal((n, dim))).astype("float32")
faiss.normalize_L2(vectors)
queries = vectors[:100] + 0.05 * rng.standard_normal((100, dim)).astype("float32")
faiss.normalize_L2(queries)

start = time.perf_counter()
exact_scores = queries @ vectors.T
exact_top = np.argsort(-exact_scores, axis=1)[:, :5]
numpy_ms = (time.perf_counter() - start) * 1000 / len(queries)

flat = faiss.IndexFlatIP(dim)
flat.add(vectors)
start = time.perf_counter()
_, flat_top = flat.search(queries, 5)
flat_ms = (time.perf_counter() - start) * 1000 / len(queries)

hnsw = faiss.IndexHNSWFlat(dim, 32, faiss.METRIC_INNER_PRODUCT)
hnsw.add(vectors)
hnsw.hnsw.efSearch = 128
start = time.perf_counter()
_, hnsw_top = hnsw.search(queries, 5)
hnsw_ms = (time.perf_counter() - start) * 1000 / len(queries)

def recall(found, truth):
    return np.mean([len(set(f) & set(t)) / len(t) for f, t in zip(found, truth)])

print("same top 5 (numpy vs flat):", bool((exact_top == flat_top).all()))
print(f"numpy brute force: {numpy_ms:.2f} ms per query")
print(f"faiss flat:        {flat_ms:.2f} ms per query, recall 1.00")
print(f"faiss HNSW:        {hnsw_ms:.2f} ms per query, recall {recall(hnsw_top, exact_top):.2f}")
```

Output on a laptop CPU (timings will differ on your machine):

```text
same top 5 (numpy vs flat): True
numpy brute force: 6.10 ms per query
faiss flat:        0.56 ms per query, recall 1.00
faiss HNSW:        0.02 ms per query, recall 0.98
```

### 7.2 Code explanation

- faiss.normalize_L2 scales every vector to length 1 in place so inner product equals cosine similarity.
- IndexFlatIP is exact brute force search written in optimised C++. It returns exactly the same top 5 as NumPy, only faster.
- IndexHNSWFlat builds a navigable graph. efSearch controls how much of the graph is explored per query: higher means better recall but slower search.
- recall compares the HNSW results with the exact ones. 0.98 means about 98 percent of the true top 5 were found, while each query was many times faster.

### 7.3 Best coding practices

- Use the metric the embedding model was trained for. For most text models that is cosine similarity.
- Normalise vectors once when you store them and once for each query, then use dot product.
- Use brute force as a correctness baseline before switching to an ANN index and measure recall.
- Return scores with results and apply a tuned minimum score so off topic queries do not get random answers.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- NumPy for small collections and for learning. Scores are one matrix multiplication.
- FAISS from Meta for fast exact and approximate search on CPU and GPU.
- hnswlib, Annoy and ScaNN as other ANN libraries.
- sentence-transformers util.semantic_search for quick top k search over embeddings.

### 8.2 Frameworks

LangChain and LlamaIndex wrap similarity search behind retriever objects such as as_retriever and similarity_search methods on their vector store classes. You will use them heavily in the RAG and Vector Search course.

### 8.3 Tools

Vector databases such as Chroma, Qdrant, Weaviate, Milvus, Pinecone and PostgreSQL with pgvector run similarity search with indexes, metadata filters and persistence. The next lesson looks at how vectors are stored in them.

### 8.4 When to use each

Use NumPy brute force for up to tens of thousands of vectors or for tests. Use FAISS or hnswlib inside your own service for large in memory collections. Use a vector database when you need persistence, filtering, updates and multiple users.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Finds related items even when the wording is completely different.
- Returns a ranked list with scores so the best matches come first.
- Works the same way for text, images and any data you can embed.

### 9.2 Drawbacks

- Quality is limited by the embedding model. Bad vectors give bad neighbours.
- Brute force does not scale to very large collections and ANN indexes can miss some true neighbours.
- Pure vector search can miss exact matches such as order IDs or product codes, which keyword search handles better.

### 9.3 Trade-offs

Exact search is always correct but its cost grows with the data. ANN search is fast but approximate. The trade off is controlled by index settings and should be chosen by measuring recall and latency on your own queries.

### 9.4 Common mistakes

- Comparing query and stored vectors from different embedding models.
- Using raw dot product on vectors that are not normalised and getting results biased towards long vectors.
- Treating a similarity score as a probability or using the same threshold for every model.
- Switching to an ANN index without measuring its recall.

---

## 10. Best Practices

### 10.1 Industry standards

Teams normalise vectors, use cosine or dot product, keep an exact search baseline for evaluation and tune top k and thresholds on labelled queries.

### 10.2 Optimization techniques

Use an approximate nearest neighbour index for very large collections and tune its settings, such as efSearch for HNSW or nprobe for IVF, until recall is high enough. Filter by metadata in the same query instead of after it where your vector store supports it.

### 10.3 Performance recommendations

Measure recall at k and p95 latency on real user queries. Track how often no result passes the threshold since that shows gaps in your content.

---

## 11. Real Company Usage

### 11.1 Pinecone

Pinecone is a managed vector database whose core feature is fast similarity search with metadata filtering.

### 11.2 Google

Google published the ScaNN library for fast vector similarity search and offers vector search in Vertex AI.

### 11.3 Meta

Meta's FAISS library, used in this lesson, is one of the most widely used open source libraries for similarity search on CPUs and GPUs.

### 11.4 Spotify

Spotify open sourced Annoy, an approximate nearest neighbour library it built for music recommendations, and later Voyager based on HNSW.

### 11.5 PostgreSQL pgvector

The open source pgvector extension adds vector columns and similarity search operators for cosine, inner product and Euclidean distance to PostgreSQL.

### 11.6 Chroma and Qdrant

Open source vector databases such as Chroma and Qdrant run similarity search with HNSW indexes and are common choices for RAG prototypes and production systems.

### 11.7 Production architecture

A typical production architecture embeds an incoming query runs similarity search against an indexed vector store and returns the top-ranked results to the application.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a "similar questions" finder for a college help desk. Embed 50 past student questions, then for a new question return the three most similar ones with scores, or say that nothing matched.

### 12.2 Step-by-step implementation

1. Write 50 realistic student questions about fees, hostel, exams and placements and embed them with normalize_embeddings=True.
2. Write a search function that scores with a dot product and returns the top three.
3. Create 15 test questions with the expected match and measure how often the right one is in the top three.
4. Tune the minimum score so off topic questions return nothing.
5. Load the same vectors into a FAISS IndexFlatIP and confirm the results match your NumPy version.

### 12.3 Production-ready approach

A production ready version stores vectors in a vector database, filters results by the user's permissions, logs queries with scores and is evaluated on a growing set of labelled queries.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are mismatched embedding models, unnormalised vectors used with dot product, a dimension mismatch between query and index and an off by one in top k when the query itself is in the collection and always comes back first.

### 13.2 Debugging techniques

Search for a stored text exactly. It should come back first with a score close to 1. If it does not, check the model, normalisation and prefixes. Print the top 10 scores to see whether good and bad matches are clearly separated.

### 13.3 Monitoring

Monitor search latency, the distribution of top scores, the share of queries with no result above the threshold and recall on a fixed evaluation set.

### 13.4 Logging

Log queries and their top results supporting debugging and evaluation of search relevance.

### 13.5 Security

Apply the same access rules as the source content. Filter by tenant or user before or during the search so a user can never see neighbours from documents they are not allowed to read.

### 13.6 Cost optimization

Keep vectors small with fewer dimensions where quality allows, use an ANN index instead of brute force for big collections and cache results for very common queries.

---

## 14. Summary

### 14.1 Key takeaways

- Similarity search finds the stored vectors closest to a query vector and returns them ranked.
- Cosine similarity, dot product and Euclidean distance give the same ranking when vectors are normalised.
- Brute force is exact and simple. ANN indexes such as HNSW are much faster with slightly lower recall.
- Use a tuned minimum score so weak matches are dropped.

### 14.2 Important points to remember

- Query and stored vectors must come from the same model.
- Normalise once and use dot product.
- Measure recall before trusting an ANN index.
- The next lesson covers vector storage, keeping embeddings organised for fast search.

### 14.3 Quick revision

Similarity search compares a query vector with stored vectors and returns the closest ones ranked by a metric such as cosine similarity. Normalise vectors, start with exact search and move to an ANN index when the collection grows. The next lesson covers vector storage, keeping embeddings organised for fast search.

