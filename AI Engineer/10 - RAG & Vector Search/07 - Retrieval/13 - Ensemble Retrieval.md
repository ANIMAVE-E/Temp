# Ensemble Retrieval

*AI Engineer › RAG & Vector Search › Retrieval* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/ensemble-retrieval

The previous lesson covered multi-hop retrieval which chains several retrieval steps one after another. This lesson covers ensemble retrieval which runs several different retrieval methods side by side on the same query and merges their results into one final ranking.

![Results from retrieval method one and retrieval method two combined together](../images/ensemble-retrieval/1785844985997-602139446.png)

*Results from two or more retrieval methods merged into one ranking.*

---

## 1. Introduction

### 1.1 What is it?

Ensemble retrieval runs two or more retrievers on the same query. Typical choices are a dense embedding retriever and a BM25 keyword retriever and perhaps a fuzzy or learned sparse retriever. A fusion step then combines their ranked lists into one list. The documents that several retrievers agree on rise to the top.

### 1.2 Why does it exist?

Each retrieval method fails in its own way. Dense embeddings understand meaning but can miss exact product codes and rare names. BM25 nails exact words but misses synonyms and typos. Because their mistakes are different combining them gives more consistent results than any one of them alone.

### 1.3 Why should you learn it?

Ensemble retrieval generalises the hybrid search lesson from earlier in this module. Hybrid search usually means one dense plus one keyword retriever and ensemble retrieval allows any number. The fusion methods you learn here (score normalisation and reciprocal rank fusion) are what production search systems use under the hood.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A hospital board asks a radiologist and a pathologist and a surgeon for their view on a case. Each has blind spots. When two or three of them independently point to the same diagnosis the board can be much more confident. Ensemble retrieval asks several retrievers and trusts the documents they agree on.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A footwear store in Chennai found that its keyword search failed on misspelled queries such as 'runing sneakers' while its embedding search failed on exact model numbers. Every failed search was a lost sale. Combining both with a fuzzy retriever fixed most failures without choosing one method over the other.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without ensemble retrieval a system relies on one method's strengths and accepts all of its weaknesses.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Ensemble retrieval | Combining ranked results from several different retrieval methods |
| Base retriever | One retrieval method inside the ensemble such as BM25 or a dense embedding search |
| Score normalisation | Rescaling each retriever's scores to a common range (often 0 to 1) before adding them |
| Reciprocal rank fusion (RRF) | A fusion method that adds 1 / (k + rank) for each list a document appears in and ignores raw scores |
| Fused ranking | The final ranking produced by combining all base retrievers |

### 3.2 Fundamental principles

A user query goes to several retrievers at once. A typical trio is a semantic (dense embedding) retriever and a keyword (BM25) retriever and a learned sparse retriever such as SPLADE that expands the query with related terms. An ensemble combiner merges their ranked lists into the final results.

![A user query going through semantic retriever keyword retriever and sparse retriever combined by an ensemble combiner into final results](../images/ensemble-retrieval/1785791798837-88950202.png)

*One query and three retrievers and one combiner. Any number of methods can join the ensemble.*

### 3.3 Important components

- Several base retrievers such as dense semantic search and BM25 keyword search and sparse retrieval from earlier lessons in this module.
- A fusion strategy: weighted sum of normalised scores or reciprocal rank fusion.
- Optional weights that say how much to trust each retriever.
- A final top k cut that passes the best fused documents to the LLM or a reranker.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Run the same query through each retriever independently and ideally in parallel.
> - Collect each retriever's ranked list of document ids with scores.
> - Fuse the lists: either normalise scores and add them with weights or use reciprocal rank fusion.
> - Remove duplicates (the same document from several retrievers counts once with its fused score).
> - Return the top k fused documents to the next stage.

### 4.2 Internal processing

Scores from different retrievers live on different scales. BM25 scores are unbounded and depend on document length and term frequency. Cosine similarity runs from minus 1 to 1. Adding them raw lets the method with bigger numbers dominate. There are two common fixes. Weighted score fusion first rescales each list (for example with min max normalisation) and then adds weight times score. Reciprocal rank fusion ignores scores entirely: each document gets the sum of w / (k + rank) over the lists it appears in with k usually 60. RRF needs no normalisation and is hard to break which is why many search engines use it by default.

![Votes from Retriever 1 Retriever 2 and Retriever 3 going through weighted voting producing a consensus ranking](../images/ensemble-retrieval/1785791800283-885411970.png)

*Each retriever votes for documents and the combiner turns the votes into one ranking.*

### 4.3 Data flow

