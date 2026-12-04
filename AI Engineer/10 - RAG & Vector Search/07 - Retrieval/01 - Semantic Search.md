# Semantic Search

*AI Engineer › RAG & Vector Search › Retrieval* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/semantic-search

The previous module covered ANN search algorithms finding approximate nearest neighbors efficiently. This lesson starts a new module on retrieval beginning with semantic search finding results by meaning rather than exact words.

![A query matched by meaning returning relevant results even with different words](../images/semantic-search/1785844967274-746362358.png)

*This is exactly what semantic search does: it finds relevant results by meaning not just matching exact words.*

---

## 1. Introduction

### 1.1 What is it?

Semantic search finds results based on their meaning rather than their exact words. Every document is turned into an embedding vector ahead of time. At query time the question is embedded with the same model and the system returns the documents whose vectors sit closest to it.

Closeness is measured with cosine similarity or dot product which you met in the vector math lessons. A high score means the two pieces of text talk about the same thing even when they share no words at all.

### 1.2 Why does it exist?

Users rarely use the same words as the people who wrote the content. A student types cheap laptop while the product page says affordable notebook computer. A customer writes my UPI payment is stuck while the help article is titled pending transactions. Classic keyword search scores these pairs as zero because no word matches.

This gap is called the vocabulary mismatch problem. Semantic search exists to close it by comparing meaning instead of spelling.

### 1.3 Why should you learn it?

Almost every RAG system starts with a semantic search step that picks the chunks the language model will read. If this step returns the wrong chunks the model answers from the wrong context no matter how good the model is.

This lesson opens the Retrieval module. The lessons that follow on keyword search hybrid search dense and sparse retrieval and query rewriting all build on the ideas here.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Asking a librarian for a book about a cheap laptop and being handed a book about affordable notebook computers shows understanding of intent not just matching words. Semantic search works the same way matching meaning instead of exact wording.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A support search tool returns nothing useful when a user types different words than what appears in the documentation. Semantic search solves this by matching based on meaning regardless of the exact words used.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without semantic search a retrieval system misses many genuinely relevant results simply because the wording did not match. Adding more synonyms by hand does not scale because every domain and every language has its own vocabulary. Embeddings learn these relations from data once and apply them to every query.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Semantic search | Finding results based on meaning rather than exact word matches |
| Embedding | A numeric vector that represents the meaning of a piece of text (covered in an earlier module) |
| Query vector | The embedding of the user query produced by the same model used for the documents |
| Vector similarity | A score such as cosine similarity or dot product that says how close two embeddings are |
| Top k | The number of best matching results returned for one query |
| Bi-encoder | A model that embeds the query and each document separately so document vectors can be computed once and stored |
| Similarity threshold | A minimum score below which results are dropped as not relevant enough |

### 3.2 Fundamental principles

A query like cheap laptop gets embedded and its meaning compared against stored content matching a result like affordable notebook computer without needing an exact keyword match.

![A query for cheap laptop being embedded and compared by meaning matching a result for affordable notebook computer skipping the need for exact keyword match](../images/semantic-search/1785790779340-610221313.png)

*This meaning-based match is exactly what separates semantic search from simple keyword matching.*

### 3.3 Important components

- An embedding model covered in an earlier module converting text into vectors.
- A vector database covered in an earlier module storing these vectors for fast lookup.
- An ANN search algorithm covered in the previous module finding the closest matches efficiently.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take a user query and pass it through an embedding model.
> - Convert the query into a query vector representing its meaning.
> - Use an ANN search algorithm to find the closest stored vectors.
> - Return the matching results ranked by similarity.

### 4.2 Internal processing

A user query passes through an embedding model and becomes a query vector. The ANN index compares this vector with the stored document vectors and returns the top k candidates with their scores. The application then drops results below a similarity threshold and passes the rest on to the user or to the language model.

The heavy work of embedding documents happens once at indexing time. At query time only one short text is embedded which is why semantic search can answer in tens of milliseconds.

![A user query going through an embedding model becoming a query vector going through ANN search and producing ranked results](../images/semantic-search/1785790781063-733933563.png)

*This full pipeline is exactly how semantic search combines everything covered in the earlier modules into one working system.*

### 4.3 Data flow

Data moves along two paths. The offline path reads documents splits them into chunks embeds each chunk and writes the vectors with their ids into the vector database. The online path embeds each incoming query searches the index and joins the returned ids back to the original text and metadata.

