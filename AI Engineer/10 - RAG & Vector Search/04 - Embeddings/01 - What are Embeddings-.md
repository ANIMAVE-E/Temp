# What are Embeddings?

*AI Engineer › RAG & Vector Search › Embeddings* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/what-are-embeddings

The previous module covered chunking splitting text into retrievable pieces. This module covers embeddings converting those chunks into searchable vectors. This lesson introduces what embeddings actually are and why they matter for retrieval.

![The word dog mapped to a dense numeric vector that captures its meaning](../images/what-are-embeddings/1785844758458-331160568.png)

*This is exactly what embeddings are: numeric vectors that capture the meaning of text in a form models can compute with.*

---

## 1. Introduction

### 1.1 What is it?

An embedding is a list of numbers called a vector that represents the meaning of a piece of text so it can be compared and searched mathematically. A small model might turn every sentence into 384 numbers while larger hosted models use 1,024 to 3,072 numbers. Each number on its own means nothing to a human. What matters is how the whole list compares with the lists made for other texts.

### 1.2 Why does it exist?

Embeddings exist because computers cannot directly compare the meaning of two pieces of text but they can easily compare two lists of numbers so embeddings translate meaning into a comparable form.

### 1.3 Why should you learn it?

Embeddings power semantic search which is the core retrieval step in most RAG systems you will build in this category. Chunking from the previous module only pays off once the chunks are turned into vectors and the vector databases in the next module exist purely to store and search them.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Placing similar-tasting foods near each other on a flavor map even if their names are completely different helps someone find something they will enjoy based on similarity rather than exact matching names. Embeddings place text this same way positioning similar meanings close together.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants their search to understand that refund timeline and money back schedule mean the same thing even though they share no exact words. Embeddings solve this by representing both phrases as numbers that end up close together in meaning.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without embeddings a RAG system would be stuck matching text only by exact words missing the many different ways people phrase the same underlying question.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Embedding | A vector of numbers representing the meaning of a piece of text |
| Vector space | The mathematical space where embeddings live and get compared |
| Embedding model | A model trained specifically to convert text into embeddings covered later in this module |

### 3.2 Fundamental principles

A chunk of text like refunds take 5 days goes through an embedding model producing a vector like 0.2 -0.5 0.8 and so on.

To compare two vectors we usually use cosine similarity. It measures the angle between two vectors and gives a score from -1 to 1. A score close to 1 means the two texts point in the same direction in meaning. A score near 0 means they are unrelated. Similarity metrics get their own lesson later in this module. For now remember that higher means more similar.

![A chunk of text about refunds going through an embedding model producing a vector of numbers](../images/what-are-embeddings/1785787440250-61395880.png)

*This transformation from text into a vector is exactly what makes meaning-based comparison and search possible.*

### 3.3 Important components

- The original chunk of text produced by the chunking strategies covered in the previous module.
- An embedding model converting that text into a numeric vector.
- The resulting embedding ready for comparison and storage in a vector database covered in the next module.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take a chunk of text produced by the chunking pipeline covered in the previous module.
> - Pass this chunk through an embedding model.
> - Receive a vector of numbers representing the chunk's meaning.
> - Store this vector for later comparison against future queries.

### 4.2 Internal processing

Refund timeline and money back schedule end up close together in vector space since they mean the same thing. Shipping cost ends up far apart since it means something quite different.

![Refund timeline and money back schedule being close together in vector space and shipping cost being far apart](../images/what-are-embeddings/1785787441702-452099874.png)

*This positioning by meaning not exact wording is exactly what makes embeddings so powerful for retrieval.*

### 4.3 Data flow

Text flows into the embedding model and a numeric vector flows out ready to be compared against other vectors or stored for future searches.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Chunked text flows through an embedding model producing vectors that get stored in a vector database covered in the next module ready for fast meaning-based search.

![Chunked text flowing through an embedding model producing vectors stored in a vector database](../images/what-are-embeddings/1785787444946-465375951.png)

*This position in the overall pipeline right between chunking and the vector database is exactly where embeddings fit into a complete RAG system.*

### 5.2 Component interaction

- Embeddings take the chunks produced by every chunking strategy covered in the previous module as their direct input.
- Dense embeddings covered in the next lesson are the most common type used throughout this category.
- Vector databases covered in the next module store and search these embeddings efficiently at scale.

### 5.3 Scalability considerations

