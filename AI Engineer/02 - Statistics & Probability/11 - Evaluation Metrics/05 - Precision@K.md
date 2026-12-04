# Precision@K

*AI Engineer › Statistics & Probability › Evaluation Metrics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/math-statistics/precision-k

Precision covered at the start of this module scored a classifier by asking how many of its positive predictions were right. Accuracy in the previous lesson looked at every prediction at once. This lesson moves from classification to ranking. A retrieval system does not say yes or no to each document. It returns an ordered list and the user mostly looks at the top of it. Precision at K (written P@K) asks a simple question about that top part: what fraction of the first K results are relevant?

![The top K documents a retrieval step returned precision at K measuring what fraction of those top results are relevant a clean precise measure of how much noise sits among the top results](../images/precision-k/1785957364131-724958123.png)

*This is what precision at K measures: how much of what a retrieval step returned is relevant not just noise.*

---

## 1. Introduction

### 1.1 What is it?

Precision at K is the number of relevant documents among the top K results divided by K. A retrieval system here means anything that takes a query and returns a ranked list: a search box on a shopping site a product recommender or the retriever inside a RAG (retrieval augmented generation) chatbot that you will build later in the RAG & Vector Search course. The vector search you studied in the ANN Search Mathematics module produces this kind of list and P@K is one way to grade it.

### 1.2 Why does it exist?

Classic precision needs a fixed set of positive predictions. A ranked list has no natural cut off point so the metric would change every time the system returned more results. Fixing K solves this. It matches how people and LLMs consume results: a user sees ten links on the first page and a RAG pipeline puts maybe five chunks into the prompt. P@K grades only that visible slice and tells you how much noise sits inside it.

### 1.3 Why should you learn it?

P@K is the first of the ranking metrics in this module and the easiest to compute by hand. Recall at K MRR MAP NDCG and Hit Rate in the next lessons all reuse the same ingredients: a ranked list a cut off K and a set of relevance labels. Once P@K is clear the rest are small changes to the same calculation.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A search engine returning ten results where only two are useful wastes a searcher's time sorting through noise. Precision at K measures a retrieval step's top results for that same kind of usefulness versus noise.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's RAG system retrieved the top five documents for every query but only a couple were ever relevant diluting the generation step's input with noise. Measuring Precision at K quantified how much of that noise existed.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Classification metrics from the earlier lessons in this module ignore order. For a ranked list order is everything because only the top results get read. P@K is needed to turn the vague feeling that the results look noisy into one number you can track and compare across versions of your system.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| K | The cut off: how many of the top ranked results are evaluated |
| Relevance label | A human or trusted judgement that says whether a document is relevant to a query |
| Relevant hit | A document inside the top K that is labelled relevant |
| Precision at K | Relevant hits divided by K |
| Mean P@K | P@K averaged over every query in the test set |

### 3.2 Fundamental principles

Recall at K in the next lesson measures how much of all the relevant material was found. Precision at K measures how much of what was returned is relevant. The two pull in opposite directions: returning more results usually helps recall and hurts precision.

![Recall at K covered in the next lesson measuring how much of all relevant material was found compared with Precision at K measuring how much of what was returned is relevant](../images/precision-k/1785957366645-34756335.png)

*This comparison shows how precision at K complements recall focusing on noise rather than completeness.*

### 3.3 Important components

- K the specific number of top documents being evaluated.
- Relevant hits the relevant documents found within those top K.
- The precision ratio relevant hits divided by K.

The formula is short. For one query: P@K = (number of relevant documents in the top K) / K. For a test set of Q queries: mean P@K = (P@K of query 1 + ... + P@K of query Q) / Q. Here is a worked example for one query with K = 5 where R means relevant and N means not relevant.

| Rank | Label | Relevant hits so far | P@rank |
|---|---|---|---|
| 1 | R | 1 | 1/1 = 1.00 |
| 2 | N | 1 | 1/2 = 0.50 |
| 3 | R | 2 | 2/3 = 0.67 |
| 4 | N | 2 | 2/4 = 0.50 |
| 5 | N | 2 | 2/5 = 0.40 |

