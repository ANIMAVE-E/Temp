# Why Re-Ranking?

*AI Engineer › RAG & Vector Search › Re-Ranking* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/why-re-ranking

The previous module covered retrieval which finds relevant documents using search methods. This lesson starts a new module on re-ranking. It begins with why re-ranking exists at all and how it turns a rough list of retrieved results into a better final order.

![Fast approximate initial retrieval refined by re-ranking for better precision on the final results](../images/why-re-ranking/1785845035143-122049988.png)

*This is exactly why re-ranking matters: it refines a fast approximate first pass into a much more precise final result.*

---

## 1. Introduction

### 1.1 What is it?

Re-ranking takes an initial set of retrieved candidates and reorders them with a more accurate but slower scoring method. The first stage is called retrieval and its job is to find likely documents quickly. The second stage is the re-ranker and its job is to put the best few at the very top.

### 1.2 Why does it exist?

Re-ranking exists because one model cannot be both fast enough to scan millions of documents and careful enough to judge each one in detail. Retrievers such as BM25 and vector search score documents without reading them alongside the query in depth. They are good at getting the right document somewhere into the top 50. They are much weaker at putting it exactly at position 1.

### 1.3 Why should you learn it?

In RAG only the top few chunks fit into the LLM prompt. If the right chunk sits at rank 12 the LLM never sees it and gives a wrong or vague answer. Adding a re-ranker is usually one of the cheapest ways to improve answer quality without changing the index or the LLM.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A store first quickly pulls a rough shortlist of candidate items from a huge warehouse then a specialist carefully inspects just that shortlist to pick the very best ones. Re-ranking works the same way refining a quick initial shortlist.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Fast retrieval returns fifty reasonably relevant documents but the truly best one is ranked thirtieth not first. Re-ranking solves this by carefully reordering just this shortlist moving the truly best result to the top.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without re-ranking a RAG system has two bad choices. It can send only the top 5 retrieved chunks and often miss the right one. Or it can send the top 50 and pay for a huge prompt full of noise that can distract the LLM. Re-ranking lets you search wide and still send only a few chunks.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Re-ranking | Reordering an initial set of retrieved candidates using a more accurate method |
| Two-stage retrieval | Fast first stage retrieval followed by a slower more accurate re-ranking stage |
| Candidate pool | The top k results that retrieval passes to the re-ranker. 20 to 100 is common |
| Recall@k | The share of queries whose correct document appears anywhere in the top k results |
| Precision at the top | How good the first few results are. This is what the re-ranker improves |

### 3.2 Fundamental principles

A query goes through fast initial retrieval producing the top 50 candidates. These then go through a slower more accurate re-ranker producing the top 5 final results. The first stage is tuned for recall so that the right answer is somewhere in the pool. The second stage is tuned for precision at the top.

![A query going through fast initial retrieval producing top 50 candidates then a slower more accurate re-ranker producing top 5 final results](../images/why-re-ranking/1785792074704-594647610.png)

*This two-stage structure is exactly the standard pattern behind nearly every modern production search and RAG system.*

### 3.3 Important components

- A fast initial retriever such as BM25 or semantic or hybrid search covered in the previous module.
- A re-ranking model that is slower but more accurate at judging fine-grained relevance. Cross encoders are the most common choice.
- A candidate pool which is the manageable set of results passed from retrieval to re-ranking.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Use a fast retrieval method to pull a reasonably sized candidate pool from the full dataset.
> - Pass this candidate pool not the full dataset to a more accurate re-ranking model.
> - Score each candidate more precisely using this re-ranking model.
> - Return the top results from this refined ranking as the final output.

### 4.2 Internal processing

Stage 1 is fast and approximate and covers a wide candidate pool. Stage 2 is slow and precise and refines just that small pool. The re-ranker can only reorder documents that Stage 1 found. A document that Stage 1 missed can never be rescued by Stage 2.

