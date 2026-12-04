# Embedding Cache

*AI Engineer › RAG & Vector Search › Production RAG* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/embedding-cache

The previous lesson covered caching in general: storing a result once and reusing it instead of recomputing it. This lesson applies that idea to one specific step of a RAG pipeline. An embedding cache avoids paying for the same embedding twice.

![Text already embedded before with the cached embedding reused instead of re-embedding](../images/embedding-cache/1785845472649-300860416.png)

*This is exactly what an embedding cache does: it avoids recomputing embeddings for text that has already been processed.*

---

## 1. Introduction

### 1.1 What is it?

An embedding cache is a key value store. The key is built from the exact text and the embedding model name. The value is the vector the model returned. Before calling the embedding model you look up the key. If the vector is there you reuse it. If not you call the model, store the vector and return it.

It helps in two places. On the query side popular questions such as refund policy repeat many times a day. On the document side you re-run ingestion whenever documents change, and most chunks are unchanged since the last run. A cache means only new or edited chunks are sent to the model, which often cuts re-indexing cost by more than 90 percent.

### 1.2 Why does it exist?

Every embedding call costs money if you use an API and GPU time if you host the model. It also adds latency, typically tens of milliseconds for a hosted API call. Embeddings are deterministic for the same model and text, so recomputing them gives you nothing new.

### 1.3 Why should you learn it?

An embedding cache is one of the cheapest optimisations in a RAG system: a few lines of code with a hash and a store. It also teaches the core caching questions you will meet again in the next lesson on response caching: what goes in the key, when entries become invalid and where the cache lives.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A translator working on a long contract keeps a glossary of phrases she has already translated. When the same clause appears again she copies her earlier translation instead of translating it fresh. An embedding cache is that glossary for vectors.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A support assistant re-indexes its 200,000 help centre chunks every night so that edits show up the next day. Only about 2,000 chunks actually change. Without a cache the team pays to embed all 200,000 chunks every night. With a cache keyed on chunk text and model name it pays for about 2,000.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without an embedding cache a RAG system pays full embedding cost for every repeated query and every unchanged chunk during re-indexing, even though the result would be identical.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Embedding cache | A store of previously computed vectors keyed by text and model |
| Cache key | Usually a hash of the model name plus the normalised text |
| Document embedding | Vector for a stored chunk, computed at indexing time and recomputed when content or model changes |
| Query embedding | Vector for a user query, computed on every request unless cached |
| Hit rate | Share of lookups served from the cache |
| Namespace | A prefix such as the model name that keeps vectors from different models apart |

### 3.2 Fundamental principles

A query like refund policy checks the embedding cache. On a hit the stored vector is reused. On a miss the model computes the vector, the cache stores it and then it is returned.

![A query refund policy checking the embedding cache reusing stored embedding on hit computing embedding and caching it on miss](../images/embedding-cache/1785797233326-748596034.png)

*This hit-or-miss pattern for embeddings is exactly the same general caching principle covered in the previous lesson applied specifically to this expensive step.*

### 3.3 Important components

- A cache store such as an in memory dict, SQLite, local files or Redis.
- A cache key derived from the model name (and version or dimension setting) plus the exact text.
- The embedding model which is called only for misses, ideally in one batch.
- Hit and miss counters so you can see whether the cache is worth keeping.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Receive one or more texts to embed (queries or document chunks).
> - Normalise each text, for example collapse extra whitespace, and build its key with the model name.
> - Look up all keys in the store.
> - Send only the missing texts to the model in one batch call.
> - Store the new vectors and return vectors for all texts in the original order.

### 4.2 Internal processing

Document embeddings are computed at indexing time and stored in the vector database, so a cache helps there mainly when you re-ingest. Query embeddings are computed on every request, so a cache helps there whenever queries repeat. Query repetition depends on the product: a support bot with common questions may see 20 to 40 percent repeats while a research tool may see almost none.

![What gets embedding-cached including document embeddings computed once at index time and query embeddings cached for repeated queries](../images/embedding-cache/1785797234807-978564445.png)

*This distinction matters because document embeddings are usually already a one-time cost while query embeddings benefit most directly from caching repeated user requests.*

### 4.3 Data flow