Hybrid search from earlier in this module combines exactly two methods. Ensemble retrieval uses the same fusion maths for any number of methods. Adding a third retriever is just one more list to fuse.

![Hybrid search combining exactly two methods covered earlier and ensemble retrieval combining any number of methods flexibly](../images/ensemble-retrieval/1785791801717-695110115.png)

*Hybrid search is the two retriever special case of ensemble retrieval.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

When one method does badly on a particular query the others can make up for it. A typo defeats BM25 but not a character n-gram retriever. An exact SKU defeats embeddings but not BM25. The fused list stays good on both.

![One method underperforming and other methods compensating in the ensemble](../images/ensemble-retrieval/1785791803134-290569913.png)

*When one retriever misses the others keep the right document near the top.*

### 5.2 Component interaction

- Ensemble retrieval extends hybrid search from earlier in this module to more than two methods.
- Its base retrievers can be any of the methods from this module: semantic search and keyword search and sparse retrieval and metadata filtered search.
- Re-ranking in the next module usually comes after the ensemble: fusion gathers good candidates and a cross encoder orders them precisely.
- Parent document retrieval in the next lesson solves a different problem (chunk size) and can be combined with an ensemble.

### 5.3 Scalability considerations

Each extra retriever adds one more search per query. Run them in parallel so latency is close to the slowest retriever and not the sum. Keep only retrievers that measurably help.

### 5.4 Where it fits in production

Ensemble retrieval suits production systems that see many kinds of queries: natural questions and exact codes and misspellings. It is the usual first stage before a reranker in serious RAG pipelines.

---

## 6. Examples

### 6.1 Beginner example

The worked example in section 7 starts with this idea: run BM25 and a word level TF-IDF search and a character n-gram search over a small product catalogue and compare their top results for one misspelled query.

### 6.2 Intermediate example

The second half of section 7 adds weights and compares two fusion methods. It then shows the same ensemble with LangChain's EnsembleRetriever and how changing the weights changes the winner.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Production RAG systems that answer many kinds of questions commonly fuse a dense retriever with BM25 using RRF. They send the top 50 or so fused results to a reranker and pass the best 5 to the LLM. This keeps recall high from the ensemble and precision high from the reranker.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable ensemble over a small catalogue. It uses three retrievers that need no model download: BM25 (keyword) and word level TF-IDF and character n-gram TF-IDF (which tolerates typos). In a real system you would swap one of them for a dense embedding retriever.

```python
import numpy as np
from rank_bm25 import BM25Okapi
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity

docs = {
    "d1": "Lightweight running shoes with arch support for flat feet",
    "d2": "Trail running shoes with a grippy sole for monsoon hikes",
    "d3": "Cotton kurta for men in navy blue",
    "d4": "Orthopedic sandals for flat feet and heel pain",
    "d5": "Marathon racing shoes with a carbon plate",
}
ids = list(docs)
texts = [docs[i] for i in ids]

bm25 = BM25Okapi([t.lower().split() for t in texts])
word_tfidf = TfidfVectorizer().fit(texts)
char_tfidf = TfidfVectorizer(analyzer="char_wb", ngram_range=(3, 4)).fit(texts)


def bm25_search(query):
    return dict(zip(ids, bm25.get_scores(query.lower().split())))


def word_search(query):
    sims = cosine_similarity(word_tfidf.transform([query]), word_tfidf.transform(texts))[0]
    return dict(zip(ids, sims))


def char_search(query):
    sims = cosine_similarity(char_tfidf.transform([query]), char_tfidf.transform(texts))[0]
    return dict(zip(ids, sims))


def min_max(scores):
    values = np.array(list(scores.values()))
    low, high = values.min(), values.max()
    if high == low:
        return {doc_id: 0.0 for doc_id in scores}
    return {doc_id: (s - low) / (high - low) for doc_id, s in scores.items()}


def weighted_fusion(query, retrievers_with_weights, top_k=3):
    combined = {}
    for search, weight in retrievers_with_weights:
        for doc_id, score in min_max(search(query)).items():
            combined[doc_id] = combined.get(doc_id, 0.0) + weight * score
    return sorted(combined.items(), key=lambda item: item[1], reverse=True)[:top_k]


def rrf_fusion(query, retrievers, k=60, top_k=3):
    combined = {}
    for search in retrievers:
        ranked = sorted(search(query).items(), key=lambda item: item[1], reverse=True)
        for rank, (doc_id, _) in enumerate(ranked, start=1):
            combined[doc_id] = combined.get(doc_id, 0.0) + 1 / (k + rank)
    return sorted(combined.items(), key=lambda item: item[1], reverse=True)[:top_k]


query = "runing sneakers for flat feet"
for name, search in [("bm25", bm25_search), ("word", word_search), ("char", char_search)]:
    top = sorted(search(query).items(), key=lambda item: item[1], reverse=True)[:3]
    print(f"{name:<5}", [(doc_id, round(float(s), 3)) for doc_id, s in top])

weights = [(bm25_search, 0.4), (word_search, 0.3), (char_search, 0.3)]
print("weighted", [(d, round(float(s), 3)) for d, s in weighted_fusion(query, weights)])
print("rrf     ", [(d, round(s, 4)) for d, s in rrf_fusion(query, [bm25_search, word_search, char_search])])
```

