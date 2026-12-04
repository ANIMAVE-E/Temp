# Sparse Retrieval

*AI Engineer › RAG & Vector Search › Retrieval* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/sparse-retrieval

The previous lesson covered dense retrieval using dense embedding vectors as the core representation. This lesson covers sparse retrieval that instead uses sparse mostly-zero vectors to represent text.

![A query matched using sparse representations capturing exact term overlap](../images/sparse-retrieval/1785844973814-852636508.png)

*This is exactly what sparse retrieval does: it uses sparse representations to capture exact term overlap.*

---

## 1. Introduction

### 1.1 What is it?

Sparse retrieval represents text as a vector with one dimension per vocabulary term. A document only uses the few terms it contains so almost all of the tens of thousands of positions are zero. Matching happens on the terms that query and document share.

There are two families. Classic sparse retrieval such as TF-IDF and the BM25 scoring you met in the keyword search lesson uses counting formulas for the weights. Learned sparse retrieval such as SPLADE uses a trained transformer to decide each term's weight and to add related terms that never appeared in the text.

### 1.2 Why does it exist?

Dense vectors capture meaning but cannot be read and often miss exact rare terms. Classic sparse vectors are readable and exact but cannot match synonyms. Learned sparse retrieval exists to keep the readable term based format and the fast inverted index while learning better weights and expanding text with related words.

### 1.3 Why should you learn it?

Sparse retrieval explains why keyword search and dense retrieval behave so differently and it is the sparse half of most hybrid systems. Vector databases such as Qdrant Milvus Pinecone Elasticsearch and OpenSearch now store learned sparse vectors natively so you will meet them in production RAG work.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Highlighting only the most important words in a long document rather than marking every single word makes the key ideas stand out. Sparse retrieval works similarly keeping only the most meaningful dimensions active.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants the interpretability of keyword search but with smarter learned term importance rather than simple frequency counting. Sparse retrieval solves this by learning which terms matter most for a given piece of text.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without sparse retrieval teams must choose between the interpretability and exact matching of classic keyword search and the learned meaning of dense retrieval. Learned sparse models give some benefits of both and run on the same inverted index technology that has powered search for decades.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Sparse retrieval | Finding results using vectors where most dimensions are zero and each dimension is a vocabulary term |
| Sparse vector | A vector stored as a short list of term id and weight pairs instead of every position |
| TF-IDF and BM25 | Classic sparse weighting schemes based on term counts and rarity |
| Learned sparse representation | A sparse vector whose term weights come from a trained model |
| Term expansion | Adding related terms with a weight even though they do not appear in the original text |
| SPLADE | A learned sparse model that uses a BERT masked language model head to weight and expand terms over its roughly 30000 word piece vocabulary |

### 3.2 Fundamental principles

Text like running shoes goes through sparse encoding producing a sparse vector with only a few non-zero dimensions each tied to a meaningful term.

![Text running shoes going through sparse encoding producing a sparse vector with few non-zero dimensions](../images/sparse-retrieval/1785791099436-663353918.png)

*This sparsity is exactly what distinguishes sparse retrieval from the dense vectors covered in the previous lesson.*

### 3.3 Important components

- A sparse encoding model learning which terms in a piece of text matter most.
- A sparse vector representation where each dimension typically maps to a specific term.
- A similarity function comparing sparse vectors efficiently using their non-zero overlap.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Train or use a pretrained sparse encoding model on text data.
> - Encode documents into sparse vectors with only a few meaningful terms active per document.
> - Encode a query into a sparse vector the same way.
> - Compare the query and document sparse vectors typically using their overlapping terms and weights.

### 4.2 Internal processing

In TF-IDF a word like running gets a weight from how often it appears in the document and how rare it is across the collection. In SPLADE the transformer reads the whole text and outputs a score for every vocabulary term. The scores pass through log(1 + ReLU(x)) and are max pooled over tokens. Training adds a sparsity penalty so most scores end up exactly zero and only a few dozen to a few hundred terms stay active per document.

![The word running receiving a high learned weight as a distinctive term and the word the receiving a low learned weight as a common term](../images/sparse-retrieval/1785791102636-505975942.png)

*This learned weighting is exactly what separates modern sparse retrieval from older simpler frequency-based keyword scoring.*

### 4.3 Data flow