Without a cache every query and every re-indexed chunk triggers an embedding call. With a cache repeated text skips the call and only new text reaches the model.

![No embedding cache meaning every query recomputes an embedding call and embedding cache meaning repeated queries skip embedding cost entirely](../images/embedding-cache/1785797236292-932188352.png)

*This cost savings is exactly the practical benefit that makes embedding cache such a high-value low-effort optimization for popular or repeated queries.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The model name must be part of the cache key. Vectors from two different models live in different spaces, and even the same model with a different output dimension gives different vectors. Comparing a query vector from a new model with document vectors from an old one produces meaningless similarity scores without any error.

![Cache key including model version avoiding mixing embeddings from different model versions](../images/embedding-cache/1785797238155-459434316.png)

*This model version awareness is exactly what prevents a dangerous bug: comparing embeddings from two different model versions produces meaningless similarity scores.*

### 5.2 Component interaction

- An embedding cache applies the general caching ideas from the previous lesson to the embedding step.
- It speeds up the query embedding step of semantic search and dense retrieval from the retrieval module.
- It makes incremental indexing later in this module cheap because unchanged chunks are never re-embedded.
- Response cache in the next lesson applies the same idea one level higher, to the full generated answer.

### 5.3 Scalability considerations

Vectors are compact but not tiny. A 1,536 dimension float32 vector is about 6 KB. One million cached chunks take about 6 GB, so set a size limit and an eviction policy for query caches, and store document vectors where your re-indexing job can reach them.

### 5.4 Where it fits in production

In production the document side cache usually lives next to the ingestion job (files, SQLite or object storage). The query side cache usually lives in Redis shared by all API servers, with a time to live so rare queries expire.

---

## 6. Examples

### 6.1 Beginner example

Embed a list of 1,000 queries where many repeat, first without a cache and then with a dict cache. Count model calls in both runs. If 30 percent of queries are repeats the cached run makes about 700 calls instead of 1,000.

### 6.2 Intermediate example

Switch the embedding model name in your cache key and run the same queries again. Every lookup should miss, because the old vectors belong to a different space. This shows why the model name must be part of the key.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A common production pattern is LangChain's CacheBackedEmbeddings wrapped around a hosted embedding model during ingestion. It stores each chunk's vector under a hash of the text in a namespace set to the model name. Nightly re-ingestion then embeds only chunks whose text changed.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable example. It uses a fake embedding model so it runs offline, a SQLite table as a persistent store, and batches all misses into one model call.

```python
import hashlib
import sqlite3

import numpy as np


class FakeEmbeddingModel:
    name = "demo-embed-v1"
    dim = 4

    def __init__(self):
        self.calls = 0
        self.texts_embedded = 0

    def embed(self, texts):
        self.calls += 1
        self.texts_embedded += len(texts)
        vectors = []
        for text in texts:
            seed = int(hashlib.md5(text.encode()).hexdigest()[:8], 16)
            vectors.append(np.random.default_rng(seed).random(self.dim, dtype=np.float32))
        return vectors


class EmbeddingCache:
    def __init__(self, model, path=":memory:"):
        self.model = model
        self.db = sqlite3.connect(path)
        self.db.execute("CREATE TABLE IF NOT EXISTS emb (key TEXT PRIMARY KEY, vec BLOB)")
        self.hits = 0
        self.misses = 0

    def key(self, text):
        normalized = " ".join(text.split())
        return hashlib.sha256(f"{self.model.name}:{normalized}".encode()).hexdigest()

    def embed_many(self, texts):
        keys = [self.key(t) for t in texts]
        found = {}
        for k in set(keys):
            row = self.db.execute("SELECT vec FROM emb WHERE key = ?", (k,)).fetchone()
            if row:
                found[k] = np.frombuffer(row[0], dtype=np.float32)
        missing = {}
        for k, t in zip(keys, texts):
            if k not in found and k not in missing:
                missing[k] = t
        if missing:
            vectors = self.model.embed(list(missing.values()))
            for k, v in zip(missing, vectors):
                self.db.execute("INSERT INTO emb VALUES (?, ?)", (k, v.astype(np.float32).tobytes()))
                found[k] = v
            self.db.commit()
        self.hits += len(keys) - len(missing)
        self.misses += len(missing)
        return [found[k] for k in keys]


model = FakeEmbeddingModel()
cache = EmbeddingCache(model)

day_one = ["refund policy", "how to reset password", "refund policy", "delivery time to Pune"]
day_two = ["refund  policy", "delivery time to Pune", "cancel my order"]

cache.embed_many(day_one)
vectors = cache.embed_many(day_two)

print("Vectors returned:", len(vectors), "of dimension", vectors[0].shape[0])
print("Cache hits:", cache.hits, "misses:", cache.misses)
print("Model calls:", model.calls, "texts embedded:", model.texts_embedded)
```

