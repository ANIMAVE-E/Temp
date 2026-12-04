# Recall@K

*AI Engineer › Statistics & Probability › Evaluation Metrics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/math-statistics/recall-k

Precision at K in the previous lesson measured how much noise sits among the top K results. This lesson covers Recall at K (written R@K). It asks the opposite question: of all the relevant documents that exist for a query how many made it into the top K?

![All the relevant documents that exist for a query recall at K measuring how many of them a retrieval step found a clear signal for whether retrieval left useful material behind entirely](../images/recall-k/1785957469946-224718145.png)

*This is what recall at K measures: whether retrieval found all the relevant material that exists or left useful content behind.*

---

## 1. Introduction

### 1.1 What is it?

Recall at K is the number of relevant documents found in the top K results divided by the total number of relevant documents for that query. It is the ranked list version of Recall from the start of this module where recall was true positives divided by all actual positives.

### 1.2 Why does it exist?

Precision at K covered in the previous lesson measures how much of what was returned is relevant. Recall at K exists to measure the complementary concern: how much relevant material overall was found.

### 1.3 Why should you learn it?

Recall at K is the metric that decides how many results to fetch in the first place. Many search and RAG systems work in two stages: a fast retriever pulls a large candidate list and a slower re-ranker sorts it. The first stage is judged mainly on recall at a large K such as R@100 because anything it misses can never be recovered later.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A background check that finds only two out of five relevant records misses important information even if the two it did find were entirely accurate. Recall at K checks a retrieval step for that same kind of completeness not just accuracy.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's legal research tool retrieved documents that were all individually relevant scoring well on Precision at K covered in the previous lesson but was consistently missing an important relevant document that existed. Measuring Recall at K revealed this real completeness gap.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Precision at K from the previous lesson only checks the quality of what was returned. A system can score perfect precision by returning one safe result. Recall at K is needed to catch what was left behind.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Total relevant set | Every document labelled relevant for a query whether or not the system returned it |
| R | The size of the total relevant set |
| Recall at K | Relevant documents in the top K divided by R |
| Missed document | A relevant document that is not in the top K |
| Mean R@K | R@K averaged over every query that has at least one relevant document |

### 3.2 Fundamental principles

Precision at K covered in the previous lesson measures how much of what was returned is relevant. Recall at K measures how much of all relevant material out there was found.

![Precision at K covered in the previous lesson measuring how much of what was returned is relevant compared with Recall at K measuring how much of all relevant material out there was found](../images/recall-k/1785957472411-898673569.png)

*This comparison shows how recall at K complements precision focusing on completeness rather than noise.*

### 3.3 Important components

- The total relevant set all relevant documents known to exist for a query.
- Documents found the overlap between the top K results and that total relevant set.
- The recall ratio found documents divided by the total relevant set size.

For one query: R@K = (number of relevant documents in the top K) / R where R is the total number of relevant documents for that query. Here is a worked example where a query has R = 4 relevant documents and the system returns this ranked list.

| Rank | Label | Relevant found so far | R@rank |
|---|---|---|---|
| 1 | R | 1 | 1/4 = 0.25 |
| 2 | N | 1 | 1/4 = 0.25 |
| 3 | R | 2 | 2/4 = 0.50 |
| 4 | R | 3 | 3/4 = 0.75 |
| 5 | N | 3 | 3/4 = 0.75 |

Notice that the denominator never changes while K grows. Compare this with P@K in the previous lesson where the denominator was K itself. For the same list P@5 is 3/5 = 0.60 while R@5 is 0.75.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The full set of relevant documents for a query is known.
> - A retrieval step returns its top K documents.
> - The overlap between those top K and the full relevant set is counted.
> - Recall at K divides that overlap by the total number of relevant documents that exist.

### 4.2 Internal processing

The full relevant set is known a retrieval step returns its top K the overlap gets counted and dividing by the total relevant set gives recall at K.

![The full set of relevant documents for a query known a retrieval step returning its top K documents the overlap between those top K and the full relevant set counted Recall at K dividing that overlap by the total number of relevant documents that exist](../images/recall-k/1785957474375-65346457.png)

*This flow is the practical process behind computing recall at K for a retrieval step's completeness.*

### 4.3 Data flow

The inputs are the same as for P@K: test queries a ranked list per query and the relevance labels. For each query you count how many labelled documents appear in the top K and divide by R. Three details matter. A query with no relevant documents has R = 0 so R@K is undefined and that query is usually skipped. R@K never goes down as K grows because a longer list can only contain more hits. And when R is bigger than K the best possible R@K is K/R so a query with 20 relevant documents can reach at most 0.5 at K = 10. The diagram below sums up why this number is worth tracking.

![Why recall at K matters for judging retrieval completeness including revealing whether retrieval missed important material entirely complementing Precision at K covered in the previous lesson for a full picture and being especially critical when missing even one key document could matter most](../images/recall-k/1785957476426-612516691.png)

*Recognizing these benefits together is why recall at K is tracked alongside precision at K for complete retrieval quality assessment.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A query with a known complete set of relevant documents has a retrieval step's top K results compared against that complete relevant set. Recall at K reveals what fraction of all relevant material was found with a low score signaling important material being missed entirely.

