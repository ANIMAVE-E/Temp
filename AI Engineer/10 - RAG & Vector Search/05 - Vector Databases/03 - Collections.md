# Collections

*AI Engineer › RAG & Vector Search › Vector Databases* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/collections

The previous lesson covered indexing and how IVF and HNSW make search fast. This lesson covers collections. A collection is the named container inside a vector database that holds one set of vectors and its own index and settings.

![A vector database organized into logical groupings each a separate collection](../images/collections/1785844829184-588873403.png)

*This is exactly what collections are: logical groupings of vectors within a vector database.*

---

## 1. Introduction

### 1.1 What is it?

A collection is a named group of vectors inside a vector database. Each collection has fixed settings: the vector dimension and the distance metric and usually its own index. Every vector in it must have that dimension. A search targets one collection at a time.

Think of a collection like a table in MySQL. The table fixes the columns and a collection fixes the vector size and metric. Different databases use different names. Qdrant and Chroma and Milvus say collection. Pinecone calls it an index and Weaviate calls it a collection (earlier a class). In pgvector it is simply a table with a vector column.

### 1.2 Why does it exist?

Collections exist for two reasons. First a vector index only works when all its vectors come from the same embedding model with the same dimension and metric. Second teams often want separate content such as legal documents and a product catalogue to be managed and searched and deleted separately.

### 1.3 Why should you learn it?

Collection design is one of the first decisions in any RAG project. It decides how you add a new embedding model and how you delete one customer's data and whether one search can cover several sources. A poor choice here is painful to change later because it means re ingesting data.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A well-organized filing cabinet keeps tax documents separate from medical records rather than mixing everything into one giant confusing pile. Collections give a vector database this same clean logical separation.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team has support documents legal documents and a product catalog and wants searches within each to stay separate and relevant. Collections solve this by letting each type of content live in its own dedicated group.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without collections a vector database would mix all content together making it hard to search within just one specific type of document when that is exactly what is needed.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Collection | A named group of vectors with a fixed dimension and metric and its own index |
| Schema or configuration | The settings fixed when a collection is created such as dimension and metric |
| Namespace or partition | A sub division inside one collection or index. Pinecone uses namespaces inside an index |
| Search scope | Which collection or collections a search looks in |
| Alias | A second name pointing at a collection so you can switch to a rebuilt collection without changing app code |

### 3.2 Fundamental principles

A collection for support docs a collection for legal docs and a collection for the product catalog all exist separately within the same vector database.

![Separate collections for support docs legal docs and product catalog all existing within the same vector database](../images/collections/1785788871102-383225544.png)

*This separation into distinct collections is exactly what keeps different types of content organized and independently searchable.*

### 3.3 Important components

- A distinct collection for each set of content that needs its own embedding model or settings or lifecycle.
- A fixed dimension and distance metric set at creation time.
- An index built per collection as covered in the previous lesson.
- A search interface where each query names the collection it targets.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Identify logically distinct types of content like support documents versus legal documents.
> - Create a separate collection for each type within the vector database.
> - Ingest and embed content into its appropriate collection.
> - Direct each search request to the specific collection relevant to that query.

### 4.2 Internal processing

When a search names a collection the database only touches that collection's index. Vectors in other collections are never compared. That is what keeps results from unrelated content out and why a smaller collection can also be faster to search.

![A search request searching within one specific collection only avoiding mixing unrelated content together](../images/collections/1785788872568-644115642.png)

*This scoped search is exactly what makes collections useful for keeping search results relevant and focused.*

### 4.3 Data flow

Content flows into its designated collection during ingestion and queries flow into a specific collection at search time keeping the two consistently aligned.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Different collections can use different embedding models. Collection A can hold 384 dimension vectors from one model and collection B 1024 dimension vectors from another. Each keeps its own independent settings. This is also how teams migrate models: they build a new collection with the new model and switch over when it is ready.

![Collection A using embedding model 1 and collection B using embedding model 2 each collection having its own independent settings](../images/collections/1785788874167-383133607.png)

*This independence between collections is exactly what gives teams flexibility to tailor each collection to its specific content type.*

### 5.2 Component interaction

- Collections organise the vectors that the indexes from the previous lesson operate on.
- Metadata filtering covered in the next lesson narrows search inside a single collection.
- Partitioning covered two lessons ahead splits a large collection into smaller parts.
- Multi tenancy covered in the Production RAG module decides whether each customer gets a collection or shares one with a tenant filter.

### 5.3 Scalability considerations

Each collection carries some fixed overhead such as its own index and files and memory. A few collections are cheap. Thousands of tiny ones are not. Several databases including Qdrant recommend one shared collection with a tenant id field rather than one collection per user when you have many users.

### 5.4 Where it fits in production

Production RAG systems commonly split collections by embedding model and by content type with very different structure. Smaller differences such as department or language or date are usually handled with metadata inside one collection.

---

## 6. Examples

### 6.1 Beginner example

Create two collections in Chroma with tiny hand made vectors. Search each one and then try to add a vector of the wrong size.