At indexing time each document becomes a list of term and weight pairs that are written into posting lists exactly like keyword search. At query time the query is encoded the same way and the engine adds up query weight times document weight for shared terms. With learned expansion a query for sneakers can match a document containing shoes because the model gave shoes a weight in one or both vectors.

Structurally a dense vector has every dimension holding meaning while a sparse vector has most dimensions as zero.

![Vector type comparison with dense vectors having every dimension hold meaning and sparse vectors having most dimensions be zero](../images/sparse-retrieval/1785791101053-989846579.png)

*This direct comparison highlights exactly how sparse retrieval differs structurally from the dense retrieval covered in the previous lesson.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A dense vector is hard to interpret because meaning is spread across every dimension. A sparse vector has each dimension map to a specific term. You can print the top weighted terms of a query and see exactly why a document matched which makes debugging and explaining results to users much easier.

![A dense vector being hard to interpret directly and a sparse vector having each dimension map to a specific term](../images/sparse-retrieval/1785791104185-941386765.png)

*This interpretability advantage is one of the main reasons teams choose sparse retrieval alongside or instead of purely dense approaches.*

### 5.2 Component interaction

- Sparse retrieval offers an alternative to dense retrieval covered in the previous lesson closer in spirit to keyword search.
- It can be combined with dense retrieval in a hybrid search setup covered earlier in this module.
- Metadata retrieval covered in the next lesson adds structured filtering on top of either dense or sparse retrieval.

### 5.3 Scalability considerations

Sparse retrieval reuses inverted index infrastructure. Cost depends on how many terms are active. Classic BM25 queries touch only the query words. Learned sparse queries with heavy expansion touch more posting lists so production models are trained with sparsity penalties or use query side models with little or no expansion to stay fast.

### 5.4 Where it fits in production

Sparse retrieval fits well in systems wanting interpretable learned term matching often as a complement to dense retrieval.

---

## 6. Examples

### 6.1 Beginner example

Encode a few documents with TF-IDF and inspect the sparse vector of the first one.

```python
from sklearn.feature_extraction.text import TfidfVectorizer

documents = [
    "Comfortable running shoes for daily training",
    "High performance racing bicycle",
    "Durable hiking boots for rough terrain",
    "Running tips for your first marathon",
]
vectorizer = TfidfVectorizer()
matrix = vectorizer.fit_transform(documents)
vocab = vectorizer.get_feature_names_out()

print("Vocabulary size:", len(vocab))
row = matrix[0]
print("Non-zero entries in doc 0:", row.nnz)
weights = sorted(zip(row.indices, row.data), key=lambda x: -x[1])
for idx, w in weights:
    print(f"{vocab[idx]:<12} {w:.3f}")

```

Output:

```text
Vocabulary size: 19
Non-zero entries in doc 0: 6
comfortable  0.446
shoes        0.446
daily        0.446
training     0.446
running      0.352
for          0.285
```

Only 6 of 19 positions are non-zero. Running gets a lower weight than shoes because it appears in two documents. For gets the lowest weight because it appears in three. With a real vocabulary of 30000 terms the vector would be more than 99 percent zeros.

### 6.2 Intermediate example

Learned sparse models also expand text with related terms. The toy example below hard codes an expansion table to show why that matters. A real model like SPLADE learns these weights from data.

```python
query_terms = {"running": 1.0, "shoes": 1.0}

expansion = {
    "running": {"jogging": 0.6, "run": 0.5},
    "shoes": {"sneakers": 0.7, "footwear": 0.5},
}

expanded = dict(query_terms)
for term, weight in query_terms.items():
    for related, w in expansion.get(term, {}).items():
        expanded[related] = max(expanded.get(related, 0.0), weight * w)

documents = {
    "doc_a": {"sneakers": 1.2, "jogging": 0.9, "light": 0.4},
    "doc_b": {"hiking": 1.1, "boots": 1.0},
}

def dot(q, d):
    return sum(w * d.get(t, 0.0) for t, w in q.items())

for name, vec in documents.items():
    print(name, "original:", dot(query_terms, vec), "expanded:", round(dot(expanded, vec), 2))

```

Output:

```text
doc_a original: 0.0 expanded: 1.38
doc_b original: 0.0 expanded: 0.0
```

