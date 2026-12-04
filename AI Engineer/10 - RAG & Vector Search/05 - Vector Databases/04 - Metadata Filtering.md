# Metadata Filtering

*AI Engineer › RAG & Vector Search › Vector Databases* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/metadata-filtering

The previous lesson covered collections and how each one holds one set of vectors with its own settings. This lesson covers metadata filtering. It narrows a similarity search inside a collection with structured conditions such as year or department or who may see a document. It uses the metadata you attached to chunks in the Document Ingestion module.

![Vector similarity search combined with filters on metadata fields like category date or owner](../images/metadata-filtering/1785844830699-287213978.png)

*This is exactly what metadata filtering does: it narrows a similarity search using structured fields alongside the vectors.*

---

## 1. Introduction

### 1.1 What is it?

Metadata filtering combines similarity search with conditions on structured fields stored next to each vector. A query becomes: find the chunks closest in meaning to this question where year is at least 2025 and department is HR.

Metadata is a small set of key value pairs on each record such as year = 2026 and department = hr and access = all. Filters use operators such as equals and in a list and greater than and can be combined with and and or.

### 1.2 Why does it exist?

Similarity alone cannot express rules such as only current policies or only documents this user may see. An old policy and a new one can be almost identical in meaning so the old one may rank first. A filter removes it before ranking matters.

### 1.3 Why should you learn it?

Almost every real RAG system needs filters. Access control and freshness and per product or per language search all depend on them. How the database applies the filter also decides whether you get k results or far fewer. Knowing the mechanics avoids a nasty production bug.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Searching a library catalog for books about a topic published only in the last five years combines a topic search with a specific structured condition. Metadata filtering gives a vector database this same combined power.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants their assistant to only reference the most current policy documents ignoring outdated ones that happen to still be semantically similar. Metadata filtering solves this by adding a date condition alongside the semantic search.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without metadata filtering a RAG system might retrieve a semantically relevant but outdated or otherwise inappropriate document since similarity alone cannot express these additional constraints.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Metadata | Key value fields stored with each vector such as year or source or access group |
| Metadata filter | A structured condition such as year >= 2025 applied with the similarity search |
| Post filtering | Search the top k first and then drop results that fail the filter. Can return fewer than k |
| Pre filtering | Find all records that pass the filter first and then search only those |
| Filtered ANN search | The index itself skips non matching vectors while it searches as in Qdrant or Weaviate |
| Payload or metadata index | An index on a metadata field that makes filters fast |
| Access control filtering | Using filters to enforce which users can see which content |

### 3.2 Fundamental principles

Semantic similarity search and a metadata filter such as year equals 2026 combine to give results that match both the meaning and the condition. The order in which the database applies them matters as much as the filter itself.

![Semantic similarity search and a metadata filter like date equals 2024 combining producing results matching both meaning and the filter](../images/metadata-filtering/1785788961699-892789560.png)

*This combination of meaning and structure is exactly what makes metadata filtering such a powerful complement to plain semantic search.*

### 3.3 Important components

- Metadata fields attached to every chunk during document ingestion.
- A filter condition built from operators such as equals and in and greater than and combined with and or or.
- An index on frequently filtered fields so the database can find matching records quickly.
- A search strategy that combines the filter with the vector index: post filtering or pre filtering or filtered ANN search.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Receive a query and the filter conditions such as the user's access groups and a minimum year.
> - Embed the query.
> - Use the metadata index to find which records pass the filter.
> - Search only among those records or let the vector index skip records that fail the filter while it searches.
> - Return the top k results that satisfy both meaning and filter.

### 4.2 Internal processing

Common filter fields are date and category and author or source and tenant and access group. Databases apply filters in one of three ways. Post filtering searches the vector index for the top k and then removes non matching results. It is simple but can return too few results when the filter is strict. Pre filtering finds the matching records first and then searches only those. It is exact but can be slow when many records match. Filtered ANN search checks the filter while walking the index graph which is what Qdrant and Weaviate and Milvus do. pgvector applies filters after the HNSW scan but since version 0.8 it can keep scanning (iterative index scans) until enough rows pass the filter.