So P@3 = 0.67 and P@5 = 0.40 for the same list. The number you report always depends on K so always state K next to it.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A retrieval step returns its top K documents.
> - Each of those K documents is checked against a known relevance list.
> - The number of relevant documents among them is counted.
> - Precision at K divides that count by K to produce a clean ratio.

### 4.2 Internal processing

A retrieval step returns its top K documents each gets checked against a known relevance list relevant ones get counted and that count divided by K gives precision at K.

![A retrieval step returning its top K documents each of those K documents checked against a known relevance list the number of relevant documents among them counted Precision at K dividing that count by K to produce a clean ratio](../images/precision-k/1785957368329-167837692.png)

*This flow is the practical process behind computing precision at K for a retrieval step's top results.*

### 4.3 Data flow

The inputs are a test set of queries a ranked result list for each query and a relevance file (often called qrels) that lists the relevant documents for each query. For every query you cut the list at K count the hits and divide by K. You then average these per query scores into one mean P@K for the whole test set. Two conventions matter here. First the denominator stays K even if the system returned fewer than K results so a system cannot look better by returning less. Second P@K has a ceiling: if a query has only 2 relevant documents then P@5 can never be higher than 2/5 = 0.4. The diagram below sums up why this number is worth tracking.

![Why precision at K matters for judging retrieval quality including revealing how much irrelevant noise sits among the top retrieved results being a simple standard metric easy to compute and compare and directly affecting the quality of context handed to the generation step](../images/precision-k/1785957370205-15393988.png)

*Recognizing these benefits together is why precision at K is a standard widely used retrieval metric.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In a RAG system the retriever returns the top K chunks for a query and those chunks go straight into the prompt. Each returned chunk is checked against the relevance labels for that query. P@K reveals what fraction of the prompt context is useful. A low score means the language model is reading noise that can distract it and waste tokens.

