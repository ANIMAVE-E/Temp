# Hybrid Search

*AI Engineer › RAG & Vector Search › Retrieval* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/hybrid-search

The previous lesson covered keyword search finding results by exact word and phrase matches. This lesson covers hybrid search combining semantic search and keyword search together for more complete results.

![Semantic search and keyword search combined together for the best of both approaches](../images/hybrid-search/1785844970715-755536746.png)

*This is exactly what hybrid search does: it combines semantic and keyword matching to cover each other's weaknesses.*

---

## 1. Introduction

### 1.1 What is it?

Hybrid search runs semantic search and keyword search for the same query and merges the two result lists into one ranking. The semantic side finds documents that mean the same thing. The keyword side finds documents that contain the exact terms. A fusion step decides the final order.

The two most common fusion methods are weighted score fusion where normalised scores are blended with a weight called alpha and reciprocal rank fusion where only the positions in each list are used.

### 1.2 Why does it exist?

Each method fails on a different kind of query. Semantic search can rank a document about order OD5678 above the one about OD1234 because the vectors look alike. Keyword search returns nothing for money back when the document says refund. Real users send both kinds of query to the same search box.

Hybrid search exists so you do not have to choose. A document that is strong on either signal can reach the top and a document strong on both rises above the rest.

### 1.3 Why should you learn it?

Hybrid search is the default retrieval setup in many production RAG systems. Vector databases such as Weaviate Qdrant Elasticsearch OpenSearch and Azure AI Search ship it as a built-in feature. Published benchmarks such as BEIR show that BM25 and dense retrieval win on different datasets so combining them is usually more robust than relying on one. It is not guaranteed to win on every dataset which is why you measure it on your own queries.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A skilled research assistant checks both the exact terms in a request and the broader intent behind it using both to find the best sources. Hybrid search works the same way combining exact and meaning-based matching together.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A search tool using only semantic search sometimes misses exact product codes while one using only keyword search sometimes misses paraphrased queries. Hybrid search solves both problems by combining the two approaches together.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without hybrid search a system must choose between missing exact terms or missing meaning based matches. Running two separate search boxes and asking users to pick one is not a real option. Hybrid search hides this choice behind one query.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Hybrid search | Running semantic search and keyword search together and merging their results |
| Score normalisation | Rescaling scores from each method to a common range such as 0 to 1 so they can be added |
| Weighted score fusion | Combining normalised scores as alpha times semantic plus (1 minus alpha) times keyword |
| Alpha | The weight given to the semantic score. 1 means pure semantic and 0 means pure keyword |
| Reciprocal rank fusion (RRF) | Merging rankings by adding 1 divided by (k plus rank) for every list a document appears in |
| k in RRF | A smoothing constant usually 60 that stops the very top ranks from dominating |

### 3.2 Fundamental principles

A user query goes through both semantic search and keyword search in parallel producing semantic results and keyword results that then get combined and reranked into final ranked results.

![A user query going through semantic search and keyword search in parallel producing semantic and keyword results then combined and reranked into final ranked results](../images/hybrid-search/1785790933022-683837526.png)

*This parallel-then-combine structure is exactly what defines hybrid search as distinct from using either method alone.*

### 3.3 Important components

- Semantic search covered two lessons ago contributing meaning-based matches.
- Keyword search covered in the previous lesson contributing exact-match results.
- A fusion method combining scores or rankings from both approaches into one final list.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Run the same query through both semantic search and keyword search.
> - Collect the results and scores from each method separately.
> - Combine the two sets of results using a fusion method such as weighted scoring or reciprocal rank fusion.
> - Return the final combined ranking to the user.

### 4.2 Internal processing

Semantic scores are usually cosine similarities between about 0.2 and 0.9. BM25 scores have no upper limit and can be 3 or 25 depending on the query. Adding them directly lets BM25 dominate. Weighted fusion first rescales each list for example with min-max normalisation and then blends the normalised values with alpha.

Reciprocal rank fusion avoids the scale problem completely. It ignores raw scores and gives each document 1 / (k + rank) from every list. With k = 60 a document ranked first in one list gets 1/61 and a document ranked second in both lists gets 2/62 which is higher.

![A semantic score and a keyword score being combined through weighted fusion producing a combined relevance score](../images/hybrid-search/1785790934573-385735096.png)