![Common metadata filter fields including date category and author or source](../images/metadata-filtering/1785788963402-523904731.png)

*These common fields are exactly the kind of structured information the metadata extraction covered in an earlier module typically captures.*

### 4.3 Data flow

A query and its filter conditions flow into the vector database together and only results satisfying both the semantic match and the filter conditions flow back out.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Search without filtering can return relevant but possibly outdated results. Search with a date filter returns only current relevant results instead.

![Search without filtering returning relevant but possibly outdated results and search with a date filter returning only current relevant results](../images/metadata-filtering/1785788965071-51876955.png)

*This precision improvement is exactly the practical value metadata filtering adds on top of plain semantic search.*

### 5.2 Component interaction

- Metadata filtering uses the metadata extracted during document ingestion.
- It operates inside one collection from the previous lesson.
- Partitioning covered in the next lesson physically splits data by a key such as tenant or date so a filter on that key only touches one part.

### 5.3 Scalability considerations

Filters stay fast only when the filtered fields are indexed. Without a payload index the database must check every record's metadata. Very strict filters on an HNSW graph can also break the graph walk which is why some databases switch to an exact scan of the matching records when few records match.

### 5.4 Where it fits in production

Production RAG systems use metadata filters for access control and freshness and tenant isolation and product or language scoping. Access filters are added by the backend from the logged in user and never taken from the user's text.

---

## 6. Examples

### 6.1 Beginner example

Store two refund policies and search with and without a year filter. Hand made two number vectors keep it runnable without a model.

```python
import chromadb

client = chromadb.EphemeralClient()
policies = client.create_collection("policies", configuration={"hnsw": {"space": "cosine"}})

policies.add(
    ids=["p1", "p2", "p3"],
    embeddings=[[0.9, 0.1], [0.95, 0.05], [0.1, 0.9]],
    documents=["Refunds take 5 days.", "Old refund policy: refunds take 10 days.", "Shipping takes 2 days."],
    metadatas=[{"year": 2026, "category": "refunds"}, {"year": 2020, "category": "refunds"}, {"year": 2026, "category": "shipping"}],
)

refund_question = [[1.0, 0.0]]
no_filter = policies.query(query_embeddings=refund_question, n_results=1)
with_filter = policies.query(query_embeddings=refund_question, n_results=1, where={"year": {"$gte": 2025}})

print("no filter   :", no_filter["documents"][0])
print("year >= 2025:", with_filter["documents"][0])
```

Output:

```text
no filter   : ['Old refund policy: refunds take 10 days.']
year >= 2025: ['Refunds take 5 days.']
```

Without the filter the outdated policy wins because its vector happens to be closer. The year filter removes it.

### 6.2 Intermediate example

See why post filtering is risky. HR is only 4 percent of the data. We take the top 5 overall and then keep HR rows and compare that with filtering first.

```python
import numpy as np

rng = np.random.default_rng(3)
n = 10_000
vectors = rng.normal(size=(n, 32))
vectors /= np.linalg.norm(vectors, axis=1, keepdims=True)
department = rng.choice(["hr", "it", "sales", "legal"], size=n, p=[0.04, 0.32, 0.32, 0.32])

query = rng.normal(size=32)
query /= np.linalg.norm(query)
scores = vectors @ query
k = 5

top_k = np.argsort(-scores)[:k]
post_filtered = [i for i in top_k if department[i] == "hr"]

hr_ids = np.where(department == "hr")[0]
pre_filtered = hr_ids[np.argsort(-scores[hr_ids])[:k]]

print("HR share of data:", f"{np.mean(department == 'hr'):.1%}")
print("post-filter results:", len(post_filtered))
print("pre-filter results :", len(pre_filtered))
```

Output:

```text
HR share of data: 4.0%
post-filter results: 0
pre-filter results : 5
```