Output:

```text
Vectors returned: 3 of dimension 4
Cache hits: 3 misses: 4
Model calls: 2 texts embedded: 4
```

Seven texts were requested but only four unique texts reached the model. The repeated refund policy on day one, the extra space version on day two and the repeated Pune question were all served from the cache. In LangChain 1.x the same pattern is available ready made. CacheBackedEmbeddings now lives in the langchain_classic package. It caches document embeddings by default and caches query embeddings only when you pass query_embedding_cache. This snippet needs an OpenAI API key.

```python
from langchain_classic.embeddings import CacheBackedEmbeddings
from langchain_classic.storage import LocalFileStore
from langchain_openai import OpenAIEmbeddings

underlying = OpenAIEmbeddings(model="text-embedding-3-small")
store = LocalFileStore("./embedding_cache")

cached = CacheBackedEmbeddings.from_bytes_store(
    underlying,
    store,
    namespace=underlying.model,
    query_embedding_cache=True,
    key_encoder="sha256",
)

vectors = cached.embed_documents(["Refunds are allowed within 30 days."])
query_vector = cached.embed_query("refund policy")
```

### 7.2 Code explanation

- key normalises whitespace and hashes the model name with the text, so refund  policy and refund policy share one entry but a different model never reuses old vectors.
- embed_many looks up every key, collects the misses and sends them to the model in a single batch call, which is cheaper and faster than one call per text.
- Vectors are stored as float32 bytes in SQLite so the cache survives restarts. Pass a file path instead of :memory: to persist it.
- Hit and miss counters make the cache measurable.

### 7.3 Best coding practices

- Always include the model name, and any dimension setting, in the key or namespace.
- Normalise only what does not change meaning; whitespace is safe but lowercasing may not be for codes or names.
- Batch misses into one call to the model.
- Use a persistent store for document vectors and a shared store such as Redis with a TTL for query vectors.
- Store vectors as float32 bytes rather than JSON text to save space.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangChain CacheBackedEmbeddings in langchain_classic wraps any embedding model with a byte store such as LocalFileStore or a Redis store.
- LlamaIndex IngestionPipeline can cache the result of each transformation, including embedding, so unchanged nodes are skipped on re-runs.
- Redis is the usual shared backend for query embedding caches across servers.
- diskcache and SQLite are simple local options for single machine jobs.

### 8.2 Frameworks

Most RAG frameworks offer embedding caching during ingestion. Query side caching is usually something you add yourself or switch on explicitly, as with query_embedding_cache in LangChain.

### 8.3 Tools

Redis tools and your metrics system show hit rate, memory use and evictions. Embedding API dashboards show call volume, which should drop after the cache is added.

### 8.4 When to use each

Use a document side cache whenever you re-ingest regularly. Add a query side cache when logs show a meaningful share of repeated queries. If almost every query is unique, a query cache only adds a lookup.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Cuts embedding cost for repeated queries and for unchanged chunks during re-indexing.
- Removes the embedding call latency for cache hits.
- Simple to build with a hash and a key value store.

### 9.2 Drawbacks

- Helps only for exact repeats after normalisation, not for new text.
- Needs careful keying by model to avoid mixing incompatible vectors.
- Uses storage, so query caches need size limits and expiry.

### 9.3 Trade-offs

An embedding cache trades storage and a lookup for saved model calls. The trade is excellent for re-indexing and for repetitive query traffic, and poor for traffic where almost every query is new.

### 9.4 Common mistakes

- Leaving the model name out of the key so vectors from an old model are reused after an upgrade.
- Using an in memory dict in production so the cache is lost on every restart and not shared across servers.
- Embedding misses one at a time instead of in a batch.
- Over normalising text so different meanings share one key.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is to namespace the cache by model, store vectors persistently and measure hit rate. Ingestion pipelines cache chunk vectors and API servers optionally cache query vectors in a shared store.

