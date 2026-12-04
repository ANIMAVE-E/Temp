# Build Your Own RAG System

*AI Engineer › Basic AI Agent Projects* · Free

Source: https://algorithmxlr8.io/ai/engineering/home/ai-project/build-your-own-rag-system

A large language model only knows what it saw during training. Ask it about your company's refund policy or a document uploaded yesterday and it will either say it does not know or worse make something up that sounds correct.

Retrieval augmented generation RAG fixes this. Instead of relying only on what the model memorized RAG looks up the relevant facts first then hands them to the model as context. The model answers from that context instead of guessing.

This project builds a real working RAG system from scratch. Every piece runs offline with no API key and no model download so you can see exactly what each part does before swapping in production tools like OpenAI embeddings FAISS or a real reranker.

The build follows the same shape used by production teams: ingest documents chunk them embed them store them retrieve the right ones for a question rerank them and generate a grounded answer.

![Documents are chunked and embedded into a vector store. A user question is also embedded matched against the vector store and the retrieved chunks are passed to a language model that generates a grounded answer](images/build-your-own-rag-system/1786001916991-516033852.png)

*What this project builds: documents in grounded answers out.*

---

## 1. Real-World Story and the Problem It Solves

> 💡 **Real-world example**
> 
> A startup builds a support chatbot on top of a general-purpose LLM. In the demo it looks great. In production it quietly falls apart. A customer asks about the refund window and the bot confidently says 30 days. The real policy updated last month is 14 days.
> 
> The model was never wrong about how language works. It was wrong about a fact it never saw and it had no way to say "I do not know this." That single hallucinated answer costs the company a refund dispute and a support ticket that should never have existed.
> 
> The fix is not a bigger model. It is giving the model the actual current policy document at answer time so it reads the real number instead of recalling a guess from training data.

This is exactly what RAG is for. It turns a model that guesses from memory into a system that looks things up. The same pattern behind that support bot also powers internal search tools developer copilots reading a codebase and research assistants reading a pile of PDFs.

Every one of those systems is built from the same handful of moving parts. This project builds each one tests it and wires them together into a single pipeline you can actually run.

---

## 2. Core Concepts

Six ideas make up a RAG system. Everything else in this project is a variation on one of these.

- Embedding: a function that turns text into a list of numbers so that texts with similar meaning end up as similar-looking vectors.
- Chunking: splitting a long document into smaller pieces since embeddings and language models both work better on focused bite-sized text.
- Vector store: a database built to hold embeddings and quickly find the ones closest to a query vector.
- Retrieval: the search step. Take a question embed it and find the chunks whose embeddings are closest to it.
- Re-ranking: a second more careful pass over the retrieved chunks to push the truly best ones to the top before they reach the model.
- Generation: the language model reads the retrieved chunks as context and writes an answer grounded in them instead of guessing from memory.

Chunking embeddings vector databases retrieval and re-ranking each have their own full module in the RAG and Vector Search course. This project is where those separate lessons turn into one working system.

---

## 3. How It Works

### 3.1 Ingestion step by step

> 💡 **Step-by-step workflow**
> 
> - A new document arrives a PDF a web page a support ticket or a wiki article.
> - Clean and parse it into plain text.
> - Split the text into chunks small enough for an embedding model and a language model to handle well.
> - Embed every chunk into a vector.
> - Save each chunk its vector and metadata like the source and date into the vector store.

![A new document is cleaned split into chunks embedded tagged with metadata and saved into the vector store](images/build-your-own-rag-system/1786001919047-505912113.png)

*Ingestion happens once per document before anyone asks a question.*

### 3.2 Query time step by step

> 💡 **Step-by-step workflow**
> 
> - A user asks a question.
> - Embed the question with the same embedding model used during ingestion.
> - Search the vector store for the closest chunks.
> - Re-rank those candidates to put the most relevant ones first.
> - Build a context window from the top chunks and send it to the language model along with the question.
> - The model generates an answer grounded in that context.

![A user question is embedded matched against the vector store the top candidates are reranked built into a context window and sent to the language model to generate an answer](images/build-your-own-rag-system/1786001920846-100889100.png)

*Query time happens every single time someone asks a question.*

---

## 4. Architecture and System Design

### 4.1 Architecture diagram

A real RAG system is really two pipelines sharing one vector database. The ingestion pipeline runs whenever new documents show up. The query pipeline runs whenever a user asks something.

![Documents flow through an ingestion pipeline into a vector database. A user question flows through a RAG API into a retrieval module that reads the same vector database then through a reranking module and an LLM generation step back to the user](images/build-your-own-rag-system/1786001922631-940982510.png)