*This score fusion step is the key mechanism that lets hybrid search balance both signals into one meaningful ranking.*

### 4.3 Data flow

The query is sent to the vector index and the inverted index in parallel. Each returns its own top candidates often 50 to 100 each. The union of both candidate sets goes to the fusion step and the fused top k is returned or passed to a re-ranker.

The result is wider coverage. Semantic search alone sometimes misses exact terms. Keyword search alone sometimes misses synonyms. Hybrid search covers both cases.

![Semantic search alone missing exact terms sometimes keyword search alone missing synonyms sometimes and hybrid search covering both cases well](../images/hybrid-search/1785790936105-371748396.png)

*This combined coverage is exactly why hybrid search is often the default recommendation for production retrieval systems.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In production the architecture has one ingestion pipeline that writes every chunk to both a vector index and an inverted index with the same id. A query service fans out to both indexes and merges the results. Many databases now keep both indexes in one engine so a single hybrid query does the fan-out and fusion for you.

Tuning the weight balance between semantic and keyword scores lets a system favour natural language queries or exact terms depending on its traffic.

![Tuning weight balance with more semantic weight being better for natural language and more keyword weight being better for exact terms](../images/hybrid-search/1785790937603-54947043.png)

*This tunable balance is exactly what makes hybrid search flexible enough to fit many different types of applications.*

### 5.2 Component interaction

- Hybrid search directly combines semantic search and keyword search both covered in the previous two lessons.
- It relies on both a vector database and an inverted index working together within the same retrieval pipeline.
- Dense retrieval covered in the next lesson looks more closely at the embedding side of this combination.

### 5.3 Scalability considerations

Hybrid search runs two searches and a fusion step for every query so it costs more than one search. Because the two searches run in parallel the added latency is close to the slower of the two plus a few milliseconds of fusion. Storage grows because every chunk lives in two indexes.

### 5.4 Where it fits in production

Hybrid search fits well in production RAG systems where both natural language queries and exact-term queries are common.

---

## 6. Examples

### 6.1 Beginner example

Start by looking at how little two rankings can overlap. The lists below are the top results from semantic search and keyword search for the query refund for OD1234.

```python
semantic_ranking = ["refund-policy", "failed-payment-help", "upi-limits", "order-od1234"]
keyword_ranking = ["order-od1234", "refund-policy", "gst-invoice", "upi-limits"]

top3_sem = set(semantic_ranking[:3])
top3_kw = set(keyword_ranking[:3])
print("Both methods      :", sorted(top3_sem & top3_kw))
print("Only semantic     :", sorted(top3_sem - top3_kw))
print("Only keyword      :", sorted(top3_kw - top3_sem))

```

Output:

```text
Both methods      : ['refund-policy']
Only semantic     : ['failed-payment-help', 'upi-limits']
Only keyword      : ['gst-invoice', 'order-od1234']
```

Only one document is in both top threes. The specific order page appears only through keyword search. That is exactly the gap hybrid search fills.

### 6.2 Intermediate example

Now merge the two rankings with reciprocal rank fusion. No score normalisation is needed because only ranks are used.

```python
def rrf(rankings, k=60):
    scores = {}
    for ranking in rankings:
        for rank, doc_id in enumerate(ranking, start=1):
            scores[doc_id] = scores.get(doc_id, 0.0) + 1.0 / (k + rank)
    return sorted(scores.items(), key=lambda x: x[1], reverse=True)

semantic_ranking = ["refund-policy", "failed-payment-help", "upi-limits", "order-od1234"]
keyword_ranking = ["order-od1234", "refund-policy", "gst-invoice", "upi-limits"]

for doc_id, score in rrf([semantic_ranking, keyword_ranking]):
    print(f"{score:.5f}  {doc_id}")

```

Output:

```text
0.03252  refund-policy
0.03202  order-od1234
0.03150  upi-limits
0.01613  failed-payment-help
0.01587  gst-invoice
```

Documents found by both methods rise to the top. The order page climbs to second place because it was first in the keyword list.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An Indian fintech help centre gets queries like money deducted but recharge failed and also queries like txn id 4521 status. A hybrid retriever answers the first through the semantic side and the second through the keyword side. One search box serves both without asking the user how to phrase the question.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete weighted fusion example. The keyword side uses BM25 from the previous lesson. The semantic scores are cosine similarities that the semantic search function from two lessons ago returned for this query. They are written out here so the example runs without downloading a model.

