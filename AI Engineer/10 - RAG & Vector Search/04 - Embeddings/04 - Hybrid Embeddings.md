# Hybrid Embeddings

*AI Engineer › RAG & Vector Search › Embeddings* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/hybrid-embeddings

The previous lesson covered sparse embeddings matching based on specific terms. This lesson covers hybrid embeddings combining both dense and sparse approaches together to get the strengths of each.

![Dense and sparse embeddings combined together supporting both semantic and keyword matching](../images/hybrid-embeddings/1785844763703-732436794.png)

*This is exactly what hybrid embeddings do: they combine dense and sparse approaches for the best of both.*

---

## 1. Introduction

### 1.1 What is it?

Hybrid embeddings combine dense and sparse representations blending semantic similarity matching with reliable exact term matching in a single retrieval approach. In practice this happens in two ways. Most systems keep two separate indexes (a dense vector index and a BM25 or sparse index) and fuse their results. This is usually called hybrid search. Some models such as BGE-M3 produce a dense vector and a sparse vector from the same model in one pass.

### 1.2 Why does it exist?

Hybrid embeddings exist because dense and sparse embeddings each have real strengths and real weaknesses and combining them covers far more query types well than either alone.

### 1.3 Why should you learn it?

Hybrid embeddings represent the practical real-world approach many production systems actually use making this an essential technique to understand for building reliable retrieval.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A skilled researcher uses both a broad understanding of a topic and a precise index of specific facts drawing on whichever is more useful for a given question. Hybrid embeddings give a RAG system this same combined ability.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team finds that dense embeddings alone miss exact product codes while sparse embeddings alone miss differently worded but related questions. Hybrid embeddings solve this by combining both approaches into one system that handles both cases well.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without hybrid embeddings teams would be forced to choose between the semantic strength of dense embeddings and the exact-match reliability of sparse embeddings rather than getting both.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Hybrid search | Combining dense and sparse retrieval into one blended result |
| Score fusion | The method used to merge dense and sparse results together |
| Normalisation | Rescaling scores to a common range such as 0 to 1 before adding them |
| Reciprocal rank fusion (RRF) | A fusion method that adds 1 / (k + rank) from each list and ignores raw score sizes |
| Weighting (alpha) | How much influence dense versus sparse scores get in the final ranking |

### 3.2 Fundamental principles

A dense score measuring semantic similarity and a sparse score measuring exact term match both combine into one final blended ranking.

There is a catch. Dense cosine scores usually sit between about 0 and 1 while BM25 scores have no fixed upper limit and can be 10 or 20. If you simply add them the BM25 score swamps the dense score. So systems use one of two fusion methods.

The first is normalised weighted fusion. Rescale each list to 0 to 1 (for example with min-max scaling) and then compute alpha x dense + (1 - alpha) x sparse. The second is reciprocal rank fusion (RRF). It ignores raw scores and gives each document 1 / (k + rank) from every list it appears in. k is usually 60. RRF needs no tuning and is the default in several search engines which is why it is so popular.

![A dense score for semantic similarity and a sparse score for exact term match combining into one final blended ranking](../images/hybrid-embeddings/1785787712352-319758873.png)

*This combination of scores is exactly what allows hybrid embeddings to capture the strengths of both underlying approaches.*

### 3.3 Important components

- A dense embedding component covered in an earlier lesson capturing semantic similarity.
- A sparse embedding component covered in the previous lesson capturing exact term matches.
- A fusion mechanism combining both scores into one final usable ranking.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Compute both a dense embedding and a sparse embedding for every document and query.
> - Run separate similarity searches using each embedding type.
> - Combine the resulting scores using a chosen fusion method.
> - Return the final blended ranking to the rest of the retrieval pipeline.

### 4.2 Internal processing

A natural language question tends to favor dense matching while an exact code or term tends to favor sparse matching. Hybrid embeddings handle both cases well by combining the two.

![A natural language question favoring dense matching an exact code or term favoring sparse matching and hybrid handling both well](../images/hybrid-embeddings/1785787713954-335165765.png)

*This coverage of both query types is exactly the practical benefit that makes hybrid embeddings so widely used in production.*