*The full system: two pipelines one shared vector database.*

Keeping ingestion and retrieval as separate modules matters. You can improve chunking or swap the embedding model without touching how questions get answered and the other way around.

### 4.2 Picking a vector database

The right vector database depends on scale and how much operational work you want to own.

| Database | Best for | Tradeoff |
|---|---|---|
| FAISS | Prototypes local development small to medium datasets | A library not a server. No built-in persistence filtering or multi-user access on its own |
| ChromaDB | Getting a real vector database running quickly small production apps | Less proven at very large scale than the others |
| Qdrant | Self-hosted production systems that need fast filtering by metadata | You run and operate the server yourself |
| Milvus / Zilliz | Large-scale production systems with millions or billions of vectors | More operational complexity usually needs a dedicated infrastructure team |

![A decision tree: small local prototypes point to FAISS production scale with a managed service points to Milvus or Zilliz and self-hosted setups point to Qdrant or ChromaDB](images/build-your-own-rag-system/1786001924537-99536650.png)

*Picking a vector database is really picking how much infrastructure you want to run.*

---

## 5. Examples

Take a small support knowledge base with five entries: password reset refunds API rate limits two-factor authentication and pricing plans.

A user asks: "How do I reset my password?" The embedding for that question lands closest to the password reset entry that mentions Settings Security and a reset link that expires in 30 minutes.

The retrieval step returns that chunk as the top result. The language model reads it and answers using the real expiry time and the real navigation path instead of guessing a generic answer like "check your account settings."

> 💡 **Real-world production example**
> 
> Documentation sites for developer tools run this exact pattern at scale. A question like "how do I authenticate API requests" gets embedded matched against thousands of documentation chunks and answered using the specific auth method that product actually uses with a link back to the real page.

---

## 6. Code Implementation

Every example below uses a small hashing-based embedding function instead of a real model like OpenAI or BGE. It needs no API key and no download so the full pipeline runs offline and produces real output you can check by hand.

Section 6.5 shows the same ideas with FAISS a real vector search library once the plain Python version makes sense.

```python
import hashlib
import re

VECTOR_SIZE = 64  # small vector size so this stays fast and easy to print


def embed(text):
    """Turn text into a small numeric vector with the hashing trick.
    Real systems use a trained model like OpenAI's or BGE. This hashed
    bag-of-words version needs no downloads, so it runs fully offline.
    """
    vector = [0.0] * VECTOR_SIZE
    words = re.findall(r"[a-z0-9]+", text.lower())  # split text into lowercase words
    for word in words:
        bucket = int(hashlib.md5(word.encode()).hexdigest(), 16) % VECTOR_SIZE  # pick a slot for this word
        vector[bucket] += 1.0  # count that word in its slot
    return vector


def cosine_similarity(a, b):
    """How similar two vectors are, from -1 (opposite) to 1 (identical direction)."""
    dot = sum(x * y for x, y in zip(a, b))
    norm_a = sum(x * x for x in a) ** 0.5
    norm_b = sum(y * y for y in b) ** 0.5
    if norm_a == 0 or norm_b == 0:
        return 0.0
    return dot / (norm_a * norm_b)


documents = [
    "To reset your password, go to Settings, then Security, and click Reset Password. A reset link is emailed to you and expires in 30 minutes.",
    "Refunds are available within 14 days of purchase. Go to Billing, select the order, and click Request Refund. Refunds take 5 to 7 business days.",
    "The API rate limit is 100 requests per minute per API key. Going over this returns a 429 status code with a Retry-After header.",
    "Two-factor authentication can be turned on from Settings, then Security, then Two-Factor Authentication. We support authenticator apps and SMS.",
    "The free plan includes 1,000 API calls per month. The Pro plan raises this to 100,000 calls per month for $49 a month.",
]

doc_embeddings = [embed(doc) for doc in documents]  # embed every document once, up front


def retrieve(question, top_k=2):
    """Find the top_k documents whose embeddings are closest to the question."""
    q_embedding = embed(question)
    scores = [(cosine_similarity(q_embedding, d), i) for i, d in enumerate(doc_embeddings)]
    scores.sort(reverse=True)  # highest similarity first
    return [(documents[i], score) for score, i in scores[:top_k]]


def generate_answer(question, chunks):
    """A stand-in for a real LLM call. Real systems send the question and
    chunks to a model like GPT-4 or Claude and let it write the answer."""
    context = " ".join(chunk for chunk, _ in chunks)
    return f"Based on the docs: {context[:200]}..."


if __name__ == "__main__":
    question = "How do I reset my password?"
    top_chunks = retrieve(question, top_k=2)
    for chunk, score in top_chunks:
        print(f"score={score:.3f} | {chunk[:60]}...")
    print()
    print(generate_answer(question, top_chunks))

# Output:
# score=0.366 | To reset your password, go to Settings, then Security, an...
# score=0.191 | The API rate limit is 100 requests per minute per API key...
#
# Based on the docs: To reset your password, go to Settings, then Security, and click Reset Password. A reset link is emailed to you and expires in 30 minutes. The API rate limit is 100 requests per minute per API key. Go...

```

