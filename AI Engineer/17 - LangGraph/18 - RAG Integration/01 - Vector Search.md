# Vector Search

*AI Engineer › LangGraph › RAG Integration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/vector-search

Module 10's Memory Retrieval topic briefly previewed semantic search as something beyond key-value lookup. This module covers RAG (Retrieval-Augmented Generation) properly. In RAG a graph first retrieves relevant text and then gives it to the model as context for the answer. It starts with vector search which is the mechanism that finds text by meaning.

Vector search works differently from keyword matching. An embedding model turns each piece of text into a list of numbers called a vector. Texts with similar meaning get vectors that point in similar directions. Finding relevant content then means finding the stored vectors closest to the query's vector.

![A query converted to a vector nearest matching vectors found](../images/vector-search/1786089735961-847064079.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A support search box used keyword matching. A customer typed "how do I get my money back" but the help article was titled "Refund Policy". The two share no words so keyword search returned nothing useful. Vector search placed both phrases close together in meaning and returned the refund article first.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Users rarely use the exact words found in the document they need. Keyword matching misses relevant content whenever the wording differs. That means more support tickets and more "no results found" pages.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Vector search finds relevant content by meaning and not by exact wording. It is the retrieval step behind most RAG systems you will build in this module.

---

## 2. Core Concepts

### 2.1 Embeddings turn text into numbers

An embedding model turns text into a fixed length vector. OpenAI's text-embedding-3-small for example returns 1,536 numbers for any input. The model is trained so that texts with similar meaning get similar vectors. The Embeddings topic later in this module covers these models in depth.

### 2.2 Similarity is measured mathematically

Once text is a vector relevance becomes maths. The most common measure is cosine similarity. It is the dot product of two vectors divided by the product of their lengths. It ranges from −1 to 1 and higher means more similar. If vectors are normalised to length 1 cosine similarity equals the plain dot product. OpenAI's embeddings are returned normalised. Some stores use distance instead such as Euclidean (L2) distance where lower means more similar. Always check which one your store reports.

### 2.3 A vector store holds many embeddings

A vector store is a database built to hold vectors with their original text and metadata. Comparing the query with every stored vector is called exact or brute force search. It is fine for a few thousand documents. For millions of vectors stores use approximate nearest neighbour (ANN) indexes such as HNSW or IVF. These check only a small part of the data and return almost the same results far faster. The trade off is a small loss of recall that you can tune.

### 2.4 Meaning over exact wording

The value of vector search comes from this shift. It finds content that means the same thing even when the literal words differ. Note that it always returns the top k results even when none of them is relevant. A question about groceries in a store that sells only electronics will still get a "closest" match. Production systems add a minimum score or a later check.

| Search Type | Matches By | Strong At | Weak At |
|---|---|---|---|
| Keyword search (for example BM25) | Exact word overlap | Product codes and names and rare terms | Synonyms and paraphrases |
| Vector search | Semantic similarity of embeddings | Paraphrases and natural questions | Exact IDs and numbers and very rare terms |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow how vector search works**
> 
> - Split documents into pieces and convert each piece into an embedding vector.
> - Store the vectors with their text and metadata in a vector store.
> - Convert the incoming query into a vector using the exact same embedding model.
> - Find the stored vectors most similar to the query vector. Small stores check every vector. Large stores use an ANN index.
> - Return the top k documents with their scores.

![Keyword search matching exact words versus vector search matching by genuine meaning](../images/vector-search/1786089737887-12461927.png)

---

## 4. Architecture & System Design

### 4.1 The complete RAG pipeline this module builds

Vector search is the base this whole module builds on. Document Loading brings text in. Chunking splits it. Embeddings turn chunks into vectors. The Retriever Node runs the search inside a graph. Context Injection and Citation Generation use the results to answer. Hybrid Search combines vector and keyword search at the end of the module.

---

## 5. Examples

### 5.1 A simple example

Cosine similarity by hand with NumPy. These are tiny 3 number vectors made up for teaching. Think of the dimensions as money and account and app. Real embeddings have hundreds or thousands of dimensions but the maths is identical.

```python
import numpy as np

documents = {
    "Refund Policy": np.array([0.9, 0.1, 0.0]),
    "Install the Android app": np.array([0.0, 0.2, 0.9]),
    "Reset your password": np.array([0.1, 0.9, 0.2]),
}
query = np.array([0.8, 0.2, 0.1])


def cosine_similarity(a: np.ndarray, b: np.ndarray) -> float:
    return float(a @ b / (np.linalg.norm(a) * np.linalg.norm(b)))


scores = {title: cosine_similarity(query, vector) for title, vector in documents.items()}
for title, score in sorted(scores.items(), key=lambda item: item[1], reverse=True):
    print(f"{score:.3f}  {title}")

```

Output:

```text
0.984  Refund Policy
0.363  Reset your password
0.170  Install the Android app
```

The query vector points almost the same way as Refund Policy so it scores 0.984. Vector search is just this comparison done at scale.

### 5.2 A slightly bigger example

The same idea through LangChain's InMemoryVectorStore. A toy embedding class stands in for a real model so the script runs offline. It counts words from three hand-made concept groups. A real embedding model learns these relationships from data instead of a word list.

```python
from langchain_core.embeddings import Embeddings
from langchain_core.vectorstores import InMemoryVectorStore

CONCEPTS = {
    "money": {"refund", "money", "back", "return", "returns", "paid", "charge"},
    "account": {"password", "login", "reset", "account", "credentials"},
    "app": {"app", "android", "ios", "install", "phone", "mobile"},
}


class ToyConceptEmbeddings(Embeddings):
    def _embed(self, text: str) -> list[float]:
        words = {w.strip("?.,!").lower() for w in text.split()}
        return [float(len(words & vocab)) + 0.01 for vocab in CONCEPTS.values()]

    def embed_documents(self, texts: list[str]) -> list[list[float]]:
        return [self._embed(t) for t in texts]

    def embed_query(self, text: str) -> list[float]:
        return self._embed(text)


documents = [
    "Our refund policy allows returns within 30 days of purchase",
    "The mobile app supports both iOS and Android devices",
    "Contact support for password reset assistance",
]
vector_store = InMemoryVectorStore.from_texts(documents, ToyConceptEmbeddings())

for doc, score in vector_store.similarity_search_with_score("How do I get my money back?", k=3):
    print(f"{score:.3f}  {doc.page_content}")

```

Output:

```text
1.000  Our refund policy allows returns within 30 days of purchase
0.010  Contact support for password reset assistance
0.007  The mobile app supports both iOS and Android devices
```

InMemoryVectorStore compares the query with every stored vector using cosine similarity. similarity_search_with_score returns each document with that score so you can see how confident the match is.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> An internal documentation search for a company's engineers moves from keyword search to vector search over its wiki pages. Engineers ask questions in their own words like "why is my deploy stuck" while the page is titled "Release pipeline troubleshooting". Exact ticket numbers and error codes still go through keyword search. That is why many such systems end up using hybrid search.

---

## 6. Code Implementation

A minimal vector store with a real embedding model. The query shares no words with the refund document but should still rank it first.

```python
from langchain_openai import OpenAIEmbeddings
from langchain_core.vectorstores import InMemoryVectorStore

embeddings = OpenAIEmbeddings(model="text-embedding-3-small")

documents = [
    "Our refund policy allows returns within 30 days of purchase",
    "The mobile app supports both iOS and Android devices",
    "Contact support for password reset assistance",
]

vector_store = InMemoryVectorStore.from_texts(documents, embeddings)

results = vector_store.similarity_search_with_score("How do I get my money back?", k=3)
for doc, score in results:
    print(f"{score:.3f}  {doc.page_content}")

```

This needs an OPENAI_API_KEY. The refund document should come first with the highest score. Exact numbers vary by model version so compare scores within one model and never across models.

---

## 7. Libraries & Ecosystem

- langchain_openai.OpenAIEmbeddings or another provider's embedding class to convert text to vectors.
- langchain_core.vectorstores.InMemoryVectorStore for learning and tests. It does exact search in memory and is lost when the process ends.
- FAISS for fast local similarity search with exact and approximate indexes.
- Chroma and Qdrant and Pinecone and Postgres with pgvector for persistent production vector search. LangChain has integration packages for these such as langchain-chroma and langchain-postgres.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Finds relevant content even when the wording differs from the query.
- ANN indexes keep search fast across millions of documents.
- Grounds a model's answers in retrieved text which reduces made up answers.

### 8.2 Limitations

- Retrieval quality is bounded by the embedding model. A weak model gives weak results.
- Can miss exact matches such as an order ID or error code that keyword search finds instantly.
- Always returns the top k results even when nothing relevant exists. You need a score threshold or a check.
- Approximate indexes trade a little recall for speed.

### 8.3 Alternatives to consider

To combine the strengths of keyword and semantic matching see Hybrid Search which is the final topic in this module.

---

## 9. Best Practices

- Use the same embedding model and version for documents and queries. Different models produce incompatible vector spaces.
- Move from InMemoryVectorStore to a persistent vector database once you go beyond experiments.
- Build a small test set of real queries with known correct documents and measure how often the right one is in the top k.
- Use similarity_search_with_score while developing so you can see score gaps and choose a sensible threshold.

---

## 10. Real Company Usage

Vector search is now a standard building block. Postgres has the open source pgvector extension. Elasticsearch and OpenSearch support dense vector fields and k-nearest neighbour search. Dedicated vector databases such as Pinecone and Qdrant and Weaviate and Milvus exist for this job.

Teams building RAG treat the embedding model and the vector store as foundational choices. Changing the embedding model later means re-embedding every document.

Most production search systems do not rely on vector search alone. They combine it with keyword search or a reranker because each method catches results the other misses.

---

## 11. Hands-on Project

Here is vector search over a slightly larger knowledge base. Each query uses different wording from the documents. The last query asks about something the knowledge base does not cover.

```python
from langchain_openai import OpenAIEmbeddings
from langchain_core.vectorstores import InMemoryVectorStore

embeddings = OpenAIEmbeddings(model="text-embedding-3-small")

documents = [
    "Our refund policy allows returns within 30 days of purchase with a valid receipt",
    "The mobile app supports both iOS and Android devices, available on both app stores",
    "Contact support at help@example.com for password reset assistance",
    "Shipping typically takes 3 to 5 business days within the country",
    "We offer a 12-month warranty on all electronics purchased through our store",
]

vector_store = InMemoryVectorStore.from_texts(documents, embeddings)

queries = [
    "How long does delivery take?",
    "I forgot my login credentials",
    "Is there a guarantee on electronics?",
    "Do you sell groceries?",
]

for query in queries:
    doc, score = vector_store.similarity_search_with_score(query, k=1)[0]
    print(f"Query: {query}")
    print(f"Match ({score:.2f}): {doc.page_content}\n")

```

Run this with an OPENAI_API_KEY set. The first three queries should match the shipping and password and warranty documents even though the wording differs. The grocery query still returns some document because vector search always returns its nearest neighbours. Its score should be clearly lower than the others. That gap is what a score threshold uses to say "no relevant document found".

---

## 12. Production Tips & Debugging

- Always use the identical embedding model for indexing documents and searching queries.
- Test retrieval with realistic and varied query wording and with questions your data cannot answer.
- Log scores in production. A drop in the average top score often means new kinds of questions or stale documents.
- When switching embedding models re-embed the whole collection. Never mix vectors from two models in one index.

> **Common mistake**
> 
> Using different embedding models or model versions for documents and queries. The vectors then live in different spaces and the similarity scores become meaningless. A second common mistake is trusting the top result without checking its score.

---

## 13. Summary

Vector search turns text into embeddings and finds the stored vectors most similar to the query. Cosine similarity is the usual measure and ANN indexes keep it fast at scale. It solves keyword search's exact wording problem.

- Embedding quality and consistency bound retrieval quality.
- It always returns top k results so check scores before trusting them.
- Use a persistent vector database beyond small experiments.
- The next topic Retriever Node wires vector search into a LangGraph node.