### 4.3 Data flow

A query flows through both dense and sparse search paths simultaneously and their results flow into a fusion step producing one final combined ranking.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A user query flows through both a dense embedding search and a sparse embedding search in parallel. Their rankings then get merged producing the final retrieved results.

![A user query flowing through dense embedding search and sparse embedding search in parallel merging their rankings into final retrieved results](../images/hybrid-embeddings/1785787716948-63309408.png)

*This parallel search and merge structure is exactly the complete architecture that makes hybrid retrieval work in practice.*

### 5.2 Component interaction

- Hybrid embeddings directly combine the dense embeddings and sparse embeddings covered in the previous two lessons.
- Hybrid search covered in more depth in the Retrieval module later in this category builds directly on this combined embedding approach.
- Similarity metrics covered later in this module apply to computing the individual dense and sparse scores before fusion.

### 5.3 Scalability considerations

Hybrid search runs two searches but the cost is less than double. A BM25 or sparse search over an inverted index is cheap and both searches can run in parallel so the extra latency is often small. The bigger cost is operational: you must keep two indexes in sync whenever documents are added, updated or deleted.

### 5.4 Where it fits in production

Many production RAG systems default to hybrid search specifically because it reliably handles a wider range of real user query styles than either approach alone.

---

## 6. Examples

### 6.1 Beginner example

Running the same query through separate dense and sparse searches and manually combining their results.

The simplest fusion is a weighted average of two scores that are already on the same 0 to 1 scale.

```python
def hybrid_score(dense_score, sparse_score, weight=0.5):
    return weight * dense_score + (1 - weight) * sparse_score

dense_score = 0.72
sparse_score = 0.95

combined = hybrid_score(dense_score, sparse_score, weight=0.6)
print("Combined hybrid score:", combined)
```

Output:

```text
Combined hybrid score: 0.812
```

0.6 x 0.72 + 0.4 x 0.95 = 0.432 + 0.38 = 0.812. This only works because both scores are already between 0 and 1. Section 7 shows what to do when they are not.

### 6.2 Intermediate example

Building a hybrid search pipeline with a tunable weighting between dense and sparse scores.

LangChain's EnsembleRetriever combines any retrievers with weighted reciprocal rank fusion. Here a BM25 retriever and a dense retriever search the same texts. The dense side uses a small local model which downloads the first time. Note that BM25Retriever lives in langchain_community which LangChain is phasing out so check for a standalone package in your version.

```python
from langchain_classic.retrievers import EnsembleRetriever
from langchain_community.retrievers import BM25Retriever
from langchain_core.embeddings import Embeddings
from langchain_core.vectorstores import InMemoryVectorStore
from sentence_transformers import SentenceTransformer


class LocalEmbeddings(Embeddings):
    def __init__(self, name="all-MiniLM-L6-v2"):
        self.model = SentenceTransformer(name)

    def embed_documents(self, texts):
        return self.model.encode(texts, normalize_embeddings=True).tolist()

    def embed_query(self, text):
        return self.model.encode(text, normalize_embeddings=True).tolist()


texts = [
    "Refunds for prepaid orders reach your UPI or card in 5 business days.",
    "ERR_502 means the payment gateway timed out. Retry after 10 minutes.",
    "Returns are accepted within 7 days of delivery.",
]

sparse = BM25Retriever.from_texts(texts, k=2)
dense = InMemoryVectorStore.from_texts(texts, LocalEmbeddings()).as_retriever(search_kwargs={"k": 2})
hybrid = EnsembleRetriever(retrievers=[dense, sparse], weights=[0.5, 0.5])

for doc in hybrid.invoke("my refund failed with ERR_502"):
    print(doc.page_content)
```

For this query the BM25 side pulls the ERR_502 document to the top because of the exact code while the dense side brings in the refund document because of the meaning. The ensemble returns both.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Anthropic's contextual retrieval write up reported that combining embeddings with BM25 reduced retrieval failures compared with embeddings alone. Vector databases such as Weaviate, Qdrant, Pinecone, Milvus and Elasticsearch now offer hybrid search as a built in query type.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example that shows why normalisation matters and compares a naive sum, min-max weighted fusion and reciprocal rank fusion. Imagine the query is "refund stuck with ERR_502".