### 6.2 Chunking a document properly

A chunk that cuts a sentence in half loses meaning on both sides of the cut. The version below breaks on sentence boundaries and keeps a small overlap between chunks so context is not lost right at the seam.

```python
def chunk_text(text, chunk_size=200, overlap=40):
    """Split text into overlapping chunks, breaking on sentence boundaries
    where possible instead of cutting a sentence in half."""
    sentences = [s.strip() for s in text.replace("\n", " ").split(". ") if s.strip()]
    chunks = []
    current = ""

    for sentence in sentences:
        piece = sentence if sentence.endswith(".") else sentence + "."
        candidate = (current + " " + piece).strip() if current else piece

        if len(candidate) > chunk_size and current:
            chunks.append(current.strip())  # this chunk is full, save it
            overlap_text = current[-overlap:] if len(current) > overlap else current
            current = (overlap_text + " " + piece).strip()  # start the next chunk with a bit of overlap
        else:
            current = candidate

    if current:
        chunks.append(current.strip())  # save whatever is left over

    return chunks


if __name__ == "__main__":
    doc = (
        "RAG stands for retrieval augmented generation. "
        "It combines a search step with a language model. "
        "First the system retrieves relevant chunks of text from a knowledge base. "
        "Then it passes those chunks to the language model as context. "
        "The model uses that context to write a grounded answer. "
        "This avoids the model making up facts from memory alone. "
        "It also lets you update the knowledge base without retraining anything."
    )
    chunks = chunk_text(doc, chunk_size=120, overlap=20)
    for i, c in enumerate(chunks, 1):
        print(f"Chunk {i} ({len(c)} chars): {c}")

# Output:
# Chunk 1 (95 chars): RAG stands for retrieval augmented generation. It combines a search step with a language model.
# Chunk 2 (94 chars): th a language model. First the system retrieves relevant chunks of text from a knowledge base.
# Chunk 3 (82 chars): om a knowledge base. Then it passes those chunks to the language model as context.
# Chunk 4 (76 chars): ge model as context. The model uses that context to write a grounded answer.
# Chunk 5 (77 chars): e a grounded answer. This avoids the model making up facts from memory alone.
# Chunk 6 (92 chars): s from memory alone. It also lets you update the knowledge base without retraining anything.

```

### 6.3 Keyword search with BM25

Embeddings are good at meaning but can miss an exact term like a product code or an error name. BM25 is a keyword-ranking algorithm that scores documents by how well their exact words match the query weighted by how rare and how important each word is.

```python
import math
import re
from collections import Counter


def tokenize(text):
    return re.findall(r"[a-z0-9]+", text.lower())


class BM25:
    """A small, dependency-free BM25 keyword search index."""

    def __init__(self, documents, k1=1.5, b=0.75):
        self.k1 = k1  # controls how much repeated terms matter
        self.b = b    # controls how much document length matters
        self.doc_tokens = [tokenize(doc) for doc in documents]
        self.doc_lengths = [len(toks) for toks in self.doc_tokens]
        self.avg_doc_length = sum(self.doc_lengths) / len(self.doc_lengths)
        self.doc_freqs = [Counter(toks) for toks in self.doc_tokens]
        self.n_docs = len(documents)
        self.idf = self._compute_idf()

    def _compute_idf(self):
        """Rare words across the collection score higher than common ones."""
        df = Counter()
        for toks in self.doc_tokens:
            for term in set(toks):
                df[term] += 1
        idf = {}
        for term, freq in df.items():
            idf[term] = math.log((self.n_docs - freq + 0.5) / (freq + 0.5) + 1)
        return idf

    def score(self, query, doc_index):
        score = 0.0
        doc_len = self.doc_lengths[doc_index]
        freqs = self.doc_freqs[doc_index]
        for term in tokenize(query):
            if term not in self.idf:
                continue
            f = freqs.get(term, 0)  # how many times this term appears in the document
            numerator = f * (self.k1 + 1)
            denominator = f + self.k1 * (1 - self.b + self.b * doc_len / self.avg_doc_length)
            score += self.idf[term] * (numerator / denominator)
        return score

    def search(self, query, top_k=3):
        scores = [(self.score(query, i), i) for i in range(self.n_docs)]
        scores.sort(reverse=True)
        return scores[:top_k]


if __name__ == "__main__":
    documents = [
        "To reset your password, go to Settings, then Security, and click Reset Password.",
        "Refunds are available within 14 days of purchase from the Billing page.",
        "The API rate limit is 100 requests per minute per API key.",
        "Two-factor authentication uses an authenticator app or SMS.",
    ]
    index = BM25(documents)
    results = index.search("API rate limit requests", top_k=2)
    for score, i in results:
        print(f"score={score:.3f} | {documents[i]}")

# Output:
# score=5.239 | The API rate limit is 100 requests per minute per API key.
# score=0.000 | Two-factor authentication uses an authenticator app or SMS.

```