![A RAG system retrieving the top K documents for a real query each returned document checked against a known verified relevance list Precision at K revealing what fraction of the retrieved set is useful a low precision score signaling noisy retrieval diluting the generation step's real input](../images/precision-k/1785957371859-578190415.png)

*This end-to-end view is how precision at K reveals noise diluting the material handed to the generation step.*

### 5.2 Component interaction

- Precision and Accuracy earlier in this module are the classification ideas that P@K adapts to ranked lists.
- The next lesson covers Recall at K which measures how much of all relevant material was found.
- Later in the RAG & Vector Search course the Context Precision lesson applies a closely related idea inside a RAG pipeline.

### 5.3 Scalability considerations

Precision at K can be computed automatically and cheaply across a large evaluation set since it only requires comparing retrieved documents against a known relevance list.

### 5.4 Where it fits in production

Precision at K runs as a standard ongoing check within a RAG pipeline's retrieval monitoring alongside other retrieval metrics covered nearby.

---

## 6. Examples

### 6.1 Beginner example

A user of a banking help bot asks how to reset a UPI PIN. The retriever returns five help articles and we check the top three by hand.

```python
query = "how do I reset my UPI PIN"
retrieved = ["upi_pin_reset", "upi_limits", "change_upi_pin", "bank_holidays", "kyc_update"]
relevant = {"upi_pin_reset", "change_upi_pin", "forgot_mpin"}

k = 3
hits = 0
for rank, doc in enumerate(retrieved[:k], start=1):
    is_relevant = doc in relevant
    hits += is_relevant
    print(rank, doc, "relevant" if is_relevant else "not relevant")

print("Precision at 3:", round(hits / k, 4))

# Output:
# 1 upi_pin_reset relevant
# 2 upi_limits not relevant
# 3 change_upi_pin relevant
# Precision at 3: 0.6667
```

### 6.2 Intermediate example

The same ranked list scored at several cut offs. Watch how P@K changes as K grows and notice that P@8 is capped because this query has only four relevant documents.

```python
def precision_at_k(retrieved, relevant, k):
    relevant = set(relevant)
    return sum(1 for doc in retrieved[:k] if doc in relevant) / k


retrieved = ["d1", "d5", "d2", "d8", "d9", "d3", "d7", "d6"]
relevant = ["d1", "d2", "d3", "d4"]

for k in [1, 2, 3, 5, 8]:
    print(f"P@{k} = {precision_at_k(retrieved, relevant, k):.3f}")

# Output:
# P@1 = 1.000
# P@2 = 0.500
# P@3 = 0.667
# P@5 = 0.400
# P@8 = 0.375
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team building a support chatbot logs mean P@K at K = 3 5 and 10 on a labelled set of a few hundred real queries. They see P@3 is high but P@10 drops sharply so they send only the top 5 chunks to the model. This keeps useful context while cutting tokens and noise.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete implementation that scores one query and then averages P@3 over a small test set.

```python
def precision_at_k(retrieved_docs, relevant_docs, k):
    if k <= 0:
        raise ValueError("k must be a positive integer")
    top_k = retrieved_docs[:k]
    relevant_set = set(relevant_docs)
    relevant_hits = sum(1 for doc in top_k if doc in relevant_set)
    return relevant_hits / k


def mean_precision_at_k(queries, k):
    scores = [precision_at_k(retrieved, relevant, k) for retrieved, relevant in queries]
    return sum(scores) / len(scores)


if __name__ == "__main__":
    retrieved = ["doc1", "doc4", "doc2", "doc5"]
    relevant = ["doc1", "doc2", "doc3"]
    print("Precision at 3:", round(precision_at_k(retrieved, relevant, k=3), 4))

    queries = [
        (["doc1", "doc4", "doc2", "doc5"], ["doc1", "doc2", "doc3"]),
        (["doc7", "doc8", "doc9", "doc1"], ["doc9"]),
        (["doc3", "doc4", "doc6", "doc2"], ["doc3", "doc6"]),
    ]
    print("Mean precision at 3:", round(mean_precision_at_k(queries, k=3), 4))

# Output:
# Precision at 3: 0.6667
# Mean precision at 3: 0.5556
```

### 7.2 Code explanation

- precision_at_k slices the ranked list to the first k results and counts how many are in the relevant set.
- It divides by k and not by the number of results returned so a short list is not rewarded.
- mean_precision_at_k averages the per query scores which is how P@K is reported for a whole test set.
- In the test set the second query has only one relevant document inside the top 3 so it scores 1/3 and pulls the mean down to 0.5556.

### 7.3 Best coding practices

- Report P@K for a few values of K that match how results are used such as the number of chunks you put in a prompt.
- Always average over many queries. P@K for a single query is too noisy to compare systems.
- Use a verified relevance list since missing labels make a correct result look like noise.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- ranx pytrec_eval and ir-measures compute P@K and the other ranking metrics from a run (your ranked results) and qrels (your relevance labels).
- The beir Python package that comes with the BEIR benchmark reports precision at several cut offs alongside NDCG and recall.
- TorchMetrics has a retrieval module with a RetrievalPrecision metric for evaluating inside a PyTorch loop.

### 8.2 Frameworks

trec_eval the C program from NIST's TREC evaluations is the reference implementation that most research papers report against. Elasticsearch has a Ranking Evaluation API with a precision metric that takes a k parameter so you can score a search index against labelled queries.

### 8.3 Tools

You need a relevance file listing the relevant documents for each query. Public test collections such as MS MARCO and the BEIR datasets ship with these labels so you can practise before labelling your own data.

### 8.4 When to use each

Use Precision at K when the cost of noise in the top results is the main concern such as a short prompt context or a small mobile screen. Use Recall at K from the next lesson when missing a relevant document is the bigger risk.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Reveals how much irrelevant noise sits among the top retrieved results.
- A simple standard metric that is easy to compute and compare.

### 9.2 Drawbacks

- P@K alone does not reveal whether relevant documents were missed.
- It ignores order inside the top K: a hit at rank 1 and a hit at rank K count the same.
- Its ceiling depends on how many relevant documents a query has so queries with few relevant documents look worse than they are.

### 9.3 Trade-offs

Precision at K trades completeness insight covered by Recall at K next for a focused simple measure of noise in top results.

### 9.4 Common mistakes

- Relying on P@K alone without also checking recall.
- Dividing by the number of results returned instead of K which flatters systems that return short lists.
- Using an incomplete relevance list so correct results are counted as noise.

---

## 10. Best Practices

### 10.1 Industry standards

Research and industry usually report P@K next to recall and a rank aware metric such as NDCG. TREC runs are commonly compared on P@10.

### 10.2 Optimization techniques

Tune the number of documents a retrieval step returns based on precision at K across several values balancing noise against completeness.

### 10.3 Performance recommendations

Maintain a verified relevance list keeping precision at K calculations trustworthy over time.

---

## 11. Real Company Usage

### 11.1 TREC at NIST

NIST has run the Text REtrieval Conference (TREC) since 1992. Its trec_eval tool reports P@5 P@10 and P@20 for every submitted run and P@10 is one of the most quoted numbers in retrieval papers.

### 11.2 Elasticsearch

Elasticsearch ships a Ranking Evaluation API. You send labelled queries and it returns precision at k for your index which teams use to test analyzer and boosting changes before they reach users.

### 11.3 BEIR benchmark

The BEIR benchmark for zero shot retrieval publishes an evaluation package that reports precision at several cut offs next to its headline NDCG@10.

### 11.4 TorchMetrics and ranx

Open source libraries such as TorchMetrics and ranx include P@K so model training code and offline experiments use the same definition.

### 11.5 E-commerce search

Shopping and food delivery search teams generally label samples of real queries and track precision in the first screen of results since that is all most users scroll through.

### 11.6 RAG chatbots

Teams building RAG chatbots use P@K on the chunks sent to the model because every irrelevant chunk costs tokens and can mislead the answer.

### 11.7 Production architecture

A typical setup stores labelled queries in a versioned test set runs every new retriever or embedding model against it in CI and blocks a release if mean P@K drops beyond an agreed margin.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small P@K evaluation for any search or retrieval system you can run locally. Even a keyword search over a folder of notes works.

### 12.2 Step-by-step implementation

1. Build a small set of test queries with known verified relevant documents.
2. Run your retrieval step and record the top K documents for each query.
3. Calculate precision at K across your test set for a few different values of K.
4. Describe how you would tune retrieval configuration to improve a low precision score.

### 12.3 Production-ready approach

A production-ready approach tracks precision at K continuously across several values of K tuning retrieval configuration to minimize noise.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a retrieval configuration returning too many documents diluting precision with irrelevant results.

### 13.2 Debugging techniques

When P@K is low read the irrelevant hits for a handful of queries. Check whether chunks are too long or too short whether the embedding model suits your language and domain and whether a similarity threshold or a re-ranking step would remove the noise.

### 13.3 Monitoring

Monitor precision at K continuously in production catching a drift in retrieval quality over time.

### 13.4 Logging

Log retrieved documents alongside their relevance verdicts supporting later trend analysis.

### 13.5 Security

Ensure an irrelevant retrieved document does not accidentally include sensitive information beyond what is needed.

### 13.6 Cost optimization

A higher precision at K reduces wasted tokens spent processing irrelevant context in the generation step lowering real cost.

---

## 14. Summary

### 14.1 Key takeaways

- Precision at K is the fraction of the top K results that are relevant.
- It is averaged over many queries and the denominator is always K.
- It complements Recall at K in the next lesson which measures completeness instead.

### 14.2 Important points to remember

- Compute precision at several values of K to understand retrieval behavior fully.
- Maintain a verified relevance list for trustworthy results.
- The next lesson covers Recall at K measuring how much of all relevant material was found.

### 14.3 Quick revision

Precision at K measures what fraction of the top K retrieved documents are relevant revealing how much noise dilutes the material handed to generation. The next lesson covers Recall at K measuring how much of all relevant material was found.

