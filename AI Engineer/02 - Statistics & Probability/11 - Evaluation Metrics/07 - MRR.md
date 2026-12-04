# MRR

*AI Engineer › Statistics & Probability › Evaluation Metrics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/math-statistics/mrr

Recall at K in the previous lesson checked whether relevant material was found anywhere in the top K. It did not care whether the first useful result sat at rank 1 or rank 10. This lesson covers MRR (Mean Reciprocal Rank) which looks only at where the first relevant result appears and rewards systems that put it near the top.

![A ranked list of retrieved documents best match first MRR measuring how quickly the first relevant document appears a clear signal for whether a user would find what they need right away](../images/mrr/1785957578127-257502285.png)

*This is what MRR measures: how quickly a relevant result appears at the top of a ranked list not just eventually.*

---

## 1. Introduction

### 1.1 What is it?

For one query the reciprocal rank is 1 divided by the rank of the first relevant result. If the first relevant result is at rank 1 the score is 1. At rank 2 it is 0.5 and at rank 4 it is 0.25. If no relevant result appears the score is 0. MRR is the average of these reciprocal ranks over all queries in the test set.

### 1.2 Why does it exist?

Recall at K covered in the previous lesson checks whether relevant material was found somewhere within the top K. MRR exists to check something more specific: how quickly ranked first or buried lower that first relevant result shows up.

### 1.3 Why should you learn it?

MRR is the headline metric for tasks where one good answer is enough: question answering FAQ search and the first passage a chatbot reads. The well known MS MARCO passage ranking leaderboard ranks systems by MRR@10 so you will see this number in many retrieval and re-ranking papers.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Finding the answer to your search on the very first result feels much better than finding it buried on the fifth even though both technically "found" the same relevant answer. MRR measures a retrieval system for that same real difference in ranking quality.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's RAG system's recall at K covered in the previous lesson looked fine since relevant documents were technically retrieved but they were often ranked low forcing the generation step to sift through less relevant material first. Measuring MRR revealed this real ranking quality problem.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Recall at K from the previous lesson does not care where inside the top K a relevant document appears. MRR is needed to reward getting a relevant result into the first position.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Rank position | Where a document sits in the ordered list starting from 1 |
| Reciprocal rank (RR) | 1 divided by the rank of the first relevant result or 0 if none is found |
| MRR | The average reciprocal rank across all test queries |
| MRR@K | MRR where any relevant result below rank K counts as not found |

### 3.2 Fundamental principles

Recall at K covered in the previous lesson checks whether all relevant material was found eventually. MRR checks how quickly the very first relevant result appears.

![Recall at K covered in the previous lesson checking whether all relevant material was found eventually compared with MRR checking how quickly the very first relevant result appears](../images/mrr/1785957580312-425318793.png)

*This comparison shows why MRR matters specifically for ranking quality distinct from overall completeness.*

### 3.3 Important components

- Rank position where the first relevant document sits in the ordered results.
- Reciprocal rank one divided by that position rewarding a higher rank more.
- The mean across queries averaging reciprocal rank into one overall score.

For a test set of Q queries: MRR = (1/rank of query 1 + 1/rank of query 2 + ... + 1/rank of query Q) / Q where rank means the rank of the first relevant result. Here is a worked example with four queries.

| Query | First relevant at rank | Reciprocal rank |
|---|---|---|
| q1 | 1 | 1/1 = 1.000 |
| q2 | 3 | 1/3 = 0.333 |
| q3 | 2 | 1/2 = 0.500 |
| q4 | not found | 0 |

MRR = (1.000 + 0.333 + 0.500 + 0) / 4 = 0.458. Only the first relevant document counts. If q1 also had relevant documents at ranks 2 and 5 its reciprocal rank would still be 1.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A ranked list of retrieved documents is returned.
> - The position of the first relevant document in that ranking is found.
> - The reciprocal of that position number is calculated directly.
> - MRR averages that reciprocal rank across many queries into a single score.

### 4.2 Internal processing

A ranked list gets returned the position of the first relevant document gets found its reciprocal gets calculated and averaging across many queries gives MRR.

![A ranked list of retrieved documents returned the position of the first relevant document in that ranking found the reciprocal of that position number calculated directly MRR averaging that reciprocal rank across many queries into a single score](../images/mrr/1785957581891-554727988.png)

*This flow is the practical process behind computing MRR to measure ranking quality specifically.*

### 4.3 Data flow

For each test query you walk down the ranked list until you hit the first relevant document. You record 1/rank or 0 if you reach the cut off without a hit. You then average those numbers over all queries. Note that MRR is not 1 divided by the average rank. A system with first hits at ranks 1 and 9 gets MRR (1 + 0.111) / 2 = 0.556 while the average rank is 5. Reciprocals weigh the top ranks heavily: moving from rank 2 to rank 1 adds 0.5 while moving from rank 10 to rank 9 adds only about 0.011. The diagram below sums up why this number is worth tracking.