### 6.4 Hybrid search: combining dense and keyword

Dense search finds meaning. Sparse search like BM25 finds exact words. Hybrid search runs both normalizes their scores onto the same 0 to 1 scale and blends them so a good match on either signal can win.

![A question is scored by both dense embedding similarity and sparse BM25 keyword matching then the two scores are combined and re-scored into one final ranking](images/build-your-own-rag-system/1786001926992-480630585.png)

*Two different signals blended into one ranking.*

```python
import hashlib
import math
import re
from collections import Counter

VECTOR_SIZE = 64


def tokenize(text):
    return re.findall(r"[a-z0-9]+", text.lower())


def embed(text):
    vector = [0.0] * VECTOR_SIZE
    for word in tokenize(text):
        bucket = int(hashlib.md5(word.encode()).hexdigest(), 16) % VECTOR_SIZE
        vector[bucket] += 1.0
    return vector


def cosine_similarity(a, b):
    dot = sum(x * y for x, y in zip(a, b))
    norm_a = sum(x * x for x in a) ** 0.5
    norm_b = sum(y * y for y in b) ** 0.5
    return dot / (norm_a * norm_b) if norm_a and norm_b else 0.0


class BM25:
    def __init__(self, documents, k1=1.5, b=0.75):
        self.k1, self.b = k1, b
        self.doc_tokens = [tokenize(doc) for doc in documents]
        self.doc_lengths = [len(t) for t in self.doc_tokens]
        self.avg_doc_length = sum(self.doc_lengths) / len(self.doc_lengths)
        self.doc_freqs = [Counter(t) for t in self.doc_tokens]
        self.n_docs = len(documents)
        df = Counter()
        for toks in self.doc_tokens:
            for term in set(toks):
                df[term] += 1
        self.idf = {t: math.log((self.n_docs - f + 0.5) / (f + 0.5) + 1) for t, f in df.items()}

    def score(self, query, i):
        s, doc_len, freqs = 0.0, self.doc_lengths[i], self.doc_freqs[i]
        for term in tokenize(query):
            if term not in self.idf:
                continue
            f = freqs.get(term, 0)
            denom = f + self.k1 * (1 - self.b + self.b * doc_len / self.avg_doc_length)
            s += self.idf[term] * (f * (self.k1 + 1) / denom)
        return s


def normalize(scores):
    """Scale a list of scores onto 0 to 1, so dense and sparse scores compare fairly."""
    lo, hi = min(scores), max(scores)
    if hi == lo:
        return [0.0 for _ in scores]
    return [(s - lo) / (hi - lo) for s in scores]


def hybrid_search(query, documents, dense_weight=0.5, top_k=2):
    doc_embeddings = [embed(d) for d in documents]
    q_embedding = embed(query)
    dense_scores = [cosine_similarity(q_embedding, d) for d in doc_embeddings]

    bm25 = BM25(documents)
    sparse_scores = [bm25.score(query, i) for i in range(len(documents))]

    dense_norm = normalize(dense_scores)
    sparse_norm = normalize(sparse_scores)

    combined = [
        dense_weight * d + (1 - dense_weight) * s
        for d, s in zip(dense_norm, sparse_norm)
    ]
    ranked = sorted(zip(combined, range(len(documents))), reverse=True)
    return [(documents[i], score) for score, i in ranked[:top_k]]


if __name__ == "__main__":
    documents = [
        "To reset your password, go to Settings, then Security, and click Reset Password.",
        "Refunds are available within 14 days of purchase from the Billing page.",
        "The API rate limit is 100 requests per minute per API key.",
        "Two-factor authentication uses an authenticator app or SMS.",
    ]
    results = hybrid_search("password reset link", documents, dense_weight=0.5, top_k=2)
    for doc, score in results:
        print(f"score={score:.3f} | {doc}")

# Output:
# score=1.000 | To reset your password, go to Settings, then Security, and click Reset Password.
# score=0.090 | The API rate limit is 100 requests per minute per API key.

```