```python
import chromadb

client = chromadb.EphemeralClient()
support = client.create_collection("support_docs", configuration={"hnsw": {"space": "cosine"}})
legal = client.create_collection("legal_docs", configuration={"hnsw": {"space": "cosine"}})

support.add(ids=["s1", "s2"], embeddings=[[0.9, 0.1, 0.0], [0.2, 0.9, 0.1]],
            documents=["Refunds take 5 days.", "Track your order from the Orders page."])
legal.add(ids=["l1"], embeddings=[[0.8, 0.2, 0.1]],
          documents=["Refund rights are set out in clause 7 of the terms."])

query = [[1.0, 0.0, 0.0]]
print("support:", support.query(query_embeddings=query, n_results=1)["documents"][0])
print("legal  :", legal.query(query_embeddings=query, n_results=1)["documents"][0])
print("collections:", sorted(c.name for c in client.list_collections()))

try:
    support.add(ids=["s3"], embeddings=[[0.1, 0.2, 0.3, 0.4]], documents=["Wrong size vector"])
except Exception as error:
    print("error:", error)
```

Output:

```text
support: ['Refunds take 5 days.']
legal  : ['Refund rights are set out in clause 7 of the terms.']
collections: ['legal_docs', 'support_docs']
error: Collection expecting embedding with dimension of 3, got 4
```

The same refund question gives a different answer in each collection because each search only sees its own data. The last line shows the fixed dimension rule in action.

### 6.2 Intermediate example

Search one department or several. When searching several collections you query each one and merge the hits yourself.

```python
import chromadb

client = chromadb.EphemeralClient()
departments = {
    "hr_docs": (["Casual leave is 12 days a year.", "Salary is credited on the last working day."],
                [[0.9, 0.1, 0.0], [0.1, 0.9, 0.0]]),
    "it_docs": (["Reset your VPN password from the IT portal.", "Laptops are replaced every 4 years."],
                [[0.0, 0.2, 0.9], [0.6, 0.0, 0.7]]),
}
for name, (docs, vectors) in departments.items():
    collection = client.create_collection(name, configuration={"hnsw": {"space": "cosine"}})
    collection.add(ids=[f"{name}-{i}" for i in range(len(docs))], embeddings=vectors, documents=docs)

def search(query_vector, collection_names, k=2):
    hits = []
    for name in collection_names:
        result = client.get_collection(name).query(query_embeddings=[query_vector], n_results=k)
        for doc, distance in zip(result["documents"][0], result["distances"][0]):
            hits.append((round(distance, 3), name, doc))
    return sorted(hits)[:k]

leave_question = [0.95, 0.05, 0.1]
print("HR only :", search(leave_question, ["hr_docs"], k=1))
print("all     :", search(leave_question, ["hr_docs", "it_docs"]))
```

Output:

```text
HR only : [(0.007, 'hr_docs', 'Casual leave is 12 days a year.')]
all     : [(0.007, 'hr_docs', 'Casual leave is 12 days a year.'), (0.274, 'it_docs', 'Laptops are replaced every 4 years.')]
```

Merging by distance works here because both collections use the same model and metric. If they used different models the scores would not be comparable and you would need a re ranker covered in the Re-Ranking module.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Qdrant documents collection aliases so that a team can rebuild a collection with a new embedding model in the background and then switch the alias in one atomic step. Weaviate and Milvus offer aliases for the same reason.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example that creates two persistent collections with their settings and some descriptive metadata and searches one of them.

```python
import chromadb

client = chromadb.PersistentClient(path="./chroma_data")

support = client.get_or_create_collection(
    name="support_docs",
    configuration={"hnsw": {"space": "cosine"}},
    metadata={"embedding_model": "all-MiniLM-L6-v2", "owner": "support team"},
)
legal = client.get_or_create_collection(
    name="legal_docs",
    configuration={"hnsw": {"space": "cosine"}},
    metadata={"embedding_model": "all-MiniLM-L6-v2", "owner": "legal team"},
)

support.upsert(ids=["s1", "s2"], documents=["Refunds take 5 days.", "Track your order from the Orders page."])
legal.upsert(ids=["l1"], documents=["Terms of service apply to all users."])

print([c.name for c in client.list_collections()])
print(support.count(), legal.count())

results = support.query(query_texts=["refund policy"], n_results=1)
print(results["documents"][0])
```

### 7.2 Code explanation

- get_or_create_collection creates the collection the first time and opens it after that so the script can run again safely.
- configuration sets the cosine metric for the collection's HNSW index. metadata stores free notes such as which embedding model was used.
- upsert with stable ids means running the script twice does not create duplicates.
- No embeddings are passed so Chroma embeds the text with its default model. The first run downloads this small model.
- Querying support only searches support content. The refunds line should be returned.

### 7.3 Best coding practices

- Create a new collection when the embedding model or dimension or metric differs.
- Use metadata fields rather than new collections for small differences such as department or date.
- Record the embedding model name with each collection.
- Avoid thousands of tiny collections. Use a shared collection with a tenant field when you have many users.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Qdrant and Chroma and Milvus use the term collection.
- Pinecone uses an index as the top level container and namespaces inside it.
- Weaviate uses collections and supports native multi tenancy inside a collection.
- pgvector uses ordinary tables with a vector column.

