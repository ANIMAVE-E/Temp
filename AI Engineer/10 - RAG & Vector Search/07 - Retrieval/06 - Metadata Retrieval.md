# Metadata Retrieval

*AI Engineer › RAG & Vector Search › Retrieval* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/metadata-retrieval

The previous lesson covered sparse retrieval using sparse mostly-zero vectors instead of dense ones. This lesson covers metadata retrieval filtering and searching using structured fields like category date or author alongside vector similarity.

![A query filtered by structured metadata fields returning only matching records](../images/metadata-retrieval/1785844975347-631474859.png)

*This is exactly what metadata retrieval does: it narrows results using structured fields rather than content alone.*

---

## 1. Introduction

### 1.1 What is it?

Metadata retrieval combines vector similarity with filters on structured fields that are stored next to each chunk. Typical fields are source category date language author product line tenant id and access group. The filter decides which chunks are allowed and similarity decides their order.

A metadata filter is exact. A chunk dated 2025 never passes a filter for 2026 however similar its text is. That certainty is something embeddings alone cannot give.

### 1.2 Why does it exist?

Many questions carry hard constraints. Show me the leave policy for the Bengaluru office. What changed in pricing this quarter. Only Hindi documents. Only files this user can open. A vector only encodes what the text is about so an old pricing sheet and a new one look almost identical. Without a filter the old one can easily rank first and the language model answers with outdated numbers.

### 1.3 Why should you learn it?

Almost every production RAG system uses metadata filters for freshness scoping and security. Getting them wrong causes two classic failures: answers built from outdated or wrong scope documents and leaks of documents a user should not see. This lesson also explains why filtering inside an ANN index is harder than it looks.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Searching a shopping app for red running shoes under 3000 rupees combines a text search with structured filters for colour and price. Metadata retrieval works the same way for documents. Meaning based search finds the right kind of content and structured filters keep only what fits the constraints.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A user wants pricing documents from last month specifically but pure semantic search alone cannot guarantee results come only from that time range. Metadata retrieval solves this by filtering on the date field directly.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without metadata retrieval a system cannot reliably honour constraints like a date range a category or access permissions. Asking the language model to ignore old documents in its prompt is not reliable. Removing them before the model ever sees them is.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Metadata retrieval | Searching with vector similarity while applying filters on structured fields |
| Metadata or payload | Structured key value fields stored with each vector such as category or date |
| Metadata filter | A structured constraint such as category = pricing or date >= 2026-01-01 |
| Pre-filtering | Selecting the allowed documents first and then ranking only them by similarity |
| Post-filtering | Running vector search first and then dropping results that fail the filter |
| Filtered ANN search | Applying the filter inside the ANN index traversal as done by Qdrant Weaviate and others |
| Selectivity | The fraction of documents that pass a filter. A filter that keeps 1 percent is highly selective |

### 3.2 Fundamental principles

A query with filters first applies metadata filters producing a reduced candidate set that then goes through vector similarity search to produce final results.

![A query with filters applying metadata filters producing a reduced candidate set going through vector similarity search and producing final results](../images/metadata-retrieval/1785791191994-469693195.png)

*This filter-then-search flow is exactly how metadata retrieval narrows down the search space before applying meaning-based ranking.*

### 3.3 Important components

- Metadata fields such as category date or author stored alongside each document.
- A filtering mechanism applied before or after vector similarity search.
- The vector database covered in an earlier module that must support combined metadata and vector queries.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Store structured metadata fields alongside each document's embedding.
> - When a query arrives extract any relevant metadata constraints from it.
> - Filter the candidate documents using these metadata constraints.
> - Run vector similarity search only over the filtered candidates to produce final ranked results.

### 4.2 Internal processing

Each chunk stores its embedding together with fields such as category date author and language. The vector database builds ordinary indexes on these fields so it can quickly find which chunks pass a filter. Store dates as numbers such as a Unix timestamp or yyyymmdd integer when the database only supports range comparisons on numbers.

![A document storing fields including category date author and language](../images/metadata-retrieval/1785791193463-241638171.png)

*These structured fields are exactly what let metadata retrieval apply precise reliable filters on top of vector similarity search.*

### 4.3 Data flow