### 6.5 Using a real vector database with FAISS

FAISS is a real production-grade similarity search library from Meta. The version below plugs the same hashing-based embeddings into a real FAISS index instead of the hand-written cosine similarity loop from section 6.1.

```python
import hashlib
import re
import numpy as np
import faiss  # pip install faiss-cpu

VECTOR_SIZE = 64


def embed(text):
    vector = np.zeros(VECTOR_SIZE, dtype="float32")  # FAISS expects float32 arrays
    for word in re.findall(r"[a-z0-9]+", text.lower()):
        bucket = int(hashlib.md5(word.encode()).hexdigest(), 16) % VECTOR_SIZE
        vector[bucket] += 1.0
    return vector


documents = [
    "To reset your password, go to Settings, then Security, and click Reset Password.",
    "Refunds are available within 14 days of purchase from the Billing page.",
    "The API rate limit is 100 requests per minute per API key.",
    "Two-factor authentication uses an authenticator app or SMS.",
]

doc_vectors = np.array([embed(d) for d in documents])

index = faiss.IndexFlatL2(VECTOR_SIZE)  # exact search using L2 distance
index.add(doc_vectors)  # load every document vector into the index

query = "how do I turn on two factor authentication"
query_vector = np.array([embed(query)])

distances, indices = index.search(query_vector, k=2)  # find the 2 nearest neighbors

for rank, (dist, idx) in enumerate(zip(distances[0], indices[0]), start=1):
    print(f"{rank}. distance={dist:.2f} | {documents[idx]}")

# Output:
# 1. distance=11.00 | Two-factor authentication uses an authenticator app or SMS.
# 2. distance=18.00 | The API rate limit is 100 requests per minute per API key.

```

Swapping in ChromaDB Qdrant or Milvus later means changing this one module. Nothing about chunking embedding generation or the rest of the pipeline needs to change.

---

## 7. Re-Ranking

Retrieval is fast but approximate. It is built to scan thousands of chunks quickly not to think carefully about any single one. Re-ranking takes the top candidates from retrieval maybe 20 of them and scores each one more carefully before picking the final few.

A real reranker is usually a cross-encoder a small model that reads the query and a chunk together and outputs one relevance score. The version below uses word overlap instead so it runs with no model download but a real cross-encoder is meaningfully more accurate in production.

![Twenty candidate chunks from retrieval are passed through a cross-encoder reranker each one re-scored individually and only the top three to five are sent on to the language model](images/build-your-own-rag-system/1786001929251-934356636.png)

*Reranking trades speed for accuracy on a much smaller set of candidates.*

```python
import re


def word_overlap_score(query, chunk):
    """A simplified stand-in for a real cross-encoder reranker.
    Real rerankers like a BGE or Cohere cross-encoder read the query and
    the chunk together and output one relevance score. This version just
    counts shared words, so it needs no model download and runs offline,
    but it is far less accurate than a real cross-encoder in production.
    """
    query_words = set(re.findall(r"[a-z0-9]+", query.lower()))
    chunk_words = set(re.findall(r"[a-z0-9]+", chunk.lower()))
    if not query_words:
        return 0.0
    return len(query_words & chunk_words) / len(query_words)


def rerank(query, candidates, top_k=2):
    """candidates is a list of (chunk_text, retrieval_score) tuples."""
    rescored = [(word_overlap_score(query, chunk), chunk) for chunk, _ in candidates]
    rescored.sort(reverse=True)  # highest relevance first
    return [(chunk, score) for score, chunk in rescored[:top_k]]


if __name__ == "__main__":
    query = "how long does a refund take"
    candidates = [
        ("Refunds are available within 14 days of purchase and take 5 to 7 business days.", 0.42),
        ("The API rate limit is 100 requests per minute per API key.", 0.39),
        ("Refund requests are made from the Billing page under order history.", 0.35),
    ]
    for chunk, score in rerank(query, candidates, top_k=2):
        print(f"rerank_score={score:.2f} | {chunk}")

# Output:
# rerank_score=0.17 | Refunds are available within 14 days of purchase and take 5 to 7 business days.
# rerank_score=0.17 | Refund requests are made from the Billing page under order history.

```

Notice both retrieval scores in the input were close together 0.42 and 0.39 with an unrelated chunk about API rate limits nearly tied for second. Reranking correctly drops it out of the top two since it shares no real words with the question.