```python
import re
import numpy as np
from rank_bm25 import BM25Okapi

documents = [
    "Refund for order OD1234 is processed in 5 to 7 days",
    "Money deducted but payment failed? It is reversed automatically",
    "How to download a GST invoice for your order",
    "UPI daily transaction limits explained",
]
semantic_scores = np.array([0.62, 0.81, 0.30, 0.44])

def tokenize(text):
    return re.findall(r"[a-z0-9]+", text.lower())

bm25 = BM25Okapi([tokenize(d) for d in documents])

def min_max(x):
    span = x.max() - x.min()
    return (x - x.min()) / span if span > 0 else np.zeros_like(x)

def hybrid_search(query, semantic_scores, alpha=0.5, top_k=3):
    keyword_scores = bm25.get_scores(tokenize(query))
    combined = alpha * min_max(semantic_scores) + (1 - alpha) * min_max(keyword_scores)
    order = np.argsort(combined)[::-1][:top_k]
    return [(round(float(combined[i]), 3), documents[i]) for i in order]

for score, doc in hybrid_search("refund OD1234 money", semantic_scores):
    print(score, doc)

```

Output:

```text
0.814 Refund for order OD1234 is processed in 5 to 7 days
0.776 Money deducted but payment failed? It is reversed automatically
0.137 UPI daily transaction limits explained
```

### 7.2 Code explanation

- min_max rescales each score list to the range 0 to 1 so BM25 and cosine values become comparable.
- alpha controls the balance. With alpha = 0.5 both signals count equally. Raise it for natural language traffic and lower it for code heavy traffic.
- The refund document wins because it is strong on keywords and decent on meaning. The failed payment document is close behind because it is the best semantic match.
- Min-max normalisation is sensitive to outliers. If one document has a very high BM25 score every other keyword score is squeezed near zero. RRF from section 6.2 avoids this.

### 7.3 Best coding practices

- Normalise semantic and keyword scores to a comparable scale before combining them or use RRF.
- Tune alpha on a labelled set of real queries rather than keeping an arbitrary default.
- Fuse over the union of both candidate lists not just the documents that appear in both.
- Retrieve more candidates from each side than you finally need so fusion has room to reorder.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Weaviate hybrid queries with an alpha parameter and ranked or relative score fusion.
- Qdrant with dense and sparse vectors in one collection and RRF or distribution based fusion in its query API.
- Elasticsearch and OpenSearch which combine BM25 with kNN vector search. Elasticsearch offers an RRF retriever and OpenSearch a normalization processor for hybrid queries.
- Azure AI Search where a hybrid query runs full text and vector search and merges them with RRF.
- pgvector together with Postgres full text search when you want everything inside Postgres.

### 8.2 Frameworks

In LangChain the EnsembleRetriever combines a BM25Retriever and a vector store retriever with weights and uses weighted reciprocal rank fusion. In LangChain 1.x it lives in the langchain_classic package. LlamaIndex offers QueryFusionRetriever with a reciprocal rerank mode for the same job.

### 8.3 Tools

Measure recall at k and MRR for semantic only keyword only and hybrid on the same labelled query set. Evaluation libraries such as ranx and the BEIR toolkit make these comparisons quick. Evaluation is covered in depth later in the evaluation module.

### 8.4 When to use each

Use hybrid search when your traffic mixes natural language questions with exact codes or names which covers most real RAG applications. Use pure semantic search when queries are always conversational and contain no ids. Use pure keyword search for log search or code search where exact tokens matter most.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Covers both meaning-based and exact-term queries more completely than either method alone.
- Can be tuned to favor either approach depending on the application's needs.

### 9.2 Drawbacks

- Adds complexity and some latency compared to running a single search method.
- Requires tuning the fusion weighting or the RRF constant to get the best results.
- Needs two indexes to be kept in sync when documents are added or deleted.
- Can still fail when both methods miss. Fusion cannot rescue a document that neither side retrieved.

### 9.3 Trade-offs