Computing embeddings for a large document collection needs meaningful compute during ingestion. It is not strictly one time: every new or edited chunk must be embedded and if you switch to a different embedding model the whole collection must be embedded again. Every user query is also embedded at search time so query embedding speed adds to the latency of each request.

### 5.4 Where it fits in production

Every production RAG system relies on embeddings as the core mechanism connecting a user's question to the most relevant stored content.

---

## 6. Examples

### 6.1 Beginner example

Computing embeddings for a few simple words and observing which ones end up close together.

Real embeddings have hundreds of dimensions so here is a toy version with only three numbers per phrase. The numbers are made up by hand to show the idea. A real model learns them from data.

```python
import numpy as np

toy_embeddings = {
    "refund timeline":     np.array([0.90, 0.10, 0.05]),
    "money back schedule": np.array([0.85, 0.15, 0.10]),
    "shipping cost":       np.array([0.10, 0.90, 0.20]),
}

def cosine(a, b):
    return float(np.dot(a, b) / (np.linalg.norm(a) * np.linalg.norm(b)))

query = toy_embeddings["refund timeline"]
for phrase, vec in toy_embeddings.items():
    print(f"{phrase:<20} similarity = {cosine(query, vec):.3f}")
```

Output:

```text
refund timeline      similarity = 1.000
money back schedule  similarity = 0.996
shipping cost        similarity = 0.226
```

The two refund phrases point in almost the same direction so their similarity is close to 1. Shipping cost points elsewhere so its score is low.

### 6.2 Intermediate example

Comparing embedding-based matching against plain keyword matching on a set of differently phrased questions.

The code below compares plain word overlap with embedding similarity using a small open source model. It downloads the model the first time it runs.

```python
from sentence_transformers import SentenceTransformer

model = SentenceTransformer("all-MiniLM-L6-v2")

docs = [
    "Refunds are credited within 5 business days.",
    "Delivery costs 40 rupees for small orders.",
]
query = "When will I get my money back?"

def keyword_overlap(a, b):
    return len(set(a.lower().split()) & set(b.lower().split()))

doc_vecs = model.encode(docs)
query_vec = model.encode(query)
scores = model.similarity(query_vec, doc_vecs)[0]

for doc, score in zip(docs, scores):
    print(f"keyword overlap={keyword_overlap(query, doc)}  embedding similarity={score:.2f}  {doc}")
```

The query shares zero words with both documents so keyword overlap is 0 for each and keyword search finds nothing. The embedding similarity for the refund sentence comes out clearly higher than for the delivery sentence because the model has learned that money back and refunds mean the same thing.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A support bot for an Indian bank gets the question "my paisa got cut twice". The help article is titled "Duplicate debit reversal". The two share no words but an embedding model places them close together so semantic search returns the right article. This ability to match different phrasing is why semantic search and RAG systems rely on embeddings.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example computing embeddings for a piece of text.

```python
from sentence_transformers import SentenceTransformer

embedder = SentenceTransformer("all-MiniLM-L6-v2")

text = "Refunds take 5 days."
embedding = embedder.encode(text)

print("Embedding shape:", embedding.shape)
print("First 5 values:", embedding[:5])
```

Output:

```text
Embedding shape: (384,)
First 5 values: [...]  # five small decimals that depend on the model version
```

### 7.2 Code explanation

- SentenceTransformer loads a pre-trained embedding model. all-MiniLM-L6-v2 is small and fast which makes it good for learning.
- encode converts the input text into a NumPy array of numbers representing its meaning.
- The shape (384,) means this model produces 384 numbers for every text. Other models produce different lengths which the Embedding Dimensions lesson covers.
- The model gives the same vector every time for the same text so you can compute embeddings once and store them.

### 7.3 Best coding practices

- Use the same embedding model consistently for both stored documents and incoming queries.
- Cache computed embeddings rather than recomputing them unnecessarily for unchanged content.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Sentence Transformers a widely used open source Python library for computing text embeddings locally.
- Hosted embedding APIs such as OpenAI text-embedding-3-small and text-embedding-3-large, Cohere Embed and Google Gemini embeddings.
- Hugging Face Hub hosting thousands of open embedding models along with the MTEB leaderboard that compares them.

### 8.2 Frameworks

RAG frameworks such as LangChain and LlamaIndex wrap embedding models behind a common interface so you can swap one model for another without rewriting your pipeline.

### 8.3 Tools