Post filtering found zero HR results even though 400 HR records exist. Pre filtering or filtered ANN search always returns k when enough records match. If your database post filters you must ask for a much larger k or enable its iterative scan option.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Enterprise assistants store an access group list on each chunk copied from the source system's permissions. The backend adds a filter such as `access in [user's groups]` to every query so a user can never retrieve chunks from documents they cannot open.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example that combines an access control filter with a freshness filter using Chroma's $and and $in and $gte operators.

```python
import chromadb

client = chromadb.EphemeralClient()
docs = client.create_collection("company_docs", configuration={"hnsw": {"space": "cosine"}})

docs.add(
    ids=["d1", "d2", "d3", "d4"],
    embeddings=[[0.9, 0.1, 0.0], [0.85, 0.2, 0.0], [0.8, 0.1, 0.3], [0.1, 0.9, 0.1]],
    documents=[
        "Leave policy 2026: 24 days of paid leave.",
        "Leave policy 2022: 18 days of paid leave.",
        "Board notes: leave policy budget for 2026.",
        "Laptop refresh happens every 4 years.",
    ],
    metadatas=[
        {"year": 2026, "access": "all", "department": "hr"},
        {"year": 2022, "access": "all", "department": "hr"},
        {"year": 2026, "access": "board", "department": "finance"},
        {"year": 2025, "access": "all", "department": "it"},
    ],
)

def search(query_vector, user_groups, min_year, k=3):
    where = {"$and": [
        {"access": {"$in": user_groups}},
        {"year": {"$gte": min_year}},
    ]}
    result = docs.query(query_embeddings=[query_vector], n_results=k, where=where)
    return list(zip(result["ids"][0], result["documents"][0]))