---

## 8. Evaluation: Is Your RAG System Actually Good

A RAG system that looks fine on a handful of manual tests can still fail quietly in production. Evaluation means running a set of test questions with known correct answers through the pipeline and measuring the results with real numbers.

![A set of test questions with known answers is run through the RAG pipeline producing retrieved chunks scored by recall precision and MRR and a generated answer scored by faithfulness and relevance](images/build-your-own-rag-system/1786001931254-271100499.png)

*Two kinds of evaluation: did retrieval find the right chunks and did the model use them correctly.*

| Metric | What it measures | Good for |
|---|---|---|
| Recall@K | Of all the truly relevant chunks what fraction did the top K retrieved chunks include | Checking if retrieval is missing important information |
| Precision@K | Of the top K retrieved chunks what fraction were actually relevant | Checking if retrieval is returning noise along with the good chunks |
| MRR (Mean Reciprocal Rank) | How high up the first relevant chunk lands averaged across many questions | Checking if the best chunk is showing up near the top not buried at rank 15 |
| Faithfulness | Whether the generated answer is actually supported by the retrieved context | Catching hallucination even when retrieval worked correctly |

```python
def recall_at_k(retrieved_ids, relevant_ids, k):
    top_k = set(retrieved_ids[:k])
    if not relevant_ids:
        return 0.0
    return len(top_k & set(relevant_ids)) / len(relevant_ids)


def precision_at_k(retrieved_ids, relevant_ids, k):
    top_k = retrieved_ids[:k]
    if not top_k:
        return 0.0
    hits = sum(1 for doc_id in top_k if doc_id in relevant_ids)
    return hits / len(top_k)


def mean_reciprocal_rank(list_of_retrieved, list_of_relevant):
    """Average, across many questions, of 1 divided by the rank of the first relevant result."""
    reciprocal_ranks = []
    for retrieved_ids, relevant_ids in zip(list_of_retrieved, list_of_relevant):
        rank = next((i + 1 for i, doc_id in enumerate(retrieved_ids) if doc_id in relevant_ids), None)
        reciprocal_ranks.append(1 / rank if rank else 0.0)
    return sum(reciprocal_ranks) / len(reciprocal_ranks)


if __name__ == "__main__":
    retrieved = ["doc3", "doc1", "doc5", "doc2"]
    relevant = {"doc1", "doc2"}

    print(f"Recall@2: {recall_at_k(retrieved, relevant, k=2):.2f}")
    print(f"Recall@4: {recall_at_k(retrieved, relevant, k=4):.2f}")
    print(f"Precision@2: {precision_at_k(retrieved, relevant, k=2):.2f}")

    queries_retrieved = [["doc3", "doc1"], ["doc7", "doc2"]]
    queries_relevant = [{"doc1"}, {"doc2"}]
    print(f"MRR: {mean_reciprocal_rank(queries_retrieved, queries_relevant):.2f}")

# Output:
# Recall@2: 0.50
# Recall@4: 1.00
# Precision@2: 0.50
# MRR: 0.50

```

The RAGAS framework and the BEIR benchmark are the standard tools for this in production. They automate exactly this kind of measurement across hundreds of test questions instead of four.

---

## 9. Advanced Patterns

### 9.1 Agentic RAG

A plain RAG pipeline retrieves once and answers even if the first retrieval was weak. Agentic RAG adds a decision step. If the retrieved chunks do not look confident enough the system rewrites the question and searches again instead of answering from a bad context.

This costs extra time and extra model calls. It is worth it for questions that are ambiguous multi-part or need information pulled from more than one place before a good answer is possible.

### 9.2 Graph RAG

Plain RAG treats every chunk as its own island. Graph RAG builds a knowledge graph of entities and relationships from the documents first so a question like "who reports to the person who approved this budget" can be answered by walking the graph not just matching text similarity.

It costs more to build and maintain than plain RAG. It earns that cost back on questions that plain retrieval genuinely cannot answer ones that need multiple connected facts instead of one matching chunk.

---

## 10. Libraries and Ecosystem

| Library | What it gives you | When to reach for it |
|---|---|---|
| sentence-transformers | Real pretrained embedding models like all-MiniLM and BGE | Replacing the hashing-trick embedding with a real one |
| faiss-cpu | Fast exact and approximate vector similarity search | Local development and small to medium production workloads |
| chromadb | A vector database with a simple Python API and built-in persistence | Getting a real vector database running in minutes |
| rank-bm25 | A ready-made BM25 implementation | Skipping the hand-rolled BM25 index once you trust the concept |
| langchain / llamaindex | Higher-level building blocks for chunking retrieval and RAG pipelines | Assembling a full pipeline faster once the fundamentals are solid |
| ragas | Automated RAG evaluation: faithfulness relevance recall precision | Measuring quality before and after any change to the pipeline |