Without expansion the query running shoes shares no term with a document about sneakers and jogging. After expansion they overlap and the match is still explainable term by term.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Elastic offers ELSER a learned sparse model that runs inside Elasticsearch and stores term weights in a sparse vector field. Teams use it to get semantic style matching on top of their existing Elasticsearch cluster without running a separate vector database. OpenSearch offers similar neural sparse encoders.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete classic sparse retrieval example with TF-IDF. It runs without any model download and returns scores so you can see what matched.

```python
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity

documents = [
    "Comfortable running shoes for daily training",
    "High performance racing bicycle",
    "Durable hiking boots for rough terrain",
]

vectorizer = TfidfVectorizer(stop_words="english")
doc_vectors = vectorizer.fit_transform(documents)

def sparse_retrieval(query, top_k=2):
    query_vector = vectorizer.transform([query])
    scores = cosine_similarity(query_vector, doc_vectors)[0]
    top_indices = scores.argsort()[::-1][:top_k]
    return [(documents[i], round(float(scores[i]), 3)) for i in top_indices if scores[i] > 0]

print(type(doc_vectors).__name__, doc_vectors.shape)
print(sparse_retrieval("running shoes"))
print(sparse_retrieval("sneakers for jogging"))

```

Output:

```text
csr_matrix (3, 14)
[('Comfortable running shoes for daily training', 0.632)]
[]
```

### 7.2 Code explanation

- TfidfVectorizer returns a scipy sparse matrix that stores only the non-zero entries. Each column is a vocabulary term.
- stop_words='english' drops words like for so a query cannot match only on filler words.
- cosine_similarity works directly on the sparse matrices and only the shared non-zero terms add to the score.
- The second query returns nothing because sneakers and jogging never appear in the documents. This is the gap that learned sparse expansion and dense retrieval fill.

### 7.3 Best coding practices

- Store sparse vectors as index and value pairs and never as full dense arrays.
- Use the same tokenizer or encoder for documents and queries.
- Consider learned sparse models such as SPLADE or ELSER when classic TF-IDF or BM25 misses paraphrases.
- Watch the number of active terms per vector because it drives both index size and query latency.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Scikit-learn TfidfVectorizer for classic sparse vectors in experiments.
- Sentence Transformers SparseEncoder for loading and fine-tuning SPLADE style models.
- SPLADE models from Naver such as splade-cocondenser-ensembledistil and splade-v3.
- Elastic ELSER and OpenSearch neural sparse models that run inside the search engine.
- BGE-M3 which can output dense sparse and multi-vector representations from one model.

### 8.2 Frameworks

Qdrant Milvus Pinecone and Weaviate support sparse vectors next to dense vectors in the same collection. Elasticsearch has a sparse_vector field type and OpenSearch has a neural sparse query. This makes hybrid dense plus sparse retrieval a single query in many engines.

### 8.3 Tools

BEIR and MS MARCO are the standard benchmarks for comparing BM25 learned sparse and dense retrievers. Learned sparse models have done well on BEIR out of domain which is one reason for their popularity.

### 8.4 When to use each

Use classic BM25 when you want zero training and exact matching. Use learned sparse retrieval when you want better recall than BM25 but need interpretability or want to stay on an inverted index. Combine sparse with dense retrieval in a hybrid setup when you want the best overall recall.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Offers interpretable results since each dimension maps to a specific term.
- Can leverage existing mature inverted index infrastructure for efficient search.

### 9.2 Drawbacks

- Can still miss some nuanced semantic relationships that dense retrieval captures.
- Learned sparse models need GPU inference at indexing time and are tied to their own vocabulary which is mostly English for the common models.
- Heavy term expansion increases index size and query latency.
- Classic TF-IDF and BM25 cannot match synonyms at all.

### 9.3 Trade-offs

Sparse retrieval offers interpretability and efficient indexing but can miss some nuanced meaning. Dense retrieval covered in the previous lesson captures that nuance but is harder to interpret.

### 9.4 Common mistakes

- Using simple TF-IDF when a learned sparse model would provide meaningfully better term weighting.
- Assuming sparse retrieval alone covers all the semantic matching that dense retrieval provides.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice often combines sparse and dense retrieval gaining benefits from both interpretability and nuanced meaning.

### 10.2 Optimization techniques

Use learned sparse models such as SPLADE over simple TF-IDF for meaningfully better term weighting.