leave_question = [1.0, 0.1, 0.1]
print("employee:", search(leave_question, ["all"], 2025, k=1))
print("board   :", search(leave_question, ["all", "board"], 2025, k=2))
```

Output:

```text
employee: [('d1', 'Leave policy 2026: 24 days of paid leave.')]
board   : [('d1', 'Leave policy 2026: 24 days of paid leave.'), ('d3', 'Board notes: leave policy budget for 2026.')]
```

### 7.2 Code explanation

- metadatas stores year and access and department with each document.
- $in keeps documents whose access value is one of the user's groups. $gte keeps documents from min_year onwards. $and requires both.
- The employee never sees the board notes and nobody sees the 2022 policy.
- user_groups would come from your login system and not from the question text.
- With real text you would pass query_texts instead of query_embeddings and Chroma would embed the question for you.

### 7.3 Best coding practices

- Use the same field names and types across all sources. A year stored as "2026" in one source and 2026 in another will not match the same filter.
- Index fields you filter on often.
- Store dates as numbers such as a Unix timestamp or yyyymmdd so range filters work.
- Build access filters in backend code from the authenticated user.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Qdrant with payload indexes and filtering built into its HNSW search.
- Weaviate and Milvus with filtered vector search and scalar indexes.
- Pinecone with metadata filters using operators such as $eq and $in and $gte.
- Chroma with where filters on metadata and where_document filters on text.
- pgvector where filters are ordinary SQL WHERE clauses.

### 8.2 Frameworks

LangChain and LlamaIndex pass filters through to the vector store. LangChain also has a self query retriever where an LLM turns a question such as policies from 2025 into a filter. Treat such generated filters with care and never let them control access.

### 8.3 Tools

Database consoles such as the Qdrant dashboard and the Pinecone console let you try filters by hand and see how many records match.

### 8.4 When to use each

Use filters for any hard rule: access and tenant and freshness and product or language. Use soft ranking signals such as boosting newer documents in a re ranking step when old documents are still allowed but less useful.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Adds precise rules on top of flexible semantic search.
- Supports access control and tenant isolation and freshness.
- Strict filters can also make search faster by shrinking the candidate set.

### 9.2 Drawbacks

- Needs consistent well structured metadata across all sources.
- Overly strict filters can exclude useful results.
- Post filtering databases can return fewer than k results.

### 9.3 Trade-offs

A user's access level can be checked against permission metadata so only authorised documents are returned. The trade off is upkeep: permissions change in the source system and must be synced to the metadata or users will see too much or too little.

![A user's access level filtering by permission metadata ensuring only authorized documents are returned](../images/metadata-filtering/1785788966618-813062949.png)

*This access control application is one of the most important practical uses of metadata filtering in production systems.*

### 9.4 Common mistakes

- Inconsistent metadata names or types across sources.
- Relying on post filtering with a small k and a strict filter.
- Letting an LLM or the user's text decide access filters.
- Not re syncing metadata when permissions change at the source.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is to filter for every hard rule and to enforce access control in the retrieval layer with filters built from the authenticated user.

### 10.2 Optimization techniques

Keep one metadata schema across all sources and validate it during ingestion. Reject chunks with missing required fields.

### 10.3 Performance recommendations

Create payload or metadata indexes on frequently filtered fields. Check how your database combines filters with the vector index and test strict filters to confirm you still get k results.

---

## 11. Real Company Usage

### 11.1 Qdrant

Qdrant documents filterable HNSW. It adds extra graph links based on indexed payload fields so filtered searches stay accurate.

### 11.2 Pinecone

Pinecone supports metadata filters with MongoDB style operators such as $eq and $in and $gte on every query.

### 11.3 pgvector

pgvector 0.8 added iterative index scans so filtered HNSW queries keep scanning until enough rows pass the WHERE clause.

### 11.4 OpenAI

OpenAI's file search lets you attach attributes to files in a vector store and filter on them in a search.

### 11.5 Microsoft

Azure AI Search lets you choose pre filtering or post filtering for vector queries and documents security trimming with filters.

### 11.6 Production architecture

A typical production system copies permissions and dates and source info into each chunk's metadata at ingestion. Its retriever adds tenant and access filters from the logged in user to every vector query.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a search tool that combines similarity with freshness and access filters and test what happens with strict filters.

### 12.2 Step-by-step implementation

- Add 20 documents with year and department and access metadata.
- Run a search with no filter and note the results.
- Add a year filter and then an access filter and compare.
- Make a filter that matches only one or two documents and check how many results come back.
- Log the filter used for each query.

### 12.3 Production-ready approach

A production ready approach builds access filters in the backend from the logged in user and tests them with automated checks. Those checks try to retrieve restricted chunks and must always fail.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is inconsistent metadata types or names so a filter silently misses documents. Another is post filtering with a small k which returns empty results for rare categories.

### 13.2 Debugging techniques

If a filtered search returns too few results first count how many records pass the filter on its own. If plenty pass but few come back the database is post filtering. Raise k or enable its iterative or filtered search option.

### 13.3 Monitoring

Monitor how many results each filtered query returns. A rising share of queries with fewer than k results points to stale metadata or a post filtering problem.

### 13.4 Logging

Log the filter conditions applied to each search request supporting easier debugging of unexpected result sets.

### 13.5 Security

Never take access filters from the user's question or an LLM's output. Test that every query path adds the tenant and access filter and that deleted or restricted documents disappear from results.

### 13.6 Cost optimization

Properly indexed metadata fields keep filtered search efficient avoiding costly full scans of the collection.

---

## 14. Summary

### 14.1 Key takeaways

- Metadata filtering combines similarity search with structured conditions on metadata fields.
- Databases apply filters by post filtering or pre filtering or filtered ANN search.
- It powers access control and freshness and tenant isolation.

### 14.2 Important points to remember

- Post filtering with strict filters can return fewer than k results.
- Keep metadata consistent and index filtered fields.
- The next lesson covers partitioning which splits a collection into parts by a key.

### 14.3 Quick revision

Metadata filtering adds structured conditions such as year and access group to similarity search. Check whether your database post filters or pre filters or filters inside the index because that decides if strict filters still return k results. The next lesson covers partitioning.