![A two-stage pipeline with Stage 1 being fast approximate and covering a wide candidate pool and Stage 2 being slow precise and refining a small pool](../images/why-re-ranking/1785792076224-225226912.png)

*This division of labor is exactly what makes the combination fast and accurate together rather than having to choose one or the other.*

### 4.3 Data flow

Retrieval alone can leave a relevant result buried at rank 30. Retrieval plus re-ranking moves that relevant result up to rank 1.

![Retrieval alone leaving a relevant result buried at rank 30 and retrieval plus re-ranking moving it to rank 1](../images/why-re-ranking/1785792077753-532974024.png)

*This ranking improvement is exactly the practical benefit that makes re-ranking such a high-impact addition to a RAG pipeline.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Searching millions of documents precisely is too slow for every query. Searching millions fast then refining a few precisely is fast and accurate together.

![Searching millions of documents precisely being too slow for every query and searching millions fast then refining a few precisely being fast and accurate together](../images/why-re-ranking/1785792079186-316050754.png)

*This is exactly the reasoning behind why re-ranking exists as a separate second stage rather than trying to make retrieval alone both fast and maximally accurate.*

### 5.2 Component interaction

- Re-ranking works directly on top of retrieval methods such as semantic search or hybrid search covered in the previous module.
- It uses more expensive models than the ANN algorithms covered in an earlier module that power fast initial retrieval.
- Cross encoders covered in the next lesson are the most common re-ranking model architecture. ColBERT style models and LLM based rerankers are other options covered later in this module.

### 5.3 Scalability considerations

Re-ranking only needs to process a small candidate pool and not the full dataset. Its cost grows with the pool size and not with the size of the collection. Re-ranking 50 candidates costs the same whether the index holds ten thousand documents or ten crore.

### 5.4 Where it fits in production

Re-ranking sits between retrieval and prompt building in most serious production RAG systems. It is added when evaluation shows that the right chunk is often retrieved but not ranked high enough.

---

## 6. Examples

### 6.1 Beginner example

Re-ranking helps only when the right answer is already in the pool. The example below takes the rank at which the correct document appeared for 10 test queries and measures recall at different pool sizes.

```python
first_stage_rank_of_answer = [1, 3, 7, 12, 2, 28, 4, 45, 9, 70]

def recall_at(k):
    hits = sum(1 for rank in first_stage_rank_of_answer if rank <= k)
    return hits / len(first_stage_rank_of_answer)

for k in [5, 20, 50]:
    print(f"recall@{k:<2} = {recall_at(k):.1f}")
```

Output:

```text
recall@5  = 0.4
recall@20 = 0.7
recall@50 = 0.9
```

Only 4 of 10 answers are in the top 5 but 9 of 10 are in the top 50. A good re-ranker over the top 50 can bring most of those answers up to the top 5. The query whose answer sat at rank 70 is lost unless the pool grows or retrieval improves.

### 6.2 Intermediate example

Why not just send all 50 chunks to the LLM? The example below compares prompt size and cost. The price per million tokens is an assumed round number. Check your provider's current pricing.

```python
tokens_per_chunk = 400
queries_per_day = 20_000
rupees_per_million_input_tokens = 50

for chunks_in_prompt in [50, 5]:
    tokens = chunks_in_prompt * tokens_per_chunk
    daily_cost = tokens * queries_per_day / 1_000_000 * rupees_per_million_input_tokens
    print(f"{chunks_in_prompt:>2} chunks -> {tokens:>6} context tokens per query, about Rs {daily_cost:,.0f} per day")
```

Output:

```text
50 chunks ->  20000 context tokens per query, about Rs 20,000 per day
 5 chunks ->   2000 context tokens per query, about Rs 2,000 per day
```