![A query with a known complete set of relevant documents a retrieval step's top K results compared against that complete relevant set Recall at K revealing what fraction of all relevant material was found a low recall score signaling important material being missed entirely](../images/recall-k/1785957478334-976712282.png)

*This end-to-end view is how recall at K reveals whether a retrieval step misses important material.*

### 5.2 Component interaction

- Recall earlier in this module is the classification idea that R@K adapts to ranked lists.
- Precision at K in the previous lesson is its partner metric and the two are usually reported together.
- The next lesson covers MRR which looks at how high the first relevant result appears.
- Later in the RAG & Vector Search course the Context Recall lesson applies a closely related idea inside a RAG pipeline.

### 5.3 Scalability considerations

Computing R@K is cheap but labelling is not. You need every relevant document for each query and not just the ones your system happened to return. Large benchmarks such as TREC handle this with pooling: they label the top results from many different systems and treat that pool as the relevant set.

### 5.4 Where it fits in production

Recall at K matters especially for high-stakes retrieval tasks like legal or medical research where missing a relevant document could have serious consequences.

---

## 6. Examples

### 6.1 Beginner example

A legal research tool has three relevant judgments for a query. It returns five results and we check which relevant ones made it in.

```python
retrieved = ["case_A", "case_B", "case_C", "case_D", "case_E"]
relevant = {"case_A", "case_E", "case_K"}

k = 5
found = [doc for doc in retrieved[:k] if doc in relevant]
missed = sorted(relevant - set(retrieved[:k]))

print("Found:", found)
print("Missed:", missed)
print("Recall at 5:", round(len(found) / len(relevant), 4))

# Output:
# Found: ['case_A', 'case_E']
# Missed: ['case_K']
# Recall at 5: 0.6667
```

### 6.2 Intermediate example

One query with five relevant documents scored at several values of K. The best possible column shows the K/R ceiling at small K.

```python
def recall_at_k(retrieved, relevant, k):
    relevant = set(relevant)
    return len(set(retrieved[:k]) & relevant) / len(relevant)


retrieved = ["d1", "d5", "d2", "d8", "d9", "d3", "d7", "d6", "d4", "d10"]
relevant = ["d1", "d2", "d3", "d4", "d11"]

for k in [1, 3, 5, 8, 10]:
    best_possible = min(k, len(relevant)) / len(relevant)
    print(f"R@{k} = {recall_at_k(retrieved, relevant, k):.2f}   best possible = {best_possible:.2f}")

# Output:
# R@1 = 0.20   best possible = 0.20
# R@3 = 0.40   best possible = 0.60
# R@5 = 0.40   best possible = 1.00
# R@8 = 0.60   best possible = 1.00
# R@10 = 0.80   best possible = 1.00
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A legal research tool measures R@20 on a labelled set of past research questions because missing one relevant precedent can weaken a case. The team accepts lower precision and lets a re-ranker clean up the order afterwards.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete implementation that scores one query and then averages R@3 over a small test set while skipping a query that has no relevant documents.

```python
def recall_at_k(retrieved_docs, relevant_docs, k):
    relevant_set = set(relevant_docs)
    if not relevant_set:
        return None
    top_k = set(retrieved_docs[:k])
    found = top_k & relevant_set
    return len(found) / len(relevant_set)


def mean_recall_at_k(queries, k):
    scores = [recall_at_k(retrieved, relevant, k) for retrieved, relevant in queries]
    scores = [s for s in scores if s is not None]
    return sum(scores) / len(scores)


if __name__ == "__main__":
    retrieved = ["doc1", "doc4", "doc2", "doc5"]
    relevant = ["doc1", "doc2", "doc3"]
    print("Recall at 3:", round(recall_at_k(retrieved, relevant, k=3), 4))

    queries = [
        (["doc1", "doc4", "doc2", "doc5"], ["doc1", "doc2", "doc3"]),
        (["doc7", "doc8", "doc9", "doc1"], ["doc9"]),
        (["doc6", "doc4", "doc5", "doc8"], []),
    ]
    print("Mean recall at 3:", round(mean_recall_at_k(queries, k=3), 4))

# Output:
# Recall at 3: 0.6667
# Mean recall at 3: 0.8333
```

### 7.2 Code explanation

- relevant_docs is the complete labelled set for the query and its size is the denominator.
- recall_at_k returns None when the relevant set is empty so the caller can skip that query instead of dividing by zero.
- In the first query doc3 is missed which is the completeness gap R@K is designed to show.
- mean_recall_at_k averages the two valid queries: (0.6667 + 1.0) / 2 = 0.8333.

### 7.3 Best coding practices

- Label the complete relevant set before computing recall since an incomplete one overstates recall.
- Skip or report separately any query with no relevant documents.
- Report R@K next to P@K from the previous lesson for a balanced view.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- ranx pytrec_eval and ir-measures compute R@K from a run file and a qrels file.
- The beir Python package reports Recall@K at several cut offs and BEIR papers commonly quote Recall@100 for first stage retrievers.
- TorchMetrics has a RetrievalRecall metric in its retrieval module.

### 8.2 Frameworks

trec_eval from NIST's TREC is the reference implementation and reports recall at several cut offs. Elasticsearch has a Ranking Evaluation API with a recall metric that takes a k parameter.

### 8.3 Tools

You need relevance labels that cover every relevant document for each query. Public collections such as MS MARCO and the BEIR datasets ship with labels so you can practise first. Keep in mind that most public labels are incomplete so absolute recall numbers are best used to compare systems rather than as exact truths.

### 8.4 When to use each

Use Recall at K when missing a relevant document is costly or when you are tuning a first stage retriever. Use Precision at K from the previous lesson when noise in the final shown results matters more.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Reveals whether retrieval missed important material entirely.
- Complements Precision at K covered in the previous lesson for a full picture.

### 9.2 Drawbacks

- Labelling the complete relevant set takes real effort and is rarely perfect.
- R@K ignores order inside the top K so a hit at rank 1 and a hit at rank K count the same.
- Raising K improves recall almost for free which can hide a poor ranking.

### 9.3 Trade-offs

Recall at K trades some added labeling effort for a measure of completeness balancing against precision at K's focus on noise.

### 9.4 Common mistakes

- Relying on R@K alone without also checking precision.
- Using an incomplete relevant set which overstates recall because missing documents are not counted.
- Dividing by K instead of by the number of relevant documents which turns recall into precision by mistake.

---

## 10. Best Practices

### 10.1 Industry standards

Research and industry report recall at a large K for first stage retrieval and pair it with a rank aware metric such as NDCG for the final list. High stakes search such as legal or medical research leans on recall.

### 10.2 Optimization techniques

Balance K carefully since increasing it to improve recall can dilute precision with additional noise.

### 10.3 Performance recommendations

Invest in establishing a complete relevant set for high-stakes retrieval tasks since recall depends entirely on that completeness.

---

## 11. Real Company Usage

### 11.1 BEIR benchmark

The BEIR benchmark reports Recall@100 next to NDCG@10 so readers can judge whether a retriever finds the right passages at all before ranking quality is considered.

### 11.2 TREC pooling

NIST's TREC builds its relevance labels by pooling the top results from many submitted systems. This is the standard answer to the question of how to know the full relevant set that recall needs.

### 11.3 Elasticsearch

Elasticsearch's Ranking Evaluation API includes a recall at k metric so teams can test an index against labelled queries.

### 11.4 TorchMetrics and ranx

Open source libraries such as TorchMetrics and ranx include R@K so research code and production experiments share one definition.

### 11.5 Legal and patent search

Legal discovery and patent search are classic recall first tasks where tools are tuned to find as many relevant documents as possible and humans then review them.

### 11.6 RAG retrievers

Teams building RAG systems commonly measure recall of the first stage vector search at a generous K before a re-ranker picks the few chunks that go into the prompt.

### 11.7 Production architecture

A typical two stage setup measures R@100 or R@200 for the fast retriever and NDCG@10 or P@10 for the re-ranked list that users see so each stage is judged on what it is responsible for.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small R@K evaluation for any search or retrieval system you can run locally and find the smallest K that reaches your recall target.

### 12.2 Step-by-step implementation

1. Build a small set of test queries with a complete list of relevant documents.
2. Run your retrieval step and record the top K documents for each query.
3. Calculate recall at K across your test set for a few different values of K.
4. Describe how you would balance recall against precision for your specific use case.

### 12.3 Production-ready approach

A production-ready approach maintains a complete relevant set tracks recall alongside precision and tunes K based on real use case priorities.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a retrieval configuration with too small a K systematically missing relevant material that exists just outside the returned set.

### 13.2 Debugging techniques

When recall at K is low check whether increasing K reveals the missing relevant documents were retrievable just ranked lower.

### 13.3 Monitoring

Monitor recall at K continuously in production especially for high-stakes retrieval tasks.

### 13.4 Logging

Log retrieved documents alongside known relevant sets supporting later recall analysis.

### 13.5 Security

For compliance search a low recall score can mean a required document was never shown to the reviewer. Treat sudden recall drops as incidents and check access filters which can silently hide documents from the retriever.

### 13.6 Cost optimization

Balance recall improvements against the added compute cost of retrieving and processing more documents.

---

## 14. Summary

### 14.1 Key takeaways

- Recall at K is the fraction of all relevant documents that appear in the top K.
- It needs the complete relevant set and is undefined for a query with no relevant documents.
- It complements Precision at K from the previous lesson which measures noise instead.

### 14.2 Important points to remember

- Track recall alongside precision for a balanced view of retrieval quality.
- Establish a complete relevant set for reliable recall calculations.
- The next lesson covers MRR measuring how quickly the first relevant result appears.

### 14.3 Quick revision

Recall at K measures how much of all relevant material a retrieval step found completing the picture Precision at K started by focusing on completeness rather than noise. The next lesson covers MRR measuring how quickly the first relevant result appears.