```text
bm25  [('d4', 0.89), ('d1', 0.843), ('d3', 0.222)]
word  [('d1', 0.512), ('d4', 0.495), ('d3', 0.099)]
char  [('d1', 0.457), ('d4', 0.342), ('d2', 0.196)]
weighted [('d1', 0.979), ('d4', 0.902), ('d2', 0.242)]
rrf      [('d1', 0.0489), ('d4', 0.0487), ('d3', 0.0471)]
```

For the misspelled query 'runing sneakers for flat feet' BM25 ranks the orthopedic sandals (d4) first because it cannot match 'runing' to 'running'. The character n-gram retriever does match the typo and ranks the running shoes (d1) first. Both fusion methods put d1 on top because two of the three retrievers prefer it and the third has it a close second.

The same idea with LangChain. EnsembleRetriever fuses its retrievers with weighted reciprocal rank fusion (k = 60 by default). In LangChain 1.x it is imported from langchain_classic. BM25Retriever and TFIDFRetriever come from langchain_community which now prints a deprecation warning on import but still works.

```python
from langchain_classic.retrievers import EnsembleRetriever
from langchain_community.retrievers import BM25Retriever, TFIDFRetriever

catalogue = [
    "Lightweight running shoes with arch support for flat feet",
    "Trail running shoes with a grippy sole for monsoon hikes",
    "Cotton kurta for men in navy blue",
    "Orthopedic sandals for flat feet and heel pain",
    "Marathon racing shoes with a carbon plate",
]

keyword = BM25Retriever.from_texts(catalogue, k=3)
tfidf = TFIDFRetriever.from_texts(catalogue, k=3, tfidf_params={"analyzer": "char_wb", "ngram_range": (3, 4)})

ensemble = EnsembleRetriever(retrievers=[keyword, tfidf], weights=[0.4, 0.6])

for doc in ensemble.invoke("runing sneakers for flat feet"):
    print(doc.page_content)
```

```text
Lightweight running shoes with arch support for flat feet
Orthopedic sandals for flat feet and heel pain
Trail running shoes with a grippy sole for monsoon hikes
Cotton kurta for men in navy blue
```

With weights 0.4 and 0.6 the fuzzy retriever's vote counts more and the running shoes come first. With equal weights the two lists tie on the top two documents and the sandals win the tie because the BM25 retriever is listed first. Weights matter and they should come from evaluation and not from guesswork.

### 7.2 Code explanation

- Each retriever returns a score for every document. min_max rescales those scores to 0 to 1 so no retriever dominates just because its numbers are bigger.
- weighted_fusion adds weight times normalised score for every document. It keeps information about how strongly each retriever preferred a document.
- rrf_fusion uses only rank positions: 1 / (60 + rank) summed across retrievers. It needs no normalisation but ignores the size of the gap between documents.
- EnsembleRetriever does weighted RRF for you and removes duplicate documents across retrievers.

### 7.3 Best coding practices

- Never add raw scores from different retrievers. Normalise them or use RRF.
- Tune weights on a labelled evaluation set rather than using arbitrary defaults.
- Run base retrievers in parallel (for example with asyncio or a thread pool) to keep latency low.
- Use a stable document id so the same chunk from two retrievers is merged and not counted twice.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangChain: EnsembleRetriever (weighted reciprocal rank fusion over any retrievers).
- LlamaIndex: QueryFusionRetriever with modes such as reciprocal_rerank and relative_score.
- rank_bm25 and scikit-learn for building simple keyword and TF-IDF retrievers in Python.

### 8.2 Frameworks

Search engines and vector databases increasingly do fusion for you. Elasticsearch and OpenSearch and Azure AI Search and Weaviate all offer hybrid queries that fuse keyword and vector results on the server.

### 8.3 Tools

Retrieval evaluation metrics such as recall at k and context precision and context recall (covered in the Evaluation module) tell you whether the ensemble beats its best single retriever on your data.

### 8.4 When to use each