---

## 11. RAG vs Fine-Tuning: When to Use What

These solve different problems and teams often reach for the wrong one first.

| Situation | Better fit |
|---|---|
| Facts change often like prices policies or inventory | RAG. Update the documents not the model |
| The model needs to learn a new writing style or tone | Fine-tuning. This is a behavior change not a facts change |
| You need the model to cite exactly where an answer came from | RAG. Fine-tuning bakes facts in with no traceable source |
| You need a narrow specialized skill like structured medical coding | Fine-tuning often combined with RAG for the facts layer |
| You have a small budget and need something working this week | RAG. It needs no training run just documents and a pipeline |

---

## 12. Advantages and Limitations

| Aspect | Strength | Limitation |
|---|---|---|
| Freshness | Update the knowledge base any time answers reflect it immediately | Retrieval quality caps answer quality. Bad retrieval means a bad answer even with a great model |
| Traceability | Answers can cite exactly which document they came from | Citations are only as good as the metadata attached during ingestion |
| Cost | No expensive training run needed to add new knowledge | Extra latency and cost from the retrieval and reranking steps on every request |
| Trust | Grounds answers in real documents instead of memorized guesses | The model can still misread or misuse correctly retrieved context |

---

## 13. Best Practices

- Chunk by meaning not just character count. A chunk that ends mid-sentence loses context on both sides of the cut.
- Always attach metadata (source date tenant) to every chunk at ingestion time. Retrofitting it later means re-processing everything.
- Never skip reranking on a system that matters. It is one extra step and it consistently improves what actually reaches the model.
- Evaluate with real metrics not by reading a few answers and deciding they look fine.
- Version your embedding model. Mixing chunks embedded with two different models in one vector store silently breaks similarity search.
- Set a confidence threshold and let the system say "I do not know" instead of forcing an answer from weak retrieval.

---

## 14. Common Mistakes and How to Avoid Them

| Mistake | Why it hurts | Fix |
|---|---|---|
| Chunking too small like 50 to 100 tokens | Chunks lose enough surrounding context to answer anything but the simplest questions | Start around 200 to 500 tokens with overlap then tune from real evaluation results |
| Trusting retrieval blindly | A bad chunk in the context window can produce a confident wrong answer | Add reranking and a confidence threshold before generation |
| No metadata filtering in a multi-tenant system | One tenant's question can retrieve another tenant's private documents | Filter by tenant ID at the vector store level not after the fact in application code |
| Never re-embedding after updating the embedding model | Old and new vectors are not comparable so similarity search quietly degrades | Re-embed the whole collection whenever the embedding model changes |
| Skipping evaluation entirely | Regressions in retrieval quality go unnoticed until users complain | Keep a small real set of test questions and check metrics before every change ships |

---

## 15. Real Company Usage

![Product documentation support tickets and wiki pages feed into a RAG system that powers a support chatbot internal search and a developer copilot](images/build-your-own-rag-system/1786001932883-920414955.png)

*The same pipeline reused across very different products.*

Documentation sites use RAG to answer developer questions with citations back to the exact page. Internal tools use it to search years of tickets and wikis that no single employee has fully read.

Coding assistants use a version of this same pattern retrieving relevant functions and files from a codebase before suggesting a change instead of guessing at code they have never seen.

---

## 16. Production Tips and Debugging

Multi-tenant systems where different customers should never see each other's data need metadata filtering enforced at the vector store level not just in application logic that could have a bug.