```python
def min_max(scores):
    low, high = min(scores.values()), max(scores.values())
    if high == low:
        return {doc: 1.0 for doc in scores}
    return {doc: (s - low) / (high - low) for doc, s in scores.items()}

def weighted_fusion(dense, sparse, alpha=0.5):
    dense, sparse = min_max(dense), min_max(sparse)
    docs = set(dense) | set(sparse)
    return {d: alpha * dense.get(d, 0.0) + (1 - alpha) * sparse.get(d, 0.0) for d in docs}

def rrf(rankings, k=60):
    fused = {}
    for ranking in rankings:
        for rank, doc in enumerate(ranking, start=1):
            fused[doc] = fused.get(doc, 0.0) + 1 / (k + rank)
    return fused

dense_scores = {"refund_policy": 0.82, "return_window": 0.79, "err_502_guide": 0.41}
bm25_scores = {"err_502_guide": 11.7, "refund_policy": 2.3, "return_window": 1.1}

print("raw weighted sum (wrong):")
for d in sorted(dense_scores, key=lambda d: -(0.5 * dense_scores[d] + 0.5 * bm25_scores[d])):
    print(f"  {d:<14} {0.5 * dense_scores[d] + 0.5 * bm25_scores[d]:.3f}")

print("min-max then weighted, alpha=0.5:")
for d, s in sorted(weighted_fusion(dense_scores, bm25_scores).items(), key=lambda x: (-x[1], x[0])):
    print(f"  {d:<14} {s:.3f}")

dense_ranking = sorted(dense_scores, key=dense_scores.get, reverse=True)
sparse_ranking = sorted(bm25_scores, key=bm25_scores.get, reverse=True)
print("reciprocal rank fusion, k=60:")
for d, s in sorted(rrf([dense_ranking, sparse_ranking]).items(), key=lambda x: (-x[1], x[0])):
    print(f"  {d:<14} {s:.4f}")
```

Output:

```text
raw weighted sum (wrong):
  err_502_guide  6.055
  refund_policy  1.560
  return_window  0.945
min-max then weighted, alpha=0.5:
  refund_policy  0.557
  err_502_guide  0.500
  return_window  0.463
reciprocal rank fusion, k=60:
  refund_policy  0.0325
  err_502_guide  0.0323
  return_window  0.0320
```

### 7.2 Code explanation

- The raw weighted sum is dominated by the BM25 score of 11.7 so the dense signal barely matters. This is the most common hybrid bug.
- min_max rescales each list to 0 to 1 so alpha really controls the balance. With alpha 0.5 the refund policy wins because it is top on dense and still has some keyword match.
- rrf uses only positions in each ranked list. A document that ranks well in both lists rises to the top without any score scaling.
- Raising alpha favours meaning and lowering it favours exact terms. Tune it on real queries.

### 7.3 Best coding practices

- Tune the weighting parameter against real evaluation queries rather than an arbitrary default.
- Normalize dense and sparse scores to comparable ranges before combining them.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Weaviate, Qdrant, Pinecone, Milvus and Elasticsearch offering built in hybrid search.
- LangChain EnsembleRetriever (in langchain_classic) and LlamaIndex QueryFusionRetriever for combining retrievers in code.
- BGE-M3 and FastEmbed for producing dense and sparse vectors locally.

### 8.2 Frameworks

Modern RAG frameworks increasingly treat hybrid search as a standard readily available retrieval option.

### 8.3 Tools

Retrieval evaluation tools help measure exactly how much hybrid search improves results over dense or sparse alone.

### 8.4 When to use each

Use hybrid embeddings whenever an application faces a mix of natural language questions and exact-term queries that describes most real-world use cases.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Covers a much wider range of query types than dense or sparse embeddings alone.
- Combines the interpretability of sparse matching with the flexibility of dense semantic matching.

### 9.2 Drawbacks

- Requires computing and maintaining two separate embedding types instead of one.
- Tuning the fusion weighting requires careful testing to get right.