![Why MRR matters for ranking quality specifically including rewarding retrieval that surfaces an useful result immediately not just eventually directly reflecting real user experience for a system showing only one top result and being a simple standard metric widely used in real search systems](../images/mrr/1785957583630-560278467.png)

*Recognizing these benefits together is why MRR is a standard metric for evaluating ranking quality specifically.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A query sent to a retrieval step returning a ranked list of documents has the position of the first relevant document identified in that ranking. The reciprocal of that position reflects how quickly a user would find real value and MRR averaged across many queries reveals overall ranking quality directly.

![A query sent to a retrieval step returning a ranked list of documents the position of the first relevant document identified in that ranking the reciprocal of that position reflecting how quickly a user would find real value MRR averaged across many queries revealing overall ranking quality directly](../images/mrr/1785957585222-173231384.png)

*This end-to-end view is how MRR reveals overall ranking quality across many real test queries.*

### 5.2 Component interaction

- The next lesson covers MAP which looks at the rank of every relevant document and not only the first one.
- This builds on Precision at K and Recall at K from the previous two lessons and adds sensitivity to rank order.
- The vector search methods from the ANN Search Mathematics module produce the ranked lists that MRR scores.

### 5.3 Scalability considerations

MRR can be computed automatically and cheaply across a large evaluation set of test queries with known relevant documents.

### 5.4 Where it fits in production

MRR matters especially for a system displaying just one top result or a very short list where ranking the best result first is critical.

---

## 6. Examples

### 6.1 Beginner example

A shopping app help bot is asked where my refund is. The first relevant article appears at position 3.

```python
retrieved = ["refund_policy", "cancel_order", "track_refund_status", "return_window"]
relevant = {"track_refund_status", "return_window"}

for rank, doc in enumerate(retrieved, start=1):
    if doc in relevant:
        print("First relevant result at rank", rank)
        print("Reciprocal rank:", round(1 / rank, 4))
        break

# Output:
# First relevant result at rank 3
# Reciprocal rank: 0.3333
```

### 6.2 Intermediate example

Two retrieval configurations run on the same four queries. Each query has one relevant document. Config one misses query four entirely while config two finds every answer at rank 1 or 2.

```python
def reciprocal_rank(retrieved, relevant, k=10):
    for i, doc in enumerate(retrieved[:k], start=1):
        if doc in relevant:
            return 1 / i
    return 0.0


relevant_per_query = [{"a"}, {"b"}, {"c"}, {"d"}]

config_one = [["x", "a", "y"], ["b", "x", "y"], ["x", "y", "c"], ["x", "y", "z"]]
config_two = [["a", "x", "y"], ["x", "b", "y"], ["c", "x", "y"], ["x", "d", "y"]]

for name, runs in [("config one", config_one), ("config two", config_two)]:
    rrs = [reciprocal_rank(r, rel) for r, rel in zip(runs, relevant_per_query)]
    print(name, [round(x, 3) for x in rrs], "MRR =", round(sum(rrs) / len(rrs), 4))

# Output:
# config one [0.5, 1.0, 0.333, 0.0] MRR = 0.4583
# config two [1.0, 0.5, 1.0, 0.5] MRR = 0.75
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team swaps a plain vector search for vector search plus a re-ranker and compares MRR@10 on a few hundred labelled questions. MRR rising from 0.48 to 0.62 tells them that the first useful passage now appears at rank 1 or 2 far more often. That is the passage the chatbot leans on most.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete implementation of reciprocal rank and MRR with an optional cut off k for MRR@K.

```python
def reciprocal_rank(retrieved_docs, relevant_docs, k=None):
    relevant_set = set(relevant_docs)
    ranked = retrieved_docs if k is None else retrieved_docs[:k]
    for i, doc in enumerate(ranked, start=1):
        if doc in relevant_set:
            return 1 / i
    return 0.0


def mean_reciprocal_rank(queries_results, k=None):
    scores = [reciprocal_rank(retrieved, relevant, k) for retrieved, relevant in queries_results]
    return sum(scores) / len(scores)


if __name__ == "__main__":
    queries_results = [
        (["doc4", "doc1", "doc2"], ["doc1", "doc2"]),
        (["doc1", "doc4", "doc5"], ["doc1"]),
        (["doc6", "doc7", "doc8"], ["doc9"]),
    ]
    print("MRR:", round(mean_reciprocal_rank(queries_results), 4))