Pre-filtering finds the allowed chunks first and searches only among them so it always returns k results if k allowed chunks exist. Post-filtering searches the whole index first and then discards non-matching results. With a selective filter most of the top k are thrown away and you can end up with too few results or none at all.

Pure pre-filtering has its own cost. If many chunks pass the filter a brute force search over them is slow and if very few pass a graph index like HNSW can lose connectivity. Modern vector databases therefore apply the filter during the ANN traversal and switch to brute force for very selective filters.

![Pre-filtering filtering first then searching a smaller set and post-filtering searching first then discarding non-matches](../images/metadata-retrieval/1785791194990-261754874.png)

*This distinction matters a lot for efficiency since pre-filtering avoids wasting search effort on results that will be discarded anyway.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In production the ingestion pipeline attaches metadata to every chunk as it is created. Some fields come from the source system such as file path owner and created date. Others are extracted such as language or document type. At query time the application builds a filter from the user's session such as tenant and permissions and from the question such as a date range. The vector database runs one filtered search.

The diagram shows a query for pricing docs from last month. A filter on date range and category ensures only recent pricing documents are searched.

![A query for pricing docs from last month applying a metadata filter for date range and category resulting in only recent pricing documents being searched](../images/metadata-retrieval/1785791196587-522884843.png)

*This exact scenario shows why metadata retrieval matters: pure semantic search alone cannot reliably guarantee this kind of structured constraint.*

### 5.2 Component interaction

- Metadata retrieval works alongside dense retrieval and sparse retrieval both covered in earlier lessons adding structured constraints on top.
- It relies on the vector database covered in an earlier module supporting combined metadata and vector queries efficiently.
- Query expansion covered in the next lesson focuses instead on improving the text side of a query rather than structured filtering.

### 5.3 Scalability considerations

Post-filtering breaks down as filters become more selective because recall collapses. Pre-filtering without index support breaks down as the allowed set grows because it becomes a brute force scan. Filter aware ANN indexes handle both ends. Indexing every frequently filtered field is essential at scale.

### 5.4 Where it fits in production

Metadata retrieval fits into nearly every real-world production search system since users almost always expect some form of structured filtering to work correctly.

---

## 6. Examples

### 6.1 Beginner example

Filter by category before ranking with a dot product. The vectors are tiny hand written stand-ins for real embeddings.

```python
import numpy as np

docs = [
    {"text": "Q1 pricing update for Pro plan", "category": "pricing", "vec": [0.9, 0.1, 0.2]},
    {"text": "Marketing plan for Diwali sale", "category": "marketing", "vec": [0.7, 0.6, 0.1]},
    {"text": "Pricing correction for Basic plan", "category": "pricing", "vec": [0.8, 0.2, 0.3]},
    {"text": "Office holiday list", "category": "hr", "vec": [0.1, 0.9, 0.4]},
]
query_vec = np.array([0.8, 0.5, 0.2])

def search(query_vec, category=None, top_k=2):
    candidates = [d for d in docs if category is None or d["category"] == category]
    scored = [(float(np.dot(query_vec, d["vec"])), d["text"]) for d in candidates]
    return sorted(scored, reverse=True)[:top_k]

print("No filter      :", [t for _, t in search(query_vec)])
print("category=pricing:", [t for _, t in search(query_vec, "pricing")])

```

Output:

```text
No filter      : ['Marketing plan for Diwali sale', 'Q1 pricing update for Pro plan']
category=pricing: ['Q1 pricing update for Pro plan', 'Pricing correction for Basic plan']
```

Without the filter a marketing document sneaks into the top two. With the filter only pricing documents compete.

### 6.2 Intermediate example

Now see why naive post-filtering is dangerous. In this corpus only about 5 percent of documents are in Hindi and the user wants Hindi results only.

```python
import numpy as np

rng = np.random.default_rng(42)
n = 1000
vectors = rng.normal(size=(n, 16))
languages = np.where(rng.random(n) < 0.05, "hi", "en")
query = rng.normal(size=16)
scores = vectors @ query
k = 10

top_overall = np.argsort(-scores)[:k]
post = [i for i in top_overall if languages[i] == "hi"]

hindi_ids = np.where(languages == "hi")[0]
pre = hindi_ids[np.argsort(-scores[hindi_ids])][:k]

print("Hindi documents in corpus:", len(hindi_ids))
print("Post-filter results:", len(post))
print("Pre-filter results :", len(pre))

```