Both paths must use the same embedding model and the same preprocessing. The picture below contrasts what each kind of search actually compares. Keyword search matches exact words and phrases. Semantic search matches meaning even when different words are used.

![Keyword search matching exact words and phrases and semantic search matching meaning even with different words](../images/semantic-search/1785790782767-800981989.png)

*This contrast previews exactly the comparison covered in more depth in the next lesson on keyword search.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A typical semantic search system has four parts. An ingestion job that chunks and embeds content. A vector store with an ANN index. A query service that embeds the question and runs the search. A consumer which is either a search results page or the prompt builder of a RAG application.

The diagram shows the core behaviour this architecture delivers. A query for automobile can match results for car vehicle and sedan because all of them are related in meaning even though none share the exact same word.

![A query for automobile matching results for car vehicle and sedan](../images/semantic-search/1785790784316-887448261.png)

*This kind of synonym and related-concept matching is one of the clearest practical advantages of semantic search over exact keyword matching.*

### 5.2 Component interaction

- Semantic search relies directly on the embeddings covered in an earlier module to represent meaning.
- It uses the vector databases and ANN algorithms both covered in earlier modules to store and search efficiently.
- Keyword search covered in the next lesson offers a complementary approach based on exact matching.

### 5.3 Scalability considerations

Semantic search scales well when paired with an efficient ANN algorithm covered in the previous module keeping latency low even at large dataset sizes.

### 5.4 Where it fits in production

Semantic search sits at the core of nearly every RAG system retrieving relevant context to pass along to a language model.

---

## 6. Examples

### 6.1 Beginner example

Start with a toy example that you can run without downloading any model. Each document gets a small hand written vector where the four positions roughly stand for price focus computers vehicles and phones. Real embeddings have hundreds of dimensions learned from data but the ranking logic is identical.

```python
import numpy as np

docs = {
    "Affordable notebook computer for students": [0.9, 0.8, 0.0, 0.1],
    "Luxury sports car review": [0.0, 0.1, 0.9, 0.0],
    "Best budget smartphone under 15000": [0.8, 0.2, 0.0, 0.9],
}
query = np.array([0.8, 0.9, 0.0, 0.1])

def cosine(a, b):
    a, b = np.array(a), np.array(b)
    return float(a @ b / (np.linalg.norm(a) * np.linalg.norm(b)))

ranked = sorted(docs.items(), key=lambda kv: cosine(query, kv[1]), reverse=True)
for text, vec in ranked:
    print(f"{cosine(query, vec):.3f}  {text}")

```

Output:

```text
0.993  Affordable notebook computer for students
0.617  Best budget smartphone under 15000
0.082  Luxury sports car review
```

The query cheap laptop shares no word with the top document yet it scores 0.993 because the vectors point in almost the same direction.

### 6.2 Intermediate example

Now compare word overlap with vector similarity on the same three documents. A fifth vector position stands for accessories so the laptop bag document is close to the topic of laptops but not the same thing.

```python
import numpy as np

docs = [
    "Affordable notebook computer for students",
    "Laptop bag with cheap shipping",
    "Best budget smartphone under 15000",
]
doc_vecs = np.array([
    [0.9, 0.8, 0.0, 0.1, 0.0],
    [0.3, 0.2, 0.0, 0.0, 0.9],
    [0.8, 0.2, 0.0, 0.9, 0.0],
])
query = "cheap laptop"
query_vec = np.array([0.8, 0.9, 0.0, 0.1, 0.0])

def keyword_score(q, d):
    return len(set(q.lower().split()) & set(d.lower().split()))

def cosine_scores(q, m):
    q = q / np.linalg.norm(q)
    m = m / np.linalg.norm(m, axis=1, keepdims=True)
    return m @ q

kw = [keyword_score(query, d) for d in docs]
sem = cosine_scores(query_vec, doc_vecs)
print("Keyword scores :", kw)
print("Semantic scores:", np.round(sem, 3).tolist())
print("Keyword winner :", docs[int(np.argmax(kw))])
print("Semantic winner:", docs[int(np.argmax(sem))])

```

Output:

```text
Keyword scores : [0, 2, 0]
Semantic scores: [0.993, 0.359, 0.617]
Keyword winner : Laptop bag with cheap shipping
Semantic winner: Affordable notebook computer for students
```