### 9.3 Trade-offs

A weight parameter balances how much influence dense versus sparse scores have in the final ranking tuned specifically for the needs of a given application.

![A weight parameter balancing dense versus sparse influence tuned for the specific application](../images/hybrid-embeddings/1785787715464-545311399.png)

*This tunable balance is exactly what lets hybrid embeddings adapt to the particular mix of query types a given application actually receives.*

### 9.4 Common mistakes

- Using a default untested weighting rather than tuning it against real evaluation queries.
- Underestimating the added compute cost of running both dense and sparse search.

---

## 10. Best Practices

### 10.1 Industry standards

A common production default is to run BM25 and dense search in parallel and fuse with RRF. Teams then switch to tuned weighted fusion only if evaluation shows a clear gain.

### 10.2 Optimization techniques

Tune the dense-sparse weighting specifically against the actual mix of query types the application receives in practice.

### 10.3 Performance recommendations

Benchmark hybrid search against dense-only and sparse-only baselines to confirm the combined approach genuinely improves results.

---

## 11. Real Company Usage

### 11.1 Weaviate

Weaviate's hybrid query combines BM25 and vector search with an alpha parameter where 0 is pure keyword and 1 is pure vector search.

### 11.2 OpenAI file search

OpenAI's file search tool runs both keyword and semantic search over a vector store and reranks the results before passing them to the model.

### 11.3 Elastic

Elasticsearch offers an RRF retriever that fuses a BM25 query and a kNN vector query into one ranking.

### 11.4 Anthropic

Anthropic published its contextual retrieval method which combines contextual embeddings with contextual BM25 and reported fewer failed retrievals than with embeddings alone.

### 11.5 Amazon OpenSearch

Amazon OpenSearch Service supports hybrid queries with a normalisation processor that rescales keyword and vector scores before combining them.

### 11.6 Microsoft Azure AI Search

Azure AI Search runs full text and vector queries together in one request and merges them with Reciprocal Rank Fusion.

### 11.7 Production architecture

A typical production system runs hybrid search by default tuning the dense-sparse balance for its specific mix of query types.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a hybrid search pipeline and compare its results against dense-only and sparse-only retrieval.

### 12.2 Step-by-step implementation

1. Build a small document set with both natural language content and specific exact terms.
2. Run a set of test queries through dense-only sparse-only and hybrid search.
3. Compare which approach performs best for each query type.
4. Tune the hybrid weighting to find the best overall balance.

### 12.3 Production-ready approach

A production-ready approach uses a vector database with built-in hybrid search support tuning the fusion weighting against real evaluation data.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is using an untuned default fusion weighting that does not actually fit the application's real query distribution.

### 13.2 Debugging techniques

If hybrid results seem worse than dense alone log both scores for a few queries. Raw BM25 scores of 10 or more being added to cosine scores below 1 is the usual cause. Normalise the scores or switch to RRF.

### 13.3 Monitoring

Monitor retrieval quality separately for natural language and exact-term queries confirming both are well served by the hybrid approach.

### 13.4 Logging

Log the individual dense and sparse scores alongside the final combined score aiding debugging of the fusion process.

### 13.5 Security

Apply the same access control checks to both the dense and sparse retrieval paths ensuring neither leaks restricted content.

### 13.6 Cost optimization

Balance the added compute cost of running two search paths against the retrieval quality improvement hybrid search actually provides.

---

## 14. Summary

### 14.1 Key takeaways

- Hybrid embeddings combine dense and sparse retrieval into one blended approach.
- They cover a much wider range of query types than either approach alone.
- Tuning the dense-sparse weighting is essential for good results.

### 14.2 Important points to remember

- Hybrid search requires more compute than a single embedding approach.
- Many modern vector databases offer built-in hybrid search support.
- The next lesson covers embedding models and how to choose one for your RAG system.

### 14.3 Quick revision

Hybrid embeddings combine dense and sparse retrieval into one blended approach covering both natural language questions and exact term queries more reliably than either method alone. Scores must be normalised before a weighted sum or fused by rank with RRF. The next lesson covers embedding models and how to choose the right one.