Output:

```text
Hindi documents in corpus: 54
Post-filter results: 0
Pre-filter results : 10
```

Post-filtering took the top 10 overall and none of them were Hindi so the user got nothing. Pre-filtering returned 10 Hindi results. Real systems that post-filter over-fetch for example 10 times k to reduce this problem but cannot remove it.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An HR assistant for a company with offices in Pune Bengaluru and Gurugram stores office policy type effective date and allowed employee groups with every chunk. When an employee from Pune asks about leave the retriever filters on office = Pune effective date in the past and the employee's groups and only then ranks by similarity. Old and other office policies never reach the language model.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example using Chroma which runs in memory with no server. Embeddings are passed in directly so no model is downloaded. The date is stored as an integer because Chroma range operators work on numbers.

```python
import chromadb

client = chromadb.EphemeralClient()
collection = client.create_collection("company_docs", configuration={"hnsw": {"space": "cosine"}})

collection.add(
    ids=["d1", "d2", "d3", "d4"],
    documents=[
        "Q1 pricing update for Pro plan",
        "New product launch campaign",
        "Pricing correction for Basic plan",
        "Old 2025 pricing sheet",
    ],
    embeddings=[[0.9, 0.1, 0.2], [0.6, 0.7, 0.1], [0.8, 0.2, 0.3], [0.9, 0.1, 0.25]],
    metadatas=[
        {"category": "pricing", "date": 20260115},
        {"category": "marketing", "date": 20260201},
        {"category": "pricing", "date": 20260120},
        {"category": "pricing", "date": 20250610},
    ],
)

results = collection.query(
    query_embeddings=[[0.85, 0.15, 0.2]],
    n_results=3,
    where={"$and": [{"category": "pricing"}, {"date": {"$gte": 20260101}}]},
)
for doc_id, doc in zip(results["ids"][0], results["documents"][0]):
    print(doc_id, doc)

```

Output:

```text
d1 Q1 pricing update for Pro plan
d3 Pricing correction for Basic plan
```

### 7.2 Code explanation

- Each chunk is added with an id its text its embedding and a metadata dictionary.
- The where argument combines two conditions with $and. Category must equal pricing and date must be on or after 1 January 2026.
- The old 2025 pricing sheet d4 has the most similar vector but it is excluded by the date filter. The marketing document is excluded by category.
- Only two documents pass the filter so the query returns two results even though n_results is 3.

### 7.3 Best coding practices

- Use filter aware search provided by the vector database instead of filtering in Python after the search.
- Store metadata in consistent types. Dates as numbers or ISO strings everywhere and categories from a fixed list.
- Index fields you filter on often such as tenant id and date.
- Build permission filters on the server from the logged in user and never from text the user or the language model supplied.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Qdrant with payload indexes and filterable HNSW that applies filters during graph search.
- Weaviate with filtered vector search and the ACORN strategy for selective filters.
- Milvus with scalar indexes and boolean filter expressions.
- Pinecone metadata filters with operators such as $eq $in and $gte.
- Chroma where and where_document filters and pgvector with ordinary SQL WHERE clauses.

### 8.2 Frameworks

LangChain vector stores accept a filter argument in similarity_search and in as_retriever(search_kwargs={'filter': ...}). The exact filter syntax follows the underlying database. LlamaIndex uses MetadataFilters objects that it translates for each store. Self-query retrieval covered later in this module uses a language model to write these filters from the question.

### 8.3 Tools

Query parsing tools extract structured constraints such as dates and categories from natural language. Simple rules work for common patterns like this month. Language model based parsers such as the self-query retriever handle open ended phrasing but must be validated so they cannot widen access filters.

### 8.4 When to use each

Use metadata filters whenever queries have hard constraints such as date category language tenant or permission. Use plain similarity when there are no constraints. Use boosting rather than filtering for soft preferences such as slightly favouring newer documents.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Guarantees structured constraints like date range or category are honored reliably.
- Can improve both relevance and efficiency by narrowing the search space early.

### 9.2 Drawbacks