```python
import hashlib
import re

VECTOR_SIZE = 64


def embed(text):
    vector = [0.0] * VECTOR_SIZE
    for word in re.findall(r"[a-z0-9]+", text.lower()):
        bucket = int(hashlib.md5(word.encode()).hexdigest(), 16) % VECTOR_SIZE
        vector[bucket] += 1.0
    return vector


def cosine_similarity(a, b):
    dot = sum(x * y for x, y in zip(a, b))
    norm_a = sum(x * x for x in a) ** 0.5
    norm_b = sum(y * y for y in b) ** 0.5
    return dot / (norm_a * norm_b) if norm_a and norm_b else 0.0


class SimpleVectorStore:
    """A tiny in-memory vector store, enough to show how metadata
    filtering works before reaching for a real vector database."""

    def __init__(self):
        self.records = []  # each record: text, vector, and metadata together

    def add(self, text, metadata):
        self.records.append({"text": text, "vector": embed(text), "metadata": metadata})

    def search(self, query, top_k=3, filters=None):
        query_vector = embed(query)
        candidates = self.records
        if filters:
            # Filtering happens before scoring, so another tenant's data is
            # never even compared against the query, let alone returned.
            candidates = [
                r for r in candidates
                if all(r["metadata"].get(key) == value for key, value in filters.items())
            ]
        scored = [(cosine_similarity(query_vector, r["vector"]), r) for r in candidates]
        scored.sort(key=lambda pair: pair[0], reverse=True)
        return [(r["text"], score) for score, r in scored[:top_k]]


if __name__ == "__main__":
    store = SimpleVectorStore()
    store.add("Refunds for Acme Corp orders take 5 business days.", {"tenant": "acme"})
    store.add("Refunds for Globex orders take 10 business days.", {"tenant": "globex"})
    store.add("Acme Corp API rate limit is 100 requests per minute.", {"tenant": "acme"})

    results = store.search("how long does a refund take", top_k=3, filters={"tenant": "acme"})
    for text, score in results:
        print(f"score={score:.3f} | {text}")

# Output:
# score=0.258 | Acme Corp API rate limit is 100 requests per minute.
# score=0.246 | Refunds for Acme Corp orders take 5 business days.

```

Notice Globex's refund document never appears even though it is the closest topical match to the question. The tenant filter removed it before scoring even started. Note the two remaining scores are close together since this hashed toy embedding is only approximate. A real embedding model separates topics like refunds and rate limits more clearly.

Two other production issues show up constantly. Incremental updates: re-embedding an entire multi-million document collection every time one document changes does not scale so update only the changed chunks. Latency: retrieval reranking and generation add up so cache embeddings for repeated queries and consider a smaller faster reranker on the hot path.

---

## 17. Hands-on Project: Build and Extend It

Build the minimal pipeline from section 6.1 first. Confirm it retrieves the right chunk for a few test questions. Then extend it in whichever direction is most useful to you.

- Swap the hashing-trick embedding for a real one using sentence-transformers and compare retrieval quality on the same test questions.
- Replace the plain Python cosine similarity loop with the FAISS version from section 6.5 then try it with your own set of documents.
- Add the hybrid search from section 6.4 and compare its results against dense-only search on a query that has an exact keyword like an error code.
- Wire in the evaluation metrics from section 8. Write ten test questions with known correct source documents and measure recall and MRR.
- Add the metadata filtering from section 16 to simulate a two-tenant system and confirm one tenant never sees the other tenant's documents.
- Replace the generate_answer stand-in with a real LLM API call and compare the grounded answer against what the same model says with no retrieved context at all.

---

## 18. Frequently Asked Questions

Q: Why not just use a bigger context window and paste the whole document in?

A: For a handful of short documents that can work. It falls apart at scale. A million-token knowledge base cannot fit in any context window and even when it fits models answer more reliably from a few focused relevant chunks than from a huge mostly irrelevant wall of text.

Q: Do I need a real embedding model to learn this?

A: No. Every example on this page runs with the hashing-trick embedding with no API key and no download. Swap in a real model shown in section 17 once the pipeline itself makes sense.

Q: Is RAG the same thing as a vector database?

A: No. A vector database is one component the storage and search layer. RAG is the full pattern: chunk embed store retrieve rerank and generate.

Q: How do I choose a chunk size?

A: Start around 200 to 500 tokens with some overlap. Then actually measure it with the evaluation metrics from section 8 instead of guessing. The right size depends on your documents and your questions.

Q: Why does reranking matter if retrieval already sorted the results?

A: Retrieval is built for speed across thousands of chunks using a rougher similarity signal. Reranking is slower but reads the query and each chunk together that regularly reorders the top results in a way plain retrieval misses.

Q: What is the fastest way to get this running myself?

A: Start with section 6.1 the minimal pipeline. It has no dependencies at all. Run it read the output then move on to FAISS in section 6.5 once that makes sense.

---

## 19. Summary

RAG turns a language model that guesses from memory into a system that looks things up. Six parts make this work: embeddings chunking a vector store retrieval re-ranking and generation.

This project built every one of those parts from scratch with real runnable code and real output at every step. Chunking dense retrieval keyword retrieval hybrid search a real FAISS index reranking and evaluation metrics all ran offline with no API key.

Production systems replace the toy embedding with a real model and the in-memory store with FAISS Qdrant Chroma or Milvus. The shape of the pipeline barely changes. That is exactly why understanding this shape one small piece at a time is worth more than memorizing any single tool.