Word overlap picks the laptop bag because it contains both query words. Semantic search picks the notebook computer which is what the user actually wanted. The next lesson shows the cases where the opposite happens and keyword matching wins.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Customer support search is a classic fit. Customers describe problems in their own words such as money deducted but order not placed while the help article is titled failed payment refunds. A semantic search layer over the help centre maps both to the same meaning and surfaces the right article before the customer raises a ticket.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete semantic search function with a real embedding model. It needs the sentence-transformers package and downloads the small all-MiniLM-L6-v2 model on first run.

```python
from sentence_transformers import SentenceTransformer

model = SentenceTransformer("sentence-transformers/all-MiniLM-L6-v2")

documents = [
    "Affordable notebook computer for students",
    "Luxury sports car review",
    "Best budget smartphone under 15000",
]
doc_embeddings = model.encode_document(documents, normalize_embeddings=True)

def semantic_search(query, top_k=2):
    query_embedding = model.encode_query([query], normalize_embeddings=True)
    scores = model.similarity(query_embedding, doc_embeddings)[0]
    top = scores.argsort(descending=True)[:top_k]
    return [(documents[i], round(float(scores[i]), 3)) for i in top]

for doc, score in semantic_search("cheap laptop"):
    print(score, doc)

```

Running it prints the two best documents with their cosine scores. The notebook computer document ranks first for cheap laptop. The exact scores depend on the model version so do not hard code them in tests.

### 7.2 Code explanation

- encode_document and encode_query embed the documents and the query. For this model both use the same encoder but models such as E5 or BGE add a query or passage prefix and these methods apply it for you.
- normalize_embeddings=True scales every vector to length one so the dot product equals cosine similarity.
- model.similarity returns a score matrix of shape queries by documents. Row 0 holds the scores for our single query.
- argsort with descending=True orders the documents from most to least similar and the slice keeps the top k.

### 7.3 Best coding practices

- Use the same embedding model for both documents and queries. Vectors from two different models live in different spaces and cannot be compared.
- Normalize embeddings so that cosine similarity and dot product give the same ranking.
- Embed documents in batches at indexing time and store the vectors. Never re-embed the whole corpus per query.
- Return scores along with results so the caller can apply a threshold.
- Respect the model's maximum input length. all-MiniLM-L6-v2 truncates input after 256 word pieces so long documents must be chunked first.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Sentence Transformers for open embedding models such as all-MiniLM-L6-v2 BGE E5 and multilingual models that handle Hindi and other Indian languages.
- Hosted embedding APIs such as OpenAI text-embedding-3-small and Cohere Embed when you do not want to run a model yourself.
- FAISS for an in-process vector index and Chroma Qdrant Milvus Weaviate or pgvector as vector databases.
- LangChain and LlamaIndex which wrap all of these behind a common retriever interface.

### 8.2 Frameworks

In LangChain a vector store becomes a retriever through vector_store.as_retriever() and in LlamaIndex through index.as_retriever(). Elasticsearch and OpenSearch also offer k nearest neighbour search on dense vector fields so teams that already run them can add semantic search without a new database.

### 8.3 Tools

Build a small labelled set of queries with their correct documents and measure recall at k and MRR. Evaluation metrics are covered in detail later in the evaluation module. The MTEB leaderboard on Hugging Face is a useful starting point for comparing embedding models but always confirm the choice on your own data.

### 8.4 When to use each

Use semantic search when users ask in natural language and their wording varies. Use keyword search when exact tokens such as order ids error codes or product SKUs decide relevance. Use hybrid search which combines both when you need both behaviours which is true for most production RAG systems.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Finds relevant results even when the query uses different words than the content.
- Handles synonyms and related concepts naturally without extra effort.

### 9.2 Drawbacks

- Can miss results that need an exact match such as product codes error numbers or rare names.
- Depends heavily on the quality of the embedding model and its fit to the domain and language.
- Handles negation and numbers poorly. Laptops under 50000 and laptops over 50000 can get very similar vectors.
- Always returns the nearest vectors even when nothing relevant exists so a threshold is needed to avoid confident wrong results.

### 9.3 Trade-offs

Semantic search excels at meaning-based matching but can struggle with exact terms. Keyword search covered in the next lesson handles the opposite case well.

### 9.4 Common mistakes

- Relying only on semantic search when exact term matching such as product codes actually matters for the application.
- Using a poorly suited embedding model for the specific domain or language.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice often combines semantic search with keyword search covered in the next lesson for the most balanced results.