Sending 50 chunks costs ten times more and also buries the useful chunk among many irrelevant ones. Re-ranking first gives a short prompt with the best chunks.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Azure AI Search offers a semantic ranker that re-scores the top 50 results of a keyword or hybrid query with a language model. Elasticsearch and OpenSearch offer re-ranking stages too. In every case the expensive model only sees a small slice of the results.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example of the two-stage pattern. Stage 1 uses BM25 from the rank_bm25 library. Stage 2 uses a cross encoder from Sentence Transformers which downloads a model of about 90 MB on first run. The next lesson explains how the cross encoder works.

```python
from rank_bm25 import BM25Okapi
from sentence_transformers import CrossEncoder

documents = [
    "Refunds are processed within 7 working days of pickup",
    "Damaged or broken items are replaced free if reported within 48 hours",
    "Refund requests for items bought on sale are not accepted",
    "Store timings are 10 AM to 9 PM on all days",
    "Items must be returned in the original packaging",
    "Cash on delivery orders get refunds as store credit",
]

bm25 = BM25Okapi([doc.lower().split() for doc in documents])
reranker = CrossEncoder("cross-encoder/ms-marco-MiniLM-L-6-v2")

def fast_retrieve(query, top_k):
    scores = bm25.get_scores(query.lower().split())
    order = sorted(range(len(documents)), key=lambda i: scores[i], reverse=True)
    return [documents[i] for i in order[:top_k]]

def rerank(query, candidates):
    scores = reranker.predict([(query, doc) for doc in candidates])
    return [doc for doc, _ in sorted(zip(candidates, scores), key=lambda x: x[1], reverse=True)]

def two_stage_search(query, candidate_pool_size=4, final_k=2):
    candidates = fast_retrieve(query, candidate_pool_size)
    print("Stage 1:", candidates)
    return rerank(query, candidates)[:final_k]

print("Stage 2:", two_stage_search("my mixer arrived broken what do I do"))
```

Stage 1 prints the 4 BM25 candidates. Stage 2 should return the damaged or broken items policy first because the cross encoder understands that a mixer arriving broken is about damaged items.

### 7.2 Code explanation

- fast_retrieve scores every document with BM25 and keeps the top candidate_pool_size. In production this would be a vector or hybrid search call.
- rerank sends each (query, document) pair to the cross encoder and sorts by its score.
- two_stage_search keeps the two stages separate so you can change the retriever the re-ranker or the pool size independently.

### 7.3 Best coding practices

- Choose a candidate pool size large enough to contain the right answer most of the time and small enough to keep re-ranking fast. Measure recall at that pool size.
- Measure the actual quality improvement re-ranking provides before adding its extra latency to a production pipeline.
- Keep metadata and access filters in Stage 1 so the re-ranker never sees documents the user is not allowed to read.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Sentence Transformers providing cross encoder models widely used for re-ranking.
- Open reranker models such as the BAAI bge-reranker family on Hugging Face.
- Cohere Rerank Voyage AI and Jina rerankers offering re-ranking as a hosted API.

### 8.2 Frameworks

LangChain offers a ContextualCompressionRetriever that wraps a retriever with a re-ranking compressor. LlamaIndex offers node postprocessors such as SentenceTransformerRerank that run after retrieval.

### 8.3 Tools

Evaluation tools covered later in the evaluation module help measure exactly how much re-ranking improves final result quality.

### 8.4 When to use each

Use re-ranking whenever initial retrieval quality alone is not sufficiently accurate for the application's needs that is common in most serious RAG systems.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Significantly improves final ranking quality compared to retrieval alone.
- Keeps overall search fast since the expensive re-ranking step only processes a small candidate pool.

### 9.2 Drawbacks

- Adds some latency since it introduces an extra processing stage after retrieval.
- A poorly chosen candidate pool size can miss truly relevant results that never made it past the first stage.

### 9.3 Trade-offs

Re-ranking trades a modest amount of added latency for a meaningful improvement in the final result ranking quality.

### 9.4 Common mistakes