### 10.2 Optimization techniques

Combine the cache with batching so misses go to the model in groups. Note that semantic caching, which matches similar rather than identical text, is not used for embeddings: to find a similar query you must embed it first. Semantic matching belongs to the response cache in the next lesson.

### 10.3 Performance recommendations

Track hit rate separately for queries and documents. A document hit rate below about 90 percent on a nightly re-index usually means chunk boundaries are shifting, so text that did not really change still gets a new key.

---

## 11. Real Company Usage

### 11.1 LangChain

LangChain ships CacheBackedEmbeddings, a documented wrapper that stores vectors under a hash of the text in a namespace, and recommends setting the namespace to the model name.

### 11.2 LlamaIndex

LlamaIndex's IngestionPipeline caches each node and transformation pair, so re-running ingestion on unchanged documents skips the embedding calls.

### 11.3 Redis

Redis publishes guides and libraries for using it as a cache and vector store for LLM applications, including caching embeddings and responses.

### 11.4 Embedding API providers

Providers such as OpenAI charge per input token for embeddings, so every avoided call is a direct saving. Their batch endpoints also lower the cost of the misses you do send.

### 11.5 Self hosted models

Teams running models such as those from sentence-transformers on their own GPUs cache vectors to save GPU time and keep latency low under load.

### 11.6 Search platforms

Large search systems precompute and store document vectors offline and recompute them only when content or the model changes, which is the same idea at a bigger scale.

### 11.7 Production architecture

A typical production RAG system caches chunk vectors in its ingestion pipeline keyed by text hash and model name, and caches popular query vectors in Redis with a TTL.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an embedding cache for a small document set and measure how it changes the cost of re-indexing and of answering a realistic query stream.

### 12.2 Step-by-step implementation

1. Implement a cache keyed by model name and normalised text with a SQLite store.
2. Index 500 chunks, edit 10 of them and re-index; confirm that only 10 chunks reach the model.
3. Replay a query log with repeats and record hit rate and model calls.
4. Change the model name and confirm every lookup misses.
5. Estimate monthly savings from calls avoided and your provider's price per token.

### 12.3 Production-ready approach

A production ready approach uses a persistent store for document vectors, a shared Redis cache with TTL for query vectors, model namespaced keys and dashboards for hit rate.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is upgrading the embedding model but keeping old cache entries under the same key. Retrieval quality drops silently because new query vectors are compared with old document vectors. Put the model name in the key and re-index all documents when the model changes.

### 13.2 Debugging techniques

If retrieval quality drops after a model change, check the model name stored with your cached vectors and in the vector database. Also compare vector dimensions; a mismatch is the clearest sign of mixed models.

### 13.3 Monitoring

Monitor hit rate, cache size and evictions. A sudden drop in hit rate after a deploy often means the key format changed.

### 13.4 Logging

Log hits and misses as counters. Avoid logging raw query text alongside keys if queries can contain personal data.

### 13.5 Security

Query text in cache keys and stores can contain personal data. Hash keys, set a TTL on query caches and restrict access to the store. In multi-tenant systems the cached vector itself is not secret but the presence of a text can leak information, so keep tenants' caches separate if that matters.

### 13.6 Cost optimization

The biggest savings usually come from the document side during re-indexing. Measure that first before adding a query side cache.

---

## 14. Summary

### 14.1 Key takeaways

- An embedding cache stores vectors keyed by model name and exact text.
- It saves cost on repeated queries and on unchanged chunks during re-indexing.
- The model name must be in the key to avoid mixing vector spaces.
- Semantic matching is not used for embeddings; exact keys are.

### 14.2 Important points to remember

- Always namespace the cache by model.
- Batch misses and use a persistent shared store in production.
- Measure hit rate separately for queries and documents.
- The next lesson covers response cache which stores and reuses full generated answers.

### 14.3 Quick revision

An embedding cache stores vectors for text that has already been embedded so the model is never asked for the same vector twice. Key it by model name and normalised text, store it persistently and measure its hit rate. The next lesson covers response cache which applies the same principle one level higher to the full generated answer.