# Output:
# MRR: 0.5
```

### 7.2 Code explanation

- reciprocal_rank walks the ranked list and returns 1/i for the first relevant document or 0.0 if none appears.
- Passing k turns it into MRR@K by only looking at the first k results.
- mean_reciprocal_rank averages over queries. Here the scores are 0.5 1.0 and 0.0 so MRR is 1.5 / 3 = 0.5.
- The third query finds nothing and scores 0 which pulls MRR down. That is the behaviour you want.

### 7.3 Best coding practices

- Always state the cut off such as MRR@10 so numbers from different reports are comparable.
- Compute MRR across a representative set of real test queries and not a handful of convenient ones.
- Use MRR alongside Recall at K so you also see whether the other relevant documents were found.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- ranx pytrec_eval and ir-measures compute MRR (trec_eval calls it recip_rank) from a run and a qrels file.
- LlamaIndex's retriever evaluation module reports MRR next to hit rate for RAG retrievers.
- TorchMetrics has a RetrievalMRR metric in its retrieval module.

### 8.2 Frameworks

The MS MARCO passage ranking benchmark ships an official evaluation script that reports MRR@10. Elasticsearch's Ranking Evaluation API includes a mean reciprocal rank metric with a k parameter.

### 8.3 Tools

You need relevance labels per query. For MRR it is enough to label at least one correct answer per query which makes it cheaper to build than recall based test sets. Collections such as MS MARCO are labelled this way.

### 8.4 When to use each

Use MRR when one good result at the top is what matters most. Use MAP from the next lesson when the positions of all relevant documents matter.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Rewards retrieval that surfaces an useful result immediately not just eventually.
- Directly reflects real user experience for a system showing only one top result.

### 9.2 Drawbacks

- MRR only considers the first relevant result and ignores the ranking of any others.
- It does not capture recall so a system can score well on MRR while missing most relevant material.
- Its big jumps near the top make it noisy on small test sets.

### 9.3 Trade-offs

MRR trades a fuller ranking picture covered by MAP next for a simple focused measure of first-result ranking quality.

### 9.4 Common mistakes

- Relying on MRR alone without also checking recall.
- Computing 1 divided by the average rank instead of the average of reciprocal ranks.
- Comparing MRR numbers computed with different cut offs.

---

## 10. Best Practices

### 10.1 Industry standards

Question answering and passage ranking work commonly report MRR@10 as popularised by MS MARCO. Systems that show a full list of results usually add MAP or NDCG.

### 10.2 Optimization techniques

Tune a retrieval or ranking algorithm specifically to improve MRR when the top result matters most to real users.

### 10.3 Performance recommendations

Track MRR alongside precision and recall both covered earlier for a full picture of both quality and ranking.

---

## 11. Real Company Usage

### 11.1 MS MARCO

Microsoft's MS MARCO passage ranking leaderboard uses MRR@10 as its official metric which made MRR the standard number for neural re-rankers.

### 11.2 TREC question answering

TREC question answering tracks from 1999 onwards scored systems with mean reciprocal rank because each question needed one correct answer near the top.

### 11.3 Elasticsearch

Elasticsearch's Ranking Evaluation API includes a mean reciprocal rank metric so teams can test search changes against labelled queries.

### 11.4 LlamaIndex

LlamaIndex's retriever evaluator reports MRR together with hit rate which is a common starting point for RAG retrieval tests.

### 11.5 FAQ and support search

Customer support search generally cares about the first good article because most users read only that one. MRR fits this behaviour closely.

### 11.6 Re-ranking experiments

Teams adding a cross encoder re-ranker to a RAG pipeline commonly use MRR to show that the best passage moved up to the first positions.

### 11.7 Production architecture

A typical setup tracks MRR@10 for the retriever and the re-ranker separately on a fixed labelled set so a drop can be traced to the stage that caused it.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an MRR@10 evaluation for a small question answering or FAQ search system.

### 12.2 Step-by-step implementation

1. Build a set of test queries with known relevant documents.
2. Run your retrieval step and record the ranked list of results for each query.
3. Calculate reciprocal rank for each query and average into an overall MRR.
4. Describe how you would tune ranking to improve a low MRR score.

### 12.3 Production-ready approach

A production-ready approach tracks MRR continuously for any single-top-result system tuning ranking algorithms based on real query performance.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a ranking algorithm that retrieves relevant documents but ranks them inconsistently hurting MRR despite reasonable recall.

### 13.2 Debugging techniques

When MRR is low despite reasonable recall check the ranking or scoring logic specifically not just the retrieval step itself.

### 13.3 Monitoring

Monitor MRR continuously in production especially after a ranking algorithm or embedding model change.

### 13.4 Logging

Log the full ranked result list for every query supporting later reciprocal rank analysis.

### 13.5 Security

Ensure ranking logic does not inadvertently surface a sensitive document higher than it should for a given user.

### 13.6 Cost optimization

A higher MRR means users find useful results faster reducing repeated searches and overall interaction cost.

---

## 14. Summary

### 14.1 Key takeaways

- Reciprocal rank is 1 over the rank of the first relevant result and 0 if none is found.
- MRR averages reciprocal rank over queries and weighs the top positions heavily.
- It complements Recall at K from the previous lesson which ignores rank position.

### 14.2 Important points to remember

- Use MRR specifically for systems where the top result matters most.
- Track it alongside precision and recall for a full retrieval quality picture.
- The next lesson covers MAP measuring ranking quality across every relevant document not just the first one.

### 14.3 Quick revision

MRR measures how quickly the first relevant result appears in a ranked list directly reflecting real user experience for a system relying on its top result. The next lesson covers MAP measuring ranking quality across every relevant document not just the first one.