### 10.3 Performance recommendations

Take advantage of sparse vector structure for efficient storage and fast search using specialized indexing where available.

---

## 11. Real Company Usage

### 11.1 Google

Google has used inverted index based term matching in Search for decades and its research teams have published on learned term weighting. Exact production details are not public so treat Google as an example of large scale sparse indexing rather than of a specific model.

### 11.2 OpenAI

OpenAI documents that file search in its API combines keyword search with semantic search. The keyword side is a classic sparse retriever.

### 11.3 Naver

Naver Labs Europe researchers created SPLADE and released several open SPLADE models which are now the reference point for learned sparse retrieval.

### 11.4 Elastic

Elastic ships ELSER the Elastic Learned Sparse EncodeR as a built-in model that produces sparse term weights inside Elasticsearch.

### 11.5 Amazon

Amazon OpenSearch Service supports neural sparse search with sparse encoding models published by the OpenSearch project which was started by AWS.

### 11.6 Microsoft

Microsoft runs BM25 as the default full text ranking in Azure AI Search and combines it with vector search in hybrid queries. The MS MARCO dataset released by Microsoft is the main training set for most learned sparse models.

### 11.7 Production architecture

A typical production system runs a sparse retriever such as BM25 or SPLADE and a dense retriever in parallel fuses the lists and re-ranks the top candidates.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a sparse retrieval system using TF-IDF and compare its results against a dense retrieval system on the same queries.

### 12.2 Step-by-step implementation

1. Collect a small set of documents covering a specific topic.
2. Build a TF-IDF based sparse retrieval system over these documents.
3. Run the same set of test queries through both sparse and dense retrieval.
4. Compare which approach performs better for exact-term versus paraphrased queries.

### 12.3 Production-ready approach

A production-ready approach uses a learned sparse model together with dense retrieval in a hybrid pipeline. Sentence Transformers loads SPLADE models through its SparseEncoder class. The model is downloaded on first run so run this where you have the bandwidth.

```python
from sentence_transformers import SparseEncoder

model = SparseEncoder("naver/splade-cocondenser-ensembledistil")

documents = [
    "Comfortable running shoes for daily training",
    "Durable hiking boots for rough terrain",
]
doc_embeddings = model.encode_document(documents)
query_embedding = model.encode_query(["sneakers for jogging"])

print(model.similarity(query_embedding, doc_embeddings))
for term, weight in model.decode(query_embedding[0], top_k=8):
    print(f"{term:<12} {weight:.2f}")

```

The decode call prints the top weighted terms of the query vector. You will usually see expansion terms that were not in the query which is the learned behaviour this lesson describes.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is storing sparse vectors as full dense arrays which wastes memory and breaks sparse indexes. Another is mixing a SPLADE document index with BM25 query weights or using a different vocabulary on each side.

### 13.2 Debugging techniques

If sparse retrieval results look off inspect which terms received high weights and confirm they are actually meaningful for the query.

### 13.3 Monitoring

Monitor retrieval relevance using evaluation metrics covered later in the evaluation module comparing sparse against dense results over time.

### 13.4 Logging

Log the top-weighted terms for each query making it easier to understand and debug why certain results were retrieved.

### 13.5 Security

Ensure sparse retrieval results respect the same access control and filtering rules as any other search method.

### 13.6 Cost optimization

Sparse vectors can be stored and searched efficiently using existing inverted index infrastructure often at lower cost than dense vector search.

---

## 14. Summary

### 14.1 Key takeaways

- Sparse retrieval represents text using sparse vectors where most dimensions are zero.
- Learned sparse models improve on simple term frequency counting with smarter trained term weighting.
- It offers interpretability often used alongside dense retrieval for balanced coverage.

### 14.2 Important points to remember

- Consider learned sparse models over simple TF-IDF for better accuracy.
- Combine sparse and dense retrieval for the most complete coverage.
- The next lesson covers metadata retrieval filtering and searching using structured metadata fields.

### 14.3 Quick revision

Sparse retrieval represents text with mostly zero vectors where each dimension is a vocabulary term. Classic methods like TF-IDF and BM25 count terms while learned models like SPLADE learn weights and expand terms and still run on inverted indexes. The next lesson covers metadata retrieval which filters and searches using structured fields alongside vector similarity.