Use ensemble retrieval when queries vary a lot and no single method wins on all of them. If one retriever already scores best on every query type in your evaluation set the extra cost is not worth it.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Improves robustness by covering each method's blind spots.
- Works with any number and mix of retrieval methods.
- RRF is simple and needs no score calibration.

### 9.2 Drawbacks

- Each extra retriever adds cost and latency to every query.
- Weights need tuning on real evaluation data.
- A weak retriever with too much weight can pull good documents down.

### 9.3 Trade-offs

Ensemble retrieval trades extra cost and complexity for more consistent retrieval quality across different query types.

### 9.4 Common mistakes

- Adding raw scores from retrievers with different scales.
- Adding retrievers without measuring whether each one improves results.
- Keeping equal weights for every method without tuning them.
- Forgetting to deduplicate the same document returned by several retrievers.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice is to start with RRF using k = 60 and then tune weights or switch to normalised score fusion only if evaluation shows a gain. The Evaluation module covers the metrics.

### 10.2 Optimization techniques

Run all base retrievers in parallel and fuse once all have returned. Give each retriever a timeout so one slow method cannot hold up the whole query.

### 10.3 Performance recommendations

Re-evaluate the ensemble when your documents or query mix change. A retriever that helped last quarter may add nothing today.

---

## 11. Real Company Usage

### 11.1 Google

Vertex AI Vector Search supports hybrid search that combines dense and sparse vector results using reciprocal rank fusion.

### 11.2 OpenAI

OpenAI's file search tool runs both keyword and semantic searches over your files and reranks the combined results before passing them to the model.

### 11.3 Elastic

Elasticsearch provides an RRF retriever that fuses a BM25 query with a kNN vector query in a single search request.

### 11.4 Anthropic

Anthropic's Contextual Retrieval write-up combined embedding search with BM25 using rank fusion. It reported far fewer failed retrievals than embeddings alone and a further drop once reranking was added.

### 11.5 Amazon

Amazon OpenSearch Service offers hybrid queries with a normalisation processor that rescales keyword and vector scores (for example with min max) before combining them.

### 11.6 Microsoft

Azure AI Search runs full text and vector queries in parallel in a hybrid query and merges the results with reciprocal rank fusion.

### 11.7 Production architecture

A typical advanced RAG pipeline runs dense and keyword retrievers in parallel and fuses them with RRF. It reranks the top candidates with a cross encoder and sends the best few chunks to the LLM.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an ensemble retriever over your own small document set and prove with numbers that it beats each single retriever.

### 12.2 Step-by-step implementation

1. Pick 30 to 50 documents and write 20 test queries including some typos and exact codes. Note the correct document for each.
2. Implement BM25 and a dense embedding retriever and a character n-gram retriever separately.
3. Fuse them with RRF and with normalised weighted scores.
4. Measure recall at 3 for each single retriever and for both fusions.
5. Tune the weights and check that the gain holds on queries you did not tune on.

### 12.3 Production-ready approach

A production ready approach tunes weights on real evaluation data and logs each retriever's contribution. It drops retrievers that stop adding value and puts a reranker after the fusion step.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is adding unnormalised scores so the retriever with the biggest numbers silently decides the ranking. Another is fusing on document text instead of a stable id so the same chunk appears twice.

### 13.2 Debugging techniques

If ensemble results look skewed print each retriever's top results and scores for the failing query. Then check whether the scores were normalised and whether the weights match what you intended.

### 13.3 Monitoring

Monitor how often each retriever contributes a document to the final top k. A retriever that never contributes is pure cost.

### 13.4 Logging

Log each retriever's ranks and scores alongside the fused score for sampled queries. This makes debugging much easier.

### 13.5 Security

Make sure every base retriever applies the same access control and metadata filters. Otherwise one retriever can leak documents the user is not allowed to see.

### 13.6 Cost optimization

Include only retrieval methods that measurably improve results. Cache embedding calls for repeated queries.

---

## 14. Summary

### 14.1 Key takeaways

- Ensemble retrieval fuses ranked results from several retrieval methods into one ranking.
- It extends hybrid search from earlier in this module to any number of methods.
- Use normalised weighted scores or reciprocal rank fusion and never raw scores.

### 14.2 Important points to remember

- RRF scores are the sum of 1 / (k + rank) with k usually 60.
- Tune weights on evaluation data and run retrievers in parallel.
- The next lesson covers parent document retrieval: search small chunks but return the larger context around them.

### 14.3 Quick revision

Ensemble retrieval fuses the results of several retrieval methods so that each one covers the others' blind spots. Normalise scores or use reciprocal rank fusion and tune weights on real data. The next lesson covers parent document retrieval which searches small chunks but returns the larger surrounding context to improve answer quality.