- Requires well structured consistent metadata on every chunk.
- Overly aggressive filtering can exclude genuinely relevant results.
- Post-filtering can return too few results when the filter is selective.
- Very selective filters can slow down or degrade some ANN indexes that are not filter aware.

### 9.3 Trade-offs

Pre-filtering guarantees k valid results but can be slow without index support. Post-filtering is simple but loses recall when filters are selective. Filter aware ANN search gives the best balance and is why the choice of vector database matters for heavily filtered workloads.

### 9.4 Common mistakes

- Storing inconsistent or missing metadata which makes filters unreliable.
- Post-filtering with a selective filter and returning empty or very short result lists.
- Comparing dates stored as strings in different formats.
- Letting the language model decide access filters.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice is to filter inside the vector database with filter aware search to over-fetch when post-filtering cannot be avoided and to treat permission filters as mandatory server side code.

### 10.2 Optimization techniques

Index frequently filtered metadata fields specifically keeping filter operations fast even as the dataset grows.

### 10.3 Performance recommendations

Measure how filtering affects both relevance and latency tuning the balance for the specific application's needs.

---

## 11. Real Company Usage

### 11.1 Google

Google Cloud Vertex AI Vector Search supports restricts so that a query only returns datapoints whose tags match allowed or denied values. This is metadata filtering applied inside the ANN search.

### 11.2 OpenAI

OpenAI vector stores let you attach attributes to files and pass attribute filters to the file search tool so retrieval only considers matching files.

### 11.3 Qdrant

Qdrant documents its filterable HNSW index which adds extra graph links per payload value so filtered searches stay accurate even when filters are selective.

### 11.4 Pinecone

Pinecone supports metadata filters with operators such as $eq $in and $gte in every query and recommends using them for multi tenant and time scoped search.

### 11.5 Amazon

Amazon Bedrock Knowledge Bases supports metadata filters on retrieval so developers can restrict results by attributes such as department or year attached to source files.

### 11.6 Microsoft

Azure AI Search supports filters on filterable fields in vector queries and lets you choose pre-filter or post-filter mode for vector search.

### 11.7 Production architecture

A typical production RAG system always adds a tenant and permission filter often adds a freshness or category filter and runs a single filter aware hybrid search before re-ranking.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a search system combining metadata filtering with vector similarity search over a small document set.

### 12.2 Step-by-step implementation

1. Create a small document set with metadata fields like category and date.
2. Implement a pre-filtering function that narrows documents by metadata constraints.
3. Run vector similarity search only over the filtered candidates.
4. Test with queries that include specific category or date constraints.

### 12.3 Production-ready approach

A production-ready approach uses a vector database with filter aware ANN search and payload indexes on frequently filtered fields. Permission and tenant filters are added by server code for every query. Freshness is handled with a date filter or a recency boost depending on how strict it must be.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is inconsistent metadata formatting such as mixed date formats causing filters to silently miss matching documents.

### 13.2 Debugging techniques

If filtered search returns unexpectedly few results check for inconsistent or missing metadata values across documents.

### 13.3 Monitoring

Monitor how often filters return zero or very few results that can indicate metadata quality issues.

### 13.4 Logging

Log applied metadata filters alongside search results making it easier to debug unexpected filtering behavior.

### 13.5 Security

Use metadata filters to enforce access control so users only see results they are authorised to view. Add the filter in server code from the authenticated user and never from the prompt. For strict isolation between customers consider one collection or namespace per tenant.

### 13.6 Cost optimization

Pre-filtering reduces the number of vectors that need to be searched directly lowering compute cost for large-scale systems.

---

## 14. Summary

### 14.1 Key takeaways

- Metadata retrieval filters or searches using structured fields alongside vector similarity.
- Pre-filtering is generally more efficient than post-filtering at scale.
- It is essential for honoring structured constraints like date range category or access permissions.

### 14.2 Important points to remember

- Keep metadata consistent and well-indexed for reliable filtering.
- Prefer pre-filtering whenever the vector database supports it.
- The next lesson covers query expansion adding related terms to improve retrieval.

### 14.3 Quick revision

Metadata retrieval combines vector similarity with exact filters on structured fields such as category date language and permissions. Post-filtering can lose results when filters are selective so prefer filter aware search in the vector database. The next lesson covers query expansion which improves the text side of a query by adding related terms and phrasings.