Visualisation tools such as the TensorFlow Embedding Projector or a quick UMAP or t-SNE plot project high dimensional vectors down to two or three dimensions so you can see clusters of similar texts.

### 8.4 When to use each

Use a hosted embedding API for convenience and quality or a local open-source model for more control and lower ongoing cost.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Enables searching by meaning rather than exact word matching.
- Provides a consistent mathematical way to compare any two pieces of text.

### 9.2 Drawbacks

- Requires compute to generate embeddings for every piece of content.
- Embedding quality depends heavily on the specific model used covered in more depth later in this module.

### 9.3 Trade-offs

Keyword matching needs exact word overlap missing many valid matches. Embedding matching understands meaning not just exact words catching far more relevant results.

![Keyword matching needing exact word overlap and embedding matching understanding meaning rather than just exact words](../images/what-are-embeddings/1785787443516-413834463.png)

*This exact contrast is why embeddings became the foundation of modern semantic search and RAG.*

### 9.4 Common mistakes

- Using different embedding models for stored documents and incoming queries breaking meaningful comparison.
- Assuming embeddings alone guarantee perfect matching without ever needing further refinement.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice uses a single consistent embedding model across an entire RAG pipeline from ingestion through query time.

### 10.2 Optimization techniques

Cache embeddings for unchanged content avoiding redundant computation during repeated ingestion runs.

### 10.3 Performance recommendations

Choose an embedding model appropriate for the domain and language of the content being processed.

---

## 11. Real Company Usage

### 11.1 Google

Google offers text embedding models through the Gemini API and Vertex AI so developers can embed text for search and RAG on Google Cloud.

### 11.2 OpenAI

OpenAI offers the text-embedding-3-small and text-embedding-3-large models through its API and they are among the most widely used hosted embedding models.

### 11.3 Meta

Meta AI Research created FAISS an open source library for fast similarity search over embeddings that many vector databases and RAG projects build on.

### 11.4 Spotify

Spotify open sourced Annoy a library for approximate nearest neighbour search over vectors which it built for music recommendations based on embeddings.

### 11.5 Amazon

Amazon offers Titan Text Embeddings models on Amazon Bedrock and uses them in Bedrock Knowledge Bases for managed RAG.

### 11.6 Microsoft

Microsoft offers OpenAI embedding models through Azure OpenAI and supports storing and searching embeddings with vector search in Azure AI Search.

### 11.7 Production architecture

A typical production system embeds every chunk during ingestion and embeds every incoming query the same way comparing both in the same shared vector space.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Compute embeddings for a small set of phrases and verify that similar meanings end up close together.

### 12.2 Step-by-step implementation

1. Choose a few phrases some similar in meaning and some clearly different.
2. Compute embeddings for each phrase using an embedding model.
3. Measure the similarity between every pair of embeddings.
4. Confirm that similar phrases score higher similarity than unrelated ones.

### 12.3 Production-ready approach

A production-ready approach chooses one embedding model deliberately and applies it consistently across the entire ingestion and query pipeline.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is embedding queries with a different model than the one used for stored documents producing meaningless comparisons.

### 13.2 Debugging techniques

If retrieval seems to return unrelated results verify the exact same embedding model is being used consistently everywhere.

### 13.3 Monitoring

Monitor embedding generation time and failures especially for large-scale ingestion jobs.

### 13.4 Logging

Log which embedding model and version generated each stored vector ensuring consistent comparisons over time.

### 13.5 Security

Be aware that sending text to a hosted embedding API means that text leaves your own infrastructure that may matter for sensitive content.

### 13.6 Cost optimization

Cache and reuse embeddings for unchanged content avoiding the recurring cost of recomputing them unnecessarily.

---

## 14. Summary

### 14.1 Key takeaways

- An embedding is a vector of numbers representing a piece of text's meaning.
- Similar meanings end up close together in vector space regardless of exact wording.
- Embeddings power semantic search which is the main retrieval method in most RAG systems.

### 14.2 Important points to remember

- The same embedding model must be used consistently for both documents and queries.
- Embeddings enable meaning-based search that keyword matching alone cannot achieve.
- The next lesson covers dense embeddings the most common type used in RAG.

### 14.3 Quick revision

An embedding is a vector of numbers representing the meaning of a piece of text letting a RAG system compare and search by meaning rather than exact wording alone. The next lesson covers dense embeddings the specific most commonly used type of embedding throughout this category.