### 10.2 Optimization techniques

Choose an embedding model suited to your domain and language. For Hinglish or Hindi queries test a multilingual model. Chunk long documents into passages of a few hundred tokens so each vector represents one idea. Fine tune the embedding model on your own query and document pairs when general models plateau.

### 10.3 Performance recommendations

Pair semantic search with an efficient ANN index such as HNSW from the previous module to keep latency low at scale. Cache embeddings for frequent queries. Smaller embedding dimensions reduce memory and speed up search with a modest loss in quality.

---

## 11. Real Company Usage

### 11.1 Google

In 2019 Google announced that it uses the BERT language model in Search to understand the intent behind queries rather than only matching keywords. This is a well documented public example of meaning based matching at web scale.

### 11.2 OpenAI

OpenAI offers vector stores and a file search tool in its API. Uploaded files are chunked and embedded and the tool retrieves the most relevant chunks for a question using semantic search together with keyword search.

### 11.3 Meta

Meta published Embedding based Retrieval in Facebook Search at KDD 2020. The paper describes how Facebook search embeds queries and documents into one vector space and retrieves candidates with ANN search alongside its older term based retrieval.

### 11.4 Spotify

Spotify described its natural language search for podcast episodes in 2022. It embeds queries and episode metadata with a sentence encoder and retrieves episodes by vector similarity so that a query about a topic finds episodes that never use the exact phrase.

### 11.5 Amazon

Amazon researchers published Semantic Product Search at KDD 2019. The paper trains a neural model that maps queries and products into one space to find products that keyword matching on titles would miss.

### 11.6 Microsoft

Microsoft Azure AI Search offers vector search and a semantic ranker that re-scores results by meaning. Bing has also publicly described using transformer models to understand queries since 2019.

### 11.7 Production architecture

A typical production RAG system runs semantic search and keyword search in parallel merges the two result lists and re-ranks the merged candidates before building the prompt. Hybrid search and re-ranking are covered in their own lessons.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small semantic search tool over a set of documents and test it with queries that use different wording than the documents.

### 12.2 Step-by-step implementation

1. Collect a small set of documents covering a specific topic.
2. Generate embeddings for all documents using an embedding model.
3. Embed a set of test queries using different wording than the documents.
4. Confirm semantic search still returns relevant results despite the wording differences.

### 12.3 Production-ready approach

A production-ready approach pairs semantic search with an efficient vector database and ANN index both covered in earlier modules for fast results at scale.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is using different embedding models or versions for documents and queries. Scores look random and good documents never rank first. Another frequent bug is forgetting the query and passage prefixes that models such as E5 expect which quietly lowers quality.

### 13.2 Debugging techniques

If results look irrelevant print the top ten results with their scores for a few known queries. Check that the correct document is embedded at all that its chunk is not truncated and that the model matches. A plot of score distributions for relevant and irrelevant pairs helps you pick a similarity threshold.

### 13.3 Monitoring

Track recall at k on a fixed test set after every model or index change. In production watch the share of queries whose best score falls below the threshold because a rise usually means users are asking about content you have not indexed.

### 13.4 Logging

Log queries and their top results making it easier to spot patterns in irrelevant or poor-quality matches.

### 13.5 Security

Semantic search must respect the same access rules as any other search. Store tenant or permission metadata with every vector and filter on it during the search so that one user never receives chunks from documents they are not allowed to see.

### 13.6 Cost optimization

Cache frequent query embeddings to avoid repeated embedding calls. Embed documents once and only re-embed changed ones. A small open model running on your own CPU can be cheaper than a paid API for large and stable corpora.

---

## 14. Summary

### 14.1 Key takeaways

- Semantic search finds results based on meaning using embeddings and vector similarity.
- It handles synonyms and different wording naturally unlike exact keyword matching.
- It forms the core retrieval mechanism in nearly every RAG system.

### 14.2 Important points to remember

- Use a consistent domain-appropriate embedding model for both documents and queries.
- Combine with keyword search for cases where exact matching still matters.
- The next lesson covers keyword search finding results by exact word and phrase matches.

### 14.3 Quick revision

Semantic search embeds documents and queries with the same model and ranks documents by vector similarity. It solves the vocabulary mismatch problem but struggles with exact codes numbers and negation. The next lesson covers keyword search and shows how exact word matching complements this meaning based approach.