- Choosing a candidate pool that is too small causing truly relevant results to be missed before re-ranking even happens.
- Skipping re-ranking entirely for applications where ranking quality genuinely matters.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice uses a two-stage pipeline fast retrieval followed by re-ranking as the default architecture for serious search systems.

### 10.2 Optimization techniques

Tune the candidate pool size carefully balancing the chance of missing relevant results against re-ranking latency.

### 10.3 Performance recommendations

Measure end-to-end latency with re-ranking included ensuring it still meets the application's response time requirements.

---

## 11. Real Company Usage

### 11.1 YouTube

Google's 2016 paper Deep Neural Networks for YouTube Recommendations describes a candidate generation network that picks a few hundred videos from millions followed by a separate ranking network. It is a well known public example of the two-stage idea.

### 11.2 Anthropic

Anthropic's Contextual Retrieval write-up (2024) reported that adding a re-ranking step on top of contextual embeddings and BM25 reduced top 20 retrieval failures further. The combined approach cut failures by about 67 percent compared to plain embeddings.

### 11.3 Microsoft

Azure AI Search has a semantic ranker that re-ranks the top 50 results of a query using language models adapted from Bing.

### 11.4 Elastic

Elasticsearch provides a text similarity reranker retriever that sends the top results of a first query to a re-ranking model.

### 11.5 Amazon

Amazon Bedrock offers rerank models through its Rerank API and lets Knowledge Bases re-rank retrieved chunks before generation.

### 11.6 Cohere

Cohere sells Rerank as a hosted API built only for the second stage. You send the query and your candidate documents and get them back with relevance scores.

### 11.7 Production architecture

A typical production RAG system retrieves 20 to 100 candidates with hybrid search. A re-ranker scores them and the top 3 to 5 go into the LLM prompt.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a two-stage search system and measure how much re-ranking improves final result quality over retrieval alone.

### 12.2 Step-by-step implementation

1. Implement fast semantic search retrieval over a small document set.
2. Add a simple re-ranking step using a more thorough scoring method on the top candidates.
3. Compare final rankings with and without the re-ranking step for the same queries.
4. Measure how often re-ranking changes which result ends up at the top.

### 12.3 Production-ready approach

A production-ready approach tunes candidate pool size and re-ranking model choice based on measured quality and latency trade-offs.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is choosing too small a candidate pool causing the best possible result to be excluded before re-ranking even runs.

### 13.2 Debugging techniques

If final results still look wrong check whether the relevant document made it into the initial candidate pool. Log recall@k for the pool on a labelled test set. If recall is low fix retrieval. If recall is high but the top results are wrong fix or replace the re-ranker.

### 13.3 Monitoring

Monitor end-to-end latency including the re-ranking stage ensuring it stays within acceptable limits as traffic grows.

### 13.4 Logging

Log both pre-rerank and post-rerank rankings making it easier to understand how much re-ranking actually changes results.

### 13.5 Security

Ensure re-ranking respects the same access control and filtering rules already applied during initial retrieval.

### 13.6 Cost optimization

Keep the candidate pool as small as possible while still reliably containing the best results minimizing re-ranking compute cost.

---

## 14. Summary

### 14.1 Key takeaways

- Re-ranking refines an initial candidate pool from retrieval into a more accurate final order.
- A two-stage pipeline combines fast retrieval with a slower more accurate re-ranking step.
- It is a standard high-impact addition to nearly every production RAG system.

### 14.2 Important points to remember

- Choose a candidate pool size large enough to reliably contain the best results.
- Measure the actual quality improvement re-ranking provides before adding it to a pipeline.
- The next lesson covers cross encoders a model architecture comparing query and document together directly.

### 14.3 Quick revision

Re-ranking refines an initial candidate pool from fast retrieval into a more accurate final order using a two-stage pipeline that balances speed and accuracy. The next lesson covers cross encoders exploring a model architecture that compares query and document together directly for highly accurate re-ranking.