### 8.2 Frameworks

LangChain and LlamaIndex vector store classes take a collection name (or index or table name) when you connect. Changing that name is how you point an app at a different set of documents.

### 8.3 Tools

Most databases have a web console for listing collections with their size and settings such as the Qdrant dashboard and the Pinecone console and Attu for Milvus.

### 8.4 When to use each

| Situation | Use |
|---|---|
| Different embedding model or dimension or metric | Separate collections |
| Same model but different department or language or date | One collection with metadata filters |
| Many small customers | One collection with a tenant id field or a built in tenant feature |
| A few large customers with strict isolation needs | A collection per customer |
| Rolling out a new embedding model | A new collection plus an alias switch |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Keeps different content types and models cleanly separated.
- Each collection can have its own embedding model and metric and index settings.
- Deleting or rebuilding one collection does not touch the others.

### 9.2 Drawbacks

- Each collection adds overhead so very many collections become expensive.
- Searching across collections needs extra code to query each one and merge results.
- Settings such as dimension cannot be changed later without rebuilding.

### 9.3 Trade-offs

A regular database organises rows into tables and a vector database organises vectors into collections. The trade off is the same as with tables: more separate tables give clean isolation but make cross table queries harder.

![A regular database organizing data into tables and a vector database organizing vectors into collections as a similar organizing idea](../images/collections/1785788875714-475636452.png)

*This familiar parallel makes collections an intuitive concept for anyone already comfortable with traditional databases.*

### 9.4 Common mistakes

- Mixing vectors from two embedding models in one collection.
- Creating a collection per user for thousands of users.
- Using separate collections for every small category when a metadata filter would do.
- Forgetting to record which embedding model a collection uses.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is to draw collection boundaries around embedding models and truly different content. Smaller distinctions go into metadata and aliases are used for zero downtime rebuilds.

### 10.2 Optimization techniques

Keep the number of collections small. Use payload or metadata indexes and filters for sub groups inside a collection.

### 10.3 Performance recommendations

Review collection design when adding a new data source or embedding model. Check collection sizes regularly and split or merge when one becomes far larger than planned.

---

## 11. Real Company Usage

### 11.1 Qdrant

Qdrant uses collections as its main unit. Each collection fixes vector size and distance. Its docs recommend one collection with payload based partitioning for most multi user setups.

### 11.2 Pinecone

Pinecone organises data into indexes and uses namespaces inside an index to keep each tenant's records separate.

### 11.3 Weaviate

Weaviate organises data into collections and offers a multi tenancy mode that keeps each tenant in its own shard inside a collection.

### 11.4 Milvus

Milvus groups data into collections with a fixed schema and supports partitions inside each collection and aliases across collections.

### 11.5 OpenAI

OpenAI's file search uses vector stores as named containers. An assistant or response request names which vector stores to search.

### 11.6 Production architecture

A typical production system has one collection per embedding model and major content type. It uses metadata for departments and tenants and aliases for swapping in rebuilt collections.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small app with two collections for two departments and a search that can cover one or both.

### 12.2 Step-by-step implementation

- Create hr_docs and it_docs collections with the same embedding model and cosine metric.
- Add ten documents to each.
- Search each collection separately and check that results never mix.
- Write a function that searches both and merges hits by distance.
- Try adding a vector of the wrong size and read the error.

### 12.3 Production-ready approach

A production ready approach writes down the collection design: which model and metric each collection uses and what goes in it and who owns it. It keeps aliases in front of collections so rebuilds need no code change.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is querying the wrong collection because the name is hardcoded in one place and changed in another. Another is adding vectors from a new embedding model into an old collection of the same dimension. That gives no error but ruins search.

### 13.2 Debugging techniques

If results look irrelevant print the collection name and its stored embedding model and count. Then query with a known document's own text and check that it comes back first.

### 13.3 Monitoring

Monitor collection sizes and growth over time watching for any that may need to be split or reorganized.

### 13.4 Logging

Log which collection each search request targeted supporting easier debugging of misdirected queries.

### 13.5 Security

Separate collections give strong isolation for a few high value customers. For many tenants in one collection every query must carry a tenant filter. Test that a missing filter is impossible in your code.

### 13.6 Cost optimization

Fewer larger collections use memory more efficiently than many small ones. Delete old collections after a model migration finishes.

---

## 14. Summary

### 14.1 Key takeaways

- A collection is a named group of vectors with a fixed dimension and metric and its own index.
- Search targets one collection so unrelated content stays out.
- Each collection can use its own embedding model and settings.

### 14.2 Important points to remember

- Collections are like tables in a regular database.
- Split collections by embedding model and very different content. Use metadata for smaller differences.
- The next lesson covers metadata filtering which narrows search inside a collection.

### 14.3 Quick revision

A collection is a named container of vectors with a fixed dimension and metric and its own index much like a table in a regular database. Use separate collections for different models and very different content and use metadata for the rest. The next lesson covers metadata filtering.