Hybrid search trades some added complexity storage and latency for more complete retrieval across different query types. Weighted fusion is easy to tune but sensitive to score scales. RRF is robust and needs almost no tuning but throws away how much better one result was than the next.

### 9.4 Common mistakes

- Combining scores without normalizing them first leading to one method unfairly dominating the ranking.
- Never tuning the weighting factor against real evaluation data.

---

## 10. Best Practices

### 10.1 Industry standards

A common industry pattern is hybrid retrieval with RRF followed by a cross-encoder re-ranker on the top results. Teams tune the fusion settings using evaluation metrics covered later in the evaluation module rather than guessing.

### 10.2 Optimization techniques

Use reciprocal rank fusion as a robust alternative to weighted scoring when score scales are hard to normalize consistently.

### 10.3 Performance recommendations

Run semantic and keyword search in parallel rather than sequentially minimizing the added latency from hybrid search.

---

## 11. Real Company Usage

### 11.1 Elastic

Elasticsearch documents hybrid search that combines BM25 full text queries with kNN vector search and merges them with its reciprocal rank fusion retriever.

### 11.2 OpenAI

OpenAI documents that the file search tool in its API runs both keyword search and semantic search over the files in a vector store and combines the results before passing them to the model.

### 11.3 Meta

Meta's paper Embedding based Retrieval in Facebook Search (KDD 2020) describes serving embedding based retrieval alongside the existing term based retrieval in one system and merging their candidates.

### 11.4 Anthropic

Anthropic's 2024 Contextual Retrieval write-up combined BM25 with embeddings and reported fewer failed retrievals than embeddings alone. It is a well known public example of hybrid retrieval in RAG.

### 11.5 Amazon

Amazon Bedrock Knowledge Bases lets developers choose hybrid search that combines semantic and keyword search over supported vector stores.

### 11.6 Microsoft

Azure AI Search supports hybrid queries that run full text and vector search in parallel and merge the results with reciprocal rank fusion. Its documentation recommends hybrid search with semantic ranking for RAG.

### 11.7 Production architecture

A typical production RAG system retrieves about 50 candidates from each index fuses them with RRF and re-ranks the top 20 to 50 with a cross-encoder before building the prompt.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a hybrid search system and measure whether it outperforms semantic search or keyword search alone.

### 12.2 Step-by-step implementation

1. Set up both a semantic search index and a keyword search index over the same document set.
2. Run a set of test queries through both methods separately.
3. Combine the results using weighted score fusion.
4. Compare hybrid search results against each individual method for overall relevance.

### 12.3 Production-ready approach

A production-ready approach tunes the fusion weighting continuously based on real user feedback and evaluation metrics.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is combining unnormalised scores so BM25 values like 12 completely drown cosine values like 0.7. Another is fusing only the intersection of the two lists which throws away the documents that only one method found.

### 13.2 Debugging techniques

If hybrid results look skewed toward one method print both raw score lists for the same query and check the normalised values. Try RRF as a baseline. If RRF performs better your normalisation is probably the problem.

### 13.3 Monitoring

Monitor how often each individual method contributes to the final top results helping validate the fusion weighting is balanced well.

### 13.4 Logging

Log both individual scores and the final combined score for each result making debugging fusion issues much easier.

### 13.5 Security

Ensure hybrid search results respect the same access control and filtering rules as any other search method.

### 13.6 Cost optimization

Keep the candidate count from each side modest because fusion and re-ranking cost grows with it. Use one engine that holds both indexes when possible so you do not run and pay for two separate clusters.

---

## 14. Summary

### 14.1 Key takeaways

- Hybrid search combines semantic search and keyword search into one ranking.
- Weighted score fusion needs normalised scores while reciprocal rank fusion uses only ranks.
- It is usually more robust than either method alone across mixed query types but you should confirm that on your own data.

### 14.2 Important points to remember

- Normalize scores before combining them for fair fusion.
- Tune the weighting balance using real evaluation data.
- The next lesson covers dense retrieval using dense embedding vectors as the core representation.

### 14.3 Quick revision

Hybrid search runs semantic and keyword search in parallel and merges them through weighted score fusion with normalised scores or through reciprocal rank fusion. It covers both meaning based and exact term queries. The next lesson covers dense retrieval and looks more closely at the embedding side of this combination.

