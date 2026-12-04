# Retrieval Evaluation

*AI Engineer › AI Safety & Evaluation › RAG Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/retrieval-evaluation

The previous module scored the quality of a response on its own. This module opens RAG Evaluation where the answer depends on documents fetched from a knowledge base. We start with Retrieval Evaluation: checking whether the retrieval step found the right material before we judge what the model wrote with it.

![A RAG system's retrieval step pulling documents from a vector store retrieval evaluation checking whether that step actually found the right material confidence in the foundation everything else in RAG gets built on](../images/retrieval-evaluation/1785957253689-579372479.png)

*This is exactly what retrieval evaluation checks: whether the foundational retrieval step of a RAG system actually found the right material.*

---

## 1. Introduction

### 1.1 What is it?

Retrieval Evaluation measures how well the retriever in a RAG system finds the documents or chunks needed to answer a query. It takes a set of test queries. For each query it knows which documents are relevant. It runs the retriever and compares the ranked list it returns with the known relevant set.

The comparison uses ranking metrics such as Precision at k Recall at k Hit rate Mean Reciprocal Rank and nDCG. Here k is the number of top results you pass to the model such as the top 3 or top 5 chunks.

### 1.2 Why does it exist?

A RAG answer can fail in two places. The retriever can miss the right document or the generator can misuse a good document. If you only score the final answer you cannot tell which one broke. Retrieval Evaluation isolates the first step. Generation Evaluation later in this module isolates the second.

The rule of thumb is simple. The model cannot use a fact it never saw. If the right chunk is not in the top k no prompt change will reliably fix the answer.

### 1.3 Why should you learn it?

Retrieval is the foundation of every RAG system you built in the RAG and Vector Search course. Retrieval metrics are also cheap to compute because they need no LLM call. They are usually the first thing to measure when you change chunk size embedding model hybrid search or a reranker.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A librarian handing a researcher the wrong reference books dooms the research from the start no matter how skilled the researcher is afterward. Retrieval evaluation checks a RAG system for that same foundational failure before ever looking at the final answer.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's RAG based support bot gave weak answers about refund rules. They spent a week rewriting the generation prompt with little gain. A small retrieval evaluation with 50 labelled questions showed that the correct policy chunk appeared in the top 3 for only 55 percent of questions. The policy PDF had been split so that each rule was separated from its heading. Fixing the chunking raised that number above 90 percent and the answers improved without any prompt change.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> A weak final RAG answer could come from bad retrieval or bad generation. Retrieval Evaluation is needed to check the retrieval step specifically since it is the foundation everything downstream depends on.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Relevant document | A document or chunk that contains information needed to answer the query |
| Qrels | Query relevance labels: for each test query the set of relevant document ids |
| Run | The ranked list of document ids the retriever returned for each query |
| Precision at k | Share of the top k results that are relevant |
| Recall at k | Share of all relevant documents that appear in the top k |
| Hit rate at k | 1 if at least one relevant document is in the top k else 0 averaged over queries |
| MRR | Mean Reciprocal Rank: average of 1 divided by the rank of the first relevant result |
| nDCG at k | Normalised Discounted Cumulative Gain: rewards relevant results more when they appear higher in the list |

### 3.2 Fundamental principles

Generation Evaluation later in this module checks the final answer. Retrieval Evaluation checks only the ranked list. The two most important principles are these. First you need labels: without knowing which documents are relevant you cannot score retrieval. Second rank matters: a relevant chunk at position 1 is more useful than the same chunk at position 9 because many systems pass only the top few to the model.

Labels can come from people from user clicks or from an LLM that reads each retrieved chunk and judges relevance. LLM labelling is faster and is what tools like Ragas use for context precision and recall. Human labels are slower but more reliable so keep a small human labelled set to check the LLM labels.

![Generation Evaluation covered later checking the final answer produced from retrieved material compared with Retrieval Evaluation checking whether the retrieved material itself was actually good](../images/retrieval-evaluation/1785957255992-123476464.png)

*This comparison shows exactly why retrieval evaluation isolates the foundational step separate from what generation does with the results.*

### 3.3 Important components

- An evaluation set of realistic queries written the way real users ask.
- Qrels listing the relevant document or chunk ids for each query.
- The run: what the retriever actually returned in rank order.
- Metrics at the k you really use in production.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A query is sent to a RAG system's retrieval step.
> - The retrieval step returns a set of documents from the vector store.
> - Those returned documents are checked against known relevant documents.
> - A retrieval evaluation score reflects whether retrieval actually found the right material.

### 4.2 Internal processing

For each query the evaluator walks down the ranked list. It marks each result as relevant or not using the qrels. From those marks it computes the metrics. Precision and recall only look at whether relevant items are in the top k. MRR looks at the position of the first relevant item. nDCG gives each relevant item a gain of 1 divided by log2 of rank plus 1 and divides by the best possible score. The per query numbers are then averaged across the whole set.

![A query sent to a RAG system's retrieval step the retrieval step returning a set of documents from the vector store those returned documents checked against known relevant documents a retrieval evaluation score reflecting whether retrieval actually found the right material](../images/retrieval-evaluation/1785957258846-8896176.png)

*This flow is exactly the practical process behind checking whether a RAG system's foundational retrieval step works well.*

### 4.3 Data flow

Test queries go to the same retriever configuration used in production: same embedding model same index same filters and same k. The returned ids are saved as the run. The evaluator joins the run with the qrels and outputs averaged metrics plus a per query table. The per query table is the most useful output for debugging because it shows exactly which questions failed.

![Why retrieval evaluation matters as the foundation of a RAG system including a weak final answer often tracing back to poor retrieval not poor generation setting up Precision at K Recall at K and several other specific metrics all covered next and letting a team improve retrieval specifically independent of the generation step](../images/retrieval-evaluation/1785957261178-383877456.png)

*Recognizing these benefits together is exactly why retrieval evaluation runs as its own dedicated check within a RAG pipeline.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A real user query sent into a RAG pipeline has the retrieval step search the vector store and return a ranked set of documents. Those retrieved documents are compared against a known set of genuinely relevant ones producing a score confirming whether this foundational step is working well.

![A real user query sent into a RAG pipeline the retrieval step searching the vector store and returning a ranked set of documents those retrieved documents compared against a known set of genuinely relevant ones a retrieval evaluation score confirming whether this foundational step is working well](../images/retrieval-evaluation/1785957263216-910529797.png)

*This end-to-end view is exactly how retrieval evaluation confirms the foundational step of a RAG pipeline is functioning correctly.*

### 5.2 Component interaction

- Context Evaluation comes next in this module and judges the retrieved context as a whole.
- This connects directly to Context Relevance covered in the previous module.
- It underlies every downstream step built in the RAG and Vector Search course since generation depends on retrieval finding the right material first.

### 5.3 Scalability considerations

Retrieval metrics are pure arithmetic so thousands of queries run in seconds once results are cached. The expensive part is labelling. Start with 50 to 200 queries covering your main topics and grow the set with real failed user questions from production logs.

### 5.4 Where it fits in production

Run retrieval evaluation in CI whenever you change chunking embeddings indexes or rerankers. Run it as the first diagnostic step whenever final answers look weak. Re run it after large document uploads because new content can push old relevant chunks out of the top k.

---

## 6. Examples

### 6.1 Beginner example

One query has three relevant documents: doc1 doc2 and doc3. The retriever returns doc1 doc3 and doc5.

```python
def precision_at_k(retrieved, relevant, k):
    top = retrieved[:k]
    return sum(1 for d in top if d in relevant) / k

def recall_at_k(retrieved, relevant, k):
    top = retrieved[:k]
    return sum(1 for d in top if d in relevant) / len(relevant)

retrieved = ["doc1", "doc3", "doc5"]
relevant = {"doc1", "doc2", "doc3"}

print("Precision@3:", round(precision_at_k(retrieved, relevant, 3), 2))
print("Recall@3:", round(recall_at_k(retrieved, relevant, 3), 2))
```

Two of the three results are relevant so precision at 3 is 0.67. Two of the three relevant documents were found so recall at 3 is also 0.67. The missed doc2 is exactly the gap retrieval evaluation is designed to show.

### 6.2 Intermediate example

Now evaluate a real retriever. This example uses BM25 keyword search from the rank_bm25 library over five help centre snippets and five labelled queries. It imports the evaluate function from section 7.1 saved as metrics.py.

```python
from rank_bm25 import BM25Okapi
from metrics import evaluate

docs = {
    "refund": "Refunds are credited to the original payment method within 5 to 7 working days.",
    "cancel": "You can cancel an order from My Orders before it is shipped.",
    "upi": "UPI payments that fail are auto reversed to your bank account within 48 hours.",
    "address": "Change the delivery address from My Orders until the order is packed.",
    "cod": "Cash on delivery is available for orders below 5000 rupees.",
}
doc_ids = list(docs)
bm25 = BM25Okapi([docs[d].lower().split() for d in doc_ids])

def retrieve(query, k=3):
    scores = bm25.get_scores(query.lower().split())
    ranked = sorted(zip(doc_ids, scores), key=lambda x: x[1], reverse=True)
    return [d for d, _ in ranked[:k]]

eval_set = {
    "when will my refund be credited": {"refund"},
    "my upi payment failed but money was debited": {"upi", "refund"},
    "how do i change my delivery address": {"address"},
    "can i pay cash when the parcel arrives": {"cod"},
    "how long until i get my money back": {"refund"},
}

run = {q: retrieve(q) for q in eval_set}
for q, got in run.items():
    print(q, "->", got)
print(evaluate(run, eval_set, k=3))
```

Most queries put the right document first. The last query "how long until i get my money back" shares almost no words with the refund snippet so BM25 ranks it third. That one query pulls MRR down to 0.867. This is the classic vocabulary mismatch problem that embedding search or hybrid search is meant to fix. Precision at 3 is low simply because most queries have only one relevant document among three results.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team switches its embedding model and wants to know if retrieval improved. It runs the same 300 labelled queries through the old and new index. Recall at 5 rises from 0.81 to 0.88 but MRR drops slightly. The per query table shows the new model finds more relevant chunks but often ranks a long generic FAQ first. Adding a reranker fixes the ordering and both metrics improve.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete evaluator for the five standard metrics averaged over an evaluation set.

```python
import math

def precision_at_k(retrieved, relevant, k):
    return sum(1 for d in retrieved[:k] if d in relevant) / k

def recall_at_k(retrieved, relevant, k):
    return sum(1 for d in retrieved[:k] if d in relevant) / len(relevant)

def hit_at_k(retrieved, relevant, k):
    return 1.0 if any(d in relevant for d in retrieved[:k]) else 0.0

def reciprocal_rank(retrieved, relevant):
    for rank, d in enumerate(retrieved, start=1):
        if d in relevant:
            return 1 / rank
    return 0.0

def ndcg_at_k(retrieved, relevant, k):
    dcg = sum(1 / math.log2(rank + 1) for rank, d in enumerate(retrieved[:k], start=1) if d in relevant)
    ideal = sum(1 / math.log2(rank + 1) for rank in range(1, min(len(relevant), k) + 1))
    return dcg / ideal

def evaluate(run, qrels, k=3):
    names = ["precision", "recall", "hit", "mrr", "ndcg"]
    totals = dict.fromkeys(names, 0.0)
    for qid, retrieved in run.items():
        relevant = qrels[qid]
        totals["precision"] += precision_at_k(retrieved, relevant, k)
        totals["recall"] += recall_at_k(retrieved, relevant, k)
        totals["hit"] += hit_at_k(retrieved, relevant, k)
        totals["mrr"] += reciprocal_rank(retrieved, relevant)
        totals["ndcg"] += ndcg_at_k(retrieved, relevant, k)
    return {f"{n}@{k}" if n != "mrr" else n: round(v / len(run), 3) for n, v in totals.items()}

if __name__ == "__main__":
    qrels = {
        "q1": {"doc1", "doc2", "doc3"},
        "q2": {"doc7"},
        "q3": {"doc4", "doc9"},
    }
    run = {
        "q1": ["doc1", "doc3", "doc5"],
        "q2": ["doc8", "doc6", "doc7"],
        "q3": ["doc2", "doc5", "doc6"],
    }
    print(evaluate(run, qrels, k=3))
```

### 7.2 Code explanation

- qrels maps each query id to its set of relevant document ids. run maps each query id to the ranked list the retriever returned.
- precision_at_k and recall_at_k count relevant items in the top k and divide by k or by the number of relevant items.
- hit_at_k answers the simple question did at least one relevant item make it into the top k.
- reciprocal_rank returns 1 divided by the rank of the first relevant item. q1 gets 1 because doc1 is first and q2 gets 1 divided by 3.
- ndcg_at_k discounts each relevant hit by its position and divides by the best possible ordering so a perfect ranking scores 1.
- q3 found nothing relevant so it scores 0 on every metric which pulls all the averages down.

### 7.3 Best coding practices

- Evaluate at the same k you use in production.
- Label at the level you retrieve. If you retrieve chunks label chunks or map chunks back to documents consistently.
- Always keep the per query results not just the averages.
- Version the evaluation set and the qrels so scores from different weeks can be compared fairly.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- ranx and pytrec_eval compute standard information retrieval metrics from runs and qrels.
- Ragas provides LLM based context precision and context recall when you do not have hand labelled qrels.
- LlamaIndex includes a RetrieverEvaluator with hit rate and MRR.
- Vector databases such as FAISS Chroma or Qdrant from the RAG and Vector Search course produce the runs you evaluate.

### 8.2 Frameworks

Evaluation frameworks from earlier lessons such as Ragas DeepEval and TruLens report retrieval quality as a separate stage from generation quality so you can see which half of the pipeline changed.

### 8.3 Tools

Public benchmarks such as BEIR and MTEB retrieval tasks help you shortlist embedding models. They do not replace an evaluation set built from your own documents and real user questions.

### 8.4 When to use each

Use hit rate and recall at k when the model will read all top k chunks and you mainly care that the answer is somewhere in them. Use MRR and nDCG when order matters for example when you pass only one or two chunks or show results to users. Use LLM judged context precision when you have no labels yet.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- It shows whether weak answers come from retrieval or from generation.
- It is cheap and fast to run because it needs no LLM calls once labels exist.
- It gives a clear number to compare chunking embedding and reranking choices.

### 9.2 Drawbacks

- Building reliable relevance labels takes real effort.
- Labels go stale as documents change.
- Good retrieval does not guarantee a good final answer which is why Generation Evaluation is also needed.

### 9.3 Trade-offs

Raising k usually increases recall but lowers precision and adds more noise and tokens to the prompt. Retrieval evaluation lets you pick the k where recall is high enough without flooding the model with irrelevant text.

### 9.4 Common mistakes

- Debugging the generation prompt before checking retrieval.
- Writing test queries that copy wording from the documents which hides vocabulary mismatch.
- Using a stale or incomplete relevance set.
- Reporting only averages and never reading the failed queries.

---

## 10. Best Practices

### 10.1 Industry standards

Recall at k MRR and nDCG are standard information retrieval metrics used for decades in search evaluation such as the TREC conferences. RAG teams use the same metrics plus LLM judged context precision and recall.

### 10.2 Optimization techniques

Use retrieval metrics to tune chunk size and overlap hybrid keyword plus vector search reranking and query rewriting. Change one thing at a time and compare against the same evaluation set.

### 10.3 Performance recommendations

Run retrieval evaluation in CI on every retrieval change and on a schedule in production as part of online evaluation covered earlier. Alert when recall at k drops after new documents are indexed.

---

## 11. Real Company Usage

### 11.1 TREC

The Text REtrieval Conference run by the US National Institute of Standards and Technology has evaluated search systems since 1992 using pooled human relevance judgements and metrics such as precision recall and nDCG. Its methods are the basis of modern retrieval evaluation.

### 11.2 BEIR and MTEB

BEIR is a public benchmark of many retrieval datasets scored mainly with nDCG at 10. MTEB includes these retrieval tasks in its leaderboard which teams use to compare embedding models.

### 11.3 Ragas

Ragas is an open source RAG evaluation library. Its context precision and context recall metrics use an LLM to judge retrieved chunks when hand labelled qrels are not available.

### 11.4 Production architecture

A typical setup keeps a versioned evaluation set with qrels. It runs it in CI against every retrieval change and stores per query results. It adds failed real user questions to the set every few weeks and alerts when recall at k drops.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a retrieval evaluation for a RAG bot over your own help centre or course notes.

### 12.2 Step-by-step implementation

1. Write 30 realistic questions in the words users actually use.
2. For each question list the ids of the chunks that answer it.
3. Run your retriever and save the top 5 ids per question.
4. Compute precision recall hit rate MRR and nDCG at 5 with the code from section 7.1.
5. Read the failed questions and try one fix such as hybrid search or smaller chunks then compare the metrics.

### 12.3 Production-ready approach

A production version keeps a versioned labelled set runs it on every retrieval change stores per query results and grows the set from real failures in production logs.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs include an index that was not rebuilt after new documents were added and query preprocessing that differs between indexing and search. Others are metadata filters that hide relevant documents and evaluating a different k than production uses.

### 13.2 Debugging techniques

When retrieval scores poorly read the failed queries. Check whether the relevant chunk exists in the index at all. Check whether it is ranked just below k. Check whether the query wording differs from the document wording. Each answer points to a different fix: indexing ranking or query rewriting.

### 13.3 Monitoring

In production you rarely have labels for live queries. Monitor proxies such as the top retrieval score the share of queries with no result above a threshold and user feedback and re run the labelled set on a schedule.

### 13.4 Logging

Log every query alongside its retrieved documents supporting later analysis of retrieval quality.

### 13.5 Security

A retriever can surface a document the user is not allowed to see. Add evaluation queries that must not return restricted documents for a given user and fail the test if they appear. Access control filters should be applied inside retrieval not after generation.

### 13.6 Cost optimization

Fixing retrieval is often cheaper than compensating with a bigger model or a longer prompt. Better ranking also lets you pass fewer chunks which saves input tokens on every request.

---

## 14. Summary

### 14.1 Key takeaways

- Retrieval Evaluation checks whether the retriever found the right material before generation.
- It needs labelled queries and uses precision recall hit rate MRR and nDCG at k.
- Many weak RAG answers come from retrieval not generation.

### 14.2 Important points to remember

- Evaluate at your production k and keep per query results.
- Use real user wording in test queries.
- Refresh labels as documents change.
- The next lesson in this module covers Context Evaluation which judges the retrieved context as a whole.

### 14.3 Quick revision

Retrieval Evaluation scores the ranked list from the retriever against known relevant documents using precision recall hit rate MRR and nDCG at k. Check retrieval first whenever RAG answers look weak. The next lesson covers Context Evaluation.

